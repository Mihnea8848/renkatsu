// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/hair, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_hair_world_icb = array<vec4<f32>, 19>(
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
fn ac_hair_world(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 52: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 53: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 54: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 55: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 56: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0i.z = bitcast<i32>(t4.y);
    r0i.w = bitcast<i32>(t4.z);
    // 57: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 58: movc r1.y, r0.x, r0.z, cb0[65].z
    r1i.y = select(bitcast<i32>(ac_view_col(1).z), r0i.z, (r0i.x != i32(0i)));
    // 59: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 60: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0i.z = t5.y;
    // 61: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 62: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0i.z = bitcast<i32>(t6.z);
    // 63: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 64: add r0.xy, r0.z, r0.xwxx
    let t8 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 65: max r0.z, cb0[7].y, cb0[7].x
    let t9 = max(ac_light_color().y, ac_light_color().x);
    r0i.z = bitcast<i32>(t9);
    // 66: max r0.z, r0.z, cb0[7].z
    let t10 = max(bitcast<f32>(r0i.z), ac_light_color().z);
    r0i.z = bitcast<i32>(t10);
    // 67: add r0.z, r0.z, l(1.00000001e-07)
    let t11 = bitcast<f32>(r0i.z) + 1.0e-7;
    r0i.z = bitcast<i32>(t11);
    // 68: div r2.xyz, cb0[7].xyzx, r0.z
    let t12 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r2.x = t12.x;
    r2i.y = bitcast<i32>(t12.y);
    r2i.z = bitcast<i32>(t12.z);
    // 69: dp3 r0.w, cb0[6].xyzx, cb0[6].xyzx
    let t13 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r0i.w = bitcast<i32>(t13);
    // 70: max r0.w, r0.w, l(1.17549435e-38)
    let t14 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t14);
    // 71: rsq r0.w, r0.w
    let t15 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t15);
    // 72: mul r3.xyz, r0.w, cb0[6].xyzx
    let t16 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r3.x = t16.x;
    r3.y = t16.y;
    r3.z = t16.z;
    // 73: mad r4.xyz, cb0[6].xyzx, r0.w, r1.xyzx
    let t17 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t17.x;
    r4.y = t17.y;
    r4.z = t17.z;
    // 74: dp3 r1.w, r4.xyzx, r4.xyzx
    r1.w = dot(r4.xyz, r4.xyz);
    // 75: max r1.w, r1.w, l(1.17549435e-38)
    r1.w = max(r1.w, 1.1754944e-38);
    // 76: rsq r1.w, r1.w
    r1.w = inverseSqrt(r1.w);
    // 77: mul r4.xyz, r1.w, r4.xyzx
    let t18 = r1.www * r4.xyz;
    r4.x = t18.x;
    r4.y = t18.y;
    r4.z = t18.z;
    // 78: dp3 r1.w, v6.xyzx, v6.xyzx
    r1.w = dot(v6.xyz, v6.xyz);
    // 79: rsq r1.w, r1.w
    r1.w = inverseSqrt(r1.w);
    // 80: mul r5.xyz, r1.w, v6.xyzx
    let t19 = r1.www * v6.xyz;
    r5.x = t19.x;
    r5.y = t19.y;
    r5.z = t19.z;
    // 81: dp3 r2.w, r4.xyzx, r5.xyzx
    r2.w = dot(r4.xyz, r5.xyz);
    arp.n = r5.xyz;
    // 82: mad r4.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r1.xyzx
    let t20 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t20.x;
    r4.y = t20.y;
    r4.z = t20.z;
    // 83: dp3 r3.w, r4.xyzx, r4.xyzx
    r3.w = dot(r4.xyz, r4.xyz);
    // 84: max r3.w, r3.w, l(1.17549435e-38)
    r3.w = max(r3.w, 1.1754944e-38);
    // 85: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 86: mul r4.xyz, r3.w, r4.xyzx
    let t21 = r3.www * r4.xyz;
    r4.x = t21.x;
    r4.y = t21.y;
    r4.z = t21.z;
    // 87: dp3 r3.w, r4.xyzx, r5.xyzx
    r3.w = dot(r4.xyz, r5.xyz);
    // 88: mad r4.xy, v8.xyxx, cb4[0].xyxx, cb4[0].zwzz
    let t22 = v8.xy * m.ext[0].xy + m.ext[0].zw;
    r4.x = t22.x;
    r4.y = t22.y;
    // 89: sample_indexable(texture2d) r4.x, r4.xyxx, t0.yxzw, s1
    r4.x = ac_sample(main_tex, 0u, r4.xy, vec4<f32>(0.0)).y;
    // 90: add r4.x, -r4.x, l(1.00000000e+00)
    r4.x = (-r4.x) + 1.0;
    // 91: mad r4.yzw, cb0[7].xxyz, l(0.00000000e+00, 8.00000012e-01, 8.00000012e-01, 8.00000012e-01), l(0.00000000e+00, 2.00000003e-01, 2.00000003e-01, 2.00000003e-01)
    let t23 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r4.y = t23.x;
    r4.z = t23.y;
    r4.w = t23.z;
    // 92: add r2.w, r2.w, l(-9.49999988e-01)
    r2.w = r2.w + -0.95;
    // 93: mul_sat r2.w, r2.w, l(3.00000000e+00)
    r2.w = saturate(r2.w * 3.0);
    // 94: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    r3.w = saturate(r3.w * -0.3 + 0.15);
    // 95: max r2.w, r2.w, r3.w
    r2.w = max(r2.w, r3.w);
    // 96: mul r4.yzw, r2.w, r4.yyzw
    let t24 = r2.www * r4.yzw;
    r4.y = t24.x;
    r4.z = t24.y;
    r4.w = t24.z;
    // 97: mul r4.yzw, r4.x, r4.yyzw
    let t25 = r4.xxx * r4.yzw;
    r4.y = t25.x;
    r4.z = t25.y;
    r4.w = t25.z;
    // 98: mad r6.xy, v8.xyxx, cb4[10].xyxx, cb4[10].zwzz
    let t26 = v8.xy * m.ext[10].xy + m.ext[10].zw;
    r6i.x = bitcast<i32>(t26.x);
    r6i.y = bitcast<i32>(t26.y);
    // 99: sample_indexable(texture2d) r6.xyzw, r6.xyxx, t1.xyzw, s2
    let t27 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)), vec4<f32>(0.0)).xyzw;
    r6i.x = bitcast<i32>(t27.x);
    r6i.y = bitcast<i32>(t27.y);
    r6i.z = bitcast<i32>(t27.z);
    r6i.w = bitcast<i32>(t27.w);
    // 100: mul r2.w, r6.y, cb4[8].w
    r2.w = bitcast<f32>(r6i.y) * m.ext[8].w;
    // 101: add r7.xyz, cb4[8].xyzx, -cb4[9].xyzx
    let t28 = m.ext[8].xyz + (-m.ext[9].xyz);
    r7i.x = bitcast<i32>(t28.x);
    r7i.y = bitcast<i32>(t28.y);
    r7i.z = bitcast<i32>(t28.z);
    // 102: mad r7.xyz, r2.w, r7.xyzx, cb4[9].xyzx
    let t29 = r2.www * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + m.ext[9].xyz;
    r7i.x = bitcast<i32>(t29.x);
    r7i.y = bitcast<i32>(t29.y);
    r7i.z = bitcast<i32>(t29.z);
    // 103: mul r2.w, r6.z, cb4[6].w
    r2.w = bitcast<f32>(r6i.z) * m.ext[6].w;
    // 104: add r8.xyz, -r7.xyzx, cb4[6].xyzx
    let t30 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + m.ext[6].xyz;
    r8.x = t30.x;
    r8i.y = bitcast<i32>(t30.y);
    r8i.z = bitcast<i32>(t30.z);
    // 105: mad r7.xyz, r2.w, r8.xyzx, r7.xyzx
    let t31 = r2.www * vec3<f32>(r8.x, bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t31.x);
    r7i.y = bitcast<i32>(t31.y);
    r7i.z = bitcast<i32>(t31.z);
    // 106: mad r6.yz, v8.xxyx, cb4[4].xxyx, cb4[4].zzwz
    let t32 = v8.xy * m.ext[4].xy + m.ext[4].zw;
    r6i.y = bitcast<i32>(t32.x);
    r6i.z = bitcast<i32>(t32.y);
    // 107: sample_indexable(texture2d) r6.yz, r6.yzyy, t2.yxzw, s3
    let t33 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec4<f32>(0.0)).xz;
    r6i.y = bitcast<i32>(t33.x);
    r6i.z = bitcast<i32>(t33.y);
    // 108: mul r2.w, r6.z, cb4[5].w
    r2.w = bitcast<f32>(r6i.z) * m.ext[5].w;
    // 109: add r8.xyz, -r7.xyzx, cb4[5].xyzx
    let t34 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + m.ext[5].xyz;
    r8.x = t34.x;
    r8i.y = bitcast<i32>(t34.y);
    r8i.z = bitcast<i32>(t34.z);
    // 110: mad r7.xyz, r2.w, r8.xyzx, r7.xyzx
    let t35 = r2.www * vec3<f32>(r8.x, bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t35.x);
    r7i.y = bitcast<i32>(t35.y);
    r7i.z = bitcast<i32>(t35.z);
    // 111: add r2.w, r6.w, l(-5.00000007e-02)
    r2.w = bitcast<f32>(r6i.w) + -0.05;
    // 112: mul_sat r2.w, r2.w, l(1.11111116e+00)
    r2.w = saturate(r2.w * 1.1111112);
    // 113: mad r3.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r3.w = r2.w * -2.0 + 3.0;
    // 114: mul r2.w, r2.w, r2.w
    r2.w = r2.w * r2.w;
    // 115: mad r2.w, r3.w, r2.w, l(-1.00000000e+00)
    r2.w = r3.w * r2.w + -1.0;
    // 116: mul_sat r2.w, r2.w, l(-2.00000000e+00)
    r2.w = saturate(r2.w * -2.0);
    // 117: mul r2.w, r2.w, cb4[3].w
    r2.w = r2.w * m.ext[3].w;
    // 118: add r8.xyz, -r7.xyzx, cb4[3].xyzx
    let t36 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + m.ext[3].xyz;
    r8.x = t36.x;
    r8i.y = bitcast<i32>(t36.y);
    r8i.z = bitcast<i32>(t36.z);
    // 119: mad r8.xyz, r2.w, r8.xyzx, r7.xyzx
    let t37 = r2.www * vec3<f32>(r8.x, bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r8.x = t37.x;
    r8i.y = bitcast<i32>(t37.y);
    r8i.z = bitcast<i32>(t37.z);
    // 120: ne r6.zw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[14].zzzy
    let t38 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(0.0, 0.0) != m.ext[14].zy);
    r6i.z = t38.x;
    r6i.w = t38.y;
    // 121: movc r7.xyz, r6.z, r8.xyzx, r7.xyzx
    let t39 = select(r7i.xyz, vec3<i32>(bitcast<i32>(r8.x), r8i.y, r8i.z), (r6i.zzz != vec3<i32>(0i)));
    r7i.x = t39.x;
    r7i.y = t39.y;
    r7i.z = t39.z;
    // 122: mul r2.w, r6.x, cb4[2].w
    r2.w = bitcast<f32>(r6i.x) * m.ext[2].w;
    // 123: add r8.xyz, -r7.xyzx, cb4[2].xyzx
    let t40 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + m.ext[2].xyz;
    r8.x = t40.x;
    r8i.y = bitcast<i32>(t40.y);
    r8i.z = bitcast<i32>(t40.z);
    // 124: mad r8.xyz, r2.w, r8.xyzx, r7.xyzx
    let t41 = r2.www * vec3<f32>(r8.x, bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r8.x = t41.x;
    r8i.y = bitcast<i32>(t41.y);
    r8i.z = bitcast<i32>(t41.z);
    // 125: max r2.w, cb4[7].w, l(0.00000000e+00)
    r2.w = max(m.ext[7].w, 0.0);
    // 126: min r2.w, r2.w, l(8.99999976e-01)
    r2.w = min(r2.w, 0.9);
    // 127: add r3.w, r1.y, r1.x
    r3.w = bitcast<f32>(r1i.y) + bitcast<f32>(r1i.x);
    // 128: add r3.w, r1.z, r3.w
    r3.w = bitcast<f32>(r1i.z) + r3.w;
    // 129: mul r6.xz, r3.w, l(-4.99999989e-03, 0.00000000e+00, -5.00000007e-02, 0.00000000e+00)
    let t42 = r3.ww * vec2<f32>(-0.005, -0.05);
    r6i.x = bitcast<i32>(t42.x);
    r6i.z = bitcast<i32>(t42.y);
    // 130: mul r9.x, r6.x, cb4[14].x
    let t43 = bitcast<f32>(r6i.x) * m.ext[14].x;
    r9i.x = bitcast<i32>(t43);
    // 131: mul r9.y, r6.z, cb4[13].w
    let t44 = bitcast<f32>(r6i.z) * m.ext[13].w;
    r9i.y = bitcast<i32>(t44);
    // 132: mul r6.xz, r0.w, cb0[6].xxyx
    let t45 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xy;
    r6i.x = bitcast<i32>(t45.x);
    r6i.z = bitcast<i32>(t45.y);
    // 133: mul r3.w, r6.x, cb4[14].x
    r3.w = bitcast<f32>(r6i.x) * m.ext[14].x;
    // 134: mul r10.x, r3.w, l(9.99999978e-03)
    let t46 = r3.w * 0.01;
    r10i.x = bitcast<i32>(t46);
    // 135: mul r3.w, r6.z, cb4[13].w
    r3.w = bitcast<f32>(r6i.z) * m.ext[13].w;
    // 136: mul r10.y, r3.w, l(-5.00000007e-02)
    let t47 = r3.w * -0.05;
    r10i.y = bitcast<i32>(t47);
    // 137: mad r3.w, cb4[13].y, l(-2.00000000e+00), l(2.00000000e+00)
    r3.w = m.ext[13].y * -2.0 + 2.0;
    // 138: add r6.x, -cb4[13].y, l(1.50000000e+00)
    let t48 = (-m.ext[13].y) + 1.5;
    r6i.x = bitcast<i32>(t48);
    // 139: round_ne r6.z, cb4[13].y
    let t49 = round(m.ext[13].y);
    r6i.z = bitcast<i32>(t49);
    // 140: add r6.x, -r3.w, r6.x
    let t50 = (-r3.w) + bitcast<f32>(r6i.x);
    r6i.x = bitcast<i32>(t50);
    // 141: mad r11.y, r6.z, r6.x, r3.w
    let t51 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.x) + r3.w;
    r11i.y = bitcast<i32>(t51);
    // 142: add r3.w, r11.y, l(-1.00000000e+00)
    r3.w = bitcast<f32>(r11i.y) + -1.0;
    // 143: mul r11.w, r3.w, l(-5.60000002e-01)
    let t52 = r3.w * -0.56;
    r11i.w = bitcast<i32>(t52);
    // 144: dp3 r3.w, v9.xyzx, r1.xyzx
    r3.w = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 145: add r3.w, -r3.w, l(1.00000000e+00)
    r3.w = (-r3.w) + 1.0;
    // 146: max r3.w, r3.w, l(9.99999975e-05)
    r3.w = max(r3.w, 0.0001);
    // 147: log r3.w, r3.w
    r3.w = log2(r3.w);
    // 148: mul r3.w, r3.w, cb4[13].x
    r3.w = r3.w * m.ext[13].x;
    // 149: exp r3.w, r3.w
    r3.w = exp2(r3.w);
    // 150: mul_sat r3.w, r3.w, cb4[14].w
    r3.w = saturate(r3.w * m.ext[14].w);
    // 151: add r6.xz, r9.xxyx, r10.xxyx
    let t53 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y));
    r6i.x = bitcast<i32>(t53.x);
    r6i.z = bitcast<i32>(t53.y);
    // 152: add r6.z, r6.z, cb4[13].z
    let t54 = bitcast<f32>(r6i.z) + m.ext[13].z;
    r6i.z = bitcast<i32>(t54);
    // 153: mov r11.xz, l(1.00000000e+00, 0, 0, 0)
    let t55 = vec2<i32>(bitcast<i32>(1.0), 0i);
    r11i.x = t55.x;
    r11i.z = t55.y;
    // 154: mad r9.xy, v8.zwzz, r11.xyxx, r11.zwzz
    let t56 = v8.zw * vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) + vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r9i.x = bitcast<i32>(t56.x);
    r9i.y = bitcast<i32>(t56.y);
    // 155: mad r6.xz, r6.xxzx, r11.xxyx, r9.xxyx
    let t57 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z)) * vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) + vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r6i.x = bitcast<i32>(t57.x);
    r6i.z = bitcast<i32>(t57.y);
    // 156: sample_indexable(texture2d) r6.x, r6.xzxx, t3.xyzw, s4
    let t58 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z)), vec4<f32>(0.0)).x;
    r6i.x = bitcast<i32>(t58);
    // 157: mul r2.w, r2.w, r6.x
    r2.w = r2.w * bitcast<f32>(r6i.x);
    // 158: add r3.w, -r3.w, l(1.00000000e+00)
    r3.w = (-r3.w) + 1.0;
    // 159: mul r2.w, r2.w, r3.w
    r2.w = r2.w * r3.w;
    // 160: add r3.w, -r6.y, l(1.00000000e+00)
    r3.w = (-bitcast<f32>(r6i.y)) + 1.0;
    // 161: mul r2.w, r2.w, r3.w
    r2.w = r2.w * r3.w;
    // 162: movc r6.xyz, r6.w, r8.xyzx, r7.xyzx
    let t59 = select(r7i.xyz, vec3<i32>(bitcast<i32>(r8.x), r8i.y, r8i.z), (r6i.www != vec3<i32>(0i)));
    r6i.x = t59.x;
    r6i.y = t59.y;
    r6i.z = t59.z;
    // 163: add r7.xyz, -r6.xyzx, cb4[7].xyzx
    let t60 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + m.ext[7].xyz;
    r7i.x = bitcast<i32>(t60.x);
    r7i.y = bitcast<i32>(t60.y);
    r7i.z = bitcast<i32>(t60.z);
    // 164: mad r6.xyz, r2.w, r7.xyzx, r6.xyzx
    let t61 = r2.www * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t61.x);
    r6i.y = bitcast<i32>(t61.y);
    r6i.z = bitcast<i32>(t61.z);
    // 165: dp3 r3.w, r1.xyzx, r5.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r5.xyz);
    // 166: mul r6.w, cb4[12].w, l(3.00000012e-01)
    let t62 = m.ext[12].w * 0.3;
    r6i.w = bitcast<i32>(t62);
    // 167: max r6.w, r6.w, cb4[12].y
    let t63 = max(bitcast<f32>(r6i.w), m.ext[12].y);
    r6i.w = bitcast<i32>(t63);
    // 168: mad_sat r7.x, r3.w, l(-3.49999994e-01), l(9.49999988e-01)
    let t64 = saturate(r3.w * -0.35 + 0.95);
    r7i.x = bitcast<i32>(t64);
    // 169: mad r7.xyz, r6.xyzx, r7.x, -r6.xyzx
    let t65 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = bitcast<i32>(t65.x);
    r7i.y = bitcast<i32>(t65.y);
    r7i.z = bitcast<i32>(t65.z);
    // 170: mad r6.xyz, r6.w, r7.xyzx, r6.xyzx
    let t66 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t66.x);
    r6i.y = bitcast<i32>(t66.y);
    r6i.z = bitcast<i32>(t66.z);
    // 171: mad_sat r4.yzw, cb4[12].y, r4.yyzw, r6.xxyz
    let t67 = saturate(m.ext[12].yyy * r4.yzw + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r4.y = t67.x;
    r4.z = t67.y;
    r4.w = t67.z;
    // 172: mad r6.xyz, r4.yzwy, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t68 = r4.yzw * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r6i.x = bitcast<i32>(t68.x);
    r6i.y = bitcast<i32>(t68.y);
    r6i.z = bitcast<i32>(t68.z);
    // 173: add r6.w, r6.y, r6.x
    let t69 = bitcast<f32>(r6i.y) + bitcast<f32>(r6i.x);
    r6i.w = bitcast<i32>(t69);
    // 174: add r6.w, r6.z, r6.w
    let t70 = bitcast<f32>(r6i.z) + bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t70);
    // 175: mad r7.xyz, r6.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t71 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r7i.x = bitcast<i32>(t71.x);
    r7i.y = bitcast<i32>(t71.y);
    r7i.z = bitcast<i32>(t71.z);
    // 176: mad r6.w, r7.x, l(6.49999976e-01), l(1.00000000e+00)
    let t72 = bitcast<f32>(r7i.x) * 0.65 + 1.0;
    r6i.w = bitcast<i32>(t72);
    // 177: dp3 r7.x, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t73 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r7i.x = bitcast<i32>(t73);
    // 178: mul_sat r7.x, r7.x, l(1.00000000e+01)
    let t74 = saturate(bitcast<f32>(r7i.x) * 10.0);
    r7i.x = bitcast<i32>(t74);
    // 179: mad r7.w, r7.x, l(-2.00000000e+00), l(3.00000000e+00)
    r7.w = bitcast<f32>(r7i.x) * -2.0 + 3.0;
    // 180: mul r7.x, r7.x, r7.x
    let t75 = bitcast<f32>(r7i.x) * bitcast<f32>(r7i.x);
    r7i.x = bitcast<i32>(t75);
    // 181: mul r7.x, r7.x, r7.w
    let t76 = bitcast<f32>(r7i.x) * r7.w;
    r7i.x = bitcast<i32>(t76);
    // 182: min r7.x, r7.x, l(1.00000000e+00)
    let t77 = min(bitcast<f32>(r7i.x), 1.0);
    r7i.x = bitcast<i32>(t77);
    // 183: mad r8.xyz, cb0[6].xyzx, r0.w, -r1.xyzx
    let t78 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8.x = t78.x;
    r8i.y = bitcast<i32>(t78.y);
    r8i.z = bitcast<i32>(t78.z);
    // 184: mad r8.xyz, r7.x, r8.xyzx, r1.xyzx
    let t79 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) * vec3<f32>(r8.x, bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r8.x = t79.x;
    r8i.y = bitcast<i32>(t79.y);
    r8i.z = bitcast<i32>(t79.z);
    // 185: dp3 r0.w, r8.xyzx, r5.xyzx
    let t80 = dot(vec3<f32>(r8.x, bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), r5.xyz);
    r0i.w = bitcast<i32>(t80);
    // 186: mov_sat r7.x, r0.w
    let t81 = saturate(bitcast<f32>(r0i.w));
    r7i.x = bitcast<i32>(t81);
    // 187: add r4.x, -r4.x, l(1.00000000e+00)
    r4.x = (-r4.x) + 1.0;
    // 188: mov_sat r7.w, r4.x
    r7.w = saturate(r4.x);
    // 189: add r8.x, -r7.w, l(1.00000000e+00)
    r8.x = (-r7.w) + 1.0;
    // 190: mul r7.x, r7.x, r8.x
    let t82 = bitcast<f32>(r7i.x) * r8.x;
    r7i.x = bitcast<i32>(t82);
    // 191: mul r7.x, r7.x, l(9.52381015e-01)
    let t83 = bitcast<f32>(r7i.x) * 0.952381;
    r7i.x = bitcast<i32>(t83);
    // 192: sample_c_lz_indexable(texture2d) r8.x, v4.xyxx, t5.x, s0, v4.z
    r8.x = ac_shadow;
    // 193: add r8.y, -cb3[27].x, l(1.00000000e+00)
    let t84 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r8i.y = bitcast<i32>(t84);
    // 194: mad r8.x, r8.x, cb3[27].x, r8.y
    r8.x = r8.x * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r8i.y);
    // 195: ge r8.y, l(0.00000000e+00), v4.z
    r8i.y = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 196: ge r8.z, v4.z, l(1.00000000e+00)
    r8i.z = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 197: or r8.y, r8.z, r8.y
    r8i.y = r8i.z | r8i.y;
    // 198: movc r8.x, r8.y, l(1.00000000e+00), r8.x
    r8.x = select(r8.x, 1.0, (r8i.y != i32(0i)));
    // 199: mul r8.x, r8.x, cb2[11].z
    r8.x = r8.x * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 200: sample_indexable(texture2d) r7.x, r7.x, t4.yxzw, s5
    let t85 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)), 0.0).y;
    r7i.x = bitcast<i32>(t85);
    // 201: div r0.xy, r0.xyxx, v1.w
    let t86 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t86.x);
    r0i.y = bitcast<i32>(t86.y);
    // 202: min r8.y, cb0[11].x, cb2[11].y
    let t87 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r8i.y = bitcast<i32>(t87);
    // 203: ftoi r8.y, r8.y
    r8i.y = i32(bitcast<f32>(r8i.y));
    // 204: add r9.xyz, v2.xyzx, -cb0[20].xyzx
    let t88 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r9i.x = bitcast<i32>(t88.x);
    r9i.y = bitcast<i32>(t88.y);
    r9i.z = bitcast<i32>(t88.z);
    // 205: dp3 r8.z, r9.xyzx, r9.xyzx
    let t89 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r8i.z = bitcast<i32>(t89);
    // 206: mad_sat r8.z, r8.z, cb3[31].x, cb3[31].y
    let t90 = saturate(bitcast<f32>(r8i.z) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r8i.z = bitcast<i32>(t90);
    // 207: mov r9.xyz, l(0, 0, 0, 0)
    let t91 = vec3<i32>(0i, 0i, 0i);
    r9i.x = t91.x;
    r9i.y = t91.y;
    r9i.z = t91.z;
    // 208: mov r8.w, l(0)
    r8i.w = 0i;
    // 209: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 210: uge r9.w, r8.w, r8.y
        r9i.w = select(i32(0i), i32(-1i), bitcast<u32>(r8i.w) >= bitcast<u32>(r8i.y));
        // 211: breakp_nz r9.w
        if (r9i.w != 0i) { break; }
        // 212: ushr r9.w, r8.w, l(2)
        r9i.w = bitcast<i32>(bitcast<u32>(r8i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 213: and r10.x, r8.w, l(3)
        r10i.x = r8i.w & 3i;
        // 214: dp4 r9.w, cb2[r9.w + 12].xyzw, icb[r10.x + 0].xyzw
        let t92 = dot(ac_per_draw(r9i.w + 12).xyzw, ac_hair_world_icb[r10i.x + 0].xyzw);
        r9i.w = bitcast<i32>(t92);
        // 215: ftoi r9.w, r9.w
        r9i.w = i32(bitcast<f32>(r9i.w));
        // 216: mad r10.xyz, -v2.xyzx, cb1[r9.w + 0].w, cb1[r9.w + 0].xyzx
        let t93 = (-v2.xyz) * ac_add_light(i, r9i.w, 0).www + ac_add_light(i, r9i.w, 0).xyz;
        r10i.x = bitcast<i32>(t93.x);
        r10i.y = bitcast<i32>(t93.y);
        r10i.z = bitcast<i32>(t93.z);
        // 217: dp3 r10.w, r10.xyzx, r10.xyzx
        let t94 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r10i.w = bitcast<i32>(t94);
        // 218: max r10.w, r10.w, l(6.10351563e-05)
        let t95 = max(bitcast<f32>(r10i.w), 6.1035156e-5);
        r10i.w = bitcast<i32>(t95);
        // 219: rsq r11.x, r10.w
        let t96 = inverseSqrt(bitcast<f32>(r10i.w));
        r11i.x = bitcast<i32>(t96);
        // 220: mul r10.xyz, r10.xyzx, r11.x
        let t97 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x));
        r10i.x = bitcast<i32>(t97.x);
        r10i.y = bitcast<i32>(t97.y);
        r10i.z = bitcast<i32>(t97.z);
        // 221: rcp r11.x, r10.w
        let t98 = 1.0 / bitcast<f32>(r10i.w);
        r11i.x = bitcast<i32>(t98);
        // 222: mul r10.w, r10.w, cb1[r9.w + 512].x
        let t99 = bitcast<f32>(r10i.w) * ac_add_light(i, r9i.w, 512).x;
        r10i.w = bitcast<i32>(t99);
        // 223: mad r10.w, -r10.w, r10.w, l(1.00000000e+00)
        let t100 = (-bitcast<f32>(r10i.w)) * bitcast<f32>(r10i.w) + 1.0;
        r10i.w = bitcast<i32>(t100);
        // 224: max r10.w, r10.w, l(0.00000000e+00)
        let t101 = max(bitcast<f32>(r10i.w), 0.0);
        r10i.w = bitcast<i32>(t101);
        // 225: mul r10.w, r10.w, r10.w
        let t102 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t102);
        // 226: mul r10.w, r10.w, r11.x
        let t103 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t103);
        // 227: dp3 r11.x, cb1[r9.w + 768].xyzx, r10.xyzx
        let t104 = dot(ac_add_light(i, r9i.w, 768).xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r11i.x = bitcast<i32>(t104);
        // 228: mad_sat r11.x, r11.x, cb1[r9.w + 512].z, cb1[r9.w + 512].w
        let t105 = saturate(bitcast<f32>(r11i.x) * ac_add_light(i, r9i.w, 512).z + ac_add_light(i, r9i.w, 512).w);
        r11i.x = bitcast<i32>(t105);
        // 229: mul r11.x, r11.x, r11.x
        let t106 = bitcast<f32>(r11i.x) * bitcast<f32>(r11i.x);
        r11i.x = bitcast<i32>(t106);
        // 230: mul r10.w, r10.w, r11.x
        let t107 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t107);
        // 231: ftoi r11.x, cb3[r9.w + 33].w
        r11i.x = i32(ac_add_shadow(r9i.w, 33).w);
        // 232: ige r11.y, r11.x, l(0)
        r11i.y = select(i32(0i), i32(-1i), r11i.x >= 0i);
        // 233: if_nz r11.y
        if (r11i.y != 0i) {
            // 234: ne r11.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r9.w + 33].z
            r11i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r9i.w, 33).z);
            // 235: if_nz r11.y
            if (r11i.y != 0i) {
                // 236: ge r11.yzw, |r10.zzzy|, |r10.xxyx|
                let t108 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) >= abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))));
                r11i.y = t108.x;
                r11i.z = t108.y;
                r11i.w = t108.z;
                // 237: and r11.y, r11.z, r11.y
                r11i.y = r11i.z & r11i.y;
                // 238: lt r12.xyz, -r10.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t109 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t109.x;
                r12i.y = t109.y;
                r12i.z = t109.z;
                // 239: movc r12.xy, r12.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t110 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r12i.x = t110.x;
                r12i.y = t110.y;
                // 240: and r11.z, r12.z, l(1065353216)
                r11i.z = r12i.z & 1065353216i;
                // 241: movc r11.z, r11.w, r12.y, r11.z
                r11i.z = select(r11i.z, r12i.y, (r11i.w != i32(0i)));
                // 242: movc r11.y, r11.y, r12.x, r11.z
                r11i.y = select(r11i.z, r12i.x, (r11i.y != i32(0i)));
                // 243: round_z r11.z, cb3[r9.w + 33].w
                let t111 = trunc(ac_add_shadow(r9i.w, 33).w);
                r11i.z = bitcast<i32>(t111);
                // 244: add r11.y, r11.y, r11.z
                let t112 = bitcast<f32>(r11i.y) + bitcast<f32>(r11i.z);
                r11i.y = bitcast<i32>(t112);
                // 245: ftoi r11.x, r11.y
                r11i.x = i32(bitcast<f32>(r11i.y));
                // 246: endif
            }
            // 247: ishl r11.x, r11.x, l(2)
            r11i.x = r11i.x << (bitcast<u32>(2i) & u32(31u));
            // 248: mul r12.xyzw, v2.y, cb3[r11.x + 290].xyzw
            let t113 = v2.yyyy * ac_add_shadow(r11i.x, 290).xyzw;
            r12i.x = bitcast<i32>(t113.x);
            r12i.y = bitcast<i32>(t113.y);
            r12i.z = bitcast<i32>(t113.z);
            r12.w = t113.w;
            // 249: mad r12.xyzw, cb3[r11.x + 289].xyzw, v2.x, r12.xyzw
            let t114 = ac_add_shadow(r11i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t114.x);
            r12i.y = bitcast<i32>(t114.y);
            r12i.z = bitcast<i32>(t114.z);
            r12.w = t114.w;
            // 250: mad r12.xyzw, cb3[r11.x + 291].xyzw, v2.z, r12.xyzw
            let t115 = ac_add_shadow(r11i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t115.x);
            r12i.y = bitcast<i32>(t115.y);
            r12i.z = bitcast<i32>(t115.z);
            r12.w = t115.w;
            // 251: add r11.xyzw, r12.xyzw, cb3[r11.x + 292].xyzw
            let t116 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + ac_add_shadow(r11i.x, 292).xyzw;
            r11i.x = bitcast<i32>(t116.x);
            r11i.y = bitcast<i32>(t116.y);
            r11i.z = bitcast<i32>(t116.z);
            r11i.w = bitcast<i32>(t116.w);
            // 252: div r11.xyz, r11.xyzx, r11.w
            let t117 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) / vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t117.x);
            r11i.y = bitcast<i32>(t117.y);
            r11i.z = bitcast<i32>(t117.z);
            // 253: sample_c_lz_indexable(texture2d) r11.x, r11.xyxx, t6.x, s0, r11.z
            let t118 = 1.0;
            r11i.x = bitcast<i32>(t118);
            // 254: add r11.y, l(1.00000000e+00), -cb3[r9.w + 33].x
            let t119 = 1.0 + (-ac_add_shadow(r9i.w, 33).x);
            r11i.y = bitcast<i32>(t119);
            // 255: mad r11.x, r11.x, cb3[r9.w + 33].x, r11.y
            let t120 = bitcast<f32>(r11i.x) * ac_add_shadow(r9i.w, 33).x + bitcast<f32>(r11i.y);
            r11i.x = bitcast<i32>(t120);
            // 256: ge r11.y, l(0.00000000e+00), r11.z
            r11i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r11i.z));
            // 257: ge r11.z, r11.z, l(1.00000000e+00)
            r11i.z = select(i32(0i), i32(-1i), bitcast<f32>(r11i.z) >= 1.0);
            // 258: or r11.y, r11.z, r11.y
            r11i.y = r11i.z | r11i.y;
            // 259: movc r11.x, r11.y, l(1.00000000e+00), r11.x
            r11i.x = select(r11i.x, bitcast<i32>(1.0), (r11i.y != i32(0i)));
            // 260: else
        } else {
            // 261: mov r11.x, l(1.00000000e+00)
            r11i.x = bitcast<i32>(1.0);
            // 262: endif
        }
        // 263: add r11.y, -r11.x, l(1.00000000e+00)
        let t121 = (-bitcast<f32>(r11i.x)) + 1.0;
        r11i.y = bitcast<i32>(t121);
        // 264: mad r11.x, r8.z, r11.y, r11.x
        let t122 = bitcast<f32>(r8i.z) * bitcast<f32>(r11i.y) + bitcast<f32>(r11i.x);
        r11i.x = bitcast<i32>(t122);
        // 265: and r11.y, cb2[10].x, cb1[r9.w + 1280].x
        r11i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r9i.w, 1280).x);
        // 266: mul r10.w, r10.w, r11.x
        let t123 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t123);
        // 267: mul r11.xzw, r10.w, cb1[r9.w + 256].xxyz
        let t124 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * ac_add_light(i, r9i.w, 256).xyz;
        r11i.x = bitcast<i32>(t124.x);
        r11i.z = bitcast<i32>(t124.y);
        r11i.w = bitcast<i32>(t124.z);
        // 268: dp3_sat r9.w, r5.xyzx, r10.xyzx
        let t125 = saturate(dot(r5.xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))));
        r9i.w = bitcast<i32>(t125);
        // 269: mad r10.xyz, r11.xzwx, r9.w, r9.xyzx
        let t126 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r10i.x = bitcast<i32>(t126.x);
        r10i.y = bitcast<i32>(t126.y);
        r10i.z = bitcast<i32>(t126.z);
        // 270: movc r9.xyz, r11.y, r10.xyzx, r9.xyzx
        let t127 = select(r9i.xyz, r10i.xyz, (r11i.yyy != vec3<i32>(0i)));
        r9i.x = t127.x;
        r9i.y = t127.y;
        r9i.z = t127.z;
        // 271: iadd r8.w, r8.w, l(1)
        r8i.w = r8i.w + 1i;
        // 272: endloop
    }
    // 273: mov r10.xyz, l(0, 0, 0, 0)
    let t128 = vec3<i32>(0i, 0i, 0i);
    r10i.x = t128.x;
    r10i.y = t128.y;
    r10i.z = t128.z;
    // 274: mov r8.w, l(0)
    r8i.w = 0i;
    // 275: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 276: uge r9.w, r8.w, r8.y
        r9i.w = select(i32(0i), i32(-1i), bitcast<u32>(r8i.w) >= bitcast<u32>(r8i.y));
        // 277: breakp_nz r9.w
        if (r9i.w != 0i) { break; }
        // 278: ushr r9.w, r8.w, l(2)
        r9i.w = bitcast<i32>(bitcast<u32>(r8i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 279: and r10.w, r8.w, l(3)
        r10i.w = r8i.w & 3i;
        // 280: dp4 r9.w, cb2[r9.w + 12].xyzw, icb[r10.w + 0].xyzw
        let t129 = dot(ac_per_draw(r9i.w + 12).xyzw, ac_hair_world_icb[r10i.w + 0].xyzw);
        r9i.w = bitcast<i32>(t129);
        // 281: ftoi r9.w, r9.w
        r9i.w = i32(bitcast<f32>(r9i.w));
        // 282: mad r11.xyz, -v2.xyzx, cb1[r9.w + 0].w, cb1[r9.w + 0].xyzx
        let t130 = (-v2.xyz) * ac_add_light(i, r9i.w, 0).www + ac_add_light(i, r9i.w, 0).xyz;
        r11i.x = bitcast<i32>(t130.x);
        r11i.y = bitcast<i32>(t130.y);
        r11i.z = bitcast<i32>(t130.z);
        // 283: dp3 r10.w, r11.xyzx, r11.xyzx
        let t131 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r10i.w = bitcast<i32>(t131);
        // 284: max r10.w, r10.w, l(6.10351563e-05)
        let t132 = max(bitcast<f32>(r10i.w), 6.1035156e-5);
        r10i.w = bitcast<i32>(t132);
        // 285: rsq r11.w, r10.w
        let t133 = inverseSqrt(bitcast<f32>(r10i.w));
        r11i.w = bitcast<i32>(t133);
        // 286: mul r11.xyz, r11.w, r11.xyzx
        let t134 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
        r11i.x = bitcast<i32>(t134.x);
        r11i.y = bitcast<i32>(t134.y);
        r11i.z = bitcast<i32>(t134.z);
        // 287: rcp r11.w, r10.w
        let t135 = 1.0 / bitcast<f32>(r10i.w);
        r11i.w = bitcast<i32>(t135);
        // 288: mul r10.w, r10.w, cb1[r9.w + 512].x
        let t136 = bitcast<f32>(r10i.w) * ac_add_light(i, r9i.w, 512).x;
        r10i.w = bitcast<i32>(t136);
        // 289: mad r10.w, -r10.w, r10.w, l(1.00000000e+00)
        let t137 = (-bitcast<f32>(r10i.w)) * bitcast<f32>(r10i.w) + 1.0;
        r10i.w = bitcast<i32>(t137);
        // 290: max r10.w, r10.w, l(0.00000000e+00)
        let t138 = max(bitcast<f32>(r10i.w), 0.0);
        r10i.w = bitcast<i32>(t138);
        // 291: mul r10.w, r10.w, r10.w
        let t139 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t139);
        // 292: mul r10.w, r10.w, r11.w
        let t140 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t140);
        // 293: dp3 r11.w, cb1[r9.w + 768].xyzx, r11.xyzx
        let t141 = dot(ac_add_light(i, r9i.w, 768).xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r11i.w = bitcast<i32>(t141);
        // 294: mad_sat r11.w, r11.w, cb1[r9.w + 512].z, cb1[r9.w + 512].w
        let t142 = saturate(bitcast<f32>(r11i.w) * ac_add_light(i, r9i.w, 512).z + ac_add_light(i, r9i.w, 512).w);
        r11i.w = bitcast<i32>(t142);
        // 295: mul r11.w, r11.w, r11.w
        let t143 = bitcast<f32>(r11i.w) * bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t143);
        // 296: mul r10.w, r10.w, r11.w
        let t144 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t144);
        // 297: ftoi r11.w, cb3[r9.w + 33].w
        r11i.w = i32(ac_add_shadow(r9i.w, 33).w);
        // 298: ige r12.x, r11.w, l(0)
        r12i.x = select(i32(0i), i32(-1i), r11i.w >= 0i);
        // 299: if_nz r12.x
        if (r12i.x != 0i) {
            // 300: ne r12.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r9.w + 33].z
            r12i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r9i.w, 33).z);
            // 301: if_nz r12.x
            if (r12i.x != 0i) {
                // 302: ge r12.xyz, |r11.zzyz|, |r11.xyxx|
                let t145 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.z), bitcast<f32>(r11i.y))) >= abs(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))));
                r12i.x = t145.x;
                r12i.y = t145.y;
                r12i.z = t145.z;
                // 303: and r12.x, r12.y, r12.x
                r12i.x = r12i.y & r12i.x;
                // 304: lt r13.xyz, -r11.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t146 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r13i.x = t146.x;
                r13i.y = t146.y;
                r13i.z = t146.z;
                // 305: movc r12.yw, r13.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t147 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r13i.xy != vec2<i32>(0i)));
                r12i.y = t147.x;
                r12.w = bitcast<f32>(t147.y);
                // 306: and r13.x, r13.z, l(1065353216)
                r13i.x = r13i.z & 1065353216i;
                // 307: movc r12.z, r12.z, r12.w, r13.x
                r12i.z = select(r13i.x, bitcast<i32>(r12.w), (r12i.z != i32(0i)));
                // 308: movc r12.x, r12.x, r12.y, r12.z
                r12i.x = select(r12i.z, r12i.y, (r12i.x != i32(0i)));
                // 309: round_z r12.y, cb3[r9.w + 33].w
                let t148 = trunc(ac_add_shadow(r9i.w, 33).w);
                r12i.y = bitcast<i32>(t148);
                // 310: add r12.x, r12.x, r12.y
                let t149 = bitcast<f32>(r12i.x) + bitcast<f32>(r12i.y);
                r12i.x = bitcast<i32>(t149);
                // 311: ftoi r11.w, r12.x
                r11i.w = i32(bitcast<f32>(r12i.x));
                // 312: endif
            }
            // 313: ishl r11.w, r11.w, l(2)
            r11i.w = r11i.w << (bitcast<u32>(2i) & u32(31u));
            // 314: mul r12.xyzw, v2.y, cb3[r11.w + 290].xyzw
            let t150 = v2.yyyy * ac_add_shadow(r11i.w, 290).xyzw;
            r12i.x = bitcast<i32>(t150.x);
            r12i.y = bitcast<i32>(t150.y);
            r12i.z = bitcast<i32>(t150.z);
            r12.w = t150.w;
            // 315: mad r12.xyzw, cb3[r11.w + 289].xyzw, v2.x, r12.xyzw
            let t151 = ac_add_shadow(r11i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t151.x);
            r12i.y = bitcast<i32>(t151.y);
            r12i.z = bitcast<i32>(t151.z);
            r12.w = t151.w;
            // 316: mad r12.xyzw, cb3[r11.w + 291].xyzw, v2.z, r12.xyzw
            let t152 = ac_add_shadow(r11i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t152.x);
            r12i.y = bitcast<i32>(t152.y);
            r12i.z = bitcast<i32>(t152.z);
            r12.w = t152.w;
            // 317: add r12.xyzw, r12.xyzw, cb3[r11.w + 292].xyzw
            let t153 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + ac_add_shadow(r11i.w, 292).xyzw;
            r12i.x = bitcast<i32>(t153.x);
            r12i.y = bitcast<i32>(t153.y);
            r12i.z = bitcast<i32>(t153.z);
            r12.w = t153.w;
            // 318: div r12.xyz, r12.xyzx, r12.w
            let t154 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) / r12.www;
            r12i.x = bitcast<i32>(t154.x);
            r12i.y = bitcast<i32>(t154.y);
            r12i.z = bitcast<i32>(t154.z);
            // 319: sample_c_lz_indexable(texture2d) r11.w, r12.xyxx, t6.x, s0, r12.z
            let t155 = 1.0;
            r11i.w = bitcast<i32>(t155);
            // 320: add r12.x, l(1.00000000e+00), -cb3[r9.w + 33].x
            let t156 = 1.0 + (-ac_add_shadow(r9i.w, 33).x);
            r12i.x = bitcast<i32>(t156);
            // 321: mad r11.w, r11.w, cb3[r9.w + 33].x, r12.x
            let t157 = bitcast<f32>(r11i.w) * ac_add_shadow(r9i.w, 33).x + bitcast<f32>(r12i.x);
            r11i.w = bitcast<i32>(t157);
            // 322: ge r12.x, l(0.00000000e+00), r12.z
            r12i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r12i.z));
            // 323: ge r12.y, r12.z, l(1.00000000e+00)
            r12i.y = select(i32(0i), i32(-1i), bitcast<f32>(r12i.z) >= 1.0);
            // 324: or r12.x, r12.y, r12.x
            r12i.x = r12i.y | r12i.x;
            // 325: movc r11.w, r12.x, l(1.00000000e+00), r11.w
            r11i.w = select(r11i.w, bitcast<i32>(1.0), (r12i.x != i32(0i)));
            // 326: else
        } else {
            // 327: mov r11.w, l(1.00000000e+00)
            r11i.w = bitcast<i32>(1.0);
            // 328: endif
        }
        // 329: add r12.x, -r11.w, l(1.00000000e+00)
        let t158 = (-bitcast<f32>(r11i.w)) + 1.0;
        r12i.x = bitcast<i32>(t158);
        // 330: mad r11.w, r8.z, r12.x, r11.w
        let t159 = bitcast<f32>(r8i.z) * bitcast<f32>(r12i.x) + bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t159);
        // 331: and r12.x, cb2[10].x, cb1[r9.w + 1280].x
        r12i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r9i.w, 1280).x);
        // 332: mul r10.w, r10.w, r11.w
        let t160 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t160);
        // 333: mul r12.yzw, r10.w, cb1[r9.w + 256].xxyz
        let t161 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * ac_add_light(i, r9i.w, 256).xyz;
        r12i.y = bitcast<i32>(t161.x);
        r12i.z = bitcast<i32>(t161.y);
        r12.w = t161.z;
        // 334: dp3 r9.w, r11.xyzx, r5.xyzx
        let t162 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r5.xyz);
        r9i.w = bitcast<i32>(t162);
        // 335: mad r9.w, r9.w, l(5.00000000e-01), l(5.00000000e-01)
        let t163 = bitcast<f32>(r9i.w) * 0.5 + 0.5;
        r9i.w = bitcast<i32>(t163);
        // 336: mad r11.xyz, r9.w, r12.yzwy, r10.xyzx
        let t164 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r11i.x = bitcast<i32>(t164.x);
        r11i.y = bitcast<i32>(t164.y);
        r11i.z = bitcast<i32>(t164.z);
        // 337: movc r10.xyz, r12.x, r11.xyzx, r10.xyzx
        let t165 = select(r10i.xyz, r11i.xyz, (r12i.xxx != vec3<i32>(0i)));
        r10i.x = t165.x;
        r10i.y = t165.y;
        r10i.z = t165.z;
        // 338: iadd r8.w, r8.w, l(1)
        r8i.w = r8i.w + 1i;
        // 339: endloop
    }
    // 340: add r8.yzw, -r9.xxyz, r10.xxyz
    let t166 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r8i.y = bitcast<i32>(t166.x);
    r8i.z = bitcast<i32>(t166.y);
    r8i.w = bitcast<i32>(t166.z);
    // 341: mad r8.yzw, r8.yyzw, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 5.00000000e-01), r9.xxyz
    let t167 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r8i.y = bitcast<i32>(t167.x);
    r8i.z = bitcast<i32>(t167.y);
    r8i.w = bitcast<i32>(t167.z);
    // 342: log r9.xyz, r8.yzwy
    let t168 = log2(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)));
    r9i.x = bitcast<i32>(t168.x);
    r9i.y = bitcast<i32>(t168.y);
    r9i.z = bitcast<i32>(t168.z);
    // 343: mul r9.xyz, r9.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t169 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r9i.x = bitcast<i32>(t169.x);
    r9i.y = bitcast<i32>(t169.y);
    r9i.z = bitcast<i32>(t169.z);
    // 344: max r9.xyz, r9.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t170 = max(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r9i.x = bitcast<i32>(t170.x);
    r9i.y = bitcast<i32>(t170.y);
    r9i.z = bitcast<i32>(t170.z);
    // 345: min r9.xyz, r9.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t171 = min(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r9i.x = bitcast<i32>(t171.x);
    r9i.y = bitcast<i32>(t171.y);
    r9i.z = bitcast<i32>(t171.z);
    // 346: mov_sat r8.yzw, r8.yyzw
    let t172 = saturate(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)));
    r8i.y = bitcast<i32>(t172.x);
    r8i.z = bitcast<i32>(t172.y);
    r8i.w = bitcast<i32>(t172.z);
    // 347: add r8.yzw, r9.xxyz, r8.yyzw
    let t173 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.y = bitcast<i32>(t173.x);
    r8i.z = bitcast<i32>(t173.y);
    r8i.w = bitcast<i32>(t173.z);
    // 348: dp3 r9.x, r8.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t174 = dot(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r9i.x = bitcast<i32>(t174);
    // 349: add r9.y, -r7.x, l(1.00000000e+00)
    let t175 = (-bitcast<f32>(r7i.x)) + 1.0;
    r9i.y = bitcast<i32>(t175);
    // 350: mad_sat r9.y, r8.x, r9.y, r9.x
    let t176 = saturate(r8.x * bitcast<f32>(r9i.y) + bitcast<f32>(r9i.x));
    r9i.y = bitcast<i32>(t176);
    // 351: add r9.zw, r9.y, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t177 = vec2<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.y)) + vec2<f32>(-0.7, -0.3);
    r9i.z = bitcast<i32>(t177.x);
    r9i.w = bitcast<i32>(t177.y);
    // 352: mul_sat r9.zw, r9.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t178 = saturate(vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(-2.5000002, 2.5000002));
    r9i.z = bitcast<i32>(t178.x);
    r9i.w = bitcast<i32>(t178.y);
    // 353: mad r10.xy, r9.zwzz, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t179 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r10i.x = bitcast<i32>(t179.x);
    r10i.y = bitcast<i32>(t179.y);
    // 354: mul r9.zw, r9.zzzw, r9.zzzw
    let t180 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.z = bitcast<i32>(t180.x);
    r9i.w = bitcast<i32>(t180.y);
    // 355: mul r9.zw, r9.zzzw, r10.xxxy
    let t181 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y));
    r9i.z = bitcast<i32>(t181.x);
    r9i.w = bitcast<i32>(t181.y);
    // 356: min r9.zw, r9.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t182 = min(vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)), vec2<f32>(1.0, 1.0));
    r9i.z = bitcast<i32>(t182.x);
    r9i.w = bitcast<i32>(t182.y);
    // 357: max r10.x, r7.x, r9.z
    let t183 = max(bitcast<f32>(r7i.x), bitcast<f32>(r9i.z));
    r10i.x = bitcast<i32>(t183);
    // 358: mad r10.yzw, r3.xxyz, l(0.00000000e+00, -1.00000000e+00, 0.00000000e+00, -1.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 5.00000007e-02, 0.00000000e+00)
    let t184 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r10i.y = bitcast<i32>(t184.x);
    r10i.z = bitcast<i32>(t184.y);
    r10i.w = bitcast<i32>(t184.z);
    // 359: max r10.yzw, r10.yyzw, l(0.00000000e+00, -1.50000006e-01, -1.50000006e-01, -1.50000006e-01)
    let t185 = max(vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)), vec3<f32>(-0.15, -0.15, -0.15));
    r10i.y = bitcast<i32>(t185.x);
    r10i.z = bitcast<i32>(t185.y);
    r10i.w = bitcast<i32>(t185.z);
    // 360: min r10.yzw, r10.yyzw, l(0.00000000e+00, 1.50000006e-01, 1.50000006e-01, 1.50000006e-01)
    let t186 = min(vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)), vec3<f32>(0.15, 0.15, 0.15));
    r10i.y = bitcast<i32>(t186.x);
    r10i.z = bitcast<i32>(t186.y);
    r10i.w = bitcast<i32>(t186.z);
    // 361: add r10.yzw, r1.xxyz, r10.yyzw
    let t187 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.y = bitcast<i32>(t187.x);
    r10i.z = bitcast<i32>(t187.y);
    r10i.w = bitcast<i32>(t187.z);
    // 362: dp3 r11.x, r10.yzwy, r10.yzwy
    let t188 = dot(vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)), vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)));
    r11i.x = bitcast<i32>(t188);
    // 363: max r11.x, r11.x, l(1.17549435e-38)
    let t189 = max(bitcast<f32>(r11i.x), 1.1754944e-38);
    r11i.x = bitcast<i32>(t189);
    // 364: rsq r11.x, r11.x
    let t190 = inverseSqrt(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t190);
    // 365: mul r10.yzw, r10.yyzw, r11.x
    let t191 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x));
    r10i.y = bitcast<i32>(t191.x);
    r10i.z = bitcast<i32>(t191.y);
    r10i.w = bitcast<i32>(t191.z);
    // 366: dp3 r10.y, r5.xyzx, r10.yzwy
    let t192 = dot(r5.xyz, vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)));
    r10i.y = bitcast<i32>(t192);
    // 367: add r11.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t193 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r11i.x = bitcast<i32>(t193.x);
    r11i.y = bitcast<i32>(t193.y);
    r11i.z = bitcast<i32>(t193.z);
    r11i.w = bitcast<i32>(t193.w);
    // 368: dp3 r10.z, r11.yzwy, r11.yzwy
    let t194 = dot(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r10i.z = bitcast<i32>(t194);
    // 369: sqrt r10.z, r10.z
    let t195 = sqrt(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t195);
    // 370: div_sat r10.z, r11.x, r10.z
    let t196 = saturate(bitcast<f32>(r11i.x) / bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t196);
    // 371: add r10.zw, r10.z, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t197 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) + vec2<f32>(-0.5000076, -0.7499962);
    r10i.z = bitcast<i32>(t197.x);
    r10i.w = bitcast<i32>(t197.y);
    // 372: mul r10.zw, r10.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t198 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r10i.z = bitcast<i32>(t198.x);
    r10i.w = bitcast<i32>(t198.y);
    // 373: mov_sat r10.z, r10.z
    let t199 = saturate(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t199);
    // 374: mul r11.x, r10.z, l(5.00000000e-01)
    let t200 = bitcast<f32>(r10i.z) * 0.5;
    r11i.x = bitcast<i32>(t200);
    // 375: max r10.w, r10.w, l(0.00000000e+00)
    let t201 = max(bitcast<f32>(r10i.w), 0.0);
    r10i.w = bitcast<i32>(t201);
    // 376: mad r10.z, -r10.z, l(5.00000000e-01), l(1.00000000e+00)
    let t202 = (-bitcast<f32>(r10i.z)) * 0.5 + 1.0;
    r10i.z = bitcast<i32>(t202);
    // 377: mad r10.z, r10.w, r10.z, r11.x
    let t203 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z) + bitcast<f32>(r11i.x);
    r10i.z = bitcast<i32>(t203);
    // 378: mul r10.w, r10.z, l(7.73993805e-02)
    let t204 = bitcast<f32>(r10i.z) * 0.07739938;
    r10i.w = bitcast<i32>(t204);
    // 379: add r11.x, r10.z, l(5.49999997e-02)
    let t205 = bitcast<f32>(r10i.z) + 0.055;
    r11i.x = bitcast<i32>(t205);
    // 380: mul r11.x, r11.x, l(9.47867334e-01)
    let t206 = bitcast<f32>(r11i.x) * 0.94786733;
    r11i.x = bitcast<i32>(t206);
    // 381: log r11.x, r11.x
    let t207 = log2(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t207);
    // 382: mul r11.x, r11.x, l(2.40000010e+00)
    let t208 = bitcast<f32>(r11i.x) * 2.4;
    r11i.x = bitcast<i32>(t208);
    // 383: exp r11.x, r11.x
    let t209 = exp2(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t209);
    // 384: ge r10.z, l(4.04499993e-02), r10.z
    r10i.z = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r10i.z));
    // 385: movc r10.z, r10.z, r10.w, r11.x
    r10i.z = select(r11i.x, r10i.w, (r10i.z != i32(0i)));
    // 386: mad r10.w, -r10.z, l(-5.00000000e-01), r10.y
    let t210 = (-bitcast<f32>(r10i.z)) * -0.5 + bitcast<f32>(r10i.y);
    r10i.w = bitcast<i32>(t210);
    // 387: mad r11.x, -r10.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t211 = (-bitcast<f32>(r10i.z)) * -0.5 + 1.0;
    r11i.x = bitcast<i32>(t211);
    // 388: div r10.w, r10.w, r11.x
    let t212 = bitcast<f32>(r10i.w) / bitcast<f32>(r11i.x);
    r10i.w = bitcast<i32>(t212);
    // 389: add r11.x, r10.w, l(2.00000003e-01)
    let t213 = bitcast<f32>(r10i.w) + 0.2;
    r11i.x = bitcast<i32>(t213);
    // 390: mul r11.x, r11.x, l(7.69230783e-01)
    let t214 = bitcast<f32>(r11i.x) * 0.7692308;
    r11i.x = bitcast<i32>(t214);
    // 391: mul r10.w, r10.w, l(7.69230783e-01)
    let t215 = bitcast<f32>(r10i.w) * 0.7692308;
    r10i.w = bitcast<i32>(t215);
    // 392: max r11.yzw, r2.xxyz, l(0.00000000e+00, 9.99999978e-03, 9.99999978e-03, 9.99999978e-03)
    let t216 = max(vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r11i.y = bitcast<i32>(t216.x);
    r11i.z = bitcast<i32>(t216.y);
    r11i.w = bitcast<i32>(t216.z);
    // 393: min r11.yzw, r11.yyzw, l(0.00000000e+00, 9.99000000e+02, 9.99000000e+02, 9.99000000e+02)
    let t217 = min(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(999.0, 999.0, 999.0));
    r11i.y = bitcast<i32>(t217.x);
    r11i.z = bitcast<i32>(t217.y);
    r11i.w = bitcast<i32>(t217.z);
    // 394: dp3 r12.x, r11.yzwy, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t218 = dot(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r12i.x = bitcast<i32>(t218);
    // 395: ge r12.y, r11.z, r11.w
    r12i.y = select(i32(0i), i32(-1i), bitcast<f32>(r11i.z) >= bitcast<f32>(r11i.w));
    // 396: and r12.y, r12.y, l(1065353216)
    r12i.y = r12i.y & 1065353216i;
    // 397: add r12.zw, -r11.wwwz, r11.zzzw
    let t219 = (-vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.z))) + vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r12i.z = bitcast<i32>(t219.x);
    r12.w = t219.y;
    // 398: mad r13.xy, r12.y, r12.zwzz, r11.wzww
    let t220 = vec2<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) * vec2<f32>(bitcast<f32>(r12i.z), r12.w) + vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.z));
    r13i.x = bitcast<i32>(t220.x);
    r13i.y = bitcast<i32>(t220.y);
    // 399: ge r12.y, r11.y, r13.x
    r12i.y = select(i32(0i), i32(-1i), bitcast<f32>(r11i.y) >= bitcast<f32>(r13i.x));
    // 400: and r12.y, r12.y, l(1065353216)
    r12i.y = r12i.y & 1065353216i;
    // 401: mov r13.z, r11.y
    r13i.z = r11i.y;
    // 402: add r14.xyz, -r13.xyzx, r13.zyxz
    let t221 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.y), bitcast<f32>(r13i.x));
    r14.x = t221.x;
    r14.y = t221.y;
    r14.z = t221.z;
    // 403: mad r12.yzw, r12.y, r14.xxyz, r13.xxyz
    let t222 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) * r14.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.y = bitcast<i32>(t222.x);
    r12i.z = bitcast<i32>(t222.y);
    r12.w = t222.z;
    // 404: min r12.z, r12.z, r12.w
    let t223 = min(bitcast<f32>(r12i.z), r12.w);
    r12i.z = bitcast<i32>(t223);
    // 405: add r12.z, -r12.z, r12.y
    let t224 = (-bitcast<f32>(r12i.z)) + bitcast<f32>(r12i.y);
    r12i.z = bitcast<i32>(t224);
    // 406: add r12.y, r12.y, l(1.00000001e-10)
    let t225 = bitcast<f32>(r12i.y) + 1.0e-10;
    r12i.y = bitcast<i32>(t225);
    // 407: div r12.y, r12.z, r12.y
    let t226 = bitcast<f32>(r12i.z) / bitcast<f32>(r12i.y);
    r12i.y = bitcast<i32>(t226);
    // 408: mad r12.x, r12.x, l(-3.00000012e-01), l(3.00000012e-01)
    let t227 = bitcast<f32>(r12i.x) * -0.3 + 0.3;
    r12i.x = bitcast<i32>(t227);
    // 409: max r0.z, r0.z, r2.w
    let t228 = max(bitcast<f32>(r0i.z), r2.w);
    r0i.z = bitcast<i32>(t228);
    // 410: max r12.x, r0.z, r12.x
    let t229 = max(bitcast<f32>(r0i.z), bitcast<f32>(r12i.x));
    r12i.x = bitcast<i32>(t229);
    // 411: mul r11.yzw, r11.yyzw, r12.x
    let t230 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r11i.y = bitcast<i32>(t230.x);
    r11i.z = bitcast<i32>(t230.y);
    r11i.w = bitcast<i32>(t230.z);
    // 412: mad r12.x, r12.y, l(2.50000000e-01), l(1.00000000e+00)
    let t231 = bitcast<f32>(r12i.y) * 0.25 + 1.0;
    r12i.x = bitcast<i32>(t231);
    // 413: mul r11.yzw, r11.yyzw, r12.x
    let t232 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r11i.y = bitcast<i32>(t232.x);
    r11i.z = bitcast<i32>(t232.y);
    r11i.w = bitcast<i32>(t232.z);
    // 414: log r12.xzw, r11.yyzw
    let t233 = log2(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r12i.x = bitcast<i32>(t233.x);
    r12i.z = bitcast<i32>(t233.y);
    r12.w = t233.z;
    // 415: mul r13.xyz, r12.xzwx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t234 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13i.x = bitcast<i32>(t234.x);
    r13i.y = bitcast<i32>(t234.y);
    r13i.z = bitcast<i32>(t234.z);
    // 416: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t235 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t235.x);
    r13i.y = bitcast<i32>(t235.y);
    r13i.z = bitcast<i32>(t235.z);
    // 417: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t236 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r13i.x = bitcast<i32>(t236.x);
    r13i.y = bitcast<i32>(t236.y);
    r13i.z = bitcast<i32>(t236.z);
    // 418: mov_sat r11.yzw, r11.yyzw
    let t237 = saturate(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r11i.y = bitcast<i32>(t237.x);
    r11i.z = bitcast<i32>(t237.y);
    r11i.w = bitcast<i32>(t237.z);
    // 419: add r13.xyz, r13.xyzx, r11.yzwy
    let t238 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r13i.x = bitcast<i32>(t238.x);
    r13i.y = bitcast<i32>(t238.y);
    r13i.z = bitcast<i32>(t238.z);
    // 420: dp3 r13.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r13.w = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 421: mad r9.y, r9.y, l(6.99999988e-01), l(3.00000012e-01)
    let t239 = bitcast<f32>(r9i.y) * 0.7 + 0.3;
    r9i.y = bitcast<i32>(t239);
    // 422: mad r13.w, r13.w, l(8.00000012e-01), l(2.00000003e-01)
    r13.w = r13.w * 0.8 + 0.2;
    // 423: mul r9.y, r9.y, r13.w
    let t240 = bitcast<f32>(r9i.y) * r13.w;
    r9i.y = bitcast<i32>(t240);
    // 424: min r14.xy, r9.y, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t241 = min(vec2<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.y)), vec2<f32>(1.0, 10.0));
    r14.x = t241.x;
    r14.y = t241.y;
    // 425: sample_indexable(texture2d) r9.y, r11.x, t4.xyzw, s5
    let t242 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)), 0.0).y;
    r9i.y = bitcast<i32>(t242);
    // 426: mad_sat r9.y, r9.y, l(1.20000005e+00), l(-3.00000012e-01)
    let t243 = saturate(bitcast<f32>(r9i.y) * 1.2 + -0.3);
    r9i.y = bitcast<i32>(t243);
    // 427: sample_indexable(texture2d) r10.w, r10.w, t4.xzwy, s5
    let t244 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)), 0.0).y;
    r10i.w = bitcast<i32>(t244);
    // 428: mov_sat r10.w, r10.w
    let t245 = saturate(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t245);
    // 429: add r11.x, -r14.x, l(1.00000000e+00)
    let t246 = (-r14.x) + 1.0;
    r11i.x = bitcast<i32>(t246);
    // 430: max r11.x, r10.x, r11.x
    let t247 = max(bitcast<f32>(r10i.x), bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t247);
    // 431: add r10.w, -r9.y, r10.w
    let t248 = (-bitcast<f32>(r9i.y)) + bitcast<f32>(r10i.w);
    r10i.w = bitcast<i32>(t248);
    // 432: mad r9.y, r11.x, r10.w, r9.y
    let t249 = bitcast<f32>(r11i.x) * bitcast<f32>(r10i.w) + bitcast<f32>(r9i.y);
    r9i.y = bitcast<i32>(t249);
    // 433: mul r15.xyz, r5.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t250 = r5.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r15.x = t250.x;
    r15.y = t250.y;
    r15.z = t250.z;
    // 434: dp3 r10.w, r15.xyzx, r1.xyzx
    let t251 = dot(r15.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r10i.w = bitcast<i32>(t251);
    // 435: add r14.zw, r0.w, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t252 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r14.z = t252.x;
    r14.w = t252.y;
    // 436: add_sat r11.x, r14.z, r14.z
    let t253 = saturate(r14.z + r14.z);
    r11i.x = bitcast<i32>(t253);
    // 437: add r13.w, -r4.x, l(1.00000000e+00)
    r13.w = (-r4.x) + 1.0;
    // 438: mov_sat r14.z, r13.w
    r14.z = saturate(r13.w);
    // 439: mad r1.w, v6.y, r1.w, l(1.00000000e+00)
    r1.w = v6.y * r1.w + 1.0;
    // 440: mul_sat r1.w, r1.w, l(5.00000000e-01)
    r1.w = saturate(r1.w * 0.5);
    // 441: add r15.x, -r10.x, l(1.00000000e+00)
    r15.x = (-bitcast<f32>(r10i.x)) + 1.0;
    // 442: max r1.w, r1.w, r15.x
    r1.w = max(r1.w, r15.x);
    // 443: mul r1.w, r9.y, r1.w
    r1.w = bitcast<f32>(r9i.y) * r1.w;
    // 444: add r9.y, r10.w, l(6.00000024e-01)
    let t254 = bitcast<f32>(r10i.w) + 0.6;
    r9i.y = bitcast<i32>(t254);
    // 445: mad_sat r9.y, r9.y, l(-4.16666651e+00), l(5.00000000e+00)
    let t255 = saturate(bitcast<f32>(r9i.y) * -4.1666665 + 5.0);
    r9i.y = bitcast<i32>(t255);
    // 446: mul r1.w, r1.w, r9.y
    r1.w = r1.w * bitcast<f32>(r9i.y);
    // 447: mul r1.w, r11.x, r1.w
    r1.w = bitcast<f32>(r11i.x) * r1.w;
    // 448: mul r1.w, r14.z, r1.w
    r1.w = r14.z * r1.w;
    // 449: mul r1.w, r1.w, r6.w
    r1.w = r1.w * bitcast<f32>(r6i.w);
    // 450: mad r15.xyzw, r14.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r15 = r14.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 451: add r6.w, r14.y, l(-1.00000000e+00)
    let t256 = r14.y + -1.0;
    r6i.w = bitcast<i32>(t256);
    // 452: mul r6.w, r6.w, l(1.11111112e-01)
    let t257 = bitcast<f32>(r6i.w) * 0.11111111;
    r6i.w = bitcast<i32>(t257);
    // 453: max r6.w, r6.w, l(0.00000000e+00)
    let t258 = max(bitcast<f32>(r6i.w), 0.0);
    r6i.w = bitcast<i32>(t258);
    // 454: add r16.xyz, -r15.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t259 = (-r15.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r16.x = t259.x;
    r16.y = t259.y;
    r16.z = t259.z;
    // 455: mad r15.xyz, r6.w, r16.xyzx, r15.xyzx
    let t260 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r16.xyz + r15.xyz;
    r15.x = t260.x;
    r15.y = t260.y;
    r15.z = t260.z;
    // 456: add r15.xyz, r7.y, r15.xyzx
    let t261 = vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + r15.xyz;
    r15.x = t261.x;
    r15.y = t261.y;
    r15.z = t261.z;
    // 457: mad r16.xyz, v10.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r5.xyzx
    let t262 = v10.xyz * vec3<f32>(0.25, 0.25, 0.25) + r5.xyz;
    r16.x = t262.x;
    r16.y = t262.y;
    r16.z = t262.z;
    // 458: dp3 r6.w, r16.xyzx, r16.xyzx
    let t263 = dot(r16.xyz, r16.xyz);
    r6i.w = bitcast<i32>(t263);
    // 459: max r6.w, r6.w, l(1.17549435e-38)
    let t264 = max(bitcast<f32>(r6i.w), 1.1754944e-38);
    r6i.w = bitcast<i32>(t264);
    // 460: rsq r6.w, r6.w
    let t265 = inverseSqrt(bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t265);
    // 461: mul r16.xyz, r6.w, r16.xyzx
    let t266 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r16.xyz;
    r16.x = t266.x;
    r16.y = t266.y;
    r16.z = t266.z;
    // 462: dp3 r6.w, r3.xyzx, r16.xyzx
    let t267 = dot(r3.xyz, r16.xyz);
    r6i.w = bitcast<i32>(t267);
    // 463: add r6.w, r6.w, l(3.00000000e+00)
    let t268 = bitcast<f32>(r6i.w) + 3.0;
    r6i.w = bitcast<i32>(t268);
    // 464: mul_sat r6.w, r6.w, l(2.50000000e-01)
    let t269 = saturate(bitcast<f32>(r6i.w) * 0.25);
    r6i.w = bitcast<i32>(t269);
    // 465: mad r16.xyz, r13.xyzx, r6.w, -r15.xyzx
    let t270 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + (-r15.xyz);
    r16.x = t270.x;
    r16.y = t270.y;
    r16.z = t270.z;
    // 466: mad r16.xyz, r14.x, r16.xyzx, r15.xyzx
    let t271 = r14.xxx * r16.xyz + r15.xyz;
    r16.x = t271.x;
    r16.y = t271.y;
    r16.z = t271.z;
    // 467: max r6.w, r7.x, l(0.00000000e+00)
    let t272 = max(bitcast<f32>(r7i.x), 0.0);
    r6i.w = bitcast<i32>(t272);
    // 468: max r6.w, r7.w, r6.w
    let t273 = max(r7.w, bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t273);
    // 469: max r6.w, r7.w, r6.w
    let t274 = max(r7.w, bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t274);
    // 470: add r7.x, r6.w, r9.z
    let t275 = bitcast<f32>(r6i.w) + bitcast<f32>(r9i.z);
    r7i.x = bitcast<i32>(t275);
    // 471: min r7.x, r7.x, l(1.00000000e+00)
    let t276 = min(bitcast<f32>(r7i.x), 1.0);
    r7i.x = bitcast<i32>(t276);
    // 472: dp3 r7.y, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t277 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t277);
    // 473: add r9.y, -r7.x, l(1.00000000e+00)
    let t278 = (-bitcast<f32>(r7i.x)) + 1.0;
    r9i.y = bitcast<i32>(t278);
    // 474: min r10.w, r2.w, r9.y
    let t279 = min(r2.w, bitcast<f32>(r9i.y));
    r10i.w = bitcast<i32>(t279);
    // 475: add r7.y, r7.y, l(-2.50000000e-01)
    let t280 = bitcast<f32>(r7i.y) + -0.25;
    r7i.y = bitcast<i32>(t280);
    // 476: add_sat r7.y, r7.y, r7.y
    let t281 = saturate(bitcast<f32>(r7i.y) + bitcast<f32>(r7i.y));
    r7i.y = bitcast<i32>(t281);
    // 477: mul r7.y, r7.y, r10.w
    let t282 = bitcast<f32>(r7i.y) * bitcast<f32>(r10i.w);
    r7i.y = bitcast<i32>(t282);
    // 478: mul r7.y, r8.x, r7.y
    let t283 = r8.x * bitcast<f32>(r7i.y);
    r7i.y = bitcast<i32>(t283);
    // 479: mad r7.y, r7.y, l(5.00000000e-01), l(1.00000000e+00)
    let t284 = bitcast<f32>(r7i.y) * 0.5 + 1.0;
    r7i.y = bitcast<i32>(t284);
    // 480: mul_sat r17.xyz, r7.y, r16.xyzx
    let t285 = saturate(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * r16.xyz);
    r17.x = t285.x;
    r17.y = t285.y;
    r17.z = t285.z;
    // 481: mad r18.xyz, r17.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t286 = r17.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r18.x = t286.x;
    r18.y = t286.y;
    r18.z = t286.z;
    // 482: dp3 r7.y, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t287 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t287);
    // 483: add r19.xyz, -r18.xyzx, r7.y
    let t288 = (-r18.xyz) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y));
    r19.x = t288.x;
    r19.y = t288.y;
    r19.z = t288.z;
    // 484: mad r18.xyz, r19.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r18.xyzx
    let t289 = r19.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r18.xyz;
    r18.x = t289.x;
    r18.y = t289.y;
    r18.z = t289.z;
    // 485: mad r19.xyz, r17.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t290 = r17.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r19.x = t290.x;
    r19.y = t290.y;
    r19.z = t290.z;
    // 486: dp3 r7.y, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t291 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t291);
    // 487: add r20.xyz, -r19.xyzx, r7.y
    let t292 = (-r19.xyz) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y));
    r20.x = t292.x;
    r20.y = t292.y;
    r20.z = t292.z;
    // 488: mad r19.xyz, r20.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r19.xyzx
    let t293 = r20.xyz * vec3<f32>(0.3, 0.3, 0.3) + r19.xyz;
    r19.x = t293.x;
    r19.y = t293.y;
    r19.z = t293.z;
    // 489: add r19.xyz, -r18.xyzx, r19.xyzx
    let t294 = (-r18.xyz) + r19.xyz;
    r19.x = t294.x;
    r19.y = t294.y;
    r19.z = t294.z;
    // 490: mad r18.xyz, r10.x, r19.xyzx, r18.xyzx
    let t295 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.x), bitcast<f32>(r10i.x)) * r19.xyz + r18.xyz;
    r18.x = t295.x;
    r18.y = t295.y;
    r18.z = t295.z;
    // 491: mad r19.xyz, r4.x, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t296 = r4.xxx * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r19.x = t296.x;
    r19.y = t296.y;
    r19.z = t296.z;
    // 492: mov_sat r19.x, r19.x
    r19.x = saturate(r19.x);
    // 493: mad r7.y, r19.x, l(5.00000000e-01), l(5.00000000e-01)
    let t297 = r19.x * 0.5 + 0.5;
    r7i.y = bitcast<i32>(t297);
    // 494: mul r8.yzw, r7.y, r8.yyzw
    let t298 = vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.y = bitcast<i32>(t298.x);
    r8i.z = bitcast<i32>(t298.y);
    r8i.w = bitcast<i32>(t298.z);
    // 495: mad r10.xw, r2.w, l(2.00000003e-01, 0.00000000e+00, 0.00000000e+00, 1.20000005e-01), l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 9.80000019e-01)
    let t299 = r2.ww * vec2<f32>(0.2, 0.120000005) + vec2<f32>(1.0, 0.98);
    r10i.x = bitcast<i32>(t299.x);
    r10i.w = bitcast<i32>(t299.y);
    // 496: mul r20.xyz, r8.yzwy, r10.x
    let t300 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.x), bitcast<f32>(r10i.x));
    r20.x = t300.x;
    r20.y = t300.y;
    r20.z = t300.z;
    // 497: mul_sat r2.w, cb4[11].w, l(8.99999976e-01)
    r2.w = saturate(m.ext[11].w * 0.9);
    // 498: add r7.y, r2.w, l(5.00000000e-01)
    let t301 = r2.w + 0.5;
    r7i.y = bitcast<i32>(t301);
    // 499: min r7.y, r7.y, l(1.00000000e+00)
    let t302 = min(bitcast<f32>(r7i.y), 1.0);
    r7i.y = bitcast<i32>(t302);
    // 500: add r11.x, r0.z, l(-1.00000000e+00)
    let t303 = bitcast<f32>(r0i.z) + -1.0;
    r11i.x = bitcast<i32>(t303);
    // 501: add_sat r14.y, -r11.x, l(1.00000000e+00)
    r14.y = saturate((-bitcast<f32>(r11i.x)) + 1.0);
    // 502: and r16.w, v11.x, l(1065353216)
    r16i.w = select(0i, -1i, front) & 1065353216i;
    // 503: mul r1.w, r1.w, r16.w
    r1.w = r1.w * bitcast<f32>(r16i.w);
    // 504: mad r8.yzw, r8.yyzw, r10.x, r18.xxyz
    let t304 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.x), bitcast<f32>(r10i.x)) + r18.xyz;
    r8i.y = bitcast<i32>(t304.x);
    r8i.z = bitcast<i32>(t304.y);
    r8i.w = bitcast<i32>(t304.z);
    // 505: mul r8.yzw, r1.w, r8.yyzw
    let t305 = r1.www * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.y = bitcast<i32>(t305.x);
    r8i.z = bitcast<i32>(t305.y);
    r8i.w = bitcast<i32>(t305.z);
    // 506: mul r8.yzw, r7.y, r8.yyzw
    let t306 = vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.y = bitcast<i32>(t306.x);
    r8i.z = bitcast<i32>(t306.y);
    r8i.w = bitcast<i32>(t306.z);
    // 507: add r18.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t307 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r18.x = t307.x;
    r18.y = t307.y;
    r18.z = t307.z;
    // 508: dp3 r1.w, r18.xyzx, r18.xyzx
    r1.w = dot(r18.xyz, r18.xyz);
    // 509: sqrt r1.w, r1.w
    r1.w = sqrt(r1.w);
    // 510: mad r1.w, r1.w, l(-6.66666701e-02), l(1.00000000e+00)
    r1.w = r1.w * -0.06666667 + 1.0;
    // 511: max r1.w, r1.w, l(0.00000000e+00)
    r1.w = max(r1.w, 0.0);
    // 512: mul r8.yzw, r1.w, r8.yyzw
    let t308 = r1.www * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.y = bitcast<i32>(t308.x);
    r8i.z = bitcast<i32>(t308.y);
    r8i.w = bitcast<i32>(t308.z);
    // 513: max r1.w, r9.w, r14.y
    r1.w = max(bitcast<f32>(r9i.w), r14.y);
    // 514: mul r8.yzw, r1.w, r8.yyzw
    let t309 = r1.www * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.y = bitcast<i32>(t309.x);
    r8i.z = bitcast<i32>(t309.y);
    r8i.w = bitcast<i32>(t309.z);
    // 515: mul_sat r8.yzw, r8.yyzw, cb0[7].xxyz
    let t310 = saturate(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * ac_light_color().xyz);
    r8i.y = bitcast<i32>(t310.x);
    r8i.z = bitcast<i32>(t310.y);
    r8i.w = bitcast<i32>(t310.z);
    // 516: mul r18.xy, r2.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t311 = r2.ww * vec2<f32>(-0.6, 0.8);
    r18.x = t311.x;
    r18.y = t311.y;
    // 517: mad r7.y, r2.w, l(6.70000017e-01), l(3.30000013e-01)
    let t312 = r2.w * 0.67 + 0.33;
    r7i.y = bitcast<i32>(t312);
    // 518: add r10.x, -r3.w, l(1.00000000e+00)
    let t313 = (-r3.w) + 1.0;
    r10i.x = bitcast<i32>(t313);
    // 519: max r10.x, r10.x, l(9.99999975e-05)
    let t314 = max(bitcast<f32>(r10i.x), 0.0001);
    r10i.x = bitcast<i32>(t314);
    // 520: mul r14.y, r10.x, r10.x
    r14.y = bitcast<f32>(r10i.x) * bitcast<f32>(r10i.x);
    // 521: mul r10.x, r10.x, r14.y
    let t315 = bitcast<f32>(r10i.x) * r14.y;
    r10i.x = bitcast<i32>(t315);
    // 522: mul r10.x, r10.x, l(2.50000000e-01)
    let t316 = bitcast<f32>(r10i.x) * 0.25;
    r10i.x = bitcast<i32>(t316);
    // 523: add r21.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t317 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r21.x = t317.x;
    r21.y = t317.y;
    r21.z = t317.z;
    // 524: dp3 r14.y, r21.xyzx, r21.xyzx
    r14.y = dot(r21.xyz, r21.xyz);
    // 525: rsq r14.y, r14.y
    r14.y = inverseSqrt(r14.y);
    // 526: mul r21.xyz, r14.y, r21.xyzx
    let t318 = r14.yyy * r21.xyz;
    r21.x = t318.x;
    r21.y = t318.y;
    r21.z = t318.z;
    // 527: dp3 r14.y, r21.xyzx, r5.xyzx
    r14.y = dot(r21.xyz, r5.xyz);
    // 528: add r14.y, r14.y, l(1.00000000e+00)
    r14.y = r14.y + 1.0;
    // 529: mad_sat r21.y, r14.y, l(-5.00000000e-01), l(1.00000000e+00)
    r21.y = saturate(r14.y * -0.5 + 1.0);
    // 530: min r21.x, r10.x, l(1.00000000e+00)
    r21.x = min(bitcast<f32>(r10i.x), 1.0);
    // 531: movc r10.x, v11.x, l(1.00000000e+00), l(2.50000000e-01)
    r10i.x = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 532: mul r18.zw, r10.x, r21.xxxy
    let t319 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.x)) * r21.xy;
    r18.z = t319.x;
    r18.w = t319.y;
    // 533: mul r19.xw, r7.y, r18.zzzw
    let t320 = vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * r18.zw;
    r19.x = t320.x;
    r19.w = t320.y;
    // 534: mad r21.xy, r14.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t321 = r14.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r21.x = t321.x;
    r21.y = t321.y;
    // 535: add r0.w, r0.w, r15.w
    let t322 = bitcast<f32>(r0i.w) + r15.w;
    r0i.w = bitcast<i32>(t322);
    // 536: add r10.x, -r21.x, l(1.00000000e+00)
    let t323 = (-r21.x) + 1.0;
    r10i.x = bitcast<i32>(t323);
    // 537: mul r0.w, r0.w, r10.x
    let t324 = bitcast<f32>(r0i.w) * bitcast<f32>(r10i.x);
    r0i.w = bitcast<i32>(t324);
    // 538: add r10.x, r15.w, r15.w
    let t325 = r15.w + r15.w;
    r10i.x = bitcast<i32>(t325);
    // 539: div r0.w, r0.w, r10.x
    let t326 = bitcast<f32>(r0i.w) / bitcast<f32>(r10i.x);
    r0i.w = bitcast<i32>(t326);
    // 540: add_sat r0.w, r0.w, r21.x
    let t327 = saturate(bitcast<f32>(r0i.w) + r21.x);
    r0i.w = bitcast<i32>(t327);
    // 541: min r0.w, r14.x, r0.w
    let t328 = min(r14.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t328);
    // 542: add r21.xzw, -r15.xxyz, cb4[11].xxyz
    let t329 = (-r15.xyz) + m.ext[11].xyz;
    r21.x = t329.x;
    r21.z = t329.y;
    r21.w = t329.z;
    // 543: mad r21.xzw, r0.w, r21.xxzw, r15.xxyz
    let t330 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r21.xzw + r15.xyz;
    r21.x = t330.x;
    r21.z = t330.y;
    r21.w = t330.z;
    // 544: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t331 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(r2.x, bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t331);
    // 545: dp3 r10.x, r21.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t332 = dot(r21.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r10i.x = bitcast<i32>(t332);
    // 546: mad r14.y, r4.x, l(-5.00000000e-01), r18.x
    r14.y = r4.x * -0.5 + r18.x;
    // 547: add r0.w, r0.w, r14.y
    let t333 = bitcast<f32>(r0i.w) + r14.y;
    r0i.w = bitcast<i32>(t333);
    // 548: add r0.w, r0.w, l(3.00000012e-01)
    let t334 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t334);
    // 549: add r22.xyz, -r21.xzwx, r10.x
    let t335 = (-r21.xzw) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.x), bitcast<f32>(r10i.x));
    r22i.x = bitcast<i32>(t335.x);
    r22i.y = bitcast<i32>(t335.y);
    r22.z = t335.z;
    // 550: mad r21.xzw, r0.w, r22.xxyz, r21.xxzw
    let t336 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z) + r21.xzw;
    r21.x = t336.x;
    r21.z = t336.y;
    r21.w = t336.z;
    // 551: mov r5.w, l(1.00000000e+00)
    r5.w = 1.0;
    // 552: dp4 r22.x, cb2[25].xyzw, r5.xyzw
    let t337 = dot(ac_sh(0).xyzw, r5.xyzw);
    r22i.x = bitcast<i32>(t337);
    // 553: dp4 r22.y, cb2[26].xyzw, r5.xyzw
    let t338 = dot(ac_sh(1).xyzw, r5.xyzw);
    r22i.y = bitcast<i32>(t338);
    // 554: dp4 r22.z, cb2[27].xyzw, r5.xyzw
    r22.z = dot(ac_sh(2).xyzw, r5.xyzw);
    // 555: mul r23.xyzw, r5.yzzx, r5.xyzz
    r23 = r5.yzzx * r5.xyzz;
    // 556: dp4 r24.x, cb2[28].xyzw, r23.xyzw
    r24.x = dot(ac_sh(3).xyzw, r23.xyzw);
    // 557: dp4 r24.y, cb2[29].xyzw, r23.xyzw
    r24.y = dot(ac_sh(4).xyzw, r23.xyzw);
    // 558: dp4 r24.z, cb2[30].xyzw, r23.xyzw
    r24.z = dot(ac_sh(5).xyzw, r23.xyzw);
    // 559: mul r0.w, r5.y, r5.y
    let t339 = r5.y * r5.y;
    r0i.w = bitcast<i32>(t339);
    // 560: mad r0.w, r5.x, r5.x, -r0.w
    let t340 = r5.x * r5.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t340);
    // 561: mad r23.xyz, cb2[31].xyzx, r0.w, r24.xyzx
    let t341 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r24.xyz;
    r23.x = t341.x;
    r23.y = t341.y;
    r23.z = t341.z;
    // 562: add r22.xyz, r22.xyzx, r23.xyzx
    let t342 = vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z) + r23.xyz;
    r22i.x = bitcast<i32>(t342.x);
    r22i.y = bitcast<i32>(t342.y);
    r22.z = t342.z;
    // 563: max r22.xyz, r22.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t343 = max(vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z), vec3<f32>(0.0, 0.0, 0.0));
    r22i.x = bitcast<i32>(t343.x);
    r22i.y = bitcast<i32>(t343.y);
    r22.z = t343.z;
    // 564: dp3 r0.w, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t344 = dot(vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t344);
    // 565: add r23.xyz, -r22.xyzx, r0.w
    let t345 = (-vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z)) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r23.x = t345.x;
    r23.y = t345.y;
    r23.z = t345.z;
    // 566: mad_sat r22.xyz, r23.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r22.xyzx
    let t346 = saturate(r23.xyz * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z));
    r22i.x = bitcast<i32>(t346.x);
    r22i.y = bitcast<i32>(t346.y);
    r22.z = t346.z;
    // 567: max r0.w, r13.w, l(7.50000000e-01)
    let t347 = max(r13.w, 0.75);
    r0i.w = bitcast<i32>(t347);
    // 568: min r0.w, r0.w, l(1.00000000e+00)
    let t348 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t348);
    // 569: max r12.xzw, r12.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t349 = max(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w), vec3<f32>(0.0, 0.0, 0.0));
    r12i.x = bitcast<i32>(t349.x);
    r12i.z = bitcast<i32>(t349.y);
    r12.w = t349.z;
    // 570: min r12.xzw, r12.xxzw, l(9.90000000e+01, 0.00000000e+00, 9.90000000e+01, 9.90000000e+01)
    let t350 = min(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w), vec3<f32>(99.0, 99.0, 99.0));
    r12i.x = bitcast<i32>(t350.x);
    r12i.z = bitcast<i32>(t350.y);
    r12.w = t350.z;
    // 571: add r11.yzw, r11.yyzw, r12.xxzw
    let t351 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w);
    r11i.y = bitcast<i32>(t351.x);
    r11i.z = bitcast<i32>(t351.y);
    r11i.w = bitcast<i32>(t351.z);
    // 572: max r5.w, r11.z, r11.y
    r5.w = max(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y));
    // 573: max r5.w, r11.w, r5.w
    r5.w = max(bitcast<f32>(r11i.w), r5.w);
    // 574: min r5.w, r5.w, l(2.09999990e+00)
    r5.w = min(r5.w, 2.1);
    // 575: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 576: mad r5.w, r5.w, l(4.54545438e-01), l(5.00000000e-01)
    r5.w = r5.w * 0.45454544 + 0.5;
    // 577: max r5.w, r5.w, l(5.00000000e-01)
    r5.w = max(r5.w, 0.5);
    // 578: mad r11.yzw, r22.xxyz, r0.w, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t352 = vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r11i.y = bitcast<i32>(t352.x);
    r11i.z = bitcast<i32>(t352.y);
    r11i.w = bitcast<i32>(t352.z);
    // 579: mad r11.yzw, r5.w, r11.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t353 = r5.www * vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r11i.y = bitcast<i32>(t353.x);
    r11i.z = bitcast<i32>(t353.y);
    r11i.w = bitcast<i32>(t353.z);
    // 580: add r0.w, -r19.y, r19.z
    let t354 = (-r19.y) + r19.z;
    r0i.w = bitcast<i32>(t354);
    // 581: mad r12.xzw, r11.yyzw, r0.w, r19.y
    let t355 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r19.yyy;
    r12i.x = bitcast<i32>(t355.x);
    r12i.z = bitcast<i32>(t355.y);
    r12.w = t355.z;
    // 582: mul r22.xyz, r0.z, r2.xyzx
    let t356 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r22i.x = bitcast<i32>(t356.x);
    r22i.y = bitcast<i32>(t356.y);
    r22.z = t356.z;
    // 583: max r0.w, r22.y, r22.x
    let t357 = max(bitcast<f32>(r22i.y), bitcast<f32>(r22i.x));
    r0i.w = bitcast<i32>(t357);
    // 584: max r0.w, r22.z, r0.w
    let t358 = max(r22.z, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t358);
    // 585: mul r0.w, r0.w, r0.z
    let t359 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t359);
    // 586: max r0.w, r0.w, l(0.00000000e+00)
    let t360 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t360);
    // 587: min r0.w, r0.w, l(2.00000000e+00)
    let t361 = min(bitcast<f32>(r0i.w), 2.0);
    r0i.w = bitcast<i32>(t361);
    // 588: mad r21.xzw, r21.xxzw, l(8.00000012e-01, 0.00000000e+00, 8.00000012e-01, 8.00000012e-01), l(1.99999988e-01, 0.00000000e+00, 1.99999988e-01, 1.99999988e-01)
    let t362 = r21.xzw * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r21.x = t362.x;
    r21.z = t362.y;
    r21.w = t362.z;
    // 589: add r0.w, r0.w, l(-1.00000000e+00)
    let t363 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t363);
    // 590: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t364 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t364);
    // 591: add r22.xyz, r12.xzwx, -r21.xzwx
    let t365 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w) + (-r21.xzw);
    r22i.x = bitcast<i32>(t365.x);
    r22i.y = bitcast<i32>(t365.y);
    r22.z = t365.z;
    // 592: mad r21.xzw, r0.w, r22.xxyz, r21.xxzw
    let t366 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z) + r21.xzw;
    r21.x = t366.x;
    r21.z = t366.y;
    r21.w = t366.z;
    // 593: mad r18.xz, -r7.y, r18.zzwz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t367 = (-vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y))) * r18.zw + vec2<f32>(1.0, 1.0);
    r18.x = t367.x;
    r18.z = t367.y;
    // 594: mad r19.yz, r4.x, l(0.00000000e+00, -9.99999940e-02, -2.50000000e-01, 0.00000000e+00), l(0.00000000e+00, 5.00000000e-01, -2.50000000e-01, 0.00000000e+00)
    let t368 = r4.xx * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r19.y = t368.x;
    r19.z = t368.y;
    // 595: add r0.w, -r19.y, l(1.00000000e+00)
    let t369 = (-r19.y) + 1.0;
    r0i.w = bitcast<i32>(t369);
    // 596: mad r11.yzw, r11.yyzw, r0.w, r19.y
    let t370 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r19.yyy;
    r11i.y = bitcast<i32>(t370.x);
    r11i.z = bitcast<i32>(t370.y);
    r11i.w = bitcast<i32>(t370.z);
    // 597: dp3 r0.w, r11.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t371 = dot(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t371);
    // 598: add r22.xyz, -r11.yzwy, r0.w
    let t372 = (-vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r22i.x = bitcast<i32>(t372.x);
    r22i.y = bitcast<i32>(t372.y);
    r22.z = t372.z;
    // 599: mad_sat r11.yzw, r19.z, r22.xxyz, r11.yyzw
    let t373 = saturate(r19.zzz * vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z) + vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r11i.y = bitcast<i32>(t373.x);
    r11i.z = bitcast<i32>(t373.y);
    r11i.w = bitcast<i32>(t373.z);
    // 600: mul r0.w, r14.x, r7.x
    let t374 = r14.x * bitcast<f32>(r7i.x);
    r0i.w = bitcast<i32>(t374);
    // 601: mul r0.w, r2.w, r0.w
    let t375 = r2.w * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t375);
    // 602: mul r4.x, r0.w, l(7.50000000e-01)
    r4.x = bitcast<f32>(r0i.w) * 0.75;
    // 603: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t376 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t376);
    // 604: add r5.w, r9.x, r9.y
    r5.w = bitcast<f32>(r9i.x) + bitcast<f32>(r9i.y);
    // 605: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 606: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 607: mad r5.w, r18.y, r5.w, l(1.00000000e+00)
    r5.w = r18.y * r5.w + 1.0;
    // 608: mad r7.x, r7.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t377 = r7.w * -0.7 + 1.0;
    r7i.x = bitcast<i32>(t377);
    // 609: min r5.w, r5.w, r7.x
    r5.w = min(r5.w, bitcast<f32>(r7i.x));
    // 610: mul r5.w, r14.x, r5.w
    r5.w = r14.x * r5.w;
    // 611: add r7.xyw, -r21.xzxw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t378 = (-r21.xzw) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t378.x);
    r7i.y = bitcast<i32>(t378.y);
    r7.w = t378.z;
    // 612: mad r7.xyw, r5.w, r7.xyxw, r21.xzxw
    let t379 = r5.www * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.w) + r21.xzw;
    r7i.x = bitcast<i32>(t379.x);
    r7i.y = bitcast<i32>(t379.y);
    r7.w = t379.z;
    // 613: mov_sat r12.xyzw, r12.xyzw
    let t380 = saturate(vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w));
    r12i.x = bitcast<i32>(t380.x);
    r12i.y = bitcast<i32>(t380.y);
    r12i.z = bitcast<i32>(t380.z);
    r12.w = t380.w;
    // 614: mov_sat r22.xyz, r16.xyzx
    let t381 = saturate(r16.xyz);
    r22i.x = bitcast<i32>(t381.x);
    r22i.y = bitcast<i32>(t381.y);
    r22.z = t381.z;
    // 615: add r16.xyz, r16.xyzx, -r22.xyzx
    let t382 = r16.xyz + (-vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z));
    r16.x = t382.x;
    r16.y = t382.y;
    r16.z = t382.z;
    // 616: mad r16.xyz, r9.w, r16.xyzx, r22.xyzx
    let t383 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * r16.xyz + vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z);
    r16.x = t383.x;
    r16.y = t383.y;
    r16.z = t383.z;
    // 617: max r5.w, r13.y, r13.x
    r5.w = max(bitcast<f32>(r13i.y), bitcast<f32>(r13i.x));
    // 618: max r5.w, r13.z, r5.w
    r5.w = max(bitcast<f32>(r13i.z), r5.w);
    // 619: min r9.yw, r5.w, l(0.00000000e+00, 1.00000000e+01, 0.00000000e+00, 7.00000000e+00)
    let t384 = min(r5.ww, vec2<f32>(10.0, 7.0));
    r9i.y = bitcast<i32>(t384.x);
    r9i.w = bitcast<i32>(t384.y);
    // 620: mad r13.xyz, r12.xzwx, r21.y, r16.xyzx
    let t385 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w) * r21.yyy + r16.xyz;
    r13i.x = bitcast<i32>(t385.x);
    r13i.y = bitcast<i32>(t385.y);
    r13i.z = bitcast<i32>(t385.z);
    // 621: dp3 r5.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 622: add r9.y, r9.y, l(-1.00000000e+00)
    let t386 = bitcast<f32>(r9i.y) + -1.0;
    r9i.y = bitcast<i32>(t386);
    // 623: add r16.xyz, -r13.xyzx, r5.w
    let t387 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + r5.www;
    r16.x = t387.x;
    r16.y = t387.y;
    r16.z = t387.z;
    // 624: mad r16.xyz, -r9.y, r16.xyzx, r13.xyzx
    let t388 = (-vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.y), bitcast<f32>(r9i.y))) * r16.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r16.x = t388.x;
    r16.y = t388.y;
    r16.z = t388.z;
    // 625: mov_sat r0.z, r0.z
    let t389 = saturate(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t389);
    // 626: dp3 r5.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 627: add r22.xyz, -r17.xyzx, r5.w
    let t390 = (-r17.xyz) + r5.www;
    r22i.x = bitcast<i32>(t390.x);
    r22i.y = bitcast<i32>(t390.y);
    r22.z = t390.z;
    // 628: mad r22.xyz, r0.z, r22.xyzx, r17.xyzx
    let t391 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z) + r17.xyz;
    r22i.x = bitcast<i32>(t391.x);
    r22i.y = bitcast<i32>(t391.y);
    r22.z = t391.z;
    // 629: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t392 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(r2.x, bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t392);
    // 630: add r5.w, r12.y, r9.w
    r5.w = bitcast<f32>(r12i.y) + bitcast<f32>(r9i.w);
    // 631: add r0.z, r0.z, r5.w
    let t393 = bitcast<f32>(r0i.z) + r5.w;
    r0i.z = bitcast<i32>(t393);
    // 632: add r0.z, r0.z, l(-8.00000012e-01)
    let t394 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t394);
    // 633: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t395 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t395);
    // 634: max r0.z, r0.z, l(3.30000013e-01)
    let t396 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t396);
    // 635: min r0.z, r0.z, l(1.00000000e+00)
    let t397 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t397);
    // 636: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r2.x = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    // 637: add r12.xzw, r12.xxzw, r22.xxyz
    let t398 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w) + vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z);
    r12i.x = bitcast<i32>(t398.x);
    r12i.z = bitcast<i32>(t398.y);
    r12.w = t398.z;
    // 638: mul_sat r12.xzw, r0.z, r12.xxzw
    let t399 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w));
    r12i.x = bitcast<i32>(t399.x);
    r12i.z = bitcast<i32>(t399.y);
    r12.w = t399.z;
    // 639: mul r0.z, r14.x, r12.y
    let t400 = r14.x * bitcast<f32>(r12i.y);
    r0i.z = bitcast<i32>(t400);
    // 640: mul_sat r0.z, r2.x, r0.z
    let t401 = saturate(r2.x * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t401);
    // 641: add r2.xyz, -r12.xzwx, r15.xyzx
    let t402 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.z), r12.w)) + r15.xyz;
    r2.x = t402.x;
    r2i.y = bitcast<i32>(t402.y);
    r2i.z = bitcast<i32>(t402.z);
    // 642: mad r12.xyw, r0.z, r2.yzyx, r12.zwzx
    let t403 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), r2.x) + vec3<f32>(bitcast<f32>(r12i.z), r12.w, bitcast<f32>(r12i.x));
    r12i.x = bitcast<i32>(t403.x);
    r12i.y = bitcast<i32>(t403.y);
    r12.w = t403.z;
    // 643: ge r0.z, r12.x, r12.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r12i.x) >= bitcast<f32>(r12i.y));
    // 644: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 645: mov r22.xy, r12.yxyy
    let t404 = r12i.yx;
    r22i.x = t404.x;
    r22i.y = t404.y;
    // 646: mov r22.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t405 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r22.z = bitcast<f32>(t405.x);
    r22i.w = t405.y;
    // 647: add r23.xy, r12.xyxx, -r22.xyxx
    let t406 = vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)) + (-vec2<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y)));
    r23.x = t406.x;
    r23.y = t406.y;
    // 648: mov r23.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t407 = vec2<f32>(1.0, -1.0);
    r23.z = t407.x;
    r23.w = t407.y;
    // 649: mad r22.xyzw, r0.z, r23.xyzw, r22.xyzw
    let t408 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r23.xyzw + vec4<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z, bitcast<f32>(r22i.w));
    r22i.x = bitcast<i32>(t408.x);
    r22i.y = bitcast<i32>(t408.y);
    r22.z = t408.z;
    r22i.w = bitcast<i32>(t408.w);
    // 650: ge r0.z, r12.w, r22.x
    r0i.z = select(i32(0i), i32(-1i), r12.w >= bitcast<f32>(r22i.x));
    // 651: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 652: mov r12.xyz, r22.xywx
    let t409 = r22i.xyw;
    r12i.x = t409.x;
    r12i.y = t409.y;
    r12i.z = t409.z;
    // 653: mov r22.xyw, r12.wywx
    let t410 = vec3<i32>(bitcast<i32>(r12.w), r12i.y, r12i.x);
    r22i.x = t410.x;
    r22i.y = t410.y;
    r22i.w = t410.z;
    // 654: add r22.xyzw, -r12.xyzw, r22.xyzw
    let t411 = (-vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w)) + vec4<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z, bitcast<f32>(r22i.w));
    r22i.x = bitcast<i32>(t411.x);
    r22i.y = bitcast<i32>(t411.y);
    r22.z = t411.z;
    r22i.w = bitcast<i32>(t411.w);
    // 655: mad r12.xyzw, r0.z, r22.xyzw, r12.xyzw
    let t412 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.y), r22.z, bitcast<f32>(r22i.w)) + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
    r12i.x = bitcast<i32>(t412.x);
    r12i.y = bitcast<i32>(t412.y);
    r12i.z = bitcast<i32>(t412.z);
    r12.w = t412.w;
    // 656: min r0.z, r12.y, r12.w
    let t413 = min(bitcast<f32>(r12i.y), r12.w);
    r0i.z = bitcast<i32>(t413);
    // 657: add r0.z, -r0.z, r12.x
    let t414 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r12i.x);
    r0i.z = bitcast<i32>(t414);
    // 658: add r2.x, -r12.y, r12.w
    r2.x = (-bitcast<f32>(r12i.y)) + r12.w;
    // 659: mad r2.y, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t415 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.y = bitcast<i32>(t415);
    // 660: div r2.x, r2.x, r2.y
    r2.x = r2.x / bitcast<f32>(r2i.y);
    // 661: add r2.x, r2.x, r12.z
    r2.x = r2.x + bitcast<f32>(r12i.z);
    // 662: add r2.y, r12.x, l(1.00000001e-10)
    let t416 = bitcast<f32>(r12i.x) + 1.0e-10;
    r2i.y = bitcast<i32>(t416);
    // 663: div r0.z, r0.z, r2.y
    let t417 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.y);
    r0i.z = bitcast<i32>(t417);
    // 664: ge r2.y, r13.y, r13.z
    r2i.y = select(i32(0i), i32(-1i), bitcast<f32>(r13i.y) >= bitcast<f32>(r13i.z));
    // 665: and r2.y, r2.y, l(1065353216)
    r2i.y = r2i.y & 1065353216i;
    // 666: add r2.z, -r13.z, r13.y
    let t418 = (-bitcast<f32>(r13i.z)) + bitcast<f32>(r13i.y);
    r2i.z = bitcast<i32>(t418);
    // 667: mad r2.y, r2.y, r2.z, r13.z
    let t419 = bitcast<f32>(r2i.y) * bitcast<f32>(r2i.z) + bitcast<f32>(r13i.z);
    r2i.y = bitcast<i32>(t419);
    // 668: ge r2.z, r13.x, r2.y
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r13i.x) >= bitcast<f32>(r2i.y));
    // 669: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 670: add r5.w, -r2.y, r13.x
    r5.w = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r13i.x);
    // 671: mad r2.y, r2.z, r5.w, r2.y
    let t420 = bitcast<f32>(r2i.z) * r5.w + bitcast<f32>(r2i.y);
    r2i.y = bitcast<i32>(t420);
    // 672: min r2.y, r12.x, r2.y
    let t421 = min(bitcast<f32>(r12i.x), bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t421);
    // 673: add r12.xyz, |r2.x|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t422 = abs(r2.xxx) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r12i.x = bitcast<i32>(t422.x);
    r12i.y = bitcast<i32>(t422.y);
    r12i.z = bitcast<i32>(t422.z);
    // 674: frc r12.xyz, r12.xyzx
    let t423 = fract(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r12i.x = bitcast<i32>(t423.x);
    r12i.y = bitcast<i32>(t423.y);
    r12i.z = bitcast<i32>(t423.z);
    // 675: mad r12.xyz, r12.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t424 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r12i.x = bitcast<i32>(t424.x);
    r12i.y = bitcast<i32>(t424.y);
    r12i.z = bitcast<i32>(t424.z);
    // 676: add_sat r12.xyz, |r12.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t425 = saturate(abs(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r12i.x = bitcast<i32>(t425.x);
    r12i.y = bitcast<i32>(t425.y);
    r12i.z = bitcast<i32>(t425.z);
    // 677: add r12.xyz, r12.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t426 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r12i.x = bitcast<i32>(t426.x);
    r12i.y = bitcast<i32>(t426.y);
    r12i.z = bitcast<i32>(t426.z);
    // 678: mad r12.xyz, r0.z, r12.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t427 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r12i.x = bitcast<i32>(t427.x);
    r12i.y = bitcast<i32>(t427.y);
    r12i.z = bitcast<i32>(t427.z);
    // 679: min r0.z, r6.w, l(1.00000000e+00)
    let t428 = min(bitcast<f32>(r6i.w), 1.0);
    r0i.z = bitcast<i32>(t428);
    // 680: mul r2.x, r11.x, l(5.00000000e-01)
    r2.x = bitcast<f32>(r11i.x) * 0.5;
    // 681: max r2.x, r2.x, l(0.00000000e+00)
    r2.x = max(r2.x, 0.0);
    // 682: min r2.x, r2.x, l(5.00000000e-01)
    r2.x = min(r2.x, 0.5);
    // 683: mad_sat r2.z, r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t429 = saturate(r14.w * -0.5 + 1.0);
    r2i.z = bitcast<i32>(t429);
    // 684: add r0.z, r0.z, -r2.z
    let t430 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r2i.z));
    r0i.z = bitcast<i32>(t430);
    // 685: mad_sat r0.z, r2.x, r0.z, r2.z
    let t431 = saturate(r2.x * bitcast<f32>(r0i.z) + bitcast<f32>(r2i.z));
    r0i.z = bitcast<i32>(t431);
    // 686: mov_sat r11.x, r11.x
    let t432 = saturate(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t432);
    // 687: mul r2.x, r9.z, r11.x
    r2.x = bitcast<f32>(r9i.z) * bitcast<f32>(r11i.x);
    // 688: max r0.z, r0.z, r2.x
    let t433 = max(bitcast<f32>(r0i.z), r2.x);
    r0i.z = bitcast<i32>(t433);
    // 689: mad r2.xyz, r2.y, r12.xyzx, -r16.xyzx
    let t434 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + (-r16.xyz);
    r2.x = t434.x;
    r2i.y = bitcast<i32>(t434.y);
    r2i.z = bitcast<i32>(t434.z);
    // 690: mad r2.xyz, r0.z, r2.xyzx, r16.xyzx
    let t435 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r16.xyz;
    r2.x = t435.x;
    r2i.y = bitcast<i32>(t435.y);
    r2i.z = bitcast<i32>(t435.z);
    // 691: mad r0.z, r10.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t436 = bitcast<f32>(r10i.z) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t436);
    // 692: add_sat r5.w, r10.y, l(2.00000003e-01)
    r5.w = saturate(bitcast<f32>(r10i.y) + 0.2);
    // 693: add r5.w, r0.z, r5.w
    r5.w = bitcast<f32>(r0i.z) + r5.w;
    // 694: mul r5.w, r5.w, l(-4.00000006e-01)
    r5.w = r5.w * -0.4;
    // 695: add r0.z, r0.z, r0.z
    let t437 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t437);
    // 696: div r0.z, r5.w, r0.z
    let t438 = r5.w / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t438);
    // 697: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t439 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t439);
    // 698: mul r0.z, r7.z, r0.z
    let t440 = bitcast<f32>(r7i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t440);
    // 699: mul r0.z, r16.w, r0.z
    let t441 = bitcast<f32>(r16i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t441);
    // 700: mul r0.z, r2.w, r0.z
    let t442 = r2.w * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t442);
    // 701: mul r0.z, r14.z, r0.z
    let t443 = r14.z * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t443);
    // 702: mul r2.w, r1.w, r0.z
    r2.w = r1.w * bitcast<f32>(r0i.z);
    // 703: mad r9.yzw, r15.xxyz, r19.x, r18.x
    let t444 = r15.xyz * r19.xxx + r18.xxx;
    r9i.y = bitcast<i32>(t444.x);
    r9i.z = bitcast<i32>(t444.y);
    r9i.w = bitcast<i32>(t444.z);
    // 704: mad r10.xyz, r21.xzwx, r19.w, r18.z
    let t445 = r21.xzw * r19.www + r18.zzz;
    r10i.x = bitcast<i32>(t445.x);
    r10i.y = bitcast<i32>(t445.y);
    r10i.z = bitcast<i32>(t445.z);
    // 705: mul r9.yzw, r9.yyzw, r10.xxyz
    let t446 = vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r9i.y = bitcast<i32>(t446.x);
    r9i.z = bitcast<i32>(t446.y);
    r9i.w = bitcast<i32>(t446.z);
    // 706: mad r10.xyz, r11.yzwy, r4.x, r0.w
    let t447 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * r4.xxx + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r10i.x = bitcast<i32>(t447.x);
    r10i.y = bitcast<i32>(t447.y);
    r10i.z = bitcast<i32>(t447.z);
    // 707: mul r9.yzw, r9.yyzw, r10.xxyz
    let t448 = vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r9i.y = bitcast<i32>(t448.x);
    r9i.z = bitcast<i32>(t448.y);
    r9i.w = bitcast<i32>(t448.z);
    // 708: mul r7.xyz, r7.xywx, r9.yzwy
    let t449 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.w) * vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r7i.x = bitcast<i32>(t449.x);
    r7i.y = bitcast<i32>(t449.y);
    r7i.z = bitcast<i32>(t449.z);
    // 709: mad r2.xyz, r7.xyzx, r2.xyzx, r20.xyzx
    let t450 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r20.xyz;
    r2.x = t450.x;
    r2i.y = bitcast<i32>(t450.y);
    r2i.z = bitcast<i32>(t450.z);
    // 710: lt r0.w, l(5.00000000e-01), r2.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < r2.w);
    // 711: mad r0.z, r0.z, r1.w, l(-5.00000000e-01)
    let t451 = bitcast<f32>(r0i.z) * r1.w + -0.5;
    r0i.z = bitcast<i32>(t451);
    // 712: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t452 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t452);
    // 713: add r7.xyz, -r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t453 = (-r17.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t453.x);
    r7i.y = bitcast<i32>(t453.y);
    r7i.z = bitcast<i32>(t453.z);
    // 714: mad r7.xyz, -r0.z, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t454 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t454.x);
    r7i.y = bitcast<i32>(t454.y);
    r7i.z = bitcast<i32>(t454.z);
    // 715: add r0.z, r2.w, r2.w
    let t455 = r2.w + r2.w;
    r0i.z = bitcast<i32>(t455);
    // 716: mul r9.yzw, r17.xxyz, r0.z
    let t456 = r17.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r9i.y = bitcast<i32>(t456.x);
    r9i.z = bitcast<i32>(t456.y);
    r9i.w = bitcast<i32>(t456.z);
    // 717: movc_sat r7.xyz, r0.w, r7.xyzx, r9.yzwy
    let t457 = saturate(select(vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), (r0i.www != vec3<i32>(0i))));
    r7i.x = bitcast<i32>(t457.x);
    r7i.y = bitcast<i32>(t457.y);
    r7i.z = bitcast<i32>(t457.z);
    // 718: mad r2.xyz, r6.xyzx, r2.xyzx, r7.xyzx
    let t458 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r2.x = t458.x;
    r2i.y = bitcast<i32>(t458.y);
    r2i.z = bitcast<i32>(t458.z);
    // 719: add r2.xyz, r2.xyzx, r8.yzwy
    let t459 = vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r2.x = t459.x;
    r2i.y = bitcast<i32>(t459.y);
    r2i.z = bitcast<i32>(t459.z);
    // 720: min r0.z, r9.x, l(1.00000000e+00)
    let t460 = min(bitcast<f32>(r9i.x), 1.0);
    r0i.z = bitcast<i32>(t460);
    // 721: max r0.z, r0.z, r10.w
    let t461 = max(bitcast<f32>(r0i.z), bitcast<f32>(r10i.w));
    r0i.z = bitcast<i32>(t461);
    // 722: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t462 = max(vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2.x = t462.x;
    r2i.y = bitcast<i32>(t462.y);
    r2i.z = bitcast<i32>(t462.z);
    // 723: min r2.xyz, r0.z, r2.xyzx
    let t463 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2.x = t463.x;
    r2i.y = bitcast<i32>(t463.y);
    r2i.z = bitcast<i32>(t463.z);
    // 724: mad r3.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t464 = r5.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t464.x;
    r3.y = t464.y;
    r3.z = t464.z;
    // 725: dp3 r0.z, r3.xyzx, r3.xyzx
    let t465 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t465);
    // 726: max r0.z, r0.z, l(1.17549435e-38)
    let t466 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t466);
    // 727: rsq r0.z, r0.z
    let t467 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t467);
    // 728: mul r3.xyz, r0.z, r3.xyzx
    let t468 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t468.x;
    r3.y = t468.y;
    r3.z = t468.z;
    // 729: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t469 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t469);
    // 730: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t470 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t470);
    // 731: add r3.xyz, r0.w, -cb0[7].xyzx
    let t471 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t471.x;
    r3.y = t471.y;
    r3.z = t471.z;
    // 732: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t472 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t472.x;
    r3.y = t472.y;
    r3.z = t472.z;
    // 733: mad r4.xyz, r4.yzwy, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t473 = r4.yzw * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t473.x;
    r4.y = t473.y;
    r4.z = t473.z;
    // 734: dp3 r0.w, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t474 = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t474);
    // 735: add r5.xyz, -r4.xyzx, r0.w
    let t475 = (-r4.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r5.x = t475.x;
    r5.y = t475.y;
    r5.z = t475.z;
    // 736: mad_sat r4.xyz, r5.xyzx, l(-2.00000000e+00, -2.00000000e+00, -2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t476 = saturate(r5.xyz * vec3<f32>(-2.0, -2.0, -2.0) + r4.xyz);
    r4.x = t476.x;
    r4.y = t476.y;
    r4.z = t476.z;
    // 737: dp3 r0.w, v10.xyzx, r1.xyzx
    let t477 = dot(v10.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t477);
    // 738: mul r1.xy, r0.xyxx, cb0[22].xyxx
    let t478 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.x = bitcast<i32>(t478.x);
    r1i.y = bitcast<i32>(t478.y);
    // 739: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 740: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t479 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t479);
    // 741: movc r0.x, r0.x, r0.y, r1.y
    r0i.x = select(r1i.y, r0i.y, (r0i.x != i32(0i)));
    // 742: mul r0.y, r1.x, l(2.50000000e-01)
    let t480 = bitcast<f32>(r1i.x) * 0.25;
    r0i.y = bitcast<i32>(t480);
    // 743: ge r1.x, r0.y, -r0.y
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 744: frc r0.y, |r0.y|
    let t481 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t481);
    // 745: movc r0.y, r1.x, r0.y, -r0.y
    let t482 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.x != i32(0i)));
    r0i.y = bitcast<i32>(t482);
    // 746: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t483 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t483.x);
    r0i.y = bitcast<i32>(t483.y);
    // 747: ge r1.x, r0.x, -r0.x
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 748: frc r0.x, |r0.x|
    let t484 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t484);
    // 749: movc r0.x, r1.x, r0.x, -r0.x
    let t485 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r1i.x != i32(0i)));
    r0i.x = bitcast<i32>(t485);
    // 750: mul r0.x, r0.x, l(4.00000000e+00)
    let t486 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t486);
    // 751: ftoi r0.xy, r0.xyxx
    let t487 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t487.x;
    r0i.y = t487.y;
    // 752: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 753: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 754: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t488 = 0.0625 * ac_hair_world_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t488);
    // 755: mul_sat r0.y, cb4[15].x, l(1.00001001e+00)
    let t489 = saturate(m.ext[15].x * 1.00001);
    r0i.y = bitcast<i32>(t489);
    // 756: ge r0.x, r0.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 757: and o0.w, r0.x, l(1065353216)
    let t490 = bitcast<f32>(r0i.x & 1065353216i);
    o0.w = t490;
    // 758: add_sat r0.y, r0.z, l(2.50000000e-01)
    let t491 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.y = bitcast<i32>(t491);
    // 759: mul r1.xyz, r3.xyzx, r0.y
    let t492 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r1i.x = bitcast<i32>(t492.x);
    r1i.y = bitcast<i32>(t492.y);
    r1i.z = bitcast<i32>(t492.z);
    // 760: mul r1.xyz, r4.xyzx, r1.xyzx
    let t493 = r4.xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t493.x);
    r1i.y = bitcast<i32>(t493.y);
    r1i.z = bitcast<i32>(t493.z);
    // 761: max r0.y, r3.w, r0.w
    let t494 = max(r3.w, bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t494);
    // 762: add r0.y, r0.y, l(5.00000000e-01)
    let t495 = bitcast<f32>(r0i.y) + 0.5;
    r0i.y = bitcast<i32>(t495);
    // 763: add_sat r0.y, -r0.y, l(1.00000000e+00)
    let t496 = saturate((-bitcast<f32>(r0i.y)) + 1.0);
    r0i.y = bitcast<i32>(t496);
    // 764: mul r0.y, r0.y, r8.x
    let t497 = bitcast<f32>(r0i.y) * r8.x;
    r0i.y = bitcast<i32>(t497);
    // 765: mad o0.xyz, r1.xyzx, r0.y, r2.xyzx
    let t498 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    o0.x = t498.x;
    o0.y = t498.y;
    o0.z = t498.z;
    // 766: discard_z r0.x
    if (r0i.x == 0i) { discard; }
    // 767: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_hair_world(i, front, ac_main_shadow(i));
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
