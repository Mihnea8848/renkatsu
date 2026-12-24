// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/hair, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_hair_icb = array<vec4<f32>, 19>(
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
fn ac_hair(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.world, 1.0);
    let v4 = AC_SHADOW_COORD;
    let v5 = vec4<f32>(i.tangent, 0.0);
    let v6 = vec4<f32>(i.normal, 0.0);
    let v7 = vec4<f32>(i.bitangent, 0.0);
    let v8 = vec4<f32>(i.uv0, i.uv1);
    let v9 = vec4<f32>(normalize(i.normal), 0.0);
    let v10 = vec4<f32>(object_position(i.world), 1.0);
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
    // 54: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 55: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0.z = t1.y;
    r0i.w = bitcast<i32>(t1.z);
    // 56: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 57: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 58: mul r1.xyz, r0.yzwy, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t4.x);
    r1i.y = bitcast<i32>(t4.y);
    r1i.z = bitcast<i32>(t4.z);
    // 59: movc r2.x, r0.x, r1.x, cb0[64].z
    r2i.x = select(bitcast<i32>(ac_view_col(0).z), r1i.x, (r0i.x != i32(0i)));
    // 60: movc r2.y, r0.x, r1.y, cb0[65].z
    r2i.y = select(bitcast<i32>(ac_view_col(1).z), r1i.y, (r0i.x != i32(0i)));
    // 61: movc r2.z, r0.x, r1.z, cb0[66].z
    r2i.z = select(bitcast<i32>(ac_view_col(2).z), r1i.z, (r0i.x != i32(0i)));
    // 62: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r1i.x = t5.x;
    r1i.z = t5.y;
    // 63: mov r1.y, cb0[21].x
    r1i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 64: mul r1.xyz, r1.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * v1.xyw;
    r1i.x = bitcast<i32>(t6.x);
    r1i.y = bitcast<i32>(t6.y);
    r1i.z = bitcast<i32>(t6.z);
    // 65: mul r1.w, r1.y, l(5.00000000e-01)
    r1.w = bitcast<f32>(r1i.y) * 0.5;
    // 66: add r1.xy, r1.z, r1.xwxx
    let t7 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r1i.x), r1.w);
    r1i.x = bitcast<i32>(t7.x);
    r1i.y = bitcast<i32>(t7.y);
    // 67: max r0.x, cb0[7].y, cb0[7].x
    let t8 = max(ac_light_color().y, ac_light_color().x);
    r0i.x = bitcast<i32>(t8);
    // 68: max r0.x, r0.x, cb0[7].z
    let t9 = max(bitcast<f32>(r0i.x), ac_light_color().z);
    r0i.x = bitcast<i32>(t9);
    // 69: add r0.x, r0.x, l(1.00000001e-07)
    let t10 = bitcast<f32>(r0i.x) + 1.0e-7;
    r0i.x = bitcast<i32>(t10);
    // 70: div r3.xyz, cb0[7].xyzx, r0.x
    let t11 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x));
    r3i.x = bitcast<i32>(t11.x);
    r3i.y = bitcast<i32>(t11.y);
    r3i.z = bitcast<i32>(t11.z);
    // 71: dp3 r1.z, cb0[6].xyzx, cb0[6].xyzx
    let t12 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r1i.z = bitcast<i32>(t12);
    // 72: max r1.z, r1.z, l(1.17549435e-38)
    let t13 = max(bitcast<f32>(r1i.z), 1.1754944e-38);
    r1i.z = bitcast<i32>(t13);
    // 73: rsq r1.z, r1.z
    let t14 = inverseSqrt(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t14);
    // 74: mul r4.xyz, r1.z, cb0[6].xyzx
    let t15 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r4.x = t15.x;
    r4.y = t15.y;
    r4.z = t15.z;
    // 75: mad r5.xyz, cb0[6].xyzx, r1.z, r2.xyzx
    let t16 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r5.x = t16.x;
    r5.y = t16.y;
    r5.z = t16.z;
    // 76: dp3 r1.w, r5.xyzx, r5.xyzx
    r1.w = dot(r5.xyz, r5.xyz);
    // 77: max r1.w, r1.w, l(1.17549435e-38)
    r1.w = max(r1.w, 1.1754944e-38);
    // 78: rsq r1.w, r1.w
    r1.w = inverseSqrt(r1.w);
    // 79: mul r5.xyz, r1.w, r5.xyzx
    let t17 = r1.www * r5.xyz;
    r5.x = t17.x;
    r5.y = t17.y;
    r5.z = t17.z;
    // 80: dp3 r1.w, v6.xyzx, v6.xyzx
    r1.w = dot(v6.xyz, v6.xyz);
    // 81: rsq r1.w, r1.w
    r1.w = inverseSqrt(r1.w);
    // 82: mul r6.xyz, r1.w, v6.xyzx
    let t18 = r1.www * v6.xyz;
    r6.x = t18.x;
    r6.y = t18.y;
    r6.z = t18.z;
    // 83: dp3 r2.w, r5.xyzx, r6.xyzx
    let t19 = dot(r5.xyz, r6.xyz);
    r2i.w = bitcast<i32>(t19);
    arp.n = r6.xyz;
    // 84: mad r5.xyz, r4.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r2.xyzx
    let t20 = r4.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r5.x = t20.x;
    r5.y = t20.y;
    r5.z = t20.z;
    // 85: dp3 r3.w, r5.xyzx, r5.xyzx
    let t21 = dot(r5.xyz, r5.xyz);
    r3i.w = bitcast<i32>(t21);
    // 86: max r3.w, r3.w, l(1.17549435e-38)
    let t22 = max(bitcast<f32>(r3i.w), 1.1754944e-38);
    r3i.w = bitcast<i32>(t22);
    // 87: rsq r3.w, r3.w
    let t23 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t23);
    // 88: mul r5.xyz, r3.w, r5.xyzx
    let t24 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r5.xyz;
    r5.x = t24.x;
    r5.y = t24.y;
    r5.z = t24.z;
    // 89: dp3 r3.w, r5.xyzx, r6.xyzx
    let t25 = dot(r5.xyz, r6.xyz);
    r3i.w = bitcast<i32>(t25);
    // 90: mad r5.xy, v8.xyxx, cb4[0].xyxx, cb4[0].zwzz
    let t26 = v8.xy * m.ext[0].xy + m.ext[0].zw;
    r5.x = t26.x;
    r5.y = t26.y;
    // 91: sample_indexable(texture2d) r4.w, r5.xyxx, t0.xzwy, s1
    let t27 = ac_sample(main_tex, 0u, r5.xy, vec4<f32>(0.0)).y;
    r4i.w = bitcast<i32>(t27);
    // 92: add r4.w, -r4.w, l(1.00000000e+00)
    let t28 = (-bitcast<f32>(r4i.w)) + 1.0;
    r4i.w = bitcast<i32>(t28);
    // 93: mad r5.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t29 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r5.x = t29.x;
    r5.y = t29.y;
    r5.z = t29.z;
    // 94: add r2.w, r2.w, l(-9.49999988e-01)
    let t30 = bitcast<f32>(r2i.w) + -0.95;
    r2i.w = bitcast<i32>(t30);
    // 95: mul_sat r2.w, r2.w, l(3.00000000e+00)
    let t31 = saturate(bitcast<f32>(r2i.w) * 3.0);
    r2i.w = bitcast<i32>(t31);
    // 96: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    let t32 = saturate(bitcast<f32>(r3i.w) * -0.3 + 0.15);
    r3i.w = bitcast<i32>(t32);
    // 97: max r2.w, r2.w, r3.w
    let t33 = max(bitcast<f32>(r2i.w), bitcast<f32>(r3i.w));
    r2i.w = bitcast<i32>(t33);
    // 98: mul r5.xyz, r2.w, r5.xyzx
    let t34 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r5.xyz;
    r5.x = t34.x;
    r5.y = t34.y;
    r5.z = t34.z;
    // 99: mul r5.xyz, r4.w, r5.xyzx
    let t35 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r5.xyz;
    r5.x = t35.x;
    r5.y = t35.y;
    r5.z = t35.z;
    // 100: mad r7.xy, v8.xyxx, cb4[10].xyxx, cb4[10].zwzz
    let t36 = v8.xy * m.ext[10].xy + m.ext[10].zw;
    r7i.x = bitcast<i32>(t36.x);
    r7i.y = bitcast<i32>(t36.y);
    // 101: sample_indexable(texture2d) r7.xyzw, r7.xyxx, t1.xyzw, s2
    let t37 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t37.x);
    r7i.y = bitcast<i32>(t37.y);
    r7i.z = bitcast<i32>(t37.z);
    r7i.w = bitcast<i32>(t37.w);
    // 102: mul r2.w, r7.y, cb4[8].w
    let t38 = bitcast<f32>(r7i.y) * m.ext[8].w;
    r2i.w = bitcast<i32>(t38);
    // 103: add r8.xyz, cb4[8].xyzx, -cb4[9].xyzx
    let t39 = m.ext[8].xyz + (-m.ext[9].xyz);
    r8i.x = bitcast<i32>(t39.x);
    r8i.y = bitcast<i32>(t39.y);
    r8i.z = bitcast<i32>(t39.z);
    // 104: mad r8.xyz, r2.w, r8.xyzx, cb4[9].xyzx
    let t40 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + m.ext[9].xyz;
    r8i.x = bitcast<i32>(t40.x);
    r8i.y = bitcast<i32>(t40.y);
    r8i.z = bitcast<i32>(t40.z);
    // 105: mul r2.w, r7.z, cb4[6].w
    let t41 = bitcast<f32>(r7i.z) * m.ext[6].w;
    r2i.w = bitcast<i32>(t41);
    // 106: add r9.xyz, -r8.xyzx, cb4[6].xyzx
    let t42 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + m.ext[6].xyz;
    r9i.x = bitcast<i32>(t42.x);
    r9i.y = bitcast<i32>(t42.y);
    r9i.z = bitcast<i32>(t42.z);
    // 107: mad r8.xyz, r2.w, r9.xyzx, r8.xyzx
    let t43 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t43.x);
    r8i.y = bitcast<i32>(t43.y);
    r8i.z = bitcast<i32>(t43.z);
    // 108: mad r7.yz, v8.xxyx, cb4[4].xxyx, cb4[4].zzwz
    let t44 = v8.xy * m.ext[4].xy + m.ext[4].zw;
    r7i.y = bitcast<i32>(t44.x);
    r7i.z = bitcast<i32>(t44.y);
    // 109: sample_indexable(texture2d) r7.yz, r7.yzyy, t2.yxzw, s3
    let t45 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec4<f32>(0.0)).xz;
    r7i.y = bitcast<i32>(t45.x);
    r7i.z = bitcast<i32>(t45.y);
    // 110: mul r2.w, r7.z, cb4[5].w
    let t46 = bitcast<f32>(r7i.z) * m.ext[5].w;
    r2i.w = bitcast<i32>(t46);
    // 111: add r9.xyz, -r8.xyzx, cb4[5].xyzx
    let t47 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + m.ext[5].xyz;
    r9i.x = bitcast<i32>(t47.x);
    r9i.y = bitcast<i32>(t47.y);
    r9i.z = bitcast<i32>(t47.z);
    // 112: mad r8.xyz, r2.w, r9.xyzx, r8.xyzx
    let t48 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t48.x);
    r8i.y = bitcast<i32>(t48.y);
    r8i.z = bitcast<i32>(t48.z);
    // 113: add r2.w, r7.w, l(-5.00000007e-02)
    let t49 = bitcast<f32>(r7i.w) + -0.05;
    r2i.w = bitcast<i32>(t49);
    // 114: mul_sat r2.w, r2.w, l(1.11111116e+00)
    let t50 = saturate(bitcast<f32>(r2i.w) * 1.1111112);
    r2i.w = bitcast<i32>(t50);
    // 115: mad r3.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t51 = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    r3i.w = bitcast<i32>(t51);
    // 116: mul r2.w, r2.w, r2.w
    let t52 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t52);
    // 117: mad r2.w, r3.w, r2.w, l(-1.00000000e+00)
    let t53 = bitcast<f32>(r3i.w) * bitcast<f32>(r2i.w) + -1.0;
    r2i.w = bitcast<i32>(t53);
    // 118: mul_sat r2.w, r2.w, l(-2.00000000e+00)
    let t54 = saturate(bitcast<f32>(r2i.w) * -2.0);
    r2i.w = bitcast<i32>(t54);
    // 119: mul r2.w, r2.w, cb4[3].w
    let t55 = bitcast<f32>(r2i.w) * m.ext[3].w;
    r2i.w = bitcast<i32>(t55);
    // 120: add r9.xyz, -r8.xyzx, cb4[3].xyzx
    let t56 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + m.ext[3].xyz;
    r9i.x = bitcast<i32>(t56.x);
    r9i.y = bitcast<i32>(t56.y);
    r9i.z = bitcast<i32>(t56.z);
    // 121: mad r9.xyz, r2.w, r9.xyzx, r8.xyzx
    let t57 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r9i.x = bitcast<i32>(t57.x);
    r9i.y = bitcast<i32>(t57.y);
    r9i.z = bitcast<i32>(t57.z);
    // 122: ne r7.zw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[14].zzzy
    let t58 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(0.0, 0.0) != m.ext[14].zy);
    r7i.z = t58.x;
    r7i.w = t58.y;
    // 123: movc r8.xyz, r7.z, r9.xyzx, r8.xyzx
    let t59 = select(r8i.xyz, r9i.xyz, (r7i.zzz != vec3<i32>(0i)));
    r8i.x = t59.x;
    r8i.y = t59.y;
    r8i.z = t59.z;
    // 124: mul r2.w, r7.x, cb4[2].w
    let t60 = bitcast<f32>(r7i.x) * m.ext[2].w;
    r2i.w = bitcast<i32>(t60);
    // 125: add r9.xyz, -r8.xyzx, cb4[2].xyzx
    let t61 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + m.ext[2].xyz;
    r9i.x = bitcast<i32>(t61.x);
    r9i.y = bitcast<i32>(t61.y);
    r9i.z = bitcast<i32>(t61.z);
    // 126: mad r9.xyz, r2.w, r9.xyzx, r8.xyzx
    let t62 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r9i.x = bitcast<i32>(t62.x);
    r9i.y = bitcast<i32>(t62.y);
    r9i.z = bitcast<i32>(t62.z);
    // 127: max r2.w, cb4[7].w, l(0.00000000e+00)
    let t63 = max(m.ext[7].w, 0.0);
    r2i.w = bitcast<i32>(t63);
    // 128: min r2.w, r2.w, l(8.99999976e-01)
    let t64 = min(bitcast<f32>(r2i.w), 0.9);
    r2i.w = bitcast<i32>(t64);
    // 129: mov r10.x, v5.x
    r10i.x = bitcast<i32>(v5.x);
    // 130: mov r10.y, v7.x
    r10i.y = bitcast<i32>(v7.x);
    // 131: mov r10.z, v6.x
    r10i.z = bitcast<i32>(v6.x);
    // 132: mov r11.x, v5.y
    r11i.x = bitcast<i32>(v5.y);
    // 133: mov r11.y, v7.y
    r11i.y = bitcast<i32>(v7.y);
    // 134: mov r11.z, v6.y
    r11i.z = bitcast<i32>(v6.y);
    // 135: mul r11.xyz, r0.z, r11.xyzx
    let t65 = r0.zzz * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t65.x);
    r11i.y = bitcast<i32>(t65.y);
    r11i.z = bitcast<i32>(t65.z);
    // 136: mad r10.xyz, r10.xyzx, r0.y, r11.xyzx
    let t66 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r10i.x = bitcast<i32>(t66.x);
    r10i.y = bitcast<i32>(t66.y);
    r10i.z = bitcast<i32>(t66.z);
    // 137: mov r11.x, v5.z
    r11i.x = bitcast<i32>(v5.z);
    // 138: mov r11.y, v7.z
    r11i.y = bitcast<i32>(v7.z);
    // 139: mov r11.z, v6.z
    r11i.z = bitcast<i32>(v6.z);
    // 140: mad r0.yzw, r11.xxyz, r0.w, r10.xxyz
    let t67 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r0i.y = bitcast<i32>(t67.x);
    r0.z = t67.y;
    r0i.w = bitcast<i32>(t67.z);
    // 141: dp3 r0.w, r0.yzwy, r0.yzwy
    let t68 = dot(vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)));
    r0i.w = bitcast<i32>(t68);
    // 142: max r0.w, r0.w, l(1.17549435e-38)
    let t69 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t69);
    // 143: rsq r0.w, r0.w
    let t70 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t70);
    // 144: mul r0.yz, r0.w, r0.yyzy
    let t71 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r0i.y), r0.z);
    r0i.y = bitcast<i32>(t71.x);
    r0.z = t71.y;
    // 145: mul r0.y, r0.y, cb4[14].x
    let t72 = bitcast<f32>(r0i.y) * m.ext[14].x;
    r0i.y = bitcast<i32>(t72);
    // 146: mul r10.x, r0.y, l(-9.99999978e-03)
    let t73 = bitcast<f32>(r0i.y) * -0.01;
    r10i.x = bitcast<i32>(t73);
    // 147: mul r0.y, r0.z, cb4[13].w
    let t74 = r0.z * m.ext[13].w;
    r0i.y = bitcast<i32>(t74);
    // 148: mul r10.y, r0.y, l(-1.00000001e-01)
    let t75 = bitcast<f32>(r0i.y) * -0.1;
    r10i.y = bitcast<i32>(t75);
    // 149: mul r0.yz, r1.z, cb0[6].xxyx
    let t76 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * vec4<f32>(g.light_dir.xyz, 0.0).xy;
    r0i.y = bitcast<i32>(t76.x);
    r0.z = t76.y;
    // 150: mul r0.y, r0.y, cb4[14].x
    let t77 = bitcast<f32>(r0i.y) * m.ext[14].x;
    r0i.y = bitcast<i32>(t77);
    // 151: mul r11.x, r0.y, l(9.99999978e-03)
    let t78 = bitcast<f32>(r0i.y) * 0.01;
    r11i.x = bitcast<i32>(t78);
    // 152: mul r0.y, r0.z, cb4[13].w
    let t79 = r0.z * m.ext[13].w;
    r0i.y = bitcast<i32>(t79);
    // 153: mul r11.y, r0.y, l(-5.00000007e-02)
    let t80 = bitcast<f32>(r0i.y) * -0.05;
    r11i.y = bitcast<i32>(t80);
    // 154: mad r0.y, cb4[13].y, l(-2.00000000e+00), l(2.00000000e+00)
    let t81 = m.ext[13].y * -2.0 + 2.0;
    r0i.y = bitcast<i32>(t81);
    // 155: add r0.z, -cb4[13].y, l(1.50000000e+00)
    r0.z = (-m.ext[13].y) + 1.5;
    // 156: round_ne r0.w, cb4[13].y
    let t82 = round(m.ext[13].y);
    r0i.w = bitcast<i32>(t82);
    // 157: add r0.z, -r0.y, r0.z
    r0.z = (-bitcast<f32>(r0i.y)) + r0.z;
    // 158: mad r12.y, r0.w, r0.z, r0.y
    let t83 = bitcast<f32>(r0i.w) * r0.z + bitcast<f32>(r0i.y);
    r12i.y = bitcast<i32>(t83);
    // 159: add r0.y, r12.y, l(-1.00000000e+00)
    let t84 = bitcast<f32>(r12i.y) + -1.0;
    r0i.y = bitcast<i32>(t84);
    // 160: mul r12.w, r0.y, l(-5.60000002e-01)
    let t85 = bitcast<f32>(r0i.y) * -0.56;
    r12i.w = bitcast<i32>(t85);
    // 161: dp3 r0.y, v9.xyzx, r2.xyzx
    let t86 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r0i.y = bitcast<i32>(t86);
    // 162: add r0.y, -r0.y, l(1.00000000e+00)
    let t87 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t87);
    // 163: max r0.y, r0.y, l(9.99999975e-05)
    let t88 = max(bitcast<f32>(r0i.y), 0.0001);
    r0i.y = bitcast<i32>(t88);
    // 164: log r0.y, r0.y
    let t89 = log2(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t89);
    // 165: mul r0.y, r0.y, cb4[13].x
    let t90 = bitcast<f32>(r0i.y) * m.ext[13].x;
    r0i.y = bitcast<i32>(t90);
    // 166: exp r0.y, r0.y
    let t91 = exp2(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t91);
    // 167: mul_sat r0.y, r0.y, cb4[14].w
    let t92 = saturate(bitcast<f32>(r0i.y) * m.ext[14].w);
    r0i.y = bitcast<i32>(t92);
    // 168: add r0.zw, r10.xxxy, r11.xxxy
    let t93 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) + vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y));
    r0.z = t93.x;
    r0i.w = bitcast<i32>(t93.y);
    // 169: add r0.w, r0.w, cb4[13].z
    let t94 = bitcast<f32>(r0i.w) + m.ext[13].z;
    r0i.w = bitcast<i32>(t94);
    // 170: mov r12.xz, l(1.00000000e+00, 0, 0, 0)
    let t95 = vec2<i32>(bitcast<i32>(1.0), 0i);
    r12i.x = t95.x;
    r12i.z = t95.y;
    // 171: mad r7.xz, v8.zzwz, r12.xxyx, r12.zzwz
    let t96 = v8.zw * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) + vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r7i.x = bitcast<i32>(t96.x);
    r7i.z = bitcast<i32>(t96.y);
    // 172: mad r0.zw, r0.zzzw, r12.xxxy, r7.xxxz
    let t97 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) + vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.z));
    r0.z = t97.x;
    r0i.w = bitcast<i32>(t97.y);
    // 173: sample_indexable(texture2d) r0.z, r0.zwzz, t3.yzxw, s4
    r0.z = ac_sample(line_tex, 3u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).x;
    // 174: mul r0.z, r0.z, r2.w
    r0.z = r0.z * bitcast<f32>(r2i.w);
    // 175: add r0.y, -r0.y, l(1.00000000e+00)
    let t98 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t98);
    // 176: mul r0.y, r0.y, r0.z
    let t99 = bitcast<f32>(r0i.y) * r0.z;
    r0i.y = bitcast<i32>(t99);
    // 177: add r0.z, -r7.y, l(1.00000000e+00)
    r0.z = (-bitcast<f32>(r7i.y)) + 1.0;
    // 178: mul r0.y, r0.z, r0.y
    let t100 = r0.z * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t100);
    // 179: movc r7.xyz, r7.w, r9.xyzx, r8.xyzx
    let t101 = select(r8i.xyz, r9i.xyz, (r7i.www != vec3<i32>(0i)));
    r7i.x = t101.x;
    r7i.y = t101.y;
    r7i.z = t101.z;
    // 180: add r8.xyz, -r7.xyzx, cb4[7].xyzx
    let t102 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + m.ext[7].xyz;
    r8i.x = bitcast<i32>(t102.x);
    r8i.y = bitcast<i32>(t102.y);
    r8i.z = bitcast<i32>(t102.z);
    // 181: mad r7.xyz, r0.y, r8.xyzx, r7.xyzx
    let t103 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t103.x);
    r7i.y = bitcast<i32>(t103.y);
    r7i.z = bitcast<i32>(t103.z);
    // 182: dp3 r0.z, r2.xyzx, r6.xyzx
    r0.z = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), r6.xyz);
    // 183: mul r0.w, cb4[12].w, l(3.00000012e-01)
    let t104 = m.ext[12].w * 0.3;
    r0i.w = bitcast<i32>(t104);
    // 184: max r0.w, r0.w, cb4[12].y
    let t105 = max(bitcast<f32>(r0i.w), m.ext[12].y);
    r0i.w = bitcast<i32>(t105);
    // 185: mad_sat r2.w, r0.z, l(-3.49999994e-01), l(9.49999988e-01)
    let t106 = saturate(r0.z * -0.35 + 0.95);
    r2i.w = bitcast<i32>(t106);
    // 186: mad r8.xyz, r7.xyzx, r2.w, -r7.xyzx
    let t107 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = bitcast<i32>(t107.x);
    r8i.y = bitcast<i32>(t107.y);
    r8i.z = bitcast<i32>(t107.z);
    // 187: mad r7.xyz, r0.w, r8.xyzx, r7.xyzx
    let t108 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t108.x);
    r7i.y = bitcast<i32>(t108.y);
    r7i.z = bitcast<i32>(t108.z);
    // 188: mad_sat r5.xyz, cb4[12].y, r5.xyzx, r7.xyzx
    let t109 = saturate(m.ext[12].yyy * r5.xyz + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r5.x = t109.x;
    r5.y = t109.y;
    r5.z = t109.z;
    // 189: mad r7.xyz, r5.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t110 = r5.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r7i.x = bitcast<i32>(t110.x);
    r7i.y = bitcast<i32>(t110.y);
    r7i.z = bitcast<i32>(t110.z);
    // 190: add r0.w, r7.y, r7.x
    let t111 = bitcast<f32>(r7i.y) + bitcast<f32>(r7i.x);
    r0i.w = bitcast<i32>(t111);
    // 191: add r0.w, r7.z, r0.w
    let t112 = bitcast<f32>(r7i.z) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t112);
    // 192: mad r8.xyz, r0.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t113 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t113.x);
    r8i.y = bitcast<i32>(t113.y);
    r8i.z = bitcast<i32>(t113.z);
    // 193: mad r0.w, r8.x, l(6.49999976e-01), l(1.00000000e+00)
    let t114 = bitcast<f32>(r8i.x) * 0.65 + 1.0;
    r0i.w = bitcast<i32>(t114);
    // 194: dp3 r2.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t115 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r2i.w = bitcast<i32>(t115);
    // 195: mul_sat r2.w, r2.w, l(1.00000000e+01)
    let t116 = saturate(bitcast<f32>(r2i.w) * 10.0);
    r2i.w = bitcast<i32>(t116);
    // 196: mad r3.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t117 = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    r3i.w = bitcast<i32>(t117);
    // 197: mul r2.w, r2.w, r2.w
    let t118 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t118);
    // 198: mul r2.w, r2.w, r3.w
    let t119 = bitcast<f32>(r2i.w) * bitcast<f32>(r3i.w);
    r2i.w = bitcast<i32>(t119);
    // 199: min r2.w, r2.w, l(1.00000000e+00)
    let t120 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t120);
    // 200: mad r9.xyz, cb0[6].xyzx, r1.z, -r2.xyzx
    let t121 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r9i.x = bitcast<i32>(t121.x);
    r9i.y = bitcast<i32>(t121.y);
    r9i.z = bitcast<i32>(t121.z);
    // 201: mad r9.xyz, r2.w, r9.xyzx, r2.xyzx
    let t122 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r9i.x = bitcast<i32>(t122.x);
    r9i.y = bitcast<i32>(t122.y);
    r9i.z = bitcast<i32>(t122.z);
    // 202: dp3 r1.z, r9.xyzx, r6.xyzx
    let t123 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), r6.xyz);
    r1i.z = bitcast<i32>(t123);
    // 203: mov_sat r2.w, r1.z
    let t124 = saturate(bitcast<f32>(r1i.z));
    r2i.w = bitcast<i32>(t124);
    // 204: add r3.w, -r4.w, l(1.00000000e+00)
    let t125 = (-bitcast<f32>(r4i.w)) + 1.0;
    r3i.w = bitcast<i32>(t125);
    // 205: mov_sat r4.w, r3.w
    let t126 = saturate(bitcast<f32>(r3i.w));
    r4i.w = bitcast<i32>(t126);
    // 206: add r5.w, -r4.w, l(1.00000000e+00)
    r5.w = (-bitcast<f32>(r4i.w)) + 1.0;
    // 207: mul r2.w, r2.w, r5.w
    let t127 = bitcast<f32>(r2i.w) * r5.w;
    r2i.w = bitcast<i32>(t127);
    // 208: mul r2.w, r2.w, l(9.52381015e-01)
    let t128 = bitcast<f32>(r2i.w) * 0.952381;
    r2i.w = bitcast<i32>(t128);
    // 209: sample_c_lz_indexable(texture2d) r5.w, v4.xyxx, t5.x, s0, v4.z
    r5.w = ac_shadow;
    // 210: add r7.w, -cb3[27].x, l(1.00000000e+00)
    let t129 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r7i.w = bitcast<i32>(t129);
    // 211: mad r5.w, r5.w, cb3[27].x, r7.w
    r5.w = r5.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r7i.w);
    // 212: ge r7.w, l(0.00000000e+00), v4.z
    r7i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 213: ge r8.x, v4.z, l(1.00000000e+00)
    r8i.x = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 214: or r7.w, r7.w, r8.x
    r7i.w = r7i.w | r8i.x;
    // 215: movc r5.w, r7.w, l(1.00000000e+00), r5.w
    r5.w = select(r5.w, 1.0, (r7i.w != i32(0i)));
    // 216: mul r5.w, r5.w, cb2[11].z
    r5.w = r5.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 217: sample_indexable(texture2d) r2.w, r2.w, t4.xzwy, s5
    let t130 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)), 0.0).y;
    r2i.w = bitcast<i32>(t130);
    // 218: div r1.xy, r1.xyxx, v1.w
    let t131 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) / v1.ww;
    r1i.x = bitcast<i32>(t131.x);
    r1i.y = bitcast<i32>(t131.y);
    // 219: min r7.w, cb0[11].x, cb2[11].y
    let t132 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r7i.w = bitcast<i32>(t132);
    // 220: ftoi r7.w, r7.w
    r7i.w = i32(bitcast<f32>(r7i.w));
    // 221: add r9.xyz, v2.xyzx, -cb0[20].xyzx
    let t133 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r9i.x = bitcast<i32>(t133.x);
    r9i.y = bitcast<i32>(t133.y);
    r9i.z = bitcast<i32>(t133.z);
    // 222: dp3 r8.x, r9.xyzx, r9.xyzx
    let t134 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r8i.x = bitcast<i32>(t134);
    // 223: mad_sat r8.x, r8.x, cb3[31].x, cb3[31].y
    let t135 = saturate(bitcast<f32>(r8i.x) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r8i.x = bitcast<i32>(t135);
    // 224: mov r9.xyz, l(0, 0, 0, 0)
    let t136 = vec3<i32>(0i, 0i, 0i);
    r9i.x = t136.x;
    r9i.y = t136.y;
    r9i.z = t136.z;
    // 225: mov r8.w, l(0)
    r8i.w = 0i;
    // 226: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 227: uge r9.w, r8.w, r7.w
        r9i.w = select(i32(0i), i32(-1i), bitcast<u32>(r8i.w) >= bitcast<u32>(r7i.w));
        // 228: breakp_nz r9.w
        if (r9i.w != 0i) { break; }
        // 229: ushr r9.w, r8.w, l(2)
        r9i.w = bitcast<i32>(bitcast<u32>(r8i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 230: and r10.x, r8.w, l(3)
        r10i.x = r8i.w & 3i;
        // 231: dp4 r9.w, cb2[r9.w + 12].xyzw, icb[r10.x + 0].xyzw
        let t137 = dot(ac_per_draw(r9i.w + 12).xyzw, ac_hair_icb[r10i.x + 0].xyzw);
        r9i.w = bitcast<i32>(t137);
        // 232: ftoi r9.w, r9.w
        r9i.w = i32(bitcast<f32>(r9i.w));
        // 233: mad r10.xyz, -v2.xyzx, cb1[r9.w + 0].w, cb1[r9.w + 0].xyzx
        let t138 = (-v2.xyz) * ac_add_light(i, r9i.w, 0).www + ac_add_light(i, r9i.w, 0).xyz;
        r10i.x = bitcast<i32>(t138.x);
        r10i.y = bitcast<i32>(t138.y);
        r10i.z = bitcast<i32>(t138.z);
        // 234: dp3 r10.w, r10.xyzx, r10.xyzx
        let t139 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r10i.w = bitcast<i32>(t139);
        // 235: max r10.w, r10.w, l(6.10351563e-05)
        let t140 = max(bitcast<f32>(r10i.w), 6.1035156e-5);
        r10i.w = bitcast<i32>(t140);
        // 236: rsq r11.x, r10.w
        let t141 = inverseSqrt(bitcast<f32>(r10i.w));
        r11i.x = bitcast<i32>(t141);
        // 237: mul r10.xyz, r10.xyzx, r11.x
        let t142 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x));
        r10i.x = bitcast<i32>(t142.x);
        r10i.y = bitcast<i32>(t142.y);
        r10i.z = bitcast<i32>(t142.z);
        // 238: rcp r11.x, r10.w
        let t143 = 1.0 / bitcast<f32>(r10i.w);
        r11i.x = bitcast<i32>(t143);
        // 239: mul r10.w, r10.w, cb1[r9.w + 512].x
        let t144 = bitcast<f32>(r10i.w) * ac_add_light(i, r9i.w, 512).x;
        r10i.w = bitcast<i32>(t144);
        // 240: mad r10.w, -r10.w, r10.w, l(1.00000000e+00)
        let t145 = (-bitcast<f32>(r10i.w)) * bitcast<f32>(r10i.w) + 1.0;
        r10i.w = bitcast<i32>(t145);
        // 241: max r10.w, r10.w, l(0.00000000e+00)
        let t146 = max(bitcast<f32>(r10i.w), 0.0);
        r10i.w = bitcast<i32>(t146);
        // 242: mul r10.w, r10.w, r10.w
        let t147 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t147);
        // 243: mul r10.w, r10.w, r11.x
        let t148 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t148);
        // 244: dp3 r11.x, cb1[r9.w + 768].xyzx, r10.xyzx
        let t149 = dot(ac_add_light(i, r9i.w, 768).xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r11i.x = bitcast<i32>(t149);
        // 245: mad_sat r11.x, r11.x, cb1[r9.w + 512].z, cb1[r9.w + 512].w
        let t150 = saturate(bitcast<f32>(r11i.x) * ac_add_light(i, r9i.w, 512).z + ac_add_light(i, r9i.w, 512).w);
        r11i.x = bitcast<i32>(t150);
        // 246: mul r11.x, r11.x, r11.x
        let t151 = bitcast<f32>(r11i.x) * bitcast<f32>(r11i.x);
        r11i.x = bitcast<i32>(t151);
        // 247: mul r10.w, r10.w, r11.x
        let t152 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t152);
        // 248: ftoi r11.x, cb3[r9.w + 33].w
        r11i.x = i32(ac_add_shadow(r9i.w, 33).w);
        // 249: ige r11.y, r11.x, l(0)
        r11i.y = select(i32(0i), i32(-1i), r11i.x >= 0i);
        // 250: if_nz r11.y
        if (r11i.y != 0i) {
            // 251: ne r11.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r9.w + 33].z
            r11i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r9i.w, 33).z);
            // 252: if_nz r11.y
            if (r11i.y != 0i) {
                // 253: ge r11.yzw, |r10.zzzy|, |r10.xxyx|
                let t153 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) >= abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))));
                r11i.y = t153.x;
                r11i.z = t153.y;
                r11i.w = t153.z;
                // 254: and r11.y, r11.z, r11.y
                r11i.y = r11i.z & r11i.y;
                // 255: lt r12.xyz, -r10.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t154 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t154.x;
                r12i.y = t154.y;
                r12i.z = t154.z;
                // 256: movc r12.xy, r12.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t155 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r12i.x = t155.x;
                r12i.y = t155.y;
                // 257: and r11.z, r12.z, l(1065353216)
                r11i.z = r12i.z & 1065353216i;
                // 258: movc r11.z, r11.w, r12.y, r11.z
                r11i.z = select(r11i.z, r12i.y, (r11i.w != i32(0i)));
                // 259: movc r11.y, r11.y, r12.x, r11.z
                r11i.y = select(r11i.z, r12i.x, (r11i.y != i32(0i)));
                // 260: round_z r11.z, cb3[r9.w + 33].w
                let t156 = trunc(ac_add_shadow(r9i.w, 33).w);
                r11i.z = bitcast<i32>(t156);
                // 261: add r11.y, r11.y, r11.z
                let t157 = bitcast<f32>(r11i.y) + bitcast<f32>(r11i.z);
                r11i.y = bitcast<i32>(t157);
                // 262: ftoi r11.x, r11.y
                r11i.x = i32(bitcast<f32>(r11i.y));
                // 263: endif
            }
            // 264: ishl r11.x, r11.x, l(2)
            r11i.x = r11i.x << (bitcast<u32>(2i) & u32(31u));
            // 265: mul r12.xyzw, v2.y, cb3[r11.x + 290].xyzw
            let t158 = v2.yyyy * ac_add_shadow(r11i.x, 290).xyzw;
            r12i.x = bitcast<i32>(t158.x);
            r12i.y = bitcast<i32>(t158.y);
            r12i.z = bitcast<i32>(t158.z);
            r12i.w = bitcast<i32>(t158.w);
            // 266: mad r12.xyzw, cb3[r11.x + 289].xyzw, v2.x, r12.xyzw
            let t159 = ac_add_shadow(r11i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t159.x);
            r12i.y = bitcast<i32>(t159.y);
            r12i.z = bitcast<i32>(t159.z);
            r12i.w = bitcast<i32>(t159.w);
            // 267: mad r12.xyzw, cb3[r11.x + 291].xyzw, v2.z, r12.xyzw
            let t160 = ac_add_shadow(r11i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t160.x);
            r12i.y = bitcast<i32>(t160.y);
            r12i.z = bitcast<i32>(t160.z);
            r12i.w = bitcast<i32>(t160.w);
            // 268: add r11.xyzw, r12.xyzw, cb3[r11.x + 292].xyzw
            let t161 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + ac_add_shadow(r11i.x, 292).xyzw;
            r11i.x = bitcast<i32>(t161.x);
            r11i.y = bitcast<i32>(t161.y);
            r11i.z = bitcast<i32>(t161.z);
            r11i.w = bitcast<i32>(t161.w);
            // 269: div r11.xyz, r11.xyzx, r11.w
            let t162 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) / vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t162.x);
            r11i.y = bitcast<i32>(t162.y);
            r11i.z = bitcast<i32>(t162.z);
            // 270: sample_c_lz_indexable(texture2d) r11.x, r11.xyxx, t6.x, s0, r11.z
            let t163 = 1.0;
            r11i.x = bitcast<i32>(t163);
            // 271: add r11.y, l(1.00000000e+00), -cb3[r9.w + 33].x
            let t164 = 1.0 + (-ac_add_shadow(r9i.w, 33).x);
            r11i.y = bitcast<i32>(t164);
            // 272: mad r11.x, r11.x, cb3[r9.w + 33].x, r11.y
            let t165 = bitcast<f32>(r11i.x) * ac_add_shadow(r9i.w, 33).x + bitcast<f32>(r11i.y);
            r11i.x = bitcast<i32>(t165);
            // 273: ge r11.y, l(0.00000000e+00), r11.z
            r11i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r11i.z));
            // 274: ge r11.z, r11.z, l(1.00000000e+00)
            r11i.z = select(i32(0i), i32(-1i), bitcast<f32>(r11i.z) >= 1.0);
            // 275: or r11.y, r11.z, r11.y
            r11i.y = r11i.z | r11i.y;
            // 276: movc r11.x, r11.y, l(1.00000000e+00), r11.x
            r11i.x = select(r11i.x, bitcast<i32>(1.0), (r11i.y != i32(0i)));
            // 277: else
        } else {
            // 278: mov r11.x, l(1.00000000e+00)
            r11i.x = bitcast<i32>(1.0);
            // 279: endif
        }
        // 280: add r11.y, -r11.x, l(1.00000000e+00)
        let t166 = (-bitcast<f32>(r11i.x)) + 1.0;
        r11i.y = bitcast<i32>(t166);
        // 281: mad r11.x, r8.x, r11.y, r11.x
        let t167 = bitcast<f32>(r8i.x) * bitcast<f32>(r11i.y) + bitcast<f32>(r11i.x);
        r11i.x = bitcast<i32>(t167);
        // 282: and r11.y, cb2[10].x, cb1[r9.w + 1280].x
        r11i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r9i.w, 1280).x);
        // 283: mul r10.w, r10.w, r11.x
        let t168 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t168);
        // 284: mul r11.xzw, r10.w, cb1[r9.w + 256].xxyz
        let t169 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * ac_add_light(i, r9i.w, 256).xyz;
        r11i.x = bitcast<i32>(t169.x);
        r11i.z = bitcast<i32>(t169.y);
        r11i.w = bitcast<i32>(t169.z);
        // 285: dp3_sat r9.w, r6.xyzx, r10.xyzx
        let t170 = saturate(dot(r6.xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))));
        r9i.w = bitcast<i32>(t170);
        // 286: mad r10.xyz, r11.xzwx, r9.w, r9.xyzx
        let t171 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r10i.x = bitcast<i32>(t171.x);
        r10i.y = bitcast<i32>(t171.y);
        r10i.z = bitcast<i32>(t171.z);
        // 287: movc r9.xyz, r11.y, r10.xyzx, r9.xyzx
        let t172 = select(r9i.xyz, r10i.xyz, (r11i.yyy != vec3<i32>(0i)));
        r9i.x = t172.x;
        r9i.y = t172.y;
        r9i.z = t172.z;
        // 288: iadd r8.w, r8.w, l(1)
        r8i.w = r8i.w + 1i;
        // 289: endloop
    }
    // 290: mov r10.xyz, l(0, 0, 0, 0)
    let t173 = vec3<i32>(0i, 0i, 0i);
    r10i.x = t173.x;
    r10i.y = t173.y;
    r10i.z = t173.z;
    // 291: mov r8.w, l(0)
    r8i.w = 0i;
    // 292: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 293: uge r9.w, r8.w, r7.w
        r9i.w = select(i32(0i), i32(-1i), bitcast<u32>(r8i.w) >= bitcast<u32>(r7i.w));
        // 294: breakp_nz r9.w
        if (r9i.w != 0i) { break; }
        // 295: ushr r9.w, r8.w, l(2)
        r9i.w = bitcast<i32>(bitcast<u32>(r8i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 296: and r10.w, r8.w, l(3)
        r10i.w = r8i.w & 3i;
        // 297: dp4 r9.w, cb2[r9.w + 12].xyzw, icb[r10.w + 0].xyzw
        let t174 = dot(ac_per_draw(r9i.w + 12).xyzw, ac_hair_icb[r10i.w + 0].xyzw);
        r9i.w = bitcast<i32>(t174);
        // 298: ftoi r9.w, r9.w
        r9i.w = i32(bitcast<f32>(r9i.w));
        // 299: mad r11.xyz, -v2.xyzx, cb1[r9.w + 0].w, cb1[r9.w + 0].xyzx
        let t175 = (-v2.xyz) * ac_add_light(i, r9i.w, 0).www + ac_add_light(i, r9i.w, 0).xyz;
        r11i.x = bitcast<i32>(t175.x);
        r11i.y = bitcast<i32>(t175.y);
        r11i.z = bitcast<i32>(t175.z);
        // 300: dp3 r10.w, r11.xyzx, r11.xyzx
        let t176 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r10i.w = bitcast<i32>(t176);
        // 301: max r10.w, r10.w, l(6.10351563e-05)
        let t177 = max(bitcast<f32>(r10i.w), 6.1035156e-5);
        r10i.w = bitcast<i32>(t177);
        // 302: rsq r11.w, r10.w
        let t178 = inverseSqrt(bitcast<f32>(r10i.w));
        r11i.w = bitcast<i32>(t178);
        // 303: mul r11.xyz, r11.w, r11.xyzx
        let t179 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
        r11i.x = bitcast<i32>(t179.x);
        r11i.y = bitcast<i32>(t179.y);
        r11i.z = bitcast<i32>(t179.z);
        // 304: rcp r11.w, r10.w
        let t180 = 1.0 / bitcast<f32>(r10i.w);
        r11i.w = bitcast<i32>(t180);
        // 305: mul r10.w, r10.w, cb1[r9.w + 512].x
        let t181 = bitcast<f32>(r10i.w) * ac_add_light(i, r9i.w, 512).x;
        r10i.w = bitcast<i32>(t181);
        // 306: mad r10.w, -r10.w, r10.w, l(1.00000000e+00)
        let t182 = (-bitcast<f32>(r10i.w)) * bitcast<f32>(r10i.w) + 1.0;
        r10i.w = bitcast<i32>(t182);
        // 307: max r10.w, r10.w, l(0.00000000e+00)
        let t183 = max(bitcast<f32>(r10i.w), 0.0);
        r10i.w = bitcast<i32>(t183);
        // 308: mul r10.w, r10.w, r10.w
        let t184 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t184);
        // 309: mul r10.w, r10.w, r11.w
        let t185 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t185);
        // 310: dp3 r11.w, cb1[r9.w + 768].xyzx, r11.xyzx
        let t186 = dot(ac_add_light(i, r9i.w, 768).xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r11i.w = bitcast<i32>(t186);
        // 311: mad_sat r11.w, r11.w, cb1[r9.w + 512].z, cb1[r9.w + 512].w
        let t187 = saturate(bitcast<f32>(r11i.w) * ac_add_light(i, r9i.w, 512).z + ac_add_light(i, r9i.w, 512).w);
        r11i.w = bitcast<i32>(t187);
        // 312: mul r11.w, r11.w, r11.w
        let t188 = bitcast<f32>(r11i.w) * bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t188);
        // 313: mul r10.w, r10.w, r11.w
        let t189 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t189);
        // 314: ftoi r11.w, cb3[r9.w + 33].w
        r11i.w = i32(ac_add_shadow(r9i.w, 33).w);
        // 315: ige r12.x, r11.w, l(0)
        r12i.x = select(i32(0i), i32(-1i), r11i.w >= 0i);
        // 316: if_nz r12.x
        if (r12i.x != 0i) {
            // 317: ne r12.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r9.w + 33].z
            r12i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r9i.w, 33).z);
            // 318: if_nz r12.x
            if (r12i.x != 0i) {
                // 319: ge r12.xyz, |r11.zzyz|, |r11.xyxx|
                let t190 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.z), bitcast<f32>(r11i.y))) >= abs(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))));
                r12i.x = t190.x;
                r12i.y = t190.y;
                r12i.z = t190.z;
                // 320: and r12.x, r12.y, r12.x
                r12i.x = r12i.y & r12i.x;
                // 321: lt r13.xyz, -r11.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t191 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r13i.x = t191.x;
                r13i.y = t191.y;
                r13i.z = t191.z;
                // 322: movc r12.yw, r13.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t192 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r13i.xy != vec2<i32>(0i)));
                r12i.y = t192.x;
                r12i.w = t192.y;
                // 323: and r13.x, r13.z, l(1065353216)
                r13i.x = r13i.z & 1065353216i;
                // 324: movc r12.z, r12.z, r12.w, r13.x
                r12i.z = select(r13i.x, r12i.w, (r12i.z != i32(0i)));
                // 325: movc r12.x, r12.x, r12.y, r12.z
                r12i.x = select(r12i.z, r12i.y, (r12i.x != i32(0i)));
                // 326: round_z r12.y, cb3[r9.w + 33].w
                let t193 = trunc(ac_add_shadow(r9i.w, 33).w);
                r12i.y = bitcast<i32>(t193);
                // 327: add r12.x, r12.x, r12.y
                let t194 = bitcast<f32>(r12i.x) + bitcast<f32>(r12i.y);
                r12i.x = bitcast<i32>(t194);
                // 328: ftoi r11.w, r12.x
                r11i.w = i32(bitcast<f32>(r12i.x));
                // 329: endif
            }
            // 330: ishl r11.w, r11.w, l(2)
            r11i.w = r11i.w << (bitcast<u32>(2i) & u32(31u));
            // 331: mul r12.xyzw, v2.y, cb3[r11.w + 290].xyzw
            let t195 = v2.yyyy * ac_add_shadow(r11i.w, 290).xyzw;
            r12i.x = bitcast<i32>(t195.x);
            r12i.y = bitcast<i32>(t195.y);
            r12i.z = bitcast<i32>(t195.z);
            r12i.w = bitcast<i32>(t195.w);
            // 332: mad r12.xyzw, cb3[r11.w + 289].xyzw, v2.x, r12.xyzw
            let t196 = ac_add_shadow(r11i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t196.x);
            r12i.y = bitcast<i32>(t196.y);
            r12i.z = bitcast<i32>(t196.z);
            r12i.w = bitcast<i32>(t196.w);
            // 333: mad r12.xyzw, cb3[r11.w + 291].xyzw, v2.z, r12.xyzw
            let t197 = ac_add_shadow(r11i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t197.x);
            r12i.y = bitcast<i32>(t197.y);
            r12i.z = bitcast<i32>(t197.z);
            r12i.w = bitcast<i32>(t197.w);
            // 334: add r12.xyzw, r12.xyzw, cb3[r11.w + 292].xyzw
            let t198 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + ac_add_shadow(r11i.w, 292).xyzw;
            r12i.x = bitcast<i32>(t198.x);
            r12i.y = bitcast<i32>(t198.y);
            r12i.z = bitcast<i32>(t198.z);
            r12i.w = bitcast<i32>(t198.w);
            // 335: div r12.xyz, r12.xyzx, r12.w
            let t199 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) / vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t199.x);
            r12i.y = bitcast<i32>(t199.y);
            r12i.z = bitcast<i32>(t199.z);
            // 336: sample_c_lz_indexable(texture2d) r11.w, r12.xyxx, t6.x, s0, r12.z
            let t200 = 1.0;
            r11i.w = bitcast<i32>(t200);
            // 337: add r12.x, l(1.00000000e+00), -cb3[r9.w + 33].x
            let t201 = 1.0 + (-ac_add_shadow(r9i.w, 33).x);
            r12i.x = bitcast<i32>(t201);
            // 338: mad r11.w, r11.w, cb3[r9.w + 33].x, r12.x
            let t202 = bitcast<f32>(r11i.w) * ac_add_shadow(r9i.w, 33).x + bitcast<f32>(r12i.x);
            r11i.w = bitcast<i32>(t202);
            // 339: ge r12.x, l(0.00000000e+00), r12.z
            r12i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r12i.z));
            // 340: ge r12.y, r12.z, l(1.00000000e+00)
            r12i.y = select(i32(0i), i32(-1i), bitcast<f32>(r12i.z) >= 1.0);
            // 341: or r12.x, r12.y, r12.x
            r12i.x = r12i.y | r12i.x;
            // 342: movc r11.w, r12.x, l(1.00000000e+00), r11.w
            r11i.w = select(r11i.w, bitcast<i32>(1.0), (r12i.x != i32(0i)));
            // 343: else
        } else {
            // 344: mov r11.w, l(1.00000000e+00)
            r11i.w = bitcast<i32>(1.0);
            // 345: endif
        }
        // 346: add r12.x, -r11.w, l(1.00000000e+00)
        let t203 = (-bitcast<f32>(r11i.w)) + 1.0;
        r12i.x = bitcast<i32>(t203);
        // 347: mad r11.w, r8.x, r12.x, r11.w
        let t204 = bitcast<f32>(r8i.x) * bitcast<f32>(r12i.x) + bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t204);
        // 348: and r12.x, cb2[10].x, cb1[r9.w + 1280].x
        r12i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r9i.w, 1280).x);
        // 349: mul r10.w, r10.w, r11.w
        let t205 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t205);
        // 350: mul r12.yzw, r10.w, cb1[r9.w + 256].xxyz
        let t206 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * ac_add_light(i, r9i.w, 256).xyz;
        r12i.y = bitcast<i32>(t206.x);
        r12i.z = bitcast<i32>(t206.y);
        r12i.w = bitcast<i32>(t206.z);
        // 351: dp3 r9.w, r11.xyzx, r6.xyzx
        let t207 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r6.xyz);
        r9i.w = bitcast<i32>(t207);
        // 352: mad r9.w, r9.w, l(5.00000000e-01), l(5.00000000e-01)
        let t208 = bitcast<f32>(r9i.w) * 0.5 + 0.5;
        r9i.w = bitcast<i32>(t208);
        // 353: mad r11.xyz, r9.w, r12.yzwy, r10.xyzx
        let t209 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r11i.x = bitcast<i32>(t209.x);
        r11i.y = bitcast<i32>(t209.y);
        r11i.z = bitcast<i32>(t209.z);
        // 354: movc r10.xyz, r12.x, r11.xyzx, r10.xyzx
        let t210 = select(r10i.xyz, r11i.xyz, (r12i.xxx != vec3<i32>(0i)));
        r10i.x = t210.x;
        r10i.y = t210.y;
        r10i.z = t210.z;
        // 355: iadd r8.w, r8.w, l(1)
        r8i.w = r8i.w + 1i;
        // 356: endloop
    }
    // 357: add r10.xyz, -r9.xyzx, r10.xyzx
    let t211 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t211.x);
    r10i.y = bitcast<i32>(t211.y);
    r10i.z = bitcast<i32>(t211.z);
    // 358: mad r9.xyz, r10.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r9.xyzx
    let t212 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t212.x);
    r9i.y = bitcast<i32>(t212.y);
    r9i.z = bitcast<i32>(t212.z);
    // 359: log r10.xyz, r9.xyzx
    let t213 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r10i.x = bitcast<i32>(t213.x);
    r10i.y = bitcast<i32>(t213.y);
    r10i.z = bitcast<i32>(t213.z);
    // 360: mul r10.xyz, r10.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t214 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r10i.x = bitcast<i32>(t214.x);
    r10i.y = bitcast<i32>(t214.y);
    r10i.z = bitcast<i32>(t214.z);
    // 361: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t215 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t215.x);
    r10i.y = bitcast<i32>(t215.y);
    r10i.z = bitcast<i32>(t215.z);
    // 362: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t216 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t216.x);
    r10i.y = bitcast<i32>(t216.y);
    r10i.z = bitcast<i32>(t216.z);
    // 363: mov_sat r9.xyz, r9.xyzx
    let t217 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t217.x);
    r9i.y = bitcast<i32>(t217.y);
    r9i.z = bitcast<i32>(t217.z);
    // 364: add r9.xyz, r10.xyzx, r9.xyzx
    let t218 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t218.x);
    r9i.y = bitcast<i32>(t218.y);
    r9i.z = bitcast<i32>(t218.z);
    // 365: dp3 r7.w, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t219 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t219);
    // 366: add r8.x, -r2.w, l(1.00000000e+00)
    let t220 = (-bitcast<f32>(r2i.w)) + 1.0;
    r8i.x = bitcast<i32>(t220);
    // 367: mad_sat r8.x, r5.w, r8.x, r7.w
    let t221 = saturate(r5.w * bitcast<f32>(r8i.x) + bitcast<f32>(r7i.w));
    r8i.x = bitcast<i32>(t221);
    // 368: add r10.xy, r8.x, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t222 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) + vec2<f32>(-0.7, -0.3);
    r10i.x = bitcast<i32>(t222.x);
    r10i.y = bitcast<i32>(t222.y);
    // 369: mul_sat r10.xy, r10.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t223 = saturate(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r10i.x = bitcast<i32>(t223.x);
    r10i.y = bitcast<i32>(t223.y);
    // 370: mad r10.zw, r10.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t224 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r10i.z = bitcast<i32>(t224.x);
    r10i.w = bitcast<i32>(t224.y);
    // 371: mul r10.xy, r10.xyxx, r10.xyxx
    let t225 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y));
    r10i.x = bitcast<i32>(t225.x);
    r10i.y = bitcast<i32>(t225.y);
    // 372: mul r10.xy, r10.xyxx, r10.zwzz
    let t226 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t226.x);
    r10i.y = bitcast<i32>(t226.y);
    // 373: min r10.xy, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t227 = min(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)), vec2<f32>(1.0, 1.0));
    r10i.x = bitcast<i32>(t227.x);
    r10i.y = bitcast<i32>(t227.y);
    // 374: max r8.w, r2.w, r10.x
    let t228 = max(bitcast<f32>(r2i.w), bitcast<f32>(r10i.x));
    r8i.w = bitcast<i32>(t228);
    // 375: mad r11.xyz, r4.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t229 = r4.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r11i.x = bitcast<i32>(t229.x);
    r11i.y = bitcast<i32>(t229.y);
    r11i.z = bitcast<i32>(t229.z);
    // 376: max r11.xyz, r11.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t230 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r11i.x = bitcast<i32>(t230.x);
    r11i.y = bitcast<i32>(t230.y);
    r11i.z = bitcast<i32>(t230.z);
    // 377: min r11.xyz, r11.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t231 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r11i.x = bitcast<i32>(t231.x);
    r11i.y = bitcast<i32>(t231.y);
    r11i.z = bitcast<i32>(t231.z);
    // 378: add r11.xyz, r2.xyzx, r11.xyzx
    let t232 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t232.x);
    r11i.y = bitcast<i32>(t232.y);
    r11i.z = bitcast<i32>(t232.z);
    // 379: dp3 r9.w, r11.xyzx, r11.xyzx
    let t233 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r9i.w = bitcast<i32>(t233);
    // 380: max r9.w, r9.w, l(1.17549435e-38)
    let t234 = max(bitcast<f32>(r9i.w), 1.1754944e-38);
    r9i.w = bitcast<i32>(t234);
    // 381: rsq r9.w, r9.w
    let t235 = inverseSqrt(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t235);
    // 382: mul r11.xyz, r9.w, r11.xyzx
    let t236 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t236.x);
    r11i.y = bitcast<i32>(t236.y);
    r11i.z = bitcast<i32>(t236.z);
    // 383: dp3 r9.w, r6.xyzx, r11.xyzx
    let t237 = dot(r6.xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r9i.w = bitcast<i32>(t237);
    // 384: add r11.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t238 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r11i.x = bitcast<i32>(t238.x);
    r11i.y = bitcast<i32>(t238.y);
    r11i.z = bitcast<i32>(t238.z);
    r11i.w = bitcast<i32>(t238.w);
    // 385: dp3 r10.z, r11.yzwy, r11.yzwy
    let t239 = dot(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r10i.z = bitcast<i32>(t239);
    // 386: sqrt r10.z, r10.z
    let t240 = sqrt(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t240);
    // 387: div_sat r10.z, r11.x, r10.z
    let t241 = saturate(bitcast<f32>(r11i.x) / bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t241);
    // 388: add r10.zw, r10.z, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t242 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) + vec2<f32>(-0.5000076, -0.7499962);
    r10i.z = bitcast<i32>(t242.x);
    r10i.w = bitcast<i32>(t242.y);
    // 389: mul r10.zw, r10.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t243 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r10i.z = bitcast<i32>(t243.x);
    r10i.w = bitcast<i32>(t243.y);
    // 390: mov_sat r10.z, r10.z
    let t244 = saturate(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t244);
    // 391: mul r11.x, r10.z, l(5.00000000e-01)
    let t245 = bitcast<f32>(r10i.z) * 0.5;
    r11i.x = bitcast<i32>(t245);
    // 392: max r10.w, r10.w, l(0.00000000e+00)
    let t246 = max(bitcast<f32>(r10i.w), 0.0);
    r10i.w = bitcast<i32>(t246);
    // 393: mad r10.z, -r10.z, l(5.00000000e-01), l(1.00000000e+00)
    let t247 = (-bitcast<f32>(r10i.z)) * 0.5 + 1.0;
    r10i.z = bitcast<i32>(t247);
    // 394: mad r10.z, r10.w, r10.z, r11.x
    let t248 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z) + bitcast<f32>(r11i.x);
    r10i.z = bitcast<i32>(t248);
    // 395: mul r10.w, r10.z, l(7.73993805e-02)
    let t249 = bitcast<f32>(r10i.z) * 0.07739938;
    r10i.w = bitcast<i32>(t249);
    // 396: add r11.x, r10.z, l(5.49999997e-02)
    let t250 = bitcast<f32>(r10i.z) + 0.055;
    r11i.x = bitcast<i32>(t250);
    // 397: mul r11.x, r11.x, l(9.47867334e-01)
    let t251 = bitcast<f32>(r11i.x) * 0.94786733;
    r11i.x = bitcast<i32>(t251);
    // 398: log r11.x, r11.x
    let t252 = log2(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t252);
    // 399: mul r11.x, r11.x, l(2.40000010e+00)
    let t253 = bitcast<f32>(r11i.x) * 2.4;
    r11i.x = bitcast<i32>(t253);
    // 400: exp r11.x, r11.x
    let t254 = exp2(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t254);
    // 401: ge r10.z, l(4.04499993e-02), r10.z
    r10i.z = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r10i.z));
    // 402: movc r10.z, r10.z, r10.w, r11.x
    r10i.z = select(r11i.x, r10i.w, (r10i.z != i32(0i)));
    // 403: mad r10.w, -r10.z, l(-5.00000000e-01), r9.w
    let t255 = (-bitcast<f32>(r10i.z)) * -0.5 + bitcast<f32>(r9i.w);
    r10i.w = bitcast<i32>(t255);
    // 404: mad r11.x, -r10.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t256 = (-bitcast<f32>(r10i.z)) * -0.5 + 1.0;
    r11i.x = bitcast<i32>(t256);
    // 405: div r10.w, r10.w, r11.x
    let t257 = bitcast<f32>(r10i.w) / bitcast<f32>(r11i.x);
    r10i.w = bitcast<i32>(t257);
    // 406: add r11.x, r10.w, l(2.00000003e-01)
    let t258 = bitcast<f32>(r10i.w) + 0.2;
    r11i.x = bitcast<i32>(t258);
    // 407: mul r11.x, r11.x, l(7.69230783e-01)
    let t259 = bitcast<f32>(r11i.x) * 0.7692308;
    r11i.x = bitcast<i32>(t259);
    // 408: mul r10.w, r10.w, l(7.69230783e-01)
    let t260 = bitcast<f32>(r10i.w) * 0.7692308;
    r10i.w = bitcast<i32>(t260);
    // 409: max r11.yzw, r3.xxyz, l(0.00000000e+00, 9.99999978e-03, 9.99999978e-03, 9.99999978e-03)
    let t261 = max(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r11i.y = bitcast<i32>(t261.x);
    r11i.z = bitcast<i32>(t261.y);
    r11i.w = bitcast<i32>(t261.z);
    // 410: min r11.yzw, r11.yyzw, l(0.00000000e+00, 9.99000000e+02, 9.99000000e+02, 9.99000000e+02)
    let t262 = min(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(999.0, 999.0, 999.0));
    r11i.y = bitcast<i32>(t262.x);
    r11i.z = bitcast<i32>(t262.y);
    r11i.w = bitcast<i32>(t262.z);
    // 411: dp3 r12.x, r11.yzwy, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t263 = dot(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r12i.x = bitcast<i32>(t263);
    // 412: ge r12.y, r11.z, r11.w
    r12i.y = select(i32(0i), i32(-1i), bitcast<f32>(r11i.z) >= bitcast<f32>(r11i.w));
    // 413: and r12.y, r12.y, l(1065353216)
    r12i.y = r12i.y & 1065353216i;
    // 414: add r12.zw, -r11.wwwz, r11.zzzw
    let t264 = (-vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.z))) + vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r12i.z = bitcast<i32>(t264.x);
    r12i.w = bitcast<i32>(t264.y);
    // 415: mad r13.xy, r12.y, r12.zwzz, r11.wzww
    let t265 = vec2<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) * vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.z));
    r13i.x = bitcast<i32>(t265.x);
    r13i.y = bitcast<i32>(t265.y);
    // 416: ge r12.y, r11.y, r13.x
    r12i.y = select(i32(0i), i32(-1i), bitcast<f32>(r11i.y) >= bitcast<f32>(r13i.x));
    // 417: and r12.y, r12.y, l(1065353216)
    r12i.y = r12i.y & 1065353216i;
    // 418: mov r13.z, r11.y
    r13i.z = r11i.y;
    // 419: add r14.xyz, -r13.xyzx, r13.zyxz
    let t266 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.y), bitcast<f32>(r13i.x));
    r14.x = t266.x;
    r14.y = t266.y;
    r14.z = t266.z;
    // 420: mad r12.yzw, r12.y, r14.xxyz, r13.xxyz
    let t267 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) * r14.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.y = bitcast<i32>(t267.x);
    r12i.z = bitcast<i32>(t267.y);
    r12i.w = bitcast<i32>(t267.z);
    // 421: min r12.z, r12.z, r12.w
    let t268 = min(bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.z = bitcast<i32>(t268);
    // 422: add r12.z, -r12.z, r12.y
    let t269 = (-bitcast<f32>(r12i.z)) + bitcast<f32>(r12i.y);
    r12i.z = bitcast<i32>(t269);
    // 423: add r12.y, r12.y, l(1.00000001e-10)
    let t270 = bitcast<f32>(r12i.y) + 1.0e-10;
    r12i.y = bitcast<i32>(t270);
    // 424: div r12.y, r12.z, r12.y
    let t271 = bitcast<f32>(r12i.z) / bitcast<f32>(r12i.y);
    r12i.y = bitcast<i32>(t271);
    // 425: mad r12.x, r12.x, l(-3.00000012e-01), l(3.00000012e-01)
    let t272 = bitcast<f32>(r12i.x) * -0.3 + 0.3;
    r12i.x = bitcast<i32>(t272);
    // 426: max r0.x, r0.y, r0.x
    let t273 = max(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t273);
    // 427: max r12.x, r0.x, r12.x
    let t274 = max(bitcast<f32>(r0i.x), bitcast<f32>(r12i.x));
    r12i.x = bitcast<i32>(t274);
    // 428: mul r11.yzw, r11.yyzw, r12.x
    let t275 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r11i.y = bitcast<i32>(t275.x);
    r11i.z = bitcast<i32>(t275.y);
    r11i.w = bitcast<i32>(t275.z);
    // 429: mad r12.x, r12.y, l(2.50000000e-01), l(1.00000000e+00)
    let t276 = bitcast<f32>(r12i.y) * 0.25 + 1.0;
    r12i.x = bitcast<i32>(t276);
    // 430: mul r11.yzw, r11.yyzw, r12.x
    let t277 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r11i.y = bitcast<i32>(t277.x);
    r11i.z = bitcast<i32>(t277.y);
    r11i.w = bitcast<i32>(t277.z);
    // 431: log r12.xzw, r11.yyzw
    let t278 = log2(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r12i.x = bitcast<i32>(t278.x);
    r12i.z = bitcast<i32>(t278.y);
    r12i.w = bitcast<i32>(t278.z);
    // 432: mul r13.xyz, r12.xzwx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t279 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13i.x = bitcast<i32>(t279.x);
    r13i.y = bitcast<i32>(t279.y);
    r13i.z = bitcast<i32>(t279.z);
    // 433: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t280 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t280.x);
    r13i.y = bitcast<i32>(t280.y);
    r13i.z = bitcast<i32>(t280.z);
    // 434: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t281 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r13i.x = bitcast<i32>(t281.x);
    r13i.y = bitcast<i32>(t281.y);
    r13i.z = bitcast<i32>(t281.z);
    // 435: mov_sat r11.yzw, r11.yyzw
    let t282 = saturate(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r11i.y = bitcast<i32>(t282.x);
    r11i.z = bitcast<i32>(t282.y);
    r11i.w = bitcast<i32>(t282.z);
    // 436: add r13.xyz, r13.xyzx, r11.yzwy
    let t283 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r13i.x = bitcast<i32>(t283.x);
    r13i.y = bitcast<i32>(t283.y);
    r13i.z = bitcast<i32>(t283.z);
    // 437: dp3 r13.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r13.w = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 438: mad r8.x, r8.x, l(6.99999988e-01), l(3.00000012e-01)
    let t284 = bitcast<f32>(r8i.x) * 0.7 + 0.3;
    r8i.x = bitcast<i32>(t284);
    // 439: mad r13.w, r13.w, l(8.00000012e-01), l(2.00000003e-01)
    r13.w = r13.w * 0.8 + 0.2;
    // 440: mul r8.x, r8.x, r13.w
    let t285 = bitcast<f32>(r8i.x) * r13.w;
    r8i.x = bitcast<i32>(t285);
    // 441: min r14.xy, r8.x, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t286 = min(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)), vec2<f32>(1.0, 10.0));
    r14.x = t286.x;
    r14.y = t286.y;
    // 442: sample_indexable(texture2d) r8.x, r11.x, t4.yxzw, s5
    let t287 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)), 0.0).y;
    r8i.x = bitcast<i32>(t287);
    // 443: mad_sat r8.x, r8.x, l(1.20000005e+00), l(-3.00000012e-01)
    let t288 = saturate(bitcast<f32>(r8i.x) * 1.2 + -0.3);
    r8i.x = bitcast<i32>(t288);
    // 444: sample_indexable(texture2d) r10.w, r10.w, t4.xzwy, s5
    let t289 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)), 0.0).y;
    r10i.w = bitcast<i32>(t289);
    // 445: mov_sat r10.w, r10.w
    let t290 = saturate(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t290);
    // 446: add r11.x, -r14.x, l(1.00000000e+00)
    let t291 = (-r14.x) + 1.0;
    r11i.x = bitcast<i32>(t291);
    // 447: max r11.x, r8.w, r11.x
    let t292 = max(bitcast<f32>(r8i.w), bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t292);
    // 448: add r10.w, -r8.x, r10.w
    let t293 = (-bitcast<f32>(r8i.x)) + bitcast<f32>(r10i.w);
    r10i.w = bitcast<i32>(t293);
    // 449: mad r8.x, r11.x, r10.w, r8.x
    let t294 = bitcast<f32>(r11i.x) * bitcast<f32>(r10i.w) + bitcast<f32>(r8i.x);
    r8i.x = bitcast<i32>(t294);
    // 450: mul r15.xyz, r6.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t295 = r6.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r15.x = t295.x;
    r15.y = t295.y;
    r15.z = t295.z;
    // 451: dp3 r10.w, r15.xyzx, r2.xyzx
    let t296 = dot(r15.xyz, vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r10i.w = bitcast<i32>(t296);
    // 452: add r14.zw, r1.z, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t297 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(0.5, 1.0);
    r14.z = t297.x;
    r14.w = t297.y;
    // 453: add_sat r11.x, r14.z, r14.z
    let t298 = saturate(r14.z + r14.z);
    r11i.x = bitcast<i32>(t298);
    // 454: add r13.w, -r3.w, l(1.00000000e+00)
    r13.w = (-bitcast<f32>(r3i.w)) + 1.0;
    // 455: mov_sat r14.z, r13.w
    r14.z = saturate(r13.w);
    // 456: mad r1.w, v6.y, r1.w, l(1.00000000e+00)
    r1.w = v6.y * r1.w + 1.0;
    // 457: mul_sat r1.w, r1.w, l(5.00000000e-01)
    r1.w = saturate(r1.w * 0.5);
    // 458: add r15.x, -r8.w, l(1.00000000e+00)
    r15.x = (-bitcast<f32>(r8i.w)) + 1.0;
    // 459: max r1.w, r1.w, r15.x
    r1.w = max(r1.w, r15.x);
    // 460: mul r1.w, r8.x, r1.w
    r1.w = bitcast<f32>(r8i.x) * r1.w;
    // 461: add r8.x, r10.w, l(6.00000024e-01)
    let t299 = bitcast<f32>(r10i.w) + 0.6;
    r8i.x = bitcast<i32>(t299);
    // 462: mad_sat r8.x, r8.x, l(-4.16666651e+00), l(5.00000000e+00)
    let t300 = saturate(bitcast<f32>(r8i.x) * -4.1666665 + 5.0);
    r8i.x = bitcast<i32>(t300);
    // 463: mul r1.w, r1.w, r8.x
    r1.w = r1.w * bitcast<f32>(r8i.x);
    // 464: mul r1.w, r11.x, r1.w
    r1.w = bitcast<f32>(r11i.x) * r1.w;
    // 465: mul r1.w, r14.z, r1.w
    r1.w = r14.z * r1.w;
    // 466: mul r0.w, r0.w, r1.w
    let t301 = bitcast<f32>(r0i.w) * r1.w;
    r0i.w = bitcast<i32>(t301);
    // 467: mad r15.xyzw, r14.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r15 = r14.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 468: add r1.w, r14.y, l(-1.00000000e+00)
    r1.w = r14.y + -1.0;
    // 469: mul r1.w, r1.w, l(1.11111112e-01)
    r1.w = r1.w * 0.11111111;
    // 470: max r1.w, r1.w, l(0.00000000e+00)
    r1.w = max(r1.w, 0.0);
    // 471: add r16.xyz, -r15.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t302 = (-r15.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r16.x = t302.x;
    r16.y = t302.y;
    r16.z = t302.z;
    // 472: mad r15.xyz, r1.w, r16.xyzx, r15.xyzx
    let t303 = r1.www * r16.xyz + r15.xyz;
    r15.x = t303.x;
    r15.y = t303.y;
    r15.z = t303.z;
    // 473: add r15.xyz, r8.y, r15.xyzx
    let t304 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r15.xyz;
    r15.x = t304.x;
    r15.y = t304.y;
    r15.z = t304.z;
    // 474: mad r16.xyz, v10.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r6.xyzx
    let t305 = v10.xyz * vec3<f32>(0.25, 0.25, 0.25) + r6.xyz;
    r16.x = t305.x;
    r16.y = t305.y;
    r16.z = t305.z;
    // 475: dp3 r1.w, r16.xyzx, r16.xyzx
    r1.w = dot(r16.xyz, r16.xyz);
    // 476: max r1.w, r1.w, l(1.17549435e-38)
    r1.w = max(r1.w, 1.1754944e-38);
    // 477: rsq r1.w, r1.w
    r1.w = inverseSqrt(r1.w);
    // 478: mul r16.xyz, r1.w, r16.xyzx
    let t306 = r1.www * r16.xyz;
    r16.x = t306.x;
    r16.y = t306.y;
    r16.z = t306.z;
    // 479: dp3 r1.w, r4.xyzx, r16.xyzx
    r1.w = dot(r4.xyz, r16.xyz);
    // 480: add r1.w, r1.w, l(3.00000000e+00)
    r1.w = r1.w + 3.0;
    // 481: mul_sat r1.w, r1.w, l(2.50000000e-01)
    r1.w = saturate(r1.w * 0.25);
    // 482: mad r16.xyz, r13.xyzx, r1.w, -r15.xyzx
    let t307 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * r1.www + (-r15.xyz);
    r16.x = t307.x;
    r16.y = t307.y;
    r16.z = t307.z;
    // 483: mad r16.xyz, r14.x, r16.xyzx, r15.xyzx
    let t308 = r14.xxx * r16.xyz + r15.xyz;
    r16.x = t308.x;
    r16.y = t308.y;
    r16.z = t308.z;
    // 484: max r1.w, r2.w, l(0.00000000e+00)
    r1.w = max(bitcast<f32>(r2i.w), 0.0);
    // 485: max r1.w, r4.w, r1.w
    r1.w = max(bitcast<f32>(r4i.w), r1.w);
    // 486: max r1.w, r4.w, r1.w
    r1.w = max(bitcast<f32>(r4i.w), r1.w);
    // 487: add r2.w, r1.w, r10.x
    let t309 = r1.w + bitcast<f32>(r10i.x);
    r2i.w = bitcast<i32>(t309);
    // 488: min r2.w, r2.w, l(1.00000000e+00)
    let t310 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t310);
    // 489: dp3 r8.x, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t311 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t311);
    // 490: add r8.y, -r2.w, l(1.00000000e+00)
    let t312 = (-bitcast<f32>(r2i.w)) + 1.0;
    r8i.y = bitcast<i32>(t312);
    // 491: min r10.w, r0.y, r8.y
    let t313 = min(bitcast<f32>(r0i.y), bitcast<f32>(r8i.y));
    r10i.w = bitcast<i32>(t313);
    // 492: add r8.x, r8.x, l(-2.50000000e-01)
    let t314 = bitcast<f32>(r8i.x) + -0.25;
    r8i.x = bitcast<i32>(t314);
    // 493: add_sat r8.x, r8.x, r8.x
    let t315 = saturate(bitcast<f32>(r8i.x) + bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t315);
    // 494: mul r8.x, r8.x, r10.w
    let t316 = bitcast<f32>(r8i.x) * bitcast<f32>(r10i.w);
    r8i.x = bitcast<i32>(t316);
    // 495: mul r8.x, r5.w, r8.x
    let t317 = r5.w * bitcast<f32>(r8i.x);
    r8i.x = bitcast<i32>(t317);
    // 496: mad r8.x, r8.x, l(5.00000000e-01), l(1.00000000e+00)
    let t318 = bitcast<f32>(r8i.x) * 0.5 + 1.0;
    r8i.x = bitcast<i32>(t318);
    // 497: mul_sat r17.xyz, r8.x, r16.xyzx
    let t319 = saturate(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * r16.xyz);
    r17.x = t319.x;
    r17.y = t319.y;
    r17.z = t319.z;
    // 498: mad r18.xyz, r17.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t320 = r17.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r18.x = t320.x;
    r18.y = t320.y;
    r18.z = t320.z;
    // 499: dp3 r8.x, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t321 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t321);
    // 500: add r19.xyz, -r18.xyzx, r8.x
    let t322 = (-r18.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r19.x = t322.x;
    r19.y = t322.y;
    r19.z = t322.z;
    // 501: mad r18.xyz, r19.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r18.xyzx
    let t323 = r19.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r18.xyz;
    r18.x = t323.x;
    r18.y = t323.y;
    r18.z = t323.z;
    // 502: mad r19.xyz, r17.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t324 = r17.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r19.x = t324.x;
    r19.y = t324.y;
    r19.z = t324.z;
    // 503: dp3 r8.x, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t325 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t325);
    // 504: add r20.xyz, -r19.xyzx, r8.x
    let t326 = (-r19.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r20.x = t326.x;
    r20.y = t326.y;
    r20.z = t326.z;
    // 505: mad r19.xyz, r20.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r19.xyzx
    let t327 = r20.xyz * vec3<f32>(0.3, 0.3, 0.3) + r19.xyz;
    r19.x = t327.x;
    r19.y = t327.y;
    r19.z = t327.z;
    // 506: add r19.xyz, -r18.xyzx, r19.xyzx
    let t328 = (-r18.xyz) + r19.xyz;
    r19.x = t328.x;
    r19.y = t328.y;
    r19.z = t328.z;
    // 507: mad r18.xyz, r8.w, r19.xyzx, r18.xyzx
    let t329 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r19.xyz + r18.xyz;
    r18.x = t329.x;
    r18.y = t329.y;
    r18.z = t329.z;
    // 508: mad r19.xyz, r3.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t330 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r19.x = t330.x;
    r19.y = t330.y;
    r19.z = t330.z;
    // 509: mov_sat r19.x, r19.x
    r19.x = saturate(r19.x);
    // 510: mad r8.x, r19.x, l(5.00000000e-01), l(5.00000000e-01)
    let t331 = r19.x * 0.5 + 0.5;
    r8i.x = bitcast<i32>(t331);
    // 511: mul r9.xyz, r8.x, r9.xyzx
    let t332 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t332.x);
    r9i.y = bitcast<i32>(t332.y);
    r9i.z = bitcast<i32>(t332.z);
    // 512: mad r8.xw, r0.y, l(2.00000003e-01, 0.00000000e+00, 0.00000000e+00, 1.20000005e-01), l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 9.80000019e-01)
    let t333 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(0.2, 0.120000005) + vec2<f32>(1.0, 0.98);
    r8i.x = bitcast<i32>(t333.x);
    r8i.w = bitcast<i32>(t333.y);
    // 513: mul r20.xyz, r8.x, r9.xyzx
    let t334 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r20.x = t334.x;
    r20.y = t334.y;
    r20.z = t334.z;
    // 514: mul_sat r0.y, cb4[11].w, l(8.99999976e-01)
    let t335 = saturate(m.ext[11].w * 0.9);
    r0i.y = bitcast<i32>(t335);
    // 515: add r10.w, r0.y, l(5.00000000e-01)
    let t336 = bitcast<f32>(r0i.y) + 0.5;
    r10i.w = bitcast<i32>(t336);
    // 516: min r10.w, r10.w, l(1.00000000e+00)
    let t337 = min(bitcast<f32>(r10i.w), 1.0);
    r10i.w = bitcast<i32>(t337);
    // 517: add r11.x, r0.x, l(-1.00000000e+00)
    let t338 = bitcast<f32>(r0i.x) + -1.0;
    r11i.x = bitcast<i32>(t338);
    // 518: add_sat r14.y, -r11.x, l(1.00000000e+00)
    r14.y = saturate((-bitcast<f32>(r11i.x)) + 1.0);
    // 519: and r16.w, v11.x, l(1065353216)
    r16i.w = select(0i, -1i, front) & 1065353216i;
    // 520: mul r0.w, r0.w, r16.w
    let t339 = bitcast<f32>(r0i.w) * bitcast<f32>(r16i.w);
    r0i.w = bitcast<i32>(t339);
    // 521: mad r9.xyz, r9.xyzx, r8.x, r18.xyzx
    let t340 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) + r18.xyz;
    r9i.x = bitcast<i32>(t340.x);
    r9i.y = bitcast<i32>(t340.y);
    r9i.z = bitcast<i32>(t340.z);
    // 522: mul r9.xyz, r0.w, r9.xyzx
    let t341 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t341.x);
    r9i.y = bitcast<i32>(t341.y);
    r9i.z = bitcast<i32>(t341.z);
    // 523: mul r9.xyz, r10.w, r9.xyzx
    let t342 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t342.x);
    r9i.y = bitcast<i32>(t342.y);
    r9i.z = bitcast<i32>(t342.z);
    // 524: add r18.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t343 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r18.x = t343.x;
    r18.y = t343.y;
    r18.z = t343.z;
    // 525: dp3 r0.w, r18.xyzx, r18.xyzx
    let t344 = dot(r18.xyz, r18.xyz);
    r0i.w = bitcast<i32>(t344);
    // 526: sqrt r0.w, r0.w
    let t345 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t345);
    // 527: mad r0.w, r0.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t346 = bitcast<f32>(r0i.w) * -0.06666667 + 1.0;
    r0i.w = bitcast<i32>(t346);
    // 528: max r0.w, r0.w, l(0.00000000e+00)
    let t347 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t347);
    // 529: mul r9.xyz, r0.w, r9.xyzx
    let t348 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t348.x);
    r9i.y = bitcast<i32>(t348.y);
    r9i.z = bitcast<i32>(t348.z);
    // 530: max r0.w, r10.y, r14.y
    let t349 = max(bitcast<f32>(r10i.y), r14.y);
    r0i.w = bitcast<i32>(t349);
    // 531: mul r9.xyz, r0.w, r9.xyzx
    let t350 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t350.x);
    r9i.y = bitcast<i32>(t350.y);
    r9i.z = bitcast<i32>(t350.z);
    // 532: mul_sat r9.xyz, r9.xyzx, cb0[7].xyzx
    let t351 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * ac_light_color().xyz);
    r9i.x = bitcast<i32>(t351.x);
    r9i.y = bitcast<i32>(t351.y);
    r9i.z = bitcast<i32>(t351.z);
    // 533: mul r18.xy, r0.y, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t352 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(-0.6, 0.8);
    r18.x = t352.x;
    r18.y = t352.y;
    // 534: mad r8.x, r0.y, l(6.70000017e-01), l(3.30000013e-01)
    let t353 = bitcast<f32>(r0i.y) * 0.67 + 0.33;
    r8i.x = bitcast<i32>(t353);
    // 535: add r10.w, -r0.z, l(1.00000000e+00)
    let t354 = (-r0.z) + 1.0;
    r10i.w = bitcast<i32>(t354);
    // 536: max r10.w, r10.w, l(9.99999975e-05)
    let t355 = max(bitcast<f32>(r10i.w), 0.0001);
    r10i.w = bitcast<i32>(t355);
    // 537: mul r14.y, r10.w, r10.w
    r14.y = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
    // 538: mul r10.w, r10.w, r14.y
    let t356 = bitcast<f32>(r10i.w) * r14.y;
    r10i.w = bitcast<i32>(t356);
    // 539: mul r10.w, r10.w, l(2.50000000e-01)
    let t357 = bitcast<f32>(r10i.w) * 0.25;
    r10i.w = bitcast<i32>(t357);
    // 540: add r21.xyz, r2.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t358 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r21.x = t358.x;
    r21.y = t358.y;
    r21.z = t358.z;
    // 541: dp3 r14.y, r21.xyzx, r21.xyzx
    r14.y = dot(r21.xyz, r21.xyz);
    // 542: rsq r14.y, r14.y
    r14.y = inverseSqrt(r14.y);
    // 543: mul r21.xyz, r14.y, r21.xyzx
    let t359 = r14.yyy * r21.xyz;
    r21.x = t359.x;
    r21.y = t359.y;
    r21.z = t359.z;
    // 544: dp3 r14.y, r21.xyzx, r6.xyzx
    r14.y = dot(r21.xyz, r6.xyz);
    // 545: add r14.y, r14.y, l(1.00000000e+00)
    r14.y = r14.y + 1.0;
    // 546: mad_sat r21.y, r14.y, l(-5.00000000e-01), l(1.00000000e+00)
    r21.y = saturate(r14.y * -0.5 + 1.0);
    // 547: min r21.x, r10.w, l(1.00000000e+00)
    r21.x = min(bitcast<f32>(r10i.w), 1.0);
    // 548: movc r10.w, v11.x, l(1.00000000e+00), l(2.50000000e-01)
    r10i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 549: mul r18.zw, r10.w, r21.xxxy
    let t360 = vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * r21.xy;
    r18.z = t360.x;
    r18.w = t360.y;
    // 550: mul r19.xw, r8.x, r18.zzzw
    let t361 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * r18.zw;
    r19.x = t361.x;
    r19.w = t361.y;
    // 551: mad r21.xy, r14.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t362 = r14.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r21.x = t362.x;
    r21.y = t362.y;
    // 552: add r1.z, r1.z, r15.w
    let t363 = bitcast<f32>(r1i.z) + r15.w;
    r1i.z = bitcast<i32>(t363);
    // 553: add r10.w, -r21.x, l(1.00000000e+00)
    let t364 = (-r21.x) + 1.0;
    r10i.w = bitcast<i32>(t364);
    // 554: mul r1.z, r1.z, r10.w
    let t365 = bitcast<f32>(r1i.z) * bitcast<f32>(r10i.w);
    r1i.z = bitcast<i32>(t365);
    // 555: add r10.w, r15.w, r15.w
    let t366 = r15.w + r15.w;
    r10i.w = bitcast<i32>(t366);
    // 556: div r1.z, r1.z, r10.w
    let t367 = bitcast<f32>(r1i.z) / bitcast<f32>(r10i.w);
    r1i.z = bitcast<i32>(t367);
    // 557: add_sat r1.z, r1.z, r21.x
    let t368 = saturate(bitcast<f32>(r1i.z) + r21.x);
    r1i.z = bitcast<i32>(t368);
    // 558: min r1.z, r14.x, r1.z
    let t369 = min(r14.x, bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t369);
    // 559: add r21.xzw, -r15.xxyz, cb4[11].xxyz
    let t370 = (-r15.xyz) + m.ext[11].xyz;
    r21.x = t370.x;
    r21.z = t370.y;
    r21.w = t370.z;
    // 560: mad r21.xzw, r1.z, r21.xxzw, r15.xxyz
    let t371 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * r21.xzw + r15.xyz;
    r21.x = t371.x;
    r21.z = t371.y;
    r21.w = t371.z;
    // 561: dp2 r1.z, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r3.xzxx
    let t372 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)));
    r1i.z = bitcast<i32>(t372);
    // 562: dp3 r10.w, r21.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t373 = dot(r21.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r10i.w = bitcast<i32>(t373);
    // 563: mad r14.y, r3.w, l(-5.00000000e-01), r18.x
    r14.y = bitcast<f32>(r3i.w) * -0.5 + r18.x;
    // 564: add r1.z, r1.z, r14.y
    let t374 = bitcast<f32>(r1i.z) + r14.y;
    r1i.z = bitcast<i32>(t374);
    // 565: add r1.z, r1.z, l(3.00000012e-01)
    let t375 = bitcast<f32>(r1i.z) + 0.3;
    r1i.z = bitcast<i32>(t375);
    // 566: add r22.xyz, -r21.xzwx, r10.w
    let t376 = (-r21.xzw) + vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w));
    r22.x = t376.x;
    r22.y = t376.y;
    r22.z = t376.z;
    // 567: mad r21.xzw, r1.z, r22.xxyz, r21.xxzw
    let t377 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * r22.xyz + r21.xzw;
    r21.x = t377.x;
    r21.z = t377.y;
    r21.w = t377.z;
    // 568: mov r6.w, l(1.00000000e+00)
    r6.w = 1.0;
    // 569: dp4 r22.x, cb2[25].xyzw, r6.xyzw
    r22.x = dot(ac_sh(0).xyzw, r6.xyzw);
    // 570: dp4 r22.y, cb2[26].xyzw, r6.xyzw
    r22.y = dot(ac_sh(1).xyzw, r6.xyzw);
    // 571: dp4 r22.z, cb2[27].xyzw, r6.xyzw
    r22.z = dot(ac_sh(2).xyzw, r6.xyzw);
    // 572: mul r23.xyzw, r6.yzzx, r6.xyzz
    r23 = r6.yzzx * r6.xyzz;
    // 573: dp4 r24.x, cb2[28].xyzw, r23.xyzw
    r24.x = dot(ac_sh(3).xyzw, r23.xyzw);
    // 574: dp4 r24.y, cb2[29].xyzw, r23.xyzw
    r24.y = dot(ac_sh(4).xyzw, r23.xyzw);
    // 575: dp4 r24.z, cb2[30].xyzw, r23.xyzw
    r24.z = dot(ac_sh(5).xyzw, r23.xyzw);
    // 576: mul r1.z, r6.y, r6.y
    let t378 = r6.y * r6.y;
    r1i.z = bitcast<i32>(t378);
    // 577: mad r1.z, r6.x, r6.x, -r1.z
    let t379 = r6.x * r6.x + (-bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t379);
    // 578: mad r23.xyz, cb2[31].xyzx, r1.z, r24.xyzx
    let t380 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + r24.xyz;
    r23.x = t380.x;
    r23.y = t380.y;
    r23.z = t380.z;
    // 579: add r22.xyz, r22.xyzx, r23.xyzx
    let t381 = r22.xyz + r23.xyz;
    r22.x = t381.x;
    r22.y = t381.y;
    r22.z = t381.z;
    // 580: max r22.xyz, r22.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t382 = max(r22.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r22.x = t382.x;
    r22.y = t382.y;
    r22.z = t382.z;
    // 581: dp3 r1.z, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t383 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.z = bitcast<i32>(t383);
    // 582: add r23.xyz, -r22.xyzx, r1.z
    let t384 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z));
    r23.x = t384.x;
    r23.y = t384.y;
    r23.z = t384.z;
    // 583: mad_sat r22.xyz, r23.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r22.xyzx
    let t385 = saturate(r23.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r22.xyz);
    r22.x = t385.x;
    r22.y = t385.y;
    r22.z = t385.z;
    // 584: max r1.z, r13.w, l(7.50000000e-01)
    let t386 = max(r13.w, 0.75);
    r1i.z = bitcast<i32>(t386);
    // 585: min r1.z, r1.z, l(1.00000000e+00)
    let t387 = min(bitcast<f32>(r1i.z), 1.0);
    r1i.z = bitcast<i32>(t387);
    // 586: max r12.xzw, r12.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t388 = max(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r12i.x = bitcast<i32>(t388.x);
    r12i.z = bitcast<i32>(t388.y);
    r12i.w = bitcast<i32>(t388.z);
    // 587: min r12.xzw, r12.xxzw, l(9.90000000e+01, 0.00000000e+00, 9.90000000e+01, 9.90000000e+01)
    let t389 = min(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r12i.x = bitcast<i32>(t389.x);
    r12i.z = bitcast<i32>(t389.y);
    r12i.w = bitcast<i32>(t389.z);
    // 588: add r11.yzw, r11.yyzw, r12.xxzw
    let t390 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r11i.y = bitcast<i32>(t390.x);
    r11i.z = bitcast<i32>(t390.y);
    r11i.w = bitcast<i32>(t390.z);
    // 589: max r6.w, r11.z, r11.y
    r6.w = max(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y));
    // 590: max r6.w, r11.w, r6.w
    r6.w = max(bitcast<f32>(r11i.w), r6.w);
    // 591: min r6.w, r6.w, l(2.09999990e+00)
    r6.w = min(r6.w, 2.1);
    // 592: add r6.w, r6.w, l(-1.00000000e+00)
    r6.w = r6.w + -1.0;
    // 593: mad r6.w, r6.w, l(4.54545438e-01), l(5.00000000e-01)
    r6.w = r6.w * 0.45454544 + 0.5;
    // 594: max r6.w, r6.w, l(5.00000000e-01)
    r6.w = max(r6.w, 0.5);
    // 595: mad r11.yzw, r22.xxyz, r1.z, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t391 = r22.xyz * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r11i.y = bitcast<i32>(t391.x);
    r11i.z = bitcast<i32>(t391.y);
    r11i.w = bitcast<i32>(t391.z);
    // 596: mad r11.yzw, r6.w, r11.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t392 = r6.www * vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r11i.y = bitcast<i32>(t392.x);
    r11i.z = bitcast<i32>(t392.y);
    r11i.w = bitcast<i32>(t392.z);
    // 597: add r1.z, -r19.y, r19.z
    let t393 = (-r19.y) + r19.z;
    r1i.z = bitcast<i32>(t393);
    // 598: mad r12.xzw, r11.yyzw, r1.z, r19.y
    let t394 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + r19.yyy;
    r12i.x = bitcast<i32>(t394.x);
    r12i.z = bitcast<i32>(t394.y);
    r12i.w = bitcast<i32>(t394.z);
    // 599: mul r22.xyz, r0.x, r3.xyzx
    let t395 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r22.x = t395.x;
    r22.y = t395.y;
    r22.z = t395.z;
    // 600: max r1.z, r22.y, r22.x
    let t396 = max(r22.y, r22.x);
    r1i.z = bitcast<i32>(t396);
    // 601: max r1.z, r22.z, r1.z
    let t397 = max(r22.z, bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t397);
    // 602: mul r1.z, r0.x, r1.z
    let t398 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t398);
    // 603: max r1.z, r1.z, l(0.00000000e+00)
    let t399 = max(bitcast<f32>(r1i.z), 0.0);
    r1i.z = bitcast<i32>(t399);
    // 604: min r1.z, r1.z, l(2.00000000e+00)
    let t400 = min(bitcast<f32>(r1i.z), 2.0);
    r1i.z = bitcast<i32>(t400);
    // 605: mad r21.xzw, r21.xxzw, l(8.00000012e-01, 0.00000000e+00, 8.00000012e-01, 8.00000012e-01), l(1.99999988e-01, 0.00000000e+00, 1.99999988e-01, 1.99999988e-01)
    let t401 = r21.xzw * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r21.x = t401.x;
    r21.z = t401.y;
    r21.w = t401.z;
    // 606: add r1.z, r1.z, l(-1.00000000e+00)
    let t402 = bitcast<f32>(r1i.z) + -1.0;
    r1i.z = bitcast<i32>(t402);
    // 607: mad r1.z, r1.z, l(2.50000000e-01), l(5.00000000e-01)
    let t403 = bitcast<f32>(r1i.z) * 0.25 + 0.5;
    r1i.z = bitcast<i32>(t403);
    // 608: add r22.xyz, r12.xzwx, -r21.xzwx
    let t404 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + (-r21.xzw);
    r22.x = t404.x;
    r22.y = t404.y;
    r22.z = t404.z;
    // 609: mad r21.xzw, r1.z, r22.xxyz, r21.xxzw
    let t405 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * r22.xyz + r21.xzw;
    r21.x = t405.x;
    r21.z = t405.y;
    r21.w = t405.z;
    // 610: mad r18.xz, -r8.x, r18.zzwz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t406 = (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x))) * r18.zw + vec2<f32>(1.0, 1.0);
    r18.x = t406.x;
    r18.z = t406.y;
    // 611: mad r19.yz, r3.w, l(0.00000000e+00, -9.99999940e-02, -2.50000000e-01, 0.00000000e+00), l(0.00000000e+00, 5.00000000e-01, -2.50000000e-01, 0.00000000e+00)
    let t407 = vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r19.y = t407.x;
    r19.z = t407.y;
    // 612: add r1.z, -r19.y, l(1.00000000e+00)
    let t408 = (-r19.y) + 1.0;
    r1i.z = bitcast<i32>(t408);
    // 613: mad r11.yzw, r11.yyzw, r1.z, r19.y
    let t409 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + r19.yyy;
    r11i.y = bitcast<i32>(t409.x);
    r11i.z = bitcast<i32>(t409.y);
    r11i.w = bitcast<i32>(t409.z);
    // 614: dp3 r1.z, r11.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t410 = dot(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.z = bitcast<i32>(t410);
    // 615: add r22.xyz, -r11.yzwy, r1.z
    let t411 = (-vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w))) + vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z));
    r22.x = t411.x;
    r22.y = t411.y;
    r22.z = t411.z;
    // 616: mad_sat r11.yzw, r19.z, r22.xxyz, r11.yyzw
    let t412 = saturate(r19.zzz * r22.xyz + vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r11i.y = bitcast<i32>(t412.x);
    r11i.z = bitcast<i32>(t412.y);
    r11i.w = bitcast<i32>(t412.z);
    // 617: mul r1.z, r14.x, r2.w
    let t413 = r14.x * bitcast<f32>(r2i.w);
    r1i.z = bitcast<i32>(t413);
    // 618: mul r1.z, r0.y, r1.z
    let t414 = bitcast<f32>(r0i.y) * bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t414);
    // 619: mul r2.w, r1.z, l(7.50000000e-01)
    let t415 = bitcast<f32>(r1i.z) * 0.75;
    r2i.w = bitcast<i32>(t415);
    // 620: mad r1.z, -r1.z, l(7.50000000e-01), l(1.00000000e+00)
    let t416 = (-bitcast<f32>(r1i.z)) * 0.75 + 1.0;
    r1i.z = bitcast<i32>(t416);
    // 621: add r3.w, r7.w, r8.y
    let t417 = bitcast<f32>(r7i.w) + bitcast<f32>(r8i.y);
    r3i.w = bitcast<i32>(t417);
    // 622: min r3.w, r3.w, l(1.00000000e+00)
    let t418 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t418);
    // 623: add r3.w, r3.w, l(-1.00000000e+00)
    let t419 = bitcast<f32>(r3i.w) + -1.0;
    r3i.w = bitcast<i32>(t419);
    // 624: mad r3.w, r18.y, r3.w, l(1.00000000e+00)
    let t420 = r18.y * bitcast<f32>(r3i.w) + 1.0;
    r3i.w = bitcast<i32>(t420);
    // 625: mad r4.w, r4.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t421 = bitcast<f32>(r4i.w) * -0.7 + 1.0;
    r4i.w = bitcast<i32>(t421);
    // 626: min r3.w, r3.w, r4.w
    let t422 = min(bitcast<f32>(r3i.w), bitcast<f32>(r4i.w));
    r3i.w = bitcast<i32>(t422);
    // 627: mul r3.w, r14.x, r3.w
    let t423 = r14.x * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t423);
    // 628: add r22.xyz, -r21.xzwx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t424 = (-r21.xzw) + vec3<f32>(1.0, 1.0, 1.0);
    r22.x = t424.x;
    r22.y = t424.y;
    r22.z = t424.z;
    // 629: mad r22.xyz, r3.w, r22.xyzx, r21.xzwx
    let t425 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r22.xyz + r21.xzw;
    r22.x = t425.x;
    r22.y = t425.y;
    r22.z = t425.z;
    // 630: mov_sat r12.xyzw, r12.xyzw
    let t426 = saturate(vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
    r12i.x = bitcast<i32>(t426.x);
    r12i.y = bitcast<i32>(t426.y);
    r12i.z = bitcast<i32>(t426.z);
    r12i.w = bitcast<i32>(t426.w);
    // 631: mov_sat r23.xyz, r16.xyzx
    let t427 = saturate(r16.xyz);
    r23.x = t427.x;
    r23.y = t427.y;
    r23.z = t427.z;
    // 632: add r16.xyz, r16.xyzx, -r23.xyzx
    let t428 = r16.xyz + (-r23.xyz);
    r16.x = t428.x;
    r16.y = t428.y;
    r16.z = t428.z;
    // 633: mad r16.xyz, r10.y, r16.xyzx, r23.xyzx
    let t429 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.y), bitcast<f32>(r10i.y)) * r16.xyz + r23.xyz;
    r16.x = t429.x;
    r16.y = t429.y;
    r16.z = t429.z;
    // 634: max r3.w, r13.y, r13.x
    let t430 = max(bitcast<f32>(r13i.y), bitcast<f32>(r13i.x));
    r3i.w = bitcast<i32>(t430);
    // 635: max r3.w, r13.z, r3.w
    let t431 = max(bitcast<f32>(r13i.z), bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t431);
    // 636: min r8.xy, r3.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t432 = min(vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)), vec2<f32>(10.0, 7.0));
    r8i.x = bitcast<i32>(t432.x);
    r8i.y = bitcast<i32>(t432.y);
    // 637: mad r13.xyz, r12.xzwx, r21.y, r16.xyzx
    let t433 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * r21.yyy + r16.xyz;
    r13i.x = bitcast<i32>(t433.x);
    r13i.y = bitcast<i32>(t433.y);
    r13i.z = bitcast<i32>(t433.z);
    // 638: dp3 r3.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t434 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t434);
    // 639: add r4.w, r8.x, l(-1.00000000e+00)
    let t435 = bitcast<f32>(r8i.x) + -1.0;
    r4i.w = bitcast<i32>(t435);
    // 640: add r16.xyz, -r13.xyzx, r3.w
    let t436 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r16.x = t436.x;
    r16.y = t436.y;
    r16.z = t436.z;
    // 641: mad r16.xyz, -r4.w, r16.xyzx, r13.xyzx
    let t437 = (-vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w))) * r16.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r16.x = t437.x;
    r16.y = t437.y;
    r16.z = t437.z;
    // 642: mov_sat r0.x, r0.x
    let t438 = saturate(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t438);
    // 643: dp3 r3.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t439 = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t439);
    // 644: add r23.xyz, -r17.xyzx, r3.w
    let t440 = (-r17.xyz) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r23.x = t440.x;
    r23.y = t440.y;
    r23.z = t440.z;
    // 645: mad r23.xyz, r0.x, r23.xyzx, r17.xyzx
    let t441 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * r23.xyz + r17.xyz;
    r23.x = t441.x;
    r23.y = t441.y;
    r23.z = t441.z;
    // 646: dp2 r0.x, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r3.xzxx
    let t442 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z)));
    r0i.x = bitcast<i32>(t442);
    // 647: add r3.w, r12.y, r8.y
    let t443 = bitcast<f32>(r12i.y) + bitcast<f32>(r8i.y);
    r3i.w = bitcast<i32>(t443);
    // 648: add r0.x, r0.x, r3.w
    let t444 = bitcast<f32>(r0i.x) + bitcast<f32>(r3i.w);
    r0i.x = bitcast<i32>(t444);
    // 649: add r0.x, r0.x, l(-8.00000012e-01)
    let t445 = bitcast<f32>(r0i.x) + -0.8;
    r0i.x = bitcast<i32>(t445);
    // 650: mad r0.x, r0.x, l(-1.61290333e-01), l(1.00000000e+00)
    let t446 = bitcast<f32>(r0i.x) * -0.16129033 + 1.0;
    r0i.x = bitcast<i32>(t446);
    // 651: max r0.x, r0.x, l(3.30000013e-01)
    let t447 = max(bitcast<f32>(r0i.x), 0.33);
    r0i.x = bitcast<i32>(t447);
    // 652: min r0.x, r0.x, l(1.00000000e+00)
    let t448 = min(bitcast<f32>(r0i.x), 1.0);
    r0i.x = bitcast<i32>(t448);
    // 653: dp3 r3.x, r3.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t449 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r3i.x = bitcast<i32>(t449);
    // 654: add r3.yzw, r12.xxzw, r23.xxyz
    let t450 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + r23.xyz;
    r3i.y = bitcast<i32>(t450.x);
    r3i.z = bitcast<i32>(t450.y);
    r3i.w = bitcast<i32>(t450.z);
    // 655: mul_sat r3.yzw, r0.x, r3.yyzw
    let t451 = saturate(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r3i.y = bitcast<i32>(t451.x);
    r3i.z = bitcast<i32>(t451.y);
    r3i.w = bitcast<i32>(t451.z);
    // 656: mul r0.x, r14.x, r12.y
    let t452 = r14.x * bitcast<f32>(r12i.y);
    r0i.x = bitcast<i32>(t452);
    // 657: mul_sat r0.x, r3.x, r0.x
    let t453 = saturate(bitcast<f32>(r3i.x) * bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t453);
    // 658: add r12.xyz, -r3.yzwy, r15.xyzx
    let t454 = (-vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w))) + r15.xyz;
    r12i.x = bitcast<i32>(t454.x);
    r12i.y = bitcast<i32>(t454.y);
    r12i.z = bitcast<i32>(t454.z);
    // 659: mad r3.xyw, r0.x, r12.yzyx, r3.zwzy
    let t455 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.x)) + vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w), bitcast<f32>(r3i.y));
    r3i.x = bitcast<i32>(t455.x);
    r3i.y = bitcast<i32>(t455.y);
    r3i.w = bitcast<i32>(t455.z);
    // 660: ge r0.x, r3.x, r3.y
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r3i.x) >= bitcast<f32>(r3i.y));
    // 661: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 662: mov r12.xy, r3.yxyy
    let t456 = r3i.yx;
    r12i.x = t456.x;
    r12i.y = t456.y;
    // 663: mov r12.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t457 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r12i.z = t457.x;
    r12i.w = t457.y;
    // 664: add r23.xy, r3.xyxx, -r12.xyxx
    let t458 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + (-vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)));
    r23.x = t458.x;
    r23.y = t458.y;
    // 665: mov r23.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t459 = vec2<f32>(1.0, -1.0);
    r23.z = t459.x;
    r23.w = t459.y;
    // 666: mad r12.xyzw, r0.x, r23.xyzw, r12.xyzw
    let t460 = vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * r23.xyzw + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t460.x);
    r12i.y = bitcast<i32>(t460.y);
    r12i.z = bitcast<i32>(t460.z);
    r12i.w = bitcast<i32>(t460.w);
    // 667: ge r0.x, r3.w, r12.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r3i.w) >= bitcast<f32>(r12i.x));
    // 668: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 669: mov r3.xyz, r12.xywx
    let t461 = r12i.xyw;
    r3i.x = t461.x;
    r3i.y = t461.y;
    r3i.z = t461.z;
    // 670: mov r12.xyw, r3.wywx
    let t462 = r3i.wyx;
    r12i.x = t462.x;
    r12i.y = t462.y;
    r12i.w = t462.z;
    // 671: add r12.xyzw, -r3.xyzw, r12.xyzw
    let t463 = (-vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w))) + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t463.x);
    r12i.y = bitcast<i32>(t463.y);
    r12i.z = bitcast<i32>(t463.z);
    r12i.w = bitcast<i32>(t463.w);
    // 672: mad r3.xyzw, r0.x, r12.xyzw, r3.xyzw
    let t464 = vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.x = bitcast<i32>(t464.x);
    r3i.y = bitcast<i32>(t464.y);
    r3i.z = bitcast<i32>(t464.z);
    r3i.w = bitcast<i32>(t464.w);
    // 673: min r0.x, r3.y, r3.w
    let t465 = min(bitcast<f32>(r3i.y), bitcast<f32>(r3i.w));
    r0i.x = bitcast<i32>(t465);
    // 674: add r0.x, -r0.x, r3.x
    let t466 = (-bitcast<f32>(r0i.x)) + bitcast<f32>(r3i.x);
    r0i.x = bitcast<i32>(t466);
    // 675: add r3.y, -r3.y, r3.w
    let t467 = (-bitcast<f32>(r3i.y)) + bitcast<f32>(r3i.w);
    r3i.y = bitcast<i32>(t467);
    // 676: mad r3.w, r0.x, l(6.00000000e+00), l(1.00000001e-10)
    let t468 = bitcast<f32>(r0i.x) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t468);
    // 677: div r3.y, r3.y, r3.w
    let t469 = bitcast<f32>(r3i.y) / bitcast<f32>(r3i.w);
    r3i.y = bitcast<i32>(t469);
    // 678: add r3.y, r3.y, r3.z
    let t470 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.z);
    r3i.y = bitcast<i32>(t470);
    // 679: add r3.z, r3.x, l(1.00000001e-10)
    let t471 = bitcast<f32>(r3i.x) + 1.0e-10;
    r3i.z = bitcast<i32>(t471);
    // 680: div r0.x, r0.x, r3.z
    let t472 = bitcast<f32>(r0i.x) / bitcast<f32>(r3i.z);
    r0i.x = bitcast<i32>(t472);
    // 681: ge r3.z, r13.y, r13.z
    r3i.z = select(i32(0i), i32(-1i), bitcast<f32>(r13i.y) >= bitcast<f32>(r13i.z));
    // 682: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 683: add r3.w, -r13.z, r13.y
    let t473 = (-bitcast<f32>(r13i.z)) + bitcast<f32>(r13i.y);
    r3i.w = bitcast<i32>(t473);
    // 684: mad r3.z, r3.z, r3.w, r13.z
    let t474 = bitcast<f32>(r3i.z) * bitcast<f32>(r3i.w) + bitcast<f32>(r13i.z);
    r3i.z = bitcast<i32>(t474);
    // 685: ge r3.w, r13.x, r3.z
    r3i.w = select(i32(0i), i32(-1i), bitcast<f32>(r13i.x) >= bitcast<f32>(r3i.z));
    // 686: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 687: add r4.w, -r3.z, r13.x
    let t475 = (-bitcast<f32>(r3i.z)) + bitcast<f32>(r13i.x);
    r4i.w = bitcast<i32>(t475);
    // 688: mad r3.z, r3.w, r4.w, r3.z
    let t476 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w) + bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t476);
    // 689: min r3.x, r3.x, r3.z
    let t477 = min(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t477);
    // 690: add r3.yzw, |r3.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t478 = abs(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r3i.y = bitcast<i32>(t478.x);
    r3i.z = bitcast<i32>(t478.y);
    r3i.w = bitcast<i32>(t478.z);
    // 691: frc r3.yzw, r3.yyzw
    let t479 = fract(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r3i.y = bitcast<i32>(t479.x);
    r3i.z = bitcast<i32>(t479.y);
    r3i.w = bitcast<i32>(t479.z);
    // 692: mad r3.yzw, r3.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t480 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r3i.y = bitcast<i32>(t480.x);
    r3i.z = bitcast<i32>(t480.y);
    r3i.w = bitcast<i32>(t480.z);
    // 693: add_sat r3.yzw, |r3.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t481 = saturate(abs(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r3i.y = bitcast<i32>(t481.x);
    r3i.z = bitcast<i32>(t481.y);
    r3i.w = bitcast<i32>(t481.z);
    // 694: add r3.yzw, r3.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t482 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r3i.y = bitcast<i32>(t482.x);
    r3i.z = bitcast<i32>(t482.y);
    r3i.w = bitcast<i32>(t482.z);
    // 695: mad r3.yzw, r0.x, r3.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t483 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r3i.y = bitcast<i32>(t483.x);
    r3i.z = bitcast<i32>(t483.y);
    r3i.w = bitcast<i32>(t483.z);
    // 696: min r0.x, r1.w, l(1.00000000e+00)
    let t484 = min(r1.w, 1.0);
    r0i.x = bitcast<i32>(t484);
    // 697: mul r1.w, r11.x, l(5.00000000e-01)
    r1.w = bitcast<f32>(r11i.x) * 0.5;
    // 698: max r1.w, r1.w, l(0.00000000e+00)
    r1.w = max(r1.w, 0.0);
    // 699: min r1.w, r1.w, l(5.00000000e-01)
    r1.w = min(r1.w, 0.5);
    // 700: mad_sat r4.w, r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t485 = saturate(r14.w * -0.5 + 1.0);
    r4i.w = bitcast<i32>(t485);
    // 701: add r0.x, r0.x, -r4.w
    let t486 = bitcast<f32>(r0i.x) + (-bitcast<f32>(r4i.w));
    r0i.x = bitcast<i32>(t486);
    // 702: mad_sat r0.x, r1.w, r0.x, r4.w
    let t487 = saturate(r1.w * bitcast<f32>(r0i.x) + bitcast<f32>(r4i.w));
    r0i.x = bitcast<i32>(t487);
    // 703: mov_sat r11.x, r11.x
    let t488 = saturate(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t488);
    // 704: mul r1.w, r10.x, r11.x
    r1.w = bitcast<f32>(r10i.x) * bitcast<f32>(r11i.x);
    // 705: max r0.x, r0.x, r1.w
    let t489 = max(bitcast<f32>(r0i.x), r1.w);
    r0i.x = bitcast<i32>(t489);
    // 706: mad r3.xyz, r3.x, r3.yzwy, -r16.xyzx
    let t490 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + (-r16.xyz);
    r3i.x = bitcast<i32>(t490.x);
    r3i.y = bitcast<i32>(t490.y);
    r3i.z = bitcast<i32>(t490.z);
    // 707: mad r3.xyz, r0.x, r3.xyzx, r16.xyzx
    let t491 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r16.xyz;
    r3i.x = bitcast<i32>(t491.x);
    r3i.y = bitcast<i32>(t491.y);
    r3i.z = bitcast<i32>(t491.z);
    // 708: mad r0.x, r10.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t492 = bitcast<f32>(r10i.z) * -0.5 + 1.0;
    r0i.x = bitcast<i32>(t492);
    // 709: add_sat r1.w, r9.w, l(2.00000003e-01)
    r1.w = saturate(bitcast<f32>(r9i.w) + 0.2);
    // 710: add r1.w, r0.x, r1.w
    r1.w = bitcast<f32>(r0i.x) + r1.w;
    // 711: mul r1.w, r1.w, l(-4.00000006e-01)
    r1.w = r1.w * -0.4;
    // 712: add r0.x, r0.x, r0.x
    let t493 = bitcast<f32>(r0i.x) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t493);
    // 713: div r0.x, r1.w, r0.x
    let t494 = r1.w / bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t494);
    // 714: add_sat r0.x, r0.x, l(4.00000006e-01)
    let t495 = saturate(bitcast<f32>(r0i.x) + 0.4);
    r0i.x = bitcast<i32>(t495);
    // 715: mul r0.x, r8.z, r0.x
    let t496 = bitcast<f32>(r8i.z) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t496);
    // 716: mul r0.x, r16.w, r0.x
    let t497 = bitcast<f32>(r16i.w) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t497);
    // 717: mul r0.x, r0.y, r0.x
    let t498 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t498);
    // 718: mul r0.x, r14.z, r0.x
    let t499 = r14.z * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t499);
    // 719: mul r0.y, r0.w, r0.x
    let t500 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t500);
    // 720: mad r8.xyz, r15.xyzx, r19.x, r18.x
    let t501 = r15.xyz * r19.xxx + r18.xxx;
    r8i.x = bitcast<i32>(t501.x);
    r8i.y = bitcast<i32>(t501.y);
    r8i.z = bitcast<i32>(t501.z);
    // 721: mad r10.xyz, r21.xzwx, r19.w, r18.z
    let t502 = r21.xzw * r19.www + r18.zzz;
    r10i.x = bitcast<i32>(t502.x);
    r10i.y = bitcast<i32>(t502.y);
    r10i.z = bitcast<i32>(t502.z);
    // 722: mul r8.xyz, r8.xyzx, r10.xyzx
    let t503 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r8i.x = bitcast<i32>(t503.x);
    r8i.y = bitcast<i32>(t503.y);
    r8i.z = bitcast<i32>(t503.z);
    // 723: mad r10.xyz, r11.yzwy, r2.w, r1.z
    let t504 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z));
    r10i.x = bitcast<i32>(t504.x);
    r10i.y = bitcast<i32>(t504.y);
    r10i.z = bitcast<i32>(t504.z);
    // 724: mul r8.xyz, r8.xyzx, r10.xyzx
    let t505 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r8i.x = bitcast<i32>(t505.x);
    r8i.y = bitcast<i32>(t505.y);
    r8i.z = bitcast<i32>(t505.z);
    // 725: mul r8.xyz, r22.xyzx, r8.xyzx
    let t506 = r22.xyz * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t506.x);
    r8i.y = bitcast<i32>(t506.y);
    r8i.z = bitcast<i32>(t506.z);
    // 726: mad r3.xyz, r8.xyzx, r3.xyzx, r20.xyzx
    let t507 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r20.xyz;
    r3i.x = bitcast<i32>(t507.x);
    r3i.y = bitcast<i32>(t507.y);
    r3i.z = bitcast<i32>(t507.z);
    // 727: lt r1.z, l(5.00000000e-01), r0.y
    r1i.z = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r0i.y));
    // 728: mad r0.x, r0.x, r0.w, l(-5.00000000e-01)
    let t508 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.w) + -0.5;
    r0i.x = bitcast<i32>(t508);
    // 729: mad r0.x, -r0.x, l(2.00000000e+00), l(1.00000000e+00)
    let t509 = (-bitcast<f32>(r0i.x)) * 2.0 + 1.0;
    r0i.x = bitcast<i32>(t509);
    // 730: add r8.xyz, -r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t510 = (-r17.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t510.x);
    r8i.y = bitcast<i32>(t510.y);
    r8i.z = bitcast<i32>(t510.z);
    // 731: mad r8.xyz, -r0.x, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t511 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x))) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t511.x);
    r8i.y = bitcast<i32>(t511.y);
    r8i.z = bitcast<i32>(t511.z);
    // 732: add r0.x, r0.y, r0.y
    let t512 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t512);
    // 733: mul r0.xyw, r17.xyxz, r0.x
    let t513 = r17.xyz * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t513.x);
    r0i.y = bitcast<i32>(t513.y);
    r0i.w = bitcast<i32>(t513.z);
    // 734: movc_sat r0.xyw, r1.z, r8.xyxz, r0.xyxw
    let t514 = saturate(select(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), (r1i.zzz != vec3<i32>(0i))));
    r0i.x = bitcast<i32>(t514.x);
    r0i.y = bitcast<i32>(t514.y);
    r0i.w = bitcast<i32>(t514.z);
    // 735: mad r0.xyw, r7.xyxz, r3.xyxz, r0.xyxw
    let t515 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t515.x);
    r0i.y = bitcast<i32>(t515.y);
    r0i.w = bitcast<i32>(t515.z);
    // 736: add r0.xyw, r0.xyxw, r9.xyxz
    let t516 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r0i.x = bitcast<i32>(t516.x);
    r0i.y = bitcast<i32>(t516.y);
    r0i.w = bitcast<i32>(t516.z);
    // 737: min r1.z, r7.w, l(1.00000000e+00)
    let t517 = min(bitcast<f32>(r7i.w), 1.0);
    r1i.z = bitcast<i32>(t517);
    // 738: max r1.z, r1.z, r8.w
    let t518 = max(bitcast<f32>(r1i.z), bitcast<f32>(r8i.w));
    r1i.z = bitcast<i32>(t518);
    // 739: max r0.xyw, r0.xyxw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t519 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t519.x);
    r0i.y = bitcast<i32>(t519.y);
    r0i.w = bitcast<i32>(t519.z);
    // 740: min r0.xyw, r1.z, r0.xyxw
    let t520 = min(vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)));
    r0i.x = bitcast<i32>(t520.x);
    r0i.y = bitcast<i32>(t520.y);
    r0i.w = bitcast<i32>(t520.z);
    // 741: mad r3.xyz, r6.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r4.xyzx
    let t521 = r6.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r4.xyz;
    r3i.x = bitcast<i32>(t521.x);
    r3i.y = bitcast<i32>(t521.y);
    r3i.z = bitcast<i32>(t521.z);
    // 742: dp3 r1.z, r3.xyzx, r3.xyzx
    let t522 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.z = bitcast<i32>(t522);
    // 743: max r1.z, r1.z, l(1.17549435e-38)
    let t523 = max(bitcast<f32>(r1i.z), 1.1754944e-38);
    r1i.z = bitcast<i32>(t523);
    // 744: rsq r1.z, r1.z
    let t524 = inverseSqrt(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t524);
    // 745: mul r3.xyz, r1.z, r3.xyzx
    let t525 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t525.x);
    r3i.y = bitcast<i32>(t525.y);
    r3i.z = bitcast<i32>(t525.z);
    // 746: dp3 r1.z, -r3.xyzx, r2.xyzx
    let t526 = dot((-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.z = bitcast<i32>(t526);
    // 747: dp3 r1.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r1.w = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 748: add r3.xyz, r1.w, -cb0[7].xyzx
    let t527 = r1.www + (-ac_light_color().xyz);
    r3i.x = bitcast<i32>(t527.x);
    r3i.y = bitcast<i32>(t527.y);
    r3i.z = bitcast<i32>(t527.z);
    // 749: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t528 = saturate(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3i.x = bitcast<i32>(t528.x);
    r3i.y = bitcast<i32>(t528.y);
    r3i.z = bitcast<i32>(t528.z);
    // 750: mad r4.xyz, r5.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t529 = r5.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t529.x;
    r4.y = t529.y;
    r4.z = t529.z;
    // 751: dp3 r1.w, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r1.w = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 752: add r5.xyz, -r4.xyzx, r1.w
    let t530 = (-r4.xyz) + r1.www;
    r5.x = t530.x;
    r5.y = t530.y;
    r5.z = t530.z;
    // 753: mad_sat r4.xyz, r5.xyzx, l(-2.00000000e+00, -2.00000000e+00, -2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t531 = saturate(r5.xyz * vec3<f32>(-2.0, -2.0, -2.0) + r4.xyz);
    r4.x = t531.x;
    r4.y = t531.y;
    r4.z = t531.z;
    // 754: dp3 r1.w, v10.xyzx, r2.xyzx
    r1.w = dot(v10.xyz, vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    // 755: mul r2.xy, r1.xyxx, cb0[22].xyxx
    let t532 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r2i.x = bitcast<i32>(t532.x);
    r2i.y = bitcast<i32>(t532.y);
    // 756: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 757: mad r1.y, -r1.y, cb0[22].y, cb0[22].y
    let t533 = (-bitcast<f32>(r1i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.y = bitcast<i32>(t533);
    // 758: movc r1.x, r1.x, r1.y, r2.y
    r1i.x = select(r2i.y, r1i.y, (r1i.x != i32(0i)));
    // 759: mul r1.y, r2.x, l(2.50000000e-01)
    let t534 = bitcast<f32>(r2i.x) * 0.25;
    r1i.y = bitcast<i32>(t534);
    // 760: ge r2.x, r1.y, -r1.y
    r2i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.y) >= (-bitcast<f32>(r1i.y)));
    // 761: frc r1.y, |r1.y|
    let t535 = fract(abs(bitcast<f32>(r1i.y)));
    r1i.y = bitcast<i32>(t535);
    // 762: movc r1.y, r2.x, r1.y, -r1.y
    let t536 = select((-bitcast<f32>(r1i.y)), bitcast<f32>(r1i.y), (r2i.x != i32(0i)));
    r1i.y = bitcast<i32>(t536);
    // 763: mul r1.xy, r1.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t537 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec2<f32>(0.25, 4.0);
    r1i.x = bitcast<i32>(t537.x);
    r1i.y = bitcast<i32>(t537.y);
    // 764: ge r2.x, r1.x, -r1.x
    r2i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= (-bitcast<f32>(r1i.x)));
    // 765: frc r1.x, |r1.x|
    let t538 = fract(abs(bitcast<f32>(r1i.x)));
    r1i.x = bitcast<i32>(t538);
    // 766: movc r1.x, r2.x, r1.x, -r1.x
    let t539 = select((-bitcast<f32>(r1i.x)), bitcast<f32>(r1i.x), (r2i.x != i32(0i)));
    r1i.x = bitcast<i32>(t539);
    // 767: mul r1.x, r1.x, l(4.00000000e+00)
    let t540 = bitcast<f32>(r1i.x) * 4.0;
    r1i.x = bitcast<i32>(t540);
    // 768: ftoi r1.xy, r1.xyxx
    let t541 = vec2<i32>(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r1i.x = t541.x;
    r1i.y = t541.y;
    // 769: ishl r1.x, r1.x, l(2)
    r1i.x = r1i.x << (bitcast<u32>(2i) & u32(31u));
    // 770: iadd r1.x, r1.y, r1.x
    r1i.x = r1i.y + r1i.x;
    // 771: mul r1.x, l(6.25000000e-02), icb[r1.x + 3].w
    let t542 = 0.0625 * ac_hair_icb[r1i.x + 3].w;
    r1i.x = bitcast<i32>(t542);
    // 772: mul_sat r1.y, cb4[15].x, l(1.00001001e+00)
    let t543 = saturate(m.ext[15].x * 1.00001);
    r1i.y = bitcast<i32>(t543);
    // 773: ge r1.x, r1.y, r1.x
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.y) >= bitcast<f32>(r1i.x));
    // 774: and o0.w, r1.x, l(1065353216)
    let t544 = bitcast<f32>(r1i.x & 1065353216i);
    o0.w = t544;
    // 775: add_sat r1.y, r1.z, l(2.50000000e-01)
    let t545 = saturate(bitcast<f32>(r1i.z) + 0.25);
    r1i.y = bitcast<i32>(t545);
    // 776: mul r2.xyz, r3.xyzx, r1.y
    let t546 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y));
    r2i.x = bitcast<i32>(t546.x);
    r2i.y = bitcast<i32>(t546.y);
    r2i.z = bitcast<i32>(t546.z);
    // 777: mul r2.xyz, r4.xyzx, r2.xyzx
    let t547 = r4.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t547.x);
    r2i.y = bitcast<i32>(t547.y);
    r2i.z = bitcast<i32>(t547.z);
    // 778: max r0.z, r0.z, r1.w
    r0.z = max(r0.z, r1.w);
    // 779: add r0.z, r0.z, l(5.00000000e-01)
    r0.z = r0.z + 0.5;
    // 780: add_sat r0.z, -r0.z, l(1.00000000e+00)
    r0.z = saturate((-r0.z) + 1.0);
    // 781: mul r0.z, r0.z, r5.w
    r0.z = r0.z * r5.w;
    // 782: mad o0.xyz, r2.xyzx, r0.z, r0.xywx
    let t548 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * r0.zzz + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    o0.x = t548.x;
    o0.y = t548.y;
    o0.z = t548.z;
    // 783: discard_z r1.x
    if (r1i.x == 0i) { discard; }
    // 784: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_hair(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Its caster cuts nothing.
fn ac_cut(i: VsOut) {
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return vec4<f32>(0.0);
}
