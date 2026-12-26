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
    let t8 = ac_sample(main_tex, 0u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(0.0)).xyzw;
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
    let sc80_sin = sin(bitcast<f32>(r0i.x));
    let sc80_cos = cos(bitcast<f32>(r0i.x));
    let t17 = sc80_sin;
    r0i.x = bitcast<i32>(t17);
    let t18 = sc80_cos;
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
    let t21 = (-bitcast<f32>(r0i.x));
    r6i.x = bitcast<i32>(t21);
    // 84: mov r6.y, r5.x
    r6i.y = r5i.x;
    // 85: mov r6.z, r0.x
    r6i.z = r0i.x;
    // 86: dp2 r7.x, r5.yzyy, r6.yzyy
    let t22 = dot(r5.yz, vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = bitcast<i32>(t22);
    // 87: dp2 r7.y, r5.yzyy, r6.xyxx
    let t23 = dot(r5.yz, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    r7i.y = bitcast<i32>(t23);
    // 88: add r5.xy, r1.zwzz, r7.xyxx
    let t24 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y));
    r5i.x = bitcast<i32>(t24.x);
    r5.y = t24.y;
    // 89: mul r0.x, cb4[23].z, l(8.99999976e-01)
    let t25 = m.ext[23].z * 0.9;
    r0i.x = bitcast<i32>(t25);
    // 90: mad r1.z, cb4[23].y, l(6.49999976e-01), cb4[13].w
    r1.z = m.ext[23].y * 0.65 + m.ext[13].w;
    // 91: add r4.z, r1.z, r5.y
    r4.z = r1.z + r5.y;
    // 92: mad r1.z, cb4[23].w, l(-2.00000000e+00), l(1.00000000e+00)
    r1.z = m.ext[23].w * -2.0 + 1.0;
    // 93: add r6.xy, cb4[13].xyxx, cb4[22].y
    let t26 = m.ext[13].xy + m.ext[22].yy;
    r6i.x = bitcast<i32>(t26.x);
    r6i.y = bitcast<i32>(t26.y);
    // 94: mul r6.zw, r6.xxxy, cb4[14].xxxy
    let t27 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * m.ext[14].xy;
    r6i.z = bitcast<i32>(t27.x);
    r6.w = t27.y;
    // 95: mad r1.zw, r6.xxxy, cb4[14].xxxy, r1.z
    let t28 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * m.ext[14].xy + r1.zz;
    r1.z = t28.x;
    r1i.w = bitcast<i32>(t28.y);
    // 96: mov r5.z, l(-2.50000000e-01)
    r5.z = -0.25;
    // 97: add r4.xyzw, r4.xzxy, r5.xzxy
    r4 = r4.xzxy + vec4<f32>(bitcast<f32>(r5i.x), r5.z, bitcast<f32>(r5i.x), r5.y);
    // 98: mul r5.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t29 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(0.5, 0.5);
    r5.z = t29.x;
    r5.w = t29.y;
    // 99: mad r1.zw, r4.xxxy, r1.zzzw, -r5.zzzw
    let t30 = r4.xy * vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + (-r5.zw);
    r1.z = t30.x;
    r1i.w = bitcast<i32>(t30.y);
    // 100: add r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t31 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + vec2<f32>(0.5, 0.5);
    r1.z = t31.x;
    r1i.w = bitcast<i32>(t31.y);
    // 101: sample_indexable(texture2d) r7.xyzw, r1.zwzz, t1.xyzw, s2
    let t32 = ac_sample(color_mask_tex, 1u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t32.x);
    r7i.y = bitcast<i32>(t32.y);
    r7i.z = bitcast<i32>(t32.z);
    r7i.w = bitcast<i32>(t32.w);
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
    let t33 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t33.x);
    r9i.y = bitcast<i32>(t33.y);
    r9i.z = bitcast<i32>(t33.z);
    // 109: mad r8.xyz, r8.xyzx, r0.y, r9.xyzx
    let t34 = r8.xyz * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r8.x = t34.x;
    r8.y = t34.y;
    r8.z = t34.z;
    // 110: mov r9.x, v6.z
    r9i.x = bitcast<i32>(v6.z);
    // 111: mov r9.y, v8.z
    r9i.y = bitcast<i32>(v8.z);
    // 112: mov r9.z, v7.z
    r9i.z = bitcast<i32>(v7.z);
    // 113: mad r0.yzw, r9.xxyz, r0.w, r8.xxyz
    let t35 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * r0.www + r8.xyz;
    r0i.y = bitcast<i32>(t35.x);
    r0i.z = bitcast<i32>(t35.y);
    r0.w = t35.z;
    // 114: dp3 r1.z, r0.yzwy, r0.yzwy
    r1.z = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    // 115: max r1.z, r1.z, l(1.17549435e-38)
    r1.z = max(r1.z, 1.1754944e-38);
    // 116: rsq r1.z, r1.z
    r1.z = inverseSqrt(r1.z);
    // 117: mul r0.yzw, r0.yyzw, r1.z
    let t36 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) * r1.zzz;
    r0i.y = bitcast<i32>(t36.x);
    r0i.z = bitcast<i32>(t36.y);
    r0.w = t36.z;
    // 118: mul r4.x, cb4[24].z, l(1.00001001e+00)
    r4.x = m.color1.z * 1.00001;
    // 119: mad r8.xyzw, cb4[24].x, l(-1.00000001e-01, -1.00000001e-01, 1.00000001e-01, 1.00000001e-01), l(5.00000007e-02, 5.00000007e-02, -5.00000007e-02, -5.00000007e-02)
    r8 = m.color1.xxxx * vec4<f32>(-0.1, -0.1, 0.1, 0.1) + vec4<f32>(0.05, 0.05, -0.05, -0.05);
    // 120: dp3 r1.z, r0.yzwy, r0.yzwy
    r1.z = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    // 121: rsq r1.z, r1.z
    r1.z = inverseSqrt(r1.z);
    // 122: mul r0.yz, r0.yyzy, r1.z
    let t37 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r1.zz;
    r0i.y = bitcast<i32>(t37.x);
    r0i.z = bitcast<i32>(t37.y);
    // 123: mad r0.w, r0.w, r1.z, l(4.19999987e-01)
    r0.w = r0.w * r1.z + 0.42;
    // 124: div r9.xyzw, r0.yzyz, r0.w
    let t38 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) / r0.wwww;
    r9i.x = bitcast<i32>(t38.x);
    r9i.y = bitcast<i32>(t38.y);
    r9i.z = bitcast<i32>(t38.z);
    r9i.w = bitcast<i32>(t38.w);
    // 125: mul r0.yz, r6.zzwz, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t39 = vec2<f32>(bitcast<f32>(r6i.z), r6.w) * vec2<f32>(0.5, 0.5);
    r0i.y = bitcast<i32>(t39.x);
    r0i.z = bitcast<i32>(t39.y);
    // 126: mad r0.yz, r4.zzwz, r6.zzwz, -r0.yyzy
    let t40 = r4.zw * vec2<f32>(bitcast<f32>(r6i.z), r6.w) + (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.y = bitcast<i32>(t40.x);
    r0i.z = bitcast<i32>(t40.y);
    // 127: add r0.yz, r0.yyzy, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t41 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(0.5, 0.5);
    r0i.y = bitcast<i32>(t41.x);
    r0i.z = bitcast<i32>(t41.y);
    // 128: mad r0.yz, r8.xxyx, r9.xxyx, r0.yyzy
    let t42 = r8.xy * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t42.x);
    r0i.z = bitcast<i32>(t42.y);
    // 129: sample_indexable(texture2d) r6.xyzw, r0.yzyy, t2.xyzw, s3
    let t43 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    r6i.x = bitcast<i32>(t43.x);
    r6i.y = bitcast<i32>(t43.y);
    r6i.z = bitcast<i32>(t43.z);
    r6.w = t43.w;
    // 130: mul r0.y, r6.x, cb4[10].w
    let t44 = bitcast<f32>(r6i.x) * m.ext[10].w;
    r0i.y = bitcast<i32>(t44);
    // 131: mul r0.y, r6.w, r0.y
    let t45 = r6.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t45);
    // 132: add r10.xyz, cb4[10].xyzx, -cb4[11].xyzx
    let t46 = m.ext[10].xyz + (-m.ext[11].xyz);
    r10i.x = bitcast<i32>(t46.x);
    r10i.y = bitcast<i32>(t46.y);
    r10i.z = bitcast<i32>(t46.z);
    // 133: mad r0.yzw, r0.y, r10.xxyz, cb4[11].xxyz
    let t47 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + m.ext[11].xyz;
    r0i.y = bitcast<i32>(t47.x);
    r0i.z = bitcast<i32>(t47.y);
    r0.w = t47.z;
    // 134: lt r10.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), cb4[17].xyzx
    let t48 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < m.ext[17].xyz);
    r10i.x = t48.x;
    r10i.y = t48.y;
    r10i.z = t48.z;
    // 135: mad r11.xyz, cb4[17].xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r0.yzwy
    let t49 = m.ext[17].xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r11i.x = bitcast<i32>(t49.x);
    r11i.y = bitcast<i32>(t49.y);
    r11i.z = bitcast<i32>(t49.z);
    // 136: add r11.xyz, r11.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t50 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r11i.x = bitcast<i32>(t50.x);
    r11i.y = bitcast<i32>(t50.y);
    r11i.z = bitcast<i32>(t50.z);
    // 137: add r12.xyz, cb4[17].xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t51 = m.ext[17].xyz + vec3<f32>(-0.5, -0.5, -0.5);
    r12i.x = bitcast<i32>(t51.x);
    r12i.y = bitcast<i32>(t51.y);
    r12i.z = bitcast<i32>(t51.z);
    // 138: mad r12.xyz, r12.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r0.yzwy
    let t52 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r12i.x = bitcast<i32>(t52.x);
    r12i.y = bitcast<i32>(t52.y);
    r12i.z = bitcast<i32>(t52.z);
    // 139: movc r10.xyz, r10.xyzx, r11.xyzx, r12.xyzx
    let t53 = select(r12i.xyz, r11i.xyz, (r10i.xyz != vec3<i32>(0i)));
    r10i.x = t53.x;
    r10i.y = t53.y;
    r10i.z = t53.z;
    // 140: mul r1.z, r6.y, cb4[17].w
    r1.z = bitcast<f32>(r6i.y) * m.ext[17].w;
    // 141: mul r1.z, r6.w, r1.z
    r1.z = r6.w * r1.z;
    // 142: add r10.xyz, -r0.yzwy, r10.xyzx
    let t54 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t54.x);
    r10i.y = bitcast<i32>(t54.y);
    r10i.z = bitcast<i32>(t54.z);
    // 143: mad_sat r0.yzw, r1.z, r10.xxyz, r0.yyzw
    let t55 = saturate(r1.zzz * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    r0i.y = bitcast<i32>(t55.x);
    r0i.z = bitcast<i32>(t55.y);
    r0.w = t55.z;
    // 144: add r1.zw, cb4[21].xxxy, cb4[22].y
    let t56 = m.ext[21].xy + m.ext[22].yy;
    r1.z = t56.x;
    r1i.w = bitcast<i32>(t56.y);
    // 145: mul r5.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t57 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(0.5, 0.5);
    r5.z = t57.x;
    r5.w = t57.y;
    // 146: mad r1.zw, r4.zzzw, r1.zzzw, -r5.zzzw
    let t58 = r4.zw * vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + (-r5.zw);
    r1.z = t58.x;
    r1i.w = bitcast<i32>(t58.y);
    // 147: add r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t59 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + vec2<f32>(0.5, 0.5);
    r1.z = t59.x;
    r1i.w = bitcast<i32>(t59.y);
    // 148: mad r1.zw, r8.xxxy, r9.xxxy, r1.zzzw
    let t60 = r8.xy * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r1.z = t60.x;
    r1i.w = bitcast<i32>(t60.y);
    // 149: sample_indexable(texture2d) r10.xyzw, r1.zwzz, t3.xyzw, s4
    let t61 = ac_sample(line_tex, 3u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(0.0)).xyzw;
    r10i.x = bitcast<i32>(t61.x);
    r10i.y = bitcast<i32>(t61.y);
    r10i.z = bitcast<i32>(t61.z);
    r10i.w = bitcast<i32>(t61.w);
    // 150: mul r1.z, r10.w, cb4[9].w
    r1.z = bitcast<f32>(r10i.w) * m.ext[9].w;
    // 151: add r4.yzw, -r0.yyzw, cb4[9].xxyz
    let t62 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[9].xyz;
    r4.y = t62.x;
    r4.z = t62.y;
    r4.w = t62.z;
    // 152: mad r0.yzw, r1.z, r4.yyzw, r0.yyzw
    let t63 = r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t63.x);
    r0i.z = bitcast<i32>(t63.y);
    r0.w = t63.z;
    // 153: mul r1.z, r10.x, cb4[12].w
    r1.z = bitcast<f32>(r10i.x) * m.ext[12].w;
    // 154: mul r1.z, r10.w, r1.z
    r1.z = bitcast<f32>(r10i.w) * r1.z;
    // 155: add r4.yzw, -r0.yyzw, cb4[12].xxyz
    let t64 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[12].xyz;
    r4.y = t64.x;
    r4.z = t64.y;
    r4.w = t64.z;
    // 156: mad r0.yzw, r1.z, r4.yyzw, r0.yyzw
    let t65 = r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t65.x);
    r0i.z = bitcast<i32>(t65.y);
    r0.w = t65.z;
    // 157: mul r1.z, r10.y, cb4[8].w
    r1.z = bitcast<f32>(r10i.y) * m.ext[8].w;
    // 158: mul r1.z, r10.w, r1.z
    r1.z = bitcast<f32>(r10i.w) * r1.z;
    // 159: add r4.yzw, -r0.yyzw, cb4[8].xxyz
    let t66 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[8].xyz;
    r4.y = t66.x;
    r4.z = t66.y;
    r4.w = t66.z;
    // 160: mad r0.yzw, r1.z, r4.yyzw, r0.yyzw
    let t67 = r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t67.x);
    r0i.z = bitcast<i32>(t67.y);
    r0.w = t67.z;
    // 161: min r1.z, r7.w, r7.x
    r1.z = min(bitcast<f32>(r7i.w), bitcast<f32>(r7i.x));
    // 162: add r1.w, cb4[7].w, l(-1.00000000e+00)
    let t68 = m.ext[7].w + -1.0;
    r1i.w = bitcast<i32>(t68);
    // 163: mad r1.w, r1.z, r1.w, l(1.00000000e+00)
    let t69 = r1.z * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t69);
    // 164: mul r2.w, r10.z, r1.w
    let t70 = bitcast<f32>(r10i.z) * bitcast<f32>(r1i.w);
    r2i.w = bitcast<i32>(t70);
    // 165: mul r2.w, r10.w, r2.w
    let t71 = bitcast<f32>(r10i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t71);
    // 166: mad_sat r1.w, r1.w, r6.z, r2.w
    let t72 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r6i.z) + bitcast<f32>(r2i.w));
    r1i.w = bitcast<i32>(t72);
    // 167: add r4.yzw, -r0.yyzw, cb4[7].xxyz
    let t73 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[7].xyz;
    r4.y = t73.x;
    r4.z = t73.y;
    r4.w = t73.z;
    // 168: mad r0.yzw, r1.w, r4.yyzw, r0.yyzw
    let t74 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t74.x);
    r0i.z = bitcast<i32>(t74.y);
    r0.w = t74.z;
    // 169: mul r4.yzw, r7.xxyz, cb4[18].xxyz
    let t75 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * m.ext[18].xyz;
    r4.y = t75.x;
    r4.z = t75.y;
    r4.w = t75.z;
    // 170: add r6.xyz, r0.yzwy, r0.yzwy
    let t76 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r6i.x = bitcast<i32>(t76.x);
    r6i.y = bitcast<i32>(t76.y);
    r6i.z = bitcast<i32>(t76.z);
    // 171: mul r7.xyz, r0.yzwy, r0.yzwy
    let t77 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r7i.x = bitcast<i32>(t77.x);
    r7i.y = bitcast<i32>(t77.y);
    r7i.z = bitcast<i32>(t77.z);
    // 172: mad r10.xyz, -r4.yzwy, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t78 = (-r4.yzw) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(1.0, 1.0, 1.0);
    r10i.x = bitcast<i32>(t78.x);
    r10i.y = bitcast<i32>(t78.y);
    r10i.z = bitcast<i32>(t78.z);
    // 173: mul r7.xyz, r7.xyzx, r10.xyzx
    let t79 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r7i.x = bitcast<i32>(t79.x);
    r7i.y = bitcast<i32>(t79.y);
    r7i.z = bitcast<i32>(t79.z);
    // 174: mad r4.yzw, r6.xxyz, r4.yyzw, r7.xxyz
    let t80 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * r4.yzw + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r4.y = t80.x;
    r4.z = t80.y;
    r4.w = t80.z;
    // 175: mul r1.z, r1.z, cb4[18].w
    r1.z = r1.z * m.ext[18].w;
    // 176: add r4.yzw, -r0.yyzw, r4.yyzw
    let t81 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + r4.yzw;
    r4.y = t81.x;
    r4.z = t81.y;
    r4.w = t81.z;
    // 177: mad_sat r0.yzw, r1.z, r4.yyzw, r0.yyzw
    let t82 = saturate(r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w));
    r0i.y = bitcast<i32>(t82.x);
    r0i.z = bitcast<i32>(t82.y);
    r0.w = t82.z;
    // 178: add r0.yzw, -r3.xxyz, r0.yyzw
    let t83 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t83.x);
    r0i.z = bitcast<i32>(t83.y);
    r0.w = t83.z;
    // 179: mad r0.yzw, r6.w, r0.yyzw, r3.xxyz
    let t84 = r6.www * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r0i.y = bitcast<i32>(t84.x);
    r0i.z = bitcast<i32>(t84.y);
    r0.w = t84.z;
    // 180: mad r1.zw, cb4[5].zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), cb4[13].zzzw
    let t85 = m.ext[5].zw * vec2<f32>(0.5, 0.5) + m.ext[13].zw;
    r1.z = t85.x;
    r1i.w = bitcast<i32>(t85.y);
    // 181: add r1.zw, r1.zzzw, cb4[14].zzzw
    let t86 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + m.ext[14].zw;
    r1.z = t86.x;
    r1i.w = bitcast<i32>(t86.y);
    // 182: mul r3.xy, cb4[5].xyxx, cb4[14].xyxx
    let t87 = m.ext[5].xy * m.ext[14].xy;
    r3i.x = bitcast<i32>(t87.x);
    r3i.y = bitcast<i32>(t87.y);
    // 183: add r3.zw, cb4[22].zzzx, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t88 = m.ext[22].zx + vec2<f32>(-0.5, -0.5);
    r3i.z = bitcast<i32>(t88.x);
    r3.w = t88.y;
    // 184: mul r3.zw, r3.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28318548e+00, 6.28318548e+00)
    let t89 = vec2<f32>(bitcast<f32>(r3i.z), r3.w) * vec2<f32>(6.2831855, 6.2831855);
    r3i.z = bitcast<i32>(t89.x);
    r3.w = t89.y;
    // 185: sincos r6.x, r7.x, r3.z
    let sc185_sin = sin(bitcast<f32>(r3i.z));
    let sc185_cos = cos(bitcast<f32>(r3i.z));
    let t90 = sc185_sin;
    r6i.x = bitcast<i32>(t90);
    let t91 = sc185_cos;
    r7i.x = bitcast<i32>(t91);
    // 186: add r1.zw, r1.zzzw, r5.xxxy
    let t92 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r5i.x), r5.y);
    r1.z = t92.x;
    r1i.w = bitcast<i32>(t92.y);
    // 187: mul r4.yz, r3.xxyx, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t93 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec2<f32>(0.5, 0.5);
    r4.y = t93.x;
    r4.z = t93.y;
    // 188: mad r1.zw, r1.zzzw, r3.xxxy, -r4.yyyz
    let t94 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + (-r4.yz);
    r1.z = t94.x;
    r1i.w = bitcast<i32>(t94.y);
    // 189: mov r3.x, -r6.x
    let t95 = (-bitcast<f32>(r6i.x));
    r3i.x = bitcast<i32>(t95);
    // 190: mov r3.y, r7.x
    r3i.y = r7i.x;
    // 191: mov r3.z, r6.x
    r3i.z = r6i.x;
    // 192: dp2 r6.x, r1.zwzz, r3.yzyy
    let t96 = dot(vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r6i.x = bitcast<i32>(t96);
    // 193: dp2 r6.y, r1.zwzz, r3.xyxx
    let t97 = dot(vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r6i.y = bitcast<i32>(t97);
    // 194: add r1.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t98 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(0.5, 0.5);
    r1.z = t98.x;
    r1i.w = bitcast<i32>(t98.y);
    // 195: mad r1.zw, r8.zzzw, r9.zzzw, r1.zzzw
    let t99 = r8.zw * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r1.z = t99.x;
    r1i.w = bitcast<i32>(t99.y);
    // 196: sample_indexable(texture2d) r1.zw, r1.zwzz, t4.xyzw, s5
    let t100 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(0.0)).zw;
    r1.z = t100.x;
    r1i.w = bitcast<i32>(t100.y);
    // 197: mul r2.w, r1.w, cb4[6].w
    let t101 = bitcast<f32>(r1i.w) * m.ext[6].w;
    r2i.w = bitcast<i32>(t101);
    // 198: add r3.xyz, -r0.yzwy, cb4[6].xyzx
    let t102 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + m.ext[6].xyz;
    r3i.x = bitcast<i32>(t102.x);
    r3i.y = bitcast<i32>(t102.y);
    r3i.z = bitcast<i32>(t102.z);
    // 199: mad r3.xyz, r2.w, r3.xyzx, r0.yzwy
    let t103 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r3i.x = bitcast<i32>(t103.x);
    r3i.y = bitcast<i32>(t103.y);
    r3i.z = bitcast<i32>(t103.z);
    // 200: mad r4.yz, cb4[3].zzwz, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), cb4[13].zzwz
    let t104 = m.ext[3].zw * vec2<f32>(0.5, 0.5) + m.ext[13].zw;
    r4.y = t104.x;
    r4.z = t104.y;
    // 201: add r4.yz, r4.yyzy, cb4[14].zzwz
    let t105 = r4.yz + m.ext[14].zw;
    r4.y = t105.x;
    r4.z = t105.y;
    // 202: mul r5.zw, cb4[3].xxxy, cb4[14].xxxy
    let t106 = m.ext[3].xy * m.ext[14].xy;
    r5.z = t106.x;
    r5.w = t106.y;
    // 203: add r2.w, cb4[24].y, l(-5.00000000e-01)
    let t107 = m.color1.y + -0.5;
    r2i.w = bitcast<i32>(t107);
    // 204: mul r2.w, r2.w, l(6.28318548e+00)
    let t108 = bitcast<f32>(r2i.w) * 6.2831855;
    r2i.w = bitcast<i32>(t108);
    // 205: sincos r6.x, r7.x, r2.w
    let sc205_sin = sin(bitcast<f32>(r2i.w));
    let sc205_cos = cos(bitcast<f32>(r2i.w));
    let t109 = sc205_sin;
    r6i.x = bitcast<i32>(t109);
    let t110 = sc205_cos;
    r7i.x = bitcast<i32>(t110);
    // 206: add r4.yz, r4.yyzy, r5.xxyx
    let t111 = r4.yz + vec2<f32>(bitcast<f32>(r5i.x), r5.y);
    r4.y = t111.x;
    r4.z = t111.y;
    // 207: mul r6.yz, r5.zzwz, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t112 = r5.zw * vec2<f32>(0.5, 0.5);
    r6i.y = bitcast<i32>(t112.x);
    r6i.z = bitcast<i32>(t112.y);
    // 208: mad r4.yz, r4.yyzy, r5.zzwz, -r6.yyzy
    let t113 = r4.yz * r5.zw + (-vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r4.y = t113.x;
    r4.z = t113.y;
    // 209: mov r10.x, -r6.x
    let t114 = (-bitcast<f32>(r6i.x));
    r10i.x = bitcast<i32>(t114);
    // 210: mov r10.y, r7.x
    r10i.y = r7i.x;
    // 211: mov r10.z, r6.x
    r10i.z = r6i.x;
    // 212: dp2 r6.x, r4.yzyy, r10.yzyy
    let t115 = dot(r4.yz, vec2<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r6i.x = bitcast<i32>(t115);
    // 213: dp2 r6.y, r4.yzyy, r10.xyxx
    let t116 = dot(r4.yz, vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)));
    r6i.y = bitcast<i32>(t116);
    // 214: add r4.yz, r6.xxyx, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t117 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(0.5, 0.5);
    r4.y = t117.x;
    r4.z = t117.y;
    // 215: mad r4.yz, r8.zzwz, r9.zzwz, r4.yyzy
    let t118 = r8.zw * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + r4.yz;
    r4.y = t118.x;
    r4.z = t118.y;
    // 216: sample_indexable(texture2d) r4.yz, r4.yzyy, t5.xzwy, s6
    let t119 = ac_sample(over1_tex, 5u, r4.yz, vec4<f32>(0.0)).zw;
    r4.y = t119.x;
    r4.z = t119.y;
    // 217: mul r2.w, r4.z, cb4[4].w
    let t120 = r4.z * m.ext[4].w;
    r2i.w = bitcast<i32>(t120);
    // 218: add r6.xyz, -r3.xyzx, cb4[4].xyzx
    let t121 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + m.ext[4].xyz;
    r6i.x = bitcast<i32>(t121.x);
    r6i.y = bitcast<i32>(t121.y);
    r6i.z = bitcast<i32>(t121.z);
    // 219: mad r3.xyz, r2.w, r6.xyzx, r3.xyzx
    let t122 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t122.x);
    r3i.y = bitcast<i32>(t122.y);
    r3i.z = bitcast<i32>(t122.z);
    // 220: mad r5.zw, cb4[1].zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), cb4[13].zzzw
    let t123 = m.ext[1].zw * vec2<f32>(0.5, 0.5) + m.ext[13].zw;
    r5.z = t123.x;
    r5.w = t123.y;
    // 221: add r5.zw, r5.zzzw, cb4[14].zzzw
    let t124 = r5.zw + m.ext[14].zw;
    r5.z = t124.x;
    r5.w = t124.y;
    // 222: mul r6.xy, cb4[1].xyxx, cb4[14].xyxx
    let t125 = m.ext[1].xy * m.ext[14].xy;
    r6i.x = bitcast<i32>(t125.x);
    r6i.y = bitcast<i32>(t125.y);
    // 223: sincos r7.x, r8.x, r3.w
    let sc223_sin = sin(r3.w);
    let sc223_cos = cos(r3.w);
    let t126 = sc223_sin;
    r7i.x = bitcast<i32>(t126);
    r8.x = sc223_cos;
    // 224: add r5.xy, r5.zwzz, r5.xyxx
    let t127 = r5.zw + vec2<f32>(bitcast<f32>(r5i.x), r5.y);
    r5i.x = bitcast<i32>(t127.x);
    r5.y = t127.y;
    // 225: mul r5.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t128 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * vec2<f32>(0.5, 0.5);
    r5.z = t128.x;
    r5.w = t128.y;
    // 226: mad r5.xy, r5.xyxx, r6.xyxx, -r5.zwzz
    let t129 = vec2<f32>(bitcast<f32>(r5i.x), r5.y) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + (-r5.zw);
    r5i.x = bitcast<i32>(t129.x);
    r5.y = t129.y;
    // 227: mov r6.x, -r7.x
    let t130 = (-bitcast<f32>(r7i.x));
    r6i.x = bitcast<i32>(t130);
    // 228: mov r6.y, r8.x
    r6i.y = bitcast<i32>(r8.x);
    // 229: mov r6.z, r7.x
    r6i.z = r7i.x;
    // 230: dp2 r7.x, r5.xyxx, r6.yzyy
    let t131 = dot(vec2<f32>(bitcast<f32>(r5i.x), r5.y), vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = bitcast<i32>(t131);
    // 231: dp2 r7.y, r5.xyxx, r6.xyxx
    let t132 = dot(vec2<f32>(bitcast<f32>(r5i.x), r5.y), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    r7i.y = bitcast<i32>(t132);
    // 232: add r5.xy, r7.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t133 = vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)) + vec2<f32>(0.5, 0.5);
    r5i.x = bitcast<i32>(t133.x);
    r5.y = t133.y;
    // 233: mad r5.xy, r8.zwzz, r9.zwzz, r5.xyxx
    let t134 = r8.zw * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec2<f32>(bitcast<f32>(r5i.x), r5.y);
    r5i.x = bitcast<i32>(t134.x);
    r5.y = t134.y;
    // 234: sample_indexable(texture2d) r5.xy, r5.xyxx, t6.zwxy, s7
    let t135 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r5i.x), r5.y), vec4<f32>(0.0)).zw;
    r5i.x = bitcast<i32>(t135.x);
    r5.y = t135.y;
    // 235: mul r3.w, r5.y, cb4[2].w
    r3.w = r5.y * m.ext[2].w;
    // 236: add r6.xyz, -r3.xyzx, cb4[2].xyzx
    let t136 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + m.ext[2].xyz;
    r6i.x = bitcast<i32>(t136.x);
    r6i.y = bitcast<i32>(t136.y);
    r6i.z = bitcast<i32>(t136.z);
    // 237: mad r3.xyz, r3.w, r6.xyzx, r3.xyzx
    let t137 = r3.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t137.x);
    r3i.y = bitcast<i32>(t137.y);
    r3i.z = bitcast<i32>(t137.z);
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
    let t138 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + m.ext[7].xyz;
    r4.y = t138.x;
    r4.z = t138.y;
    r4.w = t138.z;
    // 248: mad r3.xyz, r1.z, r4.yzwy, r3.xyzx
    let t139 = r1.zzz * r4.yzw + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t139.x);
    r3i.y = bitcast<i32>(t139.y);
    r3i.z = bitcast<i32>(t139.z);
    // 249: mad r1.z, cb4[6].w, r1.w, r2.w
    r1.z = m.ext[6].w * bitcast<f32>(r1i.w) + bitcast<f32>(r2i.w);
    // 250: mad_sat r1.z, cb4[2].w, r5.y, r1.z
    r1.z = saturate(m.ext[2].w * r5.y + r1.z);
    // 251: mul r1.z, r1.z, cb4[21].w
    r1.z = r1.z * m.ext[21].w;
    // 252: add r3.xyz, -r0.yzwy, r3.xyzx
    let t140 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t140.x);
    r3i.y = bitcast<i32>(t140.y);
    r3i.z = bitcast<i32>(t140.z);
    // 253: mad r0.yzw, r1.z, r3.xxyz, r0.yyzw
    let t141 = r1.zzz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.y = bitcast<i32>(t141.x);
    r0i.z = bitcast<i32>(t141.y);
    r0.w = t141.z;
    // 254: max r3.xyz, r0.yzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t142 = max(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(0.0, 0.0, 0.0));
    r3i.x = bitcast<i32>(t142.x);
    r3i.y = bitcast<i32>(t142.y);
    r3i.z = bitcast<i32>(t142.z);
    // 255: min r3.xyw, r3.yzyx, l(9.49999988e-01, 9.49999988e-01, 0.00000000e+00, 9.49999988e-01)
    let t143 = min(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.x)), vec3<f32>(0.95, 0.95, 0.95));
    r3i.x = bitcast<i32>(t143.x);
    r3i.y = bitcast<i32>(t143.y);
    r3.w = t143.z;
    // 256: mad r4.yzw, r3.wwxy, l(0.00000000e+00, 9.80000019e-01, 9.80000019e-01, 9.80000019e-01), l(0.00000000e+00, 9.99999978e-03, 9.99999978e-03, 9.99999978e-03)
    let t144 = vec3<f32>(r3.w, bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r4.y = t144.x;
    r4.z = t144.y;
    r4.w = t144.z;
    // 257: sample_c_lz_indexable(texture2d) r1.w, v4.xyxx, t7.x, s0, v4.z
    let t145 = ac_shadow;
    r1i.w = bitcast<i32>(t145);
    // 258: add r2.w, -cb3[27].x, l(1.00000000e+00)
    let t146 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r2i.w = bitcast<i32>(t146);
    // 259: mad r1.w, r1.w, cb3[27].x, r2.w
    let t147 = bitcast<f32>(r1i.w) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t147);
    // 260: ge r2.w, l(0.00000000e+00), v4.z
    r2i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 261: ge r5.x, v4.z, l(1.00000000e+00)
    r5i.x = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 262: or r2.w, r2.w, r5.x
    r2i.w = r2i.w | r5i.x;
    // 263: movc r1.w, r2.w, l(1.00000000e+00), r1.w
    r1i.w = select(r1i.w, bitcast<i32>(1.0), (r2i.w != i32(0i)));
    // 264: mul r1.w, r1.w, cb2[11].z
    let t148 = bitcast<f32>(r1i.w) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r1i.w = bitcast<i32>(t148);
    // 265: max r2.w, cb0[7].y, cb0[7].x
    let t149 = max(ac_light_color().y, ac_light_color().x);
    r2i.w = bitcast<i32>(t149);
    // 266: max r2.w, r2.w, cb0[7].z
    let t150 = max(bitcast<f32>(r2i.w), ac_light_color().z);
    r2i.w = bitcast<i32>(t150);
    // 267: add r2.w, r2.w, l(1.00000001e-07)
    let t151 = bitcast<f32>(r2i.w) + 1.0e-7;
    r2i.w = bitcast<i32>(t151);
    // 268: div r5.xyz, cb0[7].xyzx, r2.w
    let t152 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r5i.x = bitcast<i32>(t152.x);
    r5.y = t152.y;
    r5.z = t152.z;
    // 269: dp3 r5.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r5.w = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 270: mul_sat r5.w, r5.w, l(1.00000000e+01)
    r5.w = saturate(r5.w * 10.0);
    // 271: mad r6.x, r5.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t153 = r5.w * -2.0 + 3.0;
    r6i.x = bitcast<i32>(t153);
    // 272: mul r5.w, r5.w, r5.w
    r5.w = r5.w * r5.w;
    // 273: mul r5.w, r5.w, r6.x
    r5.w = r5.w * bitcast<f32>(r6i.x);
    // 274: dp3 r6.x, cb0[6].xyzx, cb0[6].xyzx
    let t154 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r6i.x = bitcast<i32>(t154);
    // 275: max r6.x, r6.x, l(1.17549435e-38)
    let t155 = max(bitcast<f32>(r6i.x), 1.1754944e-38);
    r6i.x = bitcast<i32>(t155);
    // 276: rsq r6.x, r6.x
    let t156 = inverseSqrt(bitcast<f32>(r6i.x));
    r6i.x = bitcast<i32>(t156);
    // 277: mul r7.xyz, r6.x, cb0[6].xyzx
    let t157 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r7i.x = bitcast<i32>(t157.x);
    r7i.y = bitcast<i32>(t157.y);
    r7i.z = bitcast<i32>(t157.z);
    // 278: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 279: mad r6.xyz, cb0[6].xyzx, r6.x, -r2.xyzx
    let t158 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r6i.x = bitcast<i32>(t158.x);
    r6i.y = bitcast<i32>(t158.y);
    r6i.z = bitcast<i32>(t158.z);
    // 280: mad r6.xyz, r5.w, r6.xyzx, r2.xyzx
    let t159 = r5.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r6i.x = bitcast<i32>(t159.x);
    r6i.y = bitcast<i32>(t159.y);
    r6i.z = bitcast<i32>(t159.z);
    // 281: dp3 r5.w, v7.xyzx, v7.xyzx
    r5.w = dot(v7.xyz, v7.xyz);
    // 282: rsq r5.w, r5.w
    r5.w = inverseSqrt(r5.w);
    // 283: mul r8.xyz, r5.w, v7.xyzx
    let t160 = r5.www * v7.xyz;
    r8.x = t160.x;
    r8.y = t160.y;
    r8.z = t160.z;
    // 284: mul r9.xyz, r8.xyzx, cb4[19].xyzx
    let t161 = r8.xyz * m.ext[19].xyz;
    r9i.x = bitcast<i32>(t161.x);
    r9i.y = bitcast<i32>(t161.y);
    r9i.z = bitcast<i32>(t161.z);
    // 285: mad r8.xyz, r8.xyzx, cb4[20].xyzx, r9.xyzx
    let t162 = r8.xyz * m.ext[20].xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r8.x = t162.x;
    r8.y = t162.y;
    r8.z = t162.z;
    // 286: dp3 r5.w, r8.xyzx, r8.xyzx
    r5.w = dot(r8.xyz, r8.xyz);
    // 287: max r5.w, r5.w, l(1.17549435e-38)
    r5.w = max(r5.w, 1.1754944e-38);
    // 288: rsq r5.w, r5.w
    r5.w = inverseSqrt(r5.w);
    // 289: mul r8.xyz, r5.w, r8.xyzx
    let t163 = r5.www * r8.xyz;
    r8.x = t163.x;
    r8.y = t163.y;
    r8.z = t163.z;
    // 290: mad r2.xyz, cb4[21].z, r2.xyzx, r8.xyzx
    let t164 = m.ext[21].zzz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r8.xyz;
    r2i.x = bitcast<i32>(t164.x);
    r2i.y = bitcast<i32>(t164.y);
    r2i.z = bitcast<i32>(t164.z);
    // 291: dp3 r5.w, r2.xyzx, r2.xyzx
    r5.w = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    // 292: max r5.w, r5.w, l(1.17549435e-38)
    r5.w = max(r5.w, 1.1754944e-38);
    // 293: rsq r5.w, r5.w
    r5.w = inverseSqrt(r5.w);
    // 294: mul r2.xyz, r2.xyzx, r5.w
    let t165 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * r5.www;
    r2i.x = bitcast<i32>(t165.x);
    r2i.y = bitcast<i32>(t165.y);
    r2i.z = bitcast<i32>(t165.z);
    // 295: dp3 r5.w, r6.xyzx, r2.xyzx
    r5.w = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    // 296: add r5.w, r5.w, l(2.50000000e-01)
    r5.w = r5.w + 0.25;
    // 297: mul r6.x, r5.w, l(8.00000012e-01)
    let t166 = r5.w * 0.8;
    r6i.x = bitcast<i32>(t166);
    // 298: mov_sat r6.x, r6.x
    let t167 = saturate(bitcast<f32>(r6i.x));
    r6i.x = bitcast<i32>(t167);
    // 299: add r6.x, r6.x, l(3.00000012e-01)
    let t168 = bitcast<f32>(r6i.x) + 0.3;
    r6i.x = bitcast<i32>(t168);
    // 300: mad r6.x, r6.x, l(-7.40740716e-01), l(1.00000000e+00)
    let t169 = bitcast<f32>(r6i.x) * -0.7407407 + 1.0;
    r6i.x = bitcast<i32>(t169);
    // 301: div r1.xy, r1.xyxx, v1.w
    let t170 = r1.xy / v1.ww;
    r1.x = t170.x;
    r1.y = t170.y;
    // 302: min r6.y, cb0[11].x, cb2[11].y
    let t171 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r6i.y = bitcast<i32>(t171);
    // 303: ftoi r6.y, r6.y
    r6i.y = i32(bitcast<f32>(r6i.y));
    // 304: add r9.xyz, v2.xyzx, -cb0[20].xyzx
    let t172 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r9i.x = bitcast<i32>(t172.x);
    r9i.y = bitcast<i32>(t172.y);
    r9i.z = bitcast<i32>(t172.z);
    // 305: dp3 r6.z, r9.xyzx, r9.xyzx
    let t173 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r6i.z = bitcast<i32>(t173);
    // 306: mad_sat r6.z, r6.z, cb3[31].x, cb3[31].y
    let t174 = saturate(bitcast<f32>(r6i.z) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r6i.z = bitcast<i32>(t174);
    // 307: mov r9.xyz, l(0, 0, 0, 0)
    let t175 = vec3<i32>(0i, 0i, 0i);
    r9i.x = t175.x;
    r9i.y = t175.y;
    r9i.z = t175.z;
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
        let t176 = dot(ac_per_draw(r9i.w + 12).xyzw, ac_eye_icb[r10i.x + 0].xyzw);
        r9i.w = bitcast<i32>(t176);
        // 315: ftoi r9.w, r9.w
        r9i.w = i32(bitcast<f32>(r9i.w));
        // 316: mad r10.xyz, -v2.xyzx, cb1[r9.w + 0].w, cb1[r9.w + 0].xyzx
        let t177 = (-v2.xyz) * ac_add_light(i, r9i.w, 0).www + ac_add_light(i, r9i.w, 0).xyz;
        r10i.x = bitcast<i32>(t177.x);
        r10i.y = bitcast<i32>(t177.y);
        r10i.z = bitcast<i32>(t177.z);
        // 317: dp3 r10.w, r10.xyzx, r10.xyzx
        let t178 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r10i.w = bitcast<i32>(t178);
        // 318: max r10.w, r10.w, l(6.10351563e-05)
        let t179 = max(bitcast<f32>(r10i.w), 6.1035156e-5);
        r10i.w = bitcast<i32>(t179);
        // 319: rsq r11.x, r10.w
        let t180 = inverseSqrt(bitcast<f32>(r10i.w));
        r11i.x = bitcast<i32>(t180);
        // 320: mul r10.xyz, r10.xyzx, r11.x
        let t181 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x));
        r10i.x = bitcast<i32>(t181.x);
        r10i.y = bitcast<i32>(t181.y);
        r10i.z = bitcast<i32>(t181.z);
        // 321: rcp r11.x, r10.w
        let t182 = 1.0 / bitcast<f32>(r10i.w);
        r11i.x = bitcast<i32>(t182);
        // 322: mul r10.w, r10.w, cb1[r9.w + 512].x
        let t183 = bitcast<f32>(r10i.w) * ac_add_light(i, r9i.w, 512).x;
        r10i.w = bitcast<i32>(t183);
        // 323: mad r10.w, -r10.w, r10.w, l(1.00000000e+00)
        let t184 = (-bitcast<f32>(r10i.w)) * bitcast<f32>(r10i.w) + 1.0;
        r10i.w = bitcast<i32>(t184);
        // 324: max r10.w, r10.w, l(0.00000000e+00)
        let t185 = max(bitcast<f32>(r10i.w), 0.0);
        r10i.w = bitcast<i32>(t185);
        // 325: mul r10.w, r10.w, r10.w
        let t186 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t186);
        // 326: mul r10.w, r10.w, r11.x
        let t187 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t187);
        // 327: dp3 r11.x, cb1[r9.w + 768].xyzx, r10.xyzx
        let t188 = dot(ac_add_light(i, r9i.w, 768).xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r11i.x = bitcast<i32>(t188);
        // 328: mad_sat r11.x, r11.x, cb1[r9.w + 512].z, cb1[r9.w + 512].w
        let t189 = saturate(bitcast<f32>(r11i.x) * ac_add_light(i, r9i.w, 512).z + ac_add_light(i, r9i.w, 512).w);
        r11i.x = bitcast<i32>(t189);
        // 329: mul r11.x, r11.x, r11.x
        let t190 = bitcast<f32>(r11i.x) * bitcast<f32>(r11i.x);
        r11i.x = bitcast<i32>(t190);
        // 330: mul r10.w, r10.w, r11.x
        let t191 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t191);
        // 331: ftoi r11.x, cb3[r9.w + 33].w
        r11i.x = i32(ac_add_shadow(r9i.w, 33).w);
        // 332: ige r11.y, r11.x, l(0)
        r11i.y = select(i32(0i), i32(-1i), r11i.x >= 0i);
        // 333: if_nz r11.y
        if (r11i.y != 0i) {
            // 334: ne r11.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r9.w + 33].z
            r11i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r9i.w, 33).z);
            // 335: if_nz r11.y
            if (r11i.y != 0i) {
                // 336: ge r11.yzw, |r10.zzzy|, |r10.xxyx|
                let t192 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) >= abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))));
                r11i.y = t192.x;
                r11i.z = t192.y;
                r11i.w = t192.z;
                // 337: and r11.y, r11.z, r11.y
                r11i.y = r11i.z & r11i.y;
                // 338: lt r12.xyz, -r10.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t193 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t193.x;
                r12i.y = t193.y;
                r12i.z = t193.z;
                // 339: movc r12.xy, r12.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t194 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r12i.x = t194.x;
                r12i.y = t194.y;
                // 340: and r11.z, r12.z, l(1065353216)
                r11i.z = r12i.z & 1065353216i;
                // 341: movc r11.z, r11.w, r12.y, r11.z
                r11i.z = select(r11i.z, r12i.y, (r11i.w != i32(0i)));
                // 342: movc r11.y, r11.y, r12.x, r11.z
                r11i.y = select(r11i.z, r12i.x, (r11i.y != i32(0i)));
                // 343: round_z r11.z, cb3[r9.w + 33].w
                let t195 = trunc(ac_add_shadow(r9i.w, 33).w);
                r11i.z = bitcast<i32>(t195);
                // 344: add r11.y, r11.y, r11.z
                let t196 = bitcast<f32>(r11i.y) + bitcast<f32>(r11i.z);
                r11i.y = bitcast<i32>(t196);
                // 345: ftoi r11.x, r11.y
                r11i.x = i32(bitcast<f32>(r11i.y));
                // 346: endif
            }
            // 347: ishl r11.x, r11.x, l(2)
            r11i.x = r11i.x << (bitcast<u32>(2i) & u32(31u));
            // 348: mul r12.xyzw, v2.y, cb3[r11.x + 290].xyzw
            let t197 = v2.yyyy * ac_add_shadow(r11i.x, 290).xyzw;
            r12i.x = bitcast<i32>(t197.x);
            r12i.y = bitcast<i32>(t197.y);
            r12i.z = bitcast<i32>(t197.z);
            r12.w = t197.w;
            // 349: mad r12.xyzw, cb3[r11.x + 289].xyzw, v2.x, r12.xyzw
            let t198 = ac_add_shadow(r11i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t198.x);
            r12i.y = bitcast<i32>(t198.y);
            r12i.z = bitcast<i32>(t198.z);
            r12.w = t198.w;
            // 350: mad r12.xyzw, cb3[r11.x + 291].xyzw, v2.z, r12.xyzw
            let t199 = ac_add_shadow(r11i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t199.x);
            r12i.y = bitcast<i32>(t199.y);
            r12i.z = bitcast<i32>(t199.z);
            r12.w = t199.w;
            // 351: add r11.xyzw, r12.xyzw, cb3[r11.x + 292].xyzw
            let t200 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + ac_add_shadow(r11i.x, 292).xyzw;
            r11i.x = bitcast<i32>(t200.x);
            r11i.y = bitcast<i32>(t200.y);
            r11i.z = bitcast<i32>(t200.z);
            r11i.w = bitcast<i32>(t200.w);
            // 352: div r11.xyz, r11.xyzx, r11.w
            let t201 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) / vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t201.x);
            r11i.y = bitcast<i32>(t201.y);
            r11i.z = bitcast<i32>(t201.z);
            // 353: sample_c_lz_indexable(texture2d) r11.x, r11.xyxx, t8.x, s0, r11.z
            let t202 = 1.0;
            r11i.x = bitcast<i32>(t202);
            // 354: add r11.y, l(1.00000000e+00), -cb3[r9.w + 33].x
            let t203 = 1.0 + (-ac_add_shadow(r9i.w, 33).x);
            r11i.y = bitcast<i32>(t203);
            // 355: mad r11.x, r11.x, cb3[r9.w + 33].x, r11.y
            let t204 = bitcast<f32>(r11i.x) * ac_add_shadow(r9i.w, 33).x + bitcast<f32>(r11i.y);
            r11i.x = bitcast<i32>(t204);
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
        let t205 = (-bitcast<f32>(r11i.x)) + 1.0;
        r11i.y = bitcast<i32>(t205);
        // 364: mad r11.x, r6.z, r11.y, r11.x
        let t206 = bitcast<f32>(r6i.z) * bitcast<f32>(r11i.y) + bitcast<f32>(r11i.x);
        r11i.x = bitcast<i32>(t206);
        // 365: and r11.y, cb2[10].x, cb1[r9.w + 1280].x
        r11i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r9i.w, 1280).x);
        // 366: mul r10.w, r10.w, r11.x
        let t207 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.x);
        r10i.w = bitcast<i32>(t207);
        // 367: mul r11.xzw, r10.w, cb1[r9.w + 256].xxyz
        let t208 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * ac_add_light(i, r9i.w, 256).xyz;
        r11i.x = bitcast<i32>(t208.x);
        r11i.z = bitcast<i32>(t208.y);
        r11i.w = bitcast<i32>(t208.z);
        // 368: dp3_sat r9.w, r2.xyzx, r10.xyzx
        let t209 = saturate(dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))));
        r9i.w = bitcast<i32>(t209);
        // 369: mad r10.xyz, r11.xzwx, r9.w, r9.xyzx
        let t210 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r10i.x = bitcast<i32>(t210.x);
        r10i.y = bitcast<i32>(t210.y);
        r10i.z = bitcast<i32>(t210.z);
        // 370: movc r9.xyz, r11.y, r10.xyzx, r9.xyzx
        let t211 = select(r9i.xyz, r10i.xyz, (r11i.yyy != vec3<i32>(0i)));
        r9i.x = t211.x;
        r9i.y = t211.y;
        r9i.z = t211.z;
        // 371: iadd r7.w, r7.w, l(1)
        r7i.w = r7i.w + 1i;
        // 372: endloop
    }
    // 373: mov r10.xyz, l(0, 0, 0, 0)
    let t212 = vec3<i32>(0i, 0i, 0i);
    r10i.x = t212.x;
    r10i.y = t212.y;
    r10i.z = t212.z;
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
        let t213 = dot(ac_per_draw(r9i.w + 12).xyzw, ac_eye_icb[r10i.w + 0].xyzw);
        r9i.w = bitcast<i32>(t213);
        // 381: ftoi r9.w, r9.w
        r9i.w = i32(bitcast<f32>(r9i.w));
        // 382: mad r11.xyz, -v2.xyzx, cb1[r9.w + 0].w, cb1[r9.w + 0].xyzx
        let t214 = (-v2.xyz) * ac_add_light(i, r9i.w, 0).www + ac_add_light(i, r9i.w, 0).xyz;
        r11i.x = bitcast<i32>(t214.x);
        r11i.y = bitcast<i32>(t214.y);
        r11i.z = bitcast<i32>(t214.z);
        // 383: dp3 r10.w, r11.xyzx, r11.xyzx
        let t215 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r10i.w = bitcast<i32>(t215);
        // 384: max r10.w, r10.w, l(6.10351563e-05)
        let t216 = max(bitcast<f32>(r10i.w), 6.1035156e-5);
        r10i.w = bitcast<i32>(t216);
        // 385: rsq r11.w, r10.w
        let t217 = inverseSqrt(bitcast<f32>(r10i.w));
        r11i.w = bitcast<i32>(t217);
        // 386: mul r11.xyz, r11.w, r11.xyzx
        let t218 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
        r11i.x = bitcast<i32>(t218.x);
        r11i.y = bitcast<i32>(t218.y);
        r11i.z = bitcast<i32>(t218.z);
        // 387: rcp r11.w, r10.w
        let t219 = 1.0 / bitcast<f32>(r10i.w);
        r11i.w = bitcast<i32>(t219);
        // 388: mul r10.w, r10.w, cb1[r9.w + 512].x
        let t220 = bitcast<f32>(r10i.w) * ac_add_light(i, r9i.w, 512).x;
        r10i.w = bitcast<i32>(t220);
        // 389: mad r10.w, -r10.w, r10.w, l(1.00000000e+00)
        let t221 = (-bitcast<f32>(r10i.w)) * bitcast<f32>(r10i.w) + 1.0;
        r10i.w = bitcast<i32>(t221);
        // 390: max r10.w, r10.w, l(0.00000000e+00)
        let t222 = max(bitcast<f32>(r10i.w), 0.0);
        r10i.w = bitcast<i32>(t222);
        // 391: mul r10.w, r10.w, r10.w
        let t223 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t223);
        // 392: mul r10.w, r10.w, r11.w
        let t224 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t224);
        // 393: dp3 r11.w, cb1[r9.w + 768].xyzx, r11.xyzx
        let t225 = dot(ac_add_light(i, r9i.w, 768).xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r11i.w = bitcast<i32>(t225);
        // 394: mad_sat r11.w, r11.w, cb1[r9.w + 512].z, cb1[r9.w + 512].w
        let t226 = saturate(bitcast<f32>(r11i.w) * ac_add_light(i, r9i.w, 512).z + ac_add_light(i, r9i.w, 512).w);
        r11i.w = bitcast<i32>(t226);
        // 395: mul r11.w, r11.w, r11.w
        let t227 = bitcast<f32>(r11i.w) * bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t227);
        // 396: mul r10.w, r10.w, r11.w
        let t228 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t228);
        // 397: ftoi r11.w, cb3[r9.w + 33].w
        r11i.w = i32(ac_add_shadow(r9i.w, 33).w);
        // 398: ige r12.x, r11.w, l(0)
        r12i.x = select(i32(0i), i32(-1i), r11i.w >= 0i);
        // 399: if_nz r12.x
        if (r12i.x != 0i) {
            // 400: ne r12.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r9.w + 33].z
            r12i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r9i.w, 33).z);
            // 401: if_nz r12.x
            if (r12i.x != 0i) {
                // 402: ge r12.xyz, |r11.zzyz|, |r11.xyxx|
                let t229 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.z), bitcast<f32>(r11i.y))) >= abs(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))));
                r12i.x = t229.x;
                r12i.y = t229.y;
                r12i.z = t229.z;
                // 403: and r12.x, r12.y, r12.x
                r12i.x = r12i.y & r12i.x;
                // 404: lt r13.xyz, -r11.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t230 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r13i.x = t230.x;
                r13i.y = t230.y;
                r13i.z = t230.z;
                // 405: movc r12.yw, r13.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t231 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r13i.xy != vec2<i32>(0i)));
                r12i.y = t231.x;
                r12.w = bitcast<f32>(t231.y);
                // 406: and r13.x, r13.z, l(1065353216)
                r13i.x = r13i.z & 1065353216i;
                // 407: movc r12.z, r12.z, r12.w, r13.x
                r12i.z = select(r13i.x, bitcast<i32>(r12.w), (r12i.z != i32(0i)));
                // 408: movc r12.x, r12.x, r12.y, r12.z
                r12i.x = select(r12i.z, r12i.y, (r12i.x != i32(0i)));
                // 409: round_z r12.y, cb3[r9.w + 33].w
                let t232 = trunc(ac_add_shadow(r9i.w, 33).w);
                r12i.y = bitcast<i32>(t232);
                // 410: add r12.x, r12.x, r12.y
                let t233 = bitcast<f32>(r12i.x) + bitcast<f32>(r12i.y);
                r12i.x = bitcast<i32>(t233);
                // 411: ftoi r11.w, r12.x
                r11i.w = i32(bitcast<f32>(r12i.x));
                // 412: endif
            }
            // 413: ishl r11.w, r11.w, l(2)
            r11i.w = r11i.w << (bitcast<u32>(2i) & u32(31u));
            // 414: mul r12.xyzw, v2.y, cb3[r11.w + 290].xyzw
            let t234 = v2.yyyy * ac_add_shadow(r11i.w, 290).xyzw;
            r12i.x = bitcast<i32>(t234.x);
            r12i.y = bitcast<i32>(t234.y);
            r12i.z = bitcast<i32>(t234.z);
            r12.w = t234.w;
            // 415: mad r12.xyzw, cb3[r11.w + 289].xyzw, v2.x, r12.xyzw
            let t235 = ac_add_shadow(r11i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t235.x);
            r12i.y = bitcast<i32>(t235.y);
            r12i.z = bitcast<i32>(t235.z);
            r12.w = t235.w;
            // 416: mad r12.xyzw, cb3[r11.w + 291].xyzw, v2.z, r12.xyzw
            let t236 = ac_add_shadow(r11i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w);
            r12i.x = bitcast<i32>(t236.x);
            r12i.y = bitcast<i32>(t236.y);
            r12i.z = bitcast<i32>(t236.z);
            r12.w = t236.w;
            // 417: add r12.xyzw, r12.xyzw, cb3[r11.w + 292].xyzw
            let t237 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + ac_add_shadow(r11i.w, 292).xyzw;
            r12i.x = bitcast<i32>(t237.x);
            r12i.y = bitcast<i32>(t237.y);
            r12i.z = bitcast<i32>(t237.z);
            r12.w = t237.w;
            // 418: div r12.xyz, r12.xyzx, r12.w
            let t238 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) / r12.www;
            r12i.x = bitcast<i32>(t238.x);
            r12i.y = bitcast<i32>(t238.y);
            r12i.z = bitcast<i32>(t238.z);
            // 419: sample_c_lz_indexable(texture2d) r11.w, r12.xyxx, t8.x, s0, r12.z
            let t239 = 1.0;
            r11i.w = bitcast<i32>(t239);
            // 420: add r12.x, l(1.00000000e+00), -cb3[r9.w + 33].x
            let t240 = 1.0 + (-ac_add_shadow(r9i.w, 33).x);
            r12i.x = bitcast<i32>(t240);
            // 421: mad r11.w, r11.w, cb3[r9.w + 33].x, r12.x
            let t241 = bitcast<f32>(r11i.w) * ac_add_shadow(r9i.w, 33).x + bitcast<f32>(r12i.x);
            r11i.w = bitcast<i32>(t241);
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
        let t242 = (-bitcast<f32>(r11i.w)) + 1.0;
        r12i.x = bitcast<i32>(t242);
        // 430: mad r11.w, r6.z, r12.x, r11.w
        let t243 = bitcast<f32>(r6i.z) * bitcast<f32>(r12i.x) + bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t243);
        // 431: and r12.x, cb2[10].x, cb1[r9.w + 1280].x
        r12i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r9i.w, 1280).x);
        // 432: mul r10.w, r10.w, r11.w
        let t244 = bitcast<f32>(r10i.w) * bitcast<f32>(r11i.w);
        r10i.w = bitcast<i32>(t244);
        // 433: mul r12.yzw, r10.w, cb1[r9.w + 256].xxyz
        let t245 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * ac_add_light(i, r9i.w, 256).xyz;
        r12i.y = bitcast<i32>(t245.x);
        r12i.z = bitcast<i32>(t245.y);
        r12.w = t245.z;
        // 434: dp3 r9.w, r11.xyzx, r2.xyzx
        let t246 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
        r9i.w = bitcast<i32>(t246);
        // 435: mad r9.w, r9.w, l(5.00000000e-01), l(5.00000000e-01)
        let t247 = bitcast<f32>(r9i.w) * 0.5 + 0.5;
        r9i.w = bitcast<i32>(t247);
        // 436: mad r11.xyz, r9.w, r12.yzwy, r10.xyzx
        let t248 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), r12.w) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r11i.x = bitcast<i32>(t248.x);
        r11i.y = bitcast<i32>(t248.y);
        r11i.z = bitcast<i32>(t248.z);
        // 437: movc r10.xyz, r12.x, r11.xyzx, r10.xyzx
        let t249 = select(r10i.xyz, r11i.xyz, (r12i.xxx != vec3<i32>(0i)));
        r10i.x = t249.x;
        r10i.y = t249.y;
        r10i.z = t249.z;
        // 438: iadd r7.w, r7.w, l(1)
        r7i.w = r7i.w + 1i;
        // 439: endloop
    }
    // 440: add r10.xyz, -r9.xyzx, r10.xyzx
    let t250 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t250.x);
    r10i.y = bitcast<i32>(t250.y);
    r10i.z = bitcast<i32>(t250.z);
    // 441: mad r9.xyz, r10.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r9.xyzx
    let t251 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t251.x);
    r9i.y = bitcast<i32>(t251.y);
    r9i.z = bitcast<i32>(t251.z);
    // 442: log r10.xyz, r9.xyzx
    let t252 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r10i.x = bitcast<i32>(t252.x);
    r10i.y = bitcast<i32>(t252.y);
    r10i.z = bitcast<i32>(t252.z);
    // 443: mul r10.xyz, r10.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t253 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r10i.x = bitcast<i32>(t253.x);
    r10i.y = bitcast<i32>(t253.y);
    r10i.z = bitcast<i32>(t253.z);
    // 444: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t254 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t254.x);
    r10i.y = bitcast<i32>(t254.y);
    r10i.z = bitcast<i32>(t254.z);
    // 445: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t255 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t255.x);
    r10i.y = bitcast<i32>(t255.y);
    r10i.z = bitcast<i32>(t255.z);
    // 446: mov_sat r9.xyz, r9.xyzx
    let t256 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t256.x);
    r9i.y = bitcast<i32>(t256.y);
    r9i.z = bitcast<i32>(t256.z);
    // 447: add r9.xyz, r10.xyzx, r9.xyzx
    let t257 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t257.x);
    r9i.y = bitcast<i32>(t257.y);
    r9i.z = bitcast<i32>(t257.z);
    // 448: dp3 r6.y, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t258 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r6i.y = bitcast<i32>(t258);
    // 449: add r6.z, -r6.x, l(1.00000000e+00)
    let t259 = (-bitcast<f32>(r6i.x)) + 1.0;
    r6i.z = bitcast<i32>(t259);
    // 450: mad_sat r6.z, r1.w, r6.z, r6.y
    let t260 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r6i.z) + bitcast<f32>(r6i.y));
    r6i.z = bitcast<i32>(t260);
    // 451: max r10.xyz, r5.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t261 = max(vec3<f32>(bitcast<f32>(r5i.x), r5.y, r5.z), vec3<f32>(0.01, 0.01, 0.01));
    r10i.x = bitcast<i32>(t261.x);
    r10i.y = bitcast<i32>(t261.y);
    r10i.z = bitcast<i32>(t261.z);
    // 452: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t262 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t262.x);
    r10i.y = bitcast<i32>(t262.y);
    r10i.z = bitcast<i32>(t262.z);
    // 453: dp3 r7.w, r10.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t263 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r7i.w = bitcast<i32>(t263);
    // 454: ge r9.w, r10.y, r10.z
    r9i.w = select(i32(0i), i32(-1i), bitcast<f32>(r10i.y) >= bitcast<f32>(r10i.z));
    // 455: and r9.w, r9.w, l(1065353216)
    r9i.w = r9i.w & 1065353216i;
    // 456: add r11.xy, -r10.zyzz, r10.yzyy
    let t264 = (-vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) + vec2<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r11i.x = bitcast<i32>(t264.x);
    r11i.y = bitcast<i32>(t264.y);
    // 457: mad r11.xy, r9.w, r11.xyxx, r10.zyzz
    let t265 = vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) + vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y));
    r11i.x = bitcast<i32>(t265.x);
    r11i.y = bitcast<i32>(t265.y);
    // 458: ge r9.w, r10.x, r11.x
    r9i.w = select(i32(0i), i32(-1i), bitcast<f32>(r10i.x) >= bitcast<f32>(r11i.x));
    // 459: and r9.w, r9.w, l(1065353216)
    r9i.w = r9i.w & 1065353216i;
    // 460: mov r11.z, r10.x
    r11i.z = r10i.x;
    // 461: add r12.xyz, -r11.xyzx, r11.zyxz
    let t266 = (-vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z))) + vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x));
    r12i.x = bitcast<i32>(t266.x);
    r12i.y = bitcast<i32>(t266.y);
    r12i.z = bitcast<i32>(t266.z);
    // 462: mad r11.xyz, r9.w, r12.xyzx, r11.xyzx
    let t267 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t267.x);
    r11i.y = bitcast<i32>(t267.y);
    r11i.z = bitcast<i32>(t267.z);
    // 463: min r9.w, r11.y, r11.z
    let t268 = min(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r9i.w = bitcast<i32>(t268);
    // 464: add r9.w, -r9.w, r11.x
    let t269 = (-bitcast<f32>(r9i.w)) + bitcast<f32>(r11i.x);
    r9i.w = bitcast<i32>(t269);
    // 465: add r10.w, r11.x, l(1.00000001e-10)
    let t270 = bitcast<f32>(r11i.x) + 1.0e-10;
    r10i.w = bitcast<i32>(t270);
    // 466: div r9.w, r9.w, r10.w
    let t271 = bitcast<f32>(r9i.w) / bitcast<f32>(r10i.w);
    r9i.w = bitcast<i32>(t271);
    // 467: mad r7.w, r7.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t272 = bitcast<f32>(r7i.w) * -0.3 + 0.3;
    r7i.w = bitcast<i32>(t272);
    // 468: max r2.w, r2.w, l(0.00000000e+00)
    let t273 = max(bitcast<f32>(r2i.w), 0.0);
    r2i.w = bitcast<i32>(t273);
    // 469: max r7.w, r2.w, r7.w
    let t274 = max(bitcast<f32>(r2i.w), bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t274);
    // 470: mul r10.xyz, r7.w, r10.xyzx
    let t275 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t275.x);
    r10i.y = bitcast<i32>(t275.y);
    r10i.z = bitcast<i32>(t275.z);
    // 471: mad r7.w, r9.w, l(2.50000000e-01), l(1.00000000e+00)
    let t276 = bitcast<f32>(r9i.w) * 0.25 + 1.0;
    r7i.w = bitcast<i32>(t276);
    // 472: mul r10.xyz, r7.w, r10.xyzx
    let t277 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t277.x);
    r10i.y = bitcast<i32>(t277.y);
    r10i.z = bitcast<i32>(t277.z);
    // 473: log r11.xyz, r10.xyzx
    let t278 = log2(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r11i.x = bitcast<i32>(t278.x);
    r11i.y = bitcast<i32>(t278.y);
    r11i.z = bitcast<i32>(t278.z);
    // 474: mul r12.xyz, r11.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t279 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r12i.x = bitcast<i32>(t279.x);
    r12i.y = bitcast<i32>(t279.y);
    r12i.z = bitcast<i32>(t279.z);
    // 475: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t280 = max(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r12i.x = bitcast<i32>(t280.x);
    r12i.y = bitcast<i32>(t280.y);
    r12i.z = bitcast<i32>(t280.z);
    // 476: min r12.xyz, r12.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t281 = min(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r12i.x = bitcast<i32>(t281.x);
    r12i.y = bitcast<i32>(t281.y);
    r12i.z = bitcast<i32>(t281.z);
    // 477: mov_sat r10.xyz, r10.xyzx
    let t282 = saturate(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r10i.x = bitcast<i32>(t282.x);
    r10i.y = bitcast<i32>(t282.y);
    r10i.z = bitcast<i32>(t282.z);
    // 478: add r12.xyz, r12.xyzx, r10.xyzx
    let t283 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r12i.x = bitcast<i32>(t283.x);
    r12i.y = bitcast<i32>(t283.y);
    r12i.z = bitcast<i32>(t283.z);
    // 479: dp3 r7.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t284 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t284);
    // 480: mad r10.w, r6.z, l(6.99999988e-01), l(3.00000012e-01)
    let t285 = bitcast<f32>(r6i.z) * 0.7 + 0.3;
    r10i.w = bitcast<i32>(t285);
    // 481: mad r7.w, r7.w, l(8.00000012e-01), l(2.00000003e-01)
    let t286 = bitcast<f32>(r7i.w) * 0.8 + 0.2;
    r7i.w = bitcast<i32>(t286);
    // 482: mul r7.w, r7.w, r10.w
    let t287 = bitcast<f32>(r7i.w) * bitcast<f32>(r10i.w);
    r7i.w = bitcast<i32>(t287);
    // 483: min r13.xy, r7.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t288 = min(vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)), vec2<f32>(1.0, 10.0));
    r13i.x = bitcast<i32>(t288.x);
    r13i.y = bitcast<i32>(t288.y);
    // 484: mad r14.xyzw, r13.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r14 = vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 485: add r7.w, r13.y, l(-1.00000000e+00)
    let t289 = bitcast<f32>(r13i.y) + -1.0;
    r7i.w = bitcast<i32>(t289);
    // 486: mul r7.w, r7.w, l(1.11111112e-01)
    let t290 = bitcast<f32>(r7i.w) * 0.11111111;
    r7i.w = bitcast<i32>(t290);
    // 487: max r7.w, r7.w, l(0.00000000e+00)
    let t291 = max(bitcast<f32>(r7i.w), 0.0);
    r7i.w = bitcast<i32>(t291);
    // 488: add r13.yzw, -r14.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t292 = (-r14.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13i.y = bitcast<i32>(t292.x);
    r13i.z = bitcast<i32>(t292.y);
    r13.w = t292.z;
    // 489: mad r13.yzw, r7.w, r13.yyzw, r14.xxyz
    let t293 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w) + r14.xyz;
    r13i.y = bitcast<i32>(t293.x);
    r13i.z = bitcast<i32>(t293.y);
    r13.w = t293.z;
    // 490: add r7.w, r4.z, r4.y
    let t294 = r4.z + r4.y;
    r7i.w = bitcast<i32>(t294);
    // 491: add r7.w, r4.w, r7.w
    let t295 = r4.w + bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t295);
    // 492: mad r7.w, r7.w, l(-6.66666701e-02), l(2.00000003e-01)
    let t296 = bitcast<f32>(r7i.w) * -0.06666667 + 0.2;
    r7i.w = bitcast<i32>(t296);
    // 493: add r13.yzw, r7.w, r13.yyzw
    let t297 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w);
    r13i.y = bitcast<i32>(t297.x);
    r13i.z = bitcast<i32>(t297.y);
    r13.w = t297.z;
    // 494: mov_sat r0.x, r0.x
    let t298 = saturate(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t298);
    // 495: ge r7.w, r3.x, r3.y
    r7i.w = select(i32(0i), i32(-1i), bitcast<f32>(r3i.x) >= bitcast<f32>(r3i.y));
    // 496: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 497: mov r15.xy, r3.yxyy
    let t299 = r3i.yx;
    r15i.x = t299.x;
    r15i.y = t299.y;
    // 498: mov r15.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t300 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r15.z = bitcast<f32>(t300.x);
    r15i.w = t300.y;
    // 499: add r16.xy, r3.xyxx, -r15.xyxx
    let t301 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + (-vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)));
    r16.x = t301.x;
    r16.y = t301.y;
    // 500: mov r16.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t302 = vec2<f32>(1.0, -1.0);
    r16.z = t302.x;
    r16.w = t302.y;
    // 501: mad r15.xyzw, r7.w, r16.xyzw, r15.xyzw
    let t303 = vec4<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r16.xyzw + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t303.x);
    r15i.y = bitcast<i32>(t303.y);
    r15.z = t303.z;
    r15i.w = bitcast<i32>(t303.w);
    // 502: ge r7.w, r3.w, r15.x
    r7i.w = select(i32(0i), i32(-1i), r3.w >= bitcast<f32>(r15i.x));
    // 503: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 504: mov r3.xyz, r15.xywx
    let t304 = r15i.xyw;
    r3i.x = t304.x;
    r3i.y = t304.y;
    r3i.z = t304.z;
    // 505: mov r15.xyw, r3.wywx
    let t305 = vec3<i32>(bitcast<i32>(r3.w), r3i.y, r3i.x);
    r15i.x = t305.x;
    r15i.y = t305.y;
    r15i.w = t305.z;
    // 506: add r15.xyzw, -r3.xyzw, r15.xyzw
    let t306 = (-vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w)) + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t306.x);
    r15i.y = bitcast<i32>(t306.y);
    r15.z = t306.z;
    r15i.w = bitcast<i32>(t306.w);
    // 507: mad r3.xyzw, r7.w, r15.xyzw, r3.xyzw
    let t307 = vec4<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)) + vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r3i.x = bitcast<i32>(t307.x);
    r3i.y = bitcast<i32>(t307.y);
    r3i.z = bitcast<i32>(t307.z);
    r3.w = t307.w;
    // 508: min r7.w, r3.y, r3.w
    let t308 = min(bitcast<f32>(r3i.y), r3.w);
    r7i.w = bitcast<i32>(t308);
    // 509: add r7.w, r3.x, -r7.w
    let t309 = bitcast<f32>(r3i.x) + (-bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t309);
    // 510: add r3.y, -r3.y, r3.w
    let t310 = (-bitcast<f32>(r3i.y)) + r3.w;
    r3i.y = bitcast<i32>(t310);
    // 511: mad r3.w, r7.w, l(6.00000000e+00), l(1.00000001e-10)
    r3.w = bitcast<f32>(r7i.w) * 6.0 + 1.0e-10;
    // 512: div r3.y, r3.y, r3.w
    let t311 = bitcast<f32>(r3i.y) / r3.w;
    r3i.y = bitcast<i32>(t311);
    // 513: add r3.y, r3.y, r3.z
    let t312 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.z);
    r3i.y = bitcast<i32>(t312);
    // 514: add r3.z, r3.x, l(1.00000001e-10)
    let t313 = bitcast<f32>(r3i.x) + 1.0e-10;
    r3i.z = bitcast<i32>(t313);
    // 515: div r3.z, r7.w, r3.z
    let t314 = bitcast<f32>(r7i.w) / bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t314);
    // 516: mul r3.w, r3.x, l(5.00000000e+01)
    r3.w = bitcast<f32>(r3i.x) * 50.0;
    // 517: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 518: mad r7.w, r3.z, l(5.00000000e-01), l(5.00000000e-01)
    let t315 = bitcast<f32>(r3i.z) * 0.5 + 0.5;
    r7i.w = bitcast<i32>(t315);
    // 519: mul r3.w, r3.w, r7.w
    r3.w = r3.w * bitcast<f32>(r7i.w);
    // 520: mad r3.x, r3.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t316 = bitcast<f32>(r3i.x) * -0.4 + 1.2;
    r3i.x = bitcast<i32>(t316);
    // 521: mul_sat r3.x, r3.x, r3.w
    let t317 = saturate(bitcast<f32>(r3i.x) * r3.w);
    r3i.x = bitcast<i32>(t317);
    // 522: add r14.xyz, |r3.y|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t318 = abs(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r14.x = t318.x;
    r14.y = t318.y;
    r14.z = t318.z;
    // 523: frc r14.xyz, r14.xyzx
    let t319 = fract(r14.xyz);
    r14.x = t319.x;
    r14.y = t319.y;
    r14.z = t319.z;
    // 524: mad r14.xyz, r14.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t320 = r14.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r14.x = t320.x;
    r14.y = t320.y;
    r14.z = t320.z;
    // 525: add_sat r14.xyz, |r14.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t321 = saturate(abs(r14.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r14.x = t321.x;
    r14.y = t321.y;
    r14.z = t321.z;
    // 526: add r14.xyz, r14.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t322 = r14.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r14.x = t322.x;
    r14.y = t322.y;
    r14.z = t322.z;
    // 527: mad r3.xyw, r3.x, r14.xyxz, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t323 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * r14.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r3i.x = bitcast<i32>(t323.x);
    r3i.y = bitcast<i32>(t323.y);
    r3.w = t323.z;
    // 528: add_sat r3.z, r3.z, r3.z
    let t324 = saturate(bitcast<f32>(r3i.z) + bitcast<f32>(r3i.z));
    r3i.z = bitcast<i32>(t324);
    // 529: mad r3.xyw, r3.xyxw, l(9.80000019e-01, 9.80000019e-01, 0.00000000e+00, 9.80000019e-01), l(-4.02771592e-01, -6.53496385e-01, 0.00000000e+00, -9.77401912e-01)
    let t325 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r3i.x = bitcast<i32>(t325.x);
    r3i.y = bitcast<i32>(t325.y);
    r3.w = t325.z;
    // 530: mad r3.xyz, r3.z, r3.xywx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t326 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r3i.x = bitcast<i32>(t326.x);
    r3i.y = bitcast<i32>(t326.y);
    r3i.z = bitcast<i32>(t326.z);
    // 531: mad r14.xy, r13.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t327 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r14.x = t327.x;
    r14.y = t327.y;
    // 532: mad r3.w, r5.w, l(8.00000012e-01), r14.w
    r3.w = r5.w * 0.8 + r14.w;
    // 533: add r7.w, -r14.x, l(1.00000000e+00)
    let t328 = (-r14.x) + 1.0;
    r7i.w = bitcast<i32>(t328);
    // 534: mul r3.w, r3.w, r7.w
    r3.w = r3.w * bitcast<f32>(r7i.w);
    // 535: add r7.w, r14.w, r14.w
    let t329 = r14.w + r14.w;
    r7i.w = bitcast<i32>(t329);
    // 536: div r3.w, r3.w, r7.w
    r3.w = r3.w / bitcast<f32>(r7i.w);
    // 537: add_sat r3.w, r3.w, r14.x
    r3.w = saturate(r3.w + r14.x);
    // 538: min r3.w, r13.x, r3.w
    r3.w = min(bitcast<f32>(r13i.x), r3.w);
    // 539: add r3.xyz, -r13.yzwy, r3.xyzx
    let t330 = (-vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t330.x);
    r3i.y = bitcast<i32>(t330.y);
    r3i.z = bitcast<i32>(t330.z);
    // 540: mad r3.xyz, r3.w, r3.xyzx, r13.yzwy
    let t331 = r3.www * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w);
    r3i.x = bitcast<i32>(t331.x);
    r3i.y = bitcast<i32>(t331.y);
    r3i.z = bitcast<i32>(t331.z);
    // 541: dp2 r3.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r5.xzxx
    r3.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r5i.x), r5.z));
    // 542: dp3 r7.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t332 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t332);
    // 543: mul r10.w, r0.x, l(8.00000012e-01)
    let t333 = bitcast<f32>(r0i.x) * 0.8;
    r10i.w = bitcast<i32>(t333);
    // 544: mad r3.w, r0.x, l(-6.00000024e-01), r3.w
    r3.w = bitcast<f32>(r0i.x) * -0.6 + r3.w;
    // 545: add r3.w, r3.w, l(3.00000012e-01)
    r3.w = r3.w + 0.3;
    // 546: add r14.xzw, -r3.xxyz, r7.w
    let t334 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r14.x = t334.x;
    r14.z = t334.y;
    r14.w = t334.z;
    // 547: mad r3.xyz, r3.w, r14.xzwx, r3.xyzx
    let t335 = r3.www * r14.xzw + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t335.x);
    r3i.y = bitcast<i32>(t335.y);
    r3i.z = bitcast<i32>(t335.z);
    // 548: mov r8.w, l(1.00000000e+00)
    r8.w = 1.0;
    // 549: dp4 r15.x, cb2[25].xyzw, r8.xyzw
    let t336 = dot(ac_sh(0).xyzw, r8.xyzw);
    r15i.x = bitcast<i32>(t336);
    // 550: dp4 r15.y, cb2[26].xyzw, r8.xyzw
    let t337 = dot(ac_sh(1).xyzw, r8.xyzw);
    r15i.y = bitcast<i32>(t337);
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
    let t338 = ac_sh(6).xyz * r3.www + r17.xyz;
    r8.x = t338.x;
    r8.y = t338.y;
    r8.z = t338.z;
    // 559: add r8.xyz, r8.xyzx, r15.xyzx
    let t339 = r8.xyz + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z);
    r8.x = t339.x;
    r8.y = t339.y;
    r8.z = t339.z;
    // 560: max r8.xyz, r8.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t340 = max(r8.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r8.x = t340.x;
    r8.y = t340.y;
    r8.z = t340.z;
    // 561: dp3 r3.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.w = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 562: add r14.xzw, -r8.xxyz, r3.w
    let t341 = (-r8.xyz) + r3.www;
    r14.x = t341.x;
    r14.z = t341.y;
    r14.w = t341.z;
    // 563: mad_sat r8.xyz, r14.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r8.xyzx
    let t342 = saturate(r14.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r8.xyz);
    r8.x = t342.x;
    r8.y = t342.y;
    r8.z = t342.z;
    // 564: max r11.xyz, r11.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t343 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r11i.x = bitcast<i32>(t343.x);
    r11i.y = bitcast<i32>(t343.y);
    r11i.z = bitcast<i32>(t343.z);
    // 565: min r11.xyz, r11.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t344 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r11i.x = bitcast<i32>(t344.x);
    r11i.y = bitcast<i32>(t344.y);
    r11i.z = bitcast<i32>(t344.z);
    // 566: add r10.xyz, r10.xyzx, r11.xyzx
    let t345 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r10i.x = bitcast<i32>(t345.x);
    r10i.y = bitcast<i32>(t345.y);
    r10i.z = bitcast<i32>(t345.z);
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
    let t346 = r8.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r8.x = t346.x;
    r8.y = t346.y;
    r8.z = t346.z;
    // 574: mad r8.xyz, r3.w, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t347 = r3.www * r8.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r8.x = t347.x;
    r8.y = t347.y;
    r8.z = t347.z;
    // 575: mad r10.xyz, r8.xyzx, l(8.99999976e-01, 8.99999976e-01, 8.99999976e-01, 0.00000000e+00), l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00)
    let t348 = r8.xyz * vec3<f32>(0.9, 0.9, 0.9) + vec3<f32>(0.1, 0.1, 0.1);
    r10i.x = bitcast<i32>(t348.x);
    r10i.y = bitcast<i32>(t348.y);
    r10i.z = bitcast<i32>(t348.z);
    // 576: mul r11.xyz, r2.w, r5.xyzx
    let t349 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r5i.x), r5.y, r5.z);
    r11i.x = bitcast<i32>(t349.x);
    r11i.y = bitcast<i32>(t349.y);
    r11i.z = bitcast<i32>(t349.z);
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
    let t350 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r3i.x = bitcast<i32>(t350.x);
    r3i.y = bitcast<i32>(t350.y);
    r3i.z = bitcast<i32>(t350.z);
    // 583: add r3.w, r3.w, l(-1.00000000e+00)
    r3.w = r3.w + -1.0;
    // 584: mad r3.w, r3.w, l(2.50000000e-01), l(5.00000000e-01)
    r3.w = r3.w * 0.25 + 0.5;
    // 585: add r11.xyz, -r3.xyzx, r10.xyzx
    let t351 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r11i.x = bitcast<i32>(t351.x);
    r11i.y = bitcast<i32>(t351.y);
    r11i.z = bitcast<i32>(t351.z);
    // 586: mad r3.xyz, r3.w, r11.xyzx, r3.xyzx
    let t352 = r3.www * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t352.x);
    r3i.y = bitcast<i32>(t352.y);
    r3i.z = bitcast<i32>(t352.z);
    // 587: mad r8.xyz, r8.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t353 = r8.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r8.x = t353.x;
    r8.y = t353.y;
    r8.z = t353.z;
    // 588: dp3 r3.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.w = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 589: add r11.xyz, -r8.xyzx, r3.w
    let t354 = (-r8.xyz) + r3.www;
    r11i.x = bitcast<i32>(t354.x);
    r11i.y = bitcast<i32>(t354.y);
    r11i.z = bitcast<i32>(t354.z);
    // 590: mad r8.xyz, r11.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r8.xyzx
    let t355 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(-0.25, -0.25, -0.25) + r8.xyz;
    r8.x = t355.x;
    r8.y = t355.y;
    r8.z = t355.z;
    // 591: min r8.xyz, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t356 = min(r8.xyz, vec3<f32>(1.0, 1.0, 1.0));
    r8.x = t356.x;
    r8.y = t356.y;
    r8.z = t356.z;
    // 592: add r11.xy, r6.z, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t357 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec2<f32>(-0.7, -0.3);
    r11i.x = bitcast<i32>(t357.x);
    r11i.y = bitcast<i32>(t357.y);
    // 593: mul_sat r11.xy, r11.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t358 = saturate(vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r11i.x = bitcast<i32>(t358.x);
    r11i.y = bitcast<i32>(t358.y);
    // 594: mad r11.zw, r11.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t359 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r11i.z = bitcast<i32>(t359.x);
    r11i.w = bitcast<i32>(t359.y);
    // 595: mul r11.xy, r11.xyxx, r11.xyxx
    let t360 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y));
    r11i.x = bitcast<i32>(t360.x);
    r11i.y = bitcast<i32>(t360.y);
    // 596: mul r11.xy, r11.xyxx, r11.zwzz
    let t361 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)) * vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r11i.x = bitcast<i32>(t361.x);
    r11i.y = bitcast<i32>(t361.y);
    // 597: min r11.xy, r11.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t362 = min(vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)), vec2<f32>(1.0, 1.0));
    r11i.x = bitcast<i32>(t362.x);
    r11i.y = bitcast<i32>(t362.y);
    // 598: add r3.w, r6.x, r11.x
    r3.w = bitcast<f32>(r6i.x) + bitcast<f32>(r11i.x);
    // 599: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 600: mul r6.z, r13.x, r3.w
    let t363 = bitcast<f32>(r13i.x) * r3.w;
    r6i.z = bitcast<i32>(t363);
    // 601: mul r0.x, r0.x, r6.z
    let t364 = bitcast<f32>(r0i.x) * bitcast<f32>(r6i.z);
    r0i.x = bitcast<i32>(t364);
    // 602: mul r6.z, r0.x, l(7.50000000e-01)
    let t365 = bitcast<f32>(r0i.x) * 0.75;
    r6i.z = bitcast<i32>(t365);
    // 603: mad r0.x, -r0.x, l(7.50000000e-01), l(1.00000000e+00)
    let t366 = (-bitcast<f32>(r0i.x)) * 0.75 + 1.0;
    r0i.x = bitcast<i32>(t366);
    // 604: add r3.w, -r3.w, l(1.00000000e+00)
    r3.w = (-r3.w) + 1.0;
    // 605: add r7.w, r6.y, r3.w
    let t367 = bitcast<f32>(r6i.y) + r3.w;
    r7i.w = bitcast<i32>(t367);
    // 606: min r7.w, r7.w, l(1.00000000e+00)
    let t368 = min(bitcast<f32>(r7i.w), 1.0);
    r7i.w = bitcast<i32>(t368);
    // 607: add r7.w, r7.w, l(-1.00000000e+00)
    let t369 = bitcast<f32>(r7i.w) + -1.0;
    r7i.w = bitcast<i32>(t369);
    // 608: mad r7.w, r10.w, r7.w, l(1.00000000e+00)
    let t370 = bitcast<f32>(r10i.w) * bitcast<f32>(r7i.w) + 1.0;
    r7i.w = bitcast<i32>(t370);
    // 609: mul r7.w, r13.x, r7.w
    let t371 = bitcast<f32>(r13i.x) * bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t371);
    // 610: add r14.xzw, -r3.xxyz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t372 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r14.x = t372.x;
    r14.z = t372.y;
    r14.w = t372.z;
    // 611: mad r3.xyz, r7.w, r14.xzwx, r3.xyzx
    let t373 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r14.xzw + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t373.x);
    r3i.y = bitcast<i32>(t373.y);
    r3i.z = bitcast<i32>(t373.z);
    // 612: mad r2.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r2.xyzx
    let t374 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t374.x);
    r2i.y = bitcast<i32>(t374.y);
    r2i.z = bitcast<i32>(t374.z);
    // 613: dp3 r7.w, r2.xyzx, r2.xyzx
    let t375 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r7i.w = bitcast<i32>(t375);
    // 614: max r7.w, r7.w, l(1.17549435e-38)
    let t376 = max(bitcast<f32>(r7i.w), 1.1754944e-38);
    r7i.w = bitcast<i32>(t376);
    // 615: rsq r7.w, r7.w
    let t377 = inverseSqrt(bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t377);
    // 616: mul r2.xyz, r2.xyzx, r7.w
    let t378 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r2i.x = bitcast<i32>(t378.x);
    r2i.y = bitcast<i32>(t378.y);
    r2i.z = bitcast<i32>(t378.z);
    // 617: dp3 r2.x, r7.xyzx, r2.xyzx
    let t379 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t379);
    // 618: add r2.x, r2.x, l(3.00000000e+00)
    let t380 = bitcast<f32>(r2i.x) + 3.0;
    r2i.x = bitcast<i32>(t380);
    // 619: mul_sat r2.x, r2.x, l(2.50000000e-01)
    let t381 = saturate(bitcast<f32>(r2i.x) * 0.25);
    r2i.x = bitcast<i32>(t381);
    // 620: mad r2.xyz, r12.xyzx, r2.x, -r13.yzwy
    let t382 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) + (-vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w));
    r2i.x = bitcast<i32>(t382.x);
    r2i.y = bitcast<i32>(t382.y);
    r2i.z = bitcast<i32>(t382.z);
    // 621: mad r2.xyz, r13.x, r2.xyzx, r13.yzwy
    let t383 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w);
    r2i.x = bitcast<i32>(t383.x);
    r2i.y = bitcast<i32>(t383.y);
    r2i.z = bitcast<i32>(t383.z);
    // 622: mov_sat r7.xyz, r2.xyzx
    let t384 = saturate(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r7i.x = bitcast<i32>(t384.x);
    r7i.y = bitcast<i32>(t384.y);
    r7i.z = bitcast<i32>(t384.z);
    // 623: add r14.xzw, r2.xxyz, -r7.xxyz
    let t385 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r14.x = t385.x;
    r14.z = t385.y;
    r14.w = t385.z;
    // 624: mad r7.xyz, r11.y, r14.xzwx, r7.xyzx
    let t386 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)) * r14.xzw + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t386.x);
    r7i.y = bitcast<i32>(t386.y);
    r7i.z = bitcast<i32>(t386.z);
    // 625: max r7.w, r12.y, r12.x
    let t387 = max(bitcast<f32>(r12i.y), bitcast<f32>(r12i.x));
    r7i.w = bitcast<i32>(t387);
    // 626: max r7.w, r12.z, r7.w
    let t388 = max(bitcast<f32>(r12i.z), bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t388);
    // 627: min r11.yz, r7.w, l(0.00000000e+00, 1.00000000e+01, 7.00000000e+00, 0.00000000e+00)
    let t389 = min(vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)), vec2<f32>(10.0, 7.0));
    r11i.y = bitcast<i32>(t389.x);
    r11i.z = bitcast<i32>(t389.y);
    // 628: mad r7.xyz, r10.xyzx, r14.y, r7.xyzx
    let t390 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * r14.yyy + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t390.x);
    r7i.y = bitcast<i32>(t390.y);
    r7i.z = bitcast<i32>(t390.z);
    // 629: dp3 r7.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t391 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t391);
    // 630: add r8.w, r11.y, l(-1.00000000e+00)
    r8.w = bitcast<f32>(r11i.y) + -1.0;
    // 631: add r12.xyz, -r7.xyzx, r7.w
    let t392 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r12i.x = bitcast<i32>(t392.x);
    r12i.y = bitcast<i32>(t392.y);
    r12i.z = bitcast<i32>(t392.z);
    // 632: mad r12.xyz, -r8.w, r12.xyzx, r7.xyzx
    let t393 = (-r8.www) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r12i.x = bitcast<i32>(t393.x);
    r12i.y = bitcast<i32>(t393.y);
    r12i.z = bitcast<i32>(t393.z);
    // 633: dp3 r0.y, r0.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t394 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w), vec3<f32>(0.299, 0.587, 0.114));
    r0i.y = bitcast<i32>(t394);
    // 634: add r0.y, r0.y, l(-1.00000001e-01)
    let t395 = bitcast<f32>(r0i.y) + -0.1;
    r0i.y = bitcast<i32>(t395);
    // 635: mul r0.y, r0.y, l(1.28749990e+00)
    let t396 = bitcast<f32>(r0i.y) * 1.2874999;
    r0i.y = bitcast<i32>(t396);
    // 636: add r0.z, r6.w, l(-8.99999976e-01)
    let t397 = r6.w + -0.9;
    r0i.z = bitcast<i32>(t397);
    // 637: mul_sat r0.z, r0.z, l(1.11111069e+01)
    let t398 = saturate(bitcast<f32>(r0i.z) * 11.111107);
    r0i.z = bitcast<i32>(t398);
    // 638: mad r0.w, r0.z, l(-2.00000000e+00), l(3.00000000e+00)
    r0.w = bitcast<f32>(r0i.z) * -2.0 + 3.0;
    // 639: mul r0.z, r0.z, r0.z
    let t399 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t399);
    // 640: mul r0.z, r0.z, r0.w
    let t400 = bitcast<f32>(r0i.z) * r0.w;
    r0i.z = bitcast<i32>(t400);
    // 641: mul r0.w, r1.z, l(1.04999995e+00)
    r0.w = r1.z * 1.05;
    // 642: min r0.z, r0.z, l(1.00000000e+00)
    let t401 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t401);
    // 643: mul r0.z, r0.z, r0.y
    let t402 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.y);
    r0i.z = bitcast<i32>(t402);
    // 644: max r0.z, r0.w, r0.z
    let t403 = max(r0.w, bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t403);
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
    let t404 = saturate(r1.zzz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t404.x);
    r2i.y = bitcast<i32>(t404.y);
    r2i.z = bitcast<i32>(t404.z);
    // 653: add r1.z, r2.w, l(-1.00000000e+00)
    r1.z = bitcast<f32>(r2i.w) + -1.0;
    // 654: min r1.w, r2.w, l(1.00000000e+00)
    let t405 = min(bitcast<f32>(r2i.w), 1.0);
    r1i.w = bitcast<i32>(t405);
    // 655: dp3 r2.w, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t406 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t406);
    // 656: add r14.xyz, -r2.xyzx, r2.w
    let t407 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r14.x = t407.x;
    r14.y = t407.y;
    r14.z = t407.z;
    // 657: mad r2.xyz, r1.w, r14.xyzx, r2.xyzx
    let t408 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t408.x);
    r2i.y = bitcast<i32>(t408.y);
    r2i.z = bitcast<i32>(t408.z);
    // 658: mov_sat r9.w, r9.w
    let t409 = saturate(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t409);
    // 659: dp2 r1.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r5.xzxx
    let t410 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r5i.x), r5.z));
    r1i.w = bitcast<i32>(t410);
    // 660: add r2.w, r9.w, r11.z
    let t411 = bitcast<f32>(r9i.w) + bitcast<f32>(r11i.z);
    r2i.w = bitcast<i32>(t411);
    // 661: add r1.w, r1.w, r2.w
    let t412 = bitcast<f32>(r1i.w) + bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t412);
    // 662: add r1.w, r1.w, l(-8.00000012e-01)
    let t413 = bitcast<f32>(r1i.w) + -0.8;
    r1i.w = bitcast<i32>(t413);
    // 663: mad r1.w, r1.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t414 = bitcast<f32>(r1i.w) * -0.16129033 + 1.0;
    r1i.w = bitcast<i32>(t414);
    // 664: max r1.w, r1.w, l(3.30000013e-01)
    let t415 = max(bitcast<f32>(r1i.w), 0.33);
    r1i.w = bitcast<i32>(t415);
    // 665: min r1.w, r1.w, l(1.00000000e+00)
    let t416 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t416);
    // 666: dp3 r2.w, r5.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t417 = dot(vec3<f32>(bitcast<f32>(r5i.x), r5.y, r5.z), vec3<f32>(0.8, 1.0, 0.6));
    r2i.w = bitcast<i32>(t417);
    // 667: add r2.xyz, r2.xyzx, r10.xyzx
    let t418 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r2i.x = bitcast<i32>(t418.x);
    r2i.y = bitcast<i32>(t418.y);
    r2i.z = bitcast<i32>(t418.z);
    // 668: mul_sat r2.xyz, r1.w, r2.xyzx
    let t419 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t419.x);
    r2i.y = bitcast<i32>(t419.y);
    r2i.z = bitcast<i32>(t419.z);
    // 669: mul r1.w, r13.x, r9.w
    let t420 = bitcast<f32>(r13i.x) * bitcast<f32>(r9i.w);
    r1i.w = bitcast<i32>(t420);
    // 670: mul_sat r1.w, r2.w, r1.w
    let t421 = saturate(bitcast<f32>(r2i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t421);
    // 671: add r5.xyz, -r2.xyzx, r13.yzwy
    let t422 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w);
    r5i.x = bitcast<i32>(t422.x);
    r5.y = t422.y;
    r5.z = t422.z;
    // 672: mad r2.xyw, r1.w, r5.yzyx, r2.yzyx
    let t423 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.x)) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t423.x);
    r2i.y = bitcast<i32>(t423.y);
    r2i.w = bitcast<i32>(t423.z);
    // 673: ge r1.w, r2.x, r2.y
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 674: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 675: mov r10.xy, r2.yxyy
    let t424 = r2i.yx;
    r10i.x = t424.x;
    r10i.y = t424.y;
    // 676: mov r10.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t425 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r10i.z = t425.x;
    r10i.w = t425.y;
    // 677: add r13.xy, r2.xyxx, -r10.xyxx
    let t426 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)));
    r13i.x = bitcast<i32>(t426.x);
    r13i.y = bitcast<i32>(t426.y);
    // 678: mov r13.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t427 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r13i.z = t427.x;
    r13.w = bitcast<f32>(t427.y);
    // 679: mad r10.xyzw, r1.w, r13.xyzw, r10.xyzw
    let t428 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), r13.w) + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t428.x);
    r10i.y = bitcast<i32>(t428.y);
    r10i.z = bitcast<i32>(t428.z);
    r10i.w = bitcast<i32>(t428.w);
    // 680: ge r1.w, r2.w, r10.x
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r10i.x));
    // 681: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 682: mov r2.xyz, r10.xywx
    let t429 = r10i.xyw;
    r2i.x = t429.x;
    r2i.y = t429.y;
    r2i.z = t429.z;
    // 683: mov r10.xyw, r2.wywx
    let t430 = r2i.wyx;
    r10i.x = t430.x;
    r10i.y = t430.y;
    r10i.w = t430.z;
    // 684: add r10.xyzw, -r2.xyzw, r10.xyzw
    let t431 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t431.x);
    r10i.y = bitcast<i32>(t431.y);
    r10i.z = bitcast<i32>(t431.z);
    r10i.w = bitcast<i32>(t431.w);
    // 685: mad r2.xyzw, r1.w, r10.xyzw, r2.xyzw
    let t432 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t432.x);
    r2i.y = bitcast<i32>(t432.y);
    r2i.z = bitcast<i32>(t432.z);
    r2i.w = bitcast<i32>(t432.w);
    // 686: min r1.w, r2.y, r2.w
    let t433 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r1i.w = bitcast<i32>(t433);
    // 687: add r1.w, -r1.w, r2.x
    let t434 = (-bitcast<f32>(r1i.w)) + bitcast<f32>(r2i.x);
    r1i.w = bitcast<i32>(t434);
    // 688: add r2.y, -r2.y, r2.w
    let t435 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t435);
    // 689: mad r2.w, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t436 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t436);
    // 690: div r2.y, r2.y, r2.w
    let t437 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t437);
    // 691: add r2.y, r2.y, r2.z
    let t438 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t438);
    // 692: add r2.z, r2.x, l(1.00000001e-10)
    let t439 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t439);
    // 693: div r1.w, r1.w, r2.z
    let t440 = bitcast<f32>(r1i.w) / bitcast<f32>(r2i.z);
    r1i.w = bitcast<i32>(t440);
    // 694: ge r2.z, r7.y, r7.z
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r7i.y) >= bitcast<f32>(r7i.z));
    // 695: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 696: add r2.w, -r7.z, r7.y
    let t441 = (-bitcast<f32>(r7i.z)) + bitcast<f32>(r7i.y);
    r2i.w = bitcast<i32>(t441);
    // 697: mad r2.z, r2.z, r2.w, r7.z
    let t442 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + bitcast<f32>(r7i.z);
    r2i.z = bitcast<i32>(t442);
    // 698: ge r2.w, r7.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r7i.x) >= bitcast<f32>(r2i.z));
    // 699: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 700: add r3.w, -r2.z, r7.x
    r3.w = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r7i.x);
    // 701: mad r2.z, r2.w, r3.w, r2.z
    let t443 = bitcast<f32>(r2i.w) * r3.w + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t443);
    // 702: min r2.x, r2.x, r2.z
    let t444 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t444);
    // 703: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t445 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t445.x);
    r2i.z = bitcast<i32>(t445.y);
    r2i.w = bitcast<i32>(t445.z);
    // 704: frc r2.yzw, r2.yyzw
    let t446 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t446.x);
    r2i.z = bitcast<i32>(t446.y);
    r2i.w = bitcast<i32>(t446.z);
    // 705: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t447 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t447.x);
    r2i.z = bitcast<i32>(t447.y);
    r2i.w = bitcast<i32>(t447.z);
    // 706: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t448 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t448.x);
    r2i.z = bitcast<i32>(t448.y);
    r2i.w = bitcast<i32>(t448.z);
    // 707: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t449 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t449.x);
    r2i.z = bitcast<i32>(t449.y);
    r2i.w = bitcast<i32>(t449.z);
    // 708: mad r2.yzw, r1.w, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t450 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t450.x);
    r2i.z = bitcast<i32>(t450.y);
    r2i.w = bitcast<i32>(t450.z);
    // 709: mul r1.w, r1.z, l(5.00000000e-01)
    let t451 = r1.z * 0.5;
    r1i.w = bitcast<i32>(t451);
    // 710: max r1.w, r1.w, l(0.00000000e+00)
    let t452 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t452);
    // 711: min r1.w, r1.w, l(5.00000000e-01)
    let t453 = min(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t453);
    // 712: mad r3.w, r5.w, l(8.00000012e-01), l(1.00000000e+00)
    r3.w = r5.w * 0.8 + 1.0;
    // 713: mad_sat r3.w, r3.w, l(-5.00000000e-01), l(1.00000000e+00)
    r3.w = saturate(r3.w * -0.5 + 1.0);
    // 714: add r5.x, -r3.w, r6.x
    let t454 = (-r3.w) + bitcast<f32>(r6i.x);
    r5i.x = bitcast<i32>(t454);
    // 715: mad r1.w, r1.w, r5.x, r3.w
    let t455 = bitcast<f32>(r1i.w) * bitcast<f32>(r5i.x) + r3.w;
    r1i.w = bitcast<i32>(t455);
    // 716: mov_sat r0.y, r0.y
    let t456 = saturate(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t456);
    // 717: max r0.y, r0.w, r0.y
    let t457 = max(r0.w, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t457);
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
    let t458 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r2i.x = bitcast<i32>(t458.x);
    r2i.y = bitcast<i32>(t458.y);
    r2i.z = bitcast<i32>(t458.z);
    // 726: mad r2.xyz, r0.w, r2.xyzx, r12.xyzx
    let t459 = r0.www * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r2i.x = bitcast<i32>(t459.x);
    r2i.y = bitcast<i32>(t459.y);
    r2i.z = bitcast<i32>(t459.z);
    // 727: mul r5.xyz, r0.y, r9.xyzx
    let t460 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r5i.x = bitcast<i32>(t460.x);
    r5.y = t460.y;
    r5.z = t460.z;
    // 728: mad r0.y, r0.z, l(1.20000005e-01), l(9.80000019e-01)
    let t461 = bitcast<f32>(r0i.z) * 0.120000005 + 0.98;
    r0i.y = bitcast<i32>(t461);
    // 729: min r0.z, r6.y, l(1.00000000e+00)
    let t462 = min(bitcast<f32>(r6i.y), 1.0);
    r0i.z = bitcast<i32>(t462);
    // 730: max r0.y, r0.z, r0.y
    let t463 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t463);
    // 731: mad r0.xzw, r8.xxyz, r6.z, r0.x
    let t464 = r8.xyz * vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t464.x);
    r0i.z = bitcast<i32>(t464.y);
    r0.w = t464.z;
    // 732: mul r0.xzw, r3.xxyz, r0.xxzw
    let t465 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w);
    r0i.x = bitcast<i32>(t465.x);
    r0i.z = bitcast<i32>(t465.y);
    r0.w = t465.z;
    // 733: mad r0.xzw, r0.xxzw, r2.xxyz, r5.xxyz
    let t466 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r5i.x), r5.y, r5.z);
    r0i.x = bitcast<i32>(t466.x);
    r0i.z = bitcast<i32>(t466.y);
    r0.w = t466.z;
    // 734: mul r0.xzw, r0.xxzw, r4.yyzw
    let t467 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w) * r4.yzw;
    r0i.x = bitcast<i32>(t467.x);
    r0i.z = bitcast<i32>(t467.y);
    r0.w = t467.z;
    // 735: max r0.xzw, r0.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t468 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t468.x);
    r0i.z = bitcast<i32>(t468.y);
    r0.w = t468.z;
    // 736: min o0.xyz, r0.y, r0.xzwx
    let t469 = min(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), r0.w));
    o0.x = t469.x;
    o0.y = t469.y;
    o0.z = t469.z;
    // 737: mul r0.xy, r1.xyxx, cb0[22].xyxx
    let t470 = r1.xy * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t470.x);
    r0i.y = bitcast<i32>(t470.y);
    // 738: lt r0.z, cb0[21].x, l(0.00000000e+00)
    r0i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 739: mad r0.w, -r1.y, cb0[22].y, cb0[22].y
    r0.w = (-r1.y) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    // 740: movc r0.y, r0.z, r0.w, r0.y
    r0i.y = select(r0i.y, bitcast<i32>(r0.w), (r0i.z != i32(0i)));
    // 741: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t471 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t471.x);
    r0i.y = bitcast<i32>(t471.y);
    // 742: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 743: frc r0.x, |r0.x|
    let t472 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t472);
    // 744: movc r0.x, r0.z, r0.x, -r0.x
    let t473 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t473);
    // 745: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 746: frc r0.y, |r0.y|
    let t474 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t474);
    // 747: movc r0.y, r0.z, r0.y, -r0.y
    let t475 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t475);
    // 748: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t476 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t476.x);
    r0i.y = bitcast<i32>(t476.y);
    // 749: ftoi r0.xy, r0.xyxx
    let t477 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t477.x;
    r0i.y = t477.y;
    // 750: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 751: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 752: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t478 = 0.0625 * ac_eye_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t478);
    // 753: mov_sat r4.x, r4.x
    r4.x = saturate(r4.x);
    // 754: ge r0.x, r4.x, r0.x
    r0i.x = select(i32(0i), i32(-1i), r4.x >= bitcast<f32>(r0i.x));
    // 755: and o0.w, r0.x, l(1065353216)
    let t479 = bitcast<f32>(r0i.x & 1065353216i);
    o0.w = t479;
    // 756: discard_z r0.x
    if (r0i.x == 0i) { discard; }
    // 757: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_eye(i, front, ac_main_shadow(i));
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
