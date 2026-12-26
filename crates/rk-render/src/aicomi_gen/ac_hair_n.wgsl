// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/hair, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_hair_n_icb = array<vec4<f32>, 19>(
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
fn ac_hair_n(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    var r25 = vec4<f32>(0.0);
    var r25i = vec4<i32>(0i);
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
    r3.x = t11.x;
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
    r3.w = dot(r5.xyz, r5.xyz);
    // 86: max r3.w, r3.w, l(1.17549435e-38)
    r3.w = max(r3.w, 1.1754944e-38);
    // 87: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 88: mul r5.xyz, r3.w, r5.xyzx
    let t21 = r3.www * r5.xyz;
    r5.x = t21.x;
    r5.y = t21.y;
    r5.z = t21.z;
    // 89: dp3 r3.w, r5.xyzx, r6.xyzx
    r3.w = dot(r5.xyz, r6.xyz);
    // 90: mad r5.xy, v8.xyxx, cb4[0].xyxx, cb4[0].zwzz
    let t22 = v8.xy * m.ext[0].xy + m.ext[0].zw;
    r5.x = t22.x;
    r5.y = t22.y;
    // 91: sample_indexable(texture2d) r4.w, r5.xyxx, t0.xzwy, s1
    r4.w = ac_sample(main_tex, 0u, r5.xy, vec4<f32>(0.0)).y;
    // 92: add r4.w, -r4.w, l(1.00000000e+00)
    r4.w = (-r4.w) + 1.0;
    // 93: mad r5.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t23 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r5.x = t23.x;
    r5.y = t23.y;
    r5.z = t23.z;
    // 94: add r2.w, r2.w, l(-9.49999988e-01)
    let t24 = bitcast<f32>(r2i.w) + -0.95;
    r2i.w = bitcast<i32>(t24);
    // 95: mul_sat r2.w, r2.w, l(3.00000000e+00)
    let t25 = saturate(bitcast<f32>(r2i.w) * 3.0);
    r2i.w = bitcast<i32>(t25);
    // 96: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    r3.w = saturate(r3.w * -0.3 + 0.15);
    // 97: max r2.w, r2.w, r3.w
    let t26 = max(bitcast<f32>(r2i.w), r3.w);
    r2i.w = bitcast<i32>(t26);
    // 98: mul r5.xyz, r2.w, r5.xyzx
    let t27 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r5.xyz;
    r5.x = t27.x;
    r5.y = t27.y;
    r5.z = t27.z;
    // 99: mul r5.xyz, r4.w, r5.xyzx
    let t28 = r4.www * r5.xyz;
    r5.x = t28.x;
    r5.y = t28.y;
    r5.z = t28.z;
    // 100: mad r7.xy, v8.xyxx, cb4[10].xyxx, cb4[10].zwzz
    let t29 = v8.xy * m.ext[10].xy + m.ext[10].zw;
    r7i.x = bitcast<i32>(t29.x);
    r7i.y = bitcast<i32>(t29.y);
    // 101: sample_indexable(texture2d) r7.xyzw, r7.xyxx, t1.xyzw, s2
    let t30 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t30.x);
    r7i.y = bitcast<i32>(t30.y);
    r7i.z = bitcast<i32>(t30.z);
    r7i.w = bitcast<i32>(t30.w);
    // 102: mul r2.w, r7.y, cb4[8].w
    let t31 = bitcast<f32>(r7i.y) * m.ext[8].w;
    r2i.w = bitcast<i32>(t31);
    // 103: add r8.xyz, cb4[8].xyzx, -cb4[9].xyzx
    let t32 = m.ext[8].xyz + (-m.ext[9].xyz);
    r8i.x = bitcast<i32>(t32.x);
    r8i.y = bitcast<i32>(t32.y);
    r8i.z = bitcast<i32>(t32.z);
    // 104: mad r8.xyz, r2.w, r8.xyzx, cb4[9].xyzx
    let t33 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + m.ext[9].xyz;
    r8i.x = bitcast<i32>(t33.x);
    r8i.y = bitcast<i32>(t33.y);
    r8i.z = bitcast<i32>(t33.z);
    // 105: mul r2.w, r7.z, cb4[6].w
    let t34 = bitcast<f32>(r7i.z) * m.ext[6].w;
    r2i.w = bitcast<i32>(t34);
    // 106: add r9.xyz, -r8.xyzx, cb4[6].xyzx
    let t35 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + m.ext[6].xyz;
    r9i.x = bitcast<i32>(t35.x);
    r9i.y = bitcast<i32>(t35.y);
    r9i.z = bitcast<i32>(t35.z);
    // 107: mad r8.xyz, r2.w, r9.xyzx, r8.xyzx
    let t36 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t36.x);
    r8i.y = bitcast<i32>(t36.y);
    r8i.z = bitcast<i32>(t36.z);
    // 108: mad r7.yz, v8.xxyx, cb4[4].xxyx, cb4[4].zzwz
    let t37 = v8.xy * m.ext[4].xy + m.ext[4].zw;
    r7i.y = bitcast<i32>(t37.x);
    r7i.z = bitcast<i32>(t37.y);
    // 109: sample_indexable(texture2d) r7.yz, r7.yzyy, t2.yxzw, s3
    let t38 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec4<f32>(0.0)).xz;
    r7i.y = bitcast<i32>(t38.x);
    r7i.z = bitcast<i32>(t38.y);
    // 110: mul r2.w, r7.z, cb4[5].w
    let t39 = bitcast<f32>(r7i.z) * m.ext[5].w;
    r2i.w = bitcast<i32>(t39);
    // 111: add r9.xyz, -r8.xyzx, cb4[5].xyzx
    let t40 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + m.ext[5].xyz;
    r9i.x = bitcast<i32>(t40.x);
    r9i.y = bitcast<i32>(t40.y);
    r9i.z = bitcast<i32>(t40.z);
    // 112: mad r8.xyz, r2.w, r9.xyzx, r8.xyzx
    let t41 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t41.x);
    r8i.y = bitcast<i32>(t41.y);
    r8i.z = bitcast<i32>(t41.z);
    // 113: add r2.w, r7.w, l(-5.00000007e-02)
    let t42 = bitcast<f32>(r7i.w) + -0.05;
    r2i.w = bitcast<i32>(t42);
    // 114: mul_sat r2.w, r2.w, l(1.11111116e+00)
    let t43 = saturate(bitcast<f32>(r2i.w) * 1.1111112);
    r2i.w = bitcast<i32>(t43);
    // 115: mad r3.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r3.w = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    // 116: mul r2.w, r2.w, r2.w
    let t44 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t44);
    // 117: mad r2.w, r3.w, r2.w, l(-1.00000000e+00)
    let t45 = r3.w * bitcast<f32>(r2i.w) + -1.0;
    r2i.w = bitcast<i32>(t45);
    // 118: mul_sat r2.w, r2.w, l(-2.00000000e+00)
    let t46 = saturate(bitcast<f32>(r2i.w) * -2.0);
    r2i.w = bitcast<i32>(t46);
    // 119: mul r2.w, r2.w, cb4[3].w
    let t47 = bitcast<f32>(r2i.w) * m.ext[3].w;
    r2i.w = bitcast<i32>(t47);
    // 120: add r9.xyz, -r8.xyzx, cb4[3].xyzx
    let t48 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + m.ext[3].xyz;
    r9i.x = bitcast<i32>(t48.x);
    r9i.y = bitcast<i32>(t48.y);
    r9i.z = bitcast<i32>(t48.z);
    // 121: mad r9.xyz, r2.w, r9.xyzx, r8.xyzx
    let t49 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r9i.x = bitcast<i32>(t49.x);
    r9i.y = bitcast<i32>(t49.y);
    r9i.z = bitcast<i32>(t49.z);
    // 122: ne r7.zw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[14].zzzy
    let t50 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(0.0, 0.0) != m.ext[14].zy);
    r7i.z = t50.x;
    r7i.w = t50.y;
    // 123: movc r8.xyz, r7.z, r9.xyzx, r8.xyzx
    let t51 = select(r8i.xyz, r9i.xyz, (r7i.zzz != vec3<i32>(0i)));
    r8i.x = t51.x;
    r8i.y = t51.y;
    r8i.z = t51.z;
    // 124: mul r2.w, r7.x, cb4[2].w
    let t52 = bitcast<f32>(r7i.x) * m.ext[2].w;
    r2i.w = bitcast<i32>(t52);
    // 125: add r9.xyz, -r8.xyzx, cb4[2].xyzx
    let t53 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + m.ext[2].xyz;
    r9i.x = bitcast<i32>(t53.x);
    r9i.y = bitcast<i32>(t53.y);
    r9i.z = bitcast<i32>(t53.z);
    // 126: mad r9.xyz, r2.w, r9.xyzx, r8.xyzx
    let t54 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r9i.x = bitcast<i32>(t54.x);
    r9i.y = bitcast<i32>(t54.y);
    r9i.z = bitcast<i32>(t54.z);
    // 127: max r2.w, cb4[7].w, l(0.00000000e+00)
    let t55 = max(m.ext[7].w, 0.0);
    r2i.w = bitcast<i32>(t55);
    // 128: min r2.w, r2.w, l(8.99999976e-01)
    let t56 = min(bitcast<f32>(r2i.w), 0.9);
    r2i.w = bitcast<i32>(t56);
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
    r11.z = v6.y;
    // 135: mul r11.xyz, r0.z, r11.xyzx
    let t57 = r0.zzz * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r11i.x = bitcast<i32>(t57.x);
    r11i.y = bitcast<i32>(t57.y);
    r11.z = t57.z;
    // 136: mad r10.xyz, r10.xyzx, r0.y, r11.xyzx
    let t58 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r10i.x = bitcast<i32>(t58.x);
    r10i.y = bitcast<i32>(t58.y);
    r10i.z = bitcast<i32>(t58.z);
    // 137: mov r11.x, v5.z
    r11i.x = bitcast<i32>(v5.z);
    // 138: mov r11.y, v7.z
    r11i.y = bitcast<i32>(v7.z);
    // 139: mov r11.z, v6.z
    r11.z = v6.z;
    // 140: mad r0.yzw, r11.xxyz, r0.w, r10.xxyz
    let t59 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r0i.y = bitcast<i32>(t59.x);
    r0.z = t59.y;
    r0i.w = bitcast<i32>(t59.z);
    // 141: dp3 r0.w, r0.yzwy, r0.yzwy
    let t60 = dot(vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)));
    r0i.w = bitcast<i32>(t60);
    // 142: max r0.w, r0.w, l(1.17549435e-38)
    let t61 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t61);
    // 143: rsq r0.w, r0.w
    let t62 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t62);
    // 144: mul r0.yz, r0.w, r0.yyzy
    let t63 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r0i.y), r0.z);
    r0i.y = bitcast<i32>(t63.x);
    r0.z = t63.y;
    // 145: mul r0.y, r0.y, cb4[14].x
    let t64 = bitcast<f32>(r0i.y) * m.ext[14].x;
    r0i.y = bitcast<i32>(t64);
    // 146: mul r10.x, r0.y, l(-9.99999978e-03)
    let t65 = bitcast<f32>(r0i.y) * -0.01;
    r10i.x = bitcast<i32>(t65);
    // 147: mul r0.y, r0.z, cb4[13].w
    let t66 = r0.z * m.ext[13].w;
    r0i.y = bitcast<i32>(t66);
    // 148: mul r10.y, r0.y, l(-1.00000001e-01)
    let t67 = bitcast<f32>(r0i.y) * -0.1;
    r10i.y = bitcast<i32>(t67);
    // 149: mul r0.yz, r1.z, cb0[6].xxyx
    let t68 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * vec4<f32>(g.light_dir.xyz, 0.0).xy;
    r0i.y = bitcast<i32>(t68.x);
    r0.z = t68.y;
    // 150: mul r0.y, r0.y, cb4[14].x
    let t69 = bitcast<f32>(r0i.y) * m.ext[14].x;
    r0i.y = bitcast<i32>(t69);
    // 151: mul r11.x, r0.y, l(9.99999978e-03)
    let t70 = bitcast<f32>(r0i.y) * 0.01;
    r11i.x = bitcast<i32>(t70);
    // 152: mul r0.y, r0.z, cb4[13].w
    let t71 = r0.z * m.ext[13].w;
    r0i.y = bitcast<i32>(t71);
    // 153: mul r11.y, r0.y, l(-5.00000007e-02)
    let t72 = bitcast<f32>(r0i.y) * -0.05;
    r11i.y = bitcast<i32>(t72);
    // 154: mad r0.y, cb4[13].y, l(-2.00000000e+00), l(2.00000000e+00)
    let t73 = m.ext[13].y * -2.0 + 2.0;
    r0i.y = bitcast<i32>(t73);
    // 155: add r0.z, -cb4[13].y, l(1.50000000e+00)
    r0.z = (-m.ext[13].y) + 1.5;
    // 156: round_ne r0.w, cb4[13].y
    let t74 = round(m.ext[13].y);
    r0i.w = bitcast<i32>(t74);
    // 157: add r0.z, -r0.y, r0.z
    r0.z = (-bitcast<f32>(r0i.y)) + r0.z;
    // 158: mad r12.y, r0.w, r0.z, r0.y
    let t75 = bitcast<f32>(r0i.w) * r0.z + bitcast<f32>(r0i.y);
    r12i.y = bitcast<i32>(t75);
    // 159: add r0.y, r12.y, l(-1.00000000e+00)
    let t76 = bitcast<f32>(r12i.y) + -1.0;
    r0i.y = bitcast<i32>(t76);
    // 160: mul r12.w, r0.y, l(-5.60000002e-01)
    let t77 = bitcast<f32>(r0i.y) * -0.56;
    r12i.w = bitcast<i32>(t77);
    // 161: dp3 r0.y, v9.xyzx, r2.xyzx
    let t78 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r0i.y = bitcast<i32>(t78);
    // 162: add r0.y, -r0.y, l(1.00000000e+00)
    let t79 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t79);
    // 163: max r0.y, r0.y, l(9.99999975e-05)
    let t80 = max(bitcast<f32>(r0i.y), 0.0001);
    r0i.y = bitcast<i32>(t80);
    // 164: log r0.y, r0.y
    let t81 = log2(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t81);
    // 165: mul r0.y, r0.y, cb4[13].x
    let t82 = bitcast<f32>(r0i.y) * m.ext[13].x;
    r0i.y = bitcast<i32>(t82);
    // 166: exp r0.y, r0.y
    let t83 = exp2(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t83);
    // 167: mul_sat r0.y, r0.y, cb4[14].w
    let t84 = saturate(bitcast<f32>(r0i.y) * m.ext[14].w);
    r0i.y = bitcast<i32>(t84);
    // 168: add r0.zw, r10.xxxy, r11.xxxy
    let t85 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) + vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y));
    r0.z = t85.x;
    r0i.w = bitcast<i32>(t85.y);
    // 169: add r0.w, r0.w, cb4[13].z
    let t86 = bitcast<f32>(r0i.w) + m.ext[13].z;
    r0i.w = bitcast<i32>(t86);
    // 170: mov r12.xz, l(1.00000000e+00, 0, 0, 0)
    let t87 = vec2<i32>(bitcast<i32>(1.0), 0i);
    r12i.x = t87.x;
    r12i.z = t87.y;
    // 171: mad r7.xz, v8.zzwz, r12.xxyx, r12.zzwz
    let t88 = v8.zw * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) + vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r7i.x = bitcast<i32>(t88.x);
    r7i.z = bitcast<i32>(t88.y);
    // 172: mad r0.zw, r0.zzzw, r12.xxxy, r7.xxxz
    let t89 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) + vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.z));
    r0.z = t89.x;
    r0i.w = bitcast<i32>(t89.y);
    // 173: sample_indexable(texture2d) r0.z, r0.zwzz, t3.yzxw, s4
    r0.z = ac_sample(line_tex, 3u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).x;
    // 174: mul r0.z, r0.z, r2.w
    r0.z = r0.z * bitcast<f32>(r2i.w);
    // 175: add r0.y, -r0.y, l(1.00000000e+00)
    let t90 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t90);
    // 176: mul r0.y, r0.y, r0.z
    let t91 = bitcast<f32>(r0i.y) * r0.z;
    r0i.y = bitcast<i32>(t91);
    // 177: add r0.z, -r7.y, l(1.00000000e+00)
    r0.z = (-bitcast<f32>(r7i.y)) + 1.0;
    // 178: mul r0.y, r0.z, r0.y
    let t92 = r0.z * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t92);
    // 179: movc r7.xyz, r7.w, r9.xyzx, r8.xyzx
    let t93 = select(r8i.xyz, r9i.xyz, (r7i.www != vec3<i32>(0i)));
    r7i.x = t93.x;
    r7i.y = t93.y;
    r7i.z = t93.z;
    // 180: add r8.xyz, -r7.xyzx, cb4[7].xyzx
    let t94 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + m.ext[7].xyz;
    r8i.x = bitcast<i32>(t94.x);
    r8i.y = bitcast<i32>(t94.y);
    r8i.z = bitcast<i32>(t94.z);
    // 181: mad r7.xyz, r0.y, r8.xyzx, r7.xyzx
    let t95 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t95.x);
    r7i.y = bitcast<i32>(t95.y);
    r7i.z = bitcast<i32>(t95.z);
    // 182: dp3 r0.z, r2.xyzx, r6.xyzx
    r0.z = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), r6.xyz);
    // 183: mul r0.w, cb4[12].w, l(3.00000012e-01)
    let t96 = m.ext[12].w * 0.3;
    r0i.w = bitcast<i32>(t96);
    // 184: max r0.w, r0.w, cb4[12].y
    let t97 = max(bitcast<f32>(r0i.w), m.ext[12].y);
    r0i.w = bitcast<i32>(t97);
    // 185: mad_sat r2.w, r0.z, l(-3.49999994e-01), l(9.49999988e-01)
    let t98 = saturate(r0.z * -0.35 + 0.95);
    r2i.w = bitcast<i32>(t98);
    // 186: mad r8.xyz, r7.xyzx, r2.w, -r7.xyzx
    let t99 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = bitcast<i32>(t99.x);
    r8i.y = bitcast<i32>(t99.y);
    r8i.z = bitcast<i32>(t99.z);
    // 187: mad r7.xyz, r0.w, r8.xyzx, r7.xyzx
    let t100 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t100.x);
    r7i.y = bitcast<i32>(t100.y);
    r7i.z = bitcast<i32>(t100.z);
    // 188: mad_sat r5.xyz, cb4[12].y, r5.xyzx, r7.xyzx
    let t101 = saturate(m.ext[12].yyy * r5.xyz + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r5.x = t101.x;
    r5.y = t101.y;
    r5.z = t101.z;
    // 189: mad r7.xyz, r5.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t102 = r5.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r7i.x = bitcast<i32>(t102.x);
    r7i.y = bitcast<i32>(t102.y);
    r7i.z = bitcast<i32>(t102.z);
    // 190: add r0.w, r7.y, r7.x
    let t103 = bitcast<f32>(r7i.y) + bitcast<f32>(r7i.x);
    r0i.w = bitcast<i32>(t103);
    // 191: add r0.w, r7.z, r0.w
    let t104 = bitcast<f32>(r7i.z) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t104);
    // 192: mad r8.xyz, r0.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t105 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t105.x);
    r8i.y = bitcast<i32>(t105.y);
    r8i.z = bitcast<i32>(t105.z);
    // 193: mad r0.w, r8.x, l(6.49999976e-01), l(1.00000000e+00)
    let t106 = bitcast<f32>(r8i.x) * 0.65 + 1.0;
    r0i.w = bitcast<i32>(t106);
    // 194: dp3 r2.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t107 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r2i.w = bitcast<i32>(t107);
    // 195: mul_sat r2.w, r2.w, l(1.00000000e+01)
    let t108 = saturate(bitcast<f32>(r2i.w) * 10.0);
    r2i.w = bitcast<i32>(t108);
    // 196: mad r3.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r3.w = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    // 197: mul r2.w, r2.w, r2.w
    let t109 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t109);
    // 198: mul r2.w, r2.w, r3.w
    let t110 = bitcast<f32>(r2i.w) * r3.w;
    r2i.w = bitcast<i32>(t110);
    // 199: min r2.w, r2.w, l(1.00000000e+00)
    let t111 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t111);
    // 200: mad r9.xyz, cb0[6].xyzx, r1.z, -r2.xyzx
    let t112 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r9i.x = bitcast<i32>(t112.x);
    r9i.y = bitcast<i32>(t112.y);
    r9i.z = bitcast<i32>(t112.z);
    // 201: mad r9.xyz, r2.w, r9.xyzx, r2.xyzx
    let t113 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r9i.x = bitcast<i32>(t113.x);
    r9i.y = bitcast<i32>(t113.y);
    r9i.z = bitcast<i32>(t113.z);
    // 202: dp3 r1.z, r9.xyzx, r6.xyzx
    let t114 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), r6.xyz);
    r1i.z = bitcast<i32>(t114);
    // 203: mov_sat r2.w, r1.z
    let t115 = saturate(bitcast<f32>(r1i.z));
    r2i.w = bitcast<i32>(t115);
    // 204: max r3.w, cb4[12].z, l(1.00000005e-03)
    r3.w = max(m.ext[12].z, 0.001);
    // 205: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 206: add r4.w, -r4.w, l(1.00000000e+00)
    r4.w = (-r4.w) + 1.0;
    // 207: mul r5.w, r3.w, r4.w
    r5.w = r3.w * r4.w;
    // 208: mul r7.w, r5.w, cb4[1].z
    let t116 = r5.w * m.ext[1].z;
    r7i.w = bitcast<i32>(t116);
    // 209: mov_sat r7.w, r7.w
    let t117 = saturate(bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t117);
    // 210: add r7.w, -r7.w, l(1.00000000e+00)
    let t118 = (-bitcast<f32>(r7i.w)) + 1.0;
    r7i.w = bitcast<i32>(t118);
    // 211: mul r2.w, r2.w, r7.w
    let t119 = bitcast<f32>(r2i.w) * bitcast<f32>(r7i.w);
    r2i.w = bitcast<i32>(t119);
    // 212: mul r2.w, r2.w, l(9.52381015e-01)
    let t120 = bitcast<f32>(r2i.w) * 0.952381;
    r2i.w = bitcast<i32>(t120);
    // 213: sample_c_lz_indexable(texture2d) r8.x, v4.xyxx, t5.x, s0, v4.z
    let t121 = ac_shadow;
    r8i.x = bitcast<i32>(t121);
    // 214: add r8.w, -cb3[27].x, l(1.00000000e+00)
    let t122 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r8i.w = bitcast<i32>(t122);
    // 215: mad r8.x, r8.x, cb3[27].x, r8.w
    let t123 = bitcast<f32>(r8i.x) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r8i.w);
    r8i.x = bitcast<i32>(t123);
    // 216: ge r8.w, l(0.00000000e+00), v4.z
    r8i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 217: ge r9.x, v4.z, l(1.00000000e+00)
    r9i.x = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 218: or r8.w, r8.w, r9.x
    r8i.w = r8i.w | r9i.x;
    // 219: movc r8.x, r8.w, l(1.00000000e+00), r8.x
    r8i.x = select(r8i.x, bitcast<i32>(1.0), (r8i.w != i32(0i)));
    // 220: mul r8.x, r8.x, cb2[11].z
    let t124 = bitcast<f32>(r8i.x) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r8i.x = bitcast<i32>(t124);
    // 221: sample_indexable(texture2d) r2.w, r2.w, t4.xzwy, s5
    let t125 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)), 0.0).y;
    r2i.w = bitcast<i32>(t125);
    // 222: div r1.xy, r1.xyxx, v1.w
    let t126 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) / v1.ww;
    r1i.x = bitcast<i32>(t126.x);
    r1i.y = bitcast<i32>(t126.y);
    // 223: min r8.w, cb0[11].x, cb2[11].y
    let t127 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r8i.w = bitcast<i32>(t127);
    // 224: ftoi r8.w, r8.w
    r8i.w = i32(bitcast<f32>(r8i.w));
    // 225: add r9.xyz, v2.xyzx, -cb0[20].xyzx
    let t128 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r9i.x = bitcast<i32>(t128.x);
    r9i.y = bitcast<i32>(t128.y);
    r9i.z = bitcast<i32>(t128.z);
    // 226: dp3 r9.x, r9.xyzx, r9.xyzx
    let t129 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t129);
    // 227: mad_sat r9.x, r9.x, cb3[31].x, cb3[31].y
    let t130 = saturate(bitcast<f32>(r9i.x) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r9i.x = bitcast<i32>(t130);
    // 228: mov r9.yzw, l(0, 0, 0, 0)
    let t131 = vec3<i32>(0i, 0i, 0i);
    r9i.y = t131.x;
    r9i.z = t131.y;
    r9i.w = t131.z;
    // 229: mov r10.x, l(0)
    r10i.x = 0i;
    // 230: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 231: uge r10.y, r10.x, r8.w
        r10i.y = select(i32(0i), i32(-1i), bitcast<u32>(r10i.x) >= bitcast<u32>(r8i.w));
        // 232: breakp_nz r10.y
        if (r10i.y != 0i) { break; }
        // 233: ushr r10.y, r10.x, l(2)
        r10i.y = bitcast<i32>(bitcast<u32>(r10i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 234: and r10.z, r10.x, l(3)
        r10i.z = r10i.x & 3i;
        // 235: dp4 r10.y, cb2[r10.y + 12].xyzw, icb[r10.z + 0].xyzw
        let t132 = dot(ac_per_draw(r10i.y + 12).xyzw, ac_hair_n_icb[r10i.z + 0].xyzw);
        r10i.y = bitcast<i32>(t132);
        // 236: ftoi r10.y, r10.y
        r10i.y = i32(bitcast<f32>(r10i.y));
        // 237: mad r11.xyz, -v2.xyzx, cb1[r10.y + 0].w, cb1[r10.y + 0].xyzx
        let t133 = (-v2.xyz) * ac_add_light(i, r10i.y, 0).www + ac_add_light(i, r10i.y, 0).xyz;
        r11i.x = bitcast<i32>(t133.x);
        r11i.y = bitcast<i32>(t133.y);
        r11.z = t133.z;
        // 238: dp3 r10.z, r11.xyzx, r11.xyzx
        let t134 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z));
        r10i.z = bitcast<i32>(t134);
        // 239: max r10.z, r10.z, l(6.10351563e-05)
        let t135 = max(bitcast<f32>(r10i.z), 6.1035156e-5);
        r10i.z = bitcast<i32>(t135);
        // 240: rsq r10.w, r10.z
        let t136 = inverseSqrt(bitcast<f32>(r10i.z));
        r10i.w = bitcast<i32>(t136);
        // 241: mul r11.xyz, r10.w, r11.xyzx
        let t137 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
        r11i.x = bitcast<i32>(t137.x);
        r11i.y = bitcast<i32>(t137.y);
        r11.z = t137.z;
        // 242: rcp r10.w, r10.z
        let t138 = 1.0 / bitcast<f32>(r10i.z);
        r10i.w = bitcast<i32>(t138);
        // 243: mul r10.z, r10.z, cb1[r10.y + 512].x
        let t139 = bitcast<f32>(r10i.z) * ac_add_light(i, r10i.y, 512).x;
        r10i.z = bitcast<i32>(t139);
        // 244: mad r10.z, -r10.z, r10.z, l(1.00000000e+00)
        let t140 = (-bitcast<f32>(r10i.z)) * bitcast<f32>(r10i.z) + 1.0;
        r10i.z = bitcast<i32>(t140);
        // 245: max r10.z, r10.z, l(0.00000000e+00)
        let t141 = max(bitcast<f32>(r10i.z), 0.0);
        r10i.z = bitcast<i32>(t141);
        // 246: mul r10.z, r10.z, r10.z
        let t142 = bitcast<f32>(r10i.z) * bitcast<f32>(r10i.z);
        r10i.z = bitcast<i32>(t142);
        // 247: mul r10.z, r10.z, r10.w
        let t143 = bitcast<f32>(r10i.z) * bitcast<f32>(r10i.w);
        r10i.z = bitcast<i32>(t143);
        // 248: dp3 r10.w, cb1[r10.y + 768].xyzx, r11.xyzx
        let t144 = dot(ac_add_light(i, r10i.y, 768).xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z));
        r10i.w = bitcast<i32>(t144);
        // 249: mad_sat r10.w, r10.w, cb1[r10.y + 512].z, cb1[r10.y + 512].w
        let t145 = saturate(bitcast<f32>(r10i.w) * ac_add_light(i, r10i.y, 512).z + ac_add_light(i, r10i.y, 512).w);
        r10i.w = bitcast<i32>(t145);
        // 250: mul r10.w, r10.w, r10.w
        let t146 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t146);
        // 251: mul r10.z, r10.w, r10.z
        let t147 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z);
        r10i.z = bitcast<i32>(t147);
        // 252: ftoi r10.w, cb3[r10.y + 33].w
        r10i.w = i32(ac_add_shadow(r10i.y, 33).w);
        // 253: ige r11.w, r10.w, l(0)
        r11i.w = select(i32(0i), i32(-1i), r10i.w >= 0i);
        // 254: if_nz r11.w
        if (r11i.w != 0i) {
            // 255: ne r11.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r10.y + 33].z
            r11i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r10i.y, 33).z);
            // 256: if_nz r11.w
            if (r11i.w != 0i) {
                // 257: ge r12.xyz, |r11.zzyz|, |r11.xyxx|
                let t148 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(r11.z, r11.z, bitcast<f32>(r11i.y))) >= abs(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))));
                r12i.x = t148.x;
                r12i.y = t148.y;
                r12i.z = t148.z;
                // 258: and r11.w, r12.y, r12.x
                r11i.w = r12i.y & r12i.x;
                // 259: lt r12.xyw, -r11.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t149 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(r11.z, bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t149.x;
                r12i.y = t149.y;
                r12i.w = t149.z;
                // 260: movc r12.xy, r12.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t150 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r12i.x = t150.x;
                r12i.y = t150.y;
                // 261: and r12.w, r12.w, l(1065353216)
                r12i.w = r12i.w & 1065353216i;
                // 262: movc r12.y, r12.z, r12.y, r12.w
                r12i.y = select(r12i.w, r12i.y, (r12i.z != i32(0i)));
                // 263: movc r11.w, r11.w, r12.x, r12.y
                r11i.w = select(r12i.y, r12i.x, (r11i.w != i32(0i)));
                // 264: round_z r12.x, cb3[r10.y + 33].w
                let t151 = trunc(ac_add_shadow(r10i.y, 33).w);
                r12i.x = bitcast<i32>(t151);
                // 265: add r11.w, r11.w, r12.x
                let t152 = bitcast<f32>(r11i.w) + bitcast<f32>(r12i.x);
                r11i.w = bitcast<i32>(t152);
                // 266: ftoi r10.w, r11.w
                r10i.w = i32(bitcast<f32>(r11i.w));
                // 267: endif
            }
            // 268: ishl r10.w, r10.w, l(2)
            r10i.w = r10i.w << (bitcast<u32>(2i) & u32(31u));
            // 269: mul r12.xyzw, v2.y, cb3[r10.w + 290].xyzw
            let t153 = v2.yyyy * ac_add_shadow(r10i.w, 290).xyzw;
            r12i.x = bitcast<i32>(t153.x);
            r12i.y = bitcast<i32>(t153.y);
            r12i.z = bitcast<i32>(t153.z);
            r12i.w = bitcast<i32>(t153.w);
            // 270: mad r12.xyzw, cb3[r10.w + 289].xyzw, v2.x, r12.xyzw
            let t154 = ac_add_shadow(r10i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t154.x);
            r12i.y = bitcast<i32>(t154.y);
            r12i.z = bitcast<i32>(t154.z);
            r12i.w = bitcast<i32>(t154.w);
            // 271: mad r12.xyzw, cb3[r10.w + 291].xyzw, v2.z, r12.xyzw
            let t155 = ac_add_shadow(r10i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t155.x);
            r12i.y = bitcast<i32>(t155.y);
            r12i.z = bitcast<i32>(t155.z);
            r12i.w = bitcast<i32>(t155.w);
            // 272: add r12.xyzw, r12.xyzw, cb3[r10.w + 292].xyzw
            let t156 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + ac_add_shadow(r10i.w, 292).xyzw;
            r12i.x = bitcast<i32>(t156.x);
            r12i.y = bitcast<i32>(t156.y);
            r12i.z = bitcast<i32>(t156.z);
            r12i.w = bitcast<i32>(t156.w);
            // 273: div r12.xyz, r12.xyzx, r12.w
            let t157 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) / vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t157.x);
            r12i.y = bitcast<i32>(t157.y);
            r12i.z = bitcast<i32>(t157.z);
            // 274: sample_c_lz_indexable(texture2d) r10.w, r12.xyxx, t6.x, s0, r12.z
            let t158 = 1.0;
            r10i.w = bitcast<i32>(t158);
            // 275: add r11.w, l(1.00000000e+00), -cb3[r10.y + 33].x
            let t159 = 1.0 + (-ac_add_shadow(r10i.y, 33).x);
            r11i.w = bitcast<i32>(t159);
            // 276: mad r10.w, r10.w, cb3[r10.y + 33].x, r11.w
            let t160 = bitcast<f32>(r10i.w) * ac_add_shadow(r10i.y, 33).x + bitcast<f32>(r11i.w);
            r10i.w = bitcast<i32>(t160);
            // 277: ge r11.w, l(0.00000000e+00), r12.z
            r11i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r12i.z));
            // 278: ge r12.x, r12.z, l(1.00000000e+00)
            r12i.x = select(i32(0i), i32(-1i), bitcast<f32>(r12i.z) >= 1.0);
            // 279: or r11.w, r11.w, r12.x
            r11i.w = r11i.w | r12i.x;
            // 280: movc r10.w, r11.w, l(1.00000000e+00), r10.w
            r10i.w = select(r10i.w, bitcast<i32>(1.0), (r11i.w != i32(0i)));
            // 281: else
        } else {
            // 282: mov r10.w, l(1.00000000e+00)
            r10i.w = bitcast<i32>(1.0);
            // 283: endif
        }
        // 284: add r11.w, -r10.w, l(1.00000000e+00)
        let t161 = (-bitcast<f32>(r10i.w)) + 1.0;
        r11i.w = bitcast<i32>(t161);
        // 285: mad r10.w, r9.x, r11.w, r10.w
        let t162 = bitcast<f32>(r9i.x) * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t162);
        // 286: and r11.w, cb2[10].x, cb1[r10.y + 1280].x
        r11i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r10i.y, 1280).x);
        // 287: mul r10.z, r10.w, r10.z
        let t163 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z);
        r10i.z = bitcast<i32>(t163);
        // 288: mul r10.yzw, r10.z, cb1[r10.y + 256].xxyz
        let t164 = vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * ac_add_light(i, r10i.y, 256).xyz;
        r10i.y = bitcast<i32>(t164.x);
        r10i.z = bitcast<i32>(t164.y);
        r10i.w = bitcast<i32>(t164.z);
        // 289: dp3_sat r11.x, r6.xyzx, r11.xyzx
        let t165 = saturate(dot(r6.xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z)));
        r11i.x = bitcast<i32>(t165);
        // 290: mad r10.yzw, r10.yyzw, r11.x, r9.yyzw
        let t166 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
        r10i.y = bitcast<i32>(t166.x);
        r10i.z = bitcast<i32>(t166.y);
        r10i.w = bitcast<i32>(t166.z);
        // 291: movc r9.yzw, r11.w, r10.yyzw, r9.yyzw
        let t167 = select(r9i.yzw, r10i.yzw, (r11i.www != vec3<i32>(0i)));
        r9i.y = t167.x;
        r9i.z = t167.y;
        r9i.w = t167.z;
        // 292: iadd r10.x, r10.x, l(1)
        r10i.x = r10i.x + 1i;
        // 293: endloop
    }
    // 294: mov r10.xyzw, l(0, 0, 0, 0)
    r10i = vec4<i32>(0i, 0i, 0i, 0i);
    // 295: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 296: uge r11.x, r10.w, r8.w
        r11i.x = select(i32(0i), i32(-1i), bitcast<u32>(r10i.w) >= bitcast<u32>(r8i.w));
        // 297: breakp_nz r11.x
        if (r11i.x != 0i) { break; }
        // 298: ushr r11.x, r10.w, l(2)
        r11i.x = bitcast<i32>(bitcast<u32>(r10i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 299: and r11.y, r10.w, l(3)
        r11i.y = r10i.w & 3i;
        // 300: dp4 r11.x, cb2[r11.x + 12].xyzw, icb[r11.y + 0].xyzw
        let t168 = dot(ac_per_draw(r11i.x + 12).xyzw, ac_hair_n_icb[r11i.y + 0].xyzw);
        r11i.x = bitcast<i32>(t168);
        // 301: ftoi r11.x, r11.x
        r11i.x = i32(bitcast<f32>(r11i.x));
        // 302: mad r11.yzw, -v2.xxyz, cb1[r11.x + 0].w, cb1[r11.x + 0].xxyz
        let t169 = (-v2.xyz) * ac_add_light(i, r11i.x, 0).www + ac_add_light(i, r11i.x, 0).xyz;
        r11i.y = bitcast<i32>(t169.x);
        r11.z = t169.y;
        r11i.w = bitcast<i32>(t169.z);
        // 303: dp3 r12.x, r11.yzwy, r11.yzwy
        let t170 = dot(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)));
        r12i.x = bitcast<i32>(t170);
        // 304: max r12.x, r12.x, l(6.10351563e-05)
        let t171 = max(bitcast<f32>(r12i.x), 6.1035156e-5);
        r12i.x = bitcast<i32>(t171);
        // 305: rsq r12.y, r12.x
        let t172 = inverseSqrt(bitcast<f32>(r12i.x));
        r12i.y = bitcast<i32>(t172);
        // 306: mul r11.yzw, r11.yyzw, r12.y
        let t173 = vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y));
        r11i.y = bitcast<i32>(t173.x);
        r11.z = t173.y;
        r11i.w = bitcast<i32>(t173.z);
        // 307: rcp r12.y, r12.x
        let t174 = 1.0 / bitcast<f32>(r12i.x);
        r12i.y = bitcast<i32>(t174);
        // 308: mul r12.x, r12.x, cb1[r11.x + 512].x
        let t175 = bitcast<f32>(r12i.x) * ac_add_light(i, r11i.x, 512).x;
        r12i.x = bitcast<i32>(t175);
        // 309: mad r12.x, -r12.x, r12.x, l(1.00000000e+00)
        let t176 = (-bitcast<f32>(r12i.x)) * bitcast<f32>(r12i.x) + 1.0;
        r12i.x = bitcast<i32>(t176);
        // 310: max r12.x, r12.x, l(0.00000000e+00)
        let t177 = max(bitcast<f32>(r12i.x), 0.0);
        r12i.x = bitcast<i32>(t177);
        // 311: mul r12.x, r12.x, r12.x
        let t178 = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.x);
        r12i.x = bitcast<i32>(t178);
        // 312: mul r12.x, r12.x, r12.y
        let t179 = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.y);
        r12i.x = bitcast<i32>(t179);
        // 313: dp3 r12.y, cb1[r11.x + 768].xyzx, r11.yzwy
        let t180 = dot(ac_add_light(i, r11i.x, 768).xyz, vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)));
        r12i.y = bitcast<i32>(t180);
        // 314: mad_sat r12.y, r12.y, cb1[r11.x + 512].z, cb1[r11.x + 512].w
        let t181 = saturate(bitcast<f32>(r12i.y) * ac_add_light(i, r11i.x, 512).z + ac_add_light(i, r11i.x, 512).w);
        r12i.y = bitcast<i32>(t181);
        // 315: mul r12.y, r12.y, r12.y
        let t182 = bitcast<f32>(r12i.y) * bitcast<f32>(r12i.y);
        r12i.y = bitcast<i32>(t182);
        // 316: mul r12.x, r12.y, r12.x
        let t183 = bitcast<f32>(r12i.y) * bitcast<f32>(r12i.x);
        r12i.x = bitcast<i32>(t183);
        // 317: ftoi r12.y, cb3[r11.x + 33].w
        r12i.y = i32(ac_add_shadow(r11i.x, 33).w);
        // 318: ige r12.z, r12.y, l(0)
        r12i.z = select(i32(0i), i32(-1i), r12i.y >= 0i);
        // 319: if_nz r12.z
        if (r12i.z != 0i) {
            // 320: ne r12.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r11.x + 33].z
            r12i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r11i.x, 33).z);
            // 321: if_nz r12.z
            if (r12i.z != 0i) {
                // 322: ge r13.xyz, |r11.wwzw|, |r11.yzyy|
                let t184 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), r11.z)) >= abs(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.y))));
                r13i.x = t184.x;
                r13i.y = t184.y;
                r13i.z = t184.z;
                // 323: and r12.z, r13.y, r13.x
                r12i.z = r13i.y & r13i.x;
                // 324: lt r13.xyw, -r11.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t185 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r11i.w), r11.z, bitcast<f32>(r11i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r13i.x = t185.x;
                r13i.y = t185.y;
                r13i.w = t185.z;
                // 325: movc r13.xy, r13.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t186 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r13i.xy != vec2<i32>(0i)));
                r13i.x = t186.x;
                r13i.y = t186.y;
                // 326: and r12.w, r13.w, l(1065353216)
                r12i.w = r13i.w & 1065353216i;
                // 327: movc r12.w, r13.z, r13.y, r12.w
                r12i.w = select(r12i.w, r13i.y, (r13i.z != i32(0i)));
                // 328: movc r12.z, r12.z, r13.x, r12.w
                r12i.z = select(r12i.w, r13i.x, (r12i.z != i32(0i)));
                // 329: round_z r12.w, cb3[r11.x + 33].w
                let t187 = trunc(ac_add_shadow(r11i.x, 33).w);
                r12i.w = bitcast<i32>(t187);
                // 330: add r12.z, r12.z, r12.w
                let t188 = bitcast<f32>(r12i.z) + bitcast<f32>(r12i.w);
                r12i.z = bitcast<i32>(t188);
                // 331: ftoi r12.y, r12.z
                r12i.y = i32(bitcast<f32>(r12i.z));
                // 332: endif
            }
            // 333: ishl r12.y, r12.y, l(2)
            r12i.y = r12i.y << (bitcast<u32>(2i) & u32(31u));
            // 334: mul r13.xyzw, v2.y, cb3[r12.y + 290].xyzw
            let t189 = v2.yyyy * ac_add_shadow(r12i.y, 290).xyzw;
            r13i.x = bitcast<i32>(t189.x);
            r13i.y = bitcast<i32>(t189.y);
            r13i.z = bitcast<i32>(t189.z);
            r13i.w = bitcast<i32>(t189.w);
            // 335: mad r13.xyzw, cb3[r12.y + 289].xyzw, v2.x, r13.xyzw
            let t190 = ac_add_shadow(r12i.y, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
            r13i.x = bitcast<i32>(t190.x);
            r13i.y = bitcast<i32>(t190.y);
            r13i.z = bitcast<i32>(t190.z);
            r13i.w = bitcast<i32>(t190.w);
            // 336: mad r13.xyzw, cb3[r12.y + 291].xyzw, v2.z, r13.xyzw
            let t191 = ac_add_shadow(r12i.y, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
            r13i.x = bitcast<i32>(t191.x);
            r13i.y = bitcast<i32>(t191.y);
            r13i.z = bitcast<i32>(t191.z);
            r13i.w = bitcast<i32>(t191.w);
            // 337: add r13.xyzw, r13.xyzw, cb3[r12.y + 292].xyzw
            let t192 = vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) + ac_add_shadow(r12i.y, 292).xyzw;
            r13i.x = bitcast<i32>(t192.x);
            r13i.y = bitcast<i32>(t192.y);
            r13i.z = bitcast<i32>(t192.z);
            r13i.w = bitcast<i32>(t192.w);
            // 338: div r12.yzw, r13.xxyz, r13.w
            let t193 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) / vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w));
            r12i.y = bitcast<i32>(t193.x);
            r12i.z = bitcast<i32>(t193.y);
            r12i.w = bitcast<i32>(t193.z);
            // 339: sample_c_lz_indexable(texture2d) r12.y, r12.yzyy, t6.x, s0, r12.w
            let t194 = 1.0;
            r12i.y = bitcast<i32>(t194);
            // 340: add r12.z, l(1.00000000e+00), -cb3[r11.x + 33].x
            let t195 = 1.0 + (-ac_add_shadow(r11i.x, 33).x);
            r12i.z = bitcast<i32>(t195);
            // 341: mad r12.y, r12.y, cb3[r11.x + 33].x, r12.z
            let t196 = bitcast<f32>(r12i.y) * ac_add_shadow(r11i.x, 33).x + bitcast<f32>(r12i.z);
            r12i.y = bitcast<i32>(t196);
            // 342: ge r12.z, l(0.00000000e+00), r12.w
            r12i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r12i.w));
            // 343: ge r12.w, r12.w, l(1.00000000e+00)
            r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r12i.w) >= 1.0);
            // 344: or r12.z, r12.w, r12.z
            r12i.z = r12i.w | r12i.z;
            // 345: movc r12.y, r12.z, l(1.00000000e+00), r12.y
            r12i.y = select(r12i.y, bitcast<i32>(1.0), (r12i.z != i32(0i)));
            // 346: else
        } else {
            // 347: mov r12.y, l(1.00000000e+00)
            r12i.y = bitcast<i32>(1.0);
            // 348: endif
        }
        // 349: add r12.z, -r12.y, l(1.00000000e+00)
        let t197 = (-bitcast<f32>(r12i.y)) + 1.0;
        r12i.z = bitcast<i32>(t197);
        // 350: mad r12.y, r9.x, r12.z, r12.y
        let t198 = bitcast<f32>(r9i.x) * bitcast<f32>(r12i.z) + bitcast<f32>(r12i.y);
        r12i.y = bitcast<i32>(t198);
        // 351: and r12.z, cb2[10].x, cb1[r11.x + 1280].x
        r12i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r11i.x, 1280).x);
        // 352: mul r12.x, r12.y, r12.x
        let t199 = bitcast<f32>(r12i.y) * bitcast<f32>(r12i.x);
        r12i.x = bitcast<i32>(t199);
        // 353: mul r12.xyw, r12.x, cb1[r11.x + 256].xyxz
        let t200 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * ac_add_light(i, r11i.x, 256).xyz;
        r12i.x = bitcast<i32>(t200.x);
        r12i.y = bitcast<i32>(t200.y);
        r12i.w = bitcast<i32>(t200.z);
        // 354: dp3 r11.x, r11.yzwy, r6.xyzx
        let t201 = dot(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)), r6.xyz);
        r11i.x = bitcast<i32>(t201);
        // 355: mad r11.x, r11.x, l(5.00000000e-01), l(5.00000000e-01)
        let t202 = bitcast<f32>(r11i.x) * 0.5 + 0.5;
        r11i.x = bitcast<i32>(t202);
        // 356: mad r11.xyz, r11.x, r12.xywx, r10.xyzx
        let t203 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r11i.x = bitcast<i32>(t203.x);
        r11i.y = bitcast<i32>(t203.y);
        r11.z = t203.z;
        // 357: movc r10.xyz, r12.z, r11.xyzx, r10.xyzx
        let t204 = select(r10i.xyz, vec3<i32>(r11i.x, r11i.y, bitcast<i32>(r11.z)), (r12i.zzz != vec3<i32>(0i)));
        r10i.x = t204.x;
        r10i.y = t204.y;
        r10i.z = t204.z;
        // 358: iadd r10.w, r10.w, l(1)
        r10i.w = r10i.w + 1i;
        // 359: endloop
    }
    // 360: add r10.xyz, -r9.yzwy, r10.xyzx
    let t205 = (-vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t205.x);
    r10i.y = bitcast<i32>(t205.y);
    r10i.z = bitcast<i32>(t205.z);
    // 361: mad r9.xyz, r10.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r9.yzwy
    let t206 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t206.x);
    r9i.y = bitcast<i32>(t206.y);
    r9i.z = bitcast<i32>(t206.z);
    // 362: log r10.xyz, r9.xyzx
    let t207 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r10i.x = bitcast<i32>(t207.x);
    r10i.y = bitcast<i32>(t207.y);
    r10i.z = bitcast<i32>(t207.z);
    // 363: mul r10.xyz, r10.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t208 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r10i.x = bitcast<i32>(t208.x);
    r10i.y = bitcast<i32>(t208.y);
    r10i.z = bitcast<i32>(t208.z);
    // 364: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t209 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t209.x);
    r10i.y = bitcast<i32>(t209.y);
    r10i.z = bitcast<i32>(t209.z);
    // 365: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t210 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t210.x);
    r10i.y = bitcast<i32>(t210.y);
    r10i.z = bitcast<i32>(t210.z);
    // 366: mov_sat r9.xyz, r9.xyzx
    let t211 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t211.x);
    r9i.y = bitcast<i32>(t211.y);
    r9i.z = bitcast<i32>(t211.z);
    // 367: add r9.xyz, r10.xyzx, r9.xyzx
    let t212 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t212.x);
    r9i.y = bitcast<i32>(t212.y);
    r9i.z = bitcast<i32>(t212.z);
    // 368: dp3 r8.w, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t213 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r8i.w = bitcast<i32>(t213);
    // 369: add r9.w, -r2.w, l(1.00000000e+00)
    let t214 = (-bitcast<f32>(r2i.w)) + 1.0;
    r9i.w = bitcast<i32>(t214);
    // 370: mad_sat r9.w, r8.x, r9.w, r8.w
    let t215 = saturate(bitcast<f32>(r8i.x) * bitcast<f32>(r9i.w) + bitcast<f32>(r8i.w));
    r9i.w = bitcast<i32>(t215);
    // 371: add r10.xy, r9.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t216 = vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec2<f32>(-0.7, -0.3);
    r10i.x = bitcast<i32>(t216.x);
    r10i.y = bitcast<i32>(t216.y);
    // 372: mul_sat r10.xy, r10.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t217 = saturate(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r10i.x = bitcast<i32>(t217.x);
    r10i.y = bitcast<i32>(t217.y);
    // 373: mad r10.zw, r10.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t218 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r10i.z = bitcast<i32>(t218.x);
    r10i.w = bitcast<i32>(t218.y);
    // 374: mul r10.xy, r10.xyxx, r10.xyxx
    let t219 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y));
    r10i.x = bitcast<i32>(t219.x);
    r10i.y = bitcast<i32>(t219.y);
    // 375: mul r10.xy, r10.xyxx, r10.zwzz
    let t220 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t220.x);
    r10i.y = bitcast<i32>(t220.y);
    // 376: min r10.xy, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t221 = min(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)), vec2<f32>(1.0, 1.0));
    r10i.x = bitcast<i32>(t221.x);
    r10i.y = bitcast<i32>(t221.y);
    // 377: max r10.z, r2.w, r10.x
    let t222 = max(bitcast<f32>(r2i.w), bitcast<f32>(r10i.x));
    r10i.z = bitcast<i32>(t222);
    // 378: mad r11.xyz, r4.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t223 = r4.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r11i.x = bitcast<i32>(t223.x);
    r11i.y = bitcast<i32>(t223.y);
    r11.z = t223.z;
    // 379: max r11.xyz, r11.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t224 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z), vec3<f32>(-0.15, -0.15, -0.15));
    r11i.x = bitcast<i32>(t224.x);
    r11i.y = bitcast<i32>(t224.y);
    r11.z = t224.z;
    // 380: min r11.xyz, r11.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t225 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z), vec3<f32>(0.15, 0.15, 0.15));
    r11i.x = bitcast<i32>(t225.x);
    r11i.y = bitcast<i32>(t225.y);
    r11.z = t225.z;
    // 381: add r11.xyz, r2.xyzx, r11.xyzx
    let t226 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r11i.x = bitcast<i32>(t226.x);
    r11i.y = bitcast<i32>(t226.y);
    r11.z = t226.z;
    // 382: dp3 r10.w, r11.xyzx, r11.xyzx
    let t227 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z));
    r10i.w = bitcast<i32>(t227);
    // 383: max r10.w, r10.w, l(1.17549435e-38)
    let t228 = max(bitcast<f32>(r10i.w), 1.1754944e-38);
    r10i.w = bitcast<i32>(t228);
    // 384: rsq r10.w, r10.w
    let t229 = inverseSqrt(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t229);
    // 385: mul r11.xyz, r10.w, r11.xyzx
    let t230 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r11i.x = bitcast<i32>(t230.x);
    r11i.y = bitcast<i32>(t230.y);
    r11.z = t230.z;
    // 386: dp3 r10.w, r6.xyzx, r11.xyzx
    let t231 = dot(r6.xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z));
    r10i.w = bitcast<i32>(t231);
    // 387: add r11.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t232 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r11i.x = bitcast<i32>(t232.x);
    r11i.y = bitcast<i32>(t232.y);
    r11.z = t232.z;
    r11i.w = bitcast<i32>(t232.w);
    // 388: dp3 r11.y, r11.yzwy, r11.yzwy
    let t233 = dot(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)));
    r11i.y = bitcast<i32>(t233);
    // 389: sqrt r11.y, r11.y
    let t234 = sqrt(bitcast<f32>(r11i.y));
    r11i.y = bitcast<i32>(t234);
    // 390: div_sat r11.x, r11.x, r11.y
    let t235 = saturate(bitcast<f32>(r11i.x) / bitcast<f32>(r11i.y));
    r11i.x = bitcast<i32>(t235);
    // 391: add r11.xy, r11.x, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t236 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) + vec2<f32>(-0.5000076, -0.7499962);
    r11i.x = bitcast<i32>(t236.x);
    r11i.y = bitcast<i32>(t236.y);
    // 392: mul r11.xy, r11.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t237 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r11i.x = bitcast<i32>(t237.x);
    r11i.y = bitcast<i32>(t237.y);
    // 393: mov_sat r11.x, r11.x
    let t238 = saturate(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t238);
    // 394: mul r11.z, r11.x, l(5.00000000e-01)
    r11.z = bitcast<f32>(r11i.x) * 0.5;
    // 395: max r11.y, r11.y, l(0.00000000e+00)
    let t239 = max(bitcast<f32>(r11i.y), 0.0);
    r11i.y = bitcast<i32>(t239);
    // 396: mad r11.x, -r11.x, l(5.00000000e-01), l(1.00000000e+00)
    let t240 = (-bitcast<f32>(r11i.x)) * 0.5 + 1.0;
    r11i.x = bitcast<i32>(t240);
    // 397: mad r11.x, r11.y, r11.x, r11.z
    let t241 = bitcast<f32>(r11i.y) * bitcast<f32>(r11i.x) + r11.z;
    r11i.x = bitcast<i32>(t241);
    // 398: add r11.z, r11.x, l(5.49999997e-02)
    r11.z = bitcast<f32>(r11i.x) + 0.055;
    // 399: mul r11.yz, r11.xxzx, l(0.00000000e+00, 7.73993805e-02, 9.47867334e-01, 0.00000000e+00)
    let t242 = vec2<f32>(bitcast<f32>(r11i.x), r11.z) * vec2<f32>(0.07739938, 0.94786733);
    r11i.y = bitcast<i32>(t242.x);
    r11.z = t242.y;
    // 400: log r11.z, r11.z
    r11.z = log2(r11.z);
    // 401: mul r11.z, r11.z, l(2.40000010e+00)
    r11.z = r11.z * 2.4;
    // 402: exp r11.z, r11.z
    r11.z = exp2(r11.z);
    // 403: ge r11.x, l(4.04499993e-02), r11.x
    r11i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r11i.x));
    // 404: movc r11.x, r11.x, r11.y, r11.z
    r11i.x = select(bitcast<i32>(r11.z), r11i.y, (r11i.x != i32(0i)));
    // 405: mad r11.y, -r11.x, l(-5.00000000e-01), r10.w
    let t243 = (-bitcast<f32>(r11i.x)) * -0.5 + bitcast<f32>(r10i.w);
    r11i.y = bitcast<i32>(t243);
    // 406: mad r11.z, -r11.x, l(-5.00000000e-01), l(1.00000000e+00)
    r11.z = (-bitcast<f32>(r11i.x)) * -0.5 + 1.0;
    // 407: div r11.y, r11.y, r11.z
    let t244 = bitcast<f32>(r11i.y) / r11.z;
    r11i.y = bitcast<i32>(t244);
    // 408: add r11.z, r11.y, l(2.00000003e-01)
    r11.z = bitcast<f32>(r11i.y) + 0.2;
    // 409: mul r11.yz, r11.yyzy, l(0.00000000e+00, 7.69230783e-01, 7.69230783e-01, 0.00000000e+00)
    let t245 = vec2<f32>(bitcast<f32>(r11i.y), r11.z) * vec2<f32>(0.7692308, 0.7692308);
    r11i.y = bitcast<i32>(t245.x);
    r11.z = t245.y;
    // 410: max r12.xyz, r3.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t246 = max(vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r12i.x = bitcast<i32>(t246.x);
    r12i.y = bitcast<i32>(t246.y);
    r12i.z = bitcast<i32>(t246.z);
    // 411: min r12.xyz, r12.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t247 = min(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r12i.x = bitcast<i32>(t247.x);
    r12i.y = bitcast<i32>(t247.y);
    r12i.z = bitcast<i32>(t247.z);
    // 412: dp3 r11.w, r12.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t248 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r11i.w = bitcast<i32>(t248);
    // 413: ge r12.w, r12.y, r12.z
    r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r12i.y) >= bitcast<f32>(r12i.z));
    // 414: and r12.w, r12.w, l(1065353216)
    r12i.w = r12i.w & 1065353216i;
    // 415: add r13.xy, -r12.zyzz, r12.yzyy
    let t249 = (-vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.y))) + vec2<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r13i.x = bitcast<i32>(t249.x);
    r13i.y = bitcast<i32>(t249.y);
    // 416: mad r13.xy, r12.w, r13.xyxx, r12.zyzz
    let t250 = vec2<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) + vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.y));
    r13i.x = bitcast<i32>(t250.x);
    r13i.y = bitcast<i32>(t250.y);
    // 417: ge r12.w, r12.x, r13.x
    r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r12i.x) >= bitcast<f32>(r13i.x));
    // 418: and r12.w, r12.w, l(1065353216)
    r12i.w = r12i.w & 1065353216i;
    // 419: mov r13.z, r12.x
    r13i.z = r12i.x;
    // 420: add r14.xyz, -r13.xyzx, r13.zyxz
    let t251 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.y), bitcast<f32>(r13i.x));
    r14.x = t251.x;
    r14.y = t251.y;
    r14.z = t251.z;
    // 421: mad r13.xyz, r12.w, r14.xyzx, r13.xyzx
    let t252 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * r14.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t252.x);
    r13i.y = bitcast<i32>(t252.y);
    r13i.z = bitcast<i32>(t252.z);
    // 422: min r12.w, r13.y, r13.z
    let t253 = min(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.w = bitcast<i32>(t253);
    // 423: add r12.w, -r12.w, r13.x
    let t254 = (-bitcast<f32>(r12i.w)) + bitcast<f32>(r13i.x);
    r12i.w = bitcast<i32>(t254);
    // 424: add r13.x, r13.x, l(1.00000001e-10)
    let t255 = bitcast<f32>(r13i.x) + 1.0e-10;
    r13i.x = bitcast<i32>(t255);
    // 425: div r12.w, r12.w, r13.x
    let t256 = bitcast<f32>(r12i.w) / bitcast<f32>(r13i.x);
    r12i.w = bitcast<i32>(t256);
    // 426: mad r11.w, r11.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t257 = bitcast<f32>(r11i.w) * -0.3 + 0.3;
    r11i.w = bitcast<i32>(t257);
    // 427: max r0.x, r0.y, r0.x
    let t258 = max(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t258);
    // 428: max r11.w, r0.x, r11.w
    let t259 = max(bitcast<f32>(r0i.x), bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t259);
    // 429: mul r12.xyz, r11.w, r12.xyzx
    let t260 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t260.x);
    r12i.y = bitcast<i32>(t260.y);
    r12i.z = bitcast<i32>(t260.z);
    // 430: mad r11.w, r12.w, l(2.50000000e-01), l(1.00000000e+00)
    let t261 = bitcast<f32>(r12i.w) * 0.25 + 1.0;
    r11i.w = bitcast<i32>(t261);
    // 431: mul r12.xyz, r11.w, r12.xyzx
    let t262 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t262.x);
    r12i.y = bitcast<i32>(t262.y);
    r12i.z = bitcast<i32>(t262.z);
    // 432: log r13.xyz, r12.xyzx
    let t263 = log2(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r13i.x = bitcast<i32>(t263.x);
    r13i.y = bitcast<i32>(t263.y);
    r13i.z = bitcast<i32>(t263.z);
    // 433: mul r14.xyz, r13.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t264 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r14.x = t264.x;
    r14.y = t264.y;
    r14.z = t264.z;
    // 434: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t265 = max(r14.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t265.x;
    r14.y = t265.y;
    r14.z = t265.z;
    // 435: min r14.xyz, r14.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t266 = min(r14.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r14.x = t266.x;
    r14.y = t266.y;
    r14.z = t266.z;
    // 436: mov_sat r12.xyzw, r12.xyzw
    let t267 = saturate(vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
    r12i.x = bitcast<i32>(t267.x);
    r12i.y = bitcast<i32>(t267.y);
    r12i.z = bitcast<i32>(t267.z);
    r12i.w = bitcast<i32>(t267.w);
    // 437: add r14.xyz, r14.xyzx, r12.xyzx
    let t268 = r14.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r14.x = t268.x;
    r14.y = t268.y;
    r14.z = t268.z;
    // 438: dp3 r11.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t269 = dot(r14.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t269);
    // 439: mad r9.w, r9.w, l(6.99999988e-01), l(3.00000012e-01)
    let t270 = bitcast<f32>(r9i.w) * 0.7 + 0.3;
    r9i.w = bitcast<i32>(t270);
    // 440: mad r11.w, r11.w, l(8.00000012e-01), l(2.00000003e-01)
    let t271 = bitcast<f32>(r11i.w) * 0.8 + 0.2;
    r11i.w = bitcast<i32>(t271);
    // 441: mul r9.w, r9.w, r11.w
    let t272 = bitcast<f32>(r9i.w) * bitcast<f32>(r11i.w);
    r9i.w = bitcast<i32>(t272);
    // 442: min r15.xy, r9.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t273 = min(vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)), vec2<f32>(1.0, 10.0));
    r15.x = t273.x;
    r15.y = t273.y;
    // 443: sample_indexable(texture2d) r9.w, r11.z, t4.xzwy, s5
    let t274 = textureSampleLevel(lamp_tex, ramp_samp, r11.zz, 0.0).y;
    r9i.w = bitcast<i32>(t274);
    // 444: mad_sat r9.w, r9.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t275 = saturate(bitcast<f32>(r9i.w) * 1.2 + -0.3);
    r9i.w = bitcast<i32>(t275);
    // 445: sample_indexable(texture2d) r11.y, r11.y, t4.xyzw, s5
    let t276 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)), 0.0).y;
    r11i.y = bitcast<i32>(t276);
    // 446: mov_sat r11.y, r11.y
    let t277 = saturate(bitcast<f32>(r11i.y));
    r11i.y = bitcast<i32>(t277);
    // 447: add r11.z, -r15.x, l(1.00000000e+00)
    r11.z = (-r15.x) + 1.0;
    // 448: max r11.z, r10.z, r11.z
    r11.z = max(bitcast<f32>(r10i.z), r11.z);
    // 449: add r11.y, -r9.w, r11.y
    let t278 = (-bitcast<f32>(r9i.w)) + bitcast<f32>(r11i.y);
    r11i.y = bitcast<i32>(t278);
    // 450: mad r9.w, r11.z, r11.y, r9.w
    let t279 = r11.z * bitcast<f32>(r11i.y) + bitcast<f32>(r9i.w);
    r9i.w = bitcast<i32>(t279);
    // 451: mul r11.yzw, r6.xxyz, l(0.00000000e+00, 1.00000000e+00, -1.10000002e+00, 1.00000000e+00)
    let t280 = r6.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r11i.y = bitcast<i32>(t280.x);
    r11.z = t280.y;
    r11i.w = bitcast<i32>(t280.z);
    // 452: dp3 r11.y, r11.yzwy, r2.xyzx
    let t281 = dot(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r11i.y = bitcast<i32>(t281);
    // 453: add r11.zw, r1.z, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t282 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(0.5, 1.0);
    r11.z = t282.x;
    r11i.w = bitcast<i32>(t282.y);
    // 454: add_sat r11.z, r11.z, r11.z
    r11.z = saturate(r11.z + r11.z);
    // 455: mad_sat r3.w, -r4.w, r3.w, l(1.00000000e+00)
    r3.w = saturate((-r4.w) * r3.w + 1.0);
    // 456: mad r1.w, v6.y, r1.w, l(1.00000000e+00)
    r1.w = v6.y * r1.w + 1.0;
    // 457: mul_sat r1.w, r1.w, l(5.00000000e-01)
    r1.w = saturate(r1.w * 0.5);
    // 458: add r4.w, -r10.z, l(1.00000000e+00)
    r4.w = (-bitcast<f32>(r10i.z)) + 1.0;
    // 459: max r1.w, r1.w, r4.w
    r1.w = max(r1.w, r4.w);
    // 460: mul r1.w, r9.w, r1.w
    r1.w = bitcast<f32>(r9i.w) * r1.w;
    // 461: add r4.w, r11.y, l(6.00000024e-01)
    r4.w = bitcast<f32>(r11i.y) + 0.6;
    // 462: mad_sat r4.w, r4.w, l(-4.16666651e+00), l(5.00000000e+00)
    r4.w = saturate(r4.w * -4.1666665 + 5.0);
    // 463: mul r1.w, r1.w, r4.w
    r1.w = r1.w * r4.w;
    // 464: mul r1.w, r11.z, r1.w
    r1.w = r11.z * r1.w;
    // 465: mul r1.w, r3.w, r1.w
    r1.w = r3.w * r1.w;
    // 466: mul r0.w, r0.w, r1.w
    let t283 = bitcast<f32>(r0i.w) * r1.w;
    r0i.w = bitcast<i32>(t283);
    // 467: mad r16.xyzw, r15.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r16 = r15.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 468: add r1.w, r15.y, l(-1.00000000e+00)
    r1.w = r15.y + -1.0;
    // 469: mul r1.w, r1.w, l(1.11111112e-01)
    r1.w = r1.w * 0.11111111;
    // 470: max r1.w, r1.w, l(0.00000000e+00)
    r1.w = max(r1.w, 0.0);
    // 471: add r15.yzw, -r16.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t284 = (-r16.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r15.y = t284.x;
    r15.z = t284.y;
    r15.w = t284.z;
    // 472: mad r15.yzw, r1.w, r15.yyzw, r16.xxyz
    let t285 = r1.www * r15.yzw + r16.xyz;
    r15.y = t285.x;
    r15.z = t285.y;
    r15.w = t285.z;
    // 473: add r15.yzw, r8.y, r15.yyzw
    let t286 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r15.yzw;
    r15.y = t286.x;
    r15.z = t286.y;
    r15.w = t286.z;
    // 474: mad r16.xyz, v10.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r6.xyzx
    let t287 = v10.xyz * vec3<f32>(0.25, 0.25, 0.25) + r6.xyz;
    r16.x = t287.x;
    r16.y = t287.y;
    r16.z = t287.z;
    // 475: dp3 r1.w, r16.xyzx, r16.xyzx
    r1.w = dot(r16.xyz, r16.xyz);
    // 476: max r1.w, r1.w, l(1.17549435e-38)
    r1.w = max(r1.w, 1.1754944e-38);
    // 477: rsq r1.w, r1.w
    r1.w = inverseSqrt(r1.w);
    // 478: mul r16.xyz, r1.w, r16.xyzx
    let t288 = r1.www * r16.xyz;
    r16.x = t288.x;
    r16.y = t288.y;
    r16.z = t288.z;
    // 479: dp3 r1.w, r4.xyzx, r16.xyzx
    r1.w = dot(r4.xyz, r16.xyz);
    // 480: add r1.w, r1.w, l(3.00000000e+00)
    r1.w = r1.w + 3.0;
    // 481: mul_sat r1.w, r1.w, l(2.50000000e-01)
    r1.w = saturate(r1.w * 0.25);
    // 482: mad r16.xyz, r14.xyzx, r1.w, -r15.yzwy
    let t289 = r14.xyz * r1.www + (-r15.yzw);
    r16.x = t289.x;
    r16.y = t289.y;
    r16.z = t289.z;
    // 483: mad r16.xyz, r15.x, r16.xyzx, r15.yzwy
    let t290 = r15.xxx * r16.xyz + r15.yzw;
    r16.x = t290.x;
    r16.y = t290.y;
    r16.z = t290.z;
    // 484: mad r1.w, r1.z, l(8.00000012e-01), r6.y
    r1.w = bitcast<f32>(r1i.z) * 0.8 + r6.y;
    // 485: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    r1.w = saturate(r1.w * 0.5 + 0.3);
    // 486: mul r1.w, r7.w, r1.w
    r1.w = bitcast<f32>(r7i.w) * r1.w;
    // 487: mul_sat r4.w, r5.w, cb4[12].x
    r4.w = saturate(r5.w * m.ext[12].x);
    // 488: mul r2.w, r2.w, cb4[1].x
    let t291 = bitcast<f32>(r2i.w) * m.ext[1].x;
    r2i.w = bitcast<i32>(t291);
    // 489: sample_indexable(texture2d) r1.w, r1.w, t4.xywz, s5
    r1.w = textureSampleLevel(lamp_tex, ramp_samp, r1.ww, 0.0).z;
    // 490: mul r1.w, r1.w, cb4[1].y
    r1.w = r1.w * m.ext[1].y;
    // 491: max r1.w, r1.w, r2.w
    r1.w = max(r1.w, bitcast<f32>(r2i.w));
    // 492: max r2.w, r5.w, l(0.00000000e+00)
    let t292 = max(r5.w, 0.0);
    r2i.w = bitcast<i32>(t292);
    // 493: mul_sat r2.w, r2.w, cb4[1].w
    let t293 = saturate(bitcast<f32>(r2i.w) * m.ext[1].w);
    r2i.w = bitcast<i32>(t293);
    // 494: max r1.w, r1.w, r2.w
    r1.w = max(r1.w, bitcast<f32>(r2i.w));
    // 495: max r1.w, r4.w, r1.w
    r1.w = max(r4.w, r1.w);
    // 496: add r2.w, r1.w, r10.x
    let t294 = r1.w + bitcast<f32>(r10i.x);
    r2i.w = bitcast<i32>(t294);
    // 497: min r2.w, r2.w, l(1.00000000e+00)
    let t295 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t295);
    // 498: dp3 r7.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t296 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t296);
    // 499: add r8.y, -r2.w, l(1.00000000e+00)
    let t297 = (-bitcast<f32>(r2i.w)) + 1.0;
    r8i.y = bitcast<i32>(t297);
    // 500: min r9.w, r0.y, r8.y
    let t298 = min(bitcast<f32>(r0i.y), bitcast<f32>(r8i.y));
    r9i.w = bitcast<i32>(t298);
    // 501: add r7.w, r7.w, l(-2.50000000e-01)
    let t299 = bitcast<f32>(r7i.w) + -0.25;
    r7i.w = bitcast<i32>(t299);
    // 502: add_sat r7.w, r7.w, r7.w
    let t300 = saturate(bitcast<f32>(r7i.w) + bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t300);
    // 503: mul r7.w, r7.w, r9.w
    let t301 = bitcast<f32>(r7i.w) * bitcast<f32>(r9i.w);
    r7i.w = bitcast<i32>(t301);
    // 504: mul r7.w, r8.x, r7.w
    let t302 = bitcast<f32>(r8i.x) * bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t302);
    // 505: mad r7.w, r7.w, l(5.00000000e-01), l(1.00000000e+00)
    let t303 = bitcast<f32>(r7i.w) * 0.5 + 1.0;
    r7i.w = bitcast<i32>(t303);
    // 506: mul_sat r17.xyz, r7.w, r16.xyzx
    let t304 = saturate(vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r16.xyz);
    r17.x = t304.x;
    r17.y = t304.y;
    r17.z = t304.z;
    // 507: mad r18.xyz, r17.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t305 = r17.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r18.x = t305.x;
    r18.y = t305.y;
    r18.z = t305.z;
    // 508: dp3 r7.w, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t306 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t306);
    // 509: add r19.xyz, -r18.xyzx, r7.w
    let t307 = (-r18.xyz) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r19.x = t307.x;
    r19.y = t307.y;
    r19.z = t307.z;
    // 510: mad r18.xyz, r19.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r18.xyzx
    let t308 = r19.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r18.xyz;
    r18.x = t308.x;
    r18.y = t308.y;
    r18.z = t308.z;
    // 511: mad r19.xyz, r17.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t309 = r17.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r19.x = t309.x;
    r19.y = t309.y;
    r19.z = t309.z;
    // 512: dp3 r7.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t310 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t310);
    // 513: add r20.xyz, -r19.xyzx, r7.w
    let t311 = (-r19.xyz) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r20.x = t311.x;
    r20.y = t311.y;
    r20.z = t311.z;
    // 514: mad r19.xyz, r20.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r19.xyzx
    let t312 = r20.xyz * vec3<f32>(0.3, 0.3, 0.3) + r19.xyz;
    r19.x = t312.x;
    r19.y = t312.y;
    r19.z = t312.z;
    // 515: add r19.xyz, -r18.xyzx, r19.xyzx
    let t313 = (-r18.xyz) + r19.xyz;
    r19.x = t313.x;
    r19.y = t313.y;
    r19.z = t313.z;
    // 516: mad r18.xyz, r10.z, r19.xyzx, r18.xyzx
    let t314 = vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * r19.xyz + r18.xyz;
    r18.x = t314.x;
    r18.y = t314.y;
    r18.z = t314.z;
    // 517: mad r19.xyz, r5.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t315 = r5.www * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r19.x = t315.x;
    r19.y = t315.y;
    r19.z = t315.z;
    // 518: mov_sat r19.x, r19.x
    r19.x = saturate(r19.x);
    // 519: mad r7.w, r19.x, l(5.00000000e-01), l(5.00000000e-01)
    let t316 = r19.x * 0.5 + 0.5;
    r7i.w = bitcast<i32>(t316);
    // 520: mul r9.xyz, r7.w, r9.xyzx
    let t317 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t317.x);
    r9i.y = bitcast<i32>(t317.y);
    r9i.z = bitcast<i32>(t317.z);
    // 521: mad r11.yz, r0.y, l(0.00000000e+00, 2.00000003e-01, 1.20000005e-01, 0.00000000e+00), l(0.00000000e+00, 1.00000000e+00, 9.80000019e-01, 0.00000000e+00)
    let t318 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(0.2, 0.120000005) + vec2<f32>(1.0, 0.98);
    r11i.y = bitcast<i32>(t318.x);
    r11.z = t318.y;
    // 522: mul r20.xyz, r9.xyzx, r11.y
    let t319 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y));
    r20.x = t319.x;
    r20.y = t319.y;
    r20.z = t319.z;
    // 523: mul_sat r0.y, cb4[11].w, l(8.99999976e-01)
    let t320 = saturate(m.ext[11].w * 0.9);
    r0i.y = bitcast<i32>(t320);
    // 524: add r7.w, r0.y, l(5.00000000e-01)
    let t321 = bitcast<f32>(r0i.y) + 0.5;
    r7i.w = bitcast<i32>(t321);
    // 525: min r7.w, r7.w, l(1.00000000e+00)
    let t322 = min(bitcast<f32>(r7i.w), 1.0);
    r7i.w = bitcast<i32>(t322);
    // 526: add r9.w, r0.x, l(-1.00000000e+00)
    let t323 = bitcast<f32>(r0i.x) + -1.0;
    r9i.w = bitcast<i32>(t323);
    // 527: add_sat r10.z, -r9.w, l(1.00000000e+00)
    let t324 = saturate((-bitcast<f32>(r9i.w)) + 1.0);
    r10i.z = bitcast<i32>(t324);
    // 528: and r13.w, v11.x, l(1065353216)
    r13i.w = select(0i, -1i, front) & 1065353216i;
    // 529: mul r0.w, r0.w, r13.w
    let t325 = bitcast<f32>(r0i.w) * bitcast<f32>(r13i.w);
    r0i.w = bitcast<i32>(t325);
    // 530: mad r9.xyz, r9.xyzx, r11.y, r18.xyzx
    let t326 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)) + r18.xyz;
    r9i.x = bitcast<i32>(t326.x);
    r9i.y = bitcast<i32>(t326.y);
    r9i.z = bitcast<i32>(t326.z);
    // 531: mul r9.xyz, r0.w, r9.xyzx
    let t327 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t327.x);
    r9i.y = bitcast<i32>(t327.y);
    r9i.z = bitcast<i32>(t327.z);
    // 532: mul r9.xyz, r7.w, r9.xyzx
    let t328 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t328.x);
    r9i.y = bitcast<i32>(t328.y);
    r9i.z = bitcast<i32>(t328.z);
    // 533: add r18.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t329 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r18.x = t329.x;
    r18.y = t329.y;
    r18.z = t329.z;
    // 534: dp3 r0.w, r18.xyzx, r18.xyzx
    let t330 = dot(r18.xyz, r18.xyz);
    r0i.w = bitcast<i32>(t330);
    // 535: sqrt r0.w, r0.w
    let t331 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t331);
    // 536: mad r0.w, r0.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t332 = bitcast<f32>(r0i.w) * -0.06666667 + 1.0;
    r0i.w = bitcast<i32>(t332);
    // 537: max r0.w, r0.w, l(0.00000000e+00)
    let t333 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t333);
    // 538: mul r9.xyz, r0.w, r9.xyzx
    let t334 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t334.x);
    r9i.y = bitcast<i32>(t334.y);
    r9i.z = bitcast<i32>(t334.z);
    // 539: max r0.w, r10.z, r10.y
    let t335 = max(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y));
    r0i.w = bitcast<i32>(t335);
    // 540: mul r9.xyz, r0.w, r9.xyzx
    let t336 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t336.x);
    r9i.y = bitcast<i32>(t336.y);
    r9i.z = bitcast<i32>(t336.z);
    // 541: mul_sat r9.xyz, r9.xyzx, cb0[7].xyzx
    let t337 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * ac_light_color().xyz);
    r9i.x = bitcast<i32>(t337.x);
    r9i.y = bitcast<i32>(t337.y);
    r9i.z = bitcast<i32>(t337.z);
    // 542: mul r18.xy, r0.y, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t338 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(-0.6, 0.8);
    r18.x = t338.x;
    r18.y = t338.y;
    // 543: mad r7.w, r0.y, l(6.70000017e-01), l(3.30000013e-01)
    let t339 = bitcast<f32>(r0i.y) * 0.67 + 0.33;
    r7i.w = bitcast<i32>(t339);
    // 544: add r10.z, -r0.z, l(1.00000000e+00)
    let t340 = (-r0.z) + 1.0;
    r10i.z = bitcast<i32>(t340);
    // 545: max r10.z, r10.z, l(9.99999975e-05)
    let t341 = max(bitcast<f32>(r10i.z), 0.0001);
    r10i.z = bitcast<i32>(t341);
    // 546: mul r11.y, r10.z, r10.z
    let t342 = bitcast<f32>(r10i.z) * bitcast<f32>(r10i.z);
    r11i.y = bitcast<i32>(t342);
    // 547: mul r10.z, r10.z, r11.y
    let t343 = bitcast<f32>(r10i.z) * bitcast<f32>(r11i.y);
    r10i.z = bitcast<i32>(t343);
    // 548: mul r10.z, r10.z, l(2.50000000e-01)
    let t344 = bitcast<f32>(r10i.z) * 0.25;
    r10i.z = bitcast<i32>(t344);
    // 549: add r21.xyz, r2.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t345 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r21.x = t345.x;
    r21.y = t345.y;
    r21.z = t345.z;
    // 550: dp3 r11.y, r21.xyzx, r21.xyzx
    let t346 = dot(r21.xyz, r21.xyz);
    r11i.y = bitcast<i32>(t346);
    // 551: rsq r11.y, r11.y
    let t347 = inverseSqrt(bitcast<f32>(r11i.y));
    r11i.y = bitcast<i32>(t347);
    // 552: mul r21.xyz, r11.y, r21.xyzx
    let t348 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)) * r21.xyz;
    r21.x = t348.x;
    r21.y = t348.y;
    r21.z = t348.z;
    // 553: dp3 r11.y, r21.xyzx, r6.xyzx
    let t349 = dot(r21.xyz, r6.xyz);
    r11i.y = bitcast<i32>(t349);
    // 554: add r11.y, r11.y, l(1.00000000e+00)
    let t350 = bitcast<f32>(r11i.y) + 1.0;
    r11i.y = bitcast<i32>(t350);
    // 555: mad_sat r21.y, r11.y, l(-5.00000000e-01), l(1.00000000e+00)
    r21.y = saturate(bitcast<f32>(r11i.y) * -0.5 + 1.0);
    // 556: min r21.x, r10.z, l(1.00000000e+00)
    r21.x = min(bitcast<f32>(r10i.z), 1.0);
    // 557: movc r10.z, v11.x, l(1.00000000e+00), l(2.50000000e-01)
    r10i.z = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 558: mul r18.zw, r10.z, r21.xxxy
    let t351 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * r21.xy;
    r18.z = t351.x;
    r18.w = t351.y;
    // 559: mul r19.xw, r7.w, r18.zzzw
    let t352 = vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r18.zw;
    r19.x = t352.x;
    r19.w = t352.y;
    // 560: mad r21.xy, r15.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t353 = r15.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r21.x = t353.x;
    r21.y = t353.y;
    // 561: add r1.z, r1.z, r16.w
    let t354 = bitcast<f32>(r1i.z) + r16.w;
    r1i.z = bitcast<i32>(t354);
    // 562: add r10.z, -r21.x, l(1.00000000e+00)
    let t355 = (-r21.x) + 1.0;
    r10i.z = bitcast<i32>(t355);
    // 563: mul r1.z, r1.z, r10.z
    let t356 = bitcast<f32>(r1i.z) * bitcast<f32>(r10i.z);
    r1i.z = bitcast<i32>(t356);
    // 564: add r10.z, r16.w, r16.w
    let t357 = r16.w + r16.w;
    r10i.z = bitcast<i32>(t357);
    // 565: div r1.z, r1.z, r10.z
    let t358 = bitcast<f32>(r1i.z) / bitcast<f32>(r10i.z);
    r1i.z = bitcast<i32>(t358);
    // 566: add_sat r1.z, r1.z, r21.x
    let t359 = saturate(bitcast<f32>(r1i.z) + r21.x);
    r1i.z = bitcast<i32>(t359);
    // 567: min r1.z, r15.x, r1.z
    let t360 = min(r15.x, bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t360);
    // 568: add r21.xzw, -r15.yyzw, cb4[11].xxyz
    let t361 = (-r15.yzw) + m.ext[11].xyz;
    r21.x = t361.x;
    r21.z = t361.y;
    r21.w = t361.z;
    // 569: mad r21.xzw, r1.z, r21.xxzw, r15.yyzw
    let t362 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * r21.xzw + r15.yzw;
    r21.x = t362.x;
    r21.z = t362.y;
    r21.w = t362.z;
    // 570: dp2 r1.z, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r3.xzxx
    let t363 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(r3.x, bitcast<f32>(r3i.z)));
    r1i.z = bitcast<i32>(t363);
    // 571: dp3 r10.z, r21.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t364 = dot(r21.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r10i.z = bitcast<i32>(t364);
    // 572: mad r11.y, r5.w, l(-5.00000000e-01), r18.x
    let t365 = r5.w * -0.5 + r18.x;
    r11i.y = bitcast<i32>(t365);
    // 573: add r1.z, r1.z, r11.y
    let t366 = bitcast<f32>(r1i.z) + bitcast<f32>(r11i.y);
    r1i.z = bitcast<i32>(t366);
    // 574: add r1.z, r1.z, l(3.00000012e-01)
    let t367 = bitcast<f32>(r1i.z) + 0.3;
    r1i.z = bitcast<i32>(t367);
    // 575: add r22.xyz, -r21.xzwx, r10.z
    let t368 = (-r21.xzw) + vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z));
    r22.x = t368.x;
    r22.y = t368.y;
    r22.z = t368.z;
    // 576: mad r21.xzw, r1.z, r22.xxyz, r21.xxzw
    let t369 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * r22.xyz + r21.xzw;
    r21.x = t369.x;
    r21.z = t369.y;
    r21.w = t369.z;
    // 577: mov r6.w, l(1.00000000e+00)
    r6.w = 1.0;
    // 578: dp4 r22.x, cb2[25].xyzw, r6.xyzw
    r22.x = dot(ac_sh(0).xyzw, r6.xyzw);
    // 579: dp4 r22.y, cb2[26].xyzw, r6.xyzw
    r22.y = dot(ac_sh(1).xyzw, r6.xyzw);
    // 580: dp4 r22.z, cb2[27].xyzw, r6.xyzw
    r22.z = dot(ac_sh(2).xyzw, r6.xyzw);
    // 581: mul r23.xyzw, r6.yzzx, r6.xyzz
    r23 = r6.yzzx * r6.xyzz;
    // 582: dp4 r24.x, cb2[28].xyzw, r23.xyzw
    r24.x = dot(ac_sh(3).xyzw, r23.xyzw);
    // 583: dp4 r24.y, cb2[29].xyzw, r23.xyzw
    r24.y = dot(ac_sh(4).xyzw, r23.xyzw);
    // 584: dp4 r24.z, cb2[30].xyzw, r23.xyzw
    r24.z = dot(ac_sh(5).xyzw, r23.xyzw);
    // 585: mul r1.z, r6.y, r6.y
    let t370 = r6.y * r6.y;
    r1i.z = bitcast<i32>(t370);
    // 586: mad r1.z, r6.x, r6.x, -r1.z
    let t371 = r6.x * r6.x + (-bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t371);
    // 587: mad r23.xyz, cb2[31].xyzx, r1.z, r24.xyzx
    let t372 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + r24.xyz;
    r23.x = t372.x;
    r23.y = t372.y;
    r23.z = t372.z;
    // 588: add r22.xyz, r22.xyzx, r23.xyzx
    let t373 = r22.xyz + r23.xyz;
    r22.x = t373.x;
    r22.y = t373.y;
    r22.z = t373.z;
    // 589: max r22.xyz, r22.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t374 = max(r22.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r22.x = t374.x;
    r22.y = t374.y;
    r22.z = t374.z;
    // 590: dp3 r1.z, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t375 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.z = bitcast<i32>(t375);
    // 591: add r23.xyz, -r22.xyzx, r1.z
    let t376 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z));
    r23.x = t376.x;
    r23.y = t376.y;
    r23.z = t376.z;
    // 592: mad_sat r22.xyz, r23.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r22.xyzx
    let t377 = saturate(r23.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r22.xyz);
    r22.x = t377.x;
    r22.y = t377.y;
    r22.z = t377.z;
    // 593: mad r1.z, -r5.w, cb4[1].z, l(1.00000000e+00)
    let t378 = (-r5.w) * m.ext[1].z + 1.0;
    r1i.z = bitcast<i32>(t378);
    // 594: max r1.z, r1.z, l(7.50000000e-01)
    let t379 = max(bitcast<f32>(r1i.z), 0.75);
    r1i.z = bitcast<i32>(t379);
    // 595: min r1.z, r1.z, l(1.00000000e+00)
    let t380 = min(bitcast<f32>(r1i.z), 1.0);
    r1i.z = bitcast<i32>(t380);
    // 596: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t381 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t381.x);
    r13i.y = bitcast<i32>(t381.y);
    r13i.z = bitcast<i32>(t381.z);
    // 597: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t382 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r13i.x = bitcast<i32>(t382.x);
    r13i.y = bitcast<i32>(t382.y);
    r13i.z = bitcast<i32>(t382.z);
    // 598: add r12.xyz, r12.xyzx, r13.xyzx
    let t383 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.x = bitcast<i32>(t383.x);
    r12i.y = bitcast<i32>(t383.y);
    r12i.z = bitcast<i32>(t383.z);
    // 599: max r6.w, r12.y, r12.x
    r6.w = max(bitcast<f32>(r12i.y), bitcast<f32>(r12i.x));
    // 600: max r6.w, r12.z, r6.w
    r6.w = max(bitcast<f32>(r12i.z), r6.w);
    // 601: min r6.w, r6.w, l(2.09999990e+00)
    r6.w = min(r6.w, 2.1);
    // 602: add r6.w, r6.w, l(-1.00000000e+00)
    r6.w = r6.w + -1.0;
    // 603: mad r6.w, r6.w, l(4.54545438e-01), l(5.00000000e-01)
    r6.w = r6.w * 0.45454544 + 0.5;
    // 604: max r6.w, r6.w, l(5.00000000e-01)
    r6.w = max(r6.w, 0.5);
    // 605: mad r12.xyz, r22.xyzx, r1.z, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t384 = r22.xyz * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r12i.x = bitcast<i32>(t384.x);
    r12i.y = bitcast<i32>(t384.y);
    r12i.z = bitcast<i32>(t384.z);
    // 606: mad r12.xyz, r6.w, r12.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t385 = r6.www * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r12i.x = bitcast<i32>(t385.x);
    r12i.y = bitcast<i32>(t385.y);
    r12i.z = bitcast<i32>(t385.z);
    // 607: add r1.z, -r19.y, r19.z
    let t386 = (-r19.y) + r19.z;
    r1i.z = bitcast<i32>(t386);
    // 608: mad r13.xyz, r12.xyzx, r1.z, r19.y
    let t387 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + r19.yyy;
    r13i.x = bitcast<i32>(t387.x);
    r13i.y = bitcast<i32>(t387.y);
    r13i.z = bitcast<i32>(t387.z);
    // 609: mul r22.xyz, r0.x, r3.xyzx
    let t388 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r22.x = t388.x;
    r22.y = t388.y;
    r22.z = t388.z;
    // 610: max r1.z, r22.y, r22.x
    let t389 = max(r22.y, r22.x);
    r1i.z = bitcast<i32>(t389);
    // 611: max r1.z, r22.z, r1.z
    let t390 = max(r22.z, bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t390);
    // 612: mul r1.z, r0.x, r1.z
    let t391 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t391);
    // 613: max r1.z, r1.z, l(0.00000000e+00)
    let t392 = max(bitcast<f32>(r1i.z), 0.0);
    r1i.z = bitcast<i32>(t392);
    // 614: min r1.z, r1.z, l(2.00000000e+00)
    let t393 = min(bitcast<f32>(r1i.z), 2.0);
    r1i.z = bitcast<i32>(t393);
    // 615: mad r21.xzw, r21.xxzw, l(8.00000012e-01, 0.00000000e+00, 8.00000012e-01, 8.00000012e-01), l(1.99999988e-01, 0.00000000e+00, 1.99999988e-01, 1.99999988e-01)
    let t394 = r21.xzw * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r21.x = t394.x;
    r21.z = t394.y;
    r21.w = t394.z;
    // 616: add r1.z, r1.z, l(-1.00000000e+00)
    let t395 = bitcast<f32>(r1i.z) + -1.0;
    r1i.z = bitcast<i32>(t395);
    // 617: mad r1.z, r1.z, l(2.50000000e-01), l(5.00000000e-01)
    let t396 = bitcast<f32>(r1i.z) * 0.25 + 0.5;
    r1i.z = bitcast<i32>(t396);
    // 618: add r22.xyz, r13.xyzx, -r21.xzwx
    let t397 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + (-r21.xzw);
    r22.x = t397.x;
    r22.y = t397.y;
    r22.z = t397.z;
    // 619: mad r21.xzw, r1.z, r22.xxyz, r21.xxzw
    let t398 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * r22.xyz + r21.xzw;
    r21.x = t398.x;
    r21.z = t398.y;
    r21.w = t398.z;
    // 620: mad r18.xz, -r7.w, r18.zzwz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t399 = (-vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w))) * r18.zw + vec2<f32>(1.0, 1.0);
    r18.x = t399.x;
    r18.z = t399.y;
    // 621: mad r19.yz, r5.w, l(0.00000000e+00, -9.99999940e-02, -2.50000000e-01, 0.00000000e+00), l(0.00000000e+00, 5.00000000e-01, -2.50000000e-01, 0.00000000e+00)
    let t400 = r5.ww * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r19.y = t400.x;
    r19.z = t400.y;
    // 622: add r1.z, -r19.y, l(1.00000000e+00)
    let t401 = (-r19.y) + 1.0;
    r1i.z = bitcast<i32>(t401);
    // 623: mad r12.xyz, r12.xyzx, r1.z, r19.y
    let t402 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + r19.yyy;
    r12i.x = bitcast<i32>(t402.x);
    r12i.y = bitcast<i32>(t402.y);
    r12i.z = bitcast<i32>(t402.z);
    // 624: dp3 r1.z, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t403 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.z = bitcast<i32>(t403);
    // 625: add r22.xyz, -r12.xyzx, r1.z
    let t404 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z));
    r22.x = t404.x;
    r22.y = t404.y;
    r22.z = t404.z;
    // 626: mad_sat r12.xyz, r19.z, r22.xyzx, r12.xyzx
    let t405 = saturate(r19.zzz * r22.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r12i.x = bitcast<i32>(t405.x);
    r12i.y = bitcast<i32>(t405.y);
    r12i.z = bitcast<i32>(t405.z);
    // 627: mul r1.z, r15.x, r2.w
    let t406 = r15.x * bitcast<f32>(r2i.w);
    r1i.z = bitcast<i32>(t406);
    // 628: mul r1.z, r0.y, r1.z
    let t407 = bitcast<f32>(r0i.y) * bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t407);
    // 629: mul r2.w, r1.z, l(7.50000000e-01)
    let t408 = bitcast<f32>(r1i.z) * 0.75;
    r2i.w = bitcast<i32>(t408);
    // 630: mad r1.z, -r1.z, l(7.50000000e-01), l(1.00000000e+00)
    let t409 = (-bitcast<f32>(r1i.z)) * 0.75 + 1.0;
    r1i.z = bitcast<i32>(t409);
    // 631: add r5.w, r8.w, r8.y
    r5.w = bitcast<f32>(r8i.w) + bitcast<f32>(r8i.y);
    // 632: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 633: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 634: mad r5.w, r18.y, r5.w, l(1.00000000e+00)
    r5.w = r18.y * r5.w + 1.0;
    // 635: mad r4.w, r4.w, l(-6.99999988e-01), l(1.00000000e+00)
    r4.w = r4.w * -0.7 + 1.0;
    // 636: min r4.w, r4.w, r5.w
    r4.w = min(r4.w, r5.w);
    // 637: mul r4.w, r15.x, r4.w
    r4.w = r15.x * r4.w;
    // 638: add r22.xyz, -r21.xzwx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t410 = (-r21.xzw) + vec3<f32>(1.0, 1.0, 1.0);
    r22.x = t410.x;
    r22.y = t410.y;
    r22.z = t410.z;
    // 639: mad r22.xyz, r4.w, r22.xyzx, r21.xzwx
    let t411 = r4.www * r22.xyz + r21.xzw;
    r22.x = t411.x;
    r22.y = t411.y;
    r22.z = t411.z;
    // 640: mov_sat r13.xyz, r13.xyzx
    let t412 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t412.x);
    r13i.y = bitcast<i32>(t412.y);
    r13i.z = bitcast<i32>(t412.z);
    // 641: mov_sat r23.xyz, r16.xyzx
    let t413 = saturate(r16.xyz);
    r23.x = t413.x;
    r23.y = t413.y;
    r23.z = t413.z;
    // 642: add r16.xyz, r16.xyzx, -r23.xyzx
    let t414 = r16.xyz + (-r23.xyz);
    r16.x = t414.x;
    r16.y = t414.y;
    r16.z = t414.z;
    // 643: mad r16.xyz, r10.y, r16.xyzx, r23.xyzx
    let t415 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.y), bitcast<f32>(r10i.y)) * r16.xyz + r23.xyz;
    r16.x = t415.x;
    r16.y = t415.y;
    r16.z = t415.z;
    // 644: max r4.w, r14.y, r14.x
    r4.w = max(r14.y, r14.x);
    // 645: max r4.w, r14.z, r4.w
    r4.w = max(r14.z, r4.w);
    // 646: min r10.yz, r4.w, l(0.00000000e+00, 1.00000000e+01, 7.00000000e+00, 0.00000000e+00)
    let t416 = min(r4.ww, vec2<f32>(10.0, 7.0));
    r10i.y = bitcast<i32>(t416.x);
    r10i.z = bitcast<i32>(t416.y);
    // 647: mad r14.xyz, r13.xyzx, r21.y, r16.xyzx
    let t417 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * r21.yyy + r16.xyz;
    r14.x = t417.x;
    r14.y = t417.y;
    r14.z = t417.z;
    // 648: dp3 r4.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.w = dot(r14.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 649: add r5.w, r10.y, l(-1.00000000e+00)
    r5.w = bitcast<f32>(r10i.y) + -1.0;
    // 650: add r16.xyz, -r14.xyzx, r4.w
    let t418 = (-r14.xyz) + r4.www;
    r16.x = t418.x;
    r16.y = t418.y;
    r16.z = t418.z;
    // 651: mad r16.xyz, -r5.w, r16.xyzx, r14.xyzx
    let t419 = (-r5.www) * r16.xyz + r14.xyz;
    r16.x = t419.x;
    r16.y = t419.y;
    r16.z = t419.z;
    // 652: mov_sat r0.x, r0.x
    let t420 = saturate(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t420);
    // 653: dp3 r4.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.w = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 654: add r23.xyz, -r17.xyzx, r4.w
    let t421 = (-r17.xyz) + r4.www;
    r23.x = t421.x;
    r23.y = t421.y;
    r23.z = t421.z;
    // 655: mad r23.xyz, r0.x, r23.xyzx, r17.xyzx
    let t422 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * r23.xyz + r17.xyz;
    r23.x = t422.x;
    r23.y = t422.y;
    r23.z = t422.z;
    // 656: dp2 r0.x, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r3.xzxx
    let t423 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(r3.x, bitcast<f32>(r3i.z)));
    r0i.x = bitcast<i32>(t423);
    // 657: add r4.w, r12.w, r10.z
    r4.w = bitcast<f32>(r12i.w) + bitcast<f32>(r10i.z);
    // 658: add r0.x, r0.x, r4.w
    let t424 = bitcast<f32>(r0i.x) + r4.w;
    r0i.x = bitcast<i32>(t424);
    // 659: add r0.x, r0.x, l(-8.00000012e-01)
    let t425 = bitcast<f32>(r0i.x) + -0.8;
    r0i.x = bitcast<i32>(t425);
    // 660: mad r0.x, r0.x, l(-1.61290333e-01), l(1.00000000e+00)
    let t426 = bitcast<f32>(r0i.x) * -0.16129033 + 1.0;
    r0i.x = bitcast<i32>(t426);
    // 661: max r0.x, r0.x, l(3.30000013e-01)
    let t427 = max(bitcast<f32>(r0i.x), 0.33);
    r0i.x = bitcast<i32>(t427);
    // 662: min r0.x, r0.x, l(1.00000000e+00)
    let t428 = min(bitcast<f32>(r0i.x), 1.0);
    r0i.x = bitcast<i32>(t428);
    // 663: dp3 r3.x, r3.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r3.x = dot(vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.8, 1.0, 0.6));
    // 664: add r13.xyz, r13.xyzx, r23.xyzx
    let t429 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + r23.xyz;
    r13i.x = bitcast<i32>(t429.x);
    r13i.y = bitcast<i32>(t429.y);
    r13i.z = bitcast<i32>(t429.z);
    // 665: mul_sat r13.xyz, r0.x, r13.xyzx
    let t430 = saturate(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t430.x);
    r13i.y = bitcast<i32>(t430.y);
    r13i.z = bitcast<i32>(t430.z);
    // 666: mul r0.x, r12.w, r15.x
    let t431 = bitcast<f32>(r12i.w) * r15.x;
    r0i.x = bitcast<i32>(t431);
    // 667: mul_sat r0.x, r3.x, r0.x
    let t432 = saturate(r3.x * bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t432);
    // 668: add r3.xyz, -r13.xyzx, r15.yzwy
    let t433 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + r15.yzw;
    r3.x = t433.x;
    r3i.y = bitcast<i32>(t433.y);
    r3i.z = bitcast<i32>(t433.z);
    // 669: mad r23.xyw, r0.x, r3.yzyx, r13.yzyx
    let t434 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.x) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.x));
    r23.x = t434.x;
    r23.y = t434.y;
    r23.w = t434.z;
    // 670: ge r0.x, r23.x, r23.y
    r0i.x = select(i32(0i), i32(-1i), r23.x >= r23.y);
    // 671: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 672: mov r24.xy, r23.yxyy
    let t435 = r23.yx;
    r24.x = t435.x;
    r24.y = t435.y;
    // 673: mov r24.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t436 = vec2<f32>(-1.0, 0.6666667);
    r24.z = t436.x;
    r24.w = t436.y;
    // 674: add r25.xy, r23.xyxx, -r24.xyxx
    let t437 = r23.xy + (-r24.xy);
    r25.x = t437.x;
    r25.y = t437.y;
    // 675: mov r25.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t438 = vec2<f32>(1.0, -1.0);
    r25.z = t438.x;
    r25.w = t438.y;
    // 676: mad r24.xyzw, r0.x, r25.xyzw, r24.xyzw
    r24 = vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * r25.xyzw + r24.xyzw;
    // 677: ge r0.x, r23.w, r24.x
    r0i.x = select(i32(0i), i32(-1i), r23.w >= r24.x);
    // 678: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 679: mov r23.xyz, r24.xywx
    let t439 = r24.xyw;
    r23.x = t439.x;
    r23.y = t439.y;
    r23.z = t439.z;
    // 680: mov r24.xyw, r23.wywx
    let t440 = r23.wyx;
    r24.x = t440.x;
    r24.y = t440.y;
    r24.w = t440.z;
    // 681: add r24.xyzw, -r23.xyzw, r24.xyzw
    r24 = (-r23.xyzw) + r24.xyzw;
    // 682: mad r23.xyzw, r0.x, r24.xyzw, r23.xyzw
    r23 = vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * r24.xyzw + r23.xyzw;
    // 683: min r0.x, r23.y, r23.w
    let t441 = min(r23.y, r23.w);
    r0i.x = bitcast<i32>(t441);
    // 684: add r0.x, -r0.x, r23.x
    let t442 = (-bitcast<f32>(r0i.x)) + r23.x;
    r0i.x = bitcast<i32>(t442);
    // 685: add r3.x, -r23.y, r23.w
    r3.x = (-r23.y) + r23.w;
    // 686: mad r3.y, r0.x, l(6.00000000e+00), l(1.00000001e-10)
    let t443 = bitcast<f32>(r0i.x) * 6.0 + 1.0e-10;
    r3i.y = bitcast<i32>(t443);
    // 687: div r3.x, r3.x, r3.y
    r3.x = r3.x / bitcast<f32>(r3i.y);
    // 688: add r3.x, r3.x, r23.z
    r3.x = r3.x + r23.z;
    // 689: add r3.y, r23.x, l(1.00000001e-10)
    let t444 = r23.x + 1.0e-10;
    r3i.y = bitcast<i32>(t444);
    // 690: div r0.x, r0.x, r3.y
    let t445 = bitcast<f32>(r0i.x) / bitcast<f32>(r3i.y);
    r0i.x = bitcast<i32>(t445);
    // 691: ge r3.y, r14.y, r14.z
    r3i.y = select(i32(0i), i32(-1i), r14.y >= r14.z);
    // 692: and r3.y, r3.y, l(1065353216)
    r3i.y = r3i.y & 1065353216i;
    // 693: add r3.z, -r14.z, r14.y
    let t446 = (-r14.z) + r14.y;
    r3i.z = bitcast<i32>(t446);
    // 694: mad r3.y, r3.y, r3.z, r14.z
    let t447 = bitcast<f32>(r3i.y) * bitcast<f32>(r3i.z) + r14.z;
    r3i.y = bitcast<i32>(t447);
    // 695: ge r3.z, r14.x, r3.y
    r3i.z = select(i32(0i), i32(-1i), r14.x >= bitcast<f32>(r3i.y));
    // 696: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 697: add r4.w, -r3.y, r14.x
    r4.w = (-bitcast<f32>(r3i.y)) + r14.x;
    // 698: mad r3.y, r3.z, r4.w, r3.y
    let t448 = bitcast<f32>(r3i.z) * r4.w + bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t448);
    // 699: min r3.y, r23.x, r3.y
    let t449 = min(r23.x, bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t449);
    // 700: add r13.xyz, |r3.x|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t450 = abs(r3.xxx) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r13i.x = bitcast<i32>(t450.x);
    r13i.y = bitcast<i32>(t450.y);
    r13i.z = bitcast<i32>(t450.z);
    // 701: frc r13.xyz, r13.xyzx
    let t451 = fract(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t451.x);
    r13i.y = bitcast<i32>(t451.y);
    r13i.z = bitcast<i32>(t451.z);
    // 702: mad r13.xyz, r13.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t452 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r13i.x = bitcast<i32>(t452.x);
    r13i.y = bitcast<i32>(t452.y);
    r13i.z = bitcast<i32>(t452.z);
    // 703: add_sat r13.xyz, |r13.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t453 = saturate(abs(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r13i.x = bitcast<i32>(t453.x);
    r13i.y = bitcast<i32>(t453.y);
    r13i.z = bitcast<i32>(t453.z);
    // 704: add r13.xyz, r13.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t454 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r13i.x = bitcast<i32>(t454.x);
    r13i.y = bitcast<i32>(t454.y);
    r13i.z = bitcast<i32>(t454.z);
    // 705: mad r13.xyz, r0.x, r13.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t455 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r13i.x = bitcast<i32>(t455.x);
    r13i.y = bitcast<i32>(t455.y);
    r13i.z = bitcast<i32>(t455.z);
    // 706: min r0.x, r1.w, l(1.00000000e+00)
    let t456 = min(r1.w, 1.0);
    r0i.x = bitcast<i32>(t456);
    // 707: mul r1.w, r9.w, l(5.00000000e-01)
    r1.w = bitcast<f32>(r9i.w) * 0.5;
    // 708: max r1.w, r1.w, l(0.00000000e+00)
    r1.w = max(r1.w, 0.0);
    // 709: min r1.w, r1.w, l(5.00000000e-01)
    r1.w = min(r1.w, 0.5);
    // 710: mad_sat r3.x, r11.w, l(-5.00000000e-01), l(1.00000000e+00)
    r3.x = saturate(bitcast<f32>(r11i.w) * -0.5 + 1.0);
    // 711: add r0.x, r0.x, -r3.x
    let t457 = bitcast<f32>(r0i.x) + (-r3.x);
    r0i.x = bitcast<i32>(t457);
    // 712: mad_sat r0.x, r1.w, r0.x, r3.x
    let t458 = saturate(r1.w * bitcast<f32>(r0i.x) + r3.x);
    r0i.x = bitcast<i32>(t458);
    // 713: mov_sat r9.w, r9.w
    let t459 = saturate(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t459);
    // 714: mul r1.w, r9.w, r10.x
    r1.w = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.x);
    // 715: max r0.x, r0.x, r1.w
    let t460 = max(bitcast<f32>(r0i.x), r1.w);
    r0i.x = bitcast<i32>(t460);
    // 716: mad r3.xyz, r3.y, r13.xyzx, -r16.xyzx
    let t461 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + (-r16.xyz);
    r3.x = t461.x;
    r3i.y = bitcast<i32>(t461.y);
    r3i.z = bitcast<i32>(t461.z);
    // 717: mad r3.xyz, r0.x, r3.xyzx, r16.xyzx
    let t462 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r16.xyz;
    r3.x = t462.x;
    r3i.y = bitcast<i32>(t462.y);
    r3i.z = bitcast<i32>(t462.z);
    // 718: mad r0.x, r11.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t463 = bitcast<f32>(r11i.x) * -0.5 + 1.0;
    r0i.x = bitcast<i32>(t463);
    // 719: add_sat r1.w, r10.w, l(2.00000003e-01)
    r1.w = saturate(bitcast<f32>(r10i.w) + 0.2);
    // 720: add r1.w, r0.x, r1.w
    r1.w = bitcast<f32>(r0i.x) + r1.w;
    // 721: mul r1.w, r1.w, l(-4.00000006e-01)
    r1.w = r1.w * -0.4;
    // 722: add r0.x, r0.x, r0.x
    let t464 = bitcast<f32>(r0i.x) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t464);
    // 723: div r0.x, r1.w, r0.x
    let t465 = r1.w / bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t465);
    // 724: add_sat r0.x, r0.x, l(4.00000006e-01)
    let t466 = saturate(bitcast<f32>(r0i.x) + 0.4);
    r0i.x = bitcast<i32>(t466);
    // 725: mul r0.x, r8.z, r0.x
    let t467 = bitcast<f32>(r8i.z) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t467);
    // 726: mul r0.x, r13.w, r0.x
    let t468 = bitcast<f32>(r13i.w) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t468);
    // 727: mul r0.x, r0.y, r0.x
    let t469 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t469);
    // 728: mul r0.x, r3.w, r0.x
    let t470 = r3.w * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t470);
    // 729: mul r0.y, r0.w, r0.x
    let t471 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t471);
    // 730: mad r10.xyz, r15.yzwy, r19.x, r18.x
    let t472 = r15.yzw * r19.xxx + r18.xxx;
    r10i.x = bitcast<i32>(t472.x);
    r10i.y = bitcast<i32>(t472.y);
    r10i.z = bitcast<i32>(t472.z);
    // 731: mad r11.xyw, r21.xzxw, r19.w, r18.z
    let t473 = r21.xzw * r19.www + r18.zzz;
    r11i.x = bitcast<i32>(t473.x);
    r11i.y = bitcast<i32>(t473.y);
    r11i.w = bitcast<i32>(t473.z);
    // 732: mul r10.xyz, r10.xyzx, r11.xywx
    let t474 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.w));
    r10i.x = bitcast<i32>(t474.x);
    r10i.y = bitcast<i32>(t474.y);
    r10i.z = bitcast<i32>(t474.z);
    // 733: mad r11.xyw, r12.xyxz, r2.w, r1.z
    let t475 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z));
    r11i.x = bitcast<i32>(t475.x);
    r11i.y = bitcast<i32>(t475.y);
    r11i.w = bitcast<i32>(t475.z);
    // 734: mul r10.xyz, r10.xyzx, r11.xywx
    let t476 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.w));
    r10i.x = bitcast<i32>(t476.x);
    r10i.y = bitcast<i32>(t476.y);
    r10i.z = bitcast<i32>(t476.z);
    // 735: mul r10.xyz, r22.xyzx, r10.xyzx
    let t477 = r22.xyz * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t477.x);
    r10i.y = bitcast<i32>(t477.y);
    r10i.z = bitcast<i32>(t477.z);
    // 736: mad r3.xyz, r10.xyzx, r3.xyzx, r20.xyzx
    let t478 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r20.xyz;
    r3.x = t478.x;
    r3i.y = bitcast<i32>(t478.y);
    r3i.z = bitcast<i32>(t478.z);
    // 737: lt r1.z, l(5.00000000e-01), r0.y
    r1i.z = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r0i.y));
    // 738: mad r0.x, r0.x, r0.w, l(-5.00000000e-01)
    let t479 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.w) + -0.5;
    r0i.x = bitcast<i32>(t479);
    // 739: mad r0.x, -r0.x, l(2.00000000e+00), l(1.00000000e+00)
    let t480 = (-bitcast<f32>(r0i.x)) * 2.0 + 1.0;
    r0i.x = bitcast<i32>(t480);
    // 740: add r10.xyz, -r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t481 = (-r17.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r10i.x = bitcast<i32>(t481.x);
    r10i.y = bitcast<i32>(t481.y);
    r10i.z = bitcast<i32>(t481.z);
    // 741: mad r10.xyz, -r0.x, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t482 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x))) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r10i.x = bitcast<i32>(t482.x);
    r10i.y = bitcast<i32>(t482.y);
    r10i.z = bitcast<i32>(t482.z);
    // 742: add r0.x, r0.y, r0.y
    let t483 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t483);
    // 743: mul r0.xyw, r17.xyxz, r0.x
    let t484 = r17.xyz * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t484.x);
    r0i.y = bitcast<i32>(t484.y);
    r0i.w = bitcast<i32>(t484.z);
    // 744: movc_sat r0.xyw, r1.z, r10.xyxz, r0.xyxw
    let t485 = saturate(select(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), (r1i.zzz != vec3<i32>(0i))));
    r0i.x = bitcast<i32>(t485.x);
    r0i.y = bitcast<i32>(t485.y);
    r0i.w = bitcast<i32>(t485.z);
    // 745: mad r0.xyw, r7.xyxz, r3.xyxz, r0.xyxw
    let t486 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t486.x);
    r0i.y = bitcast<i32>(t486.y);
    r0i.w = bitcast<i32>(t486.z);
    // 746: add r0.xyw, r0.xyxw, r9.xyxz
    let t487 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r0i.x = bitcast<i32>(t487.x);
    r0i.y = bitcast<i32>(t487.y);
    r0i.w = bitcast<i32>(t487.z);
    // 747: min r1.z, r8.w, l(1.00000000e+00)
    let t488 = min(bitcast<f32>(r8i.w), 1.0);
    r1i.z = bitcast<i32>(t488);
    // 748: max r1.z, r1.z, r11.z
    let t489 = max(bitcast<f32>(r1i.z), r11.z);
    r1i.z = bitcast<i32>(t489);
    // 749: max r0.xyw, r0.xyxw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t490 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t490.x);
    r0i.y = bitcast<i32>(t490.y);
    r0i.w = bitcast<i32>(t490.z);
    // 750: min r0.xyw, r1.z, r0.xyxw
    let t491 = min(vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)));
    r0i.x = bitcast<i32>(t491.x);
    r0i.y = bitcast<i32>(t491.y);
    r0i.w = bitcast<i32>(t491.z);
    // 751: mad r3.xyz, r6.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r4.xyzx
    let t492 = r6.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r4.xyz;
    r3.x = t492.x;
    r3i.y = bitcast<i32>(t492.y);
    r3i.z = bitcast<i32>(t492.z);
    // 752: dp3 r1.z, r3.xyzx, r3.xyzx
    let t493 = dot(vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.z = bitcast<i32>(t493);
    // 753: max r1.z, r1.z, l(1.17549435e-38)
    let t494 = max(bitcast<f32>(r1i.z), 1.1754944e-38);
    r1i.z = bitcast<i32>(t494);
    // 754: rsq r1.z, r1.z
    let t495 = inverseSqrt(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t495);
    // 755: mul r3.xyz, r1.z, r3.xyzx
    let t496 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3.x = t496.x;
    r3i.y = bitcast<i32>(t496.y);
    r3i.z = bitcast<i32>(t496.z);
    // 756: dp3 r1.z, -r3.xyzx, r2.xyzx
    let t497 = dot((-vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.z = bitcast<i32>(t497);
    // 757: dp3 r1.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r1.w = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 758: add r3.xyz, r1.w, -cb0[7].xyzx
    let t498 = r1.www + (-ac_light_color().xyz);
    r3.x = t498.x;
    r3i.y = bitcast<i32>(t498.y);
    r3i.z = bitcast<i32>(t498.z);
    // 759: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t499 = saturate(vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t499.x;
    r3i.y = bitcast<i32>(t499.y);
    r3i.z = bitcast<i32>(t499.z);
    // 760: mad r4.xyz, r5.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t500 = r5.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t500.x;
    r4.y = t500.y;
    r4.z = t500.z;
    // 761: dp3 r1.w, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r1.w = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 762: add r5.xyz, -r4.xyzx, r1.w
    let t501 = (-r4.xyz) + r1.www;
    r5.x = t501.x;
    r5.y = t501.y;
    r5.z = t501.z;
    // 763: mad_sat r4.xyz, r5.xyzx, l(-2.00000000e+00, -2.00000000e+00, -2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t502 = saturate(r5.xyz * vec3<f32>(-2.0, -2.0, -2.0) + r4.xyz);
    r4.x = t502.x;
    r4.y = t502.y;
    r4.z = t502.z;
    // 764: dp3 r1.w, v10.xyzx, r2.xyzx
    r1.w = dot(v10.xyz, vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    // 765: mul r2.xy, r1.xyxx, cb0[22].xyxx
    let t503 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r2i.x = bitcast<i32>(t503.x);
    r2i.y = bitcast<i32>(t503.y);
    // 766: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 767: mad r1.y, -r1.y, cb0[22].y, cb0[22].y
    let t504 = (-bitcast<f32>(r1i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.y = bitcast<i32>(t504);
    // 768: movc r1.x, r1.x, r1.y, r2.y
    r1i.x = select(r2i.y, r1i.y, (r1i.x != i32(0i)));
    // 769: mul r1.y, r2.x, l(2.50000000e-01)
    let t505 = bitcast<f32>(r2i.x) * 0.25;
    r1i.y = bitcast<i32>(t505);
    // 770: ge r2.x, r1.y, -r1.y
    r2i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.y) >= (-bitcast<f32>(r1i.y)));
    // 771: frc r1.y, |r1.y|
    let t506 = fract(abs(bitcast<f32>(r1i.y)));
    r1i.y = bitcast<i32>(t506);
    // 772: movc r1.y, r2.x, r1.y, -r1.y
    let t507 = select((-bitcast<f32>(r1i.y)), bitcast<f32>(r1i.y), (r2i.x != i32(0i)));
    r1i.y = bitcast<i32>(t507);
    // 773: mul r1.xy, r1.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t508 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec2<f32>(0.25, 4.0);
    r1i.x = bitcast<i32>(t508.x);
    r1i.y = bitcast<i32>(t508.y);
    // 774: ge r2.x, r1.x, -r1.x
    r2i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= (-bitcast<f32>(r1i.x)));
    // 775: frc r1.x, |r1.x|
    let t509 = fract(abs(bitcast<f32>(r1i.x)));
    r1i.x = bitcast<i32>(t509);
    // 776: movc r1.x, r2.x, r1.x, -r1.x
    let t510 = select((-bitcast<f32>(r1i.x)), bitcast<f32>(r1i.x), (r2i.x != i32(0i)));
    r1i.x = bitcast<i32>(t510);
    // 777: mul r1.x, r1.x, l(4.00000000e+00)
    let t511 = bitcast<f32>(r1i.x) * 4.0;
    r1i.x = bitcast<i32>(t511);
    // 778: ftoi r1.xy, r1.xyxx
    let t512 = vec2<i32>(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r1i.x = t512.x;
    r1i.y = t512.y;
    // 779: ishl r1.x, r1.x, l(2)
    r1i.x = r1i.x << (bitcast<u32>(2i) & u32(31u));
    // 780: iadd r1.x, r1.y, r1.x
    r1i.x = r1i.y + r1i.x;
    // 781: mul r1.x, l(6.25000000e-02), icb[r1.x + 3].w
    let t513 = 0.0625 * ac_hair_n_icb[r1i.x + 3].w;
    r1i.x = bitcast<i32>(t513);
    // 782: mul_sat r1.y, cb4[15].x, l(1.00001001e+00)
    let t514 = saturate(m.ext[15].x * 1.00001);
    r1i.y = bitcast<i32>(t514);
    // 783: ge r1.x, r1.y, r1.x
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.y) >= bitcast<f32>(r1i.x));
    // 784: and o0.w, r1.x, l(1065353216)
    let t515 = bitcast<f32>(r1i.x & 1065353216i);
    o0.w = t515;
    // 785: add_sat r1.y, r1.z, l(2.50000000e-01)
    let t516 = saturate(bitcast<f32>(r1i.z) + 0.25);
    r1i.y = bitcast<i32>(t516);
    // 786: mul r2.xyz, r3.xyzx, r1.y
    let t517 = vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y));
    r2i.x = bitcast<i32>(t517.x);
    r2i.y = bitcast<i32>(t517.y);
    r2i.z = bitcast<i32>(t517.z);
    // 787: mul r2.xyz, r4.xyzx, r2.xyzx
    let t518 = r4.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t518.x);
    r2i.y = bitcast<i32>(t518.y);
    r2i.z = bitcast<i32>(t518.z);
    // 788: max r0.z, r0.z, r1.w
    r0.z = max(r0.z, r1.w);
    // 789: add r0.z, r0.z, l(5.00000000e-01)
    r0.z = r0.z + 0.5;
    // 790: add_sat r0.z, -r0.z, l(1.00000000e+00)
    r0.z = saturate((-r0.z) + 1.0);
    // 791: mul r0.z, r0.z, r8.x
    r0.z = r0.z * bitcast<f32>(r8i.x);
    // 792: mad o0.xyz, r2.xyzx, r0.z, r0.xywx
    let t519 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * r0.zzz + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    o0.x = t519.x;
    o0.y = t519.y;
    o0.z = t519.z;
    // 793: discard_z r1.x
    if (r1i.x == 0i) { discard; }
    // 794: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_hair_n(i, front, ac_main_shadow(i));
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
