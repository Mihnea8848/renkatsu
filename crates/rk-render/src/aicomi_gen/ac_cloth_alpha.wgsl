// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/cloth_alpha, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_cloth_alpha_icb = array<vec4<f32>, 19>(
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
fn ac_cloth_alpha(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r4.z = t16.z;
    // 91: dp3 r1.w, r4.xyzx, r4.xyzx
    let t17 = dot(r4.xyz, r4.xyz);
    r1i.w = bitcast<i32>(t17);
    // 92: max r1.w, r1.w, l(1.17549435e-38)
    let t18 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t18);
    // 93: rsq r1.w, r1.w
    let t19 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t19);
    // 94: mul r4.xyz, r1.w, r4.xyzx
    let t20 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.xyz;
    r4.x = t20.x;
    r4.y = t20.y;
    r4.z = t20.z;
    // 95: mad r5.xy, v5.xyxx, cb4[5].xyxx, cb4[5].zwzz
    let t21 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r5.x = t21.x;
    r5.y = t21.y;
    // 96: sample_indexable(texture2d) r6.xyz, r5.xyxx, t0.xywz, s1
    let t22 = ac_sample(alpha_mask_tex, 4u, r5.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r6.x = t22.x;
    r6.y = t22.y;
    r6.z = t22.z;
    // 97: mul r6.x, r6.x, r6.z
    r6.x = r6.x * r6.z;
    // 98: mad r6.xy, r6.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t23 = r6.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r6.x = t23.x;
    r6.y = t23.y;
    // 99: dp2 r1.w, r6.xyxx, r6.xyxx
    let t24 = dot(r6.xy, r6.xy);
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
    // 103: max r6.z, r1.w, l(1.00000002e-16)
    r6.z = max(bitcast<f32>(r1i.w), 1.0e-16);
    // 104: mul r5.zw, r6.xxxy, cb4[21].y
    let t28 = r6.xy * m.ext[21].yy;
    r5i.z = bitcast<i32>(t28.x);
    r5.w = t28.y;
    // 105: mov_sat r1.w, cb4[21].y
    let t29 = saturate(m.ext[21].y);
    r1i.w = bitcast<i32>(t29);
    // 106: add r2.w, r6.z, l(-1.00000000e+00)
    let t30 = r6.z + -1.0;
    r2i.w = bitcast<i32>(t30);
    // 107: mad r1.w, r1.w, r2.w, l(1.00000000e+00)
    let t31 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.w) + 1.0;
    r1i.w = bitcast<i32>(t31);
    // 108: mad r7.xy, cb4[9].zwzz, v5.xyxx, cb4[9].xyxx
    let t32 = m.ext[9].zw * v5.xy + m.ext[9].xy;
    r7.x = t32.x;
    r7.y = t32.y;
    // 109: sample_indexable(texture2d) r8.xy, r7.xyxx, t1.xyzw, s3
    let t33 = ac_sample(liquid_tex, 13u, r7.xy, vec4<f32>(0.0)).xy;
    r8.x = t33.x;
    r8.y = t33.y;
    // 110: add r8.xz, r8.yyxy, l(-1.00000001e-01, 0.00000000e+00, -1.00000001e-01, 0.00000000e+00)
    let t34 = r8.yx + vec2<f32>(-0.1, -0.1);
    r8.x = t34.x;
    r8.z = t34.y;
    // 111: add_sat r8.xz, r8.xxzx, r8.xxzx
    let t35 = saturate(r8.xz + r8.xz);
    r8.x = t35.x;
    r8.z = t35.y;
    // 112: mad r9.xy, r8.xzxx, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t36 = r8.xz * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r9.x = t36.x;
    r9.y = t36.y;
    // 113: mul r8.xz, r8.xxzx, r8.xxzx
    let t37 = r8.xz * r8.xz;
    r8.x = t37.x;
    r8.z = t37.y;
    // 114: add_sat r2.w, cb4[21].z, l(-1.00000000e+00)
    let t38 = saturate(m.ext[21].z + -1.0);
    r2i.w = bitcast<i32>(t38);
    // 115: mul r8.xz, r8.xxzx, r9.xxyx
    let t39 = r8.xz * r9.xy;
    r8.x = t39.x;
    r8.z = t39.y;
    // 116: mad r9.xy, v5.xyxx, cb4[11].xyxx, cb4[11].zwzz
    let t40 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r9.x = t40.x;
    r9.y = t40.y;
    // 117: sample_indexable(texture2d) r9.xyz, r9.xyxx, t2.xyzw, s4
    let t41 = ac_sample(over7_tex, 11u, r9.xy, vec4<f32>(0.0)).xyz;
    r9.x = t41.x;
    r9.y = t41.y;
    r9.z = t41.z;
    // 118: max r10.xyz, r9.zzyz, r9.yxxy
    let t42 = max(r9.zzy, r9.yxx);
    r10.x = t42.x;
    r10.y = t42.y;
    r10.z = t42.z;
    // 119: add_sat r10.xyz, r9.xyzx, -r10.xyzx
    let t43 = saturate(r9.xyz + (-r10.xyz));
    r10.x = t43.x;
    r10.y = t43.y;
    r10.z = t43.z;
    // 120: add_sat r11.xyz, cb4[22].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t44 = saturate(m.ext[22].xyz + vec3<f32>(-1.0, -1.0, -1.0));
    r11i.x = bitcast<i32>(t44.x);
    r11i.y = bitcast<i32>(t44.y);
    r11i.z = bitcast<i32>(t44.z);
    // 121: add_sat r3.w, cb4[24].y, l(-1.00000000e+00)
    r3.w = saturate(m.color1.y + -1.0);
    // 122: min r9.xy, r9.yzyy, r9.xyxx
    let t45 = min(r9.yz, r9.xy);
    r9.x = t45.x;
    r9.y = t45.y;
    // 123: add r9.xy, r9.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t46 = r9.xy + vec2<f32>(-0.1, -0.1);
    r9.x = t46.x;
    r9.y = t46.y;
    // 124: mul_sat r9.xy, r9.xyxx, l(1.11111116e+00, 1.11111116e+00, 0.00000000e+00, 0.00000000e+00)
    let t47 = saturate(r9.xy * vec2<f32>(1.1111112, 1.1111112));
    r9.x = t47.x;
    r9.y = t47.y;
    // 125: mul r2.w, r2.w, r8.x
    let t48 = bitcast<f32>(r2i.w) * r8.x;
    r2i.w = bitcast<i32>(t48);
    // 126: mul r4.w, r8.z, cb4[21].z
    r4.w = r8.z * m.ext[21].z;
    // 127: max r2.w, r2.w, r4.w
    let t49 = max(bitcast<f32>(r2i.w), r4.w);
    r2i.w = bitcast<i32>(t49);
    // 128: min r2.w, r10.x, r2.w
    let t50 = min(r10.x, bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t50);
    // 129: mul r11.xyz, r8.x, r11.xyzx
    let t51 = r8.xxx * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t51.x);
    r11i.y = bitcast<i32>(t51.y);
    r11i.z = bitcast<i32>(t51.z);
    // 130: mul r12.xyz, r8.z, cb4[22].xyzx
    let t52 = r8.zzz * m.ext[22].xyz;
    r12i.x = bitcast<i32>(t52.x);
    r12i.y = bitcast<i32>(t52.y);
    r12i.z = bitcast<i32>(t52.z);
    // 131: max r11.xyz, r11.xyzx, r12.xyzx
    let t53 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r11i.x = bitcast<i32>(t53.x);
    r11i.y = bitcast<i32>(t53.y);
    r11i.z = bitcast<i32>(t53.z);
    // 132: min r4.w, r10.y, r11.x
    r4.w = min(r10.y, bitcast<f32>(r11i.x));
    // 133: add r2.w, r2.w, r4.w
    let t54 = bitcast<f32>(r2i.w) + r4.w;
    r2i.w = bitcast<i32>(t54);
    // 134: mul r3.w, r3.w, r8.x
    r3.w = r3.w * r8.x;
    // 135: mul r4.w, r8.z, cb4[24].y
    r4.w = r8.z * m.color1.y;
    // 136: max r3.w, r3.w, r4.w
    r3.w = max(r3.w, r4.w);
    // 137: min r3.w, r10.z, r3.w
    r3.w = min(r10.z, r3.w);
    // 138: add r2.w, r2.w, r3.w
    let t55 = bitcast<f32>(r2i.w) + r3.w;
    r2i.w = bitcast<i32>(t55);
    // 139: min r8.xz, r9.xxyx, r11.yyzy
    let t56 = min(r9.xy, vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r8.x = t56.x;
    r8.z = t56.y;
    // 140: add r2.w, r2.w, r8.x
    let t57 = bitcast<f32>(r2i.w) + r8.x;
    r2i.w = bitcast<i32>(t57);
    // 141: add r2.w, r8.z, r2.w
    let t58 = r8.z + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t58);
    // 142: min r2.w, r2.w, l(1.00000000e+00)
    let t59 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t59);
    // 143: mad r3.w, r2.w, l(2.00000000e+00), l(-3.00000012e-01)
    r3.w = bitcast<f32>(r2i.w) * 2.0 + -0.3;
    // 144: add r7.zw, r7.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t60 = r7.xy + vec2<f32>(0.0125, 0.0125);
    r7.z = t60.x;
    r7.w = t60.y;
    // 145: sample_indexable(texture2d) r4.w, r7.zyzz, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r7.zy, vec4<f32>(0.0)).y;
    // 146: add r4.w, -r8.y, r4.w
    r4.w = (-r8.y) + r4.w;
    // 147: mul r9.x, r3.w, r4.w
    r9.x = r3.w * r4.w;
    // 148: sample_indexable(texture2d) r4.w, r7.xwxx, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r7.xw, vec4<f32>(0.0)).y;
    // 149: add r4.w, -r8.y, r4.w
    r4.w = (-r8.y) + r4.w;
    // 150: mul r9.y, r3.w, r4.w
    r9.y = r3.w * r4.w;
    // 151: mov r9.z, l(0)
    r9.z = 0.0;
    // 152: add r7.xyz, -r9.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t61 = (-r9.xyz) + vec3<f32>(0.0, 0.0, 1.0);
    r7.x = t61.x;
    r7.y = t61.y;
    r7.z = t61.z;
    // 153: dp3 r3.w, r7.xyzx, r7.xyzx
    r3.w = dot(r7.xyz, r7.xyz);
    // 154: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 155: add r2.w, r2.w, l(-1.00000001e-01)
    let t62 = bitcast<f32>(r2i.w) + -0.1;
    r2i.w = bitcast<i32>(t62);
    // 156: mul_sat r2.w, r2.w, l(1.17647064e+00)
    let t63 = saturate(bitcast<f32>(r2i.w) * 1.1764706);
    r2i.w = bitcast<i32>(t63);
    // 157: mad r4.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r4.w = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    // 158: mul r2.w, r2.w, r2.w
    let t64 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t64);
    // 159: mul r2.w, r2.w, r4.w
    let t65 = bitcast<f32>(r2i.w) * r4.w;
    r2i.w = bitcast<i32>(t65);
    // 160: min r2.w, r2.w, l(1.00000000e+00)
    let t66 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t66);
    // 161: mad r7.xyz, r7.xyzx, r3.w, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t67 = r7.xyz * r3.www + vec3<f32>(-0.0, -0.0, -1.0);
    r7.x = t67.x;
    r7.y = t67.y;
    r7.z = t67.z;
    // 162: mad r7.xyz, r2.w, r7.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t68 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r7.xyz + vec3<f32>(0.0, 0.0, 1.0);
    r7.x = t68.x;
    r7.y = t68.y;
    r7.z = t68.z;
    // 163: dp3 r3.w, r7.xyzx, r7.xyzx
    r3.w = dot(r7.xyz, r7.xyz);
    // 164: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 165: mul r7.xyz, r3.w, r7.xyzx
    let t69 = r3.www * r7.xyz;
    r7.x = t69.x;
    r7.y = t69.y;
    r7.z = t69.z;
    // 166: mul r8.xyz, r1.w, r7.xyzx
    let t70 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r7.xyz;
    r8.x = t70.x;
    r8.y = t70.y;
    r8.z = t70.z;
    // 167: mad r8.xy, r5.zwzz, r7.z, r8.xyxx
    let t71 = vec2<f32>(bitcast<f32>(r5i.z), r5.w) * r7.zz + r8.xy;
    r8.x = t71.x;
    r8.y = t71.y;
    // 168: dp3 r1.w, r8.xyzx, r8.xyzx
    let t72 = dot(r8.xyz, r8.xyz);
    r1i.w = bitcast<i32>(t72);
    // 169: rsq r1.w, r1.w
    let t73 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t73);
    // 170: mul r8.xyz, r1.w, r8.xyzx
    let t74 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r8.xyz;
    r8.x = t74.x;
    r8.y = t74.y;
    r8.z = t74.z;
    // 171: mov r9.x, v6.x
    r9.x = v6.x;
    // 172: mov r9.y, v8.x
    r9.y = v8.x;
    // 173: mov r9.z, v7.x
    r9.z = v7.x;
    // 174: dp3 r10.x, r9.xyzx, r8.xyzx
    r10.x = dot(r9.xyz, r8.xyz);
    // 175: mov r11.x, v6.y
    r11i.x = bitcast<i32>(v6.y);
    // 176: mov r11.y, v8.y
    r11i.y = bitcast<i32>(v8.y);
    // 177: mov r11.z, v7.y
    r11i.z = bitcast<i32>(v7.y);
    // 178: dp3 r10.y, r11.xyzx, r8.xyzx
    r10.y = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r8.xyz);
    // 179: mov r12.x, v6.z
    r12i.x = bitcast<i32>(v6.z);
    // 180: mov r12.y, v8.z
    r12i.y = bitcast<i32>(v8.z);
    // 181: mov r12.z, v7.z
    r12i.z = bitcast<i32>(v7.z);
    // 182: dp3 r10.z, r12.xyzx, r8.xyzx
    r10.z = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), r8.xyz);
    // 183: dp3 r1.w, r10.xyzx, r10.xyzx
    let t75 = dot(r10.xyz, r10.xyz);
    r1i.w = bitcast<i32>(t75);
    // 184: rsq r1.w, r1.w
    let t76 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t76);
    // 185: mul r8.xyz, r1.w, r10.xyzx
    let t77 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r10.xyz;
    r8.x = t77.x;
    r8.y = t77.y;
    r8.z = t77.z;
    // 186: dp3 r1.w, r4.xyzx, r8.xyzx
    let t78 = dot(r4.xyz, r8.xyz);
    r1i.w = bitcast<i32>(t78);
    arp.n = r8.xyz;
    // 187: mad r4.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r1.xyzx
    let t79 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t79.x;
    r4.y = t79.y;
    r4.z = t79.z;
    // 188: dp3 r3.w, r4.xyzx, r4.xyzx
    r3.w = dot(r4.xyz, r4.xyz);
    // 189: max r3.w, r3.w, l(1.17549435e-38)
    r3.w = max(r3.w, 1.1754944e-38);
    // 190: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 191: mul r4.xyz, r3.w, r4.xyzx
    let t80 = r3.www * r4.xyz;
    r4.x = t80.x;
    r4.y = t80.y;
    r4.z = t80.z;
    // 192: dp3 r3.w, r4.xyzx, r8.xyzx
    r3.w = dot(r4.xyz, r8.xyz);
    // 193: sample_indexable(texture2d) r4.xy, r5.xyxx, t3.xyzw, s5
    let t81 = ac_sample(detail_tex, 2u, r5.xy, vec4<f32>(0.0)).xy;
    r4.x = t81.x;
    r4.y = t81.y;
    // 194: add r4.y, -r4.y, l(1.00000000e+00)
    r4.y = (-r4.y) + 1.0;
    // 195: mad r10.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t82 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r10.x = t82.x;
    r10.y = t82.y;
    r10.z = t82.z;
    // 196: add r1.w, r1.w, l(-9.49999988e-01)
    let t83 = bitcast<f32>(r1i.w) + -0.95;
    r1i.w = bitcast<i32>(t83);
    // 197: mul_sat r1.w, r1.w, l(3.00000000e+00)
    let t84 = saturate(bitcast<f32>(r1i.w) * 3.0);
    r1i.w = bitcast<i32>(t84);
    // 198: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    r3.w = saturate(r3.w * -0.3 + 0.15);
    // 199: max r1.w, r1.w, r3.w
    let t85 = max(bitcast<f32>(r1i.w), r3.w);
    r1i.w = bitcast<i32>(t85);
    // 200: mul r10.xyz, r1.w, r10.xyzx
    let t86 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r10.xyz;
    r10.x = t86.x;
    r10.y = t86.y;
    r10.z = t86.z;
    // 201: mul r10.xyz, r4.y, r10.xyzx
    let t87 = r4.yyy * r10.xyz;
    r10.x = t87.x;
    r10.y = t87.y;
    r10.z = t87.z;
    // 202: sample_b_indexable(texture2d) r13.xyzw, r5.xyxx, t4.xyzw, s2, cb4[23].y
    let t88 = ac_sample_bias(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[23].y).xyzw;
    r13i.x = bitcast<i32>(t88.x);
    r13i.y = bitcast<i32>(t88.y);
    r13i.z = bitcast<i32>(t88.z);
    r13.w = t88.w;
    // 203: mad r4.zw, v5.xxxy, cb4[13].xxxy, cb4[13].zzzw
    let t89 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r4.z = t89.x;
    r4.w = t89.y;
    // 204: sample_indexable(texture2d) r14.xyz, r4.zwzz, t5.xyzw, s6
    let t90 = ac_sample(color_mask_tex, 1u, r4.zw, vec4<f32>(0.0)).xyz;
    r14i.x = bitcast<i32>(t90.x);
    r14i.y = bitcast<i32>(t90.y);
    r14i.z = bitcast<i32>(t90.z);
    // 205: add r15.xyz, cb4[3].xyzx, -cb4[7].xyzx
    let t91 = m.ext[3].xyz + (-m.ext[7].xyz);
    r15i.x = bitcast<i32>(t91.x);
    r15i.y = bitcast<i32>(t91.y);
    r15i.z = bitcast<i32>(t91.z);
    // 206: mad r15.xyz, r14.x, r15.xyzx, cb4[7].xyzx
    let t92 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + m.ext[7].xyz;
    r15i.x = bitcast<i32>(t92.x);
    r15i.y = bitcast<i32>(t92.y);
    r15i.z = bitcast<i32>(t92.z);
    // 207: add r16.xyz, -r15.xyzx, cb4[12].xyzx
    let t93 = (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))) + m.ext[12].xyz;
    r16i.x = bitcast<i32>(t93.x);
    r16i.y = bitcast<i32>(t93.y);
    r16i.z = bitcast<i32>(t93.z);
    // 208: mad r14.xyw, r14.y, r16.xyxz, r15.xyxz
    let t94 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r14i.x = bitcast<i32>(t94.x);
    r14i.y = bitcast<i32>(t94.y);
    r14i.w = bitcast<i32>(t94.z);
    // 209: add r15.xyz, -r14.xywx, cb4[8].xyzx
    let t95 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + m.ext[8].xyz;
    r15i.x = bitcast<i32>(t95.x);
    r15i.y = bitcast<i32>(t95.y);
    r15i.z = bitcast<i32>(t95.z);
    // 210: mad r14.xyz, r14.z, r15.xyzx, r14.xywx
    let t96 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t96.x);
    r14i.y = bitcast<i32>(t96.y);
    r14i.z = bitcast<i32>(t96.z);
    // 211: mul r4.zw, r8.y, cb0[65].xxxy
    let t97 = r8.yy * ac_view_col(1).xy;
    r4.z = t97.x;
    r4.w = t97.y;
    // 212: mad r4.zw, cb0[64].xxxy, r8.x, r4.zzzw
    let t98 = ac_view_col(0).xy * r8.xx + r4.zw;
    r4.z = t98.x;
    r4.w = t98.y;
    // 213: mad r4.zw, cb0[66].xxxy, r8.z, r4.zzzw
    let t99 = ac_view_col(2).xy * r8.zz + r4.zw;
    r4.z = t99.x;
    r4.w = t99.y;
    // 214: mad r4.zw, r4.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t100 = r4.zw * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r4.z = t100.x;
    r4.w = t100.y;
    // 215: sample_indexable(texture2d) r15.xyzw, r4.zwzz, t6.xyzw, s9
    let t101 = ac_sample(over1_tex, 5u, r4.zw, vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t101.x);
    r15i.y = bitcast<i32>(t101.y);
    r15i.z = bitcast<i32>(t101.z);
    r15i.w = bitcast<i32>(t101.w);
    // 216: ne r1.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[23].x
    r1i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[23].x);
    // 217: mul r14.xyz, r13.xyzx, r14.xyzx
    let t102 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t102.x);
    r14i.y = bitcast<i32>(t102.y);
    r14i.z = bitcast<i32>(t102.z);
    // 218: movc r13.xyz, r1.w, r14.xyzx, r13.xyzx
    let t103 = select(r13i.xyz, r14i.xyz, (r1i.www != vec3<i32>(0i)));
    r13i.x = t103.x;
    r13i.y = t103.y;
    r13i.z = t103.z;
    // 219: sample_indexable(texture2d) r14.xyz, r5.xyxx, t7.xyzw, s10
    let t104 = ac_sample(over4_tex, 8u, r5.xy, vec4<f32>(1.0)).xyz;
    r14i.x = bitcast<i32>(t104.x);
    r14i.y = bitcast<i32>(t104.y);
    r14i.z = bitcast<i32>(t104.z);
    // 220: mul r5.zw, r14.xxxy, cb4[23].zzzw
    let t105 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * m.ext[23].zw;
    r5i.z = bitcast<i32>(t105.x);
    r5.w = t105.y;
    // 221: mul_sat r1.w, r15.w, r5.z
    let t106 = saturate(bitcast<f32>(r15i.w) * bitcast<f32>(r5i.z));
    r1i.w = bitcast<i32>(t106);
    // 222: lt r14.xyw, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), r15.xyxz
    let t107 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r14i.x = t107.x;
    r14i.y = t107.y;
    r14i.w = t107.z;
    // 223: mad r16.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xyzx
    let t108 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r16i.x = bitcast<i32>(t108.x);
    r16i.y = bitcast<i32>(t108.y);
    r16i.z = bitcast<i32>(t108.z);
    // 224: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t109 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t109.x);
    r16i.y = bitcast<i32>(t109.y);
    r16i.z = bitcast<i32>(t109.z);
    // 225: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t110 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t110.x);
    r15i.y = bitcast<i32>(t110.y);
    r15i.z = bitcast<i32>(t110.z);
    // 226: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xyzx
    let t111 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r15i.x = bitcast<i32>(t111.x);
    r15i.y = bitcast<i32>(t111.y);
    r15i.z = bitcast<i32>(t111.z);
    // 227: movc r14.xyw, r14.xyxw, r16.xyxz, r15.xyxz
    let t112 = select(r15i.xyz, r16i.xyz, (r14i.xyw != vec3<i32>(0i)));
    r14i.x = t112.x;
    r14i.y = t112.y;
    r14i.w = t112.z;
    // 228: add r14.xyw, -r13.xyxz, r14.xyxw
    let t113 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t113.x);
    r14i.y = bitcast<i32>(t113.y);
    r14i.w = bitcast<i32>(t113.z);
    // 229: mad_sat r14.xyw, r1.w, r14.xyxw, r13.xyxz
    let t114 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r14i.x = bitcast<i32>(t114.x);
    r14i.y = bitcast<i32>(t114.y);
    r14i.w = bitcast<i32>(t114.z);
    // 230: sample_indexable(texture2d) r15.xyzw, r4.zwzz, t8.xyzw, s8
    let t115 = ac_sample(over2_tex, 6u, r4.zw, vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t115.x);
    r15i.y = bitcast<i32>(t115.y);
    r15i.z = bitcast<i32>(t115.z);
    r15i.w = bitcast<i32>(t115.w);
    // 231: mul_sat r1.w, r5.w, r15.w
    let t116 = saturate(r5.w * bitcast<f32>(r15i.w));
    r1i.w = bitcast<i32>(t116);
    // 232: lt r16.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r15.xyzx
    let t117 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = t117.x;
    r16i.y = t117.y;
    r16i.z = t117.z;
    // 233: mad r17.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t118 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r17i.x = bitcast<i32>(t118.x);
    r17i.y = bitcast<i32>(t118.y);
    r17i.z = bitcast<i32>(t118.z);
    // 234: add r17.xyz, r17.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t119 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t119.x);
    r17i.y = bitcast<i32>(t119.y);
    r17i.z = bitcast<i32>(t119.z);
    // 235: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t120 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t120.x);
    r15i.y = bitcast<i32>(t120.y);
    r15i.z = bitcast<i32>(t120.z);
    // 236: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t121 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r15i.x = bitcast<i32>(t121.x);
    r15i.y = bitcast<i32>(t121.y);
    r15i.z = bitcast<i32>(t121.z);
    // 237: movc r15.xyz, r16.xyzx, r17.xyzx, r15.xyzx
    let t122 = select(r15i.xyz, r17i.xyz, (r16i.xyz != vec3<i32>(0i)));
    r15i.x = t122.x;
    r15i.y = t122.y;
    r15i.z = t122.z;
    // 238: add r15.xyz, -r14.xywx, r15.xyzx
    let t123 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t123.x);
    r15i.y = bitcast<i32>(t123.y);
    r15i.z = bitcast<i32>(t123.z);
    // 239: mad_sat r14.xyw, r1.w, r15.xyxz, r14.xyxw
    let t124 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)));
    r14i.x = bitcast<i32>(t124.x);
    r14i.y = bitcast<i32>(t124.y);
    r14i.w = bitcast<i32>(t124.z);
    // 240: sample_indexable(texture2d) r15.xyzw, r4.zwzz, t9.xyzw, s7
    let t125 = ac_sample(over3_tex, 7u, r4.zw, vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t125.x);
    r15i.y = bitcast<i32>(t125.y);
    r15i.z = bitcast<i32>(t125.z);
    r15i.w = bitcast<i32>(t125.w);
    // 241: mul r1.w, r14.z, cb4[19].y
    let t126 = bitcast<f32>(r14i.z) * m.ext[19].y;
    r1i.w = bitcast<i32>(t126);
    // 242: mul_sat r1.w, r15.w, r1.w
    let t127 = saturate(bitcast<f32>(r15i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t127);
    // 243: lt r16.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r15.xyzx
    let t128 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = t128.x;
    r16i.y = t128.y;
    r16i.z = t128.z;
    // 244: mad r17.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t129 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r17i.x = bitcast<i32>(t129.x);
    r17i.y = bitcast<i32>(t129.y);
    r17i.z = bitcast<i32>(t129.z);
    // 245: add r17.xyz, r17.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t130 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t130.x);
    r17i.y = bitcast<i32>(t130.y);
    r17i.z = bitcast<i32>(t130.z);
    // 246: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t131 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t131.x);
    r15i.y = bitcast<i32>(t131.y);
    r15i.z = bitcast<i32>(t131.z);
    // 247: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t132 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r15i.x = bitcast<i32>(t132.x);
    r15i.y = bitcast<i32>(t132.y);
    r15i.z = bitcast<i32>(t132.z);
    // 248: movc r15.xyz, r16.xyzx, r17.xyzx, r15.xyzx
    let t133 = select(r15i.xyz, r17i.xyz, (r16i.xyz != vec3<i32>(0i)));
    r15i.x = t133.x;
    r15i.y = t133.y;
    r15i.z = t133.z;
    // 249: add r15.xyz, -r14.xywx, r15.xyzx
    let t134 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t134.x);
    r15i.y = bitcast<i32>(t134.y);
    r15i.z = bitcast<i32>(t134.z);
    // 250: mad_sat r14.xyz, r1.w, r15.xyzx, r14.xywx
    let t135 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)));
    r14i.x = bitcast<i32>(t135.x);
    r14i.y = bitcast<i32>(t135.y);
    r14i.z = bitcast<i32>(t135.z);
    // 251: add r14.xyz, -r13.xyzx, r14.xyzx
    let t136 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t136.x);
    r14i.y = bitcast<i32>(t136.y);
    r14i.z = bitcast<i32>(t136.z);
    // 252: mad r13.xyz, cb4[24].x, r14.xyzx, r13.xyzx
    let t137 = m.color1.xxx * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t137.x);
    r13i.y = bitcast<i32>(t137.y);
    r13i.z = bitcast<i32>(t137.z);
    // 253: sample_indexable(texture2d) r4.zw, r5.xyxx, t10.ywxz, s11
    let t138 = ac_sample(line_tex, 3u, r5.xy, vec4<f32>(0.0)).xz;
    r4.z = t138.x;
    r4.w = t138.y;
    // 254: mul r1.w, r4.z, cb4[2].w
    let t139 = r4.z * m.ext[2].w;
    r1i.w = bitcast<i32>(t139);
    // 255: add r14.xyz, -r13.xyzx, cb4[2].xyzx
    let t140 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + m.ext[2].xyz;
    r14i.x = bitcast<i32>(t140.x);
    r14i.y = bitcast<i32>(t140.y);
    r14i.z = bitcast<i32>(t140.z);
    // 256: mad r13.xyz, r1.w, r14.xyzx, r13.xyzx
    let t141 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t141.x);
    r13i.y = bitcast<i32>(t141.y);
    r13i.z = bitcast<i32>(t141.z);
    // 257: mad r14.xyz, r2.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t142 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r14i.x = bitcast<i32>(t142.x);
    r14i.y = bitcast<i32>(t142.y);
    r14i.z = bitcast<i32>(t142.z);
    // 258: dp3 r15.x, r9.xyzx, r7.xyzx
    let t143 = dot(r9.xyz, r7.xyz);
    r15i.x = bitcast<i32>(t143);
    // 259: dp3 r15.y, r11.xyzx, r7.xyzx
    let t144 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r7.xyz);
    r15i.y = bitcast<i32>(t144);
    // 260: dp3 r15.z, r12.xyzx, r7.xyzx
    let t145 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), r7.xyz);
    r15i.z = bitcast<i32>(t145);
    // 261: dp3 r1.w, r15.xyzx, r1.xyzx
    let t146 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t146);
    // 262: add r1.w, -r1.w, l(1.00000000e+00)
    let t147 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t147);
    // 263: max r3.w, r1.w, l(9.99999975e-05)
    r3.w = max(bitcast<f32>(r1i.w), 0.0001);
    // 264: mul r4.z, r3.w, r3.w
    r4.z = r3.w * r3.w;
    // 265: mul r3.w, r3.w, r4.z
    r3.w = r3.w * r4.z;
    // 266: mad r3.w, r3.w, l(1.20000000e+01), l(3.00000012e-01)
    r3.w = r3.w * 12.0 + 0.3;
    // 267: mul r7.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r7 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 268: round_ni r15.xyzw, r7.xyzw
    let t148 = floor(r7.xyzw);
    r15i.x = bitcast<i32>(t148.x);
    r15i.y = bitcast<i32>(t148.y);
    r15i.z = bitcast<i32>(t148.z);
    r15i.w = bitcast<i32>(t148.w);
    // 269: frc r7.xyzw, r7.xyzw
    r7 = fract(r7.xyzw);
    // 270: mul r16.xyzw, r7.xyzw, r7.xyzw
    let t149 = r7.xyzw * r7.xyzw;
    r16i.x = bitcast<i32>(t149.x);
    r16i.y = bitcast<i32>(t149.y);
    r16i.z = bitcast<i32>(t149.z);
    r16i.w = bitcast<i32>(t149.w);
    // 271: mad r7.xyzw, -r7.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r7 = (-r7.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 272: mul r17.xyzw, r7.xyzw, r16.xyzw
    let t150 = r7.xyzw * vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r17i.x = bitcast<i32>(t150.x);
    r17i.y = bitcast<i32>(t150.y);
    r17i.z = bitcast<i32>(t150.z);
    r17i.w = bitcast<i32>(t150.w);
    // 273: add r18.xyzw, r15.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t151 = vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r18i.x = bitcast<i32>(t151.x);
    r18i.y = bitcast<i32>(t151.y);
    r18i.z = bitcast<i32>(t151.z);
    r18i.w = bitcast<i32>(t151.w);
    // 274: add r19.xyzw, r15.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    r19 = vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    // 275: dp2 r4.z, r15.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r4.z = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(12.9898, 78.233));
    // 276: sincos r4.z, null, r4.z
    let sc276_sin = sin(r4.z);
    r4.z = sc276_sin;
    // 277: mul r4.z, r4.z, l(4.37585469e+04)
    r4.z = r4.z * 43758.547;
    // 278: frc r4.z, r4.z
    r4.z = fract(r4.z);
    // 279: dp2 r5.z, r18.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t152 = dot(vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)), vec2<f32>(12.9898, 78.233));
    r5i.z = bitcast<i32>(t152);
    // 280: sincos r5.z, null, r5.z
    let sc280_sin = sin(bitcast<f32>(r5i.z));
    let t153 = sc280_sin;
    r5i.z = bitcast<i32>(t153);
    // 281: mul r5.z, r5.z, l(4.37585469e+04)
    let t154 = bitcast<f32>(r5i.z) * 43758.547;
    r5i.z = bitcast<i32>(t154);
    // 282: dp2 r5.w, r18.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.w = dot(vec2<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)), vec2<f32>(12.9898, 78.233));
    // 283: sincos r5.w, null, r5.w
    let sc283_sin = sin(r5.w);
    r5.w = sc283_sin;
    // 284: mul r5.w, r5.w, l(4.37585469e+04)
    r5.w = r5.w * 43758.547;
    // 285: frc r5.zw, r5.zzzw
    let t155 = fract(vec2<f32>(bitcast<f32>(r5i.z), r5.w));
    r5i.z = bitcast<i32>(t155.x);
    r5.w = t155.y;
    // 286: dp2 r6.w, r19.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.w = dot(r19.xy, vec2<f32>(12.9898, 78.233));
    // 287: sincos r6.w, null, r6.w
    let sc287_sin = sin(r6.w);
    r6.w = sc287_sin;
    // 288: mul r6.w, r6.w, l(4.37585469e+04)
    r6.w = r6.w * 43758.547;
    // 289: frc r6.w, r6.w
    r6.w = fract(r6.w);
    // 290: mad r7.xyzw, -r16.xyzw, r7.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r7 = (-vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w))) * r7.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 291: mul r5.z, r5.z, r17.x
    let t156 = bitcast<f32>(r5i.z) * bitcast<f32>(r17i.x);
    r5i.z = bitcast<i32>(t156);
    // 292: mad r4.z, r7.x, r4.z, r5.z
    r4.z = r7.x * r4.z + bitcast<f32>(r5i.z);
    // 293: mul r5.z, r6.w, r17.x
    let t157 = r6.w * bitcast<f32>(r17i.x);
    r5i.z = bitcast<i32>(t157);
    // 294: mad r5.z, r7.x, r5.w, r5.z
    let t158 = r7.x * r5.w + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t158);
    // 295: mul r5.z, r5.z, r17.y
    let t159 = bitcast<f32>(r5i.z) * bitcast<f32>(r17i.y);
    r5i.z = bitcast<i32>(t159);
    // 296: mad r4.z, r7.y, r4.z, r5.z
    r4.z = r7.y * r4.z + bitcast<f32>(r5i.z);
    // 297: add r16.xyzw, r15.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t160 = vec4<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t160.x);
    r16i.y = bitcast<i32>(t160.y);
    r16i.z = bitcast<i32>(t160.z);
    r16i.w = bitcast<i32>(t160.w);
    // 298: dp2 r5.z, r15.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t161 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(12.9898, 78.233));
    r5i.z = bitcast<i32>(t161);
    // 299: sincos r5.z, null, r5.z
    let sc299_sin = sin(bitcast<f32>(r5i.z));
    let t162 = sc299_sin;
    r5i.z = bitcast<i32>(t162);
    // 300: mul r5.z, r5.z, l(4.37585469e+04)
    let t163 = bitcast<f32>(r5i.z) * 43758.547;
    r5i.z = bitcast<i32>(t163);
    // 301: dp2 r5.w, r19.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.w = dot(r19.zw, vec2<f32>(12.9898, 78.233));
    // 302: sincos r5.w, null, r5.w
    let sc302_sin = sin(r5.w);
    r5.w = sc302_sin;
    // 303: mul r5.w, r5.w, l(4.37585469e+04)
    r5.w = r5.w * 43758.547;
    // 304: frc r5.zw, r5.zzzw
    let t164 = fract(vec2<f32>(bitcast<f32>(r5i.z), r5.w));
    r5i.z = bitcast<i32>(t164.x);
    r5.w = t164.y;
    // 305: dp2 r6.w, r16.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.w = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(12.9898, 78.233));
    // 306: sincos r6.w, null, r6.w
    let sc306_sin = sin(r6.w);
    r6.w = sc306_sin;
    // 307: mul r6.w, r6.w, l(4.37585469e+04)
    r6.w = r6.w * 43758.547;
    // 308: frc r6.w, r6.w
    r6.w = fract(r6.w);
    // 309: dp2 r7.x, r16.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r7.x = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(12.9898, 78.233));
    // 310: sincos r7.x, null, r7.x
    let sc310_sin = sin(r7.x);
    r7.x = sc310_sin;
    // 311: mul r7.x, r7.x, l(4.37585469e+04)
    r7.x = r7.x * 43758.547;
    // 312: frc r7.x, r7.x
    r7.x = fract(r7.x);
    // 313: mul r5.w, r5.w, r17.z
    r5.w = r5.w * bitcast<f32>(r17i.z);
    // 314: mad r5.z, r7.z, r5.z, r5.w
    let t165 = r7.z * bitcast<f32>(r5i.z) + r5.w;
    r5i.z = bitcast<i32>(t165);
    // 315: mul r5.w, r7.x, r17.z
    r5.w = r7.x * bitcast<f32>(r17i.z);
    // 316: mad r5.w, r7.z, r6.w, r5.w
    r5.w = r7.z * r6.w + r5.w;
    // 317: mul r5.w, r5.w, r17.w
    r5.w = r5.w * bitcast<f32>(r17i.w);
    // 318: mad r5.z, r7.w, r5.z, r5.w
    let t166 = r7.w * bitcast<f32>(r5i.z) + r5.w;
    r5i.z = bitcast<i32>(t166);
    // 319: mul r5.z, r5.z, l(2.50000000e-01)
    let t167 = bitcast<f32>(r5i.z) * 0.25;
    r5i.z = bitcast<i32>(t167);
    // 320: mad r4.z, r4.z, l(1.25000000e-01), r5.z
    r4.z = r4.z * 0.125 + bitcast<f32>(r5i.z);
    // 321: mul r5.zw, v5.xxxy, l(0.00000000e+00, 0.00000000e+00, 3.20000000e+01, 3.20000000e+01)
    let t168 = v5.xy * vec2<f32>(32.0, 32.0);
    r5i.z = bitcast<i32>(t168.x);
    r5.w = t168.y;
    // 322: round_ni r7.xy, r5.zwzz
    let t169 = floor(vec2<f32>(bitcast<f32>(r5i.z), r5.w));
    r7.x = t169.x;
    r7.y = t169.y;
    // 323: frc r5.zw, r5.zzzw
    let t170 = fract(vec2<f32>(bitcast<f32>(r5i.z), r5.w));
    r5i.z = bitcast<i32>(t170.x);
    r5.w = t170.y;
    // 324: mul r7.zw, r5.zzzw, r5.zzzw
    let t171 = vec2<f32>(bitcast<f32>(r5i.z), r5.w) * vec2<f32>(bitcast<f32>(r5i.z), r5.w);
    r7.z = t171.x;
    r7.w = t171.y;
    // 325: mad r5.zw, -r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t172 = (-vec2<f32>(bitcast<f32>(r5i.z), r5.w)) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r5i.z = bitcast<i32>(t172.x);
    r5.w = t172.y;
    // 326: mul r15.xy, r5.zwzz, r7.zwzz
    let t173 = vec2<f32>(bitcast<f32>(r5i.z), r5.w) * r7.zw;
    r15i.x = bitcast<i32>(t173.x);
    r15i.y = bitcast<i32>(t173.y);
    // 327: add r16.xyzw, r7.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t174 = r7.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r16i.x = bitcast<i32>(t174.x);
    r16i.y = bitcast<i32>(t174.y);
    r16i.z = bitcast<i32>(t174.z);
    r16i.w = bitcast<i32>(t174.w);
    // 328: add r15.zw, r7.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t175 = r7.xy + vec2<f32>(1.0, 1.0);
    r15i.z = bitcast<i32>(t175.x);
    r15i.w = bitcast<i32>(t175.y);
    // 329: dp2 r6.w, r7.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.w = dot(r7.xy, vec2<f32>(12.9898, 78.233));
    // 330: sincos r6.w, null, r6.w
    let sc330_sin = sin(r6.w);
    r6.w = sc330_sin;
    // 331: mul r6.w, r6.w, l(4.37585469e+04)
    r6.w = r6.w * 43758.547;
    // 332: frc r6.w, r6.w
    r6.w = fract(r6.w);
    // 333: dp2 r7.x, r16.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r7.x = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(12.9898, 78.233));
    // 334: sincos r7.x, null, r7.x
    let sc334_sin = sin(r7.x);
    r7.x = sc334_sin;
    // 335: mul r7.x, r7.x, l(4.37585469e+04)
    r7.x = r7.x * 43758.547;
    // 336: dp2 r7.y, r16.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r7.y = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(12.9898, 78.233));
    // 337: sincos r7.y, null, r7.y
    let sc337_sin = sin(r7.y);
    r7.y = sc337_sin;
    // 338: mul r7.y, r7.y, l(4.37585469e+04)
    r7.y = r7.y * 43758.547;
    // 339: frc r7.xy, r7.xyxx
    let t176 = fract(r7.xy);
    r7.x = t176.x;
    r7.y = t176.y;
    // 340: dp2 r9.w, r15.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t177 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(12.9898, 78.233));
    r9i.w = bitcast<i32>(t177);
    // 341: sincos r9.w, null, r9.w
    let sc341_sin = sin(bitcast<f32>(r9i.w));
    let t178 = sc341_sin;
    r9i.w = bitcast<i32>(t178);
    // 342: mul r9.w, r9.w, l(4.37585469e+04)
    let t179 = bitcast<f32>(r9i.w) * 43758.547;
    r9i.w = bitcast<i32>(t179);
    // 343: frc r9.w, r9.w
    let t180 = fract(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t180);
    // 344: mad r5.zw, -r7.zzzw, r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t181 = (-r7.zw) * vec2<f32>(bitcast<f32>(r5i.z), r5.w) + vec2<f32>(1.0, 1.0);
    r5i.z = bitcast<i32>(t181.x);
    r5.w = t181.y;
    // 345: mul r7.x, r7.x, r15.x
    r7.x = r7.x * bitcast<f32>(r15i.x);
    // 346: mad r6.w, r5.z, r6.w, r7.x
    r6.w = bitcast<f32>(r5i.z) * r6.w + r7.x;
    // 347: mul r7.x, r9.w, r15.x
    r7.x = bitcast<f32>(r9i.w) * bitcast<f32>(r15i.x);
    // 348: mad r5.z, r5.z, r7.y, r7.x
    let t182 = bitcast<f32>(r5i.z) * r7.y + r7.x;
    r5i.z = bitcast<i32>(t182);
    // 349: mul r5.z, r5.z, r15.y
    let t183 = bitcast<f32>(r5i.z) * bitcast<f32>(r15i.y);
    r5i.z = bitcast<i32>(t183);
    // 350: mad r5.z, r5.w, r6.w, r5.z
    let t184 = r5.w * r6.w + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t184);
    // 351: mad r4.z, r5.z, l(5.00000000e-01), r4.z
    r4.z = bitcast<f32>(r5i.z) * 0.5 + r4.z;
    // 352: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 353: mul r4.z, r4.z, l(7.50000000e-01)
    r4.z = r4.z * 0.75;
    // 354: max r3.w, r3.w, r4.z
    r3.w = max(r3.w, r4.z);
    // 355: add r7.xyz, -r13.xyzx, r14.xyzx
    let t185 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r7.x = t185.x;
    r7.y = t185.y;
    r7.z = t185.z;
    // 356: mad r7.xyz, r3.w, r7.xyzx, r13.xyzx
    let t186 = r3.www * r7.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r7.x = t186.x;
    r7.y = t186.y;
    r7.z = t186.z;
    // 357: mul_sat r1.w, r1.w, l(2.40000000e+01)
    let t187 = saturate(bitcast<f32>(r1i.w) * 24.0);
    r1i.w = bitcast<i32>(t187);
    // 358: add r1.w, -r1.w, l(1.00000000e+00)
    let t188 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t188);
    // 359: add_sat r7.xyz, r1.w, r7.xyzx
    let t189 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r7.xyz);
    r7.x = t189.x;
    r7.y = t189.y;
    r7.z = t189.z;
    // 360: add r7.xyz, -r13.xyzx, r7.xyzx
    let t190 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + r7.xyz;
    r7.x = t190.x;
    r7.y = t190.y;
    r7.z = t190.z;
    // 361: mad r7.xyz, r2.w, r7.xyzx, r13.xyzx
    let t191 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r7.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r7.x = t191.x;
    r7.y = t191.y;
    r7.z = t191.z;
    // 362: dp3 r1.w, r1.xyzx, r8.xyzx
    let t192 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r8.xyz);
    r1i.w = bitcast<i32>(t192);
    // 363: mul r3.w, cb4[19].z, l(3.00000012e-01)
    r3.w = m.ext[19].z * 0.3;
    // 364: max r3.w, r3.w, cb4[22].w
    r3.w = max(r3.w, m.ext[22].w);
    // 365: mad_sat r4.z, r1.w, l(-3.49999994e-01), l(9.49999988e-01)
    r4.z = saturate(bitcast<f32>(r1i.w) * -0.35 + 0.95);
    // 366: mad r14.xyz, r7.xyzx, r4.z, -r7.xyzx
    let t193 = r7.xyz * r4.zzz + (-r7.xyz);
    r14i.x = bitcast<i32>(t193.x);
    r14i.y = bitcast<i32>(t193.y);
    r14i.z = bitcast<i32>(t193.z);
    // 367: mad r7.xyz, r3.w, r14.xyzx, r7.xyzx
    let t194 = r3.www * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + r7.xyz;
    r7.x = t194.x;
    r7.y = t194.y;
    r7.z = t194.z;
    // 368: mad_sat r7.xyw, cb4[22].w, r10.yzyx, r7.yzyx
    let t195 = saturate(m.ext[22].www * r10.yzx + r7.yzx);
    r7.x = t195.x;
    r7.y = t195.y;
    r7.w = t195.z;
    // 369: dp3 r3.w, r7.wxyw, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.w = dot(r7.wxy, vec3<f32>(0.299, 0.587, 0.114));
    // 370: add r10.xyz, -r7.wxyw, r3.w
    let t196 = (-r7.wxy) + r3.www;
    r10.x = t196.x;
    r10.y = t196.y;
    r10.z = t196.z;
    // 371: mad r10.xyz, r10.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r7.wxyw
    let t197 = r10.xyz * vec3<f32>(-0.5, -0.5, -0.5) + r7.wxy;
    r10.x = t197.x;
    r10.y = t197.y;
    r10.z = t197.z;
    // 372: add r14.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t198 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r14i.x = bitcast<i32>(t198.x);
    r14i.y = bitcast<i32>(t198.y);
    r14i.z = bitcast<i32>(t198.z);
    // 373: dp3 r3.w, r14.xyzx, r14.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    // 374: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 375: mul r14.xyz, r3.w, r14.xyzx
    let t199 = r3.www * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t199.x);
    r14i.y = bitcast<i32>(t199.y);
    r14i.z = bitcast<i32>(t199.z);
    // 376: dp3 r3.w, r14.xyzx, r8.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), r8.xyz);
    // 377: add r3.w, r3.w, l(1.00000000e+00)
    r3.w = r3.w + 1.0;
    // 378: mad_sat r14.y, r3.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t200 = saturate(r3.w * -0.5 + 1.0);
    r14i.y = bitcast<i32>(t200);
    // 379: mul r3.w, r14.y, l(5.00000000e-01)
    r3.w = bitcast<f32>(r14i.y) * 0.5;
    // 380: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t201 = r10.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r10.x = t201.x;
    r10.y = t201.y;
    r10.z = t201.z;
    // 381: mad r10.xyz, r3.w, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t202 = r3.www * r10.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r10.x = t202.x;
    r10.y = t202.y;
    r10.z = t202.z;
    // 382: mul r10.xyz, r7.wxyw, r10.xyzx
    let t203 = r7.wxy * r10.xyz;
    r10.x = t203.x;
    r10.y = t203.y;
    r10.z = t203.z;
    // 383: mad r15.xyz, r10.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t204 = r10.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r15i.x = bitcast<i32>(t204.x);
    r15i.y = bitcast<i32>(t204.y);
    r15i.z = bitcast<i32>(t204.z);
    // 384: add r3.w, r15.y, r15.x
    r3.w = bitcast<f32>(r15i.y) + bitcast<f32>(r15i.x);
    // 385: add r3.w, r15.z, r3.w
    r3.w = bitcast<f32>(r15i.z) + r3.w;
    // 386: mad r16.xyz, r3.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t205 = r3.www * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r16i.x = bitcast<i32>(t205.x);
    r16i.y = bitcast<i32>(t205.y);
    r16i.z = bitcast<i32>(t205.z);
    // 387: mad r3.w, r16.x, l(7.50000000e-01), l(1.00000000e+00)
    r3.w = bitcast<f32>(r16i.x) * 0.75 + 1.0;
    // 388: dp3 r9.x, r9.xyzx, r6.xyzx
    r9.x = dot(r9.xyz, r6.xyz);
    // 389: dp3 r9.y, r11.xyzx, r6.xyzx
    r9.y = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r6.xyz);
    // 390: dp3 r9.z, r12.xyzx, r6.xyzx
    r9.z = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), r6.xyz);
    // 391: dp3 r4.z, r9.xyzx, r9.xyzx
    r4.z = dot(r9.xyz, r9.xyz);
    // 392: rsq r4.z, r4.z
    r4.z = inverseSqrt(r4.z);
    // 393: mul r6.xyz, r4.z, r9.xyzx
    let t206 = r4.zzz * r9.xyz;
    r6.x = t206.x;
    r6.y = t206.y;
    r6.z = t206.z;
    // 394: dp3 r5.z, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t207 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r5i.z = bitcast<i32>(t207);
    // 395: mul_sat r5.z, r5.z, l(1.00000000e+01)
    let t208 = saturate(bitcast<f32>(r5i.z) * 10.0);
    r5i.z = bitcast<i32>(t208);
    // 396: mad r5.w, r5.z, l(-2.00000000e+00), l(3.00000000e+00)
    r5.w = bitcast<f32>(r5i.z) * -2.0 + 3.0;
    // 397: mul r5.z, r5.z, r5.z
    let t209 = bitcast<f32>(r5i.z) * bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t209);
    // 398: mul r5.z, r5.z, r5.w
    let t210 = bitcast<f32>(r5i.z) * r5.w;
    r5i.z = bitcast<i32>(t210);
    // 399: min r5.z, r5.z, l(1.00000000e+00)
    let t211 = min(bitcast<f32>(r5i.z), 1.0);
    r5i.z = bitcast<i32>(t211);
    // 400: mad r9.xzw, cb0[6].xxyz, r0.w, -r1.xxyz
    let t212 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r9.x = t212.x;
    r9.z = t212.y;
    r9i.w = bitcast<i32>(t212.z);
    // 401: mad r9.xzw, r5.z, r9.xxzw, r1.xxyz
    let t213 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * vec3<f32>(r9.x, r9.z, bitcast<f32>(r9i.w)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r9.x = t213.x;
    r9.z = t213.y;
    r9i.w = bitcast<i32>(t213.z);
    // 402: dp3 r0.w, r9.xzwx, r8.xyzx
    let t214 = dot(vec3<f32>(r9.x, r9.z, bitcast<f32>(r9i.w)), r8.xyz);
    r0i.w = bitcast<i32>(t214);
    // 403: mov_sat r5.z, r0.w
    let t215 = saturate(bitcast<f32>(r0i.w));
    r5i.z = bitcast<i32>(t215);
    // 404: max r5.w, cb4[21].w, l(1.00000005e-03)
    r5.w = max(m.ext[21].w, 0.001);
    // 405: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 406: add r4.y, -r4.y, l(1.00000000e+00)
    r4.y = (-r4.y) + 1.0;
    // 407: mul r6.w, r5.w, r4.y
    r6.w = r5.w * r4.y;
    // 408: mul r9.x, r6.w, cb4[0].z
    r9.x = r6.w * m.ext[0].z;
    // 409: mov_sat r9.x, r9.x
    r9.x = saturate(r9.x);
    // 410: add r9.x, -r9.x, l(1.00000000e+00)
    r9.x = (-r9.x) + 1.0;
    // 411: mul r5.z, r5.z, r9.x
    let t216 = bitcast<f32>(r5i.z) * r9.x;
    r5i.z = bitcast<i32>(t216);
    // 412: mul r5.z, r5.z, l(9.52381015e-01)
    let t217 = bitcast<f32>(r5i.z) * 0.952381;
    r5i.z = bitcast<i32>(t217);
    // 413: sample_c_lz_indexable(texture2d) r9.z, v4.xyxx, t14.x, s0, v4.z
    r9.z = ac_shadow;
    // 414: add r9.w, -cb3[27].x, l(1.00000000e+00)
    let t218 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r9i.w = bitcast<i32>(t218);
    // 415: mad r9.z, r9.z, cb3[27].x, r9.w
    r9.z = r9.z * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r9i.w);
    // 416: ge r9.w, l(0.00000000e+00), v4.z
    r9i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 417: ge r10.w, v4.z, l(1.00000000e+00)
    r10i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 418: or r9.w, r9.w, r10.w
    r9i.w = r9i.w | r10i.w;
    // 419: movc r9.z, r9.w, l(1.00000000e+00), r9.z
    r9.z = select(r9.z, 1.0, (r9i.w != i32(0i)));
    // 420: mul r9.z, r9.z, cb2[11].z
    r9.z = r9.z * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 421: sample_indexable(texture2d) r5.z, r5.z, t11.xzyw, s12
    let t219 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)), 0.0).y;
    r5i.z = bitcast<i32>(t219);
    // 422: div r0.xy, r0.xyxx, v1.w
    let t220 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t220.x);
    r0i.y = bitcast<i32>(t220.y);
    // 423: min r9.w, cb0[11].x, cb2[11].y
    let t221 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r9i.w = bitcast<i32>(t221);
    // 424: ftoi r9.w, r9.w
    r9i.w = i32(bitcast<f32>(r9i.w));
    // 425: add r11.xyz, v2.xyzx, -cb0[20].xyzx
    let t222 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r11i.x = bitcast<i32>(t222.x);
    r11i.y = bitcast<i32>(t222.y);
    r11i.z = bitcast<i32>(t222.z);
    // 426: dp3 r10.w, r11.xyzx, r11.xyzx
    let t223 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r10i.w = bitcast<i32>(t223);
    // 427: mad_sat r10.w, r10.w, cb3[31].x, cb3[31].y
    let t224 = saturate(bitcast<f32>(r10i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r10i.w = bitcast<i32>(t224);
    // 428: mov r11.xyzw, l(0, 0, 0, 0)
    r11i = vec4<i32>(0i, 0i, 0i, 0i);
    // 429: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 430: uge r12.x, r11.w, r9.w
        r12i.x = select(i32(0i), i32(-1i), bitcast<u32>(r11i.w) >= bitcast<u32>(r9i.w));
        // 431: breakp_nz r12.x
        if (r12i.x != 0i) { break; }
        // 432: ushr r12.x, r11.w, l(2)
        r12i.x = bitcast<i32>(bitcast<u32>(r11i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 433: and r12.y, r11.w, l(3)
        r12i.y = r11i.w & 3i;
        // 434: dp4 r12.x, cb2[r12.x + 12].xyzw, icb[r12.y + 0].xyzw
        let t225 = dot(ac_per_draw(r12i.x + 12).xyzw, ac_cloth_alpha_icb[r12i.y + 0].xyzw);
        r12i.x = bitcast<i32>(t225);
        // 435: ftoi r12.x, r12.x
        r12i.x = i32(bitcast<f32>(r12i.x));
        // 436: mad r12.yzw, -v2.xxyz, cb1[r12.x + 0].w, cb1[r12.x + 0].xxyz
        let t226 = (-v2.xyz) * ac_add_light(i, r12i.x, 0).www + ac_add_light(i, r12i.x, 0).xyz;
        r12i.y = bitcast<i32>(t226.x);
        r12i.z = bitcast<i32>(t226.y);
        r12i.w = bitcast<i32>(t226.z);
        // 437: dp3 r14.z, r12.yzwy, r12.yzwy
        let t227 = dot(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
        r14i.z = bitcast<i32>(t227);
        // 438: max r14.z, r14.z, l(6.10351563e-05)
        let t228 = max(bitcast<f32>(r14i.z), 6.1035156e-5);
        r14i.z = bitcast<i32>(t228);
        // 439: rsq r14.w, r14.z
        let t229 = inverseSqrt(bitcast<f32>(r14i.z));
        r14i.w = bitcast<i32>(t229);
        // 440: mul r12.yzw, r12.yyzw, r14.w
        let t230 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w));
        r12i.y = bitcast<i32>(t230.x);
        r12i.z = bitcast<i32>(t230.y);
        r12i.w = bitcast<i32>(t230.z);
        // 441: rcp r14.w, r14.z
        let t231 = 1.0 / bitcast<f32>(r14i.z);
        r14i.w = bitcast<i32>(t231);
        // 442: mul r14.z, r14.z, cb1[r12.x + 512].x
        let t232 = bitcast<f32>(r14i.z) * ac_add_light(i, r12i.x, 512).x;
        r14i.z = bitcast<i32>(t232);
        // 443: mad r14.z, -r14.z, r14.z, l(1.00000000e+00)
        let t233 = (-bitcast<f32>(r14i.z)) * bitcast<f32>(r14i.z) + 1.0;
        r14i.z = bitcast<i32>(t233);
        // 444: max r14.z, r14.z, l(0.00000000e+00)
        let t234 = max(bitcast<f32>(r14i.z), 0.0);
        r14i.z = bitcast<i32>(t234);
        // 445: mul r14.z, r14.z, r14.z
        let t235 = bitcast<f32>(r14i.z) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t235);
        // 446: mul r14.z, r14.z, r14.w
        let t236 = bitcast<f32>(r14i.z) * bitcast<f32>(r14i.w);
        r14i.z = bitcast<i32>(t236);
        // 447: dp3 r14.w, cb1[r12.x + 768].xyzx, r12.yzwy
        let t237 = dot(ac_add_light(i, r12i.x, 768).xyz, vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
        r14i.w = bitcast<i32>(t237);
        // 448: mad_sat r14.w, r14.w, cb1[r12.x + 512].z, cb1[r12.x + 512].w
        let t238 = saturate(bitcast<f32>(r14i.w) * ac_add_light(i, r12i.x, 512).z + ac_add_light(i, r12i.x, 512).w);
        r14i.w = bitcast<i32>(t238);
        // 449: mul r14.w, r14.w, r14.w
        let t239 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t239);
        // 450: mul r14.z, r14.w, r14.z
        let t240 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t240);
        // 451: ftoi r14.w, cb3[r12.x + 33].w
        r14i.w = i32(ac_add_shadow(r12i.x, 33).w);
        // 452: ige r15.w, r14.w, l(0)
        r15i.w = select(i32(0i), i32(-1i), r14i.w >= 0i);
        // 453: if_nz r15.w
        if (r15i.w != 0i) {
            // 454: ne r15.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r12.x + 33].z
            r15i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r12i.x, 33).z);
            // 455: if_nz r15.w
            if (r15i.w != 0i) {
                // 456: ge r17.xyz, |r12.wwzw|, |r12.yzyy|
                let t241 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.z))) >= abs(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.y))));
                r17i.x = t241.x;
                r17i.y = t241.y;
                r17i.z = t241.z;
                // 457: and r15.w, r17.y, r17.x
                r15i.w = r17i.y & r17i.x;
                // 458: lt r17.xyw, -r12.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t242 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.z), bitcast<f32>(r12i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t242.x;
                r17i.y = t242.y;
                r17i.w = t242.z;
                // 459: movc r16.xw, r17.xxxy, l(5.00000000e+00, 0, 0, 3.00000000e+00), l(4.00000000e+00, 0, 0, 2.00000000e+00)
                let t243 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r16i.x = t243.x;
                r16i.w = t243.y;
                // 460: and r17.x, r17.w, l(1065353216)
                r17i.x = r17i.w & 1065353216i;
                // 461: movc r16.w, r17.z, r16.w, r17.x
                r16i.w = select(r17i.x, r16i.w, (r17i.z != i32(0i)));
                // 462: movc r15.w, r15.w, r16.x, r16.w
                r15i.w = select(r16i.w, r16i.x, (r15i.w != i32(0i)));
                // 463: round_z r16.x, cb3[r12.x + 33].w
                let t244 = trunc(ac_add_shadow(r12i.x, 33).w);
                r16i.x = bitcast<i32>(t244);
                // 464: add r15.w, r15.w, r16.x
                let t245 = bitcast<f32>(r15i.w) + bitcast<f32>(r16i.x);
                r15i.w = bitcast<i32>(t245);
                // 465: ftoi r14.w, r15.w
                r14i.w = i32(bitcast<f32>(r15i.w));
                // 466: endif
            }
            // 467: ishl r14.w, r14.w, l(2)
            r14i.w = r14i.w << (bitcast<u32>(2i) & u32(31u));
            // 468: mul r17.xyzw, v2.y, cb3[r14.w + 290].xyzw
            let t246 = v2.yyyy * ac_add_shadow(r14i.w, 290).xyzw;
            r17i.x = bitcast<i32>(t246.x);
            r17i.y = bitcast<i32>(t246.y);
            r17i.z = bitcast<i32>(t246.z);
            r17i.w = bitcast<i32>(t246.w);
            // 469: mad r17.xyzw, cb3[r14.w + 289].xyzw, v2.x, r17.xyzw
            let t247 = ac_add_shadow(r14i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t247.x);
            r17i.y = bitcast<i32>(t247.y);
            r17i.z = bitcast<i32>(t247.z);
            r17i.w = bitcast<i32>(t247.w);
            // 470: mad r17.xyzw, cb3[r14.w + 291].xyzw, v2.z, r17.xyzw
            let t248 = ac_add_shadow(r14i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t248.x);
            r17i.y = bitcast<i32>(t248.y);
            r17i.z = bitcast<i32>(t248.z);
            r17i.w = bitcast<i32>(t248.w);
            // 471: add r17.xyzw, r17.xyzw, cb3[r14.w + 292].xyzw
            let t249 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + ac_add_shadow(r14i.w, 292).xyzw;
            r17i.x = bitcast<i32>(t249.x);
            r17i.y = bitcast<i32>(t249.y);
            r17i.z = bitcast<i32>(t249.z);
            r17i.w = bitcast<i32>(t249.w);
            // 472: div r17.xyz, r17.xyzx, r17.w
            let t250 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) / vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t250.x);
            r17i.y = bitcast<i32>(t250.y);
            r17i.z = bitcast<i32>(t250.z);
            // 473: sample_c_lz_indexable(texture2d) r14.w, r17.xyxx, t15.x, s0, r17.z
            let t251 = 1.0;
            r14i.w = bitcast<i32>(t251);
            // 474: add r15.w, l(1.00000000e+00), -cb3[r12.x + 33].x
            let t252 = 1.0 + (-ac_add_shadow(r12i.x, 33).x);
            r15i.w = bitcast<i32>(t252);
            // 475: mad r14.w, r14.w, cb3[r12.x + 33].x, r15.w
            let t253 = bitcast<f32>(r14i.w) * ac_add_shadow(r12i.x, 33).x + bitcast<f32>(r15i.w);
            r14i.w = bitcast<i32>(t253);
            // 476: ge r15.w, l(0.00000000e+00), r17.z
            r15i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r17i.z));
            // 477: ge r16.x, r17.z, l(1.00000000e+00)
            r16i.x = select(i32(0i), i32(-1i), bitcast<f32>(r17i.z) >= 1.0);
            // 478: or r15.w, r15.w, r16.x
            r15i.w = r15i.w | r16i.x;
            // 479: movc r14.w, r15.w, l(1.00000000e+00), r14.w
            r14i.w = select(r14i.w, bitcast<i32>(1.0), (r15i.w != i32(0i)));
            // 480: else
        } else {
            // 481: mov r14.w, l(1.00000000e+00)
            r14i.w = bitcast<i32>(1.0);
            // 482: endif
        }
        // 483: add r15.w, -r14.w, l(1.00000000e+00)
        let t254 = (-bitcast<f32>(r14i.w)) + 1.0;
        r15i.w = bitcast<i32>(t254);
        // 484: mad r14.w, r10.w, r15.w, r14.w
        let t255 = bitcast<f32>(r10i.w) * bitcast<f32>(r15i.w) + bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t255);
        // 485: and r15.w, cb2[10].x, cb1[r12.x + 1280].x
        r15i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r12i.x, 1280).x);
        // 486: mul r14.z, r14.w, r14.z
        let t256 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t256);
        // 487: mul r17.xyz, r14.z, cb1[r12.x + 256].xyzx
        let t257 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * ac_add_light(i, r12i.x, 256).xyz;
        r17i.x = bitcast<i32>(t257.x);
        r17i.y = bitcast<i32>(t257.y);
        r17i.z = bitcast<i32>(t257.z);
        // 488: dp3_sat r12.x, r8.xyzx, r12.yzwy
        let t258 = saturate(dot(r8.xyz, vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w))));
        r12i.x = bitcast<i32>(t258);
        // 489: mad r12.xyz, r17.xyzx, r12.x, r11.xyzx
        let t259 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
        r12i.x = bitcast<i32>(t259.x);
        r12i.y = bitcast<i32>(t259.y);
        r12i.z = bitcast<i32>(t259.z);
        // 490: movc r11.xyz, r15.w, r12.xyzx, r11.xyzx
        let t260 = select(r11i.xyz, r12i.xyz, (r15i.www != vec3<i32>(0i)));
        r11i.x = t260.x;
        r11i.y = t260.y;
        r11i.z = t260.z;
        // 491: iadd r11.w, r11.w, l(1)
        r11i.w = r11i.w + 1i;
        // 492: endloop
    }
    // 493: mov r12.xyz, l(0, 0, 0, 0)
    let t261 = vec3<i32>(0i, 0i, 0i);
    r12i.x = t261.x;
    r12i.y = t261.y;
    r12i.z = t261.z;
    // 494: mov r11.w, l(0)
    r11i.w = 0i;
    // 495: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 496: uge r12.w, r11.w, r9.w
        r12i.w = select(i32(0i), i32(-1i), bitcast<u32>(r11i.w) >= bitcast<u32>(r9i.w));
        // 497: breakp_nz r12.w
        if (r12i.w != 0i) { break; }
        // 498: ushr r12.w, r11.w, l(2)
        r12i.w = bitcast<i32>(bitcast<u32>(r11i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 499: and r14.z, r11.w, l(3)
        r14i.z = r11i.w & 3i;
        // 500: dp4 r12.w, cb2[r12.w + 12].xyzw, icb[r14.z + 0].xyzw
        let t262 = dot(ac_per_draw(r12i.w + 12).xyzw, ac_cloth_alpha_icb[r14i.z + 0].xyzw);
        r12i.w = bitcast<i32>(t262);
        // 501: ftoi r12.w, r12.w
        r12i.w = i32(bitcast<f32>(r12i.w));
        // 502: mad r17.xyz, -v2.xyzx, cb1[r12.w + 0].w, cb1[r12.w + 0].xyzx
        let t263 = (-v2.xyz) * ac_add_light(i, r12i.w, 0).www + ac_add_light(i, r12i.w, 0).xyz;
        r17i.x = bitcast<i32>(t263.x);
        r17i.y = bitcast<i32>(t263.y);
        r17i.z = bitcast<i32>(t263.z);
        // 503: dp3 r14.z, r17.xyzx, r17.xyzx
        let t264 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
        r14i.z = bitcast<i32>(t264);
        // 504: max r14.z, r14.z, l(6.10351563e-05)
        let t265 = max(bitcast<f32>(r14i.z), 6.1035156e-5);
        r14i.z = bitcast<i32>(t265);
        // 505: rsq r14.w, r14.z
        let t266 = inverseSqrt(bitcast<f32>(r14i.z));
        r14i.w = bitcast<i32>(t266);
        // 506: mul r17.xyz, r14.w, r17.xyzx
        let t267 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
        r17i.x = bitcast<i32>(t267.x);
        r17i.y = bitcast<i32>(t267.y);
        r17i.z = bitcast<i32>(t267.z);
        // 507: rcp r14.w, r14.z
        let t268 = 1.0 / bitcast<f32>(r14i.z);
        r14i.w = bitcast<i32>(t268);
        // 508: mul r14.z, r14.z, cb1[r12.w + 512].x
        let t269 = bitcast<f32>(r14i.z) * ac_add_light(i, r12i.w, 512).x;
        r14i.z = bitcast<i32>(t269);
        // 509: mad r14.z, -r14.z, r14.z, l(1.00000000e+00)
        let t270 = (-bitcast<f32>(r14i.z)) * bitcast<f32>(r14i.z) + 1.0;
        r14i.z = bitcast<i32>(t270);
        // 510: max r14.z, r14.z, l(0.00000000e+00)
        let t271 = max(bitcast<f32>(r14i.z), 0.0);
        r14i.z = bitcast<i32>(t271);
        // 511: mul r14.z, r14.z, r14.z
        let t272 = bitcast<f32>(r14i.z) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t272);
        // 512: mul r14.z, r14.z, r14.w
        let t273 = bitcast<f32>(r14i.z) * bitcast<f32>(r14i.w);
        r14i.z = bitcast<i32>(t273);
        // 513: dp3 r14.w, cb1[r12.w + 768].xyzx, r17.xyzx
        let t274 = dot(ac_add_light(i, r12i.w, 768).xyz, vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
        r14i.w = bitcast<i32>(t274);
        // 514: mad_sat r14.w, r14.w, cb1[r12.w + 512].z, cb1[r12.w + 512].w
        let t275 = saturate(bitcast<f32>(r14i.w) * ac_add_light(i, r12i.w, 512).z + ac_add_light(i, r12i.w, 512).w);
        r14i.w = bitcast<i32>(t275);
        // 515: mul r14.w, r14.w, r14.w
        let t276 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t276);
        // 516: mul r14.z, r14.w, r14.z
        let t277 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t277);
        // 517: ftoi r14.w, cb3[r12.w + 33].w
        r14i.w = i32(ac_add_shadow(r12i.w, 33).w);
        // 518: ige r15.w, r14.w, l(0)
        r15i.w = select(i32(0i), i32(-1i), r14i.w >= 0i);
        // 519: if_nz r15.w
        if (r15i.w != 0i) {
            // 520: ne r15.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r12.w + 33].z
            r15i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r12i.w, 33).z);
            // 521: if_nz r15.w
            if (r15i.w != 0i) {
                // 522: ge r18.xyz, |r17.zzyz|, |r17.xyxx|
                let t278 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) >= abs(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x))));
                r18i.x = t278.x;
                r18i.y = t278.y;
                r18i.z = t278.z;
                // 523: and r15.w, r18.y, r18.x
                r15i.w = r18i.y & r18i.x;
                // 524: lt r18.xyw, -r17.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t279 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r18i.x = t279.x;
                r18i.y = t279.y;
                r18i.w = t279.z;
                // 525: movc r16.xw, r18.xxxy, l(5.00000000e+00, 0, 0, 3.00000000e+00), l(4.00000000e+00, 0, 0, 2.00000000e+00)
                let t280 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r18i.xy != vec2<i32>(0i)));
                r16i.x = t280.x;
                r16i.w = t280.y;
                // 526: and r17.w, r18.w, l(1065353216)
                r17i.w = r18i.w & 1065353216i;
                // 527: movc r16.w, r18.z, r16.w, r17.w
                r16i.w = select(r17i.w, r16i.w, (r18i.z != i32(0i)));
                // 528: movc r15.w, r15.w, r16.x, r16.w
                r15i.w = select(r16i.w, r16i.x, (r15i.w != i32(0i)));
                // 529: round_z r16.x, cb3[r12.w + 33].w
                let t281 = trunc(ac_add_shadow(r12i.w, 33).w);
                r16i.x = bitcast<i32>(t281);
                // 530: add r15.w, r15.w, r16.x
                let t282 = bitcast<f32>(r15i.w) + bitcast<f32>(r16i.x);
                r15i.w = bitcast<i32>(t282);
                // 531: ftoi r14.w, r15.w
                r14i.w = i32(bitcast<f32>(r15i.w));
                // 532: endif
            }
            // 533: ishl r14.w, r14.w, l(2)
            r14i.w = r14i.w << (bitcast<u32>(2i) & u32(31u));
            // 534: mul r18.xyzw, v2.y, cb3[r14.w + 290].xyzw
            let t283 = v2.yyyy * ac_add_shadow(r14i.w, 290).xyzw;
            r18i.x = bitcast<i32>(t283.x);
            r18i.y = bitcast<i32>(t283.y);
            r18i.z = bitcast<i32>(t283.z);
            r18i.w = bitcast<i32>(t283.w);
            // 535: mad r18.xyzw, cb3[r14.w + 289].xyzw, v2.x, r18.xyzw
            let t284 = ac_add_shadow(r14i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t284.x);
            r18i.y = bitcast<i32>(t284.y);
            r18i.z = bitcast<i32>(t284.z);
            r18i.w = bitcast<i32>(t284.w);
            // 536: mad r18.xyzw, cb3[r14.w + 291].xyzw, v2.z, r18.xyzw
            let t285 = ac_add_shadow(r14i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t285.x);
            r18i.y = bitcast<i32>(t285.y);
            r18i.z = bitcast<i32>(t285.z);
            r18i.w = bitcast<i32>(t285.w);
            // 537: add r18.xyzw, r18.xyzw, cb3[r14.w + 292].xyzw
            let t286 = vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + ac_add_shadow(r14i.w, 292).xyzw;
            r18i.x = bitcast<i32>(t286.x);
            r18i.y = bitcast<i32>(t286.y);
            r18i.z = bitcast<i32>(t286.z);
            r18i.w = bitcast<i32>(t286.w);
            // 538: div r18.xyz, r18.xyzx, r18.w
            let t287 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) / vec3<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t287.x);
            r18i.y = bitcast<i32>(t287.y);
            r18i.z = bitcast<i32>(t287.z);
            // 539: sample_c_lz_indexable(texture2d) r14.w, r18.xyxx, t15.x, s0, r18.z
            let t288 = 1.0;
            r14i.w = bitcast<i32>(t288);
            // 540: add r15.w, l(1.00000000e+00), -cb3[r12.w + 33].x
            let t289 = 1.0 + (-ac_add_shadow(r12i.w, 33).x);
            r15i.w = bitcast<i32>(t289);
            // 541: mad r14.w, r14.w, cb3[r12.w + 33].x, r15.w
            let t290 = bitcast<f32>(r14i.w) * ac_add_shadow(r12i.w, 33).x + bitcast<f32>(r15i.w);
            r14i.w = bitcast<i32>(t290);
            // 542: ge r15.w, l(0.00000000e+00), r18.z
            r15i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r18i.z));
            // 543: ge r16.x, r18.z, l(1.00000000e+00)
            r16i.x = select(i32(0i), i32(-1i), bitcast<f32>(r18i.z) >= 1.0);
            // 544: or r15.w, r15.w, r16.x
            r15i.w = r15i.w | r16i.x;
            // 545: movc r14.w, r15.w, l(1.00000000e+00), r14.w
            r14i.w = select(r14i.w, bitcast<i32>(1.0), (r15i.w != i32(0i)));
            // 546: else
        } else {
            // 547: mov r14.w, l(1.00000000e+00)
            r14i.w = bitcast<i32>(1.0);
            // 548: endif
        }
        // 549: add r15.w, -r14.w, l(1.00000000e+00)
        let t291 = (-bitcast<f32>(r14i.w)) + 1.0;
        r15i.w = bitcast<i32>(t291);
        // 550: mad r14.w, r10.w, r15.w, r14.w
        let t292 = bitcast<f32>(r10i.w) * bitcast<f32>(r15i.w) + bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t292);
        // 551: and r15.w, cb2[10].x, cb1[r12.w + 1280].x
        r15i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r12i.w, 1280).x);
        // 552: mul r14.z, r14.w, r14.z
        let t293 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t293);
        // 553: mul r18.xyz, r14.z, cb1[r12.w + 256].xyzx
        let t294 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * ac_add_light(i, r12i.w, 256).xyz;
        r18i.x = bitcast<i32>(t294.x);
        r18i.y = bitcast<i32>(t294.y);
        r18i.z = bitcast<i32>(t294.z);
        // 554: dp3 r12.w, r17.xyzx, r8.xyzx
        let t295 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), r8.xyz);
        r12i.w = bitcast<i32>(t295);
        // 555: mad r12.w, r12.w, l(5.00000000e-01), l(5.00000000e-01)
        let t296 = bitcast<f32>(r12i.w) * 0.5 + 0.5;
        r12i.w = bitcast<i32>(t296);
        // 556: mad r17.xyz, r12.w, r18.xyzx, r12.xyzx
        let t297 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
        r17i.x = bitcast<i32>(t297.x);
        r17i.y = bitcast<i32>(t297.y);
        r17i.z = bitcast<i32>(t297.z);
        // 557: movc r12.xyz, r15.w, r17.xyzx, r12.xyzx
        let t298 = select(r12i.xyz, r17i.xyz, (r15i.www != vec3<i32>(0i)));
        r12i.x = t298.x;
        r12i.y = t298.y;
        r12i.z = t298.z;
        // 558: iadd r11.w, r11.w, l(1)
        r11i.w = r11i.w + 1i;
        // 559: endloop
    }
    // 560: add r12.xyz, -r11.xyzx, r12.xyzx
    let t299 = (-vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z))) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t299.x);
    r12i.y = bitcast<i32>(t299.y);
    r12i.z = bitcast<i32>(t299.z);
    // 561: mad r11.xyz, r12.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r11.xyzx
    let t300 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t300.x);
    r11i.y = bitcast<i32>(t300.y);
    r11i.z = bitcast<i32>(t300.z);
    // 562: log r12.xyz, r11.xyzx
    let t301 = log2(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r12i.x = bitcast<i32>(t301.x);
    r12i.y = bitcast<i32>(t301.y);
    r12i.z = bitcast<i32>(t301.z);
    // 563: mul r12.xyz, r12.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t302 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r12i.x = bitcast<i32>(t302.x);
    r12i.y = bitcast<i32>(t302.y);
    r12i.z = bitcast<i32>(t302.z);
    // 564: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t303 = max(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r12i.x = bitcast<i32>(t303.x);
    r12i.y = bitcast<i32>(t303.y);
    r12i.z = bitcast<i32>(t303.z);
    // 565: min r12.xyz, r12.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t304 = min(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r12i.x = bitcast<i32>(t304.x);
    r12i.y = bitcast<i32>(t304.y);
    r12i.z = bitcast<i32>(t304.z);
    // 566: mov_sat r11.xyz, r11.xyzx
    let t305 = saturate(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r11i.x = bitcast<i32>(t305.x);
    r11i.y = bitcast<i32>(t305.y);
    r11i.z = bitcast<i32>(t305.z);
    // 567: add r11.xyz, r12.xyzx, r11.xyzx
    let t306 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t306.x);
    r11i.y = bitcast<i32>(t306.y);
    r11i.z = bitcast<i32>(t306.z);
    // 568: dp3 r9.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t307 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r9i.w = bitcast<i32>(t307);
    // 569: add r10.w, -r5.z, l(1.00000000e+00)
    let t308 = (-bitcast<f32>(r5i.z)) + 1.0;
    r10i.w = bitcast<i32>(t308);
    // 570: mad_sat r10.w, r9.z, r10.w, r9.w
    let t309 = saturate(r9.z * bitcast<f32>(r10i.w) + bitcast<f32>(r9i.w));
    r10i.w = bitcast<i32>(t309);
    // 571: add r12.xy, r10.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t310 = vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) + vec2<f32>(-0.7, -0.3);
    r12i.x = bitcast<i32>(t310.x);
    r12i.y = bitcast<i32>(t310.y);
    // 572: mul_sat r12.xy, r12.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t311 = saturate(vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r12i.x = bitcast<i32>(t311.x);
    r12i.y = bitcast<i32>(t311.y);
    // 573: mad r12.zw, r12.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t312 = vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r12i.z = bitcast<i32>(t312.x);
    r12i.w = bitcast<i32>(t312.y);
    // 574: mul r12.xy, r12.xyxx, r12.xyxx
    let t313 = vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y));
    r12i.x = bitcast<i32>(t313.x);
    r12i.y = bitcast<i32>(t313.y);
    // 575: mul r12.xy, r12.xyxx, r12.zwzz
    let t314 = vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) * vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t314.x);
    r12i.y = bitcast<i32>(t314.y);
    // 576: min r12.xy, r12.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t315 = min(vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)), vec2<f32>(1.0, 1.0));
    r12i.x = bitcast<i32>(t315.x);
    r12i.y = bitcast<i32>(t315.y);
    // 577: max r11.w, r5.z, r12.x
    let t316 = max(bitcast<f32>(r5i.z), bitcast<f32>(r12i.x));
    r11i.w = bitcast<i32>(t316);
    // 578: mad r17.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t317 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r17i.x = bitcast<i32>(t317.x);
    r17i.y = bitcast<i32>(t317.y);
    r17i.z = bitcast<i32>(t317.z);
    // 579: max r17.xyz, r17.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t318 = max(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r17i.x = bitcast<i32>(t318.x);
    r17i.y = bitcast<i32>(t318.y);
    r17i.z = bitcast<i32>(t318.z);
    // 580: min r17.xyz, r17.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t319 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r17i.x = bitcast<i32>(t319.x);
    r17i.y = bitcast<i32>(t319.y);
    r17i.z = bitcast<i32>(t319.z);
    // 581: add r17.xyz, r1.xyzx, r17.xyzx
    let t320 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t320.x);
    r17i.y = bitcast<i32>(t320.y);
    r17i.z = bitcast<i32>(t320.z);
    // 582: dp3 r12.z, r17.xyzx, r17.xyzx
    let t321 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r12i.z = bitcast<i32>(t321);
    // 583: max r12.z, r12.z, l(1.17549435e-38)
    let t322 = max(bitcast<f32>(r12i.z), 1.1754944e-38);
    r12i.z = bitcast<i32>(t322);
    // 584: rsq r12.z, r12.z
    let t323 = inverseSqrt(bitcast<f32>(r12i.z));
    r12i.z = bitcast<i32>(t323);
    // 585: mul r17.xyz, r12.z, r17.xyzx
    let t324 = vec3<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.z), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t324.x);
    r17i.y = bitcast<i32>(t324.y);
    r17i.z = bitcast<i32>(t324.z);
    // 586: dp3 r12.z, r6.xyzx, r17.xyzx
    let t325 = dot(r6.xyz, vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r12i.z = bitcast<i32>(t325);
    // 587: add r17.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t326 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r17i.x = bitcast<i32>(t326.x);
    r17i.y = bitcast<i32>(t326.y);
    r17i.z = bitcast<i32>(t326.z);
    r17i.w = bitcast<i32>(t326.w);
    // 588: dp3 r12.w, r17.yzwy, r17.yzwy
    let t327 = dot(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r12i.w = bitcast<i32>(t327);
    // 589: sqrt r12.w, r12.w
    let t328 = sqrt(bitcast<f32>(r12i.w));
    r12i.w = bitcast<i32>(t328);
    // 590: div_sat r14.z, r17.x, r12.w
    let t329 = saturate(bitcast<f32>(r17i.x) / bitcast<f32>(r12i.w));
    r14i.z = bitcast<i32>(t329);
    // 591: add r14.zw, r14.z, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t330 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) + vec2<f32>(-0.5000076, -0.7499962);
    r14i.z = bitcast<i32>(t330.x);
    r14i.w = bitcast<i32>(t330.y);
    // 592: mul r14.zw, r14.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t331 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r14i.z = bitcast<i32>(t331.x);
    r14i.w = bitcast<i32>(t331.y);
    // 593: mov_sat r14.z, r14.z
    let t332 = saturate(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t332);
    // 594: mul r15.w, r14.z, l(5.00000000e-01)
    let t333 = bitcast<f32>(r14i.z) * 0.5;
    r15i.w = bitcast<i32>(t333);
    // 595: max r14.w, r14.w, l(0.00000000e+00)
    let t334 = max(bitcast<f32>(r14i.w), 0.0);
    r14i.w = bitcast<i32>(t334);
    // 596: mad r14.z, -r14.z, l(5.00000000e-01), l(1.00000000e+00)
    let t335 = (-bitcast<f32>(r14i.z)) * 0.5 + 1.0;
    r14i.z = bitcast<i32>(t335);
    // 597: mad r14.z, r14.w, r14.z, r15.w
    let t336 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z) + bitcast<f32>(r15i.w);
    r14i.z = bitcast<i32>(t336);
    // 598: mul r14.w, r14.z, l(7.73993805e-02)
    let t337 = bitcast<f32>(r14i.z) * 0.07739938;
    r14i.w = bitcast<i32>(t337);
    // 599: add r15.w, r14.z, l(5.49999997e-02)
    let t338 = bitcast<f32>(r14i.z) + 0.055;
    r15i.w = bitcast<i32>(t338);
    // 600: mul r15.w, r15.w, l(9.47867334e-01)
    let t339 = bitcast<f32>(r15i.w) * 0.94786733;
    r15i.w = bitcast<i32>(t339);
    // 601: log r15.w, r15.w
    let t340 = log2(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t340);
    // 602: mul r15.w, r15.w, l(2.40000010e+00)
    let t341 = bitcast<f32>(r15i.w) * 2.4;
    r15i.w = bitcast<i32>(t341);
    // 603: exp r15.w, r15.w
    let t342 = exp2(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t342);
    // 604: ge r14.z, l(4.04499993e-02), r14.z
    r14i.z = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.z));
    // 605: movc r14.z, r14.z, r14.w, r15.w
    r14i.z = select(r15i.w, r14i.w, (r14i.z != i32(0i)));
    // 606: mad r14.w, -r14.z, l(-5.00000000e-01), r12.z
    let t343 = (-bitcast<f32>(r14i.z)) * -0.5 + bitcast<f32>(r12i.z);
    r14i.w = bitcast<i32>(t343);
    // 607: mad r15.w, -r14.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t344 = (-bitcast<f32>(r14i.z)) * -0.5 + 1.0;
    r15i.w = bitcast<i32>(t344);
    // 608: div r14.w, r14.w, r15.w
    let t345 = bitcast<f32>(r14i.w) / bitcast<f32>(r15i.w);
    r14i.w = bitcast<i32>(t345);
    // 609: add r15.w, r14.w, l(2.00000003e-01)
    let t346 = bitcast<f32>(r14i.w) + 0.2;
    r15i.w = bitcast<i32>(t346);
    // 610: mul r15.w, r15.w, l(7.69230783e-01)
    let t347 = bitcast<f32>(r15i.w) * 0.7692308;
    r15i.w = bitcast<i32>(t347);
    // 611: mul r14.w, r14.w, l(7.69230783e-01)
    let t348 = bitcast<f32>(r14i.w) * 0.7692308;
    r14i.w = bitcast<i32>(t348);
    // 612: max r17.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t349 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r17i.x = bitcast<i32>(t349.x);
    r17i.y = bitcast<i32>(t349.y);
    r17i.z = bitcast<i32>(t349.z);
    // 613: min r17.xyz, r17.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t350 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r17i.x = bitcast<i32>(t350.x);
    r17i.y = bitcast<i32>(t350.y);
    r17i.z = bitcast<i32>(t350.z);
    // 614: dp3 r16.x, r17.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t351 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.x = bitcast<i32>(t351);
    // 615: ge r16.w, r17.y, r17.z
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.y) >= bitcast<f32>(r17i.z));
    // 616: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 617: add r18.xy, -r17.zyzz, r17.yzyy
    let t352 = (-vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r18i.x = bitcast<i32>(t352.x);
    r18i.y = bitcast<i32>(t352.y);
    // 618: mad r18.xy, r16.w, r18.xyxx, r17.zyzz
    let t353 = vec2<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) + vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y));
    r18i.x = bitcast<i32>(t353.x);
    r18i.y = bitcast<i32>(t353.y);
    // 619: ge r16.w, r17.x, r18.x
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r18i.x));
    // 620: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 621: mov r18.z, r17.x
    r18i.z = r17i.x;
    // 622: add r19.xyz, -r18.xyzx, r18.zyxz
    let t354 = (-vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z))) + vec3<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x));
    r19.x = t354.x;
    r19.y = t354.y;
    r19.z = t354.z;
    // 623: mad r18.xyz, r16.w, r19.xyzx, r18.xyzx
    let t355 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * r19.xyz + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t355.x);
    r18i.y = bitcast<i32>(t355.y);
    r18i.z = bitcast<i32>(t355.z);
    // 624: min r16.w, r18.y, r18.z
    let t356 = min(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r16i.w = bitcast<i32>(t356);
    // 625: add r16.w, -r16.w, r18.x
    let t357 = (-bitcast<f32>(r16i.w)) + bitcast<f32>(r18i.x);
    r16i.w = bitcast<i32>(t357);
    // 626: add r17.w, r18.x, l(1.00000001e-10)
    let t358 = bitcast<f32>(r18i.x) + 1.0e-10;
    r17i.w = bitcast<i32>(t358);
    // 627: div r16.w, r16.w, r17.w
    let t359 = bitcast<f32>(r16i.w) / bitcast<f32>(r17i.w);
    r16i.w = bitcast<i32>(t359);
    // 628: mad r16.x, r16.x, l(-3.00000012e-01), l(3.00000012e-01)
    let t360 = bitcast<f32>(r16i.x) * -0.3 + 0.3;
    r16i.x = bitcast<i32>(t360);
    // 629: max r0.z, r0.z, l(0.00000000e+00)
    let t361 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t361);
    // 630: max r16.x, r0.z, r16.x
    let t362 = max(bitcast<f32>(r0i.z), bitcast<f32>(r16i.x));
    r16i.x = bitcast<i32>(t362);
    // 631: mul r17.xyz, r16.x, r17.xyzx
    let t363 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t363.x);
    r17i.y = bitcast<i32>(t363.y);
    r17i.z = bitcast<i32>(t363.z);
    // 632: mad r16.x, r16.w, l(2.50000000e-01), l(1.00000000e+00)
    let t364 = bitcast<f32>(r16i.w) * 0.25 + 1.0;
    r16i.x = bitcast<i32>(t364);
    // 633: mul r17.xyz, r16.x, r17.xyzx
    let t365 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t365.x);
    r17i.y = bitcast<i32>(t365.y);
    r17i.z = bitcast<i32>(t365.z);
    // 634: log r18.xyz, r17.xyzx
    let t366 = log2(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r18i.x = bitcast<i32>(t366.x);
    r18i.y = bitcast<i32>(t366.y);
    r18i.z = bitcast<i32>(t366.z);
    // 635: mul r19.xyz, r18.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t367 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r19.x = t367.x;
    r19.y = t367.y;
    r19.z = t367.z;
    // 636: max r19.xyz, r19.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t368 = max(r19.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r19.x = t368.x;
    r19.y = t368.y;
    r19.z = t368.z;
    // 637: min r19.xyz, r19.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t369 = min(r19.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r19.x = t369.x;
    r19.y = t369.y;
    r19.z = t369.z;
    // 638: mov_sat r17.xyz, r17.xyzx
    let t370 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t370.x);
    r17i.y = bitcast<i32>(t370.y);
    r17i.z = bitcast<i32>(t370.z);
    // 639: add r19.xyz, r19.xyzx, r17.xyzx
    let t371 = r19.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r19.x = t371.x;
    r19.y = t371.y;
    r19.z = t371.z;
    // 640: dp3 r16.x, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t372 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r16i.x = bitcast<i32>(t372);
    // 641: mad r10.w, r10.w, l(6.99999988e-01), l(3.00000012e-01)
    let t373 = bitcast<f32>(r10i.w) * 0.7 + 0.3;
    r10i.w = bitcast<i32>(t373);
    // 642: mad r16.x, r16.x, l(8.00000012e-01), l(2.00000003e-01)
    let t374 = bitcast<f32>(r16i.x) * 0.8 + 0.2;
    r16i.x = bitcast<i32>(t374);
    // 643: mul r10.w, r10.w, r16.x
    let t375 = bitcast<f32>(r10i.w) * bitcast<f32>(r16i.x);
    r10i.w = bitcast<i32>(t375);
    // 644: min r20.xy, r10.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t376 = min(vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)), vec2<f32>(1.0, 10.0));
    r20.x = t376.x;
    r20.y = t376.y;
    // 645: sample_indexable(texture2d) r10.w, r15.w, t11.xzwy, s12
    let t377 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)), 0.0).y;
    r10i.w = bitcast<i32>(t377);
    // 646: mad_sat r10.w, r10.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t378 = saturate(bitcast<f32>(r10i.w) * 1.2 + -0.3);
    r10i.w = bitcast<i32>(t378);
    // 647: sample_indexable(texture2d) r14.w, r14.w, t11.xzwy, s12
    let t379 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)), 0.0).y;
    r14i.w = bitcast<i32>(t379);
    // 648: mov_sat r14.w, r14.w
    let t380 = saturate(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t380);
    // 649: add r15.w, -r20.x, l(1.00000000e+00)
    let t381 = (-r20.x) + 1.0;
    r15i.w = bitcast<i32>(t381);
    // 650: max r15.w, r11.w, r15.w
    let t382 = max(bitcast<f32>(r11i.w), bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t382);
    // 651: add r14.w, -r10.w, r14.w
    let t383 = (-bitcast<f32>(r10i.w)) + bitcast<f32>(r14i.w);
    r14i.w = bitcast<i32>(t383);
    // 652: mad r10.w, r15.w, r14.w, r10.w
    let t384 = bitcast<f32>(r15i.w) * bitcast<f32>(r14i.w) + bitcast<f32>(r10i.w);
    r10i.w = bitcast<i32>(t384);
    // 653: mul r6.xyz, r6.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t385 = r6.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r6.x = t385.x;
    r6.y = t385.y;
    r6.z = t385.z;
    // 654: dp3 r6.x, r6.xyzx, r1.xyzx
    r6.x = dot(r6.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 655: add r6.yz, r0.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t386 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r6.y = t386.x;
    r6.z = t386.y;
    // 656: add_sat r6.y, r6.y, r6.y
    r6.y = saturate(r6.y + r6.y);
    // 657: mad_sat r4.y, -r4.y, r5.w, l(1.00000000e+00)
    r4.y = saturate((-r4.y) * r5.w + 1.0);
    // 658: mad r4.z, r9.y, r4.z, l(1.00000000e+00)
    r4.z = r9.y * r4.z + 1.0;
    // 659: mul_sat r4.z, r4.z, l(5.00000000e-01)
    r4.z = saturate(r4.z * 0.5);
    // 660: add r5.w, -r11.w, l(1.00000000e+00)
    r5.w = (-bitcast<f32>(r11i.w)) + 1.0;
    // 661: max r4.z, r4.z, r5.w
    r4.z = max(r4.z, r5.w);
    // 662: mul r4.z, r10.w, r4.z
    r4.z = bitcast<f32>(r10i.w) * r4.z;
    // 663: add r5.w, r6.x, l(6.00000024e-01)
    r5.w = r6.x + 0.6;
    // 664: mad_sat r5.w, r5.w, l(-4.16666651e+00), l(5.00000000e+00)
    r5.w = saturate(r5.w * -4.1666665 + 5.0);
    // 665: mul r4.z, r4.z, r5.w
    r4.z = r4.z * r5.w;
    // 666: mul r4.z, r6.y, r4.z
    r4.z = r6.y * r4.z;
    // 667: mul r5.w, r4.y, r4.z
    r5.w = r4.y * r4.z;
    // 668: mul r3.w, r3.w, r5.w
    r3.w = r3.w * r5.w;
    // 669: mul r3.w, r4.z, r3.w
    r3.w = r4.z * r3.w;
    // 670: mad r21.xyzw, r20.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r21 = r20.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 671: add r4.z, r20.y, l(-1.00000000e+00)
    r4.z = r20.y + -1.0;
    // 672: mul r4.z, r4.z, l(1.11111112e-01)
    r4.z = r4.z * 0.11111111;
    // 673: max r4.z, r4.z, l(0.00000000e+00)
    r4.z = max(r4.z, 0.0);
    // 674: add r20.yzw, -r21.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t387 = (-r21.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r20.y = t387.x;
    r20.z = t387.y;
    r20.w = t387.z;
    // 675: mad r20.yzw, r4.z, r20.yyzw, r21.xxyz
    let t388 = r4.zzz * r20.yzw + r21.xyz;
    r20.y = t388.x;
    r20.z = t388.y;
    r20.w = t388.z;
    // 676: add r20.yzw, r16.y, r20.yyzw
    let t389 = vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)) + r20.yzw;
    r20.y = t389.x;
    r20.z = t389.y;
    r20.w = t389.z;
    // 677: max r20.yzw, r20.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t390 = max(r20.yzw, vec3<f32>(0.0, 0.0, 0.0));
    r20.y = t390.x;
    r20.z = t390.y;
    r20.w = t390.z;
    // 678: mad r21.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r8.xyzx
    let t391 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r8.xyz;
    r21.x = t391.x;
    r21.y = t391.y;
    r21.z = t391.z;
    // 679: dp3 r4.z, r21.xyzx, r21.xyzx
    r4.z = dot(r21.xyz, r21.xyz);
    // 680: max r4.z, r4.z, l(1.17549435e-38)
    r4.z = max(r4.z, 1.1754944e-38);
    // 681: rsq r4.z, r4.z
    r4.z = inverseSqrt(r4.z);
    // 682: mul r21.xyz, r4.z, r21.xyzx
    let t392 = r4.zzz * r21.xyz;
    r21.x = t392.x;
    r21.y = t392.y;
    r21.z = t392.z;
    // 683: dp3 r4.z, r3.xyzx, r21.xyzx
    r4.z = dot(r3.xyz, r21.xyz);
    // 684: add r4.z, r4.z, l(3.00000000e+00)
    r4.z = r4.z + 3.0;
    // 685: mul_sat r4.z, r4.z, l(2.50000000e-01)
    r4.z = saturate(r4.z * 0.25);
    // 686: mad r21.xyz, r19.xyzx, r4.z, -r20.yzwy
    let t393 = r19.xyz * r4.zzz + (-r20.yzw);
    r21.x = t393.x;
    r21.y = t393.y;
    r21.z = t393.z;
    // 687: mad r21.xyz, r20.x, r21.xyzx, r20.yzwy
    let t394 = r20.xxx * r21.xyz + r20.yzw;
    r21.x = t394.x;
    r21.y = t394.y;
    r21.z = t394.z;
    // 688: mad r4.z, r0.w, l(8.00000012e-01), r8.y
    r4.z = bitcast<f32>(r0i.w) * 0.8 + r8.y;
    // 689: mad_sat r4.z, r4.z, l(5.00000000e-01), l(3.00000012e-01)
    r4.z = saturate(r4.z * 0.5 + 0.3);
    // 690: mul r4.z, r9.x, r4.z
    r4.z = r9.x * r4.z;
    // 691: mul_sat r5.w, r6.w, cb4[16].x
    r5.w = saturate(r6.w * m.ext[16].x);
    // 692: mul r5.z, r5.z, cb4[0].x
    let t395 = bitcast<f32>(r5i.z) * m.ext[0].x;
    r5i.z = bitcast<i32>(t395);
    // 693: sample_indexable(texture2d) r4.z, r4.z, t11.xyzw, s12
    r4.z = textureSampleLevel(lamp_tex, ramp_samp, r4.zz, 0.0).z;
    // 694: mul r4.z, r4.z, cb4[0].y
    r4.z = r4.z * m.ext[0].y;
    // 695: max r4.z, r4.z, r5.z
    r4.z = max(r4.z, bitcast<f32>(r5i.z));
    // 696: max r5.z, r6.w, l(0.00000000e+00)
    let t396 = max(r6.w, 0.0);
    r5i.z = bitcast<i32>(t396);
    // 697: mul_sat r5.z, r5.z, cb4[0].w
    let t397 = saturate(bitcast<f32>(r5i.z) * m.ext[0].w);
    r5i.z = bitcast<i32>(t397);
    // 698: max r4.z, r4.z, r5.z
    r4.z = max(r4.z, bitcast<f32>(r5i.z));
    // 699: max r4.z, r5.w, r4.z
    r4.z = max(r5.w, r4.z);
    // 700: add r5.z, r4.z, r12.x
    let t398 = r4.z + bitcast<f32>(r12i.x);
    r5i.z = bitcast<i32>(t398);
    // 701: min r5.z, r5.z, l(1.00000000e+00)
    let t399 = min(bitcast<f32>(r5i.z), 1.0);
    r5i.z = bitcast<i32>(t399);
    // 702: mov_sat r22.xyz, r21.xyzx
    let t400 = saturate(r21.xyz);
    r22.x = t400.x;
    r22.y = t400.y;
    r22.z = t400.z;
    // 703: mad r23.xyz, r22.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t401 = r22.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r23.x = t401.x;
    r23.y = t401.y;
    r23.z = t401.z;
    // 704: dp3 r6.x, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r6.x = dot(r23.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 705: add r24.xyz, -r23.xyzx, r6.x
    let t402 = (-r23.xyz) + r6.xxx;
    r24.x = t402.x;
    r24.y = t402.y;
    r24.z = t402.z;
    // 706: mad r23.xyz, r24.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r23.xyzx
    let t403 = r24.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r23.xyz;
    r23.x = t403.x;
    r23.y = t403.y;
    r23.z = t403.z;
    // 707: mad r24.xyz, r22.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t404 = r22.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r24.x = t404.x;
    r24.y = t404.y;
    r24.z = t404.z;
    // 708: dp3 r6.x, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r6.x = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 709: add r25.xyz, -r24.xyzx, r6.x
    let t405 = (-r24.xyz) + r6.xxx;
    r25.x = t405.x;
    r25.y = t405.y;
    r25.z = t405.z;
    // 710: mad r24.xyz, r25.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r24.xyzx
    let t406 = r25.xyz * vec3<f32>(0.3, 0.3, 0.3) + r24.xyz;
    r24.x = t406.x;
    r24.y = t406.y;
    r24.z = t406.z;
    // 711: add r24.xyz, -r23.xyzx, r24.xyzx
    let t407 = (-r23.xyz) + r24.xyz;
    r24.x = t407.x;
    r24.y = t407.y;
    r24.z = t407.z;
    // 712: mad r23.xyz, r11.w, r24.xyzx, r23.xyzx
    let t408 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * r24.xyz + r23.xyz;
    r23.x = t408.x;
    r23.y = t408.y;
    r23.z = t408.z;
    // 713: mad r24.xyz, r6.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t409 = r6.www * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r24.x = t409.x;
    r24.y = t409.y;
    r24.z = t409.z;
    // 714: mov_sat r24.x, r24.x
    r24.x = saturate(r24.x);
    // 715: mad r6.x, r24.x, l(5.00000000e-01), l(5.00000000e-01)
    r6.x = r24.x * 0.5 + 0.5;
    // 716: mul r25.xyz, r6.x, r11.xyzx
    let t410 = r6.xxx * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r25.x = t410.x;
    r25.y = t410.y;
    r25.z = t410.z;
    // 717: mul_sat r9.xy, cb4[15].xyxx, l(8.99999976e-01, 1.00001001e+00, 0.00000000e+00, 0.00000000e+00)
    let t411 = saturate(m.ext[15].xy * vec2<f32>(0.9, 1.00001));
    r9.x = t411.x;
    r9.y = t411.y;
    // 718: add r6.y, r9.x, l(5.00000000e-01)
    r6.y = r9.x + 0.5;
    // 719: min r6.y, r6.y, l(1.00000000e+00)
    r6.y = min(r6.y, 1.0);
    // 720: add r10.w, r0.z, l(-1.00000000e+00)
    let t412 = bitcast<f32>(r0i.z) + -1.0;
    r10i.w = bitcast<i32>(t412);
    // 721: add_sat r11.w, -r10.w, l(1.00000000e+00)
    let t413 = saturate((-bitcast<f32>(r10i.w)) + 1.0);
    r11i.w = bitcast<i32>(t413);
    // 722: and r14.w, v10.x, l(1065353216)
    r14i.w = select(0i, -1i, front) & 1065353216i;
    // 723: mul r3.w, r3.w, r14.w
    r3.w = r3.w * bitcast<f32>(r14i.w);
    // 724: mad r11.xyz, r11.xyzx, r6.x, r23.xyzx
    let t414 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * r6.xxx + r23.xyz;
    r11i.x = bitcast<i32>(t414.x);
    r11i.y = bitcast<i32>(t414.y);
    r11i.z = bitcast<i32>(t414.z);
    // 725: mul r11.xyz, r3.w, r11.xyzx
    let t415 = r3.www * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t415.x);
    r11i.y = bitcast<i32>(t415.y);
    r11i.z = bitcast<i32>(t415.z);
    // 726: mul r11.xyz, r6.y, r11.xyzx
    let t416 = r6.yyy * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t416.x);
    r11i.y = bitcast<i32>(t416.y);
    r11i.z = bitcast<i32>(t416.z);
    // 727: add r23.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t417 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r23.x = t417.x;
    r23.y = t417.y;
    r23.z = t417.z;
    // 728: dp3 r3.w, r23.xyzx, r23.xyzx
    r3.w = dot(r23.xyz, r23.xyz);
    // 729: sqrt r3.w, r3.w
    r3.w = sqrt(r3.w);
    // 730: mad r3.w, r3.w, l(-6.66666701e-02), l(1.00000000e+00)
    r3.w = r3.w * -0.06666667 + 1.0;
    // 731: max r3.w, r3.w, l(0.00000000e+00)
    r3.w = max(r3.w, 0.0);
    // 732: mul r11.xyz, r3.w, r11.xyzx
    let t418 = r3.www * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t418.x);
    r11i.y = bitcast<i32>(t418.y);
    r11i.z = bitcast<i32>(t418.z);
    // 733: max r3.w, r11.w, r12.y
    r3.w = max(bitcast<f32>(r11i.w), bitcast<f32>(r12i.y));
    // 734: mul r11.xyz, r3.w, r11.xyzx
    let t419 = r3.www * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t419.x);
    r11i.y = bitcast<i32>(t419.y);
    r11i.z = bitcast<i32>(t419.z);
    // 735: mul_sat r11.xyz, r11.xyzx, cb0[7].xyzx
    let t420 = saturate(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * ac_light_color().xyz);
    r11i.x = bitcast<i32>(t420.x);
    r11i.y = bitcast<i32>(t420.y);
    r11i.z = bitcast<i32>(t420.z);
    // 736: mul r6.xy, r9.x, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t421 = r9.xx * vec2<f32>(-0.6, 0.8);
    r6.x = t421.x;
    r6.y = t421.y;
    // 737: mad r11.w, r9.x, l(6.70000017e-01), l(3.30000013e-01)
    let t422 = r9.x * 0.67 + 0.33;
    r11i.w = bitcast<i32>(t422);
    // 738: add r15.w, -r1.w, l(1.00000000e+00)
    let t423 = (-bitcast<f32>(r1i.w)) + 1.0;
    r15i.w = bitcast<i32>(t423);
    // 739: max r15.w, r15.w, l(9.99999975e-05)
    let t424 = max(bitcast<f32>(r15i.w), 0.0001);
    r15i.w = bitcast<i32>(t424);
    // 740: mul r16.x, r15.w, r15.w
    let t425 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
    r16i.x = bitcast<i32>(t425);
    // 741: mul r15.w, r15.w, r16.x
    let t426 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
    r15i.w = bitcast<i32>(t426);
    // 742: mul r15.w, r15.w, l(2.50000000e-01)
    let t427 = bitcast<f32>(r15i.w) * 0.25;
    r15i.w = bitcast<i32>(t427);
    // 743: min r14.x, r15.w, l(1.00000000e+00)
    let t428 = min(bitcast<f32>(r15i.w), 1.0);
    r14i.x = bitcast<i32>(t428);
    // 744: movc r15.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r15i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 745: mul r14.xy, r14.xyxx, r15.w
    let t429 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
    r14i.x = bitcast<i32>(t429.x);
    r14i.y = bitcast<i32>(t429.y);
    // 746: mul r16.xy, r11.w, r14.xyxx
    let t430 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r16i.x = bitcast<i32>(t430.x);
    r16i.y = bitcast<i32>(t430.y);
    // 747: ge r15.w, r7.x, r7.y
    r15i.w = select(i32(0i), i32(-1i), r7.x >= r7.y);
    // 748: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 749: mov r23.xy, r7.yxyy
    let t431 = r7.yx;
    r23.x = t431.x;
    r23.y = t431.y;
    // 750: mov r23.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t432 = vec2<f32>(-1.0, 0.6666667);
    r23.z = t432.x;
    r23.w = t432.y;
    // 751: add r26.xy, r7.xyxx, -r23.xyxx
    let t433 = r7.xy + (-r23.xy);
    r26.x = t433.x;
    r26.y = t433.y;
    // 752: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t434 = vec2<f32>(1.0, -1.0);
    r26.z = t434.x;
    r26.w = t434.y;
    // 753: mad r23.xyzw, r15.w, r26.xyzw, r23.xyzw
    r23 = vec4<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * r26.xyzw + r23.xyzw;
    // 754: ge r15.w, r7.w, r23.x
    r15i.w = select(i32(0i), i32(-1i), r7.w >= r23.x);
    // 755: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 756: mov r7.xyz, r23.xywx
    let t435 = r23.xyw;
    r7.x = t435.x;
    r7.y = t435.y;
    r7.z = t435.z;
    // 757: mov r23.xyw, r7.wywx
    let t436 = r7.wyx;
    r23.x = t436.x;
    r23.y = t436.y;
    r23.w = t436.z;
    // 758: add r23.xyzw, -r7.xyzw, r23.xyzw
    r23 = (-r7.xyzw) + r23.xyzw;
    // 759: mad r7.xyzw, r15.w, r23.xyzw, r7.xyzw
    r7 = vec4<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * r23.xyzw + r7.xyzw;
    // 760: min r15.w, r7.y, r7.w
    let t437 = min(r7.y, r7.w);
    r15i.w = bitcast<i32>(t437);
    // 761: add r15.w, r7.x, -r15.w
    let t438 = r7.x + (-bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t438);
    // 762: add r7.y, -r7.y, r7.w
    r7.y = (-r7.y) + r7.w;
    // 763: mad r7.w, r15.w, l(6.00000000e+00), l(1.00000001e-10)
    r7.w = bitcast<f32>(r15i.w) * 6.0 + 1.0e-10;
    // 764: div r7.y, r7.y, r7.w
    r7.y = r7.y / r7.w;
    // 765: add r7.y, r7.y, r7.z
    r7.y = r7.y + r7.z;
    // 766: add r7.z, r7.x, l(1.00000001e-10)
    r7.z = r7.x + 1.0e-10;
    // 767: div r7.z, r15.w, r7.z
    r7.z = bitcast<f32>(r15i.w) / r7.z;
    // 768: mul r7.w, r7.x, l(5.00000000e+01)
    r7.w = r7.x * 50.0;
    // 769: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 770: mad r15.w, r7.z, l(5.00000000e-01), l(5.00000000e-01)
    let t439 = r7.z * 0.5 + 0.5;
    r15i.w = bitcast<i32>(t439);
    // 771: mul r7.w, r7.w, r15.w
    r7.w = r7.w * bitcast<f32>(r15i.w);
    // 772: mad r7.x, r7.x, l(-4.00000006e-01), l(1.20000005e+00)
    r7.x = r7.x * -0.4 + 1.2;
    // 773: mul_sat r7.x, r7.x, r7.w
    r7.x = saturate(r7.x * r7.w);
    // 774: add r23.xyz, |r7.y|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t440 = abs(r7.yyy) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r23.x = t440.x;
    r23.y = t440.y;
    r23.z = t440.z;
    // 775: frc r23.xyz, r23.xyzx
    let t441 = fract(r23.xyz);
    r23.x = t441.x;
    r23.y = t441.y;
    r23.z = t441.z;
    // 776: mad r23.xyz, r23.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t442 = r23.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r23.x = t442.x;
    r23.y = t442.y;
    r23.z = t442.z;
    // 777: add_sat r23.xyz, |r23.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t443 = saturate(abs(r23.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r23.x = t443.x;
    r23.y = t443.y;
    r23.z = t443.z;
    // 778: add r23.xyz, r23.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t444 = r23.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r23.x = t444.x;
    r23.y = t444.y;
    r23.z = t444.z;
    // 779: mad r7.xyw, r7.x, r23.xyxz, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t445 = r7.xxx * r23.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t445.x;
    r7.y = t445.y;
    r7.w = t445.z;
    // 780: add_sat r7.z, r7.z, r7.z
    r7.z = saturate(r7.z + r7.z);
    // 781: mad r7.xyw, r7.xyxw, l(9.80000019e-01, 9.80000019e-01, 0.00000000e+00, 9.80000019e-01), l(-4.02771592e-01, -6.53496385e-01, 0.00000000e+00, -9.77401912e-01)
    let t446 = r7.xyw * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r7.x = t446.x;
    r7.y = t446.y;
    r7.w = t446.z;
    // 782: mad r7.xyz, r7.z, r7.xywx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t447 = r7.zzz * r7.xyw + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r7.x = t447.x;
    r7.y = t447.y;
    r7.z = t447.z;
    // 783: mad r23.xy, r20.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t448 = r20.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r23.x = t448.x;
    r23.y = t448.y;
    // 784: add r0.w, r0.w, r21.w
    let t449 = bitcast<f32>(r0i.w) + r21.w;
    r0i.w = bitcast<i32>(t449);
    // 785: add r7.w, -r23.x, l(1.00000000e+00)
    r7.w = (-r23.x) + 1.0;
    // 786: mul r0.w, r0.w, r7.w
    let t450 = bitcast<f32>(r0i.w) * r7.w;
    r0i.w = bitcast<i32>(t450);
    // 787: add r7.w, r21.w, r21.w
    r7.w = r21.w + r21.w;
    // 788: div r0.w, r0.w, r7.w
    let t451 = bitcast<f32>(r0i.w) / r7.w;
    r0i.w = bitcast<i32>(t451);
    // 789: add_sat r0.w, r0.w, r23.x
    let t452 = saturate(bitcast<f32>(r0i.w) + r23.x);
    r0i.w = bitcast<i32>(t452);
    // 790: min r0.w, r20.x, r0.w
    let t453 = min(r20.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t453);
    // 791: add r7.xyz, -r20.yzwy, r7.xyzx
    let t454 = (-r20.yzw) + r7.xyz;
    r7.x = t454.x;
    r7.y = t454.y;
    r7.z = t454.z;
    // 792: mad r7.xyz, r0.w, r7.xyzx, r20.yzwy
    let t455 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r7.xyz + r20.yzw;
    r7.x = t455.x;
    r7.y = t455.y;
    r7.z = t455.z;
    // 793: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t456 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t456);
    // 794: dp3 r7.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r7.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 795: mad r6.x, r6.w, l(-5.00000000e-01), r6.x
    r6.x = r6.w * -0.5 + r6.x;
    // 796: add r0.w, r0.w, r6.x
    let t457 = bitcast<f32>(r0i.w) + r6.x;
    r0i.w = bitcast<i32>(t457);
    // 797: add r0.w, r0.w, l(3.00000012e-01)
    let t458 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t458);
    // 798: add r23.xzw, -r7.xxyz, r7.w
    let t459 = (-r7.xyz) + r7.www;
    r23.x = t459.x;
    r23.z = t459.y;
    r23.w = t459.z;
    // 799: mad r7.xyz, r0.w, r23.xzwx, r7.xyzx
    let t460 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r23.xzw + r7.xyz;
    r7.x = t460.x;
    r7.y = t460.y;
    r7.z = t460.z;
    // 800: mov r8.w, l(1.00000000e+00)
    r8.w = 1.0;
    // 801: dp4 r26.x, cb2[25].xyzw, r8.xyzw
    r26.x = dot(ac_sh(0).xyzw, r8.xyzw);
    // 802: dp4 r26.y, cb2[26].xyzw, r8.xyzw
    r26.y = dot(ac_sh(1).xyzw, r8.xyzw);
    // 803: dp4 r26.z, cb2[27].xyzw, r8.xyzw
    r26.z = dot(ac_sh(2).xyzw, r8.xyzw);
    // 804: mul r27.xyzw, r8.yzzx, r8.xyzz
    r27 = r8.yzzx * r8.xyzz;
    // 805: dp4 r28.x, cb2[28].xyzw, r27.xyzw
    r28.x = dot(ac_sh(3).xyzw, r27.xyzw);
    // 806: dp4 r28.y, cb2[29].xyzw, r27.xyzw
    r28.y = dot(ac_sh(4).xyzw, r27.xyzw);
    // 807: dp4 r28.z, cb2[30].xyzw, r27.xyzw
    r28.z = dot(ac_sh(5).xyzw, r27.xyzw);
    // 808: mul r0.w, r8.y, r8.y
    let t461 = r8.y * r8.y;
    r0i.w = bitcast<i32>(t461);
    // 809: mad r0.w, r8.x, r8.x, -r0.w
    let t462 = r8.x * r8.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t462);
    // 810: mad r23.xzw, cb2[31].xxyz, r0.w, r28.xxyz
    let t463 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r28.xyz;
    r23.x = t463.x;
    r23.z = t463.y;
    r23.w = t463.z;
    // 811: add r23.xzw, r23.xxzw, r26.xxyz
    let t464 = r23.xzw + r26.xyz;
    r23.x = t464.x;
    r23.z = t464.y;
    r23.w = t464.z;
    // 812: max r23.xzw, r23.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t465 = max(r23.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r23.x = t465.x;
    r23.z = t465.y;
    r23.w = t465.z;
    // 813: dp3 r0.w, r23.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t466 = dot(r23.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t466);
    // 814: add r26.xyz, -r23.xzwx, r0.w
    let t467 = (-r23.xzw) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r26.x = t467.x;
    r26.y = t467.y;
    r26.z = t467.z;
    // 815: mad_sat r23.xzw, r26.xxyz, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r23.xxzw
    let t468 = saturate(r26.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r23.xzw);
    r23.x = t468.x;
    r23.z = t468.y;
    r23.w = t468.z;
    // 816: mad r0.w, -r6.w, cb4[0].z, l(1.00000000e+00)
    let t469 = (-r6.w) * m.ext[0].z + 1.0;
    r0i.w = bitcast<i32>(t469);
    // 817: max r0.w, r0.w, l(7.50000000e-01)
    let t470 = max(bitcast<f32>(r0i.w), 0.75);
    r0i.w = bitcast<i32>(t470);
    // 818: min r0.w, r0.w, l(1.00000000e+00)
    let t471 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t471);
    // 819: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t472 = max(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r18i.x = bitcast<i32>(t472.x);
    r18i.y = bitcast<i32>(t472.y);
    r18i.z = bitcast<i32>(t472.z);
    // 820: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t473 = min(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r18i.x = bitcast<i32>(t473.x);
    r18i.y = bitcast<i32>(t473.y);
    r18i.z = bitcast<i32>(t473.z);
    // 821: add r17.xyz, r17.xyzx, r18.xyzx
    let t474 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r17i.x = bitcast<i32>(t474.x);
    r17i.y = bitcast<i32>(t474.y);
    r17i.z = bitcast<i32>(t474.z);
    // 822: max r6.x, r17.y, r17.x
    r6.x = max(bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    // 823: max r6.x, r17.z, r6.x
    r6.x = max(bitcast<f32>(r17i.z), r6.x);
    // 824: min r6.x, r6.x, l(2.09999990e+00)
    r6.x = min(r6.x, 2.1);
    // 825: add r6.x, r6.x, l(-1.00000000e+00)
    r6.x = r6.x + -1.0;
    // 826: mad r6.x, r6.x, l(4.54545438e-01), l(5.00000000e-01)
    r6.x = r6.x * 0.45454544 + 0.5;
    // 827: max r6.x, r6.x, l(5.00000000e-01)
    r6.x = max(r6.x, 0.5);
    // 828: mad r17.xyz, r23.xzwx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t475 = r23.xzw * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t475.x);
    r17i.y = bitcast<i32>(t475.y);
    r17i.z = bitcast<i32>(t475.z);
    // 829: mad r17.xyz, r6.x, r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t476 = r6.xxx * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r17i.x = bitcast<i32>(t476.x);
    r17i.y = bitcast<i32>(t476.y);
    r17i.z = bitcast<i32>(t476.z);
    // 830: add r0.w, -r24.y, r24.z
    let t477 = (-r24.y) + r24.z;
    r0i.w = bitcast<i32>(t477);
    // 831: mad r18.xyz, r17.xyzx, r0.w, r24.y
    let t478 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r24.yyy;
    r18i.x = bitcast<i32>(t478.x);
    r18i.y = bitcast<i32>(t478.y);
    r18i.z = bitcast<i32>(t478.z);
    // 832: mul r23.xzw, r0.z, r2.xxyz
    let t479 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r23.x = t479.x;
    r23.z = t479.y;
    r23.w = t479.z;
    // 833: max r0.w, r23.z, r23.x
    let t480 = max(r23.z, r23.x);
    r0i.w = bitcast<i32>(t480);
    // 834: max r0.w, r23.w, r0.w
    let t481 = max(r23.w, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t481);
    // 835: mul r0.w, r0.w, r0.z
    let t482 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t482);
    // 836: max r0.w, r0.w, l(0.00000000e+00)
    let t483 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t483);
    // 837: min r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 2.00000000e+00)
    let t484 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 2.0));
    r0i.z = bitcast<i32>(t484.x);
    r0i.w = bitcast<i32>(t484.y);
    // 838: mad r7.xyz, r7.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t485 = r7.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r7.x = t485.x;
    r7.y = t485.y;
    r7.z = t485.z;
    // 839: add r0.w, r0.w, l(-1.00000000e+00)
    let t486 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t486);
    // 840: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t487 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t487);
    // 841: add r23.xzw, -r7.xxyz, r18.xxyz
    let t488 = (-r7.xyz) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r23.x = t488.x;
    r23.z = t488.y;
    r23.w = t488.z;
    // 842: mad r7.xyz, r0.w, r23.xzwx, r7.xyzx
    let t489 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r23.xzw + r7.xyz;
    r7.x = t489.x;
    r7.y = t489.y;
    r7.z = t489.z;
    // 843: mad r14.xy, -r11.w, r14.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t490 = (-vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w))) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) + vec2<f32>(1.0, 1.0);
    r14i.x = bitcast<i32>(t490.x);
    r14i.y = bitcast<i32>(t490.y);
    // 844: mad r6.xw, r6.w, l(-9.99999940e-02, 0.00000000e+00, 0.00000000e+00, -2.50000000e-01), l(5.00000000e-01, 0.00000000e+00, 0.00000000e+00, -2.50000000e-01)
    let t491 = r6.ww * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r6.x = t491.x;
    r6.w = t491.y;
    // 845: add r0.w, -r6.x, l(1.00000000e+00)
    let t492 = (-r6.x) + 1.0;
    r0i.w = bitcast<i32>(t492);
    // 846: mad r17.xyz, r17.xyzx, r0.w, r6.x
    let t493 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r6.xxx;
    r17i.x = bitcast<i32>(t493.x);
    r17i.y = bitcast<i32>(t493.y);
    r17i.z = bitcast<i32>(t493.z);
    // 847: dp3 r0.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t494 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t494);
    // 848: add r23.xzw, -r17.xxyz, r0.w
    let t495 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r23.x = t495.x;
    r23.z = t495.y;
    r23.w = t495.z;
    // 849: mad_sat r17.xyz, r6.w, r23.xzwx, r17.xyzx
    let t496 = saturate(r6.www * r23.xzw + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t496.x);
    r17i.y = bitcast<i32>(t496.y);
    r17i.z = bitcast<i32>(t496.z);
    // 850: mul r0.w, r20.x, r5.z
    let t497 = r20.x * bitcast<f32>(r5i.z);
    r0i.w = bitcast<i32>(t497);
    // 851: mul r0.w, r9.x, r0.w
    let t498 = r9.x * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t498);
    // 852: mul r6.x, r0.w, l(7.50000000e-01)
    r6.x = bitcast<f32>(r0i.w) * 0.75;
    // 853: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t499 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t499);
    // 854: add r5.z, -r5.z, l(1.00000000e+00)
    let t500 = (-bitcast<f32>(r5i.z)) + 1.0;
    r5i.z = bitcast<i32>(t500);
    // 855: add r5.z, r9.w, r5.z
    let t501 = bitcast<f32>(r9i.w) + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t501);
    // 856: min r5.z, r5.z, l(1.00000000e+00)
    let t502 = min(bitcast<f32>(r5i.z), 1.0);
    r5i.z = bitcast<i32>(t502);
    // 857: add r5.z, r5.z, l(-1.00000000e+00)
    let t503 = bitcast<f32>(r5i.z) + -1.0;
    r5i.z = bitcast<i32>(t503);
    // 858: mad r5.z, r6.y, r5.z, l(1.00000000e+00)
    let t504 = r6.y * bitcast<f32>(r5i.z) + 1.0;
    r5i.z = bitcast<i32>(t504);
    // 859: mad r5.w, r5.w, l(-6.99999988e-01), l(1.00000000e+00)
    r5.w = r5.w * -0.7 + 1.0;
    // 860: min r5.z, r5.w, r5.z
    let t505 = min(r5.w, bitcast<f32>(r5i.z));
    r5i.z = bitcast<i32>(t505);
    // 861: mul r5.z, r20.x, r5.z
    let t506 = r20.x * bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t506);
    // 862: add r23.xzw, -r7.xxyz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t507 = (-r7.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r23.x = t507.x;
    r23.z = t507.y;
    r23.w = t507.z;
    // 863: mad r23.xzw, r5.z, r23.xxzw, r7.xxyz
    let t508 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * r23.xzw + r7.xyz;
    r23.x = t508.x;
    r23.z = t508.y;
    r23.w = t508.z;
    // 864: mov_sat r18.xyz, r18.xyzx
    let t509 = saturate(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r18i.x = bitcast<i32>(t509.x);
    r18i.y = bitcast<i32>(t509.y);
    r18i.z = bitcast<i32>(t509.z);
    // 865: add r21.xyz, r21.xyzx, -r22.xyzx
    let t510 = r21.xyz + (-r22.xyz);
    r21.x = t510.x;
    r21.y = t510.y;
    r21.z = t510.z;
    // 866: mad r21.xyz, r12.y, r21.xyzx, r22.xyzx
    let t511 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) * r21.xyz + r22.xyz;
    r21.x = t511.x;
    r21.y = t511.y;
    r21.z = t511.z;
    // 867: max r5.z, r19.y, r19.x
    let t512 = max(r19.y, r19.x);
    r5i.z = bitcast<i32>(t512);
    // 868: max r5.z, r19.z, r5.z
    let t513 = max(r19.z, bitcast<f32>(r5i.z));
    r5i.z = bitcast<i32>(t513);
    // 869: min r5.zw, r5.z, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+01, 7.00000000e+00)
    let t514 = min(vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)), vec2<f32>(10.0, 7.0));
    r5i.z = bitcast<i32>(t514.x);
    r5.w = t514.y;
    // 870: mad r19.xyz, r18.xyzx, r23.y, r21.xyzx
    let t515 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * r23.yyy + r21.xyz;
    r19.x = t515.x;
    r19.y = t515.y;
    r19.z = t515.z;
    // 871: dp3 r6.y, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r6.y = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 872: add r5.z, r5.z, l(-1.00000000e+00)
    let t516 = bitcast<f32>(r5i.z) + -1.0;
    r5i.z = bitcast<i32>(t516);
    // 873: add r21.xyz, -r19.xyzx, r6.y
    let t517 = (-r19.xyz) + r6.yyy;
    r21.x = t517.x;
    r21.y = t517.y;
    r21.z = t517.z;
    // 874: mad r21.xyz, -r5.z, r21.xyzx, r19.xyzx
    let t518 = (-vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z))) * r21.xyz + r19.xyz;
    r21.x = t518.x;
    r21.y = t518.y;
    r21.z = t518.z;
    // 875: add r24.xyz, -r22.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t519 = (-r22.xyz) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r24.x = t519.x;
    r24.y = t519.y;
    r24.z = t519.z;
    // 876: mad_sat r24.xyz, r2.w, r24.xyzx, r22.xyzx
    let t520 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r24.xyz + r22.xyz);
    r24.x = t520.x;
    r24.y = t520.y;
    r24.z = t520.z;
    // 877: dp3 r2.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t521 = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t521);
    // 878: add r26.xyz, -r24.xyzx, r2.w
    let t522 = (-r24.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r26.x = t522.x;
    r26.y = t522.y;
    r26.z = t522.z;
    // 879: mad r24.xyz, r0.z, r26.xyzx, r24.xyzx
    let t523 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r26.xyz + r24.xyz;
    r24.x = t523.x;
    r24.y = t523.y;
    r24.z = t523.z;
    // 880: mov_sat r16.w, r16.w
    let t524 = saturate(bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t524);
    // 881: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t525 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t525);
    // 882: add r2.w, r5.w, r16.w
    let t526 = r5.w + bitcast<f32>(r16i.w);
    r2i.w = bitcast<i32>(t526);
    // 883: add r0.z, r0.z, r2.w
    let t527 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t527);
    // 884: add r0.z, r0.z, l(-8.00000012e-01)
    let t528 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t528);
    // 885: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t529 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t529);
    // 886: max r0.z, r0.z, l(3.30000013e-01)
    let t530 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t530);
    // 887: min r0.z, r0.z, l(1.00000000e+00)
    let t531 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t531);
    // 888: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t532 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.x = bitcast<i32>(t532);
    // 889: add r2.yzw, r18.xxyz, r24.xxyz
    let t533 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r24.xyz;
    r2i.y = bitcast<i32>(t533.x);
    r2i.z = bitcast<i32>(t533.y);
    r2i.w = bitcast<i32>(t533.z);
    // 890: mul_sat r2.yzw, r0.z, r2.yyzw
    let t534 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t534.x);
    r2i.z = bitcast<i32>(t534.y);
    r2i.w = bitcast<i32>(t534.z);
    // 891: mul r0.z, r20.x, r16.w
    let t535 = r20.x * bitcast<f32>(r16i.w);
    r0i.z = bitcast<i32>(t535);
    // 892: mul_sat r0.z, r2.x, r0.z
    let t536 = saturate(bitcast<f32>(r2i.x) * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t536);
    // 893: add r18.xyz, -r2.yzwy, r20.yzwy
    let t537 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + r20.yzw;
    r18i.x = bitcast<i32>(t537.x);
    r18i.y = bitcast<i32>(t537.y);
    r18i.z = bitcast<i32>(t537.z);
    // 894: mad r2.xyw, r0.z, r18.yzyx, r2.zwzy
    let t538 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.x)) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t538.x);
    r2i.y = bitcast<i32>(t538.y);
    r2i.w = bitcast<i32>(t538.z);
    // 895: ge r0.z, r2.x, r2.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 896: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 897: mov r18.xy, r2.yxyy
    let t539 = r2i.yx;
    r18i.x = t539.x;
    r18i.y = t539.y;
    // 898: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t540 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r18i.z = t540.x;
    r18i.w = t540.y;
    // 899: add r24.xy, r2.xyxx, -r18.xyxx
    let t541 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r24.x = t541.x;
    r24.y = t541.y;
    // 900: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t542 = vec2<f32>(1.0, -1.0);
    r24.z = t542.x;
    r24.w = t542.y;
    // 901: mad r18.xyzw, r0.z, r24.xyzw, r18.xyzw
    let t543 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r24.xyzw + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t543.x);
    r18i.y = bitcast<i32>(t543.y);
    r18i.z = bitcast<i32>(t543.z);
    r18i.w = bitcast<i32>(t543.w);
    // 902: ge r0.z, r2.w, r18.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r18i.x));
    // 903: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 904: mov r2.xyz, r18.xywx
    let t544 = r18i.xyw;
    r2i.x = t544.x;
    r2i.y = t544.y;
    r2i.z = t544.z;
    // 905: mov r18.xyw, r2.wywx
    let t545 = r2i.wyx;
    r18i.x = t545.x;
    r18i.y = t545.y;
    r18i.w = t545.z;
    // 906: add r18.xyzw, -r2.xyzw, r18.xyzw
    let t546 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t546.x);
    r18i.y = bitcast<i32>(t546.y);
    r18i.z = bitcast<i32>(t546.z);
    r18i.w = bitcast<i32>(t546.w);
    // 907: mad r2.xyzw, r0.z, r18.xyzw, r2.xyzw
    let t547 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t547.x);
    r2i.y = bitcast<i32>(t547.y);
    r2i.z = bitcast<i32>(t547.z);
    r2i.w = bitcast<i32>(t547.w);
    // 908: min r0.z, r2.y, r2.w
    let t548 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t548);
    // 909: add r0.z, -r0.z, r2.x
    let t549 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r2i.x);
    r0i.z = bitcast<i32>(t549);
    // 910: add r2.y, -r2.y, r2.w
    let t550 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t550);
    // 911: mad r2.w, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t551 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t551);
    // 912: div r2.y, r2.y, r2.w
    let t552 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t552);
    // 913: add r2.y, r2.y, r2.z
    let t553 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t553);
    // 914: add r2.z, r2.x, l(1.00000001e-10)
    let t554 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t554);
    // 915: div r0.z, r0.z, r2.z
    let t555 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.z);
    r0i.z = bitcast<i32>(t555);
    // 916: ge r2.z, r19.y, r19.z
    r2i.z = select(i32(0i), i32(-1i), r19.y >= r19.z);
    // 917: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 918: add r2.w, -r19.z, r19.y
    let t556 = (-r19.z) + r19.y;
    r2i.w = bitcast<i32>(t556);
    // 919: mad r2.z, r2.z, r2.w, r19.z
    let t557 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + r19.z;
    r2i.z = bitcast<i32>(t557);
    // 920: ge r2.w, r19.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), r19.x >= bitcast<f32>(r2i.z));
    // 921: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 922: add r5.z, -r2.z, r19.x
    let t558 = (-bitcast<f32>(r2i.z)) + r19.x;
    r5i.z = bitcast<i32>(t558);
    // 923: mad r2.z, r2.w, r5.z, r2.z
    let t559 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.z) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t559);
    // 924: min r2.x, r2.x, r2.z
    let t560 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t560);
    // 925: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t561 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t561.x);
    r2i.z = bitcast<i32>(t561.y);
    r2i.w = bitcast<i32>(t561.z);
    // 926: frc r2.yzw, r2.yyzw
    let t562 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t562.x);
    r2i.z = bitcast<i32>(t562.y);
    r2i.w = bitcast<i32>(t562.z);
    // 927: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t563 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t563.x);
    r2i.z = bitcast<i32>(t563.y);
    r2i.w = bitcast<i32>(t563.z);
    // 928: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t564 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t564.x);
    r2i.z = bitcast<i32>(t564.y);
    r2i.w = bitcast<i32>(t564.z);
    // 929: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t565 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t565.x);
    r2i.z = bitcast<i32>(t565.y);
    r2i.w = bitcast<i32>(t565.z);
    // 930: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t566 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t566.x);
    r2i.z = bitcast<i32>(t566.y);
    r2i.w = bitcast<i32>(t566.z);
    // 931: min r0.z, r4.z, l(1.00000000e+00)
    let t567 = min(r4.z, 1.0);
    r0i.z = bitcast<i32>(t567);
    // 932: mul r4.z, r10.w, l(5.00000000e-01)
    r4.z = bitcast<f32>(r10i.w) * 0.5;
    // 933: max r4.z, r4.z, l(0.00000000e+00)
    r4.z = max(r4.z, 0.0);
    // 934: min r4.z, r4.z, l(5.00000000e-01)
    r4.z = min(r4.z, 0.5);
    // 935: mad_sat r5.z, r6.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t568 = saturate(r6.z * -0.5 + 1.0);
    r5i.z = bitcast<i32>(t568);
    // 936: add r0.z, r0.z, -r5.z
    let t569 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r5i.z));
    r0i.z = bitcast<i32>(t569);
    // 937: mad_sat r0.z, r4.z, r0.z, r5.z
    let t570 = saturate(r4.z * bitcast<f32>(r0i.z) + bitcast<f32>(r5i.z));
    r0i.z = bitcast<i32>(t570);
    // 938: mov_sat r10.w, r10.w
    let t571 = saturate(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t571);
    // 939: mul r4.z, r10.w, r12.x
    r4.z = bitcast<f32>(r10i.w) * bitcast<f32>(r12i.x);
    // 940: max r0.z, r0.z, r4.z
    let t572 = max(bitcast<f32>(r0i.z), r4.z);
    r0i.z = bitcast<i32>(t572);
    // 941: mad r2.xyz, r2.x, r2.yzwy, -r21.xyzx
    let t573 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-r21.xyz);
    r2i.x = bitcast<i32>(t573.x);
    r2i.y = bitcast<i32>(t573.y);
    r2i.z = bitcast<i32>(t573.z);
    // 942: mad r2.xyz, r0.z, r2.xyzx, r21.xyzx
    let t574 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r21.xyz;
    r2i.x = bitcast<i32>(t574.x);
    r2i.y = bitcast<i32>(t574.y);
    r2i.z = bitcast<i32>(t574.z);
    // 943: mad r0.z, r14.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t575 = bitcast<f32>(r14i.z) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t575);
    // 944: add_sat r2.w, r12.z, l(2.00000003e-01)
    let t576 = saturate(bitcast<f32>(r12i.z) + 0.2);
    r2i.w = bitcast<i32>(t576);
    // 945: add r2.w, r0.z, r2.w
    let t577 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t577);
    // 946: mul r2.w, r2.w, l(-4.00000006e-01)
    let t578 = bitcast<f32>(r2i.w) * -0.4;
    r2i.w = bitcast<i32>(t578);
    // 947: add r0.z, r0.z, r0.z
    let t579 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t579);
    // 948: div r0.z, r2.w, r0.z
    let t580 = bitcast<f32>(r2i.w) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t580);
    // 949: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t581 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t581);
    // 950: mul r0.z, r16.z, r0.z
    let t582 = bitcast<f32>(r16i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t582);
    // 951: mul r0.z, r14.w, r0.z
    let t583 = bitcast<f32>(r14i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t583);
    // 952: mul r0.z, r9.x, r0.z
    let t584 = r9.x * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t584);
    // 953: mul r0.z, r4.y, r0.z
    let t585 = r4.y * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t585);
    // 954: mul r2.w, r3.w, r0.z
    let t586 = r3.w * bitcast<f32>(r0i.z);
    r2i.w = bitcast<i32>(t586);
    // 955: mad r6.yzw, r20.yyzw, r16.x, r14.x
    let t587 = r20.yzw * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x));
    r6.y = t587.x;
    r6.z = t587.y;
    r6.w = t587.z;
    // 956: mad r7.xyz, r7.xyzx, r16.y, r14.y
    let t588 = r7.xyz * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)) + vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y));
    r7.x = t588.x;
    r7.y = t588.y;
    r7.z = t588.z;
    // 957: mul r6.yzw, r6.yyzw, r7.xxyz
    let t589 = r6.yzw * r7.xyz;
    r6.y = t589.x;
    r6.z = t589.y;
    r6.w = t589.z;
    // 958: mad r7.xyz, r17.xyzx, r6.x, r0.w
    let t590 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r6.xxx + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r7.x = t590.x;
    r7.y = t590.y;
    r7.z = t590.z;
    // 959: mul r6.xyz, r6.yzwy, r7.xyzx
    let t591 = r6.yzw * r7.xyz;
    r6.x = t591.x;
    r6.y = t591.y;
    r6.z = t591.z;
    // 960: mul r6.xyz, r23.xzwx, r6.xyzx
    let t592 = r23.xzw * r6.xyz;
    r6.x = t592.x;
    r6.y = t592.y;
    r6.z = t592.z;
    // 961: mad r2.xyz, r6.xyzx, r2.xyzx, r25.xyzx
    let t593 = r6.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r25.xyz;
    r2i.x = bitcast<i32>(t593.x);
    r2i.y = bitcast<i32>(t593.y);
    r2i.z = bitcast<i32>(t593.z);
    // 962: lt r0.w, l(5.00000000e-01), r2.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r2i.w));
    // 963: mad r0.z, r0.z, r3.w, l(-5.00000000e-01)
    let t594 = bitcast<f32>(r0i.z) * r3.w + -0.5;
    r0i.z = bitcast<i32>(t594);
    // 964: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t595 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t595);
    // 965: add r6.xyz, -r22.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t596 = (-r22.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r6.x = t596.x;
    r6.y = t596.y;
    r6.z = t596.z;
    // 966: mad r6.xyz, -r0.z, r6.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t597 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * r6.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r6.x = t597.x;
    r6.y = t597.y;
    r6.z = t597.z;
    // 967: add r0.z, r2.w, r2.w
    let t598 = bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t598);
    // 968: mul r7.xyz, r22.xyzx, r0.z
    let t599 = r22.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r7.x = t599.x;
    r7.y = t599.y;
    r7.z = t599.z;
    // 969: movc_sat r6.xyz, r0.w, r6.xyzx, r7.xyzx
    let t600 = saturate(select(r7.xyz, r6.xyz, (r0i.www != vec3<i32>(0i))));
    r6.x = t600.x;
    r6.y = t600.y;
    r6.z = t600.z;
    // 970: mad r2.xyz, r15.xyzx, r2.xyzx, r6.xyzx
    let t601 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r6.xyz;
    r2i.x = bitcast<i32>(t601.x);
    r2i.y = bitcast<i32>(t601.y);
    r2i.z = bitcast<i32>(t601.z);
    // 971: add r2.xyz, r2.xyzx, r11.xyzx
    let t602 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r2i.x = bitcast<i32>(t602.x);
    r2i.y = bitcast<i32>(t602.y);
    r2i.z = bitcast<i32>(t602.z);
    // 972: min r0.z, r9.w, l(1.00000000e+00)
    let t603 = min(bitcast<f32>(r9i.w), 1.0);
    r0i.z = bitcast<i32>(t603);
    // 973: max r0.z, r0.z, l(9.80000019e-01)
    let t604 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t604);
    // 974: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t605 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2i.x = bitcast<i32>(t605.x);
    r2i.y = bitcast<i32>(t605.y);
    r2i.z = bitcast<i32>(t605.z);
    // 975: min r2.xyz, r0.z, r2.xyzx
    let t606 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t606.x);
    r2i.y = bitcast<i32>(t606.y);
    r2i.z = bitcast<i32>(t606.z);
    // 976: mad r3.xyz, r8.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t607 = r8.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t607.x;
    r3.y = t607.y;
    r3.z = t607.z;
    // 977: dp3 r0.z, r3.xyzx, r3.xyzx
    let t608 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t608);
    // 978: max r0.z, r0.z, l(1.17549435e-38)
    let t609 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t609);
    // 979: rsq r0.z, r0.z
    let t610 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t610);
    // 980: mul r3.xyz, r0.z, r3.xyzx
    let t611 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t611.x;
    r3.y = t611.y;
    r3.z = t611.z;
    // 981: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t612 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t612);
    // 982: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t613 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t613);
    // 983: add r3.xyz, r0.w, -cb0[7].xyzx
    let t614 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t614.x;
    r3.y = t614.y;
    r3.z = t614.z;
    // 984: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t615 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t615.x;
    r3.y = t615.y;
    r3.z = t615.z;
    // 985: mad r6.xyz, r10.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t616 = r10.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r6.x = t616.x;
    r6.y = t616.y;
    r6.z = t616.z;
    // 986: dp3 r0.w, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t617 = dot(r6.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t617);
    // 987: add r7.xyz, -r6.xyzx, r0.w
    let t618 = (-r6.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r7.x = t618.x;
    r7.y = t618.y;
    r7.z = t618.z;
    // 988: add_sat r6.xyz, r6.xyzx, -r7.xyzx
    let t619 = saturate(r6.xyz + (-r7.xyz));
    r6.x = t619.x;
    r6.y = t619.y;
    r6.z = t619.z;
    // 989: dp3 r0.w, v9.xyzx, r1.xyzx
    let t620 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t620);
    // 990: mad r1.x, cb4[14].w, l(8.00000012e-01), l(2.00000003e-01)
    let t621 = m.ext[14].w * 0.8 + 0.2;
    r1i.x = bitcast<i32>(t621);
    // 991: add r7.xyz, -r2.xyzx, cb4[14].xyzx
    let t622 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[14].xyz;
    r7.x = t622.x;
    r7.y = t622.y;
    r7.z = t622.z;
    // 992: mad r1.xyz, r1.x, r7.xyzx, r2.xyzx
    let t623 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * r7.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t623.x);
    r1i.y = bitcast<i32>(t623.y);
    r1i.z = bitcast<i32>(t623.z);
    // 993: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t624 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t624.x);
    r1i.y = bitcast<i32>(t624.y);
    r1i.z = bitcast<i32>(t624.z);
    // 994: min r1.xyz, r1.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t625 = min(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r1i.x = bitcast<i32>(t625.x);
    r1i.y = bitcast<i32>(t625.y);
    r1i.z = bitcast<i32>(t625.z);
    // 995: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t626 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t626);
    // 996: mul r0.z, r0.z, cb4[17].w
    let t627 = bitcast<f32>(r0i.z) * m.ext[17].w;
    r0i.z = bitcast<i32>(t627);
    // 997: mul r3.xyz, r3.xyzx, r0.z
    let t628 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3.x = t628.x;
    r3.y = t628.y;
    r3.z = t628.z;
    // 998: mul r3.xyz, r6.xyzx, r3.xyzx
    let t629 = r6.xyz * r3.xyz;
    r3.x = t629.x;
    r3.y = t629.y;
    r3.z = t629.z;
    // 999: max r0.z, r1.w, r0.w
    let t630 = max(bitcast<f32>(r1i.w), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t630);
    // 1000: add r0.z, r0.z, l(5.00000000e-01)
    let t631 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t631);
    // 1001: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t632 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t632);
    // 1002: mul r0.z, r0.z, r9.z
    let t633 = bitcast<f32>(r0i.z) * r9.z;
    r0i.z = bitcast<i32>(t633);
    // 1003: mad r2.xyz, r3.xyzx, r0.z, r2.xyzx
    let t634 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t634.x);
    r2i.y = bitcast<i32>(t634.y);
    r2i.z = bitcast<i32>(t634.z);
    // 1004: add r3.xyz, -r1.xyzx, r2.xyzx
    let t635 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t635.x;
    r3.y = t635.y;
    r3.z = t635.z;
    // 1005: mad r3.xyz, r13.w, r3.xyzx, r1.xyzx
    let t636 = r13.www * r3.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3.x = t636.x;
    r3.y = t636.y;
    r3.z = t636.z;
    // 1006: add r0.z, -r4.w, l(1.00000000e+00)
    let t637 = (-r4.w) + 1.0;
    r0i.z = bitcast<i32>(t637);
    // 1007: mul r0.z, r0.z, cb4[20].z
    let t638 = bitcast<f32>(r0i.z) * m.ext[20].z;
    r0i.z = bitcast<i32>(t638);
    // 1008: mul r0.z, r0.z, cb4[20].w
    let t639 = bitcast<f32>(r0i.z) * m.ext[20].w;
    r0i.z = bitcast<i32>(t639);
    // 1009: mul_sat r0.w, r0.z, l(4.00000000e+00)
    let t640 = saturate(bitcast<f32>(r0i.z) * 4.0);
    r0i.w = bitcast<i32>(t640);
    // 1010: mul r0.w, r0.w, cb4[15].w
    let t641 = bitcast<f32>(r0i.w) * m.ext[15].w;
    r0i.w = bitcast<i32>(t641);
    // 1011: add r3.xyz, -r2.xyzx, r3.xyzx
    let t642 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t642.x;
    r3.y = t642.y;
    r3.z = t642.z;
    // 1012: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t643 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t643.x);
    r2i.y = bitcast<i32>(t643.y);
    r2i.z = bitcast<i32>(t643.z);
    // 1013: mad r1.xyz, r4.x, r1.xyzx, -r2.xyzx
    let t644 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.x = bitcast<i32>(t644.x);
    r1i.y = bitcast<i32>(t644.y);
    r1i.z = bitcast<i32>(t644.z);
    // 1014: mad r1.xyz, r4.x, r1.xyzx, r2.xyzx
    let t645 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t645.x);
    r1i.y = bitcast<i32>(t645.y);
    r1i.z = bitcast<i32>(t645.z);
    // 1015: add r2.xyz, -r1.xyzx, r13.xyzx
    let t646 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r2i.x = bitcast<i32>(t646.x);
    r2i.y = bitcast<i32>(t646.y);
    r2i.z = bitcast<i32>(t646.z);
    // 1016: mad o0.xyz, cb4[18].x, r2.xyzx, r1.xyzx
    let t647 = m.ext[18].xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t647.x;
    o0.y = t647.y;
    o0.z = t647.z;
    // 1017: mul r1.xy, r0.xyxx, cb0[22].xyxx
    let t648 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.x = bitcast<i32>(t648.x);
    r1i.y = bitcast<i32>(t648.y);
    // 1018: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1019: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t649 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t649);
    // 1020: movc r0.x, r0.x, r0.y, r1.y
    r0i.x = select(r1i.y, r0i.y, (r0i.x != i32(0i)));
    // 1021: mul r0.y, r1.x, l(2.50000000e-01)
    let t650 = bitcast<f32>(r1i.x) * 0.25;
    r0i.y = bitcast<i32>(t650);
    // 1022: ge r1.x, r0.y, -r0.y
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1023: frc r0.y, |r0.y|
    let t651 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t651);
    // 1024: movc r0.y, r1.x, r0.y, -r0.y
    let t652 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.x != i32(0i)));
    r0i.y = bitcast<i32>(t652);
    // 1025: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t653 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t653.x);
    r0i.y = bitcast<i32>(t653.y);
    // 1026: ge r1.x, r0.x, -r0.x
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1027: frc r0.x, |r0.x|
    let t654 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t654);
    // 1028: movc r0.x, r1.x, r0.x, -r0.x
    let t655 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r1i.x != i32(0i)));
    r0i.x = bitcast<i32>(t655);
    // 1029: mul r0.x, r0.x, l(4.00000000e+00)
    let t656 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t656);
    // 1030: ftoi r0.xy, r0.xyxx
    let t657 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t657.x;
    r0i.y = t657.y;
    // 1031: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 1032: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 1033: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t658 = 0.0625 * ac_cloth_alpha_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t658);
    // 1034: ge r0.y, r9.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), r9.y >= bitcast<f32>(r0i.x));
    // 1035: sample_l_indexable(texture2d) r1.x, r5.xyxx, t4.wxyz, s2, cb4[23].y
    let t659 = ac_sample_level(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.x = bitcast<i32>(t659);
    // 1036: sqrt r0.z, r0.z
    let t660 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t660);
    // 1037: add_sat r0.z, r0.z, cb4[18].w
    let t661 = saturate(bitcast<f32>(r0i.z) + m.ext[18].w);
    r0i.z = bitcast<i32>(t661);
    // 1038: mad r1.y, r12.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t662 = bitcast<f32>(r12i.w) * -0.06666667 + 1.0;
    r1i.y = bitcast<i32>(t662);
    // 1039: max r1.y, r1.y, l(0.00000000e+00)
    let t663 = max(bitcast<f32>(r1i.y), 0.0);
    r1i.y = bitcast<i32>(t663);
    // 1040: mul r0.z, r0.z, r1.y
    let t664 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t664);
    // 1041: mul r2.x, r0.z, l(1.00000005e-03)
    let t665 = bitcast<f32>(r0i.z) * 0.001;
    r2i.x = bitcast<i32>(t665);
    // 1042: mov r2.y, l(0)
    r2i.y = 0i;
    // 1043: add r3.xyzw, r2.xyyx, r5.xyxy
    r3 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + r5.xyxy;
    // 1044: sample_b_indexable(texture2d) r1.y, r3.xyxx, t4.xwyz, s2, cb4[23].y
    let t666 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.y = bitcast<i32>(t666);
    // 1045: sample_b_indexable(texture2d) r1.z, r3.zwzz, t4.xywz, s2, cb4[23].y
    let t667 = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.z = bitcast<i32>(t667);
    // 1046: max r1.y, r1.z, r1.y
    let t668 = max(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t668);
    // 1047: mad r1.zw, r0.z, l(0.00000000e+00, 0.00000000e+00, 1.00000005e-03, 1.00000005e-03), r5.xxxy
    let t669 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(0.001, 0.001) + r5.xy;
    r1i.z = bitcast<i32>(t669.x);
    r1i.w = bitcast<i32>(t669.y);
    // 1048: sample_b_indexable(texture2d) r1.z, r1.zwzz, t4.xywz, s2, cb4[23].y
    let t670 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.z = bitcast<i32>(t670);
    // 1049: mov r2.zw, -r2.x
    let t671 = (-vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)));
    r2i.z = bitcast<i32>(t671.x);
    r2i.w = bitcast<i32>(t671.y);
    // 1050: add r3.xyzw, r2.xzwy, r5.xyxy
    r3 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + r5.xyxy;
    // 1051: sample_b_indexable(texture2d) r1.w, r3.xyxx, t4.xyzw, s2, cb4[23].y
    let t672 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.w = bitcast<i32>(t672);
    // 1052: max r1.z, r1.w, r1.z
    let t673 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t673);
    // 1053: max r1.y, r1.z, r1.y
    let t674 = max(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t674);
    // 1054: sample_b_indexable(texture2d) r1.z, r3.zwzz, t4.xywz, s2, cb4[23].y
    let t675 = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.z = bitcast<i32>(t675);
    // 1055: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r5.xyxy
    let t676 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r5.xyxy;
    r2i.x = bitcast<i32>(t676.x);
    r2i.y = bitcast<i32>(t676.y);
    r2i.z = bitcast<i32>(t676.z);
    r2i.w = bitcast<i32>(t676.w);
    // 1056: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s2, cb4[23].y
    let t677 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.w = bitcast<i32>(t677);
    // 1057: max r1.z, r1.w, r1.z
    let t678 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t678);
    // 1058: sample_b_indexable(texture2d) r1.w, r2.zwzz, t4.xyzw, s2, cb4[23].y
    let t679 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.w = bitcast<i32>(t679);
    // 1059: mad r2.xy, -r0.z, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r5.xyxx
    let t680 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec2<f32>(0.001, 0.001) + r5.xy;
    r2i.x = bitcast<i32>(t680.x);
    r2i.y = bitcast<i32>(t680.y);
    // 1060: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s2, cb4[23].y
    let t681 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r2i.x = bitcast<i32>(t681);
    // 1061: max r1.w, r1.w, r2.x
    let t682 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t682);
    // 1062: max r1.z, r1.w, r1.z
    let t683 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t683);
    // 1063: max r1.y, r1.z, r1.y
    let t684 = max(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t684);
    // 1064: max r1.y, r1.x, r1.y
    let t685 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t685);
    // 1065: add r1.y, r1.y, l(-3.00000012e-01)
    let t686 = bitcast<f32>(r1i.y) + -0.3;
    r1i.y = bitcast<i32>(t686);
    // 1066: mul_sat r1.y, r1.y, l(2.50000000e+00)
    let t687 = saturate(bitcast<f32>(r1i.y) * 2.5);
    r1i.y = bitcast<i32>(t687);
    // 1067: add r0.z, r0.z, r0.z
    let t688 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t688);
    // 1068: min r0.z, r0.z, l(1.00000000e+00)
    let t689 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t689);
    // 1069: add r1.y, -r1.x, r1.y
    let t690 = (-bitcast<f32>(r1i.x)) + bitcast<f32>(r1i.y);
    r1i.y = bitcast<i32>(t690);
    // 1070: mad r0.z, r0.z, r1.y, r1.x
    let t691 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.y) + bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t691);
    // 1071: add r0.z, -r13.w, r0.z
    let t692 = (-r13.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t692);
    // 1072: mad r0.z, r0.w, r0.z, r13.w
    let t693 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + r13.w;
    r0i.z = bitcast<i32>(t693);
    // 1073: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t694 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t694);
    // 1074: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1075: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t695 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t695.x;
    r0i.y = t695.y;
    // 1076: add r0.x, -r0.z, r0.x
    let t696 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t696);
    // 1077: mad r0.x, cb4[15].z, r0.x, r0.z
    let t697 = m.ext[15].z * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t697);
    // 1078: min r0.x, r0.x, r0.z
    let t698 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t698);
    // 1079: mul r0.x, r0.x, cb4[16].y
    let t699 = bitcast<f32>(r0i.x) * m.ext[16].y;
    r0i.x = bitcast<i32>(t699);
    // 1080: min r0.x, r0.x, r0.y
    let t700 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t700);
    // 1081: mad r1.xyzw, v5.xyzw, cb4[10].xyxy, cb4[10].zwzw
    let t701 = v5.xyzw * m.ext[10].xyxy + m.ext[10].zwzw;
    r1i.x = bitcast<i32>(t701.x);
    r1i.y = bitcast<i32>(t701.y);
    r1i.z = bitcast<i32>(t701.z);
    r1i.w = bitcast<i32>(t701.w);
    // 1082: add r0.yz, -r1.xxyx, r1.zzwz
    let t702 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t702.x);
    r0i.z = bitcast<i32>(t702.y);
    // 1083: mad r0.yz, cb4[17].x, r0.yyzy, r1.xxyx
    let t703 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r0i.y = bitcast<i32>(t703.x);
    r0i.z = bitcast<i32>(t703.y);
    // 1084: sample_indexable(texture2d) r1.xyz, r0.yzyy, t12.xyzw, s13
    let t704 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t704.x);
    r1i.y = bitcast<i32>(t704.y);
    r1i.z = bitcast<i32>(t704.z);
    // 1085: sample_indexable(texture2d) r0.yzw, r0.yzyy, t13.wxyz, s14
    let t705 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t705.x);
    r0i.z = bitcast<i32>(t705.y);
    r0i.w = bitcast<i32>(t705.z);
    // 1086: round_ne r1.w, cb4[16].w
    let t706 = round(m.ext[16].w);
    r1i.w = bitcast<i32>(t706);
    // 1087: add r0.yzw, -r0.zzyw, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t707 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t707.x);
    r0i.z = bitcast<i32>(t707.y);
    r0i.w = bitcast<i32>(t707.z);
    // 1088: max r0.y, r0.y, r1.w
    let t708 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t708);
    // 1089: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t709 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t709);
    // 1090: round_ne r2.x, cb4[17].y
    let t710 = round(m.ext[17].y);
    r2i.x = bitcast<i32>(t710);
    // 1091: add r1.xyz, -r1.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t711 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t711.x);
    r1i.y = bitcast<i32>(t711.y);
    r1i.z = bitcast<i32>(t711.z);
    // 1092: max r1.x, r1.x, r2.x
    let t712 = max(bitcast<f32>(r1i.x), bitcast<f32>(r2i.x));
    r1i.x = bitcast<i32>(t712);
    // 1093: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t713 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t713);
    // 1094: min r0.zw, r0.zzzw, r1.yyyz
    let t714 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t714.x);
    r0i.w = bitcast<i32>(t714.y);
    // 1095: max r0.z, r0.z, r1.w
    let t715 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t715);
    // 1096: min r0.y, r0.y, r0.z
    let t716 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t716);
    // 1097: max r0.z, r0.w, r2.x
    let t717 = max(bitcast<f32>(r0i.w), bitcast<f32>(r2i.x));
    r0i.z = bitcast<i32>(t717);
    // 1098: min r0.z, r1.x, r0.z
    let t718 = min(bitcast<f32>(r1i.x), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t718);
    // 1099: min r0.y, r0.z, r0.y
    let t719 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t719);
    // 1100: round_ne r0.y, r0.y
    let t720 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t720);
    // 1101: max r0.z, cb4[17].z, l(1.09999999e-02)
    let t721 = max(m.ext[17].z, 0.011);
    r0i.z = bitcast<i32>(t721);
    // 1102: min r0.z, r0.z, l(1.00000000e+00)
    let t722 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t722);
    // 1103: add r0.w, r0.x, l(-8.99999961e-03)
    let t723 = bitcast<f32>(r0i.x) + -0.009;
    r0i.w = bitcast<i32>(t723);
    // 1104: round_pi r0.w, r0.w
    let t724 = ceil(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t724);
    // 1105: min r0.x, r0.w, r0.x
    let t725 = min(bitcast<f32>(r0i.w), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t725);
    // 1106: mul r0.w, r0.y, r0.x
    let t726 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.w = bitcast<i32>(t726);
    // 1107: mad r0.x, r0.x, r0.y, -r0.z
    let t727 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + (-bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t727);
    // 1108: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 1109: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 1110: mov o0.w, r0.w
    let t728 = bitcast<f32>(r0i.w);
    o0.w = t728;
    // 1111: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_cloth_alpha(i, front, ac_main_shadow(i));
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
const ac_cloth_alpha_line_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_alpha_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r2i.y = bitcast<i32>(t9.y);
    // 76: sample_indexable(texture2d) r3.xy, r2.xyxx, t1.xyzw, s4
    let t10 = ac_sample(liquid_tex, 13u, vec2<f32>(r2.x, bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xy;
    r3i.x = bitcast<i32>(t10.x);
    r3i.y = bitcast<i32>(t10.y);
    // 77: add r3.xz, r3.yyxy, l(-1.00000001e-01, 0.00000000e+00, -1.00000001e-01, 0.00000000e+00)
    let t11 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.x)) + vec2<f32>(-0.1, -0.1);
    r3i.x = bitcast<i32>(t11.x);
    r3i.z = bitcast<i32>(t11.y);
    // 78: add_sat r3.xz, r3.xxzx, r3.xxzx
    let t12 = saturate(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)) + vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)));
    r3i.x = bitcast<i32>(t12.x);
    r3i.z = bitcast<i32>(t12.y);
    // 79: mad r4.xy, r3.xzxx, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t13 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r4i.x = bitcast<i32>(t13.x);
    r4i.y = bitcast<i32>(t13.y);
    // 80: mul r3.xz, r3.xxzx, r3.xxzx
    let t14 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)) * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t14.x);
    r3i.z = bitcast<i32>(t14.y);
    // 81: mul r3.xz, r3.xxzx, r4.xxyx
    let t15 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r3i.x = bitcast<i32>(t15.x);
    r3i.z = bitcast<i32>(t15.y);
    // 82: mul r0.z, r0.z, r3.x
    let t16 = bitcast<f32>(r0i.z) * bitcast<f32>(r3i.x);
    r0i.z = bitcast<i32>(t16);
    // 83: mul r0.w, r3.z, cb3[21].z
    let t17 = bitcast<f32>(r3i.z) * m.ext[21].z;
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
    let t22 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * m.ext[22].xyz;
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
    let t29 = bitcast<f32>(r3i.z) * m.color1.y;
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
    let t65 = dot(vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec2<f32>(12.9898, 78.233));
    r3i.z = bitcast<i32>(t65);
    // 132: sincos r3.xz, null, r3.xxzx
    let sc132_sin = sin(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)));
    let t66 = sc132_sin;
    r3i.x = bitcast<i32>(t66.x);
    r3i.z = bitcast<i32>(t66.y);
    // 133: mul r3.xz, r3.xxzx, l(4.37585469e+04, 0.00000000e+00, 4.37585469e+04, 0.00000000e+00)
    let t67 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)) * vec2<f32>(43758.547, 43758.547);
    r3i.x = bitcast<i32>(t67.x);
    r3i.z = bitcast<i32>(t67.y);
    // 134: frc r3.xz, r3.xxzx
    let t68 = fract(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)));
    r3i.x = bitcast<i32>(t68.x);
    r3i.z = bitcast<i32>(t68.y);
    // 135: mul r3.xz, r3.xxzx, r6.zzxz
    let t69 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)) * vec2<f32>(bitcast<f32>(r6i.z), r6.x);
    r3i.x = bitcast<i32>(t69.x);
    r3i.z = bitcast<i32>(t69.y);
    // 136: mad r0.w, r1.z, r0.w, r3.x
    let t70 = bitcast<f32>(r1i.z) * bitcast<f32>(r0i.w) + bitcast<f32>(r3i.x);
    r0i.w = bitcast<i32>(t70);
    // 137: mad r0.z, r1.w, r0.w, r0.z
    let t71 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t71);
    // 138: dp2 r0.w, r4.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t72 = dot(vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec2<f32>(12.9898, 78.233));
    r0i.w = bitcast<i32>(t72);
    // 139: add r4.xyzw, r4.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t73 = vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r4i.x = bitcast<i32>(t73.x);
    r4i.y = bitcast<i32>(t73.y);
    r4i.z = bitcast<i32>(t73.z);
    r4.w = t73.w;
    // 140: sincos r0.w, null, r0.w
    let sc140_sin = sin(bitcast<f32>(r0i.w));
    let t74 = sc140_sin;
    r0i.w = bitcast<i32>(t74);
    // 141: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.50000000e-01, 4.37585469e+04)
    let t75 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.25, 43758.547);
    r0i.z = bitcast<i32>(t75.x);
    r0i.w = bitcast<i32>(t75.y);
    // 142: frc r0.w, r0.w
    let t76 = fract(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t76);
    // 143: dp2 r1.z, r4.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t77 = dot(vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec2<f32>(12.9898, 78.233));
    r1i.z = bitcast<i32>(t77);
    // 144: dp2 r1.w, r4.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t78 = dot(vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec2<f32>(12.9898, 78.233));
    r1i.w = bitcast<i32>(t78);
    // 145: sincos r1.zw, null, r1.zzzw
    let sc145_sin = sin(vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    let t79 = sc145_sin;
    r1i.z = bitcast<i32>(t79.x);
    r1i.w = bitcast<i32>(t79.y);
    // 146: mul r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
    let t80 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) * vec2<f32>(43758.547, 43758.547);
    r1i.z = bitcast<i32>(t80.x);
    r1i.w = bitcast<i32>(t80.y);
    // 147: frc r1.zw, r1.zzzw
    let t81 = fract(vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.z = bitcast<i32>(t81.x);
    r1i.w = bitcast<i32>(t81.y);
    // 148: mad r1.w, r1.x, r1.w, r3.z
    let t82 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.w) + bitcast<f32>(r3i.z);
    r1i.w = bitcast<i32>(t82);
    // 149: mul r1.zw, r1.zzzw, r6.xxxy
    let t83 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) * r6.xy;
    r1i.z = bitcast<i32>(t83.x);
    r1i.w = bitcast<i32>(t83.y);
    // 150: mad r0.w, r1.x, r0.w, r1.z
    let t84 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.w) + bitcast<f32>(r1i.z);
    r0i.w = bitcast<i32>(t84);
    // 151: mad r0.w, r1.y, r0.w, r1.w
    let t85 = r1.y * bitcast<f32>(r0i.w) + bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t85);
    // 152: mad r0.z, r0.w, l(1.25000000e-01), r0.z
    let t86 = bitcast<f32>(r0i.w) * 0.125 + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t86);
    // 153: mul r1.xy, v5.xyxx, l(3.20000000e+01, 3.20000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t87 = v5.xy * vec2<f32>(32.0, 32.0);
    r1i.x = bitcast<i32>(t87.x);
    r1.y = t87.y;
    // 154: round_ni r1.zw, r1.xxxy
    let t88 = floor(vec2<f32>(bitcast<f32>(r1i.x), r1.y));
    r1i.z = bitcast<i32>(t88.x);
    r1i.w = bitcast<i32>(t88.y);
    // 155: frc r1.xy, r1.xyxx
    let t89 = fract(vec2<f32>(bitcast<f32>(r1i.x), r1.y));
    r1i.x = bitcast<i32>(t89.x);
    r1.y = t89.y;
    // 156: add r3.xz, r1.zzwz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t90 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec2<f32>(1.0, 1.0);
    r3i.x = bitcast<i32>(t90.x);
    r3i.z = bitcast<i32>(t90.y);
    // 157: dp2 r0.w, r3.xzxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t91 = dot(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)), vec2<f32>(12.9898, 78.233));
    r0i.w = bitcast<i32>(t91);
    // 158: sincos r0.w, null, r0.w
    let sc158_sin = sin(bitcast<f32>(r0i.w));
    let t92 = sc158_sin;
    r0i.w = bitcast<i32>(t92);
    // 159: mul r0.w, r0.w, l(4.37585469e+04)
    let t93 = bitcast<f32>(r0i.w) * 43758.547;
    r0i.w = bitcast<i32>(t93);
    // 160: frc r0.w, r0.w
    let t94 = fract(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t94);
    // 161: mul r3.xz, r1.xxyx, r1.xxyx
    let t95 = vec2<f32>(bitcast<f32>(r1i.x), r1.y) * vec2<f32>(bitcast<f32>(r1i.x), r1.y);
    r3i.x = bitcast<i32>(t95.x);
    r3i.z = bitcast<i32>(t95.y);
    // 162: mad r1.xy, -r1.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t96 = (-vec2<f32>(bitcast<f32>(r1i.x), r1.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r1i.x = bitcast<i32>(t96.x);
    r1.y = t96.y;
    // 163: mul r4.xy, r1.xyxx, r3.xzxx
    let t97 = vec2<f32>(bitcast<f32>(r1i.x), r1.y) * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z));
    r4i.x = bitcast<i32>(t97.x);
    r4i.y = bitcast<i32>(t97.y);
    // 164: mad r1.xy, -r3.xzxx, r1.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t98 = (-vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z))) * vec2<f32>(bitcast<f32>(r1i.x), r1.y) + vec2<f32>(1.0, 1.0);
    r1i.x = bitcast<i32>(t98.x);
    r1.y = t98.y;
    // 165: mul r0.w, r0.w, r4.x
    let t99 = bitcast<f32>(r0i.w) * bitcast<f32>(r4i.x);
    r0i.w = bitcast<i32>(t99);
    // 166: add r5.xyzw, r1.zwzw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t100 = vec4<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r5i.x = bitcast<i32>(t100.x);
    r5i.y = bitcast<i32>(t100.y);
    r5i.z = bitcast<i32>(t100.z);
    r5.w = t100.w;
    // 167: dp2 r1.z, r1.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t101 = dot(vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)), vec2<f32>(12.9898, 78.233));
    r1i.z = bitcast<i32>(t101);
    // 168: sincos r1.z, null, r1.z
    let sc168_sin = sin(bitcast<f32>(r1i.z));
    let t102 = sc168_sin;
    r1i.z = bitcast<i32>(t102);
    // 169: mul r1.z, r1.z, l(4.37585469e+04)
    let t103 = bitcast<f32>(r1i.z) * 43758.547;
    r1i.z = bitcast<i32>(t103);
    // 170: frc r1.z, r1.z
    let t104 = fract(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t104);
    // 171: dp2 r1.w, r5.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t105 = dot(vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec2<f32>(12.9898, 78.233));
    r1i.w = bitcast<i32>(t105);
    // 172: dp2 r3.x, r5.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t106 = dot(vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec2<f32>(12.9898, 78.233));
    r3i.x = bitcast<i32>(t106);
    // 173: sincos r3.x, null, r3.x
    let sc173_sin = sin(bitcast<f32>(r3i.x));
    let t107 = sc173_sin;
    r3i.x = bitcast<i32>(t107);
    // 174: mul r3.x, r3.x, l(4.37585469e+04)
    let t108 = bitcast<f32>(r3i.x) * 43758.547;
    r3i.x = bitcast<i32>(t108);
    // 175: frc r3.x, r3.x
    let t109 = fract(bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t109);
    // 176: mul r3.x, r3.x, r4.x
    let t110 = bitcast<f32>(r3i.x) * bitcast<f32>(r4i.x);
    r3i.x = bitcast<i32>(t110);
    // 177: mad r1.z, r1.x, r1.z, r3.x
    let t111 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.z) + bitcast<f32>(r3i.x);
    r1i.z = bitcast<i32>(t111);
    // 178: sincos r1.w, null, r1.w
    let sc178_sin = sin(bitcast<f32>(r1i.w));
    let t112 = sc178_sin;
    r1i.w = bitcast<i32>(t112);
    // 179: mul r1.w, r1.w, l(4.37585469e+04)
    let t113 = bitcast<f32>(r1i.w) * 43758.547;
    r1i.w = bitcast<i32>(t113);
    // 180: frc r1.w, r1.w
    let t114 = fract(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t114);
    // 181: mad r0.w, r1.x, r1.w, r0.w
    let t115 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t115);
    // 182: mul r0.w, r0.w, r4.y
    let t116 = bitcast<f32>(r0i.w) * bitcast<f32>(r4i.y);
    r0i.w = bitcast<i32>(t116);
    // 183: mad r0.w, r1.y, r1.z, r0.w
    let t117 = r1.y * bitcast<f32>(r1i.z) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t117);
    // 184: mad r0.z, r0.w, l(5.00000000e-01), r0.z
    let t118 = bitcast<f32>(r0i.w) * 0.5 + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t118);
    // 185: mul r0.z, r0.z, l(7.50000000e-01)
    let t119 = bitcast<f32>(r0i.z) * 0.75;
    r0i.z = bitcast<i32>(t119);
    // 186: add r2.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t120 = vec2<f32>(r2.x, bitcast<f32>(r2i.y)) + vec2<f32>(0.0125, 0.0125);
    r2.z = t120.x;
    r2.w = t120.y;
    // 187: sample_indexable(texture2d) r0.w, r2.zyzz, t1.xzwy, s4
    let t121 = ac_sample(liquid_tex, 13u, vec2<f32>(r2.z, bitcast<f32>(r2i.y)), vec4<f32>(0.0)).y;
    r0i.w = bitcast<i32>(t121);
    // 188: sample_indexable(texture2d) r1.x, r2.xwxx, t1.yxzw, s4
    let t122 = ac_sample(liquid_tex, 13u, r2.xw, vec4<f32>(0.0)).y;
    r1i.x = bitcast<i32>(t122);
    // 189: add r1.x, -r3.y, r1.x
    let t123 = (-bitcast<f32>(r3i.y)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t123);
    // 190: add r0.w, -r3.y, r0.w
    let t124 = (-bitcast<f32>(r3i.y)) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t124);
    // 191: mul r2.x, r0.x, r0.w
    r2.x = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.w);
    // 192: mul r2.y, r0.x, r1.x
    let t125 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.x);
    r2i.y = bitcast<i32>(t125);
    // 193: mov r2.z, l(0)
    r2.z = 0.0;
    // 194: add r1.xyz, -r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t126 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(0.0, 0.0, 1.0);
    r1i.x = bitcast<i32>(t126.x);
    r1.y = t126.y;
    r1i.z = bitcast<i32>(t126.z);
    // 195: dp3 r0.x, r1.xyzx, r1.xyzx
    let t127 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r0i.x = bitcast<i32>(t127);
    // 196: rsq r0.x, r0.x
    let t128 = inverseSqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t128);
    // 197: mad r1.xyz, r1.xyzx, r0.x, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t129 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + vec3<f32>(-0.0, -0.0, -1.0);
    r1i.x = bitcast<i32>(t129.x);
    r1.y = t129.y;
    r1i.z = bitcast<i32>(t129.z);
    // 198: mad r1.xyz, r0.y, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t130 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.0, 1.0);
    r1i.x = bitcast<i32>(t130.x);
    r1.y = t130.y;
    r1i.z = bitcast<i32>(t130.z);
    // 199: dp3 r0.x, r1.xyzx, r1.xyzx
    let t131 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r0i.x = bitcast<i32>(t131);
    // 200: rsq r0.x, r0.x
    let t132 = inverseSqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t132);
    // 201: mul r1.xyz, r0.x, r1.xyzx
    let t133 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t133.x);
    r1.y = t133.y;
    r1i.z = bitcast<i32>(t133.z);
    // 202: mov r2.x, v6.x
    r2.x = v6.x;
    // 203: mov r2.y, v8.x
    r2i.y = bitcast<i32>(v8.x);
    // 204: mov r2.z, v7.x
    r2.z = v7.x;
    // 205: dp3 r3.x, r2.xyzx, r1.xyzx
    let t134 = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.x = bitcast<i32>(t134);
    // 206: mov r4.x, v6.y
    r4i.x = bitcast<i32>(v6.y);
    // 207: mov r4.y, v8.y
    r4i.y = bitcast<i32>(v8.y);
    // 208: mov r4.z, v7.y
    r4i.z = bitcast<i32>(v7.y);
    // 209: dp3 r3.y, r4.xyzx, r1.xyzx
    let t135 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.y = bitcast<i32>(t135);
    // 210: mov r5.x, v6.z
    r5i.x = bitcast<i32>(v6.z);
    // 211: mov r5.y, v8.z
    r5i.y = bitcast<i32>(v8.z);
    // 212: mov r5.z, v7.z
    r5i.z = bitcast<i32>(v7.z);
    // 213: dp3 r3.z, r5.xyzx, r1.xyzx
    let t136 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.z = bitcast<i32>(t136);
    // 214: add r6.xyz, -v2.xyzx, cb0[20].xyzx
    let t137 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r6.x = t137.x;
    r6.y = t137.y;
    r6i.z = bitcast<i32>(t137.z);
    // 215: dp3 r0.x, r6.xyzx, r6.xyzx
    let t138 = dot(vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)), vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)));
    r0i.x = bitcast<i32>(t138);
    // 216: rsq r0.x, r0.x
    let t139 = inverseSqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t139);
    // 217: mul r6.xyz, r0.x, r6.xyzx
    let t140 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t140.x;
    r6.y = t140.y;
    r6i.z = bitcast<i32>(t140.z);
    // 218: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 219: movc r7.x, r0.x, r6.x, cb0[64].z
    r7.x = select(ac_view_col(0).z, r6.x, (r0i.x != i32(0i)));
    // 220: movc r7.y, r0.x, r6.y, cb0[65].z
    r7.y = select(ac_view_col(1).z, r6.y, (r0i.x != i32(0i)));
    // 221: movc r7.z, r0.x, r6.z, cb0[66].z
    r7i.z = select(bitcast<i32>(ac_view_col(2).z), r6i.z, (r0i.x != i32(0i)));
    // 222: dp3 r0.x, r3.xyzx, r7.xyzx
    let t141 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)));
    r0i.x = bitcast<i32>(t141);
    // 223: add r0.x, -r0.x, l(1.00000000e+00)
    let t142 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t142);
    // 224: max r0.w, r0.x, l(9.99999975e-05)
    let t143 = max(bitcast<f32>(r0i.x), 0.0001);
    r0i.w = bitcast<i32>(t143);
    // 225: mul_sat r0.x, r0.x, l(2.40000000e+01)
    let t144 = saturate(bitcast<f32>(r0i.x) * 24.0);
    r0i.x = bitcast<i32>(t144);
    // 226: add r0.x, -r0.x, l(1.00000000e+00)
    let t145 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t145);
    // 227: mul r1.w, r0.w, r0.w
    let t146 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t146);
    // 228: mul r0.w, r0.w, r1.w
    let t147 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t147);
    // 229: mad r0.w, r0.w, l(1.20000000e+01), l(3.00000012e-01)
    let t148 = bitcast<f32>(r0i.w) * 12.0 + 0.3;
    r0i.w = bitcast<i32>(t148);
    // 230: min r0.w, r0.w, l(1.00000000e+00)
    let t149 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t149);
    // 231: max r0.z, r0.z, r0.w
    let t150 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t150);
    // 232: mad r3.xyz, r0.y, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t151 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r3i.x = bitcast<i32>(t151.x);
    r3i.y = bitcast<i32>(t151.y);
    r3i.z = bitcast<i32>(t151.z);
    // 233: mov_sat r0.w, cb3[21].y
    let t152 = saturate(m.ext[21].y);
    r0i.w = bitcast<i32>(t152);
    // 234: mad r6.xy, v5.xyxx, cb3[5].xyxx, cb3[5].zwzz
    let t153 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r6.x = t153.x;
    r6.y = t153.y;
    // 235: sample_indexable(texture2d) r8.xyz, r6.xyxx, t0.xywz, s3
    let t154 = ac_sample(alpha_mask_tex, 4u, r6.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r8i.x = bitcast<i32>(t154.x);
    r8i.y = bitcast<i32>(t154.y);
    r8i.z = bitcast<i32>(t154.z);
    // 236: mul r8.x, r8.x, r8.z
    let t155 = bitcast<f32>(r8i.x) * bitcast<f32>(r8i.z);
    r8i.x = bitcast<i32>(t155);
    // 237: mad r8.xy, r8.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t156 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r8i.x = bitcast<i32>(t156.x);
    r8i.y = bitcast<i32>(t156.y);
    // 238: dp2 r1.w, r8.xyxx, r8.xyxx
    let t157 = dot(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r1i.w = bitcast<i32>(t157);
    // 239: min r1.w, r1.w, l(1.00000000e+00)
    let t158 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t158);
    // 240: add r1.w, -r1.w, l(1.00000000e+00)
    let t159 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t159);
    // 241: sqrt r1.w, r1.w
    let t160 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t160);
    // 242: max r8.z, r1.w, l(1.00000002e-16)
    let t161 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r8i.z = bitcast<i32>(t161);
    // 243: add r1.w, r8.z, l(-1.00000000e+00)
    let t162 = bitcast<f32>(r8i.z) + -1.0;
    r1i.w = bitcast<i32>(t162);
    // 244: mad r0.w, r0.w, r1.w, l(1.00000000e+00)
    let t163 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w) + 1.0;
    r0i.w = bitcast<i32>(t163);
    // 245: mul r1.xyw, r0.w, r1.xyxz
    let t164 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t164.x);
    r1.y = t164.y;
    r1i.w = bitcast<i32>(t164.z);
    // 246: mul r6.zw, r8.xxxy, cb3[21].y
    let t165 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * m.ext[21].yy;
    r6i.z = bitcast<i32>(t165.x);
    r6i.w = bitcast<i32>(t165.y);
    // 247: mad r1.xy, r6.zwzz, r1.z, r1.xyxx
    let t166 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r1i.x), r1.y);
    r1i.x = bitcast<i32>(t166.x);
    r1.y = t166.y;
    // 248: dp3 r0.w, r1.xywx, r1.xywx
    let t167 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.w)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.w)));
    r0i.w = bitcast<i32>(t167);
    // 249: rsq r0.w, r0.w
    let t168 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t168);
    // 250: mul r1.xyz, r0.w, r1.xywx
    let t169 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t169.x);
    r1.y = t169.y;
    r1i.z = bitcast<i32>(t169.z);
    // 251: dp3 r9.x, r2.xyzx, r1.xyzx
    let t170 = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r9i.x = bitcast<i32>(t170);
    // 252: dp3 r2.x, r2.xyzx, r8.xyzx
    r2.x = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    // 253: dp3 r9.y, r4.xyzx, r1.xyzx
    let t171 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r9i.y = bitcast<i32>(t171);
    // 254: dp3 r2.y, r4.xyzx, r8.xyzx
    let t172 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r2i.y = bitcast<i32>(t172);
    // 255: dp3 r2.z, r5.xyzx, r8.xyzx
    r2.z = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    // 256: dp3 r9.z, r5.xyzx, r1.xyzx
    let t173 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r9i.z = bitcast<i32>(t173);
    // 257: dp3 r0.w, r9.xyzx, r9.xyzx
    let t174 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r0i.w = bitcast<i32>(t174);
    // 258: rsq r0.w, r0.w
    let t175 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t175);
    // 259: mul r1.xyz, r0.w, r9.xyzx
    let t176 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r1i.x = bitcast<i32>(t176.x);
    r1.y = t176.y;
    r1i.z = bitcast<i32>(t176.z);
    // 260: mul r4.xy, r1.y, cb0[65].xyxx
    let t177 = r1.yy * ac_view_col(1).xy;
    r4i.x = bitcast<i32>(t177.x);
    r4i.y = bitcast<i32>(t177.y);
    // 261: mad r4.xy, cb0[64].xyxx, r1.x, r4.xyxx
    let t178 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t178.x);
    r4i.y = bitcast<i32>(t178.y);
    // 262: mad r4.xy, cb0[66].xyxx, r1.z, r4.xyxx
    let t179 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t179.x);
    r4i.y = bitcast<i32>(t179.y);
    // 263: mad r4.xy, r4.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t180 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r4i.x = bitcast<i32>(t180.x);
    r4i.y = bitcast<i32>(t180.y);
    // 264: sample_indexable(texture2d) r5.xyzw, r4.xyxx, t6.xyzw, s10
    let t181 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(0.0)).xyzw;
    r5i.x = bitcast<i32>(t181.x);
    r5i.y = bitcast<i32>(t181.y);
    r5i.z = bitcast<i32>(t181.z);
    r5.w = t181.w;
    // 265: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t182 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r8i.x = t182.x;
    r8i.y = t182.y;
    r8i.z = t182.z;
    // 266: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[23].x
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[23].x);
    // 267: add r9.xyz, cb3[3].xyzx, -cb3[7].xyzx
    let t183 = m.ext[3].xyz + (-m.ext[7].xyz);
    r9i.x = bitcast<i32>(t183.x);
    r9i.y = bitcast<i32>(t183.y);
    r9i.z = bitcast<i32>(t183.z);
    // 268: mad r4.zw, v5.xxxy, cb3[13].xxxy, cb3[13].zzzw
    let t184 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r4i.z = bitcast<i32>(t184.x);
    r4.w = t184.y;
    // 269: sample_indexable(texture2d) r10.xyz, r4.zwzz, t5.xyzw, s7
    let t185 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyz;
    r10i.x = bitcast<i32>(t185.x);
    r10i.y = bitcast<i32>(t185.y);
    r10i.z = bitcast<i32>(t185.z);
    // 270: mad r9.xyz, r10.x, r9.xyzx, cb3[7].xyzx
    let t186 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.x), bitcast<f32>(r10i.x)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + m.ext[7].xyz;
    r9i.x = bitcast<i32>(t186.x);
    r9i.y = bitcast<i32>(t186.y);
    r9i.z = bitcast<i32>(t186.z);
    // 271: add r11.xyz, -r9.xyzx, cb3[12].xyzx
    let t187 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + m.ext[12].xyz;
    r11.x = t187.x;
    r11.y = t187.y;
    r11.z = t187.z;
    // 272: mad r9.xyz, r10.y, r11.xyzx, r9.xyzx
    let t188 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.y), bitcast<f32>(r10i.y)) * r11.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t188.x);
    r9i.y = bitcast<i32>(t188.y);
    r9i.z = bitcast<i32>(t188.z);
    // 273: add r10.xyw, -r9.xyxz, cb3[8].xyxz
    let t189 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + m.ext[8].xyz;
    r10i.x = bitcast<i32>(t189.x);
    r10i.y = bitcast<i32>(t189.y);
    r10.w = t189.z;
    // 274: mad r9.xyz, r10.z, r10.xywx, r9.xyzx
    let t190 = vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.w) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t190.x);
    r9i.y = bitcast<i32>(t190.y);
    r9i.z = bitcast<i32>(t190.z);
    // 275: sample_b_indexable(texture2d) r10.xyzw, r6.xyxx, t4.xyzw, s2, cb3[23].y
    let t191 = ac_sample_bias(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[23].y).xyzw;
    r10i.x = bitcast<i32>(t191.x);
    r10i.y = bitcast<i32>(t191.y);
    r10i.z = bitcast<i32>(t191.z);
    r10.w = t191.w;
    // 276: mul r9.xyz, r9.xyzx, r10.xyzx
    let t192 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r9i.x = bitcast<i32>(t192.x);
    r9i.y = bitcast<i32>(t192.y);
    r9i.z = bitcast<i32>(t192.z);
    // 277: movc r9.xyz, r0.w, r9.xyzx, r10.xyzx
    let t193 = select(r10i.xyz, r9i.xyz, (r0i.www != vec3<i32>(0i)));
    r9i.x = t193.x;
    r9i.y = t193.y;
    r9i.z = t193.z;
    // 278: mad r10.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r9.xyzx
    let t194 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r10i.x = bitcast<i32>(t194.x);
    r10i.y = bitcast<i32>(t194.y);
    r10i.z = bitcast<i32>(t194.z);
    // 279: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t195 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r10i.x = bitcast<i32>(t195.x);
    r10i.y = bitcast<i32>(t195.y);
    r10i.z = bitcast<i32>(t195.z);
    // 280: add r5.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t196 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r5i.x = bitcast<i32>(t196.x);
    r5i.y = bitcast<i32>(t196.y);
    r5i.z = bitcast<i32>(t196.z);
    // 281: mad r5.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r9.xyzx
    let t197 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r5i.x = bitcast<i32>(t197.x);
    r5i.y = bitcast<i32>(t197.y);
    r5i.z = bitcast<i32>(t197.z);
    // 282: movc r5.xyz, r8.xyzx, r10.xyzx, r5.xyzx
    let t198 = select(r5i.xyz, r10i.xyz, (r8i.xyz != vec3<i32>(0i)));
    r5i.x = t198.x;
    r5i.y = t198.y;
    r5i.z = t198.z;
    // 283: add r5.xyz, -r9.xyzx, r5.xyzx
    let t199 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t199.x);
    r5i.y = bitcast<i32>(t199.y);
    r5i.z = bitcast<i32>(t199.z);
    // 284: sample_indexable(texture2d) r8.xyz, r6.xyxx, t7.xyzw, s11
    let t200 = ac_sample(over4_tex, 8u, r6.xy, vec4<f32>(1.0)).xyz;
    r8i.x = bitcast<i32>(t200.x);
    r8i.y = bitcast<i32>(t200.y);
    r8i.z = bitcast<i32>(t200.z);
    // 285: mul r4.zw, r8.xxxy, cb3[23].zzzw
    let t201 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * m.ext[23].zw;
    r4i.z = bitcast<i32>(t201.x);
    r4.w = t201.y;
    // 286: mul r0.w, r8.z, cb3[19].y
    let t202 = bitcast<f32>(r8i.z) * m.ext[19].y;
    r0i.w = bitcast<i32>(t202);
    // 287: mul_sat r2.w, r5.w, r4.z
    r2.w = saturate(r5.w * bitcast<f32>(r4i.z));
    // 288: mad_sat r5.xyz, r2.w, r5.xyzx, r9.xyzx
    let t203 = saturate(r2.www * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r5i.x = bitcast<i32>(t203.x);
    r5i.y = bitcast<i32>(t203.y);
    r5i.z = bitcast<i32>(t203.z);
    // 289: sample_indexable(texture2d) r8.xyzw, r4.xyxx, t8.xyzw, s9
    let t204 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(0.0)).xyzw;
    r8i.x = bitcast<i32>(t204.x);
    r8i.y = bitcast<i32>(t204.y);
    r8i.z = bitcast<i32>(t204.z);
    r8i.w = bitcast<i32>(t204.w);
    // 290: sample_indexable(texture2d) r11.xyzw, r4.xyxx, t9.xyzw, s8
    r11 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(0.0)).xyzw;
    // 291: mad r4.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t205 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r4i.x = bitcast<i32>(t205.x);
    r4i.y = bitcast<i32>(t205.y);
    r4i.z = bitcast<i32>(t205.z);
    // 292: add r4.xyz, r4.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t206 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r4i.x = bitcast<i32>(t206.x);
    r4i.y = bitcast<i32>(t206.y);
    r4i.z = bitcast<i32>(t206.z);
    // 293: add r10.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t207 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r10i.x = bitcast<i32>(t207.x);
    r10i.y = bitcast<i32>(t207.y);
    r10i.z = bitcast<i32>(t207.z);
    // 294: mad r10.xyz, r10.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t208 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r10i.x = bitcast<i32>(t208.x);
    r10i.y = bitcast<i32>(t208.y);
    r10i.z = bitcast<i32>(t208.z);
    // 295: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t209 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r8i.x = t209.x;
    r8i.y = t209.y;
    r8i.z = t209.z;
    // 296: mul_sat r2.w, r4.w, r8.w
    r2.w = saturate(r4.w * bitcast<f32>(r8i.w));
    // 297: movc r4.xyz, r8.xyzx, r4.xyzx, r10.xyzx
    let t210 = select(r10i.xyz, r4i.xyz, (r8i.xyz != vec3<i32>(0i)));
    r4i.x = t210.x;
    r4i.y = t210.y;
    r4i.z = t210.z;
    // 298: add r4.xyz, -r5.xyzx, r4.xyzx
    let t211 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t211.x);
    r4i.y = bitcast<i32>(t211.y);
    r4i.z = bitcast<i32>(t211.z);
    // 299: mad_sat r4.xyz, r2.w, r4.xyzx, r5.xyzx
    let t212 = saturate(r2.www * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.x = bitcast<i32>(t212.x);
    r4i.y = bitcast<i32>(t212.y);
    r4i.z = bitcast<i32>(t212.z);
    // 300: mad r5.xyz, r11.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t213 = r11.xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t213.x);
    r5i.y = bitcast<i32>(t213.y);
    r5i.z = bitcast<i32>(t213.z);
    // 301: add r5.xyz, r5.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t214 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.x = bitcast<i32>(t214.x);
    r5i.y = bitcast<i32>(t214.y);
    r5i.z = bitcast<i32>(t214.z);
    // 302: add r8.xyz, r11.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t215 = r11.xyz + vec3<f32>(-0.5, -0.5, -0.5);
    r8i.x = bitcast<i32>(t215.x);
    r8i.y = bitcast<i32>(t215.y);
    r8i.z = bitcast<i32>(t215.z);
    // 303: mad r8.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t216 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r8i.x = bitcast<i32>(t216.x);
    r8i.y = bitcast<i32>(t216.y);
    r8i.z = bitcast<i32>(t216.z);
    // 304: lt r10.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r11.xyzx
    let t217 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < r11.xyz);
    r10i.x = t217.x;
    r10i.y = t217.y;
    r10i.z = t217.z;
    // 305: mul_sat r0.w, r0.w, r11.w
    let t218 = saturate(bitcast<f32>(r0i.w) * r11.w);
    r0i.w = bitcast<i32>(t218);
    // 306: movc r5.xyz, r10.xyzx, r5.xyzx, r8.xyzx
    let t219 = select(r8i.xyz, r5i.xyz, (r10i.xyz != vec3<i32>(0i)));
    r5i.x = t219.x;
    r5i.y = t219.y;
    r5i.z = t219.z;
    // 307: add r5.xyz, -r4.xyzx, r5.xyzx
    let t220 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t220.x);
    r5i.y = bitcast<i32>(t220.y);
    r5i.z = bitcast<i32>(t220.z);
    // 308: mad_sat r4.xyz, r0.w, r5.xyzx, r4.xyzx
    let t221 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = bitcast<i32>(t221.x);
    r4i.y = bitcast<i32>(t221.y);
    r4i.z = bitcast<i32>(t221.z);
    // 309: add r4.xyz, -r9.xyzx, r4.xyzx
    let t222 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t222.x);
    r4i.y = bitcast<i32>(t222.y);
    r4i.z = bitcast<i32>(t222.z);
    // 310: mad r4.xyz, cb3[24].x, r4.xyzx, r9.xyzx
    let t223 = m.color1.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r4i.x = bitcast<i32>(t223.x);
    r4i.y = bitcast<i32>(t223.y);
    r4i.z = bitcast<i32>(t223.z);
    // 311: add r5.xyz, -r4.xyzx, cb3[2].xyzx
    let t224 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + m.ext[2].xyz;
    r5i.x = bitcast<i32>(t224.x);
    r5i.y = bitcast<i32>(t224.y);
    r5i.z = bitcast<i32>(t224.z);
    // 312: sample_indexable(texture2d) r6.zw, r6.xyxx, t10.ywxz, s1
    let t225 = ac_sample(line_tex, 3u, r6.xy, vec4<f32>(0.0)).xz;
    r6i.z = bitcast<i32>(t225.x);
    r6i.w = bitcast<i32>(t225.y);
    // 313: mul r0.w, r6.z, cb3[2].w
    let t226 = bitcast<f32>(r6i.z) * m.ext[2].w;
    r0i.w = bitcast<i32>(t226);
    // 314: add r2.w, -r6.w, l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r6i.w)) + 1.0;
    // 315: mad r4.xyz, r0.w, r5.xyzx, r4.xyzx
    let t227 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t227.x);
    r4i.y = bitcast<i32>(t227.y);
    r4i.z = bitcast<i32>(t227.z);
    // 316: add r3.xyz, r3.xyzx, -r4.xyzx
    let t228 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r3i.x = bitcast<i32>(t228.x);
    r3i.y = bitcast<i32>(t228.y);
    r3i.z = bitcast<i32>(t228.z);
    // 317: mad r3.xyz, r0.z, r3.xyzx, r4.xyzx
    let t229 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t229.x);
    r3i.y = bitcast<i32>(t229.y);
    r3i.z = bitcast<i32>(t229.z);
    // 318: add_sat r0.xzw, r0.x, r3.xxyz
    let t230 = saturate(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r0i.x = bitcast<i32>(t230.x);
    r0i.z = bitcast<i32>(t230.y);
    r0i.w = bitcast<i32>(t230.z);
    // 319: add r0.xzw, -r4.xxyz, r0.xxzw
    let t231 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t231.x);
    r0i.z = bitcast<i32>(t231.y);
    r0i.w = bitcast<i32>(t231.z);
    // 320: mad r0.xzw, r0.y, r0.xxzw, r4.xxyz
    let t232 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.x = bitcast<i32>(t232.x);
    r0i.z = bitcast<i32>(t232.y);
    r0i.w = bitcast<i32>(t232.z);
    // 321: dp3 r3.x, r7.xyzx, r1.xyzx
    let t233 = dot(vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.x = bitcast<i32>(t233);
    // 322: mad_sat r3.y, r3.x, l(-3.49999994e-01), l(9.49999988e-01)
    let t234 = saturate(bitcast<f32>(r3i.x) * -0.35 + 0.95);
    r3i.y = bitcast<i32>(t234);
    // 323: add r3.x, -r3.x, l(1.00000000e+00)
    let t235 = (-bitcast<f32>(r3i.x)) + 1.0;
    r3i.x = bitcast<i32>(t235);
    // 324: max r3.x, r3.x, l(9.99999975e-05)
    let t236 = max(bitcast<f32>(r3i.x), 0.0001);
    r3i.x = bitcast<i32>(t236);
    // 325: mad r3.yzw, r0.xxzw, r3.y, -r0.xxzw
    let t237 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3i.y = bitcast<i32>(t237.x);
    r3i.z = bitcast<i32>(t237.y);
    r3.w = t237.z;
    // 326: mul r4.x, cb3[19].z, l(3.00000012e-01)
    let t238 = m.ext[19].z * 0.3;
    r4i.x = bitcast<i32>(t238);
    // 327: max r4.x, r4.x, cb3[22].w
    let t239 = max(bitcast<f32>(r4i.x), m.ext[22].w);
    r4i.x = bitcast<i32>(t239);
    // 328: mad r0.xzw, r4.x, r3.yyzw, r0.xxzw
    let t240 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t240.x);
    r0i.z = bitcast<i32>(t240.y);
    r0i.w = bitcast<i32>(t240.z);
    // 329: dp3 r3.y, cb0[6].xyzx, cb0[6].xyzx
    let t241 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r3i.y = bitcast<i32>(t241);
    // 330: max r3.y, r3.y, l(1.17549435e-38)
    let t242 = max(bitcast<f32>(r3i.y), 1.1754944e-38);
    r3i.y = bitcast<i32>(t242);
    // 331: rsq r3.y, r3.y
    let t243 = inverseSqrt(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t243);
    // 332: mad r4.xyz, cb0[6].xyzx, r3.y, r7.xyzx
    let t244 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z));
    r4i.x = bitcast<i32>(t244.x);
    r4i.y = bitcast<i32>(t244.y);
    r4i.z = bitcast<i32>(t244.z);
    // 333: dp3 r3.z, r4.xyzx, r4.xyzx
    let t245 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r3i.z = bitcast<i32>(t245);
    // 334: max r3.z, r3.z, l(1.17549435e-38)
    let t246 = max(bitcast<f32>(r3i.z), 1.1754944e-38);
    r3i.z = bitcast<i32>(t246);
    // 335: rsq r3.z, r3.z
    let t247 = inverseSqrt(bitcast<f32>(r3i.z));
    r3i.z = bitcast<i32>(t247);
    // 336: mul r4.xyz, r3.z, r4.xyzx
    let t248 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t248.x);
    r4i.y = bitcast<i32>(t248.y);
    r4i.z = bitcast<i32>(t248.z);
    // 337: dp3 r3.z, r4.xyzx, r1.xyzx
    let t249 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.z = bitcast<i32>(t249);
    // 338: add r3.z, r3.z, l(-9.49999988e-01)
    let t250 = bitcast<f32>(r3i.z) + -0.95;
    r3i.z = bitcast<i32>(t250);
    // 339: mul_sat r3.z, r3.z, l(3.00000000e+00)
    let t251 = saturate(bitcast<f32>(r3i.z) * 3.0);
    r3i.z = bitcast<i32>(t251);
    // 340: mul r4.xyz, r3.y, cb0[6].xyzx
    let t252 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r4i.x = bitcast<i32>(t252.x);
    r4i.y = bitcast<i32>(t252.y);
    r4i.z = bitcast<i32>(t252.z);
    // 341: mad r5.xyz, cb0[6].xyzx, r3.y, -r7.xyzx
    let t253 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + (-vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)));
    r5i.x = bitcast<i32>(t253.x);
    r5i.y = bitcast<i32>(t253.y);
    r5i.z = bitcast<i32>(t253.z);
    // 342: mad r8.xyz, r4.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r7.xyzx
    let t254 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z));
    r8i.x = bitcast<i32>(t254.x);
    r8i.y = bitcast<i32>(t254.y);
    r8i.z = bitcast<i32>(t254.z);
    // 343: dp3 r3.y, r8.xyzx, r8.xyzx
    let t255 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r3i.y = bitcast<i32>(t255);
    // 344: max r3.y, r3.y, l(1.17549435e-38)
    let t256 = max(bitcast<f32>(r3i.y), 1.1754944e-38);
    r3i.y = bitcast<i32>(t256);
    // 345: rsq r3.y, r3.y
    let t257 = inverseSqrt(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t257);
    // 346: mul r8.xyz, r3.y, r8.xyzx
    let t258 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t258.x);
    r8i.y = bitcast<i32>(t258.y);
    r8i.z = bitcast<i32>(t258.z);
    // 347: dp3 r3.y, r8.xyzx, r1.xyzx
    let t259 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.y = bitcast<i32>(t259);
    // 348: mad_sat r3.y, r3.y, l(-3.00000012e-01), l(1.50000006e-01)
    let t260 = saturate(bitcast<f32>(r3i.y) * -0.3 + 0.15);
    r3i.y = bitcast<i32>(t260);
    // 349: max r3.y, r3.y, r3.z
    let t261 = max(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.y = bitcast<i32>(t261);
    // 350: mad r8.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t262 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r8i.x = bitcast<i32>(t262.x);
    r8i.y = bitcast<i32>(t262.y);
    r8i.z = bitcast<i32>(t262.z);
    // 351: mul r3.yzw, r3.y, r8.xxyz
    let t263 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r3i.y = bitcast<i32>(t263.x);
    r3i.z = bitcast<i32>(t263.y);
    r3.w = t263.z;
    // 352: sample_indexable(texture2d) r4.w, r6.xyxx, t3.xzwy, s6
    r4.w = ac_sample(detail_tex, 2u, r6.xy, vec4<f32>(0.0)).y;
    // 353: add r4.w, -r4.w, l(1.00000000e+00)
    r4.w = (-r4.w) + 1.0;
    // 354: mul r3.yzw, r3.yyzw, r4.w
    let t264 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) * r4.www;
    r3i.y = bitcast<i32>(t264.x);
    r3i.z = bitcast<i32>(t264.y);
    r3.w = t264.z;
    // 355: add r4.w, -r4.w, l(1.00000000e+00)
    r4.w = (-r4.w) + 1.0;
    // 356: mad_sat r0.xzw, cb3[22].w, r3.yyzw, r0.xxzw
    let t265 = saturate(m.ext[22].www * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.x = bitcast<i32>(t265.x);
    r0i.z = bitcast<i32>(t265.y);
    r0i.w = bitcast<i32>(t265.z);
    // 357: ge r3.y, r0.z, r0.w
    r3i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.w));
    // 358: and r3.y, r3.y, l(1065353216)
    r3i.y = r3i.y & 1065353216i;
    // 359: mov r8.xy, r0.wzww
    let t266 = r0i.wz;
    r8i.x = t266.x;
    r8i.y = t266.y;
    // 360: add r9.xy, r0.zwzz, -r8.xyxx
    let t267 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r9i.x = bitcast<i32>(t267.x);
    r9i.y = bitcast<i32>(t267.y);
    // 361: mov r8.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t268 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r8i.z = t268.x;
    r8i.w = t268.y;
    // 362: mov r9.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t269 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r9i.z = t269.x;
    r9i.w = t269.y;
    // 363: mad r8.xyzw, r3.y, r9.xywz, r8.xywz
    let t270 = vec4<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.w), bitcast<f32>(r9i.z)) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.w), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t270.x);
    r8i.y = bitcast<i32>(t270.y);
    r8i.z = bitcast<i32>(t270.z);
    r8i.w = bitcast<i32>(t270.w);
    // 364: ge r3.y, r0.x, r8.x
    r3i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= bitcast<f32>(r8i.x));
    // 365: and r3.y, r3.y, l(1065353216)
    r3i.y = r3i.y & 1065353216i;
    // 366: mov r9.z, r8.w
    r9i.z = r8i.w;
    // 367: mov r8.w, r0.x
    r8i.w = r0i.x;
    // 368: mov r9.xyw, r8.wywx
    let t271 = r8i.wyx;
    r9i.x = t271.x;
    r9i.y = t271.y;
    r9i.w = t271.z;
    // 369: add r9.xyzw, -r8.xyzw, r9.xyzw
    let t272 = (-vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w))) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t272.x);
    r9i.y = bitcast<i32>(t272.y);
    r9i.z = bitcast<i32>(t272.z);
    r9i.w = bitcast<i32>(t272.w);
    // 370: mad r8.xyzw, r3.y, r9.xyzw, r8.xyzw
    let t273 = vec4<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t273.x);
    r8i.y = bitcast<i32>(t273.y);
    r8i.z = bitcast<i32>(t273.z);
    r8i.w = bitcast<i32>(t273.w);
    // 371: min r3.y, r8.y, r8.w
    let t274 = min(bitcast<f32>(r8i.y), bitcast<f32>(r8i.w));
    r3i.y = bitcast<i32>(t274);
    // 372: add r3.y, -r3.y, r8.x
    let t275 = (-bitcast<f32>(r3i.y)) + bitcast<f32>(r8i.x);
    r3i.y = bitcast<i32>(t275);
    // 373: mad r3.z, r3.y, l(6.00000000e+00), l(1.00000001e-10)
    let t276 = bitcast<f32>(r3i.y) * 6.0 + 1.0e-10;
    r3i.z = bitcast<i32>(t276);
    // 374: add r3.w, -r8.y, r8.w
    r3.w = (-bitcast<f32>(r8i.y)) + bitcast<f32>(r8i.w);
    // 375: div r3.z, r3.w, r3.z
    let t277 = r3.w / bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t277);
    // 376: add r3.z, r3.z, r8.z
    let t278 = bitcast<f32>(r3i.z) + bitcast<f32>(r8i.z);
    r3i.z = bitcast<i32>(t278);
    // 377: add r8.yzw, |r3.z|, l(0.00000000e+00, 9.90000010e-01, 6.56666696e-01, 3.23333353e-01)
    let t279 = abs(vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r8i.y = bitcast<i32>(t279.x);
    r8i.z = bitcast<i32>(t279.y);
    r8i.w = bitcast<i32>(t279.z);
    // 378: frc r8.yzw, r8.yyzw
    let t280 = fract(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)));
    r8i.y = bitcast<i32>(t280.x);
    r8i.z = bitcast<i32>(t280.y);
    r8i.w = bitcast<i32>(t280.z);
    // 379: mad r8.yzw, r8.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t281 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r8i.y = bitcast<i32>(t281.x);
    r8i.z = bitcast<i32>(t281.y);
    r8i.w = bitcast<i32>(t281.z);
    // 380: add_sat r8.yzw, |r8.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t282 = saturate(abs(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r8i.y = bitcast<i32>(t282.x);
    r8i.z = bitcast<i32>(t282.y);
    r8i.w = bitcast<i32>(t282.z);
    // 381: add r8.yzw, r8.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t283 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.y = bitcast<i32>(t283.x);
    r8i.z = bitcast<i32>(t283.y);
    r8i.w = bitcast<i32>(t283.z);
    // 382: add r3.z, r8.x, l(1.00000001e-10)
    let t284 = bitcast<f32>(r8i.x) + 1.0e-10;
    r3i.z = bitcast<i32>(t284);
    // 383: div r3.y, r3.y, r3.z
    let t285 = bitcast<f32>(r3i.y) / bitcast<f32>(r3i.z);
    r3i.y = bitcast<i32>(t285);
    // 384: mad r3.z, r3.y, l(5.00000000e-01), l(5.00000000e-01)
    let t286 = bitcast<f32>(r3i.y) * 0.5 + 0.5;
    r3i.z = bitcast<i32>(t286);
    // 385: add_sat r3.y, r3.y, r3.y
    let t287 = saturate(bitcast<f32>(r3i.y) + bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t287);
    // 386: mul r3.w, r8.x, l(5.00000000e+01)
    r3.w = bitcast<f32>(r8i.x) * 50.0;
    // 387: mad r5.w, r8.x, l(-4.00000006e-01), l(1.20000005e+00)
    r5.w = bitcast<f32>(r8i.x) * -0.4 + 1.2;
    // 388: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 389: mul r3.z, r3.w, r3.z
    let t288 = r3.w * bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t288);
    // 390: mul_sat r3.z, r5.w, r3.z
    let t289 = saturate(r5.w * bitcast<f32>(r3i.z));
    r3i.z = bitcast<i32>(t289);
    // 391: mad r8.xyz, r3.z, r8.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t290 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t290.x);
    r8i.y = bitcast<i32>(t290.y);
    r8i.z = bitcast<i32>(t290.z);
    // 392: mad r8.xyz, r8.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t291 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r8i.x = bitcast<i32>(t291.x);
    r8i.y = bitcast<i32>(t291.y);
    r8i.z = bitcast<i32>(t291.z);
    // 393: mad r3.yzw, r3.y, r8.xxyz, l(0.00000000e+00, 4.02771592e-01, 6.53496385e-01, 9.77401912e-01)
    let t292 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r3i.y = bitcast<i32>(t292.x);
    r3i.z = bitcast<i32>(t292.y);
    r3.w = t292.z;
    // 394: dp3 r5.w, r0.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(0.299, 0.587, 0.114));
    // 395: add r8.xyz, -r0.xzwx, r5.w
    let t293 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) + r5.www;
    r8i.x = bitcast<i32>(t293.x);
    r8i.y = bitcast<i32>(t293.y);
    r8i.z = bitcast<i32>(t293.z);
    // 396: mad r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r0.xzwx
    let t294 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r8i.x = bitcast<i32>(t294.x);
    r8i.y = bitcast<i32>(t294.y);
    r8i.z = bitcast<i32>(t294.z);
    // 397: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t295 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t295.x);
    r8i.y = bitcast<i32>(t295.y);
    r8i.z = bitcast<i32>(t295.z);
    // 398: add r9.xyz, r7.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t296 = vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r9i.x = bitcast<i32>(t296.x);
    r9i.y = bitcast<i32>(t296.y);
    r9i.z = bitcast<i32>(t296.z);
    // 399: dp3 r5.w, r9.xyzx, r9.xyzx
    r5.w = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    // 400: rsq r5.w, r5.w
    r5.w = inverseSqrt(r5.w);
    // 401: mul r9.xyz, r5.w, r9.xyzx
    let t297 = r5.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t297.x);
    r9i.y = bitcast<i32>(t297.y);
    r9i.z = bitcast<i32>(t297.z);
    // 402: dp3 r5.w, r9.xyzx, r1.xyzx
    r5.w = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 403: add r5.w, r5.w, l(1.00000000e+00)
    r5.w = r5.w + 1.0;
    // 404: mad_sat r9.y, r5.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t298 = saturate(r5.w * -0.5 + 1.0);
    r9i.y = bitcast<i32>(t298);
    // 405: mul r5.w, r9.y, l(5.00000000e-01)
    r5.w = bitcast<f32>(r9i.y) * 0.5;
    // 406: mad r8.xyz, r5.w, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t299 = r5.www * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t299.x);
    r8i.y = bitcast<i32>(t299.y);
    r8i.z = bitcast<i32>(t299.z);
    // 407: mul r0.xzw, r0.xxzw, r8.xxyz
    let t300 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r0i.x = bitcast<i32>(t300.x);
    r0i.z = bitcast<i32>(t300.y);
    r0i.w = bitcast<i32>(t300.z);
    // 408: mad r0.xzw, r0.xxzw, l(9.80000019e-01, 0.00000000e+00, 9.80000019e-01, 9.80000019e-01), l(9.99999978e-03, 0.00000000e+00, 9.99999978e-03, 9.99999978e-03)
    let t301 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r0i.x = bitcast<i32>(t301.x);
    r0i.z = bitcast<i32>(t301.y);
    r0i.w = bitcast<i32>(t301.z);
    // 409: add r5.w, r0.z, r0.x
    r5.w = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.x);
    // 410: add r5.w, r0.w, r5.w
    r5.w = bitcast<f32>(r0i.w) + r5.w;
    // 411: mad r8.xyz, r5.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t302 = r5.www * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t302.x);
    r8i.y = bitcast<i32>(t302.y);
    r8i.z = bitcast<i32>(t302.z);
    // 412: sample_c_lz_indexable(texture2d) r5.w, v3.xyxx, t14.x, s0, v3.z
    r5.w = ac_shadow;
    // 413: add r6.z, -cb2[27].x, l(1.00000000e+00)
    let t303 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r6i.z = bitcast<i32>(t303);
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
    let t304 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r6i.z = bitcast<i32>(t304);
    // 421: mul_sat r6.z, r6.z, l(1.00000000e+01)
    let t305 = saturate(bitcast<f32>(r6i.z) * 10.0);
    r6i.z = bitcast<i32>(t305);
    // 422: mad r6.w, r6.z, l(-2.00000000e+00), l(3.00000000e+00)
    let t306 = bitcast<f32>(r6i.z) * -2.0 + 3.0;
    r6i.w = bitcast<i32>(t306);
    // 423: mul r6.z, r6.z, r6.z
    let t307 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t307);
    // 424: mul r6.z, r6.z, r6.w
    let t308 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.w);
    r6i.z = bitcast<i32>(t308);
    // 425: min r6.z, r6.z, l(1.00000000e+00)
    let t309 = min(bitcast<f32>(r6i.z), 1.0);
    r6i.z = bitcast<i32>(t309);
    // 426: mad r5.xyz, r6.z, r5.xyzx, r7.xyzx
    let t310 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z));
    r5i.x = bitcast<i32>(t310.x);
    r5i.y = bitcast<i32>(t310.y);
    r5i.z = bitcast<i32>(t310.z);
    // 427: dp3 r5.x, r5.xyzx, r1.xyzx
    let t311 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r5i.x = bitcast<i32>(t311);
    // 428: max r5.z, cb3[21].w, l(1.00000005e-03)
    let t312 = max(m.ext[21].w, 0.001);
    r5i.z = bitcast<i32>(t312);
    // 429: min r5.z, r5.z, l(1.00000000e+00)
    let t313 = min(bitcast<f32>(r5i.z), 1.0);
    r5i.z = bitcast<i32>(t313);
    // 430: mul r6.z, r4.w, r5.z
    let t314 = r4.w * bitcast<f32>(r5i.z);
    r6i.z = bitcast<i32>(t314);
    // 431: mad_sat r4.w, -r4.w, r5.z, l(1.00000000e+00)
    r4.w = saturate((-r4.w) * bitcast<f32>(r5i.z) + 1.0);
    // 432: mul r5.z, r6.z, cb3[0].z
    let t315 = bitcast<f32>(r6i.z) * m.ext[0].z;
    r5i.z = bitcast<i32>(t315);
    // 433: mov_sat r5.yz, r5.xxzx
    let t316 = saturate(vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z)));
    r5i.y = bitcast<i32>(t316.x);
    r5i.z = bitcast<i32>(t316.y);
    // 434: add r5.z, -r5.z, l(1.00000000e+00)
    let t317 = (-bitcast<f32>(r5i.z)) + 1.0;
    r5i.z = bitcast<i32>(t317);
    // 435: mul r5.y, r5.z, r5.y
    let t318 = bitcast<f32>(r5i.z) * bitcast<f32>(r5i.y);
    r5i.y = bitcast<i32>(t318);
    // 436: mul r5.y, r5.y, l(9.52381015e-01)
    let t319 = bitcast<f32>(r5i.y) * 0.952381;
    r5i.y = bitcast<i32>(t319);
    // 437: sample_indexable(texture2d) r5.y, r5.y, t11.xyzw, s12
    let t320 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)), 0.0).y;
    r5i.y = bitcast<i32>(t320);
    // 438: add r6.w, -r5.y, l(1.00000000e+00)
    let t321 = (-bitcast<f32>(r5i.y)) + 1.0;
    r6i.w = bitcast<i32>(t321);
    // 439: mul_sat r5.w, r5.w, r6.w
    r5.w = saturate(r5.w * bitcast<f32>(r6i.w));
    // 440: mad r6.w, r5.w, l(6.99999988e-01), l(3.00000012e-01)
    let t322 = r5.w * 0.7 + 0.3;
    r6i.w = bitcast<i32>(t322);
    // 441: add r9.zw, r5.w, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t323 = r5.ww + vec2<f32>(-0.7, -0.3);
    r9i.z = bitcast<i32>(t323.x);
    r9i.w = bitcast<i32>(t323.y);
    // 442: mul_sat r9.zw, r9.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t324 = saturate(vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(-2.5000002, 2.5000002));
    r9i.z = bitcast<i32>(t324.x);
    r9i.w = bitcast<i32>(t324.y);
    // 443: max r5.w, cb0[7].y, cb0[7].x
    r5.w = max(ac_light_color().y, ac_light_color().x);
    // 444: max r5.w, r5.w, cb0[7].z
    r5.w = max(r5.w, ac_light_color().z);
    // 445: add r5.w, r5.w, l(1.00000001e-07)
    r5.w = r5.w + 1.0e-7;
    // 446: div r10.xyz, cb0[7].xyzx, r5.w
    let t325 = ac_light_color().xyz / r5.www;
    r10i.x = bitcast<i32>(t325.x);
    r10i.y = bitcast<i32>(t325.y);
    r10i.z = bitcast<i32>(t325.z);
    // 447: max r5.w, r5.w, l(0.00000000e+00)
    r5.w = max(r5.w, 0.0);
    // 448: max r11.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t326 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r11.x = t326.x;
    r11.y = t326.y;
    r11.z = t326.z;
    // 449: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t327 = min(r11.xyz, vec3<f32>(999.0, 999.0, 999.0));
    r11.x = t327.x;
    r11.y = t327.y;
    r11.z = t327.z;
    // 450: ge r7.w, r11.y, r11.z
    r7i.w = select(i32(0i), i32(-1i), r11.y >= r11.z);
    // 451: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 452: add r12.xy, -r11.zyzz, r11.yzyy
    let t328 = (-r11.zy) + r11.yz;
    r12i.x = bitcast<i32>(t328.x);
    r12.y = t328.y;
    // 453: mad r12.xy, r7.w, r12.xyxx, r11.zyzz
    let t329 = vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec2<f32>(bitcast<f32>(r12i.x), r12.y) + r11.zy;
    r12i.x = bitcast<i32>(t329.x);
    r12.y = t329.y;
    // 454: ge r7.w, r11.x, r12.x
    r7i.w = select(i32(0i), i32(-1i), r11.x >= bitcast<f32>(r12i.x));
    // 455: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 456: mov r12.z, r11.x
    r12i.z = bitcast<i32>(r11.x);
    // 457: add r13.xyz, -r12.xyzx, r12.zyxz
    let t330 = (-vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z))) + vec3<f32>(bitcast<f32>(r12i.z), r12.y, bitcast<f32>(r12i.x));
    r13.x = t330.x;
    r13.y = t330.y;
    r13.z = t330.z;
    // 458: mad r12.xyz, r7.w, r13.xyzx, r12.xyzx
    let t331 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r13.xyz + vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t331.x);
    r12.y = t331.y;
    r12i.z = bitcast<i32>(t331.z);
    // 459: min r7.w, r12.y, r12.z
    let t332 = min(r12.y, bitcast<f32>(r12i.z));
    r7i.w = bitcast<i32>(t332);
    // 460: add r7.w, -r7.w, r12.x
    let t333 = (-bitcast<f32>(r7i.w)) + bitcast<f32>(r12i.x);
    r7i.w = bitcast<i32>(t333);
    // 461: add r8.w, r12.x, l(1.00000001e-10)
    let t334 = bitcast<f32>(r12i.x) + 1.0e-10;
    r8i.w = bitcast<i32>(t334);
    // 462: div r7.w, r7.w, r8.w
    let t335 = bitcast<f32>(r7i.w) / bitcast<f32>(r8i.w);
    r7i.w = bitcast<i32>(t335);
    // 463: mad r8.w, r7.w, l(2.50000000e-01), l(1.00000000e+00)
    let t336 = bitcast<f32>(r7i.w) * 0.25 + 1.0;
    r8i.w = bitcast<i32>(t336);
    // 464: mov_sat r7.w, r7.w
    let t337 = saturate(bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t337);
    // 465: dp3 r11.w, r11.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r11.w = dot(r11.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 466: mad r11.w, r11.w, l(-3.00000012e-01), l(3.00000012e-01)
    r11.w = r11.w * -0.3 + 0.3;
    // 467: max r11.w, r5.w, r11.w
    r11.w = max(r5.w, r11.w);
    // 468: mul r11.xyz, r11.w, r11.xyzx
    let t338 = r11.www * r11.xyz;
    r11.x = t338.x;
    r11.y = t338.y;
    r11.z = t338.z;
    // 469: mul r11.xyz, r8.w, r11.xyzx
    let t339 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r11.xyz;
    r11.x = t339.x;
    r11.y = t339.y;
    r11.z = t339.z;
    // 470: log r12.xyz, r11.xyzx
    let t340 = log2(r11.xyz);
    r12i.x = bitcast<i32>(t340.x);
    r12.y = t340.y;
    r12i.z = bitcast<i32>(t340.z);
    // 471: mov_sat r11.xyz, r11.xyzx
    let t341 = saturate(r11.xyz);
    r11.x = t341.x;
    r11.y = t341.y;
    r11.z = t341.z;
    // 472: mul r13.xyz, r12.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t342 = vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13.x = t342.x;
    r13.y = t342.y;
    r13.z = t342.z;
    // 473: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t343 = max(vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r12i.x = bitcast<i32>(t343.x);
    r12.y = t343.y;
    r12i.z = bitcast<i32>(t343.z);
    // 474: min r12.xyz, r12.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t344 = min(vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r12i.x = bitcast<i32>(t344.x);
    r12.y = t344.y;
    r12i.z = bitcast<i32>(t344.z);
    // 475: add r12.xyz, r11.xyzx, r12.xyzx
    let t345 = r11.xyz + vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t345.x);
    r12.y = t345.y;
    r12i.z = bitcast<i32>(t345.z);
    // 476: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t346 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t346.x;
    r13.y = t346.y;
    r13.z = t346.z;
    // 477: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t347 = min(r13.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r13.x = t347.x;
    r13.y = t347.y;
    r13.z = t347.z;
    // 478: add r11.xyz, r11.xyzx, r13.xyzx
    let t348 = r11.xyz + r13.xyz;
    r11.x = t348.x;
    r11.y = t348.y;
    r11.z = t348.z;
    // 479: dp3 r8.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t349 = dot(r11.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.w = bitcast<i32>(t349);
    // 480: mad r8.w, r8.w, l(8.00000012e-01), l(2.00000003e-01)
    let t350 = bitcast<f32>(r8i.w) * 0.8 + 0.2;
    r8i.w = bitcast<i32>(t350);
    // 481: mul r6.w, r6.w, r8.w
    let t351 = bitcast<f32>(r6i.w) * bitcast<f32>(r8i.w);
    r6i.w = bitcast<i32>(t351);
    // 482: min r13.xy, r6.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t352 = min(vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), vec2<f32>(1.0, 10.0));
    r13.x = t352.x;
    r13.y = t352.y;
    // 483: add r6.w, r13.y, l(-1.00000000e+00)
    let t353 = r13.y + -1.0;
    r6i.w = bitcast<i32>(t353);
    // 484: mul r6.w, r6.w, l(1.11111112e-01)
    let t354 = bitcast<f32>(r6i.w) * 0.11111111;
    r6i.w = bitcast<i32>(t354);
    // 485: max r6.w, r6.w, l(0.00000000e+00)
    let t355 = max(bitcast<f32>(r6i.w), 0.0);
    r6i.w = bitcast<i32>(t355);
    // 486: mad r14.xyzw, r13.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r14 = r13.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 487: add r13.yzw, -r14.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t356 = (-r14.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13.y = t356.x;
    r13.z = t356.y;
    r13.w = t356.z;
    // 488: mad r13.yzw, r6.w, r13.yyzw, r14.xxyz
    let t357 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r13.yzw + r14.xyz;
    r13.y = t357.x;
    r13.z = t357.y;
    r13.w = t357.z;
    // 489: add r13.yzw, r8.y, r13.yyzw
    let t358 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r13.yzw;
    r13.y = t358.x;
    r13.z = t358.y;
    r13.w = t358.z;
    // 490: max r13.yzw, r13.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t359 = max(r13.yzw, vec3<f32>(0.0, 0.0, 0.0));
    r13.y = t359.x;
    r13.z = t359.y;
    r13.w = t359.z;
    // 491: add r3.yzw, r3.yyzw, -r13.yyzw
    let t360 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) + (-r13.yzw);
    r3i.y = bitcast<i32>(t360.x);
    r3i.z = bitcast<i32>(t360.y);
    r3.w = t360.z;
    // 492: add r6.w, r5.x, r14.w
    let t361 = bitcast<f32>(r5i.x) + r14.w;
    r6i.w = bitcast<i32>(t361);
    // 493: add r8.y, r14.w, r14.w
    let t362 = r14.w + r14.w;
    r8i.y = bitcast<i32>(t362);
    // 494: mad r14.xy, r13.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t363 = r13.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r14.x = t363.x;
    r14.y = t363.y;
    // 495: add r8.w, -r14.x, l(1.00000000e+00)
    let t364 = (-r14.x) + 1.0;
    r8i.w = bitcast<i32>(t364);
    // 496: mul r6.w, r6.w, r8.w
    let t365 = bitcast<f32>(r6i.w) * bitcast<f32>(r8i.w);
    r6i.w = bitcast<i32>(t365);
    // 497: div r6.w, r6.w, r8.y
    let t366 = bitcast<f32>(r6i.w) / bitcast<f32>(r8i.y);
    r6i.w = bitcast<i32>(t366);
    // 498: add_sat r6.w, r6.w, r14.x
    let t367 = saturate(bitcast<f32>(r6i.w) + r14.x);
    r6i.w = bitcast<i32>(t367);
    // 499: min r6.w, r13.x, r6.w
    let t368 = min(r13.x, bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t368);
    // 500: mad r3.yzw, r6.w, r3.yyzw, r13.yyzw
    let t369 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) + r13.yzw;
    r3i.y = bitcast<i32>(t369.x);
    r3i.z = bitcast<i32>(t369.y);
    r3.w = t369.z;
    // 501: dp3 r6.w, r3.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t370 = dot(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w), vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t370);
    // 502: add r14.xzw, -r3.yyzw, r6.w
    let t371 = (-vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w)) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r14.x = t371.x;
    r14.z = t371.y;
    r14.w = t371.z;
    // 503: dp2 r6.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t372 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.z)));
    r6i.w = bitcast<i32>(t372);
    // 504: mul_sat r8.yw, cb3[15].xxxy, l(0.00000000e+00, 8.99999976e-01, 0.00000000e+00, 1.00001001e+00)
    let t373 = saturate(m.ext[15].xy * vec2<f32>(0.9, 1.00001));
    r8i.y = bitcast<i32>(t373.x);
    r8i.w = bitcast<i32>(t373.y);
    // 505: mul r15.xy, r8.y, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t374 = vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * vec2<f32>(-0.6, 0.8);
    r15.x = t374.x;
    r15.y = t374.y;
    // 506: mad r11.w, r6.z, l(-5.00000000e-01), r15.x
    r11.w = bitcast<f32>(r6i.z) * -0.5 + r15.x;
    // 507: add r6.w, r6.w, r11.w
    let t375 = bitcast<f32>(r6i.w) + r11.w;
    r6i.w = bitcast<i32>(t375);
    // 508: add r6.w, r6.w, l(3.00000012e-01)
    let t376 = bitcast<f32>(r6i.w) + 0.3;
    r6i.w = bitcast<i32>(t376);
    // 509: mad r3.yzw, r6.w, r14.xxzw, r3.yyzw
    let t377 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r14.xzw + vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r3i.y = bitcast<i32>(t377.x);
    r3i.z = bitcast<i32>(t377.y);
    r3.w = t377.z;
    // 510: mad r3.yzw, r3.yyzw, l(0.00000000e+00, 8.00000012e-01, 8.00000012e-01, 8.00000012e-01), l(0.00000000e+00, 1.99999988e-01, 1.99999988e-01, 1.99999988e-01)
    let t378 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r3i.y = bitcast<i32>(t378.x);
    r3i.z = bitcast<i32>(t378.y);
    r3.w = t378.z;
    // 511: mul r6.w, r1.y, r1.y
    let t379 = r1.y * r1.y;
    r6i.w = bitcast<i32>(t379);
    // 512: mad r6.w, r1.x, r1.x, -r6.w
    let t380 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.x) + (-bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t380);
    // 513: mul r16.xyzw, r1.yzzx, r1.xyzz
    r16 = vec4<f32>(r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.x)) * vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.z));
    // 514: dp4 r17.x, cb1[28].xyzw, r16.xyzw
    r17.x = dot(ac_sh(3).xyzw, r16.xyzw);
    // 515: dp4 r17.y, cb1[29].xyzw, r16.xyzw
    r17.y = dot(ac_sh(4).xyzw, r16.xyzw);
    // 516: dp4 r17.z, cb1[30].xyzw, r16.xyzw
    r17.z = dot(ac_sh(5).xyzw, r16.xyzw);
    // 517: mad r14.xzw, cb1[31].xxyz, r6.w, r17.xxyz
    let t381 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + r17.xyz;
    r14.x = t381.x;
    r14.z = t381.y;
    r14.w = t381.z;
    // 518: mov r1.w, l(1.00000000e+00)
    r1i.w = bitcast<i32>(1.0);
    // 519: dp4 r16.x, cb1[25].xyzw, r1.xyzw
    r16.x = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    // 520: dp4 r16.y, cb1[26].xyzw, r1.xyzw
    r16.y = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    // 521: dp4 r16.z, cb1[27].xyzw, r1.xyzw
    r16.z = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    // 522: add r14.xzw, r14.xxzw, r16.xxyz
    let t382 = r14.xzw + r16.xyz;
    r14.x = t382.x;
    r14.z = t382.y;
    r14.w = t382.z;
    // 523: max r14.xzw, r14.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t383 = max(r14.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t383.x;
    r14.z = t383.y;
    r14.w = t383.z;
    // 524: dp3 r1.w, r14.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t384 = dot(r14.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t384);
    // 525: add r15.xzw, -r14.xxzw, r1.w
    let t385 = (-r14.xzw) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t385.x;
    r15.z = t385.y;
    r15.w = t385.z;
    // 526: mad_sat r14.xzw, r15.xxzw, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r14.xxzw
    let t386 = saturate(r15.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r14.xzw);
    r14.x = t386.x;
    r14.z = t386.y;
    r14.w = t386.z;
    // 527: mad r1.w, -r6.z, cb3[0].z, l(1.00000000e+00)
    let t387 = (-bitcast<f32>(r6i.z)) * m.ext[0].z + 1.0;
    r1i.w = bitcast<i32>(t387);
    // 528: max r1.w, r1.w, l(7.50000000e-01)
    let t388 = max(bitcast<f32>(r1i.w), 0.75);
    r1i.w = bitcast<i32>(t388);
    // 529: min r1.w, r1.w, l(1.00000000e+00)
    let t389 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t389);
    // 530: mad r14.xzw, r14.xxzw, r1.w, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t390 = r14.xzw * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r14.x = t390.x;
    r14.z = t390.y;
    r14.w = t390.z;
    // 531: max r1.w, r12.y, r12.x
    let t391 = max(r12.y, bitcast<f32>(r12i.x));
    r1i.w = bitcast<i32>(t391);
    // 532: max r1.w, r12.z, r1.w
    let t392 = max(bitcast<f32>(r12i.z), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t392);
    // 533: min r1.w, r1.w, l(2.09999990e+00)
    let t393 = min(bitcast<f32>(r1i.w), 2.1);
    r1i.w = bitcast<i32>(t393);
    // 534: add r1.w, r1.w, l(-1.00000000e+00)
    let t394 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t394);
    // 535: mad r1.w, r1.w, l(4.54545438e-01), l(5.00000000e-01)
    let t395 = bitcast<f32>(r1i.w) * 0.45454544 + 0.5;
    r1i.w = bitcast<i32>(t395);
    // 536: max r1.w, r1.w, l(5.00000000e-01)
    let t396 = max(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t396);
    // 537: mad r12.xyz, r1.w, r14.xzwx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t397 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xzw + vec3<f32>(1.0, 1.0, 1.0);
    r12i.x = bitcast<i32>(t397.x);
    r12.y = t397.y;
    r12i.z = bitcast<i32>(t397.z);
    // 538: mad r14.xzw, r6.z, l(-1.00000001e-01, 0.00000000e+00, -1.00000024e-01, -9.99999940e-02), l(1.00000001e-01, 0.00000000e+00, 1.00000000e+00, 5.00000000e-01)
    let t398 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(-0.1, -0.100000024, -0.099999994) + vec3<f32>(0.1, 1.0, 0.5);
    r14.x = t398.x;
    r14.z = t398.y;
    r14.w = t398.z;
    // 539: add r1.w, -r14.x, r14.z
    let t399 = (-r14.x) + r14.z;
    r1i.w = bitcast<i32>(t399);
    // 540: mad r15.xzw, r12.xxyz, r1.w, r14.x
    let t400 = vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r14.xxx;
    r15.x = t400.x;
    r15.z = t400.y;
    r15.w = t400.z;
    // 541: add r16.xyz, -r3.yzwy, r15.xzwx
    let t401 = (-vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w)) + r15.xzw;
    r16.x = t401.x;
    r16.y = t401.y;
    r16.z = t401.z;
    // 542: mov_sat r15.xzw, r15.xxzw
    let t402 = saturate(r15.xzw);
    r15.x = t402.x;
    r15.z = t402.y;
    r15.w = t402.z;
    // 543: mul r17.xyz, r5.w, r10.xyzx
    let t403 = r5.www * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r17.x = t403.x;
    r17.y = t403.y;
    r17.z = t403.z;
    // 544: max r1.w, r17.y, r17.x
    let t404 = max(r17.y, r17.x);
    r1i.w = bitcast<i32>(t404);
    // 545: max r1.w, r17.z, r1.w
    let t405 = max(r17.z, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t405);
    // 546: mul r1.w, r1.w, r5.w
    let t406 = bitcast<f32>(r1i.w) * r5.w;
    r1i.w = bitcast<i32>(t406);
    // 547: max r1.w, r1.w, l(0.00000000e+00)
    let t407 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t407);
    // 548: min r1.w, r1.w, l(2.00000000e+00)
    let t408 = min(bitcast<f32>(r1i.w), 2.0);
    r1i.w = bitcast<i32>(t408);
    // 549: add r1.w, r1.w, l(-1.00000000e+00)
    let t409 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t409);
    // 550: mad r1.w, r1.w, l(2.50000000e-01), l(5.00000000e-01)
    let t410 = bitcast<f32>(r1i.w) * 0.25 + 0.5;
    r1i.w = bitcast<i32>(t410);
    // 551: mad r3.yzw, r1.w, r16.xxyz, r3.yyzw
    let t411 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r16.xyz + vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r3i.y = bitcast<i32>(t411.x);
    r3i.z = bitcast<i32>(t411.y);
    r3.w = t411.z;
    // 552: mul r1.w, r3.x, r3.x
    let t412 = bitcast<f32>(r3i.x) * bitcast<f32>(r3i.x);
    r1i.w = bitcast<i32>(t412);
    // 553: mul r1.w, r1.w, r3.x
    let t413 = bitcast<f32>(r1i.w) * bitcast<f32>(r3i.x);
    r1i.w = bitcast<i32>(t413);
    // 554: mul r1.w, r1.w, l(2.50000000e-01)
    let t414 = bitcast<f32>(r1i.w) * 0.25;
    r1i.w = bitcast<i32>(t414);
    // 555: min r9.x, r1.w, l(1.00000000e+00)
    let t415 = min(bitcast<f32>(r1i.w), 1.0);
    r9i.x = bitcast<i32>(t415);
    // 556: movc r1.w, v12.x, l(1.00000000e+00), l(2.50000000e-01)
    r1i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 557: mul r9.xy, r1.w, r9.xyxx
    let t416 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r9i.x = bitcast<i32>(t416.x);
    r9i.y = bitcast<i32>(t416.y);
    // 558: mad r1.w, r8.y, l(6.70000017e-01), l(3.30000013e-01)
    let t417 = bitcast<f32>(r8i.y) * 0.67 + 0.33;
    r1i.w = bitcast<i32>(t417);
    // 559: mul r14.xz, r9.xxyx, r1.w
    let t418 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) * vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r14.x = t418.x;
    r14.z = t418.y;
    // 560: mad r9.xy, -r1.w, r9.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t419 = (-vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w))) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(1.0, 1.0);
    r9i.x = bitcast<i32>(t419.x);
    r9i.y = bitcast<i32>(t419.y);
    // 561: mad r16.xyz, r3.yzwy, r14.z, r9.y
    let t420 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) * r14.zzz + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.y), bitcast<f32>(r9i.y));
    r16.x = t420.x;
    r16.y = t420.y;
    r16.z = t420.z;
    // 562: mad r17.xyz, r13.yzwy, r14.x, r9.x
    let t421 = r13.yzw * r14.xxx + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x));
    r17.x = t421.x;
    r17.y = t421.y;
    r17.z = t421.z;
    // 563: mul r16.xyz, r16.xyzx, r17.xyzx
    let t422 = r16.xyz * r17.xyz;
    r16.x = t422.x;
    r16.y = t422.y;
    r16.z = t422.z;
    // 564: add r1.w, -r14.w, l(1.00000000e+00)
    let t423 = (-r14.w) + 1.0;
    r1i.w = bitcast<i32>(t423);
    // 565: mad r12.xyz, r12.xyzx, r1.w, r14.w
    let t424 = vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r14.www;
    r12i.x = bitcast<i32>(t424.x);
    r12.y = t424.y;
    r12i.z = bitcast<i32>(t424.z);
    // 566: dp3 r1.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t425 = dot(vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t425);
    // 567: add r14.xzw, -r12.xxyz, r1.w
    let t426 = (-vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r14.x = t426.x;
    r14.z = t426.y;
    r14.w = t426.z;
    // 568: mad r1.w, r6.z, l(-2.50000000e-01), l(-2.50000000e-01)
    let t427 = bitcast<f32>(r6i.z) * -0.25 + -0.25;
    r1i.w = bitcast<i32>(t427);
    // 569: mad_sat r12.xyz, r1.w, r14.xzwx, r12.xyzx
    let t428 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xzw + vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)));
    r12i.x = bitcast<i32>(t428.x);
    r12.y = t428.y;
    r12i.z = bitcast<i32>(t428.z);
    // 570: mad r1.w, r5.x, l(8.00000012e-01), r1.y
    let t429 = bitcast<f32>(r5i.x) * 0.8 + r1.y;
    r1i.w = bitcast<i32>(t429);
    // 571: mad r1.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t430 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t430.x);
    r1.y = t430.y;
    r1i.z = bitcast<i32>(t430.z);
    // 572: add r9.xy, r5.x, l(5.00000000e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t431 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) + vec2<f32>(0.5, 1.0);
    r9i.x = bitcast<i32>(t431.x);
    r9i.y = bitcast<i32>(t431.y);
    // 573: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    let t432 = saturate(bitcast<f32>(r1i.w) * 0.5 + 0.3);
    r1i.w = bitcast<i32>(t432);
    // 574: mul r1.w, r5.z, r1.w
    let t433 = bitcast<f32>(r5i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t433);
    // 575: sample_indexable(texture2d) r1.w, r1.w, t11.xywz, s12
    let t434 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), 0.0).z;
    r1i.w = bitcast<i32>(t434);
    // 576: mul r1.w, r1.w, cb3[0].y
    let t435 = bitcast<f32>(r1i.w) * m.ext[0].y;
    r1i.w = bitcast<i32>(t435);
    // 577: mul r3.x, r5.y, cb3[0].x
    let t436 = bitcast<f32>(r5i.y) * m.ext[0].x;
    r3i.x = bitcast<i32>(t436);
    // 578: max r1.w, r1.w, r3.x
    let t437 = max(bitcast<f32>(r1i.w), bitcast<f32>(r3i.x));
    r1i.w = bitcast<i32>(t437);
    // 579: max r3.x, r6.z, l(0.00000000e+00)
    let t438 = max(bitcast<f32>(r6i.z), 0.0);
    r3i.x = bitcast<i32>(t438);
    // 580: mul_sat r5.x, r6.z, cb3[16].x
    let t439 = saturate(bitcast<f32>(r6i.z) * m.ext[16].x);
    r5i.x = bitcast<i32>(t439);
    // 581: mul_sat r3.x, r3.x, cb3[0].w
    let t440 = saturate(bitcast<f32>(r3i.x) * m.ext[0].w);
    r3i.x = bitcast<i32>(t440);
    // 582: max r1.w, r1.w, r3.x
    let t441 = max(bitcast<f32>(r1i.w), bitcast<f32>(r3i.x));
    r1i.w = bitcast<i32>(t441);
    // 583: max r1.w, r5.x, r1.w
    let t442 = max(bitcast<f32>(r5i.x), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t442);
    // 584: mad r3.x, r5.x, l(-6.99999988e-01), l(1.00000000e+00)
    let t443 = bitcast<f32>(r5i.x) * -0.7 + 1.0;
    r3i.x = bitcast<i32>(t443);
    // 585: mad r5.xz, r9.zzwz, l(-2.00000000e+00, 0.00000000e+00, -2.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 0.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t444 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r5i.x = bitcast<i32>(t444.x);
    r5i.z = bitcast<i32>(t444.y);
    // 586: mul r6.zw, r9.zzzw, r9.zzzw
    let t445 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r6i.z = bitcast<i32>(t445.x);
    r6i.w = bitcast<i32>(t445.y);
    // 587: mul r5.xz, r5.xxzx, r6.zzwz
    let t446 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z)) * vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w));
    r5i.x = bitcast<i32>(t446.x);
    r5i.z = bitcast<i32>(t446.y);
    // 588: min r5.xz, r5.xxzx, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t447 = min(vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z)), vec2<f32>(1.0, 1.0));
    r5i.x = bitcast<i32>(t447.x);
    r5i.z = bitcast<i32>(t447.y);
    // 589: add r6.z, r1.w, r5.x
    let t448 = bitcast<f32>(r1i.w) + bitcast<f32>(r5i.x);
    r6i.z = bitcast<i32>(t448);
    // 590: min r1.w, r1.w, l(1.00000000e+00)
    let t449 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t449);
    // 591: min r6.z, r6.z, l(1.00000000e+00)
    let t450 = min(bitcast<f32>(r6i.z), 1.0);
    r6i.z = bitcast<i32>(t450);
    // 592: mul r6.w, r13.x, r6.z
    let t451 = r13.x * bitcast<f32>(r6i.z);
    r6i.w = bitcast<i32>(t451);
    // 593: mad r6.z, r15.y, -r6.z, l(1.00000000e+00)
    let t452 = r15.y * (-bitcast<f32>(r6i.z)) + 1.0;
    r6i.z = bitcast<i32>(t452);
    // 594: min r3.x, r3.x, r6.z
    let t453 = min(bitcast<f32>(r3i.x), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t453);
    // 595: mul r3.x, r13.x, r3.x
    let t454 = r13.x * bitcast<f32>(r3i.x);
    r3i.x = bitcast<i32>(t454);
    // 596: mul r6.z, r8.y, r6.w
    let t455 = bitcast<f32>(r8i.y) * bitcast<f32>(r6i.w);
    r6i.z = bitcast<i32>(t455);
    // 597: mul r6.w, r6.z, l(7.50000000e-01)
    let t456 = bitcast<f32>(r6i.z) * 0.75;
    r6i.w = bitcast<i32>(t456);
    // 598: mad r6.z, -r6.z, l(7.50000000e-01), l(1.00000000e+00)
    let t457 = (-bitcast<f32>(r6i.z)) * 0.75 + 1.0;
    r6i.z = bitcast<i32>(t457);
    // 599: mad r12.xyz, r12.xyzx, r6.w, r6.z
    let t458 = vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z));
    r12i.x = bitcast<i32>(t458.x);
    r12.y = t458.y;
    r12i.z = bitcast<i32>(t458.z);
    // 600: mul r12.xyz, r12.xyzx, r16.xyzx
    let t459 = vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)) * r16.xyz;
    r12i.x = bitcast<i32>(t459.x);
    r12.y = t459.y;
    r12i.z = bitcast<i32>(t459.z);
    // 601: add r14.xzw, -r3.yyzw, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t460 = (-vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r14.x = t460.x;
    r14.z = t460.y;
    r14.w = t460.z;
    // 602: mad r3.xyz, r3.x, r14.xzwx, r3.yzwy
    let t461 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * r14.xzw + vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r3i.x = bitcast<i32>(t461.x);
    r3i.y = bitcast<i32>(t461.y);
    r3i.z = bitcast<i32>(t461.z);
    // 603: mul r3.xyz, r3.xyzx, r12.xyzx
    let t462 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z));
    r3i.x = bitcast<i32>(t462.x);
    r3i.y = bitcast<i32>(t462.y);
    r3i.z = bitcast<i32>(t462.z);
    // 604: dp3 r3.w, r1.xyzx, r1.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 605: max r3.w, r3.w, l(1.17549435e-38)
    r3.w = max(r3.w, 1.1754944e-38);
    // 606: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 607: mul r1.xyz, r1.xyzx, r3.w
    let t463 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * r3.www;
    r1i.x = bitcast<i32>(t463.x);
    r1.y = t463.y;
    r1i.z = bitcast<i32>(t463.z);
    // 608: dp3 r1.x, r4.xyzx, r1.xyzx
    let t464 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t464);
    // 609: mad r4.xyz, r4.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t465 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r4i.x = bitcast<i32>(t465.x);
    r4i.y = bitcast<i32>(t465.y);
    r4i.z = bitcast<i32>(t465.z);
    // 610: max r4.xyz, r4.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t466 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r4i.x = bitcast<i32>(t466.x);
    r4i.y = bitcast<i32>(t466.y);
    r4i.z = bitcast<i32>(t466.z);
    // 611: min r4.xyz, r4.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t467 = min(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r4i.x = bitcast<i32>(t467.x);
    r4i.y = bitcast<i32>(t467.y);
    r4i.z = bitcast<i32>(t467.z);
    // 612: add r4.xyz, r4.xyzx, r7.xyzx
    let t468 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z));
    r4i.x = bitcast<i32>(t468.x);
    r4i.y = bitcast<i32>(t468.y);
    r4i.z = bitcast<i32>(t468.z);
    // 613: add r1.x, r1.x, l(3.00000000e+00)
    let t469 = bitcast<f32>(r1i.x) + 3.0;
    r1i.x = bitcast<i32>(t469);
    // 614: mul_sat r1.x, r1.x, l(2.50000000e-01)
    let t470 = saturate(bitcast<f32>(r1i.x) * 0.25);
    r1i.x = bitcast<i32>(t470);
    // 615: mad r1.xyz, r11.xyzx, r1.x, -r13.yzwy
    let t471 = r11.xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + (-r13.yzw);
    r1i.x = bitcast<i32>(t471.x);
    r1.y = t471.y;
    r1i.z = bitcast<i32>(t471.z);
    // 616: mad r1.xyz, r13.x, r1.xyzx, r13.yzwy
    let t472 = r13.xxx * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + r13.yzw;
    r1i.x = bitcast<i32>(t472.x);
    r1.y = t472.y;
    r1i.z = bitcast<i32>(t472.z);
    // 617: mov_sat r12.xyz, r1.xyzx
    let t473 = saturate(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r12i.x = bitcast<i32>(t473.x);
    r12.y = t473.y;
    r12i.z = bitcast<i32>(t473.z);
    // 618: add r1.xyz, r1.xyzx, -r12.xyzx
    let t474 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)));
    r1i.x = bitcast<i32>(t474.x);
    r1.y = t474.y;
    r1i.z = bitcast<i32>(t474.z);
    // 619: mad r1.xyz, r5.z, r1.xyzx, r12.xyzx
    let t475 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z));
    r1i.x = bitcast<i32>(t475.x);
    r1.y = t475.y;
    r1i.z = bitcast<i32>(t475.z);
    // 620: mad r1.xyz, r15.xzwx, r14.y, r1.xyzx
    let t476 = r15.xzw * r14.yyy + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t476.x);
    r1.y = t476.y;
    r1i.z = bitcast<i32>(t476.z);
    // 621: add r14.xyz, -r12.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t477 = (-vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z))) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r14.x = t477.x;
    r14.y = t477.y;
    r14.z = t477.z;
    // 622: mad_sat r14.xyz, r0.y, r14.xyzx, r12.xyzx
    let t478 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r14.xyz + vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)));
    r14.x = t478.x;
    r14.y = t478.y;
    r14.z = t478.z;
    // 623: dp3 r0.y, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t479 = dot(r14.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.y = bitcast<i32>(t479);
    // 624: add r16.xyz, -r14.xyzx, r0.y
    let t480 = (-r14.xyz) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r16.x = t480.x;
    r16.y = t480.y;
    r16.z = t480.z;
    // 625: min r0.y, r5.w, l(1.00000000e+00)
    let t481 = min(r5.w, 1.0);
    r0i.y = bitcast<i32>(t481);
    // 626: add r3.w, r5.w, l(-1.00000000e+00)
    r3.w = r5.w + -1.0;
    // 627: mad r14.xyz, r0.y, r16.xyzx, r14.xyzx
    let t482 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r16.xyz + r14.xyz;
    r14.x = t482.x;
    r14.y = t482.y;
    r14.z = t482.z;
    // 628: add r14.xyz, r14.xyzx, r15.xzwx
    let t483 = r14.xyz + r15.xzw;
    r14.x = t483.x;
    r14.y = t483.y;
    r14.z = t483.z;
    // 629: max r0.y, r11.y, r11.x
    let t484 = max(r11.y, r11.x);
    r0i.y = bitcast<i32>(t484);
    // 630: max r0.y, r11.z, r0.y
    let t485 = max(r11.z, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t485);
    // 631: min r6.zw, r0.y, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+01, 7.00000000e+00)
    let t486 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), vec2<f32>(10.0, 7.0));
    r6i.z = bitcast<i32>(t486.x);
    r6i.w = bitcast<i32>(t486.y);
    // 632: add r0.y, r7.w, r6.w
    let t487 = bitcast<f32>(r7i.w) + bitcast<f32>(r6i.w);
    r0i.y = bitcast<i32>(t487);
    // 633: add r5.w, r6.z, l(-1.00000000e+00)
    r5.w = bitcast<f32>(r6i.z) + -1.0;
    // 634: mul r6.z, r7.w, r13.x
    let t488 = bitcast<f32>(r7i.w) * r13.x;
    r6i.z = bitcast<i32>(t488);
    // 635: add r6.w, -r13.x, l(1.00000000e+00)
    let t489 = (-r13.x) + 1.0;
    r6i.w = bitcast<i32>(t489);
    // 636: dp2 r7.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t490 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.z)));
    r7i.w = bitcast<i32>(t490);
    // 637: dp3 r9.z, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t491 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r9i.z = bitcast<i32>(t491);
    // 638: mul_sat r6.z, r6.z, r9.z
    let t492 = saturate(bitcast<f32>(r6i.z) * bitcast<f32>(r9i.z));
    r6i.z = bitcast<i32>(t492);
    // 639: add r0.y, r0.y, r7.w
    let t493 = bitcast<f32>(r0i.y) + bitcast<f32>(r7i.w);
    r0i.y = bitcast<i32>(t493);
    // 640: add r0.y, r0.y, l(-8.00000012e-01)
    let t494 = bitcast<f32>(r0i.y) + -0.8;
    r0i.y = bitcast<i32>(t494);
    // 641: mad r0.y, r0.y, l(-1.61290333e-01), l(1.00000000e+00)
    let t495 = bitcast<f32>(r0i.y) * -0.16129033 + 1.0;
    r0i.y = bitcast<i32>(t495);
    // 642: max r0.y, r0.y, l(3.30000013e-01)
    let t496 = max(bitcast<f32>(r0i.y), 0.33);
    r0i.y = bitcast<i32>(t496);
    // 643: min r0.y, r0.y, l(1.00000000e+00)
    let t497 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t497);
    // 644: mul_sat r10.xyz, r0.y, r14.xyzx
    let t498 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r14.xyz);
    r10i.x = bitcast<i32>(t498.x);
    r10i.y = bitcast<i32>(t498.y);
    r10i.z = bitcast<i32>(t498.z);
    // 645: add r11.xyz, -r10.xyzx, r13.yzwy
    let t499 = (-vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))) + r13.yzw;
    r11.x = t499.x;
    r11.y = t499.y;
    r11.z = t499.z;
    // 646: mad r11.xyw, r6.z, r11.yzyx, r10.yzyx
    let t500 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r11.yzx + vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.x));
    r11.x = t500.x;
    r11.y = t500.y;
    r11.w = t500.z;
    // 647: ge r0.y, r11.x, r11.y
    r0i.y = select(i32(0i), i32(-1i), r11.x >= r11.y);
    // 648: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 649: mov r13.xy, r11.yxyy
    let t501 = r11.yx;
    r13.x = t501.x;
    r13.y = t501.y;
    // 650: add r14.xy, r11.xyxx, -r13.xyxx
    let t502 = r11.xy + (-r13.xy);
    r14.x = t502.x;
    r14.y = t502.y;
    // 651: mov r13.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t503 = vec2<f32>(-1.0, 0.6666667);
    r13.z = t503.x;
    r13.w = t503.y;
    // 652: mov r14.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t504 = vec2<f32>(1.0, -1.0);
    r14.z = t504.x;
    r14.w = t504.y;
    // 653: mad r13.xyzw, r0.y, r14.xyzw, r13.xyzw
    r13 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r14.xyzw + r13.xyzw;
    // 654: ge r0.y, r11.w, r13.x
    r0i.y = select(i32(0i), i32(-1i), r11.w >= r13.x);
    // 655: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 656: mov r11.xyz, r13.xywx
    let t505 = r13.xyw;
    r11.x = t505.x;
    r11.y = t505.y;
    r11.z = t505.z;
    // 657: mov r13.xyw, r11.wywx
    let t506 = r11.wyx;
    r13.x = t506.x;
    r13.y = t506.y;
    r13.w = t506.z;
    // 658: add r13.xyzw, -r11.xyzw, r13.xyzw
    r13 = (-r11.xyzw) + r13.xyzw;
    // 659: mad r11.xyzw, r0.y, r13.xyzw, r11.xyzw
    r11 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r13.xyzw + r11.xyzw;
    // 660: min r0.y, r11.y, r11.w
    let t507 = min(r11.y, r11.w);
    r0i.y = bitcast<i32>(t507);
    // 661: add r0.y, -r0.y, r11.x
    let t508 = (-bitcast<f32>(r0i.y)) + r11.x;
    r0i.y = bitcast<i32>(t508);
    // 662: mad r6.z, r0.y, l(6.00000000e+00), l(1.00000001e-10)
    let t509 = bitcast<f32>(r0i.y) * 6.0 + 1.0e-10;
    r6i.z = bitcast<i32>(t509);
    // 663: add r7.w, -r11.y, r11.w
    let t510 = (-r11.y) + r11.w;
    r7i.w = bitcast<i32>(t510);
    // 664: div r6.z, r7.w, r6.z
    let t511 = bitcast<f32>(r7i.w) / bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t511);
    // 665: add r6.z, r6.z, r11.z
    let t512 = bitcast<f32>(r6i.z) + r11.z;
    r6i.z = bitcast<i32>(t512);
    // 666: add r10.xyz, |r6.z|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t513 = abs(vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10i.x = bitcast<i32>(t513.x);
    r10i.y = bitcast<i32>(t513.y);
    r10i.z = bitcast<i32>(t513.z);
    // 667: frc r10.xyz, r10.xyzx
    let t514 = fract(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r10i.x = bitcast<i32>(t514.x);
    r10i.y = bitcast<i32>(t514.y);
    r10i.z = bitcast<i32>(t514.z);
    // 668: mad r10.xyz, r10.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t515 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10i.x = bitcast<i32>(t515.x);
    r10i.y = bitcast<i32>(t515.y);
    r10i.z = bitcast<i32>(t515.z);
    // 669: add_sat r10.xyz, |r10.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t516 = saturate(abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r10i.x = bitcast<i32>(t516.x);
    r10i.y = bitcast<i32>(t516.y);
    r10i.z = bitcast<i32>(t516.z);
    // 670: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t517 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r10i.x = bitcast<i32>(t517.x);
    r10i.y = bitcast<i32>(t517.y);
    r10i.z = bitcast<i32>(t517.z);
    // 671: add r6.z, r11.x, l(1.00000001e-10)
    let t518 = r11.x + 1.0e-10;
    r6i.z = bitcast<i32>(t518);
    // 672: div r0.y, r0.y, r6.z
    let t519 = bitcast<f32>(r0i.y) / bitcast<f32>(r6i.z);
    r0i.y = bitcast<i32>(t519);
    // 673: mad r10.xyz, r0.y, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t520 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r10i.x = bitcast<i32>(t520.x);
    r10i.y = bitcast<i32>(t520.y);
    r10i.z = bitcast<i32>(t520.z);
    // 674: ge r0.y, r1.y, r1.z
    r0i.y = select(i32(0i), i32(-1i), r1.y >= bitcast<f32>(r1i.z));
    // 675: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 676: add r6.z, -r1.z, r1.y
    let t521 = (-bitcast<f32>(r1i.z)) + r1.y;
    r6i.z = bitcast<i32>(t521);
    // 677: mad r0.y, r0.y, r6.z, r1.z
    let t522 = bitcast<f32>(r0i.y) * bitcast<f32>(r6i.z) + bitcast<f32>(r1i.z);
    r0i.y = bitcast<i32>(t522);
    // 678: ge r6.z, r1.x, r0.y
    r6i.z = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r0i.y));
    // 679: and r6.z, r6.z, l(1065353216)
    r6i.z = r6i.z & 1065353216i;
    // 680: add r7.w, -r0.y, r1.x
    let t523 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r1i.x);
    r7i.w = bitcast<i32>(t523);
    // 681: mad r0.y, r6.z, r7.w, r0.y
    let t524 = bitcast<f32>(r6i.z) * bitcast<f32>(r7i.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t524);
    // 682: min r0.y, r11.x, r0.y
    let t525 = min(r11.x, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t525);
    // 683: dp3 r6.z, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t526 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r6i.z = bitcast<i32>(t526);
    // 684: add r11.xyz, -r1.xyzx, r6.z
    let t527 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z));
    r11.x = t527.x;
    r11.y = t527.y;
    r11.z = t527.z;
    // 685: mad r1.xyz, -r5.w, r11.xyzx, r1.xyzx
    let t528 = (-r5.www) * r11.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t528.x);
    r1.y = t528.y;
    r1i.z = bitcast<i32>(t528.z);
    // 686: mad r10.xyz, r0.y, r10.xyzx, -r1.xyzx
    let t529 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r10i.x = bitcast<i32>(t529.x);
    r10i.y = bitcast<i32>(t529.y);
    r10i.z = bitcast<i32>(t529.z);
    // 687: mad_sat r0.y, r9.y, l(-5.00000000e-01), l(1.00000000e+00)
    let t530 = saturate(bitcast<f32>(r9i.y) * -0.5 + 1.0);
    r0i.y = bitcast<i32>(t530);
    // 688: add_sat r5.w, r9.x, r9.x
    r5.w = saturate(bitcast<f32>(r9i.x) + bitcast<f32>(r9i.x));
    // 689: add r1.w, -r0.y, r1.w
    let t531 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t531);
    // 690: mul r6.z, r3.w, l(5.00000000e-01)
    let t532 = r3.w * 0.5;
    r6i.z = bitcast<i32>(t532);
    // 691: max r6.z, r6.z, l(0.00000000e+00)
    let t533 = max(bitcast<f32>(r6i.z), 0.0);
    r6i.z = bitcast<i32>(t533);
    // 692: min r6.z, r6.z, l(5.00000000e-01)
    let t534 = min(bitcast<f32>(r6i.z), 0.5);
    r6i.z = bitcast<i32>(t534);
    // 693: mad_sat r0.y, r6.z, r1.w, r0.y
    let t535 = saturate(bitcast<f32>(r6i.z) * bitcast<f32>(r1i.w) + bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t535);
    // 694: mov_sat r1.w, r3.w
    let t536 = saturate(r3.w);
    r1i.w = bitcast<i32>(t536);
    // 695: add_sat r3.w, -r3.w, l(1.00000000e+00)
    r3.w = saturate((-r3.w) + 1.0);
    // 696: max r3.w, r3.w, r5.z
    r3.w = max(r3.w, bitcast<f32>(r5i.z));
    // 697: mul r1.w, r1.w, r5.x
    let t537 = bitcast<f32>(r1i.w) * bitcast<f32>(r5i.x);
    r1i.w = bitcast<i32>(t537);
    // 698: max r5.x, r5.x, r5.y
    let t538 = max(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t538);
    // 699: max r0.y, r0.y, r1.w
    let t539 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t539);
    // 700: mad r1.xyz, r0.y, r10.xyzx, r1.xyzx
    let t540 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t540.x);
    r1.y = t540.y;
    r1i.z = bitcast<i32>(t540.z);
    // 701: mul r1.xyz, r1.xyzx, r3.xyzx
    let t541 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t541.x);
    r1.y = t541.y;
    r1i.z = bitcast<i32>(t541.z);
    // 702: dp3 r0.y, r4.xyzx, r4.xyzx
    let t542 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r0i.y = bitcast<i32>(t542);
    // 703: max r0.y, r0.y, l(1.17549435e-38)
    let t543 = max(bitcast<f32>(r0i.y), 1.1754944e-38);
    r0i.y = bitcast<i32>(t543);
    // 704: rsq r0.y, r0.y
    let t544 = inverseSqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t544);
    // 705: mul r3.xyz, r0.y, r4.xyzx
    let t545 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t545.x);
    r3i.y = bitcast<i32>(t545.y);
    r3i.z = bitcast<i32>(t545.z);
    // 706: dp3 r0.y, r2.xyzx, r2.xyzx
    let t546 = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    r0i.y = bitcast<i32>(t546);
    // 707: rsq r0.y, r0.y
    let t547 = inverseSqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t547);
    // 708: mul r4.xyz, r0.y, r2.xyzx
    let t548 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r4i.x = bitcast<i32>(t548.x);
    r4i.y = bitcast<i32>(t548.y);
    r4i.z = bitcast<i32>(t548.z);
    // 709: mad r0.y, r2.y, r0.y, l(1.00000000e+00)
    let t549 = bitcast<f32>(r2i.y) * bitcast<f32>(r0i.y) + 1.0;
    r0i.y = bitcast<i32>(t549);
    // 710: mul_sat r0.y, r0.y, l(5.00000000e-01)
    let t550 = saturate(bitcast<f32>(r0i.y) * 0.5);
    r0i.y = bitcast<i32>(t550);
    // 711: dp3 r1.w, r4.xyzx, r3.xyzx
    let t551 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.w = bitcast<i32>(t551);
    // 712: mul r2.xyz, r4.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t552 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(1.0, -1.1, 1.0);
    r2.x = t552.x;
    r2i.y = bitcast<i32>(t552.y);
    r2.z = t552.z;
    // 713: dp3 r2.x, r2.xyzx, r7.xyzx
    r2.x = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)));
    // 714: add r2.x, r2.x, l(6.00000024e-01)
    r2.x = r2.x + 0.6;
    // 715: mad_sat r2.x, r2.x, l(-4.16666651e+00), l(5.00000000e+00)
    r2.x = saturate(r2.x * -4.1666665 + 5.0);
    // 716: add_sat r2.y, r1.w, l(2.00000003e-01)
    let t553 = saturate(bitcast<f32>(r1i.w) + 0.2);
    r2i.y = bitcast<i32>(t553);
    // 717: add r7.xyzw, cb0[20].yxyz, -cb1[3].yxyz
    let t554 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r7.x = t554.x;
    r7.y = t554.y;
    r7i.z = bitcast<i32>(t554.z);
    r7i.w = bitcast<i32>(t554.w);
    // 718: dp3 r2.z, r7.yzwy, r7.yzwy
    r2.z = dot(vec3<f32>(r7.y, bitcast<f32>(r7i.z), bitcast<f32>(r7i.w)), vec3<f32>(r7.y, bitcast<f32>(r7i.z), bitcast<f32>(r7i.w)));
    // 719: sqrt r2.z, r2.z
    r2.z = sqrt(r2.z);
    // 720: div_sat r3.x, r7.x, r2.z
    let t555 = saturate(r7.x / r2.z);
    r3i.x = bitcast<i32>(t555);
    // 721: mad r2.z, r2.z, l(-6.66666701e-02), l(1.00000000e+00)
    r2.z = r2.z * -0.06666667 + 1.0;
    // 722: max r2.z, r2.z, l(0.00000000e+00)
    r2.z = max(r2.z, 0.0);
    // 723: add r3.xy, r3.x, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t556 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) + vec2<f32>(-0.5000076, -0.7499962);
    r3i.x = bitcast<i32>(t556.x);
    r3i.y = bitcast<i32>(t556.y);
    // 724: mul r3.xy, r3.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t557 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r3i.x = bitcast<i32>(t557.x);
    r3i.y = bitcast<i32>(t557.y);
    // 725: max r3.y, r3.y, l(0.00000000e+00)
    let t558 = max(bitcast<f32>(r3i.y), 0.0);
    r3i.y = bitcast<i32>(t558);
    // 726: mov_sat r3.x, r3.x
    let t559 = saturate(bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t559);
    // 727: mul r3.z, r3.x, l(5.00000000e-01)
    let t560 = bitcast<f32>(r3i.x) * 0.5;
    r3i.z = bitcast<i32>(t560);
    // 728: mad r3.x, -r3.x, l(5.00000000e-01), l(1.00000000e+00)
    let t561 = (-bitcast<f32>(r3i.x)) * 0.5 + 1.0;
    r3i.x = bitcast<i32>(t561);
    // 729: mad r3.x, r3.y, r3.x, r3.z
    let t562 = bitcast<f32>(r3i.y) * bitcast<f32>(r3i.x) + bitcast<f32>(r3i.z);
    r3i.x = bitcast<i32>(t562);
    // 730: add r3.y, r3.x, l(5.49999997e-02)
    let t563 = bitcast<f32>(r3i.x) + 0.055;
    r3i.y = bitcast<i32>(t563);
    // 731: mul r3.yz, r3.yyxy, l(0.00000000e+00, 9.47867334e-01, 7.73993805e-02, 0.00000000e+00)
    let t564 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.x)) * vec2<f32>(0.94786733, 0.07739938);
    r3i.y = bitcast<i32>(t564.x);
    r3i.z = bitcast<i32>(t564.y);
    // 732: log r3.y, r3.y
    let t565 = log2(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t565);
    // 733: mul r3.y, r3.y, l(2.40000010e+00)
    let t566 = bitcast<f32>(r3i.y) * 2.4;
    r3i.y = bitcast<i32>(t566);
    // 734: exp r3.y, r3.y
    let t567 = exp2(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t567);
    // 735: ge r3.x, l(4.04499993e-02), r3.x
    r3i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r3i.x));
    // 736: movc r3.x, r3.x, r3.z, r3.y
    r3i.x = select(r3i.y, r3i.z, (r3i.x != i32(0i)));
    // 737: mad r3.y, r3.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t568 = bitcast<f32>(r3i.x) * -0.5 + 1.0;
    r3i.y = bitcast<i32>(t568);
    // 738: add r2.y, r2.y, r3.y
    let t569 = bitcast<f32>(r2i.y) + bitcast<f32>(r3i.y);
    r2i.y = bitcast<i32>(t569);
    // 739: add r3.y, r3.y, r3.y
    let t570 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t570);
    // 740: mul r2.y, r2.y, l(-4.00000006e-01)
    let t571 = bitcast<f32>(r2i.y) * -0.4;
    r2i.y = bitcast<i32>(t571);
    // 741: div r2.y, r2.y, r3.y
    let t572 = bitcast<f32>(r2i.y) / bitcast<f32>(r3i.y);
    r2i.y = bitcast<i32>(t572);
    // 742: add_sat r2.y, r2.y, l(4.00000006e-01)
    let t573 = saturate(bitcast<f32>(r2i.y) + 0.4);
    r2i.y = bitcast<i32>(t573);
    // 743: mul r2.y, r8.z, r2.y
    let t574 = bitcast<f32>(r8i.z) * bitcast<f32>(r2i.y);
    r2i.y = bitcast<i32>(t574);
    // 744: mad r3.y, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    let t575 = bitcast<f32>(r8i.x) * 0.75 + 1.0;
    r3i.y = bitcast<i32>(t575);
    // 745: and r3.z, v12.x, l(1065353216)
    r3i.z = select(0i, -1i, front) & 1065353216i;
    // 746: mul r2.y, r2.y, r3.z
    let t576 = bitcast<f32>(r2i.y) * bitcast<f32>(r3i.z);
    r2i.y = bitcast<i32>(t576);
    // 747: mul r2.y, r8.y, r2.y
    let t577 = bitcast<f32>(r8i.y) * bitcast<f32>(r2i.y);
    r2i.y = bitcast<i32>(t577);
    // 748: mul r2.y, r4.w, r2.y
    let t578 = r4.w * bitcast<f32>(r2i.y);
    r2i.y = bitcast<i32>(t578);
    // 749: mad r4.x, r2.y, r3.w, l(-5.00000000e-01)
    let t579 = bitcast<f32>(r2i.y) * r3.w + -0.5;
    r4i.x = bitcast<i32>(t579);
    // 750: mul r2.y, r3.w, r2.y
    let t580 = r3.w * bitcast<f32>(r2i.y);
    r2i.y = bitcast<i32>(t580);
    // 751: mad r4.x, -r4.x, l(2.00000000e+00), l(1.00000000e+00)
    let t581 = (-bitcast<f32>(r4i.x)) * 2.0 + 1.0;
    r4i.x = bitcast<i32>(t581);
    // 752: add r7.xyz, -r12.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t582 = (-vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t582.x;
    r7.y = t582.y;
    r7i.z = bitcast<i32>(t582.z);
    // 753: mad r4.xyz, -r4.x, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t583 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x))) * vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r4i.x = bitcast<i32>(t583.x);
    r4i.y = bitcast<i32>(t583.y);
    r4i.z = bitcast<i32>(t583.z);
    // 754: add r5.y, r2.y, r2.y
    let t584 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.y);
    r5i.y = bitcast<i32>(t584);
    // 755: lt r2.y, l(5.00000000e-01), r2.y
    r2i.y = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r2i.y));
    // 756: mul r7.xyz, r12.xyzx, r5.y
    let t585 = vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y));
    r7.x = t585.x;
    r7.y = t585.y;
    r7i.z = bitcast<i32>(t585.z);
    // 757: movc_sat r4.xyz, r2.y, r4.xyzx, r7.xyzx
    let t586 = saturate(select(vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), (r2i.yyy != vec3<i32>(0i))));
    r4i.x = bitcast<i32>(t586.x);
    r4i.y = bitcast<i32>(t586.y);
    r4i.z = bitcast<i32>(t586.z);
    // 758: mad r0.xzw, r0.xxzw, r1.xxyz, r4.xxyz
    let t587 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.x = bitcast<i32>(t587.x);
    r0i.z = bitcast<i32>(t587.y);
    r0i.w = bitcast<i32>(t587.z);
    // 759: max r1.x, r6.w, r5.x
    let t588 = max(bitcast<f32>(r6i.w), bitcast<f32>(r5i.x));
    r1i.x = bitcast<i32>(t588);
    // 760: mad r1.y, -r3.x, l(-5.00000000e-01), l(1.00000000e+00)
    r1.y = (-bitcast<f32>(r3i.x)) * -0.5 + 1.0;
    // 761: mad r1.z, -r3.x, l(-5.00000000e-01), r1.w
    let t589 = (-bitcast<f32>(r3i.x)) * -0.5 + bitcast<f32>(r1i.w);
    r1i.z = bitcast<i32>(t589);
    // 762: div r1.y, r1.z, r1.y
    r1.y = bitcast<f32>(r1i.z) / r1.y;
    // 763: mul r1.z, r1.y, l(7.69230783e-01)
    let t590 = r1.y * 0.7692308;
    r1i.z = bitcast<i32>(t590);
    // 764: add r1.y, r1.y, l(2.00000003e-01)
    r1.y = r1.y + 0.2;
    // 765: mul r1.y, r1.y, l(7.69230783e-01)
    r1.y = r1.y * 0.7692308;
    // 766: sample_indexable(texture2d) r1.y, r1.y, t11.xyzw, s12
    r1.y = textureSampleLevel(lamp_tex, ramp_samp, r1.yy, 0.0).y;
    // 767: mad_sat r1.y, r1.y, l(1.20000005e+00), l(-3.00000012e-01)
    r1.y = saturate(r1.y * 1.2 + -0.3);
    // 768: sample_indexable(texture2d) r1.z, r1.z, t11.xzyw, s12
    let t591 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)), 0.0).y;
    r1i.z = bitcast<i32>(t591);
    // 769: mov_sat r1.z, r1.z
    let t592 = saturate(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t592);
    // 770: add r1.z, -r1.y, r1.z
    let t593 = (-r1.y) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t593);
    // 771: mad r1.x, r1.x, r1.z, r1.y
    let t594 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.z) + r1.y;
    r1i.x = bitcast<i32>(t594);
    // 772: add r1.y, -r5.x, l(1.00000000e+00)
    r1.y = (-bitcast<f32>(r5i.x)) + 1.0;
    // 773: max r0.y, r0.y, r1.y
    let t595 = max(bitcast<f32>(r0i.y), r1.y);
    r0i.y = bitcast<i32>(t595);
    // 774: mul r0.y, r1.x, r0.y
    let t596 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t596);
    // 775: mul r0.y, r2.x, r0.y
    let t597 = r2.x * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t597);
    // 776: mul r0.y, r5.w, r0.y
    let t598 = r5.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t598);
    // 777: mul r1.x, r4.w, r0.y
    let t599 = r4.w * bitcast<f32>(r0i.y);
    r1i.x = bitcast<i32>(t599);
    // 778: mul r1.x, r1.x, r3.y
    let t600 = bitcast<f32>(r1i.x) * bitcast<f32>(r3i.y);
    r1i.x = bitcast<i32>(t600);
    // 779: mul r0.y, r0.y, r1.x
    let t601 = bitcast<f32>(r0i.y) * bitcast<f32>(r1i.x);
    r0i.y = bitcast<i32>(t601);
    // 780: mul r0.y, r3.z, r0.y
    let t602 = bitcast<f32>(r3i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t602);
    // 781: mad r1.xyz, r12.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t603 = vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)) * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r1i.x = bitcast<i32>(t603.x);
    r1.y = t603.y;
    r1i.z = bitcast<i32>(t603.z);
    // 782: mad r3.xyz, r12.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t604 = vec3<f32>(bitcast<f32>(r12i.x), r12.y, bitcast<f32>(r12i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r3i.x = bitcast<i32>(t604.x);
    r3i.y = bitcast<i32>(t604.y);
    r3i.z = bitcast<i32>(t604.z);
    // 783: dp3 r1.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t605 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t605);
    // 784: add r4.xyz, -r1.xyzx, r1.w
    let t606 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r4i.x = bitcast<i32>(t606.x);
    r4i.y = bitcast<i32>(t606.y);
    r4i.z = bitcast<i32>(t606.z);
    // 785: mad r1.xyz, r4.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r1.xyzx
    let t607 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(0.3, 0.3, 0.3) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t607.x);
    r1.y = t607.y;
    r1i.z = bitcast<i32>(t607.z);
    // 786: dp3 r1.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t608 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t608);
    // 787: add r4.xyz, -r3.xyzx, r1.w
    let t609 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r4i.x = bitcast<i32>(t609.x);
    r4i.y = bitcast<i32>(t609.y);
    r4i.z = bitcast<i32>(t609.z);
    // 788: mad r3.xyz, r4.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r3.xyzx
    let t610 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(-0.3, -0.3, -0.3) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t610.x);
    r3i.y = bitcast<i32>(t610.y);
    r3i.z = bitcast<i32>(t610.z);
    // 789: add r1.xyz, r1.xyzx, -r3.xyzx
    let t611 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t611.x);
    r1.y = t611.y;
    r1i.z = bitcast<i32>(t611.z);
    // 790: mad r1.xyz, r5.x, r1.xyzx, r3.xyzx
    let t612 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t612.x);
    r1.y = t612.y;
    r1i.z = bitcast<i32>(t612.z);
    // 791: mul r1.xyz, r0.y, r1.xyzx
    let t613 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t613.x);
    r1.y = t613.y;
    r1i.z = bitcast<i32>(t613.z);
    // 792: add r0.y, r8.y, l(5.00000000e-01)
    let t614 = bitcast<f32>(r8i.y) + 0.5;
    r0i.y = bitcast<i32>(t614);
    // 793: min r0.y, r0.y, l(1.00000000e+00)
    let t615 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t615);
    // 794: mul r1.xyz, r0.y, r1.xyzx
    let t616 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t616.x);
    r1.y = t616.y;
    r1i.z = bitcast<i32>(t616.z);
    // 795: add r3.xyz, -cb0[20].xyzx, cb1[3].xyzx
    let t617 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r3i.x = bitcast<i32>(t617.x);
    r3i.y = bitcast<i32>(t617.y);
    r3i.z = bitcast<i32>(t617.z);
    // 796: dp3 r0.y, r3.xyzx, r3.xyzx
    let t618 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r0i.y = bitcast<i32>(t618);
    // 797: sqrt r0.y, r0.y
    let t619 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t619);
    // 798: mad r0.y, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t620 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r0i.y = bitcast<i32>(t620);
    // 799: max r0.y, r0.y, l(0.00000000e+00)
    let t621 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t621);
    // 800: mul r1.xyz, r0.y, r1.xyzx
    let t622 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t622.x);
    r1.y = t622.y;
    r1i.z = bitcast<i32>(t622.z);
    // 801: mul r1.xyz, r3.w, r1.xyzx
    let t623 = r3.www * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t623.x);
    r1.y = t623.y;
    r1i.z = bitcast<i32>(t623.z);
    // 802: mul_sat r1.xyz, r1.xyzx, cb0[7].xyzx
    let t624 = saturate(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * ac_light_color().xyz);
    r1i.x = bitcast<i32>(t624.x);
    r1.y = t624.y;
    r1i.z = bitcast<i32>(t624.z);
    // 803: add r0.xyz, r0.xzwx, r1.xyzx
    let t625 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r0i.x = bitcast<i32>(t625.x);
    r0i.y = bitcast<i32>(t625.y);
    r0i.z = bitcast<i32>(t625.z);
    // 804: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t626 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t626.x);
    r0i.y = bitcast<i32>(t626.y);
    r0i.z = bitcast<i32>(t626.z);
    // 805: min r0.xyz, r0.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00)
    let t627 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.98, 0.98, 0.98));
    r0i.x = bitcast<i32>(t627.x);
    r0i.y = bitcast<i32>(t627.y);
    r0i.z = bitcast<i32>(t627.z);
    // 806: add r1.xyz, -r0.xyzx, cb3[14].xyzx
    let t628 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[14].xyz;
    r1i.x = bitcast<i32>(t628.x);
    r1.y = t628.y;
    r1i.z = bitcast<i32>(t628.z);
    // 807: mad r0.w, cb3[14].w, l(8.00000012e-01), l(2.00000003e-01)
    let t629 = m.ext[14].w * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t629);
    // 808: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t630 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t630.x);
    r0i.y = bitcast<i32>(t630.y);
    r0i.z = bitcast<i32>(t630.z);
    // 809: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t631 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t631.x);
    r0i.y = bitcast<i32>(t631.y);
    r0i.z = bitcast<i32>(t631.z);
    // 810: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t632 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0i.x = bitcast<i32>(t632.x);
    r0i.y = bitcast<i32>(t632.y);
    r0i.z = bitcast<i32>(t632.z);
    // 811: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t633 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1i.x = bitcast<i32>(t633.x);
    r1.y = t633.y;
    r1i.z = bitcast<i32>(t633.z);
    // 812: mul r3.xyz, r0.xyzx, r1.xyzx
    let t634 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r3i.x = bitcast<i32>(t634.x);
    r3i.y = bitcast<i32>(t634.y);
    r3i.z = bitcast<i32>(t634.z);
    // 813: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t635 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec4<f32>(0.0).xyz;
    r0i.x = bitcast<i32>(t635.x);
    r0i.y = bitcast<i32>(t635.y);
    r0i.z = bitcast<i32>(t635.z);
    // 814: mov_sat r0.w, cb0[58].x
    let t636 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t636);
    // 815: mad o0.xyz, r0.w, r0.xyzx, r3.xyzx
    let t637 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    o0.x = t637.x;
    o0.y = t637.y;
    o0.z = t637.z;
    // 816: mul r0.x, r2.w, cb3[20].z
    let t638 = r2.w * m.ext[20].z;
    r0i.x = bitcast<i32>(t638);
    // 817: mul r0.x, r0.x, cb3[20].w
    let t639 = bitcast<f32>(r0i.x) * m.ext[20].w;
    r0i.x = bitcast<i32>(t639);
    // 818: sqrt r0.y, r0.x
    let t640 = sqrt(bitcast<f32>(r0i.x));
    r0i.y = bitcast<i32>(t640);
    // 819: mul_sat r0.x, r0.x, l(4.00000000e+00)
    let t641 = saturate(bitcast<f32>(r0i.x) * 4.0);
    r0i.x = bitcast<i32>(t641);
    // 820: mul r0.x, r0.x, cb3[15].w
    let t642 = bitcast<f32>(r0i.x) * m.ext[15].w;
    r0i.x = bitcast<i32>(t642);
    // 821: add_sat r0.y, r0.y, cb3[18].w
    let t643 = saturate(bitcast<f32>(r0i.y) + m.ext[18].w);
    r0i.y = bitcast<i32>(t643);
    // 822: mul r0.y, r0.y, r2.z
    let t644 = bitcast<f32>(r0i.y) * r2.z;
    r0i.y = bitcast<i32>(t644);
    // 823: mad r0.zw, r0.y, l(0.00000000e+00, 0.00000000e+00, 1.00000005e-03, 1.00000005e-03), r6.xxxy
    let t645 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(0.001, 0.001) + r6.xy;
    r0i.z = bitcast<i32>(t645.x);
    r0i.w = bitcast<i32>(t645.y);
    // 824: sample_b_indexable(texture2d) r0.z, r0.zwzz, t4.xywz, s2, cb3[23].y
    let t646 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r0i.z = bitcast<i32>(t646);
    // 825: mul r1.x, r0.y, l(1.00000005e-03)
    let t647 = bitcast<f32>(r0i.y) * 0.001;
    r1i.x = bitcast<i32>(t647);
    // 826: mov r1.zw, -r1.x
    let t648 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r1i.z = bitcast<i32>(t648.x);
    r1i.w = bitcast<i32>(t648.y);
    // 827: mov r1.y, l(0)
    r1.y = 0.0;
    // 828: add r3.xyzw, r1.xzwy, r6.xyxy
    let t649 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), r1.y) + r6.xyxy;
    r3i.x = bitcast<i32>(t649.x);
    r3i.y = bitcast<i32>(t649.y);
    r3i.z = bitcast<i32>(t649.z);
    r3.w = t649.w;
    // 829: sample_b_indexable(texture2d) r0.w, r3.xyxx, t4.xyzw, s2, cb3[23].y
    let t650 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r0i.w = bitcast<i32>(t650);
    // 830: sample_b_indexable(texture2d) r1.z, r3.zwzz, t4.xywz, s2, cb3[23].y
    let t651 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.z), r3.w), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.z = bitcast<i32>(t651);
    // 831: max r0.z, r0.w, r0.z
    let t652 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t652);
    // 832: add r3.xyzw, r1.xyyx, r6.xyxy
    let t653 = vec4<f32>(bitcast<f32>(r1i.x), r1.y, r1.y, bitcast<f32>(r1i.x)) + r6.xyxy;
    r3i.x = bitcast<i32>(t653.x);
    r3i.y = bitcast<i32>(t653.y);
    r3i.z = bitcast<i32>(t653.z);
    r3.w = t653.w;
    // 833: mad r4.xyzw, r1.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r6.xyxy
    let t654 = vec4<f32>(r1.y, bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r6.xyxy;
    r4i.x = bitcast<i32>(t654.x);
    r4i.y = bitcast<i32>(t654.y);
    r4i.z = bitcast<i32>(t654.z);
    r4.w = t654.w;
    // 834: sample_b_indexable(texture2d) r0.w, r3.xyxx, t4.xyzw, s2, cb3[23].y
    let t655 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r0i.w = bitcast<i32>(t655);
    // 835: sample_b_indexable(texture2d) r1.x, r3.zwzz, t4.wxyz, s2, cb3[23].y
    let t656 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.z), r3.w), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.x = bitcast<i32>(t656);
    // 836: max r0.w, r0.w, r1.x
    let t657 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t657);
    // 837: max r0.z, r0.z, r0.w
    let t658 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t658);
    // 838: mad r1.xy, -r0.y, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r6.xyxx
    let t659 = (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y))) * vec2<f32>(0.001, 0.001) + r6.xy;
    r1i.x = bitcast<i32>(t659.x);
    r1.y = t659.y;
    // 839: add r0.y, r0.y, r0.y
    let t660 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t660);
    // 840: min r0.y, r0.y, l(1.00000000e+00)
    let t661 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t661);
    // 841: sample_l_indexable(texture2d) r0.w, r6.xyxx, t4.xyzw, s2, cb3[23].y
    let t662 = ac_sample_level(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[23].y).w;
    r0i.w = bitcast<i32>(t662);
    // 842: sample_b_indexable(texture2d) r1.x, r1.xyxx, t4.wxyz, s2, cb3[23].y
    let t663 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), r1.y), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.x = bitcast<i32>(t663);
    // 843: sample_b_indexable(texture2d) r1.y, r4.zwzz, t4.xwyz, s2, cb3[23].y
    r1.y = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(1.0), m.ext[23].y).w;
    // 844: sample_b_indexable(texture2d) r1.w, r4.xyxx, t4.xyzw, s2, cb3[23].y
    let t664 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.w = bitcast<i32>(t664);
    // 845: max r1.xz, r1.xxwx, r1.yyzy
    let t665 = max(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w)), vec2<f32>(r1.y, bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t665.x);
    r1i.z = bitcast<i32>(t665.y);
    // 846: max r1.x, r1.x, r1.z
    let t666 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t666);
    // 847: max r0.z, r0.z, r1.x
    let t667 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t667);
    // 848: max r0.z, r0.w, r0.z
    let t668 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t668);
    // 849: add r0.z, r0.z, l(-3.00000012e-01)
    let t669 = bitcast<f32>(r0i.z) + -0.3;
    r0i.z = bitcast<i32>(t669);
    // 850: mul_sat r0.z, r0.z, l(2.50000000e+00)
    let t670 = saturate(bitcast<f32>(r0i.z) * 2.5);
    r0i.z = bitcast<i32>(t670);
    // 851: add r0.z, -r0.w, r0.z
    let t671 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t671);
    // 852: mad r0.y, r0.y, r0.z, r0.w
    let t672 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.w);
    r0i.y = bitcast<i32>(t672);
    // 853: add r0.y, -r10.w, r0.y
    let t673 = (-r10.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t673);
    // 854: mad r0.x, r0.x, r0.y, r10.w
    let t674 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + r10.w;
    r0i.x = bitcast<i32>(t674);
    // 855: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t675 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r1i.x = t675.x;
    r1i.z = t675.y;
    // 856: mov r1.y, cb0[21].x
    r1.y = vec4<f32>(1.0, 0.01, 1000.0, 0.001).x;
    // 857: mul r1.xyz, r1.xyzx, v1.xywx
    let t676 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * v1.xyw;
    r1i.x = bitcast<i32>(t676.x);
    r1.y = t676.y;
    r1i.z = bitcast<i32>(t676.z);
    // 858: mul r1.w, r1.y, l(5.00000000e-01)
    let t677 = r1.y * 0.5;
    r1i.w = bitcast<i32>(t677);
    // 859: add r0.yz, r1.z, r1.xxwx
    let t678 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t678.x);
    r0i.z = bitcast<i32>(t678.y);
    // 860: div r0.yz, r0.yyzy, v1.w
    let t679 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) / v1.ww;
    r0i.y = bitcast<i32>(t679.x);
    r0i.z = bitcast<i32>(t679.y);
    // 861: mad r0.w, -r0.z, cb0[22].y, cb0[22].y
    let t680 = (-bitcast<f32>(r0i.z)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.w = bitcast<i32>(t680);
    // 862: mul r0.yz, r0.yyzy, cb0[22].xxyx
    let t681 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.y = bitcast<i32>(t681.x);
    r0i.z = bitcast<i32>(t681.y);
    // 863: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 864: movc r0.z, r1.x, r0.w, r0.z
    r0i.z = select(r0i.z, r0i.w, (r1i.x != i32(0i)));
    // 865: mul r0.yz, r0.yyzy, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t682 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(0.25, 0.25);
    r0i.y = bitcast<i32>(t682.x);
    r0i.z = bitcast<i32>(t682.y);
    // 866: ge r0.w, r0.z, -r0.z
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= (-bitcast<f32>(r0i.z)));
    // 867: frc r0.z, |r0.z|
    let t683 = fract(abs(bitcast<f32>(r0i.z)));
    r0i.z = bitcast<i32>(t683);
    // 868: movc r0.z, r0.w, r0.z, -r0.z
    let t684 = select((-bitcast<f32>(r0i.z)), bitcast<f32>(r0i.z), (r0i.w != i32(0i)));
    r0i.z = bitcast<i32>(t684);
    // 869: mul r0.z, r0.z, l(4.00000000e+00)
    let t685 = bitcast<f32>(r0i.z) * 4.0;
    r0i.z = bitcast<i32>(t685);
    // 870: ftoi r0.z, r0.z
    r0i.z = i32(bitcast<f32>(r0i.z));
    // 871: ishl r0.z, r0.z, l(2)
    r0i.z = r0i.z << (bitcast<u32>(2i) & u32(31u));
    // 872: ge r0.w, r0.y, -r0.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 873: frc r0.y, |r0.y|
    let t686 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t686);
    // 874: movc r0.y, r0.w, r0.y, -r0.y
    let t687 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.w != i32(0i)));
    r0i.y = bitcast<i32>(t687);
    // 875: mul r0.y, r0.y, l(4.00000000e+00)
    let t688 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t688);
    // 876: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 877: iadd r0.y, r0.y, r0.z
    r0i.y = r0i.y + r0i.z;
    // 878: mul r0.y, l(6.25000000e-02), icb[r0.y + 0].x
    let t689 = 0.0625 * ac_cloth_alpha_line_icb[r0i.y + 0].x;
    r0i.y = bitcast<i32>(t689);
    // 879: mul_sat r0.z, r0.x, l(1.00001001e+00)
    let t690 = saturate(bitcast<f32>(r0i.x) * 1.00001);
    r0i.z = bitcast<i32>(t690);
    // 880: ge r0.z, r0.z, r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.y));
    // 881: ge r0.y, r8.w, r0.y
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r8i.w) >= bitcast<f32>(r0i.y));
    // 882: and r0.yz, r0.yyzy, l(0, 1065353216, 1065353216, 0)
    let t691 = r0i.yz & vec2<i32>(1065353216i, 1065353216i);
    r0i.y = t691.x;
    r0i.z = t691.y;
    // 883: add r0.z, -r0.x, r0.z
    let t692 = (-bitcast<f32>(r0i.x)) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t692);
    // 884: mad r0.z, cb3[15].z, r0.z, r0.x
    let t693 = m.ext[15].z * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.x);
    r0i.z = bitcast<i32>(t693);
    // 885: min r0.x, r0.z, r0.x
    let t694 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t694);
    // 886: mul r0.x, r0.x, cb3[16].y
    let t695 = bitcast<f32>(r0i.x) * m.ext[16].y;
    r0i.x = bitcast<i32>(t695);
    // 887: min r0.x, r0.x, r0.y
    let t696 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t696);
    // 888: mul r0.x, r0.x, cb3[16].z
    let t697 = bitcast<f32>(r0i.x) * m.ext[16].z;
    r0i.x = bitcast<i32>(t697);
    // 889: mul r0.y, cb3[20].w, cb3[20].z
    let t698 = m.ext[20].w * m.ext[20].z;
    r0i.y = bitcast<i32>(t698);
    // 890: mul r0.y, r2.w, r0.y
    let t699 = r2.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t699);
    // 891: round_pi r0.y, r0.y
    let t700 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t700);
    // 892: mul r0.x, r0.y, r0.x
    let t701 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t701);
    // 893: mad r0.yz, v11.xxyx, cb3[10].xxyx, cb3[10].zzwz
    let t702 = v11.xy * m.ext[10].xy + m.ext[10].zw;
    r0i.y = bitcast<i32>(t702.x);
    r0i.z = bitcast<i32>(t702.y);
    // 894: mad r1.xy, v5.xyxx, cb3[10].xyxx, cb3[10].zwzz
    let t703 = v5.xy * m.ext[10].xy + m.ext[10].zw;
    r1i.x = bitcast<i32>(t703.x);
    r1.y = t703.y;
    // 895: add r0.yz, r0.yyzy, -r1.xxyx
    let t704 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + (-vec2<f32>(bitcast<f32>(r1i.x), r1.y));
    r0i.y = bitcast<i32>(t704.x);
    r0i.z = bitcast<i32>(t704.y);
    // 896: mad r0.yz, cb3[17].x, r0.yyzy, r1.xxyx
    let t705 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r1i.x), r1.y);
    r0i.y = bitcast<i32>(t705.x);
    r0i.z = bitcast<i32>(t705.y);
    // 897: sample_indexable(texture2d) r1.xyz, r0.yzyy, t13.xyzw, s14
    let t706 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t706.x);
    r1.y = t706.y;
    r1i.z = bitcast<i32>(t706.z);
    // 898: sample_indexable(texture2d) r0.yzw, r0.yzyy, t12.wxyz, s13
    let t707 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t707.x);
    r0i.z = bitcast<i32>(t707.y);
    r0i.w = bitcast<i32>(t707.z);
    // 899: add r0.yzw, -r0.zzwy, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t708 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w), bitcast<f32>(r0i.y))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t708.x);
    r0i.z = bitcast<i32>(t708.y);
    r0i.w = bitcast<i32>(t708.z);
    // 900: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t709 = (-vec3<f32>(r1.y, bitcast<f32>(r1i.x), bitcast<f32>(r1i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t709.x);
    r1.y = t709.y;
    r1i.z = bitcast<i32>(t709.z);
    // 901: round_ne r1.w, cb3[16].w
    let t710 = round(m.ext[16].w);
    r1i.w = bitcast<i32>(t710);
    // 902: max r1.x, r1.x, r1.w
    let t711 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t711);
    // 903: min r0.zw, r0.zzzw, r1.yyyz
    let t712 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(r1.y, bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t712.x);
    r0i.w = bitcast<i32>(t712.y);
    // 904: max r0.z, r0.z, r1.w
    let t713 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t713);
    // 905: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t714 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t714);
    // 906: min r0.z, r0.z, r1.x
    let t715 = min(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t715);
    // 907: round_ne r1.x, cb3[17].y
    let t716 = round(m.ext[17].y);
    r1i.x = bitcast<i32>(t716);
    // 908: max r0.yw, r0.yyyw, r1.x
    let t717 = max(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r0i.y = bitcast<i32>(t717.x);
    r0i.w = bitcast<i32>(t717.y);
    // 909: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t718 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t718);
    // 910: min r0.y, r0.y, r0.w
    let t719 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t719);
    // 911: min r0.y, r0.y, r0.z
    let t720 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t720);
    // 912: round_ne r0.y, r0.y
    let t721 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t721);
    // 913: mul r0.x, r0.y, r0.x
    let t722 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t722);
    // 914: add r0.y, v5.z, -cb0[21].y
    let t723 = v5.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r0i.y = bitcast<i32>(t723);
    // 915: add r0.y, r0.y, l(-5.00000000e+00)
    let t724 = bitcast<f32>(r0i.y) + -5.0;
    r0i.y = bitcast<i32>(t724);
    // 916: mul_sat r0.y, r0.y, l(1.00000001e-01)
    let t725 = saturate(bitcast<f32>(r0i.y) * 0.1);
    r0i.y = bitcast<i32>(t725);
    // 917: add r0.y, -r0.y, l(1.00000000e+00)
    let t726 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t726);
    // 918: min o0.w, r0.x, r0.y
    let t727 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    o0.w = t727;
    // 919: ret
    return o0;
}

// AC/cloth_alpha, pass ShadowCaster, pixel program.
const ac_cloth_alpha_cut_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_alpha_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t15 = 0.0625 * ac_cloth_alpha_cut_icb[r0i.x + 0].x;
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
    _ = ac_cloth_alpha_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_cloth_alpha_line(i, false, ac_main_shadow(i));
}
