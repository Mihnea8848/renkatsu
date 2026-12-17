// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/eye, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_eye_icb = array<vec4<f32>, 19>(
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
fn ac_eye(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 56: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 57: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0.w = t1.z;
    // 58: dp3 r1.x, r0.yzwy, r0.yzwy
    r1.x = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    // 59: rsq r1.x, r1.x
    r1.x = inverseSqrt(r1.x);
    // 60: mul r1.xyz, r0.yzwy, r1.x
    let t2 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) * r1.xxx;
    r1.x = t2.x;
    r1.y = t2.y;
    r1.z = t2.z;
    // 61: movc r2.x, r0.x, r1.x, cb0[64].z
    r2i.x = select(bitcast<i32>(ac_view_col(0).z), bitcast<i32>(r1.x), (r0i.x != i32(0i)));
    // 62: movc r2.y, r0.x, r1.y, cb0[65].z
    r2i.y = select(bitcast<i32>(ac_view_col(1).z), bitcast<i32>(r1.y), (r0i.x != i32(0i)));
    // 63: movc r2.z, r0.x, r1.z, cb0[66].z
    r2i.z = select(bitcast<i32>(ac_view_col(2).z), bitcast<i32>(r1.z), (r0i.x != i32(0i)));
    // 64: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t3 = vec2<f32>(0.5, 0.5);
    r1.x = t3.x;
    r1.z = t3.y;
    // 65: mov r1.y, cb0[21].x
    r1.y = vec4<f32>(1.0, 0.01, 1000.0, 0.001).x;
    // 66: mul r1.xyz, r1.xyzx, v1.xywx
    let t4 = r1.xyz * v1.xyw;
    r1.x = t4.x;
    r1.y = t4.y;
    r1.z = t4.z;
    // 67: mul r1.w, r1.y, l(5.00000000e-01)
    let t5 = r1.y * 0.5;
    r1i.w = bitcast<i32>(t5);
    // 68: add r1.xy, r1.z, r1.xwxx
    let t6 = r1.zz + vec2<f32>(r1.x, bitcast<f32>(r1i.w));
    r1.x = t6.x;
    r1.y = t6.y;
    // 69: mad r1.zw, v5.xxxy, cb4[15].xxxy, cb4[15].zzzw
    let t7 = v5.xy * m.ext[15].xy + m.ext[15].zw;
    r1.z = t7.x;
    r1i.w = bitcast<i32>(t7.y);
    // 70: sample_indexable(texture2d) r3.xyzw, r1.zwzz, t0.xyzw, s1
    let t8 = ac_sample(main_tex, 0u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r3i.x = bitcast<i32>(t8.x);
    r3i.y = bitcast<i32>(t8.y);
    r3i.z = bitcast<i32>(t8.z);
    r3.w = t8.w;
    // 71: mul r0.x, r3.w, cb4[16].w
    let t9 = r3.w * m.ext[16].w;
    r0i.x = bitcast<i32>(t9);
    // 72: mad r3.xyz, r3.xyzx, cb4[16].xyzx, -cb4[0].xyzx
    let t10 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * m.ext[16].xyz + (-m.ext[0].xyz);
    r3i.x = bitcast<i32>(t10.x);
    r3i.y = bitcast<i32>(t10.y);
    r3i.z = bitcast<i32>(t10.z);
    // 73: mad r3.xyz, r0.x, r3.xyzx, cb4[0].xyzx
    let t11 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + m.ext[0].xyz;
    r3i.x = bitcast<i32>(t11.x);
    r3i.y = bitcast<i32>(t11.y);
    r3i.z = bitcast<i32>(t11.z);
    // 74: add r4.xy, cb4[13].zwzz, cb4[14].zwzz
    let t12 = m.ext[13].zw + m.ext[14].zw;
    r4.x = t12.x;
    r4.y = t12.y;
    // 75: add r0.x, -cb4[23].x, l(1.00000000e+00)
    let t13 = (-m.ext[23].x) + 1.0;
    r0i.x = bitcast<i32>(t13);
    // 76: add r1.z, -r0.x, cb4[23].x
    r1.z = (-bitcast<f32>(r0i.x)) + m.ext[23].x;
    // 77: mad r0.x, cb4[22].w, r1.z, r0.x
    let t14 = m.ext[22].w * r1.z + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t14);
    // 78: mad r0.x, r0.x, l(1.00000001e-01), l(-5.00000119e-02)
    let t15 = bitcast<f32>(r0i.x) * 0.1 + -0.050000012;
    r0i.x = bitcast<i32>(t15);
    // 79: mul r0.x, r0.x, l(6.28318548e+00)
    let t16 = bitcast<f32>(r0i.x) * 6.2831855;
    r0i.x = bitcast<i32>(t16);
    // 80: sincos r0.x, r5.x, r0.x
    let t17 = sin(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t17);
    let t18 = cos(bitcast<f32>(r0i.x));
    r5i.x = bitcast<i32>(t18);
    // 81: add r1.zw, -r4.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t19 = (-r4.xy) + vec2<f32>(0.5, 0.5);
    r1.z = t19.x;
    r1i.w = bitcast<i32>(t19.y);
    // 82: add r5.yz, -r1.zzwz, v5.xxyx
    let t20 = (-vec2<f32>(r1.z, bitcast<f32>(r1i.w))) + v5.xy;
    r5.y = t20.x;
    r5.z = t20.y;
    // 83: mov r6.x, -r0.x
    r6i.x = (-r0i.x);
    // 84: mov r6.y, r5.x
    r6i.y = r5i.x;
    // 85: mov r6.z, r0.x
    r6i.z = r0i.x;
    // 86: dp2 r7.x, r5.yzyy, r6.yzyy
    let t21 = dot(r5.yz, vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = bitcast<i32>(t21);
    // 87: dp2 r7.y, r5.yzyy, r6.xyxx
    let t22 = dot(r5.yz, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    r7i.y = bitcast<i32>(t22);
    // 88: add r5.xy, r1.zwzz, r7.xyxx
    let t23 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y));
    r5i.x = bitcast<i32>(t23.x);
    r5.y = t23.y;
    // 89: mul r0.x, cb4[23].z, l(8.99999976e-01)
    let t24 = m.ext[23].z * 0.9;
    r0i.x = bitcast<i32>(t24);
    // 90: mad r1.z, cb4[23].y, l(6.49999976e-01), cb4[13].w
    r1.z = m.ext[23].y * 0.65 + m.ext[13].w;
    // 91: add r4.z, r1.z, r5.y
    r4.z = r1.z + r5.y;
    // 92: mad r1.z, cb4[23].w, l(-2.00000000e+00), l(1.00000000e+00)
    r1.z = m.ext[23].w * -2.0 + 1.0;
    // 93: add r6.xy, cb4[13].xyxx, cb4[22].y
    let t25 = m.ext[13].xy + m.ext[22].yy;
    r6i.x = bitcast<i32>(t25.x);
    r6i.y = bitcast<i32>(t25.y);
    // 94: mul r6.zw, r6.xxxy, cb4[14].xxxy
    let t26 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * m.ext[14].xy;
    r6i.z = bitcast<i32>(t26.x);
    r6.w = t26.y;
    // 95: mad r1.zw, r6.xxxy, cb4[14].xxxy, r1.z
    let t27 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * m.ext[14].xy + r1.zz;
    r1.z = t27.x;
    r1i.w = bitcast<i32>(t27.y);
    // 96: mov r5.z, l(-2.50000000e-01)
    r5.z = -0.25;
    // 97: add r4.xyzw, r4.xzxy, r5.xzxy
    r4 = r4.xzxy + vec4<f32>(bitcast<f32>(r5i.x), r5.z, bitcast<f32>(r5i.x), r5.y);
    // 98: mul r5.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t28 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(0.5, 0.5);
    r5.z = t28.x;
    r5.w = t28.y;
    // 99: mad r1.zw, r4.xxxy, r1.zzzw, -r5.zzzw
    let t29 = r4.xy * vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + (-r5.zw);
    r1.z = t29.x;
    r1i.w = bitcast<i32>(t29.y);
    // 100: add r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t30 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + vec2<f32>(0.5, 0.5);
    r1.z = t30.x;
    r1i.w = bitcast<i32>(t30.y);
    // 101: sample_indexable(texture2d) r7.xyzw, r1.zwzz, t1.xyzw, s2
    let t31 = ac_sample(color_mask_tex, 1u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r7i.x = bitcast<i32>(t31.x);
    r7i.y = bitcast<i32>(t31.y);
    r7i.z = bitcast<i32>(t31.z);
    r7i.w = bitcast<i32>(t31.w);
    // 102: mov r8.x, v6.x
    r8.x = v6.x;
    // 103: mov r8.y, v8.x
    r8.y = v8.x;
    // 104: mov r8.z, v7.x
    r8.z = v7.x;
    // 105: mov r9.x, v6.y
    r9i.x = bitcast<i32>(v6.y);
    // 106: mov r9.y, v8.y
    r9i.y = bitcast<i32>(v8.y);
    // 107: mov r9.z, v7.y
    r9i.z = bitcast<i32>(v7.y);
    // 108: mul r9.xyz, r0.z, r9.xyzx
    let t32 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t32.x);
    r9i.y = bitcast<i32>(t32.y);
    r9i.z = bitcast<i32>(t32.z);
    // 109: mad r8.xyz, r8.xyzx, r0.y, r9.xyzx
    let t33 = r8.xyz * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r8.x = t33.x;
    r8.y = t33.y;
    r8.z = t33.z;
    // 110: mov r9.x, v6.z
    r9i.x = bitcast<i32>(v6.z);
    // 111: mov r9.y, v8.z
    r9i.y = bitcast<i32>(v8.z);
    // 112: mov r9.z, v7.z
    r9i.z = bitcast<i32>(v7.z);
    // 113: mad r0.yzw, r9.xxyz, r0.w, r8.xxyz
    let t34 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * r0.www + r8.xyz;
    r0i.y = bitcast<i32>(t34.x);
    r0i.z = bitcast<i32>(t34.y);
    r0.w = t34.z;
    // 114: dp3 r1.z, r0.yzwy, r0.yzwy
    r1.z = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    // 115: max r1.z, r1.z, l(1.17549435e-38)
    r1.z = max(r1.z, 1.1754944e-38);
    // 116: rsq r1.z, r1.z
    r1.z = inverseSqrt(r1.z);
    // 117: mul r0.yzw, r0.yyzw, r1.z
    let t35 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) * r1.zzz;
    r0i.y = bitcast<i32>(t35.x);
    r0i.z = bitcast<i32>(t35.y);
    r0.w = t35.z;
    // 118: mul r4.x, cb4[24].z, l(1.00001001e+00)
    r4.x = m.color1.z * 1.00001;
    // 119: mad r8.xyzw, cb4[24].x, l(-1.00000001e-01, -1.00000001e-01, 1.00000001e-01, 1.00000001e-01), l(5.00000007e-02, 5.00000007e-02, -5.00000007e-02, -5.00000007e-02)
    r8 = m.color1.xxxx * vec4<f32>(-0.1, -0.1, 0.1, 0.1) + vec4<f32>(0.05, 0.05, -0.05, -0.05);
    // 120: dp3 r1.z, r0.yzwy, r0.yzwy
    r1.z = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    // 121: rsq r1.z, r1.z
    r1.z = inverseSqrt(r1.z);
    // 122: mul r0.yz, r0.yyzy, r1.z
    let t36 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r1.zz;
    r0i.y = bitcast<i32>(t36.x);
    r0i.z = bitcast<i32>(t36.y);
    // 123: mad r0.w, r0.w, r1.z, l(4.19999987e-01)
    r0.w = r0.w * r1.z + 0.42;
    // 124: div r9.xyzw, r0.yzyz, r0.w
    let t37 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) / r0.wwww;
    r9i.x = bitcast<i32>(t37.x);
    r9i.y = bitcast<i32>(t37.y);
    r9i.z = bitcast<i32>(t37.z);
    r9i.w = bitcast<i32>(t37.w);
    // 125: mul r0.yz, r6.zzwz, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t38 = vec2<f32>(bitcast<f32>(r6i.z), r6.w) * vec2<f32>(0.5, 0.5);
    r0i.y = bitcast<i32>(t38.x);
    r0i.z = bitcast<i32>(t38.y);
    // 126: mad r0.yz, r4.zzwz, r6.zzwz, -r0.yyzy
    let t39 = r4.zw * vec2<f32>(bitcast<f32>(r6i.z), r6.w) + (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.y = bitcast<i32>(t39.x);
    r0i.z = bitcast<i32>(t39.y);
    // 127: add r0.yz, r0.yyzy, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t40 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(0.5, 0.5);
    r0i.y = bitcast<i32>(t40.x);
    r0i.z = bitcast<i32>(t40.y);
    // 128: mad r0.yz, r8.xxyx, r9.xxyx, r0.yyzy
    let t41 = r8.xy * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t41.x);
    r0i.z = bitcast<i32>(t41.y);
    // 129: sample_indexable(texture2d) r6.xyzw, r0.yzyy, t2.xyzw, s3
    let t42 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r6i.x = bitcast<i32>(t42.x);
    r6i.y = bitcast<i32>(t42.y);
    r6i.z = bitcast<i32>(t42.z);
    r6.w = t42.w;
    // 130: mul r0.y, r6.x, cb4[10].w
    let t43 = bitcast<f32>(r6i.x) * m.ext[10].w;
    r0i.y = bitcast<i32>(t43);
    // 131: mul r0.y, r6.w, r0.y
    let t44 = r6.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t44);
    // 132: add r10.xyz, cb4[10].xyzx, -cb4[11].xyzx
    let t45 = m.ext[10].xyz + (-m.ext[11].xyz);
    r10i.x = bitcast<i32>(t45.x);
    r10i.y = bitcast<i32>(t45.y);
    r10i.z = bitcast<i32>(t45.z);
    // 133: mad r0.yzw, r0.y, r10.xxyz, cb4[11].xxyz
    let t46 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + m.ext[11].xyz;
    r0i.y = bitcast<i32>(t46.x);
    r0i.z = bitcast<i32>(t46.y);
    r0.w = t46.z;
    // 134: lt r10.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), cb4[17].xyzx
    let t47 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < m.ext[17].xyz);
    r10i.x = t47.x;
    r10i.y = t47.y;
    r10i.z = t47.z;
    // 135: mad r11.xyz, cb4[17].xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r0.yzwy
    let t48 = m.ext[17].xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r11i.x = bitcast<i32>(t48.x);
    r11i.y = bitcast<i32>(t48.y);
    r11i.z = bitcast<i32>(t48.z);
    // 136: add r11.xyz, r11.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t49 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r11i.x = bitcast<i32>(t49.x);
    r11i.y = bitcast<i32>(t49.y);
    r11i.z = bitcast<i32>(t49.z);
    // 137: add r12.xyz, cb4[17].xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t50 = m.ext[17].xyz + vec3<f32>(-0.5, -0.5, -0.5);
    r12i.x = bitcast<i32>(t50.x);
    r12i.y = bitcast<i32>(t50.y);
    r12i.z = bitcast<i32>(t50.z);
    // 138: mad r12.xyz, r12.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r0.yzwy
    let t51 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r12i.x = bitcast<i32>(t51.x);
    r12i.y = bitcast<i32>(t51.y);
    r12i.z = bitcast<i32>(t51.z);
    // 139: movc r10.xyz, r10.xyzx, r11.xyzx, r12.xyzx
    let t52 = select(r12i.xyz, r11i.xyz, (r10i.xyz != vec3<i32>(0i)));
    r10i.x = t52.x;
    r10i.y = t52.y;
    r10i.z = t52.z;
    // 140: mul r1.z, r6.y, cb4[17].w
    r1.z = bitcast<f32>(r6i.y) * m.ext[17].w;
    // 141: mul r1.z, r6.w, r1.z
    r1.z = r6.w * r1.z;
    // 142: add r10.xyz, -r0.yzwy, r10.xyzx
    let t53 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t53.x);
    r10i.y = bitcast<i32>(t53.y);
    r10i.z = bitcast<i32>(t53.z);
    // 143: mad_sat r0.yzw, r1.z, r10.xxyz, r0.yyzw
    let t54 = saturate(r1.zzz * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    r0i.y = bitcast<i32>(t54.x);
    r0i.z = bitcast<i32>(t54.y);
    r0.w = t54.z;
    // 144: add r1.zw, cb4[21].xxxy, cb4[22].y
    let t55 = m.ext[21].xy + m.ext[22].yy;
    r1.z = t55.x;
    r1i.w = bitcast<i32>(t55.y);
    // 145: mul r5.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t56 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(0.5, 0.5);
    r5.z = t56.x;
    r5.w = t56.y;
    // 146: mad r1.zw, r4.zzzw, r1.zzzw, -r5.zzzw
    let t57 = r4.zw * vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + (-r5.zw);
    r1.z = t57.x;
    r1i.w = bitcast<i32>(t57.y);
    // 147: add r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t58 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + vec2<f32>(0.5, 0.5);
    r1.z = t58.x;
    r1i.w = bitcast<i32>(t58.y);
    // 148: mad r1.zw, r8.xxxy, r9.xxxy, r1.zzzw
    let t59 = r8.xy * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r1.z = t59.x;
    r1i.w = bitcast<i32>(t59.y);
    // 149: sample_indexable(texture2d) r10.xyzw, r1.zwzz, t3.xyzw, s4
    let t60 = ac_sample(line_tex, 3u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r10i.x = bitcast<i32>(t60.x);
    r10i.y = bitcast<i32>(t60.y);
    r10i.z = bitcast<i32>(t60.z);
    r10i.w = bitcast<i32>(t60.w);
    // 150: mul r1.z, r10.w, cb4[9].w
    r1.z = bitcast<f32>(r10i.w) * m.ext[9].w;
    // 151: add r4.yzw, -r0.yyzw, cb4[9].xxyz
    let t61 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[9].xyz;
    r4.y = t61.x;
    r4.z = t61.y;
    r4.w = t61.z;
    // 152: mad r0.yzw, r1.z, r4.yyzw, r0.yyzw
    let t62 = r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t62.x);
    r0i.z = bitcast<i32>(t62.y);
    r0.w = t62.z;
    // 153: mul r1.z, r10.x, cb4[12].w
    r1.z = bitcast<f32>(r10i.x) * m.ext[12].w;
    // 154: mul r1.z, r10.w, r1.z
    r1.z = bitcast<f32>(r10i.w) * r1.z;
    // 155: add r4.yzw, -r0.yyzw, cb4[12].xxyz
    let t63 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[12].xyz;
    r4.y = t63.x;
    r4.z = t63.y;
    r4.w = t63.z;
    // 156: mad r0.yzw, r1.z, r4.yyzw, r0.yyzw
    let t64 = r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t64.x);
    r0i.z = bitcast<i32>(t64.y);
    r0.w = t64.z;
    // 157: mul r1.z, r10.y, cb4[8].w
    r1.z = bitcast<f32>(r10i.y) * m.ext[8].w;
    // 158: mul r1.z, r10.w, r1.z
    r1.z = bitcast<f32>(r10i.w) * r1.z;
    // 159: add r4.yzw, -r0.yyzw, cb4[8].xxyz
    let t65 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[8].xyz;
    r4.y = t65.x;
    r4.z = t65.y;
    r4.w = t65.z;
    // 160: mad r0.yzw, r1.z, r4.yyzw, r0.yyzw
    let t66 = r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t66.x);
    r0i.z = bitcast<i32>(t66.y);
    r0.w = t66.z;
    // 161: min r1.z, r7.w, r7.x
    r1.z = min(bitcast<f32>(r7i.w), bitcast<f32>(r7i.x));
    // 162: add r1.w, cb4[7].w, l(-1.00000000e+00)
    let t67 = m.ext[7].w + -1.0;
    r1i.w = bitcast<i32>(t67);
    // 163: mad r1.w, r1.z, r1.w, l(1.00000000e+00)
    let t68 = r1.z * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t68);
    // 164: mul r2.w, r10.z, r1.w
    let t69 = bitcast<f32>(r10i.z) * bitcast<f32>(r1i.w);
    r2i.w = bitcast<i32>(t69);
    // 165: mul r2.w, r10.w, r2.w
    let t70 = bitcast<f32>(r10i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t70);
    // 166: mad_sat r1.w, r1.w, r6.z, r2.w
    let t71 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r6i.z) + bitcast<f32>(r2i.w));
    r1i.w = bitcast<i32>(t71);
    // 167: add r4.yzw, -r0.yyzw, cb4[7].xxyz
    let t72 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[7].xyz;
    r4.y = t72.x;
    r4.z = t72.y;
    r4.w = t72.z;
    // 168: mad r0.yzw, r1.w, r4.yyzw, r0.yyzw
    let t73 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t73.x);
    r0i.z = bitcast<i32>(t73.y);
    r0.w = t73.z;
    // 169: mul r4.yzw, r7.xxyz, cb4[18].xxyz
    let t74 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * m.ext[18].xyz;
    r4.y = t74.x;
    r4.z = t74.y;
    r4.w = t74.z;
    // 170: add r6.xyz, r0.yzwy, r0.yzwy
    let t75 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r6i.x = bitcast<i32>(t75.x);
    r6i.y = bitcast<i32>(t75.y);
    r6i.z = bitcast<i32>(t75.z);
    // 171: mul r7.xyz, r0.yzwy, r0.yzwy
    let t76 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r7i.x = bitcast<i32>(t76.x);
    r7i.y = bitcast<i32>(t76.y);
    r7i.z = bitcast<i32>(t76.z);
    // 172: mad r10.xyz, -r4.yzwy, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t77 = (-r4.yzw) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(1.0, 1.0, 1.0);
    r10i.x = bitcast<i32>(t77.x);
    r10i.y = bitcast<i32>(t77.y);
    r10i.z = bitcast<i32>(t77.z);
    // 173: mul r7.xyz, r7.xyzx, r10.xyzx
    let t78 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r7i.x = bitcast<i32>(t78.x);
    r7i.y = bitcast<i32>(t78.y);
    r7i.z = bitcast<i32>(t78.z);
    // 174: mad r4.yzw, r6.xxyz, r4.yyzw, r7.xxyz
    let t79 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * r4.yzw + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r4.y = t79.x;
    r4.z = t79.y;
    r4.w = t79.z;
    // 175: mul r1.z, r1.z, cb4[18].w
    r1.z = r1.z * m.ext[18].w;
    // 176: add r4.yzw, -r0.yyzw, r4.yyzw
    let t80 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + r4.yzw;
    r4.y = t80.x;
    r4.z = t80.y;
    r4.w = t80.z;
    // 177: mad_sat r0.yzw, r1.z, r4.yyzw, r0.yyzw
    let t81 = saturate(r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    r0i.y = bitcast<i32>(t81.x);
    r0i.z = bitcast<i32>(t81.y);
    r0.w = t81.z;
    // 178: add r0.yzw, -r3.xxyz, r0.yyzw
    let t82 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t82.x);
    r0i.z = bitcast<i32>(t82.y);
    r0.w = t82.z;
    // 179: mad r0.yzw, r6.w, r0.yyzw, r3.xxyz
    let t83 = r6.www * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r0i.y = bitcast<i32>(t83.x);
    r0i.z = bitcast<i32>(t83.y);
    r0.w = t83.z;
    // 180: mad r1.zw, cb4[5].zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), cb4[13].zzzw
    let t84 = m.ext[5].zw * vec2<f32>(0.5, 0.5) + m.ext[13].zw;
    r1.z = t84.x;
    r1i.w = bitcast<i32>(t84.y);
    // 181: add r1.zw, r1.zzzw, cb4[14].zzzw
    let t85 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + m.ext[14].zw;
    r1.z = t85.x;
    r1i.w = bitcast<i32>(t85.y);
    // 182: mul r3.xy, cb4[5].xyxx, cb4[14].xyxx
    let t86 = m.ext[5].xy * m.ext[14].xy;
    r3i.x = bitcast<i32>(t86.x);
    r3i.y = bitcast<i32>(t86.y);
    // 183: add r3.zw, cb4[22].zzzx, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t87 = m.ext[22].zx + vec2<f32>(-0.5, -0.5);
    r3i.z = bitcast<i32>(t87.x);
    r3.w = t87.y;
    // 184: mul r3.zw, r3.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28318548e+00, 6.28318548e+00)
    let t88 = vec2<f32>(bitcast<f32>(r3i.z), r3.w) * vec2<f32>(6.2831855, 6.2831855);
    r3i.z = bitcast<i32>(t88.x);
    r3.w = t88.y;
    // 185: sincos r6.x, r7.x, r3.z
    let t89 = sin(bitcast<f32>(r3i.z));
    r6i.x = bitcast<i32>(t89);
    let t90 = cos(bitcast<f32>(r3i.z));
    r7i.x = bitcast<i32>(t90);
    // 186: add r1.zw, r1.zzzw, r5.xxxy
    let t91 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r5i.x), r5.y);
    r1.z = t91.x;
    r1i.w = bitcast<i32>(t91.y);
    // 187: mul r4.yz, r3.xxyx, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t92 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec2<f32>(0.5, 0.5);
    r4.y = t92.x;
    r4.z = t92.y;
    // 188: mad r1.zw, r1.zzzw, r3.xxxy, -r4.yyyz
    let t93 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + (-r4.yz);
    r1.z = t93.x;
    r1i.w = bitcast<i32>(t93.y);
    // 189: mov r3.x, -r6.x
    r3i.x = (-r6i.x);
    // 190: mov r3.y, r7.x
    r3i.y = r7i.x;
    // 191: mov r3.z, r6.x
    r3i.z = r6i.x;
    // 192: dp2 r6.x, r1.zwzz, r3.yzyy
    let t94 = dot(vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r6i.x = bitcast<i32>(t94);
    // 193: dp2 r6.y, r1.zwzz, r3.xyxx
    let t95 = dot(vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r6i.y = bitcast<i32>(t95);
    // 194: add r1.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t96 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(0.5, 0.5);
    r1.z = t96.x;
    r1i.w = bitcast<i32>(t96.y);
    // 195: mad r1.zw, r8.zzzw, r9.zzzw, r1.zzzw
    let t97 = r8.zw * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r1.z = t97.x;
    r1i.w = bitcast<i32>(t97.y);
    // 196: sample_indexable(texture2d) r1.zw, r1.zwzz, t4.xyzw, s5
    let t98 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).zw;
    r1.z = t98.x;
    r1i.w = bitcast<i32>(t98.y);
    // 197: mul r2.w, r1.w, cb4[6].w
    let t99 = bitcast<f32>(r1i.w) * m.ext[6].w;
    r2i.w = bitcast<i32>(t99);
    // 198: add r3.xyz, -r0.yzwy, cb4[6].xyzx
    let t100 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[6].xyz;
    r3i.x = bitcast<i32>(t100.x);
    r3i.y = bitcast<i32>(t100.y);
    r3i.z = bitcast<i32>(t100.z);
    // 199: mad r3.xyz, r2.w, r3.xyzx, r0.yzwy
    let t101 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r3i.x = bitcast<i32>(t101.x);
    r3i.y = bitcast<i32>(t101.y);
    r3i.z = bitcast<i32>(t101.z);
    // 200: mad r4.yz, cb4[3].zzwz, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), cb4[13].zzwz
    let t102 = m.ext[3].zw * vec2<f32>(0.5, 0.5) + m.ext[13].zw;
    r4.y = t102.x;
    r4.z = t102.y;
    // 201: add r4.yz, r4.yyzy, cb4[14].zzwz
    let t103 = r4.yz + m.ext[14].zw;
    r4.y = t103.x;
    r4.z = t103.y;
    // 202: mul r5.zw, cb4[3].xxxy, cb4[14].xxxy
    let t104 = m.ext[3].xy * m.ext[14].xy;
    r5.z = t104.x;
    r5.w = t104.y;
    // 203: add r2.w, cb4[24].y, l(-5.00000000e-01)
    let t105 = m.color1.y + -0.5;
    r2i.w = bitcast<i32>(t105);
    // 204: mul r2.w, r2.w, l(6.28318548e+00)
    let t106 = bitcast<f32>(r2i.w) * 6.2831855;
    r2i.w = bitcast<i32>(t106);
    // 205: sincos r6.x, r7.x, r2.w
    let t107 = sin(bitcast<f32>(r2i.w));
    r6i.x = bitcast<i32>(t107);
    let t108 = cos(bitcast<f32>(r2i.w));
    r7i.x = bitcast<i32>(t108);
    // 206: add r4.yz, r4.yyzy, r5.xxyx
    let t109 = r4.yz + vec2<f32>(bitcast<f32>(r5i.x), r5.y);
    r4.y = t109.x;
    r4.z = t109.y;
    // 207: mul r6.yz, r5.zzwz, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t110 = r5.zw * vec2<f32>(0.5, 0.5);
    r6i.y = bitcast<i32>(t110.x);
    r6i.z = bitcast<i32>(t110.y);
    // 208: mad r4.yz, r4.yyzy, r5.zzwz, -r6.yyzy
    let t111 = r4.yz * r5.zw + (-vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r4.y = t111.x;
    r4.z = t111.y;
    // 209: mov r10.x, -r6.x
    r10i.x = (-r6i.x);
    // 210: mov r10.y, r7.x
    r10i.y = r7i.x;
    // 211: mov r10.z, r6.x
    r10i.z = r6i.x;
    // 212: dp2 r6.x, r4.yzyy, r10.yzyy
    let t112 = dot(r4.yz, vec2<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r6i.x = bitcast<i32>(t112);
    // 213: dp2 r6.y, r4.yzyy, r10.xyxx
    let t113 = dot(r4.yz, vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)));
    r6i.y = bitcast<i32>(t113);
    // 214: add r4.yz, r6.xxyx, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t114 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(0.5, 0.5);
    r4.y = t114.x;
    r4.z = t114.y;
    // 215: mad r4.yz, r8.zzwz, r9.zzwz, r4.yyzy
    let t115 = r8.zw * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + r4.yz;
    r4.y = t115.x;
    r4.z = t115.y;
    // 216: sample_indexable(texture2d) r4.yz, r4.yzyy, t5.xzwy, s6
    let t116 = ac_sample(over1_tex, 5u, r4.yz, vec4<f32>(0.0, 0.0, 0.0, 1.0)).zw;
    r4.y = t116.x;
    r4.z = t116.y;
    // 217: mul r2.w, r4.z, cb4[4].w
    let t117 = r4.z * m.ext[4].w;
    r2i.w = bitcast<i32>(t117);
    // 218: add r6.xyz, -r3.xyzx, cb4[4].xyzx
    let t118 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + m.ext[4].xyz;
    r6i.x = bitcast<i32>(t118.x);
    r6i.y = bitcast<i32>(t118.y);
    r6i.z = bitcast<i32>(t118.z);
    // 219: mad r3.xyz, r2.w, r6.xyzx, r3.xyzx
    let t119 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t119.x);
    r3i.y = bitcast<i32>(t119.y);
    r3i.z = bitcast<i32>(t119.z);
    // 220: mad r5.zw, cb4[1].zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), cb4[13].zzzw
    let t120 = m.ext[1].zw * vec2<f32>(0.5, 0.5) + m.ext[13].zw;
    r5.z = t120.x;
    r5.w = t120.y;
    // 221: add r5.zw, r5.zzzw, cb4[14].zzzw
    let t121 = r5.zw + m.ext[14].zw;
    r5.z = t121.x;
    r5.w = t121.y;
    // 222: mul r6.xy, cb4[1].xyxx, cb4[14].xyxx
    let t122 = m.ext[1].xy * m.ext[14].xy;
    r6i.x = bitcast<i32>(t122.x);
    r6i.y = bitcast<i32>(t122.y);
    // 223: sincos r7.x, r8.x, r3.w
    let t123 = sin(r3.w);
    r7i.x = bitcast<i32>(t123);
    r8.x = cos(r3.w);
    // 224: add r5.xy, r5.zwzz, r5.xyxx
    let t124 = r5.zw + vec2<f32>(bitcast<f32>(r5i.x), r5.y);
    r5i.x = bitcast<i32>(t124.x);
    r5.y = t124.y;
    // 225: mul r5.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t125 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * vec2<f32>(0.5, 0.5);
    r5.z = t125.x;
    r5.w = t125.y;
    // 226: mad r5.xy, r5.xyxx, r6.xyxx, -r5.zwzz
    let t126 = vec2<f32>(bitcast<f32>(r5i.x), r5.y) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + (-r5.zw);
    r5i.x = bitcast<i32>(t126.x);
    r5.y = t126.y;
    // 227: mov r6.x, -r7.x
    r6i.x = (-r7i.x);
    // 228: mov r6.y, r8.x
    r6i.y = bitcast<i32>(r8.x);
    // 229: mov r6.z, r7.x
    r6i.z = r7i.x;
    // 230: dp2 r7.x, r5.xyxx, r6.yzyy
    let t127 = dot(vec2<f32>(bitcast<f32>(r5i.x), r5.y), vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = bitcast<i32>(t127);
    // 231: dp2 r7.y, r5.xyxx, r6.xyxx
    let t128 = dot(vec2<f32>(bitcast<f32>(r5i.x), r5.y), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    r7i.y = bitcast<i32>(t128);
    // 232: add r5.xy, r7.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t129 = vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)) + vec2<f32>(0.5, 0.5);
    r5i.x = bitcast<i32>(t129.x);
    r5.y = t129.y;
    // 233: mad r5.xy, r8.zwzz, r9.zwzz, r5.xyxx
    let t130 = r8.zw * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec2<f32>(bitcast<f32>(r5i.x), r5.y);
    r5i.x = bitcast<i32>(t130.x);
    r5.y = t130.y;
    // 234: sample_indexable(texture2d) r5.xy, r5.xyxx, t6.zwxy, s7
    let t131 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r5i.x), r5.y), vec4<f32>(0.0, 0.0, 0.0, 1.0)).zw;
    r5i.x = bitcast<i32>(t131.x);
    r5.y = t131.y;
    // 235: mul r3.w, r5.y, cb4[2].w
    r3.w = r5.y * m.ext[2].w;
    // 236: add r6.xyz, -r3.xyzx, cb4[2].xyzx
    let t132 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + m.ext[2].xyz;
    r6i.x = bitcast<i32>(t132.x);
    r6i.y = bitcast<i32>(t132.y);
    r6i.z = bitcast<i32>(t132.z);
    // 237: mad r3.xyz, r3.w, r6.xyzx, r3.xyzx
    let t133 = r3.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t133.x);
    r3i.y = bitcast<i32>(t133.y);
    r3i.z = bitcast<i32>(t133.z);
    // 238: mul r1.z, r1.z, cb4[7].w
    r1.z = r1.z * m.ext[7].w;
    // 239: mul r1.z, r1.w, r1.z
    r1.z = bitcast<f32>(r1i.w) * r1.z;
    // 240: mul r3.w, r4.y, cb4[7].w
    r3.w = r4.y * m.ext[7].w;
    // 241: mul r3.w, r4.z, r3.w
    r3.w = r4.z * r3.w;
    // 242: mul r3.w, r3.w, cb4[4].w
    r3.w = r3.w * m.ext[4].w;
    // 243: mad r1.z, cb4[6].w, r1.z, r3.w
    r1.z = m.ext[6].w * r1.z + r3.w;
    // 244: mul r3.w, r5.x, cb4[7].w
    r3.w = bitcast<f32>(r5i.x) * m.ext[7].w;
    // 245: mul r3.w, r5.y, r3.w
    r3.w = r5.y * r3.w;
    // 246: mad r1.z, cb4[2].w, r3.w, r1.z
    r1.z = m.ext[2].w * r3.w + r1.z;
    // 247: add r4.yzw, -r3.xxyz, cb4[7].xxyz
    let t134 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + m.ext[7].xyz;
    r4.y = t134.x;
    r4.z = t134.y;
    r4.w = t134.z;
    // 248: mad r3.xyz, r1.z, r4.yzwy, r3.xyzx
    let t135 = r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t135.x);
    r3i.y = bitcast<i32>(t135.y);
    r3i.z = bitcast<i32>(t135.z);
    // 249: mad r1.z, cb4[6].w, r1.w, r2.w
    r1.z = m.ext[6].w * bitcast<f32>(r1i.w) + bitcast<f32>(r2i.w);
    // 250: mad_sat r1.z, cb4[2].w, r5.y, r1.z
    r1.z = saturate(m.ext[2].w * r5.y + r1.z);
    // 251: mul r1.z, r1.z, cb4[21].w
    r1.z = r1.z * m.ext[21].w;
    // 252: add r3.xyz, -r0.yzwy, r3.xyzx
    let t136 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t136.x);
    r3i.y = bitcast<i32>(t136.y);
    r3i.z = bitcast<i32>(t136.z);
    // 253: mad r0.yzw, r1.z, r3.xxyz, r0.yyzw
    let t137 = r1.zzz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t137.x);
    r0i.z = bitcast<i32>(t137.y);
    r0.w = t137.z;
    // 254: max r3.xyz, r0.yzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t138 = max(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(0.0, 0.0, 0.0));
    r3i.x = bitcast<i32>(t138.x);
    r3i.y = bitcast<i32>(t138.y);
    r3i.z = bitcast<i32>(t138.z);
    // 255: min r3.xyw, r3.yzyx, l(9.49999988e-01, 9.49999988e-01, 0.00000000e+00, 9.49999988e-01)
    let t139 = min(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.x)), vec3<f32>(0.95, 0.95, 0.95));
    r3i.x = bitcast<i32>(t139.x);
    r3i.y = bitcast<i32>(t139.y);
    r3.w = t139.z;
    // 256: mad r4.yzw, r3.wwxy, l(0.00000000e+00, 9.80000019e-01, 9.80000019e-01, 9.80000019e-01), l(0.00000000e+00, 9.99999978e-03, 9.99999978e-03, 9.99999978e-03)
    let t140 = vec3<f32>(r3.w, bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r4.y = t140.x;
    r4.z = t140.y;
    r4.w = t140.z;
    // 257: sample_c_lz_indexable(texture2d) r1.w, v4.xyxx, t7.x, s0, v4.z
    let t141 = ac_shadow;
    r1i.w = bitcast<i32>(t141);
    // 258: add r2.w, -cb3[27].x, l(1.00000000e+00)
    let t142 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r2i.w = bitcast<i32>(t142);
    // 259: mad r1.w, r1.w, cb3[27].x, r2.w
    let t143 = bitcast<f32>(r1i.w) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t143);
    // 260: ge r2.w, l(0.00000000e+00), v4.z
    r2i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 261: ge r5.x, v4.z, l(1.00000000e+00)
    r5i.x = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 262: or r2.w, r2.w, r5.x
    r2i.w = r2i.w | r5i.x;
    // 263: movc r1.w, r2.w, l(1.00000000e+00), r1.w
    r1i.w = select(r1i.w, bitcast<i32>(1.0), (r2i.w != i32(0i)));
    // 264: mul r1.w, r1.w, cb2[11].z
    let t144 = bitcast<f32>(r1i.w) * vec4<f32>(0.0, 0.0, 1.0, 0.0).z;
    r1i.w = bitcast<i32>(t144);
    // 265: max r2.w, cb0[7].y, cb0[7].x
    let t145 = max(ac_light_color().y, ac_light_color().x);
    r2i.w = bitcast<i32>(t145);
    // 266: max r2.w, r2.w, cb0[7].z
    let t146 = max(bitcast<f32>(r2i.w), ac_light_color().z);
    r2i.w = bitcast<i32>(t146);
    // 267: add r2.w, r2.w, l(1.00000001e-07)
    let t147 = bitcast<f32>(r2i.w) + 1.0e-7;
    r2i.w = bitcast<i32>(t147);
    // 268: div r5.xyz, cb0[7].xyzx, r2.w
    let t148 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r5i.x = bitcast<i32>(t148.x);
    r5.y = t148.y;
    r5.z = t148.z;
    // 269: dp3 r5.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r5.w = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 270: mul_sat r5.w, r5.w, l(1.00000000e+01)
    r5.w = saturate(r5.w * 10.0);
    // 271: mad r6.x, r5.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t149 = r5.w * -2.0 + 3.0;
    r6i.x = bitcast<i32>(t149);
    // 272: mul r5.w, r5.w, r5.w
    r5.w = r5.w * r5.w;
    // 273: mul r5.w, r5.w, r6.x
    r5.w = r5.w * bitcast<f32>(r6i.x);
    // 274: dp3 r6.x, cb0[6].xyzx, cb0[6].xyzx
    let t150 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r6i.x = bitcast<i32>(t150);
    // 275: max r6.x, r6.x, l(1.17549435e-38)
    let t151 = max(bitcast<f32>(r6i.x), 1.1754944e-38);
    r6i.x = bitcast<i32>(t151);
    // 276: rsq r6.x, r6.x
    let t152 = inverseSqrt(bitcast<f32>(r6i.x));
    r6i.x = bitcast<i32>(t152);
    // 277: mul r7.xyz, r6.x, cb0[6].xyzx
    let t153 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r7i.x = bitcast<i32>(t153.x);
    r7i.y = bitcast<i32>(t153.y);
    r7i.z = bitcast<i32>(t153.z);
    // 278: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 279: mad r6.xyz, cb0[6].xyzx, r6.x, -r2.xyzx
    let t154 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r6i.x = bitcast<i32>(t154.x);
    r6i.y = bitcast<i32>(t154.y);
    r6i.z = bitcast<i32>(t154.z);
    // 280: mad r6.xyz, r5.w, r6.xyzx, r2.xyzx
    let t155 = r5.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r6i.x = bitcast<i32>(t155.x);
    r6i.y = bitcast<i32>(t155.y);
    r6i.z = bitcast<i32>(t155.z);
    // 281: dp3 r5.w, v7.xyzx, v7.xyzx
    r5.w = dot(v7.xyz, v7.xyz);
    // 282: rsq r5.w, r5.w
    r5.w = inverseSqrt(r5.w);
    // 283: mul r8.xyz, r5.w, v7.xyzx
    let t156 = r5.www * v7.xyz;
    r8.x = t156.x;
    r8.y = t156.y;
    r8.z = t156.z;
    // 284: mul r9.xyz, r8.xyzx, cb4[19].xyzx
    let t157 = r8.xyz * m.ext[19].xyz;
    r9i.x = bitcast<i32>(t157.x);
    r9i.y = bitcast<i32>(t157.y);
    r9i.z = bitcast<i32>(t157.z);
    // 285: mad r8.xyz, r8.xyzx, cb4[20].xyzx, r9.xyzx
    let t158 = r8.xyz * m.ext[20].xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r8.x = t158.x;
    r8.y = t158.y;
    r8.z = t158.z;
    // 286: dp3 r5.w, r8.xyzx, r8.xyzx
    r5.w = dot(r8.xyz, r8.xyz);
    // 287: max r5.w, r5.w, l(1.17549435e-38)
    r5.w = max(r5.w, 1.1754944e-38);
    // 288: rsq r5.w, r5.w
    r5.w = inverseSqrt(r5.w);
    // 289: mul r8.xyz, r5.w, r8.xyzx
    let t159 = r5.www * r8.xyz;
    r8.x = t159.x;
    r8.y = t159.y;
    r8.z = t159.z;
    // 290: mad r2.xyz, cb4[21].z, r2.xyzx, r8.xyzx
    let t160 = m.ext[21].zzz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r8.xyz;
    r2i.x = bitcast<i32>(t160.x);
    r2i.y = bitcast<i32>(t160.y);
    r2i.z = bitcast<i32>(t160.z);
    // 291: dp3 r5.w, r2.xyzx, r2.xyzx
    r5.w = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    // 292: max r5.w, r5.w, l(1.17549435e-38)
    r5.w = max(r5.w, 1.1754944e-38);
    // 293: rsq r5.w, r5.w
    r5.w = inverseSqrt(r5.w);
    // 294: mul r2.xyz, r2.xyzx, r5.w
    let t161 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * r5.www;
    r2i.x = bitcast<i32>(t161.x);
    r2i.y = bitcast<i32>(t161.y);
    r2i.z = bitcast<i32>(t161.z);
    // 295: dp3 r5.w, r6.xyzx, r2.xyzx
    r5.w = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    // 296: add r5.w, r5.w, l(2.50000000e-01)
    r5.w = r5.w + 0.25;
    // 297: mul r6.x, r5.w, l(8.00000012e-01)
    let t162 = r5.w * 0.8;
    r6i.x = bitcast<i32>(t162);
    // 298: mov_sat r6.x, r6.x
    let t163 = saturate(bitcast<f32>(r6i.x));
    r6i.x = bitcast<i32>(t163);
    // 299: add r6.x, r6.x, l(3.00000012e-01)
    let t164 = bitcast<f32>(r6i.x) + 0.3;
    r6i.x = bitcast<i32>(t164);
    // 300: mad r6.x, r6.x, l(-7.40740716e-01), l(1.00000000e+00)
    let t165 = bitcast<f32>(r6i.x) * -0.7407407 + 1.0;
    r6i.x = bitcast<i32>(t165);
    // 301: div r1.xy, r1.xyxx, v1.w
    let t166 = r1.xy / v1.ww;
    r1.x = t166.x;
    r1.y = t166.y;
    // 302: min r6.y, cb0[11].x, cb2[11].y
    let t167 = min(vec4<f32>(0.0).x, vec4<f32>(0.0, 0.0, 1.0, 0.0).y);
    r6i.y = bitcast<i32>(t167);
    // 303: ftoi r6.y, r6.y
    r6i.y = i32(bitcast<f32>(r6i.y));
    // 304: add r9.xyz, v2.xyzx, -cb0[20].xyzx
    let t168 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r9i.x = bitcast<i32>(t168.x);
    r9i.y = bitcast<i32>(t168.y);
    r9i.z = bitcast<i32>(t168.z);
    // 305: dp3 r6.z, r9.xyzx, r9.xyzx
    let t169 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r6i.z = bitcast<i32>(t169);
    // 306: mad_sat r6.z, r6.z, cb3[31].x, cb3[31].y
    let t170 = saturate(bitcast<f32>(r6i.z) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r6i.z = bitcast<i32>(t170);
    // 307: mov r9.xyz, l(0, 0, 0, 0)
    let t171 = vec3<i32>(0i, 0i, 0i);
    r9i.x = t171.x;
    r9i.y = t171.y;
    r9i.z = t171.z;
    // 308: mov r7.w, l(0)
    r7i.w = 0i;
    // 309: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 310: uge r9.w, r7.w, r6.y
        r9i.w = select(i32(0i), i32(-1i), bitcast<u32>(r7i.w) >= bitcast<u32>(r6i.y));
        // 311: breakp_nz r9.w
        if (r9i.w != 0i) { break; }
        // 312: ushr r9.w, r7.w, l(2)
        r9i.w = bitcast<i32>(bitcast<u32>(r7i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 313: and r10.x, r7.w, l(3)
        r10i.x = r7i.w & 3i;
        // 314: dp4 r9.w, cb2[r9.w + 12].xyzw, icb[r10.x + 0].xyzw
        let t172 = dot(ac_per_draw(r9i.w + 12).xyzw, ac_eye_icb[r10i.x + 0].xyzw);
        r9i.w = bitcast<i32>(t172);
        // 315: ftoi r9.w, r9.w
        r9i.w = i32(bitcast<f32>(r9i.w));
        // 316: mad r10.xyz, -v2.xyzx, cb1[r9.w + 0].w, cb1[r9.w + 0].xyzx
        let t173 = (-v2.xyz) * vec4<f32>(0.0).www + vec4<f32>(0.0).xyz;
        r10i.x = bitcast<i32>(t173.x);
        r10i.y = bitcast<i32>(t173.y);
        r10i.z = bitcast<i32>(t173.z);
        // 317: dp3 r10.w, r10.xyzx, r10.xyzx
        let t174 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r10i.w = bitcast<i32>(t174);
        // 318: max r10.w, r10.w, l(6.10351563e-05)
        let t175 = max(bitcast<f32>(r10i.w), 6.1035156e-5);
        r10i.w = bitcast<i32>(t175);
        // 319: rsq r11.x, r10.w
        let t176 = inverseSqrt(bitcast<f32>(r10i.w));
        r11i.x = bitcast<i32>(t176);
        // 320: mul r10.xyz, r10.xyzx, r11.x
        let t177 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x));
        r10i.x = bitcast<i32>(t177.x);
        r10i.y = bitcast<i32>(t177.y);
        r10i.z = bitcast<i32>(t177.z);
        // 321: rcp r11.x, r10.w
        let t178 = 1.0 / bitcast<f32>(r10i.w);
        r11i.x = bitcast<i32>(t178);
        // 322: mul r10.w, r10.w, cb1[r9.w + 512].x
        let t179 = bitcast<f32>(r10i.w) * vec4<f32>(0.0).x;
        r10i.w = bitcast<i32>(t179);
        // 323: mad r10.w, -r10.w, r10.w, l(1.00000000e+00)
        let t180 = (-bitcast<f32>(r10i.w)) * bitcast<f32>(r10i.w) + 1.0;
        r10i.w = bitcast<i32>(t180);
        // 324: max r10.w, r10.w, l(0.00000000e+00)
        let t181 = max(bitcast<f32>(r10i.w), 0.0);
        r10i.w = bitcast<i32>(t181);
        // 325: mul r10.w, r10.w, r10.w
        let t182 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t182);
        // 326: mul r10.w, r10.w, r11.x
        let t183 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t183);
        // 327: dp3 r11.x, cb1[r9.w + 768].xyzx, r10.xyzx
        let t184 = dot(vec4<f32>(0.0).xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r11i.x = bitcast<i32>(t184);
        // 328: mad_sat r11.x, r11.x, cb1[r9.w + 512].z, cb1[r9.w + 512].w
        let t185 = saturate(bitcast<f32>(r11i.x) * vec4<f32>(0.0).z + vec4<f32>(0.0).w);
        r11i.x = bitcast<i32>(t185);
        // 329: mul r11.x, r11.x, r11.x
        let t186 = bitcast<f32>(r11i.x) * bitcast<f32>(r11i.x);
        r11i.x = bitcast<i32>(t186);
        // 330: mul r10.w, r10.w, r11.x
        let t187 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t187);
        // 331: ftoi r11.x, cb3[r9.w + 33].w
        r11i.x = i32(vec4<f32>(0.0).w);
        // 332: ige r11.y, r11.x, l(0)
        r11i.y = select(i32(0i), i32(-1i), r11i.x >= 0i);
        // 333: if_nz r11.y
        if (r11i.y != 0i) {
            // 334: ne r11.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r9.w + 33].z
            r11i.y = select(i32(0i), i32(-1i), 0.0 != vec4<f32>(0.0).z);
            // 335: if_nz r11.y
            if (r11i.y != 0i) {
                // 336: ge r11.yzw, |r10.zzzy|, |r10.xxyx|
                let t188 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) >= abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))));
                r11i.y = t188.x;
                r11i.z = t188.y;
                r11i.w = t188.z;
                // 337: and r11.y, r11.z, r11.y
                r11i.y = r11i.z & r11i.y;
                // 338: lt r12.xyz, -r10.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t189 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t189.x;
                r12i.y = t189.y;
                r12i.z = t189.z;
                // 339: movc r12.xy, r12.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t190 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r12i.x = t190.x;
                r12i.y = t190.y;
                // 340: and r11.z, r12.z, l(1065353216)
                r11i.z = r12i.z & 1065353216i;
                // 341: movc r11.z, r11.w, r12.y, r11.z
                r11i.z = select(r11i.z, r12i.y, (r11i.w != i32(0i)));
                // 342: movc r11.y, r11.y, r12.x, r11.z
                r11i.y = select(r11i.z, r12i.x, (r11i.y != i32(0i)));
                // 343: round_z r11.z, cb3[r9.w + 33].w
                let t191 = trunc(vec4<f32>(0.0).w);
                r11i.z = bitcast<i32>(t191);
                // 344: add r11.y, r11.y, r11.z
                let t192 = bitcast<f32>(r11i.y) + bitcast<f32>(r11i.z);
                r11i.y = bitcast<i32>(t192);
                // 345: ftoi r11.x, r11.y
                r11i.x = i32(bitcast<f32>(r11i.y));
                // 346: endif
            }
            // 347: ishl r11.x, r11.x, l(2)
            r11i.x = r11i.x << (bitcast<u32>(2i) & u32(31u));
            // 348: mul r12.xyzw, v2.y, cb3[r11.x + 290].xyzw
            let t193 = v2.yyyy * vec4<f32>(0.0).xyzw;
            r12i.x = bitcast<i32>(t193.x);
            r12i.y = bitcast<i32>(t193.y);
            r12i.z = bitcast<i32>(t193.z);
            r12.w = t193.w;
            // 349: mad r12.xyzw, cb3[r11.x + 289].xyzw, v2.x, r12.xyzw
            let t194 = vec4<f32>(0.0).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t194.x);
            r12i.y = bitcast<i32>(t194.y);
            r12i.z = bitcast<i32>(t194.z);
            r12.w = t194.w;
            // 350: mad r12.xyzw, cb3[r11.x + 291].xyzw, v2.z, r12.xyzw
            let t195 = vec4<f32>(0.0).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t195.x);
            r12i.y = bitcast<i32>(t195.y);
            r12i.z = bitcast<i32>(t195.z);
            r12.w = t195.w;
            // 351: add r11.xyzw, r12.xyzw, cb3[r11.x + 292].xyzw
            let t196 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + vec4<f32>(0.0).xyzw;
            r11i.x = bitcast<i32>(t196.x);
            r11i.y = bitcast<i32>(t196.y);
            r11i.z = bitcast<i32>(t196.z);
            r11i.w = bitcast<i32>(t196.w);
            // 352: div r11.xyz, r11.xyzx, r11.w
            let t197 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) / vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t197.x);
            r11i.y = bitcast<i32>(t197.y);
            r11i.z = bitcast<i32>(t197.z);
            // 353: sample_c_lz_indexable(texture2d) r11.x, r11.xyxx, t8.x, s0, r11.z
            let t198 = 1.0;
            r11i.x = bitcast<i32>(t198);
            // 354: add r11.y, l(1.00000000e+00), -cb3[r9.w + 33].x
            let t199 = 1.0 + (-vec4<f32>(0.0).x);
            r11i.y = bitcast<i32>(t199);
            // 355: mad r11.x, r11.x, cb3[r9.w + 33].x, r11.y
            let t200 = bitcast<f32>(r11i.x) * vec4<f32>(0.0).x + bitcast<f32>(r11i.y);
            r11i.x = bitcast<i32>(t200);
            // 356: ge r11.y, l(0.00000000e+00), r11.z
            r11i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r11i.z));
            // 357: ge r11.z, r11.z, l(1.00000000e+00)
            r11i.z = select(i32(0i), i32(-1i), bitcast<f32>(r11i.z) >= 1.0);
            // 358: or r11.y, r11.z, r11.y
            r11i.y = r11i.z | r11i.y;
            // 359: movc r11.x, r11.y, l(1.00000000e+00), r11.x
            r11i.x = select(r11i.x, bitcast<i32>(1.0), (r11i.y != i32(0i)));
            // 360: else
        } else {
            // 361: mov r11.x, l(1.00000000e+00)
            r11i.x = bitcast<i32>(1.0);
            // 362: endif
        }
        // 363: add r11.y, -r11.x, l(1.00000000e+00)
        let t201 = (-bitcast<f32>(r11i.x)) + 1.0;
        r11i.y = bitcast<i32>(t201);
        // 364: mad r11.x, r6.z, r11.y, r11.x
        let t202 = bitcast<f32>(r6i.z) * bitcast<f32>(r11i.y) + bitcast<f32>(r11i.x);
        r11i.x = bitcast<i32>(t202);
        // 365: and r11.y, cb2[10].x, cb1[r9.w + 1280].x
        r11i.y = bitcast<i32>(vec4<f32>(0.0).x) & bitcast<i32>(vec4<f32>(0.0).x);
        // 366: mul r10.w, r10.w, r11.x
        let t203 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t203);
        // 367: mul r11.xzw, r10.w, cb1[r9.w + 256].xxyz
        let t204 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec4<f32>(0.0).xyz;
        r11i.x = bitcast<i32>(t204.x);
        r11i.z = bitcast<i32>(t204.y);
        r11i.w = bitcast<i32>(t204.z);
        // 368: dp3_sat r9.w, r2.xyzx, r10.xyzx
        let t205 = saturate(dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))));
        r9i.w = bitcast<i32>(t205);
        // 369: mad r10.xyz, r11.xzwx, r9.w, r9.xyzx
        let t206 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r10i.x = bitcast<i32>(t206.x);
        r10i.y = bitcast<i32>(t206.y);
        r10i.z = bitcast<i32>(t206.z);
        // 370: movc r9.xyz, r11.y, r10.xyzx, r9.xyzx
        let t207 = select(r9i.xyz, r10i.xyz, (r11i.yyy != vec3<i32>(0i)));
        r9i.x = t207.x;
        r9i.y = t207.y;
        r9i.z = t207.z;
        // 371: iadd r7.w, r7.w, l(1)
        r7i.w = r7i.w + 1i;
        // 372: endloop
    }
    // 373: mov r10.xyz, l(0, 0, 0, 0)
    let t208 = vec3<i32>(0i, 0i, 0i);
    r10i.x = t208.x;
    r10i.y = t208.y;
    r10i.z = t208.z;
    // 374: mov r7.w, l(0)
    r7i.w = 0i;
    // 375: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 376: uge r9.w, r7.w, r6.y
        r9i.w = select(i32(0i), i32(-1i), bitcast<u32>(r7i.w) >= bitcast<u32>(r6i.y));
        // 377: breakp_nz r9.w
        if (r9i.w != 0i) { break; }
        // 378: ushr r9.w, r7.w, l(2)
        r9i.w = bitcast<i32>(bitcast<u32>(r7i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 379: and r10.w, r7.w, l(3)
        r10i.w = r7i.w & 3i;
        // 380: dp4 r9.w, cb2[r9.w + 12].xyzw, icb[r10.w + 0].xyzw
        let t209 = dot(ac_per_draw(r9i.w + 12).xyzw, ac_eye_icb[r10i.w + 0].xyzw);
        r9i.w = bitcast<i32>(t209);
        // 381: ftoi r9.w, r9.w
        r9i.w = i32(bitcast<f32>(r9i.w));
        // 382: mad r11.xyz, -v2.xyzx, cb1[r9.w + 0].w, cb1[r9.w + 0].xyzx
        let t210 = (-v2.xyz) * vec4<f32>(0.0).www + vec4<f32>(0.0).xyz;
        r11i.x = bitcast<i32>(t210.x);
        r11i.y = bitcast<i32>(t210.y);
        r11i.z = bitcast<i32>(t210.z);
        // 383: dp3 r10.w, r11.xyzx, r11.xyzx
        let t211 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r10i.w = bitcast<i32>(t211);
        // 384: max r10.w, r10.w, l(6.10351563e-05)
        let t212 = max(bitcast<f32>(r10i.w), 6.1035156e-5);
        r10i.w = bitcast<i32>(t212);
        // 385: rsq r11.w, r10.w
        let t213 = inverseSqrt(bitcast<f32>(r10i.w));
        r11i.w = bitcast<i32>(t213);
        // 386: mul r11.xyz, r11.w, r11.xyzx
        let t214 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
        r11i.x = bitcast<i32>(t214.x);
        r11i.y = bitcast<i32>(t214.y);
        r11i.z = bitcast<i32>(t214.z);
        // 387: rcp r11.w, r10.w
        let t215 = 1.0 / bitcast<f32>(r10i.w);
        r11i.w = bitcast<i32>(t215);
        // 388: mul r10.w, r10.w, cb1[r9.w + 512].x
        let t216 = bitcast<f32>(r10i.w) * vec4<f32>(0.0).x;
        r10i.w = bitcast<i32>(t216);
        // 389: mad r10.w, -r10.w, r10.w, l(1.00000000e+00)
        let t217 = (-bitcast<f32>(r10i.w)) * bitcast<f32>(r10i.w) + 1.0;
        r10i.w = bitcast<i32>(t217);
        // 390: max r10.w, r10.w, l(0.00000000e+00)
        let t218 = max(bitcast<f32>(r10i.w), 0.0);
        r10i.w = bitcast<i32>(t218);
        // 391: mul r10.w, r10.w, r10.w
        let t219 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t219);
        // 392: mul r10.w, r10.w, r11.w
        let t220 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t220);
        // 393: dp3 r11.w, cb1[r9.w + 768].xyzx, r11.xyzx
        let t221 = dot(vec4<f32>(0.0).xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r11i.w = bitcast<i32>(t221);
        // 394: mad_sat r11.w, r11.w, cb1[r9.w + 512].z, cb1[r9.w + 512].w
        let t222 = saturate(bitcast<f32>(r11i.w) * vec4<f32>(0.0).z + vec4<f32>(0.0).w);
        r11i.w = bitcast<i32>(t222);
        // 395: mul r11.w, r11.w, r11.w
        let t223 = bitcast<f32>(r11i.w) * bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t223);
        // 396: mul r10.w, r10.w, r11.w
        let t224 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t224);
        // 397: ftoi r11.w, cb3[r9.w + 33].w
        r11i.w = i32(vec4<f32>(0.0).w);
        // 398: ige r12.x, r11.w, l(0)
        r12i.x = select(i32(0i), i32(-1i), r11i.w >= 0i);
        // 399: if_nz r12.x
        if (r12i.x != 0i) {
            // 400: ne r12.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r9.w + 33].z
            r12i.x = select(i32(0i), i32(-1i), 0.0 != vec4<f32>(0.0).z);
            // 401: if_nz r12.x
            if (r12i.x != 0i) {
                // 402: ge r12.xyz, |r11.zzyz|, |r11.xyxx|
                let t225 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.z), bitcast<f32>(r11i.y))) >= abs(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))));
                r12i.x = t225.x;
                r12i.y = t225.y;
                r12i.z = t225.z;
                // 403: and r12.x, r12.y, r12.x
                r12i.x = r12i.y & r12i.x;
                // 404: lt r13.xyz, -r11.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t226 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r13i.x = t226.x;
                r13i.y = t226.y;
                r13i.z = t226.z;
                // 405: movc r12.yw, r13.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t227 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r13i.xy != vec2<i32>(0i)));
                r12i.y = t227.x;
                r12.w = bitcast<f32>(t227.y);
                // 406: and r13.x, r13.z, l(1065353216)
                r13i.x = r13i.z & 1065353216i;
                // 407: movc r12.z, r12.z, r12.w, r13.x
                r12i.z = select(r13i.x, bitcast<i32>(r12.w), (r12i.z != i32(0i)));
                // 408: movc r12.x, r12.x, r12.y, r12.z
                r12i.x = select(r12i.z, r12i.y, (r12i.x != i32(0i)));
                // 409: round_z r12.y, cb3[r9.w + 33].w
                let t228 = trunc(vec4<f32>(0.0).w);
                r12i.y = bitcast<i32>(t228);
                // 410: add r12.x, r12.x, r12.y
                let t229 = bitcast<f32>(r12i.x) + bitcast<f32>(r12i.y);
                r12i.x = bitcast<i32>(t229);
                // 411: ftoi r11.w, r12.x
                r11i.w = i32(bitcast<f32>(r12i.x));
                // 412: endif
            }
            // 413: ishl r11.w, r11.w, l(2)
            r11i.w = r11i.w << (bitcast<u32>(2i) & u32(31u));
            // 414: mul r12.xyzw, v2.y, cb3[r11.w + 290].xyzw
            let t230 = v2.yyyy * vec4<f32>(0.0).xyzw;
            r12i.x = bitcast<i32>(t230.x);
            r12i.y = bitcast<i32>(t230.y);
            r12i.z = bitcast<i32>(t230.z);
            r12.w = t230.w;
            // 415: mad r12.xyzw, cb3[r11.w + 289].xyzw, v2.x, r12.xyzw
            let t231 = vec4<f32>(0.0).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t231.x);
            r12i.y = bitcast<i32>(t231.y);
            r12i.z = bitcast<i32>(t231.z);
            r12.w = t231.w;
            // 416: mad r12.xyzw, cb3[r11.w + 291].xyzw, v2.z, r12.xyzw
            let t232 = vec4<f32>(0.0).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t232.x);
            r12i.y = bitcast<i32>(t232.y);
            r12i.z = bitcast<i32>(t232.z);
            r12.w = t232.w;
            // 417: add r12.xyzw, r12.xyzw, cb3[r11.w + 292].xyzw
            let t233 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + vec4<f32>(0.0).xyzw;
            r12i.x = bitcast<i32>(t233.x);
            r12i.y = bitcast<i32>(t233.y);
            r12i.z = bitcast<i32>(t233.z);
            r12.w = t233.w;
            // 418: div r12.xyz, r12.xyzx, r12.w
            let t234 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) / r12.www;
            r12i.x = bitcast<i32>(t234.x);
            r12i.y = bitcast<i32>(t234.y);
            r12i.z = bitcast<i32>(t234.z);
            // 419: sample_c_lz_indexable(texture2d) r11.w, r12.xyxx, t8.x, s0, r12.z
            let t235 = 1.0;
            r11i.w = bitcast<i32>(t235);
            // 420: add r12.x, l(1.00000000e+00), -cb3[r9.w + 33].x
            let t236 = 1.0 + (-vec4<f32>(0.0).x);
            r12i.x = bitcast<i32>(t236);
            // 421: mad r11.w, r11.w, cb3[r9.w + 33].x, r12.x
            let t237 = bitcast<f32>(r11i.w) * vec4<f32>(0.0).x + bitcast<f32>(r12i.x);
            r11i.w = bitcast<i32>(t237);
            // 422: ge r12.x, l(0.00000000e+00), r12.z
            r12i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r12i.z));
            // 423: ge r12.y, r12.z, l(1.00000000e+00)
            r12i.y = select(i32(0i), i32(-1i), bitcast<f32>(r12i.z) >= 1.0);
            // 424: or r12.x, r12.y, r12.x
            r12i.x = r12i.y | r12i.x;
            // 425: movc r11.w, r12.x, l(1.00000000e+00), r11.w
            r11i.w = select(r11i.w, bitcast<i32>(1.0), (r12i.x != i32(0i)));
            // 426: else
        } else {
            // 427: mov r11.w, l(1.00000000e+00)
            r11i.w = bitcast<i32>(1.0);
            // 428: endif
        }
        // 429: add r12.x, -r11.w, l(1.00000000e+00)
        let t238 = (-bitcast<f32>(r11i.w)) + 1.0;
        r12i.x = bitcast<i32>(t238);
        // 430: mad r11.w, r6.z, r12.x, r11.w
        let t239 = bitcast<f32>(r6i.z) * bitcast<f32>(r12i.x) + bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t239);
        // 431: and r12.x, cb2[10].x, cb1[r9.w + 1280].x
        r12i.x = bitcast<i32>(vec4<f32>(0.0).x) & bitcast<i32>(vec4<f32>(0.0).x);
        // 432: mul r10.w, r10.w, r11.w
        let t240 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t240);
        // 433: mul r12.yzw, r10.w, cb1[r9.w + 256].xxyz
        let t241 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec4<f32>(0.0).xyz;
        r12i.y = bitcast<i32>(t241.x);
        r12i.z = bitcast<i32>(t241.y);
        r12.w = t241.z;
        // 434: dp3 r9.w, r11.xyzx, r2.xyzx
        let t242 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
        r9i.w = bitcast<i32>(t242);
        // 435: mad r9.w, r9.w, l(5.00000000e-01), l(5.00000000e-01)
        let t243 = bitcast<f32>(r9i.w) * 0.5 + 0.5;
        r9i.w = bitcast<i32>(t243);
        // 436: mad r11.xyz, r9.w, r12.yzwy, r10.xyzx
        let t244 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r11i.x = bitcast<i32>(t244.x);
        r11i.y = bitcast<i32>(t244.y);
        r11i.z = bitcast<i32>(t244.z);
        // 437: movc r10.xyz, r12.x, r11.xyzx, r10.xyzx
        let t245 = select(r10i.xyz, r11i.xyz, (r12i.xxx != vec3<i32>(0i)));
        r10i.x = t245.x;
        r10i.y = t245.y;
        r10i.z = t245.z;
        // 438: iadd r7.w, r7.w, l(1)
        r7i.w = r7i.w + 1i;
        // 439: endloop
    }
    // 440: add r10.xyz, -r9.xyzx, r10.xyzx
    let t246 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t246.x);
    r10i.y = bitcast<i32>(t246.y);
    r10i.z = bitcast<i32>(t246.z);
    // 441: mad r9.xyz, r10.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r9.xyzx
    let t247 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t247.x);
    r9i.y = bitcast<i32>(t247.y);
    r9i.z = bitcast<i32>(t247.z);
    // 442: log r10.xyz, r9.xyzx
    let t248 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r10i.x = bitcast<i32>(t248.x);
    r10i.y = bitcast<i32>(t248.y);
    r10i.z = bitcast<i32>(t248.z);
    // 443: mul r10.xyz, r10.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t249 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r10i.x = bitcast<i32>(t249.x);
    r10i.y = bitcast<i32>(t249.y);
    r10i.z = bitcast<i32>(t249.z);
    // 444: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t250 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t250.x);
    r10i.y = bitcast<i32>(t250.y);
    r10i.z = bitcast<i32>(t250.z);
    // 445: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t251 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t251.x);
    r10i.y = bitcast<i32>(t251.y);
    r10i.z = bitcast<i32>(t251.z);
    // 446: mov_sat r9.xyz, r9.xyzx
    let t252 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t252.x);
    r9i.y = bitcast<i32>(t252.y);
    r9i.z = bitcast<i32>(t252.z);
    // 447: add r9.xyz, r10.xyzx, r9.xyzx
    let t253 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t253.x);
    r9i.y = bitcast<i32>(t253.y);
    r9i.z = bitcast<i32>(t253.z);
    // 448: dp3 r6.y, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t254 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r6i.y = bitcast<i32>(t254);
    // 449: add r6.z, -r6.x, l(1.00000000e+00)
    let t255 = (-bitcast<f32>(r6i.x)) + 1.0;
    r6i.z = bitcast<i32>(t255);
    // 450: mad_sat r6.z, r1.w, r6.z, r6.y
    let t256 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r6i.z) + bitcast<f32>(r6i.y));
    r6i.z = bitcast<i32>(t256);
    // 451: max r10.xyz, r5.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t257 = max(vec3<f32>(bitcast<f32>(r5i.x), r5.y, r5.z), vec3<f32>(0.01, 0.01, 0.01));
    r10i.x = bitcast<i32>(t257.x);
    r10i.y = bitcast<i32>(t257.y);
    r10i.z = bitcast<i32>(t257.z);
    // 452: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t258 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t258.x);
    r10i.y = bitcast<i32>(t258.y);
    r10i.z = bitcast<i32>(t258.z);
    // 453: dp3 r7.w, r10.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t259 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r7i.w = bitcast<i32>(t259);
    // 454: ge r9.w, r10.y, r10.z
    r9i.w = select(i32(0i), i32(-1i), bitcast<f32>(r10i.y) >= bitcast<f32>(r10i.z));
    // 455: and r9.w, r9.w, l(1065353216)
    r9i.w = r9i.w & 1065353216i;
    // 456: add r11.xy, -r10.zyzz, r10.yzyy
    let t260 = (-vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) + vec2<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r11i.x = bitcast<i32>(t260.x);
    r11i.y = bitcast<i32>(t260.y);
    // 457: mad r11.xy, r9.w, r11.xyxx, r10.zyzz
    let t261 = vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) + vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y));
    r11i.x = bitcast<i32>(t261.x);
    r11i.y = bitcast<i32>(t261.y);
    // 458: ge r9.w, r10.x, r11.x
    r9i.w = select(i32(0i), i32(-1i), bitcast<f32>(r10i.x) >= bitcast<f32>(r11i.x));
    // 459: and r9.w, r9.w, l(1065353216)
    r9i.w = r9i.w & 1065353216i;
    // 460: mov r11.z, r10.x
    r11i.z = r10i.x;
    // 461: add r12.xyz, -r11.xyzx, r11.zyxz
    let t262 = (-vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z))) + vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x));
    r12i.x = bitcast<i32>(t262.x);
    r12i.y = bitcast<i32>(t262.y);
    r12i.z = bitcast<i32>(t262.z);
    // 462: mad r11.xyz, r9.w, r12.xyzx, r11.xyzx
    let t263 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t263.x);
    r11i.y = bitcast<i32>(t263.y);
    r11i.z = bitcast<i32>(t263.z);
    // 463: min r9.w, r11.y, r11.z
    let t264 = min(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r9i.w = bitcast<i32>(t264);
    // 464: add r9.w, -r9.w, r11.x
    let t265 = (-bitcast<f32>(r9i.w)) + bitcast<f32>(r11i.x);
    r9i.w = bitcast<i32>(t265);
    // 465: add r10.w, r11.x, l(1.00000001e-10)
    let t266 = bitcast<f32>(r11i.x) + 1.0e-10;
    r10i.w = bitcast<i32>(t266);
    // 466: div r9.w, r9.w, r10.w
    let t267 = bitcast<f32>(r9i.w) / bitcast<f32>(r10i.w);
    r9i.w = bitcast<i32>(t267);
    // 467: mad r7.w, r7.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t268 = bitcast<f32>(r7i.w) * -0.3 + 0.3;
    r7i.w = bitcast<i32>(t268);
    // 468: max r2.w, r2.w, l(0.00000000e+00)
    let t269 = max(bitcast<f32>(r2i.w), 0.0);
    r2i.w = bitcast<i32>(t269);
    // 469: max r7.w, r2.w, r7.w
    let t270 = max(bitcast<f32>(r2i.w), bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t270);
    // 470: mul r10.xyz, r7.w, r10.xyzx
    let t271 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t271.x);
    r10i.y = bitcast<i32>(t271.y);
    r10i.z = bitcast<i32>(t271.z);
    // 471: mad r7.w, r9.w, l(2.50000000e-01), l(1.00000000e+00)
    let t272 = bitcast<f32>(r9i.w) * 0.25 + 1.0;
    r7i.w = bitcast<i32>(t272);
    // 472: mul r10.xyz, r7.w, r10.xyzx
    let t273 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t273.x);
    r10i.y = bitcast<i32>(t273.y);
    r10i.z = bitcast<i32>(t273.z);
    // 473: log r11.xyz, r10.xyzx
    let t274 = log2(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r11i.x = bitcast<i32>(t274.x);
    r11i.y = bitcast<i32>(t274.y);
    r11i.z = bitcast<i32>(t274.z);
    // 474: mul r12.xyz, r11.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t275 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r12i.x = bitcast<i32>(t275.x);
    r12i.y = bitcast<i32>(t275.y);
    r12i.z = bitcast<i32>(t275.z);
    // 475: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t276 = max(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r12i.x = bitcast<i32>(t276.x);
    r12i.y = bitcast<i32>(t276.y);
    r12i.z = bitcast<i32>(t276.z);
    // 476: min r12.xyz, r12.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t277 = min(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r12i.x = bitcast<i32>(t277.x);
    r12i.y = bitcast<i32>(t277.y);
    r12i.z = bitcast<i32>(t277.z);
    // 477: mov_sat r10.xyz, r10.xyzx
    let t278 = saturate(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r10i.x = bitcast<i32>(t278.x);
    r10i.y = bitcast<i32>(t278.y);
    r10i.z = bitcast<i32>(t278.z);
    // 478: add r12.xyz, r12.xyzx, r10.xyzx
    let t279 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r12i.x = bitcast<i32>(t279.x);
    r12i.y = bitcast<i32>(t279.y);
    r12i.z = bitcast<i32>(t279.z);
    // 479: dp3 r7.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t280 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t280);
    // 480: mad r10.w, r6.z, l(6.99999988e-01), l(3.00000012e-01)
    let t281 = bitcast<f32>(r6i.z) * 0.7 + 0.3;
    r10i.w = bitcast<i32>(t281);
    // 481: mad r7.w, r7.w, l(8.00000012e-01), l(2.00000003e-01)
    let t282 = bitcast<f32>(r7i.w) * 0.8 + 0.2;
    r7i.w = bitcast<i32>(t282);
    // 482: mul r7.w, r7.w, r10.w
    let t283 = bitcast<f32>(r7i.w) * bitcast<f32>(r10i.w);
    r7i.w = bitcast<i32>(t283);
    // 483: min r13.xy, r7.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t284 = min(vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)), vec2<f32>(1.0, 10.0));
    r13i.x = bitcast<i32>(t284.x);
    r13i.y = bitcast<i32>(t284.y);
    // 484: mad r14.xyzw, r13.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r14 = vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 485: add r7.w, r13.y, l(-1.00000000e+00)
    let t285 = bitcast<f32>(r13i.y) + -1.0;
    r7i.w = bitcast<i32>(t285);
    // 486: mul r7.w, r7.w, l(1.11111112e-01)
    let t286 = bitcast<f32>(r7i.w) * 0.11111111;
    r7i.w = bitcast<i32>(t286);
    // 487: max r7.w, r7.w, l(0.00000000e+00)
    let t287 = max(bitcast<f32>(r7i.w), 0.0);
    r7i.w = bitcast<i32>(t287);
    // 488: add r13.yzw, -r14.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t288 = (-r14.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13i.y = bitcast<i32>(t288.x);
    r13i.z = bitcast<i32>(t288.y);
    r13.w = t288.z;
    // 489: mad r13.yzw, r7.w, r13.yyzw, r14.xxyz
    let t289 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w) + r14.xyz;
    r13i.y = bitcast<i32>(t289.x);
    r13i.z = bitcast<i32>(t289.y);
    r13.w = t289.z;
    // 490: add r7.w, r4.z, r4.y
    let t290 = r4.z + r4.y;
    r7i.w = bitcast<i32>(t290);
    // 491: add r7.w, r4.w, r7.w
    let t291 = r4.w + bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t291);
    // 492: mad r7.w, r7.w, l(-6.66666701e-02), l(2.00000003e-01)
    let t292 = bitcast<f32>(r7i.w) * -0.06666667 + 0.2;
    r7i.w = bitcast<i32>(t292);
    // 493: add r13.yzw, r7.w, r13.yyzw
    let t293 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w);
    r13i.y = bitcast<i32>(t293.x);
    r13i.z = bitcast<i32>(t293.y);
    r13.w = t293.z;
    // 494: mov_sat r0.x, r0.x
    let t294 = saturate(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t294);
    // 495: ge r7.w, r3.x, r3.y
    r7i.w = select(i32(0i), i32(-1i), bitcast<f32>(r3i.x) >= bitcast<f32>(r3i.y));
    // 496: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 497: mov r15.xy, r3.yxyy
    let t295 = r3i.yx;
    r15i.x = t295.x;
    r15i.y = t295.y;
    // 498: mov r15.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t296 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r15.z = bitcast<f32>(t296.x);
    r15i.w = t296.y;
    // 499: add r16.xy, r3.xyxx, -r15.xyxx
    let t297 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + (-vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)));
    r16.x = t297.x;
    r16.y = t297.y;
    // 500: mov r16.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t298 = vec2<f32>(1.0, -1.0);
    r16.z = t298.x;
    r16.w = t298.y;
    // 501: mad r15.xyzw, r7.w, r16.xyzw, r15.xyzw
    let t299 = vec4<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r16.xyzw + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t299.x);
    r15i.y = bitcast<i32>(t299.y);
    r15.z = t299.z;
    r15i.w = bitcast<i32>(t299.w);
    // 502: ge r7.w, r3.w, r15.x
    r7i.w = select(i32(0i), i32(-1i), r3.w >= bitcast<f32>(r15i.x));
    // 503: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 504: mov r3.xyz, r15.xywx
    let t300 = r15i.xyw;
    r3i.x = t300.x;
    r3i.y = t300.y;
    r3i.z = t300.z;
    // 505: mov r15.xyw, r3.wywx
    let t301 = vec3<i32>(bitcast<i32>(r3.w), r3i.y, r3i.x);
    r15i.x = t301.x;
    r15i.y = t301.y;
    r15i.w = t301.z;
    // 506: add r15.xyzw, -r3.xyzw, r15.xyzw
    let t302 = (-vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w)) + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t302.x);
    r15i.y = bitcast<i32>(t302.y);
    r15.z = t302.z;
    r15i.w = bitcast<i32>(t302.w);
    // 507: mad r3.xyzw, r7.w, r15.xyzw, r3.xyzw
    let t303 = vec4<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)) + vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r3i.x = bitcast<i32>(t303.x);
    r3i.y = bitcast<i32>(t303.y);
    r3i.z = bitcast<i32>(t303.z);
    r3.w = t303.w;
    // 508: min r7.w, r3.y, r3.w
    let t304 = min(bitcast<f32>(r3i.y), r3.w);
    r7i.w = bitcast<i32>(t304);
    // 509: add r7.w, r3.x, -r7.w
    let t305 = bitcast<f32>(r3i.x) + (-bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t305);
    // 510: add r3.y, -r3.y, r3.w
    let t306 = (-bitcast<f32>(r3i.y)) + r3.w;
    r3i.y = bitcast<i32>(t306);
    // 511: mad r3.w, r7.w, l(6.00000000e+00), l(1.00000001e-10)
    r3.w = bitcast<f32>(r7i.w) * 6.0 + 1.0e-10;
    // 512: div r3.y, r3.y, r3.w
    let t307 = bitcast<f32>(r3i.y) / r3.w;
    r3i.y = bitcast<i32>(t307);
    // 513: add r3.y, r3.y, r3.z
    let t308 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.z);
    r3i.y = bitcast<i32>(t308);
    // 514: add r3.z, r3.x, l(1.00000001e-10)
    let t309 = bitcast<f32>(r3i.x) + 1.0e-10;
    r3i.z = bitcast<i32>(t309);
    // 515: div r3.z, r7.w, r3.z
    let t310 = bitcast<f32>(r7i.w) / bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t310);
    // 516: mul r3.w, r3.x, l(5.00000000e+01)
    r3.w = bitcast<f32>(r3i.x) * 50.0;
    // 517: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 518: mad r7.w, r3.z, l(5.00000000e-01), l(5.00000000e-01)
    let t311 = bitcast<f32>(r3i.z) * 0.5 + 0.5;
    r7i.w = bitcast<i32>(t311);
    // 519: mul r3.w, r3.w, r7.w
    r3.w = r3.w * bitcast<f32>(r7i.w);
    // 520: mad r3.x, r3.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t312 = bitcast<f32>(r3i.x) * -0.4 + 1.2;
    r3i.x = bitcast<i32>(t312);
    // 521: mul_sat r3.x, r3.x, r3.w
    let t313 = saturate(bitcast<f32>(r3i.x) * r3.w);
    r3i.x = bitcast<i32>(t313);
    // 522: add r14.xyz, |r3.y|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t314 = abs(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r14.x = t314.x;
    r14.y = t314.y;
    r14.z = t314.z;
    // 523: frc r14.xyz, r14.xyzx
    let t315 = fract(r14.xyz);
    r14.x = t315.x;
    r14.y = t315.y;
    r14.z = t315.z;
    // 524: mad r14.xyz, r14.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t316 = r14.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r14.x = t316.x;
    r14.y = t316.y;
    r14.z = t316.z;
    // 525: add_sat r14.xyz, |r14.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t317 = saturate(abs(r14.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r14.x = t317.x;
    r14.y = t317.y;
    r14.z = t317.z;
    // 526: add r14.xyz, r14.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t318 = r14.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r14.x = t318.x;
    r14.y = t318.y;
    r14.z = t318.z;
    // 527: mad r3.xyw, r3.x, r14.xyxz, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t319 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * r14.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r3i.x = bitcast<i32>(t319.x);
    r3i.y = bitcast<i32>(t319.y);
    r3.w = t319.z;
    // 528: add_sat r3.z, r3.z, r3.z
    let t320 = saturate(bitcast<f32>(r3i.z) + bitcast<f32>(r3i.z));
    r3i.z = bitcast<i32>(t320);
    // 529: mad r3.xyw, r3.xyxw, l(9.80000019e-01, 9.80000019e-01, 0.00000000e+00, 9.80000019e-01), l(-4.02771592e-01, -6.53496385e-01, 0.00000000e+00, -9.77401912e-01)
    let t321 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r3i.x = bitcast<i32>(t321.x);
    r3i.y = bitcast<i32>(t321.y);
    r3.w = t321.z;
    // 530: mad r3.xyz, r3.z, r3.xywx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t322 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r3i.x = bitcast<i32>(t322.x);
    r3i.y = bitcast<i32>(t322.y);
    r3i.z = bitcast<i32>(t322.z);
    // 531: mad r14.xy, r13.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t323 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r14.x = t323.x;
    r14.y = t323.y;
    // 532: mad r3.w, r5.w, l(8.00000012e-01), r14.w
    r3.w = r5.w * 0.8 + r14.w;
    // 533: add r7.w, -r14.x, l(1.00000000e+00)
    let t324 = (-r14.x) + 1.0;
    r7i.w = bitcast<i32>(t324);
    // 534: mul r3.w, r3.w, r7.w
    r3.w = r3.w * bitcast<f32>(r7i.w);
    // 535: add r7.w, r14.w, r14.w
    let t325 = r14.w + r14.w;
    r7i.w = bitcast<i32>(t325);
    // 536: div r3.w, r3.w, r7.w
    r3.w = r3.w / bitcast<f32>(r7i.w);
    // 537: add_sat r3.w, r3.w, r14.x
    r3.w = saturate(r3.w + r14.x);
    // 538: min r3.w, r13.x, r3.w
    r3.w = min(bitcast<f32>(r13i.x), r3.w);
    // 539: add r3.xyz, -r13.yzwy, r3.xyzx
    let t326 = (-vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t326.x);
    r3i.y = bitcast<i32>(t326.y);
    r3i.z = bitcast<i32>(t326.z);
    // 540: mad r3.xyz, r3.w, r3.xyzx, r13.yzwy
    let t327 = r3.www * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w);
    r3i.x = bitcast<i32>(t327.x);
    r3i.y = bitcast<i32>(t327.y);
    r3i.z = bitcast<i32>(t327.z);
    // 541: dp2 r3.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r5.xzxx
    r3.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r5i.x), r5.z));
    // 542: dp3 r7.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t328 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t328);
    // 543: mul r10.w, r0.x, l(8.00000012e-01)
    let t329 = bitcast<f32>(r0i.x) * 0.8;
    r10i.w = bitcast<i32>(t329);
    // 544: mad r3.w, r0.x, l(-6.00000024e-01), r3.w
    r3.w = bitcast<f32>(r0i.x) * -0.6 + r3.w;
    // 545: add r3.w, r3.w, l(3.00000012e-01)
    r3.w = r3.w + 0.3;
    // 546: add r14.xzw, -r3.xxyz, r7.w
    let t330 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r14.x = t330.x;
    r14.z = t330.y;
    r14.w = t330.z;
    // 547: mad r3.xyz, r3.w, r14.xzwx, r3.xyzx
    let t331 = r3.www * r14.xzw + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t331.x);
    r3i.y = bitcast<i32>(t331.y);
    r3i.z = bitcast<i32>(t331.z);
    // 548: mov r8.w, l(1.00000000e+00)
    r8.w = 1.0;
    // 549: dp4 r15.x, cb2[25].xyzw, r8.xyzw
    let t332 = dot(ac_sh(0).xyzw, r8.xyzw);
    r15i.x = bitcast<i32>(t332);
    // 550: dp4 r15.y, cb2[26].xyzw, r8.xyzw
    let t333 = dot(ac_sh(1).xyzw, r8.xyzw);
    r15i.y = bitcast<i32>(t333);
    // 551: dp4 r15.z, cb2[27].xyzw, r8.xyzw
    r15.z = dot(ac_sh(2).xyzw, r8.xyzw);
    // 552: mul r16.xyzw, r8.yzzx, r8.xyzz
    r16 = r8.yzzx * r8.xyzz;
    // 553: dp4 r17.x, cb2[28].xyzw, r16.xyzw
    r17.x = dot(ac_sh(3).xyzw, r16.xyzw);
    // 554: dp4 r17.y, cb2[29].xyzw, r16.xyzw
    r17.y = dot(ac_sh(4).xyzw, r16.xyzw);
    // 555: dp4 r17.z, cb2[30].xyzw, r16.xyzw
    r17.z = dot(ac_sh(5).xyzw, r16.xyzw);
    // 556: mul r3.w, r8.y, r8.y
    r3.w = r8.y * r8.y;
    // 557: mad r3.w, r8.x, r8.x, -r3.w
    r3.w = r8.x * r8.x + (-r3.w);
    // 558: mad r8.xyz, cb2[31].xyzx, r3.w, r17.xyzx
    let t334 = ac_sh(6).xyz * r3.www + r17.xyz;
    r8.x = t334.x;
    r8.y = t334.y;
    r8.z = t334.z;
    // 559: add r8.xyz, r8.xyzx, r15.xyzx
    let t335 = r8.xyz + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z);
    r8.x = t335.x;
    r8.y = t335.y;
    r8.z = t335.z;
    // 560: max r8.xyz, r8.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t336 = max(r8.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r8.x = t336.x;
    r8.y = t336.y;
    r8.z = t336.z;
    // 561: dp3 r3.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.w = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 562: add r14.xzw, -r8.xxyz, r3.w
    let t337 = (-r8.xyz) + r3.www;
    r14.x = t337.x;
    r14.z = t337.y;
    r14.w = t337.z;
    // 563: mad_sat r8.xyz, r14.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r8.xyzx
    let t338 = saturate(r14.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r8.xyz);
    r8.x = t338.x;
    r8.y = t338.y;
    r8.z = t338.z;
    // 564: max r11.xyz, r11.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t339 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r11i.x = bitcast<i32>(t339.x);
    r11i.y = bitcast<i32>(t339.y);
    r11i.z = bitcast<i32>(t339.z);
    // 565: min r11.xyz, r11.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t340 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r11i.x = bitcast<i32>(t340.x);
    r11i.y = bitcast<i32>(t340.y);
    r11i.z = bitcast<i32>(t340.z);
    // 566: add r10.xyz, r10.xyzx, r11.xyzx
    let t341 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r10i.x = bitcast<i32>(t341.x);
    r10i.y = bitcast<i32>(t341.y);
    r10i.z = bitcast<i32>(t341.z);
    // 567: max r3.w, r10.y, r10.x
    r3.w = max(bitcast<f32>(r10i.y), bitcast<f32>(r10i.x));
    // 568: max r3.w, r10.z, r3.w
    r3.w = max(bitcast<f32>(r10i.z), r3.w);
    // 569: min r3.w, r3.w, l(2.09999990e+00)
    r3.w = min(r3.w, 2.1);
    // 570: add r3.w, r3.w, l(-1.00000000e+00)
    r3.w = r3.w + -1.0;
    // 571: mad r3.w, r3.w, l(4.54545438e-01), l(5.00000000e-01)
    r3.w = r3.w * 0.45454544 + 0.5;
    // 572: max r3.w, r3.w, l(5.00000000e-01)
    r3.w = max(r3.w, 0.5);
    // 573: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t342 = r8.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r8.x = t342.x;
    r8.y = t342.y;
    r8.z = t342.z;
    // 574: mad r8.xyz, r3.w, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t343 = r3.www * r8.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r8.x = t343.x;
    r8.y = t343.y;
    r8.z = t343.z;
    // 575: mad r10.xyz, r8.xyzx, l(8.99999976e-01, 8.99999976e-01, 8.99999976e-01, 0.00000000e+00), l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00)
    let t344 = r8.xyz * vec3<f32>(0.9, 0.9, 0.9) + vec3<f32>(0.1, 0.1, 0.1);
    r10i.x = bitcast<i32>(t344.x);
    r10i.y = bitcast<i32>(t344.y);
    r10i.z = bitcast<i32>(t344.z);
    // 576: mul r11.xyz, r2.w, r5.xyzx
    let t345 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r5i.x), r5.y, r5.z);
    r11i.x = bitcast<i32>(t345.x);
    r11i.y = bitcast<i32>(t345.y);
    r11i.z = bitcast<i32>(t345.z);
    // 577: max r3.w, r11.y, r11.x
    r3.w = max(bitcast<f32>(r11i.y), bitcast<f32>(r11i.x));
    // 578: max r3.w, r11.z, r3.w
    r3.w = max(bitcast<f32>(r11i.z), r3.w);
    // 579: mul r3.w, r2.w, r3.w
    r3.w = bitcast<f32>(r2i.w) * r3.w;
    // 580: max r3.w, r3.w, l(0.00000000e+00)
    r3.w = max(r3.w, 0.0);
    // 581: min r3.w, r3.w, l(2.00000000e+00)
    r3.w = min(r3.w, 2.0);
    // 582: mad r3.xyz, r3.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t346 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r3i.x = bitcast<i32>(t346.x);
    r3i.y = bitcast<i32>(t346.y);
    r3i.z = bitcast<i32>(t346.z);
    // 583: add r3.w, r3.w, l(-1.00000000e+00)
    r3.w = r3.w + -1.0;
    // 584: mad r3.w, r3.w, l(2.50000000e-01), l(5.00000000e-01)
    r3.w = r3.w * 0.25 + 0.5;
    // 585: add r11.xyz, -r3.xyzx, r10.xyzx
    let t347 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r11i.x = bitcast<i32>(t347.x);
    r11i.y = bitcast<i32>(t347.y);
    r11i.z = bitcast<i32>(t347.z);
    // 586: mad r3.xyz, r3.w, r11.xyzx, r3.xyzx
    let t348 = r3.www * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t348.x);
    r3i.y = bitcast<i32>(t348.y);
    r3i.z = bitcast<i32>(t348.z);
    // 587: mad r8.xyz, r8.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t349 = r8.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r8.x = t349.x;
    r8.y = t349.y;
    r8.z = t349.z;
    // 588: dp3 r3.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.w = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 589: add r11.xyz, -r8.xyzx, r3.w
    let t350 = (-r8.xyz) + r3.www;
    r11i.x = bitcast<i32>(t350.x);
    r11i.y = bitcast<i32>(t350.y);
    r11i.z = bitcast<i32>(t350.z);
    // 590: mad r8.xyz, r11.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r8.xyzx
    let t351 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(-0.25, -0.25, -0.25) + r8.xyz;
    r8.x = t351.x;
    r8.y = t351.y;
    r8.z = t351.z;
    // 591: min r8.xyz, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t352 = min(r8.xyz, vec3<f32>(1.0, 1.0, 1.0));
    r8.x = t352.x;
    r8.y = t352.y;
    r8.z = t352.z;
    // 592: add r11.xy, r6.z, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t353 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec2<f32>(-0.7, -0.3);
    r11i.x = bitcast<i32>(t353.x);
    r11i.y = bitcast<i32>(t353.y);
    // 593: mul_sat r11.xy, r11.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t354 = saturate(vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r11i.x = bitcast<i32>(t354.x);
    r11i.y = bitcast<i32>(t354.y);
    // 594: mad r11.zw, r11.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t355 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r11i.z = bitcast<i32>(t355.x);
    r11i.w = bitcast<i32>(t355.y);
    // 595: mul r11.xy, r11.xyxx, r11.xyxx
    let t356 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y));
    r11i.x = bitcast<i32>(t356.x);
    r11i.y = bitcast<i32>(t356.y);
    // 596: mul r11.xy, r11.xyxx, r11.zwzz
    let t357 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r11i.x = bitcast<i32>(t357.x);
    r11i.y = bitcast<i32>(t357.y);
    // 597: min r11.xy, r11.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t358 = min(vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)), vec2<f32>(1.0, 1.0));
    r11i.x = bitcast<i32>(t358.x);
    r11i.y = bitcast<i32>(t358.y);
    // 598: add r3.w, r6.x, r11.x
    r3.w = bitcast<f32>(r6i.x) + bitcast<f32>(r11i.x);
    // 599: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 600: mul r6.z, r13.x, r3.w
    let t359 = bitcast<f32>(r13i.x) * r3.w;
    r6i.z = bitcast<i32>(t359);
    // 601: mul r0.x, r0.x, r6.z
    let t360 = bitcast<f32>(r0i.x) * bitcast<f32>(r6i.z);
    r0i.x = bitcast<i32>(t360);
    // 602: mul r6.z, r0.x, l(7.50000000e-01)
    let t361 = bitcast<f32>(r0i.x) * 0.75;
    r6i.z = bitcast<i32>(t361);
    // 603: mad r0.x, -r0.x, l(7.50000000e-01), l(1.00000000e+00)
    let t362 = (-bitcast<f32>(r0i.x)) * 0.75 + 1.0;
    r0i.x = bitcast<i32>(t362);
    // 604: add r3.w, -r3.w, l(1.00000000e+00)
    r3.w = (-r3.w) + 1.0;
    // 605: add r7.w, r6.y, r3.w
    let t363 = bitcast<f32>(r6i.y) + r3.w;
    r7i.w = bitcast<i32>(t363);
    // 606: min r7.w, r7.w, l(1.00000000e+00)
    let t364 = min(bitcast<f32>(r7i.w), 1.0);
    r7i.w = bitcast<i32>(t364);
    // 607: add r7.w, r7.w, l(-1.00000000e+00)
    let t365 = bitcast<f32>(r7i.w) + -1.0;
    r7i.w = bitcast<i32>(t365);
    // 608: mad r7.w, r10.w, r7.w, l(1.00000000e+00)
    let t366 = bitcast<f32>(r10i.w) * bitcast<f32>(r7i.w) + 1.0;
    r7i.w = bitcast<i32>(t366);
    // 609: mul r7.w, r13.x, r7.w
    let t367 = bitcast<f32>(r13i.x) * bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t367);
    // 610: add r14.xzw, -r3.xxyz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t368 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r14.x = t368.x;
    r14.z = t368.y;
    r14.w = t368.z;
    // 611: mad r3.xyz, r7.w, r14.xzwx, r3.xyzx
    let t369 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r14.xzw + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t369.x);
    r3i.y = bitcast<i32>(t369.y);
    r3i.z = bitcast<i32>(t369.z);
    // 612: mad r2.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r2.xyzx
    let t370 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t370.x);
    r2i.y = bitcast<i32>(t370.y);
    r2i.z = bitcast<i32>(t370.z);
    // 613: dp3 r7.w, r2.xyzx, r2.xyzx
    let t371 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r7i.w = bitcast<i32>(t371);
    // 614: max r7.w, r7.w, l(1.17549435e-38)
    let t372 = max(bitcast<f32>(r7i.w), 1.1754944e-38);
    r7i.w = bitcast<i32>(t372);
    // 615: rsq r7.w, r7.w
    let t373 = inverseSqrt(bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t373);
    // 616: mul r2.xyz, r2.xyzx, r7.w
    let t374 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r2i.x = bitcast<i32>(t374.x);
    r2i.y = bitcast<i32>(t374.y);
    r2i.z = bitcast<i32>(t374.z);
    // 617: dp3 r2.x, r7.xyzx, r2.xyzx
    let t375 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t375);
    // 618: add r2.x, r2.x, l(3.00000000e+00)
    let t376 = bitcast<f32>(r2i.x) + 3.0;
    r2i.x = bitcast<i32>(t376);
    // 619: mul_sat r2.x, r2.x, l(2.50000000e-01)
    let t377 = saturate(bitcast<f32>(r2i.x) * 0.25);
    r2i.x = bitcast<i32>(t377);
    // 620: mad r2.xyz, r12.xyzx, r2.x, -r13.yzwy
    let t378 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) + (-vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w));
    r2i.x = bitcast<i32>(t378.x);
    r2i.y = bitcast<i32>(t378.y);
    r2i.z = bitcast<i32>(t378.z);
    // 621: mad r2.xyz, r13.x, r2.xyzx, r13.yzwy
    let t379 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w);
    r2i.x = bitcast<i32>(t379.x);
    r2i.y = bitcast<i32>(t379.y);
    r2i.z = bitcast<i32>(t379.z);
    // 622: mov_sat r7.xyz, r2.xyzx
    let t380 = saturate(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r7i.x = bitcast<i32>(t380.x);
    r7i.y = bitcast<i32>(t380.y);
    r7i.z = bitcast<i32>(t380.z);
    // 623: add r14.xzw, r2.xxyz, -r7.xxyz
    let t381 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r14.x = t381.x;
    r14.z = t381.y;
    r14.w = t381.z;
    // 624: mad r7.xyz, r11.y, r14.xzwx, r7.xyzx
    let t382 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)) * r14.xzw + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t382.x);
    r7i.y = bitcast<i32>(t382.y);
    r7i.z = bitcast<i32>(t382.z);
    // 625: max r7.w, r12.y, r12.x
    let t383 = max(bitcast<f32>(r12i.y), bitcast<f32>(r12i.x));
    r7i.w = bitcast<i32>(t383);
    // 626: max r7.w, r12.z, r7.w
    let t384 = max(bitcast<f32>(r12i.z), bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t384);
    // 627: min r11.yz, r7.w, l(0.00000000e+00, 1.00000000e+01, 7.00000000e+00, 0.00000000e+00)
    let t385 = min(vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)), vec2<f32>(10.0, 7.0));
    r11i.y = bitcast<i32>(t385.x);
    r11i.z = bitcast<i32>(t385.y);
    // 628: mad r7.xyz, r10.xyzx, r14.y, r7.xyzx
    let t386 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * r14.yyy + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t386.x);
    r7i.y = bitcast<i32>(t386.y);
    r7i.z = bitcast<i32>(t386.z);
    // 629: dp3 r7.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t387 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t387);
    // 630: add r8.w, r11.y, l(-1.00000000e+00)
    r8.w = bitcast<f32>(r11i.y) + -1.0;
    // 631: add r12.xyz, -r7.xyzx, r7.w
    let t388 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r12i.x = bitcast<i32>(t388.x);
    r12i.y = bitcast<i32>(t388.y);
    r12i.z = bitcast<i32>(t388.z);
    // 632: mad r12.xyz, -r8.w, r12.xyzx, r7.xyzx
    let t389 = (-r8.www) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r12i.x = bitcast<i32>(t389.x);
    r12i.y = bitcast<i32>(t389.y);
    r12i.z = bitcast<i32>(t389.z);
    // 633: dp3 r0.y, r0.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t390 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(0.299, 0.587, 0.114));
    r0i.y = bitcast<i32>(t390);
    // 634: add r0.y, r0.y, l(-1.00000001e-01)
    let t391 = bitcast<f32>(r0i.y) + -0.1;
    r0i.y = bitcast<i32>(t391);
    // 635: mul r0.y, r0.y, l(1.28749990e+00)
    let t392 = bitcast<f32>(r0i.y) * 1.2874999;
    r0i.y = bitcast<i32>(t392);
    // 636: add r0.z, r6.w, l(-8.99999976e-01)
    let t393 = r6.w + -0.9;
    r0i.z = bitcast<i32>(t393);
    // 637: mul_sat r0.z, r0.z, l(1.11111069e+01)
    let t394 = saturate(bitcast<f32>(r0i.z) * 11.111107);
    r0i.z = bitcast<i32>(t394);
    // 638: mad r0.w, r0.z, l(-2.00000000e+00), l(3.00000000e+00)
    r0.w = bitcast<f32>(r0i.z) * -2.0 + 3.0;
    // 639: mul r0.z, r0.z, r0.z
    let t395 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t395);
    // 640: mul r0.z, r0.z, r0.w
    let t396 = bitcast<f32>(r0i.z) * r0.w;
    r0i.z = bitcast<i32>(t396);
    // 641: mul r0.w, r1.z, l(1.04999995e+00)
    r0.w = r1.z * 1.05;
    // 642: min r0.z, r0.z, l(1.00000000e+00)
    let t397 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t397);
    // 643: mul r0.z, r0.z, r0.y
    let t398 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.y);
    r0i.z = bitcast<i32>(t398);
    // 644: max r0.z, r0.w, r0.z
    let t399 = max(r0.w, bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t399);
    // 645: dp3 r1.z, r4.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r1.z = dot(r4.yzw, vec3<f32>(0.299, 0.587, 0.114));
    // 646: min r3.w, r0.z, r3.w
    r3.w = min(bitcast<f32>(r0i.z), r3.w);
    // 647: add r1.z, r1.z, l(-2.50000000e-01)
    r1.z = r1.z + -0.25;
    // 648: add_sat r1.z, r1.z, r1.z
    r1.z = saturate(r1.z + r1.z);
    // 649: mul r1.z, r1.z, r3.w
    r1.z = r1.z * r3.w;
    // 650: mul r1.z, r1.w, r1.z
    r1.z = bitcast<f32>(r1i.w) * r1.z;
    // 651: mad r1.z, r1.z, l(5.00000000e-01), l(1.00000000e+00)
    r1.z = r1.z * 0.5 + 1.0;
    // 652: mul_sat r2.xyz, r1.z, r2.xyzx
    let t400 = saturate(r1.zzz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t400.x);
    r2i.y = bitcast<i32>(t400.y);
    r2i.z = bitcast<i32>(t400.z);
    // 653: add r1.z, r2.w, l(-1.00000000e+00)
    r1.z = bitcast<f32>(r2i.w) + -1.0;
    // 654: min r1.w, r2.w, l(1.00000000e+00)
    let t401 = min(bitcast<f32>(r2i.w), 1.0);
    r1i.w = bitcast<i32>(t401);
    // 655: dp3 r2.w, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t402 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t402);
    // 656: add r14.xyz, -r2.xyzx, r2.w
    let t403 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r14.x = t403.x;
    r14.y = t403.y;
    r14.z = t403.z;
    // 657: mad r2.xyz, r1.w, r14.xyzx, r2.xyzx
    let t404 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t404.x);
    r2i.y = bitcast<i32>(t404.y);
    r2i.z = bitcast<i32>(t404.z);
    // 658: mov_sat r9.w, r9.w
    let t405 = saturate(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t405);
    // 659: dp2 r1.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r5.xzxx
    let t406 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r5i.x), r5.z));
    r1i.w = bitcast<i32>(t406);
    // 660: add r2.w, r9.w, r11.z
    let t407 = bitcast<f32>(r9i.w) + bitcast<f32>(r11i.z);
    r2i.w = bitcast<i32>(t407);
    // 661: add r1.w, r1.w, r2.w
    let t408 = bitcast<f32>(r1i.w) + bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t408);
    // 662: add r1.w, r1.w, l(-8.00000012e-01)
    let t409 = bitcast<f32>(r1i.w) + -0.8;
    r1i.w = bitcast<i32>(t409);
    // 663: mad r1.w, r1.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t410 = bitcast<f32>(r1i.w) * -0.16129033 + 1.0;
    r1i.w = bitcast<i32>(t410);
    // 664: max r1.w, r1.w, l(3.30000013e-01)
    let t411 = max(bitcast<f32>(r1i.w), 0.33);
    r1i.w = bitcast<i32>(t411);
    // 665: min r1.w, r1.w, l(1.00000000e+00)
    let t412 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t412);
    // 666: dp3 r2.w, r5.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t413 = dot(vec3<f32>(bitcast<f32>(r5i.x), r5.y, r5.z), vec3<f32>(0.8, 1.0, 0.6));
    r2i.w = bitcast<i32>(t413);
    // 667: add r2.xyz, r2.xyzx, r10.xyzx
    let t414 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r2i.x = bitcast<i32>(t414.x);
    r2i.y = bitcast<i32>(t414.y);
    r2i.z = bitcast<i32>(t414.z);
    // 668: mul_sat r2.xyz, r1.w, r2.xyzx
    let t415 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t415.x);
    r2i.y = bitcast<i32>(t415.y);
    r2i.z = bitcast<i32>(t415.z);
    // 669: mul r1.w, r13.x, r9.w
    let t416 = bitcast<f32>(r13i.x) * bitcast<f32>(r9i.w);
    r1i.w = bitcast<i32>(t416);
    // 670: mul_sat r1.w, r2.w, r1.w
    let t417 = saturate(bitcast<f32>(r2i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t417);
    // 671: add r5.xyz, -r2.xyzx, r13.yzwy
    let t418 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w);
    r5i.x = bitcast<i32>(t418.x);
    r5.y = t418.y;
    r5.z = t418.z;
    // 672: mad r2.xyw, r1.w, r5.yzyx, r2.yzyx
    let t419 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.x)) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t419.x);
    r2i.y = bitcast<i32>(t419.y);
    r2i.w = bitcast<i32>(t419.z);
    // 673: ge r1.w, r2.x, r2.y
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 674: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 675: mov r10.xy, r2.yxyy
    let t420 = r2i.yx;
    r10i.x = t420.x;
    r10i.y = t420.y;
    // 676: mov r10.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t421 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r10i.z = t421.x;
    r10i.w = t421.y;
    // 677: add r13.xy, r2.xyxx, -r10.xyxx
    let t422 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)));
    r13i.x = bitcast<i32>(t422.x);
    r13i.y = bitcast<i32>(t422.y);
    // 678: mov r13.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t423 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r13i.z = t423.x;
    r13.w = bitcast<f32>(t423.y);
    // 679: mad r10.xyzw, r1.w, r13.xyzw, r10.xyzw
    let t424 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w) + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t424.x);
    r10i.y = bitcast<i32>(t424.y);
    r10i.z = bitcast<i32>(t424.z);
    r10i.w = bitcast<i32>(t424.w);
    // 680: ge r1.w, r2.w, r10.x
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r10i.x));
    // 681: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 682: mov r2.xyz, r10.xywx
    let t425 = r10i.xyw;
    r2i.x = t425.x;
    r2i.y = t425.y;
    r2i.z = t425.z;
    // 683: mov r10.xyw, r2.wywx
    let t426 = r2i.wyx;
    r10i.x = t426.x;
    r10i.y = t426.y;
    r10i.w = t426.z;
    // 684: add r10.xyzw, -r2.xyzw, r10.xyzw
    let t427 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t427.x);
    r10i.y = bitcast<i32>(t427.y);
    r10i.z = bitcast<i32>(t427.z);
    r10i.w = bitcast<i32>(t427.w);
    // 685: mad r2.xyzw, r1.w, r10.xyzw, r2.xyzw
    let t428 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t428.x);
    r2i.y = bitcast<i32>(t428.y);
    r2i.z = bitcast<i32>(t428.z);
    r2i.w = bitcast<i32>(t428.w);
    // 686: min r1.w, r2.y, r2.w
    let t429 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r1i.w = bitcast<i32>(t429);
    // 687: add r1.w, -r1.w, r2.x
    let t430 = (-bitcast<f32>(r1i.w)) + bitcast<f32>(r2i.x);
    r1i.w = bitcast<i32>(t430);
    // 688: add r2.y, -r2.y, r2.w
    let t431 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t431);
    // 689: mad r2.w, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t432 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t432);
    // 690: div r2.y, r2.y, r2.w
    let t433 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t433);
    // 691: add r2.y, r2.y, r2.z
    let t434 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t434);
    // 692: add r2.z, r2.x, l(1.00000001e-10)
    let t435 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t435);
    // 693: div r1.w, r1.w, r2.z
    let t436 = bitcast<f32>(r1i.w) / bitcast<f32>(r2i.z);
    r1i.w = bitcast<i32>(t436);
    // 694: ge r2.z, r7.y, r7.z
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r7i.y) >= bitcast<f32>(r7i.z));
    // 695: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 696: add r2.w, -r7.z, r7.y
    let t437 = (-bitcast<f32>(r7i.z)) + bitcast<f32>(r7i.y);
    r2i.w = bitcast<i32>(t437);
    // 697: mad r2.z, r2.z, r2.w, r7.z
    let t438 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + bitcast<f32>(r7i.z);
    r2i.z = bitcast<i32>(t438);
    // 698: ge r2.w, r7.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r7i.x) >= bitcast<f32>(r2i.z));
    // 699: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 700: add r3.w, -r2.z, r7.x
    r3.w = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r7i.x);
    // 701: mad r2.z, r2.w, r3.w, r2.z
    let t439 = bitcast<f32>(r2i.w) * r3.w + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t439);
    // 702: min r2.x, r2.x, r2.z
    let t440 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t440);
    // 703: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t441 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t441.x);
    r2i.z = bitcast<i32>(t441.y);
    r2i.w = bitcast<i32>(t441.z);
    // 704: frc r2.yzw, r2.yyzw
    let t442 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t442.x);
    r2i.z = bitcast<i32>(t442.y);
    r2i.w = bitcast<i32>(t442.z);
    // 705: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t443 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t443.x);
    r2i.z = bitcast<i32>(t443.y);
    r2i.w = bitcast<i32>(t443.z);
    // 706: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t444 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t444.x);
    r2i.z = bitcast<i32>(t444.y);
    r2i.w = bitcast<i32>(t444.z);
    // 707: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t445 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t445.x);
    r2i.z = bitcast<i32>(t445.y);
    r2i.w = bitcast<i32>(t445.z);
    // 708: mad r2.yzw, r1.w, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t446 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t446.x);
    r2i.z = bitcast<i32>(t446.y);
    r2i.w = bitcast<i32>(t446.z);
    // 709: mul r1.w, r1.z, l(5.00000000e-01)
    let t447 = r1.z * 0.5;
    r1i.w = bitcast<i32>(t447);
    // 710: max r1.w, r1.w, l(0.00000000e+00)
    let t448 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t448);
    // 711: min r1.w, r1.w, l(5.00000000e-01)
    let t449 = min(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t449);
    // 712: mad r3.w, r5.w, l(8.00000012e-01), l(1.00000000e+00)
    r3.w = r5.w * 0.8 + 1.0;
    // 713: mad_sat r3.w, r3.w, l(-5.00000000e-01), l(1.00000000e+00)
    r3.w = saturate(r3.w * -0.5 + 1.0);
    // 714: add r5.x, -r3.w, r6.x
    let t450 = (-r3.w) + bitcast<f32>(r6i.x);
    r5i.x = bitcast<i32>(t450);
    // 715: mad r1.w, r1.w, r5.x, r3.w
    let t451 = bitcast<f32>(r1i.w) * bitcast<f32>(r5i.x) + r3.w;
    r1i.w = bitcast<i32>(t451);
    // 716: mov_sat r0.y, r0.y
    let t452 = saturate(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t452);
    // 717: max r0.y, r0.w, r0.y
    let t453 = max(r0.w, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t453);
    // 718: add r0.w, r0.y, l(-2.50000000e-01)
    r0.w = bitcast<f32>(r0i.y) + -0.25;
    // 719: mad r0.w, r0.w, l(-1.33333337e+00), l(1.00000000e+00)
    r0.w = r0.w * -1.3333334 + 1.0;
    // 720: max r0.w, r0.w, r1.w
    r0.w = max(r0.w, bitcast<f32>(r1i.w));
    // 721: min r0.w, r0.w, l(1.00000000e+00)
    r0.w = min(r0.w, 1.0);
    // 722: mov_sat r1.z, r1.z
    r1.z = saturate(r1.z);
    // 723: mul r1.z, r1.z, r11.x
    r1.z = r1.z * bitcast<f32>(r11i.x);
    // 724: max r0.w, r0.w, r1.z
    r0.w = max(r0.w, r1.z);
    // 725: mad r2.xyz, r2.x, r2.yzwy, -r12.xyzx
    let t454 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r2i.x = bitcast<i32>(t454.x);
    r2i.y = bitcast<i32>(t454.y);
    r2i.z = bitcast<i32>(t454.z);
    // 726: mad r2.xyz, r0.w, r2.xyzx, r12.xyzx
    let t455 = r0.www * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r2i.x = bitcast<i32>(t455.x);
    r2i.y = bitcast<i32>(t455.y);
    r2i.z = bitcast<i32>(t455.z);
    // 727: mul r5.xyz, r0.y, r9.xyzx
    let t456 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r5i.x = bitcast<i32>(t456.x);
    r5.y = t456.y;
    r5.z = t456.z;
    // 728: mad r0.y, r0.z, l(1.20000005e-01), l(9.80000019e-01)
    let t457 = bitcast<f32>(r0i.z) * 0.120000005 + 0.98;
    r0i.y = bitcast<i32>(t457);
    // 729: min r0.z, r6.y, l(1.00000000e+00)
    let t458 = min(bitcast<f32>(r6i.y), 1.0);
    r0i.z = bitcast<i32>(t458);
    // 730: max r0.y, r0.z, r0.y
    let t459 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t459);
    // 731: mad r0.xzw, r8.xxyz, r6.z, r0.x
    let t460 = r8.xyz * vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t460.x);
    r0i.z = bitcast<i32>(t460.y);
    r0.w = t460.z;
    // 732: mul r0.xzw, r3.xxyz, r0.xxzw
    let t461 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w);
    r0i.x = bitcast<i32>(t461.x);
    r0i.z = bitcast<i32>(t461.y);
    r0.w = t461.z;
    // 733: mad r0.xzw, r0.xxzw, r2.xxyz, r5.xxyz
    let t462 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r5i.x), r5.y, r5.z);
    r0i.x = bitcast<i32>(t462.x);
    r0i.z = bitcast<i32>(t462.y);
    r0.w = t462.z;
    // 734: mul r0.xzw, r0.xxzw, r4.yyzw
    let t463 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w) * r4.yzw;
    r0i.x = bitcast<i32>(t463.x);
    r0i.z = bitcast<i32>(t463.y);
    r0.w = t463.z;
    // 735: max r0.xzw, r0.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t464 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t464.x);
    r0i.z = bitcast<i32>(t464.y);
    r0.w = t464.z;
    // 736: min o0.xyz, r0.y, r0.xzwx
    let t465 = min(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w));
    o0.x = t465.x;
    o0.y = t465.y;
    o0.z = t465.z;
    // 737: mul r0.xy, r1.xyxx, cb0[22].xyxx
    let t466 = r1.xy * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t466.x);
    r0i.y = bitcast<i32>(t466.y);
    // 738: lt r0.z, cb0[21].x, l(0.00000000e+00)
    r0i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 739: mad r0.w, -r1.y, cb0[22].y, cb0[22].y
    r0.w = (-r1.y) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    // 740: movc r0.y, r0.z, r0.w, r0.y
    r0i.y = select(r0i.y, bitcast<i32>(r0.w), (r0i.z != i32(0i)));
    // 741: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t467 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t467.x);
    r0i.y = bitcast<i32>(t467.y);
    // 742: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 743: frc r0.x, |r0.x|
    let t468 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t468);
    // 744: movc r0.x, r0.z, r0.x, -r0.x
    r0i.x = select((-r0i.x), r0i.x, (r0i.z != i32(0i)));
    // 745: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 746: frc r0.y, |r0.y|
    let t469 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t469);
    // 747: movc r0.y, r0.z, r0.y, -r0.y
    r0i.y = select((-r0i.y), r0i.y, (r0i.z != i32(0i)));
    // 748: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t470 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t470.x);
    r0i.y = bitcast<i32>(t470.y);
    // 749: ftoi r0.xy, r0.xyxx
    let t471 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t471.x;
    r0i.y = t471.y;
    // 750: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 751: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 752: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t472 = 0.0625 * ac_eye_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t472);
    // 753: mov_sat r4.x, r4.x
    r4.x = saturate(r4.x);
    // 754: ge r0.x, r4.x, r0.x
    r0i.x = select(i32(0i), i32(-1i), r4.x >= bitcast<f32>(r0i.x));
    // 755: and o0.w, r0.x, l(1065353216)
    let t473 = bitcast<f32>(r0i.x & 1065353216i);
    o0.w = t473;
    // 756: discard_z r0.x
    if (r0i.x == 0i) { discard; }
    // 757: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_eye(i, front, shadow_mask(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return vec4<f32>(0.0);
}
