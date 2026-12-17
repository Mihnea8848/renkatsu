// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/nail, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_nail_icb = array<vec4<f32>, 19>(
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
fn ac_nail(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 61: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 62: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 63: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 64: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 65: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0i.z = bitcast<i32>(t4.y);
    r0i.w = bitcast<i32>(t4.z);
    // 66: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 67: movc r1.y, r0.x, r0.z, cb0[65].z
    r1i.y = select(bitcast<i32>(ac_view_col(1).z), r0i.z, (r0i.x != i32(0i)));
    // 68: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 69: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0i.z = t5.y;
    // 70: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 71: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0i.z = bitcast<i32>(t6.z);
    // 72: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 73: add r0.xy, r0.z, r0.xwxx
    let t8 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 74: mad r0.zw, v5.xxxy, cb4[13].xxxy, cb4[13].zzzw
    let t9 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r0i.z = bitcast<i32>(t9.x);
    r0i.w = bitcast<i32>(t9.y);
    // 75: sample_indexable(texture2d) r2.xyz, r0.zwzz, t0.xywz, s2
    let t10 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.5, 0.5, 1.0, 0.5)).xyw;
    r2.x = t10.x;
    r2.y = t10.y;
    r2.z = t10.z;
    // 76: mul r2.x, r2.x, r2.z
    r2.x = r2.x * r2.z;
    // 77: mad r0.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t11 = r2.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r0i.z = bitcast<i32>(t11.x);
    r0i.w = bitcast<i32>(t11.y);
    // 78: dp2 r1.w, r0.zwzz, r0.zwzz
    let t12 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.w = bitcast<i32>(t12);
    // 79: min r1.w, r1.w, l(1.00000000e+00)
    let t13 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t13);
    // 80: add r1.w, -r1.w, l(1.00000000e+00)
    let t14 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t14);
    // 81: sqrt r1.w, r1.w
    let t15 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t15);
    // 82: max r1.w, r1.w, l(1.00000002e-16)
    let t16 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t16);
    // 83: mul r2.xy, r0.zwzz, cb4[17].y
    let t17 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * m.ext[17].yy;
    r2.x = t17.x;
    r2.y = t17.y;
    // 84: mov_sat r0.z, cb4[17].y
    let t18 = saturate(m.ext[17].y);
    r0i.z = bitcast<i32>(t18);
    // 85: add r0.w, r1.w, l(-1.00000000e+00)
    let t19 = bitcast<f32>(r1i.w) + -1.0;
    r0i.w = bitcast<i32>(t19);
    // 86: mad r2.z, r0.z, r0.w, l(1.00000000e+00)
    r2.z = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w) + 1.0;
    // 87: mov r3.x, v6.x
    r3.x = v6.x;
    // 88: mov r3.y, v8.x
    r3.y = v8.x;
    // 89: mov r3.z, v7.x
    r3.z = v7.x;
    // 90: dp3 r3.x, r3.xyzx, r2.xyzx
    r3.x = dot(r3.xyz, r2.xyz);
    // 91: mov r4.x, v6.y
    r4.x = v6.y;
    // 92: mov r4.y, v8.y
    r4.y = v8.y;
    // 93: mov r4.z, v7.y
    r4.z = v7.y;
    // 94: dp3 r3.y, r4.xyzx, r2.xyzx
    r3.y = dot(r4.xyz, r2.xyz);
    // 95: mov r4.x, v6.z
    r4.x = v6.z;
    // 96: mov r4.y, v8.z
    r4.y = v8.z;
    // 97: mov r4.z, v7.z
    r4.z = v7.z;
    // 98: dp3 r3.z, r4.xyzx, r2.xyzx
    r3.z = dot(r4.xyz, r2.xyz);
    // 99: dp3 r0.z, r3.xyzx, r3.xyzx
    let t20 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t20);
    // 100: rsq r0.z, r0.z
    let t21 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t21);
    // 101: mul r2.xyz, r0.z, r3.xyzx
    let t22 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r2.x = t22.x;
    r2.y = t22.y;
    r2.z = t22.z;
    // 102: mad r0.zw, v5.xxxy, cb4[11].xxxy, cb4[11].zzzw
    let t23 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r0i.z = bitcast<i32>(t23.x);
    r0i.w = bitcast<i32>(t23.y);
    // 103: sample_indexable(texture2d) r3.xyz, r0.zwzz, t1.xyzw, s3
    let t24 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyz;
    r3.x = t24.x;
    r3.y = t24.y;
    r3.z = t24.z;
    // 104: add r4.xyz, cb4[12].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t25 = m.ext[12].xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r4.x = t25.x;
    r4.y = t25.y;
    r4.z = t25.z;
    // 105: mad r4.xyz, r3.x, r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t26 = r3.xxx * r4.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t26.x;
    r4.y = t26.y;
    r4.z = t26.z;
    // 106: add r5.xyz, -r4.xyzx, cb4[10].xyzx
    let t27 = (-r4.xyz) + m.ext[10].xyz;
    r5.x = t27.x;
    r5.y = t27.y;
    r5.z = t27.z;
    // 107: mad r3.xyw, r3.y, r5.xyxz, r4.xyxz
    let t28 = r3.yyy * r5.xyz + r4.xyz;
    r3.x = t28.x;
    r3.y = t28.y;
    r3.w = t28.z;
    // 108: add r4.xyz, -r3.xywx, cb4[9].xyzx
    let t29 = (-r3.xyw) + m.ext[9].xyz;
    r4.x = t29.x;
    r4.y = t29.y;
    r4.z = t29.z;
    // 109: mad r3.xyz, r3.z, r4.xyzx, r3.xywx
    let t30 = r3.zzz * r4.xyz + r3.xyw;
    r3.x = t30.x;
    r3.y = t30.y;
    r3.z = t30.z;
    // 110: mad r0.zw, v5.xxxy, cb4[8].xxxy, cb4[8].zzzw
    let t31 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r0i.z = bitcast<i32>(t31.x);
    r0i.w = bitcast<i32>(t31.y);
    // 111: mul r1.w, cb4[7].z, l(6.28318548e+00)
    let t32 = m.ext[7].z * 6.2831855;
    r1i.w = bitcast<i32>(t32);
    // 112: mad r3.w, cb4[7].w, l(-2.00000000e+00), l(2.00000000e+00)
    r3.w = m.ext[7].w * -2.0 + 2.0;
    // 113: add r4.x, r3.w, r3.w
    r4.x = r3.w + r3.w;
    // 114: sincos r5.x, r6.x, r1.w
    r5.x = sin(bitcast<f32>(r1i.w));
    let t33 = cos(bitcast<f32>(r1i.w));
    r6i.x = bitcast<i32>(t33);
    // 115: add r1.w, -r3.w, l(5.00000000e-01)
    let t34 = (-r3.w) + 0.5;
    r1i.w = bitcast<i32>(t34);
    // 116: add r4.yz, v5.xxyx, cb4[7].xxyx
    let t35 = v5.xy + m.ext[7].xy;
    r4.y = t35.x;
    r4.z = t35.y;
    // 117: mad r4.xy, r4.x, r4.yzyy, r1.w
    let t36 = r4.xx * r4.yz + vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r4.x = t36.x;
    r4.y = t36.y;
    // 118: add r4.xy, r4.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t37 = r4.xy + vec2<f32>(-0.5, -0.5);
    r4.x = t37.x;
    r4.y = t37.y;
    // 119: mov r7.x, -r5.x
    r7i.x = (-bitcast<i32>(r5.x));
    // 120: mov r7.y, r6.x
    r7i.y = r6i.x;
    // 121: mov r7.z, r5.x
    r7i.z = bitcast<i32>(r5.x);
    // 122: dp2 r5.x, r4.xyxx, r7.yzyy
    r5.x = dot(r4.xy, vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    // 123: dp2 r5.y, r4.xyxx, r7.xyxx
    r5.y = dot(r4.xy, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)));
    // 124: add r4.xy, r5.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t38 = r5.xy + vec2<f32>(0.5, 0.5);
    r4.x = t38.x;
    r4.y = t38.y;
    // 125: sample_indexable(texture2d) r4.xyzw, r4.xyxx, t2.xyzw, s5
    r4 = ac_sample(line_tex, 3u, r4.xy, vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    // 126: sample_indexable(texture2d) r5.xyz, r0.zwzz, t3.xyzw, s4
    let t39 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyz;
    r5.x = t39.x;
    r5.y = t39.y;
    r5.z = t39.z;
    // 127: mad r3.xyz, r5.xyzx, cb4[12].w, r3.xyzx
    let t40 = r5.xyz * m.ext[12].www + r3.xyz;
    r3.x = t40.x;
    r3.y = t40.y;
    r3.z = t40.z;
    // 128: mul r0.z, r4.w, cb4[6].w
    let t41 = r4.w * m.ext[6].w;
    r0i.z = bitcast<i32>(t41);
    // 129: mad r4.xyz, r4.xyzx, cb4[6].xyzx, -r3.xyzx
    let t42 = r4.xyz * m.ext[6].xyz + (-r3.xyz);
    r4.x = t42.x;
    r4.y = t42.y;
    r4.z = t42.z;
    // 130: mad r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t43 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + r3.xyz;
    r3.x = t43.x;
    r3.y = t43.y;
    r3.z = t43.z;
    // 131: mul r0.z, cb4[0].z, l(6.28318548e+00)
    let t44 = m.ext[0].z * 6.2831855;
    r0i.z = bitcast<i32>(t44);
    // 132: mad r0.w, cb4[0].w, l(-2.00000000e+00), l(2.00000000e+00)
    let t45 = m.ext[0].w * -2.0 + 2.0;
    r0i.w = bitcast<i32>(t45);
    // 133: add r1.w, r0.w, r0.w
    let t46 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t46);
    // 134: sincos r4.x, r5.x, r0.z
    r4.x = sin(bitcast<f32>(r0i.z));
    r5.x = cos(bitcast<f32>(r0i.z));
    // 135: add r0.z, -r0.w, l(5.00000000e-01)
    let t47 = (-bitcast<f32>(r0i.w)) + 0.5;
    r0i.z = bitcast<i32>(t47);
    // 136: add r4.yz, v5.xxyx, cb4[0].xxyx
    let t48 = v5.xy + m.ext[0].xy;
    r4.y = t48.x;
    r4.z = t48.y;
    // 137: mad r0.zw, r1.w, r4.yyyz, r0.z
    let t49 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.yz + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t49.x);
    r0i.w = bitcast<i32>(t49.y);
    // 138: add r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t50 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(-0.5, -0.5);
    r0i.z = bitcast<i32>(t50.x);
    r0i.w = bitcast<i32>(t50.y);
    // 139: mov r6.x, -r4.x
    r6i.x = (-bitcast<i32>(r4.x));
    // 140: mov r6.y, r5.x
    r6i.y = bitcast<i32>(r5.x);
    // 141: mov r6.z, r4.x
    r6.z = r4.x;
    // 142: dp2 r4.x, r0.zwzz, r6.yzyy
    r4.x = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r6i.y), r6.z));
    // 143: dp2 r4.y, r0.zwzz, r6.xyxx
    r4.y = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    // 144: add r0.zw, r4.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t51 = r4.xy + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t51.x);
    r0i.w = bitcast<i32>(t51.y);
    // 145: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t4.xyzw, s6
    r4 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    // 146: mul r0.z, r4.w, cb4[4].w
    let t52 = r4.w * m.ext[4].w;
    r0i.z = bitcast<i32>(t52);
    // 147: mad r4.xyz, r4.xyzx, cb4[4].xyzx, -r3.xyzx
    let t53 = r4.xyz * m.ext[4].xyz + (-r3.xyz);
    r4.x = t53.x;
    r4.y = t53.y;
    r4.z = t53.z;
    // 148: mad r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t54 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + r3.xyz;
    r3.x = t54.x;
    r3.y = t54.y;
    r3.z = t54.z;
    // 149: mul r0.z, cb4[3].z, l(6.28318548e+00)
    let t55 = m.ext[3].z * 6.2831855;
    r0i.z = bitcast<i32>(t55);
    // 150: mad r0.w, cb4[3].w, l(-2.00000000e+00), l(2.00000000e+00)
    let t56 = m.ext[3].w * -2.0 + 2.0;
    r0i.w = bitcast<i32>(t56);
    // 151: add r1.w, r0.w, r0.w
    let t57 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t57);
    // 152: sincos r4.x, r5.x, r0.z
    r4.x = sin(bitcast<f32>(r0i.z));
    r5.x = cos(bitcast<f32>(r0i.z));
    // 153: add r0.z, -r0.w, l(5.00000000e-01)
    let t58 = (-bitcast<f32>(r0i.w)) + 0.5;
    r0i.z = bitcast<i32>(t58);
    // 154: add r4.yz, v5.xxyx, cb4[3].xxyx
    let t59 = v5.xy + m.ext[3].xy;
    r4.y = t59.x;
    r4.z = t59.y;
    // 155: mad r0.zw, r1.w, r4.yyyz, r0.z
    let t60 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.yz + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t60.x);
    r0i.w = bitcast<i32>(t60.y);
    // 156: add r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t61 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(-0.5, -0.5);
    r0i.z = bitcast<i32>(t61.x);
    r0i.w = bitcast<i32>(t61.y);
    // 157: mov r6.x, -r4.x
    r6i.x = (-bitcast<i32>(r4.x));
    // 158: mov r6.y, r5.x
    r6i.y = bitcast<i32>(r5.x);
    // 159: mov r6.z, r4.x
    r6.z = r4.x;
    // 160: dp2 r4.x, r0.zwzz, r6.yzyy
    r4.x = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r6i.y), r6.z));
    // 161: dp2 r4.y, r0.zwzz, r6.xyxx
    r4.y = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    // 162: add r0.zw, r4.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t62 = r4.xy + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t62.x);
    r0i.w = bitcast<i32>(t62.y);
    // 163: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t5.xyzw, s7
    r4 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    // 164: mul r0.z, r4.w, cb4[2].w
    let t63 = r4.w * m.ext[2].w;
    r0i.z = bitcast<i32>(t63);
    // 165: mad r4.xyz, r4.xyzx, cb4[2].xyzx, -r3.xyzx
    let t64 = r4.xyz * m.ext[2].xyz + (-r3.xyz);
    r4.x = t64.x;
    r4.y = t64.y;
    r4.z = t64.z;
    // 166: mad r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t65 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + r3.xyz;
    r3.x = t65.x;
    r3.y = t65.y;
    r3.z = t65.z;
    // 167: mul r0.zw, r2.y, cb0[65].xxxy
    let t66 = r2.yy * ac_view_col(1).xy;
    r0i.z = bitcast<i32>(t66.x);
    r0i.w = bitcast<i32>(t66.y);
    // 168: mad r0.zw, cb0[64].xxxy, r2.x, r0.zzzw
    let t67 = ac_view_col(0).xy * r2.xx + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t67.x);
    r0i.w = bitcast<i32>(t67.y);
    // 169: mad r0.zw, cb0[66].xxxy, r2.z, r0.zzzw
    let t68 = ac_view_col(2).xy * r2.zz + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t68.x);
    r0i.w = bitcast<i32>(t68.y);
    // 170: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t69 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t69.x);
    r0i.w = bitcast<i32>(t69.y);
    // 171: sample_indexable(texture2d) r4.xyz, r0.zwzz, t6.xyzw, s1
    let t70 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyz;
    r4.x = t70.x;
    r4.y = t70.y;
    r4.z = t70.z;
    // 172: max r0.z, cb4[17].x, l(0.00000000e+00)
    let t71 = max(m.ext[17].x, 0.0);
    r0i.z = bitcast<i32>(t71);
    // 173: min r0.z, r0.z, l(1.00000000e+01)
    let t72 = min(bitcast<f32>(r0i.z), 10.0);
    r0i.z = bitcast<i32>(t72);
    // 174: add r4.xyz, -r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t73 = (-r4.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t73.x;
    r4.y = t73.y;
    r4.z = t73.z;
    // 175: add r5.xyz, -r3.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t74 = (-r3.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r5.x = t74.x;
    r5.y = t74.y;
    r5.z = t74.z;
    // 176: mad r4.xyz, -r4.xyzx, r5.xyzx, -r3.xyzx
    let t75 = (-r4.xyz) * r5.xyz + (-r3.xyz);
    r4.x = t75.x;
    r4.y = t75.y;
    r4.z = t75.z;
    // 177: add r4.xyz, r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t76 = r4.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t76.x;
    r4.y = t76.y;
    r4.z = t76.z;
    // 178: mad_sat r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t77 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + r3.xyz);
    r3.x = t77.x;
    r3.y = t77.y;
    r3.z = t77.z;
    // 179: mad r4.xyz, r3.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t78 = r3.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r4.x = t78.x;
    r4.y = t78.y;
    r4.z = t78.z;
    // 180: add r0.z, r4.y, r4.x
    let t79 = r4.y + r4.x;
    r0i.z = bitcast<i32>(t79);
    // 181: add r0.z, r4.z, r0.z
    let t80 = r4.z + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t80);
    // 182: mad r5.xyz, r0.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t81 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r5.x = t81.x;
    r5.y = t81.y;
    r5.z = t81.z;
    // 183: mad r0.z, r5.x, l(7.50000000e-01), l(1.00000000e+00)
    let t82 = r5.x * 0.75 + 1.0;
    r0i.z = bitcast<i32>(t82);
    // 184: dp3 r0.w, v7.xyzx, v7.xyzx
    let t83 = dot(v7.xyz, v7.xyz);
    r0i.w = bitcast<i32>(t83);
    // 185: rsq r0.w, r0.w
    let t84 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t84);
    // 186: mul r6.xyz, r0.w, v7.xyzx
    let t85 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * v7.xyz;
    r6i.x = bitcast<i32>(t85.x);
    r6i.y = bitcast<i32>(t85.y);
    r6.z = t85.z;
    // 187: max r1.w, cb0[7].y, cb0[7].x
    let t86 = max(ac_light_color().y, ac_light_color().x);
    r1i.w = bitcast<i32>(t86);
    // 188: max r1.w, r1.w, cb0[7].z
    let t87 = max(bitcast<f32>(r1i.w), ac_light_color().z);
    r1i.w = bitcast<i32>(t87);
    // 189: add r1.w, r1.w, l(1.00000001e-07)
    let t88 = bitcast<f32>(r1i.w) + 1.0e-7;
    r1i.w = bitcast<i32>(t88);
    // 190: div r7.xyz, cb0[7].xyzx, r1.w
    let t89 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r7i.x = bitcast<i32>(t89.x);
    r7i.y = bitcast<i32>(t89.y);
    r7i.z = bitcast<i32>(t89.z);
    // 191: dp3 r3.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r3.w = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 192: mul_sat r3.w, r3.w, l(1.00000000e+01)
    r3.w = saturate(r3.w * 10.0);
    // 193: mad r4.w, r3.w, l(-2.00000000e+00), l(3.00000000e+00)
    r4.w = r3.w * -2.0 + 3.0;
    // 194: mul r3.w, r3.w, r3.w
    r3.w = r3.w * r3.w;
    // 195: mul r3.w, r3.w, r4.w
    r3.w = r3.w * r4.w;
    // 196: dp3 r4.w, cb0[6].xyzx, cb0[6].xyzx
    r4.w = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    // 197: max r4.w, r4.w, l(1.17549435e-38)
    r4.w = max(r4.w, 1.1754944e-38);
    // 198: rsq r4.w, r4.w
    r4.w = inverseSqrt(r4.w);
    // 199: mul r8.xyz, r4.w, cb0[6].xyzx
    let t90 = r4.www * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r8.x = t90.x;
    r8.y = t90.y;
    r8.z = t90.z;
    // 200: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 201: mad r9.xyz, cb0[6].xyzx, r4.w, -r1.xyzx
    let t91 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * r4.www + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r9i.x = bitcast<i32>(t91.x);
    r9i.y = bitcast<i32>(t91.y);
    r9i.z = bitcast<i32>(t91.z);
    // 202: mad r9.xyz, r3.w, r9.xyzx, r1.xyzx
    let t92 = r3.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r9i.x = bitcast<i32>(t92.x);
    r9i.y = bitcast<i32>(t92.y);
    r9i.z = bitcast<i32>(t92.z);
    // 203: dp3 r3.w, r9.xyzx, r2.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), r2.xyz);
    // 204: mov_sat r4.w, r3.w
    r4.w = saturate(r3.w);
    // 205: mul r4.w, r4.w, l(9.52381015e-01)
    r4.w = r4.w * 0.952381;
    // 206: sample_c_lz_indexable(texture2d) r5.x, v4.xyxx, t9.x, s0, v4.z
    r5.x = ac_shadow;
    // 207: add r5.w, -cb3[27].x, l(1.00000000e+00)
    let t93 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r5i.w = bitcast<i32>(t93);
    // 208: mad r5.x, r5.x, cb3[27].x, r5.w
    r5.x = r5.x * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r5i.w);
    // 209: ge r5.w, l(0.00000000e+00), v4.z
    r5i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 210: ge r6.w, v4.z, l(1.00000000e+00)
    r6i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 211: or r5.w, r5.w, r6.w
    r5i.w = r5i.w | r6i.w;
    // 212: movc r5.x, r5.w, l(1.00000000e+00), r5.x
    r5.x = select(r5.x, 1.0, (r5i.w != i32(0i)));
    // 213: mul r5.x, r5.x, cb2[11].z
    r5.x = r5.x * vec4<f32>(0.0, 0.0, 1.0, 0.0).z;
    // 214: sample_indexable(texture2d) r4.w, r4.w, t7.xzwy, s8
    r4.w = textureSampleLevel(lamp_tex, ramp_samp, r4.ww, 0.0).y;
    // 215: div r0.xy, r0.xyxx, v1.w
    let t94 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t94.x);
    r0i.y = bitcast<i32>(t94.y);
    // 216: min r5.w, cb0[11].x, cb2[11].y
    let t95 = min(vec4<f32>(0.0).x, vec4<f32>(0.0, 0.0, 1.0, 0.0).y);
    r5i.w = bitcast<i32>(t95);
    // 217: ftoi r5.w, r5.w
    r5i.w = i32(bitcast<f32>(r5i.w));
    // 218: add r9.xyz, v2.xyzx, -cb0[20].xyzx
    let t96 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r9i.x = bitcast<i32>(t96.x);
    r9i.y = bitcast<i32>(t96.y);
    r9i.z = bitcast<i32>(t96.z);
    // 219: dp3 r6.w, r9.xyzx, r9.xyzx
    let t97 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r6i.w = bitcast<i32>(t97);
    // 220: mad_sat r6.w, r6.w, cb3[31].x, cb3[31].y
    let t98 = saturate(bitcast<f32>(r6i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r6i.w = bitcast<i32>(t98);
    // 221: mov r9.xyz, l(0, 0, 0, 0)
    let t99 = vec3<i32>(0i, 0i, 0i);
    r9i.x = t99.x;
    r9i.y = t99.y;
    r9i.z = t99.z;
    // 222: mov r7.w, l(0)
    r7i.w = 0i;
    // 223: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 224: uge r8.w, r7.w, r5.w
        r8i.w = select(i32(0i), i32(-1i), bitcast<u32>(r7i.w) >= bitcast<u32>(r5i.w));
        // 225: breakp_nz r8.w
        if (r8i.w != 0i) { break; }
        // 226: ushr r8.w, r7.w, l(2)
        r8i.w = bitcast<i32>(bitcast<u32>(r7i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 227: and r9.w, r7.w, l(3)
        r9i.w = r7i.w & 3i;
        // 228: dp4 r8.w, cb2[r8.w + 12].xyzw, icb[r9.w + 0].xyzw
        let t100 = dot(ac_per_draw(r8i.w + 12).xyzw, ac_nail_icb[r9i.w + 0].xyzw);
        r8i.w = bitcast<i32>(t100);
        // 229: ftoi r8.w, r8.w
        r8i.w = i32(bitcast<f32>(r8i.w));
        // 230: mad r10.xyz, -v2.xyzx, cb1[r8.w + 0].w, cb1[r8.w + 0].xyzx
        let t101 = (-v2.xyz) * vec4<f32>(0.0).www + vec4<f32>(0.0).xyz;
        r10i.x = bitcast<i32>(t101.x);
        r10i.y = bitcast<i32>(t101.y);
        r10i.z = bitcast<i32>(t101.z);
        // 231: dp3 r9.w, r10.xyzx, r10.xyzx
        let t102 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r9i.w = bitcast<i32>(t102);
        // 232: max r9.w, r9.w, l(6.10351563e-05)
        let t103 = max(bitcast<f32>(r9i.w), 6.1035156e-5);
        r9i.w = bitcast<i32>(t103);
        // 233: rsq r10.w, r9.w
        let t104 = inverseSqrt(bitcast<f32>(r9i.w));
        r10i.w = bitcast<i32>(t104);
        // 234: mul r10.xyz, r10.w, r10.xyzx
        let t105 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r10i.x = bitcast<i32>(t105.x);
        r10i.y = bitcast<i32>(t105.y);
        r10i.z = bitcast<i32>(t105.z);
        // 235: rcp r10.w, r9.w
        let t106 = 1.0 / bitcast<f32>(r9i.w);
        r10i.w = bitcast<i32>(t106);
        // 236: mul r9.w, r9.w, cb1[r8.w + 512].x
        let t107 = bitcast<f32>(r9i.w) * vec4<f32>(0.0).x;
        r9i.w = bitcast<i32>(t107);
        // 237: mad r9.w, -r9.w, r9.w, l(1.00000000e+00)
        let t108 = (-bitcast<f32>(r9i.w)) * bitcast<f32>(r9i.w) + 1.0;
        r9i.w = bitcast<i32>(t108);
        // 238: max r9.w, r9.w, l(0.00000000e+00)
        let t109 = max(bitcast<f32>(r9i.w), 0.0);
        r9i.w = bitcast<i32>(t109);
        // 239: mul r9.w, r9.w, r9.w
        let t110 = bitcast<f32>(r9i.w) * bitcast<f32>(r9i.w);
        r9i.w = bitcast<i32>(t110);
        // 240: mul r9.w, r9.w, r10.w
        let t111 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t111);
        // 241: dp3 r10.w, cb1[r8.w + 768].xyzx, r10.xyzx
        let t112 = dot(vec4<f32>(0.0).xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r10i.w = bitcast<i32>(t112);
        // 242: mad_sat r10.w, r10.w, cb1[r8.w + 512].z, cb1[r8.w + 512].w
        let t113 = saturate(bitcast<f32>(r10i.w) * vec4<f32>(0.0).z + vec4<f32>(0.0).w);
        r10i.w = bitcast<i32>(t113);
        // 243: mul r10.w, r10.w, r10.w
        let t114 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t114);
        // 244: mul r9.w, r9.w, r10.w
        let t115 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t115);
        // 245: ftoi r10.w, cb3[r8.w + 33].w
        r10i.w = i32(vec4<f32>(0.0).w);
        // 246: ige r11.x, r10.w, l(0)
        r11i.x = select(i32(0i), i32(-1i), r10i.w >= 0i);
        // 247: if_nz r11.x
        if (r11i.x != 0i) {
            // 248: ne r11.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r8.w + 33].z
            r11i.x = select(i32(0i), i32(-1i), 0.0 != vec4<f32>(0.0).z);
            // 249: if_nz r11.x
            if (r11i.x != 0i) {
                // 250: ge r11.xyz, |r10.zzyz|, |r10.xyxx|
                let t116 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) >= abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))));
                r11i.x = t116.x;
                r11i.y = t116.y;
                r11i.z = t116.z;
                // 251: and r11.x, r11.y, r11.x
                r11i.x = r11i.y & r11i.x;
                // 252: lt r12.xyz, -r10.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t117 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t117.x;
                r12i.y = t117.y;
                r12i.z = t117.z;
                // 253: movc r11.yw, r12.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t118 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r11i.y = t118.x;
                r11i.w = t118.y;
                // 254: and r12.x, r12.z, l(1065353216)
                r12i.x = r12i.z & 1065353216i;
                // 255: movc r11.z, r11.z, r11.w, r12.x
                r11i.z = select(r12i.x, r11i.w, (r11i.z != i32(0i)));
                // 256: movc r11.x, r11.x, r11.y, r11.z
                r11i.x = select(r11i.z, r11i.y, (r11i.x != i32(0i)));
                // 257: round_z r11.y, cb3[r8.w + 33].w
                let t119 = trunc(vec4<f32>(0.0).w);
                r11i.y = bitcast<i32>(t119);
                // 258: add r11.x, r11.x, r11.y
                let t120 = bitcast<f32>(r11i.x) + bitcast<f32>(r11i.y);
                r11i.x = bitcast<i32>(t120);
                // 259: ftoi r10.w, r11.x
                r10i.w = i32(bitcast<f32>(r11i.x));
                // 260: endif
            }
            // 261: ishl r10.w, r10.w, l(2)
            r10i.w = r10i.w << (bitcast<u32>(2i) & u32(31u));
            // 262: mul r11.xyzw, v2.y, cb3[r10.w + 290].xyzw
            let t121 = v2.yyyy * vec4<f32>(0.0).xyzw;
            r11i.x = bitcast<i32>(t121.x);
            r11i.y = bitcast<i32>(t121.y);
            r11i.z = bitcast<i32>(t121.z);
            r11i.w = bitcast<i32>(t121.w);
            // 263: mad r11.xyzw, cb3[r10.w + 289].xyzw, v2.x, r11.xyzw
            let t122 = vec4<f32>(0.0).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t122.x);
            r11i.y = bitcast<i32>(t122.y);
            r11i.z = bitcast<i32>(t122.z);
            r11i.w = bitcast<i32>(t122.w);
            // 264: mad r11.xyzw, cb3[r10.w + 291].xyzw, v2.z, r11.xyzw
            let t123 = vec4<f32>(0.0).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t123.x);
            r11i.y = bitcast<i32>(t123.y);
            r11i.z = bitcast<i32>(t123.z);
            r11i.w = bitcast<i32>(t123.w);
            // 265: add r11.xyzw, r11.xyzw, cb3[r10.w + 292].xyzw
            let t124 = vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) + vec4<f32>(0.0).xyzw;
            r11i.x = bitcast<i32>(t124.x);
            r11i.y = bitcast<i32>(t124.y);
            r11i.z = bitcast<i32>(t124.z);
            r11i.w = bitcast<i32>(t124.w);
            // 266: div r11.xyz, r11.xyzx, r11.w
            let t125 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) / vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t125.x);
            r11i.y = bitcast<i32>(t125.y);
            r11i.z = bitcast<i32>(t125.z);
            // 267: sample_c_lz_indexable(texture2d) r10.w, r11.xyxx, t10.x, s0, r11.z
            let t126 = 1.0;
            r10i.w = bitcast<i32>(t126);
            // 268: add r11.x, l(1.00000000e+00), -cb3[r8.w + 33].x
            let t127 = 1.0 + (-vec4<f32>(0.0).x);
            r11i.x = bitcast<i32>(t127);
            // 269: mad r10.w, r10.w, cb3[r8.w + 33].x, r11.x
            let t128 = bitcast<f32>(r10i.w) * vec4<f32>(0.0).x + bitcast<f32>(r11i.x);
            r10i.w = bitcast<i32>(t128);
            // 270: ge r11.x, l(0.00000000e+00), r11.z
            r11i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r11i.z));
            // 271: ge r11.y, r11.z, l(1.00000000e+00)
            r11i.y = select(i32(0i), i32(-1i), bitcast<f32>(r11i.z) >= 1.0);
            // 272: or r11.x, r11.y, r11.x
            r11i.x = r11i.y | r11i.x;
            // 273: movc r10.w, r11.x, l(1.00000000e+00), r10.w
            r10i.w = select(r10i.w, bitcast<i32>(1.0), (r11i.x != i32(0i)));
            // 274: else
        } else {
            // 275: mov r10.w, l(1.00000000e+00)
            r10i.w = bitcast<i32>(1.0);
            // 276: endif
        }
        // 277: add r11.x, -r10.w, l(1.00000000e+00)
        let t129 = (-bitcast<f32>(r10i.w)) + 1.0;
        r11i.x = bitcast<i32>(t129);
        // 278: mad r10.w, r6.w, r11.x, r10.w
        let t130 = bitcast<f32>(r6i.w) * bitcast<f32>(r11i.x) + bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t130);
        // 279: and r11.x, cb2[10].x, cb1[r8.w + 1280].x
        r11i.x = bitcast<i32>(vec4<f32>(0.0).x) & bitcast<i32>(vec4<f32>(0.0).x);
        // 280: mul r9.w, r9.w, r10.w
        let t131 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t131);
        // 281: mul r11.yzw, r9.w, cb1[r8.w + 256].xxyz
        let t132 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec4<f32>(0.0).xyz;
        r11i.y = bitcast<i32>(t132.x);
        r11i.z = bitcast<i32>(t132.y);
        r11i.w = bitcast<i32>(t132.z);
        // 282: dp3_sat r8.w, r2.xyzx, r10.xyzx
        let t133 = saturate(dot(r2.xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))));
        r8i.w = bitcast<i32>(t133);
        // 283: mad r10.xyz, r11.yzwy, r8.w, r9.xyzx
        let t134 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r10i.x = bitcast<i32>(t134.x);
        r10i.y = bitcast<i32>(t134.y);
        r10i.z = bitcast<i32>(t134.z);
        // 284: movc r9.xyz, r11.x, r10.xyzx, r9.xyzx
        let t135 = select(r9i.xyz, r10i.xyz, (r11i.xxx != vec3<i32>(0i)));
        r9i.x = t135.x;
        r9i.y = t135.y;
        r9i.z = t135.z;
        // 285: iadd r7.w, r7.w, l(1)
        r7i.w = r7i.w + 1i;
        // 286: endloop
    }
    // 287: mov r10.xyz, l(0, 0, 0, 0)
    let t136 = vec3<i32>(0i, 0i, 0i);
    r10i.x = t136.x;
    r10i.y = t136.y;
    r10i.z = t136.z;
    // 288: mov r7.w, l(0)
    r7i.w = 0i;
    // 289: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 290: uge r8.w, r7.w, r5.w
        r8i.w = select(i32(0i), i32(-1i), bitcast<u32>(r7i.w) >= bitcast<u32>(r5i.w));
        // 291: breakp_nz r8.w
        if (r8i.w != 0i) { break; }
        // 292: ushr r8.w, r7.w, l(2)
        r8i.w = bitcast<i32>(bitcast<u32>(r7i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 293: and r9.w, r7.w, l(3)
        r9i.w = r7i.w & 3i;
        // 294: dp4 r8.w, cb2[r8.w + 12].xyzw, icb[r9.w + 0].xyzw
        let t137 = dot(ac_per_draw(r8i.w + 12).xyzw, ac_nail_icb[r9i.w + 0].xyzw);
        r8i.w = bitcast<i32>(t137);
        // 295: ftoi r8.w, r8.w
        r8i.w = i32(bitcast<f32>(r8i.w));
        // 296: mad r11.xyz, -v2.xyzx, cb1[r8.w + 0].w, cb1[r8.w + 0].xyzx
        let t138 = (-v2.xyz) * vec4<f32>(0.0).www + vec4<f32>(0.0).xyz;
        r11i.x = bitcast<i32>(t138.x);
        r11i.y = bitcast<i32>(t138.y);
        r11i.z = bitcast<i32>(t138.z);
        // 297: dp3 r9.w, r11.xyzx, r11.xyzx
        let t139 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r9i.w = bitcast<i32>(t139);
        // 298: max r9.w, r9.w, l(6.10351563e-05)
        let t140 = max(bitcast<f32>(r9i.w), 6.1035156e-5);
        r9i.w = bitcast<i32>(t140);
        // 299: rsq r10.w, r9.w
        let t141 = inverseSqrt(bitcast<f32>(r9i.w));
        r10i.w = bitcast<i32>(t141);
        // 300: mul r11.xyz, r10.w, r11.xyzx
        let t142 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
        r11i.x = bitcast<i32>(t142.x);
        r11i.y = bitcast<i32>(t142.y);
        r11i.z = bitcast<i32>(t142.z);
        // 301: rcp r10.w, r9.w
        let t143 = 1.0 / bitcast<f32>(r9i.w);
        r10i.w = bitcast<i32>(t143);
        // 302: mul r9.w, r9.w, cb1[r8.w + 512].x
        let t144 = bitcast<f32>(r9i.w) * vec4<f32>(0.0).x;
        r9i.w = bitcast<i32>(t144);
        // 303: mad r9.w, -r9.w, r9.w, l(1.00000000e+00)
        let t145 = (-bitcast<f32>(r9i.w)) * bitcast<f32>(r9i.w) + 1.0;
        r9i.w = bitcast<i32>(t145);
        // 304: max r9.w, r9.w, l(0.00000000e+00)
        let t146 = max(bitcast<f32>(r9i.w), 0.0);
        r9i.w = bitcast<i32>(t146);
        // 305: mul r9.w, r9.w, r9.w
        let t147 = bitcast<f32>(r9i.w) * bitcast<f32>(r9i.w);
        r9i.w = bitcast<i32>(t147);
        // 306: mul r9.w, r9.w, r10.w
        let t148 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t148);
        // 307: dp3 r10.w, cb1[r8.w + 768].xyzx, r11.xyzx
        let t149 = dot(vec4<f32>(0.0).xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r10i.w = bitcast<i32>(t149);
        // 308: mad_sat r10.w, r10.w, cb1[r8.w + 512].z, cb1[r8.w + 512].w
        let t150 = saturate(bitcast<f32>(r10i.w) * vec4<f32>(0.0).z + vec4<f32>(0.0).w);
        r10i.w = bitcast<i32>(t150);
        // 309: mul r10.w, r10.w, r10.w
        let t151 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t151);
        // 310: mul r9.w, r9.w, r10.w
        let t152 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t152);
        // 311: ftoi r10.w, cb3[r8.w + 33].w
        r10i.w = i32(vec4<f32>(0.0).w);
        // 312: ige r11.w, r10.w, l(0)
        r11i.w = select(i32(0i), i32(-1i), r10i.w >= 0i);
        // 313: if_nz r11.w
        if (r11i.w != 0i) {
            // 314: ne r11.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r8.w + 33].z
            r11i.w = select(i32(0i), i32(-1i), 0.0 != vec4<f32>(0.0).z);
            // 315: if_nz r11.w
            if (r11i.w != 0i) {
                // 316: ge r12.xyz, |r11.zzyz|, |r11.xyxx|
                let t153 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.z), bitcast<f32>(r11i.y))) >= abs(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))));
                r12i.x = t153.x;
                r12i.y = t153.y;
                r12i.z = t153.z;
                // 317: and r11.w, r12.y, r12.x
                r11i.w = r12i.y & r12i.x;
                // 318: lt r12.xyw, -r11.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t154 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t154.x;
                r12i.y = t154.y;
                r12i.w = t154.z;
                // 319: movc r12.xy, r12.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t155 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r12i.x = t155.x;
                r12i.y = t155.y;
                // 320: and r12.w, r12.w, l(1065353216)
                r12i.w = r12i.w & 1065353216i;
                // 321: movc r12.y, r12.z, r12.y, r12.w
                r12i.y = select(r12i.w, r12i.y, (r12i.z != i32(0i)));
                // 322: movc r11.w, r11.w, r12.x, r12.y
                r11i.w = select(r12i.y, r12i.x, (r11i.w != i32(0i)));
                // 323: round_z r12.x, cb3[r8.w + 33].w
                let t156 = trunc(vec4<f32>(0.0).w);
                r12i.x = bitcast<i32>(t156);
                // 324: add r11.w, r11.w, r12.x
                let t157 = bitcast<f32>(r11i.w) + bitcast<f32>(r12i.x);
                r11i.w = bitcast<i32>(t157);
                // 325: ftoi r10.w, r11.w
                r10i.w = i32(bitcast<f32>(r11i.w));
                // 326: endif
            }
            // 327: ishl r10.w, r10.w, l(2)
            r10i.w = r10i.w << (bitcast<u32>(2i) & u32(31u));
            // 328: mul r12.xyzw, v2.y, cb3[r10.w + 290].xyzw
            let t158 = v2.yyyy * vec4<f32>(0.0).xyzw;
            r12i.x = bitcast<i32>(t158.x);
            r12i.y = bitcast<i32>(t158.y);
            r12i.z = bitcast<i32>(t158.z);
            r12i.w = bitcast<i32>(t158.w);
            // 329: mad r12.xyzw, cb3[r10.w + 289].xyzw, v2.x, r12.xyzw
            let t159 = vec4<f32>(0.0).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t159.x);
            r12i.y = bitcast<i32>(t159.y);
            r12i.z = bitcast<i32>(t159.z);
            r12i.w = bitcast<i32>(t159.w);
            // 330: mad r12.xyzw, cb3[r10.w + 291].xyzw, v2.z, r12.xyzw
            let t160 = vec4<f32>(0.0).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t160.x);
            r12i.y = bitcast<i32>(t160.y);
            r12i.z = bitcast<i32>(t160.z);
            r12i.w = bitcast<i32>(t160.w);
            // 331: add r12.xyzw, r12.xyzw, cb3[r10.w + 292].xyzw
            let t161 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + vec4<f32>(0.0).xyzw;
            r12i.x = bitcast<i32>(t161.x);
            r12i.y = bitcast<i32>(t161.y);
            r12i.z = bitcast<i32>(t161.z);
            r12i.w = bitcast<i32>(t161.w);
            // 332: div r12.xyz, r12.xyzx, r12.w
            let t162 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) / vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t162.x);
            r12i.y = bitcast<i32>(t162.y);
            r12i.z = bitcast<i32>(t162.z);
            // 333: sample_c_lz_indexable(texture2d) r10.w, r12.xyxx, t10.x, s0, r12.z
            let t163 = 1.0;
            r10i.w = bitcast<i32>(t163);
            // 334: add r11.w, l(1.00000000e+00), -cb3[r8.w + 33].x
            let t164 = 1.0 + (-vec4<f32>(0.0).x);
            r11i.w = bitcast<i32>(t164);
            // 335: mad r10.w, r10.w, cb3[r8.w + 33].x, r11.w
            let t165 = bitcast<f32>(r10i.w) * vec4<f32>(0.0).x + bitcast<f32>(r11i.w);
            r10i.w = bitcast<i32>(t165);
            // 336: ge r11.w, l(0.00000000e+00), r12.z
            r11i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r12i.z));
            // 337: ge r12.x, r12.z, l(1.00000000e+00)
            r12i.x = select(i32(0i), i32(-1i), bitcast<f32>(r12i.z) >= 1.0);
            // 338: or r11.w, r11.w, r12.x
            r11i.w = r11i.w | r12i.x;
            // 339: movc r10.w, r11.w, l(1.00000000e+00), r10.w
            r10i.w = select(r10i.w, bitcast<i32>(1.0), (r11i.w != i32(0i)));
            // 340: else
        } else {
            // 341: mov r10.w, l(1.00000000e+00)
            r10i.w = bitcast<i32>(1.0);
            // 342: endif
        }
        // 343: add r11.w, -r10.w, l(1.00000000e+00)
        let t166 = (-bitcast<f32>(r10i.w)) + 1.0;
        r11i.w = bitcast<i32>(t166);
        // 344: mad r10.w, r6.w, r11.w, r10.w
        let t167 = bitcast<f32>(r6i.w) * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t167);
        // 345: and r11.w, cb2[10].x, cb1[r8.w + 1280].x
        r11i.w = bitcast<i32>(vec4<f32>(0.0).x) & bitcast<i32>(vec4<f32>(0.0).x);
        // 346: mul r9.w, r9.w, r10.w
        let t168 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t168);
        // 347: mul r12.xyz, r9.w, cb1[r8.w + 256].xyzx
        let t169 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec4<f32>(0.0).xyz;
        r12i.x = bitcast<i32>(t169.x);
        r12i.y = bitcast<i32>(t169.y);
        r12i.z = bitcast<i32>(t169.z);
        // 348: dp3 r8.w, r11.xyzx, r2.xyzx
        let t170 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r2.xyz);
        r8i.w = bitcast<i32>(t170);
        // 349: mad r8.w, r8.w, l(5.00000000e-01), l(5.00000000e-01)
        let t171 = bitcast<f32>(r8i.w) * 0.5 + 0.5;
        r8i.w = bitcast<i32>(t171);
        // 350: mad r11.xyz, r8.w, r12.xyzx, r10.xyzx
        let t172 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r11i.x = bitcast<i32>(t172.x);
        r11i.y = bitcast<i32>(t172.y);
        r11i.z = bitcast<i32>(t172.z);
        // 351: movc r10.xyz, r11.w, r11.xyzx, r10.xyzx
        let t173 = select(r10i.xyz, r11i.xyz, (r11i.www != vec3<i32>(0i)));
        r10i.x = t173.x;
        r10i.y = t173.y;
        r10i.z = t173.z;
        // 352: iadd r7.w, r7.w, l(1)
        r7i.w = r7i.w + 1i;
        // 353: endloop
    }
    // 354: add r10.xyz, -r9.xyzx, r10.xyzx
    let t174 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t174.x);
    r10i.y = bitcast<i32>(t174.y);
    r10i.z = bitcast<i32>(t174.z);
    // 355: mad r9.xyz, r10.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r9.xyzx
    let t175 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t175.x);
    r9i.y = bitcast<i32>(t175.y);
    r9i.z = bitcast<i32>(t175.z);
    // 356: log r10.xyz, r9.xyzx
    let t176 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r10i.x = bitcast<i32>(t176.x);
    r10i.y = bitcast<i32>(t176.y);
    r10i.z = bitcast<i32>(t176.z);
    // 357: mul r10.xyz, r10.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t177 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r10i.x = bitcast<i32>(t177.x);
    r10i.y = bitcast<i32>(t177.y);
    r10i.z = bitcast<i32>(t177.z);
    // 358: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t178 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t178.x);
    r10i.y = bitcast<i32>(t178.y);
    r10i.z = bitcast<i32>(t178.z);
    // 359: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t179 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t179.x);
    r10i.y = bitcast<i32>(t179.y);
    r10i.z = bitcast<i32>(t179.z);
    // 360: mov_sat r9.xyz, r9.xyzx
    let t180 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t180.x);
    r9i.y = bitcast<i32>(t180.y);
    r9i.z = bitcast<i32>(t180.z);
    // 361: add r9.xyz, r10.xyzx, r9.xyzx
    let t181 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t181.x);
    r9i.y = bitcast<i32>(t181.y);
    r9i.z = bitcast<i32>(t181.z);
    // 362: dp3 r5.w, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t182 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t182);
    // 363: add r6.w, -r4.w, l(1.00000000e+00)
    let t183 = (-r4.w) + 1.0;
    r6i.w = bitcast<i32>(t183);
    // 364: mad_sat r6.w, r5.x, r6.w, r5.w
    let t184 = saturate(r5.x * bitcast<f32>(r6i.w) + bitcast<f32>(r5i.w));
    r6i.w = bitcast<i32>(t184);
    // 365: add r10.xy, r6.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t185 = vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + vec2<f32>(-0.7, -0.3);
    r10i.x = bitcast<i32>(t185.x);
    r10i.y = bitcast<i32>(t185.y);
    // 366: mul_sat r10.xy, r10.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t186 = saturate(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r10i.x = bitcast<i32>(t186.x);
    r10i.y = bitcast<i32>(t186.y);
    // 367: mad r10.zw, r10.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t187 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r10i.z = bitcast<i32>(t187.x);
    r10i.w = bitcast<i32>(t187.y);
    // 368: mul r10.xy, r10.xyxx, r10.xyxx
    let t188 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y));
    r10i.x = bitcast<i32>(t188.x);
    r10i.y = bitcast<i32>(t188.y);
    // 369: mul r10.xy, r10.xyxx, r10.zwzz
    let t189 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t189.x);
    r10i.y = bitcast<i32>(t189.y);
    // 370: min r10.xy, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t190 = min(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)), vec2<f32>(1.0, 1.0));
    r10i.x = bitcast<i32>(t190.x);
    r10i.y = bitcast<i32>(t190.y);
    // 371: max r7.w, r4.w, r10.x
    let t191 = max(r4.w, bitcast<f32>(r10i.x));
    r7i.w = bitcast<i32>(t191);
    // 372: mad r11.xyz, r8.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t192 = r8.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r11i.x = bitcast<i32>(t192.x);
    r11i.y = bitcast<i32>(t192.y);
    r11i.z = bitcast<i32>(t192.z);
    // 373: max r11.xyz, r11.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t193 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r11i.x = bitcast<i32>(t193.x);
    r11i.y = bitcast<i32>(t193.y);
    r11i.z = bitcast<i32>(t193.z);
    // 374: min r11.xyz, r11.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t194 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r11i.x = bitcast<i32>(t194.x);
    r11i.y = bitcast<i32>(t194.y);
    r11i.z = bitcast<i32>(t194.z);
    // 375: add r11.xyz, r1.xyzx, r11.xyzx
    let t195 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t195.x);
    r11i.y = bitcast<i32>(t195.y);
    r11i.z = bitcast<i32>(t195.z);
    // 376: dp3 r8.w, r11.xyzx, r11.xyzx
    let t196 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r8i.w = bitcast<i32>(t196);
    // 377: max r8.w, r8.w, l(1.17549435e-38)
    let t197 = max(bitcast<f32>(r8i.w), 1.1754944e-38);
    r8i.w = bitcast<i32>(t197);
    // 378: rsq r8.w, r8.w
    let t198 = inverseSqrt(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t198);
    // 379: mul r11.xyz, r8.w, r11.xyzx
    let t199 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t199.x);
    r11i.y = bitcast<i32>(t199.y);
    r11i.z = bitcast<i32>(t199.z);
    // 380: dp3 r8.w, r6.xyzx, r11.xyzx
    let t200 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r8i.w = bitcast<i32>(t200);
    // 381: add r11.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t201 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r11i.x = bitcast<i32>(t201.x);
    r11i.y = bitcast<i32>(t201.y);
    r11i.z = bitcast<i32>(t201.z);
    r11i.w = bitcast<i32>(t201.w);
    // 382: dp3 r9.w, r11.yzwy, r11.yzwy
    let t202 = dot(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r9i.w = bitcast<i32>(t202);
    // 383: sqrt r9.w, r9.w
    let t203 = sqrt(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t203);
    // 384: div_sat r9.w, r11.x, r9.w
    let t204 = saturate(bitcast<f32>(r11i.x) / bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t204);
    // 385: add r10.zw, r9.w, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t205 = vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r10i.z = bitcast<i32>(t205.x);
    r10i.w = bitcast<i32>(t205.y);
    // 386: mul r10.zw, r10.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t206 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r10i.z = bitcast<i32>(t206.x);
    r10i.w = bitcast<i32>(t206.y);
    // 387: mov_sat r10.z, r10.z
    let t207 = saturate(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t207);
    // 388: mul r9.w, r10.z, l(5.00000000e-01)
    let t208 = bitcast<f32>(r10i.z) * 0.5;
    r9i.w = bitcast<i32>(t208);
    // 389: max r10.w, r10.w, l(0.00000000e+00)
    let t209 = max(bitcast<f32>(r10i.w), 0.0);
    r10i.w = bitcast<i32>(t209);
    // 390: mad r10.z, -r10.z, l(5.00000000e-01), l(1.00000000e+00)
    let t210 = (-bitcast<f32>(r10i.z)) * 0.5 + 1.0;
    r10i.z = bitcast<i32>(t210);
    // 391: mad r9.w, r10.w, r10.z, r9.w
    let t211 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z) + bitcast<f32>(r9i.w);
    r9i.w = bitcast<i32>(t211);
    // 392: mul r10.z, r9.w, l(7.73993805e-02)
    let t212 = bitcast<f32>(r9i.w) * 0.07739938;
    r10i.z = bitcast<i32>(t212);
    // 393: add r10.w, r9.w, l(5.49999997e-02)
    let t213 = bitcast<f32>(r9i.w) + 0.055;
    r10i.w = bitcast<i32>(t213);
    // 394: mul r10.w, r10.w, l(9.47867334e-01)
    let t214 = bitcast<f32>(r10i.w) * 0.94786733;
    r10i.w = bitcast<i32>(t214);
    // 395: log r10.w, r10.w
    let t215 = log2(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t215);
    // 396: mul r10.w, r10.w, l(2.40000010e+00)
    let t216 = bitcast<f32>(r10i.w) * 2.4;
    r10i.w = bitcast<i32>(t216);
    // 397: exp r10.w, r10.w
    let t217 = exp2(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t217);
    // 398: ge r9.w, l(4.04499993e-02), r9.w
    r9i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r9i.w));
    // 399: movc r9.w, r9.w, r10.z, r10.w
    r9i.w = select(r10i.w, r10i.z, (r9i.w != i32(0i)));
    // 400: mad r10.z, -r9.w, l(-5.00000000e-01), r8.w
    let t218 = (-bitcast<f32>(r9i.w)) * -0.5 + bitcast<f32>(r8i.w);
    r10i.z = bitcast<i32>(t218);
    // 401: mad r10.w, -r9.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t219 = (-bitcast<f32>(r9i.w)) * -0.5 + 1.0;
    r10i.w = bitcast<i32>(t219);
    // 402: div r10.z, r10.z, r10.w
    let t220 = bitcast<f32>(r10i.z) / bitcast<f32>(r10i.w);
    r10i.z = bitcast<i32>(t220);
    // 403: add r10.w, r10.z, l(2.00000003e-01)
    let t221 = bitcast<f32>(r10i.z) + 0.2;
    r10i.w = bitcast<i32>(t221);
    // 404: mul r10.zw, r10.zzzw, l(0.00000000e+00, 0.00000000e+00, 7.69230783e-01, 7.69230783e-01)
    let t222 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec2<f32>(0.7692308, 0.7692308);
    r10i.z = bitcast<i32>(t222.x);
    r10i.w = bitcast<i32>(t222.y);
    // 405: max r11.xyz, r7.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t223 = max(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r11i.x = bitcast<i32>(t223.x);
    r11i.y = bitcast<i32>(t223.y);
    r11i.z = bitcast<i32>(t223.z);
    // 406: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t224 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r11i.x = bitcast<i32>(t224.x);
    r11i.y = bitcast<i32>(t224.y);
    r11i.z = bitcast<i32>(t224.z);
    // 407: dp3 r11.w, r11.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t225 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r11i.w = bitcast<i32>(t225);
    // 408: ge r12.x, r11.y, r11.z
    r12i.x = select(i32(0i), i32(-1i), bitcast<f32>(r11i.y) >= bitcast<f32>(r11i.z));
    // 409: and r12.x, r12.x, l(1065353216)
    r12i.x = r12i.x & 1065353216i;
    // 410: add r12.yz, -r11.zzyz, r11.yyzy
    let t226 = (-vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y))) + vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r12i.y = bitcast<i32>(t226.x);
    r12i.z = bitcast<i32>(t226.y);
    // 411: mad r12.xy, r12.x, r12.yzyy, r11.zyzz
    let t227 = vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * vec2<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y));
    r12i.x = bitcast<i32>(t227.x);
    r12i.y = bitcast<i32>(t227.y);
    // 412: ge r12.w, r11.x, r12.x
    r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r11i.x) >= bitcast<f32>(r12i.x));
    // 413: and r12.w, r12.w, l(1065353216)
    r12i.w = r12i.w & 1065353216i;
    // 414: mov r12.z, r11.x
    r12i.z = r11i.x;
    // 415: add r13.xyz, -r12.xyzx, r12.zyxz
    let t228 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + vec3<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.y), bitcast<f32>(r12i.x));
    r13.x = t228.x;
    r13.y = t228.y;
    r13.z = t228.z;
    // 416: mad r12.xyz, r12.w, r13.xyzx, r12.xyzx
    let t229 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * r13.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t229.x);
    r12i.y = bitcast<i32>(t229.y);
    r12i.z = bitcast<i32>(t229.z);
    // 417: min r12.y, r12.y, r12.z
    let t230 = min(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.y = bitcast<i32>(t230);
    // 418: add r12.y, -r12.y, r12.x
    let t231 = (-bitcast<f32>(r12i.y)) + bitcast<f32>(r12i.x);
    r12i.y = bitcast<i32>(t231);
    // 419: add r12.x, r12.x, l(1.00000001e-10)
    let t232 = bitcast<f32>(r12i.x) + 1.0e-10;
    r12i.x = bitcast<i32>(t232);
    // 420: div r12.x, r12.y, r12.x
    let t233 = bitcast<f32>(r12i.y) / bitcast<f32>(r12i.x);
    r12i.x = bitcast<i32>(t233);
    // 421: mad r11.w, r11.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t234 = bitcast<f32>(r11i.w) * -0.3 + 0.3;
    r11i.w = bitcast<i32>(t234);
    // 422: max r1.w, r1.w, l(0.00000000e+00)
    let t235 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t235);
    // 423: max r11.w, r1.w, r11.w
    let t236 = max(bitcast<f32>(r1i.w), bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t236);
    // 424: mul r11.xyz, r11.w, r11.xyzx
    let t237 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t237.x);
    r11i.y = bitcast<i32>(t237.y);
    r11i.z = bitcast<i32>(t237.z);
    // 425: mad r11.w, r12.x, l(2.50000000e-01), l(1.00000000e+00)
    let t238 = bitcast<f32>(r12i.x) * 0.25 + 1.0;
    r11i.w = bitcast<i32>(t238);
    // 426: mul r11.xyz, r11.w, r11.xyzx
    let t239 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t239.x);
    r11i.y = bitcast<i32>(t239.y);
    r11i.z = bitcast<i32>(t239.z);
    // 427: log r12.yzw, r11.xxyz
    let t240 = log2(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r12i.y = bitcast<i32>(t240.x);
    r12i.z = bitcast<i32>(t240.y);
    r12i.w = bitcast<i32>(t240.z);
    // 428: mul r13.xyz, r12.yzwy, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t241 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13.x = t241.x;
    r13.y = t241.y;
    r13.z = t241.z;
    // 429: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t242 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t242.x;
    r13.y = t242.y;
    r13.z = t242.z;
    // 430: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t243 = min(r13.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r13.x = t243.x;
    r13.y = t243.y;
    r13.z = t243.z;
    // 431: mov_sat r11.xyz, r11.xyzx
    let t244 = saturate(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r11i.x = bitcast<i32>(t244.x);
    r11i.y = bitcast<i32>(t244.y);
    r11i.z = bitcast<i32>(t244.z);
    // 432: add r13.xyz, r13.xyzx, r11.xyzx
    let t245 = r13.xyz + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r13.x = t245.x;
    r13.y = t245.y;
    r13.z = t245.z;
    // 433: dp3 r11.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t246 = dot(r13.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t246);
    // 434: mad r6.w, r6.w, l(6.99999988e-01), l(3.00000012e-01)
    let t247 = bitcast<f32>(r6i.w) * 0.7 + 0.3;
    r6i.w = bitcast<i32>(t247);
    // 435: mad r11.w, r11.w, l(8.00000012e-01), l(2.00000003e-01)
    let t248 = bitcast<f32>(r11i.w) * 0.8 + 0.2;
    r11i.w = bitcast<i32>(t248);
    // 436: mul r6.w, r6.w, r11.w
    let t249 = bitcast<f32>(r6i.w) * bitcast<f32>(r11i.w);
    r6i.w = bitcast<i32>(t249);
    // 437: min r14.xy, r6.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t250 = min(vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), vec2<f32>(1.0, 10.0));
    r14.x = t250.x;
    r14.y = t250.y;
    // 438: sample_indexable(texture2d) r6.w, r10.w, t7.xzwy, s8
    let t251 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)), 0.0).y;
    r6i.w = bitcast<i32>(t251);
    // 439: mad_sat r6.w, r6.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t252 = saturate(bitcast<f32>(r6i.w) * 1.2 + -0.3);
    r6i.w = bitcast<i32>(t252);
    // 440: sample_indexable(texture2d) r10.z, r10.z, t7.xzyw, s8
    let t253 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)), 0.0).y;
    r10i.z = bitcast<i32>(t253);
    // 441: mov_sat r10.z, r10.z
    let t254 = saturate(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t254);
    // 442: add r10.w, -r14.x, l(1.00000000e+00)
    let t255 = (-r14.x) + 1.0;
    r10i.w = bitcast<i32>(t255);
    // 443: max r10.w, r7.w, r10.w
    let t256 = max(bitcast<f32>(r7i.w), bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t256);
    // 444: add r10.z, -r6.w, r10.z
    let t257 = (-bitcast<f32>(r6i.w)) + bitcast<f32>(r10i.z);
    r10i.z = bitcast<i32>(t257);
    // 445: mad r6.w, r10.w, r10.z, r6.w
    let t258 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z) + bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t258);
    // 446: mul r6.xyz, r6.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t259 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) * vec3<f32>(1.0, -1.1, 1.0);
    r6i.x = bitcast<i32>(t259.x);
    r6i.y = bitcast<i32>(t259.y);
    r6.z = t259.z;
    // 447: dp3 r6.x, r6.xyzx, r1.xyzx
    let t260 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r6i.x = bitcast<i32>(t260);
    // 448: add r6.yz, r3.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t261 = r3.ww + vec2<f32>(0.5, 1.0);
    r6i.y = bitcast<i32>(t261.x);
    r6.z = t261.y;
    // 449: add_sat r6.y, r6.y, r6.y
    let t262 = saturate(bitcast<f32>(r6i.y) + bitcast<f32>(r6i.y));
    r6i.y = bitcast<i32>(t262);
    // 450: mad r0.w, v7.y, r0.w, l(1.00000000e+00)
    let t263 = v7.y * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t263);
    // 451: mul_sat r0.w, r0.w, l(5.00000000e-01)
    let t264 = saturate(bitcast<f32>(r0i.w) * 0.5);
    r0i.w = bitcast<i32>(t264);
    // 452: add r10.z, -r7.w, l(1.00000000e+00)
    let t265 = (-bitcast<f32>(r7i.w)) + 1.0;
    r10i.z = bitcast<i32>(t265);
    // 453: max r0.w, r0.w, r10.z
    let t266 = max(bitcast<f32>(r0i.w), bitcast<f32>(r10i.z));
    r0i.w = bitcast<i32>(t266);
    // 454: mul r0.w, r6.w, r0.w
    let t267 = bitcast<f32>(r6i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t267);
    // 455: add r6.x, r6.x, l(6.00000024e-01)
    let t268 = bitcast<f32>(r6i.x) + 0.6;
    r6i.x = bitcast<i32>(t268);
    // 456: mad_sat r6.x, r6.x, l(-4.16666651e+00), l(5.00000000e+00)
    let t269 = saturate(bitcast<f32>(r6i.x) * -4.1666665 + 5.0);
    r6i.x = bitcast<i32>(t269);
    // 457: mul r0.w, r0.w, r6.x
    let t270 = bitcast<f32>(r0i.w) * bitcast<f32>(r6i.x);
    r0i.w = bitcast<i32>(t270);
    // 458: mul r0.w, r6.y, r0.w
    let t271 = bitcast<f32>(r6i.y) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t271);
    // 459: mul r0.w, r0.w, r0.w
    let t272 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t272);
    // 460: mul r0.z, r0.z, r0.w
    let t273 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t273);
    // 461: mad r15.xyzw, r14.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r15 = r14.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 462: add r0.w, r14.y, l(-1.00000000e+00)
    let t274 = r14.y + -1.0;
    r0i.w = bitcast<i32>(t274);
    // 463: mul r0.w, r0.w, l(1.11111112e-01)
    let t275 = bitcast<f32>(r0i.w) * 0.11111111;
    r0i.w = bitcast<i32>(t275);
    // 464: max r0.w, r0.w, l(0.00000000e+00)
    let t276 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t276);
    // 465: add r6.xyw, -r15.xyxz, l(1.43553495e-01, 1.47746399e-01, 0.00000000e+00, 2.64319092e-01)
    let t277 = (-r15.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r6i.x = bitcast<i32>(t277.x);
    r6i.y = bitcast<i32>(t277.y);
    r6i.w = bitcast<i32>(t277.z);
    // 466: mad r6.xyw, r0.w, r6.xyxw, r15.xyxz
    let t278 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) + r15.xyz;
    r6i.x = bitcast<i32>(t278.x);
    r6i.y = bitcast<i32>(t278.y);
    r6i.w = bitcast<i32>(t278.z);
    // 467: add r6.xyw, r5.y, r6.xyxw
    let t279 = r5.yyy + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w));
    r6i.x = bitcast<i32>(t279.x);
    r6i.y = bitcast<i32>(t279.y);
    r6i.w = bitcast<i32>(t279.z);
    // 468: mad r14.yzw, v9.xxyz, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 2.50000000e-01), r2.xxyz
    let t280 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r2.xyz;
    r14.y = t280.x;
    r14.z = t280.y;
    r14.w = t280.z;
    // 469: dp3 r0.w, r14.yzwy, r14.yzwy
    let t281 = dot(r14.yzw, r14.yzw);
    r0i.w = bitcast<i32>(t281);
    // 470: max r0.w, r0.w, l(1.17549435e-38)
    let t282 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t282);
    // 471: rsq r0.w, r0.w
    let t283 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t283);
    // 472: mul r14.yzw, r0.w, r14.yyzw
    let t284 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r14.yzw;
    r14.y = t284.x;
    r14.z = t284.y;
    r14.w = t284.z;
    // 473: dp3 r0.w, r8.xyzx, r14.yzwy
    let t285 = dot(r8.xyz, r14.yzw);
    r0i.w = bitcast<i32>(t285);
    // 474: add r0.w, r0.w, l(3.00000000e+00)
    let t286 = bitcast<f32>(r0i.w) + 3.0;
    r0i.w = bitcast<i32>(t286);
    // 475: mul_sat r0.w, r0.w, l(2.50000000e-01)
    let t287 = saturate(bitcast<f32>(r0i.w) * 0.25);
    r0i.w = bitcast<i32>(t287);
    // 476: mad r14.yzw, r13.xxyz, r0.w, -r6.xxyw
    let t288 = r13.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)));
    r14.y = t288.x;
    r14.z = t288.y;
    r14.w = t288.z;
    // 477: mad r14.yzw, r14.x, r14.yyzw, r6.xxyw
    let t289 = r14.xxx * r14.yzw + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w));
    r14.y = t289.x;
    r14.z = t289.y;
    r14.w = t289.z;
    // 478: mad r0.w, r3.w, l(8.00000012e-01), r2.y
    let t290 = r3.w * 0.8 + r2.y;
    r0i.w = bitcast<i32>(t290);
    // 479: mad_sat r0.w, r0.w, l(5.00000000e-01), l(3.00000012e-01)
    let t291 = saturate(bitcast<f32>(r0i.w) * 0.5 + 0.3);
    r0i.w = bitcast<i32>(t291);
    // 480: mul r4.w, r4.w, cb4[15].x
    r4.w = r4.w * m.ext[15].x;
    // 481: sample_indexable(texture2d) r0.w, r0.w, t7.xywz, s8
    let t292 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)), 0.0).z;
    r0i.w = bitcast<i32>(t292);
    // 482: mul r0.w, r0.w, cb4[15].y
    let t293 = bitcast<f32>(r0i.w) * m.ext[15].y;
    r0i.w = bitcast<i32>(t293);
    // 483: max r0.w, r0.w, r4.w
    let t294 = max(bitcast<f32>(r0i.w), r4.w);
    r0i.w = bitcast<i32>(t294);
    // 484: max r0.w, r0.w, l(0.00000000e+00)
    let t295 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t295);
    // 485: add r4.w, r0.w, r10.x
    r4.w = bitcast<f32>(r0i.w) + bitcast<f32>(r10i.x);
    // 486: min r4.w, r4.w, l(1.00000000e+00)
    r4.w = min(r4.w, 1.0);
    // 487: mov_sat r15.xyz, r14.yzwy
    let t296 = saturate(r14.yzw);
    r15.x = t296.x;
    r15.y = t296.y;
    r15.z = t296.z;
    // 488: mad r16.xyz, r15.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t297 = r15.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r16.x = t297.x;
    r16.y = t297.y;
    r16.z = t297.z;
    // 489: dp3 r5.y, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.y = dot(r16.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 490: add r17.xyz, -r16.xyzx, r5.y
    let t298 = (-r16.xyz) + r5.yyy;
    r17.x = t298.x;
    r17.y = t298.y;
    r17.z = t298.z;
    // 491: mad r16.xyz, r17.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r16.xyzx
    let t299 = r17.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r16.xyz;
    r16.x = t299.x;
    r16.y = t299.y;
    r16.z = t299.z;
    // 492: mad r17.xyz, r15.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t300 = r15.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r17.x = t300.x;
    r17.y = t300.y;
    r17.z = t300.z;
    // 493: dp3 r5.y, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.y = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 494: add r18.xyz, -r17.xyzx, r5.y
    let t301 = (-r17.xyz) + r5.yyy;
    r18.x = t301.x;
    r18.y = t301.y;
    r18.z = t301.z;
    // 495: mad r17.xyz, r18.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r17.xyzx
    let t302 = r18.xyz * vec3<f32>(0.3, 0.3, 0.3) + r17.xyz;
    r17.x = t302.x;
    r17.y = t302.y;
    r17.z = t302.z;
    // 496: add r17.xyz, -r16.xyzx, r17.xyzx
    let t303 = (-r16.xyz) + r17.xyz;
    r17.x = t303.x;
    r17.y = t303.y;
    r17.z = t303.z;
    // 497: mad r16.xyz, r7.w, r17.xyzx, r16.xyzx
    let t304 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r17.xyz + r16.xyz;
    r16.x = t304.x;
    r16.y = t304.y;
    r16.z = t304.z;
    // 498: mul_sat r5.y, cb4[17].z, l(8.99999976e-01)
    r5.y = saturate(m.ext[17].z * 0.9);
    // 499: add r7.w, r5.y, l(5.00000000e-01)
    let t305 = r5.y + 0.5;
    r7i.w = bitcast<i32>(t305);
    // 500: min r7.w, r7.w, l(1.00000000e+00)
    let t306 = min(bitcast<f32>(r7i.w), 1.0);
    r7i.w = bitcast<i32>(t306);
    // 501: add r10.z, r1.w, l(-1.00000000e+00)
    let t307 = bitcast<f32>(r1i.w) + -1.0;
    r10i.z = bitcast<i32>(t307);
    // 502: add_sat r10.w, -r10.z, l(1.00000000e+00)
    let t308 = saturate((-bitcast<f32>(r10i.z)) + 1.0);
    r10i.w = bitcast<i32>(t308);
    // 503: and r11.w, v10.x, l(1065353216)
    r11i.w = select(0i, -1i, front) & 1065353216i;
    // 504: mul r0.z, r0.z, r11.w
    let t309 = bitcast<f32>(r0i.z) * bitcast<f32>(r11i.w);
    r0i.z = bitcast<i32>(t309);
    // 505: add r16.xyz, r9.xyzx, r16.xyzx
    let t310 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r16.xyz;
    r16.x = t310.x;
    r16.y = t310.y;
    r16.z = t310.z;
    // 506: mul r16.xyz, r0.z, r16.xyzx
    let t311 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r16.xyz;
    r16.x = t311.x;
    r16.y = t311.y;
    r16.z = t311.z;
    // 507: mul r16.xyz, r7.w, r16.xyzx
    let t312 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r16.xyz;
    r16.x = t312.x;
    r16.y = t312.y;
    r16.z = t312.z;
    // 508: add r17.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t313 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r17.x = t313.x;
    r17.y = t313.y;
    r17.z = t313.z;
    // 509: dp3 r0.z, r17.xyzx, r17.xyzx
    let t314 = dot(r17.xyz, r17.xyz);
    r0i.z = bitcast<i32>(t314);
    // 510: sqrt r0.z, r0.z
    let t315 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t315);
    // 511: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t316 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t316);
    // 512: max r0.z, r0.z, l(0.00000000e+00)
    let t317 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t317);
    // 513: mul r16.xyz, r0.z, r16.xyzx
    let t318 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r16.xyz;
    r16.x = t318.x;
    r16.y = t318.y;
    r16.z = t318.z;
    // 514: max r0.z, r10.w, r10.y
    let t319 = max(bitcast<f32>(r10i.w), bitcast<f32>(r10i.y));
    r0i.z = bitcast<i32>(t319);
    // 515: mul r16.xyz, r0.z, r16.xyzx
    let t320 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r16.xyz;
    r16.x = t320.x;
    r16.y = t320.y;
    r16.z = t320.z;
    // 516: mul_sat r16.xyz, r16.xyzx, cb0[7].xyzx
    let t321 = saturate(r16.xyz * ac_light_color().xyz);
    r16.x = t321.x;
    r16.y = t321.y;
    r16.z = t321.z;
    // 517: dp3 r7.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t322 = dot(r3.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t322);
    // 518: add r17.xyz, -r3.xyzx, r7.w
    let t323 = (-r3.xyz) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r17.x = t323.x;
    r17.y = t323.y;
    r17.z = t323.z;
    // 519: mad r17.xyz, r17.xyzx, l(-5.00000000e+00, -5.00000000e+00, -5.00000000e+00, 0.00000000e+00), r3.xyzx
    let t324 = r17.xyz * vec3<f32>(-5.0, -5.0, -5.0) + r3.xyz;
    r17.x = t324.x;
    r17.y = t324.y;
    r17.z = t324.z;
    // 520: mad r7.w, r7.w, l(-7.50000000e-01), l(7.50000000e-01)
    let t325 = bitcast<f32>(r7i.w) * -0.75 + 0.75;
    r7i.w = bitcast<i32>(t325);
    // 521: add_sat r17.xyz, r7.w, r17.xyzx
    let t326 = saturate(vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) + r17.xyz);
    r17.x = t326.x;
    r17.y = t326.y;
    r17.z = t326.z;
    // 522: mad r18.xy, r14.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t327 = r14.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r18.x = t327.x;
    r18.y = t327.y;
    // 523: add r3.w, r3.w, r15.w
    r3.w = r3.w + r15.w;
    // 524: add r7.w, -r18.x, l(1.00000000e+00)
    let t328 = (-r18.x) + 1.0;
    r7i.w = bitcast<i32>(t328);
    // 525: mul r3.w, r3.w, r7.w
    r3.w = r3.w * bitcast<f32>(r7i.w);
    // 526: add r7.w, r15.w, r15.w
    let t329 = r15.w + r15.w;
    r7i.w = bitcast<i32>(t329);
    // 527: div r3.w, r3.w, r7.w
    r3.w = r3.w / bitcast<f32>(r7i.w);
    // 528: add_sat r3.w, r3.w, r18.x
    r3.w = saturate(r3.w + r18.x);
    // 529: min r3.w, r14.x, r3.w
    r3.w = min(r14.x, r3.w);
    // 530: add r17.xyz, -r6.xywx, r17.xyzx
    let t330 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w))) + r17.xyz;
    r17.x = t330.x;
    r17.y = t330.y;
    r17.z = t330.z;
    // 531: mad r17.xyz, r3.w, r17.xyzx, r6.xywx
    let t331 = r3.www * r17.xyz + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w));
    r17.x = t331.x;
    r17.y = t331.y;
    r17.z = t331.z;
    // 532: dp2 r3.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r7.xzxx
    r3.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.z)));
    // 533: dp3 r7.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t332 = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t332);
    // 534: mul r10.w, r5.y, l(8.00000012e-01)
    let t333 = r5.y * 0.8;
    r10i.w = bitcast<i32>(t333);
    // 535: mad r3.w, r5.y, l(-6.00000024e-01), r3.w
    r3.w = r5.y * -0.6 + r3.w;
    // 536: add r3.w, r3.w, l(3.00000012e-01)
    r3.w = r3.w + 0.3;
    // 537: add r18.xzw, -r17.xxyz, r7.w
    let t334 = (-r17.xyz) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r18.x = t334.x;
    r18.z = t334.y;
    r18.w = t334.z;
    // 538: mad r17.xyz, r3.w, r18.xzwx, r17.xyzx
    let t335 = r3.www * r18.xzw + r17.xyz;
    r17.x = t335.x;
    r17.y = t335.y;
    r17.z = t335.z;
    // 539: mov r2.w, l(1.00000000e+00)
    r2i.w = bitcast<i32>(1.0);
    // 540: dp4 r19.x, cb2[25].xyzw, r2.xyzw
    r19.x = dot(ac_sh(0).xyzw, vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)));
    // 541: dp4 r19.y, cb2[26].xyzw, r2.xyzw
    r19.y = dot(ac_sh(1).xyzw, vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)));
    // 542: dp4 r19.z, cb2[27].xyzw, r2.xyzw
    r19.z = dot(ac_sh(2).xyzw, vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)));
    // 543: mul r20.xyzw, r2.yzzx, r2.xyzz
    r20 = r2.yzzx * r2.xyzz;
    // 544: dp4 r21.x, cb2[28].xyzw, r20.xyzw
    r21.x = dot(ac_sh(3).xyzw, r20.xyzw);
    // 545: dp4 r21.y, cb2[29].xyzw, r20.xyzw
    r21.y = dot(ac_sh(4).xyzw, r20.xyzw);
    // 546: dp4 r21.z, cb2[30].xyzw, r20.xyzw
    r21.z = dot(ac_sh(5).xyzw, r20.xyzw);
    // 547: mul r2.w, r2.y, r2.y
    let t336 = r2.y * r2.y;
    r2i.w = bitcast<i32>(t336);
    // 548: mad r2.w, r2.x, r2.x, -r2.w
    let t337 = r2.x * r2.x + (-bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t337);
    // 549: mad r18.xzw, cb2[31].xxyz, r2.w, r21.xxyz
    let t338 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + r21.xyz;
    r18.x = t338.x;
    r18.z = t338.y;
    r18.w = t338.z;
    // 550: add r18.xzw, r18.xxzw, r19.xxyz
    let t339 = r18.xzw + r19.xyz;
    r18.x = t339.x;
    r18.z = t339.y;
    r18.w = t339.z;
    // 551: max r18.xzw, r18.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t340 = max(r18.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r18.x = t340.x;
    r18.z = t340.y;
    r18.w = t340.z;
    // 552: dp3 r2.w, r18.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t341 = dot(r18.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t341);
    // 553: add r19.xyz, -r18.xzwx, r2.w
    let t342 = (-r18.xzw) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r19.x = t342.x;
    r19.y = t342.y;
    r19.z = t342.z;
    // 554: mad_sat r18.xzw, r19.xxyz, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r18.xxzw
    let t343 = saturate(r19.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r18.xzw);
    r18.x = t343.x;
    r18.z = t343.y;
    r18.w = t343.z;
    // 555: max r12.yzw, r12.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t344 = max(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r12i.y = bitcast<i32>(t344.x);
    r12i.z = bitcast<i32>(t344.y);
    r12i.w = bitcast<i32>(t344.z);
    // 556: min r12.yzw, r12.yyzw, l(0.00000000e+00, 9.90000000e+01, 9.90000000e+01, 9.90000000e+01)
    let t345 = min(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r12i.y = bitcast<i32>(t345.x);
    r12i.z = bitcast<i32>(t345.y);
    r12i.w = bitcast<i32>(t345.z);
    // 557: add r11.xyz, r11.xyzx, r12.yzwy
    let t346 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r11i.x = bitcast<i32>(t346.x);
    r11i.y = bitcast<i32>(t346.y);
    r11i.z = bitcast<i32>(t346.z);
    // 558: max r2.w, r11.y, r11.x
    let t347 = max(bitcast<f32>(r11i.y), bitcast<f32>(r11i.x));
    r2i.w = bitcast<i32>(t347);
    // 559: max r2.w, r11.z, r2.w
    let t348 = max(bitcast<f32>(r11i.z), bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t348);
    // 560: min r2.w, r2.w, l(2.09999990e+00)
    let t349 = min(bitcast<f32>(r2i.w), 2.1);
    r2i.w = bitcast<i32>(t349);
    // 561: add r2.w, r2.w, l(-1.00000000e+00)
    let t350 = bitcast<f32>(r2i.w) + -1.0;
    r2i.w = bitcast<i32>(t350);
    // 562: mad r2.w, r2.w, l(4.54545438e-01), l(5.00000000e-01)
    let t351 = bitcast<f32>(r2i.w) * 0.45454544 + 0.5;
    r2i.w = bitcast<i32>(t351);
    // 563: max r2.w, r2.w, l(5.00000000e-01)
    let t352 = max(bitcast<f32>(r2i.w), 0.5);
    r2i.w = bitcast<i32>(t352);
    // 564: add r11.xyz, r18.xzwx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t353 = r18.xzw + vec3<f32>(-1.0, -1.0, -1.0);
    r11i.x = bitcast<i32>(t353.x);
    r11i.y = bitcast<i32>(t353.y);
    r11i.z = bitcast<i32>(t353.z);
    // 565: mad r11.xyz, r2.w, r11.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t354 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r11i.x = bitcast<i32>(t354.x);
    r11i.y = bitcast<i32>(t354.y);
    r11i.z = bitcast<i32>(t354.z);
    // 566: mad r12.yzw, r11.xxyz, l(0.00000000e+00, 8.99999976e-01, 8.99999976e-01, 8.99999976e-01), l(0.00000000e+00, 1.00000001e-01, 1.00000001e-01, 1.00000001e-01)
    let t355 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(0.9, 0.9, 0.9) + vec3<f32>(0.1, 0.1, 0.1);
    r12i.y = bitcast<i32>(t355.x);
    r12i.z = bitcast<i32>(t355.y);
    r12i.w = bitcast<i32>(t355.z);
    // 567: mul r18.xzw, r1.w, r7.xxyz
    let t356 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r18.x = t356.x;
    r18.z = t356.y;
    r18.w = t356.z;
    // 568: max r2.w, r18.z, r18.x
    let t357 = max(r18.z, r18.x);
    r2i.w = bitcast<i32>(t357);
    // 569: max r2.w, r18.w, r2.w
    let t358 = max(r18.w, bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t358);
    // 570: mul r2.w, r1.w, r2.w
    let t359 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t359);
    // 571: max r2.w, r2.w, l(0.00000000e+00)
    let t360 = max(bitcast<f32>(r2i.w), 0.0);
    r2i.w = bitcast<i32>(t360);
    // 572: min r2.w, r2.w, l(2.00000000e+00)
    let t361 = min(bitcast<f32>(r2i.w), 2.0);
    r2i.w = bitcast<i32>(t361);
    // 573: mad r17.xyz, r17.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t362 = r17.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r17.x = t362.x;
    r17.y = t362.y;
    r17.z = t362.z;
    // 574: add r2.w, r2.w, l(-1.00000000e+00)
    let t363 = bitcast<f32>(r2i.w) + -1.0;
    r2i.w = bitcast<i32>(t363);
    // 575: mad r2.w, r2.w, l(2.50000000e-01), l(5.00000000e-01)
    let t364 = bitcast<f32>(r2i.w) * 0.25 + 0.5;
    r2i.w = bitcast<i32>(t364);
    // 576: add r18.xzw, r12.yyzw, -r17.xxyz
    let t365 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + (-r17.xyz);
    r18.x = t365.x;
    r18.z = t365.y;
    r18.w = t365.z;
    // 577: mad r17.xyz, r2.w, r18.xzwx, r17.xyzx
    let t366 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r18.xzw + r17.xyz;
    r17.x = t366.x;
    r17.y = t366.y;
    r17.z = t366.z;
    // 578: mad r11.xyz, r11.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t367 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r11i.x = bitcast<i32>(t367.x);
    r11i.y = bitcast<i32>(t367.y);
    r11i.z = bitcast<i32>(t367.z);
    // 579: dp3 r2.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t368 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t368);
    // 580: add r18.xzw, -r11.xxyz, r2.w
    let t369 = (-vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z))) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r18.x = t369.x;
    r18.z = t369.y;
    r18.w = t369.z;
    // 581: mad r11.xyz, r18.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r11.xyzx
    let t370 = r18.xzw * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t370.x);
    r11i.y = bitcast<i32>(t370.y);
    r11i.z = bitcast<i32>(t370.z);
    // 582: min r11.xyz, r11.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t371 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(1.0, 1.0, 1.0));
    r11i.x = bitcast<i32>(t371.x);
    r11i.y = bitcast<i32>(t371.y);
    r11i.z = bitcast<i32>(t371.z);
    // 583: mul r2.w, r14.x, r4.w
    let t372 = r14.x * r4.w;
    r2i.w = bitcast<i32>(t372);
    // 584: mul r2.w, r5.y, r2.w
    let t373 = r5.y * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t373);
    // 585: mul r3.w, r2.w, l(7.50000000e-01)
    r3.w = bitcast<f32>(r2i.w) * 0.75;
    // 586: mad r2.w, -r2.w, l(7.50000000e-01), l(1.00000000e+00)
    let t374 = (-bitcast<f32>(r2i.w)) * 0.75 + 1.0;
    r2i.w = bitcast<i32>(t374);
    // 587: add r4.w, -r4.w, r5.w
    r4.w = (-r4.w) + bitcast<f32>(r5i.w);
    // 588: add r4.w, r4.w, l(1.00000000e+00)
    r4.w = r4.w + 1.0;
    // 589: min r4.w, r4.w, l(1.00000000e+00)
    r4.w = min(r4.w, 1.0);
    // 590: add r4.w, r4.w, l(-1.00000000e+00)
    r4.w = r4.w + -1.0;
    // 591: mad r4.w, r10.w, r4.w, l(1.00000000e+00)
    r4.w = bitcast<f32>(r10i.w) * r4.w + 1.0;
    // 592: mul r4.w, r14.x, r4.w
    r4.w = r14.x * r4.w;
    // 593: add r18.xzw, -r17.xxyz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t375 = (-r17.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r18.x = t375.x;
    r18.z = t375.y;
    r18.w = t375.z;
    // 594: mad r17.xyz, r4.w, r18.xzwx, r17.xyzx
    let t376 = r4.www * r18.xzw + r17.xyz;
    r17.x = t376.x;
    r17.y = t376.y;
    r17.z = t376.z;
    // 595: add r14.yzw, r14.yyzw, -r15.xxyz
    let t377 = r14.yzw + (-r15.xyz);
    r14.y = t377.x;
    r14.z = t377.y;
    r14.w = t377.z;
    // 596: mad r14.yzw, r10.y, r14.yyzw, r15.xxyz
    let t378 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.y), bitcast<f32>(r10i.y)) * r14.yzw + r15.xyz;
    r14.y = t378.x;
    r14.z = t378.y;
    r14.w = t378.z;
    // 597: max r4.w, r13.y, r13.x
    r4.w = max(r13.y, r13.x);
    // 598: max r4.w, r13.z, r4.w
    r4.w = max(r13.z, r4.w);
    // 599: min r10.yw, r4.w, l(0.00000000e+00, 1.00000000e+01, 0.00000000e+00, 7.00000000e+00)
    let t379 = min(r4.ww, vec2<f32>(10.0, 7.0));
    r10i.y = bitcast<i32>(t379.x);
    r10i.w = bitcast<i32>(t379.y);
    // 600: mad r13.xyz, r12.yzwy, r18.y, r14.yzwy
    let t380 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * r18.yyy + r14.yzw;
    r13.x = t380.x;
    r13.y = t380.y;
    r13.z = t380.z;
    // 601: dp3 r4.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.w = dot(r13.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 602: add r7.w, r10.y, l(-1.00000000e+00)
    let t381 = bitcast<f32>(r10i.y) + -1.0;
    r7i.w = bitcast<i32>(t381);
    // 603: add r14.yzw, -r13.xxyz, r4.w
    let t382 = (-r13.xyz) + r4.www;
    r14.y = t382.x;
    r14.z = t382.y;
    r14.w = t382.z;
    // 604: mad r14.yzw, -r7.w, r14.yyzw, r13.xxyz
    let t383 = (-vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w))) * r14.yzw + r13.xyz;
    r14.y = t383.x;
    r14.z = t383.y;
    r14.w = t383.z;
    // 605: min r1.w, r1.w, l(1.00000000e+00)
    let t384 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t384);
    // 606: dp3 r4.w, r15.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.w = dot(r15.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 607: add r18.xyz, -r15.xyzx, r4.w
    let t385 = (-r15.xyz) + r4.www;
    r18.x = t385.x;
    r18.y = t385.y;
    r18.z = t385.z;
    // 608: mad r18.xyz, r1.w, r18.xyzx, r15.xyzx
    let t386 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.xyz + r15.xyz;
    r18.x = t386.x;
    r18.y = t386.y;
    r18.z = t386.z;
    // 609: mov_sat r12.x, r12.x
    let t387 = saturate(bitcast<f32>(r12i.x));
    r12i.x = bitcast<i32>(t387);
    // 610: dp2 r1.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r7.xzxx
    let t388 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.z)));
    r1i.w = bitcast<i32>(t388);
    // 611: add r4.w, r10.w, r12.x
    r4.w = bitcast<f32>(r10i.w) + bitcast<f32>(r12i.x);
    // 612: add r1.w, r1.w, r4.w
    let t389 = bitcast<f32>(r1i.w) + r4.w;
    r1i.w = bitcast<i32>(t389);
    // 613: add r1.w, r1.w, l(-8.00000012e-01)
    let t390 = bitcast<f32>(r1i.w) + -0.8;
    r1i.w = bitcast<i32>(t390);
    // 614: mad r1.w, r1.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t391 = bitcast<f32>(r1i.w) * -0.16129033 + 1.0;
    r1i.w = bitcast<i32>(t391);
    // 615: max r1.w, r1.w, l(3.30000013e-01)
    let t392 = max(bitcast<f32>(r1i.w), 0.33);
    r1i.w = bitcast<i32>(t392);
    // 616: min r1.w, r1.w, l(1.00000000e+00)
    let t393 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t393);
    // 617: dp3 r4.w, r7.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r4.w = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.8, 1.0, 0.6));
    // 618: add r7.xyz, r12.yzwy, r18.xyzx
    let t394 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + r18.xyz;
    r7i.x = bitcast<i32>(t394.x);
    r7i.y = bitcast<i32>(t394.y);
    r7i.z = bitcast<i32>(t394.z);
    // 619: mul_sat r7.xyz, r1.w, r7.xyzx
    let t395 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r7i.x = bitcast<i32>(t395.x);
    r7i.y = bitcast<i32>(t395.y);
    r7i.z = bitcast<i32>(t395.z);
    // 620: mul r1.w, r14.x, r12.x
    let t396 = r14.x * bitcast<f32>(r12i.x);
    r1i.w = bitcast<i32>(t396);
    // 621: mul_sat r1.w, r4.w, r1.w
    let t397 = saturate(r4.w * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t397);
    // 622: add r6.xyw, r6.xyxw, -r7.xyxz
    let t398 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r6i.x = bitcast<i32>(t398.x);
    r6i.y = bitcast<i32>(t398.y);
    r6i.w = bitcast<i32>(t398.z);
    // 623: mad r7.xyw, r1.w, r6.ywyx, r7.yzyx
    let t399 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.w), bitcast<f32>(r6i.x)) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.x));
    r7i.x = bitcast<i32>(t399.x);
    r7i.y = bitcast<i32>(t399.y);
    r7i.w = bitcast<i32>(t399.z);
    // 624: ge r1.w, r7.x, r7.y
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r7i.x) >= bitcast<f32>(r7i.y));
    // 625: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 626: mov r12.xy, r7.yxyy
    let t400 = r7i.yx;
    r12i.x = t400.x;
    r12i.y = t400.y;
    // 627: mov r12.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t401 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r12i.z = t401.x;
    r12i.w = t401.y;
    // 628: add r18.xy, r7.xyxx, -r12.xyxx
    let t402 = vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)) + (-vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)));
    r18.x = t402.x;
    r18.y = t402.y;
    // 629: mov r18.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t403 = vec2<f32>(1.0, -1.0);
    r18.z = t403.x;
    r18.w = t403.y;
    // 630: mad r12.xyzw, r1.w, r18.xyzw, r12.xyzw
    let t404 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.xyzw + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t404.x);
    r12i.y = bitcast<i32>(t404.y);
    r12i.z = bitcast<i32>(t404.z);
    r12i.w = bitcast<i32>(t404.w);
    // 631: ge r1.w, r7.w, r12.x
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r7i.w) >= bitcast<f32>(r12i.x));
    // 632: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 633: mov r7.xyz, r12.xywx
    let t405 = r12i.xyw;
    r7i.x = t405.x;
    r7i.y = t405.y;
    r7i.z = t405.z;
    // 634: mov r12.xyw, r7.wywx
    let t406 = r7i.wyx;
    r12i.x = t406.x;
    r12i.y = t406.y;
    r12i.w = t406.z;
    // 635: add r12.xyzw, -r7.xyzw, r12.xyzw
    let t407 = (-vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.w))) + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t407.x);
    r12i.y = bitcast<i32>(t407.y);
    r12i.z = bitcast<i32>(t407.z);
    r12i.w = bitcast<i32>(t407.w);
    // 636: mad r7.xyzw, r1.w, r12.xyzw, r7.xyzw
    let t408 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.w));
    r7i.x = bitcast<i32>(t408.x);
    r7i.y = bitcast<i32>(t408.y);
    r7i.z = bitcast<i32>(t408.z);
    r7i.w = bitcast<i32>(t408.w);
    // 637: min r1.w, r7.y, r7.w
    let t409 = min(bitcast<f32>(r7i.y), bitcast<f32>(r7i.w));
    r1i.w = bitcast<i32>(t409);
    // 638: add r1.w, -r1.w, r7.x
    let t410 = (-bitcast<f32>(r1i.w)) + bitcast<f32>(r7i.x);
    r1i.w = bitcast<i32>(t410);
    // 639: add r4.w, -r7.y, r7.w
    r4.w = (-bitcast<f32>(r7i.y)) + bitcast<f32>(r7i.w);
    // 640: mad r6.x, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t411 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r6i.x = bitcast<i32>(t411);
    // 641: div r4.w, r4.w, r6.x
    r4.w = r4.w / bitcast<f32>(r6i.x);
    // 642: add r4.w, r4.w, r7.z
    r4.w = r4.w + bitcast<f32>(r7i.z);
    // 643: add r6.x, r7.x, l(1.00000001e-10)
    let t412 = bitcast<f32>(r7i.x) + 1.0e-10;
    r6i.x = bitcast<i32>(t412);
    // 644: div r1.w, r1.w, r6.x
    let t413 = bitcast<f32>(r1i.w) / bitcast<f32>(r6i.x);
    r1i.w = bitcast<i32>(t413);
    // 645: ge r6.x, r13.y, r13.z
    r6i.x = select(i32(0i), i32(-1i), r13.y >= r13.z);
    // 646: and r6.x, r6.x, l(1065353216)
    r6i.x = r6i.x & 1065353216i;
    // 647: add r6.y, -r13.z, r13.y
    let t414 = (-r13.z) + r13.y;
    r6i.y = bitcast<i32>(t414);
    // 648: mad r6.x, r6.x, r6.y, r13.z
    let t415 = bitcast<f32>(r6i.x) * bitcast<f32>(r6i.y) + r13.z;
    r6i.x = bitcast<i32>(t415);
    // 649: ge r6.y, r13.x, r6.x
    r6i.y = select(i32(0i), i32(-1i), r13.x >= bitcast<f32>(r6i.x));
    // 650: and r6.y, r6.y, l(1065353216)
    r6i.y = r6i.y & 1065353216i;
    // 651: add r6.w, -r6.x, r13.x
    let t416 = (-bitcast<f32>(r6i.x)) + r13.x;
    r6i.w = bitcast<i32>(t416);
    // 652: mad r6.x, r6.y, r6.w, r6.x
    let t417 = bitcast<f32>(r6i.y) * bitcast<f32>(r6i.w) + bitcast<f32>(r6i.x);
    r6i.x = bitcast<i32>(t417);
    // 653: min r6.x, r7.x, r6.x
    let t418 = min(bitcast<f32>(r7i.x), bitcast<f32>(r6i.x));
    r6i.x = bitcast<i32>(t418);
    // 654: add r7.xyz, |r4.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t419 = abs(r4.www) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r7i.x = bitcast<i32>(t419.x);
    r7i.y = bitcast<i32>(t419.y);
    r7i.z = bitcast<i32>(t419.z);
    // 655: frc r7.xyz, r7.xyzx
    let t420 = fract(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r7i.x = bitcast<i32>(t420.x);
    r7i.y = bitcast<i32>(t420.y);
    r7i.z = bitcast<i32>(t420.z);
    // 656: mad r7.xyz, r7.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t421 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r7i.x = bitcast<i32>(t421.x);
    r7i.y = bitcast<i32>(t421.y);
    r7i.z = bitcast<i32>(t421.z);
    // 657: add_sat r7.xyz, |r7.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t422 = saturate(abs(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r7i.x = bitcast<i32>(t422.x);
    r7i.y = bitcast<i32>(t422.y);
    r7i.z = bitcast<i32>(t422.z);
    // 658: add r7.xyz, r7.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t423 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r7i.x = bitcast<i32>(t423.x);
    r7i.y = bitcast<i32>(t423.y);
    r7i.z = bitcast<i32>(t423.z);
    // 659: mad r7.xyz, r1.w, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t424 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t424.x);
    r7i.y = bitcast<i32>(t424.y);
    r7i.z = bitcast<i32>(t424.z);
    // 660: min r0.w, r0.w, l(1.00000000e+00)
    let t425 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t425);
    // 661: mul r1.w, r10.z, l(5.00000000e-01)
    let t426 = bitcast<f32>(r10i.z) * 0.5;
    r1i.w = bitcast<i32>(t426);
    // 662: max r1.w, r1.w, l(0.00000000e+00)
    let t427 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t427);
    // 663: min r1.w, r1.w, l(5.00000000e-01)
    let t428 = min(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t428);
    // 664: mad_sat r4.w, r6.z, l(-5.00000000e-01), l(1.00000000e+00)
    r4.w = saturate(r6.z * -0.5 + 1.0);
    // 665: add r0.w, r0.w, -r4.w
    let t429 = bitcast<f32>(r0i.w) + (-r4.w);
    r0i.w = bitcast<i32>(t429);
    // 666: mad_sat r0.w, r1.w, r0.w, r4.w
    let t430 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w) + r4.w);
    r0i.w = bitcast<i32>(t430);
    // 667: mov_sat r10.z, r10.z
    let t431 = saturate(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t431);
    // 668: mul r1.w, r10.z, r10.x
    let t432 = bitcast<f32>(r10i.z) * bitcast<f32>(r10i.x);
    r1i.w = bitcast<i32>(t432);
    // 669: max r0.w, r0.w, r1.w
    let t433 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.w));
    r0i.w = bitcast<i32>(t433);
    // 670: mad r6.xyz, r6.x, r7.xyzx, -r14.yzwy
    let t434 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + (-r14.yzw);
    r6i.x = bitcast<i32>(t434.x);
    r6i.y = bitcast<i32>(t434.y);
    r6.z = t434.z;
    // 671: mad r6.xyz, r0.w, r6.xyzx, r14.yzwy
    let t435 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + r14.yzw;
    r6i.x = bitcast<i32>(t435.x);
    r6i.y = bitcast<i32>(t435.y);
    r6.z = t435.z;
    // 672: mad r0.w, r9.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t436 = bitcast<f32>(r9i.w) * -0.5 + 1.0;
    r0i.w = bitcast<i32>(t436);
    // 673: add_sat r1.w, r8.w, l(2.00000003e-01)
    let t437 = saturate(bitcast<f32>(r8i.w) + 0.2);
    r1i.w = bitcast<i32>(t437);
    // 674: add r1.w, r0.w, r1.w
    let t438 = bitcast<f32>(r0i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t438);
    // 675: mul r1.w, r1.w, l(-4.00000006e-01)
    let t439 = bitcast<f32>(r1i.w) * -0.4;
    r1i.w = bitcast<i32>(t439);
    // 676: add r0.w, r0.w, r0.w
    let t440 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t440);
    // 677: div r0.w, r1.w, r0.w
    let t441 = bitcast<f32>(r1i.w) / bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t441);
    // 678: add_sat r0.w, r0.w, l(4.00000006e-01)
    let t442 = saturate(bitcast<f32>(r0i.w) + 0.4);
    r0i.w = bitcast<i32>(t442);
    // 679: mul r0.w, r5.z, r0.w
    let t443 = r5.z * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t443);
    // 680: mul r0.w, r11.w, r0.w
    let t444 = bitcast<f32>(r11i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t444);
    // 681: mul r0.w, r5.y, r0.w
    let t445 = r5.y * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t445);
    // 682: mul r1.w, r0.z, r0.w
    let t446 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t446);
    // 683: mad r7.xyz, r11.xyzx, r3.w, r2.w
    let t447 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * r3.www + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r7i.x = bitcast<i32>(t447.x);
    r7i.y = bitcast<i32>(t447.y);
    r7i.z = bitcast<i32>(t447.z);
    // 684: mul r7.xyz, r17.xyzx, r7.xyzx
    let t448 = r17.xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t448.x);
    r7i.y = bitcast<i32>(t448.y);
    r7i.z = bitcast<i32>(t448.z);
    // 685: mad r6.xyz, r7.xyzx, r6.xyzx, r9.xyzx
    let t449 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r6i.x = bitcast<i32>(t449.x);
    r6i.y = bitcast<i32>(t449.y);
    r6.z = t449.z;
    // 686: lt r2.w, l(5.00000000e-01), r1.w
    r2i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r1i.w));
    // 687: mad r0.z, r0.w, r0.z, l(-5.00000000e-01)
    let t450 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + -0.5;
    r0i.z = bitcast<i32>(t450);
    // 688: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t451 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t451);
    // 689: add r7.xyz, -r15.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t452 = (-r15.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t452.x);
    r7i.y = bitcast<i32>(t452.y);
    r7i.z = bitcast<i32>(t452.z);
    // 690: mad r7.xyz, -r0.z, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t453 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t453.x);
    r7i.y = bitcast<i32>(t453.y);
    r7i.z = bitcast<i32>(t453.z);
    // 691: add r0.z, r1.w, r1.w
    let t454 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r0i.z = bitcast<i32>(t454);
    // 692: mul r9.xyz, r15.xyzx, r0.z
    let t455 = r15.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r9i.x = bitcast<i32>(t455.x);
    r9i.y = bitcast<i32>(t455.y);
    r9i.z = bitcast<i32>(t455.z);
    // 693: movc_sat r7.xyz, r2.w, r7.xyzx, r9.xyzx
    let t456 = saturate(select(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), (r2i.www != vec3<i32>(0i))));
    r7i.x = bitcast<i32>(t456.x);
    r7i.y = bitcast<i32>(t456.y);
    r7i.z = bitcast<i32>(t456.z);
    // 694: mad r4.xyz, r4.xyzx, r6.xyzx, r7.xyzx
    let t457 = r4.xyz * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r4.x = t457.x;
    r4.y = t457.y;
    r4.z = t457.z;
    // 695: add r4.xyz, r4.xyzx, r16.xyzx
    let t458 = r4.xyz + r16.xyz;
    r4.x = t458.x;
    r4.y = t458.y;
    r4.z = t458.z;
    // 696: min r0.z, r5.w, l(1.00000000e+00)
    let t459 = min(bitcast<f32>(r5i.w), 1.0);
    r0i.z = bitcast<i32>(t459);
    // 697: max r0.z, r0.z, l(9.80000019e-01)
    let t460 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t460);
    // 698: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t461 = max(r4.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r4.x = t461.x;
    r4.y = t461.y;
    r4.z = t461.z;
    // 699: min r4.xyz, r0.z, r4.xyzx
    let t462 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), r4.xyz);
    r4.x = t462.x;
    r4.y = t462.y;
    r4.z = t462.z;
    // 700: mad r5.yzw, r2.xxyz, l(0.00000000e+00, 2.58205593e-01, 2.58205593e-01, 2.58205593e-01), r8.xxyz
    let t463 = r2.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r8.xyz;
    r5.y = t463.x;
    r5.z = t463.y;
    r5i.w = bitcast<i32>(t463.z);
    // 701: dp3 r0.z, r5.yzwy, r5.yzwy
    let t464 = dot(vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w)), vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w)));
    r0i.z = bitcast<i32>(t464);
    // 702: max r0.z, r0.z, l(1.17549435e-38)
    let t465 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t465);
    // 703: rsq r0.z, r0.z
    let t466 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t466);
    // 704: mul r5.yzw, r0.z, r5.yyzw
    let t467 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w));
    r5.y = t467.x;
    r5.z = t467.y;
    r5i.w = bitcast<i32>(t467.z);
    // 705: dp3 r0.z, -r5.yzwy, r1.xyzx
    let t468 = dot((-vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w))), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t468);
    // 706: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t469 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t469);
    // 707: add r5.yzw, r0.w, -cb0[7].xxyz
    let t470 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r5.y = t470.x;
    r5.z = t470.y;
    r5i.w = bitcast<i32>(t470.z);
    // 708: mad_sat r5.yzw, r5.yyzw, l(0.00000000e+00, -5.00000000e-01, -5.00000000e-01, -5.00000000e-01), cb0[7].xxyz
    let t471 = saturate(vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r5.y = t471.x;
    r5.z = t471.y;
    r5i.w = bitcast<i32>(t471.z);
    // 709: mad r3.xyz, r3.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t472 = r3.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r3.x = t472.x;
    r3.y = t472.y;
    r3.z = t472.z;
    // 710: dp3 r0.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t473 = dot(r3.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t473);
    // 711: add r6.xyz, -r3.xyzx, r0.w
    let t474 = (-r3.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r6i.x = bitcast<i32>(t474.x);
    r6i.y = bitcast<i32>(t474.y);
    r6.z = t474.z;
    // 712: add_sat r3.xyz, r3.xyzx, -r6.xyzx
    let t475 = saturate(r3.xyz + (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z)));
    r3.x = t475.x;
    r3.y = t475.y;
    r3.z = t475.z;
    // 713: dp3 r0.w, v9.xyzx, r1.xyzx
    let t476 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t476);
    // 714: dp3 r1.x, r2.xyzx, r1.xyzx
    let t477 = dot(r2.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t477);
    // 715: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t478 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t478);
    // 716: mul r0.z, r0.z, cb4[16].y
    let t479 = bitcast<f32>(r0i.z) * m.ext[16].y;
    r0i.z = bitcast<i32>(t479);
    // 717: mul r1.yzw, r5.yyzw, r0.z
    let t480 = vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r1i.y = bitcast<i32>(t480.x);
    r1i.z = bitcast<i32>(t480.y);
    r1i.w = bitcast<i32>(t480.z);
    // 718: mul r1.yzw, r3.xxyz, r1.yyzw
    let t481 = r3.xyz * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t481.x);
    r1i.z = bitcast<i32>(t481.y);
    r1i.w = bitcast<i32>(t481.z);
    // 719: max r0.z, r0.w, r1.x
    let t482 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t482);
    // 720: add r0.z, r0.z, l(5.00000000e-01)
    let t483 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t483);
    // 721: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t484 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t484);
    // 722: mul r0.z, r0.z, r5.x
    let t485 = bitcast<f32>(r0i.z) * r5.x;
    r0i.z = bitcast<i32>(t485);
    // 723: mad r1.xyz, r1.yzwy, r0.z, r4.xyzx
    let t486 = vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r4.xyz;
    r1i.x = bitcast<i32>(t486.x);
    r1i.y = bitcast<i32>(t486.y);
    r1i.z = bitcast<i32>(t486.z);
    // 724: mad r0.zw, v5.xxxy, cb4[5].xxxy, cb4[5].zzzw
    let t487 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r0i.z = bitcast<i32>(t487.x);
    r0i.w = bitcast<i32>(t487.y);
    // 725: sample_indexable(texture2d) r0.z, r0.zwzz, t8.yzxw, s9
    let t488 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).x;
    r0i.z = bitcast<i32>(t488);
    // 726: mul r2.xy, cb4[16].xzxx, l(1.00001001e+00, 9.99999905e+00, 0.00000000e+00, 0.00000000e+00)
    let t489 = m.ext[16].xz * vec2<f32>(1.00001, 9.999999);
    r2.x = t489.x;
    r2.y = t489.y;
    // 727: min r0.z, r0.z, r2.y
    let t490 = min(bitcast<f32>(r0i.z), r2.y);
    r0i.z = bitcast<i32>(t490);
    // 728: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[17].w
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[17].w);
    // 729: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 730: min r0.z, r0.w, r0.z
    let t491 = min(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t491);
    // 731: mad r2.yzw, r1.xxyz, cb4[1].xxyz, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t492 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * m.ext[1].xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r2.y = t492.x;
    r2.z = t492.y;
    r2i.w = bitcast<i32>(t492.z);
    // 732: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t493 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r2.y, r2.z, bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2.y = t493.x;
    r2.z = t493.y;
    r2i.w = bitcast<i32>(t493.z);
    // 733: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t494 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t494.x);
    r0i.z = bitcast<i32>(t494.y);
    // 734: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 735: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t495 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t495);
    // 736: movc r0.y, r0.w, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r0i.w != i32(0i)));
    // 737: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t496 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t496.x);
    r0i.y = bitcast<i32>(t496.y);
    // 738: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 739: frc r0.x, |r0.x|
    let t497 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t497);
    // 740: movc r0.x, r0.z, r0.x, -r0.x
    r0i.x = select((-r0i.x), r0i.x, (r0i.z != i32(0i)));
    // 741: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 742: frc r0.y, |r0.y|
    let t498 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t498);
    // 743: movc r0.y, r0.z, r0.y, -r0.y
    r0i.y = select((-r0i.y), r0i.y, (r0i.z != i32(0i)));
    // 744: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t499 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t499.x);
    r0i.y = bitcast<i32>(t499.y);
    // 745: ftoi r0.xy, r0.xyxx
    let t500 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t500.x;
    r0i.y = t500.y;
    // 746: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 747: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 748: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t501 = 0.0625 * ac_nail_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t501);
    // 749: mov_sat r2.x, r2.x
    r2.x = saturate(r2.x);
    // 750: ge r0.x, r2.x, r0.x
    r0i.x = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r0i.x));
    // 751: and o0.w, r0.x, l(1065353216)
    let t502 = bitcast<f32>(r0i.x & 1065353216i);
    o0.w = t502;
    // 752: mul o0.xyz, r1.xyzx, r2.yzwy
    let t503 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(r2.y, r2.z, bitcast<f32>(r2i.w));
    o0.x = t503.x;
    o0.y = t503.y;
    o0.z = t503.z;
    // 753: discard_z r0.x
    if (r0i.x == 0i) { discard; }
    // 754: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_nail(i, front, shadow_mask(i));
}
