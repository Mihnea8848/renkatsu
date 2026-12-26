// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/acs_alpha, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_acs_alpha_t_icb = array<vec4<f32>, 19>(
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
fn ac_acs_alpha_t(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 69: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 70: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0.z = t1.y;
    r0i.w = bitcast<i32>(t1.z);
    // 71: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 72: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 73: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0.z = t4.y;
    r0i.w = bitcast<i32>(t4.z);
    // 74: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 75: movc r1.y, r0.x, r0.z, cb0[65].z
    r1.y = select(ac_view_col(1).z, r0.z, (r0i.x != i32(0i)));
    // 76: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 77: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0.z = bitcast<f32>(t5.y);
    // 78: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 79: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), r0.z) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0.z = t6.z;
    // 80: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 81: add r0.xy, r0.z, r0.xwxx
    let t8 = r0.zz + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 82: mul r0.zw, cb4[25].yyyw, cb4[25].xxxz
    let t9 = m.color2.yw * m.color2.xz;
    r0.z = t9.x;
    r0i.w = bitcast<i32>(t9.y);
    // 83: add r1.w, -cb4[26].x, cb4[26].y
    r1.w = (-m.color3.x) + m.color3.y;
    // 84: mad r0.zw, r0.zzzw, r1.w, cb4[26].x
    let t10 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * r1.ww + m.color3.xx;
    r0.z = t10.x;
    r0i.w = bitcast<i32>(t10.y);
    // 85: add r2.x, cb4[27].x, l(-5.00000000e-01)
    r2.x = m.shadow.x + -0.5;
    // 86: mul r2.x, r2.x, l(6.28318548e+00)
    r2.x = r2.x * 6.2831855;
    // 87: sincos r2.x, r3.x, r2.x
    let sc87_sin = sin(r2.x);
    let sc87_cos = cos(r2.x);
    r2.x = sc87_sin;
    r3.x = sc87_cos;
    // 88: add r2.yz, cb4[26].zzwz, cb4[26].zzwz
    let t11 = m.color3.zw + m.color3.zw;
    r2i.y = bitcast<i32>(t11.x);
    r2.z = t11.y;
    // 89: mad r2.yz, v5.xxyx, r0.zzwz, r2.yyzy
    let t12 = v5.xy * vec2<f32>(r0.z, bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r2i.y), r2.z);
    r2i.y = bitcast<i32>(t12.x);
    r2.z = t12.y;
    // 90: add r2.yz, r2.yyzy, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t13 = vec2<f32>(bitcast<f32>(r2i.y), r2.z) + vec2<f32>(-1.0, -1.0);
    r2i.y = bitcast<i32>(t13.x);
    r2.z = t13.y;
    // 91: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01), r2.yyyz
    let t14 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r2i.y), r2.z);
    r0.z = t14.x;
    r0i.w = bitcast<i32>(t14.y);
    // 92: mov r4.x, -r2.x
    r4.x = (-r2.x);
    // 93: mov r4.y, r3.x
    r4.y = r3.x;
    // 94: mov r4.z, r2.x
    r4.z = r2.x;
    // 95: dp2 r2.x, r0.zwzz, r4.yzyy
    r2.x = dot(vec2<f32>(r0.z, bitcast<f32>(r0i.w)), r4.yz);
    // 96: dp2 r2.y, r0.zwzz, r4.xyxx
    let t15 = dot(vec2<f32>(r0.z, bitcast<f32>(r0i.w)), r4.xy);
    r2i.y = bitcast<i32>(t15);
    // 97: add r0.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t16 = vec2<f32>(r2.x, bitcast<f32>(r2i.y)) + vec2<f32>(0.5, 0.5);
    r0.z = t16.x;
    r0i.w = bitcast<i32>(t16.y);
    // 98: mov_sat r2.xy, r0.zwzz
    let t17 = saturate(vec2<f32>(r0.z, bitcast<f32>(r0i.w)));
    r2.x = t17.x;
    r2i.y = bitcast<i32>(t17.y);
    // 99: frc r2.xy, r2.xyxx
    let t18 = fract(vec2<f32>(r2.x, bitcast<f32>(r2i.y)));
    r2.x = t18.x;
    r2i.y = bitcast<i32>(t18.y);
    // 100: add r2.xy, -r0.zwzz, r2.xyxx
    let t19 = (-vec2<f32>(r0.z, bitcast<f32>(r0i.w))) + vec2<f32>(r2.x, bitcast<f32>(r2i.y));
    r2.x = t19.x;
    r2i.y = bitcast<i32>(t19.y);
    // 101: mad r0.zw, cb4[27].y, r2.xxxy, r0.zzzw
    let t20 = m.shadow.yy * vec2<f32>(r2.x, bitcast<f32>(r2i.y)) + vec2<f32>(r0.z, bitcast<f32>(r0i.w));
    r0.z = t20.x;
    r0i.w = bitcast<i32>(t20.y);
    // 102: round_pi r2.xy, r0.zwzz
    let t21 = ceil(vec2<f32>(r0.z, bitcast<f32>(r0i.w)));
    r2.x = t21.x;
    r2i.y = bitcast<i32>(t21.y);
    // 103: min r2.x, r2.y, r2.x
    r2.x = min(bitcast<f32>(r2i.y), r2.x);
    // 104: add r2.x, r2.x, l(-1.00000000e+00)
    r2.x = r2.x + -1.0;
    // 105: mad r2.x, cb4[27].y, r2.x, l(1.00000000e+00)
    r2.x = m.shadow.y * r2.x + 1.0;
    // 106: sample_indexable(texture2d) r3.xyzw, r0.zwzz, t0.xyzw, s1
    let t22 = ac_sample(over5_tex, 9u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r3.x = t22.x;
    r3.y = t22.y;
    r3i.z = bitcast<i32>(t22.z);
    r3i.w = bitcast<i32>(t22.w);
    // 107: mad r0.zw, v5.xxxy, cb4[1].xxxy, cb4[1].zzzw
    let t23 = v5.xy * m.ext[1].xy + m.ext[1].zw;
    r0.z = t23.x;
    r0i.w = bitcast<i32>(t23.y);
    // 108: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t1.xyzw, s2
    r4 = ac_sample(color_mask_tex, 1u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    // 109: mul r0.z, r2.x, r3.w
    r0.z = r2.x * bitcast<f32>(r3i.w);
    // 110: lt r0.w, r4.w, l(5.00000000e-01)
    r0i.w = select(i32(0i), i32(-1i), r4.w < 0.5);
    // 111: movc r0.w, r0.w, l(0), l(1.00000000e+00)
    r0i.w = select(bitcast<i32>(1.0), 0i, (r0i.w != i32(0i)));
    // 112: mul r0.z, r0.w, r0.z
    r0.z = bitcast<f32>(r0i.w) * r0.z;
    // 113: mul r2.x, r0.z, cb4[8].w
    r2.x = r0.z * m.ext[8].w;
    // 114: mad r2.yzw, cb4[8].xxyz, r3.xxyz, -cb4[9].xxyz
    let t24 = m.ext[8].xyz * vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)) + (-m.ext[9].xyz);
    r2i.y = bitcast<i32>(t24.x);
    r2.z = t24.y;
    r2i.w = bitcast<i32>(t24.z);
    // 115: mad r2.xyz, r2.x, r2.yzwy, cb4[9].xyzx
    let t25 = r2.xxx * vec3<f32>(bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w)) + m.ext[9].xyz;
    r2.x = t25.x;
    r2i.y = bitcast<i32>(t25.y);
    r2.z = t25.z;
    // 116: ge r2.w, r3.y, r3.z
    r2i.w = select(i32(0i), i32(-1i), r3.y >= bitcast<f32>(r3i.z));
    // 117: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 118: add r5.xy, -r3.zyzz, r3.yzyy
    let t26 = (-vec2<f32>(bitcast<f32>(r3i.z), r3.y)) + vec2<f32>(r3.y, bitcast<f32>(r3i.z));
    r5.x = t26.x;
    r5.y = t26.y;
    // 119: mad r5.xy, r2.w, r5.xyxx, r3.zyzz
    let t27 = vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r5.xy + vec2<f32>(bitcast<f32>(r3i.z), r3.y);
    r5.x = t27.x;
    r5.y = t27.y;
    // 120: ge r2.w, r3.x, r5.x
    r2i.w = select(i32(0i), i32(-1i), r3.x >= r5.x);
    // 121: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 122: mov r5.z, r3.x
    r5.z = r3.x;
    // 123: add r6.xyz, -r5.xyzx, r5.zyxz
    let t28 = (-r5.xyz) + r5.zyx;
    r6i.x = bitcast<i32>(t28.x);
    r6i.y = bitcast<i32>(t28.y);
    r6i.z = bitcast<i32>(t28.z);
    // 124: mad r5.xyz, r2.w, r6.xyzx, r5.xyzx
    let t29 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + r5.xyz;
    r5.x = t29.x;
    r5.y = t29.y;
    r5.z = t29.z;
    // 125: min r2.w, r5.y, r5.z
    let t30 = min(r5.y, r5.z);
    r2i.w = bitcast<i32>(t30);
    // 126: add r2.w, -r2.w, r5.x
    let t31 = (-bitcast<f32>(r2i.w)) + r5.x;
    r2i.w = bitcast<i32>(t31);
    // 127: add r3.w, r5.x, l(1.00000001e-10)
    let t32 = r5.x + 1.0e-10;
    r3i.w = bitcast<i32>(t32);
    // 128: div r2.w, r2.w, r3.w
    let t33 = bitcast<f32>(r2i.w) / bitcast<f32>(r3i.w);
    r2i.w = bitcast<i32>(t33);
    // 129: mad_sat r2.w, r2.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t34 = saturate(bitcast<f32>(r2i.w) * 10.0 + -0.05);
    r2i.w = bitcast<i32>(t34);
    // 130: mul r2.w, r2.w, cb4[8].w
    let t35 = bitcast<f32>(r2i.w) * m.ext[8].w;
    r2i.w = bitcast<i32>(t35);
    // 131: mul r0.z, r0.z, r2.w
    r0.z = r0.z * bitcast<f32>(r2i.w);
    // 132: add r3.xyz, -r2.xyzx, r3.xyzx
    let t36 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z));
    r3.x = t36.x;
    r3.y = t36.y;
    r3i.z = bitcast<i32>(t36.z);
    // 133: mad r2.xyz, r0.z, r3.xyzx, r2.xyzx
    let t37 = r0.zzz * vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r2.x = t37.x;
    r2i.y = bitcast<i32>(t37.y);
    r2.z = t37.z;
    // 134: add r2.xyz, r2.xyzx, -cb4[14].xyzx
    let t38 = vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) + (-m.ext[14].xyz);
    r2.x = t38.x;
    r2i.y = bitcast<i32>(t38.y);
    r2.z = t38.z;
    // 135: add r2.w, cb4[9].w, -cb4[14].w
    let t39 = m.ext[9].w + (-m.ext[14].w);
    r2i.w = bitcast<i32>(t39);
    // 136: mad r2.xyzw, r4.x, r2.xyzw, cb4[14].xyzw
    let t40 = r4.xxxx * vec4<f32>(r2.x, bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w)) + m.ext[14].xyzw;
    r2.x = t40.x;
    r2i.y = bitcast<i32>(t40.y);
    r2.z = t40.z;
    r2i.w = bitcast<i32>(t40.w);
    // 137: mul r3.xy, cb4[25].xzxx, cb4[27].zwzz
    let t41 = m.color2.xz * m.shadow.zw;
    r3.x = t41.x;
    r3.y = t41.y;
    // 138: mad r3.xy, r3.xyxx, r1.w, cb4[26].x
    let t42 = r3.xy * r1.ww + m.color3.xx;
    r3.x = t42.x;
    r3.y = t42.y;
    // 139: add r0.z, cb4[28].z, l(-5.00000000e-01)
    r0.z = m.over1.z + -0.5;
    // 140: mul r0.z, r0.z, l(6.28318548e+00)
    r0.z = r0.z * 6.2831855;
    // 141: sincos r4.x, r5.x, r0.z
    let sc141_sin = sin(r0.z);
    let sc141_cos = cos(r0.z);
    r4.x = sc141_sin;
    r5.x = sc141_cos;
    // 142: add r3.zw, cb4[28].xxxy, cb4[28].xxxy
    let t43 = m.over1.xy + m.over1.xy;
    r3i.z = bitcast<i32>(t43.x);
    r3i.w = bitcast<i32>(t43.y);
    // 143: mad r3.zw, v5.xxxy, r3.xxxy, r3.zzzw
    let t44 = v5.xy * r3.xy + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.z = bitcast<i32>(t44.x);
    r3i.w = bitcast<i32>(t44.y);
    // 144: add r3.zw, r3.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t45 = vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec2<f32>(-1.0, -1.0);
    r3i.z = bitcast<i32>(t45.x);
    r3i.w = bitcast<i32>(t45.y);
    // 145: mad r3.xy, r3.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r3.zwzz
    let t46 = r3.xy * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3.x = t46.x;
    r3.y = t46.y;
    // 146: mov r6.x, -r4.x
    let t47 = (-r4.x);
    r6i.x = bitcast<i32>(t47);
    // 147: mov r6.y, r5.x
    r6i.y = bitcast<i32>(r5.x);
    // 148: mov r6.z, r4.x
    r6i.z = bitcast<i32>(r4.x);
    // 149: dp2 r5.x, r3.xyxx, r6.yzyy
    r5.x = dot(r3.xy, vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    // 150: dp2 r5.y, r3.xyxx, r6.xyxx
    r5.y = dot(r3.xy, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    // 151: add r3.xy, r5.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t48 = r5.xy + vec2<f32>(0.5, 0.5);
    r3.x = t48.x;
    r3.y = t48.y;
    // 152: mov_sat r3.zw, r3.xxxy
    let t49 = saturate(r3.xy);
    r3i.z = bitcast<i32>(t49.x);
    r3i.w = bitcast<i32>(t49.y);
    // 153: frc r3.zw, r3.zzzw
    let t50 = fract(vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r3i.z = bitcast<i32>(t50.x);
    r3i.w = bitcast<i32>(t50.y);
    // 154: add r3.zw, -r3.xxxy, r3.zzzw
    let t51 = (-r3.xy) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.z = bitcast<i32>(t51.x);
    r3i.w = bitcast<i32>(t51.y);
    // 155: mad r3.xy, cb4[28].w, r3.zwzz, r3.xyxx
    let t52 = m.over1.ww * vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + r3.xy;
    r3.x = t52.x;
    r3.y = t52.y;
    // 156: round_pi r3.zw, r3.xxxy
    let t53 = ceil(r3.xy);
    r3i.z = bitcast<i32>(t53.x);
    r3i.w = bitcast<i32>(t53.y);
    // 157: min r0.z, r3.w, r3.z
    r0.z = min(bitcast<f32>(r3i.w), bitcast<f32>(r3i.z));
    // 158: add r0.z, r0.z, l(-1.00000000e+00)
    r0.z = r0.z + -1.0;
    // 159: mad r0.z, cb4[28].w, r0.z, l(1.00000000e+00)
    r0.z = m.over1.w * r0.z + 1.0;
    // 160: sample_indexable(texture2d) r3.xyzw, r3.xyxx, t2.xyzw, s3
    let t54 = ac_sample(over6_tex, 10u, r3.xy, vec4<f32>(0.0)).xyzw;
    r3.x = t54.x;
    r3.y = t54.y;
    r3i.z = bitcast<i32>(t54.z);
    r3i.w = bitcast<i32>(t54.w);
    // 161: mul r0.z, r0.z, r3.w
    r0.z = r0.z * bitcast<f32>(r3i.w);
    // 162: mul r0.z, r0.w, r0.z
    r0.z = bitcast<f32>(r0i.w) * r0.z;
    // 163: mul r3.w, r0.z, cb4[15].w
    let t55 = r0.z * m.ext[15].w;
    r3i.w = bitcast<i32>(t55);
    // 164: mad r5.xyz, cb4[15].xyzx, r3.xyzx, -cb4[7].xyzx
    let t56 = m.ext[15].xyz * vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)) + (-m.ext[7].xyz);
    r5.x = t56.x;
    r5.y = t56.y;
    r5.z = t56.z;
    // 165: mad r5.xyz, r3.w, r5.xyzx, cb4[7].xyzx
    let t57 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r5.xyz + m.ext[7].xyz;
    r5.x = t57.x;
    r5.y = t57.y;
    r5.z = t57.z;
    // 166: ge r3.w, r3.y, r3.z
    r3i.w = select(i32(0i), i32(-1i), r3.y >= bitcast<f32>(r3i.z));
    // 167: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 168: add r4.xw, -r3.zzzy, r3.yyyz
    let t58 = (-vec2<f32>(bitcast<f32>(r3i.z), r3.y)) + vec2<f32>(r3.y, bitcast<f32>(r3i.z));
    r4.x = t58.x;
    r4.w = t58.y;
    // 169: mad r6.xy, r3.w, r4.xwxx, r3.zyzz
    let t59 = vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r4.xw + vec2<f32>(bitcast<f32>(r3i.z), r3.y);
    r6i.x = bitcast<i32>(t59.x);
    r6i.y = bitcast<i32>(t59.y);
    // 170: ge r3.w, r3.x, r6.x
    r3i.w = select(i32(0i), i32(-1i), r3.x >= bitcast<f32>(r6i.x));
    // 171: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 172: mov r6.z, r3.x
    r6i.z = bitcast<i32>(r3.x);
    // 173: add r7.xyz, -r6.xyzx, r6.zyxz
    let t60 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.y), bitcast<f32>(r6i.x));
    r7i.x = bitcast<i32>(t60.x);
    r7i.y = bitcast<i32>(t60.y);
    r7i.z = bitcast<i32>(t60.z);
    // 174: mad r6.xyz, r3.w, r7.xyzx, r6.xyzx
    let t61 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t61.x);
    r6i.y = bitcast<i32>(t61.y);
    r6i.z = bitcast<i32>(t61.z);
    // 175: min r3.w, r6.y, r6.z
    let t62 = min(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.w = bitcast<i32>(t62);
    // 176: add r3.w, -r3.w, r6.x
    let t63 = (-bitcast<f32>(r3i.w)) + bitcast<f32>(r6i.x);
    r3i.w = bitcast<i32>(t63);
    // 177: add r4.x, r6.x, l(1.00000001e-10)
    r4.x = bitcast<f32>(r6i.x) + 1.0e-10;
    // 178: div r3.w, r3.w, r4.x
    let t64 = bitcast<f32>(r3i.w) / r4.x;
    r3i.w = bitcast<i32>(t64);
    // 179: mad_sat r3.w, r3.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t65 = saturate(bitcast<f32>(r3i.w) * 10.0 + -0.05);
    r3i.w = bitcast<i32>(t65);
    // 180: mul r3.w, r3.w, cb4[15].w
    let t66 = bitcast<f32>(r3i.w) * m.ext[15].w;
    r3i.w = bitcast<i32>(t66);
    // 181: mul r0.z, r0.z, r3.w
    r0.z = r0.z * bitcast<f32>(r3i.w);
    // 182: add r3.xyz, r3.xyzx, -r5.xyzx
    let t67 = vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)) + (-r5.xyz);
    r3.x = t67.x;
    r3.y = t67.y;
    r3i.z = bitcast<i32>(t67.z);
    // 183: mad r3.xyz, r0.z, r3.xyzx, r5.xyzx
    let t68 = r0.zzz * vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)) + r5.xyz;
    r3.x = t68.x;
    r3.y = t68.y;
    r3i.z = bitcast<i32>(t68.z);
    // 184: add r3.xyz, -r2.xyzx, r3.xyzx
    let t69 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z));
    r3.x = t69.x;
    r3.y = t69.y;
    r3i.z = bitcast<i32>(t69.z);
    // 185: add r3.w, -r2.w, cb4[7].w
    let t70 = (-bitcast<f32>(r2i.w)) + m.ext[7].w;
    r3i.w = bitcast<i32>(t70);
    // 186: mad r2.xyzw, r4.y, r3.xyzw, r2.xyzw
    let t71 = r4.yyyy * vec4<f32>(r3.x, r3.y, bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec4<f32>(r2.x, bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w));
    r2.x = t71.x;
    r2i.y = bitcast<i32>(t71.y);
    r2.z = t71.z;
    r2i.w = bitcast<i32>(t71.w);
    // 187: mul r3.xy, cb4[25].xzxx, cb4[29].xyxx
    let t72 = m.color2.xz * m.over2.xy;
    r3.x = t72.x;
    r3.y = t72.y;
    // 188: mad r3.xy, r3.xyxx, r1.w, cb4[26].x
    let t73 = r3.xy * r1.ww + m.color3.xx;
    r3.x = t73.x;
    r3.y = t73.y;
    // 189: add r0.z, cb4[29].w, l(-5.00000000e-01)
    r0.z = m.over2.w + -0.5;
    // 190: mul r0.z, r0.z, l(6.28318548e+00)
    r0.z = r0.z * 6.2831855;
    // 191: sincos r4.x, r5.x, r0.z
    let sc191_sin = sin(r0.z);
    let sc191_cos = cos(r0.z);
    r4.x = sc191_sin;
    r5.x = sc191_cos;
    // 192: mov r6.x, cb4[22].w
    r6i.x = bitcast<i32>(m.ext[22].w);
    // 193: mov r6.y, cb4[29].z
    r6i.y = bitcast<i32>(m.over2.z);
    // 194: add r3.zw, r6.xxxy, r6.xxxy
    let t74 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y));
    r3i.z = bitcast<i32>(t74.x);
    r3i.w = bitcast<i32>(t74.y);
    // 195: mad r3.zw, v5.xxxy, r3.xxxy, r3.zzzw
    let t75 = v5.xy * r3.xy + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.z = bitcast<i32>(t75.x);
    r3i.w = bitcast<i32>(t75.y);
    // 196: add r3.zw, r3.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t76 = vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec2<f32>(-1.0, -1.0);
    r3i.z = bitcast<i32>(t76.x);
    r3i.w = bitcast<i32>(t76.y);
    // 197: mad r3.xy, r3.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r3.zwzz
    let t77 = r3.xy * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3.x = t77.x;
    r3.y = t77.y;
    // 198: mov r6.x, -r4.x
    let t78 = (-r4.x);
    r6i.x = bitcast<i32>(t78);
    // 199: mov r6.y, r5.x
    r6i.y = bitcast<i32>(r5.x);
    // 200: mov r6.z, r4.x
    r6i.z = bitcast<i32>(r4.x);
    // 201: dp2 r4.x, r3.xyxx, r6.yzyy
    r4.x = dot(r3.xy, vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    // 202: dp2 r4.y, r3.xyxx, r6.xyxx
    r4.y = dot(r3.xy, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    // 203: add r3.xy, r4.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t79 = r4.xy + vec2<f32>(0.5, 0.5);
    r3.x = t79.x;
    r3.y = t79.y;
    // 204: mov_sat r3.zw, r3.xxxy
    let t80 = saturate(r3.xy);
    r3i.z = bitcast<i32>(t80.x);
    r3i.w = bitcast<i32>(t80.y);
    // 205: frc r3.zw, r3.zzzw
    let t81 = fract(vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r3i.z = bitcast<i32>(t81.x);
    r3i.w = bitcast<i32>(t81.y);
    // 206: add r3.zw, -r3.xxxy, r3.zzzw
    let t82 = (-r3.xy) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.z = bitcast<i32>(t82.x);
    r3i.w = bitcast<i32>(t82.y);
    // 207: mad r3.xy, cb4[23].x, r3.zwzz, r3.xyxx
    let t83 = m.ext[23].xx * vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + r3.xy;
    r3.x = t83.x;
    r3.y = t83.y;
    // 208: round_pi r3.zw, r3.xxxy
    let t84 = ceil(r3.xy);
    r3i.z = bitcast<i32>(t84.x);
    r3i.w = bitcast<i32>(t84.y);
    // 209: min r0.z, r3.w, r3.z
    r0.z = min(bitcast<f32>(r3i.w), bitcast<f32>(r3i.z));
    // 210: add r0.z, r0.z, l(-1.00000000e+00)
    r0.z = r0.z + -1.0;
    // 211: mad r0.z, cb4[23].x, r0.z, l(1.00000000e+00)
    r0.z = m.ext[23].x * r0.z + 1.0;
    // 212: sample_indexable(texture2d) r3.xyzw, r3.xyxx, t3.xyzw, s4
    let t85 = ac_sample(over7_tex, 11u, r3.xy, vec4<f32>(0.0)).xyzw;
    r3.x = t85.x;
    r3.y = t85.y;
    r3i.z = bitcast<i32>(t85.z);
    r3i.w = bitcast<i32>(t85.w);
    // 213: mul r0.z, r0.z, r3.w
    r0.z = r0.z * bitcast<f32>(r3i.w);
    // 214: mul r0.z, r0.w, r0.z
    r0.z = bitcast<f32>(r0i.w) * r0.z;
    // 215: mul r0.w, r0.z, cb4[12].w
    let t86 = r0.z * m.ext[12].w;
    r0i.w = bitcast<i32>(t86);
    // 216: mad r4.xyw, cb4[12].xyxz, r3.xyxz, -cb4[10].xyxz
    let t87 = m.ext[12].xyz * vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)) + (-m.ext[10].xyz);
    r4.x = t87.x;
    r4.y = t87.y;
    r4.w = t87.z;
    // 217: mad r4.xyw, r0.w, r4.xyxw, cb4[10].xyxz
    let t88 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r4.xyw + m.ext[10].xyz;
    r4.x = t88.x;
    r4.y = t88.y;
    r4.w = t88.z;
    // 218: ge r0.w, r3.y, r3.z
    r0i.w = select(i32(0i), i32(-1i), r3.y >= bitcast<f32>(r3i.z));
    // 219: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 220: add r5.xy, -r3.zyzz, r3.yzyy
    let t89 = (-vec2<f32>(bitcast<f32>(r3i.z), r3.y)) + vec2<f32>(r3.y, bitcast<f32>(r3i.z));
    r5.x = t89.x;
    r5.y = t89.y;
    // 221: mad r5.xy, r0.w, r5.xyxx, r3.zyzz
    let t90 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xy + vec2<f32>(bitcast<f32>(r3i.z), r3.y);
    r5.x = t90.x;
    r5.y = t90.y;
    // 222: ge r0.w, r3.x, r5.x
    r0i.w = select(i32(0i), i32(-1i), r3.x >= r5.x);
    // 223: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 224: mov r5.z, r3.x
    r5.z = r3.x;
    // 225: add r6.xyz, -r5.xyzx, r5.zyxz
    let t91 = (-r5.xyz) + r5.zyx;
    r6i.x = bitcast<i32>(t91.x);
    r6i.y = bitcast<i32>(t91.y);
    r6i.z = bitcast<i32>(t91.z);
    // 226: mad r5.xyz, r0.w, r6.xyzx, r5.xyzx
    let t92 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + r5.xyz;
    r5.x = t92.x;
    r5.y = t92.y;
    r5.z = t92.z;
    // 227: min r0.w, r5.y, r5.z
    let t93 = min(r5.y, r5.z);
    r0i.w = bitcast<i32>(t93);
    // 228: add r0.w, -r0.w, r5.x
    let t94 = (-bitcast<f32>(r0i.w)) + r5.x;
    r0i.w = bitcast<i32>(t94);
    // 229: add r1.w, r5.x, l(1.00000001e-10)
    r1.w = r5.x + 1.0e-10;
    // 230: div r0.w, r0.w, r1.w
    let t95 = bitcast<f32>(r0i.w) / r1.w;
    r0i.w = bitcast<i32>(t95);
    // 231: mad_sat r0.w, r0.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t96 = saturate(bitcast<f32>(r0i.w) * 10.0 + -0.05);
    r0i.w = bitcast<i32>(t96);
    // 232: mul r0.w, r0.w, cb4[12].w
    let t97 = bitcast<f32>(r0i.w) * m.ext[12].w;
    r0i.w = bitcast<i32>(t97);
    // 233: mul r0.z, r0.z, r0.w
    r0.z = r0.z * bitcast<f32>(r0i.w);
    // 234: add r3.xyz, r3.xyzx, -r4.xywx
    let t98 = vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)) + (-r4.xyw);
    r3.x = t98.x;
    r3.y = t98.y;
    r3i.z = bitcast<i32>(t98.z);
    // 235: mad r3.xyz, r0.z, r3.xyzx, r4.xywx
    let t99 = r0.zzz * vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)) + r4.xyw;
    r3.x = t99.x;
    r3.y = t99.y;
    r3i.z = bitcast<i32>(t99.z);
    // 236: add r3.xyz, -r2.xyzx, r3.xyzx
    let t100 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z));
    r3.x = t100.x;
    r3.y = t100.y;
    r3i.z = bitcast<i32>(t100.z);
    // 237: add r3.w, -r2.w, cb4[10].w
    let t101 = (-bitcast<f32>(r2i.w)) + m.ext[10].w;
    r3i.w = bitcast<i32>(t101);
    // 238: mad r2.xyzw, r4.z, r3.xyzw, r2.xyzw
    let t102 = r4.zzzz * vec4<f32>(r3.x, r3.y, bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec4<f32>(r2.x, bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w));
    r2.x = t102.x;
    r2i.y = bitcast<i32>(t102.y);
    r2.z = t102.z;
    r2i.w = bitcast<i32>(t102.w);
    // 239: mad r0.zw, v5.xxxy, cb4[2].xxxy, cb4[2].zzzw
    let t103 = v5.xy * m.ext[2].xy + m.ext[2].zw;
    r0.z = t103.x;
    r0i.w = bitcast<i32>(t103.y);
    // 240: sample_b_indexable(texture2d) r3.xyzw, r0.zwzz, t4.xyzw, s5, cb4[30].x
    let t104 = ac_sample_bias(main_tex, 0u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.over3.x).xyzw;
    r3.x = t104.x;
    r3.y = t104.y;
    r3i.z = bitcast<i32>(t104.z);
    r3i.w = bitcast<i32>(t104.w);
    // 241: mul r4.xyzw, r2.xyzw, r3.xyzw
    r4 = vec4<f32>(r2.x, bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w)) * vec4<f32>(r3.x, r3.y, bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    // 242: mad r0.zw, v5.xxxy, cb4[0].xxxy, cb4[0].zzzw
    let t105 = v5.xy * m.ext[0].xy + m.ext[0].zw;
    r0.z = t105.x;
    r0i.w = bitcast<i32>(t105.y);
    // 243: sample_indexable(texture2d) r2.xyz, r0.zwzz, t5.xywz, s7
    let t106 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r2.x = t106.x;
    r2i.y = bitcast<i32>(t106.y);
    r2.z = t106.z;
    // 244: mul r2.x, r2.x, r2.z
    r2.x = r2.x * r2.z;
    // 245: mad r0.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t107 = vec2<f32>(r2.x, bitcast<f32>(r2i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r0.z = t107.x;
    r0i.w = bitcast<i32>(t107.y);
    // 246: dp2 r1.w, r0.zwzz, r0.zwzz
    r1.w = dot(vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec2<f32>(r0.z, bitcast<f32>(r0i.w)));
    // 247: min r1.w, r1.w, l(1.00000000e+00)
    r1.w = min(r1.w, 1.0);
    // 248: add r1.w, -r1.w, l(1.00000000e+00)
    r1.w = (-r1.w) + 1.0;
    // 249: sqrt r1.w, r1.w
    r1.w = sqrt(r1.w);
    // 250: max r1.w, r1.w, l(1.00000002e-16)
    r1.w = max(r1.w, 1.0e-16);
    // 251: mul r2.xy, r0.zwzz, cb4[18].z
    let t108 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * m.ext[18].zz;
    r2.x = t108.x;
    r2i.y = bitcast<i32>(t108.y);
    // 252: mov_sat r0.z, cb4[18].z
    r0.z = saturate(m.ext[18].z);
    // 253: add r0.w, r1.w, l(-1.00000000e+00)
    let t109 = r1.w + -1.0;
    r0i.w = bitcast<i32>(t109);
    // 254: mad r2.z, r0.z, r0.w, l(1.00000000e+00)
    r2.z = r0.z * bitcast<f32>(r0i.w) + 1.0;
    // 255: mov r3.x, v6.x
    r3.x = v6.x;
    // 256: mov r3.y, v8.x
    r3.y = v8.x;
    // 257: mov r3.z, v7.x
    r3i.z = bitcast<i32>(v7.x);
    // 258: dp3 r3.x, r3.xyzx, r2.xyzx
    r3.x = dot(vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)), vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    // 259: mov r5.x, v6.y
    r5.x = v6.y;
    // 260: mov r5.y, v8.y
    r5.y = v8.y;
    // 261: mov r5.z, v7.y
    r5.z = v7.y;
    // 262: dp3 r3.y, r5.xyzx, r2.xyzx
    r3.y = dot(r5.xyz, vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    // 263: mov r5.x, v6.z
    r5.x = v6.z;
    // 264: mov r5.y, v8.z
    r5.y = v8.z;
    // 265: mov r5.z, v7.z
    r5.z = v7.z;
    // 266: dp3 r3.z, r5.xyzx, r2.xyzx
    let t110 = dot(r5.xyz, vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    r3i.z = bitcast<i32>(t110);
    // 267: dp3 r0.z, r3.xyzx, r3.xyzx
    r0.z = dot(vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)), vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z)));
    // 268: rsq r0.z, r0.z
    r0.z = inverseSqrt(r0.z);
    // 269: mul r5.xyz, r0.z, r3.xyzx
    let t111 = r0.zzz * vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.z));
    r5.x = t111.x;
    r5.y = t111.y;
    r5.z = t111.z;
    // 270: mul r0.zw, r5.y, cb0[65].xxxy
    let t112 = r5.yy * ac_view_col(1).xy;
    r0.z = t112.x;
    r0i.w = bitcast<i32>(t112.y);
    // 271: mad r0.zw, cb0[64].xxxy, r5.x, r0.zzzw
    let t113 = ac_view_col(0).xy * r5.xx + vec2<f32>(r0.z, bitcast<f32>(r0i.w));
    r0.z = t113.x;
    r0i.w = bitcast<i32>(t113.y);
    // 272: mad r0.zw, cb0[66].xxxy, r5.z, r0.zzzw
    let t114 = ac_view_col(2).xy * r5.zz + vec2<f32>(r0.z, bitcast<f32>(r0i.w));
    r0.z = t114.x;
    r0i.w = bitcast<i32>(t114.y);
    // 273: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t115 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0.z = t115.x;
    r0i.w = bitcast<i32>(t115.y);
    // 274: sample_indexable(texture2d) r6.xyzw, r0.zwzz, t6.xyzw, s9
    let t116 = ac_sample(over1_tex, 5u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r6i.x = bitcast<i32>(t116.x);
    r6i.y = bitcast<i32>(t116.y);
    r6i.z = bitcast<i32>(t116.z);
    r6i.w = bitcast<i32>(t116.w);
    // 275: mul r2.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t117 = r4.xyz * vec3<f32>(0.95, 0.95, 0.95);
    r2.x = t117.x;
    r2i.y = bitcast<i32>(t117.y);
    r2.z = t117.z;
    // 276: sample_indexable(texture2d) r3.xyz, v5.xyxx, t7.xyzw, s10
    let t118 = ac_sample(over4_tex, 8u, v5.xy, vec4<f32>(1.0)).xyz;
    r3.x = t118.x;
    r3.y = t118.y;
    r3i.z = bitcast<i32>(t118.z);
    // 277: mul r1.w, r3.x, cb4[18].x
    r1.w = r3.x * m.ext[18].x;
    // 278: mul r1.w, r6.w, r1.w
    r1.w = bitcast<f32>(r6i.w) * r1.w;
    // 279: mov_sat r3.x, r1.w
    r3.x = saturate(r1.w);
    // 280: lt r7.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r6.xyzx
    let t119 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = t119.x;
    r7i.y = t119.y;
    r7i.z = t119.z;
    // 281: mad r8.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t120 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r8i.x = bitcast<i32>(t120.x);
    r8i.y = bitcast<i32>(t120.y);
    r8i.z = bitcast<i32>(t120.z);
    // 282: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t121 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t121.x);
    r8i.y = bitcast<i32>(t121.y);
    r8i.z = bitcast<i32>(t121.z);
    // 283: add r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t122 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r6i.x = bitcast<i32>(t122.x);
    r6i.y = bitcast<i32>(t122.y);
    r6i.z = bitcast<i32>(t122.z);
    // 284: mad r6.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t123 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r6i.x = bitcast<i32>(t123.x);
    r6i.y = bitcast<i32>(t123.y);
    r6i.z = bitcast<i32>(t123.z);
    // 285: movc r6.xyz, r7.xyzx, r8.xyzx, r6.xyzx
    let t124 = select(r6i.xyz, r8i.xyz, (r7i.xyz != vec3<i32>(0i)));
    r6i.x = t124.x;
    r6i.y = t124.y;
    r6i.z = t124.z;
    // 286: mad r6.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r6.xyzx
    let t125 = (-r4.xyz) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t125.x);
    r6i.y = bitcast<i32>(t125.y);
    r6i.z = bitcast<i32>(t125.z);
    // 287: mad_sat r6.xyz, r3.x, r6.xyzx, r2.xyzx
    let t126 = saturate(r3.xxx * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    r6i.x = bitcast<i32>(t126.x);
    r6i.y = bitcast<i32>(t126.y);
    r6i.z = bitcast<i32>(t126.z);
    // 288: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t8.xyzw, s8
    let t127 = ac_sample(over2_tex, 6u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t127.x);
    r7i.y = bitcast<i32>(t127.y);
    r7i.z = bitcast<i32>(t127.z);
    r7i.w = bitcast<i32>(t127.w);
    // 289: mul r3.xy, r3.yzyy, cb4[17].yxyy
    let t128 = vec2<f32>(r3.y, bitcast<f32>(r3i.z)) * m.ext[17].yx;
    r3.x = t128.x;
    r3.y = t128.y;
    // 290: mul r3.x, r7.w, r3.x
    r3.x = bitcast<f32>(r7i.w) * r3.x;
    // 291: mov_sat r3.z, r3.x
    let t129 = saturate(r3.x);
    r3i.z = bitcast<i32>(t129);
    // 292: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t130 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = t130.x;
    r8i.y = t130.y;
    r8i.z = t130.z;
    // 293: mad r9.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t131 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r9.x = t131.x;
    r9.y = t131.y;
    r9.z = t131.z;
    // 294: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t132 = r9.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r9.x = t132.x;
    r9.y = t132.y;
    r9.z = t132.z;
    // 295: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t133 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t133.x);
    r7i.y = bitcast<i32>(t133.y);
    r7i.z = bitcast<i32>(t133.z);
    // 296: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t134 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t134.x);
    r7i.y = bitcast<i32>(t134.y);
    r7i.z = bitcast<i32>(t134.z);
    // 297: movc r7.xyz, r8.xyzx, r9.xyzx, r7.xyzx
    let t135 = select(r7i.xyz, vec3<i32>(bitcast<i32>(r9.x), bitcast<i32>(r9.y), bitcast<i32>(r9.z)), (r8i.xyz != vec3<i32>(0i)));
    r7i.x = t135.x;
    r7i.y = t135.y;
    r7i.z = t135.z;
    // 298: add r7.xyz, -r6.xyzx, r7.xyzx
    let t136 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t136.x);
    r7i.y = bitcast<i32>(t136.y);
    r7i.z = bitcast<i32>(t136.z);
    // 299: mad_sat r6.xyz, r3.z, r7.xyzx, r6.xyzx
    let t137 = saturate(vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t137.x);
    r6i.y = bitcast<i32>(t137.y);
    r6i.z = bitcast<i32>(t137.z);
    // 300: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t9.xyzw, s6
    let t138 = ac_sample(over3_tex, 7u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t138.x);
    r7i.y = bitcast<i32>(t138.y);
    r7i.z = bitcast<i32>(t138.z);
    r7i.w = bitcast<i32>(t138.w);
    // 301: mul r0.z, r3.y, r7.w
    r0.z = r3.y * bitcast<f32>(r7i.w);
    // 302: mov_sat r0.w, r0.z
    let t139 = saturate(r0.z);
    r0i.w = bitcast<i32>(t139);
    // 303: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t140 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = t140.x;
    r8i.y = t140.y;
    r8i.z = t140.z;
    // 304: mad r9.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t141 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r9.x = t141.x;
    r9.y = t141.y;
    r9.z = t141.z;
    // 305: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t142 = r9.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r9.x = t142.x;
    r9.y = t142.y;
    r9.z = t142.z;
    // 306: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t143 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t143.x);
    r7i.y = bitcast<i32>(t143.y);
    r7i.z = bitcast<i32>(t143.z);
    // 307: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t144 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t144.x);
    r7i.y = bitcast<i32>(t144.y);
    r7i.z = bitcast<i32>(t144.z);
    // 308: movc r7.xyz, r8.xyzx, r9.xyzx, r7.xyzx
    let t145 = select(r7i.xyz, vec3<i32>(bitcast<i32>(r9.x), bitcast<i32>(r9.y), bitcast<i32>(r9.z)), (r8i.xyz != vec3<i32>(0i)));
    r7i.x = t145.x;
    r7i.y = t145.y;
    r7i.z = t145.z;
    // 309: add r7.xyz, -r6.xyzx, r7.xyzx
    let t146 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t146.x);
    r7i.y = bitcast<i32>(t146.y);
    r7i.z = bitcast<i32>(t146.z);
    // 310: mad_sat r6.xyz, r0.w, r7.xyzx, r6.xyzx
    let t147 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t147.x);
    r6i.y = bitcast<i32>(t147.y);
    r6i.z = bitcast<i32>(t147.z);
    // 311: mad r4.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r6.xyzx
    let t148 = (-r4.xyz) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r4.x = t148.x;
    r4.y = t148.y;
    r4.z = t148.z;
    // 312: mad r2.xyz, cb4[16].w, r4.xyzx, r2.xyzx
    let t149 = m.ext[16].www * r4.xyz + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r2.x = t149.x;
    r2i.y = bitcast<i32>(t149.y);
    r2.z = t149.z;
    // 313: mad r3.yz, v5.xxyx, cb4[11].xxyx, cb4[11].zzwz
    let t150 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r3.y = t150.x;
    r3i.z = bitcast<i32>(t150.y);
    // 314: sample_indexable(texture2d) r0.w, r3.yzyy, t10.yzwx, s11
    let t151 = ac_sample(line_tex, 3u, vec2<f32>(r3.y, bitcast<f32>(r3i.z)), vec4<f32>(0.0)).x;
    r0i.w = bitcast<i32>(t151);
    // 315: mul r0.w, r0.w, cb4[6].w
    let t152 = bitcast<f32>(r0i.w) * m.ext[6].w;
    r0i.w = bitcast<i32>(t152);
    // 316: add r4.xyz, -r2.xyzx, cb4[6].xyzx
    let t153 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + m.ext[6].xyz;
    r4.x = t153.x;
    r4.y = t153.y;
    r4.z = t153.z;
    // 317: mad r2.xyz, r0.w, r4.xyzx, r2.xyzx
    let t154 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r4.xyz + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r2.x = t154.x;
    r2i.y = bitcast<i32>(t154.y);
    r2.z = t154.z;
    // 318: dp3 r0.w, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t155 = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t155);
    // 319: add r4.xyz, -r2.xyzx, r0.w
    let t156 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r4.x = t156.x;
    r4.y = t156.y;
    r4.z = t156.z;
    // 320: mad r4.xyz, r4.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r2.xyzx
    let t157 = r4.xyz * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r4.x = t157.x;
    r4.y = t157.y;
    r4.z = t157.z;
    // 321: add r6.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t158 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r6i.x = bitcast<i32>(t158.x);
    r6i.y = bitcast<i32>(t158.y);
    r6i.z = bitcast<i32>(t158.z);
    // 322: dp3 r0.w, r6.xyzx, r6.xyzx
    let t159 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r0i.w = bitcast<i32>(t159);
    // 323: rsq r0.w, r0.w
    let t160 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t160);
    // 324: mul r6.xyz, r0.w, r6.xyzx
    let t161 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t161.x);
    r6i.y = bitcast<i32>(t161.y);
    r6i.z = bitcast<i32>(t161.z);
    // 325: dp3 r0.w, r6.xyzx, r5.xyzx
    let t162 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), r5.xyz);
    r0i.w = bitcast<i32>(t162);
    // 326: add r0.w, r0.w, l(1.00000000e+00)
    let t163 = bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t163);
    // 327: mad_sat r6.y, r0.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t164 = saturate(bitcast<f32>(r0i.w) * -0.5 + 1.0);
    r6i.y = bitcast<i32>(t164);
    // 328: mul r0.w, r6.y, l(5.00000000e-01)
    let t165 = bitcast<f32>(r6i.y) * 0.5;
    r0i.w = bitcast<i32>(t165);
    // 329: add r4.xyz, r4.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t166 = r4.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r4.x = t166.x;
    r4.y = t166.y;
    r4.z = t166.z;
    // 330: mad r4.xyz, r0.w, r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t167 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r4.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t167.x;
    r4.y = t167.y;
    r4.z = t167.z;
    // 331: mul r4.xyz, r2.xyzx, r4.xyzx
    let t168 = vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) * r4.xyz;
    r4.x = t168.x;
    r4.y = t168.y;
    r4.z = t168.z;
    // 332: mad r7.xyz, r4.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t169 = r4.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r7i.x = bitcast<i32>(t169.x);
    r7i.y = bitcast<i32>(t169.y);
    r7i.z = bitcast<i32>(t169.z);
    // 333: add r0.w, r7.y, r7.x
    let t170 = bitcast<f32>(r7i.y) + bitcast<f32>(r7i.x);
    r0i.w = bitcast<i32>(t170);
    // 334: add r0.w, r7.z, r0.w
    let t171 = bitcast<f32>(r7i.z) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t171);
    // 335: mad r8.xyz, r0.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t172 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t172.x);
    r8i.y = bitcast<i32>(t172.y);
    r8i.z = bitcast<i32>(t172.z);
    // 336: mad r0.w, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    let t173 = bitcast<f32>(r8i.x) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t173);
    // 337: dp3 r3.y, v7.xyzx, v7.xyzx
    r3.y = dot(v7.xyz, v7.xyz);
    // 338: rsq r3.y, r3.y
    r3.y = inverseSqrt(r3.y);
    // 339: mul r9.xyz, r3.y, v7.xyzx
    let t174 = r3.yyy * v7.xyz;
    r9.x = t174.x;
    r9.y = t174.y;
    r9.z = t174.z;
    // 340: max r3.z, cb0[7].y, cb0[7].x
    let t175 = max(ac_light_color().y, ac_light_color().x);
    r3i.z = bitcast<i32>(t175);
    // 341: max r3.z, r3.z, cb0[7].z
    let t176 = max(bitcast<f32>(r3i.z), ac_light_color().z);
    r3i.z = bitcast<i32>(t176);
    // 342: add r3.z, r3.z, l(1.00000001e-07)
    let t177 = bitcast<f32>(r3i.z) + 1.0e-7;
    r3i.z = bitcast<i32>(t177);
    // 343: div r10.xyz, cb0[7].xyzx, r3.z
    let t178 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z));
    r10.x = t178.x;
    r10.y = t178.y;
    r10.z = t178.z;
    // 344: dp3 r6.z, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t179 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r6i.z = bitcast<i32>(t179);
    // 345: mul_sat r6.z, r6.z, l(1.00000000e+01)
    let t180 = saturate(bitcast<f32>(r6i.z) * 10.0);
    r6i.z = bitcast<i32>(t180);
    // 346: mad r6.w, r6.z, l(-2.00000000e+00), l(3.00000000e+00)
    let t181 = bitcast<f32>(r6i.z) * -2.0 + 3.0;
    r6i.w = bitcast<i32>(t181);
    // 347: mul r6.z, r6.z, r6.z
    let t182 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t182);
    // 348: mul r6.z, r6.z, r6.w
    let t183 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.w);
    r6i.z = bitcast<i32>(t183);
    // 349: dp3 r6.w, cb0[6].xyzx, cb0[6].xyzx
    let t184 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r6i.w = bitcast<i32>(t184);
    // 350: max r6.w, r6.w, l(1.17549435e-38)
    let t185 = max(bitcast<f32>(r6i.w), 1.1754944e-38);
    r6i.w = bitcast<i32>(t185);
    // 351: rsq r6.w, r6.w
    let t186 = inverseSqrt(bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t186);
    // 352: mul r11.xyz, r6.w, cb0[6].xyzx
    let t187 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r11.x = t187.x;
    r11.y = t187.y;
    r11.z = t187.z;
    // 353: min r6.z, r6.z, l(1.00000000e+00)
    let t188 = min(bitcast<f32>(r6i.z), 1.0);
    r6i.z = bitcast<i32>(t188);
    // 354: mad r12.xyz, cb0[6].xyzx, r6.w, -r1.xyzx
    let t189 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r12i.x = bitcast<i32>(t189.x);
    r12i.y = bitcast<i32>(t189.y);
    r12i.z = bitcast<i32>(t189.z);
    // 355: mad r12.xyz, r6.z, r12.xyzx, r1.xyzx
    let t190 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r12i.x = bitcast<i32>(t190.x);
    r12i.y = bitcast<i32>(t190.y);
    r12i.z = bitcast<i32>(t190.z);
    // 356: dp3 r6.z, r12.xyzx, r5.xyzx
    let t191 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), r5.xyz);
    r6i.z = bitcast<i32>(t191);
    // 357: mov_sat r6.w, r6.z
    let t192 = saturate(bitcast<f32>(r6i.z));
    r6i.w = bitcast<i32>(t192);
    // 358: mad r8.xw, v5.xxxy, cb4[3].xxxy, cb4[3].zzzw
    let t193 = v5.xy * m.ext[3].xy + m.ext[3].zw;
    r8i.x = bitcast<i32>(t193.x);
    r8.w = t193.y;
    // 359: sample_indexable(texture2d) r8.xw, r8.xwxx, t11.xzwy, s13
    let t194 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r8i.x), r8.w), vec4<f32>(0.0)).xy;
    r8i.x = bitcast<i32>(t194.x);
    r8.w = t194.y;
    // 360: mov_sat r7.w, r8.w
    let t195 = saturate(r8.w);
    r7i.w = bitcast<i32>(t195);
    // 361: add r9.w, -r7.w, l(1.00000000e+00)
    r9.w = (-bitcast<f32>(r7i.w)) + 1.0;
    // 362: mul r6.w, r6.w, r9.w
    let t196 = bitcast<f32>(r6i.w) * r9.w;
    r6i.w = bitcast<i32>(t196);
    // 363: mul r6.w, r6.w, l(9.52381015e-01)
    let t197 = bitcast<f32>(r6i.w) * 0.952381;
    r6i.w = bitcast<i32>(t197);
    // 364: sample_c_lz_indexable(texture2d) r9.w, v4.xyxx, t13.x, s0, v4.z
    r9.w = ac_shadow;
    // 365: add r10.w, -cb3[27].x, l(1.00000000e+00)
    let t198 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r10i.w = bitcast<i32>(t198);
    // 366: mad r9.w, r9.w, cb3[27].x, r10.w
    r9.w = r9.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r10i.w);
    // 367: ge r10.w, l(0.00000000e+00), v4.z
    r10i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 368: ge r11.w, v4.z, l(1.00000000e+00)
    r11i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 369: or r10.w, r10.w, r11.w
    r10i.w = r10i.w | r11i.w;
    // 370: movc r9.w, r10.w, l(1.00000000e+00), r9.w
    r9.w = select(r9.w, 1.0, (r10i.w != i32(0i)));
    // 371: mul r9.w, r9.w, cb2[11].z
    r9.w = r9.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 372: sample_indexable(texture2d) r6.w, r6.w, t12.xzwy, s12
    let t199 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), 0.0).y;
    r6i.w = bitcast<i32>(t199);
    // 373: div r0.xy, r0.xyxx, v1.w
    let t200 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t200.x);
    r0i.y = bitcast<i32>(t200.y);
    // 374: min r10.w, cb0[11].x, cb2[11].y
    let t201 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r10i.w = bitcast<i32>(t201);
    // 375: ftoi r10.w, r10.w
    r10i.w = i32(bitcast<f32>(r10i.w));
    // 376: add r12.xyz, v2.xyzx, -cb0[20].xyzx
    let t202 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r12i.x = bitcast<i32>(t202.x);
    r12i.y = bitcast<i32>(t202.y);
    r12i.z = bitcast<i32>(t202.z);
    // 377: dp3 r11.w, r12.xyzx, r12.xyzx
    let t203 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r11i.w = bitcast<i32>(t203);
    // 378: mad_sat r11.w, r11.w, cb3[31].x, cb3[31].y
    let t204 = saturate(bitcast<f32>(r11i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r11i.w = bitcast<i32>(t204);
    // 379: mov r12.xyzw, l(0, 0, 0, 0)
    r12i = vec4<i32>(0i, 0i, 0i, 0i);
    // 380: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 381: uge r13.x, r12.w, r10.w
        r13i.x = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r10i.w));
        // 382: breakp_nz r13.x
        if (r13i.x != 0i) { break; }
        // 383: ushr r13.x, r12.w, l(2)
        r13i.x = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 384: and r13.y, r12.w, l(3)
        r13i.y = r12i.w & 3i;
        // 385: dp4 r13.x, cb2[r13.x + 12].xyzw, icb[r13.y + 0].xyzw
        let t205 = dot(ac_per_draw(r13i.x + 12).xyzw, ac_acs_alpha_t_icb[r13i.y + 0].xyzw);
        r13i.x = bitcast<i32>(t205);
        // 386: ftoi r13.x, r13.x
        r13i.x = i32(bitcast<f32>(r13i.x));
        // 387: mad r13.yzw, -v2.xxyz, cb1[r13.x + 0].w, cb1[r13.x + 0].xxyz
        let t206 = (-v2.xyz) * ac_add_light(i, r13i.x, 0).www + ac_add_light(i, r13i.x, 0).xyz;
        r13i.y = bitcast<i32>(t206.x);
        r13i.z = bitcast<i32>(t206.y);
        r13i.w = bitcast<i32>(t206.z);
        // 388: dp3 r14.x, r13.yzwy, r13.yzwy
        let t207 = dot(vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)));
        r14i.x = bitcast<i32>(t207);
        // 389: max r14.x, r14.x, l(6.10351563e-05)
        let t208 = max(bitcast<f32>(r14i.x), 6.1035156e-5);
        r14i.x = bitcast<i32>(t208);
        // 390: rsq r14.y, r14.x
        let t209 = inverseSqrt(bitcast<f32>(r14i.x));
        r14i.y = bitcast<i32>(t209);
        // 391: mul r13.yzw, r13.yyzw, r14.y
        let t210 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y));
        r13i.y = bitcast<i32>(t210.x);
        r13i.z = bitcast<i32>(t210.y);
        r13i.w = bitcast<i32>(t210.z);
        // 392: rcp r14.y, r14.x
        let t211 = 1.0 / bitcast<f32>(r14i.x);
        r14i.y = bitcast<i32>(t211);
        // 393: mul r14.x, r14.x, cb1[r13.x + 512].x
        let t212 = bitcast<f32>(r14i.x) * ac_add_light(i, r13i.x, 512).x;
        r14i.x = bitcast<i32>(t212);
        // 394: mad r14.x, -r14.x, r14.x, l(1.00000000e+00)
        let t213 = (-bitcast<f32>(r14i.x)) * bitcast<f32>(r14i.x) + 1.0;
        r14i.x = bitcast<i32>(t213);
        // 395: max r14.x, r14.x, l(0.00000000e+00)
        let t214 = max(bitcast<f32>(r14i.x), 0.0);
        r14i.x = bitcast<i32>(t214);
        // 396: mul r14.x, r14.x, r14.x
        let t215 = bitcast<f32>(r14i.x) * bitcast<f32>(r14i.x);
        r14i.x = bitcast<i32>(t215);
        // 397: mul r14.x, r14.x, r14.y
        let t216 = bitcast<f32>(r14i.x) * bitcast<f32>(r14i.y);
        r14i.x = bitcast<i32>(t216);
        // 398: dp3 r14.y, cb1[r13.x + 768].xyzx, r13.yzwy
        let t217 = dot(ac_add_light(i, r13i.x, 768).xyz, vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)));
        r14i.y = bitcast<i32>(t217);
        // 399: mad_sat r14.y, r14.y, cb1[r13.x + 512].z, cb1[r13.x + 512].w
        let t218 = saturate(bitcast<f32>(r14i.y) * ac_add_light(i, r13i.x, 512).z + ac_add_light(i, r13i.x, 512).w);
        r14i.y = bitcast<i32>(t218);
        // 400: mul r14.y, r14.y, r14.y
        let t219 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.y);
        r14i.y = bitcast<i32>(t219);
        // 401: mul r14.x, r14.y, r14.x
        let t220 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.x);
        r14i.x = bitcast<i32>(t220);
        // 402: ftoi r14.y, cb3[r13.x + 33].w
        r14i.y = i32(ac_add_shadow(r13i.x, 33).w);
        // 403: ige r14.z, r14.y, l(0)
        r14i.z = select(i32(0i), i32(-1i), r14i.y >= 0i);
        // 404: if_nz r14.z
        if (r14i.z != 0i) {
            // 405: ne r14.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.x + 33].z
            r14i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.x, 33).z);
            // 406: if_nz r14.z
            if (r14i.z != 0i) {
                // 407: ge r15.xyz, |r13.wwzw|, |r13.yzyy|
                let t221 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.z))) >= abs(vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.y))));
                r15i.x = t221.x;
                r15i.y = t221.y;
                r15i.z = t221.z;
                // 408: and r14.z, r15.y, r15.x
                r14i.z = r15i.y & r15i.x;
                // 409: lt r15.xyw, -r13.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t222 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.z), bitcast<f32>(r13i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r15i.x = t222.x;
                r15i.y = t222.y;
                r15i.w = t222.z;
                // 410: movc r15.xy, r15.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t223 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r15i.xy != vec2<i32>(0i)));
                r15i.x = t223.x;
                r15i.y = t223.y;
                // 411: and r14.w, r15.w, l(1065353216)
                r14i.w = r15i.w & 1065353216i;
                // 412: movc r14.w, r15.z, r15.y, r14.w
                r14i.w = select(r14i.w, r15i.y, (r15i.z != i32(0i)));
                // 413: movc r14.z, r14.z, r15.x, r14.w
                r14i.z = select(r14i.w, r15i.x, (r14i.z != i32(0i)));
                // 414: round_z r14.w, cb3[r13.x + 33].w
                let t224 = trunc(ac_add_shadow(r13i.x, 33).w);
                r14i.w = bitcast<i32>(t224);
                // 415: add r14.z, r14.z, r14.w
                let t225 = bitcast<f32>(r14i.z) + bitcast<f32>(r14i.w);
                r14i.z = bitcast<i32>(t225);
                // 416: ftoi r14.y, r14.z
                r14i.y = i32(bitcast<f32>(r14i.z));
                // 417: endif
            }
            // 418: ishl r14.y, r14.y, l(2)
            r14i.y = r14i.y << (bitcast<u32>(2i) & u32(31u));
            // 419: mul r15.xyzw, v2.y, cb3[r14.y + 290].xyzw
            let t226 = v2.yyyy * ac_add_shadow(r14i.y, 290).xyzw;
            r15i.x = bitcast<i32>(t226.x);
            r15i.y = bitcast<i32>(t226.y);
            r15i.z = bitcast<i32>(t226.z);
            r15i.w = bitcast<i32>(t226.w);
            // 420: mad r15.xyzw, cb3[r14.y + 289].xyzw, v2.x, r15.xyzw
            let t227 = ac_add_shadow(r14i.y, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t227.x);
            r15i.y = bitcast<i32>(t227.y);
            r15i.z = bitcast<i32>(t227.z);
            r15i.w = bitcast<i32>(t227.w);
            // 421: mad r15.xyzw, cb3[r14.y + 291].xyzw, v2.z, r15.xyzw
            let t228 = ac_add_shadow(r14i.y, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t228.x);
            r15i.y = bitcast<i32>(t228.y);
            r15i.z = bitcast<i32>(t228.z);
            r15i.w = bitcast<i32>(t228.w);
            // 422: add r15.xyzw, r15.xyzw, cb3[r14.y + 292].xyzw
            let t229 = vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + ac_add_shadow(r14i.y, 292).xyzw;
            r15i.x = bitcast<i32>(t229.x);
            r15i.y = bitcast<i32>(t229.y);
            r15i.z = bitcast<i32>(t229.z);
            r15i.w = bitcast<i32>(t229.w);
            // 423: div r14.yzw, r15.xxyz, r15.w
            let t230 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r14i.y = bitcast<i32>(t230.x);
            r14i.z = bitcast<i32>(t230.y);
            r14i.w = bitcast<i32>(t230.z);
            // 424: sample_c_lz_indexable(texture2d) r14.y, r14.yzyy, t14.x, s0, r14.w
            let t231 = 1.0;
            r14i.y = bitcast<i32>(t231);
            // 425: add r14.z, l(1.00000000e+00), -cb3[r13.x + 33].x
            let t232 = 1.0 + (-ac_add_shadow(r13i.x, 33).x);
            r14i.z = bitcast<i32>(t232);
            // 426: mad r14.y, r14.y, cb3[r13.x + 33].x, r14.z
            let t233 = bitcast<f32>(r14i.y) * ac_add_shadow(r13i.x, 33).x + bitcast<f32>(r14i.z);
            r14i.y = bitcast<i32>(t233);
            // 427: ge r14.z, l(0.00000000e+00), r14.w
            r14i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r14i.w));
            // 428: ge r14.w, r14.w, l(1.00000000e+00)
            r14i.w = select(i32(0i), i32(-1i), bitcast<f32>(r14i.w) >= 1.0);
            // 429: or r14.z, r14.w, r14.z
            r14i.z = r14i.w | r14i.z;
            // 430: movc r14.y, r14.z, l(1.00000000e+00), r14.y
            r14i.y = select(r14i.y, bitcast<i32>(1.0), (r14i.z != i32(0i)));
            // 431: else
        } else {
            // 432: mov r14.y, l(1.00000000e+00)
            r14i.y = bitcast<i32>(1.0);
            // 433: endif
        }
        // 434: add r14.z, -r14.y, l(1.00000000e+00)
        let t234 = (-bitcast<f32>(r14i.y)) + 1.0;
        r14i.z = bitcast<i32>(t234);
        // 435: mad r14.y, r11.w, r14.z, r14.y
        let t235 = bitcast<f32>(r11i.w) * bitcast<f32>(r14i.z) + bitcast<f32>(r14i.y);
        r14i.y = bitcast<i32>(t235);
        // 436: and r14.z, cb2[10].x, cb1[r13.x + 1280].x
        r14i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.x, 1280).x);
        // 437: mul r14.x, r14.y, r14.x
        let t236 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.x);
        r14i.x = bitcast<i32>(t236);
        // 438: mul r14.xyw, r14.x, cb1[r13.x + 256].xyxz
        let t237 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) * ac_add_light(i, r13i.x, 256).xyz;
        r14i.x = bitcast<i32>(t237.x);
        r14i.y = bitcast<i32>(t237.y);
        r14i.w = bitcast<i32>(t237.z);
        // 439: dp3_sat r13.x, r5.xyzx, r13.yzwy
        let t238 = saturate(dot(r5.xyz, vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w))));
        r13i.x = bitcast<i32>(t238);
        // 440: mad r13.xyz, r14.xywx, r13.x, r12.xyzx
        let t239 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
        r13i.x = bitcast<i32>(t239.x);
        r13i.y = bitcast<i32>(t239.y);
        r13i.z = bitcast<i32>(t239.z);
        // 441: movc r12.xyz, r14.z, r13.xyzx, r12.xyzx
        let t240 = select(r12i.xyz, r13i.xyz, (r14i.zzz != vec3<i32>(0i)));
        r12i.x = t240.x;
        r12i.y = t240.y;
        r12i.z = t240.z;
        // 442: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 443: endloop
    }
    // 444: mov r13.xyz, l(0, 0, 0, 0)
    let t241 = vec3<i32>(0i, 0i, 0i);
    r13i.x = t241.x;
    r13i.y = t241.y;
    r13i.z = t241.z;
    // 445: mov r12.w, l(0)
    r12i.w = 0i;
    // 446: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 447: uge r13.w, r12.w, r10.w
        r13i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r10i.w));
        // 448: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 449: ushr r13.w, r12.w, l(2)
        r13i.w = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 450: and r14.x, r12.w, l(3)
        r14i.x = r12i.w & 3i;
        // 451: dp4 r13.w, cb2[r13.w + 12].xyzw, icb[r14.x + 0].xyzw
        let t242 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_acs_alpha_t_icb[r14i.x + 0].xyzw);
        r13i.w = bitcast<i32>(t242);
        // 452: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 453: mad r14.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t243 = (-v2.xyz) * ac_add_light(i, r13i.w, 0).www + ac_add_light(i, r13i.w, 0).xyz;
        r14i.x = bitcast<i32>(t243.x);
        r14i.y = bitcast<i32>(t243.y);
        r14i.z = bitcast<i32>(t243.z);
        // 454: dp3 r14.w, r14.xyzx, r14.xyzx
        let t244 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r14i.w = bitcast<i32>(t244);
        // 455: max r14.w, r14.w, l(6.10351563e-05)
        let t245 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t245);
        // 456: rsq r15.x, r14.w
        let t246 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.x = bitcast<i32>(t246);
        // 457: mul r14.xyz, r14.xyzx, r15.x
        let t247 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x));
        r14i.x = bitcast<i32>(t247.x);
        r14i.y = bitcast<i32>(t247.y);
        r14i.z = bitcast<i32>(t247.z);
        // 458: rcp r15.x, r14.w
        let t248 = 1.0 / bitcast<f32>(r14i.w);
        r15i.x = bitcast<i32>(t248);
        // 459: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t249 = bitcast<f32>(r14i.w) * ac_add_light(i, r13i.w, 512).x;
        r14i.w = bitcast<i32>(t249);
        // 460: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t250 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t250);
        // 461: max r14.w, r14.w, l(0.00000000e+00)
        let t251 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t251);
        // 462: mul r14.w, r14.w, r14.w
        let t252 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t252);
        // 463: mul r14.w, r14.w, r15.x
        let t253 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t253);
        // 464: dp3 r15.x, cb1[r13.w + 768].xyzx, r14.xyzx
        let t254 = dot(ac_add_light(i, r13i.w, 768).xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r15i.x = bitcast<i32>(t254);
        // 465: mad_sat r15.x, r15.x, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t255 = saturate(bitcast<f32>(r15i.x) * ac_add_light(i, r13i.w, 512).z + ac_add_light(i, r13i.w, 512).w);
        r15i.x = bitcast<i32>(t255);
        // 466: mul r15.x, r15.x, r15.x
        let t256 = bitcast<f32>(r15i.x) * bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t256);
        // 467: mul r14.w, r14.w, r15.x
        let t257 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t257);
        // 468: ftoi r15.x, cb3[r13.w + 33].w
        r15i.x = i32(ac_add_shadow(r13i.w, 33).w);
        // 469: ige r15.y, r15.x, l(0)
        r15i.y = select(i32(0i), i32(-1i), r15i.x >= 0i);
        // 470: if_nz r15.y
        if (r15i.y != 0i) {
            // 471: ne r15.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r15i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.w, 33).z);
            // 472: if_nz r15.y
            if (r15i.y != 0i) {
                // 473: ge r15.yzw, |r14.zzzy|, |r14.xxyx|
                let t258 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))) >= abs(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))));
                r15i.y = t258.x;
                r15i.z = t258.y;
                r15i.w = t258.z;
                // 474: and r15.y, r15.z, r15.y
                r15i.y = r15i.z & r15i.y;
                // 475: lt r16.xyz, -r14.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t259 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t259.x;
                r16i.y = t259.y;
                r16i.z = t259.z;
                // 476: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t260 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t260.x;
                r16i.y = t260.y;
                // 477: and r15.z, r16.z, l(1065353216)
                r15i.z = r16i.z & 1065353216i;
                // 478: movc r15.z, r15.w, r16.y, r15.z
                r15i.z = select(r15i.z, r16i.y, (r15i.w != i32(0i)));
                // 479: movc r15.y, r15.y, r16.x, r15.z
                r15i.y = select(r15i.z, r16i.x, (r15i.y != i32(0i)));
                // 480: round_z r15.z, cb3[r13.w + 33].w
                let t261 = trunc(ac_add_shadow(r13i.w, 33).w);
                r15i.z = bitcast<i32>(t261);
                // 481: add r15.y, r15.y, r15.z
                let t262 = bitcast<f32>(r15i.y) + bitcast<f32>(r15i.z);
                r15i.y = bitcast<i32>(t262);
                // 482: ftoi r15.x, r15.y
                r15i.x = i32(bitcast<f32>(r15i.y));
                // 483: endif
            }
            // 484: ishl r15.x, r15.x, l(2)
            r15i.x = r15i.x << (bitcast<u32>(2i) & u32(31u));
            // 485: mul r16.xyzw, v2.y, cb3[r15.x + 290].xyzw
            let t263 = v2.yyyy * ac_add_shadow(r15i.x, 290).xyzw;
            r16i.x = bitcast<i32>(t263.x);
            r16i.y = bitcast<i32>(t263.y);
            r16i.z = bitcast<i32>(t263.z);
            r16.w = t263.w;
            // 486: mad r16.xyzw, cb3[r15.x + 289].xyzw, v2.x, r16.xyzw
            let t264 = ac_add_shadow(r15i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t264.x);
            r16i.y = bitcast<i32>(t264.y);
            r16i.z = bitcast<i32>(t264.z);
            r16.w = t264.w;
            // 487: mad r16.xyzw, cb3[r15.x + 291].xyzw, v2.z, r16.xyzw
            let t265 = ac_add_shadow(r15i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t265.x);
            r16i.y = bitcast<i32>(t265.y);
            r16i.z = bitcast<i32>(t265.z);
            r16.w = t265.w;
            // 488: add r15.xyzw, r16.xyzw, cb3[r15.x + 292].xyzw
            let t266 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + ac_add_shadow(r15i.x, 292).xyzw;
            r15i.x = bitcast<i32>(t266.x);
            r15i.y = bitcast<i32>(t266.y);
            r15i.z = bitcast<i32>(t266.z);
            r15i.w = bitcast<i32>(t266.w);
            // 489: div r15.xyz, r15.xyzx, r15.w
            let t267 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t267.x);
            r15i.y = bitcast<i32>(t267.y);
            r15i.z = bitcast<i32>(t267.z);
            // 490: sample_c_lz_indexable(texture2d) r15.x, r15.xyxx, t14.x, s0, r15.z
            let t268 = 1.0;
            r15i.x = bitcast<i32>(t268);
            // 491: add r15.y, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t269 = 1.0 + (-ac_add_shadow(r13i.w, 33).x);
            r15i.y = bitcast<i32>(t269);
            // 492: mad r15.x, r15.x, cb3[r13.w + 33].x, r15.y
            let t270 = bitcast<f32>(r15i.x) * ac_add_shadow(r13i.w, 33).x + bitcast<f32>(r15i.y);
            r15i.x = bitcast<i32>(t270);
            // 493: ge r15.y, l(0.00000000e+00), r15.z
            r15i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r15i.z));
            // 494: ge r15.z, r15.z, l(1.00000000e+00)
            r15i.z = select(i32(0i), i32(-1i), bitcast<f32>(r15i.z) >= 1.0);
            // 495: or r15.y, r15.z, r15.y
            r15i.y = r15i.z | r15i.y;
            // 496: movc r15.x, r15.y, l(1.00000000e+00), r15.x
            r15i.x = select(r15i.x, bitcast<i32>(1.0), (r15i.y != i32(0i)));
            // 497: else
        } else {
            // 498: mov r15.x, l(1.00000000e+00)
            r15i.x = bitcast<i32>(1.0);
            // 499: endif
        }
        // 500: add r15.y, -r15.x, l(1.00000000e+00)
        let t271 = (-bitcast<f32>(r15i.x)) + 1.0;
        r15i.y = bitcast<i32>(t271);
        // 501: mad r15.x, r11.w, r15.y, r15.x
        let t272 = bitcast<f32>(r11i.w) * bitcast<f32>(r15i.y) + bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t272);
        // 502: and r15.y, cb2[10].x, cb1[r13.w + 1280].x
        r15i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.w, 1280).x);
        // 503: mul r14.w, r14.w, r15.x
        let t273 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t273);
        // 504: mul r15.xzw, r14.w, cb1[r13.w + 256].xxyz
        let t274 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * ac_add_light(i, r13i.w, 256).xyz;
        r15i.x = bitcast<i32>(t274.x);
        r15i.z = bitcast<i32>(t274.y);
        r15i.w = bitcast<i32>(t274.z);
        // 505: dp3 r13.w, r14.xyzx, r5.xyzx
        let t275 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), r5.xyz);
        r13i.w = bitcast<i32>(t275);
        // 506: mad r13.w, r13.w, l(5.00000000e-01), l(5.00000000e-01)
        let t276 = bitcast<f32>(r13i.w) * 0.5 + 0.5;
        r13i.w = bitcast<i32>(t276);
        // 507: mad r14.xyz, r13.w, r15.xzwx, r13.xyzx
        let t277 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r14i.x = bitcast<i32>(t277.x);
        r14i.y = bitcast<i32>(t277.y);
        r14i.z = bitcast<i32>(t277.z);
        // 508: movc r13.xyz, r15.y, r14.xyzx, r13.xyzx
        let t278 = select(r13i.xyz, r14i.xyz, (r15i.yyy != vec3<i32>(0i)));
        r13i.x = t278.x;
        r13i.y = t278.y;
        r13i.z = t278.z;
        // 509: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 510: endloop
    }
    // 511: add r13.xyz, -r12.xyzx, r13.xyzx
    let t279 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t279.x);
    r13i.y = bitcast<i32>(t279.y);
    r13i.z = bitcast<i32>(t279.z);
    // 512: mad r12.xyz, r13.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r12.xyzx
    let t280 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t280.x);
    r12i.y = bitcast<i32>(t280.y);
    r12i.z = bitcast<i32>(t280.z);
    // 513: log r13.xyz, r12.xyzx
    let t281 = log2(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r13i.x = bitcast<i32>(t281.x);
    r13i.y = bitcast<i32>(t281.y);
    r13i.z = bitcast<i32>(t281.z);
    // 514: mul r13.xyz, r13.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t282 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13i.x = bitcast<i32>(t282.x);
    r13i.y = bitcast<i32>(t282.y);
    r13i.z = bitcast<i32>(t282.z);
    // 515: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t283 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t283.x);
    r13i.y = bitcast<i32>(t283.y);
    r13i.z = bitcast<i32>(t283.z);
    // 516: min r13.xyz, r13.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t284 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r13i.x = bitcast<i32>(t284.x);
    r13i.y = bitcast<i32>(t284.y);
    r13i.z = bitcast<i32>(t284.z);
    // 517: mov_sat r12.xyz, r12.xyzx
    let t285 = saturate(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r12i.x = bitcast<i32>(t285.x);
    r12i.y = bitcast<i32>(t285.y);
    r12i.z = bitcast<i32>(t285.z);
    // 518: add r12.xyz, r13.xyzx, r12.xyzx
    let t286 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t286.x);
    r12i.y = bitcast<i32>(t286.y);
    r12i.z = bitcast<i32>(t286.z);
    // 519: dp3 r10.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t287 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r10i.w = bitcast<i32>(t287);
    // 520: add r11.w, -r6.w, l(1.00000000e+00)
    let t288 = (-bitcast<f32>(r6i.w)) + 1.0;
    r11i.w = bitcast<i32>(t288);
    // 521: mad_sat r11.w, r9.w, r11.w, r10.w
    let t289 = saturate(r9.w * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w));
    r11i.w = bitcast<i32>(t289);
    // 522: add r13.xy, r11.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t290 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + vec2<f32>(-0.7, -0.3);
    r13i.x = bitcast<i32>(t290.x);
    r13i.y = bitcast<i32>(t290.y);
    // 523: mul_sat r13.xy, r13.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t291 = saturate(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r13i.x = bitcast<i32>(t291.x);
    r13i.y = bitcast<i32>(t291.y);
    // 524: mad r13.zw, r13.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t292 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r13i.z = bitcast<i32>(t292.x);
    r13i.w = bitcast<i32>(t292.y);
    // 525: mul r13.xy, r13.xyxx, r13.xyxx
    let t293 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y));
    r13i.x = bitcast<i32>(t293.x);
    r13i.y = bitcast<i32>(t293.y);
    // 526: mul r13.xy, r13.xyxx, r13.zwzz
    let t294 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t294.x);
    r13i.y = bitcast<i32>(t294.y);
    // 527: min r13.xy, r13.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t295 = min(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)), vec2<f32>(1.0, 1.0));
    r13i.x = bitcast<i32>(t295.x);
    r13i.y = bitcast<i32>(t295.y);
    // 528: max r12.w, r6.w, r13.x
    let t296 = max(bitcast<f32>(r6i.w), bitcast<f32>(r13i.x));
    r12i.w = bitcast<i32>(t296);
    // 529: mad r14.xyz, r11.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t297 = r11.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r14i.x = bitcast<i32>(t297.x);
    r14i.y = bitcast<i32>(t297.y);
    r14i.z = bitcast<i32>(t297.z);
    // 530: max r14.xyz, r14.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t298 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r14i.x = bitcast<i32>(t298.x);
    r14i.y = bitcast<i32>(t298.y);
    r14i.z = bitcast<i32>(t298.z);
    // 531: min r14.xyz, r14.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t299 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r14i.x = bitcast<i32>(t299.x);
    r14i.y = bitcast<i32>(t299.y);
    r14i.z = bitcast<i32>(t299.z);
    // 532: add r14.xyz, r1.xyzx, r14.xyzx
    let t300 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t300.x);
    r14i.y = bitcast<i32>(t300.y);
    r14i.z = bitcast<i32>(t300.z);
    // 533: dp3 r13.z, r14.xyzx, r14.xyzx
    let t301 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r13i.z = bitcast<i32>(t301);
    // 534: max r13.z, r13.z, l(1.17549435e-38)
    let t302 = max(bitcast<f32>(r13i.z), 1.1754944e-38);
    r13i.z = bitcast<i32>(t302);
    // 535: rsq r13.z, r13.z
    let t303 = inverseSqrt(bitcast<f32>(r13i.z));
    r13i.z = bitcast<i32>(t303);
    // 536: mul r14.xyz, r13.z, r14.xyzx
    let t304 = vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.z), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t304.x);
    r14i.y = bitcast<i32>(t304.y);
    r14i.z = bitcast<i32>(t304.z);
    // 537: dp3 r13.z, r9.xyzx, r14.xyzx
    let t305 = dot(r9.xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r13i.z = bitcast<i32>(t305);
    // 538: add r14.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t306 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r14i.x = bitcast<i32>(t306.x);
    r14i.y = bitcast<i32>(t306.y);
    r14i.z = bitcast<i32>(t306.z);
    r14i.w = bitcast<i32>(t306.w);
    // 539: dp3 r13.w, r14.yzwy, r14.yzwy
    let t307 = dot(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
    r13i.w = bitcast<i32>(t307);
    // 540: sqrt r13.w, r13.w
    let t308 = sqrt(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t308);
    // 541: div_sat r13.w, r14.x, r13.w
    let t309 = saturate(bitcast<f32>(r14i.x) / bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t309);
    // 542: add r14.xy, r13.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t310 = vec2<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r14i.x = bitcast<i32>(t310.x);
    r14i.y = bitcast<i32>(t310.y);
    // 543: mul r14.xy, r14.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t311 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r14i.x = bitcast<i32>(t311.x);
    r14i.y = bitcast<i32>(t311.y);
    // 544: mov_sat r14.x, r14.x
    let t312 = saturate(bitcast<f32>(r14i.x));
    r14i.x = bitcast<i32>(t312);
    // 545: mul r13.w, r14.x, l(5.00000000e-01)
    let t313 = bitcast<f32>(r14i.x) * 0.5;
    r13i.w = bitcast<i32>(t313);
    // 546: max r14.y, r14.y, l(0.00000000e+00)
    let t314 = max(bitcast<f32>(r14i.y), 0.0);
    r14i.y = bitcast<i32>(t314);
    // 547: mad r14.x, -r14.x, l(5.00000000e-01), l(1.00000000e+00)
    let t315 = (-bitcast<f32>(r14i.x)) * 0.5 + 1.0;
    r14i.x = bitcast<i32>(t315);
    // 548: mad r13.w, r14.y, r14.x, r13.w
    let t316 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.x) + bitcast<f32>(r13i.w);
    r13i.w = bitcast<i32>(t316);
    // 549: mul r14.x, r13.w, l(7.73993805e-02)
    let t317 = bitcast<f32>(r13i.w) * 0.07739938;
    r14i.x = bitcast<i32>(t317);
    // 550: add r14.y, r13.w, l(5.49999997e-02)
    let t318 = bitcast<f32>(r13i.w) + 0.055;
    r14i.y = bitcast<i32>(t318);
    // 551: mul r14.y, r14.y, l(9.47867334e-01)
    let t319 = bitcast<f32>(r14i.y) * 0.94786733;
    r14i.y = bitcast<i32>(t319);
    // 552: log r14.y, r14.y
    let t320 = log2(bitcast<f32>(r14i.y));
    r14i.y = bitcast<i32>(t320);
    // 553: mul r14.y, r14.y, l(2.40000010e+00)
    let t321 = bitcast<f32>(r14i.y) * 2.4;
    r14i.y = bitcast<i32>(t321);
    // 554: exp r14.y, r14.y
    let t322 = exp2(bitcast<f32>(r14i.y));
    r14i.y = bitcast<i32>(t322);
    // 555: ge r13.w, l(4.04499993e-02), r13.w
    r13i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r13i.w));
    // 556: movc r13.w, r13.w, r14.x, r14.y
    r13i.w = select(r14i.y, r14i.x, (r13i.w != i32(0i)));
    // 557: mad r14.x, -r13.w, l(-5.00000000e-01), r13.z
    let t323 = (-bitcast<f32>(r13i.w)) * -0.5 + bitcast<f32>(r13i.z);
    r14i.x = bitcast<i32>(t323);
    // 558: mad r14.y, -r13.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t324 = (-bitcast<f32>(r13i.w)) * -0.5 + 1.0;
    r14i.y = bitcast<i32>(t324);
    // 559: div r14.x, r14.x, r14.y
    let t325 = bitcast<f32>(r14i.x) / bitcast<f32>(r14i.y);
    r14i.x = bitcast<i32>(t325);
    // 560: add r14.y, r14.x, l(2.00000003e-01)
    let t326 = bitcast<f32>(r14i.x) + 0.2;
    r14i.y = bitcast<i32>(t326);
    // 561: mul r14.xy, r14.xyxx, l(7.69230783e-01, 7.69230783e-01, 0.00000000e+00, 0.00000000e+00)
    let t327 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(0.7692308, 0.7692308);
    r14i.x = bitcast<i32>(t327.x);
    r14i.y = bitcast<i32>(t327.y);
    // 562: max r15.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t328 = max(r10.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r15i.x = bitcast<i32>(t328.x);
    r15i.y = bitcast<i32>(t328.y);
    r15i.z = bitcast<i32>(t328.z);
    // 563: min r15.xyz, r15.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t329 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.x = bitcast<i32>(t329.x);
    r15i.y = bitcast<i32>(t329.y);
    r15i.z = bitcast<i32>(t329.z);
    // 564: dp3 r14.z, r15.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t330 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r14i.z = bitcast<i32>(t330);
    // 565: ge r14.w, r15.y, r15.z
    r14i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.y) >= bitcast<f32>(r15i.z));
    // 566: and r14.w, r14.w, l(1065353216)
    r14i.w = r14i.w & 1065353216i;
    // 567: add r16.xy, -r15.zyzz, r15.yzyy
    let t331 = (-vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) + vec2<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r16i.x = bitcast<i32>(t331.x);
    r16i.y = bitcast<i32>(t331.y);
    // 568: mad r16.xy, r14.w, r16.xyxx, r15.zyzz
    let t332 = vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) + vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y));
    r16i.x = bitcast<i32>(t332.x);
    r16i.y = bitcast<i32>(t332.y);
    // 569: ge r14.w, r15.x, r16.x
    r14i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) >= bitcast<f32>(r16i.x));
    // 570: and r14.w, r14.w, l(1065353216)
    r14i.w = r14i.w & 1065353216i;
    // 571: mov r16.z, r15.x
    r16i.z = r15i.x;
    // 572: add r17.xyz, -r16.xyzx, r16.zyxz
    let t333 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x));
    r17.x = t333.x;
    r17.y = t333.y;
    r17.z = t333.z;
    // 573: mad r16.xyz, r14.w, r17.xyzx, r16.xyzx
    let t334 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * r17.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t334.x);
    r16i.y = bitcast<i32>(t334.y);
    r16i.z = bitcast<i32>(t334.z);
    // 574: min r14.w, r16.y, r16.z
    let t335 = min(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r14i.w = bitcast<i32>(t335);
    // 575: add r14.w, -r14.w, r16.x
    let t336 = (-bitcast<f32>(r14i.w)) + bitcast<f32>(r16i.x);
    r14i.w = bitcast<i32>(t336);
    // 576: add r15.w, r16.x, l(1.00000001e-10)
    let t337 = bitcast<f32>(r16i.x) + 1.0e-10;
    r15i.w = bitcast<i32>(t337);
    // 577: div r14.w, r14.w, r15.w
    let t338 = bitcast<f32>(r14i.w) / bitcast<f32>(r15i.w);
    r14i.w = bitcast<i32>(t338);
    // 578: mad r14.z, r14.z, l(-3.00000012e-01), l(3.00000012e-01)
    let t339 = bitcast<f32>(r14i.z) * -0.3 + 0.3;
    r14i.z = bitcast<i32>(t339);
    // 579: max r3.z, r3.z, l(0.00000000e+00)
    let t340 = max(bitcast<f32>(r3i.z), 0.0);
    r3i.z = bitcast<i32>(t340);
    // 580: max r14.z, r3.z, r14.z
    let t341 = max(bitcast<f32>(r3i.z), bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t341);
    // 581: mul r15.xyz, r14.z, r15.xyzx
    let t342 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t342.x);
    r15i.y = bitcast<i32>(t342.y);
    r15i.z = bitcast<i32>(t342.z);
    // 582: mad r14.z, r14.w, l(2.50000000e-01), l(1.00000000e+00)
    let t343 = bitcast<f32>(r14i.w) * 0.25 + 1.0;
    r14i.z = bitcast<i32>(t343);
    // 583: mul r15.xyz, r14.z, r15.xyzx
    let t344 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t344.x);
    r15i.y = bitcast<i32>(t344.y);
    r15i.z = bitcast<i32>(t344.z);
    // 584: log r16.xyz, r15.xyzx
    let t345 = log2(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = bitcast<i32>(t345.x);
    r16i.y = bitcast<i32>(t345.y);
    r16i.z = bitcast<i32>(t345.z);
    // 585: mul r17.xyz, r16.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t346 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r17.x = t346.x;
    r17.y = t346.y;
    r17.z = t346.z;
    // 586: max r17.xyz, r17.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t347 = max(r17.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r17.x = t347.x;
    r17.y = t347.y;
    r17.z = t347.z;
    // 587: min r17.xyz, r17.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t348 = min(r17.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r17.x = t348.x;
    r17.y = t348.y;
    r17.z = t348.z;
    // 588: mov_sat r15.xyz, r15.xyzx
    let t349 = saturate(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r15i.x = bitcast<i32>(t349.x);
    r15i.y = bitcast<i32>(t349.y);
    r15i.z = bitcast<i32>(t349.z);
    // 589: add r17.xyz, r17.xyzx, r15.xyzx
    let t350 = r17.xyz + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r17.x = t350.x;
    r17.y = t350.y;
    r17.z = t350.z;
    // 590: dp3 r14.z, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t351 = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r14i.z = bitcast<i32>(t351);
    // 591: mad r11.w, r11.w, l(6.99999988e-01), l(3.00000012e-01)
    let t352 = bitcast<f32>(r11i.w) * 0.7 + 0.3;
    r11i.w = bitcast<i32>(t352);
    // 592: mad r14.z, r14.z, l(8.00000012e-01), l(2.00000003e-01)
    let t353 = bitcast<f32>(r14i.z) * 0.8 + 0.2;
    r14i.z = bitcast<i32>(t353);
    // 593: mul r11.w, r11.w, r14.z
    let t354 = bitcast<f32>(r11i.w) * bitcast<f32>(r14i.z);
    r11i.w = bitcast<i32>(t354);
    // 594: min r18.xy, r11.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t355 = min(vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)), vec2<f32>(1.0, 10.0));
    r18.x = t355.x;
    r18.y = t355.y;
    // 595: sample_indexable(texture2d) r11.w, r14.y, t12.xzwy, s12
    let t356 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)), 0.0).y;
    r11i.w = bitcast<i32>(t356);
    // 596: mad_sat r11.w, r11.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t357 = saturate(bitcast<f32>(r11i.w) * 1.2 + -0.3);
    r11i.w = bitcast<i32>(t357);
    // 597: sample_indexable(texture2d) r14.x, r14.x, t12.yxzw, s12
    let t358 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)), 0.0).y;
    r14i.x = bitcast<i32>(t358);
    // 598: mov_sat r14.xw, r14.xxxw
    let t359 = saturate(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.w)));
    r14i.x = bitcast<i32>(t359.x);
    r14i.w = bitcast<i32>(t359.y);
    // 599: add r14.y, -r18.x, l(1.00000000e+00)
    let t360 = (-r18.x) + 1.0;
    r14i.y = bitcast<i32>(t360);
    // 600: max r14.y, r12.w, r14.y
    let t361 = max(bitcast<f32>(r12i.w), bitcast<f32>(r14i.y));
    r14i.y = bitcast<i32>(t361);
    // 601: add r14.x, -r11.w, r14.x
    let t362 = (-bitcast<f32>(r11i.w)) + bitcast<f32>(r14i.x);
    r14i.x = bitcast<i32>(t362);
    // 602: mad r11.w, r14.y, r14.x, r11.w
    let t363 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.x) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t363);
    // 603: mul r9.xyz, r9.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t364 = r9.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r9.x = t364.x;
    r9.y = t364.y;
    r9.z = t364.z;
    // 604: dp3 r9.x, r9.xyzx, r1.xyzx
    r9.x = dot(r9.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 605: add r9.yz, r6.z, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t365 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec2<f32>(0.5, 1.0);
    r9.y = t365.x;
    r9.z = t365.y;
    // 606: add_sat r9.y, r9.y, r9.y
    r9.y = saturate(r9.y + r9.y);
    // 607: add r14.x, -cb4[19].w, l(1.00000000e+00)
    let t366 = (-m.ext[19].w) + 1.0;
    r14i.x = bitcast<i32>(t366);
    // 608: add r14.y, -r8.w, l(1.00000000e+00)
    let t367 = (-r8.w) + 1.0;
    r14i.y = bitcast<i32>(t367);
    // 609: mov_sat r14.z, r14.y
    let t368 = saturate(bitcast<f32>(r14i.y));
    r14i.z = bitcast<i32>(t368);
    // 610: min r14.x, r14.z, r14.x
    let t369 = min(bitcast<f32>(r14i.z), bitcast<f32>(r14i.x));
    r14i.x = bitcast<i32>(t369);
    // 611: mad r3.y, v7.y, r3.y, l(1.00000000e+00)
    r3.y = v7.y * r3.y + 1.0;
    // 612: mul_sat r3.y, r3.y, l(5.00000000e-01)
    r3.y = saturate(r3.y * 0.5);
    // 613: add r15.w, -r12.w, l(1.00000000e+00)
    let t370 = (-bitcast<f32>(r12i.w)) + 1.0;
    r15i.w = bitcast<i32>(t370);
    // 614: max r3.y, r3.y, r15.w
    r3.y = max(r3.y, bitcast<f32>(r15i.w));
    // 615: mul r3.y, r11.w, r3.y
    r3.y = bitcast<f32>(r11i.w) * r3.y;
    // 616: add r9.x, r9.x, l(6.00000024e-01)
    r9.x = r9.x + 0.6;
    // 617: mad_sat r9.x, r9.x, l(-4.16666651e+00), l(5.00000000e+00)
    r9.x = saturate(r9.x * -4.1666665 + 5.0);
    // 618: mul r3.y, r3.y, r9.x
    r3.y = r3.y * r9.x;
    // 619: mul r3.y, r9.y, r3.y
    r3.y = r9.y * r3.y;
    // 620: mul r9.x, r14.x, r3.y
    r9.x = bitcast<f32>(r14i.x) * r3.y;
    // 621: mul r0.w, r0.w, r9.x
    let t371 = bitcast<f32>(r0i.w) * r9.x;
    r0i.w = bitcast<i32>(t371);
    // 622: mul r0.w, r3.y, r0.w
    let t372 = r3.y * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t372);
    // 623: mad r19.xyzw, r18.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r19 = r18.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 624: add r3.y, r18.y, l(-1.00000000e+00)
    r3.y = r18.y + -1.0;
    // 625: mul r3.y, r3.y, l(1.11111112e-01)
    r3.y = r3.y * 0.11111111;
    // 626: max r3.y, r3.y, l(0.00000000e+00)
    r3.y = max(r3.y, 0.0);
    // 627: add r18.yzw, -r19.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t373 = (-r19.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r18.y = t373.x;
    r18.z = t373.y;
    r18.w = t373.z;
    // 628: mad r18.yzw, r3.y, r18.yyzw, r19.xxyz
    let t374 = r3.yyy * r18.yzw + r19.xyz;
    r18.y = t374.x;
    r18.z = t374.y;
    r18.w = t374.z;
    // 629: add_sat r18.yzw, r8.y, r18.yyzw
    let t375 = saturate(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r18.yzw);
    r18.y = t375.x;
    r18.z = t375.y;
    r18.w = t375.z;
    // 630: mad r19.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r5.xyzx
    let t376 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r5.xyz;
    r19.x = t376.x;
    r19.y = t376.y;
    r19.z = t376.z;
    // 631: dp3 r3.y, r19.xyzx, r19.xyzx
    r3.y = dot(r19.xyz, r19.xyz);
    // 632: max r3.y, r3.y, l(1.17549435e-38)
    r3.y = max(r3.y, 1.1754944e-38);
    // 633: rsq r3.y, r3.y
    r3.y = inverseSqrt(r3.y);
    // 634: mul r19.xyz, r3.y, r19.xyzx
    let t377 = r3.yyy * r19.xyz;
    r19.x = t377.x;
    r19.y = t377.y;
    r19.z = t377.z;
    // 635: dp3 r3.y, r11.xyzx, r19.xyzx
    r3.y = dot(r11.xyz, r19.xyz);
    // 636: add r3.y, r3.y, l(3.00000000e+00)
    r3.y = r3.y + 3.0;
    // 637: mul_sat r3.y, r3.y, l(2.50000000e-01)
    r3.y = saturate(r3.y * 0.25);
    // 638: mad r19.xyz, r17.xyzx, r3.y, -r18.yzwy
    let t378 = r17.xyz * r3.yyy + (-r18.yzw);
    r19.x = t378.x;
    r19.y = t378.y;
    r19.z = t378.z;
    // 639: mad r19.xyz, r18.x, r19.xyzx, r18.yzwy
    let t379 = r18.xxx * r19.xyz + r18.yzw;
    r19.x = t379.x;
    r19.y = t379.y;
    r19.z = t379.z;
    // 640: max r3.y, r6.w, l(0.00000000e+00)
    r3.y = max(bitcast<f32>(r6i.w), 0.0);
    // 641: max r3.y, r7.w, r3.y
    r3.y = max(bitcast<f32>(r7i.w), r3.y);
    // 642: max r3.y, r7.w, r3.y
    r3.y = max(bitcast<f32>(r7i.w), r3.y);
    // 643: add r6.w, r3.y, r13.x
    let t380 = r3.y + bitcast<f32>(r13i.x);
    r6i.w = bitcast<i32>(t380);
    // 644: mov_sat r20.xyz, r19.xyzx
    let t381 = saturate(r19.xyz);
    r20.x = t381.x;
    r20.y = t381.y;
    r20.z = t381.z;
    // 645: mad r21.xyz, r20.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t382 = r20.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t382.x;
    r21.y = t382.y;
    r21.z = t382.z;
    // 646: dp3 r8.y, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t383 = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.y = bitcast<i32>(t383);
    // 647: add r22.xyz, -r21.xyzx, r8.y
    let t384 = (-r21.xyz) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y));
    r22.x = t384.x;
    r22.y = t384.y;
    r22.z = t384.z;
    // 648: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t385 = r22.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t385.x;
    r21.y = t385.y;
    r21.z = t385.z;
    // 649: mad r22.xyz, r20.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t386 = r20.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22.x = t386.x;
    r22.y = t386.y;
    r22.z = t386.z;
    // 650: dp3 r8.y, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t387 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.y = bitcast<i32>(t387);
    // 651: add r23.xyz, -r22.xyzx, r8.y
    let t388 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y));
    r23.x = t388.x;
    r23.y = t388.y;
    r23.z = t388.z;
    // 652: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t389 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + r22.xyz;
    r22.x = t389.x;
    r22.y = t389.y;
    r22.z = t389.z;
    // 653: add r22.xyz, -r21.xyzx, r22.xyzx
    let t390 = (-r21.xyz) + r22.xyz;
    r22.x = t390.x;
    r22.y = t390.y;
    r22.z = t390.z;
    // 654: mad r21.xyz, r12.w, r22.xyzx, r21.xyzx
    let t391 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * r22.xyz + r21.xyz;
    r21.x = t391.x;
    r21.y = t391.y;
    r21.z = t391.z;
    // 655: mad r22.xyz, r8.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t392 = r8.www * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22.x = t392.x;
    r22.y = t392.y;
    r22.z = t392.z;
    // 656: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 657: mad r8.y, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    let t393 = r22.x * 0.5 + 0.5;
    r8i.y = bitcast<i32>(t393);
    // 658: mul r23.xyz, r8.y, r12.xyzx
    let t394 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r23.x = t394.x;
    r23.y = t394.y;
    r23.z = t394.z;
    // 659: mul_sat r9.x, cb4[20].y, l(8.99999976e-01)
    r9.x = saturate(m.ext[20].y * 0.9);
    // 660: add r9.y, r9.x, l(5.00000000e-01)
    r9.y = r9.x + 0.5;
    // 661: min r9.y, r9.y, l(1.00000000e+00)
    r9.y = min(r9.y, 1.0);
    // 662: add r11.w, r3.z, l(-1.00000000e+00)
    let t395 = bitcast<f32>(r3i.z) + -1.0;
    r11i.w = bitcast<i32>(t395);
    // 663: add_sat r12.w, -r11.w, l(1.00000000e+00)
    let t396 = saturate((-bitcast<f32>(r11i.w)) + 1.0);
    r12i.w = bitcast<i32>(t396);
    // 664: and r14.x, v10.x, l(1065353216)
    r14i.x = select(0i, -1i, front) & 1065353216i;
    // 665: mul r0.w, r0.w, r14.x
    let t397 = bitcast<f32>(r0i.w) * bitcast<f32>(r14i.x);
    r0i.w = bitcast<i32>(t397);
    // 666: mad r12.xyz, r12.xyzx, r8.y, r21.xyzx
    let t398 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r21.xyz;
    r12i.x = bitcast<i32>(t398.x);
    r12i.y = bitcast<i32>(t398.y);
    r12i.z = bitcast<i32>(t398.z);
    // 667: mul r12.xyz, r0.w, r12.xyzx
    let t399 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t399.x);
    r12i.y = bitcast<i32>(t399.y);
    r12i.z = bitcast<i32>(t399.z);
    // 668: mul r12.xyz, r9.y, r12.xyzx
    let t400 = r9.yyy * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t400.x);
    r12i.y = bitcast<i32>(t400.y);
    r12i.z = bitcast<i32>(t400.z);
    // 669: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t401 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t401.x;
    r21.y = t401.y;
    r21.z = t401.z;
    // 670: dp3 r0.w, r21.xyzx, r21.xyzx
    let t402 = dot(r21.xyz, r21.xyz);
    r0i.w = bitcast<i32>(t402);
    // 671: sqrt r0.w, r0.w
    let t403 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t403);
    // 672: mad r0.w, r0.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t404 = bitcast<f32>(r0i.w) * -0.06666667 + 1.0;
    r0i.w = bitcast<i32>(t404);
    // 673: max r0.w, r0.w, l(0.00000000e+00)
    let t405 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t405);
    // 674: mul r12.xyz, r0.w, r12.xyzx
    let t406 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t406.x);
    r12i.y = bitcast<i32>(t406.y);
    r12i.z = bitcast<i32>(t406.z);
    // 675: max r0.w, r12.w, r13.y
    let t407 = max(bitcast<f32>(r12i.w), bitcast<f32>(r13i.y));
    r0i.w = bitcast<i32>(t407);
    // 676: mul r12.xyz, r0.w, r12.xyzx
    let t408 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t408.x);
    r12i.y = bitcast<i32>(t408.y);
    r12i.z = bitcast<i32>(t408.z);
    // 677: mul_sat r12.xyz, r12.xyzx, cb0[7].xyzx
    let t409 = saturate(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * ac_light_color().xyz);
    r12i.x = bitcast<i32>(t409.x);
    r12i.y = bitcast<i32>(t409.y);
    r12i.z = bitcast<i32>(t409.z);
    // 678: mul r21.xy, r9.x, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t410 = r9.xx * vec2<f32>(-0.6, 0.8);
    r21.x = t410.x;
    r21.y = t410.y;
    // 679: mad r8.y, r9.x, l(6.70000017e-01), l(3.30000013e-01)
    let t411 = r9.x * 0.67 + 0.33;
    r8i.y = bitcast<i32>(t411);
    // 680: dp3 r9.y, r5.xyzx, r1.xyzx
    r9.y = dot(r5.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 681: add r12.w, -r9.y, l(1.00000000e+00)
    let t412 = (-r9.y) + 1.0;
    r12i.w = bitcast<i32>(t412);
    // 682: max r12.w, r12.w, l(9.99999975e-05)
    let t413 = max(bitcast<f32>(r12i.w), 0.0001);
    r12i.w = bitcast<i32>(t413);
    // 683: mul r15.w, r12.w, r12.w
    let t414 = bitcast<f32>(r12i.w) * bitcast<f32>(r12i.w);
    r15i.w = bitcast<i32>(t414);
    // 684: mul r12.w, r12.w, r15.w
    let t415 = bitcast<f32>(r12i.w) * bitcast<f32>(r15i.w);
    r12i.w = bitcast<i32>(t415);
    // 685: mul r12.w, r12.w, l(2.50000000e-01)
    let t416 = bitcast<f32>(r12i.w) * 0.25;
    r12i.w = bitcast<i32>(t416);
    // 686: min r6.x, r12.w, l(1.00000000e+00)
    let t417 = min(bitcast<f32>(r12i.w), 1.0);
    r6i.x = bitcast<i32>(t417);
    // 687: movc r12.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r12i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 688: mul r6.xy, r6.xyxx, r12.w
    let t418 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * vec2<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w));
    r6i.x = bitcast<i32>(t418.x);
    r6i.y = bitcast<i32>(t418.y);
    // 689: mul r21.zw, r6.xxxy, r8.y
    let t419 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y));
    r21.z = t419.x;
    r21.w = t419.y;
    // 690: ge r12.w, r2.y, r2.z
    r12i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.y) >= r2.z);
    // 691: and r12.w, r12.w, l(1065353216)
    r12i.w = r12i.w & 1065353216i;
    // 692: mov r24.xy, r2.zyzz
    let t420 = vec2<i32>(bitcast<i32>(r2.z), r2i.y);
    r24i.x = t420.x;
    r24i.y = t420.y;
    // 693: mov r24.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t421 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r24.z = bitcast<f32>(t421.x);
    r24i.w = t421.y;
    // 694: add r25.xy, r2.yzyy, -r24.xyxx
    let t422 = vec2<f32>(bitcast<f32>(r2i.y), r2.z) + (-vec2<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y)));
    r25i.x = bitcast<i32>(t422.x);
    r25i.y = bitcast<i32>(t422.y);
    // 695: mov r25.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t423 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r25i.z = t423.x;
    r25i.w = t423.y;
    // 696: mad r24.xyzw, r12.w, r25.xyzw, r24.xyzw
    let t424 = vec4<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w));
    r24i.x = bitcast<i32>(t424.x);
    r24i.y = bitcast<i32>(t424.y);
    r24.z = t424.z;
    r24i.w = bitcast<i32>(t424.w);
    // 697: ge r12.w, r2.x, r24.x
    r12i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r24i.x));
    // 698: and r12.w, r12.w, l(1065353216)
    r12i.w = r12i.w & 1065353216i;
    // 699: mov r25.xyz, r24.xywx
    let t425 = r24i.xyw;
    r25i.x = t425.x;
    r25i.y = t425.y;
    r25i.z = t425.z;
    // 700: mov r25.w, r2.x
    r25i.w = bitcast<i32>(r2.x);
    // 701: mov r24.xyw, r25.wywx
    let t426 = r25i.wyx;
    r24i.x = t426.x;
    r24i.y = t426.y;
    r24i.w = t426.z;
    // 702: add r24.xyzw, -r25.xyzw, r24.xyzw
    let t427 = (-vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w))) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w));
    r24i.x = bitcast<i32>(t427.x);
    r24i.y = bitcast<i32>(t427.y);
    r24.z = t427.z;
    r24i.w = bitcast<i32>(t427.w);
    // 703: mad r24.xyzw, r12.w, r24.xyzw, r25.xyzw
    let t428 = vec4<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w)) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r24i.x = bitcast<i32>(t428.x);
    r24i.y = bitcast<i32>(t428.y);
    r24.z = t428.z;
    r24i.w = bitcast<i32>(t428.w);
    // 704: min r12.w, r24.y, r24.w
    let t429 = min(bitcast<f32>(r24i.y), bitcast<f32>(r24i.w));
    r12i.w = bitcast<i32>(t429);
    // 705: add r12.w, -r12.w, r24.x
    let t430 = (-bitcast<f32>(r12i.w)) + bitcast<f32>(r24i.x);
    r12i.w = bitcast<i32>(t430);
    // 706: add r15.w, -r24.y, r24.w
    let t431 = (-bitcast<f32>(r24i.y)) + bitcast<f32>(r24i.w);
    r15i.w = bitcast<i32>(t431);
    // 707: mad r16.w, r12.w, l(6.00000000e+00), l(1.00000001e-10)
    r16.w = bitcast<f32>(r12i.w) * 6.0 + 1.0e-10;
    // 708: div r15.w, r15.w, r16.w
    let t432 = bitcast<f32>(r15i.w) / r16.w;
    r15i.w = bitcast<i32>(t432);
    // 709: add r15.w, r15.w, r24.z
    let t433 = bitcast<f32>(r15i.w) + r24.z;
    r15i.w = bitcast<i32>(t433);
    // 710: add r16.w, r24.x, l(1.00000001e-10)
    r16.w = bitcast<f32>(r24i.x) + 1.0e-10;
    // 711: div r12.w, r12.w, r16.w
    let t434 = bitcast<f32>(r12i.w) / r16.w;
    r12i.w = bitcast<i32>(t434);
    // 712: mul r16.w, r24.x, l(5.00000000e+01)
    r16.w = bitcast<f32>(r24i.x) * 50.0;
    // 713: mov_sat r16.w, r16.w
    r16.w = saturate(r16.w);
    // 714: mad r17.w, r12.w, l(5.00000000e-01), l(5.00000000e-01)
    r17.w = bitcast<f32>(r12i.w) * 0.5 + 0.5;
    // 715: mul r16.w, r16.w, r17.w
    r16.w = r16.w * r17.w;
    // 716: mad r17.w, r24.x, l(-4.00000006e-01), l(1.20000005e+00)
    r17.w = bitcast<f32>(r24i.x) * -0.4 + 1.2;
    // 717: mul_sat r16.w, r16.w, r17.w
    r16.w = saturate(r16.w * r17.w);
    // 718: add r24.xyz, |r15.w|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t435 = abs(vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r24i.x = bitcast<i32>(t435.x);
    r24i.y = bitcast<i32>(t435.y);
    r24.z = t435.z;
    // 719: frc r24.xyz, r24.xyzx
    let t436 = fract(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z));
    r24i.x = bitcast<i32>(t436.x);
    r24i.y = bitcast<i32>(t436.y);
    r24.z = t436.z;
    // 720: mad r24.xyz, r24.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t437 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r24i.x = bitcast<i32>(t437.x);
    r24i.y = bitcast<i32>(t437.y);
    r24.z = t437.z;
    // 721: add_sat r24.xyz, |r24.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t438 = saturate(abs(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r24i.x = bitcast<i32>(t438.x);
    r24i.y = bitcast<i32>(t438.y);
    r24.z = t438.z;
    // 722: add r24.xyz, r24.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t439 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r24i.x = bitcast<i32>(t439.x);
    r24i.y = bitcast<i32>(t439.y);
    r24.z = t439.z;
    // 723: mad r24.xyz, r16.w, r24.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t440 = r16.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(1.0, 1.0, 1.0);
    r24i.x = bitcast<i32>(t440.x);
    r24i.y = bitcast<i32>(t440.y);
    r24.z = t440.z;
    // 724: add_sat r12.w, r12.w, r12.w
    let t441 = saturate(bitcast<f32>(r12i.w) + bitcast<f32>(r12i.w));
    r12i.w = bitcast<i32>(t441);
    // 725: mad r24.xyz, r24.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t442 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r24i.x = bitcast<i32>(t442.x);
    r24i.y = bitcast<i32>(t442.y);
    r24.z = t442.z;
    // 726: mad r24.xyz, r12.w, r24.xyzx, -r18.yzwy
    let t443 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + (-r18.yzw);
    r24i.x = bitcast<i32>(t443.x);
    r24i.y = bitcast<i32>(t443.y);
    r24.z = t443.z;
    // 727: mad r22.xw, r18.x, l(2.00000003e-01, 0.00000000e+00, 0.00000000e+00, -8.99999976e-01), l(4.00000006e-01, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t444 = r18.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.x = t444.x;
    r22.w = t444.y;
    // 728: add r6.z, r6.z, r19.w
    let t445 = bitcast<f32>(r6i.z) + r19.w;
    r6i.z = bitcast<i32>(t445);
    // 729: add r12.w, -r22.x, l(1.00000000e+00)
    let t446 = (-r22.x) + 1.0;
    r12i.w = bitcast<i32>(t446);
    // 730: mul r6.z, r6.z, r12.w
    let t447 = bitcast<f32>(r6i.z) * bitcast<f32>(r12i.w);
    r6i.z = bitcast<i32>(t447);
    // 731: add r12.w, r19.w, r19.w
    let t448 = r19.w + r19.w;
    r12i.w = bitcast<i32>(t448);
    // 732: div r6.z, r6.z, r12.w
    let t449 = bitcast<f32>(r6i.z) / bitcast<f32>(r12i.w);
    r6i.z = bitcast<i32>(t449);
    // 733: add_sat r6.z, r6.z, r22.x
    let t450 = saturate(bitcast<f32>(r6i.z) + r22.x);
    r6i.z = bitcast<i32>(t450);
    // 734: min r6.z, r18.x, r6.z
    let t451 = min(r18.x, bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t451);
    // 735: add r24.xyz, r24.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t452 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r24i.x = bitcast<i32>(t452.x);
    r24i.y = bitcast<i32>(t452.y);
    r24.z = t452.z;
    // 736: mad r24.xyz, r6.z, r24.xyzx, r18.yzwy
    let t453 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r18.yzw;
    r24i.x = bitcast<i32>(t453.x);
    r24i.y = bitcast<i32>(t453.y);
    r24.z = t453.z;
    // 737: dp2 r6.z, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t454 = dot(vec2<f32>(-0.1, -0.3), r10.xz);
    r6i.z = bitcast<i32>(t454);
    // 738: dp3 r12.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t455 = dot(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z), vec3<f32>(0.299, 0.587, 0.114));
    r12i.w = bitcast<i32>(t455);
    // 739: mad r15.w, r8.w, l(-5.00000000e-01), r21.x
    let t456 = r8.w * -0.5 + r21.x;
    r15i.w = bitcast<i32>(t456);
    // 740: add r6.z, r6.z, r15.w
    let t457 = bitcast<f32>(r6i.z) + bitcast<f32>(r15i.w);
    r6i.z = bitcast<i32>(t457);
    // 741: add r6.z, r6.z, l(3.00000012e-01)
    let t458 = bitcast<f32>(r6i.z) + 0.3;
    r6i.z = bitcast<i32>(t458);
    // 742: add r25.xyz, -r24.xyzx, r12.w
    let t459 = (-vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z)) + vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w));
    r25i.x = bitcast<i32>(t459.x);
    r25i.y = bitcast<i32>(t459.y);
    r25i.z = bitcast<i32>(t459.z);
    // 743: mad r24.xyz, r6.z, r25.xyzx, r24.xyzx
    let t460 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z);
    r24i.x = bitcast<i32>(t460.x);
    r24i.y = bitcast<i32>(t460.y);
    r24.z = t460.z;
    // 744: mov r5.w, l(1.00000000e+00)
    r5i.w = bitcast<i32>(1.0);
    // 745: dp4 r25.x, cb2[25].xyzw, r5.xyzw
    let t461 = dot(ac_sh(0).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r25i.x = bitcast<i32>(t461);
    // 746: dp4 r25.y, cb2[26].xyzw, r5.xyzw
    let t462 = dot(ac_sh(1).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r25i.y = bitcast<i32>(t462);
    // 747: dp4 r25.z, cb2[27].xyzw, r5.xyzw
    let t463 = dot(ac_sh(2).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r25i.z = bitcast<i32>(t463);
    // 748: mul r26.xyzw, r5.yzzx, r5.xyzz
    r26 = r5.yzzx * r5.xyzz;
    // 749: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 750: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 751: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 752: mul r5.w, r5.y, r5.y
    let t464 = r5.y * r5.y;
    r5i.w = bitcast<i32>(t464);
    // 753: mad r5.w, r5.x, r5.x, -r5.w
    let t465 = r5.x * r5.x + (-bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t465);
    // 754: mad r26.xyz, cb2[31].xyzx, r5.w, r27.xyzx
    let t466 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r27.xyz;
    r26.x = t466.x;
    r26.y = t466.y;
    r26.z = t466.z;
    // 755: add r25.xyz, r25.xyzx, r26.xyzx
    let t467 = vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + r26.xyz;
    r25i.x = bitcast<i32>(t467.x);
    r25i.y = bitcast<i32>(t467.y);
    r25i.z = bitcast<i32>(t467.z);
    // 756: max r25.xyz, r25.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t468 = max(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r25i.x = bitcast<i32>(t468.x);
    r25i.y = bitcast<i32>(t468.y);
    r25i.z = bitcast<i32>(t468.z);
    // 757: dp3 r5.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t469 = dot(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t469);
    // 758: add r26.xyz, -r25.xyzx, r5.w
    let t470 = (-vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r26.x = t470.x;
    r26.y = t470.y;
    r26.z = t470.z;
    // 759: mad_sat r25.xyz, r26.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r25.xyzx
    let t471 = saturate(r26.xyz * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)));
    r25i.x = bitcast<i32>(t471.x);
    r25i.y = bitcast<i32>(t471.y);
    r25i.z = bitcast<i32>(t471.z);
    // 760: max r5.w, r14.y, l(7.50000000e-01)
    let t472 = max(bitcast<f32>(r14i.y), 0.75);
    r5i.w = bitcast<i32>(t472);
    // 761: min r5.w, r5.w, l(1.00000000e+00)
    let t473 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t473);
    // 762: max r16.xyz, r16.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t474 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r16i.x = bitcast<i32>(t474.x);
    r16i.y = bitcast<i32>(t474.y);
    r16i.z = bitcast<i32>(t474.z);
    // 763: min r16.xyz, r16.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t475 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r16i.x = bitcast<i32>(t475.x);
    r16i.y = bitcast<i32>(t475.y);
    r16i.z = bitcast<i32>(t475.z);
    // 764: add r15.xyz, r15.xyzx, r16.xyzx
    let t476 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r15i.x = bitcast<i32>(t476.x);
    r15i.y = bitcast<i32>(t476.y);
    r15i.z = bitcast<i32>(t476.z);
    // 765: max r6.z, r15.y, r15.x
    let t477 = max(bitcast<f32>(r15i.y), bitcast<f32>(r15i.x));
    r6i.z = bitcast<i32>(t477);
    // 766: max r6.z, r15.z, r6.z
    let t478 = max(bitcast<f32>(r15i.z), bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t478);
    // 767: min r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.09999990e+00, 1.00000000e+00)
    let t479 = min(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(2.1, 1.0));
    r6i.z = bitcast<i32>(t479.x);
    r6i.w = bitcast<i32>(t479.y);
    // 768: add r6.z, r6.z, l(-1.00000000e+00)
    let t480 = bitcast<f32>(r6i.z) + -1.0;
    r6i.z = bitcast<i32>(t480);
    // 769: mad r6.z, r6.z, l(4.54545438e-01), l(5.00000000e-01)
    let t481 = bitcast<f32>(r6i.z) * 0.45454544 + 0.5;
    r6i.z = bitcast<i32>(t481);
    // 770: max r6.z, r6.z, l(5.00000000e-01)
    let t482 = max(bitcast<f32>(r6i.z), 0.5);
    r6i.z = bitcast<i32>(t482);
    // 771: mad r15.xyz, r25.xyzx, r5.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t483 = vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r15i.x = bitcast<i32>(t483.x);
    r15i.y = bitcast<i32>(t483.y);
    r15i.z = bitcast<i32>(t483.z);
    // 772: mad r15.xyz, r6.z, r15.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t484 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r15i.x = bitcast<i32>(t484.x);
    r15i.y = bitcast<i32>(t484.y);
    r15i.z = bitcast<i32>(t484.z);
    // 773: add r5.w, -r22.y, r22.z
    let t485 = (-r22.y) + r22.z;
    r5i.w = bitcast<i32>(t485);
    // 774: mad r16.xyz, r15.xyzx, r5.w, r22.y
    let t486 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r22.yyy;
    r16i.x = bitcast<i32>(t486.x);
    r16i.y = bitcast<i32>(t486.y);
    r16i.z = bitcast<i32>(t486.z);
    // 775: mul r22.xyz, r3.z, r10.xyzx
    let t487 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz;
    r22.x = t487.x;
    r22.y = t487.y;
    r22.z = t487.z;
    // 776: max r5.w, r22.y, r22.x
    let t488 = max(r22.y, r22.x);
    r5i.w = bitcast<i32>(t488);
    // 777: max r5.w, r22.z, r5.w
    let t489 = max(r22.z, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t489);
    // 778: mul r5.w, r3.z, r5.w
    let t490 = bitcast<f32>(r3i.z) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t490);
    // 779: max r5.w, r5.w, l(0.00000000e+00)
    let t491 = max(bitcast<f32>(r5i.w), 0.0);
    r5i.w = bitcast<i32>(t491);
    // 780: min r5.w, r5.w, l(2.00000000e+00)
    let t492 = min(bitcast<f32>(r5i.w), 2.0);
    r5i.w = bitcast<i32>(t492);
    // 781: mad r22.xyz, r24.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t493 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r22.x = t493.x;
    r22.y = t493.y;
    r22.z = t493.z;
    // 782: add r5.w, r5.w, l(-1.00000000e+00)
    let t494 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t494);
    // 783: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    let t495 = bitcast<f32>(r5i.w) * 0.25 + 0.5;
    r5i.w = bitcast<i32>(t495);
    // 784: add r24.xyz, r16.xyzx, -r22.xyzx
    let t496 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + (-r22.xyz);
    r24i.x = bitcast<i32>(t496.x);
    r24i.y = bitcast<i32>(t496.y);
    r24.z = t496.z;
    // 785: mad r22.xyz, r5.w, r24.xyzx, r22.xyzx
    let t497 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r22.xyz;
    r22.x = t497.x;
    r22.y = t497.y;
    r22.z = t497.z;
    // 786: mad r6.xy, -r8.y, r6.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t498 = (-vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y))) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(1.0, 1.0);
    r6i.x = bitcast<i32>(t498.x);
    r6i.y = bitcast<i32>(t498.y);
    // 787: mad r8.yw, r8.w, l(0.00000000e+00, -9.99999940e-02, 0.00000000e+00, -2.50000000e-01), l(0.00000000e+00, 5.00000000e-01, 0.00000000e+00, -2.50000000e-01)
    let t499 = r8.ww * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r8i.y = bitcast<i32>(t499.x);
    r8.w = t499.y;
    // 788: add r5.w, -r8.y, l(1.00000000e+00)
    let t500 = (-bitcast<f32>(r8i.y)) + 1.0;
    r5i.w = bitcast<i32>(t500);
    // 789: mad r15.xyz, r15.xyzx, r5.w, r8.y
    let t501 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y));
    r15i.x = bitcast<i32>(t501.x);
    r15i.y = bitcast<i32>(t501.y);
    r15i.z = bitcast<i32>(t501.z);
    // 790: dp3 r5.w, r15.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t502 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t502);
    // 791: add r24.xyz, -r15.xyzx, r5.w
    let t503 = (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r24i.x = bitcast<i32>(t503.x);
    r24i.y = bitcast<i32>(t503.y);
    r24.z = t503.z;
    // 792: mad_sat r15.xyz, r8.w, r24.xyzx, r15.xyzx
    let t504 = saturate(r8.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r15i.x = bitcast<i32>(t504.x);
    r15i.y = bitcast<i32>(t504.y);
    r15i.z = bitcast<i32>(t504.z);
    // 793: mul r5.w, r18.x, r6.w
    let t505 = r18.x * bitcast<f32>(r6i.w);
    r5i.w = bitcast<i32>(t505);
    // 794: mul r5.w, r9.x, r5.w
    let t506 = r9.x * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t506);
    // 795: mul r6.z, r5.w, l(7.50000000e-01)
    let t507 = bitcast<f32>(r5i.w) * 0.75;
    r6i.z = bitcast<i32>(t507);
    // 796: mad r5.w, -r5.w, l(7.50000000e-01), l(1.00000000e+00)
    let t508 = (-bitcast<f32>(r5i.w)) * 0.75 + 1.0;
    r5i.w = bitcast<i32>(t508);
    // 797: add r6.w, -r6.w, r10.w
    let t509 = (-bitcast<f32>(r6i.w)) + bitcast<f32>(r10i.w);
    r6i.w = bitcast<i32>(t509);
    // 798: add r6.w, r6.w, l(1.00000000e+00)
    let t510 = bitcast<f32>(r6i.w) + 1.0;
    r6i.w = bitcast<i32>(t510);
    // 799: min r6.w, r6.w, l(1.00000000e+00)
    let t511 = min(bitcast<f32>(r6i.w), 1.0);
    r6i.w = bitcast<i32>(t511);
    // 800: add r6.w, r6.w, l(-1.00000000e+00)
    let t512 = bitcast<f32>(r6i.w) + -1.0;
    r6i.w = bitcast<i32>(t512);
    // 801: mad r6.w, r21.y, r6.w, l(1.00000000e+00)
    let t513 = r21.y * bitcast<f32>(r6i.w) + 1.0;
    r6i.w = bitcast<i32>(t513);
    // 802: mad r7.w, r7.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t514 = bitcast<f32>(r7i.w) * -0.7 + 1.0;
    r7i.w = bitcast<i32>(t514);
    // 803: min r6.w, r6.w, r7.w
    let t515 = min(bitcast<f32>(r6i.w), bitcast<f32>(r7i.w));
    r6i.w = bitcast<i32>(t515);
    // 804: mul r6.w, r18.x, r6.w
    let t516 = r18.x * bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t516);
    // 805: add r24.xyz, -r22.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t517 = (-r22.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r24i.x = bitcast<i32>(t517.x);
    r24i.y = bitcast<i32>(t517.y);
    r24.z = t517.z;
    // 806: mad r24.xyz, r6.w, r24.xyzx, r22.xyzx
    let t518 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r22.xyz;
    r24i.x = bitcast<i32>(t518.x);
    r24i.y = bitcast<i32>(t518.y);
    r24.z = t518.z;
    // 807: mov_sat r16.xyz, r16.xyzx
    let t519 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t519.x);
    r16i.y = bitcast<i32>(t519.y);
    r16i.z = bitcast<i32>(t519.z);
    // 808: add r19.xyz, r19.xyzx, -r20.xyzx
    let t520 = r19.xyz + (-r20.xyz);
    r19.x = t520.x;
    r19.y = t520.y;
    r19.z = t520.z;
    // 809: mad r19.xyz, r13.y, r19.xyzx, r20.xyzx
    let t521 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) * r19.xyz + r20.xyz;
    r19.x = t521.x;
    r19.y = t521.y;
    r19.z = t521.z;
    // 810: max r6.w, r17.y, r17.x
    let t522 = max(r17.y, r17.x);
    r6i.w = bitcast<i32>(t522);
    // 811: max r6.w, r17.z, r6.w
    let t523 = max(r17.z, bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t523);
    // 812: min r8.yw, r6.w, l(0.00000000e+00, 1.00000000e+01, 0.00000000e+00, 7.00000000e+00)
    let t524 = min(vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), vec2<f32>(10.0, 7.0));
    r8i.y = bitcast<i32>(t524.x);
    r8.w = t524.y;
    // 813: mad r17.xyz, r16.xyzx, r22.w, r19.xyzx
    let t525 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r22.www + r19.xyz;
    r17.x = t525.x;
    r17.y = t525.y;
    r17.z = t525.z;
    // 814: dp3 r6.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t526 = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t526);
    // 815: add r7.w, r8.y, l(-1.00000000e+00)
    let t527 = bitcast<f32>(r8i.y) + -1.0;
    r7i.w = bitcast<i32>(t527);
    // 816: add r19.xyz, -r17.xyzx, r6.w
    let t528 = (-r17.xyz) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r19.x = t528.x;
    r19.y = t528.y;
    r19.z = t528.z;
    // 817: mad r19.xyz, -r7.w, r19.xyzx, r17.xyzx
    let t529 = (-vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w))) * r19.xyz + r17.xyz;
    r19.x = t529.x;
    r19.y = t529.y;
    r19.z = t529.z;
    // 818: min r3.yz, r3.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t530 = min(vec2<f32>(r3.y, bitcast<f32>(r3i.z)), vec2<f32>(1.0, 1.0));
    r3.y = t530.x;
    r3i.z = bitcast<i32>(t530.y);
    // 819: dp3 r6.w, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t531 = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t531);
    // 820: add r25.xyz, -r20.xyzx, r6.w
    let t532 = (-r20.xyz) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r25i.x = bitcast<i32>(t532.x);
    r25i.y = bitcast<i32>(t532.y);
    r25i.z = bitcast<i32>(t532.z);
    // 821: mad r25.xyz, r3.z, r25.xyzx, r20.xyzx
    let t533 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + r20.xyz;
    r25i.x = bitcast<i32>(t533.x);
    r25i.y = bitcast<i32>(t533.y);
    r25i.z = bitcast<i32>(t533.z);
    // 822: dp2 r3.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t534 = dot(vec2<f32>(0.2, 0.4), r10.xz);
    r3i.z = bitcast<i32>(t534);
    // 823: add r6.w, r14.w, r8.w
    let t535 = bitcast<f32>(r14i.w) + r8.w;
    r6i.w = bitcast<i32>(t535);
    // 824: add r3.z, r3.z, r6.w
    let t536 = bitcast<f32>(r3i.z) + bitcast<f32>(r6i.w);
    r3i.z = bitcast<i32>(t536);
    // 825: add r3.z, r3.z, l(-8.00000012e-01)
    let t537 = bitcast<f32>(r3i.z) + -0.8;
    r3i.z = bitcast<i32>(t537);
    // 826: mad r3.z, r3.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t538 = bitcast<f32>(r3i.z) * -0.16129033 + 1.0;
    r3i.z = bitcast<i32>(t538);
    // 827: max r3.z, r3.z, l(3.30000013e-01)
    let t539 = max(bitcast<f32>(r3i.z), 0.33);
    r3i.z = bitcast<i32>(t539);
    // 828: min r3.z, r3.z, l(1.00000000e+00)
    let t540 = min(bitcast<f32>(r3i.z), 1.0);
    r3i.z = bitcast<i32>(t540);
    // 829: dp3 r6.w, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t541 = dot(r10.xyz, vec3<f32>(0.8, 1.0, 0.6));
    r6i.w = bitcast<i32>(t541);
    // 830: add r10.xyz, r16.xyzx, r25.xyzx
    let t542 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z));
    r10.x = t542.x;
    r10.y = t542.y;
    r10.z = t542.z;
    // 831: mul_sat r10.xyz, r3.z, r10.xyzx
    let t543 = saturate(vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz);
    r10.x = t543.x;
    r10.y = t543.y;
    r10.z = t543.z;
    // 832: mul r3.z, r18.x, r14.w
    let t544 = r18.x * bitcast<f32>(r14i.w);
    r3i.z = bitcast<i32>(t544);
    // 833: mul_sat r3.z, r6.w, r3.z
    let t545 = saturate(bitcast<f32>(r6i.w) * bitcast<f32>(r3i.z));
    r3i.z = bitcast<i32>(t545);
    // 834: add r16.xyz, -r10.xyzx, r18.yzwy
    let t546 = (-r10.xyz) + r18.yzw;
    r16i.x = bitcast<i32>(t546.x);
    r16i.y = bitcast<i32>(t546.y);
    r16i.z = bitcast<i32>(t546.z);
    // 835: mad r16.xyw, r3.z, r16.yzyx, r10.yzyx
    let t547 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.x)) + r10.yzx;
    r16i.x = bitcast<i32>(t547.x);
    r16i.y = bitcast<i32>(t547.y);
    r16.w = t547.z;
    // 836: ge r3.z, r16.x, r16.y
    r3i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r16i.y));
    // 837: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 838: mov r25.xy, r16.yxyy
    let t548 = r16i.yx;
    r25i.x = t548.x;
    r25i.y = t548.y;
    // 839: mov r25.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t549 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r25i.z = t549.x;
    r25i.w = t549.y;
    // 840: add r26.xy, r16.xyxx, -r25.xyxx
    let t550 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) + (-vec2<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y)));
    r26.x = t550.x;
    r26.y = t550.y;
    // 841: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t551 = vec2<f32>(1.0, -1.0);
    r26.z = t551.x;
    r26.w = t551.y;
    // 842: mad r25.xyzw, r3.z, r26.xyzw, r25.xyzw
    let t552 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t552.x);
    r25i.y = bitcast<i32>(t552.y);
    r25i.z = bitcast<i32>(t552.z);
    r25i.w = bitcast<i32>(t552.w);
    // 843: ge r3.z, r16.w, r25.x
    r3i.z = select(i32(0i), i32(-1i), r16.w >= bitcast<f32>(r25i.x));
    // 844: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 845: mov r16.xyz, r25.xywx
    let t553 = r25i.xyw;
    r16i.x = t553.x;
    r16i.y = t553.y;
    r16i.z = t553.z;
    // 846: mov r25.xyw, r16.wywx
    let t554 = vec3<i32>(bitcast<i32>(r16.w), r16i.y, r16i.x);
    r25i.x = t554.x;
    r25i.y = t554.y;
    r25i.w = t554.z;
    // 847: add r25.xyzw, -r16.xyzw, r25.xyzw
    let t555 = (-vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w)) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t555.x);
    r25i.y = bitcast<i32>(t555.y);
    r25i.z = bitcast<i32>(t555.z);
    r25i.w = bitcast<i32>(t555.w);
    // 848: mad r16.xyzw, r3.z, r25.xyzw, r16.xyzw
    let t556 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
    r16i.x = bitcast<i32>(t556.x);
    r16i.y = bitcast<i32>(t556.y);
    r16i.z = bitcast<i32>(t556.z);
    r16.w = t556.w;
    // 849: min r3.z, r16.y, r16.w
    let t557 = min(bitcast<f32>(r16i.y), r16.w);
    r3i.z = bitcast<i32>(t557);
    // 850: add r3.z, -r3.z, r16.x
    let t558 = (-bitcast<f32>(r3i.z)) + bitcast<f32>(r16i.x);
    r3i.z = bitcast<i32>(t558);
    // 851: add r6.w, -r16.y, r16.w
    let t559 = (-bitcast<f32>(r16i.y)) + r16.w;
    r6i.w = bitcast<i32>(t559);
    // 852: mad r7.w, r3.z, l(6.00000000e+00), l(1.00000001e-10)
    let t560 = bitcast<f32>(r3i.z) * 6.0 + 1.0e-10;
    r7i.w = bitcast<i32>(t560);
    // 853: div r6.w, r6.w, r7.w
    let t561 = bitcast<f32>(r6i.w) / bitcast<f32>(r7i.w);
    r6i.w = bitcast<i32>(t561);
    // 854: add r6.w, r6.w, r16.z
    let t562 = bitcast<f32>(r6i.w) + bitcast<f32>(r16i.z);
    r6i.w = bitcast<i32>(t562);
    // 855: add r7.w, r16.x, l(1.00000001e-10)
    let t563 = bitcast<f32>(r16i.x) + 1.0e-10;
    r7i.w = bitcast<i32>(t563);
    // 856: div r3.z, r3.z, r7.w
    let t564 = bitcast<f32>(r3i.z) / bitcast<f32>(r7i.w);
    r3i.z = bitcast<i32>(t564);
    // 857: ge r7.w, r17.y, r17.z
    r7i.w = select(i32(0i), i32(-1i), r17.y >= r17.z);
    // 858: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 859: add r8.y, -r17.z, r17.y
    let t565 = (-r17.z) + r17.y;
    r8i.y = bitcast<i32>(t565);
    // 860: mad r7.w, r7.w, r8.y, r17.z
    let t566 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.y) + r17.z;
    r7i.w = bitcast<i32>(t566);
    // 861: ge r8.y, r17.x, r7.w
    r8i.y = select(i32(0i), i32(-1i), r17.x >= bitcast<f32>(r7i.w));
    // 862: and r8.y, r8.y, l(1065353216)
    r8i.y = r8i.y & 1065353216i;
    // 863: add r8.w, -r7.w, r17.x
    r8.w = (-bitcast<f32>(r7i.w)) + r17.x;
    // 864: mad r7.w, r8.y, r8.w, r7.w
    let t567 = bitcast<f32>(r8i.y) * r8.w + bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t567);
    // 865: min r7.w, r16.x, r7.w
    let t568 = min(bitcast<f32>(r16i.x), bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t568);
    // 866: add r10.xyz, |r6.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t569 = abs(vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10.x = t569.x;
    r10.y = t569.y;
    r10.z = t569.z;
    // 867: frc r10.xyz, r10.xyzx
    let t570 = fract(r10.xyz);
    r10.x = t570.x;
    r10.y = t570.y;
    r10.z = t570.z;
    // 868: mad r10.xyz, r10.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t571 = r10.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10.x = t571.x;
    r10.y = t571.y;
    r10.z = t571.z;
    // 869: add_sat r10.xyz, |r10.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t572 = saturate(abs(r10.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r10.x = t572.x;
    r10.y = t572.y;
    r10.z = t572.z;
    // 870: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t573 = r10.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r10.x = t573.x;
    r10.y = t573.y;
    r10.z = t573.z;
    // 871: mad r10.xyz, r3.z, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t574 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r10.x = t574.x;
    r10.y = t574.y;
    r10.z = t574.z;
    // 872: mul r3.z, r11.w, l(5.00000000e-01)
    let t575 = bitcast<f32>(r11i.w) * 0.5;
    r3i.z = bitcast<i32>(t575);
    // 873: max r3.z, r3.z, l(0.00000000e+00)
    let t576 = max(bitcast<f32>(r3i.z), 0.0);
    r3i.z = bitcast<i32>(t576);
    // 874: min r3.z, r3.z, l(5.00000000e-01)
    let t577 = min(bitcast<f32>(r3i.z), 0.5);
    r3i.z = bitcast<i32>(t577);
    // 875: mad_sat r6.w, r9.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t578 = saturate(r9.z * -0.5 + 1.0);
    r6i.w = bitcast<i32>(t578);
    // 876: add r3.y, r3.y, -r6.w
    r3.y = r3.y + (-bitcast<f32>(r6i.w));
    // 877: mad_sat r3.y, r3.z, r3.y, r6.w
    r3.y = saturate(bitcast<f32>(r3i.z) * r3.y + bitcast<f32>(r6i.w));
    // 878: mov_sat r11.w, r11.w
    let t579 = saturate(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t579);
    // 879: mul r3.z, r11.w, r13.x
    let t580 = bitcast<f32>(r11i.w) * bitcast<f32>(r13i.x);
    r3i.z = bitcast<i32>(t580);
    // 880: max r3.y, r3.z, r3.y
    r3.y = max(bitcast<f32>(r3i.z), r3.y);
    // 881: mad r10.xyz, r7.w, r10.xyzx, -r19.xyzx
    let t581 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r10.xyz + (-r19.xyz);
    r10.x = t581.x;
    r10.y = t581.y;
    r10.z = t581.z;
    // 882: mad r10.xyz, r3.y, r10.xyzx, r19.xyzx
    let t582 = r3.yyy * r10.xyz + r19.xyz;
    r10.x = t582.x;
    r10.y = t582.y;
    r10.z = t582.z;
    // 883: mad r3.y, r13.w, l(-5.00000000e-01), l(1.00000000e+00)
    r3.y = bitcast<f32>(r13i.w) * -0.5 + 1.0;
    // 884: add_sat r3.z, r13.z, l(2.00000003e-01)
    let t583 = saturate(bitcast<f32>(r13i.z) + 0.2);
    r3i.z = bitcast<i32>(t583);
    // 885: add r3.z, r3.y, r3.z
    let t584 = r3.y + bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t584);
    // 886: mul r3.z, r3.z, l(-4.00000006e-01)
    let t585 = bitcast<f32>(r3i.z) * -0.4;
    r3i.z = bitcast<i32>(t585);
    // 887: add r3.y, r3.y, r3.y
    r3.y = r3.y + r3.y;
    // 888: div r3.y, r3.z, r3.y
    r3.y = bitcast<f32>(r3i.z) / r3.y;
    // 889: add_sat r3.y, r3.y, l(4.00000006e-01)
    r3.y = saturate(r3.y + 0.4);
    // 890: mul r3.y, r8.z, r3.y
    r3.y = bitcast<f32>(r8i.z) * r3.y;
    // 891: mul r3.y, r14.x, r3.y
    r3.y = bitcast<f32>(r14i.x) * r3.y;
    // 892: mul r3.y, r9.x, r3.y
    r3.y = r9.x * r3.y;
    // 893: mul r3.y, r14.z, r3.y
    r3.y = bitcast<f32>(r14i.z) * r3.y;
    // 894: mul r3.z, r0.w, r3.y
    let t586 = bitcast<f32>(r0i.w) * r3.y;
    r3i.z = bitcast<i32>(t586);
    // 895: mad r8.yzw, r18.yyzw, r21.z, r6.x
    let t587 = r18.yzw * r21.zzz + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x));
    r8i.y = bitcast<i32>(t587.x);
    r8i.z = bitcast<i32>(t587.y);
    r8.w = t587.z;
    // 896: mad r6.xyw, r22.xyxz, r21.w, r6.y
    let t588 = r22.xyz * r21.www + vec3<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.y), bitcast<f32>(r6i.y));
    r6i.x = bitcast<i32>(t588.x);
    r6i.y = bitcast<i32>(t588.y);
    r6i.w = bitcast<i32>(t588.z);
    // 897: mul r6.xyw, r6.xyxw, r8.yzyw
    let t589 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w);
    r6i.x = bitcast<i32>(t589.x);
    r6i.y = bitcast<i32>(t589.y);
    r6i.w = bitcast<i32>(t589.z);
    // 898: mad r8.yzw, r15.xxyz, r6.z, r5.w
    let t590 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r8i.y = bitcast<i32>(t590.x);
    r8i.z = bitcast<i32>(t590.y);
    r8.w = t590.z;
    // 899: mul r6.xyz, r6.xywx, r8.yzwy
    let t591 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w);
    r6i.x = bitcast<i32>(t591.x);
    r6i.y = bitcast<i32>(t591.y);
    r6i.z = bitcast<i32>(t591.z);
    // 900: mul r6.xyz, r24.xyzx, r6.xyzx
    let t592 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t592.x);
    r6i.y = bitcast<i32>(t592.y);
    r6i.z = bitcast<i32>(t592.z);
    // 901: mad r6.xyz, r6.xyzx, r10.xyzx, r23.xyzx
    let t593 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * r10.xyz + r23.xyz;
    r6i.x = bitcast<i32>(t593.x);
    r6i.y = bitcast<i32>(t593.y);
    r6i.z = bitcast<i32>(t593.z);
    // 902: lt r5.w, l(5.00000000e-01), r3.z
    r5i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r3i.z));
    // 903: mad r0.w, r3.y, r0.w, l(-5.00000000e-01)
    let t594 = r3.y * bitcast<f32>(r0i.w) + -0.5;
    r0i.w = bitcast<i32>(t594);
    // 904: mad r0.w, -r0.w, l(2.00000000e+00), l(1.00000000e+00)
    let t595 = (-bitcast<f32>(r0i.w)) * 2.0 + 1.0;
    r0i.w = bitcast<i32>(t595);
    // 905: add r8.yzw, -r20.xxyz, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t596 = (-r20.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.y = bitcast<i32>(t596.x);
    r8i.z = bitcast<i32>(t596.y);
    r8.w = t596.z;
    // 906: mad r8.yzw, -r0.w, r8.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t597 = (-vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.y = bitcast<i32>(t597.x);
    r8i.z = bitcast<i32>(t597.y);
    r8.w = t597.z;
    // 907: add r0.w, r3.z, r3.z
    let t598 = bitcast<f32>(r3i.z) + bitcast<f32>(r3i.z);
    r0i.w = bitcast<i32>(t598);
    // 908: mul r10.xyz, r20.xyzx, r0.w
    let t599 = r20.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r10.x = t599.x;
    r10.y = t599.y;
    r10.z = t599.z;
    // 909: movc_sat r8.yzw, r5.w, r8.yyzw, r10.xxyz
    let t600 = saturate(select(r10.xyz, vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w), (r5i.www != vec3<i32>(0i))));
    r8i.y = bitcast<i32>(t600.x);
    r8i.z = bitcast<i32>(t600.y);
    r8.w = t600.z;
    // 910: mad r6.xyz, r7.xyzx, r6.xyzx, r8.yzwy
    let t601 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w);
    r6i.x = bitcast<i32>(t601.x);
    r6i.y = bitcast<i32>(t601.y);
    r6i.z = bitcast<i32>(t601.z);
    // 911: add r6.xyz, r6.xyzx, r12.xyzx
    let t602 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r6i.x = bitcast<i32>(t602.x);
    r6i.y = bitcast<i32>(t602.y);
    r6i.z = bitcast<i32>(t602.z);
    // 912: min r0.w, r10.w, l(1.00000000e+00)
    let t603 = min(bitcast<f32>(r10i.w), 1.0);
    r0i.w = bitcast<i32>(t603);
    // 913: max r0.w, r0.w, l(9.80000019e-01)
    let t604 = max(bitcast<f32>(r0i.w), 0.98);
    r0i.w = bitcast<i32>(t604);
    // 914: max r6.xyz, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t605 = max(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r6i.x = bitcast<i32>(t605.x);
    r6i.y = bitcast<i32>(t605.y);
    r6i.z = bitcast<i32>(t605.z);
    // 915: min r6.xyz, r0.w, r6.xyzx
    let t606 = min(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t606.x);
    r6i.y = bitcast<i32>(t606.y);
    r6i.z = bitcast<i32>(t606.z);
    // 916: mad r5.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r11.xyzx
    let t607 = r5.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r11.xyz;
    r5.x = t607.x;
    r5.y = t607.y;
    r5.z = t607.z;
    // 917: dp3 r0.w, r5.xyzx, r5.xyzx
    let t608 = dot(r5.xyz, r5.xyz);
    r0i.w = bitcast<i32>(t608);
    // 918: max r0.w, r0.w, l(1.17549435e-38)
    let t609 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t609);
    // 919: rsq r0.w, r0.w
    let t610 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t610);
    // 920: mul r5.xyz, r0.w, r5.xyzx
    let t611 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz;
    r5.x = t611.x;
    r5.y = t611.y;
    r5.z = t611.z;
    // 921: dp3 r0.w, -r5.xyzx, r1.xyzx
    let t612 = dot((-r5.xyz), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t612);
    // 922: dp3 r3.y, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.y = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 923: add r5.xyz, r3.y, -cb0[7].xyzx
    let t613 = r3.yyy + (-ac_light_color().xyz);
    r5.x = t613.x;
    r5.y = t613.y;
    r5.z = t613.z;
    // 924: mad_sat r5.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t614 = saturate(r5.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r5.x = t614.x;
    r5.y = t614.y;
    r5.z = t614.z;
    // 925: mad r4.xyz, r4.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t615 = r4.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t615.x;
    r4.y = t615.y;
    r4.z = t615.z;
    // 926: dp3 r3.y, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.y = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 927: add r7.xyz, -r4.xyzx, r3.y
    let t616 = (-r4.xyz) + r3.yyy;
    r7i.x = bitcast<i32>(t616.x);
    r7i.y = bitcast<i32>(t616.y);
    r7i.z = bitcast<i32>(t616.z);
    // 928: add_sat r4.xyz, r4.xyzx, -r7.xyzx
    let t617 = saturate(r4.xyz + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))));
    r4.x = t617.x;
    r4.y = t617.y;
    r4.z = t617.z;
    // 929: dp3 r1.x, v9.xyzx, r1.xyzx
    let t618 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t618);
    // 930: add_sat r0.w, r0.w, l(2.50000000e-01)
    let t619 = saturate(bitcast<f32>(r0i.w) + 0.25);
    r0i.w = bitcast<i32>(t619);
    // 931: mul r0.w, r0.w, cb4[20].z
    let t620 = bitcast<f32>(r0i.w) * m.ext[20].z;
    r0i.w = bitcast<i32>(t620);
    // 932: mul r5.xyz, r5.xyzx, r0.w
    let t621 = r5.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r5.x = t621.x;
    r5.y = t621.y;
    r5.z = t621.z;
    // 933: mul r4.xyz, r4.xyzx, r5.xyzx
    let t622 = r4.xyz * r5.xyz;
    r4.x = t622.x;
    r4.y = t622.y;
    r4.z = t622.z;
    // 934: max r0.w, r9.y, r1.x
    let t623 = max(r9.y, bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t623);
    // 935: add r0.w, r0.w, l(5.00000000e-01)
    let t624 = bitcast<f32>(r0i.w) + 0.5;
    r0i.w = bitcast<i32>(t624);
    // 936: add_sat r0.w, -r0.w, l(1.00000000e+00)
    let t625 = saturate((-bitcast<f32>(r0i.w)) + 1.0);
    r0i.w = bitcast<i32>(t625);
    // 937: mul r0.w, r0.w, r9.w
    let t626 = bitcast<f32>(r0i.w) * r9.w;
    r0i.w = bitcast<i32>(t626);
    // 938: mad r1.xyz, r4.xyzx, r0.w, r6.xyzx
    let t627 = r4.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r1i.x = bitcast<i32>(t627.x);
    r1.y = t627.y;
    r1i.z = bitcast<i32>(t627.z);
    // 939: mul r4.x, cb4[17].w, l(1.00001001e+00)
    r4.x = m.ext[17].w * 1.00001;
    // 940: mad r0.w, cb4[17].z, l(8.00000012e-01), l(2.00000003e-01)
    let t628 = m.ext[17].z * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t628);
    // 941: add r5.xyz, -r2.xyzx, cb4[16].xyzx
    let t629 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + m.ext[16].xyz;
    r5.x = t629.x;
    r5.y = t629.y;
    r5.z = t629.z;
    // 942: mad r5.xyz, r0.w, r5.xyzx, r2.xyzx
    let t630 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r5.x = t630.x;
    r5.y = t630.y;
    r5.z = t630.z;
    // 943: max r5.xyz, r5.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t631 = max(r5.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r5.x = t631.x;
    r5.y = t631.y;
    r5.z = t631.z;
    // 944: min r5.xyz, r5.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t632 = min(r5.xyz, vec3<f32>(0.95, 0.95, 0.95));
    r5.x = t632.x;
    r5.y = t632.y;
    r5.z = t632.z;
    // 945: mul r0.w, cb4[24].z, cb4[24].y
    let t633 = m.color1.z * m.color1.y;
    r0i.w = bitcast<i32>(t633);
    // 946: mul r0.w, r0.w, cb4[24].w
    let t634 = bitcast<f32>(r0i.w) * m.color1.w;
    r0i.w = bitcast<i32>(t634);
    // 947: mul r3.y, r0.w, l(3.49999994e-01)
    r3.y = bitcast<f32>(r0i.w) * 0.35;
    // 948: mad r0.w, r0.w, l(3.90000010e+00), l(1.00000001e-01)
    let t635 = bitcast<f32>(r0i.w) * 3.9 + 0.1;
    r0i.w = bitcast<i32>(t635);
    // 949: mad r0.w, r8.x, r0.w, r3.y
    let t636 = bitcast<f32>(r8i.x) * bitcast<f32>(r0i.w) + r3.y;
    r0i.w = bitcast<i32>(t636);
    // 950: add r0.w, r0.w, l(-3.49999994e-01)
    let t637 = bitcast<f32>(r0i.w) + -0.35;
    r0i.w = bitcast<i32>(t637);
    // 951: max r0.w, r0.w, l(0.00000000e+00)
    let t638 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t638);
    // 952: min r0.w, r0.w, l(8.99999976e-01)
    let t639 = min(bitcast<f32>(r0i.w), 0.9);
    r0i.w = bitcast<i32>(t639);
    // 953: min r0.w, r0.w, cb4[20].w
    let t640 = min(bitcast<f32>(r0i.w), m.ext[20].w);
    r0i.w = bitcast<i32>(t640);
    // 954: add r5.xyz, -r1.xyzx, r5.xyzx
    let t641 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + r5.xyz;
    r5.x = t641.x;
    r5.y = t641.y;
    r5.z = t641.z;
    // 955: mad r1.xyz, r0.w, r5.xyzx, r1.xyzx
    let t642 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t642.x);
    r1.y = t642.y;
    r1i.z = bitcast<i32>(t642.z);
    // 956: add r2.xyz, -r1.xyzx, r2.xyzx
    let t643 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r2.x = t643.x;
    r2i.y = bitcast<i32>(t643.y);
    r2.z = t643.z;
    // 957: mad o0.xyz, cb4[21].x, r2.xyzx, r1.xyzx
    let t644 = m.ext[21].xxx * vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    o0.x = t644.x;
    o0.y = t644.y;
    o0.z = t644.z;
    // 958: mul r0.xw, r0.xxxy, cb0[22].xxxy
    let t645 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t645.x);
    r0i.w = bitcast<i32>(t645.y);
    // 959: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 960: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t646 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t646);
    // 961: movc r0.y, r1.x, r0.y, r0.w
    r0i.y = select(r0i.w, r0i.y, (r1i.x != i32(0i)));
    // 962: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t647 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t647.x);
    r0i.y = bitcast<i32>(t647.y);
    // 963: ge r0.w, r0.x, -r0.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 964: frc r0.x, |r0.x|
    let t648 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t648);
    // 965: movc r0.x, r0.w, r0.x, -r0.x
    let t649 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.w != i32(0i)));
    r0i.x = bitcast<i32>(t649);
    // 966: ge r0.w, r0.y, -r0.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 967: frc r0.y, |r0.y|
    let t650 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t650);
    // 968: movc r0.y, r0.w, r0.y, -r0.y
    let t651 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.w != i32(0i)));
    r0i.y = bitcast<i32>(t651);
    // 969: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t652 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t652.x);
    r0i.y = bitcast<i32>(t652.y);
    // 970: ftoi r0.xy, r0.xyxx
    let t653 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t653.x;
    r0i.y = t653.y;
    // 971: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 972: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 973: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t654 = 0.0625 * ac_acs_alpha_t_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t654);
    // 974: mov_sat r4.x, r4.x
    r4.x = saturate(r4.x);
    // 975: ge r0.y, r4.x, r0.x
    r0i.y = select(i32(0i), i32(-1i), r4.x >= bitcast<f32>(r0i.x));
    // 976: max r0.w, r1.w, r3.x
    let t655 = max(r1.w, r3.x);
    r0i.w = bitcast<i32>(t655);
    // 977: max r0.z, r0.z, r0.w
    r0.z = max(r0.z, bitcast<f32>(r0i.w));
    // 978: max r0.z, r4.w, r0.z
    r0.z = max(r4.w, r0.z);
    // 979: mad r0.z, -r2.w, r3.w, r0.z
    r0.z = (-bitcast<f32>(r2i.w)) * bitcast<f32>(r3i.w) + r0.z;
    // 980: mad r0.z, cb4[18].y, r0.z, r4.w
    r0.z = m.ext[18].y * r0.z + r4.w;
    // 981: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t656 = saturate(r0.z * 1.00001);
    r0i.w = bitcast<i32>(t656);
    // 982: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 983: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t657 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t657.x;
    r0i.y = t657.y;
    // 984: add r0.x, -r0.z, r0.x
    let t658 = (-r0.z) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t658);
    // 985: mad r0.x, cb4[22].y, r0.x, r0.z
    let t659 = m.ext[22].y * bitcast<f32>(r0i.x) + r0.z;
    r0i.x = bitcast<i32>(t659);
    // 986: min r0.x, r0.x, r0.z
    let t660 = min(bitcast<f32>(r0i.x), r0.z);
    r0i.x = bitcast<i32>(t660);
    // 987: mul r0.x, r0.x, cb4[18].w
    let t661 = bitcast<f32>(r0i.x) * m.ext[18].w;
    r0i.x = bitcast<i32>(t661);
    // 988: min r0.x, r0.x, r0.y
    let t662 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t662);
    // 989: max r0.y, cb4[19].y, l(1.09999999e-02)
    let t663 = max(m.ext[19].y, 0.011);
    r0i.y = bitcast<i32>(t663);
    // 990: min r0.y, r0.y, l(1.00000000e+00)
    let t664 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t664);
    // 991: add r0.z, r0.x, l(-8.99999961e-03)
    r0.z = bitcast<f32>(r0i.x) + -0.009;
    // 992: round_pi r0.z, r0.z
    r0.z = ceil(r0.z);
    // 993: min r0.x, r0.z, r0.x
    let t665 = min(r0.z, bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t665);
    // 994: add r0.y, -r0.y, r0.x
    let t666 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t666);
    // 995: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 996: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 997: mov o0.w, r0.x
    let t667 = bitcast<f32>(r0i.x);
    o0.w = t667;
    // 998: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs_alpha_t(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sd = m.ext[11];
    let lw = m.color1.z * m.color1.y * m.color1.w;
    let w = (1.0 - ac_sample_level(line_tex, 3u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0), 0.0).b) * lw * 0.006;
    return v.pos + v.normal * w * reach;
}

// AC/acs_alpha, the line pass, pixel program.
const ac_acs_alpha_t_line_icb = array<vec4<f32>, 16>(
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
fn ac_acs_alpha_t_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v4 = vec4<f32>(i.uv0, ac_view_depth(i), 0.0);
    let v5 = vec4<f32>(i.tangent, 0.0);
    let v6 = vec4<f32>(i.normal, 0.0);
    let v7 = vec4<f32>(i.bitangent, 0.0);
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
    // 52: add r0.xy, cb1[28].xyxx, cb1[28].xyxx
    let t1 = m.over1.xy + m.over1.xy;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    // 53: mul r0.zw, cb1[25].xxxz, cb1[27].zzzw
    let t2 = m.color2.xz * m.shadow.zw;
    r0i.z = bitcast<i32>(t2.x);
    r0i.w = bitcast<i32>(t2.y);
    // 54: add r1.x, -cb1[26].x, cb1[26].y
    let t3 = (-m.color3.x) + m.color3.y;
    r1i.x = bitcast<i32>(t3);
    // 55: mad r0.zw, r0.zzzw, r1.x, cb1[26].x
    let t4 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + m.color3.xx;
    r0i.z = bitcast<i32>(t4.x);
    r0i.w = bitcast<i32>(t4.y);
    // 56: mad r0.xy, v4.xyxx, r0.zwzz, r0.xyxx
    let t5 = v4.xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    // 57: add r0.xy, r0.xyxx, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t6 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) + vec2<f32>(-1.0, -1.0);
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    // 58: mad r0.xy, r0.zwzz, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r0.xyxx
    let t7 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    // 59: add r0.z, cb1[28].z, l(-5.00000000e-01)
    let t8 = m.over1.z + -0.5;
    r0i.z = bitcast<i32>(t8);
    // 60: mul r0.z, r0.z, l(6.28318548e+00)
    let t9 = bitcast<f32>(r0i.z) * 6.2831855;
    r0i.z = bitcast<i32>(t9);
    // 61: sincos r2.x, r3.x, r0.z
    let sc61_sin = sin(bitcast<f32>(r0i.z));
    let sc61_cos = cos(bitcast<f32>(r0i.z));
    let t10 = sc61_sin;
    r2i.x = bitcast<i32>(t10);
    let t11 = sc61_cos;
    r3i.x = bitcast<i32>(t11);
    // 62: mov r4.z, r2.x
    r4i.z = r2i.x;
    // 63: mov r4.y, r3.x
    r4i.y = r3i.x;
    // 64: mov r4.x, -r2.x
    let t12 = (-bitcast<f32>(r2i.x));
    r4i.x = bitcast<i32>(t12);
    // 65: dp2 r2.y, r0.xyxx, r4.xyxx
    let t13 = dot(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)));
    r2i.y = bitcast<i32>(t13);
    // 66: dp2 r2.x, r0.xyxx, r4.yzyy
    let t14 = dot(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2i.x = bitcast<i32>(t14);
    // 67: add r0.xy, r2.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t15 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(0.5, 0.5);
    r0i.x = bitcast<i32>(t15.x);
    r0i.y = bitcast<i32>(t15.y);
    // 68: mov_sat r0.zw, r0.xxxy
    let t16 = saturate(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.z = bitcast<i32>(t16.x);
    r0i.w = bitcast<i32>(t16.y);
    // 69: frc r0.zw, r0.zzzw
    let t17 = fract(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.z = bitcast<i32>(t17.x);
    r0i.w = bitcast<i32>(t17.y);
    // 70: add r0.zw, -r0.xxxy, r0.zzzw
    let t18 = (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t18.x);
    r0i.w = bitcast<i32>(t18.y);
    // 71: mad r0.xy, cb1[28].w, r0.zwzz, r0.xyxx
    let t19 = m.over1.ww * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t19.x);
    r0i.y = bitcast<i32>(t19.y);
    // 72: sample_indexable(texture2d) r2.xyzw, r0.xyxx, t2.xyzw, s3
    let t20 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
    r2i.x = bitcast<i32>(t20.x);
    r2i.y = bitcast<i32>(t20.y);
    r2.z = t20.z;
    r2.w = t20.w;
    // 73: round_pi r0.xy, r0.xyxx
    let t21 = ceil(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = bitcast<i32>(t21.x);
    r0i.y = bitcast<i32>(t21.y);
    // 74: min r0.x, r0.y, r0.x
    let t22 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t22);
    // 75: add r0.x, r0.x, l(-1.00000000e+00)
    let t23 = bitcast<f32>(r0i.x) + -1.0;
    r0i.x = bitcast<i32>(t23);
    // 76: mad r0.x, cb1[28].w, r0.x, l(1.00000000e+00)
    let t24 = m.over1.w * bitcast<f32>(r0i.x) + 1.0;
    r0i.x = bitcast<i32>(t24);
    // 77: mul r0.x, r0.x, r2.w
    let t25 = bitcast<f32>(r0i.x) * r2.w;
    r0i.x = bitcast<i32>(t25);
    // 78: ge r0.y, r2.y, r2.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r2i.y) >= r2.z);
    // 79: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 80: add r0.zw, -r2.zzzy, r2.yyyz
    let t26 = (-vec2<f32>(r2.z, bitcast<f32>(r2i.y))) + vec2<f32>(bitcast<f32>(r2i.y), r2.z);
    r0i.z = bitcast<i32>(t26.x);
    r0i.w = bitcast<i32>(t26.y);
    // 81: mad r3.xy, r0.y, r0.zwzz, r2.zyzz
    let t27 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(r2.z, bitcast<f32>(r2i.y));
    r3i.x = bitcast<i32>(t27.x);
    r3i.y = bitcast<i32>(t27.y);
    // 82: ge r0.y, r2.x, r3.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r3i.x));
    // 83: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 84: mov r3.z, r2.x
    r3i.z = r2i.x;
    // 85: add r1.yzw, -r3.xxyz, r3.zzyx
    let t28 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y), bitcast<f32>(r3i.x));
    r1i.y = bitcast<i32>(t28.x);
    r1i.z = bitcast<i32>(t28.y);
    r1.w = t28.z;
    // 86: mad r0.yzw, r0.y, r1.yyzw, r3.xxyz
    let t29 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), r1.w) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r0i.y = bitcast<i32>(t29.x);
    r0i.z = bitcast<i32>(t29.y);
    r0i.w = bitcast<i32>(t29.z);
    // 87: min r0.z, r0.z, r0.w
    let t30 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t30);
    // 88: add r0.z, -r0.z, r0.y
    let t31 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.y);
    r0i.z = bitcast<i32>(t31);
    // 89: add r0.y, r0.y, l(1.00000001e-10)
    let t32 = bitcast<f32>(r0i.y) + 1.0e-10;
    r0i.y = bitcast<i32>(t32);
    // 90: div r0.y, r0.z, r0.y
    let t33 = bitcast<f32>(r0i.z) / bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t33);
    // 91: mad_sat r0.y, r0.y, l(1.00000000e+01), l(-5.00000007e-02)
    let t34 = saturate(bitcast<f32>(r0i.y) * 10.0 + -0.05);
    r0i.y = bitcast<i32>(t34);
    // 92: mul r0.y, r0.y, cb1[15].w
    let t35 = bitcast<f32>(r0i.y) * m.ext[15].w;
    r0i.y = bitcast<i32>(t35);
    // 93: mad r0.zw, v4.xxxy, cb1[1].xxxy, cb1[1].zzzw
    let t36 = v4.xy * m.ext[1].xy + m.ext[1].zw;
    r0i.z = bitcast<i32>(t36.x);
    r0i.w = bitcast<i32>(t36.y);
    // 94: sample_indexable(texture2d) r3.xyzw, r0.zwzz, t1.xyzw, s2
    let t37 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r3i.x = bitcast<i32>(t37.x);
    r3i.y = bitcast<i32>(t37.y);
    r3i.z = bitcast<i32>(t37.z);
    r3i.w = bitcast<i32>(t37.w);
    // 95: lt r0.z, r3.w, l(5.00000000e-01)
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r3i.w) < 0.5);
    // 96: movc r0.z, r0.z, l(0), l(1.00000000e+00)
    r0i.z = select(bitcast<i32>(1.0), 0i, (r0i.z != i32(0i)));
    // 97: mul r0.x, r0.z, r0.x
    let t38 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t38);
    // 98: mul r0.y, r0.x, r0.y
    let t39 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t39);
    // 99: mul r0.x, r0.x, cb1[15].w
    let t40 = bitcast<f32>(r0i.x) * m.ext[15].w;
    r0i.x = bitcast<i32>(t40);
    // 100: mad r1.yzw, cb1[15].xxyz, r2.xxyz, -cb1[7].xxyz
    let t41 = m.ext[15].xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z) + (-m.ext[7].xyz);
    r1i.y = bitcast<i32>(t41.x);
    r1i.z = bitcast<i32>(t41.y);
    r1.w = t41.z;
    // 101: mad r1.yzw, r0.x, r1.yyzw, cb1[7].xxyz
    let t42 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), r1.w) + m.ext[7].xyz;
    r1i.y = bitcast<i32>(t42.x);
    r1i.z = bitcast<i32>(t42.y);
    r1.w = t42.z;
    // 102: add r2.xyz, -r1.yzwy, r2.xyzx
    let t43 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), r1.w)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z);
    r2i.x = bitcast<i32>(t43.x);
    r2i.y = bitcast<i32>(t43.y);
    r2.z = t43.z;
    // 103: mad r0.xyw, r0.y, r2.xyxz, r1.yzyw
    let t44 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z) + vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), r1.w);
    r0i.x = bitcast<i32>(t44.x);
    r0i.y = bitcast<i32>(t44.y);
    r0i.w = bitcast<i32>(t44.z);
    // 104: mul r1.yz, cb1[25].yywy, cb1[25].xxzx
    let t45 = m.color2.yw * m.color2.xz;
    r1i.y = bitcast<i32>(t45.x);
    r1i.z = bitcast<i32>(t45.y);
    // 105: mad r1.yz, r1.yyzy, r1.x, cb1[26].x
    let t46 = vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + m.color3.xx;
    r1i.y = bitcast<i32>(t46.x);
    r1i.z = bitcast<i32>(t46.y);
    // 106: add r2.xy, cb1[26].zwzz, cb1[26].zwzz
    let t47 = m.color3.zw + m.color3.zw;
    r2i.x = bitcast<i32>(t47.x);
    r2i.y = bitcast<i32>(t47.y);
    // 107: mad r2.xy, v4.xyxx, r1.yzyy, r2.xyxx
    let t48 = v4.xy * vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t48.x);
    r2i.y = bitcast<i32>(t48.y);
    // 108: add r2.xy, r2.xyxx, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t49 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(-1.0, -1.0);
    r2i.x = bitcast<i32>(t49.x);
    r2i.y = bitcast<i32>(t49.y);
    // 109: mad r1.yz, r1.yyzy, l(0.00000000e+00, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r2.xxyx
    let t50 = vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r1i.y = bitcast<i32>(t50.x);
    r1i.z = bitcast<i32>(t50.y);
    // 110: add r1.w, cb1[27].x, l(-5.00000000e-01)
    r1.w = m.shadow.x + -0.5;
    // 111: mul r1.w, r1.w, l(6.28318548e+00)
    r1.w = r1.w * 6.2831855;
    // 112: sincos r2.x, r4.x, r1.w
    let sc112_sin = sin(r1.w);
    let sc112_cos = cos(r1.w);
    let t51 = sc112_sin;
    r2i.x = bitcast<i32>(t51);
    let t52 = sc112_cos;
    r4i.x = bitcast<i32>(t52);
    // 113: mov r5.z, r2.x
    r5i.z = r2i.x;
    // 114: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 115: mov r5.x, -r2.x
    let t53 = (-bitcast<f32>(r2i.x));
    r5i.x = bitcast<i32>(t53);
    // 116: dp2 r2.y, r1.yzyy, r5.xyxx
    let t54 = dot(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r2i.y = bitcast<i32>(t54);
    // 117: dp2 r2.x, r1.yzyy, r5.yzyy
    let t55 = dot(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r2i.x = bitcast<i32>(t55);
    // 118: add r1.yz, r2.xxyx, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t56 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(0.5, 0.5);
    r1i.y = bitcast<i32>(t56.x);
    r1i.z = bitcast<i32>(t56.y);
    // 119: mov_sat r2.xy, r1.yzyy
    let t57 = saturate(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r2i.x = bitcast<i32>(t57.x);
    r2i.y = bitcast<i32>(t57.y);
    // 120: frc r2.xy, r2.xyxx
    let t58 = fract(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)));
    r2i.x = bitcast<i32>(t58.x);
    r2i.y = bitcast<i32>(t58.y);
    // 121: add r2.xy, -r1.yzyy, r2.xyxx
    let t59 = (-vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t59.x);
    r2i.y = bitcast<i32>(t59.y);
    // 122: mad r1.yz, cb1[27].y, r2.xxyx, r1.yyzy
    let t60 = m.shadow.yy * vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.y = bitcast<i32>(t60.x);
    r1i.z = bitcast<i32>(t60.y);
    // 123: sample_indexable(texture2d) r2.xyzw, r1.yzyy, t0.xyzw, s1
    let t61 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec4<f32>(0.0)).xyzw;
    r2i.x = bitcast<i32>(t61.x);
    r2i.y = bitcast<i32>(t61.y);
    r2.z = t61.z;
    r2.w = t61.w;
    // 124: round_pi r1.yz, r1.yyzy
    let t62 = ceil(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.y = bitcast<i32>(t62.x);
    r1i.z = bitcast<i32>(t62.y);
    // 125: min r1.y, r1.z, r1.y
    let t63 = min(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t63);
    // 126: add r1.y, r1.y, l(-1.00000000e+00)
    let t64 = bitcast<f32>(r1i.y) + -1.0;
    r1i.y = bitcast<i32>(t64);
    // 127: mad r1.y, cb1[27].y, r1.y, l(1.00000000e+00)
    let t65 = m.shadow.y * bitcast<f32>(r1i.y) + 1.0;
    r1i.y = bitcast<i32>(t65);
    // 128: mul r1.y, r1.y, r2.w
    let t66 = bitcast<f32>(r1i.y) * r2.w;
    r1i.y = bitcast<i32>(t66);
    // 129: mul r1.y, r0.z, r1.y
    let t67 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.y);
    r1i.y = bitcast<i32>(t67);
    // 130: ge r1.z, r2.y, r2.z
    r1i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.y) >= r2.z);
    // 131: and r1.z, r1.z, l(1065353216)
    r1i.z = r1i.z & 1065353216i;
    // 132: add r4.xy, -r2.zyzz, r2.yzyy
    let t68 = (-vec2<f32>(r2.z, bitcast<f32>(r2i.y))) + vec2<f32>(bitcast<f32>(r2i.y), r2.z);
    r4i.x = bitcast<i32>(t68.x);
    r4i.y = bitcast<i32>(t68.y);
    // 133: mad r4.xy, r1.z, r4.xyxx, r2.zyzz
    let t69 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(r2.z, bitcast<f32>(r2i.y));
    r4i.x = bitcast<i32>(t69.x);
    r4i.y = bitcast<i32>(t69.y);
    // 134: ge r1.z, r2.x, r4.x
    r1i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r4i.x));
    // 135: and r1.z, r1.z, l(1065353216)
    r1i.z = r1i.z & 1065353216i;
    // 136: mov r4.z, r2.x
    r4i.z = r2i.x;
    // 137: add r5.xyz, -r4.xyzx, r4.zyxz
    let t70 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r5i.x = bitcast<i32>(t70.x);
    r5i.y = bitcast<i32>(t70.y);
    r5i.z = bitcast<i32>(t70.z);
    // 138: mad r4.xyz, r1.z, r5.xyzx, r4.xyzx
    let t71 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t71.x);
    r4i.y = bitcast<i32>(t71.y);
    r4i.z = bitcast<i32>(t71.z);
    // 139: min r1.z, r4.y, r4.z
    let t72 = min(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r1i.z = bitcast<i32>(t72);
    // 140: add r1.z, -r1.z, r4.x
    let t73 = (-bitcast<f32>(r1i.z)) + bitcast<f32>(r4i.x);
    r1i.z = bitcast<i32>(t73);
    // 141: add r1.w, r4.x, l(1.00000001e-10)
    r1.w = bitcast<f32>(r4i.x) + 1.0e-10;
    // 142: div r1.z, r1.z, r1.w
    let t74 = bitcast<f32>(r1i.z) / r1.w;
    r1i.z = bitcast<i32>(t74);
    // 143: mad_sat r1.z, r1.z, l(1.00000000e+01), l(-5.00000007e-02)
    let t75 = saturate(bitcast<f32>(r1i.z) * 10.0 + -0.05);
    r1i.z = bitcast<i32>(t75);
    // 144: mul r1.z, r1.z, cb1[8].w
    let t76 = bitcast<f32>(r1i.z) * m.ext[8].w;
    r1i.z = bitcast<i32>(t76);
    // 145: mul r1.z, r1.y, r1.z
    let t77 = bitcast<f32>(r1i.y) * bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t77);
    // 146: mul r1.y, r1.y, cb1[8].w
    let t78 = bitcast<f32>(r1i.y) * m.ext[8].w;
    r1i.y = bitcast<i32>(t78);
    // 147: mad r4.xyz, cb1[8].xyzx, r2.xyzx, -cb1[9].xyzx
    let t79 = m.ext[8].xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z) + (-m.ext[9].xyz);
    r4i.x = bitcast<i32>(t79.x);
    r4i.y = bitcast<i32>(t79.y);
    r4i.z = bitcast<i32>(t79.z);
    // 148: mad r4.xyz, r1.y, r4.xyzx, cb1[9].xyzx
    let t80 = vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + m.ext[9].xyz;
    r4i.x = bitcast<i32>(t80.x);
    r4i.y = bitcast<i32>(t80.y);
    r4i.z = bitcast<i32>(t80.z);
    // 149: add r2.xyz, r2.xyzx, -r4.xyzx
    let t81 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2i.x = bitcast<i32>(t81.x);
    r2i.y = bitcast<i32>(t81.y);
    r2.z = t81.z;
    // 150: mad r1.yzw, r1.z, r2.xxyz, r4.xxyz
    let t82 = vec3<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r1i.y = bitcast<i32>(t82.x);
    r1i.z = bitcast<i32>(t82.y);
    r1.w = t82.z;
    // 151: add r2.xyz, r1.yzwy, -cb1[14].xyzx
    let t83 = vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), r1.w) + (-m.ext[14].xyz);
    r2i.x = bitcast<i32>(t83.x);
    r2i.y = bitcast<i32>(t83.y);
    r2.z = t83.z;
    // 152: add r2.w, cb1[9].w, -cb1[14].w
    r2.w = m.ext[9].w + (-m.ext[14].w);
    // 153: mad r2.xyzw, r3.x, r2.xyzw, cb1[14].xyzw
    let t84 = vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z, r2.w) + m.ext[14].xyzw;
    r2i.x = bitcast<i32>(t84.x);
    r2i.y = bitcast<i32>(t84.y);
    r2.z = t84.z;
    r2.w = t84.w;
    // 154: add r4.xyz, r0.xywx, -r2.xyzx
    let t85 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z));
    r4i.x = bitcast<i32>(t85.x);
    r4i.y = bitcast<i32>(t85.y);
    r4i.z = bitcast<i32>(t85.z);
    // 155: add r4.w, -r2.w, cb1[7].w
    r4.w = (-r2.w) + m.ext[7].w;
    // 156: mad r2.xyzw, r3.y, r4.xyzw, r2.xyzw
    let t86 = vec4<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), r4.w) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z, r2.w);
    r2i.x = bitcast<i32>(t86.x);
    r2i.y = bitcast<i32>(t86.y);
    r2.z = t86.z;
    r2.w = t86.w;
    // 157: mul r0.xy, cb1[25].xzxx, cb1[29].xyxx
    let t87 = m.color2.xz * m.over2.xy;
    r0i.x = bitcast<i32>(t87.x);
    r0i.y = bitcast<i32>(t87.y);
    // 158: mad r0.xy, r0.xyxx, r1.x, cb1[26].x
    let t88 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + m.color3.xx;
    r0i.x = bitcast<i32>(t88.x);
    r0i.y = bitcast<i32>(t88.y);
    // 159: mov r1.x, cb1[22].w
    r1i.x = bitcast<i32>(m.ext[22].w);
    // 160: mov r1.y, cb1[29].z
    r1i.y = bitcast<i32>(m.over2.z);
    // 161: add r1.xy, r1.xyxx, r1.xyxx
    let t89 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t89.x);
    r1i.y = bitcast<i32>(t89.y);
    // 162: mad r1.xy, v4.xyxx, r0.xyxx, r1.xyxx
    let t90 = v4.xy * vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t90.x);
    r1i.y = bitcast<i32>(t90.y);
    // 163: add r1.xy, r1.xyxx, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t91 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(-1.0, -1.0);
    r1i.x = bitcast<i32>(t91.x);
    r1i.y = bitcast<i32>(t91.y);
    // 164: mad r0.xy, r0.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r1.xyxx
    let t92 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r0i.x = bitcast<i32>(t92.x);
    r0i.y = bitcast<i32>(t92.y);
    // 165: add r0.w, cb1[29].w, l(-5.00000000e-01)
    let t93 = m.over2.w + -0.5;
    r0i.w = bitcast<i32>(t93);
    // 166: mul r0.w, r0.w, l(6.28318548e+00)
    let t94 = bitcast<f32>(r0i.w) * 6.2831855;
    r0i.w = bitcast<i32>(t94);
    // 167: sincos r1.x, r3.x, r0.w
    let sc167_sin = sin(bitcast<f32>(r0i.w));
    let sc167_cos = cos(bitcast<f32>(r0i.w));
    let t95 = sc167_sin;
    r1i.x = bitcast<i32>(t95);
    let t96 = sc167_cos;
    r3i.x = bitcast<i32>(t96);
    // 168: mov r4.z, r1.x
    r4i.z = r1i.x;
    // 169: mov r4.y, r3.x
    r4i.y = r3i.x;
    // 170: mov r4.x, -r1.x
    let t97 = (-bitcast<f32>(r1i.x));
    r4i.x = bitcast<i32>(t97);
    // 171: dp2 r1.y, r0.xyxx, r4.xyxx
    let t98 = dot(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)));
    r1i.y = bitcast<i32>(t98);
    // 172: dp2 r1.x, r0.xyxx, r4.yzyy
    let t99 = dot(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r1i.x = bitcast<i32>(t99);
    // 173: add r0.xy, r1.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t100 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(0.5, 0.5);
    r0i.x = bitcast<i32>(t100.x);
    r0i.y = bitcast<i32>(t100.y);
    // 174: mov_sat r1.xy, r0.xyxx
    let t101 = saturate(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r1i.x = bitcast<i32>(t101.x);
    r1i.y = bitcast<i32>(t101.y);
    // 175: frc r1.xy, r1.xyxx
    let t102 = fract(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r1i.x = bitcast<i32>(t102.x);
    r1i.y = bitcast<i32>(t102.y);
    // 176: add r1.xy, -r0.xyxx, r1.xyxx
    let t103 = (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t103.x);
    r1i.y = bitcast<i32>(t103.y);
    // 177: mad r0.xy, cb1[23].x, r1.xyxx, r0.xyxx
    let t104 = m.ext[23].xx * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t104.x);
    r0i.y = bitcast<i32>(t104.y);
    // 178: sample_indexable(texture2d) r1.xyzw, r0.xyxx, t3.xyzw, s4
    let t105 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
    r1i.x = bitcast<i32>(t105.x);
    r1i.y = bitcast<i32>(t105.y);
    r1i.z = bitcast<i32>(t105.z);
    r1.w = t105.w;
    // 179: round_pi r0.xy, r0.xyxx
    let t106 = ceil(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = bitcast<i32>(t106.x);
    r0i.y = bitcast<i32>(t106.y);
    // 180: min r0.x, r0.y, r0.x
    let t107 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t107);
    // 181: add r0.x, r0.x, l(-1.00000000e+00)
    let t108 = bitcast<f32>(r0i.x) + -1.0;
    r0i.x = bitcast<i32>(t108);
    // 182: mad r0.x, cb1[23].x, r0.x, l(1.00000000e+00)
    let t109 = m.ext[23].x * bitcast<f32>(r0i.x) + 1.0;
    r0i.x = bitcast<i32>(t109);
    // 183: mul r0.x, r0.x, r1.w
    let t110 = bitcast<f32>(r0i.x) * r1.w;
    r0i.x = bitcast<i32>(t110);
    // 184: mul r0.x, r0.z, r0.x
    let t111 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t111);
    // 185: ge r0.y, r1.y, r1.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r1i.y) >= bitcast<f32>(r1i.z));
    // 186: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 187: add r0.zw, -r1.zzzy, r1.yyyz
    let t112 = (-vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r0i.z = bitcast<i32>(t112.x);
    r0i.w = bitcast<i32>(t112.y);
    // 188: mad r4.xy, r0.y, r0.zwzz, r1.zyzz
    let t113 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y));
    r4i.x = bitcast<i32>(t113.x);
    r4i.y = bitcast<i32>(t113.y);
    // 189: ge r0.y, r1.x, r4.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r4i.x));
    // 190: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 191: mov r4.z, r1.x
    r4i.z = r1i.x;
    // 192: add r3.xyw, -r4.xyxz, r4.zyzx
    let t114 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r3i.x = bitcast<i32>(t114.x);
    r3i.y = bitcast<i32>(t114.y);
    r3i.w = bitcast<i32>(t114.z);
    // 193: mad r0.yzw, r0.y, r3.xxyw, r4.xxyz
    let t115 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.y = bitcast<i32>(t115.x);
    r0i.z = bitcast<i32>(t115.y);
    r0i.w = bitcast<i32>(t115.z);
    // 194: min r0.z, r0.z, r0.w
    let t116 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t116);
    // 195: add r0.z, -r0.z, r0.y
    let t117 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.y);
    r0i.z = bitcast<i32>(t117);
    // 196: add r0.y, r0.y, l(1.00000001e-10)
    let t118 = bitcast<f32>(r0i.y) + 1.0e-10;
    r0i.y = bitcast<i32>(t118);
    // 197: div r0.y, r0.z, r0.y
    let t119 = bitcast<f32>(r0i.z) / bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t119);
    // 198: mad_sat r0.y, r0.y, l(1.00000000e+01), l(-5.00000007e-02)
    let t120 = saturate(bitcast<f32>(r0i.y) * 10.0 + -0.05);
    r0i.y = bitcast<i32>(t120);
    // 199: mul r0.y, r0.y, cb1[12].w
    let t121 = bitcast<f32>(r0i.y) * m.ext[12].w;
    r0i.y = bitcast<i32>(t121);
    // 200: mul r0.y, r0.x, r0.y
    let t122 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t122);
    // 201: mul r0.x, r0.x, cb1[12].w
    let t123 = bitcast<f32>(r0i.x) * m.ext[12].w;
    r0i.x = bitcast<i32>(t123);
    // 202: mad r3.xyw, cb1[12].xyxz, r1.xyxz, -cb1[10].xyxz
    let t124 = m.ext[12].xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + (-m.ext[10].xyz);
    r3i.x = bitcast<i32>(t124.x);
    r3i.y = bitcast<i32>(t124.y);
    r3i.w = bitcast<i32>(t124.z);
    // 203: mad r0.xzw, r0.x, r3.xxyw, cb1[10].xxyz
    let t125 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) + m.ext[10].xyz;
    r0i.x = bitcast<i32>(t125.x);
    r0i.z = bitcast<i32>(t125.y);
    r0i.w = bitcast<i32>(t125.z);
    // 204: add r1.xyz, -r0.xzwx, r1.xyzx
    let t126 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t126.x);
    r1i.y = bitcast<i32>(t126.y);
    r1i.z = bitcast<i32>(t126.z);
    // 205: mad r0.xyz, r0.y, r1.xyzx, r0.xzwx
    let t127 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t127.x);
    r0i.y = bitcast<i32>(t127.y);
    r0i.z = bitcast<i32>(t127.z);
    // 206: add r0.xyz, -r2.xyzx, r0.xyzx
    let t128 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t128.x);
    r0i.y = bitcast<i32>(t128.y);
    r0i.z = bitcast<i32>(t128.z);
    // 207: add r0.w, -r2.w, cb1[10].w
    let t129 = (-r2.w) + m.ext[10].w;
    r0i.w = bitcast<i32>(t129);
    // 208: mad r0.xyzw, r3.z, r0.xyzw, r2.xyzw
    let t130 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z, r2.w);
    r0i.x = bitcast<i32>(t130.x);
    r0i.y = bitcast<i32>(t130.y);
    r0i.z = bitcast<i32>(t130.z);
    r0i.w = bitcast<i32>(t130.w);
    // 209: mad r1.xy, v4.xyxx, cb1[2].xyxx, cb1[2].zwzz
    let t131 = v4.xy * m.ext[2].xy + m.ext[2].zw;
    r1i.x = bitcast<i32>(t131.x);
    r1i.y = bitcast<i32>(t131.y);
    // 210: sample_b_indexable(texture2d) r1.xyzw, r1.xyxx, t4.xyzw, s5, cb1[30].x
    let t132 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0), m.over3.x).xyzw;
    r1i.x = bitcast<i32>(t132.x);
    r1i.y = bitcast<i32>(t132.y);
    r1i.z = bitcast<i32>(t132.z);
    r1.w = t132.w;
    // 211: mul r2.xyzw, r0.xyzw, r1.xyzw
    let t133 = vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), r1.w);
    r2i.x = bitcast<i32>(t133.x);
    r2i.y = bitcast<i32>(t133.y);
    r2.z = t133.z;
    r2.w = t133.w;
    // 212: mul r0.xyz, r2.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t134 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z) * vec3<f32>(0.95, 0.95, 0.95);
    r0i.x = bitcast<i32>(t134.x);
    r0i.y = bitcast<i32>(t134.y);
    r0i.z = bitcast<i32>(t134.z);
    // 213: mad r1.xy, v4.xyxx, cb1[0].xyxx, cb1[0].zwzz
    let t135 = v4.xy * m.ext[0].xy + m.ext[0].zw;
    r1i.x = bitcast<i32>(t135.x);
    r1i.y = bitcast<i32>(t135.y);
    // 214: sample_indexable(texture2d) r1.xyz, r1.xyxx, t5.xywz, s7
    let t136 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r1i.x = bitcast<i32>(t136.x);
    r1i.y = bitcast<i32>(t136.y);
    r1i.z = bitcast<i32>(t136.z);
    // 215: mul r1.x, r1.x, r1.z
    let t137 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.z);
    r1i.x = bitcast<i32>(t137);
    // 216: mad r1.xy, r1.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t138 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r1i.x = bitcast<i32>(t138.x);
    r1i.y = bitcast<i32>(t138.y);
    // 217: dp2 r1.z, r1.xyxx, r1.xyxx
    let t139 = dot(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r1i.z = bitcast<i32>(t139);
    // 218: mul r3.xy, r1.xyxx, cb1[18].z
    let t140 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * m.ext[18].zz;
    r3i.x = bitcast<i32>(t140.x);
    r3i.y = bitcast<i32>(t140.y);
    // 219: min r1.x, r1.z, l(1.00000000e+00)
    let t141 = min(bitcast<f32>(r1i.z), 1.0);
    r1i.x = bitcast<i32>(t141);
    // 220: add r1.x, -r1.x, l(1.00000000e+00)
    let t142 = (-bitcast<f32>(r1i.x)) + 1.0;
    r1i.x = bitcast<i32>(t142);
    // 221: sqrt r1.x, r1.x
    let t143 = sqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t143);
    // 222: max r1.x, r1.x, l(1.00000002e-16)
    let t144 = max(bitcast<f32>(r1i.x), 1.0e-16);
    r1i.x = bitcast<i32>(t144);
    // 223: add r1.x, r1.x, l(-1.00000000e+00)
    let t145 = bitcast<f32>(r1i.x) + -1.0;
    r1i.x = bitcast<i32>(t145);
    // 224: mov_sat r1.y, cb1[18].z
    let t146 = saturate(m.ext[18].z);
    r1i.y = bitcast<i32>(t146);
    // 225: mad r3.z, r1.y, r1.x, l(1.00000000e+00)
    let t147 = bitcast<f32>(r1i.y) * bitcast<f32>(r1i.x) + 1.0;
    r3i.z = bitcast<i32>(t147);
    // 226: mov r1.x, v5.x
    r1i.x = bitcast<i32>(v5.x);
    // 227: mov r1.y, v7.x
    r1i.y = bitcast<i32>(v7.x);
    // 228: mov r1.z, v6.x
    r1i.z = bitcast<i32>(v6.x);
    // 229: dp3 r1.x, r1.xyzx, r3.xyzx
    let t148 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t148);
    // 230: mov r4.x, v5.y
    r4i.x = bitcast<i32>(v5.y);
    // 231: mov r4.y, v7.y
    r4i.y = bitcast<i32>(v7.y);
    // 232: mov r4.z, v6.y
    r4i.z = bitcast<i32>(v6.y);
    // 233: dp3 r1.y, r4.xyzx, r3.xyzx
    let t149 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.y = bitcast<i32>(t149);
    // 234: mov r4.x, v5.z
    r4i.x = bitcast<i32>(v5.z);
    // 235: mov r4.y, v7.z
    r4i.y = bitcast<i32>(v7.z);
    // 236: mov r4.z, v6.z
    r4i.z = bitcast<i32>(v6.z);
    // 237: dp3 r1.z, r4.xyzx, r3.xyzx
    let t150 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.z = bitcast<i32>(t150);
    // 238: dp3 r3.x, r1.xyzx, r1.xyzx
    let t151 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r3i.x = bitcast<i32>(t151);
    // 239: rsq r3.x, r3.x
    let t152 = inverseSqrt(bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t152);
    // 240: mul r1.xyz, r1.xyzx, r3.x
    let t153 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x));
    r1i.x = bitcast<i32>(t153.x);
    r1i.y = bitcast<i32>(t153.y);
    r1i.z = bitcast<i32>(t153.z);
    // 241: mul r3.xy, r1.y, cb0[65].xyxx
    let t154 = vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y)) * ac_view_col(1).xy;
    r3i.x = bitcast<i32>(t154.x);
    r3i.y = bitcast<i32>(t154.y);
    // 242: mad r1.xy, cb0[64].xyxx, r1.x, r3.xyxx
    let t155 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y));
    r1i.x = bitcast<i32>(t155.x);
    r1i.y = bitcast<i32>(t155.y);
    // 243: mad r1.xy, cb0[66].xyxx, r1.z, r1.xyxx
    let t156 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t156.x);
    r1i.y = bitcast<i32>(t156.y);
    // 244: mad r1.xy, r1.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t157 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r1i.x = bitcast<i32>(t157.x);
    r1i.y = bitcast<i32>(t157.y);
    // 245: sample_indexable(texture2d) r3.xyzw, r1.xyxx, t6.xyzw, s9
    let t158 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyzw;
    r3i.x = bitcast<i32>(t158.x);
    r3i.y = bitcast<i32>(t158.y);
    r3i.z = bitcast<i32>(t158.z);
    r3i.w = bitcast<i32>(t158.w);
    // 246: mad r4.xyz, r3.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r0.xyzx
    let t159 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r4i.x = bitcast<i32>(t159.x);
    r4i.y = bitcast<i32>(t159.y);
    r4i.z = bitcast<i32>(t159.z);
    // 247: add r4.xyz, r4.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t160 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r4i.x = bitcast<i32>(t160.x);
    r4i.y = bitcast<i32>(t160.y);
    r4i.z = bitcast<i32>(t160.z);
    // 248: add r5.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t161 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r5i.x = bitcast<i32>(t161.x);
    r5i.y = bitcast<i32>(t161.y);
    r5i.z = bitcast<i32>(t161.z);
    // 249: mad r5.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r0.xyzx
    let t162 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r5i.x = bitcast<i32>(t162.x);
    r5i.y = bitcast<i32>(t162.y);
    r5i.z = bitcast<i32>(t162.z);
    // 250: lt r3.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r3.xyzx
    let t163 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r3i.x = t163.x;
    r3i.y = t163.y;
    r3i.z = t163.z;
    // 251: movc r3.xyz, r3.xyzx, r4.xyzx, r5.xyzx
    let t164 = select(r5i.xyz, r4i.xyz, (r3i.xyz != vec3<i32>(0i)));
    r3i.x = t164.x;
    r3i.y = t164.y;
    r3i.z = t164.z;
    // 252: mad r3.xyz, -r2.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r3.xyzx
    let t165 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z)) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t165.x);
    r3i.y = bitcast<i32>(t165.y);
    r3i.z = bitcast<i32>(t165.z);
    // 253: sample_indexable(texture2d) r4.xyz, v4.xyxx, t7.xyzw, s10
    let t166 = ac_sample(over4_tex, 8u, v4.xy, vec4<f32>(1.0)).xyz;
    r4i.x = bitcast<i32>(t166.x);
    r4i.y = bitcast<i32>(t166.y);
    r4i.z = bitcast<i32>(t166.z);
    // 254: mul r1.z, r4.x, cb1[18].x
    let t167 = bitcast<f32>(r4i.x) * m.ext[18].x;
    r1i.z = bitcast<i32>(t167);
    // 255: mul r4.xy, r4.yzyy, cb1[17].yxyy
    let t168 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * m.ext[17].yx;
    r4i.x = bitcast<i32>(t168.x);
    r4i.y = bitcast<i32>(t168.y);
    // 256: mul r1.z, r3.w, r1.z
    let t169 = bitcast<f32>(r3i.w) * bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t169);
    // 257: mov_sat r3.w, r1.z
    let t170 = saturate(bitcast<f32>(r1i.z));
    r3i.w = bitcast<i32>(t170);
    // 258: mad_sat r3.xyz, r3.w, r3.xyzx, r0.xyzx
    let t171 = saturate(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r3i.x = bitcast<i32>(t171.x);
    r3i.y = bitcast<i32>(t171.y);
    r3i.z = bitcast<i32>(t171.z);
    // 259: sample_indexable(texture2d) r5.xyzw, r1.xyxx, t8.xyzw, s8
    let t172 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyzw;
    r5i.x = bitcast<i32>(t172.x);
    r5i.y = bitcast<i32>(t172.y);
    r5i.z = bitcast<i32>(t172.z);
    r5.w = t172.w;
    // 260: sample_indexable(texture2d) r6.xyzw, r1.xyxx, t9.xyzw, s6
    r6 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyzw;
    // 261: mad r7.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t173 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r7.x = t173.x;
    r7.y = t173.y;
    r7.z = t173.z;
    // 262: add r7.xyz, r7.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t174 = r7.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r7.x = t174.x;
    r7.y = t174.y;
    r7.z = t174.z;
    // 263: add r8.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t175 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r8.x = t175.x;
    r8.y = t175.y;
    r8.z = t175.z;
    // 264: mad r8.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t176 = r8.xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r8.x = t176.x;
    r8.y = t176.y;
    r8.z = t176.z;
    // 265: lt r5.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t177 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = t177.x;
    r5i.y = t177.y;
    r5i.z = t177.z;
    // 266: mul r1.x, r4.x, r5.w
    let t178 = bitcast<f32>(r4i.x) * r5.w;
    r1i.x = bitcast<i32>(t178);
    // 267: mul r1.y, r4.y, r6.w
    let t179 = bitcast<f32>(r4i.y) * r6.w;
    r1i.y = bitcast<i32>(t179);
    // 268: movc r4.xyz, r5.xyzx, r7.xyzx, r8.xyzx
    let t180 = select(vec3<i32>(bitcast<i32>(r8.x), bitcast<i32>(r8.y), bitcast<i32>(r8.z)), vec3<i32>(bitcast<i32>(r7.x), bitcast<i32>(r7.y), bitcast<i32>(r7.z)), (r5i.xyz != vec3<i32>(0i)));
    r4i.x = t180.x;
    r4i.y = t180.y;
    r4i.z = t180.z;
    // 269: add r4.xyz, -r3.xyzx, r4.xyzx
    let t181 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t181.x);
    r4i.y = bitcast<i32>(t181.y);
    r4i.z = bitcast<i32>(t181.z);
    // 270: mov_sat r3.w, r1.x
    let t182 = saturate(bitcast<f32>(r1i.x));
    r3i.w = bitcast<i32>(t182);
    // 271: max r1.x, r1.x, r1.z
    let t183 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t183);
    // 272: max r1.x, r1.y, r1.x
    let t184 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t184);
    // 273: mov_sat r1.y, r1.y
    let t185 = saturate(bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t185);
    // 274: max r1.x, r2.w, r1.x
    let t186 = max(r2.w, bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t186);
    // 275: mad r0.w, -r0.w, r1.w, r1.x
    let t187 = (-bitcast<f32>(r0i.w)) * r1.w + bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t187);
    // 276: mad r0.w, cb1[18].y, r0.w, r2.w
    let t188 = m.ext[18].y * bitcast<f32>(r0i.w) + r2.w;
    r0i.w = bitcast<i32>(t188);
    // 277: mad_sat r1.xzw, r3.w, r4.xxyz, r3.xxyz
    let t189 = saturate(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t189.x);
    r1i.z = bitcast<i32>(t189.y);
    r1.w = t189.z;
    // 278: mad r3.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r1.xzwx
    let t190 = r6.xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), r1.w);
    r3i.x = bitcast<i32>(t190.x);
    r3i.y = bitcast<i32>(t190.y);
    r3i.z = bitcast<i32>(t190.z);
    // 279: add r3.xyz, r3.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t191 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r3i.x = bitcast<i32>(t191.x);
    r3i.y = bitcast<i32>(t191.y);
    r3i.z = bitcast<i32>(t191.z);
    // 280: add r4.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t192 = r6.xyz + vec3<f32>(-0.5, -0.5, -0.5);
    r4i.x = bitcast<i32>(t192.x);
    r4i.y = bitcast<i32>(t192.y);
    r4i.z = bitcast<i32>(t192.z);
    // 281: lt r5.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r6.xyzx
    let t193 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < r6.xyz);
    r5i.x = t193.x;
    r5i.y = t193.y;
    r5i.z = t193.z;
    // 282: mad r4.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r1.xzwx
    let t194 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), r1.w);
    r4i.x = bitcast<i32>(t194.x);
    r4i.y = bitcast<i32>(t194.y);
    r4i.z = bitcast<i32>(t194.z);
    // 283: movc r3.xyz, r5.xyzx, r3.xyzx, r4.xyzx
    let t195 = select(r4i.xyz, r3i.xyz, (r5i.xyz != vec3<i32>(0i)));
    r3i.x = t195.x;
    r3i.y = t195.y;
    r3i.z = t195.z;
    // 284: add r3.xyz, -r1.xzwx, r3.xyzx
    let t196 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), r1.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t196.x);
    r3i.y = bitcast<i32>(t196.y);
    r3i.z = bitcast<i32>(t196.z);
    // 285: mad_sat r1.xyz, r1.y, r3.xyzx, r1.xzwx
    let t197 = saturate(vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), r1.w));
    r1i.x = bitcast<i32>(t197.x);
    r1i.y = bitcast<i32>(t197.y);
    r1i.z = bitcast<i32>(t197.z);
    // 286: mad r1.xyz, -r2.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r1.xyzx
    let t198 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.z)) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t198.x);
    r1i.y = bitcast<i32>(t198.y);
    r1i.z = bitcast<i32>(t198.z);
    // 287: mad r0.xyz, cb1[16].w, r1.xyzx, r0.xyzx
    let t199 = m.ext[16].www * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t199.x);
    r0i.y = bitcast<i32>(t199.y);
    r0i.z = bitcast<i32>(t199.z);
    // 288: add r1.xyz, -r0.xyzx, cb1[6].xyzx
    let t200 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[6].xyz;
    r1i.x = bitcast<i32>(t200.x);
    r1i.y = bitcast<i32>(t200.y);
    r1i.z = bitcast<i32>(t200.z);
    // 289: mad r2.xy, v4.xyxx, cb1[11].xyxx, cb1[11].zwzz
    let t201 = v4.xy * m.ext[11].xy + m.ext[11].zw;
    r2i.x = bitcast<i32>(t201.x);
    r2i.y = bitcast<i32>(t201.y);
    // 290: sample_indexable(texture2d) r2.xy, r2.xyxx, t10.xzyw, s0
    let t202 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xz;
    r2i.x = bitcast<i32>(t202.x);
    r2i.y = bitcast<i32>(t202.y);
    // 291: mul r1.w, r2.x, cb1[6].w
    r1.w = bitcast<f32>(r2i.x) * m.ext[6].w;
    // 292: add r2.x, -r2.y, l(1.00000000e+00)
    let t203 = (-bitcast<f32>(r2i.y)) + 1.0;
    r2i.x = bitcast<i32>(t203);
    // 293: mad r0.xyz, r1.w, r1.xyzx, r0.xyzx
    let t204 = r1.www * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t204.x);
    r0i.y = bitcast<i32>(t204.y);
    r0i.z = bitcast<i32>(t204.z);
    // 294: add r1.xyz, -r0.xyzx, cb1[16].xyzx
    let t205 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[16].xyz;
    r1i.x = bitcast<i32>(t205.x);
    r1i.y = bitcast<i32>(t205.y);
    r1i.z = bitcast<i32>(t205.z);
    // 295: mad r1.w, cb1[17].z, l(8.00000012e-01), l(2.00000003e-01)
    r1.w = m.ext[17].z * 0.8 + 0.2;
    // 296: mad r0.xyz, r1.w, r1.xyzx, r0.xyzx
    let t206 = r1.www * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t206.x);
    r0i.y = bitcast<i32>(t206.y);
    r0i.z = bitcast<i32>(t206.z);
    // 297: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t207 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t207.x);
    r0i.y = bitcast<i32>(t207.y);
    r0i.z = bitcast<i32>(t207.z);
    // 298: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t208 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0i.x = bitcast<i32>(t208.x);
    r0i.y = bitcast<i32>(t208.y);
    r0i.z = bitcast<i32>(t208.z);
    // 299: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t209 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1i.x = bitcast<i32>(t209.x);
    r1i.y = bitcast<i32>(t209.y);
    r1i.z = bitcast<i32>(t209.z);
    // 300: mul r2.yzw, r0.xxyz, r1.xxyz
    let t210 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r2i.y = bitcast<i32>(t210.x);
    r2.z = t210.y;
    r2.w = t210.z;
    // 301: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t211 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec4<f32>(0.0).xyz;
    r0i.x = bitcast<i32>(t211.x);
    r0i.y = bitcast<i32>(t211.y);
    r0i.z = bitcast<i32>(t211.z);
    // 302: mov_sat r1.x, cb0[58].x
    let t212 = saturate(vec4<f32>(0.0).x);
    r1i.x = bitcast<i32>(t212);
    // 303: mad o0.xyz, r1.x, r0.xyzx, r2.yzwy
    let t213 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.y), r2.z, r2.w);
    o0.x = t213.x;
    o0.y = t213.y;
    o0.z = t213.z;
    // 304: mul_sat r0.x, r0.w, l(1.00001001e+00)
    let t214 = saturate(bitcast<f32>(r0i.w) * 1.00001);
    r0i.x = bitcast<i32>(t214);
    // 305: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t215 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r1i.x = t215.x;
    r1i.z = t215.y;
    // 306: mov r1.y, cb0[21].x
    r1i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 307: mul r1.xyz, r1.xyzx, v1.xywx
    let t216 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * v1.xyw;
    r1i.x = bitcast<i32>(t216.x);
    r1i.y = bitcast<i32>(t216.y);
    r1i.z = bitcast<i32>(t216.z);
    // 308: mul r1.w, r1.y, l(5.00000000e-01)
    r1.w = bitcast<f32>(r1i.y) * 0.5;
    // 309: add r0.yz, r1.z, r1.xxwx
    let t217 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r1i.x), r1.w);
    r0i.y = bitcast<i32>(t217.x);
    r0i.z = bitcast<i32>(t217.y);
    // 310: div r0.yz, r0.yyzy, v1.w
    let t218 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) / v1.ww;
    r0i.y = bitcast<i32>(t218.x);
    r0i.z = bitcast<i32>(t218.y);
    // 311: mad r1.x, -r0.z, cb0[22].y, cb0[22].y
    let t219 = (-bitcast<f32>(r0i.z)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.x = bitcast<i32>(t219);
    // 312: mul r0.yz, r0.yyzy, cb0[22].xxyx
    let t220 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.y = bitcast<i32>(t220.x);
    r0i.z = bitcast<i32>(t220.y);
    // 313: lt r1.y, cb0[21].x, l(0.00000000e+00)
    r1i.y = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 314: movc r0.z, r1.y, r1.x, r0.z
    r0i.z = select(r0i.z, r1i.x, (r1i.y != i32(0i)));
    // 315: mul r0.yz, r0.yyzy, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t221 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(0.25, 0.25);
    r0i.y = bitcast<i32>(t221.x);
    r0i.z = bitcast<i32>(t221.y);
    // 316: ge r1.x, r0.z, -r0.z
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= (-bitcast<f32>(r0i.z)));
    // 317: frc r0.z, |r0.z|
    let t222 = fract(abs(bitcast<f32>(r0i.z)));
    r0i.z = bitcast<i32>(t222);
    // 318: movc r0.z, r1.x, r0.z, -r0.z
    let t223 = select((-bitcast<f32>(r0i.z)), bitcast<f32>(r0i.z), (r1i.x != i32(0i)));
    r0i.z = bitcast<i32>(t223);
    // 319: mul r0.z, r0.z, l(4.00000000e+00)
    let t224 = bitcast<f32>(r0i.z) * 4.0;
    r0i.z = bitcast<i32>(t224);
    // 320: ftoi r0.z, r0.z
    r0i.z = i32(bitcast<f32>(r0i.z));
    // 321: ishl r0.z, r0.z, l(2)
    r0i.z = r0i.z << (bitcast<u32>(2i) & u32(31u));
    // 322: ge r1.x, r0.y, -r0.y
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 323: frc r0.y, |r0.y|
    let t225 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t225);
    // 324: movc r0.y, r1.x, r0.y, -r0.y
    let t226 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.x != i32(0i)));
    r0i.y = bitcast<i32>(t226);
    // 325: mul r0.y, r0.y, l(4.00000000e+00)
    let t227 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t227);
    // 326: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 327: iadd r0.y, r0.y, r0.z
    r0i.y = r0i.y + r0i.z;
    // 328: mul r0.y, l(6.25000000e-02), icb[r0.y + 0].x
    let t228 = 0.0625 * ac_acs_alpha_t_line_icb[r0i.y + 0].x;
    r0i.y = bitcast<i32>(t228);
    // 329: ge r0.x, r0.x, r0.y
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= bitcast<f32>(r0i.y));
    // 330: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 331: add r0.x, -r0.w, r0.x
    let t229 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t229);
    // 332: mad r0.x, cb1[22].y, r0.x, r0.w
    let t230 = m.ext[22].y * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.w);
    r0i.x = bitcast<i32>(t230);
    // 333: min r0.x, r0.x, r0.w
    let t231 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t231);
    // 334: mul r0.x, r0.x, cb1[18].w
    let t232 = bitcast<f32>(r0i.x) * m.ext[18].w;
    r0i.x = bitcast<i32>(t232);
    // 335: mul r1.x, cb1[17].w, l(1.00001001e+00)
    let t233 = m.ext[17].w * 1.00001;
    r1i.x = bitcast<i32>(t233);
    // 336: mov_sat r1.x, r1.x
    let t234 = saturate(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t234);
    // 337: ge r0.y, r1.x, r0.y
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r0i.y));
    // 338: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 339: min r0.x, r0.x, r0.y
    let t235 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t235);
    // 340: mul r0.x, r0.x, cb1[19].x
    let t236 = bitcast<f32>(r0i.x) * m.ext[19].x;
    r0i.x = bitcast<i32>(t236);
    // 341: mul r0.y, cb1[24].z, cb1[24].y
    let t237 = m.color1.z * m.color1.y;
    r0i.y = bitcast<i32>(t237);
    // 342: mul r0.y, r0.y, cb1[24].w
    let t238 = bitcast<f32>(r0i.y) * m.color1.w;
    r0i.y = bitcast<i32>(t238);
    // 343: mul r0.y, r2.x, r0.y
    let t239 = bitcast<f32>(r2i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t239);
    // 344: round_pi r0.y, r0.y
    let t240 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t240);
    // 345: mul r0.x, r0.y, r0.x
    let t241 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t241);
    // 346: add r0.y, v4.z, -cb0[21].y
    let t242 = v4.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r0i.y = bitcast<i32>(t242);
    // 347: add r0.y, r0.y, l(-5.00000000e+00)
    let t243 = bitcast<f32>(r0i.y) + -5.0;
    r0i.y = bitcast<i32>(t243);
    // 348: mul_sat r0.y, r0.y, l(1.00000001e-01)
    let t244 = saturate(bitcast<f32>(r0i.y) * 0.1);
    r0i.y = bitcast<i32>(t244);
    // 349: add r0.y, -r0.y, l(1.00000000e+00)
    let t245 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t245);
    // 350: min o0.w, r0.x, r0.y
    let t246 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    o0.w = t246;
    // 351: ret
    return o0;
}

// AC/acs_alpha, pass ShadowCaster, pixel program.
const ac_acs_alpha_t_cut_icb = array<vec4<f32>, 16>(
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
fn ac_acs_alpha_t_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 44: mad r0.xy, v2.xyxx, cb1[0].xyxx, cb1[0].zwzz
    let t1 = v2.xy * m.ext[0].xy + m.ext[0].zw;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    // 45: sample_indexable(texture2d) r0.xyz, r0.xyxx, t3.xywz, s4
    let t2 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r0i.x = bitcast<i32>(t2.x);
    r0i.y = bitcast<i32>(t2.y);
    r0i.z = bitcast<i32>(t2.z);
    // 46: mul r0.x, r0.x, r0.z
    let t3 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t3);
    // 47: mad r0.xy, r0.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t4 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    // 48: dp2 r0.z, r0.xyxx, r0.xyxx
    let t5 = dot(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.z = bitcast<i32>(t5);
    // 49: mul r1.xy, r0.xyxx, cb1[18].z
    let t6 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * m.ext[18].zz;
    r1i.x = bitcast<i32>(t6.x);
    r1i.y = bitcast<i32>(t6.y);
    // 50: min r0.x, r0.z, l(1.00000000e+00)
    let t7 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.x = bitcast<i32>(t7);
    // 51: add r0.x, -r0.x, l(1.00000000e+00)
    let t8 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t8);
    // 52: sqrt r0.x, r0.x
    let t9 = sqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t9);
    // 53: max r0.x, r0.x, l(1.00000002e-16)
    let t10 = max(bitcast<f32>(r0i.x), 1.0e-16);
    r0i.x = bitcast<i32>(t10);
    // 54: add r0.x, r0.x, l(-1.00000000e+00)
    let t11 = bitcast<f32>(r0i.x) + -1.0;
    r0i.x = bitcast<i32>(t11);
    // 55: mov_sat r0.y, cb1[18].z
    let t12 = saturate(m.ext[18].z);
    r0i.y = bitcast<i32>(t12);
    // 56: mad r1.z, r0.y, r0.x, l(1.00000000e+00)
    r1.z = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x) + 1.0;
    // 57: mov r0.x, v3.x
    r0i.x = bitcast<i32>(v3.x);
    // 58: mov r0.y, v5.x
    r0i.y = bitcast<i32>(v5.x);
    // 59: mov r0.z, v4.x
    r0i.z = bitcast<i32>(v4.x);
    // 60: dp3 r0.x, r0.xyzx, r1.xyzx
    let t13 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    r0i.x = bitcast<i32>(t13);
    // 61: mov r2.x, v3.y
    r2.x = v3.y;
    // 62: mov r2.y, v5.y
    r2.y = v5.y;
    // 63: mov r2.z, v4.y
    r2.z = v4.y;
    // 64: dp3 r0.y, r2.xyzx, r1.xyzx
    let t14 = dot(r2.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    r0i.y = bitcast<i32>(t14);
    // 65: mov r2.x, v3.z
    r2.x = v3.z;
    // 66: mov r2.y, v5.z
    r2.y = v5.z;
    // 67: mov r2.z, v4.z
    r2.z = v4.z;
    // 68: dp3 r0.z, r2.xyzx, r1.xyzx
    let t15 = dot(r2.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    r0i.z = bitcast<i32>(t15);
    // 69: dp3 r0.w, r0.xyzx, r0.xyzx
    let t16 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.w = bitcast<i32>(t16);
    // 70: rsq r0.w, r0.w
    let t17 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t17);
    // 71: mul r0.xyz, r0.w, r0.xyzx
    let t18 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t18.x);
    r0i.y = bitcast<i32>(t18.y);
    r0i.z = bitcast<i32>(t18.z);
    // 72: mul r0.yw, r0.y, cb0[65].xxxy
    let t19 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * ac_view_col(1).xy;
    r0i.y = bitcast<i32>(t19.x);
    r0i.w = bitcast<i32>(t19.y);
    // 73: mad r0.xy, cb0[64].xyxx, r0.x, r0.ywyy
    let t20 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t20.x);
    r0i.y = bitcast<i32>(t20.y);
    // 74: mad r0.xy, cb0[66].xyxx, r0.z, r0.xyxx
    let t21 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t21.x);
    r0i.y = bitcast<i32>(t21.y);
    // 75: mad r0.xy, r0.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t22 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0i.x = bitcast<i32>(t22.x);
    r0i.y = bitcast<i32>(t22.y);
    // 76: sample_indexable(texture2d) r0.z, r0.xyxx, t4.xywz, s3
    let t23 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).w;
    r0i.z = bitcast<i32>(t23);
    // 77: sample_indexable(texture2d) r1.xyz, v2.xyxx, t2.xyzw, s2
    let t24 = ac_sample(over4_tex, 8u, v2.xy, vec4<f32>(1.0)).xyz;
    r1i.x = bitcast<i32>(t24.x);
    r1i.y = bitcast<i32>(t24.y);
    r1.z = t24.z;
    // 78: mul r0.w, r1.x, cb1[18].x
    let t25 = bitcast<f32>(r1i.x) * m.ext[18].x;
    r0i.w = bitcast<i32>(t25);
    // 79: mul r1.xy, r1.yzyy, cb1[17].yxyy
    let t26 = vec2<f32>(bitcast<f32>(r1i.y), r1.z) * m.ext[17].yx;
    r1i.x = bitcast<i32>(t26.x);
    r1i.y = bitcast<i32>(t26.y);
    // 80: mul r0.z, r0.z, r0.w
    let t27 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t27);
    // 81: sample_indexable(texture2d) r0.w, r0.xyxx, t5.xyzw, s5
    let t28 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).w;
    r0i.w = bitcast<i32>(t28);
    // 82: sample_indexable(texture2d) r0.x, r0.xyxx, t6.wxyz, s6
    let t29 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).w;
    r0i.x = bitcast<i32>(t29);
    // 83: mul r0.xy, r0.xwxx, r1.yxyy
    let t30 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r0i.x = bitcast<i32>(t30.x);
    r0i.y = bitcast<i32>(t30.y);
    // 84: max r0.y, r0.y, r0.z
    let t31 = max(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t31);
    // 85: max r0.x, r0.x, r0.y
    let t32 = max(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t32);
    // 86: add r0.y, cb1[9].w, -cb1[14].w
    let t33 = m.ext[9].w + (-m.ext[14].w);
    r0i.y = bitcast<i32>(t33);
    // 87: mad r0.zw, v2.xxxy, cb1[1].xxxy, cb1[1].zzzw
    let t34 = v2.xy * m.ext[1].xy + m.ext[1].zw;
    r0i.z = bitcast<i32>(t34.x);
    r0i.w = bitcast<i32>(t34.y);
    // 88: sample_indexable(texture2d) r1.xyz, r0.zwzz, t0.xyzw, s0
    let t35 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t35.x);
    r1i.y = bitcast<i32>(t35.y);
    r1.z = t35.z;
    // 89: mad r0.y, r1.x, r0.y, cb1[14].w
    let t36 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.y) + m.ext[14].w;
    r0i.y = bitcast<i32>(t36);
    // 90: add r0.z, -r0.y, cb1[7].w
    let t37 = (-bitcast<f32>(r0i.y)) + m.ext[7].w;
    r0i.z = bitcast<i32>(t37);
    // 91: mad r0.y, r1.y, r0.z, r0.y
    let t38 = bitcast<f32>(r1i.y) * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t38);
    // 92: add r0.z, -r0.y, cb1[10].w
    let t39 = (-bitcast<f32>(r0i.y)) + m.ext[10].w;
    r0i.z = bitcast<i32>(t39);
    // 93: mad r0.y, r1.z, r0.z, r0.y
    let t40 = r1.z * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t40);
    // 94: mad r0.zw, v2.xxxy, cb1[2].xxxy, cb1[2].zzzw
    let t41 = v2.xy * m.ext[2].xy + m.ext[2].zw;
    r0i.z = bitcast<i32>(t41.x);
    r0i.w = bitcast<i32>(t41.y);
    // 95: sample_b_indexable(texture2d) r0.z, r0.zwzz, t1.xywz, s1, cb1[30].x
    let t42 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.over3.x).w;
    r0i.z = bitcast<i32>(t42);
    // 96: mul r0.w, r0.z, r0.y
    let t43 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.y);
    r0i.w = bitcast<i32>(t43);
    // 97: max r0.x, r0.w, r0.x
    let t44 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t44);
    // 98: mad r0.x, -r0.y, r0.z, r0.x
    let t45 = (-bitcast<f32>(r0i.y)) * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t45);
    // 99: mad r0.x, cb1[18].y, r0.x, r0.w
    let t46 = m.ext[18].y * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.w);
    r0i.x = bitcast<i32>(t46);
    // 100: mul_sat r0.y, r0.x, l(1.00001001e+00)
    let t47 = saturate(bitcast<f32>(r0i.x) * 1.00001);
    r0i.y = bitcast<i32>(t47);
    // 101: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t48 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r1i.x = t48.x;
    r1.z = bitcast<f32>(t48.y);
    // 102: mov r1.y, cb0[21].x
    r1i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 103: mul r1.xyz, r1.xyzx, v1.xywx
    let t49 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) * v1.xyw;
    r1i.x = bitcast<i32>(t49.x);
    r1i.y = bitcast<i32>(t49.y);
    r1.z = t49.z;
    // 104: mul r1.w, r1.y, l(5.00000000e-01)
    r1.w = bitcast<f32>(r1i.y) * 0.5;
    // 105: add r0.zw, r1.z, r1.xxxw
    let t50 = r1.zz + vec2<f32>(bitcast<f32>(r1i.x), r1.w);
    r0i.z = bitcast<i32>(t50.x);
    r0i.w = bitcast<i32>(t50.y);
    // 106: div r0.zw, r0.zzzw, v1.w
    let t51 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) / v1.ww;
    r0i.z = bitcast<i32>(t51.x);
    r0i.w = bitcast<i32>(t51.y);
    // 107: mad r1.x, -r0.w, cb0[22].y, cb0[22].y
    let t52 = (-bitcast<f32>(r0i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.x = bitcast<i32>(t52);
    // 108: mul r0.zw, r0.zzzw, cb0[22].xxxy
    let t53 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.z = bitcast<i32>(t53.x);
    r0i.w = bitcast<i32>(t53.y);
    // 109: lt r1.y, cb0[21].x, l(0.00000000e+00)
    r1i.y = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 110: movc r0.w, r1.y, r1.x, r0.w
    r0i.w = select(r0i.w, r1i.x, (r1i.y != i32(0i)));
    // 111: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.50000000e-01, 2.50000000e-01)
    let t54 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.25, 0.25);
    r0i.z = bitcast<i32>(t54.x);
    r0i.w = bitcast<i32>(t54.y);
    // 112: ge r1.x, r0.w, -r0.w
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= (-bitcast<f32>(r0i.w)));
    // 113: frc r0.w, |r0.w|
    let t55 = fract(abs(bitcast<f32>(r0i.w)));
    r0i.w = bitcast<i32>(t55);
    // 114: movc r0.w, r1.x, r0.w, -r0.w
    let t56 = select((-bitcast<f32>(r0i.w)), bitcast<f32>(r0i.w), (r1i.x != i32(0i)));
    r0i.w = bitcast<i32>(t56);
    // 115: mul r0.w, r0.w, l(4.00000000e+00)
    let t57 = bitcast<f32>(r0i.w) * 4.0;
    r0i.w = bitcast<i32>(t57);
    // 116: ftoi r0.w, r0.w
    r0i.w = i32(bitcast<f32>(r0i.w));
    // 117: ishl r0.w, r0.w, l(2)
    r0i.w = r0i.w << (bitcast<u32>(2i) & u32(31u));
    // 118: ge r1.x, r0.z, -r0.z
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= (-bitcast<f32>(r0i.z)));
    // 119: frc r0.z, |r0.z|
    let t58 = fract(abs(bitcast<f32>(r0i.z)));
    r0i.z = bitcast<i32>(t58);
    // 120: movc r0.z, r1.x, r0.z, -r0.z
    let t59 = select((-bitcast<f32>(r0i.z)), bitcast<f32>(r0i.z), (r1i.x != i32(0i)));
    r0i.z = bitcast<i32>(t59);
    // 121: mul r0.z, r0.z, l(4.00000000e+00)
    let t60 = bitcast<f32>(r0i.z) * 4.0;
    r0i.z = bitcast<i32>(t60);
    // 122: ftoi r0.z, r0.z
    r0i.z = i32(bitcast<f32>(r0i.z));
    // 123: iadd r0.z, r0.z, r0.w
    r0i.z = r0i.z + r0i.w;
    // 124: mul r0.z, l(6.25000000e-02), icb[r0.z + 0].x
    let t61 = 0.0625 * ac_acs_alpha_t_cut_icb[r0i.z + 0].x;
    r0i.z = bitcast<i32>(t61);
    // 125: ge r0.y, r0.y, r0.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.z));
    // 126: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 127: add r0.y, -r0.x, r0.y
    let t62 = (-bitcast<f32>(r0i.x)) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t62);
    // 128: mad r0.y, cb1[22].y, r0.y, r0.x
    let t63 = m.ext[22].y * bitcast<f32>(r0i.y) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t63);
    // 129: min r0.x, r0.y, r0.x
    let t64 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t64);
    // 130: mul r0.x, r0.x, cb1[18].w
    let t65 = bitcast<f32>(r0i.x) * m.ext[18].w;
    r0i.x = bitcast<i32>(t65);
    // 131: mul_sat r0.y, cb1[17].w, l(1.00001001e+00)
    let t66 = saturate(m.ext[17].w * 1.00001);
    r0i.y = bitcast<i32>(t66);
    // 132: ge r0.y, r0.y, r0.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.z));
    // 133: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 134: min r0.x, r0.x, r0.y
    let t67 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t67);
    // 135: add r0.y, r0.x, l(-8.99999961e-03)
    let t68 = bitcast<f32>(r0i.x) + -0.009;
    r0i.y = bitcast<i32>(t68);
    // 136: round_pi r0.y, r0.y
    let t69 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t69);
    // 137: min r0.x, r0.y, r0.x
    let t70 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t70);
    // 138: add r0.x, r0.x, -cb1[30].y
    let t71 = bitcast<f32>(r0i.x) + (-m.over3.y);
    r0i.x = bitcast<i32>(t71);
    // 139: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 140: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 141: mov o0.xyzw, l(0, 0, 0, 0)
    o0 = vec4<f32>(0.0, 0.0, 0.0, 0.0);
    // 142: ret
    return o0;
}

// What casts no shadow.
fn ac_cut(i: VsOut) {
    _ = ac_acs_alpha_t_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_alpha_t_line(i, false, ac_main_shadow(i));
}
