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
    let t10 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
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
    let t24 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyz;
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
    let sc114_sin = sin(bitcast<f32>(r1i.w));
    let sc114_cos = cos(bitcast<f32>(r1i.w));
    r5.x = sc114_sin;
    let t33 = sc114_cos;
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
    let t38 = (-r5.x);
    r7i.x = bitcast<i32>(t38);
    // 120: mov r7.y, r6.x
    r7i.y = r6i.x;
    // 121: mov r7.z, r5.x
    r7i.z = bitcast<i32>(r5.x);
    // 122: dp2 r5.x, r4.xyxx, r7.yzyy
    r5.x = dot(r4.xy, vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    // 123: dp2 r5.y, r4.xyxx, r7.xyxx
    r5.y = dot(r4.xy, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)));
    // 124: add r4.xy, r5.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t39 = r5.xy + vec2<f32>(0.5, 0.5);
    r4.x = t39.x;
    r4.y = t39.y;
    // 125: sample_indexable(texture2d) r4.xyzw, r4.xyxx, t2.xyzw, s5
    r4 = ac_sample(line_tex, 3u, r4.xy, vec4<f32>(0.0)).xyzw;
    // 126: sample_indexable(texture2d) r5.xyz, r0.zwzz, t3.xyzw, s4
    let t40 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyz;
    r5.x = t40.x;
    r5.y = t40.y;
    r5.z = t40.z;
    // 127: mad r3.xyz, r5.xyzx, cb4[12].w, r3.xyzx
    let t41 = r5.xyz * m.ext[12].www + r3.xyz;
    r3.x = t41.x;
    r3.y = t41.y;
    r3.z = t41.z;
    // 128: mul r0.z, r4.w, cb4[6].w
    let t42 = r4.w * m.ext[6].w;
    r0i.z = bitcast<i32>(t42);
    // 129: mad r4.xyz, r4.xyzx, cb4[6].xyzx, -r3.xyzx
    let t43 = r4.xyz * m.ext[6].xyz + (-r3.xyz);
    r4.x = t43.x;
    r4.y = t43.y;
    r4.z = t43.z;
    // 130: mad r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t44 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + r3.xyz;
    r3.x = t44.x;
    r3.y = t44.y;
    r3.z = t44.z;
    // 131: mul r0.z, cb4[0].z, l(6.28318548e+00)
    let t45 = m.ext[0].z * 6.2831855;
    r0i.z = bitcast<i32>(t45);
    // 132: mad r0.w, cb4[0].w, l(-2.00000000e+00), l(2.00000000e+00)
    let t46 = m.ext[0].w * -2.0 + 2.0;
    r0i.w = bitcast<i32>(t46);
    // 133: add r1.w, r0.w, r0.w
    let t47 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t47);
    // 134: sincos r4.x, r5.x, r0.z
    let sc134_sin = sin(bitcast<f32>(r0i.z));
    let sc134_cos = cos(bitcast<f32>(r0i.z));
    r4.x = sc134_sin;
    r5.x = sc134_cos;
    // 135: add r0.z, -r0.w, l(5.00000000e-01)
    let t48 = (-bitcast<f32>(r0i.w)) + 0.5;
    r0i.z = bitcast<i32>(t48);
    // 136: add r4.yz, v5.xxyx, cb4[0].xxyx
    let t49 = v5.xy + m.ext[0].xy;
    r4.y = t49.x;
    r4.z = t49.y;
    // 137: mad r0.zw, r1.w, r4.yyyz, r0.z
    let t50 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.yz + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t50.x);
    r0i.w = bitcast<i32>(t50.y);
    // 138: add r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t51 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(-0.5, -0.5);
    r0i.z = bitcast<i32>(t51.x);
    r0i.w = bitcast<i32>(t51.y);
    // 139: mov r6.x, -r4.x
    let t52 = (-r4.x);
    r6i.x = bitcast<i32>(t52);
    // 140: mov r6.y, r5.x
    r6i.y = bitcast<i32>(r5.x);
    // 141: mov r6.z, r4.x
    r6.z = r4.x;
    // 142: dp2 r4.x, r0.zwzz, r6.yzyy
    r4.x = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r6i.y), r6.z));
    // 143: dp2 r4.y, r0.zwzz, r6.xyxx
    r4.y = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    // 144: add r0.zw, r4.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t53 = r4.xy + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t53.x);
    r0i.w = bitcast<i32>(t53.y);
    // 145: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t4.xyzw, s6
    r4 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    // 146: mul r0.z, r4.w, cb4[4].w
    let t54 = r4.w * m.ext[4].w;
    r0i.z = bitcast<i32>(t54);
    // 147: mad r4.xyz, r4.xyzx, cb4[4].xyzx, -r3.xyzx
    let t55 = r4.xyz * m.ext[4].xyz + (-r3.xyz);
    r4.x = t55.x;
    r4.y = t55.y;
    r4.z = t55.z;
    // 148: mad r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t56 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + r3.xyz;
    r3.x = t56.x;
    r3.y = t56.y;
    r3.z = t56.z;
    // 149: mul r0.z, cb4[3].z, l(6.28318548e+00)
    let t57 = m.ext[3].z * 6.2831855;
    r0i.z = bitcast<i32>(t57);
    // 150: mad r0.w, cb4[3].w, l(-2.00000000e+00), l(2.00000000e+00)
    let t58 = m.ext[3].w * -2.0 + 2.0;
    r0i.w = bitcast<i32>(t58);
    // 151: add r1.w, r0.w, r0.w
    let t59 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t59);
    // 152: sincos r4.x, r5.x, r0.z
    let sc152_sin = sin(bitcast<f32>(r0i.z));
    let sc152_cos = cos(bitcast<f32>(r0i.z));
    r4.x = sc152_sin;
    r5.x = sc152_cos;
    // 153: add r0.z, -r0.w, l(5.00000000e-01)
    let t60 = (-bitcast<f32>(r0i.w)) + 0.5;
    r0i.z = bitcast<i32>(t60);
    // 154: add r4.yz, v5.xxyx, cb4[3].xxyx
    let t61 = v5.xy + m.ext[3].xy;
    r4.y = t61.x;
    r4.z = t61.y;
    // 155: mad r0.zw, r1.w, r4.yyyz, r0.z
    let t62 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.yz + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t62.x);
    r0i.w = bitcast<i32>(t62.y);
    // 156: add r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t63 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(-0.5, -0.5);
    r0i.z = bitcast<i32>(t63.x);
    r0i.w = bitcast<i32>(t63.y);
    // 157: mov r6.x, -r4.x
    let t64 = (-r4.x);
    r6i.x = bitcast<i32>(t64);
    // 158: mov r6.y, r5.x
    r6i.y = bitcast<i32>(r5.x);
    // 159: mov r6.z, r4.x
    r6.z = r4.x;
    // 160: dp2 r4.x, r0.zwzz, r6.yzyy
    r4.x = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r6i.y), r6.z));
    // 161: dp2 r4.y, r0.zwzz, r6.xyxx
    r4.y = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    // 162: add r0.zw, r4.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t65 = r4.xy + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t65.x);
    r0i.w = bitcast<i32>(t65.y);
    // 163: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t5.xyzw, s7
    r4 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    // 164: mul r0.z, r4.w, cb4[2].w
    let t66 = r4.w * m.ext[2].w;
    r0i.z = bitcast<i32>(t66);
    // 165: mad r4.xyz, r4.xyzx, cb4[2].xyzx, -r3.xyzx
    let t67 = r4.xyz * m.ext[2].xyz + (-r3.xyz);
    r4.x = t67.x;
    r4.y = t67.y;
    r4.z = t67.z;
    // 166: mad r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t68 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + r3.xyz;
    r3.x = t68.x;
    r3.y = t68.y;
    r3.z = t68.z;
    // 167: mul r0.zw, r2.y, cb0[65].xxxy
    let t69 = r2.yy * ac_view_col(1).xy;
    r0i.z = bitcast<i32>(t69.x);
    r0i.w = bitcast<i32>(t69.y);
    // 168: mad r0.zw, cb0[64].xxxy, r2.x, r0.zzzw
    let t70 = ac_view_col(0).xy * r2.xx + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t70.x);
    r0i.w = bitcast<i32>(t70.y);
    // 169: mad r0.zw, cb0[66].xxxy, r2.z, r0.zzzw
    let t71 = ac_view_col(2).xy * r2.zz + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t71.x);
    r0i.w = bitcast<i32>(t71.y);
    // 170: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t72 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t72.x);
    r0i.w = bitcast<i32>(t72.y);
    // 171: sample_indexable(texture2d) r4.xyz, r0.zwzz, t6.xyzw, s1
    let t73 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyz;
    r4.x = t73.x;
    r4.y = t73.y;
    r4.z = t73.z;
    // 172: max r0.z, cb4[17].x, l(0.00000000e+00)
    let t74 = max(m.ext[17].x, 0.0);
    r0i.z = bitcast<i32>(t74);
    // 173: min r0.z, r0.z, l(1.00000000e+01)
    let t75 = min(bitcast<f32>(r0i.z), 10.0);
    r0i.z = bitcast<i32>(t75);
    // 174: add r4.xyz, -r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t76 = (-r4.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t76.x;
    r4.y = t76.y;
    r4.z = t76.z;
    // 175: add r5.xyz, -r3.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t77 = (-r3.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r5.x = t77.x;
    r5.y = t77.y;
    r5.z = t77.z;
    // 176: mad r4.xyz, -r4.xyzx, r5.xyzx, -r3.xyzx
    let t78 = (-r4.xyz) * r5.xyz + (-r3.xyz);
    r4.x = t78.x;
    r4.y = t78.y;
    r4.z = t78.z;
    // 177: add r4.xyz, r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t79 = r4.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t79.x;
    r4.y = t79.y;
    r4.z = t79.z;
    // 178: mad_sat r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t80 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + r3.xyz);
    r3.x = t80.x;
    r3.y = t80.y;
    r3.z = t80.z;
    // 179: mad r4.xyz, r3.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t81 = r3.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r4.x = t81.x;
    r4.y = t81.y;
    r4.z = t81.z;
    // 180: add r0.z, r4.y, r4.x
    let t82 = r4.y + r4.x;
    r0i.z = bitcast<i32>(t82);
    // 181: add r0.z, r4.z, r0.z
    let t83 = r4.z + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t83);
    // 182: mad r5.xyz, r0.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t84 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r5.x = t84.x;
    r5.y = t84.y;
    r5.z = t84.z;
    // 183: mad r0.z, r5.x, l(7.50000000e-01), l(1.00000000e+00)
    let t85 = r5.x * 0.75 + 1.0;
    r0i.z = bitcast<i32>(t85);
    // 184: dp3 r0.w, v7.xyzx, v7.xyzx
    let t86 = dot(v7.xyz, v7.xyz);
    r0i.w = bitcast<i32>(t86);
    // 185: rsq r0.w, r0.w
    let t87 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t87);
    // 186: mul r6.xyz, r0.w, v7.xyzx
    let t88 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * v7.xyz;
    r6i.x = bitcast<i32>(t88.x);
    r6i.y = bitcast<i32>(t88.y);
    r6.z = t88.z;
    // 187: max r1.w, cb0[7].y, cb0[7].x
    let t89 = max(ac_light_color().y, ac_light_color().x);
    r1i.w = bitcast<i32>(t89);
    // 188: max r1.w, r1.w, cb0[7].z
    let t90 = max(bitcast<f32>(r1i.w), ac_light_color().z);
    r1i.w = bitcast<i32>(t90);
    // 189: add r1.w, r1.w, l(1.00000001e-07)
    let t91 = bitcast<f32>(r1i.w) + 1.0e-7;
    r1i.w = bitcast<i32>(t91);
    // 190: div r7.xyz, cb0[7].xyzx, r1.w
    let t92 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r7i.x = bitcast<i32>(t92.x);
    r7i.y = bitcast<i32>(t92.y);
    r7i.z = bitcast<i32>(t92.z);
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
    let t93 = r4.www * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r8.x = t93.x;
    r8.y = t93.y;
    r8.z = t93.z;
    // 200: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 201: mad r9.xyz, cb0[6].xyzx, r4.w, -r1.xyzx
    let t94 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * r4.www + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r9i.x = bitcast<i32>(t94.x);
    r9i.y = bitcast<i32>(t94.y);
    r9i.z = bitcast<i32>(t94.z);
    // 202: mad r9.xyz, r3.w, r9.xyzx, r1.xyzx
    let t95 = r3.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r9i.x = bitcast<i32>(t95.x);
    r9i.y = bitcast<i32>(t95.y);
    r9i.z = bitcast<i32>(t95.z);
    // 203: dp3 r3.w, r9.xyzx, r2.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), r2.xyz);
    // 204: mov_sat r4.w, r3.w
    r4.w = saturate(r3.w);
    // 205: mul r4.w, r4.w, l(9.52381015e-01)
    r4.w = r4.w * 0.952381;
    // 206: sample_c_lz_indexable(texture2d) r5.x, v4.xyxx, t9.x, s0, v4.z
    r5.x = ac_shadow;
    // 207: add r5.w, -cb3[27].x, l(1.00000000e+00)
    let t96 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r5i.w = bitcast<i32>(t96);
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
    r5.x = r5.x * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 214: sample_indexable(texture2d) r4.w, r4.w, t7.xzwy, s8
    r4.w = textureSampleLevel(lamp_tex, ramp_samp, r4.ww, 0.0).y;
    // 215: div r0.xy, r0.xyxx, v1.w
    let t97 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t97.x);
    r0i.y = bitcast<i32>(t97.y);
    // 216: min r5.w, cb0[11].x, cb2[11].y
    let t98 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r5i.w = bitcast<i32>(t98);
    // 217: ftoi r5.w, r5.w
    r5i.w = i32(bitcast<f32>(r5i.w));
    // 218: add r9.xyz, v2.xyzx, -cb0[20].xyzx
    let t99 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r9i.x = bitcast<i32>(t99.x);
    r9i.y = bitcast<i32>(t99.y);
    r9i.z = bitcast<i32>(t99.z);
    // 219: dp3 r6.w, r9.xyzx, r9.xyzx
    let t100 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r6i.w = bitcast<i32>(t100);
    // 220: mad_sat r6.w, r6.w, cb3[31].x, cb3[31].y
    let t101 = saturate(bitcast<f32>(r6i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r6i.w = bitcast<i32>(t101);
    // 221: mov r9.xyz, l(0, 0, 0, 0)
    let t102 = vec3<i32>(0i, 0i, 0i);
    r9i.x = t102.x;
    r9i.y = t102.y;
    r9i.z = t102.z;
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
        let t103 = dot(ac_per_draw(r8i.w + 12).xyzw, ac_nail_icb[r9i.w + 0].xyzw);
        r8i.w = bitcast<i32>(t103);
        // 229: ftoi r8.w, r8.w
        r8i.w = i32(bitcast<f32>(r8i.w));
        // 230: mad r10.xyz, -v2.xyzx, cb1[r8.w + 0].w, cb1[r8.w + 0].xyzx
        let t104 = (-v2.xyz) * ac_add_light(i, r8i.w, 0).www + ac_add_light(i, r8i.w, 0).xyz;
        r10i.x = bitcast<i32>(t104.x);
        r10i.y = bitcast<i32>(t104.y);
        r10i.z = bitcast<i32>(t104.z);
        // 231: dp3 r9.w, r10.xyzx, r10.xyzx
        let t105 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r9i.w = bitcast<i32>(t105);
        // 232: max r9.w, r9.w, l(6.10351563e-05)
        let t106 = max(bitcast<f32>(r9i.w), 6.1035156e-5);
        r9i.w = bitcast<i32>(t106);
        // 233: rsq r10.w, r9.w
        let t107 = inverseSqrt(bitcast<f32>(r9i.w));
        r10i.w = bitcast<i32>(t107);
        // 234: mul r10.xyz, r10.w, r10.xyzx
        let t108 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r10i.x = bitcast<i32>(t108.x);
        r10i.y = bitcast<i32>(t108.y);
        r10i.z = bitcast<i32>(t108.z);
        // 235: rcp r10.w, r9.w
        let t109 = 1.0 / bitcast<f32>(r9i.w);
        r10i.w = bitcast<i32>(t109);
        // 236: mul r9.w, r9.w, cb1[r8.w + 512].x
        let t110 = bitcast<f32>(r9i.w) * ac_add_light(i, r8i.w, 512).x;
        r9i.w = bitcast<i32>(t110);
        // 237: mad r9.w, -r9.w, r9.w, l(1.00000000e+00)
        let t111 = (-bitcast<f32>(r9i.w)) * bitcast<f32>(r9i.w) + 1.0;
        r9i.w = bitcast<i32>(t111);
        // 238: max r9.w, r9.w, l(0.00000000e+00)
        let t112 = max(bitcast<f32>(r9i.w), 0.0);
        r9i.w = bitcast<i32>(t112);
        // 239: mul r9.w, r9.w, r9.w
        let t113 = bitcast<f32>(r9i.w) * bitcast<f32>(r9i.w);
        r9i.w = bitcast<i32>(t113);
        // 240: mul r9.w, r9.w, r10.w
        let t114 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t114);
        // 241: dp3 r10.w, cb1[r8.w + 768].xyzx, r10.xyzx
        let t115 = dot(ac_add_light(i, r8i.w, 768).xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r10i.w = bitcast<i32>(t115);
        // 242: mad_sat r10.w, r10.w, cb1[r8.w + 512].z, cb1[r8.w + 512].w
        let t116 = saturate(bitcast<f32>(r10i.w) * ac_add_light(i, r8i.w, 512).z + ac_add_light(i, r8i.w, 512).w);
        r10i.w = bitcast<i32>(t116);
        // 243: mul r10.w, r10.w, r10.w
        let t117 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t117);
        // 244: mul r9.w, r9.w, r10.w
        let t118 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t118);
        // 245: ftoi r10.w, cb3[r8.w + 33].w
        r10i.w = i32(ac_add_shadow(r8i.w, 33).w);
        // 246: ige r11.x, r10.w, l(0)
        r11i.x = select(i32(0i), i32(-1i), r10i.w >= 0i);
        // 247: if_nz r11.x
        if (r11i.x != 0i) {
            // 248: ne r11.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r8.w + 33].z
            r11i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r8i.w, 33).z);
            // 249: if_nz r11.x
            if (r11i.x != 0i) {
                // 250: ge r11.xyz, |r10.zzyz|, |r10.xyxx|
                let t119 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) >= abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))));
                r11i.x = t119.x;
                r11i.y = t119.y;
                r11i.z = t119.z;
                // 251: and r11.x, r11.y, r11.x
                r11i.x = r11i.y & r11i.x;
                // 252: lt r12.xyz, -r10.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t120 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t120.x;
                r12i.y = t120.y;
                r12i.z = t120.z;
                // 253: movc r11.yw, r12.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t121 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r11i.y = t121.x;
                r11i.w = t121.y;
                // 254: and r12.x, r12.z, l(1065353216)
                r12i.x = r12i.z & 1065353216i;
                // 255: movc r11.z, r11.z, r11.w, r12.x
                r11i.z = select(r12i.x, r11i.w, (r11i.z != i32(0i)));
                // 256: movc r11.x, r11.x, r11.y, r11.z
                r11i.x = select(r11i.z, r11i.y, (r11i.x != i32(0i)));
                // 257: round_z r11.y, cb3[r8.w + 33].w
                let t122 = trunc(ac_add_shadow(r8i.w, 33).w);
                r11i.y = bitcast<i32>(t122);
                // 258: add r11.x, r11.x, r11.y
                let t123 = bitcast<f32>(r11i.x) + bitcast<f32>(r11i.y);
                r11i.x = bitcast<i32>(t123);
                // 259: ftoi r10.w, r11.x
                r10i.w = i32(bitcast<f32>(r11i.x));
                // 260: endif
            }
            // 261: ishl r10.w, r10.w, l(2)
            r10i.w = r10i.w << (bitcast<u32>(2i) & u32(31u));
            // 262: mul r11.xyzw, v2.y, cb3[r10.w + 290].xyzw
            let t124 = v2.yyyy * ac_add_shadow(r10i.w, 290).xyzw;
            r11i.x = bitcast<i32>(t124.x);
            r11i.y = bitcast<i32>(t124.y);
            r11i.z = bitcast<i32>(t124.z);
            r11i.w = bitcast<i32>(t124.w);
            // 263: mad r11.xyzw, cb3[r10.w + 289].xyzw, v2.x, r11.xyzw
            let t125 = ac_add_shadow(r10i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t125.x);
            r11i.y = bitcast<i32>(t125.y);
            r11i.z = bitcast<i32>(t125.z);
            r11i.w = bitcast<i32>(t125.w);
            // 264: mad r11.xyzw, cb3[r10.w + 291].xyzw, v2.z, r11.xyzw
            let t126 = ac_add_shadow(r10i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t126.x);
            r11i.y = bitcast<i32>(t126.y);
            r11i.z = bitcast<i32>(t126.z);
            r11i.w = bitcast<i32>(t126.w);
            // 265: add r11.xyzw, r11.xyzw, cb3[r10.w + 292].xyzw
            let t127 = vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) + ac_add_shadow(r10i.w, 292).xyzw;
            r11i.x = bitcast<i32>(t127.x);
            r11i.y = bitcast<i32>(t127.y);
            r11i.z = bitcast<i32>(t127.z);
            r11i.w = bitcast<i32>(t127.w);
            // 266: div r11.xyz, r11.xyzx, r11.w
            let t128 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) / vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t128.x);
            r11i.y = bitcast<i32>(t128.y);
            r11i.z = bitcast<i32>(t128.z);
            // 267: sample_c_lz_indexable(texture2d) r10.w, r11.xyxx, t10.x, s0, r11.z
            let t129 = 1.0;
            r10i.w = bitcast<i32>(t129);
            // 268: add r11.x, l(1.00000000e+00), -cb3[r8.w + 33].x
            let t130 = 1.0 + (-ac_add_shadow(r8i.w, 33).x);
            r11i.x = bitcast<i32>(t130);
            // 269: mad r10.w, r10.w, cb3[r8.w + 33].x, r11.x
            let t131 = bitcast<f32>(r10i.w) * ac_add_shadow(r8i.w, 33).x + bitcast<f32>(r11i.x);
            r10i.w = bitcast<i32>(t131);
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
        let t132 = (-bitcast<f32>(r10i.w)) + 1.0;
        r11i.x = bitcast<i32>(t132);
        // 278: mad r10.w, r6.w, r11.x, r10.w
        let t133 = bitcast<f32>(r6i.w) * bitcast<f32>(r11i.x) + bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t133);
        // 279: and r11.x, cb2[10].x, cb1[r8.w + 1280].x
        r11i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r8i.w, 1280).x);
        // 280: mul r9.w, r9.w, r10.w
        let t134 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t134);
        // 281: mul r11.yzw, r9.w, cb1[r8.w + 256].xxyz
        let t135 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * ac_add_light(i, r8i.w, 256).xyz;
        r11i.y = bitcast<i32>(t135.x);
        r11i.z = bitcast<i32>(t135.y);
        r11i.w = bitcast<i32>(t135.z);
        // 282: dp3_sat r8.w, r2.xyzx, r10.xyzx
        let t136 = saturate(dot(r2.xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))));
        r8i.w = bitcast<i32>(t136);
        // 283: mad r10.xyz, r11.yzwy, r8.w, r9.xyzx
        let t137 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r10i.x = bitcast<i32>(t137.x);
        r10i.y = bitcast<i32>(t137.y);
        r10i.z = bitcast<i32>(t137.z);
        // 284: movc r9.xyz, r11.x, r10.xyzx, r9.xyzx
        let t138 = select(r9i.xyz, r10i.xyz, (r11i.xxx != vec3<i32>(0i)));
        r9i.x = t138.x;
        r9i.y = t138.y;
        r9i.z = t138.z;
        // 285: iadd r7.w, r7.w, l(1)
        r7i.w = r7i.w + 1i;
        // 286: endloop
    }
    // 287: mov r10.xyz, l(0, 0, 0, 0)
    let t139 = vec3<i32>(0i, 0i, 0i);
    r10i.x = t139.x;
    r10i.y = t139.y;
    r10i.z = t139.z;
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
        let t140 = dot(ac_per_draw(r8i.w + 12).xyzw, ac_nail_icb[r9i.w + 0].xyzw);
        r8i.w = bitcast<i32>(t140);
        // 295: ftoi r8.w, r8.w
        r8i.w = i32(bitcast<f32>(r8i.w));
        // 296: mad r11.xyz, -v2.xyzx, cb1[r8.w + 0].w, cb1[r8.w + 0].xyzx
        let t141 = (-v2.xyz) * ac_add_light(i, r8i.w, 0).www + ac_add_light(i, r8i.w, 0).xyz;
        r11i.x = bitcast<i32>(t141.x);
        r11i.y = bitcast<i32>(t141.y);
        r11i.z = bitcast<i32>(t141.z);
        // 297: dp3 r9.w, r11.xyzx, r11.xyzx
        let t142 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r9i.w = bitcast<i32>(t142);
        // 298: max r9.w, r9.w, l(6.10351563e-05)
        let t143 = max(bitcast<f32>(r9i.w), 6.1035156e-5);
        r9i.w = bitcast<i32>(t143);
        // 299: rsq r10.w, r9.w
        let t144 = inverseSqrt(bitcast<f32>(r9i.w));
        r10i.w = bitcast<i32>(t144);
        // 300: mul r11.xyz, r10.w, r11.xyzx
        let t145 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
        r11i.x = bitcast<i32>(t145.x);
        r11i.y = bitcast<i32>(t145.y);
        r11i.z = bitcast<i32>(t145.z);
        // 301: rcp r10.w, r9.w
        let t146 = 1.0 / bitcast<f32>(r9i.w);
        r10i.w = bitcast<i32>(t146);
        // 302: mul r9.w, r9.w, cb1[r8.w + 512].x
        let t147 = bitcast<f32>(r9i.w) * ac_add_light(i, r8i.w, 512).x;
        r9i.w = bitcast<i32>(t147);
        // 303: mad r9.w, -r9.w, r9.w, l(1.00000000e+00)
        let t148 = (-bitcast<f32>(r9i.w)) * bitcast<f32>(r9i.w) + 1.0;
        r9i.w = bitcast<i32>(t148);
        // 304: max r9.w, r9.w, l(0.00000000e+00)
        let t149 = max(bitcast<f32>(r9i.w), 0.0);
        r9i.w = bitcast<i32>(t149);
        // 305: mul r9.w, r9.w, r9.w
        let t150 = bitcast<f32>(r9i.w) * bitcast<f32>(r9i.w);
        r9i.w = bitcast<i32>(t150);
        // 306: mul r9.w, r9.w, r10.w
        let t151 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t151);
        // 307: dp3 r10.w, cb1[r8.w + 768].xyzx, r11.xyzx
        let t152 = dot(ac_add_light(i, r8i.w, 768).xyz, vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
        r10i.w = bitcast<i32>(t152);
        // 308: mad_sat r10.w, r10.w, cb1[r8.w + 512].z, cb1[r8.w + 512].w
        let t153 = saturate(bitcast<f32>(r10i.w) * ac_add_light(i, r8i.w, 512).z + ac_add_light(i, r8i.w, 512).w);
        r10i.w = bitcast<i32>(t153);
        // 309: mul r10.w, r10.w, r10.w
        let t154 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t154);
        // 310: mul r9.w, r9.w, r10.w
        let t155 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t155);
        // 311: ftoi r10.w, cb3[r8.w + 33].w
        r10i.w = i32(ac_add_shadow(r8i.w, 33).w);
        // 312: ige r11.w, r10.w, l(0)
        r11i.w = select(i32(0i), i32(-1i), r10i.w >= 0i);
        // 313: if_nz r11.w
        if (r11i.w != 0i) {
            // 314: ne r11.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r8.w + 33].z
            r11i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r8i.w, 33).z);
            // 315: if_nz r11.w
            if (r11i.w != 0i) {
                // 316: ge r12.xyz, |r11.zzyz|, |r11.xyxx|
                let t156 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.z), bitcast<f32>(r11i.y))) >= abs(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))));
                r12i.x = t156.x;
                r12i.y = t156.y;
                r12i.z = t156.z;
                // 317: and r11.w, r12.y, r12.x
                r11i.w = r12i.y & r12i.x;
                // 318: lt r12.xyw, -r11.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t157 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y), bitcast<f32>(r11i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r12i.x = t157.x;
                r12i.y = t157.y;
                r12i.w = t157.z;
                // 319: movc r12.xy, r12.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t158 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r12i.xy != vec2<i32>(0i)));
                r12i.x = t158.x;
                r12i.y = t158.y;
                // 320: and r12.w, r12.w, l(1065353216)
                r12i.w = r12i.w & 1065353216i;
                // 321: movc r12.y, r12.z, r12.y, r12.w
                r12i.y = select(r12i.w, r12i.y, (r12i.z != i32(0i)));
                // 322: movc r11.w, r11.w, r12.x, r12.y
                r11i.w = select(r12i.y, r12i.x, (r11i.w != i32(0i)));
                // 323: round_z r12.x, cb3[r8.w + 33].w
                let t159 = trunc(ac_add_shadow(r8i.w, 33).w);
                r12i.x = bitcast<i32>(t159);
                // 324: add r11.w, r11.w, r12.x
                let t160 = bitcast<f32>(r11i.w) + bitcast<f32>(r12i.x);
                r11i.w = bitcast<i32>(t160);
                // 325: ftoi r10.w, r11.w
                r10i.w = i32(bitcast<f32>(r11i.w));
                // 326: endif
            }
            // 327: ishl r10.w, r10.w, l(2)
            r10i.w = r10i.w << (bitcast<u32>(2i) & u32(31u));
            // 328: mul r12.xyzw, v2.y, cb3[r10.w + 290].xyzw
            let t161 = v2.yyyy * ac_add_shadow(r10i.w, 290).xyzw;
            r12i.x = bitcast<i32>(t161.x);
            r12i.y = bitcast<i32>(t161.y);
            r12i.z = bitcast<i32>(t161.z);
            r12i.w = bitcast<i32>(t161.w);
            // 329: mad r12.xyzw, cb3[r10.w + 289].xyzw, v2.x, r12.xyzw
            let t162 = ac_add_shadow(r10i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t162.x);
            r12i.y = bitcast<i32>(t162.y);
            r12i.z = bitcast<i32>(t162.z);
            r12i.w = bitcast<i32>(t162.w);
            // 330: mad r12.xyzw, cb3[r10.w + 291].xyzw, v2.z, r12.xyzw
            let t163 = ac_add_shadow(r10i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t163.x);
            r12i.y = bitcast<i32>(t163.y);
            r12i.z = bitcast<i32>(t163.z);
            r12i.w = bitcast<i32>(t163.w);
            // 331: add r12.xyzw, r12.xyzw, cb3[r10.w + 292].xyzw
            let t164 = vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + ac_add_shadow(r10i.w, 292).xyzw;
            r12i.x = bitcast<i32>(t164.x);
            r12i.y = bitcast<i32>(t164.y);
            r12i.z = bitcast<i32>(t164.z);
            r12i.w = bitcast<i32>(t164.w);
            // 332: div r12.xyz, r12.xyzx, r12.w
            let t165 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) / vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w));
            r12i.x = bitcast<i32>(t165.x);
            r12i.y = bitcast<i32>(t165.y);
            r12i.z = bitcast<i32>(t165.z);
            // 333: sample_c_lz_indexable(texture2d) r10.w, r12.xyxx, t10.x, s0, r12.z
            let t166 = 1.0;
            r10i.w = bitcast<i32>(t166);
            // 334: add r11.w, l(1.00000000e+00), -cb3[r8.w + 33].x
            let t167 = 1.0 + (-ac_add_shadow(r8i.w, 33).x);
            r11i.w = bitcast<i32>(t167);
            // 335: mad r10.w, r10.w, cb3[r8.w + 33].x, r11.w
            let t168 = bitcast<f32>(r10i.w) * ac_add_shadow(r8i.w, 33).x + bitcast<f32>(r11i.w);
            r10i.w = bitcast<i32>(t168);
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
        let t169 = (-bitcast<f32>(r10i.w)) + 1.0;
        r11i.w = bitcast<i32>(t169);
        // 344: mad r10.w, r6.w, r11.w, r10.w
        let t170 = bitcast<f32>(r6i.w) * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t170);
        // 345: and r11.w, cb2[10].x, cb1[r8.w + 1280].x
        r11i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r8i.w, 1280).x);
        // 346: mul r9.w, r9.w, r10.w
        let t171 = bitcast<f32>(r9i.w) * bitcast<f32>(r10i.w);
        r9i.w = bitcast<i32>(t171);
        // 347: mul r12.xyz, r9.w, cb1[r8.w + 256].xyzx
        let t172 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * ac_add_light(i, r8i.w, 256).xyz;
        r12i.x = bitcast<i32>(t172.x);
        r12i.y = bitcast<i32>(t172.y);
        r12i.z = bitcast<i32>(t172.z);
        // 348: dp3 r8.w, r11.xyzx, r2.xyzx
        let t173 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r2.xyz);
        r8i.w = bitcast<i32>(t173);
        // 349: mad r8.w, r8.w, l(5.00000000e-01), l(5.00000000e-01)
        let t174 = bitcast<f32>(r8i.w) * 0.5 + 0.5;
        r8i.w = bitcast<i32>(t174);
        // 350: mad r11.xyz, r8.w, r12.xyzx, r10.xyzx
        let t175 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r11i.x = bitcast<i32>(t175.x);
        r11i.y = bitcast<i32>(t175.y);
        r11i.z = bitcast<i32>(t175.z);
        // 351: movc r10.xyz, r11.w, r11.xyzx, r10.xyzx
        let t176 = select(r10i.xyz, r11i.xyz, (r11i.www != vec3<i32>(0i)));
        r10i.x = t176.x;
        r10i.y = t176.y;
        r10i.z = t176.z;
        // 352: iadd r7.w, r7.w, l(1)
        r7i.w = r7i.w + 1i;
        // 353: endloop
    }
    // 354: add r10.xyz, -r9.xyzx, r10.xyzx
    let t177 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t177.x);
    r10i.y = bitcast<i32>(t177.y);
    r10i.z = bitcast<i32>(t177.z);
    // 355: mad r9.xyz, r10.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r9.xyzx
    let t178 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t178.x);
    r9i.y = bitcast<i32>(t178.y);
    r9i.z = bitcast<i32>(t178.z);
    // 356: log r10.xyz, r9.xyzx
    let t179 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r10i.x = bitcast<i32>(t179.x);
    r10i.y = bitcast<i32>(t179.y);
    r10i.z = bitcast<i32>(t179.z);
    // 357: mul r10.xyz, r10.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t180 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r10i.x = bitcast<i32>(t180.x);
    r10i.y = bitcast<i32>(t180.y);
    r10i.z = bitcast<i32>(t180.z);
    // 358: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t181 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t181.x);
    r10i.y = bitcast<i32>(t181.y);
    r10i.z = bitcast<i32>(t181.z);
    // 359: min r10.xyz, r10.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t182 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r10i.x = bitcast<i32>(t182.x);
    r10i.y = bitcast<i32>(t182.y);
    r10i.z = bitcast<i32>(t182.z);
    // 360: mov_sat r9.xyz, r9.xyzx
    let t183 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t183.x);
    r9i.y = bitcast<i32>(t183.y);
    r9i.z = bitcast<i32>(t183.z);
    // 361: add r9.xyz, r10.xyzx, r9.xyzx
    let t184 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t184.x);
    r9i.y = bitcast<i32>(t184.y);
    r9i.z = bitcast<i32>(t184.z);
    // 362: dp3 r5.w, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t185 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t185);
    // 363: add r6.w, -r4.w, l(1.00000000e+00)
    let t186 = (-r4.w) + 1.0;
    r6i.w = bitcast<i32>(t186);
    // 364: mad_sat r6.w, r5.x, r6.w, r5.w
    let t187 = saturate(r5.x * bitcast<f32>(r6i.w) + bitcast<f32>(r5i.w));
    r6i.w = bitcast<i32>(t187);
    // 365: add r10.xy, r6.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t188 = vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + vec2<f32>(-0.7, -0.3);
    r10i.x = bitcast<i32>(t188.x);
    r10i.y = bitcast<i32>(t188.y);
    // 366: mul_sat r10.xy, r10.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t189 = saturate(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r10i.x = bitcast<i32>(t189.x);
    r10i.y = bitcast<i32>(t189.y);
    // 367: mad r10.zw, r10.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t190 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r10i.z = bitcast<i32>(t190.x);
    r10i.w = bitcast<i32>(t190.y);
    // 368: mul r10.xy, r10.xyxx, r10.xyxx
    let t191 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y));
    r10i.x = bitcast<i32>(t191.x);
    r10i.y = bitcast<i32>(t191.y);
    // 369: mul r10.xy, r10.xyxx, r10.zwzz
    let t192 = vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) * vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r10i.x = bitcast<i32>(t192.x);
    r10i.y = bitcast<i32>(t192.y);
    // 370: min r10.xy, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t193 = min(vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)), vec2<f32>(1.0, 1.0));
    r10i.x = bitcast<i32>(t193.x);
    r10i.y = bitcast<i32>(t193.y);
    // 371: max r7.w, r4.w, r10.x
    let t194 = max(r4.w, bitcast<f32>(r10i.x));
    r7i.w = bitcast<i32>(t194);
    // 372: mad r11.xyz, r8.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t195 = r8.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r11i.x = bitcast<i32>(t195.x);
    r11i.y = bitcast<i32>(t195.y);
    r11i.z = bitcast<i32>(t195.z);
    // 373: max r11.xyz, r11.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t196 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r11i.x = bitcast<i32>(t196.x);
    r11i.y = bitcast<i32>(t196.y);
    r11i.z = bitcast<i32>(t196.z);
    // 374: min r11.xyz, r11.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t197 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r11i.x = bitcast<i32>(t197.x);
    r11i.y = bitcast<i32>(t197.y);
    r11i.z = bitcast<i32>(t197.z);
    // 375: add r11.xyz, r1.xyzx, r11.xyzx
    let t198 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t198.x);
    r11i.y = bitcast<i32>(t198.y);
    r11i.z = bitcast<i32>(t198.z);
    // 376: dp3 r8.w, r11.xyzx, r11.xyzx
    let t199 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r8i.w = bitcast<i32>(t199);
    // 377: max r8.w, r8.w, l(1.17549435e-38)
    let t200 = max(bitcast<f32>(r8i.w), 1.1754944e-38);
    r8i.w = bitcast<i32>(t200);
    // 378: rsq r8.w, r8.w
    let t201 = inverseSqrt(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t201);
    // 379: mul r11.xyz, r8.w, r11.xyzx
    let t202 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t202.x);
    r11i.y = bitcast<i32>(t202.y);
    r11i.z = bitcast<i32>(t202.z);
    // 380: dp3 r8.w, r6.xyzx, r11.xyzx
    let t203 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r8i.w = bitcast<i32>(t203);
    // 381: add r11.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t204 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r11i.x = bitcast<i32>(t204.x);
    r11i.y = bitcast<i32>(t204.y);
    r11i.z = bitcast<i32>(t204.z);
    r11i.w = bitcast<i32>(t204.w);
    // 382: dp3 r9.w, r11.yzwy, r11.yzwy
    let t205 = dot(vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)), vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r9i.w = bitcast<i32>(t205);
    // 383: sqrt r9.w, r9.w
    let t206 = sqrt(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t206);
    // 384: div_sat r9.w, r11.x, r9.w
    let t207 = saturate(bitcast<f32>(r11i.x) / bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t207);
    // 385: add r10.zw, r9.w, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t208 = vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r10i.z = bitcast<i32>(t208.x);
    r10i.w = bitcast<i32>(t208.y);
    // 386: mul r10.zw, r10.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t209 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r10i.z = bitcast<i32>(t209.x);
    r10i.w = bitcast<i32>(t209.y);
    // 387: mov_sat r10.z, r10.z
    let t210 = saturate(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t210);
    // 388: mul r9.w, r10.z, l(5.00000000e-01)
    let t211 = bitcast<f32>(r10i.z) * 0.5;
    r9i.w = bitcast<i32>(t211);
    // 389: max r10.w, r10.w, l(0.00000000e+00)
    let t212 = max(bitcast<f32>(r10i.w), 0.0);
    r10i.w = bitcast<i32>(t212);
    // 390: mad r10.z, -r10.z, l(5.00000000e-01), l(1.00000000e+00)
    let t213 = (-bitcast<f32>(r10i.z)) * 0.5 + 1.0;
    r10i.z = bitcast<i32>(t213);
    // 391: mad r9.w, r10.w, r10.z, r9.w
    let t214 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z) + bitcast<f32>(r9i.w);
    r9i.w = bitcast<i32>(t214);
    // 392: mul r10.z, r9.w, l(7.73993805e-02)
    let t215 = bitcast<f32>(r9i.w) * 0.07739938;
    r10i.z = bitcast<i32>(t215);
    // 393: add r10.w, r9.w, l(5.49999997e-02)
    let t216 = bitcast<f32>(r9i.w) + 0.055;
    r10i.w = bitcast<i32>(t216);
    // 394: mul r10.w, r10.w, l(9.47867334e-01)
    let t217 = bitcast<f32>(r10i.w) * 0.94786733;
    r10i.w = bitcast<i32>(t217);
    // 395: log r10.w, r10.w
    let t218 = log2(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t218);
    // 396: mul r10.w, r10.w, l(2.40000010e+00)
    let t219 = bitcast<f32>(r10i.w) * 2.4;
    r10i.w = bitcast<i32>(t219);
    // 397: exp r10.w, r10.w
    let t220 = exp2(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t220);
    // 398: ge r9.w, l(4.04499993e-02), r9.w
    r9i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r9i.w));
    // 399: movc r9.w, r9.w, r10.z, r10.w
    r9i.w = select(r10i.w, r10i.z, (r9i.w != i32(0i)));
    // 400: mad r10.z, -r9.w, l(-5.00000000e-01), r8.w
    let t221 = (-bitcast<f32>(r9i.w)) * -0.5 + bitcast<f32>(r8i.w);
    r10i.z = bitcast<i32>(t221);
    // 401: mad r10.w, -r9.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t222 = (-bitcast<f32>(r9i.w)) * -0.5 + 1.0;
    r10i.w = bitcast<i32>(t222);
    // 402: div r10.z, r10.z, r10.w
    let t223 = bitcast<f32>(r10i.z) / bitcast<f32>(r10i.w);
    r10i.z = bitcast<i32>(t223);
    // 403: add r10.w, r10.z, l(2.00000003e-01)
    let t224 = bitcast<f32>(r10i.z) + 0.2;
    r10i.w = bitcast<i32>(t224);
    // 404: mul r10.zw, r10.zzzw, l(0.00000000e+00, 0.00000000e+00, 7.69230783e-01, 7.69230783e-01)
    let t225 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) * vec2<f32>(0.7692308, 0.7692308);
    r10i.z = bitcast<i32>(t225.x);
    r10i.w = bitcast<i32>(t225.y);
    // 405: max r11.xyz, r7.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t226 = max(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r11i.x = bitcast<i32>(t226.x);
    r11i.y = bitcast<i32>(t226.y);
    r11i.z = bitcast<i32>(t226.z);
    // 406: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t227 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r11i.x = bitcast<i32>(t227.x);
    r11i.y = bitcast<i32>(t227.y);
    r11i.z = bitcast<i32>(t227.z);
    // 407: dp3 r11.w, r11.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t228 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r11i.w = bitcast<i32>(t228);
    // 408: ge r12.x, r11.y, r11.z
    r12i.x = select(i32(0i), i32(-1i), bitcast<f32>(r11i.y) >= bitcast<f32>(r11i.z));
    // 409: and r12.x, r12.x, l(1065353216)
    r12i.x = r12i.x & 1065353216i;
    // 410: add r12.yz, -r11.zzyz, r11.yyzy
    let t229 = (-vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y))) + vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r12i.y = bitcast<i32>(t229.x);
    r12i.z = bitcast<i32>(t229.y);
    // 411: mad r12.xy, r12.x, r12.yzyy, r11.zyzz
    let t230 = vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * vec2<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec2<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.y));
    r12i.x = bitcast<i32>(t230.x);
    r12i.y = bitcast<i32>(t230.y);
    // 412: ge r12.w, r11.x, r12.x
    r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r11i.x) >= bitcast<f32>(r12i.x));
    // 413: and r12.w, r12.w, l(1065353216)
    r12i.w = r12i.w & 1065353216i;
    // 414: mov r12.z, r11.x
    r12i.z = r11i.x;
    // 415: add r13.xyz, -r12.xyzx, r12.zyxz
    let t231 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + vec3<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.y), bitcast<f32>(r12i.x));
    r13.x = t231.x;
    r13.y = t231.y;
    r13.z = t231.z;
    // 416: mad r12.xyz, r12.w, r13.xyzx, r12.xyzx
    let t232 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * r13.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t232.x);
    r12i.y = bitcast<i32>(t232.y);
    r12i.z = bitcast<i32>(t232.z);
    // 417: min r12.y, r12.y, r12.z
    let t233 = min(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.y = bitcast<i32>(t233);
    // 418: add r12.y, -r12.y, r12.x
    let t234 = (-bitcast<f32>(r12i.y)) + bitcast<f32>(r12i.x);
    r12i.y = bitcast<i32>(t234);
    // 419: add r12.x, r12.x, l(1.00000001e-10)
    let t235 = bitcast<f32>(r12i.x) + 1.0e-10;
    r12i.x = bitcast<i32>(t235);
    // 420: div r12.x, r12.y, r12.x
    let t236 = bitcast<f32>(r12i.y) / bitcast<f32>(r12i.x);
    r12i.x = bitcast<i32>(t236);
    // 421: mad r11.w, r11.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t237 = bitcast<f32>(r11i.w) * -0.3 + 0.3;
    r11i.w = bitcast<i32>(t237);
    // 422: max r1.w, r1.w, l(0.00000000e+00)
    let t238 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t238);
    // 423: max r11.w, r1.w, r11.w
    let t239 = max(bitcast<f32>(r1i.w), bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t239);
    // 424: mul r11.xyz, r11.w, r11.xyzx
    let t240 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t240.x);
    r11i.y = bitcast<i32>(t240.y);
    r11i.z = bitcast<i32>(t240.z);
    // 425: mad r11.w, r12.x, l(2.50000000e-01), l(1.00000000e+00)
    let t241 = bitcast<f32>(r12i.x) * 0.25 + 1.0;
    r11i.w = bitcast<i32>(t241);
    // 426: mul r11.xyz, r11.w, r11.xyzx
    let t242 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t242.x);
    r11i.y = bitcast<i32>(t242.y);
    r11i.z = bitcast<i32>(t242.z);
    // 427: log r12.yzw, r11.xxyz
    let t243 = log2(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r12i.y = bitcast<i32>(t243.x);
    r12i.z = bitcast<i32>(t243.y);
    r12i.w = bitcast<i32>(t243.z);
    // 428: mul r13.xyz, r12.yzwy, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t244 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13.x = t244.x;
    r13.y = t244.y;
    r13.z = t244.z;
    // 429: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t245 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t245.x;
    r13.y = t245.y;
    r13.z = t245.z;
    // 430: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t246 = min(r13.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r13.x = t246.x;
    r13.y = t246.y;
    r13.z = t246.z;
    // 431: mov_sat r11.xyz, r11.xyzx
    let t247 = saturate(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r11i.x = bitcast<i32>(t247.x);
    r11i.y = bitcast<i32>(t247.y);
    r11i.z = bitcast<i32>(t247.z);
    // 432: add r13.xyz, r13.xyzx, r11.xyzx
    let t248 = r13.xyz + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r13.x = t248.x;
    r13.y = t248.y;
    r13.z = t248.z;
    // 433: dp3 r11.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t249 = dot(r13.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t249);
    // 434: mad r6.w, r6.w, l(6.99999988e-01), l(3.00000012e-01)
    let t250 = bitcast<f32>(r6i.w) * 0.7 + 0.3;
    r6i.w = bitcast<i32>(t250);
    // 435: mad r11.w, r11.w, l(8.00000012e-01), l(2.00000003e-01)
    let t251 = bitcast<f32>(r11i.w) * 0.8 + 0.2;
    r11i.w = bitcast<i32>(t251);
    // 436: mul r6.w, r6.w, r11.w
    let t252 = bitcast<f32>(r6i.w) * bitcast<f32>(r11i.w);
    r6i.w = bitcast<i32>(t252);
    // 437: min r14.xy, r6.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t253 = min(vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), vec2<f32>(1.0, 10.0));
    r14.x = t253.x;
    r14.y = t253.y;
    // 438: sample_indexable(texture2d) r6.w, r10.w, t7.xzwy, s8
    let t254 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)), 0.0).y;
    r6i.w = bitcast<i32>(t254);
    // 439: mad_sat r6.w, r6.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t255 = saturate(bitcast<f32>(r6i.w) * 1.2 + -0.3);
    r6i.w = bitcast<i32>(t255);
    // 440: sample_indexable(texture2d) r10.z, r10.z, t7.xzyw, s8
    let t256 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)), 0.0).y;
    r10i.z = bitcast<i32>(t256);
    // 441: mov_sat r10.z, r10.z
    let t257 = saturate(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t257);
    // 442: add r10.w, -r14.x, l(1.00000000e+00)
    let t258 = (-r14.x) + 1.0;
    r10i.w = bitcast<i32>(t258);
    // 443: max r10.w, r7.w, r10.w
    let t259 = max(bitcast<f32>(r7i.w), bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t259);
    // 444: add r10.z, -r6.w, r10.z
    let t260 = (-bitcast<f32>(r6i.w)) + bitcast<f32>(r10i.z);
    r10i.z = bitcast<i32>(t260);
    // 445: mad r6.w, r10.w, r10.z, r6.w
    let t261 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.z) + bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t261);
    // 446: mul r6.xyz, r6.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t262 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) * vec3<f32>(1.0, -1.1, 1.0);
    r6i.x = bitcast<i32>(t262.x);
    r6i.y = bitcast<i32>(t262.y);
    r6.z = t262.z;
    // 447: dp3 r6.x, r6.xyzx, r1.xyzx
    let t263 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r6i.x = bitcast<i32>(t263);
    // 448: add r6.yz, r3.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t264 = r3.ww + vec2<f32>(0.5, 1.0);
    r6i.y = bitcast<i32>(t264.x);
    r6.z = t264.y;
    // 449: add_sat r6.y, r6.y, r6.y
    let t265 = saturate(bitcast<f32>(r6i.y) + bitcast<f32>(r6i.y));
    r6i.y = bitcast<i32>(t265);
    // 450: mad r0.w, v7.y, r0.w, l(1.00000000e+00)
    let t266 = v7.y * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t266);
    // 451: mul_sat r0.w, r0.w, l(5.00000000e-01)
    let t267 = saturate(bitcast<f32>(r0i.w) * 0.5);
    r0i.w = bitcast<i32>(t267);
    // 452: add r10.z, -r7.w, l(1.00000000e+00)
    let t268 = (-bitcast<f32>(r7i.w)) + 1.0;
    r10i.z = bitcast<i32>(t268);
    // 453: max r0.w, r0.w, r10.z
    let t269 = max(bitcast<f32>(r0i.w), bitcast<f32>(r10i.z));
    r0i.w = bitcast<i32>(t269);
    // 454: mul r0.w, r6.w, r0.w
    let t270 = bitcast<f32>(r6i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t270);
    // 455: add r6.x, r6.x, l(6.00000024e-01)
    let t271 = bitcast<f32>(r6i.x) + 0.6;
    r6i.x = bitcast<i32>(t271);
    // 456: mad_sat r6.x, r6.x, l(-4.16666651e+00), l(5.00000000e+00)
    let t272 = saturate(bitcast<f32>(r6i.x) * -4.1666665 + 5.0);
    r6i.x = bitcast<i32>(t272);
    // 457: mul r0.w, r0.w, r6.x
    let t273 = bitcast<f32>(r0i.w) * bitcast<f32>(r6i.x);
    r0i.w = bitcast<i32>(t273);
    // 458: mul r0.w, r6.y, r0.w
    let t274 = bitcast<f32>(r6i.y) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t274);
    // 459: mul r0.w, r0.w, r0.w
    let t275 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t275);
    // 460: mul r0.z, r0.z, r0.w
    let t276 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t276);
    // 461: mad r15.xyzw, r14.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r15 = r14.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 462: add r0.w, r14.y, l(-1.00000000e+00)
    let t277 = r14.y + -1.0;
    r0i.w = bitcast<i32>(t277);
    // 463: mul r0.w, r0.w, l(1.11111112e-01)
    let t278 = bitcast<f32>(r0i.w) * 0.11111111;
    r0i.w = bitcast<i32>(t278);
    // 464: max r0.w, r0.w, l(0.00000000e+00)
    let t279 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t279);
    // 465: add r6.xyw, -r15.xyxz, l(1.43553495e-01, 1.47746399e-01, 0.00000000e+00, 2.64319092e-01)
    let t280 = (-r15.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r6i.x = bitcast<i32>(t280.x);
    r6i.y = bitcast<i32>(t280.y);
    r6i.w = bitcast<i32>(t280.z);
    // 466: mad r6.xyw, r0.w, r6.xyxw, r15.xyxz
    let t281 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) + r15.xyz;
    r6i.x = bitcast<i32>(t281.x);
    r6i.y = bitcast<i32>(t281.y);
    r6i.w = bitcast<i32>(t281.z);
    // 467: add r6.xyw, r5.y, r6.xyxw
    let t282 = r5.yyy + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w));
    r6i.x = bitcast<i32>(t282.x);
    r6i.y = bitcast<i32>(t282.y);
    r6i.w = bitcast<i32>(t282.z);
    // 468: mad r14.yzw, v9.xxyz, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 2.50000000e-01), r2.xxyz
    let t283 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r2.xyz;
    r14.y = t283.x;
    r14.z = t283.y;
    r14.w = t283.z;
    // 469: dp3 r0.w, r14.yzwy, r14.yzwy
    let t284 = dot(r14.yzw, r14.yzw);
    r0i.w = bitcast<i32>(t284);
    // 470: max r0.w, r0.w, l(1.17549435e-38)
    let t285 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t285);
    // 471: rsq r0.w, r0.w
    let t286 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t286);
    // 472: mul r14.yzw, r0.w, r14.yyzw
    let t287 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r14.yzw;
    r14.y = t287.x;
    r14.z = t287.y;
    r14.w = t287.z;
    // 473: dp3 r0.w, r8.xyzx, r14.yzwy
    let t288 = dot(r8.xyz, r14.yzw);
    r0i.w = bitcast<i32>(t288);
    // 474: add r0.w, r0.w, l(3.00000000e+00)
    let t289 = bitcast<f32>(r0i.w) + 3.0;
    r0i.w = bitcast<i32>(t289);
    // 475: mul_sat r0.w, r0.w, l(2.50000000e-01)
    let t290 = saturate(bitcast<f32>(r0i.w) * 0.25);
    r0i.w = bitcast<i32>(t290);
    // 476: mad r14.yzw, r13.xxyz, r0.w, -r6.xxyw
    let t291 = r13.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)));
    r14.y = t291.x;
    r14.z = t291.y;
    r14.w = t291.z;
    // 477: mad r14.yzw, r14.x, r14.yyzw, r6.xxyw
    let t292 = r14.xxx * r14.yzw + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w));
    r14.y = t292.x;
    r14.z = t292.y;
    r14.w = t292.z;
    // 478: mad r0.w, r3.w, l(8.00000012e-01), r2.y
    let t293 = r3.w * 0.8 + r2.y;
    r0i.w = bitcast<i32>(t293);
    // 479: mad_sat r0.w, r0.w, l(5.00000000e-01), l(3.00000012e-01)
    let t294 = saturate(bitcast<f32>(r0i.w) * 0.5 + 0.3);
    r0i.w = bitcast<i32>(t294);
    // 480: mul r4.w, r4.w, cb4[15].x
    r4.w = r4.w * m.ext[15].x;
    // 481: sample_indexable(texture2d) r0.w, r0.w, t7.xywz, s8
    let t295 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)), 0.0).z;
    r0i.w = bitcast<i32>(t295);
    // 482: mul r0.w, r0.w, cb4[15].y
    let t296 = bitcast<f32>(r0i.w) * m.ext[15].y;
    r0i.w = bitcast<i32>(t296);
    // 483: max r0.w, r0.w, r4.w
    let t297 = max(bitcast<f32>(r0i.w), r4.w);
    r0i.w = bitcast<i32>(t297);
    // 484: max r0.w, r0.w, l(0.00000000e+00)
    let t298 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t298);
    // 485: add r4.w, r0.w, r10.x
    r4.w = bitcast<f32>(r0i.w) + bitcast<f32>(r10i.x);
    // 486: min r4.w, r4.w, l(1.00000000e+00)
    r4.w = min(r4.w, 1.0);
    // 487: mov_sat r15.xyz, r14.yzwy
    let t299 = saturate(r14.yzw);
    r15.x = t299.x;
    r15.y = t299.y;
    r15.z = t299.z;
    // 488: mad r16.xyz, r15.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t300 = r15.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r16.x = t300.x;
    r16.y = t300.y;
    r16.z = t300.z;
    // 489: dp3 r5.y, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.y = dot(r16.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 490: add r17.xyz, -r16.xyzx, r5.y
    let t301 = (-r16.xyz) + r5.yyy;
    r17.x = t301.x;
    r17.y = t301.y;
    r17.z = t301.z;
    // 491: mad r16.xyz, r17.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r16.xyzx
    let t302 = r17.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r16.xyz;
    r16.x = t302.x;
    r16.y = t302.y;
    r16.z = t302.z;
    // 492: mad r17.xyz, r15.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t303 = r15.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r17.x = t303.x;
    r17.y = t303.y;
    r17.z = t303.z;
    // 493: dp3 r5.y, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.y = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 494: add r18.xyz, -r17.xyzx, r5.y
    let t304 = (-r17.xyz) + r5.yyy;
    r18.x = t304.x;
    r18.y = t304.y;
    r18.z = t304.z;
    // 495: mad r17.xyz, r18.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r17.xyzx
    let t305 = r18.xyz * vec3<f32>(0.3, 0.3, 0.3) + r17.xyz;
    r17.x = t305.x;
    r17.y = t305.y;
    r17.z = t305.z;
    // 496: add r17.xyz, -r16.xyzx, r17.xyzx
    let t306 = (-r16.xyz) + r17.xyz;
    r17.x = t306.x;
    r17.y = t306.y;
    r17.z = t306.z;
    // 497: mad r16.xyz, r7.w, r17.xyzx, r16.xyzx
    let t307 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r17.xyz + r16.xyz;
    r16.x = t307.x;
    r16.y = t307.y;
    r16.z = t307.z;
    // 498: mul_sat r5.y, cb4[17].z, l(8.99999976e-01)
    r5.y = saturate(m.ext[17].z * 0.9);
    // 499: add r7.w, r5.y, l(5.00000000e-01)
    let t308 = r5.y + 0.5;
    r7i.w = bitcast<i32>(t308);
    // 500: min r7.w, r7.w, l(1.00000000e+00)
    let t309 = min(bitcast<f32>(r7i.w), 1.0);
    r7i.w = bitcast<i32>(t309);
    // 501: add r10.z, r1.w, l(-1.00000000e+00)
    let t310 = bitcast<f32>(r1i.w) + -1.0;
    r10i.z = bitcast<i32>(t310);
    // 502: add_sat r10.w, -r10.z, l(1.00000000e+00)
    let t311 = saturate((-bitcast<f32>(r10i.z)) + 1.0);
    r10i.w = bitcast<i32>(t311);
    // 503: and r11.w, v10.x, l(1065353216)
    r11i.w = select(0i, -1i, front) & 1065353216i;
    // 504: mul r0.z, r0.z, r11.w
    let t312 = bitcast<f32>(r0i.z) * bitcast<f32>(r11i.w);
    r0i.z = bitcast<i32>(t312);
    // 505: add r16.xyz, r9.xyzx, r16.xyzx
    let t313 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r16.xyz;
    r16.x = t313.x;
    r16.y = t313.y;
    r16.z = t313.z;
    // 506: mul r16.xyz, r0.z, r16.xyzx
    let t314 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r16.xyz;
    r16.x = t314.x;
    r16.y = t314.y;
    r16.z = t314.z;
    // 507: mul r16.xyz, r7.w, r16.xyzx
    let t315 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r16.xyz;
    r16.x = t315.x;
    r16.y = t315.y;
    r16.z = t315.z;
    // 508: add r17.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t316 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r17.x = t316.x;
    r17.y = t316.y;
    r17.z = t316.z;
    // 509: dp3 r0.z, r17.xyzx, r17.xyzx
    let t317 = dot(r17.xyz, r17.xyz);
    r0i.z = bitcast<i32>(t317);
    // 510: sqrt r0.z, r0.z
    let t318 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t318);
    // 511: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t319 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t319);
    // 512: max r0.z, r0.z, l(0.00000000e+00)
    let t320 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t320);
    // 513: mul r16.xyz, r0.z, r16.xyzx
    let t321 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r16.xyz;
    r16.x = t321.x;
    r16.y = t321.y;
    r16.z = t321.z;
    // 514: max r0.z, r10.w, r10.y
    let t322 = max(bitcast<f32>(r10i.w), bitcast<f32>(r10i.y));
    r0i.z = bitcast<i32>(t322);
    // 515: mul r16.xyz, r0.z, r16.xyzx
    let t323 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r16.xyz;
    r16.x = t323.x;
    r16.y = t323.y;
    r16.z = t323.z;
    // 516: mul_sat r16.xyz, r16.xyzx, cb0[7].xyzx
    let t324 = saturate(r16.xyz * ac_light_color().xyz);
    r16.x = t324.x;
    r16.y = t324.y;
    r16.z = t324.z;
    // 517: dp3 r7.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t325 = dot(r3.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t325);
    // 518: add r17.xyz, -r3.xyzx, r7.w
    let t326 = (-r3.xyz) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r17.x = t326.x;
    r17.y = t326.y;
    r17.z = t326.z;
    // 519: mad r17.xyz, r17.xyzx, l(-5.00000000e+00, -5.00000000e+00, -5.00000000e+00, 0.00000000e+00), r3.xyzx
    let t327 = r17.xyz * vec3<f32>(-5.0, -5.0, -5.0) + r3.xyz;
    r17.x = t327.x;
    r17.y = t327.y;
    r17.z = t327.z;
    // 520: mad r7.w, r7.w, l(-7.50000000e-01), l(7.50000000e-01)
    let t328 = bitcast<f32>(r7i.w) * -0.75 + 0.75;
    r7i.w = bitcast<i32>(t328);
    // 521: add_sat r17.xyz, r7.w, r17.xyzx
    let t329 = saturate(vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) + r17.xyz);
    r17.x = t329.x;
    r17.y = t329.y;
    r17.z = t329.z;
    // 522: mad r18.xy, r14.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t330 = r14.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r18.x = t330.x;
    r18.y = t330.y;
    // 523: add r3.w, r3.w, r15.w
    r3.w = r3.w + r15.w;
    // 524: add r7.w, -r18.x, l(1.00000000e+00)
    let t331 = (-r18.x) + 1.0;
    r7i.w = bitcast<i32>(t331);
    // 525: mul r3.w, r3.w, r7.w
    r3.w = r3.w * bitcast<f32>(r7i.w);
    // 526: add r7.w, r15.w, r15.w
    let t332 = r15.w + r15.w;
    r7i.w = bitcast<i32>(t332);
    // 527: div r3.w, r3.w, r7.w
    r3.w = r3.w / bitcast<f32>(r7i.w);
    // 528: add_sat r3.w, r3.w, r18.x
    r3.w = saturate(r3.w + r18.x);
    // 529: min r3.w, r14.x, r3.w
    r3.w = min(r14.x, r3.w);
    // 530: add r17.xyz, -r6.xywx, r17.xyzx
    let t333 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w))) + r17.xyz;
    r17.x = t333.x;
    r17.y = t333.y;
    r17.z = t333.z;
    // 531: mad r17.xyz, r3.w, r17.xyzx, r6.xywx
    let t334 = r3.www * r17.xyz + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w));
    r17.x = t334.x;
    r17.y = t334.y;
    r17.z = t334.z;
    // 532: dp2 r3.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r7.xzxx
    r3.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.z)));
    // 533: dp3 r7.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t335 = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t335);
    // 534: mul r10.w, r5.y, l(8.00000012e-01)
    let t336 = r5.y * 0.8;
    r10i.w = bitcast<i32>(t336);
    // 535: mad r3.w, r5.y, l(-6.00000024e-01), r3.w
    r3.w = r5.y * -0.6 + r3.w;
    // 536: add r3.w, r3.w, l(3.00000012e-01)
    r3.w = r3.w + 0.3;
    // 537: add r18.xzw, -r17.xxyz, r7.w
    let t337 = (-r17.xyz) + vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w));
    r18.x = t337.x;
    r18.z = t337.y;
    r18.w = t337.z;
    // 538: mad r17.xyz, r3.w, r18.xzwx, r17.xyzx
    let t338 = r3.www * r18.xzw + r17.xyz;
    r17.x = t338.x;
    r17.y = t338.y;
    r17.z = t338.z;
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
    let t339 = r2.y * r2.y;
    r2i.w = bitcast<i32>(t339);
    // 548: mad r2.w, r2.x, r2.x, -r2.w
    let t340 = r2.x * r2.x + (-bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t340);
    // 549: mad r18.xzw, cb2[31].xxyz, r2.w, r21.xxyz
    let t341 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + r21.xyz;
    r18.x = t341.x;
    r18.z = t341.y;
    r18.w = t341.z;
    // 550: add r18.xzw, r18.xxzw, r19.xxyz
    let t342 = r18.xzw + r19.xyz;
    r18.x = t342.x;
    r18.z = t342.y;
    r18.w = t342.z;
    // 551: max r18.xzw, r18.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t343 = max(r18.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r18.x = t343.x;
    r18.z = t343.y;
    r18.w = t343.z;
    // 552: dp3 r2.w, r18.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t344 = dot(r18.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t344);
    // 553: add r19.xyz, -r18.xzwx, r2.w
    let t345 = (-r18.xzw) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r19.x = t345.x;
    r19.y = t345.y;
    r19.z = t345.z;
    // 554: mad_sat r18.xzw, r19.xxyz, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r18.xxzw
    let t346 = saturate(r19.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r18.xzw);
    r18.x = t346.x;
    r18.z = t346.y;
    r18.w = t346.z;
    // 555: max r12.yzw, r12.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t347 = max(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r12i.y = bitcast<i32>(t347.x);
    r12i.z = bitcast<i32>(t347.y);
    r12i.w = bitcast<i32>(t347.z);
    // 556: min r12.yzw, r12.yyzw, l(0.00000000e+00, 9.90000000e+01, 9.90000000e+01, 9.90000000e+01)
    let t348 = min(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r12i.y = bitcast<i32>(t348.x);
    r12i.z = bitcast<i32>(t348.y);
    r12i.w = bitcast<i32>(t348.z);
    // 557: add r11.xyz, r11.xyzx, r12.yzwy
    let t349 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r11i.x = bitcast<i32>(t349.x);
    r11i.y = bitcast<i32>(t349.y);
    r11i.z = bitcast<i32>(t349.z);
    // 558: max r2.w, r11.y, r11.x
    let t350 = max(bitcast<f32>(r11i.y), bitcast<f32>(r11i.x));
    r2i.w = bitcast<i32>(t350);
    // 559: max r2.w, r11.z, r2.w
    let t351 = max(bitcast<f32>(r11i.z), bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t351);
    // 560: min r2.w, r2.w, l(2.09999990e+00)
    let t352 = min(bitcast<f32>(r2i.w), 2.1);
    r2i.w = bitcast<i32>(t352);
    // 561: add r2.w, r2.w, l(-1.00000000e+00)
    let t353 = bitcast<f32>(r2i.w) + -1.0;
    r2i.w = bitcast<i32>(t353);
    // 562: mad r2.w, r2.w, l(4.54545438e-01), l(5.00000000e-01)
    let t354 = bitcast<f32>(r2i.w) * 0.45454544 + 0.5;
    r2i.w = bitcast<i32>(t354);
    // 563: max r2.w, r2.w, l(5.00000000e-01)
    let t355 = max(bitcast<f32>(r2i.w), 0.5);
    r2i.w = bitcast<i32>(t355);
    // 564: add r11.xyz, r18.xzwx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t356 = r18.xzw + vec3<f32>(-1.0, -1.0, -1.0);
    r11i.x = bitcast<i32>(t356.x);
    r11i.y = bitcast<i32>(t356.y);
    r11i.z = bitcast<i32>(t356.z);
    // 565: mad r11.xyz, r2.w, r11.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t357 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r11i.x = bitcast<i32>(t357.x);
    r11i.y = bitcast<i32>(t357.y);
    r11i.z = bitcast<i32>(t357.z);
    // 566: mad r12.yzw, r11.xxyz, l(0.00000000e+00, 8.99999976e-01, 8.99999976e-01, 8.99999976e-01), l(0.00000000e+00, 1.00000001e-01, 1.00000001e-01, 1.00000001e-01)
    let t358 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(0.9, 0.9, 0.9) + vec3<f32>(0.1, 0.1, 0.1);
    r12i.y = bitcast<i32>(t358.x);
    r12i.z = bitcast<i32>(t358.y);
    r12i.w = bitcast<i32>(t358.z);
    // 567: mul r18.xzw, r1.w, r7.xxyz
    let t359 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r18.x = t359.x;
    r18.z = t359.y;
    r18.w = t359.z;
    // 568: max r2.w, r18.z, r18.x
    let t360 = max(r18.z, r18.x);
    r2i.w = bitcast<i32>(t360);
    // 569: max r2.w, r18.w, r2.w
    let t361 = max(r18.w, bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t361);
    // 570: mul r2.w, r1.w, r2.w
    let t362 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t362);
    // 571: max r2.w, r2.w, l(0.00000000e+00)
    let t363 = max(bitcast<f32>(r2i.w), 0.0);
    r2i.w = bitcast<i32>(t363);
    // 572: min r2.w, r2.w, l(2.00000000e+00)
    let t364 = min(bitcast<f32>(r2i.w), 2.0);
    r2i.w = bitcast<i32>(t364);
    // 573: mad r17.xyz, r17.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t365 = r17.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r17.x = t365.x;
    r17.y = t365.y;
    r17.z = t365.z;
    // 574: add r2.w, r2.w, l(-1.00000000e+00)
    let t366 = bitcast<f32>(r2i.w) + -1.0;
    r2i.w = bitcast<i32>(t366);
    // 575: mad r2.w, r2.w, l(2.50000000e-01), l(5.00000000e-01)
    let t367 = bitcast<f32>(r2i.w) * 0.25 + 0.5;
    r2i.w = bitcast<i32>(t367);
    // 576: add r18.xzw, r12.yyzw, -r17.xxyz
    let t368 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + (-r17.xyz);
    r18.x = t368.x;
    r18.z = t368.y;
    r18.w = t368.z;
    // 577: mad r17.xyz, r2.w, r18.xzwx, r17.xyzx
    let t369 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r18.xzw + r17.xyz;
    r17.x = t369.x;
    r17.y = t369.y;
    r17.z = t369.z;
    // 578: mad r11.xyz, r11.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t370 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r11i.x = bitcast<i32>(t370.x);
    r11i.y = bitcast<i32>(t370.y);
    r11i.z = bitcast<i32>(t370.z);
    // 579: dp3 r2.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t371 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t371);
    // 580: add r18.xzw, -r11.xxyz, r2.w
    let t372 = (-vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z))) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r18.x = t372.x;
    r18.z = t372.y;
    r18.w = t372.z;
    // 581: mad r11.xyz, r18.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r11.xyzx
    let t373 = r18.xzw * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t373.x);
    r11i.y = bitcast<i32>(t373.y);
    r11i.z = bitcast<i32>(t373.z);
    // 582: min r11.xyz, r11.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t374 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(1.0, 1.0, 1.0));
    r11i.x = bitcast<i32>(t374.x);
    r11i.y = bitcast<i32>(t374.y);
    r11i.z = bitcast<i32>(t374.z);
    // 583: mul r2.w, r14.x, r4.w
    let t375 = r14.x * r4.w;
    r2i.w = bitcast<i32>(t375);
    // 584: mul r2.w, r5.y, r2.w
    let t376 = r5.y * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t376);
    // 585: mul r3.w, r2.w, l(7.50000000e-01)
    r3.w = bitcast<f32>(r2i.w) * 0.75;
    // 586: mad r2.w, -r2.w, l(7.50000000e-01), l(1.00000000e+00)
    let t377 = (-bitcast<f32>(r2i.w)) * 0.75 + 1.0;
    r2i.w = bitcast<i32>(t377);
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
    let t378 = (-r17.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r18.x = t378.x;
    r18.z = t378.y;
    r18.w = t378.z;
    // 594: mad r17.xyz, r4.w, r18.xzwx, r17.xyzx
    let t379 = r4.www * r18.xzw + r17.xyz;
    r17.x = t379.x;
    r17.y = t379.y;
    r17.z = t379.z;
    // 595: add r14.yzw, r14.yyzw, -r15.xxyz
    let t380 = r14.yzw + (-r15.xyz);
    r14.y = t380.x;
    r14.z = t380.y;
    r14.w = t380.z;
    // 596: mad r14.yzw, r10.y, r14.yyzw, r15.xxyz
    let t381 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.y), bitcast<f32>(r10i.y)) * r14.yzw + r15.xyz;
    r14.y = t381.x;
    r14.z = t381.y;
    r14.w = t381.z;
    // 597: max r4.w, r13.y, r13.x
    r4.w = max(r13.y, r13.x);
    // 598: max r4.w, r13.z, r4.w
    r4.w = max(r13.z, r4.w);
    // 599: min r10.yw, r4.w, l(0.00000000e+00, 1.00000000e+01, 0.00000000e+00, 7.00000000e+00)
    let t382 = min(r4.ww, vec2<f32>(10.0, 7.0));
    r10i.y = bitcast<i32>(t382.x);
    r10i.w = bitcast<i32>(t382.y);
    // 600: mad r13.xyz, r12.yzwy, r18.y, r14.yzwy
    let t383 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * r18.yyy + r14.yzw;
    r13.x = t383.x;
    r13.y = t383.y;
    r13.z = t383.z;
    // 601: dp3 r4.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.w = dot(r13.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 602: add r7.w, r10.y, l(-1.00000000e+00)
    let t384 = bitcast<f32>(r10i.y) + -1.0;
    r7i.w = bitcast<i32>(t384);
    // 603: add r14.yzw, -r13.xxyz, r4.w
    let t385 = (-r13.xyz) + r4.www;
    r14.y = t385.x;
    r14.z = t385.y;
    r14.w = t385.z;
    // 604: mad r14.yzw, -r7.w, r14.yyzw, r13.xxyz
    let t386 = (-vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w))) * r14.yzw + r13.xyz;
    r14.y = t386.x;
    r14.z = t386.y;
    r14.w = t386.z;
    // 605: min r1.w, r1.w, l(1.00000000e+00)
    let t387 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t387);
    // 606: dp3 r4.w, r15.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.w = dot(r15.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 607: add r18.xyz, -r15.xyzx, r4.w
    let t388 = (-r15.xyz) + r4.www;
    r18.x = t388.x;
    r18.y = t388.y;
    r18.z = t388.z;
    // 608: mad r18.xyz, r1.w, r18.xyzx, r15.xyzx
    let t389 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.xyz + r15.xyz;
    r18.x = t389.x;
    r18.y = t389.y;
    r18.z = t389.z;
    // 609: mov_sat r12.x, r12.x
    let t390 = saturate(bitcast<f32>(r12i.x));
    r12i.x = bitcast<i32>(t390);
    // 610: dp2 r1.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r7.xzxx
    let t391 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.z)));
    r1i.w = bitcast<i32>(t391);
    // 611: add r4.w, r10.w, r12.x
    r4.w = bitcast<f32>(r10i.w) + bitcast<f32>(r12i.x);
    // 612: add r1.w, r1.w, r4.w
    let t392 = bitcast<f32>(r1i.w) + r4.w;
    r1i.w = bitcast<i32>(t392);
    // 613: add r1.w, r1.w, l(-8.00000012e-01)
    let t393 = bitcast<f32>(r1i.w) + -0.8;
    r1i.w = bitcast<i32>(t393);
    // 614: mad r1.w, r1.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t394 = bitcast<f32>(r1i.w) * -0.16129033 + 1.0;
    r1i.w = bitcast<i32>(t394);
    // 615: max r1.w, r1.w, l(3.30000013e-01)
    let t395 = max(bitcast<f32>(r1i.w), 0.33);
    r1i.w = bitcast<i32>(t395);
    // 616: min r1.w, r1.w, l(1.00000000e+00)
    let t396 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t396);
    // 617: dp3 r4.w, r7.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r4.w = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.8, 1.0, 0.6));
    // 618: add r7.xyz, r12.yzwy, r18.xyzx
    let t397 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + r18.xyz;
    r7i.x = bitcast<i32>(t397.x);
    r7i.y = bitcast<i32>(t397.y);
    r7i.z = bitcast<i32>(t397.z);
    // 619: mul_sat r7.xyz, r1.w, r7.xyzx
    let t398 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r7i.x = bitcast<i32>(t398.x);
    r7i.y = bitcast<i32>(t398.y);
    r7i.z = bitcast<i32>(t398.z);
    // 620: mul r1.w, r14.x, r12.x
    let t399 = r14.x * bitcast<f32>(r12i.x);
    r1i.w = bitcast<i32>(t399);
    // 621: mul_sat r1.w, r4.w, r1.w
    let t400 = saturate(r4.w * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t400);
    // 622: add r6.xyw, r6.xyxw, -r7.xyxz
    let t401 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r6i.x = bitcast<i32>(t401.x);
    r6i.y = bitcast<i32>(t401.y);
    r6i.w = bitcast<i32>(t401.z);
    // 623: mad r7.xyw, r1.w, r6.ywyx, r7.yzyx
    let t402 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.w), bitcast<f32>(r6i.x)) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.x));
    r7i.x = bitcast<i32>(t402.x);
    r7i.y = bitcast<i32>(t402.y);
    r7i.w = bitcast<i32>(t402.z);
    // 624: ge r1.w, r7.x, r7.y
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r7i.x) >= bitcast<f32>(r7i.y));
    // 625: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 626: mov r12.xy, r7.yxyy
    let t403 = r7i.yx;
    r12i.x = t403.x;
    r12i.y = t403.y;
    // 627: mov r12.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t404 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r12i.z = t404.x;
    r12i.w = t404.y;
    // 628: add r18.xy, r7.xyxx, -r12.xyxx
    let t405 = vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)) + (-vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y)));
    r18.x = t405.x;
    r18.y = t405.y;
    // 629: mov r18.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t406 = vec2<f32>(1.0, -1.0);
    r18.z = t406.x;
    r18.w = t406.y;
    // 630: mad r12.xyzw, r1.w, r18.xyzw, r12.xyzw
    let t407 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.xyzw + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t407.x);
    r12i.y = bitcast<i32>(t407.y);
    r12i.z = bitcast<i32>(t407.z);
    r12i.w = bitcast<i32>(t407.w);
    // 631: ge r1.w, r7.w, r12.x
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r7i.w) >= bitcast<f32>(r12i.x));
    // 632: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 633: mov r7.xyz, r12.xywx
    let t408 = r12i.xyw;
    r7i.x = t408.x;
    r7i.y = t408.y;
    r7i.z = t408.z;
    // 634: mov r12.xyw, r7.wywx
    let t409 = r7i.wyx;
    r12i.x = t409.x;
    r12i.y = t409.y;
    r12i.w = t409.z;
    // 635: add r12.xyzw, -r7.xyzw, r12.xyzw
    let t410 = (-vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.w))) + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.x = bitcast<i32>(t410.x);
    r12i.y = bitcast<i32>(t410.y);
    r12i.z = bitcast<i32>(t410.z);
    r12i.w = bitcast<i32>(t410.w);
    // 636: mad r7.xyzw, r1.w, r12.xyzw, r7.xyzw
    let t411 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.w));
    r7i.x = bitcast<i32>(t411.x);
    r7i.y = bitcast<i32>(t411.y);
    r7i.z = bitcast<i32>(t411.z);
    r7i.w = bitcast<i32>(t411.w);
    // 637: min r1.w, r7.y, r7.w
    let t412 = min(bitcast<f32>(r7i.y), bitcast<f32>(r7i.w));
    r1i.w = bitcast<i32>(t412);
    // 638: add r1.w, -r1.w, r7.x
    let t413 = (-bitcast<f32>(r1i.w)) + bitcast<f32>(r7i.x);
    r1i.w = bitcast<i32>(t413);
    // 639: add r4.w, -r7.y, r7.w
    r4.w = (-bitcast<f32>(r7i.y)) + bitcast<f32>(r7i.w);
    // 640: mad r6.x, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t414 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r6i.x = bitcast<i32>(t414);
    // 641: div r4.w, r4.w, r6.x
    r4.w = r4.w / bitcast<f32>(r6i.x);
    // 642: add r4.w, r4.w, r7.z
    r4.w = r4.w + bitcast<f32>(r7i.z);
    // 643: add r6.x, r7.x, l(1.00000001e-10)
    let t415 = bitcast<f32>(r7i.x) + 1.0e-10;
    r6i.x = bitcast<i32>(t415);
    // 644: div r1.w, r1.w, r6.x
    let t416 = bitcast<f32>(r1i.w) / bitcast<f32>(r6i.x);
    r1i.w = bitcast<i32>(t416);
    // 645: ge r6.x, r13.y, r13.z
    r6i.x = select(i32(0i), i32(-1i), r13.y >= r13.z);
    // 646: and r6.x, r6.x, l(1065353216)
    r6i.x = r6i.x & 1065353216i;
    // 647: add r6.y, -r13.z, r13.y
    let t417 = (-r13.z) + r13.y;
    r6i.y = bitcast<i32>(t417);
    // 648: mad r6.x, r6.x, r6.y, r13.z
    let t418 = bitcast<f32>(r6i.x) * bitcast<f32>(r6i.y) + r13.z;
    r6i.x = bitcast<i32>(t418);
    // 649: ge r6.y, r13.x, r6.x
    r6i.y = select(i32(0i), i32(-1i), r13.x >= bitcast<f32>(r6i.x));
    // 650: and r6.y, r6.y, l(1065353216)
    r6i.y = r6i.y & 1065353216i;
    // 651: add r6.w, -r6.x, r13.x
    let t419 = (-bitcast<f32>(r6i.x)) + r13.x;
    r6i.w = bitcast<i32>(t419);
    // 652: mad r6.x, r6.y, r6.w, r6.x
    let t420 = bitcast<f32>(r6i.y) * bitcast<f32>(r6i.w) + bitcast<f32>(r6i.x);
    r6i.x = bitcast<i32>(t420);
    // 653: min r6.x, r7.x, r6.x
    let t421 = min(bitcast<f32>(r7i.x), bitcast<f32>(r6i.x));
    r6i.x = bitcast<i32>(t421);
    // 654: add r7.xyz, |r4.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t422 = abs(r4.www) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r7i.x = bitcast<i32>(t422.x);
    r7i.y = bitcast<i32>(t422.y);
    r7i.z = bitcast<i32>(t422.z);
    // 655: frc r7.xyz, r7.xyzx
    let t423 = fract(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r7i.x = bitcast<i32>(t423.x);
    r7i.y = bitcast<i32>(t423.y);
    r7i.z = bitcast<i32>(t423.z);
    // 656: mad r7.xyz, r7.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t424 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r7i.x = bitcast<i32>(t424.x);
    r7i.y = bitcast<i32>(t424.y);
    r7i.z = bitcast<i32>(t424.z);
    // 657: add_sat r7.xyz, |r7.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t425 = saturate(abs(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r7i.x = bitcast<i32>(t425.x);
    r7i.y = bitcast<i32>(t425.y);
    r7i.z = bitcast<i32>(t425.z);
    // 658: add r7.xyz, r7.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t426 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r7i.x = bitcast<i32>(t426.x);
    r7i.y = bitcast<i32>(t426.y);
    r7i.z = bitcast<i32>(t426.z);
    // 659: mad r7.xyz, r1.w, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t427 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t427.x);
    r7i.y = bitcast<i32>(t427.y);
    r7i.z = bitcast<i32>(t427.z);
    // 660: min r0.w, r0.w, l(1.00000000e+00)
    let t428 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t428);
    // 661: mul r1.w, r10.z, l(5.00000000e-01)
    let t429 = bitcast<f32>(r10i.z) * 0.5;
    r1i.w = bitcast<i32>(t429);
    // 662: max r1.w, r1.w, l(0.00000000e+00)
    let t430 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t430);
    // 663: min r1.w, r1.w, l(5.00000000e-01)
    let t431 = min(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t431);
    // 664: mad_sat r4.w, r6.z, l(-5.00000000e-01), l(1.00000000e+00)
    r4.w = saturate(r6.z * -0.5 + 1.0);
    // 665: add r0.w, r0.w, -r4.w
    let t432 = bitcast<f32>(r0i.w) + (-r4.w);
    r0i.w = bitcast<i32>(t432);
    // 666: mad_sat r0.w, r1.w, r0.w, r4.w
    let t433 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w) + r4.w);
    r0i.w = bitcast<i32>(t433);
    // 667: mov_sat r10.z, r10.z
    let t434 = saturate(bitcast<f32>(r10i.z));
    r10i.z = bitcast<i32>(t434);
    // 668: mul r1.w, r10.z, r10.x
    let t435 = bitcast<f32>(r10i.z) * bitcast<f32>(r10i.x);
    r1i.w = bitcast<i32>(t435);
    // 669: max r0.w, r0.w, r1.w
    let t436 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.w));
    r0i.w = bitcast<i32>(t436);
    // 670: mad r6.xyz, r6.x, r7.xyzx, -r14.yzwy
    let t437 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + (-r14.yzw);
    r6i.x = bitcast<i32>(t437.x);
    r6i.y = bitcast<i32>(t437.y);
    r6.z = t437.z;
    // 671: mad r6.xyz, r0.w, r6.xyzx, r14.yzwy
    let t438 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + r14.yzw;
    r6i.x = bitcast<i32>(t438.x);
    r6i.y = bitcast<i32>(t438.y);
    r6.z = t438.z;
    // 672: mad r0.w, r9.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t439 = bitcast<f32>(r9i.w) * -0.5 + 1.0;
    r0i.w = bitcast<i32>(t439);
    // 673: add_sat r1.w, r8.w, l(2.00000003e-01)
    let t440 = saturate(bitcast<f32>(r8i.w) + 0.2);
    r1i.w = bitcast<i32>(t440);
    // 674: add r1.w, r0.w, r1.w
    let t441 = bitcast<f32>(r0i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t441);
    // 675: mul r1.w, r1.w, l(-4.00000006e-01)
    let t442 = bitcast<f32>(r1i.w) * -0.4;
    r1i.w = bitcast<i32>(t442);
    // 676: add r0.w, r0.w, r0.w
    let t443 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t443);
    // 677: div r0.w, r1.w, r0.w
    let t444 = bitcast<f32>(r1i.w) / bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t444);
    // 678: add_sat r0.w, r0.w, l(4.00000006e-01)
    let t445 = saturate(bitcast<f32>(r0i.w) + 0.4);
    r0i.w = bitcast<i32>(t445);
    // 679: mul r0.w, r5.z, r0.w
    let t446 = r5.z * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t446);
    // 680: mul r0.w, r11.w, r0.w
    let t447 = bitcast<f32>(r11i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t447);
    // 681: mul r0.w, r5.y, r0.w
    let t448 = r5.y * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t448);
    // 682: mul r1.w, r0.z, r0.w
    let t449 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t449);
    // 683: mad r7.xyz, r11.xyzx, r3.w, r2.w
    let t450 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * r3.www + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r7i.x = bitcast<i32>(t450.x);
    r7i.y = bitcast<i32>(t450.y);
    r7i.z = bitcast<i32>(t450.z);
    // 684: mul r7.xyz, r17.xyzx, r7.xyzx
    let t451 = r17.xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t451.x);
    r7i.y = bitcast<i32>(t451.y);
    r7i.z = bitcast<i32>(t451.z);
    // 685: mad r6.xyz, r7.xyzx, r6.xyzx, r9.xyzx
    let t452 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r6i.x = bitcast<i32>(t452.x);
    r6i.y = bitcast<i32>(t452.y);
    r6.z = t452.z;
    // 686: lt r2.w, l(5.00000000e-01), r1.w
    r2i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r1i.w));
    // 687: mad r0.z, r0.w, r0.z, l(-5.00000000e-01)
    let t453 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + -0.5;
    r0i.z = bitcast<i32>(t453);
    // 688: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t454 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t454);
    // 689: add r7.xyz, -r15.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t455 = (-r15.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t455.x);
    r7i.y = bitcast<i32>(t455.y);
    r7i.z = bitcast<i32>(t455.z);
    // 690: mad r7.xyz, -r0.z, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t456 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t456.x);
    r7i.y = bitcast<i32>(t456.y);
    r7i.z = bitcast<i32>(t456.z);
    // 691: add r0.z, r1.w, r1.w
    let t457 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r0i.z = bitcast<i32>(t457);
    // 692: mul r9.xyz, r15.xyzx, r0.z
    let t458 = r15.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r9i.x = bitcast<i32>(t458.x);
    r9i.y = bitcast<i32>(t458.y);
    r9i.z = bitcast<i32>(t458.z);
    // 693: movc_sat r7.xyz, r2.w, r7.xyzx, r9.xyzx
    let t459 = saturate(select(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), (r2i.www != vec3<i32>(0i))));
    r7i.x = bitcast<i32>(t459.x);
    r7i.y = bitcast<i32>(t459.y);
    r7i.z = bitcast<i32>(t459.z);
    // 694: mad r4.xyz, r4.xyzx, r6.xyzx, r7.xyzx
    let t460 = r4.xyz * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r4.x = t460.x;
    r4.y = t460.y;
    r4.z = t460.z;
    // 695: add r4.xyz, r4.xyzx, r16.xyzx
    let t461 = r4.xyz + r16.xyz;
    r4.x = t461.x;
    r4.y = t461.y;
    r4.z = t461.z;
    // 696: min r0.z, r5.w, l(1.00000000e+00)
    let t462 = min(bitcast<f32>(r5i.w), 1.0);
    r0i.z = bitcast<i32>(t462);
    // 697: max r0.z, r0.z, l(9.80000019e-01)
    let t463 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t463);
    // 698: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t464 = max(r4.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r4.x = t464.x;
    r4.y = t464.y;
    r4.z = t464.z;
    // 699: min r4.xyz, r0.z, r4.xyzx
    let t465 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), r4.xyz);
    r4.x = t465.x;
    r4.y = t465.y;
    r4.z = t465.z;
    // 700: mad r5.yzw, r2.xxyz, l(0.00000000e+00, 2.58205593e-01, 2.58205593e-01, 2.58205593e-01), r8.xxyz
    let t466 = r2.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r8.xyz;
    r5.y = t466.x;
    r5.z = t466.y;
    r5i.w = bitcast<i32>(t466.z);
    // 701: dp3 r0.z, r5.yzwy, r5.yzwy
    let t467 = dot(vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w)), vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w)));
    r0i.z = bitcast<i32>(t467);
    // 702: max r0.z, r0.z, l(1.17549435e-38)
    let t468 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t468);
    // 703: rsq r0.z, r0.z
    let t469 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t469);
    // 704: mul r5.yzw, r0.z, r5.yyzw
    let t470 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w));
    r5.y = t470.x;
    r5.z = t470.y;
    r5i.w = bitcast<i32>(t470.z);
    // 705: dp3 r0.z, -r5.yzwy, r1.xyzx
    let t471 = dot((-vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w))), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t471);
    // 706: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t472 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t472);
    // 707: add r5.yzw, r0.w, -cb0[7].xxyz
    let t473 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r5.y = t473.x;
    r5.z = t473.y;
    r5i.w = bitcast<i32>(t473.z);
    // 708: mad_sat r5.yzw, r5.yyzw, l(0.00000000e+00, -5.00000000e-01, -5.00000000e-01, -5.00000000e-01), cb0[7].xxyz
    let t474 = saturate(vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r5.y = t474.x;
    r5.z = t474.y;
    r5i.w = bitcast<i32>(t474.z);
    // 709: mad r3.xyz, r3.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t475 = r3.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r3.x = t475.x;
    r3.y = t475.y;
    r3.z = t475.z;
    // 710: dp3 r0.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t476 = dot(r3.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t476);
    // 711: add r6.xyz, -r3.xyzx, r0.w
    let t477 = (-r3.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r6i.x = bitcast<i32>(t477.x);
    r6i.y = bitcast<i32>(t477.y);
    r6.z = t477.z;
    // 712: add_sat r3.xyz, r3.xyzx, -r6.xyzx
    let t478 = saturate(r3.xyz + (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z)));
    r3.x = t478.x;
    r3.y = t478.y;
    r3.z = t478.z;
    // 713: dp3 r0.w, v9.xyzx, r1.xyzx
    let t479 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t479);
    // 714: dp3 r1.x, r2.xyzx, r1.xyzx
    let t480 = dot(r2.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t480);
    // 715: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t481 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t481);
    // 716: mul r0.z, r0.z, cb4[16].y
    let t482 = bitcast<f32>(r0i.z) * m.ext[16].y;
    r0i.z = bitcast<i32>(t482);
    // 717: mul r1.yzw, r5.yyzw, r0.z
    let t483 = vec3<f32>(r5.y, r5.z, bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r1i.y = bitcast<i32>(t483.x);
    r1i.z = bitcast<i32>(t483.y);
    r1i.w = bitcast<i32>(t483.z);
    // 718: mul r1.yzw, r3.xxyz, r1.yyzw
    let t484 = r3.xyz * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t484.x);
    r1i.z = bitcast<i32>(t484.y);
    r1i.w = bitcast<i32>(t484.z);
    // 719: max r0.z, r0.w, r1.x
    let t485 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t485);
    // 720: add r0.z, r0.z, l(5.00000000e-01)
    let t486 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t486);
    // 721: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t487 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t487);
    // 722: mul r0.z, r0.z, r5.x
    let t488 = bitcast<f32>(r0i.z) * r5.x;
    r0i.z = bitcast<i32>(t488);
    // 723: mad r1.xyz, r1.yzwy, r0.z, r4.xyzx
    let t489 = vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r4.xyz;
    r1i.x = bitcast<i32>(t489.x);
    r1i.y = bitcast<i32>(t489.y);
    r1i.z = bitcast<i32>(t489.z);
    // 724: mad r0.zw, v5.xxxy, cb4[5].xxxy, cb4[5].zzzw
    let t490 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r0i.z = bitcast<i32>(t490.x);
    r0i.w = bitcast<i32>(t490.y);
    // 725: sample_indexable(texture2d) r0.z, r0.zwzz, t8.yzxw, s9
    let t491 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).x;
    r0i.z = bitcast<i32>(t491);
    // 726: mul r2.xy, cb4[16].xzxx, l(1.00001001e+00, 9.99999905e+00, 0.00000000e+00, 0.00000000e+00)
    let t492 = m.ext[16].xz * vec2<f32>(1.00001, 9.999999);
    r2.x = t492.x;
    r2.y = t492.y;
    // 727: min r0.z, r0.z, r2.y
    let t493 = min(bitcast<f32>(r0i.z), r2.y);
    r0i.z = bitcast<i32>(t493);
    // 728: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[17].w
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[17].w);
    // 729: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 730: min r0.z, r0.w, r0.z
    let t494 = min(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t494);
    // 731: mad r2.yzw, r1.xxyz, cb4[1].xxyz, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t495 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * m.ext[1].xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r2.y = t495.x;
    r2.z = t495.y;
    r2i.w = bitcast<i32>(t495.z);
    // 732: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t496 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r2.y, r2.z, bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2.y = t496.x;
    r2.z = t496.y;
    r2i.w = bitcast<i32>(t496.z);
    // 733: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t497 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t497.x);
    r0i.z = bitcast<i32>(t497.y);
    // 734: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 735: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t498 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t498);
    // 736: movc r0.y, r0.w, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r0i.w != i32(0i)));
    // 737: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t499 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t499.x);
    r0i.y = bitcast<i32>(t499.y);
    // 738: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 739: frc r0.x, |r0.x|
    let t500 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t500);
    // 740: movc r0.x, r0.z, r0.x, -r0.x
    let t501 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t501);
    // 741: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 742: frc r0.y, |r0.y|
    let t502 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t502);
    // 743: movc r0.y, r0.z, r0.y, -r0.y
    let t503 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t503);
    // 744: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t504 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t504.x);
    r0i.y = bitcast<i32>(t504.y);
    // 745: ftoi r0.xy, r0.xyxx
    let t505 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t505.x;
    r0i.y = t505.y;
    // 746: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 747: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 748: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t506 = 0.0625 * ac_nail_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t506);
    // 749: mov_sat r2.x, r2.x
    r2.x = saturate(r2.x);
    // 750: ge r0.x, r2.x, r0.x
    r0i.x = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r0i.x));
    // 751: and o0.w, r0.x, l(1065353216)
    let t507 = bitcast<f32>(r0i.x & 1065353216i);
    o0.w = t507;
    // 752: mul o0.xyz, r1.xyzx, r2.yzwy
    let t508 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(r2.y, r2.z, bitcast<f32>(r2i.w));
    o0.x = t508.x;
    o0.y = t508.y;
    o0.z = t508.z;
    // 753: discard_z r0.x
    if (r0i.x == 0i) { discard; }
    // 754: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_nail(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sd = m.ext[14];
    let w = (1.0 - ac_sample_level(over4_tex, 8u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0), 0.0).b) * m.ext[16].z * 0.014;
    return v.pos + v.normal * w * reach;
}

// AC/nail, the line pass, pixel program.
const ac_nail_line_icb = array<vec4<f32>, 16>(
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
fn ac_nail_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.world, 1.0);
    let v3 = AC_SHADOW_COORD;
    let v5 = vec4<f32>(i.uv0, ac_view_depth(i), 0.0);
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
    // 56: mad r0.xy, v5.xyxx, cb3[13].xyxx, cb3[13].zwzz
    let t1 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    // 57: sample_indexable(texture2d) r0.xyz, r0.xyxx, t0.xywz, s3
    let t2 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r0i.x = bitcast<i32>(t2.x);
    r0i.y = bitcast<i32>(t2.y);
    r0i.z = bitcast<i32>(t2.z);
    // 58: mul r0.x, r0.x, r0.z
    let t3 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t3);
    // 59: mad r0.xy, r0.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t4 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    // 60: dp2 r0.z, r0.xyxx, r0.xyxx
    let t5 = dot(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.z = bitcast<i32>(t5);
    // 61: mul r1.xy, r0.xyxx, cb3[17].y
    let t6 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * m.ext[17].yy;
    r1.x = t6.x;
    r1.y = t6.y;
    // 62: min r0.x, r0.z, l(1.00000000e+00)
    let t7 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.x = bitcast<i32>(t7);
    // 63: add r0.x, -r0.x, l(1.00000000e+00)
    let t8 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t8);
    // 64: sqrt r0.x, r0.x
    let t9 = sqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t9);
    // 65: max r0.x, r0.x, l(1.00000002e-16)
    let t10 = max(bitcast<f32>(r0i.x), 1.0e-16);
    r0i.x = bitcast<i32>(t10);
    // 66: add r0.x, r0.x, l(-1.00000000e+00)
    let t11 = bitcast<f32>(r0i.x) + -1.0;
    r0i.x = bitcast<i32>(t11);
    // 67: mov_sat r0.y, cb3[17].y
    let t12 = saturate(m.ext[17].y);
    r0i.y = bitcast<i32>(t12);
    // 68: mad r1.z, r0.y, r0.x, l(1.00000000e+00)
    r1.z = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x) + 1.0;
    // 69: mov r0.x, v6.x
    r0i.x = bitcast<i32>(v6.x);
    // 70: mov r0.y, v8.x
    r0i.y = bitcast<i32>(v8.x);
    // 71: mov r0.z, v7.x
    r0i.z = bitcast<i32>(v7.x);
    // 72: dp3 r0.x, r0.xyzx, r1.xyzx
    let t13 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), r1.xyz);
    r0i.x = bitcast<i32>(t13);
    // 73: mov r2.x, v6.y
    r2i.x = bitcast<i32>(v6.y);
    // 74: mov r2.y, v8.y
    r2.y = v8.y;
    // 75: mov r2.z, v7.y
    r2.z = v7.y;
    // 76: dp3 r0.y, r2.xyzx, r1.xyzx
    let t14 = dot(vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z), r1.xyz);
    r0i.y = bitcast<i32>(t14);
    // 77: mov r2.x, v6.z
    r2i.x = bitcast<i32>(v6.z);
    // 78: mov r2.y, v8.z
    r2.y = v8.z;
    // 79: mov r2.z, v7.z
    r2.z = v7.z;
    // 80: dp3 r0.z, r2.xyzx, r1.xyzx
    let t15 = dot(vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z), r1.xyz);
    r0i.z = bitcast<i32>(t15);
    // 81: dp3 r0.w, r0.xyzx, r0.xyzx
    let t16 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.w = bitcast<i32>(t16);
    // 82: rsq r0.w, r0.w
    let t17 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t17);
    // 83: mul r0.xyz, r0.w, r0.xyzx
    let t18 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t18.x);
    r0i.y = bitcast<i32>(t18.y);
    r0i.z = bitcast<i32>(t18.z);
    // 84: mul r1.x, r0.y, r0.y
    r1.x = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.y);
    // 85: mad r1.x, r0.x, r0.x, -r1.x
    r1.x = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.x) + (-r1.x);
    // 86: mul r2.xyzw, r0.yzzx, r0.xyzz
    let t19 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.x)) * vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r2i.x = bitcast<i32>(t19.x);
    r2.y = t19.y;
    r2.z = t19.z;
    r2.w = t19.w;
    // 87: dp4 r3.x, cb1[28].xyzw, r2.xyzw
    r3.x = dot(ac_sh(3).xyzw, vec4<f32>(bitcast<f32>(r2i.x), r2.y, r2.z, r2.w));
    // 88: dp4 r3.y, cb1[29].xyzw, r2.xyzw
    r3.y = dot(ac_sh(4).xyzw, vec4<f32>(bitcast<f32>(r2i.x), r2.y, r2.z, r2.w));
    // 89: dp4 r3.z, cb1[30].xyzw, r2.xyzw
    r3.z = dot(ac_sh(5).xyzw, vec4<f32>(bitcast<f32>(r2i.x), r2.y, r2.z, r2.w));
    // 90: mad r1.xyz, cb1[31].xyzx, r1.x, r3.xyzx
    let t20 = ac_sh(6).xyz * r1.xxx + r3.xyz;
    r1.x = t20.x;
    r1.y = t20.y;
    r1.z = t20.z;
    // 91: mov r0.w, l(1.00000000e+00)
    r0i.w = bitcast<i32>(1.0);
    // 92: dp4 r2.x, cb1[25].xyzw, r0.xyzw
    let t21 = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r2i.x = bitcast<i32>(t21);
    // 93: dp4 r2.y, cb1[26].xyzw, r0.xyzw
    r2.y = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    // 94: dp4 r2.z, cb1[27].xyzw, r0.xyzw
    r2.z = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    // 95: add r1.xyz, r1.xyzx, r2.xyzx
    let t22 = r1.xyz + vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z);
    r1.x = t22.x;
    r1.y = t22.y;
    r1.z = t22.z;
    // 96: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t23 = max(r1.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r1.x = t23.x;
    r1.y = t23.y;
    r1.z = t23.z;
    // 97: dp3 r0.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t24 = dot(r1.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t24);
    // 98: add r2.xyz, -r1.xyzx, r0.w
    let t25 = (-r1.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r2i.x = bitcast<i32>(t25.x);
    r2.y = t25.y;
    r2.z = t25.z;
    // 99: mad_sat r1.xyz, r2.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t26 = saturate(vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z) * vec3<f32>(-0.25, -0.25, -0.25) + r1.xyz);
    r1.x = t26.x;
    r1.y = t26.y;
    r1.z = t26.z;
    // 100: add r1.xyz, r1.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t27 = r1.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r1.x = t27.x;
    r1.y = t27.y;
    r1.z = t27.z;
    // 101: max r0.w, cb0[7].y, cb0[7].x
    let t28 = max(ac_light_color().y, ac_light_color().x);
    r0i.w = bitcast<i32>(t28);
    // 102: max r0.w, r0.w, cb0[7].z
    let t29 = max(bitcast<f32>(r0i.w), ac_light_color().z);
    r0i.w = bitcast<i32>(t29);
    // 103: add r0.w, r0.w, l(1.00000001e-07)
    let t30 = bitcast<f32>(r0i.w) + 1.0e-7;
    r0i.w = bitcast<i32>(t30);
    // 104: div r2.xyz, cb0[7].xyzx, r0.w
    let t31 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r2i.x = bitcast<i32>(t31.x);
    r2.y = t31.y;
    r2.z = t31.z;
    // 105: max r0.w, r0.w, l(0.00000000e+00)
    let t32 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t32);
    // 106: max r3.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t33 = max(vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z), vec3<f32>(0.01, 0.01, 0.01));
    r3.x = t33.x;
    r3.y = t33.y;
    r3.z = t33.z;
    // 107: min r3.xyz, r3.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t34 = min(r3.xyz, vec3<f32>(999.0, 999.0, 999.0));
    r3.x = t34.x;
    r3.y = t34.y;
    r3.z = t34.z;
    // 108: ge r1.w, r3.y, r3.z
    r1i.w = select(i32(0i), i32(-1i), r3.y >= r3.z);
    // 109: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 110: add r4.xy, -r3.zyzz, r3.yzyy
    let t35 = (-r3.zy) + r3.yz;
    r4.x = t35.x;
    r4.y = t35.y;
    // 111: mad r4.xy, r1.w, r4.xyxx, r3.zyzz
    let t36 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.xy + r3.zy;
    r4.x = t36.x;
    r4.y = t36.y;
    // 112: ge r1.w, r3.x, r4.x
    r1i.w = select(i32(0i), i32(-1i), r3.x >= r4.x);
    // 113: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 114: mov r4.z, r3.x
    r4.z = r3.x;
    // 115: add r5.xyz, -r4.xyzx, r4.zyxz
    let t37 = (-r4.xyz) + r4.zyx;
    r5.x = t37.x;
    r5.y = t37.y;
    r5.z = t37.z;
    // 116: mad r4.xyz, r1.w, r5.xyzx, r4.xyzx
    let t38 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r5.xyz + r4.xyz;
    r4.x = t38.x;
    r4.y = t38.y;
    r4.z = t38.z;
    // 117: min r1.w, r4.y, r4.z
    let t39 = min(r4.y, r4.z);
    r1i.w = bitcast<i32>(t39);
    // 118: add r1.w, -r1.w, r4.x
    let t40 = (-bitcast<f32>(r1i.w)) + r4.x;
    r1i.w = bitcast<i32>(t40);
    // 119: add r2.w, r4.x, l(1.00000001e-10)
    r2.w = r4.x + 1.0e-10;
    // 120: div r1.w, r1.w, r2.w
    let t41 = bitcast<f32>(r1i.w) / r2.w;
    r1i.w = bitcast<i32>(t41);
    // 121: mad r2.w, r1.w, l(2.50000000e-01), l(1.00000000e+00)
    r2.w = bitcast<f32>(r1i.w) * 0.25 + 1.0;
    // 122: mov_sat r1.w, r1.w
    let t42 = saturate(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t42);
    // 123: dp3 r3.w, r3.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t43 = dot(r3.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r3i.w = bitcast<i32>(t43);
    // 124: mad r3.w, r3.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t44 = bitcast<f32>(r3i.w) * -0.3 + 0.3;
    r3i.w = bitcast<i32>(t44);
    // 125: max r3.w, r0.w, r3.w
    let t45 = max(bitcast<f32>(r0i.w), bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t45);
    // 126: mul r3.xyz, r3.w, r3.xyzx
    let t46 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r3.xyz;
    r3.x = t46.x;
    r3.y = t46.y;
    r3.z = t46.z;
    // 127: mul r3.xyz, r2.w, r3.xyzx
    let t47 = r2.www * r3.xyz;
    r3.x = t47.x;
    r3.y = t47.y;
    r3.z = t47.z;
    // 128: log r4.xyz, r3.xyzx
    let t48 = log2(r3.xyz);
    r4.x = t48.x;
    r4.y = t48.y;
    r4.z = t48.z;
    // 129: mov_sat r3.xyz, r3.xyzx
    let t49 = saturate(r3.xyz);
    r3.x = t49.x;
    r3.y = t49.y;
    r3.z = t49.z;
    // 130: max r5.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t50 = max(r4.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r5.x = t50.x;
    r5.y = t50.y;
    r5.z = t50.z;
    // 131: mul r4.xyz, r4.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t51 = r4.xyz * vec3<f32>(0.30103, 0.30103, 0.30103);
    r4.x = t51.x;
    r4.y = t51.y;
    r4.z = t51.z;
    // 132: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t52 = max(r4.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r4.x = t52.x;
    r4.y = t52.y;
    r4.z = t52.z;
    // 133: min r4.xyz, r4.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t53 = min(r4.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r4.x = t53.x;
    r4.y = t53.y;
    r4.z = t53.z;
    // 134: add r4.xyz, r3.xyzx, r4.xyzx
    let t54 = r3.xyz + r4.xyz;
    r4.x = t54.x;
    r4.y = t54.y;
    r4.z = t54.z;
    // 135: min r5.xyz, r5.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t55 = min(r5.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r5.x = t55.x;
    r5.y = t55.y;
    r5.z = t55.z;
    // 136: add r3.xyz, r3.xyzx, r5.xyzx
    let t56 = r3.xyz + r5.xyz;
    r3.x = t56.x;
    r3.y = t56.y;
    r3.z = t56.z;
    // 137: max r2.w, r3.y, r3.x
    r2.w = max(r3.y, r3.x);
    // 138: max r2.w, r3.z, r2.w
    r2.w = max(r3.z, r2.w);
    // 139: min r2.w, r2.w, l(2.09999990e+00)
    r2.w = min(r2.w, 2.1);
    // 140: add r2.w, r2.w, l(-1.00000000e+00)
    r2.w = r2.w + -1.0;
    // 141: mad r2.w, r2.w, l(4.54545438e-01), l(5.00000000e-01)
    r2.w = r2.w * 0.45454544 + 0.5;
    // 142: max r2.w, r2.w, l(5.00000000e-01)
    r2.w = max(r2.w, 0.5);
    // 143: mad r1.xyz, r2.w, r1.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t57 = r2.www * r1.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r1.x = t57.x;
    r1.y = t57.y;
    r1.z = t57.z;
    // 144: mad r3.xyz, r1.xyzx, l(8.99999976e-01, 8.99999976e-01, 8.99999976e-01, 0.00000000e+00), l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00)
    let t58 = r1.xyz * vec3<f32>(0.9, 0.9, 0.9) + vec3<f32>(0.1, 0.1, 0.1);
    r3.x = t58.x;
    r3.y = t58.y;
    r3.z = t58.z;
    // 145: mad r1.xyz, r1.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t59 = r1.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r1.x = t59.x;
    r1.y = t59.y;
    r1.z = t59.z;
    // 146: mad r5.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r0.xyzx
    let t60 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r5.x = t60.x;
    r5.y = t60.y;
    r5.z = t60.z;
    // 147: dp3 r2.w, r5.xyzx, r5.xyzx
    r2.w = dot(r5.xyz, r5.xyz);
    // 148: max r2.w, r2.w, l(1.17549435e-38)
    r2.w = max(r2.w, 1.1754944e-38);
    // 149: rsq r2.w, r2.w
    r2.w = inverseSqrt(r2.w);
    // 150: mul r5.xyz, r2.w, r5.xyzx
    let t61 = r2.www * r5.xyz;
    r5.x = t61.x;
    r5.y = t61.y;
    r5.z = t61.z;
    // 151: dp3 r2.w, cb0[6].xyzx, cb0[6].xyzx
    r2.w = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    // 152: max r2.w, r2.w, l(1.17549435e-38)
    r2.w = max(r2.w, 1.1754944e-38);
    // 153: rsq r2.w, r2.w
    r2.w = inverseSqrt(r2.w);
    // 154: mul r6.xyz, r2.w, cb0[6].xyzx
    let t62 = r2.www * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r6.x = t62.x;
    r6.y = t62.y;
    r6.z = t62.z;
    // 155: dp3 r3.w, r6.xyzx, r5.xyzx
    let t63 = dot(r6.xyz, r5.xyz);
    r3i.w = bitcast<i32>(t63);
    // 156: add r3.w, r3.w, l(3.00000000e+00)
    let t64 = bitcast<f32>(r3i.w) + 3.0;
    r3i.w = bitcast<i32>(t64);
    // 157: mul_sat r3.w, r3.w, l(2.50000000e-01)
    let t65 = saturate(bitcast<f32>(r3i.w) * 0.25);
    r3i.w = bitcast<i32>(t65);
    // 158: add r5.xy, v5.xyxx, cb3[7].xyxx
    let t66 = v5.xy + m.ext[7].xy;
    r5.x = t66.x;
    r5.y = t66.y;
    // 159: mad r4.w, cb3[7].w, l(-2.00000000e+00), l(2.00000000e+00)
    r4.w = m.ext[7].w * -2.0 + 2.0;
    // 160: add r5.z, r4.w, r4.w
    r5.z = r4.w + r4.w;
    // 161: add r4.w, -r4.w, l(5.00000000e-01)
    r4.w = (-r4.w) + 0.5;
    // 162: mad r5.xy, r5.z, r5.xyxx, r4.w
    let t67 = r5.zz * r5.xy + r4.ww;
    r5.x = t67.x;
    r5.y = t67.y;
    // 163: add r5.xy, r5.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t68 = r5.xy + vec2<f32>(-0.5, -0.5);
    r5.x = t68.x;
    r5.y = t68.y;
    // 164: mul r4.w, cb3[7].z, l(6.28318548e+00)
    r4.w = m.ext[7].z * 6.2831855;
    // 165: sincos r7.x, r8.x, r4.w
    let sc165_sin = sin(r4.w);
    let sc165_cos = cos(r4.w);
    r7.x = sc165_sin;
    r8.x = sc165_cos;
    // 166: mov r9.z, r7.x
    r9.z = r7.x;
    // 167: mov r9.y, r8.x
    r9.y = r8.x;
    // 168: mov r9.x, -r7.x
    r9.x = (-r7.x);
    // 169: dp2 r7.y, r5.xyxx, r9.xyxx
    r7.y = dot(r5.xy, r9.xy);
    // 170: dp2 r7.x, r5.xyxx, r9.yzyy
    r7.x = dot(r5.xy, r9.yz);
    // 171: add r5.xy, r7.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t69 = r7.xy + vec2<f32>(0.5, 0.5);
    r5.x = t69.x;
    r5.y = t69.y;
    // 172: sample_indexable(texture2d) r5.xyzw, r5.xyxx, t2.xyzw, s6
    r5 = ac_sample(line_tex, 3u, r5.xy, vec4<f32>(0.0)).xyzw;
    // 173: add r7.xyz, cb3[12].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t70 = m.ext[12].xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r7.x = t70.x;
    r7.y = t70.y;
    r7.z = t70.z;
    // 174: mad r8.xy, v5.xyxx, cb3[11].xyxx, cb3[11].zwzz
    let t71 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r8.x = t71.x;
    r8.y = t71.y;
    // 175: sample_indexable(texture2d) r8.xyz, r8.xyxx, t1.xyzw, s4
    let t72 = ac_sample(color_mask_tex, 1u, r8.xy, vec4<f32>(0.0)).xyz;
    r8.x = t72.x;
    r8.y = t72.y;
    r8.z = t72.z;
    // 176: mad r7.xyz, r8.x, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t73 = r8.xxx * r7.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t73.x;
    r7.y = t73.y;
    r7.z = t73.z;
    // 177: add r9.xyz, -r7.xyzx, cb3[10].xyzx
    let t74 = (-r7.xyz) + m.ext[10].xyz;
    r9.x = t74.x;
    r9.y = t74.y;
    r9.z = t74.z;
    // 178: mad r7.xyz, r8.y, r9.xyzx, r7.xyzx
    let t75 = r8.yyy * r9.xyz + r7.xyz;
    r7.x = t75.x;
    r7.y = t75.y;
    r7.z = t75.z;
    // 179: add r8.xyw, -r7.xyxz, cb3[9].xyxz
    let t76 = (-r7.xyz) + m.ext[9].xyz;
    r8.x = t76.x;
    r8.y = t76.y;
    r8.w = t76.z;
    // 180: mad r7.xyz, r8.z, r8.xywx, r7.xyzx
    let t77 = r8.zzz * r8.xyw + r7.xyz;
    r7.x = t77.x;
    r7.y = t77.y;
    r7.z = t77.z;
    // 181: mad r8.xy, v5.xyxx, cb3[8].xyxx, cb3[8].zwzz
    let t78 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r8.x = t78.x;
    r8.y = t78.y;
    // 182: sample_indexable(texture2d) r8.xyz, r8.xyxx, t3.xyzw, s5
    let t79 = ac_sample(main_tex, 0u, r8.xy, vec4<f32>(0.0)).xyz;
    r8.x = t79.x;
    r8.y = t79.y;
    r8.z = t79.z;
    // 183: mad r7.xyz, r8.xyzx, cb3[12].w, r7.xyzx
    let t80 = r8.xyz * m.ext[12].www + r7.xyz;
    r7.x = t80.x;
    r7.y = t80.y;
    r7.z = t80.z;
    // 184: mad r5.xyz, r5.xyzx, cb3[6].xyzx, -r7.xyzx
    let t81 = r5.xyz * m.ext[6].xyz + (-r7.xyz);
    r5.x = t81.x;
    r5.y = t81.y;
    r5.z = t81.z;
    // 185: mul r4.w, r5.w, cb3[6].w
    r4.w = r5.w * m.ext[6].w;
    // 186: mad r5.xyz, r4.w, r5.xyzx, r7.xyzx
    let t82 = r4.www * r5.xyz + r7.xyz;
    r5.x = t82.x;
    r5.y = t82.y;
    r5.z = t82.z;
    // 187: add r7.xy, v5.xyxx, cb3[0].xyxx
    let t83 = v5.xy + m.ext[0].xy;
    r7.x = t83.x;
    r7.y = t83.y;
    // 188: mad r4.w, cb3[0].w, l(-2.00000000e+00), l(2.00000000e+00)
    r4.w = m.ext[0].w * -2.0 + 2.0;
    // 189: add r5.w, r4.w, r4.w
    r5.w = r4.w + r4.w;
    // 190: add r4.w, -r4.w, l(5.00000000e-01)
    r4.w = (-r4.w) + 0.5;
    // 191: mad r7.xy, r5.w, r7.xyxx, r4.w
    let t84 = r5.ww * r7.xy + r4.ww;
    r7.x = t84.x;
    r7.y = t84.y;
    // 192: add r7.xy, r7.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t85 = r7.xy + vec2<f32>(-0.5, -0.5);
    r7.x = t85.x;
    r7.y = t85.y;
    // 193: mul r4.w, cb3[0].z, l(6.28318548e+00)
    r4.w = m.ext[0].z * 6.2831855;
    // 194: sincos r8.x, r9.x, r4.w
    let sc194_sin = sin(r4.w);
    let sc194_cos = cos(r4.w);
    r8.x = sc194_sin;
    r9.x = sc194_cos;
    // 195: mov r10.z, r8.x
    r10.z = r8.x;
    // 196: mov r10.y, r9.x
    r10.y = r9.x;
    // 197: mov r10.x, -r8.x
    r10.x = (-r8.x);
    // 198: dp2 r8.y, r7.xyxx, r10.xyxx
    r8.y = dot(r7.xy, r10.xy);
    // 199: dp2 r8.x, r7.xyxx, r10.yzyy
    r8.x = dot(r7.xy, r10.yz);
    // 200: add r7.xy, r8.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t86 = r8.xy + vec2<f32>(0.5, 0.5);
    r7.x = t86.x;
    r7.y = t86.y;
    // 201: sample_indexable(texture2d) r7.xyzw, r7.xyxx, t4.xyzw, s7
    let t87 = ac_sample(alpha_mask_tex, 4u, r7.xy, vec4<f32>(0.0)).xyzw;
    r7.x = t87.x;
    r7.y = t87.y;
    r7.z = t87.z;
    r7i.w = bitcast<i32>(t87.w);
    // 202: mad r7.xyz, r7.xyzx, cb3[4].xyzx, -r5.xyzx
    let t88 = r7.xyz * m.ext[4].xyz + (-r5.xyz);
    r7.x = t88.x;
    r7.y = t88.y;
    r7.z = t88.z;
    // 203: mul r4.w, r7.w, cb3[4].w
    r4.w = bitcast<f32>(r7i.w) * m.ext[4].w;
    // 204: mad r5.xyz, r4.w, r7.xyzx, r5.xyzx
    let t89 = r4.www * r7.xyz + r5.xyz;
    r5.x = t89.x;
    r5.y = t89.y;
    r5.z = t89.z;
    // 205: add r7.xy, v5.xyxx, cb3[3].xyxx
    let t90 = v5.xy + m.ext[3].xy;
    r7.x = t90.x;
    r7.y = t90.y;
    // 206: mad r4.w, cb3[3].w, l(-2.00000000e+00), l(2.00000000e+00)
    r4.w = m.ext[3].w * -2.0 + 2.0;
    // 207: add r5.w, r4.w, r4.w
    r5.w = r4.w + r4.w;
    // 208: add r4.w, -r4.w, l(5.00000000e-01)
    r4.w = (-r4.w) + 0.5;
    // 209: mad r7.xy, r5.w, r7.xyxx, r4.w
    let t91 = r5.ww * r7.xy + r4.ww;
    r7.x = t91.x;
    r7.y = t91.y;
    // 210: add r7.xy, r7.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t92 = r7.xy + vec2<f32>(-0.5, -0.5);
    r7.x = t92.x;
    r7.y = t92.y;
    // 211: mul r4.w, cb3[3].z, l(6.28318548e+00)
    r4.w = m.ext[3].z * 6.2831855;
    // 212: sincos r8.x, r9.x, r4.w
    let sc212_sin = sin(r4.w);
    let sc212_cos = cos(r4.w);
    r8.x = sc212_sin;
    r9.x = sc212_cos;
    // 213: mov r10.z, r8.x
    r10.z = r8.x;
    // 214: mov r10.y, r9.x
    r10.y = r9.x;
    // 215: mov r10.x, -r8.x
    r10.x = (-r8.x);
    // 216: dp2 r8.y, r7.xyxx, r10.xyxx
    r8.y = dot(r7.xy, r10.xy);
    // 217: dp2 r8.x, r7.xyxx, r10.yzyy
    r8.x = dot(r7.xy, r10.yz);
    // 218: add r7.xy, r8.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t93 = r8.xy + vec2<f32>(0.5, 0.5);
    r7.x = t93.x;
    r7.y = t93.y;
    // 219: sample_indexable(texture2d) r7.xyzw, r7.xyxx, t5.xyzw, s8
    let t94 = ac_sample(over1_tex, 5u, r7.xy, vec4<f32>(0.0)).xyzw;
    r7.x = t94.x;
    r7.y = t94.y;
    r7.z = t94.z;
    r7i.w = bitcast<i32>(t94.w);
    // 220: mad r7.xyz, r7.xyzx, cb3[2].xyzx, -r5.xyzx
    let t95 = r7.xyz * m.ext[2].xyz + (-r5.xyz);
    r7.x = t95.x;
    r7.y = t95.y;
    r7.z = t95.z;
    // 221: mul r4.w, r7.w, cb3[2].w
    r4.w = bitcast<f32>(r7i.w) * m.ext[2].w;
    // 222: mad r5.xyz, r4.w, r7.xyzx, r5.xyzx
    let t96 = r4.www * r7.xyz + r5.xyz;
    r5.x = t96.x;
    r5.y = t96.y;
    r5.z = t96.z;
    // 223: add r7.xyz, -r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t97 = (-r5.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t97.x;
    r7.y = t97.y;
    r7.z = t97.z;
    // 224: mul r8.xy, r0.y, cb0[65].xyxx
    let t98 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * ac_view_col(1).xy;
    r8.x = t98.x;
    r8.y = t98.y;
    // 225: mad r8.xy, cb0[64].xyxx, r0.x, r8.xyxx
    let t99 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + r8.xy;
    r8.x = t99.x;
    r8.y = t99.y;
    // 226: mad r8.xy, cb0[66].xyxx, r0.z, r8.xyxx
    let t100 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r8.xy;
    r8.x = t100.x;
    r8.y = t100.y;
    // 227: mad r8.xy, r8.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t101 = r8.xy * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r8.x = t101.x;
    r8.y = t101.y;
    // 228: sample_indexable(texture2d) r8.xyz, r8.xyxx, t6.xyzw, s2
    let t102 = ac_sample(over2_tex, 6u, r8.xy, vec4<f32>(0.0)).xyz;
    r8.x = t102.x;
    r8.y = t102.y;
    r8.z = t102.z;
    // 229: add r8.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t103 = (-r8.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r8.x = t103.x;
    r8.y = t103.y;
    r8.z = t103.z;
    // 230: mad r7.xyz, -r8.xyzx, r7.xyzx, -r5.xyzx
    let t104 = (-r8.xyz) * r7.xyz + (-r5.xyz);
    r7.x = t104.x;
    r7.y = t104.y;
    r7.z = t104.z;
    // 231: add r7.xyz, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t105 = r7.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t105.x;
    r7.y = t105.y;
    r7.z = t105.z;
    // 232: max r4.w, cb3[17].x, l(0.00000000e+00)
    r4.w = max(m.ext[17].x, 0.0);
    // 233: min r4.w, r4.w, l(1.00000000e+01)
    r4.w = min(r4.w, 10.0);
    // 234: mad_sat r5.xyz, r4.w, r7.xyzx, r5.xyzx
    let t106 = saturate(r4.www * r7.xyz + r5.xyz);
    r5.x = t106.x;
    r5.y = t106.y;
    r5.z = t106.z;
    // 235: mad r7.xyz, r5.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t107 = r5.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r7.x = t107.x;
    r7.y = t107.y;
    r7.z = t107.z;
    // 236: add r4.w, r7.y, r7.x
    r4.w = r7.y + r7.x;
    // 237: add r4.w, r7.z, r4.w
    r4.w = r7.z + r4.w;
    // 238: mad r8.xyz, r4.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t108 = r4.www * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8.x = t108.x;
    r8.y = t108.y;
    r8.z = t108.z;
    // 239: dp3 r4.w, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.w = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 240: mad r4.w, r4.w, l(8.00000012e-01), l(2.00000003e-01)
    r4.w = r4.w * 0.8 + 0.2;
    // 241: sample_c_lz_indexable(texture2d) r5.w, v3.xyxx, t9.x, s0, v3.z
    r5.w = ac_shadow;
    // 242: add r6.w, -cb2[27].x, l(1.00000000e+00)
    let t109 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r6i.w = bitcast<i32>(t109);
    // 243: mad r5.w, r5.w, cb2[27].x, r6.w
    r5.w = r5.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r6i.w);
    // 244: ge r6.w, l(0.00000000e+00), v3.z
    r6i.w = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 245: ge r7.w, v3.z, l(1.00000000e+00)
    r7i.w = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 246: or r6.w, r6.w, r7.w
    r6i.w = r6i.w | r7i.w;
    // 247: movc r5.w, r6.w, l(1.00000000e+00), r5.w
    r5.w = select(r5.w, 1.0, (r6i.w != i32(0i)));
    // 248: mul r5.w, r5.w, cb1[11].z
    r5.w = r5.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 249: dp3 r6.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t110 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r6i.w = bitcast<i32>(t110);
    // 250: mul_sat r6.w, r6.w, l(1.00000000e+01)
    let t111 = saturate(bitcast<f32>(r6i.w) * 10.0);
    r6i.w = bitcast<i32>(t111);
    // 251: mad r7.w, r6.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t112 = bitcast<f32>(r6i.w) * -2.0 + 3.0;
    r7i.w = bitcast<i32>(t112);
    // 252: mul r6.w, r6.w, r6.w
    let t113 = bitcast<f32>(r6i.w) * bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t113);
    // 253: mul r6.w, r6.w, r7.w
    let t114 = bitcast<f32>(r6i.w) * bitcast<f32>(r7i.w);
    r6i.w = bitcast<i32>(t114);
    // 254: min r6.w, r6.w, l(1.00000000e+00)
    let t115 = min(bitcast<f32>(r6i.w), 1.0);
    r6i.w = bitcast<i32>(t115);
    // 255: add r9.xyz, -v2.xyzx, cb0[20].xyzx
    let t116 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r9.x = t116.x;
    r9.y = t116.y;
    r9.z = t116.z;
    // 256: dp3 r7.w, r9.xyzx, r9.xyzx
    let t117 = dot(r9.xyz, r9.xyz);
    r7i.w = bitcast<i32>(t117);
    // 257: rsq r7.w, r7.w
    let t118 = inverseSqrt(bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t118);
    // 258: mul r9.xyz, r7.w, r9.xyzx
    let t119 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r9.xyz;
    r9.x = t119.x;
    r9.y = t119.y;
    r9.z = t119.z;
    // 259: eq r7.w, cb0[24].w, l(0.00000000e+00)
    r7i.w = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 260: movc r10.x, r7.w, r9.x, cb0[64].z
    r10.x = select(ac_view_col(0).z, r9.x, (r7i.w != i32(0i)));
    // 261: movc r10.y, r7.w, r9.y, cb0[65].z
    r10.y = select(ac_view_col(1).z, r9.y, (r7i.w != i32(0i)));
    // 262: movc r10.z, r7.w, r9.z, cb0[66].z
    r10.z = select(ac_view_col(2).z, r9.z, (r7i.w != i32(0i)));
    // 263: mad r9.xyz, cb0[6].xyzx, r2.w, -r10.xyzx
    let t120 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * r2.www + (-r10.xyz);
    r9.x = t120.x;
    r9.y = t120.y;
    r9.z = t120.z;
    // 264: mad r9.xyz, r6.w, r9.xyzx, r10.xyzx
    let t121 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r9.xyz + r10.xyz;
    r9.x = t121.x;
    r9.y = t121.y;
    r9.z = t121.z;
    // 265: dp3 r2.w, r9.xyzx, r0.xyzx
    r2.w = dot(r9.xyz, vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    // 266: mov_sat r6.w, r2.w
    let t122 = saturate(r2.w);
    r6i.w = bitcast<i32>(t122);
    // 267: mul r6.w, r6.w, l(9.52381015e-01)
    let t123 = bitcast<f32>(r6i.w) * 0.952381;
    r6i.w = bitcast<i32>(t123);
    // 268: sample_indexable(texture2d) r6.w, r6.w, t7.xzwy, s9
    let t124 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), 0.0).y;
    r6i.w = bitcast<i32>(t124);
    // 269: add r7.w, -r6.w, l(1.00000000e+00)
    let t125 = (-bitcast<f32>(r6i.w)) + 1.0;
    r7i.w = bitcast<i32>(t125);
    // 270: mul_sat r7.w, r5.w, r7.w
    let t126 = saturate(r5.w * bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t126);
    // 271: mad r8.w, r7.w, l(6.99999988e-01), l(3.00000012e-01)
    r8.w = bitcast<f32>(r7i.w) * 0.7 + 0.3;
    // 272: add r9.xy, r7.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t127 = vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) + vec2<f32>(-0.7, -0.3);
    r9.x = t127.x;
    r9.y = t127.y;
    // 273: mul_sat r9.xy, r9.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t128 = saturate(r9.xy * vec2<f32>(-2.5000002, 2.5000002));
    r9.x = t128.x;
    r9.y = t128.y;
    // 274: mul r4.w, r4.w, r8.w
    r4.w = r4.w * r8.w;
    // 275: min r9.zw, r4.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+01)
    let t129 = min(r4.ww, vec2<f32>(1.0, 10.0));
    r9.z = t129.x;
    r9.w = t129.y;
    // 276: add r4.w, r9.w, l(-1.00000000e+00)
    r4.w = r9.w + -1.0;
    // 277: mul r4.w, r4.w, l(1.11111112e-01)
    r4.w = r4.w * 0.11111111;
    // 278: max r4.w, r4.w, l(0.00000000e+00)
    r4.w = max(r4.w, 0.0);
    // 279: mad r11.xyzw, r9.z, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r11 = r9.zzzz * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 280: add r12.xyz, -r11.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t130 = (-r11.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r12.x = t130.x;
    r12.y = t130.y;
    r12.z = t130.z;
    // 281: mad r11.xyz, r4.w, r12.xyzx, r11.xyzx
    let t131 = r4.www * r12.xyz + r11.xyz;
    r11.x = t131.x;
    r11.y = t131.y;
    r11.z = t131.z;
    // 282: add r11.xyz, r8.y, r11.xyzx
    let t132 = r8.yyy + r11.xyz;
    r11.x = t132.x;
    r11.y = t132.y;
    r11.z = t132.z;
    // 283: mad r12.xyz, r4.xyzx, r3.w, -r11.xyzx
    let t133 = r4.xyz * vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + (-r11.xyz);
    r12.x = t133.x;
    r12.y = t133.y;
    r12.z = t133.z;
    // 284: mad r12.xyz, r9.z, r12.xyzx, r11.xyzx
    let t134 = r9.zzz * r12.xyz + r11.xyz;
    r12.x = t134.x;
    r12.y = t134.y;
    r12.z = t134.z;
    // 285: mov_sat r13.xyz, r12.xyzx
    let t135 = saturate(r12.xyz);
    r13.x = t135.x;
    r13.y = t135.y;
    r13.z = t135.z;
    // 286: add r12.xyz, r12.xyzx, -r13.xyzx
    let t136 = r12.xyz + (-r13.xyz);
    r12.x = t136.x;
    r12.y = t136.y;
    r12.z = t136.z;
    // 287: dp3 r3.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t137 = dot(r13.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t137);
    // 288: add r14.xyz, -r13.xyzx, r3.w
    let t138 = (-r13.xyz) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r14.x = t138.x;
    r14.y = t138.y;
    r14.z = t138.z;
    // 289: min r3.w, r0.w, l(1.00000000e+00)
    let t139 = min(bitcast<f32>(r0i.w), 1.0);
    r3i.w = bitcast<i32>(t139);
    // 290: mad r14.xyz, r3.w, r14.xyzx, r13.xyzx
    let t140 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r14.xyz + r13.xyz;
    r14.x = t140.x;
    r14.y = t140.y;
    r14.z = t140.z;
    // 291: add r14.xyz, r3.xyzx, r14.xyzx
    let t141 = r3.xyz + r14.xyz;
    r14.x = t141.x;
    r14.y = t141.y;
    r14.z = t141.z;
    // 292: max r3.w, r4.y, r4.x
    let t142 = max(r4.y, r4.x);
    r3i.w = bitcast<i32>(t142);
    // 293: max r3.w, r4.z, r3.w
    let t143 = max(r4.z, bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t143);
    // 294: min r4.xy, r3.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t144 = min(vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)), vec2<f32>(10.0, 7.0));
    r4.x = t144.x;
    r4.y = t144.y;
    // 295: add r3.w, r1.w, r4.y
    let t145 = bitcast<f32>(r1i.w) + r4.y;
    r3i.w = bitcast<i32>(t145);
    // 296: add r4.x, r4.x, l(-1.00000000e+00)
    r4.x = r4.x + -1.0;
    // 297: mul r1.w, r1.w, r9.z
    let t146 = bitcast<f32>(r1i.w) * r9.z;
    r1i.w = bitcast<i32>(t146);
    // 298: dp2 r4.y, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    r4.y = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r2i.x), r2.z));
    // 299: add r3.w, r3.w, r4.y
    let t147 = bitcast<f32>(r3i.w) + r4.y;
    r3i.w = bitcast<i32>(t147);
    // 300: add r3.w, r3.w, l(-8.00000012e-01)
    let t148 = bitcast<f32>(r3i.w) + -0.8;
    r3i.w = bitcast<i32>(t148);
    // 301: mad r3.w, r3.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t149 = bitcast<f32>(r3i.w) * -0.16129033 + 1.0;
    r3i.w = bitcast<i32>(t149);
    // 302: max r3.w, r3.w, l(3.30000013e-01)
    let t150 = max(bitcast<f32>(r3i.w), 0.33);
    r3i.w = bitcast<i32>(t150);
    // 303: min r3.w, r3.w, l(1.00000000e+00)
    let t151 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t151);
    // 304: mul_sat r4.yzw, r3.w, r14.xxyz
    let t152 = saturate(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r14.xyz);
    r4.y = t152.x;
    r4.z = t152.y;
    r4.w = t152.z;
    // 305: add r14.xyz, -r4.yzwy, r11.xyzx
    let t153 = (-r4.yzw) + r11.xyz;
    r14.x = t153.x;
    r14.y = t153.y;
    r14.z = t153.z;
    // 306: dp3 r3.w, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t154 = dot(vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z), vec3<f32>(0.8, 1.0, 0.6));
    r3i.w = bitcast<i32>(t154);
    // 307: mul_sat r1.w, r1.w, r3.w
    let t155 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r3i.w));
    r1i.w = bitcast<i32>(t155);
    // 308: mad r14.xyw, r1.w, r14.yzyx, r4.zwzy
    let t156 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.yzx + r4.zwy;
    r14.x = t156.x;
    r14.y = t156.y;
    r14.w = t156.z;
    // 309: ge r1.w, r14.x, r14.y
    r1i.w = select(i32(0i), i32(-1i), r14.x >= r14.y);
    // 310: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 311: mov r15.xy, r14.yxyy
    let t157 = r14.yx;
    r15.x = t157.x;
    r15.y = t157.y;
    // 312: add r16.xy, r14.xyxx, -r15.xyxx
    let t158 = r14.xy + (-r15.xy);
    r16.x = t158.x;
    r16.y = t158.y;
    // 313: mov r15.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t159 = vec2<f32>(-1.0, 0.6666667);
    r15.z = t159.x;
    r15.w = t159.y;
    // 314: mov r16.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t160 = vec2<f32>(1.0, -1.0);
    r16.z = t160.x;
    r16.w = t160.y;
    // 315: mad r15.xyzw, r1.w, r16.xyzw, r15.xyzw
    r15 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r16.xyzw + r15.xyzw;
    // 316: ge r1.w, r14.w, r15.x
    r1i.w = select(i32(0i), i32(-1i), r14.w >= r15.x);
    // 317: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 318: mov r14.xyz, r15.xywx
    let t161 = r15.xyw;
    r14.x = t161.x;
    r14.y = t161.y;
    r14.z = t161.z;
    // 319: mov r15.xyw, r14.wywx
    let t162 = r14.wyx;
    r15.x = t162.x;
    r15.y = t162.y;
    r15.w = t162.z;
    // 320: add r15.xyzw, -r14.xyzw, r15.xyzw
    r15 = (-r14.xyzw) + r15.xyzw;
    // 321: mad r14.xyzw, r1.w, r15.xyzw, r14.xyzw
    r14 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r15.xyzw + r14.xyzw;
    // 322: min r1.w, r14.y, r14.w
    let t163 = min(r14.y, r14.w);
    r1i.w = bitcast<i32>(t163);
    // 323: add r1.w, -r1.w, r14.x
    let t164 = (-bitcast<f32>(r1i.w)) + r14.x;
    r1i.w = bitcast<i32>(t164);
    // 324: mad r3.w, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t165 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t165);
    // 325: add r4.y, -r14.y, r14.w
    r4.y = (-r14.y) + r14.w;
    // 326: div r3.w, r4.y, r3.w
    let t166 = r4.y / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t166);
    // 327: add r3.w, r3.w, r14.z
    let t167 = bitcast<f32>(r3i.w) + r14.z;
    r3i.w = bitcast<i32>(t167);
    // 328: add r4.yzw, |r3.w|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t168 = abs(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r4.y = t168.x;
    r4.z = t168.y;
    r4.w = t168.z;
    // 329: frc r4.yzw, r4.yyzw
    let t169 = fract(r4.yzw);
    r4.y = t169.x;
    r4.z = t169.y;
    r4.w = t169.z;
    // 330: mad r4.yzw, r4.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t170 = r4.yzw * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r4.y = t170.x;
    r4.z = t170.y;
    r4.w = t170.z;
    // 331: add_sat r4.yzw, |r4.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t171 = saturate(abs(r4.yzw) + vec3<f32>(-1.0, -1.0, -1.0));
    r4.y = t171.x;
    r4.z = t171.y;
    r4.w = t171.z;
    // 332: add r4.yzw, r4.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t172 = r4.yzw + vec3<f32>(-1.0, -1.0, -1.0);
    r4.y = t172.x;
    r4.z = t172.y;
    r4.w = t172.z;
    // 333: add r3.w, r14.x, l(1.00000001e-10)
    let t173 = r14.x + 1.0e-10;
    r3i.w = bitcast<i32>(t173);
    // 334: div r1.w, r1.w, r3.w
    let t174 = bitcast<f32>(r1i.w) / bitcast<f32>(r3i.w);
    r1i.w = bitcast<i32>(t174);
    // 335: mad r4.yzw, r1.w, r4.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t175 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.yzw + vec3<f32>(1.0, 1.0, 1.0);
    r4.y = t175.x;
    r4.z = t175.y;
    r4.w = t175.z;
    // 336: mad r8.yw, r9.xxxy, l(0.00000000e+00, -2.00000000e+00, 0.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 3.00000000e+00, 0.00000000e+00, 3.00000000e+00)
    let t176 = r9.xy * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r8.y = t176.x;
    r8.w = t176.y;
    // 337: mul r9.xy, r9.xyxx, r9.xyxx
    let t177 = r9.xy * r9.xy;
    r9.x = t177.x;
    r9.y = t177.y;
    // 338: mul r8.yw, r8.yyyw, r9.xxxy
    let t178 = r8.yw * r9.xy;
    r8.y = t178.x;
    r8.w = t178.y;
    // 339: min r8.yw, r8.yyyw, l(0.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t179 = min(r8.yw, vec2<f32>(1.0, 1.0));
    r8.y = t179.x;
    r8.w = t179.y;
    // 340: mad r9.xyw, r8.w, r12.xyxz, r13.xyxz
    let t180 = r8.www * r12.xyz + r13.xyz;
    r9.x = t180.x;
    r9.y = t180.y;
    r9.w = t180.z;
    // 341: mad r12.xy, r9.z, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t181 = r9.zz * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r12.x = t181.x;
    r12.y = t181.y;
    // 342: mad r9.xyw, r3.xyxz, r12.y, r9.xyxw
    let t182 = r3.xyz * r12.yyy + r9.xyw;
    r9.x = t182.x;
    r9.y = t182.y;
    r9.w = t182.z;
    // 343: ge r1.w, r9.y, r9.w
    r1i.w = select(i32(0i), i32(-1i), r9.y >= r9.w);
    // 344: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 345: add r3.w, -r9.w, r9.y
    let t183 = (-r9.w) + r9.y;
    r3i.w = bitcast<i32>(t183);
    // 346: mad r1.w, r1.w, r3.w, r9.w
    let t184 = bitcast<f32>(r1i.w) * bitcast<f32>(r3i.w) + r9.w;
    r1i.w = bitcast<i32>(t184);
    // 347: ge r3.w, r9.x, r1.w
    r3i.w = select(i32(0i), i32(-1i), r9.x >= bitcast<f32>(r1i.w));
    // 348: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 349: add r7.w, -r1.w, r9.x
    let t185 = (-bitcast<f32>(r1i.w)) + r9.x;
    r7i.w = bitcast<i32>(t185);
    // 350: mad r1.w, r3.w, r7.w, r1.w
    let t186 = bitcast<f32>(r3i.w) * bitcast<f32>(r7i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t186);
    // 351: min r1.w, r14.x, r1.w
    let t187 = min(r14.x, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t187);
    // 352: dp3 r3.w, r9.xywx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t188 = dot(r9.xyw, vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t188);
    // 353: add r12.yzw, -r9.xxyw, r3.w
    let t189 = (-r9.xyw) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r12.y = t189.x;
    r12.z = t189.y;
    r12.w = t189.z;
    // 354: mad r9.xyw, -r4.x, r12.yzyw, r9.xyxw
    let t190 = (-r4.xxx) * r12.yzw + r9.xyw;
    r9.x = t190.x;
    r9.y = t190.y;
    r9.w = t190.z;
    // 355: mad r4.xyz, r1.w, r4.yzwy, -r9.xywx
    let t191 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.yzw + (-r9.xyw);
    r4.x = t191.x;
    r4.y = t191.y;
    r4.z = t191.z;
    // 356: mad r1.w, r2.w, l(8.00000012e-01), r0.y
    let t192 = r2.w * 0.8 + bitcast<f32>(r0i.y);
    r1i.w = bitcast<i32>(t192);
    // 357: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    let t193 = saturate(bitcast<f32>(r1i.w) * 0.5 + 0.3);
    r1i.w = bitcast<i32>(t193);
    // 358: sample_indexable(texture2d) r1.w, r1.w, t7.xywz, s9
    let t194 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), 0.0).z;
    r1i.w = bitcast<i32>(t194);
    // 359: mul r1.w, r1.w, cb3[15].y
    let t195 = bitcast<f32>(r1i.w) * m.ext[15].y;
    r1i.w = bitcast<i32>(t195);
    // 360: mul r3.w, r6.w, cb3[15].x
    let t196 = bitcast<f32>(r6i.w) * m.ext[15].x;
    r3i.w = bitcast<i32>(t196);
    // 361: max r4.w, r6.w, r8.y
    r4.w = max(bitcast<f32>(r6i.w), r8.y);
    // 362: max r1.w, r1.w, r3.w
    let t197 = max(bitcast<f32>(r1i.w), bitcast<f32>(r3i.w));
    r1i.w = bitcast<i32>(t197);
    // 363: max r1.w, r1.w, l(0.00000000e+00)
    let t198 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t198);
    // 364: min r3.w, r1.w, l(1.00000000e+00)
    let t199 = min(bitcast<f32>(r1i.w), 1.0);
    r3i.w = bitcast<i32>(t199);
    // 365: add r1.w, r1.w, r8.y
    let t200 = bitcast<f32>(r1i.w) + r8.y;
    r1i.w = bitcast<i32>(t200);
    // 366: min r1.w, r1.w, l(1.00000000e+00)
    let t201 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t201);
    // 367: add r12.yz, r2.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t202 = r2.ww + vec2<f32>(0.5, 1.0);
    r12.y = t202.x;
    r12.z = t202.y;
    // 368: add r2.w, r2.w, r11.w
    r2.w = r2.w + r11.w;
    // 369: add r6.w, r11.w, r11.w
    let t203 = r11.w + r11.w;
    r6i.w = bitcast<i32>(t203);
    // 370: mad_sat r7.w, r12.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t204 = saturate(r12.z * -0.5 + 1.0);
    r7i.w = bitcast<i32>(t204);
    // 371: add_sat r10.w, r12.y, r12.y
    r10.w = saturate(r12.y + r12.y);
    // 372: add r3.w, r3.w, -r7.w
    let t205 = bitcast<f32>(r3i.w) + (-bitcast<f32>(r7i.w));
    r3i.w = bitcast<i32>(t205);
    // 373: add r11.w, r0.w, l(-1.00000000e+00)
    r11.w = bitcast<f32>(r0i.w) + -1.0;
    // 374: mul r12.y, r11.w, l(5.00000000e-01)
    r12.y = r11.w * 0.5;
    // 375: max r12.y, r12.y, l(0.00000000e+00)
    r12.y = max(r12.y, 0.0);
    // 376: min r12.y, r12.y, l(5.00000000e-01)
    r12.y = min(r12.y, 0.5);
    // 377: mad_sat r3.w, r12.y, r3.w, r7.w
    let t206 = saturate(r12.y * bitcast<f32>(r3i.w) + bitcast<f32>(r7i.w));
    r3i.w = bitcast<i32>(t206);
    // 378: mov_sat r7.w, r11.w
    let t207 = saturate(r11.w);
    r7i.w = bitcast<i32>(t207);
    // 379: add_sat r11.w, -r11.w, l(1.00000000e+00)
    r11.w = saturate((-r11.w) + 1.0);
    // 380: max r8.w, r8.w, r11.w
    r8.w = max(r8.w, r11.w);
    // 381: mul r7.w, r7.w, r8.y
    let t208 = bitcast<f32>(r7i.w) * r8.y;
    r7i.w = bitcast<i32>(t208);
    // 382: max r3.w, r3.w, r7.w
    let t209 = max(bitcast<f32>(r3i.w), bitcast<f32>(r7i.w));
    r3i.w = bitcast<i32>(t209);
    // 383: mad r4.xyz, r3.w, r4.xyzx, r9.xywx
    let t210 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r4.xyz + r9.xyw;
    r4.x = t210.x;
    r4.y = t210.y;
    r4.z = t210.z;
    // 384: mul r9.xyw, r0.w, r2.xyxz
    let t211 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z);
    r9.x = t211.x;
    r9.y = t211.y;
    r9.w = t211.z;
    // 385: dp2 r2.x, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t212 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r2i.x), r2.z));
    r2i.x = bitcast<i32>(t212);
    // 386: max r2.y, r9.y, r9.x
    r2.y = max(r9.y, r9.x);
    // 387: max r2.y, r9.w, r2.y
    r2.y = max(r9.w, r2.y);
    // 388: mul r0.w, r0.w, r2.y
    let t213 = bitcast<f32>(r0i.w) * r2.y;
    r0i.w = bitcast<i32>(t213);
    // 389: max r0.w, r0.w, l(0.00000000e+00)
    let t214 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t214);
    // 390: min r0.w, r0.w, l(2.00000000e+00)
    let t215 = min(bitcast<f32>(r0i.w), 2.0);
    r0i.w = bitcast<i32>(t215);
    // 391: add r0.w, r0.w, l(-1.00000000e+00)
    let t216 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t216);
    // 392: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t217 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t217);
    // 393: dp3 r2.y, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r2.y = dot(r5.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 394: add r9.xyw, -r5.xyxz, r2.y
    let t218 = (-r5.xyz) + r2.yyy;
    r9.x = t218.x;
    r9.y = t218.y;
    r9.w = t218.z;
    // 395: mad r2.y, r2.y, l(-7.50000000e-01), l(7.50000000e-01)
    r2.y = r2.y * -0.75 + 0.75;
    // 396: mad r9.xyw, r9.xyxw, l(-5.00000000e+00, -5.00000000e+00, 0.00000000e+00, -5.00000000e+00), r5.xyxz
    let t219 = r9.xyw * vec3<f32>(-5.0, -5.0, -5.0) + r5.xyz;
    r9.x = t219.x;
    r9.y = t219.y;
    r9.w = t219.z;
    // 397: mad r5.xyz, r5.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t220 = r5.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r5.x = t220.x;
    r5.y = t220.y;
    r5.z = t220.z;
    // 398: add_sat r9.xyw, r2.y, r9.xyxw
    let t221 = saturate(r2.yyy + r9.xyw);
    r9.x = t221.x;
    r9.y = t221.y;
    r9.w = t221.z;
    // 399: add r9.xyw, -r11.xyxz, r9.xyxw
    let t222 = (-r11.xyz) + r9.xyw;
    r9.x = t222.x;
    r9.y = t222.y;
    r9.w = t222.z;
    // 400: add r2.y, -r12.x, l(1.00000000e+00)
    r2.y = (-r12.x) + 1.0;
    // 401: mul r2.y, r2.y, r2.w
    r2.y = r2.y * r2.w;
    // 402: div r2.y, r2.y, r6.w
    r2.y = r2.y / bitcast<f32>(r6i.w);
    // 403: add_sat r2.y, r2.y, r12.x
    r2.y = saturate(r2.y + r12.x);
    // 404: min r2.y, r9.z, r2.y
    r2.y = min(r9.z, r2.y);
    // 405: mad r2.yzw, r2.y, r9.xxyw, r11.xxyz
    let t223 = r2.yyy * r9.xyw + r11.xyz;
    r2.y = t223.x;
    r2.z = t223.y;
    r2.w = t223.z;
    // 406: dp3 r3.w, r2.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t224 = dot(r2.yzw, vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t224);
    // 407: add r9.xyw, -r2.yzyw, r3.w
    let t225 = (-r2.yzw) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r9.x = t225.x;
    r9.y = t225.y;
    r9.w = t225.z;
    // 408: mul_sat r3.w, cb3[17].z, l(8.99999976e-01)
    let t226 = saturate(m.ext[17].z * 0.9);
    r3i.w = bitcast<i32>(t226);
    // 409: mad r2.x, r3.w, l(-6.00000024e-01), r2.x
    let t227 = bitcast<f32>(r3i.w) * -0.6 + bitcast<f32>(r2i.x);
    r2i.x = bitcast<i32>(t227);
    // 410: add r2.x, r2.x, l(3.00000012e-01)
    let t228 = bitcast<f32>(r2i.x) + 0.3;
    r2i.x = bitcast<i32>(t228);
    // 411: mad r2.xyz, r2.x, r9.xywx, r2.yzwy
    let t229 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * r9.xyw + r2.yzw;
    r2i.x = bitcast<i32>(t229.x);
    r2.y = t229.y;
    r2.z = t229.z;
    // 412: mad r2.xyz, r2.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t230 = vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r2i.x = bitcast<i32>(t230.x);
    r2.y = t230.y;
    r2.z = t230.z;
    // 413: add r3.xyz, -r2.xyzx, r3.xyzx
    let t231 = (-vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z)) + r3.xyz;
    r3.x = t231.x;
    r3.y = t231.y;
    r3.z = t231.z;
    // 414: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t232 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z);
    r2i.x = bitcast<i32>(t232.x);
    r2.y = t232.y;
    r2.z = t232.z;
    // 415: add r3.xyz, -r2.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t233 = (-vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r3.x = t233.x;
    r3.y = t233.y;
    r3.z = t233.z;
    // 416: mul r0.w, -r1.w, r3.w
    let t234 = (-bitcast<f32>(r1i.w)) * bitcast<f32>(r3i.w);
    r0i.w = bitcast<i32>(t234);
    // 417: mul r1.w, r9.z, r1.w
    let t235 = r9.z * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t235);
    // 418: mul r1.w, r3.w, r1.w
    let t236 = bitcast<f32>(r3i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t236);
    // 419: mad r0.w, r0.w, l(8.00000012e-01), l(1.00000000e+00)
    let t237 = bitcast<f32>(r0i.w) * 0.8 + 1.0;
    r0i.w = bitcast<i32>(t237);
    // 420: mul r0.w, r9.z, r0.w
    let t238 = r9.z * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t238);
    // 421: add r2.w, -r9.z, l(1.00000000e+00)
    r2.w = (-r9.z) + 1.0;
    // 422: max r2.w, r2.w, r4.w
    r2.w = max(r2.w, r4.w);
    // 423: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t239 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z);
    r2i.x = bitcast<i32>(t239.x);
    r2.y = t239.y;
    r2.z = t239.z;
    // 424: dp3 r0.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t240 = dot(r1.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t240);
    // 425: add r3.xyz, -r1.xyzx, r0.w
    let t241 = (-r1.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r3.x = t241.x;
    r3.y = t241.y;
    r3.z = t241.z;
    // 426: mad r1.xyz, r3.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t242 = r3.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r1.xyz;
    r1.x = t242.x;
    r1.y = t242.y;
    r1.z = t242.z;
    // 427: min r1.xyz, r1.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t243 = min(r1.xyz, vec3<f32>(1.0, 1.0, 1.0));
    r1.x = t243.x;
    r1.y = t243.y;
    r1.z = t243.z;
    // 428: mul r0.w, r1.w, l(7.50000000e-01)
    let t244 = bitcast<f32>(r1i.w) * 0.75;
    r0i.w = bitcast<i32>(t244);
    // 429: mad r1.w, -r1.w, l(7.50000000e-01), l(1.00000000e+00)
    let t245 = (-bitcast<f32>(r1i.w)) * 0.75 + 1.0;
    r1i.w = bitcast<i32>(t245);
    // 430: mad r1.xyz, r1.xyzx, r0.w, r1.w
    let t246 = r1.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r1.x = t246.x;
    r1.y = t246.y;
    r1.z = t246.z;
    // 431: mul r1.xyz, r2.xyzx, r1.xyzx
    let t247 = vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z) * r1.xyz;
    r1.x = t247.x;
    r1.y = t247.y;
    r1.z = t247.z;
    // 432: mul r1.xyz, r4.xyzx, r1.xyzx
    let t248 = r4.xyz * r1.xyz;
    r1.x = t248.x;
    r1.y = t248.y;
    r1.z = t248.z;
    // 433: add r9.xyzw, cb0[20].yxyz, -cb1[3].yxyz
    r9 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    // 434: dp3 r0.w, r9.yzwy, r9.yzwy
    let t249 = dot(r9.yzw, r9.yzw);
    r0i.w = bitcast<i32>(t249);
    // 435: sqrt r0.w, r0.w
    let t250 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t250);
    // 436: div_sat r0.w, r9.x, r0.w
    let t251 = saturate(r9.x / bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t251);
    // 437: add r2.xy, r0.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t252 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r2i.x = bitcast<i32>(t252.x);
    r2.y = t252.y;
    // 438: mul r2.xy, r2.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t253 = vec2<f32>(bitcast<f32>(r2i.x), r2.y) * vec2<f32>(4.0000234, 3.9997787);
    r2i.x = bitcast<i32>(t253.x);
    r2.y = t253.y;
    // 439: max r0.w, r2.y, l(0.00000000e+00)
    let t254 = max(r2.y, 0.0);
    r0i.w = bitcast<i32>(t254);
    // 440: mov_sat r2.x, r2.x
    let t255 = saturate(bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t255);
    // 441: mul r1.w, r2.x, l(5.00000000e-01)
    let t256 = bitcast<f32>(r2i.x) * 0.5;
    r1i.w = bitcast<i32>(t256);
    // 442: mad r2.x, -r2.x, l(5.00000000e-01), l(1.00000000e+00)
    let t257 = (-bitcast<f32>(r2i.x)) * 0.5 + 1.0;
    r2i.x = bitcast<i32>(t257);
    // 443: mad r0.w, r0.w, r2.x, r1.w
    let t258 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.x) + bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t258);
    // 444: add r1.w, r0.w, l(5.49999997e-02)
    let t259 = bitcast<f32>(r0i.w) + 0.055;
    r1i.w = bitcast<i32>(t259);
    // 445: mul r1.w, r1.w, l(9.47867334e-01)
    let t260 = bitcast<f32>(r1i.w) * 0.94786733;
    r1i.w = bitcast<i32>(t260);
    // 446: log r1.w, r1.w
    let t261 = log2(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t261);
    // 447: mul r1.w, r1.w, l(2.40000010e+00)
    let t262 = bitcast<f32>(r1i.w) * 2.4;
    r1i.w = bitcast<i32>(t262);
    // 448: exp r1.w, r1.w
    let t263 = exp2(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t263);
    // 449: mul r2.x, r0.w, l(7.73993805e-02)
    let t264 = bitcast<f32>(r0i.w) * 0.07739938;
    r2i.x = bitcast<i32>(t264);
    // 450: ge r0.w, l(4.04499993e-02), r0.w
    r0i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r0i.w));
    // 451: movc r0.w, r0.w, r2.x, r1.w
    r0i.w = select(r1i.w, r2i.x, (r0i.w != i32(0i)));
    // 452: mad r1.w, r0.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t265 = bitcast<f32>(r0i.w) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t265);
    // 453: add r2.x, r1.w, r1.w
    let t266 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r2i.x = bitcast<i32>(t266);
    // 454: mad r3.xyz, r6.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t267 = r6.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r3.x = t267.x;
    r3.y = t267.y;
    r3.z = t267.z;
    // 455: mad r4.xyz, r0.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r6.xyzx
    let t268 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r6.xyz;
    r4.x = t268.x;
    r4.y = t268.y;
    r4.z = t268.z;
    // 456: dp3 r0.x, r0.xyzx, r10.xyzx
    let t269 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), r10.xyz);
    r0i.x = bitcast<i32>(t269);
    // 457: max r3.xyz, r3.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t270 = max(r3.xyz, vec3<f32>(-0.15, -0.15, -0.15));
    r3.x = t270.x;
    r3.y = t270.y;
    r3.z = t270.z;
    // 458: min r3.xyz, r3.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t271 = min(r3.xyz, vec3<f32>(0.15, 0.15, 0.15));
    r3.x = t271.x;
    r3.y = t271.y;
    r3.z = t271.z;
    // 459: add r3.xyz, r3.xyzx, r10.xyzx
    let t272 = r3.xyz + r10.xyz;
    r3.x = t272.x;
    r3.y = t272.y;
    r3.z = t272.z;
    // 460: dp3 r0.y, r3.xyzx, r3.xyzx
    let t273 = dot(r3.xyz, r3.xyz);
    r0i.y = bitcast<i32>(t273);
    // 461: max r0.y, r0.y, l(1.17549435e-38)
    let t274 = max(bitcast<f32>(r0i.y), 1.1754944e-38);
    r0i.y = bitcast<i32>(t274);
    // 462: rsq r0.y, r0.y
    let t275 = inverseSqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t275);
    // 463: mul r3.xyz, r0.y, r3.xyzx
    let t276 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r3.xyz;
    r3.x = t276.x;
    r3.y = t276.y;
    r3.z = t276.z;
    // 464: dp3 r0.y, v7.xyzx, v7.xyzx
    let t277 = dot(v7.xyz, v7.xyz);
    r0i.y = bitcast<i32>(t277);
    // 465: rsq r0.y, r0.y
    let t278 = inverseSqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t278);
    // 466: mul r6.xyz, r0.y, v7.xyzx
    let t279 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * v7.xyz;
    r6.x = t279.x;
    r6.y = t279.y;
    r6.z = t279.z;
    // 467: mad r0.y, v7.y, r0.y, l(1.00000000e+00)
    let t280 = v7.y * bitcast<f32>(r0i.y) + 1.0;
    r0i.y = bitcast<i32>(t280);
    // 468: mul_sat r0.y, r0.y, l(5.00000000e-01)
    let t281 = saturate(bitcast<f32>(r0i.y) * 0.5);
    r0i.y = bitcast<i32>(t281);
    // 469: dp3 r0.z, r6.xyzx, r3.xyzx
    let t282 = dot(r6.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t282);
    // 470: mul r3.xyz, r6.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t283 = r6.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r3.x = t283.x;
    r3.y = t283.y;
    r3.z = t283.z;
    // 471: dp3 r2.y, r3.xyzx, r10.xyzx
    r2.y = dot(r3.xyz, r10.xyz);
    // 472: add r2.y, r2.y, l(6.00000024e-01)
    r2.y = r2.y + 0.6;
    // 473: mad_sat r2.y, r2.y, l(-4.16666651e+00), l(5.00000000e+00)
    r2.y = saturate(r2.y * -4.1666665 + 5.0);
    // 474: add_sat r2.z, r0.z, l(2.00000003e-01)
    r2.z = saturate(bitcast<f32>(r0i.z) + 0.2);
    // 475: mad r0.z, -r0.w, l(-5.00000000e-01), r0.z
    let t284 = (-bitcast<f32>(r0i.w)) * -0.5 + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t284);
    // 476: mad r0.w, -r0.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t285 = (-bitcast<f32>(r0i.w)) * -0.5 + 1.0;
    r0i.w = bitcast<i32>(t285);
    // 477: div r0.z, r0.z, r0.w
    let t286 = bitcast<f32>(r0i.z) / bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t286);
    // 478: add r0.w, r1.w, r2.z
    let t287 = bitcast<f32>(r1i.w) + r2.z;
    r0i.w = bitcast<i32>(t287);
    // 479: mul r0.w, r0.w, l(-4.00000006e-01)
    let t288 = bitcast<f32>(r0i.w) * -0.4;
    r0i.w = bitcast<i32>(t288);
    // 480: div r0.w, r0.w, r2.x
    let t289 = bitcast<f32>(r0i.w) / bitcast<f32>(r2i.x);
    r0i.w = bitcast<i32>(t289);
    // 481: add_sat r0.w, r0.w, l(4.00000006e-01)
    let t290 = saturate(bitcast<f32>(r0i.w) + 0.4);
    r0i.w = bitcast<i32>(t290);
    // 482: mul r0.w, r8.z, r0.w
    let t291 = r8.z * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t291);
    // 483: mad r1.w, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    let t292 = r8.x * 0.75 + 1.0;
    r1i.w = bitcast<i32>(t292);
    // 484: and r2.x, v11.x, l(1065353216)
    r2i.x = select(0i, -1i, front) & 1065353216i;
    // 485: mul r0.w, r0.w, r2.x
    let t293 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.x);
    r0i.w = bitcast<i32>(t293);
    // 486: mul r0.w, r3.w, r0.w
    let t294 = bitcast<f32>(r3i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t294);
    // 487: add r2.z, r3.w, l(5.00000000e-01)
    r2.z = bitcast<f32>(r3i.w) + 0.5;
    // 488: min r2.z, r2.z, l(1.00000000e+00)
    r2.z = min(r2.z, 1.0);
    // 489: mad r3.x, r0.w, r8.w, l(-5.00000000e-01)
    r3.x = bitcast<f32>(r0i.w) * r8.w + -0.5;
    // 490: mul r0.w, r8.w, r0.w
    let t295 = r8.w * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t295);
    // 491: mad r3.x, -r3.x, l(2.00000000e+00), l(1.00000000e+00)
    r3.x = (-r3.x) * 2.0 + 1.0;
    // 492: add r3.yzw, -r13.xxyz, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t296 = (-r13.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r3.y = t296.x;
    r3.z = t296.y;
    r3i.w = bitcast<i32>(t296.z);
    // 493: mad r3.xyz, -r3.x, r3.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t297 = (-r3.xxx) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r3.x = t297.x;
    r3.y = t297.y;
    r3.z = t297.z;
    // 494: add r3.w, r0.w, r0.w
    let t298 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r3i.w = bitcast<i32>(t298);
    // 495: lt r0.w, l(5.00000000e-01), r0.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r0i.w));
    // 496: mul r6.xyz, r13.xyzx, r3.w
    let t299 = r13.xyz * vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r6.x = t299.x;
    r6.y = t299.y;
    r6.z = t299.z;
    // 497: movc_sat r3.xyz, r0.w, r3.xyzx, r6.xyzx
    let t300 = saturate(select(r6.xyz, r3.xyz, (r0i.www != vec3<i32>(0i))));
    r3.x = t300.x;
    r3.y = t300.y;
    r3.z = t300.z;
    // 498: mad r1.xyz, r7.xyzx, r1.xyzx, r3.xyzx
    let t301 = r7.xyz * r1.xyz + r3.xyz;
    r1.x = t301.x;
    r1.y = t301.y;
    r1.z = t301.z;
    // 499: mul r0.w, r0.z, l(7.69230783e-01)
    let t302 = bitcast<f32>(r0i.z) * 0.7692308;
    r0i.w = bitcast<i32>(t302);
    // 500: add r0.z, r0.z, l(2.00000003e-01)
    let t303 = bitcast<f32>(r0i.z) + 0.2;
    r0i.z = bitcast<i32>(t303);
    // 501: mul r0.z, r0.z, l(7.69230783e-01)
    let t304 = bitcast<f32>(r0i.z) * 0.7692308;
    r0i.z = bitcast<i32>(t304);
    // 502: sample_indexable(texture2d) r0.z, r0.z, t7.xzyw, s9
    let t305 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), 0.0).y;
    r0i.z = bitcast<i32>(t305);
    // 503: mad_sat r0.z, r0.z, l(1.20000005e+00), l(-3.00000012e-01)
    let t306 = saturate(bitcast<f32>(r0i.z) * 1.2 + -0.3);
    r0i.z = bitcast<i32>(t306);
    // 504: sample_indexable(texture2d) r0.w, r0.w, t7.xzwy, s9
    let t307 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)), 0.0).y;
    r0i.w = bitcast<i32>(t307);
    // 505: mov_sat r0.w, r0.w
    let t308 = saturate(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t308);
    // 506: add r0.w, -r0.z, r0.w
    let t309 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t309);
    // 507: mad r0.z, r2.w, r0.w, r0.z
    let t310 = r2.w * bitcast<f32>(r0i.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t310);
    // 508: add r0.w, -r4.w, l(1.00000000e+00)
    let t311 = (-r4.w) + 1.0;
    r0i.w = bitcast<i32>(t311);
    // 509: max r0.y, r0.w, r0.y
    let t312 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t312);
    // 510: mul r0.y, r0.z, r0.y
    let t313 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t313);
    // 511: mul r0.y, r2.y, r0.y
    let t314 = r2.y * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t314);
    // 512: mul r0.y, r10.w, r0.y
    let t315 = r10.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t315);
    // 513: mul r0.y, r0.y, r0.y
    let t316 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t316);
    // 514: mul r0.y, r1.w, r0.y
    let t317 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t317);
    // 515: mul r0.y, r2.x, r0.y
    let t318 = bitcast<f32>(r2i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t318);
    // 516: mad r2.xyw, r13.xyxz, l(2.00000003e-01, 2.00000003e-01, 0.00000000e+00, 2.00000003e-01), l(2.00000003e-01, 2.00000003e-01, 0.00000000e+00, 2.00000003e-01)
    let t319 = r13.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r2i.x = bitcast<i32>(t319.x);
    r2.y = t319.y;
    r2.w = t319.z;
    // 517: mad r3.xyz, r13.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t320 = r13.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r3.x = t320.x;
    r3.y = t320.y;
    r3.z = t320.z;
    // 518: dp3 r0.z, r2.xywx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t321 = dot(vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.w), vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t321);
    // 519: add r6.xyz, -r2.xywx, r0.z
    let t322 = (-vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.w)) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r6.x = t322.x;
    r6.y = t322.y;
    r6.z = t322.z;
    // 520: mad r2.xyw, r6.xyxz, l(3.00000012e-01, 3.00000012e-01, 0.00000000e+00, 3.00000012e-01), r2.xyxw
    let t323 = r6.xyz * vec3<f32>(0.3, 0.3, 0.3) + vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.w);
    r2i.x = bitcast<i32>(t323.x);
    r2.y = t323.y;
    r2.w = t323.z;
    // 521: dp3 r0.z, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t324 = dot(r3.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t324);
    // 522: add r6.xyz, -r3.xyzx, r0.z
    let t325 = (-r3.xyz) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r6.x = t325.x;
    r6.y = t325.y;
    r6.z = t325.z;
    // 523: mad r3.xyz, r6.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r3.xyzx
    let t326 = r6.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r3.xyz;
    r3.x = t326.x;
    r3.y = t326.y;
    r3.z = t326.z;
    // 524: add r2.xyw, r2.xyxw, -r3.xyxz
    let t327 = vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.w) + (-r3.xyz);
    r2i.x = bitcast<i32>(t327.x);
    r2.y = t327.y;
    r2.w = t327.z;
    // 525: mad r2.xyw, r4.w, r2.xyxw, r3.xyxz
    let t328 = r4.www * vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.w) + r3.xyz;
    r2i.x = bitcast<i32>(t328.x);
    r2.y = t328.y;
    r2.w = t328.z;
    // 526: mul r0.yzw, r0.y, r2.xxyw
    let t329 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.w);
    r0i.y = bitcast<i32>(t329.x);
    r0i.z = bitcast<i32>(t329.y);
    r0i.w = bitcast<i32>(t329.z);
    // 527: mul r0.yzw, r2.z, r0.yyzw
    let t330 = r2.zzz * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t330.x);
    r0i.z = bitcast<i32>(t330.y);
    r0i.w = bitcast<i32>(t330.z);
    // 528: add r2.xyz, -cb0[20].xyzx, cb1[3].xyzx
    let t331 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r2i.x = bitcast<i32>(t331.x);
    r2.y = t331.y;
    r2.z = t331.z;
    // 529: dp3 r1.w, r2.xyzx, r2.xyzx
    let t332 = dot(vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z), vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z));
    r1i.w = bitcast<i32>(t332);
    // 530: sqrt r1.w, r1.w
    let t333 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t333);
    // 531: mad r1.w, r1.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t334 = bitcast<f32>(r1i.w) * -0.06666667 + 1.0;
    r1i.w = bitcast<i32>(t334);
    // 532: max r1.w, r1.w, l(0.00000000e+00)
    let t335 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t335);
    // 533: mul r0.yzw, r0.yyzw, r1.w
    let t336 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t336.x);
    r0i.z = bitcast<i32>(t336.y);
    r0i.w = bitcast<i32>(t336.z);
    // 534: mul r0.yzw, r8.w, r0.yyzw
    let t337 = r8.www * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t337.x);
    r0i.z = bitcast<i32>(t337.y);
    r0i.w = bitcast<i32>(t337.z);
    // 535: mul_sat r0.yzw, r0.yyzw, cb0[7].xxyz
    let t338 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * ac_light_color().xyz);
    r0i.y = bitcast<i32>(t338.x);
    r0i.z = bitcast<i32>(t338.y);
    r0i.w = bitcast<i32>(t338.z);
    // 536: add r0.yzw, r1.xxyz, r0.yyzw
    let t339 = r1.xyz + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t339.x);
    r0i.z = bitcast<i32>(t339.y);
    r0i.w = bitcast<i32>(t339.z);
    // 537: max r0.yzw, r0.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t340 = max(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.y = bitcast<i32>(t340.x);
    r0i.z = bitcast<i32>(t340.y);
    r0i.w = bitcast<i32>(t340.z);
    // 538: min r0.yzw, r0.yyzw, l(0.00000000e+00, 9.80000019e-01, 9.80000019e-01, 9.80000019e-01)
    let t341 = min(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(0.98, 0.98, 0.98));
    r0i.y = bitcast<i32>(t341.x);
    r0i.z = bitcast<i32>(t341.y);
    r0i.w = bitcast<i32>(t341.z);
    // 539: dp3 r1.x, r4.xyzx, r4.xyzx
    r1.x = dot(r4.xyz, r4.xyz);
    // 540: max r1.x, r1.x, l(1.17549435e-38)
    r1.x = max(r1.x, 1.1754944e-38);
    // 541: rsq r1.x, r1.x
    r1.x = inverseSqrt(r1.x);
    // 542: mul r1.xyz, r1.x, r4.xyzx
    let t342 = r1.xxx * r4.xyz;
    r1.x = t342.x;
    r1.y = t342.y;
    r1.z = t342.z;
    // 543: dp3 r1.x, -r1.xyzx, r10.xyzx
    r1.x = dot((-r1.xyz), r10.xyz);
    // 544: dp3 r1.y, v9.xyzx, r10.xyzx
    r1.y = dot(v9.xyz, r10.xyz);
    // 545: max r0.x, r0.x, r1.y
    let t343 = max(bitcast<f32>(r0i.x), r1.y);
    r0i.x = bitcast<i32>(t343);
    // 546: add r0.x, r0.x, l(5.00000000e-01)
    let t344 = bitcast<f32>(r0i.x) + 0.5;
    r0i.x = bitcast<i32>(t344);
    // 547: add_sat r0.x, -r0.x, l(1.00000000e+00)
    let t345 = saturate((-bitcast<f32>(r0i.x)) + 1.0);
    r0i.x = bitcast<i32>(t345);
    // 548: mul r0.x, r0.x, r5.w
    let t346 = bitcast<f32>(r0i.x) * r5.w;
    r0i.x = bitcast<i32>(t346);
    // 549: add_sat r1.x, r1.x, l(2.50000000e-01)
    r1.x = saturate(r1.x + 0.25);
    // 550: mul r1.x, r1.x, cb3[16].y
    r1.x = r1.x * m.ext[16].y;
    // 551: dp3 r1.y, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r1.y = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 552: add r1.yzw, r1.y, -cb0[7].xxyz
    let t347 = r1.yyy + (-ac_light_color().xyz);
    r1.y = t347.x;
    r1.z = t347.y;
    r1i.w = bitcast<i32>(t347.z);
    // 553: mad_sat r1.yzw, r1.yyzw, l(0.00000000e+00, -5.00000000e-01, -5.00000000e-01, -5.00000000e-01), cb0[7].xxyz
    let t348 = saturate(vec3<f32>(r1.y, r1.z, bitcast<f32>(r1i.w)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r1.y = t348.x;
    r1.z = t348.y;
    r1i.w = bitcast<i32>(t348.z);
    // 554: mul r1.xyz, r1.yzwy, r1.x
    let t349 = vec3<f32>(r1.y, r1.z, bitcast<f32>(r1i.w)) * r1.xxx;
    r1.x = t349.x;
    r1.y = t349.y;
    r1.z = t349.z;
    // 555: dp3 r1.w, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t350 = dot(r5.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t350);
    // 556: add r2.xyz, -r5.xyzx, r1.w
    let t351 = (-r5.xyz) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r2i.x = bitcast<i32>(t351.x);
    r2.y = t351.y;
    r2.z = t351.z;
    // 557: add_sat r2.xyz, -r2.xyzx, r5.xyzx
    let t352 = saturate((-vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z)) + r5.xyz);
    r2i.x = bitcast<i32>(t352.x);
    r2.y = t352.y;
    r2.z = t352.z;
    // 558: mul r1.xyz, r1.xyzx, r2.xyzx
    let t353 = r1.xyz * vec3<f32>(bitcast<f32>(r2i.x), r2.y, r2.z);
    r1.x = t353.x;
    r1.y = t353.y;
    r1.z = t353.z;
    // 559: mad r0.xyz, r1.xyzx, r0.x, r0.yzwy
    let t354 = r1.xyz * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t354.x);
    r0i.y = bitcast<i32>(t354.y);
    r0i.z = bitcast<i32>(t354.z);
    // 560: mul o0.xyz, r0.xyzx, cb3[1].xyzx
    let t355 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * m.ext[1].xyz;
    o0.x = t355.x;
    o0.y = t355.y;
    o0.z = t355.z;
    // 561: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t356 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t356.x;
    r0i.z = t356.y;
    // 562: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 563: mul r0.xyz, r0.xyzx, v1.xywx
    let t357 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t357.x);
    r0i.y = bitcast<i32>(t357.y);
    r0i.z = bitcast<i32>(t357.z);
    // 564: mul r0.w, r0.y, l(5.00000000e-01)
    let t358 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t358);
    // 565: add r0.xy, r0.z, r0.xwxx
    let t359 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t359.x);
    r0i.y = bitcast<i32>(t359.y);
    // 566: div r0.xy, r0.xyxx, v1.w
    let t360 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t360.x);
    r0i.y = bitcast<i32>(t360.y);
    // 567: mad r0.z, -r0.y, cb0[22].y, cb0[22].y
    let t361 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.z = bitcast<i32>(t361);
    // 568: mul r0.xy, r0.xyxx, cb0[22].xyxx
    let t362 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t362.x);
    r0i.y = bitcast<i32>(t362.y);
    // 569: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 570: movc r0.y, r0.w, r0.z, r0.y
    r0i.y = select(r0i.y, r0i.z, (r0i.w != i32(0i)));
    // 571: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t363 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t363.x);
    r0i.y = bitcast<i32>(t363.y);
    // 572: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 573: frc r0.y, |r0.y|
    let t364 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t364);
    // 574: movc r0.y, r0.z, r0.y, -r0.y
    let t365 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t365);
    // 575: mul r0.y, r0.y, l(4.00000000e+00)
    let t366 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t366);
    // 576: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 577: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 578: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 579: frc r0.x, |r0.x|
    let t367 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t367);
    // 580: movc r0.x, r0.z, r0.x, -r0.x
    let t368 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t368);
    // 581: mul r0.x, r0.x, l(4.00000000e+00)
    let t369 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t369);
    // 582: ftoi r0.x, r0.x
    r0i.x = i32(bitcast<f32>(r0i.x));
    // 583: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 584: mul r0.x, l(6.25000000e-02), icb[r0.x + 0].x
    let t370 = 0.0625 * ac_nail_line_icb[r0i.x + 0].x;
    r0i.x = bitcast<i32>(t370);
    // 585: mul_sat r0.y, cb3[16].x, l(1.00001001e+00)
    let t371 = saturate(m.ext[16].x * 1.00001);
    r0i.y = bitcast<i32>(t371);
    // 586: ge r0.x, r0.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 587: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 588: mad r0.yz, v5.xxyx, cb3[14].xxyx, cb3[14].zzwz
    let t372 = v5.xy * m.ext[14].xy + m.ext[14].zw;
    r0i.y = bitcast<i32>(t372.x);
    r0i.z = bitcast<i32>(t372.y);
    // 589: sample_indexable(texture2d) r0.y, r0.yzyy, t8.xzyw, s1
    let t373 = ac_sample(over4_tex, 8u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).z;
    r0i.y = bitcast<i32>(t373);
    // 590: add r0.y, -r0.y, l(1.00000000e+00)
    let t374 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t374);
    // 591: mul r0.y, r0.y, cb3[16].z
    let t375 = bitcast<f32>(r0i.y) * m.ext[16].z;
    r0i.y = bitcast<i32>(t375);
    // 592: round_pi r0.y, r0.y
    let t376 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t376);
    // 593: mul r0.x, r0.y, r0.x
    let t377 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t377);
    // 594: add r0.y, v5.z, -cb0[21].y
    let t378 = v5.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r0i.y = bitcast<i32>(t378);
    // 595: add r0.y, r0.y, l(-5.00000000e+00)
    let t379 = bitcast<f32>(r0i.y) + -5.0;
    r0i.y = bitcast<i32>(t379);
    // 596: mul_sat r0.y, r0.y, l(1.00000001e-01)
    let t380 = saturate(bitcast<f32>(r0i.y) * 0.1);
    r0i.y = bitcast<i32>(t380);
    // 597: add r0.y, -r0.y, l(1.00000000e+00)
    let t381 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t381);
    // 598: min o0.w, r0.x, r0.y
    let t382 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    o0.w = t382;
    // 599: ret
    return o0;
}

// Its caster cuts nothing.
fn ac_cut(i: VsOut) {
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_nail_line(i, false, ac_main_shadow(i));
}
