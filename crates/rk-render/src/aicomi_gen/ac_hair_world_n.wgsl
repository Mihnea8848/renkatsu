// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/hair, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_hair_world_n_icb = array<vec4<f32>, 19>(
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
fn ac_hair_world_n(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r8.y = t30.y;
    r8.z = t30.z;
    // 105: mad r7.xyz, r2.w, r8.xyzx, r7.xyzx
    let t31 = r2.www * r8.xyz + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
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
    r8.y = t34.y;
    r8.z = t34.z;
    // 110: mad r7.xyz, r2.w, r8.xyzx, r7.xyzx
    let t35 = r2.www * r8.xyz + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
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
    r8.y = t36.y;
    r8.z = t36.z;
    // 119: mad r8.xyz, r2.w, r8.xyzx, r7.xyzx
    let t37 = r2.www * r8.xyz + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r8.x = t37.x;
    r8.y = t37.y;
    r8.z = t37.z;
    // 120: ne r6.zw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[14].zzzy
    let t38 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(0.0, 0.0) != m.ext[14].zy);
    r6i.z = t38.x;
    r6i.w = t38.y;
    // 121: movc r7.xyz, r6.z, r8.xyzx, r7.xyzx
    let t39 = select(r7i.xyz, vec3<i32>(bitcast<i32>(r8.x), bitcast<i32>(r8.y), bitcast<i32>(r8.z)), (r6i.zzz != vec3<i32>(0i)));
    r7i.x = t39.x;
    r7i.y = t39.y;
    r7i.z = t39.z;
    // 122: mul r2.w, r6.x, cb4[2].w
    r2.w = bitcast<f32>(r6i.x) * m.ext[2].w;
    // 123: add r8.xyz, -r7.xyzx, cb4[2].xyzx
    let t40 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + m.ext[2].xyz;
    r8.x = t40.x;
    r8.y = t40.y;
    r8.z = t40.z;
    // 124: mad r8.xyz, r2.w, r8.xyzx, r7.xyzx
    let t41 = r2.www * r8.xyz + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r8.x = t41.x;
    r8.y = t41.y;
    r8.z = t41.z;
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
    // 133: mul r3.w, r6.x, l(9.99999978e-03)
    r3.w = bitcast<f32>(r6i.x) * 0.01;
    // 134: mul r10.x, r3.w, cb4[14].x
    let t46 = r3.w * m.ext[14].x;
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
    r11.z = bitcast<f32>(t55.y);
    // 154: mad r9.xy, v8.zwzz, r11.xyxx, r11.zwzz
    let t56 = v8.zw * vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) + vec2<f32>(r11.z, bitcast<f32>(r11i.w));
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
    let t59 = select(r7i.xyz, vec3<i32>(bitcast<i32>(r8.x), bitcast<i32>(r8.y), bitcast<i32>(r8.z)), (r6i.www != vec3<i32>(0i)));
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
    r8.y = t78.y;
    r8.z = t78.z;
    // 184: mad r8.xyz, r7.x, r8.xyzx, r1.xyzx
    let t79 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) * r8.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r8.x = t79.x;
    r8.y = t79.y;
    r8.z = t79.z;
    // 185: dp3 r0.w, r8.xyzx, r5.xyzx
    let t80 = dot(r8.xyz, r5.xyz);
    r0i.w = bitcast<i32>(t80);
    // 186: mov_sat r7.x, r0.w
    let t81 = saturate(bitcast<f32>(r0i.w));
    r7i.x = bitcast<i32>(t81);
    // 187: max r7.w, cb4[12].z, l(1.00000005e-03)
    r7.w = max(m.ext[12].z, 0.001);
    // 188: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 189: add r4.x, -r4.x, l(1.00000000e+00)
    r4.x = (-r4.x) + 1.0;
    // 190: mul r8.x, r7.w, r4.x
    r8.x = r7.w * r4.x;
    // 191: mul r8.y, r8.x, cb4[1].z
    r8.y = r8.x * m.ext[1].z;
    // 192: mov_sat r8.y, r8.y
    r8.y = saturate(r8.y);
    // 193: add r8.y, -r8.y, l(1.00000000e+00)
    r8.y = (-r8.y) + 1.0;
    // 194: mul r7.x, r7.x, r8.y
    let t82 = bitcast<f32>(r7i.x) * r8.y;
    r7i.x = bitcast<i32>(t82);
    // 195: mul r7.x, r7.x, l(9.52381015e-01)
    let t83 = bitcast<f32>(r7i.x) * 0.952381;
    r7i.x = bitcast<i32>(t83);
    // 196: sample_c_lz_indexable(texture2d) r8.z, v4.xyxx, t5.x, s0, v4.z
    r8.z = ac_shadow;
    // 197: add r8.w, -cb3[27].x, l(1.00000000e+00)
    let t84 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r8i.w = bitcast<i32>(t84);
    // 198: mad r8.z, r8.z, cb3[27].x, r8.w
    r8.z = r8.z * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r8i.w);
    // 199: ge r8.w, l(0.00000000e+00), v4.z
    r8i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 200: ge r9.x, v4.z, l(1.00000000e+00)
    r9i.x = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 201: or r8.w, r8.w, r9.x
    r8i.w = r8i.w | r9i.x;
    // 202: movc r8.z, r8.w, l(1.00000000e+00), r8.z
    r8.z = select(r8.z, 1.0, (r8i.w != i32(0i)));
    // 203: mul r8.z, r8.z, cb2[11].z
    r8.z = r8.z * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 204: sample_indexable(texture2d) r7.x, r7.x, t4.yxzw, s5
    let t85 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)), 0.0).y;
    r7i.x = bitcast<i32>(t85);
    // 205: div r0.xy, r0.xyxx, v1.w
    let t86 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t86.x);
    r0i.y = bitcast<i32>(t86.y);
    // 206: min r8.w, cb0[11].x, cb2[11].y
    let t87 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r8i.w = bitcast<i32>(t87);
    // 207: ftoi r8.w, r8.w
    r8i.w = i32(bitcast<f32>(r8i.w));
    // 208: add r9.xyz, v2.xyzx, -cb0[20].xyzx
    let t88 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r9i.x = bitcast<i32>(t88.x);
    r9i.y = bitcast<i32>(t88.y);
    r9i.z = bitcast<i32>(t88.z);
    // 209: dp3 r9.x, r9.xyzx, r9.xyzx
    let t89 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t89);
    // 210: mad_sat r9.x, r9.x, cb3[31].x, cb3[31].y
    let t90 = saturate(bitcast<f32>(r9i.x) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r9i.x = bitcast<i32>(t90);
    // 211: mov r9.yzw, l(0, 0, 0, 0)
    let t91 = vec3<i32>(0i, 0i, 0i);
    r9i.y = t91.x;
    r9i.z = t91.y;
    r9i.w = t91.z;
    // 212: mov r10.x, l(0)
    r10i.x = 0i;
    // 213: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 214: uge r10.y, r10.x, r8.w
        r10i.y = select(i32(0i), i32(-1i), bitcast<u32>(r10i.x) >= bitcast<u32>(r8i.w));
        // 215: breakp_nz r10.y
        if (r10i.y != 0i) { break; }
        // 216: ushr r10.y, r10.x, l(2)
        r10i.y = bitcast<i32>(bitcast<u32>(r10i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 217: and r10.z, r10.x, l(3)
        r10i.z = r10i.x & 3i;
        // 218: dp4 r10.y, cb2[r10.y + 12].xyzw, icb[r10.z + 0].xyzw
        let t92 = dot(ac_per_draw(r10i.y + 12).xyzw, ac_hair_world_n_icb[r10i.z + 0].xyzw);
        r10i.y = bitcast<i32>(t92);
        // 219: ftoi r10.y, r10.y
        r10i.y = i32(bitcast<f32>(r10i.y));
        // 220: mad r11.xyz, -v2.xyzx, cb1[r10.y + 0].w, cb1[r10.y + 0].xyzx
        let t93 = (-v2.xyz) * ac_add_light(i, r10i.y, 0).www + ac_add_light(i, r10i.y, 0).xyz;
        r11i.x = bitcast<i32>(t93.x);
        r11i.y = bitcast<i32>(t93.y);
        r11.z = t93.z;
        // 221: dp3 r10.z, r11.xyzx, r11.xyzx
        let t94 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z));
        r10i.z = bitcast<i32>(t94);
        // 222: max r10.z, r10.z, l(6.10351563e-05)
        let t95 = max(bitcast<f32>(r10i.z), 6.1035156e-5);
        r10i.z = bitcast<i32>(t95);
        // 223: rsq r10.w, r10.z
        let t96 = inverseSqrt(bitcast<f32>(r10i.z));
        r10i.w = bitcast<i32>(t96);
        // 224: mul r11.xyz, r10.w, r11.xyzx
        let t97 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
        r11i.x = bitcast<i32>(t97.x);
        r11i.y = bitcast<i32>(t97.y);
        r11.z = t97.z;
        // 225: rcp r10.w, r10.z
        let t98 = 1.0 / bitcast<f32>(r10i.z);
        r10i.w = bitcast<i32>(t98);
        // 226: mul r10.z, r10.z, cb1[r10.y + 512].x
        let t99 = bitcast<f32>(r10i.z) * ac_add_light(i, r10i.y, 512).x;
        r10i.z = bitcast<i32>(t99);
        // 227: mad r10.z, -r10.z, r10.z, l(1.00000000e+00)
        let t100 = (-bitcast<f32>(r10i.z)) * bitcast<f32>(r10i.z) + 1.0;
        r10i.z = bitcast<i32>(t100);
        // 228: max r10.z, r10.z, l(0.00000000e+00)
        let t101 = max(bitcast<f32>(r10i.z), 0.0);
        r10i.z = bitcast<i32>(t101);
        // 229: mul r10.z, r10.z, r10.z
        let t102 = bitcast<f32>(r10i.z) * bitcast<f32>(r10i.z);
        r10i.z = bitcast<i32>(t102);
        // 230: mul r10.z, r10.z, r10.w
        let t103 = bitcast<f32>(r10i.z) * bitcast<f32>(r10i.w);
        r10i.z = bitcast<i32>(t103);
        // 231: dp3 r10.w, cb1[r10.y + 768].xyzx, r11.xyzx
        let t104 = dot(ac_add_light(i, r10i.y, 768).xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z));
        r10i.w = bitcast<i32>(t104);
        // 232: mad_sat r10.w, r10.w, cb1[r10.y + 512].z, cb1[r10.y + 512].w
        let t105 = saturate(bitcast<f32>(r10i.w) * ac_add_light(i, r10i.y, 512).z + ac_add_light(i, r10i.y, 512).w);
        r10i.w = bitcast<i32>(t105);
        // 233: mul r10.w, r10.w, r10.w
        let t106 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t106);
        // 234: mul r10.z, r10.w, r10.z
        let t107 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z);
        r10i.z = bitcast<i32>(t107);
        // 235: ftoi r10.w, cb3[r10.y + 33].w
        r10i.w = i32(ac_add_shadow(r10i.y, 33).w);
        // 236: ige r11.w, r10.w, l(0)
        r11i.w = select(i32(0i), i32(-1i), r10i.w >= 0i);
        // 237: if_nz r11.w
        if (r11i.w != 0i) {
            // 238: ne r11.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r10.y + 33].z
            r11i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r10i.y, 33).z);
            // 239: if_nz r11.w
            if (r11i.w != 0i) {
                // 240: ge r12.xyz, |r11.zzyz|, |r11.xyxx|
                let t108 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(r11.z, r11.z, bitcast<f32>(r11i.y))) >= abs(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))));
                r12i.x = t108.x;
                r12i.y = t108.y;
                r12i.z = t108.z;
                // 241: and r11.w, r12.y, r12.x
                r11i.w = r12i.y & r12i.x;
                // 242: lt r12.xyw, -r11.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t109 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(r11.z, bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t109.x;
                r12i.y = t109.y;
                r12i.w = t109.z;
                // 243: movc r12.xy, r12.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t110 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r12i.x = t110.x;
                r12i.y = t110.y;
                // 244: and r12.w, r12.w, l(1065353216)
                r12i.w = r12i.w & 1065353216i;
                // 245: movc r12.y, r12.z, r12.y, r12.w
                r12i.y = select(r12i.w, r12i.y, (r12i.z != i32(0i)));
                // 246: movc r11.w, r11.w, r12.x, r12.y
                r11i.w = select(r12i.y, r12i.x, (r11i.w != i32(0i)));
                // 247: round_z r12.x, cb3[r10.y + 33].w
                let t111 = trunc(ac_add_shadow(r10i.y, 33).w);
                r12i.x = bitcast<i32>(t111);
                // 248: add r11.w, r11.w, r12.x
                let t112 = bitcast<f32>(r11i.w) + bitcast<f32>(r12i.x);
                r11i.w = bitcast<i32>(t112);
                // 249: ftoi r10.w, r11.w
                r10i.w = i32(bitcast<f32>(r11i.w));
                // 250: endif
            }
            // 251: ishl r10.w, r10.w, l(2)
            r10i.w = r10i.w << (bitcast<u32>(2i) & u32(31u));
            // 252: mul r12.xyzw, v2.y, cb3[r10.w + 290].xyzw
            let t113 = v2.yyyy * ac_add_shadow(r10i.w, 290).xyzw;
            r12i.x = bitcast<i32>(t113.x);
            r12i.y = bitcast<i32>(t113.y);
            r12i.z = bitcast<i32>(t113.z);
            r12i.w = bitcast<i32>(t113.w);
            // 253: mad r12.xyzw, cb3[r10.w + 289].xyzw, v2.x, r12.xyzw
            let t114 = ac_add_shadow(r10i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t114.x);
            r12i.y = bitcast<i32>(t114.y);
            r12i.z = bitcast<i32>(t114.z);
            r12i.w = bitcast<i32>(t114.w);
            // 254: mad r12.xyzw, cb3[r10.w + 291].xyzw, v2.z, r12.xyzw
            let t115 = ac_add_shadow(r10i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t115.x);
            r12i.y = bitcast<i32>(t115.y);
            r12i.z = bitcast<i32>(t115.z);
            r12i.w = bitcast<i32>(t115.w);
            // 255: add r12.xyzw, r12.xyzw, cb3[r10.w + 292].xyzw
            let t116 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + ac_add_shadow(r10i.w, 292).xyzw;
            r12i.x = bitcast<i32>(t116.x);
            r12i.y = bitcast<i32>(t116.y);
            r12i.z = bitcast<i32>(t116.z);
            r12i.w = bitcast<i32>(t116.w);
            // 256: div r12.xyz, r12.xyzx, r12.w
            let t117 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) / vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t117.x);
            r12i.y = bitcast<i32>(t117.y);
            r12i.z = bitcast<i32>(t117.z);
            // 257: sample_c_lz_indexable(texture2d) r10.w, r12.xyxx, t6.x, s0, r12.z
            let t118 = 1.0;
            r10i.w = bitcast<i32>(t118);
            // 258: add r11.w, l(1.00000000e+00), -cb3[r10.y + 33].x
            let t119 = 1.0 + (-ac_add_shadow(r10i.y, 33).x);
            r11i.w = bitcast<i32>(t119);
            // 259: mad r10.w, r10.w, cb3[r10.y + 33].x, r11.w
            let t120 = bitcast<f32>(r10i.w) * ac_add_shadow(r10i.y, 33).x + bitcast<f32>(r11i.w);
            r10i.w = bitcast<i32>(t120);
            // 260: ge r11.w, l(0.00000000e+00), r12.z
            r11i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r12i.z));
            // 261: ge r12.x, r12.z, l(1.00000000e+00)
            r12i.x = select(i32(0i), i32(-1i), bitcast<f32>(r12i.z) >= 1.0);
            // 262: or r11.w, r11.w, r12.x
            r11i.w = r11i.w | r12i.x;
            // 263: movc r10.w, r11.w, l(1.00000000e+00), r10.w
            r10i.w = select(r10i.w, bitcast<i32>(1.0), (r11i.w != i32(0i)));
            // 264: else
        } else {
            // 265: mov r10.w, l(1.00000000e+00)
            r10i.w = bitcast<i32>(1.0);
            // 266: endif
        }
        // 267: add r11.w, -r10.w, l(1.00000000e+00)
        let t121 = (-bitcast<f32>(r10i.w)) + 1.0;
        r11i.w = bitcast<i32>(t121);
        // 268: mad r10.w, r9.x, r11.w, r10.w
        let t122 = bitcast<f32>(r9i.x) * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t122);
        // 269: and r11.w, cb2[10].x, cb1[r10.y + 1280].x
        r11i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r10i.y, 1280).x);
        // 270: mul r10.z, r10.w, r10.z
        let t123 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z);
        r10i.z = bitcast<i32>(t123);
        // 271: mul r10.yzw, r10.z, cb1[r10.y + 256].xxyz
        let t124 = vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * ac_add_light(i, r10i.y, 256).xyz;
        r10i.y = bitcast<i32>(t124.x);
        r10i.z = bitcast<i32>(t124.y);
        r10i.w = bitcast<i32>(t124.z);
        // 272: dp3_sat r11.x, r5.xyzx, r11.xyzx
        let t125 = saturate(dot(r5.xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z)));
        r11i.x = bitcast<i32>(t125);
        // 273: mad r10.yzw, r10.yyzw, r11.x, r9.yyzw
        let t126 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
        r10i.y = bitcast<i32>(t126.x);
        r10i.z = bitcast<i32>(t126.y);
        r10i.w = bitcast<i32>(t126.z);
        // 274: movc r9.yzw, r11.w, r10.yyzw, r9.yyzw
        let t127 = select(r9i.yzw, r10i.yzw, (r11i.www != vec3<i32>(0i)));
        r9i.y = t127.x;
        r9i.z = t127.y;
        r9i.w = t127.z;
        // 275: iadd r10.x, r10.x, l(1)
        r10i.x = r10i.x + 1i;
        // 276: endloop
    }
    // 277: mov r10.xyzw, l(0, 0, 0, 0)
    r10i = vec4<i32>(0i, 0i, 0i, 0i);
    // 278: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 279: uge r11.x, r10.w, r8.w
        r11i.x = select(i32(0i), i32(-1i), bitcast<u32>(r10i.w) >= bitcast<u32>(r8i.w));
        // 280: breakp_nz r11.x
        if (r11i.x != 0i) { break; }
        // 281: ushr r11.x, r10.w, l(2)
        r11i.x = bitcast<i32>(bitcast<u32>(r10i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 282: and r11.y, r10.w, l(3)
        r11i.y = r10i.w & 3i;
        // 283: dp4 r11.x, cb2[r11.x + 12].xyzw, icb[r11.y + 0].xyzw
        let t128 = dot(ac_per_draw(r11i.x + 12).xyzw, ac_hair_world_n_icb[r11i.y + 0].xyzw);
        r11i.x = bitcast<i32>(t128);
        // 284: ftoi r11.x, r11.x
        r11i.x = i32(bitcast<f32>(r11i.x));
        // 285: mad r11.yzw, -v2.xxyz, cb1[r11.x + 0].w, cb1[r11.x + 0].xxyz
        let t129 = (-v2.xyz) * ac_add_light(i, r11i.x, 0).www + ac_add_light(i, r11i.x, 0).xyz;
        r11i.y = bitcast<i32>(t129.x);
        r11.z = t129.y;
        r11i.w = bitcast<i32>(t129.z);
        // 286: dp3 r12.x, r11.yzwy, r11.yzwy
        let t130 = dot(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)));
        r12i.x = bitcast<i32>(t130);
        // 287: max r12.x, r12.x, l(6.10351563e-05)
        let t131 = max(bitcast<f32>(r12i.x), 6.1035156e-5);
        r12i.x = bitcast<i32>(t131);
        // 288: rsq r12.y, r12.x
        let t132 = inverseSqrt(bitcast<f32>(r12i.x));
        r12i.y = bitcast<i32>(t132);
        // 289: mul r11.yzw, r11.yyzw, r12.y
        let t133 = vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y));
        r11i.y = bitcast<i32>(t133.x);
        r11.z = t133.y;
        r11i.w = bitcast<i32>(t133.z);
        // 290: rcp r12.y, r12.x
        let t134 = 1.0 / bitcast<f32>(r12i.x);
        r12i.y = bitcast<i32>(t134);
        // 291: mul r12.x, r12.x, cb1[r11.x + 512].x
        let t135 = bitcast<f32>(r12i.x) * ac_add_light(i, r11i.x, 512).x;
        r12i.x = bitcast<i32>(t135);
        // 292: mad r12.x, -r12.x, r12.x, l(1.00000000e+00)
        let t136 = (-bitcast<f32>(r12i.x)) * bitcast<f32>(r12i.x) + 1.0;
        r12i.x = bitcast<i32>(t136);
        // 293: max r12.x, r12.x, l(0.00000000e+00)
        let t137 = max(bitcast<f32>(r12i.x), 0.0);
        r12i.x = bitcast<i32>(t137);
        // 294: mul r12.x, r12.x, r12.x
        let t138 = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.x);
        r12i.x = bitcast<i32>(t138);
        // 295: mul r12.x, r12.x, r12.y
        let t139 = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.y);
        r12i.x = bitcast<i32>(t139);
        // 296: dp3 r12.y, cb1[r11.x + 768].xyzx, r11.yzwy
        let t140 = dot(ac_add_light(i, r11i.x, 768).xyz, vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)));
        r12i.y = bitcast<i32>(t140);
        // 297: mad_sat r12.y, r12.y, cb1[r11.x + 512].z, cb1[r11.x + 512].w
        let t141 = saturate(bitcast<f32>(r12i.y) * ac_add_light(i, r11i.x, 512).z + ac_add_light(i, r11i.x, 512).w);
        r12i.y = bitcast<i32>(t141);
        // 298: mul r12.y, r12.y, r12.y
        let t142 = bitcast<f32>(r12i.y) * bitcast<f32>(r12i.y);
        r12i.y = bitcast<i32>(t142);
        // 299: mul r12.x, r12.y, r12.x
        let t143 = bitcast<f32>(r12i.y) * bitcast<f32>(r12i.x);
        r12i.x = bitcast<i32>(t143);
        // 300: ftoi r12.y, cb3[r11.x + 33].w
        r12i.y = i32(ac_add_shadow(r11i.x, 33).w);
        // 301: ige r12.z, r12.y, l(0)
        r12i.z = select(i32(0i), i32(-1i), r12i.y >= 0i);
        // 302: if_nz r12.z
        if (r12i.z != 0i) {
            // 303: ne r12.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r11.x + 33].z
            r12i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r11i.x, 33).z);
            // 304: if_nz r12.z
            if (r12i.z != 0i) {
                // 305: ge r13.xyz, |r11.wwzw|, |r11.yzyy|
                let t144 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), r11.z)) >= abs(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.y))));
                r13i.x = t144.x;
                r13i.y = t144.y;
                r13i.z = t144.z;
                // 306: and r12.z, r13.y, r13.x
                r12i.z = r13i.y & r13i.x;
                // 307: lt r13.xyw, -r11.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t145 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r11i.w), r11.z, bitcast<f32>(r11i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r13i.x = t145.x;
                r13i.y = t145.y;
                r13i.w = t145.z;
                // 308: movc r13.xy, r13.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t146 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r13i.xy != vec2<i32>(0i)));
                r13i.x = t146.x;
                r13i.y = t146.y;
                // 309: and r12.w, r13.w, l(1065353216)
                r12i.w = r13i.w & 1065353216i;
                // 310: movc r12.w, r13.z, r13.y, r12.w
                r12i.w = select(r12i.w, r13i.y, (r13i.z != i32(0i)));
                // 311: movc r12.z, r12.z, r13.x, r12.w
                r12i.z = select(r12i.w, r13i.x, (r12i.z != i32(0i)));
                // 312: round_z r12.w, cb3[r11.x + 33].w
                let t147 = trunc(ac_add_shadow(r11i.x, 33).w);
                r12i.w = bitcast<i32>(t147);
                // 313: add r12.z, r12.z, r12.w
                let t148 = bitcast<f32>(r12i.z) + bitcast<f32>(r12i.w);
                r12i.z = bitcast<i32>(t148);
                // 314: ftoi r12.y, r12.z
                r12i.y = i32(bitcast<f32>(r12i.z));
                // 315: endif
            }
            // 316: ishl r12.y, r12.y, l(2)
            r12i.y = r12i.y << (bitcast<u32>(2i) & u32(31u));
            // 317: mul r13.xyzw, v2.y, cb3[r12.y + 290].xyzw
            let t149 = v2.yyyy * ac_add_shadow(r12i.y, 290).xyzw;
            r13i.x = bitcast<i32>(t149.x);
            r13i.y = bitcast<i32>(t149.y);
            r13i.z = bitcast<i32>(t149.z);
            r13i.w = bitcast<i32>(t149.w);
            // 318: mad r13.xyzw, cb3[r12.y + 289].xyzw, v2.x, r13.xyzw
            let t150 = ac_add_shadow(r12i.y, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
            r13i.x = bitcast<i32>(t150.x);
            r13i.y = bitcast<i32>(t150.y);
            r13i.z = bitcast<i32>(t150.z);
            r13i.w = bitcast<i32>(t150.w);
            // 319: mad r13.xyzw, cb3[r12.y + 291].xyzw, v2.z, r13.xyzw
            let t151 = ac_add_shadow(r12i.y, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
            r13i.x = bitcast<i32>(t151.x);
            r13i.y = bitcast<i32>(t151.y);
            r13i.z = bitcast<i32>(t151.z);
            r13i.w = bitcast<i32>(t151.w);
            // 320: add r13.xyzw, r13.xyzw, cb3[r12.y + 292].xyzw
            let t152 = vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) + ac_add_shadow(r12i.y, 292).xyzw;
            r13i.x = bitcast<i32>(t152.x);
            r13i.y = bitcast<i32>(t152.y);
            r13i.z = bitcast<i32>(t152.z);
            r13i.w = bitcast<i32>(t152.w);
            // 321: div r12.yzw, r13.xxyz, r13.w
            let t153 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) / vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w));
            r12i.y = bitcast<i32>(t153.x);
            r12i.z = bitcast<i32>(t153.y);
            r12i.w = bitcast<i32>(t153.z);
            // 322: sample_c_lz_indexable(texture2d) r12.y, r12.yzyy, t6.x, s0, r12.w
            let t154 = 1.0;
            r12i.y = bitcast<i32>(t154);
            // 323: add r12.z, l(1.00000000e+00), -cb3[r11.x + 33].x
            let t155 = 1.0 + (-ac_add_shadow(r11i.x, 33).x);
            r12i.z = bitcast<i32>(t155);
            // 324: mad r12.y, r12.y, cb3[r11.x + 33].x, r12.z
            let t156 = bitcast<f32>(r12i.y) * ac_add_shadow(r11i.x, 33).x + bitcast<f32>(r12i.z);
            r12i.y = bitcast<i32>(t156);
            // 325: ge r12.z, l(0.00000000e+00), r12.w
            r12i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r12i.w));
            // 326: ge r12.w, r12.w, l(1.00000000e+00)
            r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r12i.w) >= 1.0);
            // 327: or r12.z, r12.w, r12.z
            r12i.z = r12i.w | r12i.z;
            // 328: movc r12.y, r12.z, l(1.00000000e+00), r12.y
            r12i.y = select(r12i.y, bitcast<i32>(1.0), (r12i.z != i32(0i)));
            // 329: else
        } else {
            // 330: mov r12.y, l(1.00000000e+00)
            r12i.y = bitcast<i32>(1.0);
            // 331: endif
        }
        // 332: add r12.z, -r12.y, l(1.00000000e+00)
        let t157 = (-bitcast<f32>(r12i.y)) + 1.0;
        r12i.z = bitcast<i32>(t157);
        // 333: mad r12.y, r9.x, r12.z, r12.y
        let t158 = bitcast<f32>(r9i.x) * bitcast<f32>(r12i.z) + bitcast<f32>(r12i.y);
        r12i.y = bitcast<i32>(t158);
        // 334: and r12.z, cb2[10].x, cb1[r11.x + 1280].x
        r12i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r11i.x, 1280).x);
        // 335: mul r12.x, r12.y, r12.x
        let t159 = bitcast<f32>(r12i.y) * bitcast<f32>(r12i.x);
        r12i.x = bitcast<i32>(t159);
        // 336: mul r12.xyw, r12.x, cb1[r11.x + 256].xyxz
        let t160 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * ac_add_light(i, r11i.x, 256).xyz;
        r12i.x = bitcast<i32>(t160.x);
        r12i.y = bitcast<i32>(t160.y);
        r12i.w = bitcast<i32>(t160.z);
        // 337: dp3 r11.x, r11.yzwy, r5.xyzx
        let t161 = dot(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)), r5.xyz);
        r11i.x = bitcast<i32>(t161);
        // 338: mad r11.x, r11.x, l(5.00000000e-01), l(5.00000000e-01)
        let t162 = bitcast<f32>(r11i.x) * 0.5 + 0.5;
        r11i.x = bitcast<i32>(t162);
        // 339: mad r11.xyz, r11.x, r12.xywx, r10.xyzx
        let t163 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.w)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r11i.x = bitcast<i32>(t163.x);
        r11i.y = bitcast<i32>(t163.y);
        r11.z = t163.z;
        // 340: movc r10.xyz, r12.z, r11.xyzx, r10.xyzx
        let t164 = select(r10i.xyz, vec3<i32>(r11i.x, r11i.y, bitcast<i32>(r11.z)), (r12i.zzz != vec3<i32>(0i)));
        r10i.x = t164.x;
        r10i.y = t164.y;
        r10i.z = t164.z;
        // 341: iadd r10.w, r10.w, l(1)
        r10i.w = r10i.w + 1i;
        // 342: endloop
    }
    // 343: add r10.xyz, -r9.yzwy, r10.xyzx
    let t165 = (-vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t165.x);
    r10i.y = bitcast<i32>(t165.y);
    r10i.z = bitcast<i32>(t165.z);
    // 344: mad r9.xyz, r10.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r9.yzwy
    let t166 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t166.x);
    r9i.y = bitcast<i32>(t166.y);
    r9i.z = bitcast<i32>(t166.z);
    // 345: log r10.xyz, r9.xyzx
    let t167 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r10i.x = bitcast<i32>(t167.x);
    r10i.y = bitcast<i32>(t167.y);
    r10i.z = bitcast<i32>(t167.z);
    // 346: mul r10.xyz, r10.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t168 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r10i.x = bitcast<i32>(t168.x);
    r10i.y = bitcast<i32>(t168.y);
    r10i.z = bitcast<i32>(t168.z);
    // 347: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t169 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t169.x);
    r10i.y = bitcast<i32>(t169.y);
    r10i.z = bitcast<i32>(t169.z);
    // 348: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t170 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t170.x);
    r10i.y = bitcast<i32>(t170.y);
    r10i.z = bitcast<i32>(t170.z);
    // 349: mov_sat r9.xyz, r9.xyzx
    let t171 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t171.x);
    r9i.y = bitcast<i32>(t171.y);
    r9i.z = bitcast<i32>(t171.z);
    // 350: add r9.xyz, r10.xyzx, r9.xyzx
    let t172 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t172.x);
    r9i.y = bitcast<i32>(t172.y);
    r9i.z = bitcast<i32>(t172.z);
    // 351: dp3 r8.w, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t173 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r8i.w = bitcast<i32>(t173);
    // 352: add r9.w, -r7.x, l(1.00000000e+00)
    let t174 = (-bitcast<f32>(r7i.x)) + 1.0;
    r9i.w = bitcast<i32>(t174);
    // 353: mad_sat r9.w, r8.z, r9.w, r8.w
    let t175 = saturate(r8.z * bitcast<f32>(r9i.w) + bitcast<f32>(r8i.w));
    r9i.w = bitcast<i32>(t175);
    // 354: add r10.xy, r9.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t176 = vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec2<f32>(-0.7, -0.3);
    r10i.x = bitcast<i32>(t176.x);
    r10i.y = bitcast<i32>(t176.y);
    // 355: mul_sat r10.xy, r10.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t177 = saturate(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r10i.x = bitcast<i32>(t177.x);
    r10i.y = bitcast<i32>(t177.y);
    // 356: mad r10.zw, r10.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t178 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r10i.z = bitcast<i32>(t178.x);
    r10i.w = bitcast<i32>(t178.y);
    // 357: mul r10.xy, r10.xyxx, r10.xyxx
    let t179 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y));
    r10i.x = bitcast<i32>(t179.x);
    r10i.y = bitcast<i32>(t179.y);
    // 358: mul r10.xy, r10.xyxx, r10.zwzz
    let t180 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t180.x);
    r10i.y = bitcast<i32>(t180.y);
    // 359: min r10.xy, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t181 = min(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)), vec2<f32>(1.0, 1.0));
    r10i.x = bitcast<i32>(t181.x);
    r10i.y = bitcast<i32>(t181.y);
    // 360: max r10.z, r7.x, r10.x
    let t182 = max(bitcast<f32>(r7i.x), bitcast<f32>(r10i.x));
    r10i.z = bitcast<i32>(t182);
    // 361: mad r11.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t183 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r11i.x = bitcast<i32>(t183.x);
    r11i.y = bitcast<i32>(t183.y);
    r11.z = t183.z;
    // 362: max r11.xyz, r11.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t184 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z), vec3<f32>(-0.15, -0.15, -0.15));
    r11i.x = bitcast<i32>(t184.x);
    r11i.y = bitcast<i32>(t184.y);
    r11.z = t184.z;
    // 363: min r11.xyz, r11.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t185 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z), vec3<f32>(0.15, 0.15, 0.15));
    r11i.x = bitcast<i32>(t185.x);
    r11i.y = bitcast<i32>(t185.y);
    r11.z = t185.z;
    // 364: add r11.xyz, r1.xyzx, r11.xyzx
    let t186 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r11i.x = bitcast<i32>(t186.x);
    r11i.y = bitcast<i32>(t186.y);
    r11.z = t186.z;
    // 365: dp3 r10.w, r11.xyzx, r11.xyzx
    let t187 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z));
    r10i.w = bitcast<i32>(t187);
    // 366: max r10.w, r10.w, l(1.17549435e-38)
    let t188 = max(bitcast<f32>(r10i.w), 1.1754944e-38);
    r10i.w = bitcast<i32>(t188);
    // 367: rsq r10.w, r10.w
    let t189 = inverseSqrt(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t189);
    // 368: mul r11.xyz, r10.w, r11.xyzx
    let t190 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r11i.x = bitcast<i32>(t190.x);
    r11i.y = bitcast<i32>(t190.y);
    r11.z = t190.z;
    // 369: dp3 r10.w, r5.xyzx, r11.xyzx
    let t191 = dot(r5.xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z));
    r10i.w = bitcast<i32>(t191);
    // 370: add r11.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t192 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r11i.x = bitcast<i32>(t192.x);
    r11i.y = bitcast<i32>(t192.y);
    r11.z = t192.z;
    r11i.w = bitcast<i32>(t192.w);
    // 371: dp3 r11.y, r11.yzwy, r11.yzwy
    let t193 = dot(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)));
    r11i.y = bitcast<i32>(t193);
    // 372: sqrt r11.y, r11.y
    let t194 = sqrt(bitcast<f32>(r11i.y));
    r11i.y = bitcast<i32>(t194);
    // 373: div_sat r11.x, r11.x, r11.y
    let t195 = saturate(bitcast<f32>(r11i.x) / bitcast<f32>(r11i.y));
    r11i.x = bitcast<i32>(t195);
    // 374: add r11.xy, r11.x, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t196 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) + vec2<f32>(-0.5000076, -0.7499962);
    r11i.x = bitcast<i32>(t196.x);
    r11i.y = bitcast<i32>(t196.y);
    // 375: mul r11.xy, r11.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t197 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r11i.x = bitcast<i32>(t197.x);
    r11i.y = bitcast<i32>(t197.y);
    // 376: mov_sat r11.x, r11.x
    let t198 = saturate(bitcast<f32>(r11i.x));
    r11i.x = bitcast<i32>(t198);
    // 377: mul r11.z, r11.x, l(5.00000000e-01)
    r11.z = bitcast<f32>(r11i.x) * 0.5;
    // 378: max r11.y, r11.y, l(0.00000000e+00)
    let t199 = max(bitcast<f32>(r11i.y), 0.0);
    r11i.y = bitcast<i32>(t199);
    // 379: mad r11.x, -r11.x, l(5.00000000e-01), l(1.00000000e+00)
    let t200 = (-bitcast<f32>(r11i.x)) * 0.5 + 1.0;
    r11i.x = bitcast<i32>(t200);
    // 380: mad r11.x, r11.y, r11.x, r11.z
    let t201 = bitcast<f32>(r11i.y) * bitcast<f32>(r11i.x) + r11.z;
    r11i.x = bitcast<i32>(t201);
    // 381: add r11.z, r11.x, l(5.49999997e-02)
    r11.z = bitcast<f32>(r11i.x) + 0.055;
    // 382: mul r11.yz, r11.xxzx, l(0.00000000e+00, 7.73993805e-02, 9.47867334e-01, 0.00000000e+00)
    let t202 = vec2<f32>(bitcast<f32>(r11i.x), r11.z) * vec2<f32>(0.07739938, 0.94786733);
    r11i.y = bitcast<i32>(t202.x);
    r11.z = t202.y;
    // 383: log r11.z, r11.z
    r11.z = log2(r11.z);
    // 384: mul r11.z, r11.z, l(2.40000010e+00)
    r11.z = r11.z * 2.4;
    // 385: exp r11.z, r11.z
    r11.z = exp2(r11.z);
    // 386: ge r11.x, l(4.04499993e-02), r11.x
    r11i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r11i.x));
    // 387: movc r11.x, r11.x, r11.y, r11.z
    r11i.x = select(bitcast<i32>(r11.z), r11i.y, (r11i.x != i32(0i)));
    // 388: mad r11.y, -r11.x, l(-5.00000000e-01), r10.w
    let t203 = (-bitcast<f32>(r11i.x)) * -0.5 + bitcast<f32>(r10i.w);
    r11i.y = bitcast<i32>(t203);
    // 389: mad r11.z, -r11.x, l(-5.00000000e-01), l(1.00000000e+00)
    r11.z = (-bitcast<f32>(r11i.x)) * -0.5 + 1.0;
    // 390: div r11.y, r11.y, r11.z
    let t204 = bitcast<f32>(r11i.y) / r11.z;
    r11i.y = bitcast<i32>(t204);
    // 391: add r11.z, r11.y, l(2.00000003e-01)
    r11.z = bitcast<f32>(r11i.y) + 0.2;
    // 392: mul r11.yz, r11.yyzy, l(0.00000000e+00, 7.69230783e-01, 7.69230783e-01, 0.00000000e+00)
    let t205 = vec2<f32>(bitcast<f32>(r11i.y), r11.z) * vec2<f32>(0.7692308, 0.7692308);
    r11i.y = bitcast<i32>(t205.x);
    r11.z = t205.y;
    // 393: max r12.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t206 = max(vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r12i.x = bitcast<i32>(t206.x);
    r12i.y = bitcast<i32>(t206.y);
    r12i.z = bitcast<i32>(t206.z);
    // 394: min r12.xyz, r12.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t207 = min(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r12i.x = bitcast<i32>(t207.x);
    r12i.y = bitcast<i32>(t207.y);
    r12i.z = bitcast<i32>(t207.z);
    // 395: dp3 r11.w, r12.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t208 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r11i.w = bitcast<i32>(t208);
    // 396: ge r12.w, r12.y, r12.z
    r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r12i.y) >= bitcast<f32>(r12i.z));
    // 397: and r12.w, r12.w, l(1065353216)
    r12i.w = r12i.w & 1065353216i;
    // 398: add r13.xy, -r12.zyzz, r12.yzyy
    let t209 = (-vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.y))) + vec2<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r13i.x = bitcast<i32>(t209.x);
    r13i.y = bitcast<i32>(t209.y);
    // 399: mad r13.xy, r12.w, r13.xyxx, r12.zyzz
    let t210 = vec2<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) + vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.y));
    r13i.x = bitcast<i32>(t210.x);
    r13i.y = bitcast<i32>(t210.y);
    // 400: ge r12.w, r12.x, r13.x
    r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r12i.x) >= bitcast<f32>(r13i.x));
    // 401: and r12.w, r12.w, l(1065353216)
    r12i.w = r12i.w & 1065353216i;
    // 402: mov r13.z, r12.x
    r13i.z = r12i.x;
    // 403: add r14.xyz, -r13.xyzx, r13.zyxz
    let t211 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.y), bitcast<f32>(r13i.x));
    r14.x = t211.x;
    r14.y = t211.y;
    r14.z = t211.z;
    // 404: mad r13.xyz, r12.w, r14.xyzx, r13.xyzx
    let t212 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * r14.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t212.x);
    r13i.y = bitcast<i32>(t212.y);
    r13i.z = bitcast<i32>(t212.z);
    // 405: min r12.w, r13.y, r13.z
    let t213 = min(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.w = bitcast<i32>(t213);
    // 406: add r12.w, -r12.w, r13.x
    let t214 = (-bitcast<f32>(r12i.w)) + bitcast<f32>(r13i.x);
    r12i.w = bitcast<i32>(t214);
    // 407: add r13.x, r13.x, l(1.00000001e-10)
    let t215 = bitcast<f32>(r13i.x) + 1.0e-10;
    r13i.x = bitcast<i32>(t215);
    // 408: div r12.w, r12.w, r13.x
    let t216 = bitcast<f32>(r12i.w) / bitcast<f32>(r13i.x);
    r12i.w = bitcast<i32>(t216);
    // 409: mad r11.w, r11.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t217 = bitcast<f32>(r11i.w) * -0.3 + 0.3;
    r11i.w = bitcast<i32>(t217);
    // 410: max r0.z, r0.z, r2.w
    let t218 = max(bitcast<f32>(r0i.z), r2.w);
    r0i.z = bitcast<i32>(t218);
    // 411: max r11.w, r0.z, r11.w
    let t219 = max(bitcast<f32>(r0i.z), bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t219);
    // 412: mul r12.xyz, r11.w, r12.xyzx
    let t220 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t220.x);
    r12i.y = bitcast<i32>(t220.y);
    r12i.z = bitcast<i32>(t220.z);
    // 413: mad r11.w, r12.w, l(2.50000000e-01), l(1.00000000e+00)
    let t221 = bitcast<f32>(r12i.w) * 0.25 + 1.0;
    r11i.w = bitcast<i32>(t221);
    // 414: mul r12.xyz, r11.w, r12.xyzx
    let t222 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t222.x);
    r12i.y = bitcast<i32>(t222.y);
    r12i.z = bitcast<i32>(t222.z);
    // 415: log r13.xyz, r12.xyzx
    let t223 = log2(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r13i.x = bitcast<i32>(t223.x);
    r13i.y = bitcast<i32>(t223.y);
    r13i.z = bitcast<i32>(t223.z);
    // 416: mul r14.xyz, r13.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t224 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r14.x = t224.x;
    r14.y = t224.y;
    r14.z = t224.z;
    // 417: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t225 = max(r14.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t225.x;
    r14.y = t225.y;
    r14.z = t225.z;
    // 418: min r14.xyz, r14.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t226 = min(r14.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r14.x = t226.x;
    r14.y = t226.y;
    r14.z = t226.z;
    // 419: mov_sat r12.xyzw, r12.xyzw
    let t227 = saturate(vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
    r12i.x = bitcast<i32>(t227.x);
    r12i.y = bitcast<i32>(t227.y);
    r12i.z = bitcast<i32>(t227.z);
    r12i.w = bitcast<i32>(t227.w);
    // 420: add r14.xyz, r14.xyzx, r12.xyzx
    let t228 = r14.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r14.x = t228.x;
    r14.y = t228.y;
    r14.z = t228.z;
    // 421: dp3 r11.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t229 = dot(r14.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t229);
    // 422: mad r9.w, r9.w, l(6.99999988e-01), l(3.00000012e-01)
    let t230 = bitcast<f32>(r9i.w) * 0.7 + 0.3;
    r9i.w = bitcast<i32>(t230);
    // 423: mad r11.w, r11.w, l(8.00000012e-01), l(2.00000003e-01)
    let t231 = bitcast<f32>(r11i.w) * 0.8 + 0.2;
    r11i.w = bitcast<i32>(t231);
    // 424: mul r9.w, r9.w, r11.w
    let t232 = bitcast<f32>(r9i.w) * bitcast<f32>(r11i.w);
    r9i.w = bitcast<i32>(t232);
    // 425: min r15.xy, r9.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t233 = min(vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)), vec2<f32>(1.0, 10.0));
    r15.x = t233.x;
    r15.y = t233.y;
    // 426: sample_indexable(texture2d) r9.w, r11.z, t4.xzwy, s5
    let t234 = textureSampleLevel(lamp_tex, ramp_samp, r11.zz, 0.0).y;
    r9i.w = bitcast<i32>(t234);
    // 427: mad_sat r9.w, r9.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t235 = saturate(bitcast<f32>(r9i.w) * 1.2 + -0.3);
    r9i.w = bitcast<i32>(t235);
    // 428: sample_indexable(texture2d) r11.y, r11.y, t4.xyzw, s5
    let t236 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)), 0.0).y;
    r11i.y = bitcast<i32>(t236);
    // 429: mov_sat r11.y, r11.y
    let t237 = saturate(bitcast<f32>(r11i.y));
    r11i.y = bitcast<i32>(t237);
    // 430: add r11.z, -r15.x, l(1.00000000e+00)
    r11.z = (-r15.x) + 1.0;
    // 431: max r11.z, r10.z, r11.z
    r11.z = max(bitcast<f32>(r10i.z), r11.z);
    // 432: add r11.y, -r9.w, r11.y
    let t238 = (-bitcast<f32>(r9i.w)) + bitcast<f32>(r11i.y);
    r11i.y = bitcast<i32>(t238);
    // 433: mad r9.w, r11.z, r11.y, r9.w
    let t239 = r11.z * bitcast<f32>(r11i.y) + bitcast<f32>(r9i.w);
    r9i.w = bitcast<i32>(t239);
    // 434: mul r11.yzw, r5.xxyz, l(0.00000000e+00, 1.00000000e+00, -1.10000002e+00, 1.00000000e+00)
    let t240 = r5.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r11i.y = bitcast<i32>(t240.x);
    r11.z = t240.y;
    r11i.w = bitcast<i32>(t240.z);
    // 435: dp3 r11.y, r11.yzwy, r1.xyzx
    let t241 = dot(vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r11i.y = bitcast<i32>(t241);
    // 436: add r11.zw, r0.w, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t242 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r11.z = t242.x;
    r11i.w = bitcast<i32>(t242.y);
    // 437: add_sat r11.z, r11.z, r11.z
    r11.z = saturate(r11.z + r11.z);
    // 438: mad_sat r4.x, -r4.x, r7.w, l(1.00000000e+00)
    r4.x = saturate((-r4.x) * r7.w + 1.0);
    // 439: mad r1.w, v6.y, r1.w, l(1.00000000e+00)
    r1.w = v6.y * r1.w + 1.0;
    // 440: mul_sat r1.w, r1.w, l(5.00000000e-01)
    r1.w = saturate(r1.w * 0.5);
    // 441: add r7.w, -r10.z, l(1.00000000e+00)
    r7.w = (-bitcast<f32>(r10i.z)) + 1.0;
    // 442: max r1.w, r1.w, r7.w
    r1.w = max(r1.w, r7.w);
    // 443: mul r1.w, r9.w, r1.w
    r1.w = bitcast<f32>(r9i.w) * r1.w;
    // 444: add r7.w, r11.y, l(6.00000024e-01)
    r7.w = bitcast<f32>(r11i.y) + 0.6;
    // 445: mad_sat r7.w, r7.w, l(-4.16666651e+00), l(5.00000000e+00)
    r7.w = saturate(r7.w * -4.1666665 + 5.0);
    // 446: mul r1.w, r1.w, r7.w
    r1.w = r1.w * r7.w;
    // 447: mul r1.w, r11.z, r1.w
    r1.w = r11.z * r1.w;
    // 448: mul r1.w, r4.x, r1.w
    r1.w = r4.x * r1.w;
    // 449: mul r1.w, r1.w, r6.w
    r1.w = r1.w * bitcast<f32>(r6i.w);
    // 450: mad r16.xyzw, r15.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r16 = r15.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 451: add r6.w, r15.y, l(-1.00000000e+00)
    let t243 = r15.y + -1.0;
    r6i.w = bitcast<i32>(t243);
    // 452: mul r6.w, r6.w, l(1.11111112e-01)
    let t244 = bitcast<f32>(r6i.w) * 0.11111111;
    r6i.w = bitcast<i32>(t244);
    // 453: max r6.w, r6.w, l(0.00000000e+00)
    let t245 = max(bitcast<f32>(r6i.w), 0.0);
    r6i.w = bitcast<i32>(t245);
    // 454: add r15.yzw, -r16.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t246 = (-r16.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r15.y = t246.x;
    r15.z = t246.y;
    r15.w = t246.z;
    // 455: mad r15.yzw, r6.w, r15.yyzw, r16.xxyz
    let t247 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r15.yzw + r16.xyz;
    r15.y = t247.x;
    r15.z = t247.y;
    r15.w = t247.z;
    // 456: add r15.yzw, r7.y, r15.yyzw
    let t248 = vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + r15.yzw;
    r15.y = t248.x;
    r15.z = t248.y;
    r15.w = t248.z;
    // 457: mad r16.xyz, v10.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r5.xyzx
    let t249 = v10.xyz * vec3<f32>(0.25, 0.25, 0.25) + r5.xyz;
    r16.x = t249.x;
    r16.y = t249.y;
    r16.z = t249.z;
    // 458: dp3 r6.w, r16.xyzx, r16.xyzx
    let t250 = dot(r16.xyz, r16.xyz);
    r6i.w = bitcast<i32>(t250);
    // 459: max r6.w, r6.w, l(1.17549435e-38)
    let t251 = max(bitcast<f32>(r6i.w), 1.1754944e-38);
    r6i.w = bitcast<i32>(t251);
    // 460: rsq r6.w, r6.w
    let t252 = inverseSqrt(bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t252);
    // 461: mul r16.xyz, r6.w, r16.xyzx
    let t253 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r16.xyz;
    r16.x = t253.x;
    r16.y = t253.y;
    r16.z = t253.z;
    // 462: dp3 r6.w, r3.xyzx, r16.xyzx
    let t254 = dot(r3.xyz, r16.xyz);
    r6i.w = bitcast<i32>(t254);
    // 463: add r6.w, r6.w, l(3.00000000e+00)
    let t255 = bitcast<f32>(r6i.w) + 3.0;
    r6i.w = bitcast<i32>(t255);
    // 464: mul_sat r6.w, r6.w, l(2.50000000e-01)
    let t256 = saturate(bitcast<f32>(r6i.w) * 0.25);
    r6i.w = bitcast<i32>(t256);
    // 465: mad r16.xyz, r14.xyzx, r6.w, -r15.yzwy
    let t257 = r14.xyz * vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + (-r15.yzw);
    r16.x = t257.x;
    r16.y = t257.y;
    r16.z = t257.z;
    // 466: mad r16.xyz, r15.x, r16.xyzx, r15.yzwy
    let t258 = r15.xxx * r16.xyz + r15.yzw;
    r16.x = t258.x;
    r16.y = t258.y;
    r16.z = t258.z;
    // 467: mad r6.w, r0.w, l(8.00000012e-01), r5.y
    let t259 = bitcast<f32>(r0i.w) * 0.8 + r5.y;
    r6i.w = bitcast<i32>(t259);
    // 468: mad_sat r6.w, r6.w, l(5.00000000e-01), l(3.00000012e-01)
    let t260 = saturate(bitcast<f32>(r6i.w) * 0.5 + 0.3);
    r6i.w = bitcast<i32>(t260);
    // 469: mul r6.w, r8.y, r6.w
    let t261 = r8.y * bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t261);
    // 470: mul_sat r7.y, r8.x, cb4[12].x
    let t262 = saturate(r8.x * m.ext[12].x);
    r7i.y = bitcast<i32>(t262);
    // 471: mul r7.x, r7.x, cb4[1].x
    let t263 = bitcast<f32>(r7i.x) * m.ext[1].x;
    r7i.x = bitcast<i32>(t263);
    // 472: sample_indexable(texture2d) r6.w, r6.w, t4.xywz, s5
    let t264 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), 0.0).z;
    r6i.w = bitcast<i32>(t264);
    // 473: mul r6.w, r6.w, cb4[1].y
    let t265 = bitcast<f32>(r6i.w) * m.ext[1].y;
    r6i.w = bitcast<i32>(t265);
    // 474: max r6.w, r6.w, r7.x
    let t266 = max(bitcast<f32>(r6i.w), bitcast<f32>(r7i.x));
    r6i.w = bitcast<i32>(t266);
    // 475: max r7.x, r8.x, l(0.00000000e+00)
    let t267 = max(r8.x, 0.0);
    r7i.x = bitcast<i32>(t267);
    // 476: mul_sat r7.x, r7.x, cb4[1].w
    let t268 = saturate(bitcast<f32>(r7i.x) * m.ext[1].w);
    r7i.x = bitcast<i32>(t268);
    // 477: max r6.w, r6.w, r7.x
    let t269 = max(bitcast<f32>(r6i.w), bitcast<f32>(r7i.x));
    r6i.w = bitcast<i32>(t269);
    // 478: max r6.w, r7.y, r6.w
    let t270 = max(bitcast<f32>(r7i.y), bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t270);
    // 479: add r7.x, r6.w, r10.x
    let t271 = bitcast<f32>(r6i.w) + bitcast<f32>(r10i.x);
    r7i.x = bitcast<i32>(t271);
    // 480: min r7.x, r7.x, l(1.00000000e+00)
    let t272 = min(bitcast<f32>(r7i.x), 1.0);
    r7i.x = bitcast<i32>(t272);
    // 481: dp3 r7.w, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 482: add r8.y, -r7.x, l(1.00000000e+00)
    r8.y = (-bitcast<f32>(r7i.x)) + 1.0;
    // 483: min r9.w, r2.w, r8.y
    let t273 = min(r2.w, r8.y);
    r9i.w = bitcast<i32>(t273);
    // 484: add r7.w, r7.w, l(-2.50000000e-01)
    r7.w = r7.w + -0.25;
    // 485: add_sat r7.w, r7.w, r7.w
    r7.w = saturate(r7.w + r7.w);
    // 486: mul r7.w, r7.w, r9.w
    r7.w = r7.w * bitcast<f32>(r9i.w);
    // 487: mul r7.w, r8.z, r7.w
    r7.w = r8.z * r7.w;
    // 488: mad r7.w, r7.w, l(5.00000000e-01), l(1.00000000e+00)
    r7.w = r7.w * 0.5 + 1.0;
    // 489: mul_sat r17.xyz, r7.w, r16.xyzx
    let t274 = saturate(r7.www * r16.xyz);
    r17.x = t274.x;
    r17.y = t274.y;
    r17.z = t274.z;
    // 490: mad r18.xyz, r17.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t275 = r17.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r18.x = t275.x;
    r18.y = t275.y;
    r18.z = t275.z;
    // 491: dp3 r7.w, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 492: add r19.xyz, -r18.xyzx, r7.w
    let t276 = (-r18.xyz) + r7.www;
    r19.x = t276.x;
    r19.y = t276.y;
    r19.z = t276.z;
    // 493: mad r18.xyz, r19.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r18.xyzx
    let t277 = r19.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r18.xyz;
    r18.x = t277.x;
    r18.y = t277.y;
    r18.z = t277.z;
    // 494: mad r19.xyz, r17.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t278 = r17.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r19.x = t278.x;
    r19.y = t278.y;
    r19.z = t278.z;
    // 495: dp3 r7.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 496: add r20.xyz, -r19.xyzx, r7.w
    let t279 = (-r19.xyz) + r7.www;
    r20.x = t279.x;
    r20.y = t279.y;
    r20.z = t279.z;
    // 497: mad r19.xyz, r20.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r19.xyzx
    let t280 = r20.xyz * vec3<f32>(0.3, 0.3, 0.3) + r19.xyz;
    r19.x = t280.x;
    r19.y = t280.y;
    r19.z = t280.z;
    // 498: add r19.xyz, -r18.xyzx, r19.xyzx
    let t281 = (-r18.xyz) + r19.xyz;
    r19.x = t281.x;
    r19.y = t281.y;
    r19.z = t281.z;
    // 499: mad r18.xyz, r10.z, r19.xyzx, r18.xyzx
    let t282 = vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * r19.xyz + r18.xyz;
    r18.x = t282.x;
    r18.y = t282.y;
    r18.z = t282.z;
    // 500: mad r19.xyz, r8.x, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t283 = r8.xxx * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r19.x = t283.x;
    r19.y = t283.y;
    r19.z = t283.z;
    // 501: mov_sat r19.x, r19.x
    r19.x = saturate(r19.x);
    // 502: mad r7.w, r19.x, l(5.00000000e-01), l(5.00000000e-01)
    r7.w = r19.x * 0.5 + 0.5;
    // 503: mul r9.xyz, r7.w, r9.xyzx
    let t284 = r7.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t284.x);
    r9i.y = bitcast<i32>(t284.y);
    r9i.z = bitcast<i32>(t284.z);
    // 504: mad r11.yz, r2.w, l(0.00000000e+00, 2.00000003e-01, 1.20000005e-01, 0.00000000e+00), l(0.00000000e+00, 1.00000000e+00, 9.80000019e-01, 0.00000000e+00)
    let t285 = r2.ww * vec2<f32>(0.2, 0.120000005) + vec2<f32>(1.0, 0.98);
    r11i.y = bitcast<i32>(t285.x);
    r11.z = t285.y;
    // 505: mul r20.xyz, r9.xyzx, r11.y
    let t286 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y));
    r20.x = t286.x;
    r20.y = t286.y;
    r20.z = t286.z;
    // 506: mul_sat r2.w, cb4[11].w, l(8.99999976e-01)
    r2.w = saturate(m.ext[11].w * 0.9);
    // 507: add r7.w, r2.w, l(5.00000000e-01)
    r7.w = r2.w + 0.5;
    // 508: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 509: add r9.w, r0.z, l(-1.00000000e+00)
    let t287 = bitcast<f32>(r0i.z) + -1.0;
    r9i.w = bitcast<i32>(t287);
    // 510: add_sat r10.z, -r9.w, l(1.00000000e+00)
    let t288 = saturate((-bitcast<f32>(r9i.w)) + 1.0);
    r10i.z = bitcast<i32>(t288);
    // 511: and r13.w, v11.x, l(1065353216)
    r13i.w = select(0i, -1i, front) & 1065353216i;
    // 512: mul r1.w, r1.w, r13.w
    r1.w = r1.w * bitcast<f32>(r13i.w);
    // 513: mad r9.xyz, r9.xyzx, r11.y, r18.xyzx
    let t289 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)) + r18.xyz;
    r9i.x = bitcast<i32>(t289.x);
    r9i.y = bitcast<i32>(t289.y);
    r9i.z = bitcast<i32>(t289.z);
    // 514: mul r9.xyz, r1.w, r9.xyzx
    let t290 = r1.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t290.x);
    r9i.y = bitcast<i32>(t290.y);
    r9i.z = bitcast<i32>(t290.z);
    // 515: mul r9.xyz, r7.w, r9.xyzx
    let t291 = r7.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t291.x);
    r9i.y = bitcast<i32>(t291.y);
    r9i.z = bitcast<i32>(t291.z);
    // 516: add r18.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t292 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r18.x = t292.x;
    r18.y = t292.y;
    r18.z = t292.z;
    // 517: dp3 r1.w, r18.xyzx, r18.xyzx
    r1.w = dot(r18.xyz, r18.xyz);
    // 518: sqrt r1.w, r1.w
    r1.w = sqrt(r1.w);
    // 519: mad r1.w, r1.w, l(-6.66666701e-02), l(1.00000000e+00)
    r1.w = r1.w * -0.06666667 + 1.0;
    // 520: max r1.w, r1.w, l(0.00000000e+00)
    r1.w = max(r1.w, 0.0);
    // 521: mul r9.xyz, r1.w, r9.xyzx
    let t293 = r1.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t293.x);
    r9i.y = bitcast<i32>(t293.y);
    r9i.z = bitcast<i32>(t293.z);
    // 522: max r1.w, r10.z, r10.y
    r1.w = max(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y));
    // 523: mul r9.xyz, r1.w, r9.xyzx
    let t294 = r1.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t294.x);
    r9i.y = bitcast<i32>(t294.y);
    r9i.z = bitcast<i32>(t294.z);
    // 524: mul_sat r9.xyz, r9.xyzx, cb0[7].xyzx
    let t295 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * ac_light_color().xyz);
    r9i.x = bitcast<i32>(t295.x);
    r9i.y = bitcast<i32>(t295.y);
    r9i.z = bitcast<i32>(t295.z);
    // 525: mul r18.xy, r2.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t296 = r2.ww * vec2<f32>(-0.6, 0.8);
    r18.x = t296.x;
    r18.y = t296.y;
    // 526: mad r7.w, r2.w, l(6.70000017e-01), l(3.30000013e-01)
    r7.w = r2.w * 0.67 + 0.33;
    // 527: add r10.z, -r3.w, l(1.00000000e+00)
    let t297 = (-r3.w) + 1.0;
    r10i.z = bitcast<i32>(t297);
    // 528: max r10.z, r10.z, l(9.99999975e-05)
    let t298 = max(bitcast<f32>(r10i.z), 0.0001);
    r10i.z = bitcast<i32>(t298);
    // 529: mul r11.y, r10.z, r10.z
    let t299 = bitcast<f32>(r10i.z) * bitcast<f32>(r10i.z);
    r11i.y = bitcast<i32>(t299);
    // 530: mul r10.z, r10.z, r11.y
    let t300 = bitcast<f32>(r10i.z) * bitcast<f32>(r11i.y);
    r10i.z = bitcast<i32>(t300);
    // 531: mul r10.z, r10.z, l(2.50000000e-01)
    let t301 = bitcast<f32>(r10i.z) * 0.25;
    r10i.z = bitcast<i32>(t301);
    // 532: add r21.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t302 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r21.x = t302.x;
    r21.y = t302.y;
    r21.z = t302.z;
    // 533: dp3 r11.y, r21.xyzx, r21.xyzx
    let t303 = dot(r21.xyz, r21.xyz);
    r11i.y = bitcast<i32>(t303);
    // 534: rsq r11.y, r11.y
    let t304 = inverseSqrt(bitcast<f32>(r11i.y));
    r11i.y = bitcast<i32>(t304);
    // 535: mul r21.xyz, r11.y, r21.xyzx
    let t305 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)) * r21.xyz;
    r21.x = t305.x;
    r21.y = t305.y;
    r21.z = t305.z;
    // 536: dp3 r11.y, r21.xyzx, r5.xyzx
    let t306 = dot(r21.xyz, r5.xyz);
    r11i.y = bitcast<i32>(t306);
    // 537: add r11.y, r11.y, l(1.00000000e+00)
    let t307 = bitcast<f32>(r11i.y) + 1.0;
    r11i.y = bitcast<i32>(t307);
    // 538: mad_sat r21.y, r11.y, l(-5.00000000e-01), l(1.00000000e+00)
    r21.y = saturate(bitcast<f32>(r11i.y) * -0.5 + 1.0);
    // 539: min r21.x, r10.z, l(1.00000000e+00)
    r21.x = min(bitcast<f32>(r10i.z), 1.0);
    // 540: movc r10.z, v11.x, l(1.00000000e+00), l(2.50000000e-01)
    r10i.z = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 541: mul r18.zw, r10.z, r21.xxxy
    let t308 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * r21.xy;
    r18.z = t308.x;
    r18.w = t308.y;
    // 542: mul r19.xw, r7.w, r18.zzzw
    let t309 = r7.ww * r18.zw;
    r19.x = t309.x;
    r19.w = t309.y;
    // 543: mad r21.xy, r15.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t310 = r15.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r21.x = t310.x;
    r21.y = t310.y;
    // 544: add r0.w, r0.w, r16.w
    let t311 = bitcast<f32>(r0i.w) + r16.w;
    r0i.w = bitcast<i32>(t311);
    // 545: add r10.z, -r21.x, l(1.00000000e+00)
    let t312 = (-r21.x) + 1.0;
    r10i.z = bitcast<i32>(t312);
    // 546: mul r0.w, r0.w, r10.z
    let t313 = bitcast<f32>(r0i.w) * bitcast<f32>(r10i.z);
    r0i.w = bitcast<i32>(t313);
    // 547: add r10.z, r16.w, r16.w
    let t314 = r16.w + r16.w;
    r10i.z = bitcast<i32>(t314);
    // 548: div r0.w, r0.w, r10.z
    let t315 = bitcast<f32>(r0i.w) / bitcast<f32>(r10i.z);
    r0i.w = bitcast<i32>(t315);
    // 549: add_sat r0.w, r0.w, r21.x
    let t316 = saturate(bitcast<f32>(r0i.w) + r21.x);
    r0i.w = bitcast<i32>(t316);
    // 550: min r0.w, r15.x, r0.w
    let t317 = min(r15.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t317);
    // 551: add r21.xzw, -r15.yyzw, cb4[11].xxyz
    let t318 = (-r15.yzw) + m.ext[11].xyz;
    r21.x = t318.x;
    r21.z = t318.y;
    r21.w = t318.z;
    // 552: mad r21.xzw, r0.w, r21.xxzw, r15.yyzw
    let t319 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r21.xzw + r15.yzw;
    r21.x = t319.x;
    r21.z = t319.y;
    r21.w = t319.z;
    // 553: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t320 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(r2.x, bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t320);
    // 554: dp3 r10.z, r21.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t321 = dot(r21.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r10i.z = bitcast<i32>(t321);
    // 555: mad r11.y, r8.x, l(-5.00000000e-01), r18.x
    let t322 = r8.x * -0.5 + r18.x;
    r11i.y = bitcast<i32>(t322);
    // 556: add r0.w, r0.w, r11.y
    let t323 = bitcast<f32>(r0i.w) + bitcast<f32>(r11i.y);
    r0i.w = bitcast<i32>(t323);
    // 557: add r0.w, r0.w, l(3.00000012e-01)
    let t324 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t324);
    // 558: add r22.xyz, -r21.xzwx, r10.z
    let t325 = (-r21.xzw) + vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z));
    r22.x = t325.x;
    r22.y = t325.y;
    r22.z = t325.z;
    // 559: mad r21.xzw, r0.w, r22.xxyz, r21.xxzw
    let t326 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r22.xyz + r21.xzw;
    r21.x = t326.x;
    r21.z = t326.y;
    r21.w = t326.z;
    // 560: mov r5.w, l(1.00000000e+00)
    r5.w = 1.0;
    // 561: dp4 r22.x, cb2[25].xyzw, r5.xyzw
    r22.x = dot(ac_sh(0).xyzw, r5.xyzw);
    // 562: dp4 r22.y, cb2[26].xyzw, r5.xyzw
    r22.y = dot(ac_sh(1).xyzw, r5.xyzw);
    // 563: dp4 r22.z, cb2[27].xyzw, r5.xyzw
    r22.z = dot(ac_sh(2).xyzw, r5.xyzw);
    // 564: mul r23.xyzw, r5.yzzx, r5.xyzz
    r23 = r5.yzzx * r5.xyzz;
    // 565: dp4 r24.x, cb2[28].xyzw, r23.xyzw
    r24.x = dot(ac_sh(3).xyzw, r23.xyzw);
    // 566: dp4 r24.y, cb2[29].xyzw, r23.xyzw
    r24.y = dot(ac_sh(4).xyzw, r23.xyzw);
    // 567: dp4 r24.z, cb2[30].xyzw, r23.xyzw
    r24.z = dot(ac_sh(5).xyzw, r23.xyzw);
    // 568: mul r0.w, r5.y, r5.y
    let t327 = r5.y * r5.y;
    r0i.w = bitcast<i32>(t327);
    // 569: mad r0.w, r5.x, r5.x, -r0.w
    let t328 = r5.x * r5.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t328);
    // 570: mad r23.xyz, cb2[31].xyzx, r0.w, r24.xyzx
    let t329 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r24.xyz;
    r23.x = t329.x;
    r23.y = t329.y;
    r23.z = t329.z;
    // 571: add r22.xyz, r22.xyzx, r23.xyzx
    let t330 = r22.xyz + r23.xyz;
    r22.x = t330.x;
    r22.y = t330.y;
    r22.z = t330.z;
    // 572: max r22.xyz, r22.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t331 = max(r22.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r22.x = t331.x;
    r22.y = t331.y;
    r22.z = t331.z;
    // 573: dp3 r0.w, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t332 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t332);
    // 574: add r23.xyz, -r22.xyzx, r0.w
    let t333 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r23.x = t333.x;
    r23.y = t333.y;
    r23.z = t333.z;
    // 575: mad_sat r22.xyz, r23.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r22.xyzx
    let t334 = saturate(r23.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r22.xyz);
    r22.x = t334.x;
    r22.y = t334.y;
    r22.z = t334.z;
    // 576: mad r0.w, -r8.x, cb4[1].z, l(1.00000000e+00)
    let t335 = (-r8.x) * m.ext[1].z + 1.0;
    r0i.w = bitcast<i32>(t335);
    // 577: max r0.w, r0.w, l(7.50000000e-01)
    let t336 = max(bitcast<f32>(r0i.w), 0.75);
    r0i.w = bitcast<i32>(t336);
    // 578: min r0.w, r0.w, l(1.00000000e+00)
    let t337 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t337);
    // 579: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t338 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t338.x);
    r13i.y = bitcast<i32>(t338.y);
    r13i.z = bitcast<i32>(t338.z);
    // 580: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t339 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r13i.x = bitcast<i32>(t339.x);
    r13i.y = bitcast<i32>(t339.y);
    r13i.z = bitcast<i32>(t339.z);
    // 581: add r12.xyz, r12.xyzx, r13.xyzx
    let t340 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.x = bitcast<i32>(t340.x);
    r12i.y = bitcast<i32>(t340.y);
    r12i.z = bitcast<i32>(t340.z);
    // 582: max r5.w, r12.y, r12.x
    r5.w = max(bitcast<f32>(r12i.y), bitcast<f32>(r12i.x));
    // 583: max r5.w, r12.z, r5.w
    r5.w = max(bitcast<f32>(r12i.z), r5.w);
    // 584: min r5.w, r5.w, l(2.09999990e+00)
    r5.w = min(r5.w, 2.1);
    // 585: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 586: mad r5.w, r5.w, l(4.54545438e-01), l(5.00000000e-01)
    r5.w = r5.w * 0.45454544 + 0.5;
    // 587: max r5.w, r5.w, l(5.00000000e-01)
    r5.w = max(r5.w, 0.5);
    // 588: mad r12.xyz, r22.xyzx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t341 = r22.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r12i.x = bitcast<i32>(t341.x);
    r12i.y = bitcast<i32>(t341.y);
    r12i.z = bitcast<i32>(t341.z);
    // 589: mad r12.xyz, r5.w, r12.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t342 = r5.www * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r12i.x = bitcast<i32>(t342.x);
    r12i.y = bitcast<i32>(t342.y);
    r12i.z = bitcast<i32>(t342.z);
    // 590: add r0.w, -r19.y, r19.z
    let t343 = (-r19.y) + r19.z;
    r0i.w = bitcast<i32>(t343);
    // 591: mad r13.xyz, r12.xyzx, r0.w, r19.y
    let t344 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r19.yyy;
    r13i.x = bitcast<i32>(t344.x);
    r13i.y = bitcast<i32>(t344.y);
    r13i.z = bitcast<i32>(t344.z);
    // 592: mul r22.xyz, r0.z, r2.xyzx
    let t345 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r22.x = t345.x;
    r22.y = t345.y;
    r22.z = t345.z;
    // 593: max r0.w, r22.y, r22.x
    let t346 = max(r22.y, r22.x);
    r0i.w = bitcast<i32>(t346);
    // 594: max r0.w, r22.z, r0.w
    let t347 = max(r22.z, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t347);
    // 595: mul r0.w, r0.w, r0.z
    let t348 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t348);
    // 596: max r0.w, r0.w, l(0.00000000e+00)
    let t349 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t349);
    // 597: min r0.w, r0.w, l(2.00000000e+00)
    let t350 = min(bitcast<f32>(r0i.w), 2.0);
    r0i.w = bitcast<i32>(t350);
    // 598: mad r21.xzw, r21.xxzw, l(8.00000012e-01, 0.00000000e+00, 8.00000012e-01, 8.00000012e-01), l(1.99999988e-01, 0.00000000e+00, 1.99999988e-01, 1.99999988e-01)
    let t351 = r21.xzw * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r21.x = t351.x;
    r21.z = t351.y;
    r21.w = t351.z;
    // 599: add r0.w, r0.w, l(-1.00000000e+00)
    let t352 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t352);
    // 600: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t353 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t353);
    // 601: add r22.xyz, r13.xyzx, -r21.xzwx
    let t354 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + (-r21.xzw);
    r22.x = t354.x;
    r22.y = t354.y;
    r22.z = t354.z;
    // 602: mad r21.xzw, r0.w, r22.xxyz, r21.xxzw
    let t355 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r22.xyz + r21.xzw;
    r21.x = t355.x;
    r21.z = t355.y;
    r21.w = t355.z;
    // 603: mad r18.xz, -r7.w, r18.zzwz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t356 = (-r7.ww) * r18.zw + vec2<f32>(1.0, 1.0);
    r18.x = t356.x;
    r18.z = t356.y;
    // 604: mad r19.yz, r8.x, l(0.00000000e+00, -9.99999940e-02, -2.50000000e-01, 0.00000000e+00), l(0.00000000e+00, 5.00000000e-01, -2.50000000e-01, 0.00000000e+00)
    let t357 = r8.xx * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r19.y = t357.x;
    r19.z = t357.y;
    // 605: add r0.w, -r19.y, l(1.00000000e+00)
    let t358 = (-r19.y) + 1.0;
    r0i.w = bitcast<i32>(t358);
    // 606: mad r12.xyz, r12.xyzx, r0.w, r19.y
    let t359 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r19.yyy;
    r12i.x = bitcast<i32>(t359.x);
    r12i.y = bitcast<i32>(t359.y);
    r12i.z = bitcast<i32>(t359.z);
    // 607: dp3 r0.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t360 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t360);
    // 608: add r22.xyz, -r12.xyzx, r0.w
    let t361 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r22.x = t361.x;
    r22.y = t361.y;
    r22.z = t361.z;
    // 609: mad_sat r12.xyz, r19.z, r22.xyzx, r12.xyzx
    let t362 = saturate(r19.zzz * r22.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r12i.x = bitcast<i32>(t362.x);
    r12i.y = bitcast<i32>(t362.y);
    r12i.z = bitcast<i32>(t362.z);
    // 610: mul r0.w, r15.x, r7.x
    let t363 = r15.x * bitcast<f32>(r7i.x);
    r0i.w = bitcast<i32>(t363);
    // 611: mul r0.w, r2.w, r0.w
    let t364 = r2.w * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t364);
    // 612: mul r5.w, r0.w, l(7.50000000e-01)
    r5.w = bitcast<f32>(r0i.w) * 0.75;
    // 613: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t365 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t365);
    // 614: add r7.x, r8.w, r8.y
    let t366 = bitcast<f32>(r8i.w) + r8.y;
    r7i.x = bitcast<i32>(t366);
    // 615: min r7.x, r7.x, l(1.00000000e+00)
    let t367 = min(bitcast<f32>(r7i.x), 1.0);
    r7i.x = bitcast<i32>(t367);
    // 616: add r7.x, r7.x, l(-1.00000000e+00)
    let t368 = bitcast<f32>(r7i.x) + -1.0;
    r7i.x = bitcast<i32>(t368);
    // 617: mad r7.x, r18.y, r7.x, l(1.00000000e+00)
    let t369 = r18.y * bitcast<f32>(r7i.x) + 1.0;
    r7i.x = bitcast<i32>(t369);
    // 618: mad r7.y, r7.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t370 = bitcast<f32>(r7i.y) * -0.7 + 1.0;
    r7i.y = bitcast<i32>(t370);
    // 619: min r7.x, r7.y, r7.x
    let t371 = min(bitcast<f32>(r7i.y), bitcast<f32>(r7i.x));
    r7i.x = bitcast<i32>(t371);
    // 620: mul r7.x, r15.x, r7.x
    let t372 = r15.x * bitcast<f32>(r7i.x);
    r7i.x = bitcast<i32>(t372);
    // 621: add r22.xyz, -r21.xzwx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t373 = (-r21.xzw) + vec3<f32>(1.0, 1.0, 1.0);
    r22.x = t373.x;
    r22.y = t373.y;
    r22.z = t373.z;
    // 622: mad r7.xyw, r7.x, r22.xyxz, r21.xzxw
    let t374 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) * r22.xyz + r21.xzw;
    r7i.x = bitcast<i32>(t374.x);
    r7i.y = bitcast<i32>(t374.y);
    r7.w = t374.z;
    // 623: mov_sat r13.xyz, r13.xyzx
    let t375 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t375.x);
    r13i.y = bitcast<i32>(t375.y);
    r13i.z = bitcast<i32>(t375.z);
    // 624: mov_sat r22.xyz, r16.xyzx
    let t376 = saturate(r16.xyz);
    r22.x = t376.x;
    r22.y = t376.y;
    r22.z = t376.z;
    // 625: add r16.xyz, r16.xyzx, -r22.xyzx
    let t377 = r16.xyz + (-r22.xyz);
    r16.x = t377.x;
    r16.y = t377.y;
    r16.z = t377.z;
    // 626: mad r16.xyz, r10.y, r16.xyzx, r22.xyzx
    let t378 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.y), bitcast<f32>(r10i.y)) * r16.xyz + r22.xyz;
    r16.x = t378.x;
    r16.y = t378.y;
    r16.z = t378.z;
    // 627: max r8.x, r14.y, r14.x
    r8.x = max(r14.y, r14.x);
    // 628: max r8.x, r14.z, r8.x
    r8.x = max(r14.z, r8.x);
    // 629: min r8.xy, r8.x, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t379 = min(r8.xx, vec2<f32>(10.0, 7.0));
    r8.x = t379.x;
    r8.y = t379.y;
    // 630: mad r14.xyz, r13.xyzx, r21.y, r16.xyzx
    let t380 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * r21.yyy + r16.xyz;
    r14.x = t380.x;
    r14.y = t380.y;
    r14.z = t380.z;
    // 631: dp3 r10.y, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t381 = dot(r14.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r10i.y = bitcast<i32>(t381);
    // 632: add r8.x, r8.x, l(-1.00000000e+00)
    r8.x = r8.x + -1.0;
    // 633: add r16.xyz, -r14.xyzx, r10.y
    let t382 = (-r14.xyz) + vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.y), bitcast<f32>(r10i.y));
    r16.x = t382.x;
    r16.y = t382.y;
    r16.z = t382.z;
    // 634: mad r16.xyz, -r8.x, r16.xyzx, r14.xyzx
    let t383 = (-r8.xxx) * r16.xyz + r14.xyz;
    r16.x = t383.x;
    r16.y = t383.y;
    r16.z = t383.z;
    // 635: mov_sat r0.z, r0.z
    let t384 = saturate(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t384);
    // 636: dp3 r8.x, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r8.x = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 637: add r22.xyz, -r17.xyzx, r8.x
    let t385 = (-r17.xyz) + r8.xxx;
    r22.x = t385.x;
    r22.y = t385.y;
    r22.z = t385.z;
    // 638: mad r22.xyz, r0.z, r22.xyzx, r17.xyzx
    let t386 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r22.xyz + r17.xyz;
    r22.x = t386.x;
    r22.y = t386.y;
    r22.z = t386.z;
    // 639: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t387 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(r2.x, bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t387);
    // 640: add r8.x, r12.w, r8.y
    r8.x = bitcast<f32>(r12i.w) + r8.y;
    // 641: add r0.z, r0.z, r8.x
    let t388 = bitcast<f32>(r0i.z) + r8.x;
    r0i.z = bitcast<i32>(t388);
    // 642: add r0.z, r0.z, l(-8.00000012e-01)
    let t389 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t389);
    // 643: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t390 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t390);
    // 644: max r0.z, r0.z, l(3.30000013e-01)
    let t391 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t391);
    // 645: min r0.z, r0.z, l(1.00000000e+00)
    let t392 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t392);
    // 646: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r2.x = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    // 647: add r13.xyz, r13.xyzx, r22.xyzx
    let t393 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + r22.xyz;
    r13i.x = bitcast<i32>(t393.x);
    r13i.y = bitcast<i32>(t393.y);
    r13i.z = bitcast<i32>(t393.z);
    // 648: mul_sat r13.xyz, r0.z, r13.xyzx
    let t394 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t394.x);
    r13i.y = bitcast<i32>(t394.y);
    r13i.z = bitcast<i32>(t394.z);
    // 649: mul r0.z, r12.w, r15.x
    let t395 = bitcast<f32>(r12i.w) * r15.x;
    r0i.z = bitcast<i32>(t395);
    // 650: mul_sat r0.z, r2.x, r0.z
    let t396 = saturate(r2.x * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t396);
    // 651: add r2.xyz, -r13.xyzx, r15.yzwy
    let t397 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + r15.yzw;
    r2.x = t397.x;
    r2i.y = bitcast<i32>(t397.y);
    r2i.z = bitcast<i32>(t397.z);
    // 652: mad r22.xyw, r0.z, r2.yzyx, r13.yzyx
    let t398 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), r2.x) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.x));
    r22.x = t398.x;
    r22.y = t398.y;
    r22.w = t398.z;
    // 653: ge r0.z, r22.x, r22.y
    r0i.z = select(i32(0i), i32(-1i), r22.x >= r22.y);
    // 654: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 655: mov r23.xy, r22.yxyy
    let t399 = r22.yx;
    r23.x = t399.x;
    r23.y = t399.y;
    // 656: mov r23.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t400 = vec2<f32>(-1.0, 0.6666667);
    r23.z = t400.x;
    r23.w = t400.y;
    // 657: add r24.xy, r22.xyxx, -r23.xyxx
    let t401 = r22.xy + (-r23.xy);
    r24.x = t401.x;
    r24.y = t401.y;
    // 658: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t402 = vec2<f32>(1.0, -1.0);
    r24.z = t402.x;
    r24.w = t402.y;
    // 659: mad r23.xyzw, r0.z, r24.xyzw, r23.xyzw
    r23 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r24.xyzw + r23.xyzw;
    // 660: ge r0.z, r22.w, r23.x
    r0i.z = select(i32(0i), i32(-1i), r22.w >= r23.x);
    // 661: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 662: mov r22.xyz, r23.xywx
    let t403 = r23.xyw;
    r22.x = t403.x;
    r22.y = t403.y;
    r22.z = t403.z;
    // 663: mov r23.xyw, r22.wywx
    let t404 = r22.wyx;
    r23.x = t404.x;
    r23.y = t404.y;
    r23.w = t404.z;
    // 664: add r23.xyzw, -r22.xyzw, r23.xyzw
    r23 = (-r22.xyzw) + r23.xyzw;
    // 665: mad r22.xyzw, r0.z, r23.xyzw, r22.xyzw
    r22 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r23.xyzw + r22.xyzw;
    // 666: min r0.z, r22.y, r22.w
    let t405 = min(r22.y, r22.w);
    r0i.z = bitcast<i32>(t405);
    // 667: add r0.z, -r0.z, r22.x
    let t406 = (-bitcast<f32>(r0i.z)) + r22.x;
    r0i.z = bitcast<i32>(t406);
    // 668: add r2.x, -r22.y, r22.w
    r2.x = (-r22.y) + r22.w;
    // 669: mad r2.y, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t407 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.y = bitcast<i32>(t407);
    // 670: div r2.x, r2.x, r2.y
    r2.x = r2.x / bitcast<f32>(r2i.y);
    // 671: add r2.x, r2.x, r22.z
    r2.x = r2.x + r22.z;
    // 672: add r2.y, r22.x, l(1.00000001e-10)
    let t408 = r22.x + 1.0e-10;
    r2i.y = bitcast<i32>(t408);
    // 673: div r0.z, r0.z, r2.y
    let t409 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.y);
    r0i.z = bitcast<i32>(t409);
    // 674: ge r2.y, r14.y, r14.z
    r2i.y = select(i32(0i), i32(-1i), r14.y >= r14.z);
    // 675: and r2.y, r2.y, l(1065353216)
    r2i.y = r2i.y & 1065353216i;
    // 676: add r2.z, -r14.z, r14.y
    let t410 = (-r14.z) + r14.y;
    r2i.z = bitcast<i32>(t410);
    // 677: mad r2.y, r2.y, r2.z, r14.z
    let t411 = bitcast<f32>(r2i.y) * bitcast<f32>(r2i.z) + r14.z;
    r2i.y = bitcast<i32>(t411);
    // 678: ge r2.z, r14.x, r2.y
    r2i.z = select(i32(0i), i32(-1i), r14.x >= bitcast<f32>(r2i.y));
    // 679: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 680: add r8.x, -r2.y, r14.x
    r8.x = (-bitcast<f32>(r2i.y)) + r14.x;
    // 681: mad r2.y, r2.z, r8.x, r2.y
    let t412 = bitcast<f32>(r2i.z) * r8.x + bitcast<f32>(r2i.y);
    r2i.y = bitcast<i32>(t412);
    // 682: min r2.y, r22.x, r2.y
    let t413 = min(r22.x, bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t413);
    // 683: add r13.xyz, |r2.x|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t414 = abs(r2.xxx) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r13i.x = bitcast<i32>(t414.x);
    r13i.y = bitcast<i32>(t414.y);
    r13i.z = bitcast<i32>(t414.z);
    // 684: frc r13.xyz, r13.xyzx
    let t415 = fract(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t415.x);
    r13i.y = bitcast<i32>(t415.y);
    r13i.z = bitcast<i32>(t415.z);
    // 685: mad r13.xyz, r13.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t416 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r13i.x = bitcast<i32>(t416.x);
    r13i.y = bitcast<i32>(t416.y);
    r13i.z = bitcast<i32>(t416.z);
    // 686: add_sat r13.xyz, |r13.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t417 = saturate(abs(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r13i.x = bitcast<i32>(t417.x);
    r13i.y = bitcast<i32>(t417.y);
    r13i.z = bitcast<i32>(t417.z);
    // 687: add r13.xyz, r13.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t418 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r13i.x = bitcast<i32>(t418.x);
    r13i.y = bitcast<i32>(t418.y);
    r13i.z = bitcast<i32>(t418.z);
    // 688: mad r13.xyz, r0.z, r13.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t419 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r13i.x = bitcast<i32>(t419.x);
    r13i.y = bitcast<i32>(t419.y);
    r13i.z = bitcast<i32>(t419.z);
    // 689: min r0.z, r6.w, l(1.00000000e+00)
    let t420 = min(bitcast<f32>(r6i.w), 1.0);
    r0i.z = bitcast<i32>(t420);
    // 690: mul r2.x, r9.w, l(5.00000000e-01)
    r2.x = bitcast<f32>(r9i.w) * 0.5;
    // 691: max r2.x, r2.x, l(0.00000000e+00)
    r2.x = max(r2.x, 0.0);
    // 692: min r2.x, r2.x, l(5.00000000e-01)
    r2.x = min(r2.x, 0.5);
    // 693: mad_sat r2.z, r11.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t421 = saturate(bitcast<f32>(r11i.w) * -0.5 + 1.0);
    r2i.z = bitcast<i32>(t421);
    // 694: add r0.z, r0.z, -r2.z
    let t422 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r2i.z));
    r0i.z = bitcast<i32>(t422);
    // 695: mad_sat r0.z, r2.x, r0.z, r2.z
    let t423 = saturate(r2.x * bitcast<f32>(r0i.z) + bitcast<f32>(r2i.z));
    r0i.z = bitcast<i32>(t423);
    // 696: mov_sat r9.w, r9.w
    let t424 = saturate(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t424);
    // 697: mul r2.x, r9.w, r10.x
    r2.x = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.x);
    // 698: max r0.z, r0.z, r2.x
    let t425 = max(bitcast<f32>(r0i.z), r2.x);
    r0i.z = bitcast<i32>(t425);
    // 699: mad r2.xyz, r2.y, r13.xyzx, -r16.xyzx
    let t426 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + (-r16.xyz);
    r2.x = t426.x;
    r2i.y = bitcast<i32>(t426.y);
    r2i.z = bitcast<i32>(t426.z);
    // 700: mad r2.xyz, r0.z, r2.xyzx, r16.xyzx
    let t427 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r16.xyz;
    r2.x = t427.x;
    r2i.y = bitcast<i32>(t427.y);
    r2i.z = bitcast<i32>(t427.z);
    // 701: mad r0.z, r11.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t428 = bitcast<f32>(r11i.x) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t428);
    // 702: add_sat r6.w, r10.w, l(2.00000003e-01)
    let t429 = saturate(bitcast<f32>(r10i.w) + 0.2);
    r6i.w = bitcast<i32>(t429);
    // 703: add r6.w, r0.z, r6.w
    let t430 = bitcast<f32>(r0i.z) + bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t430);
    // 704: mul r6.w, r6.w, l(-4.00000006e-01)
    let t431 = bitcast<f32>(r6i.w) * -0.4;
    r6i.w = bitcast<i32>(t431);
    // 705: add r0.z, r0.z, r0.z
    let t432 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t432);
    // 706: div r0.z, r6.w, r0.z
    let t433 = bitcast<f32>(r6i.w) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t433);
    // 707: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t434 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t434);
    // 708: mul r0.z, r7.z, r0.z
    let t435 = bitcast<f32>(r7i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t435);
    // 709: mul r0.z, r13.w, r0.z
    let t436 = bitcast<f32>(r13i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t436);
    // 710: mul r0.z, r2.w, r0.z
    let t437 = r2.w * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t437);
    // 711: mul r0.z, r4.x, r0.z
    let t438 = r4.x * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t438);
    // 712: mul r2.w, r1.w, r0.z
    r2.w = r1.w * bitcast<f32>(r0i.z);
    // 713: mad r10.xyz, r15.yzwy, r19.x, r18.x
    let t439 = r15.yzw * r19.xxx + r18.xxx;
    r10i.x = bitcast<i32>(t439.x);
    r10i.y = bitcast<i32>(t439.y);
    r10i.z = bitcast<i32>(t439.z);
    // 714: mad r11.xyw, r21.xzxw, r19.w, r18.z
    let t440 = r21.xzw * r19.www + r18.zzz;
    r11i.x = bitcast<i32>(t440.x);
    r11i.y = bitcast<i32>(t440.y);
    r11i.w = bitcast<i32>(t440.z);
    // 715: mul r10.xyz, r10.xyzx, r11.xywx
    let t441 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.w));
    r10i.x = bitcast<i32>(t441.x);
    r10i.y = bitcast<i32>(t441.y);
    r10i.z = bitcast<i32>(t441.z);
    // 716: mad r11.xyw, r12.xyxz, r5.w, r0.w
    let t442 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * r5.www + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r11i.x = bitcast<i32>(t442.x);
    r11i.y = bitcast<i32>(t442.y);
    r11i.w = bitcast<i32>(t442.z);
    // 717: mul r10.xyz, r10.xyzx, r11.xywx
    let t443 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.w));
    r10i.x = bitcast<i32>(t443.x);
    r10i.y = bitcast<i32>(t443.y);
    r10i.z = bitcast<i32>(t443.z);
    // 718: mul r7.xyz, r7.xywx, r10.xyzx
    let t444 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.w) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r7i.x = bitcast<i32>(t444.x);
    r7i.y = bitcast<i32>(t444.y);
    r7i.z = bitcast<i32>(t444.z);
    // 719: mad r2.xyz, r7.xyzx, r2.xyzx, r20.xyzx
    let t445 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r20.xyz;
    r2.x = t445.x;
    r2i.y = bitcast<i32>(t445.y);
    r2i.z = bitcast<i32>(t445.z);
    // 720: lt r0.w, l(5.00000000e-01), r2.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < r2.w);
    // 721: mad r0.z, r0.z, r1.w, l(-5.00000000e-01)
    let t446 = bitcast<f32>(r0i.z) * r1.w + -0.5;
    r0i.z = bitcast<i32>(t446);
    // 722: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t447 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t447);
    // 723: add r7.xyz, -r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t448 = (-r17.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t448.x);
    r7i.y = bitcast<i32>(t448.y);
    r7i.z = bitcast<i32>(t448.z);
    // 724: mad r7.xyz, -r0.z, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t449 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t449.x);
    r7i.y = bitcast<i32>(t449.y);
    r7i.z = bitcast<i32>(t449.z);
    // 725: add r0.z, r2.w, r2.w
    let t450 = r2.w + r2.w;
    r0i.z = bitcast<i32>(t450);
    // 726: mul r10.xyz, r17.xyzx, r0.z
    let t451 = r17.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r10i.x = bitcast<i32>(t451.x);
    r10i.y = bitcast<i32>(t451.y);
    r10i.z = bitcast<i32>(t451.z);
    // 727: movc_sat r7.xyz, r0.w, r7.xyzx, r10.xyzx
    let t452 = saturate(select(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), (r0i.www != vec3<i32>(0i))));
    r7i.x = bitcast<i32>(t452.x);
    r7i.y = bitcast<i32>(t452.y);
    r7i.z = bitcast<i32>(t452.z);
    // 728: mad r2.xyz, r6.xyzx, r2.xyzx, r7.xyzx
    let t453 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r2.x = t453.x;
    r2i.y = bitcast<i32>(t453.y);
    r2i.z = bitcast<i32>(t453.z);
    // 729: add r2.xyz, r2.xyzx, r9.xyzx
    let t454 = vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r2.x = t454.x;
    r2i.y = bitcast<i32>(t454.y);
    r2i.z = bitcast<i32>(t454.z);
    // 730: min r0.z, r8.w, l(1.00000000e+00)
    let t455 = min(bitcast<f32>(r8i.w), 1.0);
    r0i.z = bitcast<i32>(t455);
    // 731: max r0.z, r0.z, r11.z
    let t456 = max(bitcast<f32>(r0i.z), r11.z);
    r0i.z = bitcast<i32>(t456);
    // 732: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t457 = max(vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2.x = t457.x;
    r2i.y = bitcast<i32>(t457.y);
    r2i.z = bitcast<i32>(t457.z);
    // 733: min r2.xyz, r0.z, r2.xyzx
    let t458 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2.x = t458.x;
    r2i.y = bitcast<i32>(t458.y);
    r2i.z = bitcast<i32>(t458.z);
    // 734: mad r3.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t459 = r5.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t459.x;
    r3.y = t459.y;
    r3.z = t459.z;
    // 735: dp3 r0.z, r3.xyzx, r3.xyzx
    let t460 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t460);
    // 736: max r0.z, r0.z, l(1.17549435e-38)
    let t461 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t461);
    // 737: rsq r0.z, r0.z
    let t462 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t462);
    // 738: mul r3.xyz, r0.z, r3.xyzx
    let t463 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t463.x;
    r3.y = t463.y;
    r3.z = t463.z;
    // 739: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t464 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t464);
    // 740: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t465 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t465);
    // 741: add r3.xyz, r0.w, -cb0[7].xyzx
    let t466 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t466.x;
    r3.y = t466.y;
    r3.z = t466.z;
    // 742: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t467 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t467.x;
    r3.y = t467.y;
    r3.z = t467.z;
    // 743: mad r4.xyz, r4.yzwy, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t468 = r4.yzw * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t468.x;
    r4.y = t468.y;
    r4.z = t468.z;
    // 744: dp3 r0.w, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t469 = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t469);
    // 745: add r5.xyz, -r4.xyzx, r0.w
    let t470 = (-r4.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r5.x = t470.x;
    r5.y = t470.y;
    r5.z = t470.z;
    // 746: mad_sat r4.xyz, r5.xyzx, l(-2.00000000e+00, -2.00000000e+00, -2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t471 = saturate(r5.xyz * vec3<f32>(-2.0, -2.0, -2.0) + r4.xyz);
    r4.x = t471.x;
    r4.y = t471.y;
    r4.z = t471.z;
    // 747: dp3 r0.w, v10.xyzx, r1.xyzx
    let t472 = dot(v10.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t472);
    // 748: mul r1.xy, r0.xyxx, cb0[22].xyxx
    let t473 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.x = bitcast<i32>(t473.x);
    r1i.y = bitcast<i32>(t473.y);
    // 749: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 750: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t474 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t474);
    // 751: movc r0.x, r0.x, r0.y, r1.y
    r0i.x = select(r1i.y, r0i.y, (r0i.x != i32(0i)));
    // 752: mul r0.y, r1.x, l(2.50000000e-01)
    let t475 = bitcast<f32>(r1i.x) * 0.25;
    r0i.y = bitcast<i32>(t475);
    // 753: ge r1.x, r0.y, -r0.y
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 754: frc r0.y, |r0.y|
    let t476 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t476);
    // 755: movc r0.y, r1.x, r0.y, -r0.y
    let t477 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.x != i32(0i)));
    r0i.y = bitcast<i32>(t477);
    // 756: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t478 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t478.x);
    r0i.y = bitcast<i32>(t478.y);
    // 757: ge r1.x, r0.x, -r0.x
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 758: frc r0.x, |r0.x|
    let t479 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t479);
    // 759: movc r0.x, r1.x, r0.x, -r0.x
    let t480 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r1i.x != i32(0i)));
    r0i.x = bitcast<i32>(t480);
    // 760: mul r0.x, r0.x, l(4.00000000e+00)
    let t481 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t481);
    // 761: ftoi r0.xy, r0.xyxx
    let t482 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t482.x;
    r0i.y = t482.y;
    // 762: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 763: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 764: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t483 = 0.0625 * ac_hair_world_n_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t483);
    // 765: mul_sat r0.y, cb4[15].x, l(1.00001001e+00)
    let t484 = saturate(m.ext[15].x * 1.00001);
    r0i.y = bitcast<i32>(t484);
    // 766: ge r0.x, r0.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 767: and o0.w, r0.x, l(1065353216)
    let t485 = bitcast<f32>(r0i.x & 1065353216i);
    o0.w = t485;
    // 768: add_sat r0.y, r0.z, l(2.50000000e-01)
    let t486 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.y = bitcast<i32>(t486);
    // 769: mul r1.xyz, r3.xyzx, r0.y
    let t487 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r1i.x = bitcast<i32>(t487.x);
    r1i.y = bitcast<i32>(t487.y);
    r1i.z = bitcast<i32>(t487.z);
    // 770: mul r1.xyz, r4.xyzx, r1.xyzx
    let t488 = r4.xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t488.x);
    r1i.y = bitcast<i32>(t488.y);
    r1i.z = bitcast<i32>(t488.z);
    // 771: max r0.y, r3.w, r0.w
    let t489 = max(r3.w, bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t489);
    // 772: add r0.y, r0.y, l(5.00000000e-01)
    let t490 = bitcast<f32>(r0i.y) + 0.5;
    r0i.y = bitcast<i32>(t490);
    // 773: add_sat r0.y, -r0.y, l(1.00000000e+00)
    let t491 = saturate((-bitcast<f32>(r0i.y)) + 1.0);
    r0i.y = bitcast<i32>(t491);
    // 774: mul r0.y, r0.y, r8.z
    let t492 = bitcast<f32>(r0i.y) * r8.z;
    r0i.y = bitcast<i32>(t492);
    // 775: mad o0.xyz, r1.xyzx, r0.y, r2.xyzx
    let t493 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    o0.x = t493.x;
    o0.y = t493.y;
    o0.z = t493.z;
    // 776: discard_z r0.x
    if (r0i.x == 0i) { discard; }
    // 777: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_hair_world_n(i, front, ac_main_shadow(i));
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
