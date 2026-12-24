// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/cloth, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_cloth_glow_icb = array<vec4<f32>, 19>(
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
fn ac_cloth_glow(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r4i.y = bitcast<i32>(t16.y);
    r4.z = t16.z;
    // 91: dp3 r1.w, r4.xyzx, r4.xyzx
    let t17 = dot(vec3<f32>(r4.x, bitcast<f32>(r4i.y), r4.z), vec3<f32>(r4.x, bitcast<f32>(r4i.y), r4.z));
    r1i.w = bitcast<i32>(t17);
    // 92: max r1.w, r1.w, l(1.17549435e-38)
    let t18 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t18);
    // 93: rsq r1.w, r1.w
    let t19 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t19);
    // 94: mul r4.xyz, r1.w, r4.xyzx
    let t20 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(r4.x, bitcast<f32>(r4i.y), r4.z);
    r4.x = t20.x;
    r4i.y = bitcast<i32>(t20.y);
    r4.z = t20.z;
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
    r8.x = t37.x;
    r8.y = t37.y;
    // 113: mul r7.xz, r7.xxzx, r7.xxzx
    let t38 = r7.xz * r7.xz;
    r7.x = t38.x;
    r7.z = t38.y;
    // 114: add_sat r8.zw, cb4[20].zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t39 = saturate(m.ext[20].zw + vec2<f32>(-1.0, -1.0));
    r8.z = t39.x;
    r8.w = t39.y;
    // 115: mul r7.xz, r7.xxzx, r8.xxyx
    let t40 = r7.xz * r8.xy;
    r7.x = t40.x;
    r7.z = t40.y;
    // 116: mad r8.xy, v5.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t41 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r8.x = t41.x;
    r8.y = t41.y;
    // 117: sample_indexable(texture2d) r9.xyz, r8.xyxx, t2.xyzw, s4
    let t42 = ac_sample(over7_tex, 11u, r8.xy, vec4<f32>(0.0)).xyz;
    r9.x = t42.x;
    r9.y = t42.y;
    r9.z = t42.z;
    // 118: max r10.xyz, r9.zzyz, r9.yxxy
    let t43 = max(r9.zzy, r9.yxx);
    r10.x = t43.x;
    r10.y = t43.y;
    r10.z = t43.z;
    // 119: add_sat r10.xyz, r9.xyzx, -r10.xyzx
    let t44 = saturate(r9.xyz + (-r10.xyz));
    r10.x = t44.x;
    r10.y = t44.y;
    r10.z = t44.z;
    // 120: add_sat r11.xyz, cb4[21].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t45 = saturate(m.ext[21].xyz + vec3<f32>(-1.0, -1.0, -1.0));
    r11.x = t45.x;
    r11.y = t45.y;
    r11.z = t45.z;
    // 121: min r8.xy, r9.yzyy, r9.xyxx
    let t46 = min(r9.yz, r9.xy);
    r8.x = t46.x;
    r8.y = t46.y;
    // 122: add r8.xy, r8.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t47 = r8.xy + vec2<f32>(-0.1, -0.1);
    r8.x = t47.x;
    r8.y = t47.y;
    // 123: mul_sat r8.xy, r8.xyxx, l(1.11111116e+00, 1.11111116e+00, 0.00000000e+00, 0.00000000e+00)
    let t48 = saturate(r8.xy * vec2<f32>(1.1111112, 1.1111112));
    r8.x = t48.x;
    r8.y = t48.y;
    // 124: mul r8.zw, r8.zzzw, r7.x
    let t49 = r8.zw * r7.xx;
    r8.z = t49.x;
    r8.w = t49.y;
    // 125: mul r9.xy, r7.z, cb4[20].zwzz
    let t50 = r7.zz * m.ext[20].zw;
    r9.x = t50.x;
    r9.y = t50.y;
    // 126: max r8.zw, r8.zzzw, r9.xxxy
    let t51 = max(r8.zw, r9.xy);
    r8.z = t51.x;
    r8.w = t51.y;
    // 127: min r8.zw, r10.xxxy, r8.zzzw
    let t52 = min(r10.xy, r8.zw);
    r8.z = t52.x;
    r8.w = t52.y;
    // 128: add r2.w, r8.w, r8.z
    let t53 = r8.w + r8.z;
    r2i.w = bitcast<i32>(t53);
    // 129: mul r9.xyz, r7.x, r11.xyzx
    let t54 = r7.xxx * r11.xyz;
    r9.x = t54.x;
    r9.y = t54.y;
    r9.z = t54.z;
    // 130: mul r7.xzw, r7.z, cb4[21].xxyz
    let t55 = r7.zzz * m.ext[21].xyz;
    r7.x = t55.x;
    r7.z = t55.y;
    r7.w = t55.z;
    // 131: max r7.xzw, r7.xxzw, r9.xxyz
    let t56 = max(r7.xzw, r9.xyz);
    r7.x = t56.x;
    r7.z = t56.y;
    r7.w = t56.z;
    // 132: min r3.w, r10.z, r7.x
    let t57 = min(r10.z, r7.x);
    r3i.w = bitcast<i32>(t57);
    // 133: add r2.w, r2.w, r3.w
    let t58 = bitcast<f32>(r2i.w) + bitcast<f32>(r3i.w);
    r2i.w = bitcast<i32>(t58);
    // 134: min r7.xz, r8.xxyx, r7.zzwz
    let t59 = min(r8.xy, r7.zw);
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
    r8.x = bitcast<f32>(r3i.w) * r4.w;
    // 143: sample_indexable(texture2d) r4.w, r6.xwxx, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r6.xw, vec4<f32>(0.0)).y;
    // 144: add r4.w, -r7.y, r4.w
    r4.w = (-r7.y) + r4.w;
    // 145: mul r8.y, r3.w, r4.w
    r8.y = bitcast<f32>(r3i.w) * r4.w;
    // 146: mov r8.z, l(0)
    r8.z = 0.0;
    // 147: add r6.xyz, -r8.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t65 = (-r8.xyz) + vec3<f32>(0.0, 0.0, 1.0);
    r6.x = t65.x;
    r6.y = t65.y;
    r6.z = t65.z;
    // 148: dp3 r3.w, r6.xyzx, r6.xyzx
    let t66 = dot(r6.xyz, r6.xyz);
    r3i.w = bitcast<i32>(t66);
    // 149: rsq r3.w, r3.w
    let t67 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t67);
    // 150: add r2.w, r2.w, l(-1.00000001e-01)
    let t68 = bitcast<f32>(r2i.w) + -0.1;
    r2i.w = bitcast<i32>(t68);
    // 151: mul_sat r2.w, r2.w, l(1.17647064e+00)
    let t69 = saturate(bitcast<f32>(r2i.w) * 1.1764706);
    r2i.w = bitcast<i32>(t69);
    // 152: mad r4.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r4.w = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    // 153: mul r2.w, r2.w, r2.w
    let t70 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t70);
    // 154: mul r2.w, r2.w, r4.w
    let t71 = bitcast<f32>(r2i.w) * r4.w;
    r2i.w = bitcast<i32>(t71);
    // 155: min r2.w, r2.w, l(1.00000000e+00)
    let t72 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t72);
    // 156: mad r6.xyz, r6.xyzx, r3.w, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t73 = r6.xyz * vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + vec3<f32>(-0.0, -0.0, -1.0);
    r6.x = t73.x;
    r6.y = t73.y;
    r6.z = t73.z;
    // 157: mad r6.xyz, r2.w, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t74 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(0.0, 0.0, 1.0);
    r6.x = t74.x;
    r6.y = t74.y;
    r6.z = t74.z;
    // 158: dp3 r3.w, r6.xyzx, r6.xyzx
    let t75 = dot(r6.xyz, r6.xyz);
    r3i.w = bitcast<i32>(t75);
    // 159: rsq r3.w, r3.w
    let t76 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t76);
    // 160: mul r6.xyz, r3.w, r6.xyzx
    let t77 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r6.xyz;
    r6.x = t77.x;
    r6.y = t77.y;
    r6.z = t77.z;
    // 161: mul r7.xyz, r1.w, r6.xyzx
    let t78 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r6.xyz;
    r7.x = t78.x;
    r7.y = t78.y;
    r7.z = t78.z;
    // 162: mad r7.xy, r5.zwzz, r6.z, r7.xyxx
    let t79 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * r6.zz + r7.xy;
    r7.x = t79.x;
    r7.y = t79.y;
    // 163: dp3 r1.w, r7.xyzx, r7.xyzx
    let t80 = dot(r7.xyz, r7.xyz);
    r1i.w = bitcast<i32>(t80);
    // 164: rsq r1.w, r1.w
    let t81 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t81);
    // 165: mul r7.xyz, r1.w, r7.xyzx
    let t82 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r7.xyz;
    r7.x = t82.x;
    r7.y = t82.y;
    r7.z = t82.z;
    // 166: mov r8.x, v6.x
    r8.x = v6.x;
    // 167: mov r8.y, v8.x
    r8.y = v8.x;
    // 168: mov r8.z, v7.x
    r8.z = v7.x;
    // 169: dp3 r9.x, r8.xyzx, r7.xyzx
    r9.x = dot(r8.xyz, r7.xyz);
    // 170: mov r10.x, v6.y
    r10.x = v6.y;
    // 171: mov r10.y, v8.y
    r10.y = v8.y;
    // 172: mov r10.z, v7.y
    r10.z = v7.y;
    // 173: dp3 r9.y, r10.xyzx, r7.xyzx
    r9.y = dot(r10.xyz, r7.xyz);
    // 174: mov r11.x, v6.z
    r11.x = v6.z;
    // 175: mov r11.y, v8.z
    r11.y = v8.z;
    // 176: mov r11.z, v7.z
    r11.z = v7.z;
    // 177: dp3 r9.z, r11.xyzx, r7.xyzx
    r9.z = dot(r11.xyz, r7.xyz);
    // 178: dp3 r1.w, r9.xyzx, r9.xyzx
    let t83 = dot(r9.xyz, r9.xyz);
    r1i.w = bitcast<i32>(t83);
    // 179: rsq r1.w, r1.w
    let t84 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t84);
    // 180: mul r7.xyz, r1.w, r9.xyzx
    let t85 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r9.xyz;
    r7.x = t85.x;
    r7.y = t85.y;
    r7.z = t85.z;
    // 181: dp3 r1.w, r4.xyzx, r7.xyzx
    let t86 = dot(vec3<f32>(r4.x, bitcast<f32>(r4i.y), r4.z), r7.xyz);
    r1i.w = bitcast<i32>(t86);
    arp.n = r7.xyz;
    // 182: mad r4.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r1.xyzx
    let t87 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t87.x;
    r4i.y = bitcast<i32>(t87.y);
    r4.z = t87.z;
    // 183: dp3 r3.w, r4.xyzx, r4.xyzx
    let t88 = dot(vec3<f32>(r4.x, bitcast<f32>(r4i.y), r4.z), vec3<f32>(r4.x, bitcast<f32>(r4i.y), r4.z));
    r3i.w = bitcast<i32>(t88);
    // 184: max r3.w, r3.w, l(1.17549435e-38)
    let t89 = max(bitcast<f32>(r3i.w), 1.1754944e-38);
    r3i.w = bitcast<i32>(t89);
    // 185: rsq r3.w, r3.w
    let t90 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t90);
    // 186: mul r4.xyz, r3.w, r4.xyzx
    let t91 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(r4.x, bitcast<f32>(r4i.y), r4.z);
    r4.x = t91.x;
    r4i.y = bitcast<i32>(t91.y);
    r4.z = t91.z;
    // 187: dp3 r3.w, r4.xyzx, r7.xyzx
    let t92 = dot(vec3<f32>(r4.x, bitcast<f32>(r4i.y), r4.z), r7.xyz);
    r3i.w = bitcast<i32>(t92);
    // 188: sample_indexable(texture2d) r4.xyz, r5.xyxx, t3.xyzw, s5
    let t93 = ac_sample(detail_tex, 2u, r5.xy, vec4<f32>(0.0)).xyz;
    r4.x = t93.x;
    r4i.y = bitcast<i32>(t93.y);
    r4.z = t93.z;
    // 189: mad r9.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t94 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r9.x = t94.x;
    r9.y = t94.y;
    r9.z = t94.z;
    // 190: add r1.w, r1.w, l(-9.49999988e-01)
    let t95 = bitcast<f32>(r1i.w) + -0.95;
    r1i.w = bitcast<i32>(t95);
    // 191: mul_sat r1.w, r1.w, l(3.00000000e+00)
    let t96 = saturate(bitcast<f32>(r1i.w) * 3.0);
    r1i.w = bitcast<i32>(t96);
    // 192: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    let t97 = saturate(bitcast<f32>(r3i.w) * -0.3 + 0.15);
    r3i.w = bitcast<i32>(t97);
    // 193: max r1.w, r1.w, r3.w
    let t98 = max(bitcast<f32>(r1i.w), bitcast<f32>(r3i.w));
    r1i.w = bitcast<i32>(t98);
    // 194: mul r9.xyz, r1.w, r9.xyzx
    let t99 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r9.xyz;
    r9.x = t99.x;
    r9.y = t99.y;
    r9.z = t99.z;
    // 195: add r12.xyz, -r4.yyzy, l(1.00000000e+00, 8.00000012e-01, 1.00000000e+00, 0.00000000e+00)
    let t100 = (-vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), r4.z)) + vec3<f32>(1.0, 0.8, 1.0);
    r12i.x = bitcast<i32>(t100.x);
    r12i.y = bitcast<i32>(t100.y);
    r12.z = t100.z;
    // 196: mul r1.w, r12.y, l(1.66666663e+00)
    let t101 = bitcast<f32>(r12i.y) * 1.6666666;
    r1i.w = bitcast<i32>(t101);
    // 197: mul r9.xyz, r1.w, r9.xyzx
    let t102 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r9.xyz;
    r9.x = t102.x;
    r9.y = t102.y;
    r9.z = t102.z;
    // 198: sample_b_indexable(texture2d) r13.xyzw, r5.xyxx, t4.xyzw, s2, cb4[22].y
    let t103 = ac_sample_bias(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).xyzw;
    r13i.x = bitcast<i32>(t103.x);
    r13i.y = bitcast<i32>(t103.y);
    r13.z = t103.z;
    r13.w = t103.w;
    // 199: mad r4.yw, v5.xxxy, cb4[5].xxxy, cb4[5].zzzw
    let t104 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r4i.y = bitcast<i32>(t104.x);
    r4.w = t104.y;
    // 200: sample_indexable(texture2d) r14.xyz, r4.ywyy, t5.xyzw, s6
    let t105 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r4i.y), r4.w), vec4<f32>(0.0)).xyz;
    r14i.x = bitcast<i32>(t105.x);
    r14i.y = bitcast<i32>(t105.y);
    r14.z = t105.z;
    // 201: add r15.xyz, cb4[6].xyzx, -cb4[7].xyzx
    let t106 = m.ext[6].xyz + (-m.ext[7].xyz);
    r15i.x = bitcast<i32>(t106.x);
    r15i.y = bitcast<i32>(t106.y);
    r15i.z = bitcast<i32>(t106.z);
    // 202: mad r15.xyz, r14.x, r15.xyzx, cb4[7].xyzx
    let t107 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + m.ext[7].xyz;
    r15i.x = bitcast<i32>(t107.x);
    r15i.y = bitcast<i32>(t107.y);
    r15i.z = bitcast<i32>(t107.z);
    // 203: add r16.xyz, -r15.xyzx, cb4[4].xyzx
    let t108 = (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))) + m.ext[4].xyz;
    r16i.x = bitcast<i32>(t108.x);
    r16i.y = bitcast<i32>(t108.y);
    r16i.z = bitcast<i32>(t108.z);
    // 204: mad r14.xyw, r14.y, r16.xyxz, r15.xyxz
    let t109 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r14i.x = bitcast<i32>(t109.x);
    r14i.y = bitcast<i32>(t109.y);
    r14i.w = bitcast<i32>(t109.z);
    // 205: add r15.xyz, -r14.xywx, cb4[3].xyzx
    let t110 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + m.ext[3].xyz;
    r15i.x = bitcast<i32>(t110.x);
    r15i.y = bitcast<i32>(t110.y);
    r15i.z = bitcast<i32>(t110.z);
    // 206: mad r14.xyz, r14.z, r15.xyzx, r14.xywx
    let t111 = r14.zzz * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t111.x);
    r14i.y = bitcast<i32>(t111.y);
    r14.z = t111.z;
    // 207: mul r4.yw, r7.y, cb0[65].xxxy
    let t112 = r7.yy * ac_view_col(1).xy;
    r4i.y = bitcast<i32>(t112.x);
    r4.w = t112.y;
    // 208: mad r4.yw, cb0[64].xxxy, r7.x, r4.yyyw
    let t113 = ac_view_col(0).xy * r7.xx + vec2<f32>(bitcast<f32>(r4i.y), r4.w);
    r4i.y = bitcast<i32>(t113.x);
    r4.w = t113.y;
    // 209: mad r4.yw, cb0[66].xxxy, r7.z, r4.yyyw
    let t114 = ac_view_col(2).xy * r7.zz + vec2<f32>(bitcast<f32>(r4i.y), r4.w);
    r4i.y = bitcast<i32>(t114.x);
    r4.w = t114.y;
    // 210: mad r4.yw, r4.yyyw, l(0.00000000e+00, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), l(0.00000000e+00, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01)
    let t115 = vec2<f32>(bitcast<f32>(r4i.y), r4.w) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r4i.y = bitcast<i32>(t115.x);
    r4.w = t115.y;
    // 211: sample_indexable(texture2d) r15.xyzw, r4.ywyy, t6.xyzw, s9
    let t116 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r4i.y), r4.w), vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t116.x);
    r15i.y = bitcast<i32>(t116.y);
    r15i.z = bitcast<i32>(t116.z);
    r15i.w = bitcast<i32>(t116.w);
    // 212: ne r1.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[22].x
    r1i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[22].x);
    // 213: mul r14.xyz, r13.xyzx, r14.xyzx
    let t117 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z);
    r14i.x = bitcast<i32>(t117.x);
    r14i.y = bitcast<i32>(t117.y);
    r14.z = t117.z;
    // 214: movc r13.xyz, r1.w, r14.xyzx, r13.xyzx
    let t118 = select(vec3<i32>(r13i.x, r13i.y, bitcast<i32>(r13.z)), vec3<i32>(r14i.x, r14i.y, bitcast<i32>(r14.z)), (r1i.www != vec3<i32>(0i)));
    r13i.x = t118.x;
    r13i.y = t118.y;
    r13.z = bitcast<f32>(t118.z);
    // 215: sample_indexable(texture2d) r14.xyz, r5.xyxx, t7.xyzw, s10
    let t119 = ac_sample(over4_tex, 8u, r5.xy, vec4<f32>(1.0)).xyz;
    r14i.x = bitcast<i32>(t119.x);
    r14i.y = bitcast<i32>(t119.y);
    r14.z = t119.z;
    // 216: mul r5.zw, r14.xxxy, cb4[22].zzzw
    let t120 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * m.ext[22].zw;
    r5.z = t120.x;
    r5i.w = bitcast<i32>(t120.y);
    // 217: mul_sat r1.w, r15.w, r5.z
    let t121 = saturate(bitcast<f32>(r15i.w) * r5.z);
    r1i.w = bitcast<i32>(t121);
    // 218: lt r14.xyw, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), r15.xyxz
    let t122 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r14i.x = t122.x;
    r14i.y = t122.y;
    r14i.w = t122.z;
    // 219: mad r16.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xyzx
    let t123 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r16i.x = bitcast<i32>(t123.x);
    r16i.y = bitcast<i32>(t123.y);
    r16i.z = bitcast<i32>(t123.z);
    // 220: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t124 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t124.x);
    r16i.y = bitcast<i32>(t124.y);
    r16i.z = bitcast<i32>(t124.z);
    // 221: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t125 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t125.x);
    r15i.y = bitcast<i32>(t125.y);
    r15i.z = bitcast<i32>(t125.z);
    // 222: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xyzx
    let t126 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r15i.x = bitcast<i32>(t126.x);
    r15i.y = bitcast<i32>(t126.y);
    r15i.z = bitcast<i32>(t126.z);
    // 223: movc r14.xyw, r14.xyxw, r16.xyxz, r15.xyxz
    let t127 = select(r15i.xyz, r16i.xyz, (r14i.xyw != vec3<i32>(0i)));
    r14i.x = t127.x;
    r14i.y = t127.y;
    r14i.w = t127.z;
    // 224: add r14.xyw, -r13.xyxz, r14.xyxw
    let t128 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t128.x);
    r14i.y = bitcast<i32>(t128.y);
    r14i.w = bitcast<i32>(t128.z);
    // 225: mad_sat r14.xyw, r1.w, r14.xyxw, r13.xyxz
    let t129 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r14i.x = bitcast<i32>(t129.x);
    r14i.y = bitcast<i32>(t129.y);
    r14i.w = bitcast<i32>(t129.z);
    // 226: sample_indexable(texture2d) r15.xyzw, r4.ywyy, t8.xyzw, s8
    let t130 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r4i.y), r4.w), vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t130.x);
    r15i.y = bitcast<i32>(t130.y);
    r15i.z = bitcast<i32>(t130.z);
    r15i.w = bitcast<i32>(t130.w);
    // 227: mul_sat r1.w, r5.w, r15.w
    let t131 = saturate(bitcast<f32>(r5i.w) * bitcast<f32>(r15i.w));
    r1i.w = bitcast<i32>(t131);
    // 228: lt r16.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r15.xyzx
    let t132 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = t132.x;
    r16i.y = t132.y;
    r16i.z = t132.z;
    // 229: mad r17.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t133 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r17i.x = bitcast<i32>(t133.x);
    r17i.y = bitcast<i32>(t133.y);
    r17i.z = bitcast<i32>(t133.z);
    // 230: add r17.xyz, r17.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t134 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t134.x);
    r17i.y = bitcast<i32>(t134.y);
    r17i.z = bitcast<i32>(t134.z);
    // 231: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t135 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t135.x);
    r15i.y = bitcast<i32>(t135.y);
    r15i.z = bitcast<i32>(t135.z);
    // 232: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t136 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r15i.x = bitcast<i32>(t136.x);
    r15i.y = bitcast<i32>(t136.y);
    r15i.z = bitcast<i32>(t136.z);
    // 233: movc r15.xyz, r16.xyzx, r17.xyzx, r15.xyzx
    let t137 = select(r15i.xyz, r17i.xyz, (r16i.xyz != vec3<i32>(0i)));
    r15i.x = t137.x;
    r15i.y = t137.y;
    r15i.z = t137.z;
    // 234: add r15.xyz, -r14.xywx, r15.xyzx
    let t138 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t138.x);
    r15i.y = bitcast<i32>(t138.y);
    r15i.z = bitcast<i32>(t138.z);
    // 235: mad_sat r14.xyw, r1.w, r15.xyxz, r14.xyxw
    let t139 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)));
    r14i.x = bitcast<i32>(t139.x);
    r14i.y = bitcast<i32>(t139.y);
    r14i.w = bitcast<i32>(t139.z);
    // 236: sample_indexable(texture2d) r15.xyzw, r4.ywyy, t9.xyzw, s7
    let t140 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r4i.y), r4.w), vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t140.x);
    r15i.y = bitcast<i32>(t140.y);
    r15i.z = bitcast<i32>(t140.z);
    r15i.w = bitcast<i32>(t140.w);
    // 237: mul r1.w, r14.z, cb4[18].w
    let t141 = r14.z * m.ext[18].w;
    r1i.w = bitcast<i32>(t141);
    // 238: mul_sat r1.w, r15.w, r1.w
    let t142 = saturate(bitcast<f32>(r15i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t142);
    // 239: lt r16.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r15.xyzx
    let t143 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = t143.x;
    r16i.y = t143.y;
    r16i.z = t143.z;
    // 240: mad r17.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t144 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r17i.x = bitcast<i32>(t144.x);
    r17i.y = bitcast<i32>(t144.y);
    r17i.z = bitcast<i32>(t144.z);
    // 241: add r17.xyz, r17.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t145 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t145.x);
    r17i.y = bitcast<i32>(t145.y);
    r17i.z = bitcast<i32>(t145.z);
    // 242: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t146 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t146.x);
    r15i.y = bitcast<i32>(t146.y);
    r15i.z = bitcast<i32>(t146.z);
    // 243: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t147 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r15i.x = bitcast<i32>(t147.x);
    r15i.y = bitcast<i32>(t147.y);
    r15i.z = bitcast<i32>(t147.z);
    // 244: movc r15.xyz, r16.xyzx, r17.xyzx, r15.xyzx
    let t148 = select(r15i.xyz, r17i.xyz, (r16i.xyz != vec3<i32>(0i)));
    r15i.x = t148.x;
    r15i.y = t148.y;
    r15i.z = t148.z;
    // 245: add r15.xyz, -r14.xywx, r15.xyzx
    let t149 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t149.x);
    r15i.y = bitcast<i32>(t149.y);
    r15i.z = bitcast<i32>(t149.z);
    // 246: mad_sat r14.xyz, r1.w, r15.xyzx, r14.xywx
    let t150 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)));
    r14i.x = bitcast<i32>(t150.x);
    r14i.y = bitcast<i32>(t150.y);
    r14.z = t150.z;
    // 247: add r14.xyz, -r13.xyzx, r14.xyzx
    let t151 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z);
    r14i.x = bitcast<i32>(t151.x);
    r14i.y = bitcast<i32>(t151.y);
    r14.z = t151.z;
    // 248: mad r13.xyz, cb4[23].y, r14.xyzx, r13.xyzx
    let t152 = m.ext[23].yyy * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t152.x);
    r13i.y = bitcast<i32>(t152.y);
    r13.z = t152.z;
    // 249: sample_indexable(texture2d) r4.yw, r5.xyxx, t10.yxwz, s11
    let t153 = ac_sample(line_tex, 3u, r5.xy, vec4<f32>(0.0)).xz;
    r4i.y = bitcast<i32>(t153.x);
    r4.w = t153.y;
    // 250: mul r1.w, r4.y, cb4[2].w
    let t154 = bitcast<f32>(r4i.y) * m.ext[2].w;
    r1i.w = bitcast<i32>(t154);
    // 251: add r14.xyz, -r13.xyzx, cb4[2].xyzx
    let t155 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z)) + m.ext[2].xyz;
    r14i.x = bitcast<i32>(t155.x);
    r14i.y = bitcast<i32>(t155.y);
    r14.z = t155.z;
    // 252: mad r13.xyz, r1.w, r14.xyzx, r13.xyzx
    let t156 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t156.x);
    r13i.y = bitcast<i32>(t156.y);
    r13.z = t156.z;
    // 253: mad r14.xyz, r2.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t157 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r14i.x = bitcast<i32>(t157.x);
    r14i.y = bitcast<i32>(t157.y);
    r14.z = t157.z;
    // 254: dp3 r8.x, r8.xyzx, r6.xyzx
    r8.x = dot(r8.xyz, r6.xyz);
    // 255: dp3 r8.y, r10.xyzx, r6.xyzx
    r8.y = dot(r10.xyz, r6.xyz);
    // 256: dp3 r8.z, r11.xyzx, r6.xyzx
    r8.z = dot(r11.xyz, r6.xyz);
    // 257: dp3 r1.w, r8.xyzx, r1.xyzx
    let t158 = dot(r8.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t158);
    // 258: add r1.w, -r1.w, l(1.00000000e+00)
    let t159 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t159);
    // 259: max r3.w, r1.w, l(9.99999975e-05)
    let t160 = max(bitcast<f32>(r1i.w), 0.0001);
    r3i.w = bitcast<i32>(t160);
    // 260: mul r4.y, r3.w, r3.w
    let t161 = bitcast<f32>(r3i.w) * bitcast<f32>(r3i.w);
    r4i.y = bitcast<i32>(t161);
    // 261: mul r3.w, r3.w, r4.y
    let t162 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.y);
    r3i.w = bitcast<i32>(t162);
    // 262: mad r3.w, r3.w, l(1.20000000e+01), l(3.00000012e-01)
    let t163 = bitcast<f32>(r3i.w) * 12.0 + 0.3;
    r3i.w = bitcast<i32>(t163);
    // 263: mul r6.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r6 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 264: round_ni r8.xyzw, r6.xyzw
    r8 = floor(r6.xyzw);
    // 265: frc r6.xyzw, r6.xyzw
    r6 = fract(r6.xyzw);
    // 266: mul r10.xyzw, r6.xyzw, r6.xyzw
    r10 = r6.xyzw * r6.xyzw;
    // 267: mad r6.xyzw, -r6.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r6 = (-r6.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 268: mul r11.xyzw, r6.xyzw, r10.xyzw
    let t164 = r6.xyzw * r10.xyzw;
    r11.x = t164.x;
    r11.y = t164.y;
    r11.z = t164.z;
    r11i.w = bitcast<i32>(t164.w);
    // 269: add r15.xyzw, r8.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t165 = r8.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r15i.x = bitcast<i32>(t165.x);
    r15i.y = bitcast<i32>(t165.y);
    r15i.z = bitcast<i32>(t165.z);
    r15i.w = bitcast<i32>(t165.w);
    // 270: add r16.xyzw, r8.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t166 = r8.xyzw + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    r16i.x = bitcast<i32>(t166.x);
    r16i.y = bitcast<i32>(t166.y);
    r16i.z = bitcast<i32>(t166.z);
    r16i.w = bitcast<i32>(t166.w);
    // 271: dp2 r4.y, r8.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t167 = dot(r8.xy, vec2<f32>(12.9898, 78.233));
    r4i.y = bitcast<i32>(t167);
    // 272: sincos r4.y, null, r4.y
    let sc272_sin = sin(bitcast<f32>(r4i.y));
    let t168 = sc272_sin;
    r4i.y = bitcast<i32>(t168);
    // 273: mul r4.y, r4.y, l(4.37585469e+04)
    let t169 = bitcast<f32>(r4i.y) * 43758.547;
    r4i.y = bitcast<i32>(t169);
    // 274: frc r4.y, r4.y
    let t170 = fract(bitcast<f32>(r4i.y));
    r4i.y = bitcast<i32>(t170);
    // 275: dp2 r5.z, r15.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.z = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(12.9898, 78.233));
    // 276: sincos r5.z, null, r5.z
    let sc276_sin = sin(r5.z);
    r5.z = sc276_sin;
    // 277: mul r5.z, r5.z, l(4.37585469e+04)
    r5.z = r5.z * 43758.547;
    // 278: dp2 r5.w, r15.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t171 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t171);
    // 279: sincos r5.w, null, r5.w
    let sc279_sin = sin(bitcast<f32>(r5i.w));
    let t172 = sc279_sin;
    r5i.w = bitcast<i32>(t172);
    // 280: mul r5.w, r5.w, l(4.37585469e+04)
    let t173 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t173);
    // 281: frc r5.zw, r5.zzzw
    let t174 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t174.x;
    r5i.w = bitcast<i32>(t174.y);
    // 282: dp2 r8.x, r16.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r8.x = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(12.9898, 78.233));
    // 283: sincos r8.x, null, r8.x
    let sc283_sin = sin(r8.x);
    r8.x = sc283_sin;
    // 284: mul r8.x, r8.x, l(4.37585469e+04)
    r8.x = r8.x * 43758.547;
    // 285: frc r8.x, r8.x
    r8.x = fract(r8.x);
    // 286: mad r6.xyzw, -r10.xyzw, r6.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r6 = (-r10.xyzw) * r6.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 287: mul r5.z, r5.z, r11.x
    r5.z = r5.z * r11.x;
    // 288: mad r4.y, r6.x, r4.y, r5.z
    let t175 = r6.x * bitcast<f32>(r4i.y) + r5.z;
    r4i.y = bitcast<i32>(t175);
    // 289: mul r5.z, r8.x, r11.x
    r5.z = r8.x * r11.x;
    // 290: mad r5.z, r6.x, r5.w, r5.z
    r5.z = r6.x * bitcast<f32>(r5i.w) + r5.z;
    // 291: mul r5.z, r5.z, r11.y
    r5.z = r5.z * r11.y;
    // 292: mad r4.y, r6.y, r4.y, r5.z
    let t176 = r6.y * bitcast<f32>(r4i.y) + r5.z;
    r4i.y = bitcast<i32>(t176);
    // 293: add r10.xyzw, r8.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r10 = r8.zwzw + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    // 294: dp2 r5.z, r8.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.z = dot(r8.zw, vec2<f32>(12.9898, 78.233));
    // 295: sincos r5.z, null, r5.z
    let sc295_sin = sin(r5.z);
    r5.z = sc295_sin;
    // 296: mul r5.z, r5.z, l(4.37585469e+04)
    r5.z = r5.z * 43758.547;
    // 297: dp2 r5.w, r16.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t177 = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t177);
    // 298: sincos r5.w, null, r5.w
    let sc298_sin = sin(bitcast<f32>(r5i.w));
    let t178 = sc298_sin;
    r5i.w = bitcast<i32>(t178);
    // 299: mul r5.w, r5.w, l(4.37585469e+04)
    let t179 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t179);
    // 300: frc r5.zw, r5.zzzw
    let t180 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t180.x;
    r5i.w = bitcast<i32>(t180.y);
    // 301: dp2 r6.x, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.x = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 302: sincos r6.x, null, r6.x
    let sc302_sin = sin(r6.x);
    r6.x = sc302_sin;
    // 303: mul r6.x, r6.x, l(4.37585469e+04)
    r6.x = r6.x * 43758.547;
    // 304: dp2 r6.y, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.y = dot(r10.zw, vec2<f32>(12.9898, 78.233));
    // 305: sincos r6.y, null, r6.y
    let sc305_sin = sin(r6.y);
    r6.y = sc305_sin;
    // 306: mul r6.y, r6.y, l(4.37585469e+04)
    r6.y = r6.y * 43758.547;
    // 307: frc r6.xy, r6.xyxx
    let t181 = fract(r6.xy);
    r6.x = t181.x;
    r6.y = t181.y;
    // 308: mul r5.w, r5.w, r11.z
    let t182 = bitcast<f32>(r5i.w) * r11.z;
    r5i.w = bitcast<i32>(t182);
    // 309: mad r5.z, r6.z, r5.z, r5.w
    r5.z = r6.z * r5.z + bitcast<f32>(r5i.w);
    // 310: mul r5.w, r6.y, r11.z
    let t183 = r6.y * r11.z;
    r5i.w = bitcast<i32>(t183);
    // 311: mad r5.w, r6.z, r6.x, r5.w
    let t184 = r6.z * r6.x + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t184);
    // 312: mul r5.w, r5.w, r11.w
    let t185 = bitcast<f32>(r5i.w) * bitcast<f32>(r11i.w);
    r5i.w = bitcast<i32>(t185);
    // 313: mad r5.z, r6.w, r5.z, r5.w
    r5.z = r6.w * r5.z + bitcast<f32>(r5i.w);
    // 314: mul r5.z, r5.z, l(2.50000000e-01)
    r5.z = r5.z * 0.25;
    // 315: mad r4.y, r4.y, l(1.25000000e-01), r5.z
    let t186 = bitcast<f32>(r4i.y) * 0.125 + r5.z;
    r4i.y = bitcast<i32>(t186);
    // 316: mul r5.zw, v5.xxxy, l(0.00000000e+00, 0.00000000e+00, 3.20000000e+01, 3.20000000e+01)
    let t187 = v5.xy * vec2<f32>(32.0, 32.0);
    r5.z = t187.x;
    r5i.w = bitcast<i32>(t187.y);
    // 317: round_ni r6.xy, r5.zwzz
    let t188 = floor(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r6.x = t188.x;
    r6.y = t188.y;
    // 318: frc r5.zw, r5.zzzw
    let t189 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t189.x;
    r5i.w = bitcast<i32>(t189.y);
    // 319: mul r6.zw, r5.zzzw, r5.zzzw
    let t190 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * vec2<f32>(r5.z, bitcast<f32>(r5i.w));
    r6.z = t190.x;
    r6.w = t190.y;
    // 320: mad r5.zw, -r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t191 = (-vec2<f32>(r5.z, bitcast<f32>(r5i.w))) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r5.z = t191.x;
    r5i.w = bitcast<i32>(t191.y);
    // 321: mul r8.xy, r5.zwzz, r6.zwzz
    let t192 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * r6.zw;
    r8.x = t192.x;
    r8.y = t192.y;
    // 322: add r10.xyzw, r6.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    r10 = r6.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    // 323: add r8.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t193 = r6.xy + vec2<f32>(1.0, 1.0);
    r8.z = t193.x;
    r8.w = t193.y;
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
    let t194 = fract(r6.xy);
    r6.x = t194.x;
    r6.y = t194.y;
    // 331: dp2 r9.w, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r9.w = dot(r10.zw, vec2<f32>(12.9898, 78.233));
    // 332: sincos r9.w, null, r9.w
    let sc332_sin = sin(r9.w);
    r9.w = sc332_sin;
    // 333: mul r9.w, r9.w, l(4.37585469e+04)
    r9.w = r9.w * 43758.547;
    // 334: frc r9.w, r9.w
    r9.w = fract(r9.w);
    // 335: dp2 r8.z, r8.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r8.z = dot(r8.zw, vec2<f32>(12.9898, 78.233));
    // 336: sincos r8.z, null, r8.z
    let sc336_sin = sin(r8.z);
    r8.z = sc336_sin;
    // 337: mul r8.z, r8.z, l(4.37585469e+04)
    r8.z = r8.z * 43758.547;
    // 338: frc r8.z, r8.z
    r8.z = fract(r8.z);
    // 339: mad r5.zw, -r6.zzzw, r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t195 = (-r6.zw) * vec2<f32>(r5.z, bitcast<f32>(r5i.w)) + vec2<f32>(1.0, 1.0);
    r5.z = t195.x;
    r5i.w = bitcast<i32>(t195.y);
    // 340: mul r6.y, r6.y, r8.x
    r6.y = r6.y * r8.x;
    // 341: mad r6.x, r5.z, r6.x, r6.y
    r6.x = r5.z * r6.x + r6.y;
    // 342: mul r6.y, r8.z, r8.x
    r6.y = r8.z * r8.x;
    // 343: mad r5.z, r5.z, r9.w, r6.y
    r5.z = r5.z * r9.w + r6.y;
    // 344: mul r5.z, r5.z, r8.y
    r5.z = r5.z * r8.y;
    // 345: mad r5.z, r5.w, r6.x, r5.z
    r5.z = bitcast<f32>(r5i.w) * r6.x + r5.z;
    // 346: mad r4.y, r5.z, l(5.00000000e-01), r4.y
    let t196 = r5.z * 0.5 + bitcast<f32>(r4i.y);
    r4i.y = bitcast<i32>(t196);
    // 347: min r3.w, r3.w, l(1.00000000e+00)
    let t197 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t197);
    // 348: mul r4.y, r4.y, l(7.50000000e-01)
    let t198 = bitcast<f32>(r4i.y) * 0.75;
    r4i.y = bitcast<i32>(t198);
    // 349: max r3.w, r3.w, r4.y
    let t199 = max(bitcast<f32>(r3i.w), bitcast<f32>(r4i.y));
    r3i.w = bitcast<i32>(t199);
    // 350: add r6.xyz, -r13.xyzx, r14.xyzx
    let t200 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z);
    r6.x = t200.x;
    r6.y = t200.y;
    r6.z = t200.z;
    // 351: mad r6.xyz, r3.w, r6.xyzx, r13.xyzx
    let t201 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r6.x = t201.x;
    r6.y = t201.y;
    r6.z = t201.z;
    // 352: mul_sat r1.w, r1.w, l(2.40000000e+01)
    let t202 = saturate(bitcast<f32>(r1i.w) * 24.0);
    r1i.w = bitcast<i32>(t202);
    // 353: add r1.w, -r1.w, l(1.00000000e+00)
    let t203 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t203);
    // 354: add_sat r6.xyz, r1.w, r6.xyzx
    let t204 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r6.xyz);
    r6.x = t204.x;
    r6.y = t204.y;
    r6.z = t204.z;
    // 355: add r6.xyz, -r13.xyzx, r6.xyzx
    let t205 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z)) + r6.xyz;
    r6.x = t205.x;
    r6.y = t205.y;
    r6.z = t205.z;
    // 356: mad r6.xyz, r2.w, r6.xyzx, r13.xyzx
    let t206 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r6.x = t206.x;
    r6.y = t206.y;
    r6.z = t206.z;
    // 357: dp3 r1.w, r1.xyzx, r7.xyzx
    let t207 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r7.xyz);
    r1i.w = bitcast<i32>(t207);
    // 358: mul r3.w, cb4[19].x, l(3.00000012e-01)
    let t208 = m.ext[19].x * 0.3;
    r3i.w = bitcast<i32>(t208);
    // 359: max r3.w, r3.w, cb4[21].w
    let t209 = max(bitcast<f32>(r3i.w), m.ext[21].w);
    r3i.w = bitcast<i32>(t209);
    // 360: mad_sat r4.y, r1.w, l(-3.49999994e-01), l(9.49999988e-01)
    let t210 = saturate(bitcast<f32>(r1i.w) * -0.35 + 0.95);
    r4i.y = bitcast<i32>(t210);
    // 361: mad r8.xyz, r6.xyzx, r4.y, -r6.xyzx
    let t211 = r6.xyz * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y)) + (-r6.xyz);
    r8.x = t211.x;
    r8.y = t211.y;
    r8.z = t211.z;
    // 362: mad r6.xyz, r3.w, r8.xyzx, r6.xyzx
    let t212 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r8.xyz + r6.xyz;
    r6.x = t212.x;
    r6.y = t212.y;
    r6.z = t212.z;
    // 363: mad_sat r6.xyz, cb4[21].w, r9.xyzx, r6.xyzx
    let t213 = saturate(m.ext[21].www * r9.xyz + r6.xyz);
    r6.x = t213.x;
    r6.y = t213.y;
    r6.z = t213.z;
    // 364: ge r3.w, r6.y, r6.z
    r3i.w = select(i32(0i), i32(-1i), r6.y >= r6.z);
    // 365: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 366: mov r8.xy, r6.zyzz
    let t214 = r6.zy;
    r8.x = t214.x;
    r8.y = t214.y;
    // 367: mov r8.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t215 = vec2<f32>(-1.0, 0.6666667);
    r8.z = t215.x;
    r8.w = t215.y;
    // 368: add r9.xy, r6.yzyy, -r8.xyxx
    let t216 = r6.yz + (-r8.xy);
    r9.x = t216.x;
    r9.y = t216.y;
    // 369: mov r9.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t217 = vec2<f32>(1.0, -1.0);
    r9.z = t217.x;
    r9.w = t217.y;
    // 370: mad r8.xyzw, r3.w, r9.xyzw, r8.xyzw
    r8 = vec4<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r9.xyzw + r8.xyzw;
    // 371: ge r3.w, r6.x, r8.x
    r3i.w = select(i32(0i), i32(-1i), r6.x >= r8.x);
    // 372: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 373: mov r9.xyz, r8.xywx
    let t218 = r8.xyw;
    r9.x = t218.x;
    r9.y = t218.y;
    r9.z = t218.z;
    // 374: mov r9.w, r6.x
    r9.w = r6.x;
    // 375: mov r8.xyw, r9.wywx
    let t219 = r9.wyx;
    r8.x = t219.x;
    r8.y = t219.y;
    r8.w = t219.z;
    // 376: add r8.xyzw, -r9.xyzw, r8.xyzw
    r8 = (-r9.xyzw) + r8.xyzw;
    // 377: mad r8.xyzw, r3.w, r8.xyzw, r9.xyzw
    r8 = vec4<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r8.xyzw + r9.xyzw;
    // 378: min r3.w, r8.y, r8.w
    let t220 = min(r8.y, r8.w);
    r3i.w = bitcast<i32>(t220);
    // 379: add r3.w, -r3.w, r8.x
    let t221 = (-bitcast<f32>(r3i.w)) + r8.x;
    r3i.w = bitcast<i32>(t221);
    // 380: add r4.y, -r8.y, r8.w
    let t222 = (-r8.y) + r8.w;
    r4i.y = bitcast<i32>(t222);
    // 381: mad r5.z, r3.w, l(6.00000000e+00), l(1.00000001e-10)
    r5.z = bitcast<f32>(r3i.w) * 6.0 + 1.0e-10;
    // 382: div r4.y, r4.y, r5.z
    let t223 = bitcast<f32>(r4i.y) / r5.z;
    r4i.y = bitcast<i32>(t223);
    // 383: add r4.y, r4.y, r8.z
    let t224 = bitcast<f32>(r4i.y) + r8.z;
    r4i.y = bitcast<i32>(t224);
    // 384: add r5.z, r8.x, l(1.00000001e-10)
    r5.z = r8.x + 1.0e-10;
    // 385: div r3.w, r3.w, r5.z
    let t225 = bitcast<f32>(r3i.w) / r5.z;
    r3i.w = bitcast<i32>(t225);
    // 386: mul r5.z, r8.x, l(5.00000000e+01)
    r5.z = r8.x * 50.0;
    // 387: min r5.z, r5.z, l(1.00000000e+00)
    r5.z = min(r5.z, 1.0);
    // 388: mad r5.w, r3.w, l(5.00000000e-01), l(5.00000000e-01)
    let t226 = bitcast<f32>(r3i.w) * 0.5 + 0.5;
    r5i.w = bitcast<i32>(t226);
    // 389: mul r5.z, r5.z, r5.w
    r5.z = r5.z * bitcast<f32>(r5i.w);
    // 390: mad r5.w, r8.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t227 = r8.x * -0.4 + 1.2;
    r5i.w = bitcast<i32>(t227);
    // 391: mul_sat r5.z, r5.w, r5.z
    r5.z = saturate(bitcast<f32>(r5i.w) * r5.z);
    // 392: add r8.xyz, |r4.y|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t228 = abs(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r8.x = t228.x;
    r8.y = t228.y;
    r8.z = t228.z;
    // 393: frc r8.xyz, r8.xyzx
    let t229 = fract(r8.xyz);
    r8.x = t229.x;
    r8.y = t229.y;
    r8.z = t229.z;
    // 394: mad r8.xyz, r8.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t230 = r8.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r8.x = t230.x;
    r8.y = t230.y;
    r8.z = t230.z;
    // 395: add_sat r8.xyz, |r8.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t231 = saturate(abs(r8.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r8.x = t231.x;
    r8.y = t231.y;
    r8.z = t231.z;
    // 396: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t232 = r8.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r8.x = t232.x;
    r8.y = t232.y;
    r8.z = t232.z;
    // 397: mad r8.xyz, r5.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t233 = r5.zzz * r8.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r8.x = t233.x;
    r8.y = t233.y;
    r8.z = t233.z;
    // 398: add_sat r3.w, r3.w, r3.w
    let t234 = saturate(bitcast<f32>(r3i.w) + bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t234);
    // 399: mad r8.xyz, r8.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t235 = r8.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r8.x = t235.x;
    r8.y = t235.y;
    r8.z = t235.z;
    // 400: mad r8.xyz, r3.w, r8.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t236 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r8.xyz + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r8.x = t236.x;
    r8.y = t236.y;
    r8.z = t236.z;
    // 401: dp3 r3.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t237 = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t237);
    // 402: add r9.xyz, -r8.xyzx, r3.w
    let t238 = (-r8.xyz) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r9.x = t238.x;
    r9.y = t238.y;
    r9.z = t238.z;
    // 403: mad r9.xyz, r9.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t239 = r9.xyz * vec3<f32>(-0.5, -0.5, -0.5) + r8.xyz;
    r9.x = t239.x;
    r9.y = t239.y;
    r9.z = t239.z;
    // 404: add r10.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t240 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r10.x = t240.x;
    r10.y = t240.y;
    r10.z = t240.z;
    // 405: dp3 r3.w, r10.xyzx, r10.xyzx
    let t241 = dot(r10.xyz, r10.xyz);
    r3i.w = bitcast<i32>(t241);
    // 406: rsq r3.w, r3.w
    let t242 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t242);
    // 407: mul r10.xyz, r3.w, r10.xyzx
    let t243 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r10.xyz;
    r10.x = t243.x;
    r10.y = t243.y;
    r10.z = t243.z;
    // 408: dp3 r3.w, r10.xyzx, r7.xyzx
    let t244 = dot(r10.xyz, r7.xyz);
    r3i.w = bitcast<i32>(t244);
    // 409: add r3.w, r3.w, l(1.00000000e+00)
    let t245 = bitcast<f32>(r3i.w) + 1.0;
    r3i.w = bitcast<i32>(t245);
    // 410: mad_sat r10.y, r3.w, l(-5.00000000e-01), l(1.00000000e+00)
    r10.y = saturate(bitcast<f32>(r3i.w) * -0.5 + 1.0);
    // 411: mul r3.w, r10.y, l(5.00000000e-01)
    let t246 = r10.y * 0.5;
    r3i.w = bitcast<i32>(t246);
    // 412: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t247 = r9.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r9.x = t247.x;
    r9.y = t247.y;
    r9.z = t247.z;
    // 413: mad r9.xyz, r3.w, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t248 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r9.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r9.x = t248.x;
    r9.y = t248.y;
    r9.z = t248.z;
    // 414: mul r9.xyz, r6.xyzx, r9.xyzx
    let t249 = r6.xyz * r9.xyz;
    r9.x = t249.x;
    r9.y = t249.y;
    r9.z = t249.z;
    // 415: mad r11.xyz, r9.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t250 = r9.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r11.x = t250.x;
    r11.y = t250.y;
    r11.z = t250.z;
    // 416: add r3.w, r11.y, r11.x
    let t251 = r11.y + r11.x;
    r3i.w = bitcast<i32>(t251);
    // 417: add r3.w, r11.z, r3.w
    let t252 = r11.z + bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t252);
    // 418: mad r13.xyz, r3.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t253 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r13i.x = bitcast<i32>(t253.x);
    r13i.y = bitcast<i32>(t253.y);
    r13.z = t253.z;
    // 419: mad r3.w, r13.x, l(7.50000000e-01), l(1.00000000e+00)
    let t254 = bitcast<f32>(r13i.x) * 0.75 + 1.0;
    r3i.w = bitcast<i32>(t254);
    // 420: and r4.y, v10.x, l(1065353216)
    r4i.y = select(0i, -1i, front) & 1065353216i;
    // 421: mul r14.xyz, r4.y, v7.xyzx
    let t255 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y)) * v7.xyz;
    r14i.x = bitcast<i32>(t255.x);
    r14i.y = bitcast<i32>(t255.y);
    r14.z = t255.z;
    // 422: dp3 r5.z, r14.xyzx, r14.xyzx
    r5.z = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z));
    // 423: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 424: mul r14.xzw, r5.z, r14.xxyz
    let t256 = r5.zzz * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z);
    r14i.x = bitcast<i32>(t256.x);
    r14.z = t256.y;
    r14i.w = bitcast<i32>(t256.z);
    // 425: dp3 r5.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t257 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r5i.w = bitcast<i32>(t257);
    // 426: mul_sat r5.w, r5.w, l(1.00000000e+01)
    let t258 = saturate(bitcast<f32>(r5i.w) * 10.0);
    r5i.w = bitcast<i32>(t258);
    // 427: mad r6.w, r5.w, l(-2.00000000e+00), l(3.00000000e+00)
    r6.w = bitcast<f32>(r5i.w) * -2.0 + 3.0;
    // 428: mul r5.w, r5.w, r5.w
    let t259 = bitcast<f32>(r5i.w) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t259);
    // 429: mul r5.w, r5.w, r6.w
    let t260 = bitcast<f32>(r5i.w) * r6.w;
    r5i.w = bitcast<i32>(t260);
    // 430: min r5.w, r5.w, l(1.00000000e+00)
    let t261 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t261);
    // 431: mad r15.xyz, cb0[6].xyzx, r0.w, -r1.xyzx
    let t262 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r15i.x = bitcast<i32>(t262.x);
    r15i.y = bitcast<i32>(t262.y);
    r15i.z = bitcast<i32>(t262.z);
    // 432: mad r15.xyz, r5.w, r15.xyzx, r1.xyzx
    let t263 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r15i.x = bitcast<i32>(t263.x);
    r15i.y = bitcast<i32>(t263.y);
    r15i.z = bitcast<i32>(t263.z);
    // 433: dp3 r0.w, r15.xyzx, r7.xyzx
    let t264 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), r7.xyz);
    r0i.w = bitcast<i32>(t264);
    // 434: mov_sat r5.w, r0.w
    let t265 = saturate(bitcast<f32>(r0i.w));
    r5i.w = bitcast<i32>(t265);
    // 435: max r6.w, cb4[23].z, l(1.00000005e-03)
    r6.w = max(m.ext[23].z, 0.001);
    // 436: min r6.w, r6.w, l(1.00000000e+00)
    r6.w = min(r6.w, 1.0);
    // 437: add r8.w, -r12.x, l(1.00000000e+00)
    r8.w = (-bitcast<f32>(r12i.x)) + 1.0;
    // 438: mul r9.w, r6.w, r8.w
    r9.w = r6.w * r8.w;
    // 439: mul r10.z, r9.w, cb4[10].z
    r10.z = r9.w * m.ext[10].z;
    // 440: mov_sat r10.z, r10.z
    r10.z = saturate(r10.z);
    // 441: add r10.z, -r10.z, l(1.00000000e+00)
    r10.z = (-r10.z) + 1.0;
    // 442: mul r5.w, r5.w, r10.z
    let t266 = bitcast<f32>(r5i.w) * r10.z;
    r5i.w = bitcast<i32>(t266);
    // 443: mul r5.w, r5.w, l(9.52381015e-01)
    let t267 = bitcast<f32>(r5i.w) * 0.952381;
    r5i.w = bitcast<i32>(t267);
    // 444: sample_c_lz_indexable(texture2d) r10.w, v4.xyxx, t14.x, s0, v4.z
    r10.w = ac_shadow;
    // 445: add r11.w, -cb3[27].x, l(1.00000000e+00)
    let t268 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r11i.w = bitcast<i32>(t268);
    // 446: mad r10.w, r10.w, cb3[27].x, r11.w
    r10.w = r10.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r11i.w);
    // 447: ge r11.w, l(0.00000000e+00), v4.z
    r11i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 448: ge r12.x, v4.z, l(1.00000000e+00)
    r12i.x = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 449: or r11.w, r11.w, r12.x
    r11i.w = r11i.w | r12i.x;
    // 450: movc r10.w, r11.w, l(1.00000000e+00), r10.w
    r10.w = select(r10.w, 1.0, (r11i.w != i32(0i)));
    // 451: mul r10.w, r10.w, cb2[11].z
    r10.w = r10.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 452: sample_indexable(texture2d) r5.w, r5.w, t11.xzwy, s12
    let t269 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), 0.0).y;
    r5i.w = bitcast<i32>(t269);
    // 453: div r0.xy, r0.xyxx, v1.w
    let t270 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t270.x);
    r0i.y = bitcast<i32>(t270.y);
    // 454: min r11.w, cb0[11].x, cb2[11].y
    let t271 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r11i.w = bitcast<i32>(t271);
    // 455: ftoi r11.w, r11.w
    r11i.w = i32(bitcast<f32>(r11i.w));
    // 456: add r12.xyw, v2.xyxz, -cb0[20].xyxz
    let t272 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r12i.x = bitcast<i32>(t272.x);
    r12i.y = bitcast<i32>(t272.y);
    r12i.w = bitcast<i32>(t272.z);
    // 457: dp3 r12.x, r12.xywx, r12.xywx
    let t273 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)), vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)));
    r12i.x = bitcast<i32>(t273);
    // 458: mad_sat r12.x, r12.x, cb3[31].x, cb3[31].y
    let t274 = saturate(bitcast<f32>(r12i.x) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r12i.x = bitcast<i32>(t274);
    // 459: mov r15.xyz, l(0, 0, 0, 0)
    let t275 = vec3<i32>(0i, 0i, 0i);
    r15i.x = t275.x;
    r15i.y = t275.y;
    r15i.z = t275.z;
    // 460: mov r12.y, l(0)
    r12i.y = 0i;
    // 461: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 462: uge r12.w, r12.y, r11.w
        r12i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.y) >= bitcast<u32>(r11i.w));
        // 463: breakp_nz r12.w
        if (r12i.w != 0i) { break; }
        // 464: ushr r12.w, r12.y, l(2)
        r12i.w = bitcast<i32>(bitcast<u32>(r12i.y) >> (bitcast<u32>(2i) & u32(31u)));
        // 465: and r13.x, r12.y, l(3)
        r13i.x = r12i.y & 3i;
        // 466: dp4 r12.w, cb2[r12.w + 12].xyzw, icb[r13.x + 0].xyzw
        let t276 = dot(ac_per_draw(r12i.w + 12).xyzw, ac_cloth_glow_icb[r13i.x + 0].xyzw);
        r12i.w = bitcast<i32>(t276);
        // 467: ftoi r12.w, r12.w
        r12i.w = i32(bitcast<f32>(r12i.w));
        // 468: mad r16.xyz, -v2.xyzx, cb1[r12.w + 0].w, cb1[r12.w + 0].xyzx
        let t277 = (-v2.xyz) * ac_add_light(i, r12i.w, 0).www + ac_add_light(i, r12i.w, 0).xyz;
        r16i.x = bitcast<i32>(t277.x);
        r16i.y = bitcast<i32>(t277.y);
        r16i.z = bitcast<i32>(t277.z);
        // 469: dp3 r13.x, r16.xyzx, r16.xyzx
        let t278 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r13i.x = bitcast<i32>(t278);
        // 470: max r13.x, r13.x, l(6.10351563e-05)
        let t279 = max(bitcast<f32>(r13i.x), 6.1035156e-5);
        r13i.x = bitcast<i32>(t279);
        // 471: rsq r15.w, r13.x
        let t280 = inverseSqrt(bitcast<f32>(r13i.x));
        r15i.w = bitcast<i32>(t280);
        // 472: mul r16.xyz, r15.w, r16.xyzx
        let t281 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
        r16i.x = bitcast<i32>(t281.x);
        r16i.y = bitcast<i32>(t281.y);
        r16i.z = bitcast<i32>(t281.z);
        // 473: rcp r15.w, r13.x
        let t282 = 1.0 / bitcast<f32>(r13i.x);
        r15i.w = bitcast<i32>(t282);
        // 474: mul r13.x, r13.x, cb1[r12.w + 512].x
        let t283 = bitcast<f32>(r13i.x) * ac_add_light(i, r12i.w, 512).x;
        r13i.x = bitcast<i32>(t283);
        // 475: mad r13.x, -r13.x, r13.x, l(1.00000000e+00)
        let t284 = (-bitcast<f32>(r13i.x)) * bitcast<f32>(r13i.x) + 1.0;
        r13i.x = bitcast<i32>(t284);
        // 476: max r13.x, r13.x, l(0.00000000e+00)
        let t285 = max(bitcast<f32>(r13i.x), 0.0);
        r13i.x = bitcast<i32>(t285);
        // 477: mul r13.x, r13.x, r13.x
        let t286 = bitcast<f32>(r13i.x) * bitcast<f32>(r13i.x);
        r13i.x = bitcast<i32>(t286);
        // 478: mul r13.x, r13.x, r15.w
        let t287 = bitcast<f32>(r13i.x) * bitcast<f32>(r15i.w);
        r13i.x = bitcast<i32>(t287);
        // 479: dp3 r15.w, cb1[r12.w + 768].xyzx, r16.xyzx
        let t288 = dot(ac_add_light(i, r12i.w, 768).xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r15i.w = bitcast<i32>(t288);
        // 480: mad_sat r15.w, r15.w, cb1[r12.w + 512].z, cb1[r12.w + 512].w
        let t289 = saturate(bitcast<f32>(r15i.w) * ac_add_light(i, r12i.w, 512).z + ac_add_light(i, r12i.w, 512).w);
        r15i.w = bitcast<i32>(t289);
        // 481: mul r15.w, r15.w, r15.w
        let t290 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t290);
        // 482: mul r13.x, r13.x, r15.w
        let t291 = bitcast<f32>(r13i.x) * bitcast<f32>(r15i.w);
        r13i.x = bitcast<i32>(t291);
        // 483: ftoi r15.w, cb3[r12.w + 33].w
        r15i.w = i32(ac_add_shadow(r12i.w, 33).w);
        // 484: ige r16.w, r15.w, l(0)
        r16i.w = select(i32(0i), i32(-1i), r15i.w >= 0i);
        // 485: if_nz r16.w
        if (r16i.w != 0i) {
            // 486: ne r16.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r12.w + 33].z
            r16i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r12i.w, 33).z);
            // 487: if_nz r16.w
            if (r16i.w != 0i) {
                // 488: ge r17.xyz, |r16.zzyz|, |r16.xyxx|
                let t292 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) >= abs(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))));
                r17i.x = t292.x;
                r17i.y = t292.y;
                r17i.z = t292.z;
                // 489: and r16.w, r17.y, r17.x
                r16i.w = r17i.y & r17i.x;
                // 490: lt r17.xyw, -r16.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t293 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t293.x;
                r17i.y = t293.y;
                r17i.w = t293.z;
                // 491: movc r17.xy, r17.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t294 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r17i.x = t294.x;
                r17i.y = t294.y;
                // 492: and r17.w, r17.w, l(1065353216)
                r17i.w = r17i.w & 1065353216i;
                // 493: movc r17.y, r17.z, r17.y, r17.w
                r17i.y = select(r17i.w, r17i.y, (r17i.z != i32(0i)));
                // 494: movc r16.w, r16.w, r17.x, r17.y
                r16i.w = select(r17i.y, r17i.x, (r16i.w != i32(0i)));
                // 495: round_z r17.x, cb3[r12.w + 33].w
                let t295 = trunc(ac_add_shadow(r12i.w, 33).w);
                r17i.x = bitcast<i32>(t295);
                // 496: add r16.w, r16.w, r17.x
                let t296 = bitcast<f32>(r16i.w) + bitcast<f32>(r17i.x);
                r16i.w = bitcast<i32>(t296);
                // 497: ftoi r15.w, r16.w
                r15i.w = i32(bitcast<f32>(r16i.w));
                // 498: endif
            }
            // 499: ishl r15.w, r15.w, l(2)
            r15i.w = r15i.w << (bitcast<u32>(2i) & u32(31u));
            // 500: mul r17.xyzw, v2.y, cb3[r15.w + 290].xyzw
            let t297 = v2.yyyy * ac_add_shadow(r15i.w, 290).xyzw;
            r17i.x = bitcast<i32>(t297.x);
            r17i.y = bitcast<i32>(t297.y);
            r17i.z = bitcast<i32>(t297.z);
            r17i.w = bitcast<i32>(t297.w);
            // 501: mad r17.xyzw, cb3[r15.w + 289].xyzw, v2.x, r17.xyzw
            let t298 = ac_add_shadow(r15i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t298.x);
            r17i.y = bitcast<i32>(t298.y);
            r17i.z = bitcast<i32>(t298.z);
            r17i.w = bitcast<i32>(t298.w);
            // 502: mad r17.xyzw, cb3[r15.w + 291].xyzw, v2.z, r17.xyzw
            let t299 = ac_add_shadow(r15i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t299.x);
            r17i.y = bitcast<i32>(t299.y);
            r17i.z = bitcast<i32>(t299.z);
            r17i.w = bitcast<i32>(t299.w);
            // 503: add r17.xyzw, r17.xyzw, cb3[r15.w + 292].xyzw
            let t300 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + ac_add_shadow(r15i.w, 292).xyzw;
            r17i.x = bitcast<i32>(t300.x);
            r17i.y = bitcast<i32>(t300.y);
            r17i.z = bitcast<i32>(t300.z);
            r17i.w = bitcast<i32>(t300.w);
            // 504: div r17.xyz, r17.xyzx, r17.w
            let t301 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) / vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t301.x);
            r17i.y = bitcast<i32>(t301.y);
            r17i.z = bitcast<i32>(t301.z);
            // 505: sample_c_lz_indexable(texture2d) r15.w, r17.xyxx, t15.x, s0, r17.z
            let t302 = 1.0;
            r15i.w = bitcast<i32>(t302);
            // 506: add r16.w, l(1.00000000e+00), -cb3[r12.w + 33].x
            let t303 = 1.0 + (-ac_add_shadow(r12i.w, 33).x);
            r16i.w = bitcast<i32>(t303);
            // 507: mad r15.w, r15.w, cb3[r12.w + 33].x, r16.w
            let t304 = bitcast<f32>(r15i.w) * ac_add_shadow(r12i.w, 33).x + bitcast<f32>(r16i.w);
            r15i.w = bitcast<i32>(t304);
            // 508: ge r16.w, l(0.00000000e+00), r17.z
            r16i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r17i.z));
            // 509: ge r17.x, r17.z, l(1.00000000e+00)
            r17i.x = select(i32(0i), i32(-1i), bitcast<f32>(r17i.z) >= 1.0);
            // 510: or r16.w, r16.w, r17.x
            r16i.w = r16i.w | r17i.x;
            // 511: movc r15.w, r16.w, l(1.00000000e+00), r15.w
            r15i.w = select(r15i.w, bitcast<i32>(1.0), (r16i.w != i32(0i)));
            // 512: else
        } else {
            // 513: mov r15.w, l(1.00000000e+00)
            r15i.w = bitcast<i32>(1.0);
            // 514: endif
        }
        // 515: add r16.w, -r15.w, l(1.00000000e+00)
        let t305 = (-bitcast<f32>(r15i.w)) + 1.0;
        r16i.w = bitcast<i32>(t305);
        // 516: mad r15.w, r12.x, r16.w, r15.w
        let t306 = bitcast<f32>(r12i.x) * bitcast<f32>(r16i.w) + bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t306);
        // 517: and r16.w, cb2[10].x, cb1[r12.w + 1280].x
        r16i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r12i.w, 1280).x);
        // 518: mul r13.x, r13.x, r15.w
        let t307 = bitcast<f32>(r13i.x) * bitcast<f32>(r15i.w);
        r13i.x = bitcast<i32>(t307);
        // 519: mul r17.xyz, r13.x, cb1[r12.w + 256].xyzx
        let t308 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * ac_add_light(i, r12i.w, 256).xyz;
        r17i.x = bitcast<i32>(t308.x);
        r17i.y = bitcast<i32>(t308.y);
        r17i.z = bitcast<i32>(t308.z);
        // 520: dp3_sat r12.w, r7.xyzx, r16.xyzx
        let t309 = saturate(dot(r7.xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))));
        r12i.w = bitcast<i32>(t309);
        // 521: mad r16.xyz, r17.xyzx, r12.w, r15.xyzx
        let t310 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r16i.x = bitcast<i32>(t310.x);
        r16i.y = bitcast<i32>(t310.y);
        r16i.z = bitcast<i32>(t310.z);
        // 522: movc r15.xyz, r16.w, r16.xyzx, r15.xyzx
        let t311 = select(r15i.xyz, r16i.xyz, (r16i.www != vec3<i32>(0i)));
        r15i.x = t311.x;
        r15i.y = t311.y;
        r15i.z = t311.z;
        // 523: iadd r12.y, r12.y, l(1)
        r12i.y = r12i.y + 1i;
        // 524: endloop
    }
    // 525: mov r16.xyz, l(0, 0, 0, 0)
    let t312 = vec3<i32>(0i, 0i, 0i);
    r16i.x = t312.x;
    r16i.y = t312.y;
    r16i.z = t312.z;
    // 526: mov r12.y, l(0)
    r12i.y = 0i;
    // 527: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 528: uge r12.w, r12.y, r11.w
        r12i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.y) >= bitcast<u32>(r11i.w));
        // 529: breakp_nz r12.w
        if (r12i.w != 0i) { break; }
        // 530: ushr r12.w, r12.y, l(2)
        r12i.w = bitcast<i32>(bitcast<u32>(r12i.y) >> (bitcast<u32>(2i) & u32(31u)));
        // 531: and r13.x, r12.y, l(3)
        r13i.x = r12i.y & 3i;
        // 532: dp4 r12.w, cb2[r12.w + 12].xyzw, icb[r13.x + 0].xyzw
        let t313 = dot(ac_per_draw(r12i.w + 12).xyzw, ac_cloth_glow_icb[r13i.x + 0].xyzw);
        r12i.w = bitcast<i32>(t313);
        // 533: ftoi r12.w, r12.w
        r12i.w = i32(bitcast<f32>(r12i.w));
        // 534: mad r17.xyz, -v2.xyzx, cb1[r12.w + 0].w, cb1[r12.w + 0].xyzx
        let t314 = (-v2.xyz) * ac_add_light(i, r12i.w, 0).www + ac_add_light(i, r12i.w, 0).xyz;
        r17i.x = bitcast<i32>(t314.x);
        r17i.y = bitcast<i32>(t314.y);
        r17i.z = bitcast<i32>(t314.z);
        // 535: dp3 r13.x, r17.xyzx, r17.xyzx
        let t315 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
        r13i.x = bitcast<i32>(t315);
        // 536: max r13.x, r13.x, l(6.10351563e-05)
        let t316 = max(bitcast<f32>(r13i.x), 6.1035156e-5);
        r13i.x = bitcast<i32>(t316);
        // 537: rsq r15.w, r13.x
        let t317 = inverseSqrt(bitcast<f32>(r13i.x));
        r15i.w = bitcast<i32>(t317);
        // 538: mul r17.xyz, r15.w, r17.xyzx
        let t318 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
        r17i.x = bitcast<i32>(t318.x);
        r17i.y = bitcast<i32>(t318.y);
        r17i.z = bitcast<i32>(t318.z);
        // 539: rcp r15.w, r13.x
        let t319 = 1.0 / bitcast<f32>(r13i.x);
        r15i.w = bitcast<i32>(t319);
        // 540: mul r13.x, r13.x, cb1[r12.w + 512].x
        let t320 = bitcast<f32>(r13i.x) * ac_add_light(i, r12i.w, 512).x;
        r13i.x = bitcast<i32>(t320);
        // 541: mad r13.x, -r13.x, r13.x, l(1.00000000e+00)
        let t321 = (-bitcast<f32>(r13i.x)) * bitcast<f32>(r13i.x) + 1.0;
        r13i.x = bitcast<i32>(t321);
        // 542: max r13.x, r13.x, l(0.00000000e+00)
        let t322 = max(bitcast<f32>(r13i.x), 0.0);
        r13i.x = bitcast<i32>(t322);
        // 543: mul r13.x, r13.x, r13.x
        let t323 = bitcast<f32>(r13i.x) * bitcast<f32>(r13i.x);
        r13i.x = bitcast<i32>(t323);
        // 544: mul r13.x, r13.x, r15.w
        let t324 = bitcast<f32>(r13i.x) * bitcast<f32>(r15i.w);
        r13i.x = bitcast<i32>(t324);
        // 545: dp3 r15.w, cb1[r12.w + 768].xyzx, r17.xyzx
        let t325 = dot(ac_add_light(i, r12i.w, 768).xyz, vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
        r15i.w = bitcast<i32>(t325);
        // 546: mad_sat r15.w, r15.w, cb1[r12.w + 512].z, cb1[r12.w + 512].w
        let t326 = saturate(bitcast<f32>(r15i.w) * ac_add_light(i, r12i.w, 512).z + ac_add_light(i, r12i.w, 512).w);
        r15i.w = bitcast<i32>(t326);
        // 547: mul r15.w, r15.w, r15.w
        let t327 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t327);
        // 548: mul r13.x, r13.x, r15.w
        let t328 = bitcast<f32>(r13i.x) * bitcast<f32>(r15i.w);
        r13i.x = bitcast<i32>(t328);
        // 549: ftoi r15.w, cb3[r12.w + 33].w
        r15i.w = i32(ac_add_shadow(r12i.w, 33).w);
        // 550: ige r16.w, r15.w, l(0)
        r16i.w = select(i32(0i), i32(-1i), r15i.w >= 0i);
        // 551: if_nz r16.w
        if (r16i.w != 0i) {
            // 552: ne r16.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r12.w + 33].z
            r16i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r12i.w, 33).z);
            // 553: if_nz r16.w
            if (r16i.w != 0i) {
                // 554: ge r18.xyz, |r17.zzyz|, |r17.xyxx|
                let t329 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) >= abs(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x))));
                r18i.x = t329.x;
                r18i.y = t329.y;
                r18i.z = t329.z;
                // 555: and r16.w, r18.y, r18.x
                r16i.w = r18i.y & r18i.x;
                // 556: lt r18.xyw, -r17.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t330 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r18i.x = t330.x;
                r18i.y = t330.y;
                r18i.w = t330.z;
                // 557: movc r18.xy, r18.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t331 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r18i.xy != vec2<i32>(0i)));
                r18i.x = t331.x;
                r18i.y = t331.y;
                // 558: and r17.w, r18.w, l(1065353216)
                r17i.w = r18i.w & 1065353216i;
                // 559: movc r17.w, r18.z, r18.y, r17.w
                r17i.w = select(r17i.w, r18i.y, (r18i.z != i32(0i)));
                // 560: movc r16.w, r16.w, r18.x, r17.w
                r16i.w = select(r17i.w, r18i.x, (r16i.w != i32(0i)));
                // 561: round_z r17.w, cb3[r12.w + 33].w
                let t332 = trunc(ac_add_shadow(r12i.w, 33).w);
                r17i.w = bitcast<i32>(t332);
                // 562: add r16.w, r16.w, r17.w
                let t333 = bitcast<f32>(r16i.w) + bitcast<f32>(r17i.w);
                r16i.w = bitcast<i32>(t333);
                // 563: ftoi r15.w, r16.w
                r15i.w = i32(bitcast<f32>(r16i.w));
                // 564: endif
            }
            // 565: ishl r15.w, r15.w, l(2)
            r15i.w = r15i.w << (bitcast<u32>(2i) & u32(31u));
            // 566: mul r18.xyzw, v2.y, cb3[r15.w + 290].xyzw
            let t334 = v2.yyyy * ac_add_shadow(r15i.w, 290).xyzw;
            r18i.x = bitcast<i32>(t334.x);
            r18i.y = bitcast<i32>(t334.y);
            r18i.z = bitcast<i32>(t334.z);
            r18i.w = bitcast<i32>(t334.w);
            // 567: mad r18.xyzw, cb3[r15.w + 289].xyzw, v2.x, r18.xyzw
            let t335 = ac_add_shadow(r15i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t335.x);
            r18i.y = bitcast<i32>(t335.y);
            r18i.z = bitcast<i32>(t335.z);
            r18i.w = bitcast<i32>(t335.w);
            // 568: mad r18.xyzw, cb3[r15.w + 291].xyzw, v2.z, r18.xyzw
            let t336 = ac_add_shadow(r15i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t336.x);
            r18i.y = bitcast<i32>(t336.y);
            r18i.z = bitcast<i32>(t336.z);
            r18i.w = bitcast<i32>(t336.w);
            // 569: add r18.xyzw, r18.xyzw, cb3[r15.w + 292].xyzw
            let t337 = vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + ac_add_shadow(r15i.w, 292).xyzw;
            r18i.x = bitcast<i32>(t337.x);
            r18i.y = bitcast<i32>(t337.y);
            r18i.z = bitcast<i32>(t337.z);
            r18i.w = bitcast<i32>(t337.w);
            // 570: div r18.xyz, r18.xyzx, r18.w
            let t338 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) / vec3<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t338.x);
            r18i.y = bitcast<i32>(t338.y);
            r18i.z = bitcast<i32>(t338.z);
            // 571: sample_c_lz_indexable(texture2d) r15.w, r18.xyxx, t15.x, s0, r18.z
            let t339 = 1.0;
            r15i.w = bitcast<i32>(t339);
            // 572: add r16.w, l(1.00000000e+00), -cb3[r12.w + 33].x
            let t340 = 1.0 + (-ac_add_shadow(r12i.w, 33).x);
            r16i.w = bitcast<i32>(t340);
            // 573: mad r15.w, r15.w, cb3[r12.w + 33].x, r16.w
            let t341 = bitcast<f32>(r15i.w) * ac_add_shadow(r12i.w, 33).x + bitcast<f32>(r16i.w);
            r15i.w = bitcast<i32>(t341);
            // 574: ge r16.w, l(0.00000000e+00), r18.z
            r16i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r18i.z));
            // 575: ge r17.w, r18.z, l(1.00000000e+00)
            r17i.w = select(i32(0i), i32(-1i), bitcast<f32>(r18i.z) >= 1.0);
            // 576: or r16.w, r16.w, r17.w
            r16i.w = r16i.w | r17i.w;
            // 577: movc r15.w, r16.w, l(1.00000000e+00), r15.w
            r15i.w = select(r15i.w, bitcast<i32>(1.0), (r16i.w != i32(0i)));
            // 578: else
        } else {
            // 579: mov r15.w, l(1.00000000e+00)
            r15i.w = bitcast<i32>(1.0);
            // 580: endif
        }
        // 581: add r16.w, -r15.w, l(1.00000000e+00)
        let t342 = (-bitcast<f32>(r15i.w)) + 1.0;
        r16i.w = bitcast<i32>(t342);
        // 582: mad r15.w, r12.x, r16.w, r15.w
        let t343 = bitcast<f32>(r12i.x) * bitcast<f32>(r16i.w) + bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t343);
        // 583: and r16.w, cb2[10].x, cb1[r12.w + 1280].x
        r16i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r12i.w, 1280).x);
        // 584: mul r13.x, r13.x, r15.w
        let t344 = bitcast<f32>(r13i.x) * bitcast<f32>(r15i.w);
        r13i.x = bitcast<i32>(t344);
        // 585: mul r18.xyz, r13.x, cb1[r12.w + 256].xyzx
        let t345 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * ac_add_light(i, r12i.w, 256).xyz;
        r18i.x = bitcast<i32>(t345.x);
        r18i.y = bitcast<i32>(t345.y);
        r18i.z = bitcast<i32>(t345.z);
        // 586: dp3 r12.w, r17.xyzx, r7.xyzx
        let t346 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), r7.xyz);
        r12i.w = bitcast<i32>(t346);
        // 587: mad r12.w, r12.w, l(5.00000000e-01), l(5.00000000e-01)
        let t347 = bitcast<f32>(r12i.w) * 0.5 + 0.5;
        r12i.w = bitcast<i32>(t347);
        // 588: mad r17.xyz, r12.w, r18.xyzx, r16.xyzx
        let t348 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
        r17i.x = bitcast<i32>(t348.x);
        r17i.y = bitcast<i32>(t348.y);
        r17i.z = bitcast<i32>(t348.z);
        // 589: movc r16.xyz, r16.w, r17.xyzx, r16.xyzx
        let t349 = select(r16i.xyz, r17i.xyz, (r16i.www != vec3<i32>(0i)));
        r16i.x = t349.x;
        r16i.y = t349.y;
        r16i.z = t349.z;
        // 590: iadd r12.y, r12.y, l(1)
        r12i.y = r12i.y + 1i;
        // 591: endloop
    }
    // 592: add r12.xyw, -r15.xyxz, r16.xyxz
    let t350 = (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r12i.x = bitcast<i32>(t350.x);
    r12i.y = bitcast<i32>(t350.y);
    r12i.w = bitcast<i32>(t350.z);
    // 593: mad r12.xyw, r12.xyxw, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), r15.xyxz
    let t351 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r12i.x = bitcast<i32>(t351.x);
    r12i.y = bitcast<i32>(t351.y);
    r12i.w = bitcast<i32>(t351.z);
    // 594: log r15.xyz, r12.xywx
    let t352 = log2(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)));
    r15i.x = bitcast<i32>(t352.x);
    r15i.y = bitcast<i32>(t352.y);
    r15i.z = bitcast<i32>(t352.z);
    // 595: mul r15.xyz, r15.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t353 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r15i.x = bitcast<i32>(t353.x);
    r15i.y = bitcast<i32>(t353.y);
    r15i.z = bitcast<i32>(t353.z);
    // 596: max r15.xyz, r15.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t354 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r15i.x = bitcast<i32>(t354.x);
    r15i.y = bitcast<i32>(t354.y);
    r15i.z = bitcast<i32>(t354.z);
    // 597: min r15.xyz, r15.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t355 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.x = bitcast<i32>(t355.x);
    r15i.y = bitcast<i32>(t355.y);
    r15i.z = bitcast<i32>(t355.z);
    // 598: mov_sat r12.xyw, r12.xyxw
    let t356 = saturate(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)));
    r12i.x = bitcast<i32>(t356.x);
    r12i.y = bitcast<i32>(t356.y);
    r12i.w = bitcast<i32>(t356.z);
    // 599: add r12.xyw, r15.xyxz, r12.xyxw
    let t357 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t357.x);
    r12i.y = bitcast<i32>(t357.y);
    r12i.w = bitcast<i32>(t357.z);
    // 600: dp3 r11.w, r12.xywx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t358 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t358);
    // 601: add r13.x, -r5.w, l(1.00000000e+00)
    let t359 = (-bitcast<f32>(r5i.w)) + 1.0;
    r13i.x = bitcast<i32>(t359);
    // 602: mad_sat r13.x, r10.w, r13.x, r11.w
    let t360 = saturate(r10.w * bitcast<f32>(r13i.x) + bitcast<f32>(r11i.w));
    r13i.x = bitcast<i32>(t360);
    // 603: add r15.xy, r13.x, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t361 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) + vec2<f32>(-0.7, -0.3);
    r15i.x = bitcast<i32>(t361.x);
    r15i.y = bitcast<i32>(t361.y);
    // 604: mul_sat r15.xy, r15.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t362 = saturate(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r15i.x = bitcast<i32>(t362.x);
    r15i.y = bitcast<i32>(t362.y);
    // 605: mad r15.zw, r15.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t363 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r15i.z = bitcast<i32>(t363.x);
    r15i.w = bitcast<i32>(t363.y);
    // 606: mul r15.xy, r15.xyxx, r15.xyxx
    let t364 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
    r15i.x = bitcast<i32>(t364.x);
    r15i.y = bitcast<i32>(t364.y);
    // 607: mul r15.xy, r15.xyxx, r15.zwzz
    let t365 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t365.x);
    r15i.y = bitcast<i32>(t365.y);
    // 608: min r15.xy, r15.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t366 = min(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(1.0, 1.0));
    r15i.x = bitcast<i32>(t366.x);
    r15i.y = bitcast<i32>(t366.y);
    // 609: max r15.z, r5.w, r15.x
    let t367 = max(bitcast<f32>(r5i.w), bitcast<f32>(r15i.x));
    r15i.z = bitcast<i32>(t367);
    // 610: mad r16.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t368 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r16i.x = bitcast<i32>(t368.x);
    r16i.y = bitcast<i32>(t368.y);
    r16i.z = bitcast<i32>(t368.z);
    // 611: max r16.xyz, r16.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t369 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r16i.x = bitcast<i32>(t369.x);
    r16i.y = bitcast<i32>(t369.y);
    r16i.z = bitcast<i32>(t369.z);
    // 612: min r16.xyz, r16.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t370 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r16i.x = bitcast<i32>(t370.x);
    r16i.y = bitcast<i32>(t370.y);
    r16i.z = bitcast<i32>(t370.z);
    // 613: add r16.xyz, r1.xyzx, r16.xyzx
    let t371 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t371.x);
    r16i.y = bitcast<i32>(t371.y);
    r16i.z = bitcast<i32>(t371.z);
    // 614: dp3 r15.w, r16.xyzx, r16.xyzx
    let t372 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r15i.w = bitcast<i32>(t372);
    // 615: max r15.w, r15.w, l(1.17549435e-38)
    let t373 = max(bitcast<f32>(r15i.w), 1.1754944e-38);
    r15i.w = bitcast<i32>(t373);
    // 616: rsq r15.w, r15.w
    let t374 = inverseSqrt(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t374);
    // 617: mul r16.xyz, r15.w, r16.xyzx
    let t375 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t375.x);
    r16i.y = bitcast<i32>(t375.y);
    r16i.z = bitcast<i32>(t375.z);
    // 618: dp3 r15.w, r14.xzwx, r16.xyzx
    let t376 = dot(vec3<f32>(bitcast<f32>(r14i.x), r14.z, bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r15i.w = bitcast<i32>(t376);
    // 619: add r16.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t377 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r16i.x = bitcast<i32>(t377.x);
    r16i.y = bitcast<i32>(t377.y);
    r16i.z = bitcast<i32>(t377.z);
    r16i.w = bitcast<i32>(t377.w);
    // 620: dp3 r16.y, r16.yzwy, r16.yzwy
    let t378 = dot(vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
    r16i.y = bitcast<i32>(t378);
    // 621: sqrt r16.y, r16.y
    let t379 = sqrt(bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t379);
    // 622: div_sat r16.x, r16.x, r16.y
    let t380 = saturate(bitcast<f32>(r16i.x) / bitcast<f32>(r16i.y));
    r16i.x = bitcast<i32>(t380);
    // 623: add r16.xz, r16.x, l(-5.00007629e-01, 0.00000000e+00, -7.49996185e-01, 0.00000000e+00)
    let t381 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)) + vec2<f32>(-0.5000076, -0.7499962);
    r16i.x = bitcast<i32>(t381.x);
    r16i.z = bitcast<i32>(t381.y);
    // 624: mul r16.xz, r16.xxzx, l(4.00002337e+00, 0.00000000e+00, 3.99977875e+00, 0.00000000e+00)
    let t382 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z)) * vec2<f32>(4.0000234, 3.9997787);
    r16i.x = bitcast<i32>(t382.x);
    r16i.z = bitcast<i32>(t382.y);
    // 625: mov_sat r16.x, r16.x
    let t383 = saturate(bitcast<f32>(r16i.x));
    r16i.x = bitcast<i32>(t383);
    // 626: mul r16.w, r16.x, l(5.00000000e-01)
    let t384 = bitcast<f32>(r16i.x) * 0.5;
    r16i.w = bitcast<i32>(t384);
    // 627: max r16.z, r16.z, l(0.00000000e+00)
    let t385 = max(bitcast<f32>(r16i.z), 0.0);
    r16i.z = bitcast<i32>(t385);
    // 628: mad r16.x, -r16.x, l(5.00000000e-01), l(1.00000000e+00)
    let t386 = (-bitcast<f32>(r16i.x)) * 0.5 + 1.0;
    r16i.x = bitcast<i32>(t386);
    // 629: mad r16.x, r16.z, r16.x, r16.w
    let t387 = bitcast<f32>(r16i.z) * bitcast<f32>(r16i.x) + bitcast<f32>(r16i.w);
    r16i.x = bitcast<i32>(t387);
    // 630: add r16.w, r16.x, l(5.49999997e-02)
    let t388 = bitcast<f32>(r16i.x) + 0.055;
    r16i.w = bitcast<i32>(t388);
    // 631: mul r16.zw, r16.xxxw, l(0.00000000e+00, 0.00000000e+00, 7.73993805e-02, 9.47867334e-01)
    let t389 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)) * vec2<f32>(0.07739938, 0.94786733);
    r16i.z = bitcast<i32>(t389.x);
    r16i.w = bitcast<i32>(t389.y);
    // 632: log r16.w, r16.w
    let t390 = log2(bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t390);
    // 633: mul r16.w, r16.w, l(2.40000010e+00)
    let t391 = bitcast<f32>(r16i.w) * 2.4;
    r16i.w = bitcast<i32>(t391);
    // 634: exp r16.w, r16.w
    let t392 = exp2(bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t392);
    // 635: ge r16.x, l(4.04499993e-02), r16.x
    r16i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r16i.x));
    // 636: movc r16.x, r16.x, r16.z, r16.w
    r16i.x = select(r16i.w, r16i.z, (r16i.x != i32(0i)));
    // 637: mad r16.z, -r16.x, l(-5.00000000e-01), r15.w
    let t393 = (-bitcast<f32>(r16i.x)) * -0.5 + bitcast<f32>(r15i.w);
    r16i.z = bitcast<i32>(t393);
    // 638: mad r16.w, -r16.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t394 = (-bitcast<f32>(r16i.x)) * -0.5 + 1.0;
    r16i.w = bitcast<i32>(t394);
    // 639: div r16.z, r16.z, r16.w
    let t395 = bitcast<f32>(r16i.z) / bitcast<f32>(r16i.w);
    r16i.z = bitcast<i32>(t395);
    // 640: add r16.w, r16.z, l(2.00000003e-01)
    let t396 = bitcast<f32>(r16i.z) + 0.2;
    r16i.w = bitcast<i32>(t396);
    // 641: mul r16.zw, r16.zzzw, l(0.00000000e+00, 0.00000000e+00, 7.69230783e-01, 7.69230783e-01)
    let t397 = vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec2<f32>(0.7692308, 0.7692308);
    r16i.z = bitcast<i32>(t397.x);
    r16i.w = bitcast<i32>(t397.y);
    // 642: max r17.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t398 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r17i.x = bitcast<i32>(t398.x);
    r17i.y = bitcast<i32>(t398.y);
    r17i.z = bitcast<i32>(t398.z);
    // 643: min r17.xyz, r17.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t399 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r17i.x = bitcast<i32>(t399.x);
    r17i.y = bitcast<i32>(t399.y);
    r17i.z = bitcast<i32>(t399.z);
    // 644: dp3 r17.w, r17.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t400 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r17i.w = bitcast<i32>(t400);
    // 645: ge r18.x, r17.y, r17.z
    r18i.x = select(i32(0i), i32(-1i), bitcast<f32>(r17i.y) >= bitcast<f32>(r17i.z));
    // 646: and r18.x, r18.x, l(1065353216)
    r18i.x = r18i.x & 1065353216i;
    // 647: add r18.yz, -r17.zzyz, r17.yyzy
    let t401 = (-vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r18i.y = bitcast<i32>(t401.x);
    r18i.z = bitcast<i32>(t401.y);
    // 648: mad r18.xy, r18.x, r18.yzyy, r17.zyzz
    let t402 = vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.x)) * vec2<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y));
    r18i.x = bitcast<i32>(t402.x);
    r18i.y = bitcast<i32>(t402.y);
    // 649: ge r18.w, r17.x, r18.x
    r18i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r18i.x));
    // 650: and r18.w, r18.w, l(1065353216)
    r18i.w = r18i.w & 1065353216i;
    // 651: mov r18.z, r17.x
    r18i.z = r17i.x;
    // 652: add r19.xyz, -r18.xyzx, r18.zyxz
    let t403 = (-vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z))) + vec3<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x));
    r19.x = t403.x;
    r19.y = t403.y;
    r19.z = t403.z;
    // 653: mad r18.xyz, r18.w, r19.xyzx, r18.xyzx
    let t404 = vec3<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w)) * r19.xyz + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t404.x);
    r18i.y = bitcast<i32>(t404.y);
    r18i.z = bitcast<i32>(t404.z);
    // 654: min r18.y, r18.y, r18.z
    let t405 = min(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.y = bitcast<i32>(t405);
    // 655: add r18.y, -r18.y, r18.x
    let t406 = (-bitcast<f32>(r18i.y)) + bitcast<f32>(r18i.x);
    r18i.y = bitcast<i32>(t406);
    // 656: add r18.x, r18.x, l(1.00000001e-10)
    let t407 = bitcast<f32>(r18i.x) + 1.0e-10;
    r18i.x = bitcast<i32>(t407);
    // 657: div r18.x, r18.y, r18.x
    let t408 = bitcast<f32>(r18i.y) / bitcast<f32>(r18i.x);
    r18i.x = bitcast<i32>(t408);
    // 658: mad r17.w, r17.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t409 = bitcast<f32>(r17i.w) * -0.3 + 0.3;
    r17i.w = bitcast<i32>(t409);
    // 659: max r0.z, r0.z, l(0.00000000e+00)
    let t410 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t410);
    // 660: max r17.w, r0.z, r17.w
    let t411 = max(bitcast<f32>(r0i.z), bitcast<f32>(r17i.w));
    r17i.w = bitcast<i32>(t411);
    // 661: mul r17.xyz, r17.w, r17.xyzx
    let t412 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t412.x);
    r17i.y = bitcast<i32>(t412.y);
    r17i.z = bitcast<i32>(t412.z);
    // 662: mad r17.w, r18.x, l(2.50000000e-01), l(1.00000000e+00)
    let t413 = bitcast<f32>(r18i.x) * 0.25 + 1.0;
    r17i.w = bitcast<i32>(t413);
    // 663: mul r17.xyz, r17.w, r17.xyzx
    let t414 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t414.x);
    r17i.y = bitcast<i32>(t414.y);
    r17i.z = bitcast<i32>(t414.z);
    // 664: log r18.yzw, r17.xxyz
    let t415 = log2(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r18i.y = bitcast<i32>(t415.x);
    r18i.z = bitcast<i32>(t415.y);
    r18i.w = bitcast<i32>(t415.z);
    // 665: mul r19.xyz, r18.yzwy, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t416 = vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r19.x = t416.x;
    r19.y = t416.y;
    r19.z = t416.z;
    // 666: max r19.xyz, r19.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t417 = max(r19.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r19.x = t417.x;
    r19.y = t417.y;
    r19.z = t417.z;
    // 667: min r19.xyz, r19.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t418 = min(r19.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r19.x = t418.x;
    r19.y = t418.y;
    r19.z = t418.z;
    // 668: mov_sat r17.xyz, r17.xyzx
    let t419 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t419.x);
    r17i.y = bitcast<i32>(t419.y);
    r17i.z = bitcast<i32>(t419.z);
    // 669: add r19.xyz, r19.xyzx, r17.xyzx
    let t420 = r19.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r19.x = t420.x;
    r19.y = t420.y;
    r19.z = t420.z;
    // 670: dp3 r17.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t421 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r17i.w = bitcast<i32>(t421);
    // 671: mad r13.x, r13.x, l(6.99999988e-01), l(3.00000012e-01)
    let t422 = bitcast<f32>(r13i.x) * 0.7 + 0.3;
    r13i.x = bitcast<i32>(t422);
    // 672: mad r17.w, r17.w, l(8.00000012e-01), l(2.00000003e-01)
    let t423 = bitcast<f32>(r17i.w) * 0.8 + 0.2;
    r17i.w = bitcast<i32>(t423);
    // 673: mul r13.x, r13.x, r17.w
    let t424 = bitcast<f32>(r13i.x) * bitcast<f32>(r17i.w);
    r13i.x = bitcast<i32>(t424);
    // 674: min r20.xy, r13.x, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t425 = min(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)), vec2<f32>(1.0, 10.0));
    r20.x = t425.x;
    r20.y = t425.y;
    // 675: sample_indexable(texture2d) r13.x, r16.w, t11.yxzw, s12
    let t426 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)), 0.0).y;
    r13i.x = bitcast<i32>(t426);
    // 676: mad_sat r13.x, r13.x, l(1.20000005e+00), l(-3.00000012e-01)
    let t427 = saturate(bitcast<f32>(r13i.x) * 1.2 + -0.3);
    r13i.x = bitcast<i32>(t427);
    // 677: sample_indexable(texture2d) r16.z, r16.z, t11.xzyw, s12
    let t428 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z)), 0.0).y;
    r16i.z = bitcast<i32>(t428);
    // 678: mov_sat r16.z, r16.z
    let t429 = saturate(bitcast<f32>(r16i.z));
    r16i.z = bitcast<i32>(t429);
    // 679: add r16.w, -r20.x, l(1.00000000e+00)
    let t430 = (-r20.x) + 1.0;
    r16i.w = bitcast<i32>(t430);
    // 680: max r16.w, r15.z, r16.w
    let t431 = max(bitcast<f32>(r15i.z), bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t431);
    // 681: add r16.z, -r13.x, r16.z
    let t432 = (-bitcast<f32>(r13i.x)) + bitcast<f32>(r16i.z);
    r16i.z = bitcast<i32>(t432);
    // 682: mad r13.x, r16.w, r16.z, r13.x
    let t433 = bitcast<f32>(r16i.w) * bitcast<f32>(r16i.z) + bitcast<f32>(r13i.x);
    r13i.x = bitcast<i32>(t433);
    // 683: mul r14.xzw, r14.xxzw, l(1.00000000e+00, 0.00000000e+00, -1.10000002e+00, 1.00000000e+00)
    let t434 = vec3<f32>(bitcast<f32>(r14i.x), r14.z, bitcast<f32>(r14i.w)) * vec3<f32>(1.0, -1.1, 1.0);
    r14i.x = bitcast<i32>(t434.x);
    r14.z = t434.y;
    r14i.w = bitcast<i32>(t434.z);
    // 684: dp3 r14.x, r14.xzwx, r1.xyzx
    let t435 = dot(vec3<f32>(bitcast<f32>(r14i.x), r14.z, bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r14i.x = bitcast<i32>(t435);
    // 685: add r14.zw, r0.w, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t436 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r14.z = t436.x;
    r14i.w = bitcast<i32>(t436.y);
    // 686: add_sat r14.z, r14.z, r14.z
    r14.z = saturate(r14.z + r14.z);
    // 687: mad_sat r6.w, -r8.w, r6.w, l(1.00000000e+00)
    r6.w = saturate((-r8.w) * r6.w + 1.0);
    // 688: mad r5.z, r14.y, r5.z, l(1.00000000e+00)
    r5.z = bitcast<f32>(r14i.y) * r5.z + 1.0;
    // 689: mul_sat r5.z, r5.z, l(5.00000000e-01)
    r5.z = saturate(r5.z * 0.5);
    // 690: add r8.w, -r15.z, l(1.00000000e+00)
    r8.w = (-bitcast<f32>(r15i.z)) + 1.0;
    // 691: max r5.z, r5.z, r8.w
    r5.z = max(r5.z, r8.w);
    // 692: mul r5.z, r13.x, r5.z
    r5.z = bitcast<f32>(r13i.x) * r5.z;
    // 693: add r8.w, r14.x, l(6.00000024e-01)
    r8.w = bitcast<f32>(r14i.x) + 0.6;
    // 694: mad_sat r8.w, r8.w, l(-4.16666651e+00), l(5.00000000e+00)
    r8.w = saturate(r8.w * -4.1666665 + 5.0);
    // 695: mul r5.z, r5.z, r8.w
    r5.z = r5.z * r8.w;
    // 696: mul r5.z, r14.z, r5.z
    r5.z = r14.z * r5.z;
    // 697: mul r8.w, r6.w, r5.z
    r8.w = r6.w * r5.z;
    // 698: mul r3.w, r3.w, r8.w
    let t437 = bitcast<f32>(r3i.w) * r8.w;
    r3i.w = bitcast<i32>(t437);
    // 699: mul r3.w, r5.z, r3.w
    let t438 = r5.z * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t438);
    // 700: mad r21.xyzw, r20.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r21 = r20.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 701: add r5.z, r20.y, l(-1.00000000e+00)
    r5.z = r20.y + -1.0;
    // 702: mul r5.z, r5.z, l(1.11111112e-01)
    r5.z = r5.z * 0.11111111;
    // 703: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 704: add r14.xyz, -r21.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t439 = (-r21.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r14i.x = bitcast<i32>(t439.x);
    r14i.y = bitcast<i32>(t439.y);
    r14.z = t439.z;
    // 705: mad r14.xyz, r5.z, r14.xyzx, r21.xyzx
    let t440 = r5.zzz * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z) + r21.xyz;
    r14i.x = bitcast<i32>(t440.x);
    r14i.y = bitcast<i32>(t440.y);
    r14.z = t440.z;
    // 706: add r14.xyz, r13.y, r14.xyzx
    let t441 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z);
    r14i.x = bitcast<i32>(t441.x);
    r14i.y = bitcast<i32>(t441.y);
    r14.z = t441.z;
    // 707: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t442 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z), vec3<f32>(0.0, 0.0, 0.0));
    r14i.x = bitcast<i32>(t442.x);
    r14i.y = bitcast<i32>(t442.y);
    r14.z = t442.z;
    // 708: mad r20.yzw, v9.xxyz, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 2.50000000e-01), r7.xxyz
    let t443 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r7.xyz;
    r20.y = t443.x;
    r20.z = t443.y;
    r20.w = t443.z;
    // 709: dp3 r5.z, r20.yzwy, r20.yzwy
    r5.z = dot(r20.yzw, r20.yzw);
    // 710: max r5.z, r5.z, l(1.17549435e-38)
    r5.z = max(r5.z, 1.1754944e-38);
    // 711: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 712: mul r20.yzw, r5.z, r20.yyzw
    let t444 = r5.zzz * r20.yzw;
    r20.y = t444.x;
    r20.z = t444.y;
    r20.w = t444.z;
    // 713: dp3 r5.z, r3.xyzx, r20.yzwy
    r5.z = dot(r3.xyz, r20.yzw);
    // 714: add r5.z, r5.z, l(3.00000000e+00)
    r5.z = r5.z + 3.0;
    // 715: mul_sat r5.z, r5.z, l(2.50000000e-01)
    r5.z = saturate(r5.z * 0.25);
    // 716: mad r20.yzw, r19.xxyz, r5.z, -r14.xxyz
    let t445 = r19.xyz * r5.zzz + (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z));
    r20.y = t445.x;
    r20.z = t445.y;
    r20.w = t445.z;
    // 717: mad r20.yzw, r20.x, r20.yyzw, r14.xxyz
    let t446 = r20.xxx * r20.yzw + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z);
    r20.y = t446.x;
    r20.z = t446.y;
    r20.w = t446.z;
    // 718: mad r5.z, r0.w, l(8.00000012e-01), r7.y
    r5.z = bitcast<f32>(r0i.w) * 0.8 + r7.y;
    // 719: mad_sat r5.z, r5.z, l(5.00000000e-01), l(3.00000012e-01)
    r5.z = saturate(r5.z * 0.5 + 0.3);
    // 720: mul r5.z, r10.z, r5.z
    r5.z = r10.z * r5.z;
    // 721: mul_sat r8.w, r9.w, cb4[17].y
    r8.w = saturate(r9.w * m.ext[17].y);
    // 722: mul r5.w, r5.w, cb4[10].x
    let t447 = bitcast<f32>(r5i.w) * m.ext[10].x;
    r5i.w = bitcast<i32>(t447);
    // 723: sample_indexable(texture2d) r5.z, r5.z, t11.xyzw, s12
    r5.z = textureSampleLevel(lamp_tex, ramp_samp, r5.zz, 0.0).z;
    // 724: mul r5.z, r5.z, cb4[10].y
    r5.z = r5.z * m.ext[10].y;
    // 725: max r5.z, r5.z, r5.w
    r5.z = max(r5.z, bitcast<f32>(r5i.w));
    // 726: max r5.w, r9.w, l(0.00000000e+00)
    let t448 = max(r9.w, 0.0);
    r5i.w = bitcast<i32>(t448);
    // 727: mul_sat r5.w, r5.w, cb4[10].w
    let t449 = saturate(bitcast<f32>(r5i.w) * m.ext[10].w);
    r5i.w = bitcast<i32>(t449);
    // 728: max r5.z, r5.w, r5.z
    r5.z = max(bitcast<f32>(r5i.w), r5.z);
    // 729: max r5.z, r8.w, r5.z
    r5.z = max(r8.w, r5.z);
    // 730: add r5.w, r5.z, r15.x
    let t450 = r5.z + bitcast<f32>(r15i.x);
    r5i.w = bitcast<i32>(t450);
    // 731: min r5.w, r5.w, l(1.00000000e+00)
    let t451 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t451);
    // 732: mov_sat r21.xyz, r20.yzwy
    let t452 = saturate(r20.yzw);
    r21.x = t452.x;
    r21.y = t452.y;
    r21.z = t452.z;
    // 733: mad r22.xyz, r21.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t453 = r21.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r22.x = t453.x;
    r22.y = t453.y;
    r22.z = t453.z;
    // 734: dp3 r10.z, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r10.z = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 735: add r23.xyz, -r22.xyzx, r10.z
    let t454 = (-r22.xyz) + r10.zzz;
    r23.x = t454.x;
    r23.y = t454.y;
    r23.z = t454.z;
    // 736: mad r22.xyz, r23.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t455 = r23.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r22.xyz;
    r22.x = t455.x;
    r22.y = t455.y;
    r22.z = t455.z;
    // 737: mad r23.xyz, r21.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t456 = r21.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r23.x = t456.x;
    r23.y = t456.y;
    r23.z = t456.z;
    // 738: dp3 r10.z, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r10.z = dot(r23.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 739: add r24.xyz, -r23.xyzx, r10.z
    let t457 = (-r23.xyz) + r10.zzz;
    r24.x = t457.x;
    r24.y = t457.y;
    r24.z = t457.z;
    // 740: mad r23.xyz, r24.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r23.xyzx
    let t458 = r24.xyz * vec3<f32>(0.3, 0.3, 0.3) + r23.xyz;
    r23.x = t458.x;
    r23.y = t458.y;
    r23.z = t458.z;
    // 741: add r23.xyz, -r22.xyzx, r23.xyzx
    let t459 = (-r22.xyz) + r23.xyz;
    r23.x = t459.x;
    r23.y = t459.y;
    r23.z = t459.z;
    // 742: mad r22.xyz, r15.z, r23.xyzx, r22.xyzx
    let t460 = vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.z)) * r23.xyz + r22.xyz;
    r22.x = t460.x;
    r22.y = t460.y;
    r22.z = t460.z;
    // 743: mad r23.xyz, r9.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t461 = r9.www * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r23.x = t461.x;
    r23.y = t461.y;
    r23.z = t461.z;
    // 744: mov_sat r23.x, r23.x
    r23.x = saturate(r23.x);
    // 745: mad r10.z, r23.x, l(5.00000000e-01), l(5.00000000e-01)
    r10.z = r23.x * 0.5 + 0.5;
    // 746: mul r24.xyz, r10.z, r12.xywx
    let t462 = r10.zzz * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w));
    r24.x = t462.x;
    r24.y = t462.y;
    r24.z = t462.z;
    // 747: mul r13.x, cb4[15].y, l(8.99999976e-01)
    let t463 = m.ext[15].y * 0.9;
    r13i.x = bitcast<i32>(t463);
    // 748: mov_sat r13.x, r13.x
    let t464 = saturate(bitcast<f32>(r13i.x));
    r13i.x = bitcast<i32>(t464);
    // 749: add r13.y, r13.x, l(5.00000000e-01)
    let t465 = bitcast<f32>(r13i.x) + 0.5;
    r13i.y = bitcast<i32>(t465);
    // 750: min r13.y, r13.y, l(1.00000000e+00)
    let t466 = min(bitcast<f32>(r13i.y), 1.0);
    r13i.y = bitcast<i32>(t466);
    // 751: add r15.z, r0.z, l(-1.00000000e+00)
    let t467 = bitcast<f32>(r0i.z) + -1.0;
    r15i.z = bitcast<i32>(t467);
    // 752: add_sat r16.z, -r15.z, l(1.00000000e+00)
    let t468 = saturate((-bitcast<f32>(r15i.z)) + 1.0);
    r16i.z = bitcast<i32>(t468);
    // 753: mul r3.w, r4.y, r3.w
    let t469 = bitcast<f32>(r4i.y) * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t469);
    // 754: mad r12.xyw, r12.xyxw, r10.z, r22.xyxz
    let t470 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)) * r10.zzz + r22.xyz;
    r12i.x = bitcast<i32>(t470.x);
    r12i.y = bitcast<i32>(t470.y);
    r12i.w = bitcast<i32>(t470.z);
    // 755: mul r12.xyw, r3.w, r12.xyxw
    let t471 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t471.x);
    r12i.y = bitcast<i32>(t471.y);
    r12i.w = bitcast<i32>(t471.z);
    // 756: mul r12.xyw, r13.y, r12.xyxw
    let t472 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t472.x);
    r12i.y = bitcast<i32>(t472.y);
    r12i.w = bitcast<i32>(t472.z);
    // 757: add r22.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t473 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r22.x = t473.x;
    r22.y = t473.y;
    r22.z = t473.z;
    // 758: dp3 r3.w, r22.xyzx, r22.xyzx
    let t474 = dot(r22.xyz, r22.xyz);
    r3i.w = bitcast<i32>(t474);
    // 759: sqrt r3.w, r3.w
    let t475 = sqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t475);
    // 760: mad r3.w, r3.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t476 = bitcast<f32>(r3i.w) * -0.06666667 + 1.0;
    r3i.w = bitcast<i32>(t476);
    // 761: max r3.w, r3.w, l(0.00000000e+00)
    let t477 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t477);
    // 762: mul r12.xyw, r3.w, r12.xyxw
    let t478 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t478.x);
    r12i.y = bitcast<i32>(t478.y);
    r12i.w = bitcast<i32>(t478.z);
    // 763: max r3.w, r15.y, r16.z
    let t479 = max(bitcast<f32>(r15i.y), bitcast<f32>(r16i.z));
    r3i.w = bitcast<i32>(t479);
    // 764: mul r12.xyw, r3.w, r12.xyxw
    let t480 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t480.x);
    r12i.y = bitcast<i32>(t480.y);
    r12i.w = bitcast<i32>(t480.z);
    // 765: mul_sat r12.xyw, r12.xyxw, cb0[7].xyxz
    let t481 = saturate(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)) * ac_light_color().xyz);
    r12i.x = bitcast<i32>(t481.x);
    r12i.y = bitcast<i32>(t481.y);
    r12i.w = bitcast<i32>(t481.z);
    // 766: mul r16.zw, r13.x, l(0.00000000e+00, 0.00000000e+00, -6.00000024e-01, 8.00000012e-01)
    let t482 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec2<f32>(-0.6, 0.8);
    r16i.z = bitcast<i32>(t482.x);
    r16i.w = bitcast<i32>(t482.y);
    // 767: mad r10.z, r13.x, l(6.70000017e-01), l(3.30000013e-01)
    r10.z = bitcast<f32>(r13i.x) * 0.67 + 0.33;
    // 768: add r13.y, -r1.w, l(1.00000000e+00)
    let t483 = (-bitcast<f32>(r1i.w)) + 1.0;
    r13i.y = bitcast<i32>(t483);
    // 769: max r13.y, r13.y, l(9.99999975e-05)
    let t484 = max(bitcast<f32>(r13i.y), 0.0001);
    r13i.y = bitcast<i32>(t484);
    // 770: mul r17.w, r13.y, r13.y
    let t485 = bitcast<f32>(r13i.y) * bitcast<f32>(r13i.y);
    r17i.w = bitcast<i32>(t485);
    // 771: mul r13.y, r13.y, r17.w
    let t486 = bitcast<f32>(r13i.y) * bitcast<f32>(r17i.w);
    r13i.y = bitcast<i32>(t486);
    // 772: mul r13.y, r13.y, l(2.50000000e-01)
    let t487 = bitcast<f32>(r13i.y) * 0.25;
    r13i.y = bitcast<i32>(t487);
    // 773: min r10.x, r13.y, l(1.00000000e+00)
    r10.x = min(bitcast<f32>(r13i.y), 1.0);
    // 774: movc r13.y, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r13i.y = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 775: mul r10.xy, r10.xyxx, r13.y
    let t488 = r10.xy * vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y));
    r10.x = t488.x;
    r10.y = t488.y;
    // 776: mul r22.xy, r10.xyxx, r10.z
    let t489 = r10.xy * r10.zz;
    r22.x = t489.x;
    r22.y = t489.y;
    // 777: mad r22.zw, r20.x, l(0.00000000e+00, 0.00000000e+00, 2.00000003e-01, -8.99999976e-01), l(0.00000000e+00, 0.00000000e+00, 4.00000006e-01, 1.00000000e+00)
    let t490 = r20.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.z = t490.x;
    r22.w = t490.y;
    // 778: add r0.w, r0.w, r21.w
    let t491 = bitcast<f32>(r0i.w) + r21.w;
    r0i.w = bitcast<i32>(t491);
    // 779: add r13.y, -r22.z, l(1.00000000e+00)
    let t492 = (-r22.z) + 1.0;
    r13i.y = bitcast<i32>(t492);
    // 780: mul r0.w, r0.w, r13.y
    let t493 = bitcast<f32>(r0i.w) * bitcast<f32>(r13i.y);
    r0i.w = bitcast<i32>(t493);
    // 781: add r13.y, r21.w, r21.w
    let t494 = r21.w + r21.w;
    r13i.y = bitcast<i32>(t494);
    // 782: div r0.w, r0.w, r13.y
    let t495 = bitcast<f32>(r0i.w) / bitcast<f32>(r13i.y);
    r0i.w = bitcast<i32>(t495);
    // 783: add_sat r0.w, r0.w, r22.z
    let t496 = saturate(bitcast<f32>(r0i.w) + r22.z);
    r0i.w = bitcast<i32>(t496);
    // 784: min r0.w, r20.x, r0.w
    let t497 = min(r20.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t497);
    // 785: add r8.xyz, r8.xyzx, -r14.xyzx
    let t498 = r8.xyz + (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z));
    r8.x = t498.x;
    r8.y = t498.y;
    r8.z = t498.z;
    // 786: mad r8.xyz, r0.w, r8.xyzx, r14.xyzx
    let t499 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r8.xyz + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z);
    r8.x = t499.x;
    r8.y = t499.y;
    r8.z = t499.z;
    // 787: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t500 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t500);
    // 788: dp3 r13.y, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t501 = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r13i.y = bitcast<i32>(t501);
    // 789: mad r16.z, r9.w, l(-5.00000000e-01), r16.z
    let t502 = r9.w * -0.5 + bitcast<f32>(r16i.z);
    r16i.z = bitcast<i32>(t502);
    // 790: add r0.w, r0.w, r16.z
    let t503 = bitcast<f32>(r0i.w) + bitcast<f32>(r16i.z);
    r0i.w = bitcast<i32>(t503);
    // 791: add r0.w, r0.w, l(3.00000012e-01)
    let t504 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t504);
    // 792: add r25.xyz, -r8.xyzx, r13.y
    let t505 = (-r8.xyz) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y));
    r25.x = t505.x;
    r25.y = t505.y;
    r25.z = t505.z;
    // 793: mad r8.xyz, r0.w, r25.xyzx, r8.xyzx
    let t506 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r25.xyz + r8.xyz;
    r8.x = t506.x;
    r8.y = t506.y;
    r8.z = t506.z;
    // 794: mov r7.w, l(1.00000000e+00)
    r7.w = 1.0;
    // 795: dp4 r25.x, cb2[25].xyzw, r7.xyzw
    r25.x = dot(ac_sh(0).xyzw, r7.xyzw);
    // 796: dp4 r25.y, cb2[26].xyzw, r7.xyzw
    r25.y = dot(ac_sh(1).xyzw, r7.xyzw);
    // 797: dp4 r25.z, cb2[27].xyzw, r7.xyzw
    r25.z = dot(ac_sh(2).xyzw, r7.xyzw);
    // 798: mul r26.xyzw, r7.yzzx, r7.xyzz
    r26 = r7.yzzx * r7.xyzz;
    // 799: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 800: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 801: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 802: mul r0.w, r7.y, r7.y
    let t507 = r7.y * r7.y;
    r0i.w = bitcast<i32>(t507);
    // 803: mad r0.w, r7.x, r7.x, -r0.w
    let t508 = r7.x * r7.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t508);
    // 804: mad r26.xyz, cb2[31].xyzx, r0.w, r27.xyzx
    let t509 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r27.xyz;
    r26.x = t509.x;
    r26.y = t509.y;
    r26.z = t509.z;
    // 805: add r25.xyz, r25.xyzx, r26.xyzx
    let t510 = r25.xyz + r26.xyz;
    r25.x = t510.x;
    r25.y = t510.y;
    r25.z = t510.z;
    // 806: max r25.xyz, r25.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t511 = max(r25.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r25.x = t511.x;
    r25.y = t511.y;
    r25.z = t511.z;
    // 807: dp3 r0.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t512 = dot(r25.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t512);
    // 808: add r26.xyz, -r25.xyzx, r0.w
    let t513 = (-r25.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r26.x = t513.x;
    r26.y = t513.y;
    r26.z = t513.z;
    // 809: mad_sat r25.xyz, r26.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r25.xyzx
    let t514 = saturate(r26.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r25.xyz);
    r25.x = t514.x;
    r25.y = t514.y;
    r25.z = t514.z;
    // 810: mad r0.w, -r9.w, cb4[10].z, l(1.00000000e+00)
    let t515 = (-r9.w) * m.ext[10].z + 1.0;
    r0i.w = bitcast<i32>(t515);
    // 811: max r0.w, r0.w, l(7.50000000e-01)
    let t516 = max(bitcast<f32>(r0i.w), 0.75);
    r0i.w = bitcast<i32>(t516);
    // 812: min r0.w, r0.w, l(1.00000000e+00)
    let t517 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t517);
    // 813: max r18.yzw, r18.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t518 = max(vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r18i.y = bitcast<i32>(t518.x);
    r18i.z = bitcast<i32>(t518.y);
    r18i.w = bitcast<i32>(t518.z);
    // 814: min r18.yzw, r18.yyzw, l(0.00000000e+00, 9.90000000e+01, 9.90000000e+01, 9.90000000e+01)
    let t519 = min(vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r18i.y = bitcast<i32>(t519.x);
    r18i.z = bitcast<i32>(t519.y);
    r18i.w = bitcast<i32>(t519.z);
    // 815: add r17.xyz, r17.xyzx, r18.yzwy
    let t520 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r17i.x = bitcast<i32>(t520.x);
    r17i.y = bitcast<i32>(t520.y);
    r17i.z = bitcast<i32>(t520.z);
    // 816: max r7.w, r17.y, r17.x
    r7.w = max(bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    // 817: max r7.w, r17.z, r7.w
    r7.w = max(bitcast<f32>(r17i.z), r7.w);
    // 818: min r7.w, r7.w, l(2.09999990e+00)
    r7.w = min(r7.w, 2.1);
    // 819: add r7.w, r7.w, l(-1.00000000e+00)
    r7.w = r7.w + -1.0;
    // 820: mad r7.w, r7.w, l(4.54545438e-01), l(5.00000000e-01)
    r7.w = r7.w * 0.45454544 + 0.5;
    // 821: max r7.w, r7.w, l(5.00000000e-01)
    r7.w = max(r7.w, 0.5);
    // 822: mad r17.xyz, r25.xyzx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t521 = r25.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t521.x);
    r17i.y = bitcast<i32>(t521.y);
    r17i.z = bitcast<i32>(t521.z);
    // 823: mad r17.xyz, r7.w, r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t522 = r7.www * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r17i.x = bitcast<i32>(t522.x);
    r17i.y = bitcast<i32>(t522.y);
    r17i.z = bitcast<i32>(t522.z);
    // 824: add r0.w, -r23.y, r23.z
    let t523 = (-r23.y) + r23.z;
    r0i.w = bitcast<i32>(t523);
    // 825: mad r18.yzw, r17.xxyz, r0.w, r23.y
    let t524 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r23.yyy;
    r18i.y = bitcast<i32>(t524.x);
    r18i.z = bitcast<i32>(t524.y);
    r18i.w = bitcast<i32>(t524.z);
    // 826: mul r23.xyz, r0.z, r2.xyzx
    let t525 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r23.x = t525.x;
    r23.y = t525.y;
    r23.z = t525.z;
    // 827: max r0.w, r23.y, r23.x
    let t526 = max(r23.y, r23.x);
    r0i.w = bitcast<i32>(t526);
    // 828: max r0.w, r23.z, r0.w
    let t527 = max(r23.z, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t527);
    // 829: mul r0.w, r0.w, r0.z
    let t528 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t528);
    // 830: max r0.w, r0.w, l(0.00000000e+00)
    let t529 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t529);
    // 831: min r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 2.00000000e+00)
    let t530 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 2.0));
    r0i.z = bitcast<i32>(t530.x);
    r0i.w = bitcast<i32>(t530.y);
    // 832: mad r8.xyz, r8.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t531 = r8.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r8.x = t531.x;
    r8.y = t531.y;
    r8.z = t531.z;
    // 833: add r0.w, r0.w, l(-1.00000000e+00)
    let t532 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t532);
    // 834: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t533 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t533);
    // 835: add r23.xyz, -r8.xyzx, r18.yzwy
    let t534 = (-r8.xyz) + vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r23.x = t534.x;
    r23.y = t534.y;
    r23.z = t534.z;
    // 836: mad r8.xyz, r0.w, r23.xyzx, r8.xyzx
    let t535 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r23.xyz + r8.xyz;
    r8.x = t535.x;
    r8.y = t535.y;
    r8.z = t535.z;
    // 837: mad r10.xy, -r10.z, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t536 = (-r10.zz) * r10.xy + vec2<f32>(1.0, 1.0);
    r10.x = t536.x;
    r10.y = t536.y;
    // 838: mad r23.xy, r9.w, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t537 = r9.ww * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r23.x = t537.x;
    r23.y = t537.y;
    // 839: add r0.w, -r23.x, l(1.00000000e+00)
    let t538 = (-r23.x) + 1.0;
    r0i.w = bitcast<i32>(t538);
    // 840: mad r17.xyz, r17.xyzx, r0.w, r23.x
    let t539 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r23.xxx;
    r17i.x = bitcast<i32>(t539.x);
    r17i.y = bitcast<i32>(t539.y);
    r17i.z = bitcast<i32>(t539.z);
    // 841: dp3 r0.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t540 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t540);
    // 842: add r23.xzw, -r17.xxyz, r0.w
    let t541 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r23.x = t541.x;
    r23.z = t541.y;
    r23.w = t541.z;
    // 843: mad_sat r17.xyz, r23.y, r23.xzwx, r17.xyzx
    let t542 = saturate(r23.yyy * r23.xzw + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t542.x);
    r17i.y = bitcast<i32>(t542.y);
    r17i.z = bitcast<i32>(t542.z);
    // 844: mul r0.w, r20.x, r5.w
    let t543 = r20.x * bitcast<f32>(r5i.w);
    r0i.w = bitcast<i32>(t543);
    // 845: mul r0.w, r13.x, r0.w
    let t544 = bitcast<f32>(r13i.x) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t544);
    // 846: mul r7.w, r0.w, l(7.50000000e-01)
    r7.w = bitcast<f32>(r0i.w) * 0.75;
    // 847: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t545 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t545);
    // 848: add r5.w, -r5.w, l(1.00000000e+00)
    let t546 = (-bitcast<f32>(r5i.w)) + 1.0;
    r5i.w = bitcast<i32>(t546);
    // 849: add r5.w, r11.w, r5.w
    let t547 = bitcast<f32>(r11i.w) + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t547);
    // 850: min r5.w, r5.w, l(1.00000000e+00)
    let t548 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t548);
    // 851: add r5.w, r5.w, l(-1.00000000e+00)
    let t549 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t549);
    // 852: mad r5.w, r16.w, r5.w, l(1.00000000e+00)
    let t550 = bitcast<f32>(r16i.w) * bitcast<f32>(r5i.w) + 1.0;
    r5i.w = bitcast<i32>(t550);
    // 853: mad r8.w, r8.w, l(-6.99999988e-01), l(1.00000000e+00)
    r8.w = r8.w * -0.7 + 1.0;
    // 854: min r5.w, r5.w, r8.w
    let t551 = min(bitcast<f32>(r5i.w), r8.w);
    r5i.w = bitcast<i32>(t551);
    // 855: mul r5.w, r20.x, r5.w
    let t552 = r20.x * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t552);
    // 856: add r23.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t553 = (-r8.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r23.x = t553.x;
    r23.y = t553.y;
    r23.z = t553.z;
    // 857: mad r23.xyz, r5.w, r23.xyzx, r8.xyzx
    let t554 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * r23.xyz + r8.xyz;
    r23.x = t554.x;
    r23.y = t554.y;
    r23.z = t554.z;
    // 858: mov_sat r18.xyzw, r18.xyzw
    let t555 = saturate(vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)));
    r18i.x = bitcast<i32>(t555.x);
    r18i.y = bitcast<i32>(t555.y);
    r18i.z = bitcast<i32>(t555.z);
    r18i.w = bitcast<i32>(t555.w);
    // 859: add r20.yzw, r20.yyzw, -r21.xxyz
    let t556 = r20.yzw + (-r21.xyz);
    r20.y = t556.x;
    r20.z = t556.y;
    r20.w = t556.z;
    // 860: mad r20.yzw, r15.y, r20.yyzw, r21.xxyz
    let t557 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y), bitcast<f32>(r15i.y)) * r20.yzw + r21.xyz;
    r20.y = t557.x;
    r20.z = t557.y;
    r20.w = t557.z;
    // 861: max r5.w, r19.y, r19.x
    let t558 = max(r19.y, r19.x);
    r5i.w = bitcast<i32>(t558);
    // 862: max r5.w, r19.z, r5.w
    let t559 = max(r19.z, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t559);
    // 863: min r16.zw, r5.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+01, 7.00000000e+00)
    let t560 = min(vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), vec2<f32>(10.0, 7.0));
    r16i.z = bitcast<i32>(t560.x);
    r16i.w = bitcast<i32>(t560.y);
    // 864: mad r19.xyz, r18.yzwy, r22.w, r20.yzwy
    let t561 = vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) * r22.www + r20.yzw;
    r19.x = t561.x;
    r19.y = t561.y;
    r19.z = t561.z;
    // 865: dp3 r5.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t562 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t562);
    // 866: add r8.w, r16.z, l(-1.00000000e+00)
    r8.w = bitcast<f32>(r16i.z) + -1.0;
    // 867: add r20.yzw, -r19.xxyz, r5.w
    let t563 = (-r19.xyz) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r20.y = t563.x;
    r20.z = t563.y;
    r20.w = t563.z;
    // 868: mad r20.yzw, -r8.w, r20.yyzw, r19.xxyz
    let t564 = (-r8.www) * r20.yzw + r19.xyz;
    r20.y = t564.x;
    r20.z = t564.y;
    r20.w = t564.z;
    // 869: add r25.xyz, -r21.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t565 = (-r21.xyz) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r25.x = t565.x;
    r25.y = t565.y;
    r25.z = t565.z;
    // 870: mad_sat r25.xyz, r2.w, r25.xyzx, r21.xyzx
    let t566 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r25.xyz + r21.xyz);
    r25.x = t566.x;
    r25.y = t566.y;
    r25.z = t566.z;
    // 871: dp3 r2.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t567 = dot(r25.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t567);
    // 872: add r26.xyz, -r25.xyzx, r2.w
    let t568 = (-r25.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r26.x = t568.x;
    r26.y = t568.y;
    r26.z = t568.z;
    // 873: mad r25.xyz, r0.z, r26.xyzx, r25.xyzx
    let t569 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r26.xyz + r25.xyz;
    r25.x = t569.x;
    r25.y = t569.y;
    r25.z = t569.z;
    // 874: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t570 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t570);
    // 875: add r2.w, r18.x, r16.w
    let t571 = bitcast<f32>(r18i.x) + bitcast<f32>(r16i.w);
    r2i.w = bitcast<i32>(t571);
    // 876: add r0.z, r0.z, r2.w
    let t572 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t572);
    // 877: add r0.z, r0.z, l(-8.00000012e-01)
    let t573 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t573);
    // 878: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t574 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t574);
    // 879: max r0.z, r0.z, l(3.30000013e-01)
    let t575 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t575);
    // 880: min r0.z, r0.z, l(1.00000000e+00)
    let t576 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t576);
    // 881: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t577 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.x = bitcast<i32>(t577);
    // 882: add r2.yzw, r18.yyzw, r25.xxyz
    let t578 = vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + r25.xyz;
    r2i.y = bitcast<i32>(t578.x);
    r2i.z = bitcast<i32>(t578.y);
    r2i.w = bitcast<i32>(t578.z);
    // 883: mul_sat r2.yzw, r0.z, r2.yyzw
    let t579 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t579.x);
    r2i.z = bitcast<i32>(t579.y);
    r2i.w = bitcast<i32>(t579.z);
    // 884: mul r0.z, r20.x, r18.x
    let t580 = r20.x * bitcast<f32>(r18i.x);
    r0i.z = bitcast<i32>(t580);
    // 885: mul_sat r0.z, r2.x, r0.z
    let t581 = saturate(bitcast<f32>(r2i.x) * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t581);
    // 886: add r18.xyz, -r2.yzwy, r14.xyzx
    let t582 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z);
    r18i.x = bitcast<i32>(t582.x);
    r18i.y = bitcast<i32>(t582.y);
    r18i.z = bitcast<i32>(t582.z);
    // 887: mad r2.xyw, r0.z, r18.yzyx, r2.zwzy
    let t583 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.x)) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t583.x);
    r2i.y = bitcast<i32>(t583.y);
    r2i.w = bitcast<i32>(t583.z);
    // 888: ge r0.z, r2.x, r2.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 889: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 890: mov r18.xy, r2.yxyy
    let t584 = r2i.yx;
    r18i.x = t584.x;
    r18i.y = t584.y;
    // 891: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t585 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r18i.z = t585.x;
    r18i.w = t585.y;
    // 892: add r25.xy, r2.xyxx, -r18.xyxx
    let t586 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r25.x = t586.x;
    r25.y = t586.y;
    // 893: mov r25.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t587 = vec2<f32>(1.0, -1.0);
    r25.z = t587.x;
    r25.w = t587.y;
    // 894: mad r18.xyzw, r0.z, r25.xyzw, r18.xyzw
    let t588 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r25.xyzw + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t588.x);
    r18i.y = bitcast<i32>(t588.y);
    r18i.z = bitcast<i32>(t588.z);
    r18i.w = bitcast<i32>(t588.w);
    // 895: ge r0.z, r2.w, r18.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r18i.x));
    // 896: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 897: mov r2.xyz, r18.xywx
    let t589 = r18i.xyw;
    r2i.x = t589.x;
    r2i.y = t589.y;
    r2i.z = t589.z;
    // 898: mov r18.xyw, r2.wywx
    let t590 = r2i.wyx;
    r18i.x = t590.x;
    r18i.y = t590.y;
    r18i.w = t590.z;
    // 899: add r18.xyzw, -r2.xyzw, r18.xyzw
    let t591 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t591.x);
    r18i.y = bitcast<i32>(t591.y);
    r18i.z = bitcast<i32>(t591.z);
    r18i.w = bitcast<i32>(t591.w);
    // 900: mad r2.xyzw, r0.z, r18.xyzw, r2.xyzw
    let t592 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t592.x);
    r2i.y = bitcast<i32>(t592.y);
    r2i.z = bitcast<i32>(t592.z);
    r2i.w = bitcast<i32>(t592.w);
    // 901: min r0.z, r2.y, r2.w
    let t593 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t593);
    // 902: add r0.z, -r0.z, r2.x
    let t594 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r2i.x);
    r0i.z = bitcast<i32>(t594);
    // 903: add r2.y, -r2.y, r2.w
    let t595 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t595);
    // 904: mad r2.w, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t596 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t596);
    // 905: div r2.y, r2.y, r2.w
    let t597 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t597);
    // 906: add r2.y, r2.y, r2.z
    let t598 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t598);
    // 907: add r2.z, r2.x, l(1.00000001e-10)
    let t599 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t599);
    // 908: div r0.z, r0.z, r2.z
    let t600 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.z);
    r0i.z = bitcast<i32>(t600);
    // 909: ge r2.z, r19.y, r19.z
    r2i.z = select(i32(0i), i32(-1i), r19.y >= r19.z);
    // 910: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 911: add r2.w, -r19.z, r19.y
    let t601 = (-r19.z) + r19.y;
    r2i.w = bitcast<i32>(t601);
    // 912: mad r2.z, r2.z, r2.w, r19.z
    let t602 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + r19.z;
    r2i.z = bitcast<i32>(t602);
    // 913: ge r2.w, r19.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), r19.x >= bitcast<f32>(r2i.z));
    // 914: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 915: add r5.w, -r2.z, r19.x
    let t603 = (-bitcast<f32>(r2i.z)) + r19.x;
    r5i.w = bitcast<i32>(t603);
    // 916: mad r2.z, r2.w, r5.w, r2.z
    let t604 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t604);
    // 917: min r2.x, r2.x, r2.z
    let t605 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t605);
    // 918: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t606 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t606.x);
    r2i.z = bitcast<i32>(t606.y);
    r2i.w = bitcast<i32>(t606.z);
    // 919: frc r2.yzw, r2.yyzw
    let t607 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t607.x);
    r2i.z = bitcast<i32>(t607.y);
    r2i.w = bitcast<i32>(t607.z);
    // 920: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t608 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t608.x);
    r2i.z = bitcast<i32>(t608.y);
    r2i.w = bitcast<i32>(t608.z);
    // 921: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t609 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t609.x);
    r2i.z = bitcast<i32>(t609.y);
    r2i.w = bitcast<i32>(t609.z);
    // 922: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t610 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t610.x);
    r2i.z = bitcast<i32>(t610.y);
    r2i.w = bitcast<i32>(t610.z);
    // 923: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t611 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t611.x);
    r2i.z = bitcast<i32>(t611.y);
    r2i.w = bitcast<i32>(t611.z);
    // 924: min r0.z, r5.z, l(1.00000000e+00)
    let t612 = min(r5.z, 1.0);
    r0i.z = bitcast<i32>(t612);
    // 925: mul r5.z, r15.z, l(5.00000000e-01)
    r5.z = bitcast<f32>(r15i.z) * 0.5;
    // 926: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 927: min r5.z, r5.z, l(5.00000000e-01)
    r5.z = min(r5.z, 0.5);
    // 928: mad_sat r5.w, r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t613 = saturate(bitcast<f32>(r14i.w) * -0.5 + 1.0);
    r5i.w = bitcast<i32>(t613);
    // 929: add r0.z, r0.z, -r5.w
    let t614 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t614);
    // 930: mad_sat r0.z, r5.z, r0.z, r5.w
    let t615 = saturate(r5.z * bitcast<f32>(r0i.z) + bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t615);
    // 931: mov_sat r15.z, r15.z
    let t616 = saturate(bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t616);
    // 932: mul r5.z, r15.z, r15.x
    r5.z = bitcast<f32>(r15i.z) * bitcast<f32>(r15i.x);
    // 933: max r0.z, r0.z, r5.z
    let t617 = max(bitcast<f32>(r0i.z), r5.z);
    r0i.z = bitcast<i32>(t617);
    // 934: mad r2.xyz, r2.x, r2.yzwy, -r20.yzwy
    let t618 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-r20.yzw);
    r2i.x = bitcast<i32>(t618.x);
    r2i.y = bitcast<i32>(t618.y);
    r2i.z = bitcast<i32>(t618.z);
    // 935: mad r2.xyz, r0.z, r2.xyzx, r20.yzwy
    let t619 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r20.yzw;
    r2i.x = bitcast<i32>(t619.x);
    r2i.y = bitcast<i32>(t619.y);
    r2i.z = bitcast<i32>(t619.z);
    // 936: mad r0.z, r16.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t620 = bitcast<f32>(r16i.x) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t620);
    // 937: add_sat r2.w, r15.w, l(2.00000003e-01)
    let t621 = saturate(bitcast<f32>(r15i.w) + 0.2);
    r2i.w = bitcast<i32>(t621);
    // 938: add r2.w, r0.z, r2.w
    let t622 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t622);
    // 939: mul r2.w, r2.w, l(-4.00000006e-01)
    let t623 = bitcast<f32>(r2i.w) * -0.4;
    r2i.w = bitcast<i32>(t623);
    // 940: add r0.z, r0.z, r0.z
    let t624 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t624);
    // 941: div r0.z, r2.w, r0.z
    let t625 = bitcast<f32>(r2i.w) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t625);
    // 942: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t626 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t626);
    // 943: mul r0.z, r13.z, r0.z
    let t627 = r13.z * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t627);
    // 944: mul r0.z, r4.y, r0.z
    let t628 = bitcast<f32>(r4i.y) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t628);
    // 945: mul r0.z, r13.x, r0.z
    let t629 = bitcast<f32>(r13i.x) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t629);
    // 946: mul r0.z, r6.w, r0.z
    let t630 = r6.w * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t630);
    // 947: mul r2.w, r3.w, r0.z
    let t631 = bitcast<f32>(r3i.w) * bitcast<f32>(r0i.z);
    r2i.w = bitcast<i32>(t631);
    // 948: mad r13.xyz, r14.xyzx, r22.x, r10.x
    let t632 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), r14.z) * r22.xxx + r10.xxx;
    r13i.x = bitcast<i32>(t632.x);
    r13i.y = bitcast<i32>(t632.y);
    r13.z = t632.z;
    // 949: mad r8.xyz, r8.xyzx, r22.y, r10.y
    let t633 = r8.xyz * r22.yyy + r10.yyy;
    r8.x = t633.x;
    r8.y = t633.y;
    r8.z = t633.z;
    // 950: mul r8.xyz, r8.xyzx, r13.xyzx
    let t634 = r8.xyz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r8.x = t634.x;
    r8.y = t634.y;
    r8.z = t634.z;
    // 951: mad r10.xyz, r17.xyzx, r7.w, r0.w
    let t635 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r7.www + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r10.x = t635.x;
    r10.y = t635.y;
    r10.z = t635.z;
    // 952: mul r8.xyz, r8.xyzx, r10.xyzx
    let t636 = r8.xyz * r10.xyz;
    r8.x = t636.x;
    r8.y = t636.y;
    r8.z = t636.z;
    // 953: mul r8.xyz, r23.xyzx, r8.xyzx
    let t637 = r23.xyz * r8.xyz;
    r8.x = t637.x;
    r8.y = t637.y;
    r8.z = t637.z;
    // 954: mad r2.xyz, r8.xyzx, r2.xyzx, r24.xyzx
    let t638 = r8.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r24.xyz;
    r2i.x = bitcast<i32>(t638.x);
    r2i.y = bitcast<i32>(t638.y);
    r2i.z = bitcast<i32>(t638.z);
    // 955: lt r0.w, l(5.00000000e-01), r2.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r2i.w));
    // 956: mad r0.z, r0.z, r3.w, l(-5.00000000e-01)
    let t639 = bitcast<f32>(r0i.z) * bitcast<f32>(r3i.w) + -0.5;
    r0i.z = bitcast<i32>(t639);
    // 957: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t640 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t640);
    // 958: add r8.xyz, -r21.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t641 = (-r21.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r8.x = t641.x;
    r8.y = t641.y;
    r8.z = t641.z;
    // 959: mad r8.xyz, -r0.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t642 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * r8.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r8.x = t642.x;
    r8.y = t642.y;
    r8.z = t642.z;
    // 960: add r0.z, r2.w, r2.w
    let t643 = bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t643);
    // 961: mul r10.xyz, r21.xyzx, r0.z
    let t644 = r21.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r10.x = t644.x;
    r10.y = t644.y;
    r10.z = t644.z;
    // 962: movc_sat r8.xyz, r0.w, r8.xyzx, r10.xyzx
    let t645 = saturate(select(r10.xyz, r8.xyz, (r0i.www != vec3<i32>(0i))));
    r8.x = t645.x;
    r8.y = t645.y;
    r8.z = t645.z;
    // 963: mad r2.xyz, r11.xyzx, r2.xyzx, r8.xyzx
    let t646 = r11.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r8.xyz;
    r2i.x = bitcast<i32>(t646.x);
    r2i.y = bitcast<i32>(t646.y);
    r2i.z = bitcast<i32>(t646.z);
    // 964: add r2.xyz, r2.xyzx, r12.xywx
    let t647 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w));
    r2i.x = bitcast<i32>(t647.x);
    r2i.y = bitcast<i32>(t647.y);
    r2i.z = bitcast<i32>(t647.z);
    // 965: min r0.z, r11.w, l(1.00000000e+00)
    let t648 = min(bitcast<f32>(r11i.w), 1.0);
    r0i.z = bitcast<i32>(t648);
    // 966: max r0.z, r0.z, l(9.80000019e-01)
    let t649 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t649);
    // 967: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t650 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2i.x = bitcast<i32>(t650.x);
    r2i.y = bitcast<i32>(t650.y);
    r2i.z = bitcast<i32>(t650.z);
    // 968: min r2.xyz, r0.z, r2.xyzx
    let t651 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t651.x);
    r2i.y = bitcast<i32>(t651.y);
    r2i.z = bitcast<i32>(t651.z);
    // 969: mad r3.xyz, r7.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t652 = r7.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t652.x;
    r3.y = t652.y;
    r3.z = t652.z;
    // 970: dp3 r0.z, r3.xyzx, r3.xyzx
    let t653 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t653);
    // 971: max r0.z, r0.z, l(1.17549435e-38)
    let t654 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t654);
    // 972: rsq r0.z, r0.z
    let t655 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t655);
    // 973: mul r3.xyz, r0.z, r3.xyzx
    let t656 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t656.x;
    r3.y = t656.y;
    r3.z = t656.z;
    // 974: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t657 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t657);
    // 975: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t658 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t658);
    // 976: add r3.xyz, r0.w, -cb0[7].xyzx
    let t659 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t659.x;
    r3.y = t659.y;
    r3.z = t659.z;
    // 977: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t660 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t660.x;
    r3.y = t660.y;
    r3.z = t660.z;
    // 978: mad r7.xyz, r9.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t661 = r9.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r7.x = t661.x;
    r7.y = t661.y;
    r7.z = t661.z;
    // 979: dp3 r0.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t662 = dot(r7.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t662);
    // 980: add r8.xyz, -r7.xyzx, r0.w
    let t663 = (-r7.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r8.x = t663.x;
    r8.y = t663.y;
    r8.z = t663.z;
    // 981: add_sat r7.xyz, r7.xyzx, -r8.xyzx
    let t664 = saturate(r7.xyz + (-r8.xyz));
    r7.x = t664.x;
    r7.y = t664.y;
    r7.z = t664.z;
    // 982: dp3 r0.w, v9.xyzx, r1.xyzx
    let t665 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t665);
    // 983: mad r1.x, cb4[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t666 = m.ext[15].z * 0.8 + 0.2;
    r1i.x = bitcast<i32>(t666);
    // 984: add r8.xyz, -r2.xyzx, cb4[14].xyzx
    let t667 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[14].xyz;
    r8.x = t667.x;
    r8.y = t667.y;
    r8.z = t667.z;
    // 985: mad r1.xyz, r1.x, r8.xyzx, r2.xyzx
    let t668 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * r8.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t668.x);
    r1i.y = bitcast<i32>(t668.y);
    r1i.z = bitcast<i32>(t668.z);
    // 986: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t669 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t669.x);
    r1i.y = bitcast<i32>(t669.y);
    r1i.z = bitcast<i32>(t669.z);
    // 987: min r1.xyz, r1.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t670 = min(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r1i.x = bitcast<i32>(t670.x);
    r1i.y = bitcast<i32>(t670.y);
    r1i.z = bitcast<i32>(t670.z);
    // 988: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t671 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t671);
    // 989: mul r0.z, r0.z, cb4[16].x
    let t672 = bitcast<f32>(r0i.z) * m.ext[16].x;
    r0i.z = bitcast<i32>(t672);
    // 990: mul r3.xyz, r3.xyzx, r0.z
    let t673 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3.x = t673.x;
    r3.y = t673.y;
    r3.z = t673.z;
    // 991: mul r3.xyz, r7.xyzx, r3.xyzx
    let t674 = r7.xyz * r3.xyz;
    r3.x = t674.x;
    r3.y = t674.y;
    r3.z = t674.z;
    // 992: max r0.z, r1.w, r0.w
    let t675 = max(bitcast<f32>(r1i.w), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t675);
    // 993: add r0.z, r0.z, l(5.00000000e-01)
    let t676 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t676);
    // 994: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t677 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t677);
    // 995: mul r0.z, r0.z, r10.w
    let t678 = bitcast<f32>(r0i.z) * r10.w;
    r0i.z = bitcast<i32>(t678);
    // 996: mad r2.xyz, r3.xyzx, r0.z, r2.xyzx
    let t679 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t679.x);
    r2i.y = bitcast<i32>(t679.y);
    r2i.z = bitcast<i32>(t679.z);
    // 997: add r3.xyz, -r1.xyzx, r2.xyzx
    let t680 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t680.x;
    r3.y = t680.y;
    r3.z = t680.z;
    // 998: mad r3.xyz, r13.w, r3.xyzx, r1.xyzx
    let t681 = r13.www * r3.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3.x = t681.x;
    r3.y = t681.y;
    r3.z = t681.z;
    // 999: add r0.z, -r4.w, l(1.00000000e+00)
    let t682 = (-r4.w) + 1.0;
    r0i.z = bitcast<i32>(t682);
    // 1000: mul r0.z, r0.z, cb4[19].z
    let t683 = bitcast<f32>(r0i.z) * m.ext[19].z;
    r0i.z = bitcast<i32>(t683);
    // 1001: mul r0.z, r0.z, cb4[19].w
    let t684 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t684);
    // 1002: mul_sat r0.w, r0.z, l(4.00000000e+00)
    let t685 = saturate(bitcast<f32>(r0i.z) * 4.0);
    r0i.w = bitcast<i32>(t685);
    // 1003: mul r0.w, r0.w, cb4[18].x
    let t686 = bitcast<f32>(r0i.w) * m.ext[18].x;
    r0i.w = bitcast<i32>(t686);
    // 1004: add r3.xyz, -r2.xyzx, r3.xyzx
    let t687 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t687.x;
    r3.y = t687.y;
    r3.z = t687.z;
    // 1005: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t688 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t688.x);
    r2i.y = bitcast<i32>(t688.y);
    r2i.z = bitcast<i32>(t688.z);
    // 1006: mad r1.xyz, r4.x, r1.xyzx, -r2.xyzx
    let t689 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.x = bitcast<i32>(t689.x);
    r1i.y = bitcast<i32>(t689.y);
    r1i.z = bitcast<i32>(t689.z);
    // 1007: mad r1.xyz, r4.x, r1.xyzx, r2.xyzx
    let t690 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t690.x);
    r1i.y = bitcast<i32>(t690.y);
    r1i.z = bitcast<i32>(t690.z);
    // 1008: add r2.xyz, -r1.xyzx, r6.xyzx
    let t691 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r6.xyz;
    r2i.x = bitcast<i32>(t691.x);
    r2i.y = bitcast<i32>(t691.y);
    r2i.z = bitcast<i32>(t691.z);
    // 1009: mad r1.xyz, cb4[15].x, r2.xyzx, r1.xyzx
    let t692 = m.ext[15].xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t692.x);
    r1i.y = bitcast<i32>(t692.y);
    r1i.z = bitcast<i32>(t692.z);
    // 1010: mad r1.w, cb4[14].w, r12.z, r4.z
    let t693 = m.ext[14].w * r12.z + r4.z;
    r1i.w = bitcast<i32>(t693);
    // 1011: min r1.w, r1.w, l(1.00000000e+00)
    let t694 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t694);
    // 1012: dp3 r2.x, r6.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t695 = dot(r6.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r2i.x = bitcast<i32>(t695);
    // 1013: mad r2.x, r2.x, l(-6.00000000e+00), l(1.00000000e+01)
    let t696 = bitcast<f32>(r2i.x) * -6.0 + 10.0;
    r2i.x = bitcast<i32>(t696);
    // 1014: mad r2.x, cb4[23].x, r2.x, l(1.00000000e+00)
    let t697 = m.ext[23].x * bitcast<f32>(r2i.x) + 1.0;
    r2i.x = bitcast<i32>(t697);
    // 1015: max r2.x, r2.x, l(1.00000000e+00)
    let t698 = max(bitcast<f32>(r2i.x), 1.0);
    r2i.x = bitcast<i32>(t698);
    // 1016: min r2.x, r2.x, l(9.90000000e+01)
    let t699 = min(bitcast<f32>(r2i.x), 99.0);
    r2i.x = bitcast<i32>(t699);
    // 1017: mul r2.xyz, r2.x, r6.xyzx
    let t700 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * r6.xyz;
    r2i.x = bitcast<i32>(t700.x);
    r2i.y = bitcast<i32>(t700.y);
    r2i.z = bitcast<i32>(t700.z);
    // 1018: mul_sat r2.w, cb4[23].x, l(9.99824047e+00)
    let t701 = saturate(m.ext[23].x * 9.99824);
    r2i.w = bitcast<i32>(t701);
    // 1019: mul r3.x, r2.w, l(7.73993805e-02)
    r3.x = bitcast<f32>(r2i.w) * 0.07739938;
    // 1020: add r3.y, r2.w, l(5.49999997e-02)
    r3.y = bitcast<f32>(r2i.w) + 0.055;
    // 1021: mul r3.y, r3.y, l(9.47867334e-01)
    r3.y = r3.y * 0.94786733;
    // 1022: log r3.y, r3.y
    r3.y = log2(r3.y);
    // 1023: mul r3.y, r3.y, l(2.40000010e+00)
    r3.y = r3.y * 2.4;
    // 1024: exp r3.y, r3.y
    r3.y = exp2(r3.y);
    // 1025: ge r2.w, l(4.04499993e-02), r2.w
    r2i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r2i.w));
    // 1026: movc r2.w, r2.w, r3.x, r3.y
    r2i.w = select(bitcast<i32>(r3.y), bitcast<i32>(r3.x), (r2i.w != i32(0i)));
    // 1027: mul r2.w, r1.w, r2.w
    let t702 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t702);
    // 1028: mad r2.xyz, r1.w, r2.xyzx, -r1.xyzx
    let t703 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r2i.x = bitcast<i32>(t703.x);
    r2i.y = bitcast<i32>(t703.y);
    r2i.z = bitcast<i32>(t703.z);
    // 1029: mad o0.xyz, r2.w, r2.xyzx, r1.xyzx
    let t704 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t704.x;
    o0.y = t704.y;
    o0.z = t704.z;
    // 1030: mad r1.xyzw, v5.xyzw, cb4[8].xyxy, cb4[8].zwzw
    let t705 = v5.xyzw * m.ext[8].xyxy + m.ext[8].zwzw;
    r1i.x = bitcast<i32>(t705.x);
    r1i.y = bitcast<i32>(t705.y);
    r1i.z = bitcast<i32>(t705.z);
    r1i.w = bitcast<i32>(t705.w);
    // 1031: add r1.zw, -r1.xxxy, r1.zzzw
    let t706 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.z = bitcast<i32>(t706.x);
    r1i.w = bitcast<i32>(t706.y);
    // 1032: mad r1.xy, cb4[17].x, r1.zwzz, r1.xyxx
    let t707 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t707.x);
    r1i.y = bitcast<i32>(t707.y);
    // 1033: sample_indexable(texture2d) r2.xyz, r1.xyxx, t12.xyzw, s13
    let t708 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyz;
    r2i.x = bitcast<i32>(t708.x);
    r2i.y = bitcast<i32>(t708.y);
    r2i.z = bitcast<i32>(t708.z);
    // 1034: sample_indexable(texture2d) r1.xyz, r1.xyxx, t13.xyzw, s14
    let t709 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t709.x);
    r1i.y = bitcast<i32>(t709.y);
    r1i.z = bitcast<i32>(t709.z);
    // 1035: round_ne r1.w, cb4[15].w
    let t710 = round(m.ext[15].w);
    r1i.w = bitcast<i32>(t710);
    // 1036: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t711 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t711.x);
    r1i.y = bitcast<i32>(t711.y);
    r1i.z = bitcast<i32>(t711.z);
    // 1037: max r1.x, r1.x, r1.w
    let t712 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t712);
    // 1038: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t713 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t713);
    // 1039: round_ne r2.w, cb4[18].z
    let t714 = round(m.ext[18].z);
    r2i.w = bitcast<i32>(t714);
    // 1040: add r2.xyz, -r2.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t715 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t715.x);
    r2i.y = bitcast<i32>(t715.y);
    r2i.z = bitcast<i32>(t715.z);
    // 1041: max r2.x, r2.x, r2.w
    let t716 = max(bitcast<f32>(r2i.x), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t716);
    // 1042: add_sat r2.x, r2.x, l(-1.00000000e+00)
    let t717 = saturate(bitcast<f32>(r2i.x) + -1.0);
    r2i.x = bitcast<i32>(t717);
    // 1043: min r1.yz, r1.yyzy, r2.yyzy
    let t718 = min(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.y = bitcast<i32>(t718.x);
    r1i.z = bitcast<i32>(t718.y);
    // 1044: max r1.y, r1.y, r1.w
    let t719 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t719);
    // 1045: min r1.x, r1.x, r1.y
    let t720 = min(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t720);
    // 1046: max r1.y, r1.z, r2.w
    let t721 = max(bitcast<f32>(r1i.z), bitcast<f32>(r2i.w));
    r1i.y = bitcast<i32>(t721);
    // 1047: min r1.y, r2.x, r1.y
    let t722 = min(bitcast<f32>(r2i.x), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t722);
    // 1048: min r1.x, r1.y, r1.x
    let t723 = min(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t723);
    // 1049: round_ne r1.x, r1.x
    let t724 = round(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t724);
    // 1050: mul r1.yz, r0.xxyx, cb0[22].xxyx
    let t725 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.y = bitcast<i32>(t725.x);
    r1i.z = bitcast<i32>(t725.y);
    // 1051: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1052: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t726 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t726);
    // 1053: movc r0.x, r0.x, r0.y, r1.z
    r0i.x = select(r1i.z, r0i.y, (r0i.x != i32(0i)));
    // 1054: mul r0.y, r1.y, l(2.50000000e-01)
    let t727 = bitcast<f32>(r1i.y) * 0.25;
    r0i.y = bitcast<i32>(t727);
    // 1055: ge r1.y, r0.y, -r0.y
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1056: frc r0.y, |r0.y|
    let t728 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t728);
    // 1057: movc r0.y, r1.y, r0.y, -r0.y
    let t729 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.y != i32(0i)));
    r0i.y = bitcast<i32>(t729);
    // 1058: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t730 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t730.x);
    r0i.y = bitcast<i32>(t730.y);
    // 1059: ge r1.y, r0.x, -r0.x
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1060: frc r0.x, |r0.x|
    let t731 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t731);
    // 1061: movc r0.x, r1.y, r0.x, -r0.x
    let t732 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r1i.y != i32(0i)));
    r0i.x = bitcast<i32>(t732);
    // 1062: mul r0.x, r0.x, l(4.00000000e+00)
    let t733 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t733);
    // 1063: ftoi r0.xy, r0.xyxx
    let t734 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t734.x;
    r0i.y = t734.y;
    // 1064: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 1065: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 1066: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t735 = 0.0625 * ac_cloth_glow_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t735);
    // 1067: mul_sat r0.y, cb4[17].z, l(1.00001001e+00)
    let t736 = saturate(m.ext[17].z * 1.00001);
    r0i.y = bitcast<i32>(t736);
    // 1068: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1069: sample_l_indexable(texture2d) r1.y, r5.xyxx, t4.xwyz, s2, cb4[22].y
    let t737 = ac_sample_level(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t737);
    // 1070: sqrt r0.z, r0.z
    let t738 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t738);
    // 1071: add_sat r0.z, r0.z, cb4[17].w
    let t739 = saturate(bitcast<f32>(r0i.z) + m.ext[17].w);
    r0i.z = bitcast<i32>(t739);
    // 1072: mad r1.z, r16.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t740 = bitcast<f32>(r16i.y) * -0.06666667 + 1.0;
    r1i.z = bitcast<i32>(t740);
    // 1073: max r1.z, r1.z, l(0.00000000e+00)
    let t741 = max(bitcast<f32>(r1i.z), 0.0);
    r1i.z = bitcast<i32>(t741);
    // 1074: mul r0.z, r0.z, r1.z
    let t742 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z);
    r0i.z = bitcast<i32>(t742);
    // 1075: mul r2.x, r0.z, l(1.00000005e-03)
    let t743 = bitcast<f32>(r0i.z) * 0.001;
    r2i.x = bitcast<i32>(t743);
    // 1076: mov r2.y, l(0)
    r2i.y = 0i;
    // 1077: add r3.xyzw, r2.xyyx, r5.xyxy
    let t744 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + r5.xyxy;
    r3.x = t744.x;
    r3.y = t744.y;
    r3.z = t744.z;
    r3i.w = bitcast<i32>(t744.w);
    // 1078: sample_b_indexable(texture2d) r1.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t745 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.z = bitcast<i32>(t745);
    // 1079: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t746 = ac_sample_bias(main_tex, 0u, vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t746);
    // 1080: max r1.z, r1.w, r1.z
    let t747 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t747);
    // 1081: mad r3.xy, r0.z, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r5.xyxx
    let t748 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(0.001, 0.001) + r5.xy;
    r3.x = t748.x;
    r3.y = t748.y;
    // 1082: sample_b_indexable(texture2d) r1.w, r3.xyxx, t4.xyzw, s2, cb4[22].y
    let t749 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t749);
    // 1083: mov r2.zw, -r2.x
    let t750 = (-vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)));
    r2i.z = bitcast<i32>(t750.x);
    r2i.w = bitcast<i32>(t750.y);
    // 1084: add r3.xyzw, r2.xzwy, r5.xyxy
    let t751 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + r5.xyxy;
    r3.x = t751.x;
    r3.y = t751.y;
    r3.z = t751.z;
    r3i.w = bitcast<i32>(t751.w);
    // 1085: sample_b_indexable(texture2d) r2.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t752 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r2i.z = bitcast<i32>(t752);
    // 1086: max r1.w, r1.w, r2.z
    let t753 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.z));
    r1i.w = bitcast<i32>(t753);
    // 1087: max r1.z, r1.w, r1.z
    let t754 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t754);
    // 1088: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t755 = ac_sample_bias(main_tex, 0u, vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t755);
    // 1089: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r5.xyxy
    let t756 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r5.xyxy;
    r2i.x = bitcast<i32>(t756.x);
    r2i.y = bitcast<i32>(t756.y);
    r2i.z = bitcast<i32>(t756.z);
    r2i.w = bitcast<i32>(t756.w);
    // 1090: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s2, cb4[22].y
    let t757 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t757);
    // 1091: max r1.w, r1.w, r2.x
    let t758 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t758);
    // 1092: sample_b_indexable(texture2d) r2.x, r2.zwzz, t4.wxyz, s2, cb4[22].y
    let t759 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t759);
    // 1093: mad r2.yz, -r0.z, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), r5.xxyx
    let t760 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec2<f32>(0.001, 0.001) + r5.xy;
    r2i.y = bitcast<i32>(t760.x);
    r2i.z = bitcast<i32>(t760.y);
    // 1094: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s2, cb4[22].y
    let t761 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.y = bitcast<i32>(t761);
    // 1095: max r2.x, r2.y, r2.x
    let t762 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t762);
    // 1096: max r1.w, r1.w, r2.x
    let t763 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t763);
    // 1097: max r1.z, r1.w, r1.z
    let t764 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t764);
    // 1098: max r1.z, r1.y, r1.z
    let t765 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t765);
    // 1099: add r1.z, r1.z, l(-3.00000012e-01)
    let t766 = bitcast<f32>(r1i.z) + -0.3;
    r1i.z = bitcast<i32>(t766);
    // 1100: mul_sat r1.z, r1.z, l(2.50000000e+00)
    let t767 = saturate(bitcast<f32>(r1i.z) * 2.5);
    r1i.z = bitcast<i32>(t767);
    // 1101: add r0.z, r0.z, r0.z
    let t768 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t768);
    // 1102: min r0.z, r0.z, l(1.00000000e+00)
    let t769 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t769);
    // 1103: add r1.z, -r1.y, r1.z
    let t770 = (-bitcast<f32>(r1i.y)) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t770);
    // 1104: mad r0.z, r0.z, r1.z, r1.y
    let t771 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z) + bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t771);
    // 1105: add r0.z, -r13.w, r0.z
    let t772 = (-r13.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t772);
    // 1106: mad r0.z, r0.w, r0.z, r13.w
    let t773 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + r13.w;
    r0i.z = bitcast<i32>(t773);
    // 1107: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t774 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t774);
    // 1108: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1109: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t775 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t775.x;
    r0i.y = t775.y;
    // 1110: add r0.x, -r0.z, r0.x
    let t776 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t776);
    // 1111: mad r0.x, cb4[16].y, r0.x, r0.z
    let t777 = m.ext[16].y * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t777);
    // 1112: min r0.x, r0.x, r0.z
    let t778 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t778);
    // 1113: mul r0.x, r0.x, cb4[18].y
    let t779 = bitcast<f32>(r0i.x) * m.ext[18].y;
    r0i.x = bitcast<i32>(t779);
    // 1114: min r0.x, r0.x, r0.y
    let t780 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t780);
    // 1115: max r0.y, cb4[16].z, l(1.09999999e-02)
    let t781 = max(m.ext[16].z, 0.011);
    r0i.y = bitcast<i32>(t781);
    // 1116: min r0.y, r0.y, l(1.00000000e+00)
    let t782 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t782);
    // 1117: add r0.z, r0.x, l(-8.99999961e-03)
    let t783 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t783);
    // 1118: round_pi r0.z, r0.z
    let t784 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t784);
    // 1119: min r0.x, r0.z, r0.x
    let t785 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t785);
    // 1120: mul r0.z, r0.x, r1.x
    let t786 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t786);
    // 1121: mad r0.x, r1.x, r0.x, -r0.y
    let t787 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.x) + (-bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t787);
    // 1122: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 1123: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 1124: mov o0.w, r0.z
    let t788 = bitcast<f32>(r0i.z);
    o0.w = t788;
    // 1125: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_cloth_glow(i, front, ac_main_shadow(i));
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
const ac_cloth_glow_line_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_glow_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 303: add r3.xyz, -r2.xyzx, r3.xyzx
    let t196 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t196.x;
    r3.y = t196.y;
    r3.z = t196.z;
    // 304: mad r3.xyz, r0.x, r3.xyzx, r2.xyzx
    let t197 = r0.xxx * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t197.x;
    r3.y = t197.y;
    r3.z = t197.z;
    // 305: add_sat r0.xzw, r0.z, r3.xxyz
    let t198 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r3.xyz);
    r0.x = t198.x;
    r0i.z = bitcast<i32>(t198.y);
    r0i.w = bitcast<i32>(t198.z);
    // 306: add r0.xzw, -r2.xxyz, r0.xxzw
    let t199 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0.x = t199.x;
    r0i.z = bitcast<i32>(t199.y);
    r0i.w = bitcast<i32>(t199.z);
    // 307: mad r0.xzw, r0.y, r0.xxzw, r2.xxyz
    let t200 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0.x = t200.x;
    r0i.z = bitcast<i32>(t200.y);
    r0i.w = bitcast<i32>(t200.z);
    // 308: dp3 r2.x, r7.xyzx, r1.xyzx
    let t201 = dot(r7.xyz, r1.xyz);
    r2i.x = bitcast<i32>(t201);
    // 309: mad_sat r2.y, r2.x, l(-3.49999994e-01), l(9.49999988e-01)
    let t202 = saturate(bitcast<f32>(r2i.x) * -0.35 + 0.95);
    r2i.y = bitcast<i32>(t202);
    // 310: add r2.x, -r2.x, l(1.00000000e+00)
    let t203 = (-bitcast<f32>(r2i.x)) + 1.0;
    r2i.x = bitcast<i32>(t203);
    // 311: max r2.x, r2.x, l(9.99999975e-05)
    let t204 = max(bitcast<f32>(r2i.x), 0.0001);
    r2i.x = bitcast<i32>(t204);
    // 312: mad r3.xyz, r0.xzwx, r2.y, -r0.xzwx
    let t205 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + (-vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3.x = t205.x;
    r3.y = t205.y;
    r3.z = t205.z;
    // 313: mul r2.y, cb3[19].x, l(3.00000012e-01)
    let t206 = m.ext[19].x * 0.3;
    r2i.y = bitcast<i32>(t206);
    // 314: max r2.y, r2.y, cb3[21].w
    let t207 = max(bitcast<f32>(r2i.y), m.ext[21].w);
    r2i.y = bitcast<i32>(t207);
    // 315: mad r0.xzw, r2.y, r3.xxyz, r0.xxzw
    let t208 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * r3.xyz + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0.x = t208.x;
    r0i.z = bitcast<i32>(t208.y);
    r0i.w = bitcast<i32>(t208.z);
    // 316: dp3 r2.y, cb0[6].xyzx, cb0[6].xyzx
    let t209 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r2i.y = bitcast<i32>(t209);
    // 317: max r2.y, r2.y, l(1.17549435e-38)
    let t210 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t210);
    // 318: rsq r2.y, r2.y
    let t211 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t211);
    // 319: mad r3.xyz, cb0[6].xyzx, r2.y, r7.xyzx
    let t212 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + r7.xyz;
    r3.x = t212.x;
    r3.y = t212.y;
    r3.z = t212.z;
    // 320: dp3 r2.z, r3.xyzx, r3.xyzx
    let t213 = dot(r3.xyz, r3.xyz);
    r2i.z = bitcast<i32>(t213);
    // 321: max r2.z, r2.z, l(1.17549435e-38)
    let t214 = max(bitcast<f32>(r2i.z), 1.1754944e-38);
    r2i.z = bitcast<i32>(t214);
    // 322: rsq r2.z, r2.z
    let t215 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t215);
    // 323: mul r3.xyz, r2.z, r3.xyzx
    let t216 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r3.xyz;
    r3.x = t216.x;
    r3.y = t216.y;
    r3.z = t216.z;
    // 324: dp3 r2.z, r3.xyzx, r1.xyzx
    let t217 = dot(r3.xyz, r1.xyz);
    r2i.z = bitcast<i32>(t217);
    // 325: add r2.z, r2.z, l(-9.49999988e-01)
    let t218 = bitcast<f32>(r2i.z) + -0.95;
    r2i.z = bitcast<i32>(t218);
    // 326: mul_sat r2.z, r2.z, l(3.00000000e+00)
    let t219 = saturate(bitcast<f32>(r2i.z) * 3.0);
    r2i.z = bitcast<i32>(t219);
    // 327: mul r3.xyz, r2.y, cb0[6].xyzx
    let t220 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r3.x = t220.x;
    r3.y = t220.y;
    r3.z = t220.z;
    // 328: mad r4.xyz, cb0[6].xyzx, r2.y, -r7.xyzx
    let t221 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + (-r7.xyz);
    r4i.x = bitcast<i32>(t221.x);
    r4i.y = bitcast<i32>(t221.y);
    r4i.z = bitcast<i32>(t221.z);
    // 329: mad r5.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r7.xyzx
    let t222 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + r7.xyz;
    r5i.x = bitcast<i32>(t222.x);
    r5i.y = bitcast<i32>(t222.y);
    r5i.z = bitcast<i32>(t222.z);
    // 330: dp3 r2.y, r5.xyzx, r5.xyzx
    let t223 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r2i.y = bitcast<i32>(t223);
    // 331: max r2.y, r2.y, l(1.17549435e-38)
    let t224 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t224);
    // 332: rsq r2.y, r2.y
    let t225 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t225);
    // 333: mul r5.xyz, r2.y, r5.xyzx
    let t226 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t226.x);
    r5i.y = bitcast<i32>(t226.y);
    r5i.z = bitcast<i32>(t226.z);
    // 334: dp3 r2.y, r5.xyzx, r1.xyzx
    let t227 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r1.xyz);
    r2i.y = bitcast<i32>(t227);
    // 335: mad_sat r2.y, r2.y, l(-3.00000012e-01), l(1.50000006e-01)
    let t228 = saturate(bitcast<f32>(r2i.y) * -0.3 + 0.15);
    r2i.y = bitcast<i32>(t228);
    // 336: max r2.y, r2.y, r2.z
    let t229 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.y = bitcast<i32>(t229);
    // 337: mad r5.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t230 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r5i.x = bitcast<i32>(t230.x);
    r5i.y = bitcast<i32>(t230.y);
    r5i.z = bitcast<i32>(t230.z);
    // 338: mul r5.xyz, r2.y, r5.xyzx
    let t231 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t231.x);
    r5i.y = bitcast<i32>(t231.y);
    r5i.z = bitcast<i32>(t231.z);
    // 339: sample_indexable(texture2d) r2.y, r6.xyxx, t3.xyzw, s6
    let t232 = ac_sample(detail_tex, 2u, r6.xy, vec4<f32>(0.0)).y;
    r2i.y = bitcast<i32>(t232);
    // 340: add r2.yz, -r2.y, l(0.00000000e+00, 1.00000000e+00, 8.00000012e-01, 0.00000000e+00)
    let t233 = (-vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec2<f32>(1.0, 0.8);
    r2i.y = bitcast<i32>(t233.x);
    r2i.z = bitcast<i32>(t233.y);
    // 341: mul r2.z, r2.z, l(1.66666663e+00)
    let t234 = bitcast<f32>(r2i.z) * 1.6666666;
    r2i.z = bitcast<i32>(t234);
    // 342: add r2.y, -r2.y, l(1.00000000e+00)
    let t235 = (-bitcast<f32>(r2i.y)) + 1.0;
    r2i.y = bitcast<i32>(t235);
    // 343: mul r5.xyz, r2.z, r5.xyzx
    let t236 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t236.x);
    r5i.y = bitcast<i32>(t236.y);
    r5i.z = bitcast<i32>(t236.z);
    // 344: mad_sat r0.xzw, cb3[21].w, r5.xxyz, r0.xxzw
    let t237 = saturate(m.ext[21].www * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0.x = t237.x;
    r0i.z = bitcast<i32>(t237.y);
    r0i.w = bitcast<i32>(t237.z);
    // 345: ge r2.z, r0.z, r0.w
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.w));
    // 346: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 347: mov r5.xy, r0.wzww
    let t238 = r0i.wz;
    r5i.x = t238.x;
    r5i.y = t238.y;
    // 348: add r8.xy, r0.zwzz, -r5.xyxx
    let t239 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + (-vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r8i.x = bitcast<i32>(t239.x);
    r8i.y = bitcast<i32>(t239.y);
    // 349: mov r5.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t240 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r5i.z = t240.x;
    r5i.w = t240.y;
    // 350: mov r8.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t241 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r8i.z = t241.x;
    r8i.w = t241.y;
    // 351: mad r5.xyzw, r2.z, r8.xywz, r5.xywz
    let t242 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.w), bitcast<f32>(r8i.z)) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t242.x);
    r5i.y = bitcast<i32>(t242.y);
    r5i.z = bitcast<i32>(t242.z);
    r5i.w = bitcast<i32>(t242.w);
    // 352: ge r2.z, r0.x, r5.x
    r2i.z = select(i32(0i), i32(-1i), r0.x >= bitcast<f32>(r5i.x));
    // 353: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 354: mov r8.z, r5.w
    r8i.z = r5i.w;
    // 355: mov r5.w, r0.x
    r5i.w = bitcast<i32>(r0.x);
    // 356: mov r8.xyw, r5.wywx
    let t243 = r5i.wyx;
    r8i.x = t243.x;
    r8i.y = t243.y;
    r8i.w = t243.z;
    // 357: add r8.xyzw, -r5.xyzw, r8.xyzw
    let t244 = (-vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t244.x);
    r8i.y = bitcast<i32>(t244.y);
    r8i.z = bitcast<i32>(t244.z);
    r8i.w = bitcast<i32>(t244.w);
    // 358: mad r5.xyzw, r2.z, r8.xyzw, r5.xyzw
    let t245 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t245.x);
    r5i.y = bitcast<i32>(t245.y);
    r5i.z = bitcast<i32>(t245.z);
    r5i.w = bitcast<i32>(t245.w);
    // 359: min r2.z, r5.y, r5.w
    let t246 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.w));
    r2i.z = bitcast<i32>(t246);
    // 360: add r2.z, -r2.z, r5.x
    let t247 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r5i.x);
    r2i.z = bitcast<i32>(t247);
    // 361: mad r3.w, r2.z, l(6.00000000e+00), l(1.00000001e-10)
    let t248 = bitcast<f32>(r2i.z) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t248);
    // 362: add r4.w, -r5.y, r5.w
    let t249 = (-bitcast<f32>(r5i.y)) + bitcast<f32>(r5i.w);
    r4i.w = bitcast<i32>(t249);
    // 363: div r3.w, r4.w, r3.w
    let t250 = bitcast<f32>(r4i.w) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t250);
    // 364: add r3.w, r3.w, r5.z
    let t251 = bitcast<f32>(r3i.w) + bitcast<f32>(r5i.z);
    r3i.w = bitcast<i32>(t251);
    // 365: add r5.yzw, |r3.w|, l(0.00000000e+00, 9.90000010e-01, 6.56666696e-01, 3.23333353e-01)
    let t252 = abs(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r5i.y = bitcast<i32>(t252.x);
    r5i.z = bitcast<i32>(t252.y);
    r5i.w = bitcast<i32>(t252.z);
    // 366: frc r5.yzw, r5.yyzw
    let t253 = fract(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)));
    r5i.y = bitcast<i32>(t253.x);
    r5i.z = bitcast<i32>(t253.y);
    r5i.w = bitcast<i32>(t253.z);
    // 367: mad r5.yzw, r5.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t254 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r5i.y = bitcast<i32>(t254.x);
    r5i.z = bitcast<i32>(t254.y);
    r5i.w = bitcast<i32>(t254.z);
    // 368: add_sat r5.yzw, |r5.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t255 = saturate(abs(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r5i.y = bitcast<i32>(t255.x);
    r5i.z = bitcast<i32>(t255.y);
    r5i.w = bitcast<i32>(t255.z);
    // 369: add r5.yzw, r5.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t256 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.y = bitcast<i32>(t256.x);
    r5i.z = bitcast<i32>(t256.y);
    r5i.w = bitcast<i32>(t256.z);
    // 370: add r3.w, r5.x, l(1.00000001e-10)
    let t257 = bitcast<f32>(r5i.x) + 1.0e-10;
    r3i.w = bitcast<i32>(t257);
    // 371: div r2.z, r2.z, r3.w
    let t258 = bitcast<f32>(r2i.z) / bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t258);
    // 372: mad r3.w, r2.z, l(5.00000000e-01), l(5.00000000e-01)
    let t259 = bitcast<f32>(r2i.z) * 0.5 + 0.5;
    r3i.w = bitcast<i32>(t259);
    // 373: add_sat r2.z, r2.z, r2.z
    let t260 = saturate(bitcast<f32>(r2i.z) + bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t260);
    // 374: mul r4.w, r5.x, l(5.00000000e+01)
    let t261 = bitcast<f32>(r5i.x) * 50.0;
    r4i.w = bitcast<i32>(t261);
    // 375: mad r5.x, r5.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t262 = bitcast<f32>(r5i.x) * -0.4 + 1.2;
    r5i.x = bitcast<i32>(t262);
    // 376: min r4.w, r4.w, l(1.00000000e+00)
    let t263 = min(bitcast<f32>(r4i.w), 1.0);
    r4i.w = bitcast<i32>(t263);
    // 377: mul r3.w, r3.w, r4.w
    let t264 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t264);
    // 378: mul_sat r3.w, r5.x, r3.w
    let t265 = saturate(bitcast<f32>(r5i.x) * bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t265);
    // 379: mad r5.xyz, r3.w, r5.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t266 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t266.x);
    r5i.y = bitcast<i32>(t266.y);
    r5i.z = bitcast<i32>(t266.z);
    // 380: mad r5.xyz, r5.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t267 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r5i.x = bitcast<i32>(t267.x);
    r5i.y = bitcast<i32>(t267.y);
    r5i.z = bitcast<i32>(t267.z);
    // 381: mad r5.xyz, r2.z, r5.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t268 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r5i.x = bitcast<i32>(t268.x);
    r5i.y = bitcast<i32>(t268.y);
    r5i.z = bitcast<i32>(t268.z);
    // 382: dp3 r2.z, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t269 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t269);
    // 383: add r8.xyz, -r5.xyzx, r2.z
    let t270 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r8i.x = bitcast<i32>(t270.x);
    r8i.y = bitcast<i32>(t270.y);
    r8i.z = bitcast<i32>(t270.z);
    // 384: mad r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t271 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r8i.x = bitcast<i32>(t271.x);
    r8i.y = bitcast<i32>(t271.y);
    r8i.z = bitcast<i32>(t271.z);
    // 385: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t272 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t272.x);
    r8i.y = bitcast<i32>(t272.y);
    r8i.z = bitcast<i32>(t272.z);
    // 386: add r9.xyz, r7.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t273 = r7.xyz + vec3<f32>(0.0, 0.36, -0.03);
    r9i.x = bitcast<i32>(t273.x);
    r9i.y = bitcast<i32>(t273.y);
    r9i.z = bitcast<i32>(t273.z);
    // 387: dp3 r2.z, r9.xyzx, r9.xyzx
    let t274 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r2i.z = bitcast<i32>(t274);
    // 388: rsq r2.z, r2.z
    let t275 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t275);
    // 389: mul r9.xyz, r2.z, r9.xyzx
    let t276 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t276.x);
    r9i.y = bitcast<i32>(t276.y);
    r9i.z = bitcast<i32>(t276.z);
    // 390: dp3 r2.z, r9.xyzx, r1.xyzx
    let t277 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), r1.xyz);
    r2i.z = bitcast<i32>(t277);
    // 391: add r2.z, r2.z, l(1.00000000e+00)
    let t278 = bitcast<f32>(r2i.z) + 1.0;
    r2i.z = bitcast<i32>(t278);
    // 392: mad_sat r9.y, r2.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t279 = saturate(bitcast<f32>(r2i.z) * -0.5 + 1.0);
    r9i.y = bitcast<i32>(t279);
    // 393: mul r2.z, r9.y, l(5.00000000e-01)
    let t280 = bitcast<f32>(r9i.y) * 0.5;
    r2i.z = bitcast<i32>(t280);
    // 394: mad r8.xyz, r2.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t281 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t281.x);
    r8i.y = bitcast<i32>(t281.y);
    r8i.z = bitcast<i32>(t281.z);
    // 395: mul r0.xzw, r0.xxzw, r8.xxyz
    let t282 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r0.x = t282.x;
    r0i.z = bitcast<i32>(t282.y);
    r0i.w = bitcast<i32>(t282.z);
    // 396: mad r0.xzw, r0.xxzw, l(9.80000019e-01, 0.00000000e+00, 9.80000019e-01, 9.80000019e-01), l(9.99999978e-03, 0.00000000e+00, 9.99999978e-03, 9.99999978e-03)
    let t283 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r0.x = t283.x;
    r0i.z = bitcast<i32>(t283.y);
    r0i.w = bitcast<i32>(t283.z);
    // 397: add r2.z, r0.z, r0.x
    let t284 = bitcast<f32>(r0i.z) + r0.x;
    r2i.z = bitcast<i32>(t284);
    // 398: add r2.z, r0.w, r2.z
    let t285 = bitcast<f32>(r0i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t285);
    // 399: mad r8.xyz, r2.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t286 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t286.x);
    r8i.y = bitcast<i32>(t286.y);
    r8i.z = bitcast<i32>(t286.z);
    // 400: sample_c_lz_indexable(texture2d) r2.z, v3.xyxx, t14.x, s0, v3.z
    let t287 = ac_shadow;
    r2i.z = bitcast<i32>(t287);
    // 401: add r3.w, -cb2[27].x, l(1.00000000e+00)
    let t288 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r3i.w = bitcast<i32>(t288);
    // 402: mad r2.z, r2.z, cb2[27].x, r3.w
    let t289 = bitcast<f32>(r2i.z) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t289);
    // 403: ge r3.w, l(0.00000000e+00), v3.z
    r3i.w = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 404: ge r4.w, v3.z, l(1.00000000e+00)
    r4i.w = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 405: or r3.w, r3.w, r4.w
    r3i.w = r3i.w | r4i.w;
    // 406: movc r2.z, r3.w, l(1.00000000e+00), r2.z
    r2i.z = select(r2i.z, bitcast<i32>(1.0), (r3i.w != i32(0i)));
    // 407: mul r2.z, r2.z, cb1[11].z
    let t290 = bitcast<f32>(r2i.z) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r2i.z = bitcast<i32>(t290);
    // 408: dp3 r3.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t291 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r3i.w = bitcast<i32>(t291);
    // 409: mul_sat r3.w, r3.w, l(1.00000000e+01)
    let t292 = saturate(bitcast<f32>(r3i.w) * 10.0);
    r3i.w = bitcast<i32>(t292);
    // 410: mad r4.w, r3.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t293 = bitcast<f32>(r3i.w) * -2.0 + 3.0;
    r4i.w = bitcast<i32>(t293);
    // 411: mul r3.w, r3.w, r3.w
    let t294 = bitcast<f32>(r3i.w) * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t294);
    // 412: mul r3.w, r3.w, r4.w
    let t295 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t295);
    // 413: min r3.w, r3.w, l(1.00000000e+00)
    let t296 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t296);
    // 414: mad r4.xyz, r3.w, r4.xyzx, r7.xyzx
    let t297 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r7.xyz;
    r4i.x = bitcast<i32>(t297.x);
    r4i.y = bitcast<i32>(t297.y);
    r4i.z = bitcast<i32>(t297.z);
    // 415: dp3 r3.w, r4.xyzx, r1.xyzx
    let t298 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), r1.xyz);
    r3i.w = bitcast<i32>(t298);
    // 416: mov_sat r4.x, r3.w
    let t299 = saturate(bitcast<f32>(r3i.w));
    r4i.x = bitcast<i32>(t299);
    // 417: max r4.y, cb3[23].z, l(1.00000005e-03)
    let t300 = max(m.ext[23].z, 0.001);
    r4i.y = bitcast<i32>(t300);
    // 418: min r4.y, r4.y, l(1.00000000e+00)
    let t301 = min(bitcast<f32>(r4i.y), 1.0);
    r4i.y = bitcast<i32>(t301);
    // 419: mul r4.z, r2.y, r4.y
    let t302 = bitcast<f32>(r2i.y) * bitcast<f32>(r4i.y);
    r4i.z = bitcast<i32>(t302);
    // 420: mad_sat r2.y, -r2.y, r4.y, l(1.00000000e+00)
    let t303 = saturate((-bitcast<f32>(r2i.y)) * bitcast<f32>(r4i.y) + 1.0);
    r2i.y = bitcast<i32>(t303);
    // 421: mul r4.y, r4.z, cb3[10].z
    let t304 = bitcast<f32>(r4i.z) * m.ext[10].z;
    r4i.y = bitcast<i32>(t304);
    // 422: mov_sat r4.y, r4.y
    let t305 = saturate(bitcast<f32>(r4i.y));
    r4i.y = bitcast<i32>(t305);
    // 423: add r4.y, -r4.y, l(1.00000000e+00)
    let t306 = (-bitcast<f32>(r4i.y)) + 1.0;
    r4i.y = bitcast<i32>(t306);
    // 424: mul r4.x, r4.y, r4.x
    let t307 = bitcast<f32>(r4i.y) * bitcast<f32>(r4i.x);
    r4i.x = bitcast<i32>(t307);
    // 425: mul r4.x, r4.x, l(9.52381015e-01)
    let t308 = bitcast<f32>(r4i.x) * 0.952381;
    r4i.x = bitcast<i32>(t308);
    // 426: sample_indexable(texture2d) r4.x, r4.x, t11.yxzw, s12
    let t309 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)), 0.0).y;
    r4i.x = bitcast<i32>(t309);
    // 427: add r4.w, -r4.x, l(1.00000000e+00)
    let t310 = (-bitcast<f32>(r4i.x)) + 1.0;
    r4i.w = bitcast<i32>(t310);
    // 428: mul_sat r2.z, r2.z, r4.w
    let t311 = saturate(bitcast<f32>(r2i.z) * bitcast<f32>(r4i.w));
    r2i.z = bitcast<i32>(t311);
    // 429: mad r4.w, r2.z, l(6.99999988e-01), l(3.00000012e-01)
    let t312 = bitcast<f32>(r2i.z) * 0.7 + 0.3;
    r4i.w = bitcast<i32>(t312);
    // 430: add r6.zw, r2.z, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t313 = vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + vec2<f32>(-0.7, -0.3);
    r6.z = t313.x;
    r6.w = t313.y;
    // 431: mul_sat r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t314 = saturate(r6.zw * vec2<f32>(-2.5000002, 2.5000002));
    r6.z = t314.x;
    r6.w = t314.y;
    // 432: max r2.z, cb0[7].y, cb0[7].x
    let t315 = max(ac_light_color().y, ac_light_color().x);
    r2i.z = bitcast<i32>(t315);
    // 433: max r2.z, r2.z, cb0[7].z
    let t316 = max(bitcast<f32>(r2i.z), ac_light_color().z);
    r2i.z = bitcast<i32>(t316);
    // 434: add r2.z, r2.z, l(1.00000001e-07)
    let t317 = bitcast<f32>(r2i.z) + 1.0e-7;
    r2i.z = bitcast<i32>(t317);
    // 435: div r10.xyz, cb0[7].xyzx, r2.z
    let t318 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r10.x = t318.x;
    r10.y = t318.y;
    r10.z = t318.z;
    // 436: max r2.z, r2.z, l(0.00000000e+00)
    let t319 = max(bitcast<f32>(r2i.z), 0.0);
    r2i.z = bitcast<i32>(t319);
    // 437: max r11.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t320 = max(r10.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r11.x = t320.x;
    r11.y = t320.y;
    r11.z = t320.z;
    // 438: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t321 = min(r11.xyz, vec3<f32>(999.0, 999.0, 999.0));
    r11.x = t321.x;
    r11.y = t321.y;
    r11.z = t321.z;
    // 439: ge r5.w, r11.y, r11.z
    r5i.w = select(i32(0i), i32(-1i), r11.y >= r11.z);
    // 440: and r5.w, r5.w, l(1065353216)
    r5i.w = r5i.w & 1065353216i;
    // 441: add r9.zw, -r11.zzzy, r11.yyyz
    let t322 = (-r11.zy) + r11.yz;
    r9i.z = bitcast<i32>(t322.x);
    r9.w = t322.y;
    // 442: mad r12.xy, r5.w, r9.zwzz, r11.zyzz
    let t323 = vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec2<f32>(bitcast<f32>(r9i.z), r9.w) + r11.zy;
    r12.x = t323.x;
    r12.y = t323.y;
    // 443: ge r5.w, r11.x, r12.x
    r5i.w = select(i32(0i), i32(-1i), r11.x >= r12.x);
    // 444: and r5.w, r5.w, l(1065353216)
    r5i.w = r5i.w & 1065353216i;
    // 445: mov r12.z, r11.x
    r12.z = r11.x;
    // 446: add r13.xyz, -r12.xyzx, r12.zyxz
    let t324 = (-r12.xyz) + r12.zyx;
    r13.x = t324.x;
    r13.y = t324.y;
    r13.z = t324.z;
    // 447: mad r12.xyz, r5.w, r13.xyzx, r12.xyzx
    let t325 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * r13.xyz + r12.xyz;
    r12.x = t325.x;
    r12.y = t325.y;
    r12.z = t325.z;
    // 448: min r5.w, r12.y, r12.z
    let t326 = min(r12.y, r12.z);
    r5i.w = bitcast<i32>(t326);
    // 449: add r5.w, -r5.w, r12.x
    let t327 = (-bitcast<f32>(r5i.w)) + r12.x;
    r5i.w = bitcast<i32>(t327);
    // 450: add r7.w, r12.x, l(1.00000001e-10)
    r7.w = r12.x + 1.0e-10;
    // 451: div r5.w, r5.w, r7.w
    let t328 = bitcast<f32>(r5i.w) / r7.w;
    r5i.w = bitcast<i32>(t328);
    // 452: mad r7.w, r5.w, l(2.50000000e-01), l(1.00000000e+00)
    r7.w = bitcast<f32>(r5i.w) * 0.25 + 1.0;
    // 453: mov_sat r5.w, r5.w
    let t329 = saturate(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t329);
    // 454: dp3 r8.w, r11.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t330 = dot(r11.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r8i.w = bitcast<i32>(t330);
    // 455: mad r8.w, r8.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t331 = bitcast<f32>(r8i.w) * -0.3 + 0.3;
    r8i.w = bitcast<i32>(t331);
    // 456: max r8.w, r2.z, r8.w
    let t332 = max(bitcast<f32>(r2i.z), bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t332);
    // 457: mul r11.xyz, r8.w, r11.xyzx
    let t333 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r11.xyz;
    r11.x = t333.x;
    r11.y = t333.y;
    r11.z = t333.z;
    // 458: mul r11.xyz, r7.w, r11.xyzx
    let t334 = r7.www * r11.xyz;
    r11.x = t334.x;
    r11.y = t334.y;
    r11.z = t334.z;
    // 459: log r12.xyz, r11.xyzx
    let t335 = log2(r11.xyz);
    r12.x = t335.x;
    r12.y = t335.y;
    r12.z = t335.z;
    // 460: mov_sat r11.xyz, r11.xyzx
    let t336 = saturate(r11.xyz);
    r11.x = t336.x;
    r11.y = t336.y;
    r11.z = t336.z;
    // 461: mul r13.xyz, r12.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t337 = r12.xyz * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13.x = t337.x;
    r13.y = t337.y;
    r13.z = t337.z;
    // 462: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t338 = max(r12.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r12.x = t338.x;
    r12.y = t338.y;
    r12.z = t338.z;
    // 463: min r12.xyz, r12.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t339 = min(r12.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r12.x = t339.x;
    r12.y = t339.y;
    r12.z = t339.z;
    // 464: add r12.xyz, r11.xyzx, r12.xyzx
    let t340 = r11.xyz + r12.xyz;
    r12.x = t340.x;
    r12.y = t340.y;
    r12.z = t340.z;
    // 465: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t341 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t341.x;
    r13.y = t341.y;
    r13.z = t341.z;
    // 466: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t342 = min(r13.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r13.x = t342.x;
    r13.y = t342.y;
    r13.z = t342.z;
    // 467: add r11.xyz, r11.xyzx, r13.xyzx
    let t343 = r11.xyz + r13.xyz;
    r11.x = t343.x;
    r11.y = t343.y;
    r11.z = t343.z;
    // 468: dp3 r7.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r11.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 469: mad r7.w, r7.w, l(8.00000012e-01), l(2.00000003e-01)
    r7.w = r7.w * 0.8 + 0.2;
    // 470: mul r4.w, r4.w, r7.w
    let t344 = bitcast<f32>(r4i.w) * r7.w;
    r4i.w = bitcast<i32>(t344);
    // 471: min r9.zw, r4.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+01)
    let t345 = min(vec2<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)), vec2<f32>(1.0, 10.0));
    r9i.z = bitcast<i32>(t345.x);
    r9.w = t345.y;
    // 472: add r4.w, r9.w, l(-1.00000000e+00)
    let t346 = r9.w + -1.0;
    r4i.w = bitcast<i32>(t346);
    // 473: mul r4.w, r4.w, l(1.11111112e-01)
    let t347 = bitcast<f32>(r4i.w) * 0.11111111;
    r4i.w = bitcast<i32>(t347);
    // 474: max r4.w, r4.w, l(0.00000000e+00)
    let t348 = max(bitcast<f32>(r4i.w), 0.0);
    r4i.w = bitcast<i32>(t348);
    // 475: mad r13.xyzw, r9.z, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r13 = vec4<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 476: add r14.xyz, -r13.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t349 = (-r13.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r14.x = t349.x;
    r14.y = t349.y;
    r14.z = t349.z;
    // 477: mad r13.xyz, r4.w, r14.xyzx, r13.xyzx
    let t350 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r14.xyz + r13.xyz;
    r13.x = t350.x;
    r13.y = t350.y;
    r13.z = t350.z;
    // 478: add r13.xyz, r8.y, r13.xyzx
    let t351 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r13.xyz;
    r13.x = t351.x;
    r13.y = t351.y;
    r13.z = t351.z;
    // 479: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t352 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t352.x;
    r13.y = t352.y;
    r13.z = t352.z;
    // 480: add r5.xyz, r5.xyzx, -r13.xyzx
    let t353 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + (-r13.xyz);
    r5i.x = bitcast<i32>(t353.x);
    r5i.y = bitcast<i32>(t353.y);
    r5i.z = bitcast<i32>(t353.z);
    // 481: add r4.w, r3.w, r13.w
    let t354 = bitcast<f32>(r3i.w) + r13.w;
    r4i.w = bitcast<i32>(t354);
    // 482: add r7.w, r13.w, r13.w
    r7.w = r13.w + r13.w;
    // 483: mad r8.yw, r9.z, l(0.00000000e+00, 2.00000003e-01, 0.00000000e+00, -8.99999976e-01), l(0.00000000e+00, 4.00000006e-01, 0.00000000e+00, 1.00000000e+00)
    let t355 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r8i.y = bitcast<i32>(t355.x);
    r8i.w = bitcast<i32>(t355.y);
    // 484: add r9.w, -r8.y, l(1.00000000e+00)
    r9.w = (-bitcast<f32>(r8i.y)) + 1.0;
    // 485: mul r4.w, r4.w, r9.w
    let t356 = bitcast<f32>(r4i.w) * r9.w;
    r4i.w = bitcast<i32>(t356);
    // 486: div r4.w, r4.w, r7.w
    let t357 = bitcast<f32>(r4i.w) / r7.w;
    r4i.w = bitcast<i32>(t357);
    // 487: add_sat r4.w, r4.w, r8.y
    let t358 = saturate(bitcast<f32>(r4i.w) + bitcast<f32>(r8i.y));
    r4i.w = bitcast<i32>(t358);
    // 488: min r4.w, r9.z, r4.w
    let t359 = min(bitcast<f32>(r9i.z), bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t359);
    // 489: mad r5.xyz, r4.w, r5.xyzx, r13.xyzx
    let t360 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + r13.xyz;
    r5i.x = bitcast<i32>(t360.x);
    r5i.y = bitcast<i32>(t360.y);
    r5i.z = bitcast<i32>(t360.z);
    // 490: dp3 r4.w, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t361 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r4i.w = bitcast<i32>(t361);
    // 491: add r14.xyz, -r5.xyzx, r4.w
    let t362 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w));
    r14.x = t362.x;
    r14.y = t362.y;
    r14.z = t362.z;
    // 492: dp2 r4.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t363 = dot(vec2<f32>(-0.1, -0.3), r10.xz);
    r4i.w = bitcast<i32>(t363);
    // 493: mul r7.w, cb3[15].y, l(8.99999976e-01)
    r7.w = m.ext[15].y * 0.9;
    // 494: mov_sat r7.w, r7.w
    r7.w = saturate(r7.w);
    // 495: mul r15.xy, r7.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t364 = r7.ww * vec2<f32>(-0.6, 0.8);
    r15.x = t364.x;
    r15.y = t364.y;
    // 496: mad r8.y, r4.z, l(-5.00000000e-01), r15.x
    let t365 = bitcast<f32>(r4i.z) * -0.5 + r15.x;
    r8i.y = bitcast<i32>(t365);
    // 497: add r4.w, r4.w, r8.y
    let t366 = bitcast<f32>(r4i.w) + bitcast<f32>(r8i.y);
    r4i.w = bitcast<i32>(t366);
    // 498: add r4.w, r4.w, l(3.00000012e-01)
    let t367 = bitcast<f32>(r4i.w) + 0.3;
    r4i.w = bitcast<i32>(t367);
    // 499: mad r5.xyz, r4.w, r14.xyzx, r5.xyzx
    let t368 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r14.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t368.x);
    r5i.y = bitcast<i32>(t368.y);
    r5i.z = bitcast<i32>(t368.z);
    // 500: mad r5.xyz, r5.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t369 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r5i.x = bitcast<i32>(t369.x);
    r5i.y = bitcast<i32>(t369.y);
    r5i.z = bitcast<i32>(t369.z);
    // 501: mul r4.w, r1.y, r1.y
    let t370 = r1.y * r1.y;
    r4i.w = bitcast<i32>(t370);
    // 502: mad r4.w, r1.x, r1.x, -r4.w
    let t371 = r1.x * r1.x + (-bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t371);
    // 503: mul r14.xyzw, r1.yzzx, r1.xyzz
    r14 = r1.yzzx * r1.xyzz;
    // 504: dp4 r16.x, cb1[28].xyzw, r14.xyzw
    r16.x = dot(ac_sh(3).xyzw, r14.xyzw);
    // 505: dp4 r16.y, cb1[29].xyzw, r14.xyzw
    r16.y = dot(ac_sh(4).xyzw, r14.xyzw);
    // 506: dp4 r16.z, cb1[30].xyzw, r14.xyzw
    r16.z = dot(ac_sh(5).xyzw, r14.xyzw);
    // 507: mad r14.xyz, cb1[31].xyzx, r4.w, r16.xyzx
    let t372 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) + r16.xyz;
    r14.x = t372.x;
    r14.y = t372.y;
    r14.z = t372.z;
    // 508: mov r1.w, l(1.00000000e+00)
    r1i.w = bitcast<i32>(1.0);
    // 509: dp4 r16.x, cb1[25].xyzw, r1.xyzw
    r16.x = dot(ac_sh(0).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 510: dp4 r16.y, cb1[26].xyzw, r1.xyzw
    r16.y = dot(ac_sh(1).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 511: dp4 r16.z, cb1[27].xyzw, r1.xyzw
    r16.z = dot(ac_sh(2).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 512: add r14.xyz, r14.xyzx, r16.xyzx
    let t373 = r14.xyz + r16.xyz;
    r14.x = t373.x;
    r14.y = t373.y;
    r14.z = t373.z;
    // 513: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t374 = max(r14.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t374.x;
    r14.y = t374.y;
    r14.z = t374.z;
    // 514: dp3 r1.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t375 = dot(r14.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t375);
    // 515: add r15.xzw, -r14.xxyz, r1.w
    let t376 = (-r14.xyz) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t376.x;
    r15.z = t376.y;
    r15.w = t376.z;
    // 516: mad_sat r14.xyz, r15.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r14.xyzx
    let t377 = saturate(r15.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r14.xyz);
    r14.x = t377.x;
    r14.y = t377.y;
    r14.z = t377.z;
    // 517: mad r1.w, -r4.z, cb3[10].z, l(1.00000000e+00)
    let t378 = (-bitcast<f32>(r4i.z)) * m.ext[10].z + 1.0;
    r1i.w = bitcast<i32>(t378);
    // 518: max r1.w, r1.w, l(7.50000000e-01)
    let t379 = max(bitcast<f32>(r1i.w), 0.75);
    r1i.w = bitcast<i32>(t379);
    // 519: min r1.w, r1.w, l(1.00000000e+00)
    let t380 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t380);
    // 520: mad r14.xyz, r14.xyzx, r1.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t381 = r14.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r14.x = t381.x;
    r14.y = t381.y;
    r14.z = t381.z;
    // 521: max r1.w, r12.y, r12.x
    let t382 = max(r12.y, r12.x);
    r1i.w = bitcast<i32>(t382);
    // 522: max r1.w, r12.z, r1.w
    let t383 = max(r12.z, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t383);
    // 523: min r1.w, r1.w, l(2.09999990e+00)
    let t384 = min(bitcast<f32>(r1i.w), 2.1);
    r1i.w = bitcast<i32>(t384);
    // 524: add r1.w, r1.w, l(-1.00000000e+00)
    let t385 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t385);
    // 525: mad r1.w, r1.w, l(4.54545438e-01), l(5.00000000e-01)
    let t386 = bitcast<f32>(r1i.w) * 0.45454544 + 0.5;
    r1i.w = bitcast<i32>(t386);
    // 526: max r1.w, r1.w, l(5.00000000e-01)
    let t387 = max(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t387);
    // 527: mad r12.xyz, r1.w, r14.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t388 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t388.x;
    r12.y = t388.y;
    r12.z = t388.z;
    // 528: mad r14.xyz, r4.z, l(-1.00000001e-01, -1.00000024e-01, -9.99999940e-02, 0.00000000e+00), l(1.00000001e-01, 1.00000000e+00, 5.00000000e-01, 0.00000000e+00)
    let t389 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(-0.1, -0.100000024, -0.099999994) + vec3<f32>(0.1, 1.0, 0.5);
    r14.x = t389.x;
    r14.y = t389.y;
    r14.z = t389.z;
    // 529: add r1.w, -r14.x, r14.y
    let t390 = (-r14.x) + r14.y;
    r1i.w = bitcast<i32>(t390);
    // 530: mad r14.xyw, r12.xyxz, r1.w, r14.x
    let t391 = r12.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r14.xxx;
    r14.x = t391.x;
    r14.y = t391.y;
    r14.w = t391.z;
    // 531: add r15.xzw, -r5.xxyz, r14.xxyw
    let t392 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + r14.xyw;
    r15.x = t392.x;
    r15.z = t392.y;
    r15.w = t392.z;
    // 532: mov_sat r14.xyw, r14.xyxw
    let t393 = saturate(r14.xyw);
    r14.x = t393.x;
    r14.y = t393.y;
    r14.w = t393.z;
    // 533: mul r16.xyz, r2.z, r10.xyzx
    let t394 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r10.xyz;
    r16.x = t394.x;
    r16.y = t394.y;
    r16.z = t394.z;
    // 534: max r1.w, r16.y, r16.x
    let t395 = max(r16.y, r16.x);
    r1i.w = bitcast<i32>(t395);
    // 535: max r1.w, r16.z, r1.w
    let t396 = max(r16.z, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t396);
    // 536: mul r1.w, r1.w, r2.z
    let t397 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.z);
    r1i.w = bitcast<i32>(t397);
    // 537: max r1.w, r1.w, l(0.00000000e+00)
    let t398 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t398);
    // 538: min r1.w, r1.w, l(2.00000000e+00)
    let t399 = min(bitcast<f32>(r1i.w), 2.0);
    r1i.w = bitcast<i32>(t399);
    // 539: add r1.w, r1.w, l(-1.00000000e+00)
    let t400 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t400);
    // 540: mad r1.w, r1.w, l(2.50000000e-01), l(5.00000000e-01)
    let t401 = bitcast<f32>(r1i.w) * 0.25 + 0.5;
    r1i.w = bitcast<i32>(t401);
    // 541: mad r5.xyz, r1.w, r15.xzwx, r5.xyzx
    let t402 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r15.xzw + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t402.x);
    r5i.y = bitcast<i32>(t402.y);
    r5i.z = bitcast<i32>(t402.z);
    // 542: mul r1.w, r2.x, r2.x
    let t403 = bitcast<f32>(r2i.x) * bitcast<f32>(r2i.x);
    r1i.w = bitcast<i32>(t403);
    // 543: mul r1.w, r1.w, r2.x
    let t404 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.x);
    r1i.w = bitcast<i32>(t404);
    // 544: mul r1.w, r1.w, l(2.50000000e-01)
    let t405 = bitcast<f32>(r1i.w) * 0.25;
    r1i.w = bitcast<i32>(t405);
    // 545: min r9.x, r1.w, l(1.00000000e+00)
    let t406 = min(bitcast<f32>(r1i.w), 1.0);
    r9i.x = bitcast<i32>(t406);
    // 546: movc r1.w, v12.x, l(1.00000000e+00), l(2.50000000e-01)
    r1i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 547: mul r9.xy, r1.w, r9.xyxx
    let t407 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r9i.x = bitcast<i32>(t407.x);
    r9i.y = bitcast<i32>(t407.y);
    // 548: mad r1.w, r7.w, l(6.70000017e-01), l(3.30000013e-01)
    let t408 = r7.w * 0.67 + 0.33;
    r1i.w = bitcast<i32>(t408);
    // 549: mul r15.xz, r9.xxyx, r1.w
    let t409 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) * vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t409.x;
    r15.z = t409.y;
    // 550: mad r9.xy, -r1.w, r9.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t410 = (-vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w))) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(1.0, 1.0);
    r9i.x = bitcast<i32>(t410.x);
    r9i.y = bitcast<i32>(t410.y);
    // 551: mad r16.xyz, r5.xyzx, r15.z, r9.y
    let t411 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * r15.zzz + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.y), bitcast<f32>(r9i.y));
    r16.x = t411.x;
    r16.y = t411.y;
    r16.z = t411.z;
    // 552: mad r9.xyw, r13.xyxz, r15.x, r9.x
    let t412 = r13.xyz * r15.xxx + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x));
    r9i.x = bitcast<i32>(t412.x);
    r9i.y = bitcast<i32>(t412.y);
    r9.w = t412.z;
    // 553: mul r9.xyw, r16.xyxz, r9.xyxw
    let t413 = r16.xyz * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r9i.x = bitcast<i32>(t413.x);
    r9i.y = bitcast<i32>(t413.y);
    r9.w = t413.z;
    // 554: add r1.w, -r14.z, l(1.00000000e+00)
    let t414 = (-r14.z) + 1.0;
    r1i.w = bitcast<i32>(t414);
    // 555: mad r12.xyz, r12.xyzx, r1.w, r14.z
    let t415 = r12.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r14.zzz;
    r12.x = t415.x;
    r12.y = t415.y;
    r12.z = t415.z;
    // 556: dp3 r1.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t416 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t416);
    // 557: add r15.xzw, -r12.xxyz, r1.w
    let t417 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t417.x;
    r15.z = t417.y;
    r15.w = t417.z;
    // 558: mad r1.w, r4.z, l(-2.50000000e-01), l(-2.50000000e-01)
    let t418 = bitcast<f32>(r4i.z) * -0.25 + -0.25;
    r1i.w = bitcast<i32>(t418);
    // 559: mad_sat r12.xyz, r1.w, r15.xzwx, r12.xyzx
    let t419 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r15.xzw + r12.xyz);
    r12.x = t419.x;
    r12.y = t419.y;
    r12.z = t419.z;
    // 560: mad r1.w, r3.w, l(8.00000012e-01), r1.y
    let t420 = bitcast<f32>(r3i.w) * 0.8 + r1.y;
    r1i.w = bitcast<i32>(t420);
    // 561: mad r1.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t421 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r1.xyz;
    r1.x = t421.x;
    r1.y = t421.y;
    r1.z = t421.z;
    // 562: add r15.xz, r3.w, l(5.00000000e-01, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t422 = vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + vec2<f32>(0.5, 1.0);
    r15.x = t422.x;
    r15.z = t422.y;
    // 563: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    let t423 = saturate(bitcast<f32>(r1i.w) * 0.5 + 0.3);
    r1i.w = bitcast<i32>(t423);
    // 564: mul r1.w, r4.y, r1.w
    let t424 = bitcast<f32>(r4i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t424);
    // 565: sample_indexable(texture2d) r1.w, r1.w, t11.xywz, s12
    let t425 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), 0.0).z;
    r1i.w = bitcast<i32>(t425);
    // 566: mul r1.w, r1.w, cb3[10].y
    let t426 = bitcast<f32>(r1i.w) * m.ext[10].y;
    r1i.w = bitcast<i32>(t426);
    // 567: mul r2.x, r4.x, cb3[10].x
    let t427 = bitcast<f32>(r4i.x) * m.ext[10].x;
    r2i.x = bitcast<i32>(t427);
    // 568: max r1.w, r1.w, r2.x
    let t428 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t428);
    // 569: max r2.x, r4.z, l(0.00000000e+00)
    let t429 = max(bitcast<f32>(r4i.z), 0.0);
    r2i.x = bitcast<i32>(t429);
    // 570: mul_sat r3.w, r4.z, cb3[17].y
    let t430 = saturate(bitcast<f32>(r4i.z) * m.ext[17].y);
    r3i.w = bitcast<i32>(t430);
    // 571: mul_sat r2.x, r2.x, cb3[10].w
    let t431 = saturate(bitcast<f32>(r2i.x) * m.ext[10].w);
    r2i.x = bitcast<i32>(t431);
    // 572: max r1.w, r1.w, r2.x
    let t432 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t432);
    // 573: max r1.w, r3.w, r1.w
    let t433 = max(bitcast<f32>(r3i.w), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t433);
    // 574: mad r2.x, r3.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t434 = bitcast<f32>(r3i.w) * -0.7 + 1.0;
    r2i.x = bitcast<i32>(t434);
    // 575: mad r4.yz, r6.zzwz, l(0.00000000e+00, -2.00000000e+00, -2.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 3.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t435 = r6.zw * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r4i.y = bitcast<i32>(t435.x);
    r4i.z = bitcast<i32>(t435.y);
    // 576: mul r6.zw, r6.zzzw, r6.zzzw
    let t436 = r6.zw * r6.zw;
    r6.z = t436.x;
    r6.w = t436.y;
    // 577: mul r4.yz, r4.yyzy, r6.zzwz
    let t437 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * r6.zw;
    r4i.y = bitcast<i32>(t437.x);
    r4i.z = bitcast<i32>(t437.y);
    // 578: min r4.yz, r4.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t438 = min(vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec2<f32>(1.0, 1.0));
    r4i.y = bitcast<i32>(t438.x);
    r4i.z = bitcast<i32>(t438.y);
    // 579: add r3.w, r1.w, r4.y
    let t439 = bitcast<f32>(r1i.w) + bitcast<f32>(r4i.y);
    r3i.w = bitcast<i32>(t439);
    // 580: min r1.w, r1.w, l(1.00000000e+00)
    let t440 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t440);
    // 581: min r3.w, r3.w, l(1.00000000e+00)
    let t441 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t441);
    // 582: mul r4.w, r9.z, r3.w
    let t442 = bitcast<f32>(r9i.z) * bitcast<f32>(r3i.w);
    r4i.w = bitcast<i32>(t442);
    // 583: mad r3.w, r15.y, -r3.w, l(1.00000000e+00)
    let t443 = r15.y * (-bitcast<f32>(r3i.w)) + 1.0;
    r3i.w = bitcast<i32>(t443);
    // 584: min r2.x, r2.x, r3.w
    let t444 = min(bitcast<f32>(r2i.x), bitcast<f32>(r3i.w));
    r2i.x = bitcast<i32>(t444);
    // 585: mul r2.x, r9.z, r2.x
    let t445 = bitcast<f32>(r9i.z) * bitcast<f32>(r2i.x);
    r2i.x = bitcast<i32>(t445);
    // 586: mul r3.w, r7.w, r4.w
    let t446 = r7.w * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t446);
    // 587: mul r4.w, r3.w, l(7.50000000e-01)
    let t447 = bitcast<f32>(r3i.w) * 0.75;
    r4i.w = bitcast<i32>(t447);
    // 588: mad r3.w, -r3.w, l(7.50000000e-01), l(1.00000000e+00)
    let t448 = (-bitcast<f32>(r3i.w)) * 0.75 + 1.0;
    r3i.w = bitcast<i32>(t448);
    // 589: mad r12.xyz, r12.xyzx, r4.w, r3.w
    let t449 = r12.xyz * vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r12.x = t449.x;
    r12.y = t449.y;
    r12.z = t449.z;
    // 590: mul r9.xyw, r9.xyxw, r12.xyxz
    let t450 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * r12.xyz;
    r9i.x = bitcast<i32>(t450.x);
    r9i.y = bitcast<i32>(t450.y);
    r9.w = t450.z;
    // 591: add r12.xyz, -r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t451 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t451.x;
    r12.y = t451.y;
    r12.z = t451.z;
    // 592: mad r5.xyz, r2.x, r12.xyzx, r5.xyzx
    let t452 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * r12.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t452.x);
    r5i.y = bitcast<i32>(t452.y);
    r5i.z = bitcast<i32>(t452.z);
    // 593: mul r5.xyz, r5.xyzx, r9.xywx
    let t453 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r5i.x = bitcast<i32>(t453.x);
    r5i.y = bitcast<i32>(t453.y);
    r5i.z = bitcast<i32>(t453.z);
    // 594: dp3 r2.x, r1.xyzx, r1.xyzx
    let t454 = dot(r1.xyz, r1.xyz);
    r2i.x = bitcast<i32>(t454);
    // 595: max r2.x, r2.x, l(1.17549435e-38)
    let t455 = max(bitcast<f32>(r2i.x), 1.1754944e-38);
    r2i.x = bitcast<i32>(t455);
    // 596: rsq r2.x, r2.x
    let t456 = inverseSqrt(bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t456);
    // 597: mul r1.xyz, r1.xyzx, r2.x
    let t457 = r1.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x));
    r1.x = t457.x;
    r1.y = t457.y;
    r1.z = t457.z;
    // 598: dp3 r1.x, r3.xyzx, r1.xyzx
    r1.x = dot(r3.xyz, r1.xyz);
    // 599: mad r3.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t458 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r3.x = t458.x;
    r3.y = t458.y;
    r3.z = t458.z;
    // 600: max r3.xyz, r3.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t459 = max(r3.xyz, vec3<f32>(-0.15, -0.15, -0.15));
    r3.x = t459.x;
    r3.y = t459.y;
    r3.z = t459.z;
    // 601: min r3.xyz, r3.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t460 = min(r3.xyz, vec3<f32>(0.15, 0.15, 0.15));
    r3.x = t460.x;
    r3.y = t460.y;
    r3.z = t460.z;
    // 602: add r3.xyz, r3.xyzx, r7.xyzx
    let t461 = r3.xyz + r7.xyz;
    r3.x = t461.x;
    r3.y = t461.y;
    r3.z = t461.z;
    // 603: add r1.x, r1.x, l(3.00000000e+00)
    r1.x = r1.x + 3.0;
    // 604: mul_sat r1.x, r1.x, l(2.50000000e-01)
    r1.x = saturate(r1.x * 0.25);
    // 605: mad r1.xyz, r11.xyzx, r1.x, -r13.xyzx
    let t462 = r11.xyz * r1.xxx + (-r13.xyz);
    r1.x = t462.x;
    r1.y = t462.y;
    r1.z = t462.z;
    // 606: mad r1.xyz, r9.z, r1.xyzx, r13.xyzx
    let t463 = vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * r1.xyz + r13.xyz;
    r1.x = t463.x;
    r1.y = t463.y;
    r1.z = t463.z;
    // 607: mov_sat r9.xyw, r1.xyxz
    let t464 = saturate(r1.xyz);
    r9i.x = bitcast<i32>(t464.x);
    r9i.y = bitcast<i32>(t464.y);
    r9.w = t464.z;
    // 608: add r1.xyz, r1.xyzx, -r9.xywx
    let t465 = r1.xyz + (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w));
    r1.x = t465.x;
    r1.y = t465.y;
    r1.z = t465.z;
    // 609: mad r1.xyz, r4.z, r1.xyzx, r9.xywx
    let t466 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r1.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r1.x = t466.x;
    r1.y = t466.y;
    r1.z = t466.z;
    // 610: mad r1.xyz, r14.xywx, r8.w, r1.xyzx
    let t467 = r14.xyw * vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + r1.xyz;
    r1.x = t467.x;
    r1.y = t467.y;
    r1.z = t467.z;
    // 611: add r12.xyz, -r9.xywx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t468 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w)) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r12.x = t468.x;
    r12.y = t468.y;
    r12.z = t468.z;
    // 612: mad_sat r12.xyz, r0.y, r12.xyzx, r9.xywx
    let t469 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w));
    r12.x = t469.x;
    r12.y = t469.y;
    r12.z = t469.z;
    // 613: dp3 r0.y, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t470 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.y = bitcast<i32>(t470);
    // 614: add r16.xyz, -r12.xyzx, r0.y
    let t471 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r16.x = t471.x;
    r16.y = t471.y;
    r16.z = t471.z;
    // 615: min r0.y, r2.z, l(1.00000000e+00)
    let t472 = min(bitcast<f32>(r2i.z), 1.0);
    r0i.y = bitcast<i32>(t472);
    // 616: add r2.x, r2.z, l(-1.00000000e+00)
    let t473 = bitcast<f32>(r2i.z) + -1.0;
    r2i.x = bitcast<i32>(t473);
    // 617: mad r12.xyz, r0.y, r16.xyzx, r12.xyzx
    let t474 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r16.xyz + r12.xyz;
    r12.x = t474.x;
    r12.y = t474.y;
    r12.z = t474.z;
    // 618: add r12.xyz, r12.xyzx, r14.xywx
    let t475 = r12.xyz + r14.xyw;
    r12.x = t475.x;
    r12.y = t475.y;
    r12.z = t475.z;
    // 619: max r0.y, r11.y, r11.x
    let t476 = max(r11.y, r11.x);
    r0i.y = bitcast<i32>(t476);
    // 620: max r0.y, r11.z, r0.y
    let t477 = max(r11.z, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t477);
    // 621: min r6.zw, r0.y, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+01, 7.00000000e+00)
    let t478 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), vec2<f32>(10.0, 7.0));
    r6.z = t478.x;
    r6.w = t478.y;
    // 622: add r0.y, r5.w, r6.w
    let t479 = bitcast<f32>(r5i.w) + r6.w;
    r0i.y = bitcast<i32>(t479);
    // 623: add r2.z, r6.z, l(-1.00000000e+00)
    let t480 = r6.z + -1.0;
    r2i.z = bitcast<i32>(t480);
    // 624: mul r3.w, r5.w, r9.z
    let t481 = bitcast<f32>(r5i.w) * bitcast<f32>(r9i.z);
    r3i.w = bitcast<i32>(t481);
    // 625: add r4.w, -r9.z, l(1.00000000e+00)
    let t482 = (-bitcast<f32>(r9i.z)) + 1.0;
    r4i.w = bitcast<i32>(t482);
    // 626: dp2 r5.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t483 = dot(vec2<f32>(0.2, 0.4), r10.xz);
    r5i.w = bitcast<i32>(t483);
    // 627: dp3 r6.z, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r6.z = dot(r10.xyz, vec3<f32>(0.8, 1.0, 0.6));
    // 628: mul_sat r3.w, r3.w, r6.z
    let t484 = saturate(bitcast<f32>(r3i.w) * r6.z);
    r3i.w = bitcast<i32>(t484);
    // 629: add r0.y, r0.y, r5.w
    let t485 = bitcast<f32>(r0i.y) + bitcast<f32>(r5i.w);
    r0i.y = bitcast<i32>(t485);
    // 630: add r0.y, r0.y, l(-8.00000012e-01)
    let t486 = bitcast<f32>(r0i.y) + -0.8;
    r0i.y = bitcast<i32>(t486);
    // 631: mad r0.y, r0.y, l(-1.61290333e-01), l(1.00000000e+00)
    let t487 = bitcast<f32>(r0i.y) * -0.16129033 + 1.0;
    r0i.y = bitcast<i32>(t487);
    // 632: max r0.y, r0.y, l(3.30000013e-01)
    let t488 = max(bitcast<f32>(r0i.y), 0.33);
    r0i.y = bitcast<i32>(t488);
    // 633: min r0.y, r0.y, l(1.00000000e+00)
    let t489 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t489);
    // 634: mul_sat r10.xyz, r0.y, r12.xyzx
    let t490 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyz);
    r10.x = t490.x;
    r10.y = t490.y;
    r10.z = t490.z;
    // 635: add r11.xyz, -r10.xyzx, r13.xyzx
    let t491 = (-r10.xyz) + r13.xyz;
    r11.x = t491.x;
    r11.y = t491.y;
    r11.z = t491.z;
    // 636: mad r10.xyw, r3.w, r11.yzyx, r10.yzyx
    let t492 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r11.yzx + r10.yzx;
    r10.x = t492.x;
    r10.y = t492.y;
    r10.w = t492.z;
    // 637: ge r0.y, r10.x, r10.y
    r0i.y = select(i32(0i), i32(-1i), r10.x >= r10.y);
    // 638: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 639: mov r12.xy, r10.yxyy
    let t493 = r10.yx;
    r12.x = t493.x;
    r12.y = t493.y;
    // 640: add r13.xy, r10.xyxx, -r12.xyxx
    let t494 = r10.xy + (-r12.xy);
    r13.x = t494.x;
    r13.y = t494.y;
    // 641: mov r12.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t495 = vec2<f32>(-1.0, 0.6666667);
    r12.z = t495.x;
    r12.w = t495.y;
    // 642: mov r13.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t496 = vec2<f32>(1.0, -1.0);
    r13.z = t496.x;
    r13.w = t496.y;
    // 643: mad r12.xyzw, r0.y, r13.xyzw, r12.xyzw
    r12 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r13.xyzw + r12.xyzw;
    // 644: ge r0.y, r10.w, r12.x
    r0i.y = select(i32(0i), i32(-1i), r10.w >= r12.x);
    // 645: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 646: mov r10.xyz, r12.xywx
    let t497 = r12.xyw;
    r10.x = t497.x;
    r10.y = t497.y;
    r10.z = t497.z;
    // 647: mov r12.xyw, r10.wywx
    let t498 = r10.wyx;
    r12.x = t498.x;
    r12.y = t498.y;
    r12.w = t498.z;
    // 648: add r12.xyzw, -r10.xyzw, r12.xyzw
    r12 = (-r10.xyzw) + r12.xyzw;
    // 649: mad r10.xyzw, r0.y, r12.xyzw, r10.xyzw
    r10 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyzw + r10.xyzw;
    // 650: min r0.y, r10.y, r10.w
    let t499 = min(r10.y, r10.w);
    r0i.y = bitcast<i32>(t499);
    // 651: add r0.y, -r0.y, r10.x
    let t500 = (-bitcast<f32>(r0i.y)) + r10.x;
    r0i.y = bitcast<i32>(t500);
    // 652: mad r3.w, r0.y, l(6.00000000e+00), l(1.00000001e-10)
    let t501 = bitcast<f32>(r0i.y) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t501);
    // 653: add r5.w, -r10.y, r10.w
    let t502 = (-r10.y) + r10.w;
    r5i.w = bitcast<i32>(t502);
    // 654: div r3.w, r5.w, r3.w
    let t503 = bitcast<f32>(r5i.w) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t503);
    // 655: add r3.w, r3.w, r10.z
    let t504 = bitcast<f32>(r3i.w) + r10.z;
    r3i.w = bitcast<i32>(t504);
    // 656: add r10.yzw, |r3.w|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t505 = abs(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10.y = t505.x;
    r10.z = t505.y;
    r10.w = t505.z;
    // 657: frc r10.yzw, r10.yyzw
    let t506 = fract(r10.yzw);
    r10.y = t506.x;
    r10.z = t506.y;
    r10.w = t506.z;
    // 658: mad r10.yzw, r10.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t507 = r10.yzw * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10.y = t507.x;
    r10.z = t507.y;
    r10.w = t507.z;
    // 659: add_sat r10.yzw, |r10.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t508 = saturate(abs(r10.yzw) + vec3<f32>(-1.0, -1.0, -1.0));
    r10.y = t508.x;
    r10.z = t508.y;
    r10.w = t508.z;
    // 660: add r10.yzw, r10.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t509 = r10.yzw + vec3<f32>(-1.0, -1.0, -1.0);
    r10.y = t509.x;
    r10.z = t509.y;
    r10.w = t509.z;
    // 661: add r3.w, r10.x, l(1.00000001e-10)
    let t510 = r10.x + 1.0e-10;
    r3i.w = bitcast<i32>(t510);
    // 662: div r0.y, r0.y, r3.w
    let t511 = bitcast<f32>(r0i.y) / bitcast<f32>(r3i.w);
    r0i.y = bitcast<i32>(t511);
    // 663: mad r10.yzw, r0.y, r10.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t512 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.yzw + vec3<f32>(1.0, 1.0, 1.0);
    r10.y = t512.x;
    r10.z = t512.y;
    r10.w = t512.z;
    // 664: ge r0.y, r1.y, r1.z
    r0i.y = select(i32(0i), i32(-1i), r1.y >= r1.z);
    // 665: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 666: add r3.w, -r1.z, r1.y
    let t513 = (-r1.z) + r1.y;
    r3i.w = bitcast<i32>(t513);
    // 667: mad r0.y, r0.y, r3.w, r1.z
    let t514 = bitcast<f32>(r0i.y) * bitcast<f32>(r3i.w) + r1.z;
    r0i.y = bitcast<i32>(t514);
    // 668: ge r3.w, r1.x, r0.y
    r3i.w = select(i32(0i), i32(-1i), r1.x >= bitcast<f32>(r0i.y));
    // 669: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 670: add r5.w, -r0.y, r1.x
    let t515 = (-bitcast<f32>(r0i.y)) + r1.x;
    r5i.w = bitcast<i32>(t515);
    // 671: mad r0.y, r3.w, r5.w, r0.y
    let t516 = bitcast<f32>(r3i.w) * bitcast<f32>(r5i.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t516);
    // 672: min r0.y, r10.x, r0.y
    let t517 = min(r10.x, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t517);
    // 673: dp3 r3.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t518 = dot(r1.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t518);
    // 674: add r11.xyz, -r1.xyzx, r3.w
    let t519 = (-r1.xyz) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r11.x = t519.x;
    r11.y = t519.y;
    r11.z = t519.z;
    // 675: mad r1.xyz, -r2.z, r11.xyzx, r1.xyzx
    let t520 = (-vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z))) * r11.xyz + r1.xyz;
    r1.x = t520.x;
    r1.y = t520.y;
    r1.z = t520.z;
    // 676: mad r10.xyz, r0.y, r10.yzwy, -r1.xyzx
    let t521 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.yzw + (-r1.xyz);
    r10.x = t521.x;
    r10.y = t521.y;
    r10.z = t521.z;
    // 677: mad_sat r0.y, r15.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t522 = saturate(r15.z * -0.5 + 1.0);
    r0i.y = bitcast<i32>(t522);
    // 678: add_sat r2.z, r15.x, r15.x
    let t523 = saturate(r15.x + r15.x);
    r2i.z = bitcast<i32>(t523);
    // 679: add r1.w, -r0.y, r1.w
    let t524 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t524);
    // 680: mul r3.w, r2.x, l(5.00000000e-01)
    let t525 = bitcast<f32>(r2i.x) * 0.5;
    r3i.w = bitcast<i32>(t525);
    // 681: max r3.w, r3.w, l(0.00000000e+00)
    let t526 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t526);
    // 682: min r3.w, r3.w, l(5.00000000e-01)
    let t527 = min(bitcast<f32>(r3i.w), 0.5);
    r3i.w = bitcast<i32>(t527);
    // 683: mad_sat r0.y, r3.w, r1.w, r0.y
    let t528 = saturate(bitcast<f32>(r3i.w) * bitcast<f32>(r1i.w) + bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t528);
    // 684: mov_sat r1.w, r2.x
    let t529 = saturate(bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t529);
    // 685: add_sat r2.x, -r2.x, l(1.00000000e+00)
    let t530 = saturate((-bitcast<f32>(r2i.x)) + 1.0);
    r2i.x = bitcast<i32>(t530);
    // 686: max r2.x, r2.x, r4.z
    let t531 = max(bitcast<f32>(r2i.x), bitcast<f32>(r4i.z));
    r2i.x = bitcast<i32>(t531);
    // 687: mul r1.w, r1.w, r4.y
    let t532 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.y);
    r1i.w = bitcast<i32>(t532);
    // 688: max r3.w, r4.y, r4.x
    let t533 = max(bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r3i.w = bitcast<i32>(t533);
    // 689: max r0.y, r0.y, r1.w
    let t534 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t534);
    // 690: mad r1.xyz, r0.y, r10.xyzx, r1.xyzx
    let t535 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.xyz + r1.xyz;
    r1.x = t535.x;
    r1.y = t535.y;
    r1.z = t535.z;
    // 691: mul r1.xyz, r1.xyzx, r5.xyzx
    let t536 = r1.xyz * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r1.x = t536.x;
    r1.y = t536.y;
    r1.z = t536.z;
    // 692: add r5.xyzw, cb0[20].yxyz, -cb1[3].yxyz
    let t537 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r5i.x = bitcast<i32>(t537.x);
    r5i.y = bitcast<i32>(t537.y);
    r5i.z = bitcast<i32>(t537.z);
    r5i.w = bitcast<i32>(t537.w);
    // 693: dp3 r0.y, r5.yzwy, r5.yzwy
    let t538 = dot(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)), vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)));
    r0i.y = bitcast<i32>(t538);
    // 694: sqrt r0.y, r0.y
    let t539 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t539);
    // 695: mad r1.w, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t540 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r1i.w = bitcast<i32>(t540);
    // 696: div_sat r0.y, r5.x, r0.y
    let t541 = saturate(bitcast<f32>(r5i.x) / bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t541);
    // 697: add r4.xy, r0.y, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t542 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec2<f32>(-0.5000076, -0.7499962);
    r4i.x = bitcast<i32>(t542.x);
    r4i.y = bitcast<i32>(t542.y);
    // 698: mul r4.xy, r4.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t543 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r4i.x = bitcast<i32>(t543.x);
    r4i.y = bitcast<i32>(t543.y);
    // 699: max r0.y, r1.w, l(0.00000000e+00)
    let t544 = max(bitcast<f32>(r1i.w), 0.0);
    r0i.y = bitcast<i32>(t544);
    // 700: mul r1.w, r2.w, cb3[19].z
    let t545 = r2.w * m.ext[19].z;
    r1i.w = bitcast<i32>(t545);
    // 701: mul r1.w, r1.w, cb3[19].w
    let t546 = bitcast<f32>(r1i.w) * m.ext[19].w;
    r1i.w = bitcast<i32>(t546);
    // 702: sqrt r4.z, r1.w
    let t547 = sqrt(bitcast<f32>(r1i.w));
    r4i.z = bitcast<i32>(t547);
    // 703: mul_sat r1.w, r1.w, l(4.00000000e+00)
    let t548 = saturate(bitcast<f32>(r1i.w) * 4.0);
    r1i.w = bitcast<i32>(t548);
    // 704: mul r1.w, r1.w, cb3[18].x
    let t549 = bitcast<f32>(r1i.w) * m.ext[18].x;
    r1i.w = bitcast<i32>(t549);
    // 705: add_sat r4.z, r4.z, cb3[17].w
    let t550 = saturate(bitcast<f32>(r4i.z) + m.ext[17].w);
    r4i.z = bitcast<i32>(t550);
    // 706: mul r0.y, r0.y, r4.z
    let t551 = bitcast<f32>(r0i.y) * bitcast<f32>(r4i.z);
    r0i.y = bitcast<i32>(t551);
    // 707: mad r5.xy, r0.y, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r6.xyxx
    let t552 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(0.001, 0.001) + r6.xy;
    r5i.x = bitcast<i32>(t552.x);
    r5i.y = bitcast<i32>(t552.y);
    // 708: sample_b_indexable(texture2d) r4.z, r5.xyxx, t4.xywz, s2, cb3[22].y
    let t553 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r4i.z = bitcast<i32>(t553);
    // 709: mul r5.x, r0.y, l(1.00000005e-03)
    let t554 = bitcast<f32>(r0i.y) * 0.001;
    r5i.x = bitcast<i32>(t554);
    // 710: mov r5.zw, -r5.x
    let t555 = (-vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)));
    r5i.z = bitcast<i32>(t555.x);
    r5i.w = bitcast<i32>(t555.y);
    // 711: mov r5.y, l(0)
    r5i.y = 0i;
    // 712: add r10.xyzw, r5.xzwy, r6.xyxy
    r10 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w), bitcast<f32>(r5i.y)) + r6.xyxy;
    // 713: sample_b_indexable(texture2d) r5.z, r10.xyxx, t4.xywz, s2, cb3[22].y
    let t556 = ac_sample_bias(main_tex, 0u, r10.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.z = bitcast<i32>(t556);
    // 714: sample_b_indexable(texture2d) r5.w, r10.zwzz, t4.xyzw, s2, cb3[22].y
    let t557 = ac_sample_bias(main_tex, 0u, r10.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.w = bitcast<i32>(t557);
    // 715: max r4.z, r4.z, r5.z
    let t558 = max(bitcast<f32>(r4i.z), bitcast<f32>(r5i.z));
    r4i.z = bitcast<i32>(t558);
    // 716: add r10.xyzw, r5.xyyx, r6.xyxy
    r10 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.x)) + r6.xyxy;
    // 717: mad r12.xyzw, r5.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r6.xyxy
    r12 = vec4<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r6.xyxy;
    // 718: sample_b_indexable(texture2d) r5.x, r10.xyxx, t4.wxyz, s2, cb3[22].y
    let t559 = ac_sample_bias(main_tex, 0u, r10.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.x = bitcast<i32>(t559);
    // 719: sample_b_indexable(texture2d) r5.y, r10.zwzz, t4.xwyz, s2, cb3[22].y
    let t560 = ac_sample_bias(main_tex, 0u, r10.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.y = bitcast<i32>(t560);
    // 720: max r5.x, r5.y, r5.x
    let t561 = max(bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t561);
    // 721: max r4.z, r4.z, r5.x
    let t562 = max(bitcast<f32>(r4i.z), bitcast<f32>(r5i.x));
    r4i.z = bitcast<i32>(t562);
    // 722: mad r5.xy, -r0.y, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r6.xyxx
    let t563 = (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y))) * vec2<f32>(0.001, 0.001) + r6.xy;
    r5i.x = bitcast<i32>(t563.x);
    r5i.y = bitcast<i32>(t563.y);
    // 723: add r0.y, r0.y, r0.y
    let t564 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t564);
    // 724: min r0.y, r0.y, l(1.00000000e+00)
    let t565 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t565);
    // 725: sample_l_indexable(texture2d) r5.z, r6.xyxx, t4.xywz, s2, cb3[22].y
    let t566 = ac_sample_level(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.z = bitcast<i32>(t566);
    // 726: sample_b_indexable(texture2d) r5.x, r5.xyxx, t4.wxyz, s2, cb3[22].y
    let t567 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r5i.x = bitcast<i32>(t567);
    // 727: sample_b_indexable(texture2d) r5.y, r12.zwzz, t4.xwyz, s2, cb3[22].y
    let t568 = ac_sample_bias(main_tex, 0u, r12.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.y = bitcast<i32>(t568);
    // 728: sample_b_indexable(texture2d) r6.x, r12.xyxx, t4.wxyz, s2, cb3[22].y
    r6.x = ac_sample_bias(main_tex, 0u, r12.xy, vec4<f32>(1.0), m.ext[22].y).w;
    // 729: max r5.w, r5.w, r6.x
    let t569 = max(bitcast<f32>(r5i.w), r6.x);
    r5i.w = bitcast<i32>(t569);
    // 730: max r5.x, r5.x, r5.y
    let t570 = max(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t570);
    // 731: max r5.x, r5.x, r5.w
    let t571 = max(bitcast<f32>(r5i.x), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t571);
    // 732: max r4.z, r4.z, r5.x
    let t572 = max(bitcast<f32>(r4i.z), bitcast<f32>(r5i.x));
    r4i.z = bitcast<i32>(t572);
    // 733: max r4.z, r5.z, r4.z
    let t573 = max(bitcast<f32>(r5i.z), bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t573);
    // 734: add r4.z, r4.z, l(-3.00000012e-01)
    let t574 = bitcast<f32>(r4i.z) + -0.3;
    r4i.z = bitcast<i32>(t574);
    // 735: mul_sat r4.z, r4.z, l(2.50000000e+00)
    let t575 = saturate(bitcast<f32>(r4i.z) * 2.5);
    r4i.z = bitcast<i32>(t575);
    // 736: add r4.z, -r5.z, r4.z
    let t576 = (-bitcast<f32>(r5i.z)) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t576);
    // 737: mad r0.y, r0.y, r4.z, r5.z
    let t577 = bitcast<f32>(r0i.y) * bitcast<f32>(r4i.z) + bitcast<f32>(r5i.z);
    r0i.y = bitcast<i32>(t577);
    // 738: add r0.y, -r11.w, r0.y
    let t578 = (-r11.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t578);
    // 739: mad r0.y, r1.w, r0.y, r11.w
    let t579 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.y) + r11.w;
    r0i.y = bitcast<i32>(t579);
    // 740: mov r5.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t580 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r5i.x = t580.x;
    r5i.z = t580.y;
    // 741: mov r5.y, cb0[21].x
    r5i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 742: mul r5.xyz, r5.xyzx, v1.xywx
    let t581 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * v1.xyw;
    r5i.x = bitcast<i32>(t581.x);
    r5i.y = bitcast<i32>(t581.y);
    r5i.z = bitcast<i32>(t581.z);
    // 743: mul r5.w, r5.y, l(5.00000000e-01)
    let t582 = bitcast<f32>(r5i.y) * 0.5;
    r5i.w = bitcast<i32>(t582);
    // 744: add r5.xy, r5.z, r5.xwxx
    let t583 = vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t583.x);
    r5i.y = bitcast<i32>(t583.y);
    // 745: div r5.xy, r5.xyxx, v1.w
    let t584 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) / v1.ww;
    r5i.x = bitcast<i32>(t584.x);
    r5i.y = bitcast<i32>(t584.y);
    // 746: mad r1.w, -r5.y, cb0[22].y, cb0[22].y
    let t585 = (-bitcast<f32>(r5i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.w = bitcast<i32>(t585);
    // 747: mul r5.xy, r5.xyxx, cb0[22].xyxx
    let t586 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r5i.x = bitcast<i32>(t586.x);
    r5i.y = bitcast<i32>(t586.y);
    // 748: lt r4.z, cb0[21].x, l(0.00000000e+00)
    r4i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 749: movc r1.w, r4.z, r1.w, r5.y
    r1i.w = select(r5i.y, r1i.w, (r4i.z != i32(0i)));
    // 750: mul r4.z, r5.x, l(2.50000000e-01)
    let t587 = bitcast<f32>(r5i.x) * 0.25;
    r4i.z = bitcast<i32>(t587);
    // 751: mul r1.w, r1.w, l(2.50000000e-01)
    let t588 = bitcast<f32>(r1i.w) * 0.25;
    r1i.w = bitcast<i32>(t588);
    // 752: ge r5.x, r1.w, -r1.w
    r5i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.w) >= (-bitcast<f32>(r1i.w)));
    // 753: frc r1.w, |r1.w|
    let t589 = fract(abs(bitcast<f32>(r1i.w)));
    r1i.w = bitcast<i32>(t589);
    // 754: movc r1.w, r5.x, r1.w, -r1.w
    let t590 = select((-bitcast<f32>(r1i.w)), bitcast<f32>(r1i.w), (r5i.x != i32(0i)));
    r1i.w = bitcast<i32>(t590);
    // 755: mul r1.w, r1.w, l(4.00000000e+00)
    let t591 = bitcast<f32>(r1i.w) * 4.0;
    r1i.w = bitcast<i32>(t591);
    // 756: ftoi r1.w, r1.w
    r1i.w = i32(bitcast<f32>(r1i.w));
    // 757: ishl r1.w, r1.w, l(2)
    r1i.w = r1i.w << (bitcast<u32>(2i) & u32(31u));
    // 758: ge r5.x, r4.z, -r4.z
    r5i.x = select(i32(0i), i32(-1i), bitcast<f32>(r4i.z) >= (-bitcast<f32>(r4i.z)));
    // 759: frc r4.z, |r4.z|
    let t592 = fract(abs(bitcast<f32>(r4i.z)));
    r4i.z = bitcast<i32>(t592);
    // 760: movc r4.z, r5.x, r4.z, -r4.z
    let t593 = select((-bitcast<f32>(r4i.z)), bitcast<f32>(r4i.z), (r5i.x != i32(0i)));
    r4i.z = bitcast<i32>(t593);
    // 761: mul r4.z, r4.z, l(4.00000000e+00)
    let t594 = bitcast<f32>(r4i.z) * 4.0;
    r4i.z = bitcast<i32>(t594);
    // 762: ftoi r4.z, r4.z
    r4i.z = i32(bitcast<f32>(r4i.z));
    // 763: iadd r1.w, r1.w, r4.z
    r1i.w = r1i.w + r4i.z;
    // 764: mul r1.w, l(6.25000000e-02), icb[r1.w + 0].x
    let t595 = 0.0625 * ac_cloth_glow_line_icb[r1i.w + 0].x;
    r1i.w = bitcast<i32>(t595);
    // 765: mul_sat r4.z, r0.y, l(1.00001001e+00)
    let t596 = saturate(bitcast<f32>(r0i.y) * 1.00001);
    r4i.z = bitcast<i32>(t596);
    // 766: ge r4.z, r4.z, r1.w
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r4i.z) >= bitcast<f32>(r1i.w));
    // 767: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 768: add r4.z, -r0.y, r4.z
    let t597 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t597);
    // 769: mad r4.z, cb3[16].y, r4.z, r0.y
    let t598 = m.ext[16].y * bitcast<f32>(r4i.z) + bitcast<f32>(r0i.y);
    r4i.z = bitcast<i32>(t598);
    // 770: min r0.y, r0.y, r4.z
    let t599 = min(bitcast<f32>(r0i.y), bitcast<f32>(r4i.z));
    r0i.y = bitcast<i32>(t599);
    // 771: mul r0.y, r0.y, cb3[18].y
    let t600 = bitcast<f32>(r0i.y) * m.ext[18].y;
    r0i.y = bitcast<i32>(t600);
    // 772: mul_sat r4.z, cb3[17].z, l(1.00001001e+00)
    let t601 = saturate(m.ext[17].z * 1.00001);
    r4i.z = bitcast<i32>(t601);
    // 773: ge r1.w, r4.z, r1.w
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.z) >= bitcast<f32>(r1i.w));
    // 774: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 775: min r0.y, r0.y, r1.w
    let t602 = min(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t602);
    // 776: mul r0.y, r0.y, cb3[16].w
    let t603 = bitcast<f32>(r0i.y) * m.ext[16].w;
    r0i.y = bitcast<i32>(t603);
    // 777: mul r1.w, cb3[19].w, cb3[19].z
    let t604 = m.ext[19].w * m.ext[19].z;
    r1i.w = bitcast<i32>(t604);
    // 778: mul r1.w, r2.w, r1.w
    let t605 = r2.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t605);
    // 779: round_pi r1.w, r1.w
    let t606 = ceil(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t606);
    // 780: mul r0.y, r0.y, r1.w
    let t607 = bitcast<f32>(r0i.y) * bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t607);
    // 781: mad r5.xy, v11.xyxx, cb3[8].xyxx, cb3[8].zwzz
    let t608 = v11.xy * m.ext[8].xy + m.ext[8].zw;
    r5i.x = bitcast<i32>(t608.x);
    r5i.y = bitcast<i32>(t608.y);
    // 782: mad r5.zw, v5.xxxy, cb3[8].xxxy, cb3[8].zzzw
    let t609 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r5i.z = bitcast<i32>(t609.x);
    r5i.w = bitcast<i32>(t609.y);
    // 783: add r5.xy, -r5.zwzz, r5.xyxx
    let t610 = (-vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t610.x);
    r5i.y = bitcast<i32>(t610.y);
    // 784: mad r5.xy, cb3[17].x, r5.xyxx, r5.zwzz
    let t611 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t611.x);
    r5i.y = bitcast<i32>(t611.y);
    // 785: sample_indexable(texture2d) r6.xyz, r5.xyxx, t13.xyzw, s14
    let t612 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(0.0)).xyz;
    r6.x = t612.x;
    r6.y = t612.y;
    r6.z = t612.z;
    // 786: sample_indexable(texture2d) r5.xyz, r5.xyxx, t12.xyzw, s13
    let t613 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(0.0)).xyz;
    r5i.x = bitcast<i32>(t613.x);
    r5i.y = bitcast<i32>(t613.y);
    r5i.z = bitcast<i32>(t613.z);
    // 787: add r5.xyz, -r5.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t614 = (-vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t614.x);
    r5i.y = bitcast<i32>(t614.y);
    r5i.z = bitcast<i32>(t614.z);
    // 788: add r6.xyz, -r6.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t615 = (-r6.yxz) + vec3<f32>(2.0, 1.0, 1.0);
    r6.x = t615.x;
    r6.y = t615.y;
    r6.z = t615.z;
    // 789: round_ne r1.w, cb3[15].w
    let t616 = round(m.ext[15].w);
    r1i.w = bitcast<i32>(t616);
    // 790: max r2.w, r6.x, r1.w
    r2.w = max(r6.x, bitcast<f32>(r1i.w));
    // 791: min r5.yz, r5.yyzy, r6.yyzy
    let t617 = min(vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r6.yz);
    r5i.y = bitcast<i32>(t617.x);
    r5i.z = bitcast<i32>(t617.y);
    // 792: max r1.w, r1.w, r5.y
    let t618 = max(bitcast<f32>(r1i.w), bitcast<f32>(r5i.y));
    r1i.w = bitcast<i32>(t618);
    // 793: add_sat r2.w, r2.w, l(-1.00000000e+00)
    r2.w = saturate(r2.w + -1.0);
    // 794: min r1.w, r1.w, r2.w
    let t619 = min(bitcast<f32>(r1i.w), r2.w);
    r1i.w = bitcast<i32>(t619);
    // 795: round_ne r2.w, cb3[18].z
    r2.w = round(m.ext[18].z);
    // 796: max r4.z, r5.x, r2.w
    let t620 = max(bitcast<f32>(r5i.x), r2.w);
    r4i.z = bitcast<i32>(t620);
    // 797: max r2.w, r5.z, r2.w
    r2.w = max(bitcast<f32>(r5i.z), r2.w);
    // 798: add_sat r4.z, r4.z, l(-1.00000000e+00)
    let t621 = saturate(bitcast<f32>(r4i.z) + -1.0);
    r4i.z = bitcast<i32>(t621);
    // 799: min r2.w, r2.w, r4.z
    r2.w = min(r2.w, bitcast<f32>(r4i.z));
    // 800: min r1.w, r1.w, r2.w
    let t622 = min(bitcast<f32>(r1i.w), r2.w);
    r1i.w = bitcast<i32>(t622);
    // 801: round_ne r1.w, r1.w
    let t623 = round(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t623);
    // 802: mul r0.y, r0.y, r1.w
    let t624 = bitcast<f32>(r0i.y) * bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t624);
    // 803: add r1.w, v5.z, -cb0[21].y
    let t625 = v5.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r1i.w = bitcast<i32>(t625);
    // 804: add r1.w, r1.w, l(-5.00000000e+00)
    let t626 = bitcast<f32>(r1i.w) + -5.0;
    r1i.w = bitcast<i32>(t626);
    // 805: mul_sat r1.w, r1.w, l(1.00000001e-01)
    let t627 = saturate(bitcast<f32>(r1i.w) * 0.1);
    r1i.w = bitcast<i32>(t627);
    // 806: add r1.w, -r1.w, l(1.00000000e+00)
    let t628 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t628);
    // 807: min o0.w, r0.y, r1.w
    let t629 = min(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    o0.w = t629;
    // 808: max r0.y, r4.w, r3.w
    let t630 = max(bitcast<f32>(r4i.w), bitcast<f32>(r3i.w));
    r0i.y = bitcast<i32>(t630);
    // 809: max r1.w, r4.y, l(0.00000000e+00)
    let t631 = max(bitcast<f32>(r4i.y), 0.0);
    r1i.w = bitcast<i32>(t631);
    // 810: mov_sat r4.x, r4.x
    let t632 = saturate(bitcast<f32>(r4i.x));
    r4i.x = bitcast<i32>(t632);
    // 811: mul r2.w, r4.x, l(5.00000000e-01)
    r2.w = bitcast<f32>(r4i.x) * 0.5;
    // 812: mad r4.x, -r4.x, l(5.00000000e-01), l(1.00000000e+00)
    let t633 = (-bitcast<f32>(r4i.x)) * 0.5 + 1.0;
    r4i.x = bitcast<i32>(t633);
    // 813: mad r1.w, r1.w, r4.x, r2.w
    let t634 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.x) + r2.w;
    r1i.w = bitcast<i32>(t634);
    // 814: add r2.w, r1.w, l(5.49999997e-02)
    r2.w = bitcast<f32>(r1i.w) + 0.055;
    // 815: mul r2.w, r2.w, l(9.47867334e-01)
    r2.w = r2.w * 0.94786733;
    // 816: log r2.w, r2.w
    r2.w = log2(r2.w);
    // 817: mul r2.w, r2.w, l(2.40000010e+00)
    r2.w = r2.w * 2.4;
    // 818: exp r2.w, r2.w
    r2.w = exp2(r2.w);
    // 819: mul r4.x, r1.w, l(7.73993805e-02)
    let t635 = bitcast<f32>(r1i.w) * 0.07739938;
    r4i.x = bitcast<i32>(t635);
    // 820: ge r1.w, l(4.04499993e-02), r1.w
    r1i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r1i.w));
    // 821: movc r1.w, r1.w, r4.x, r2.w
    r1i.w = select(bitcast<i32>(r2.w), r4i.x, (r1i.w != i32(0i)));
    // 822: mad r2.w, -r1.w, l(-5.00000000e-01), l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r1i.w)) * -0.5 + 1.0;
    // 823: dp3 r4.x, r3.xyzx, r3.xyzx
    let t636 = dot(r3.xyz, r3.xyz);
    r4i.x = bitcast<i32>(t636);
    // 824: max r4.x, r4.x, l(1.17549435e-38)
    let t637 = max(bitcast<f32>(r4i.x), 1.1754944e-38);
    r4i.x = bitcast<i32>(t637);
    // 825: rsq r4.x, r4.x
    let t638 = inverseSqrt(bitcast<f32>(r4i.x));
    r4i.x = bitcast<i32>(t638);
    // 826: mul r3.xyz, r3.xyzx, r4.x
    let t639 = r3.xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r3.x = t639.x;
    r3.y = t639.y;
    r3.z = t639.z;
    // 827: and r4.x, v12.x, l(1065353216)
    r4i.x = select(0i, -1i, front) & 1065353216i;
    // 828: mul r4.yzw, r4.x, v7.xxyz
    let t640 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)) * v7.xyz;
    r4i.y = bitcast<i32>(t640.x);
    r4i.z = bitcast<i32>(t640.y);
    r4i.w = bitcast<i32>(t640.z);
    // 829: dp3 r5.x, r4.yzwy, r4.yzwy
    let t641 = dot(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)), vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)));
    r5i.x = bitcast<i32>(t641);
    // 830: rsq r5.x, r5.x
    let t642 = inverseSqrt(bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t642);
    // 831: mul r5.yzw, r4.yyzw, r5.x
    let t643 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x));
    r5i.y = bitcast<i32>(t643.x);
    r5i.z = bitcast<i32>(t643.y);
    r5i.w = bitcast<i32>(t643.z);
    // 832: mad r4.y, r4.z, r5.x, l(1.00000000e+00)
    let t644 = bitcast<f32>(r4i.z) * bitcast<f32>(r5i.x) + 1.0;
    r4i.y = bitcast<i32>(t644);
    // 833: mul_sat r4.y, r4.y, l(5.00000000e-01)
    let t645 = saturate(bitcast<f32>(r4i.y) * 0.5);
    r4i.y = bitcast<i32>(t645);
    // 834: dp3 r3.x, r5.yzwy, r3.xyzx
    r3.x = dot(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)), r3.xyz);
    // 835: mul r5.xyz, r5.yzwy, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t646 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) * vec3<f32>(1.0, -1.1, 1.0);
    r5i.x = bitcast<i32>(t646.x);
    r5i.y = bitcast<i32>(t646.y);
    r5i.z = bitcast<i32>(t646.z);
    // 836: dp3 r3.y, r5.xyzx, r7.xyzx
    r3.y = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r7.xyz);
    // 837: add r3.y, r3.y, l(6.00000024e-01)
    r3.y = r3.y + 0.6;
    // 838: mad_sat r3.y, r3.y, l(-4.16666651e+00), l(5.00000000e+00)
    r3.y = saturate(r3.y * -4.1666665 + 5.0);
    // 839: mad r3.z, -r1.w, l(-5.00000000e-01), r3.x
    r3.z = (-bitcast<f32>(r1i.w)) * -0.5 + r3.x;
    // 840: add_sat r3.x, r3.x, l(2.00000003e-01)
    r3.x = saturate(r3.x + 0.2);
    // 841: mad r1.w, r1.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t647 = bitcast<f32>(r1i.w) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t647);
    // 842: div r2.w, r3.z, r2.w
    r2.w = r3.z / r2.w;
    // 843: mul r3.z, r2.w, l(7.69230783e-01)
    r3.z = r2.w * 0.7692308;
    // 844: add r2.w, r2.w, l(2.00000003e-01)
    r2.w = r2.w + 0.2;
    // 845: mul r2.w, r2.w, l(7.69230783e-01)
    r2.w = r2.w * 0.7692308;
    // 846: sample_indexable(texture2d) r2.w, r2.w, t11.xzwy, s12
    r2.w = textureSampleLevel(lamp_tex, ramp_samp, r2.ww, 0.0).y;
    // 847: mad_sat r2.w, r2.w, l(1.20000005e+00), l(-3.00000012e-01)
    r2.w = saturate(r2.w * 1.2 + -0.3);
    // 848: sample_indexable(texture2d) r3.z, r3.z, t11.xzyw, s12
    r3.z = textureSampleLevel(lamp_tex, ramp_samp, r3.zz, 0.0).y;
    // 849: mov_sat r3.z, r3.z
    r3.z = saturate(r3.z);
    // 850: add r3.z, -r2.w, r3.z
    r3.z = (-r2.w) + r3.z;
    // 851: mad r0.y, r0.y, r3.z, r2.w
    let t648 = bitcast<f32>(r0i.y) * r3.z + r2.w;
    r0i.y = bitcast<i32>(t648);
    // 852: add r2.w, -r3.w, l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r3i.w)) + 1.0;
    // 853: max r2.w, r2.w, r4.y
    r2.w = max(r2.w, bitcast<f32>(r4i.y));
    // 854: mul r0.y, r0.y, r2.w
    let t649 = bitcast<f32>(r0i.y) * r2.w;
    r0i.y = bitcast<i32>(t649);
    // 855: mul r0.y, r3.y, r0.y
    let t650 = r3.y * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t650);
    // 856: mul r0.y, r2.z, r0.y
    let t651 = bitcast<f32>(r2i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t651);
    // 857: mad r2.z, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    let t652 = bitcast<f32>(r8i.x) * 0.75 + 1.0;
    r2i.z = bitcast<i32>(t652);
    // 858: mul r2.w, r2.y, r0.y
    r2.w = bitcast<f32>(r2i.y) * bitcast<f32>(r0i.y);
    // 859: mul r2.z, r2.w, r2.z
    let t653 = r2.w * bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t653);
    // 860: mul r0.y, r0.y, r2.z
    let t654 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.z);
    r0i.y = bitcast<i32>(t654);
    // 861: mul r0.y, r4.x, r0.y
    let t655 = bitcast<f32>(r4i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t655);
    // 862: mad r4.yzw, r9.xxyw, l(0.00000000e+00, 2.00000003e-01, 2.00000003e-01, 2.00000003e-01), l(0.00000000e+00, 2.00000003e-01, 2.00000003e-01, 2.00000003e-01)
    let t656 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r4i.y = bitcast<i32>(t656.x);
    r4i.z = bitcast<i32>(t656.y);
    r4i.w = bitcast<i32>(t656.z);
    // 863: dp3 r2.z, r4.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t657 = dot(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t657);
    // 864: add r5.xyz, -r4.yzwy, r2.z
    let t658 = (-vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r5i.x = bitcast<i32>(t658.x);
    r5i.y = bitcast<i32>(t658.y);
    r5i.z = bitcast<i32>(t658.z);
    // 865: mad r4.yzw, r5.xxyz, l(0.00000000e+00, 3.00000012e-01, 3.00000012e-01, 3.00000012e-01), r4.yyzw
    let t659 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.3, 0.3, 0.3) + vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w));
    r4i.y = bitcast<i32>(t659.x);
    r4i.z = bitcast<i32>(t659.y);
    r4i.w = bitcast<i32>(t659.z);
    // 866: mad r5.xyz, r9.xywx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t660 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r5i.x = bitcast<i32>(t660.x);
    r5i.y = bitcast<i32>(t660.y);
    r5i.z = bitcast<i32>(t660.z);
    // 867: dp3 r2.z, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t661 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t661);
    // 868: add r6.xyz, -r5.xyzx, r2.z
    let t662 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r6.x = t662.x;
    r6.y = t662.y;
    r6.z = t662.z;
    // 869: mad r5.xyz, r6.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r5.xyzx
    let t663 = r6.xyz * vec3<f32>(-0.3, -0.3, -0.3) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t663.x);
    r5i.y = bitcast<i32>(t663.y);
    r5i.z = bitcast<i32>(t663.z);
    // 870: add r4.yzw, r4.yyzw, -r5.xxyz
    let t664 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.y = bitcast<i32>(t664.x);
    r4i.z = bitcast<i32>(t664.y);
    r4i.w = bitcast<i32>(t664.z);
    // 871: mad r3.yzw, r3.w, r4.yyzw, r5.xxyz
    let t665 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r3.y = t665.x;
    r3.z = t665.y;
    r3i.w = bitcast<i32>(t665.z);
    // 872: mul r3.yzw, r0.y, r3.yyzw
    let t666 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t666.x;
    r3.z = t666.y;
    r3i.w = bitcast<i32>(t666.z);
    // 873: add r0.y, r7.w, l(5.00000000e-01)
    let t667 = r7.w + 0.5;
    r0i.y = bitcast<i32>(t667);
    // 874: min r0.y, r0.y, l(1.00000000e+00)
    let t668 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t668);
    // 875: mul r3.yzw, r0.y, r3.yyzw
    let t669 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t669.x;
    r3.z = t669.y;
    r3i.w = bitcast<i32>(t669.z);
    // 876: add r4.yzw, -cb0[20].xxyz, cb1[3].xxyz
    let t670 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r4i.y = bitcast<i32>(t670.x);
    r4i.z = bitcast<i32>(t670.y);
    r4i.w = bitcast<i32>(t670.z);
    // 877: dp3 r0.y, r4.yzwy, r4.yzwy
    let t671 = dot(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)), vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)));
    r0i.y = bitcast<i32>(t671);
    // 878: sqrt r0.y, r0.y
    let t672 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t672);
    // 879: mad r0.y, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t673 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r0i.y = bitcast<i32>(t673);
    // 880: max r0.y, r0.y, l(0.00000000e+00)
    let t674 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t674);
    // 881: mul r3.yzw, r0.y, r3.yyzw
    let t675 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t675.x;
    r3.z = t675.y;
    r3i.w = bitcast<i32>(t675.z);
    // 882: mul r3.yzw, r2.x, r3.yyzw
    let t676 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t676.x;
    r3.z = t676.y;
    r3i.w = bitcast<i32>(t676.z);
    // 883: mul_sat r3.yzw, r3.yyzw, cb0[7].xxyz
    let t677 = saturate(vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w)) * ac_light_color().xyz);
    r3.y = t677.x;
    r3.z = t677.y;
    r3i.w = bitcast<i32>(t677.z);
    // 884: add r0.y, r1.w, r3.x
    let t678 = bitcast<f32>(r1i.w) + r3.x;
    r0i.y = bitcast<i32>(t678);
    // 885: add r1.w, r1.w, r1.w
    let t679 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t679);
    // 886: mul r0.y, r0.y, l(-4.00000006e-01)
    let t680 = bitcast<f32>(r0i.y) * -0.4;
    r0i.y = bitcast<i32>(t680);
    // 887: div r0.y, r0.y, r1.w
    let t681 = bitcast<f32>(r0i.y) / bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t681);
    // 888: add_sat r0.y, r0.y, l(4.00000006e-01)
    let t682 = saturate(bitcast<f32>(r0i.y) + 0.4);
    r0i.y = bitcast<i32>(t682);
    // 889: mul r0.y, r8.z, r0.y
    let t683 = bitcast<f32>(r8i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t683);
    // 890: mul r0.y, r4.x, r0.y
    let t684 = bitcast<f32>(r4i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t684);
    // 891: mul r0.y, r7.w, r0.y
    let t685 = r7.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t685);
    // 892: mul r0.y, r2.y, r0.y
    let t686 = bitcast<f32>(r2i.y) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t686);
    // 893: mad r1.w, r0.y, r2.x, l(-5.00000000e-01)
    let t687 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.x) + -0.5;
    r1i.w = bitcast<i32>(t687);
    // 894: mul r0.y, r2.x, r0.y
    let t688 = bitcast<f32>(r2i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t688);
    // 895: mad r1.w, -r1.w, l(2.00000000e+00), l(1.00000000e+00)
    let t689 = (-bitcast<f32>(r1i.w)) * 2.0 + 1.0;
    r1i.w = bitcast<i32>(t689);
    // 896: add r2.xyz, -r9.xywx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t690 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t690.x);
    r2i.y = bitcast<i32>(t690.y);
    r2i.z = bitcast<i32>(t690.z);
    // 897: mad r2.xyz, -r1.w, r2.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t691 = (-vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w))) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t691.x);
    r2i.y = bitcast<i32>(t691.y);
    r2i.z = bitcast<i32>(t691.z);
    // 898: lt r1.w, l(5.00000000e-01), r0.y
    r1i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r0i.y));
    // 899: add r0.y, r0.y, r0.y
    let t692 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t692);
    // 900: mul r4.xyz, r9.xywx, r0.y
    let t693 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r4i.x = bitcast<i32>(t693.x);
    r4i.y = bitcast<i32>(t693.y);
    r4i.z = bitcast<i32>(t693.z);
    // 901: movc_sat r2.xyz, r1.w, r2.xyzx, r4.xyzx
    let t694 = saturate(select(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), (r1i.www != vec3<i32>(0i))));
    r2i.x = bitcast<i32>(t694.x);
    r2i.y = bitcast<i32>(t694.y);
    r2i.z = bitcast<i32>(t694.z);
    // 902: mad r0.xyz, r0.xzwx, r1.xyzx, r2.xyzx
    let t695 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0.x = t695.x;
    r0i.y = bitcast<i32>(t695.y);
    r0i.z = bitcast<i32>(t695.z);
    // 903: add r0.xyz, r0.xyzx, r3.yzwy
    let t696 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r0.x = t696.x;
    r0i.y = bitcast<i32>(t696.y);
    r0i.z = bitcast<i32>(t696.z);
    // 904: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t697 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t697.x;
    r0i.y = bitcast<i32>(t697.y);
    r0i.z = bitcast<i32>(t697.z);
    // 905: min r0.xyz, r0.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00)
    let t698 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.98, 0.98, 0.98));
    r0.x = t698.x;
    r0i.y = bitcast<i32>(t698.y);
    r0i.z = bitcast<i32>(t698.z);
    // 906: add r1.xyz, -r0.xyzx, cb3[14].xyzx
    let t699 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[14].xyz;
    r1.x = t699.x;
    r1.y = t699.y;
    r1.z = t699.z;
    // 907: mad r0.w, cb3[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t700 = m.ext[15].z * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t700);
    // 908: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t701 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0.x = t701.x;
    r0i.y = bitcast<i32>(t701.y);
    r0i.z = bitcast<i32>(t701.z);
    // 909: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t702 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t702.x;
    r0i.y = bitcast<i32>(t702.y);
    r0i.z = bitcast<i32>(t702.z);
    // 910: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t703 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0.x = t703.x;
    r0i.y = bitcast<i32>(t703.y);
    r0i.z = bitcast<i32>(t703.z);
    // 911: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t704 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1.x = t704.x;
    r1.y = t704.y;
    r1.z = t704.z;
    // 912: mul r2.xyz, r0.xyzx, r1.xyzx
    let t705 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r1.xyz;
    r2i.x = bitcast<i32>(t705.x);
    r2i.y = bitcast<i32>(t705.y);
    r2i.z = bitcast<i32>(t705.z);
    // 913: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t706 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * r1.xyz + vec4<f32>(0.0).xyz;
    r0.x = t706.x;
    r0i.y = bitcast<i32>(t706.y);
    r0i.z = bitcast<i32>(t706.z);
    // 914: mov_sat r0.w, cb0[58].x
    let t707 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t707);
    // 915: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t708 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    o0.x = t708.x;
    o0.y = t708.y;
    o0.z = t708.z;
    // 916: ret
    return o0;
}

// AC/cloth, pass ShadowCaster, pixel program.
const ac_cloth_glow_cut_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_glow_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t53 = 0.0625 * ac_cloth_glow_cut_icb[r0i.z + 0].x;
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
    _ = ac_cloth_glow_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_cloth_glow_line(i, false, ac_main_shadow(i));
}
