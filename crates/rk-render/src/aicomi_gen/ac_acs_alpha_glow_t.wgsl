// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/acs_alpha, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_acs_alpha_glow_t_icb = array<vec4<f32>, 19>(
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
fn ac_acs_alpha_glow_t(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 71: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 72: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0.z = t1.y;
    r0i.w = bitcast<i32>(t1.z);
    // 73: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 74: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 75: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0.z = t4.y;
    r0i.w = bitcast<i32>(t4.z);
    // 76: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 77: movc r1.y, r0.x, r0.z, cb0[65].z
    r1.y = select(ac_view_col(1).z, r0.z, (r0i.x != i32(0i)));
    // 78: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 79: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0.z = bitcast<f32>(t5.y);
    // 80: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 81: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), r0.z) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0.z = t6.z;
    // 82: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 83: add r0.xy, r0.z, r0.xwxx
    let t8 = r0.zz + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 84: mul r0.zw, cb4[25].yyyw, cb4[25].xxxz
    let t9 = m.color2.yw * m.color2.xz;
    r0.z = t9.x;
    r0i.w = bitcast<i32>(t9.y);
    // 85: add r1.w, -cb4[26].x, cb4[26].y
    r1.w = (-m.color3.x) + m.color3.y;
    // 86: mad r0.zw, r0.zzzw, r1.w, cb4[26].x
    let t10 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * r1.ww + m.color3.xx;
    r0.z = t10.x;
    r0i.w = bitcast<i32>(t10.y);
    // 87: add r2.x, cb4[27].x, l(-5.00000000e-01)
    r2.x = m.shadow.x + -0.5;
    // 88: mul r2.x, r2.x, l(6.28318548e+00)
    r2.x = r2.x * 6.2831855;
    // 89: sincos r2.x, r3.x, r2.x
    let sc89_sin = sin(r2.x);
    let sc89_cos = cos(r2.x);
    r2.x = sc89_sin;
    r3.x = sc89_cos;
    // 90: add r2.yz, cb4[26].zzwz, cb4[26].zzwz
    let t11 = m.color3.zw + m.color3.zw;
    r2i.y = bitcast<i32>(t11.x);
    r2.z = t11.y;
    // 91: mad r2.yz, v5.xxyx, r0.zzwz, r2.yyzy
    let t12 = v5.xy * vec2<f32>(r0.z, bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r2i.y), r2.z);
    r2i.y = bitcast<i32>(t12.x);
    r2.z = t12.y;
    // 92: add r2.yz, r2.yyzy, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t13 = vec2<f32>(bitcast<f32>(r2i.y), r2.z) + vec2<f32>(-1.0, -1.0);
    r2i.y = bitcast<i32>(t13.x);
    r2.z = t13.y;
    // 93: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01), r2.yyyz
    let t14 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r2i.y), r2.z);
    r0.z = t14.x;
    r0i.w = bitcast<i32>(t14.y);
    // 94: mov r4.x, -r2.x
    r4.x = (-r2.x);
    // 95: mov r4.y, r3.x
    r4.y = r3.x;
    // 96: mov r4.z, r2.x
    r4.z = r2.x;
    // 97: dp2 r2.x, r0.zwzz, r4.yzyy
    r2.x = dot(vec2<f32>(r0.z, bitcast<f32>(r0i.w)), r4.yz);
    // 98: dp2 r2.y, r0.zwzz, r4.xyxx
    let t15 = dot(vec2<f32>(r0.z, bitcast<f32>(r0i.w)), r4.xy);
    r2i.y = bitcast<i32>(t15);
    // 99: add r0.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t16 = vec2<f32>(r2.x, bitcast<f32>(r2i.y)) + vec2<f32>(0.5, 0.5);
    r0.z = t16.x;
    r0i.w = bitcast<i32>(t16.y);
    // 100: mov_sat r2.xy, r0.zwzz
    let t17 = saturate(vec2<f32>(r0.z, bitcast<f32>(r0i.w)));
    r2.x = t17.x;
    r2i.y = bitcast<i32>(t17.y);
    // 101: frc r2.xy, r2.xyxx
    let t18 = fract(vec2<f32>(r2.x, bitcast<f32>(r2i.y)));
    r2.x = t18.x;
    r2i.y = bitcast<i32>(t18.y);
    // 102: add r2.xy, -r0.zwzz, r2.xyxx
    let t19 = (-vec2<f32>(r0.z, bitcast<f32>(r0i.w))) + vec2<f32>(r2.x, bitcast<f32>(r2i.y));
    r2.x = t19.x;
    r2i.y = bitcast<i32>(t19.y);
    // 103: mad r0.zw, cb4[27].y, r2.xxxy, r0.zzzw
    let t20 = m.shadow.yy * vec2<f32>(r2.x, bitcast<f32>(r2i.y)) + vec2<f32>(r0.z, bitcast<f32>(r0i.w));
    r0.z = t20.x;
    r0i.w = bitcast<i32>(t20.y);
    // 104: round_pi r2.xy, r0.zwzz
    let t21 = ceil(vec2<f32>(r0.z, bitcast<f32>(r0i.w)));
    r2.x = t21.x;
    r2i.y = bitcast<i32>(t21.y);
    // 105: min r2.x, r2.y, r2.x
    r2.x = min(bitcast<f32>(r2i.y), r2.x);
    // 106: add r2.x, r2.x, l(-1.00000000e+00)
    r2.x = r2.x + -1.0;
    // 107: mad r2.x, cb4[27].y, r2.x, l(1.00000000e+00)
    r2.x = m.shadow.y * r2.x + 1.0;
    // 108: sample_indexable(texture2d) r3.xyzw, r0.zwzz, t0.xyzw, s1
    let t22 = ac_sample(over5_tex, 9u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r3.x = t22.x;
    r3i.y = bitcast<i32>(t22.y);
    r3i.z = bitcast<i32>(t22.z);
    r3i.w = bitcast<i32>(t22.w);
    // 109: mad r0.zw, v5.xxxy, cb4[1].xxxy, cb4[1].zzzw
    let t23 = v5.xy * m.ext[1].xy + m.ext[1].zw;
    r0.z = t23.x;
    r0i.w = bitcast<i32>(t23.y);
    // 110: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t1.xyzw, s2
    r4 = ac_sample(color_mask_tex, 1u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    // 111: mul r0.z, r2.x, r3.w
    r0.z = r2.x * bitcast<f32>(r3i.w);
    // 112: lt r0.w, r4.w, l(5.00000000e-01)
    r0i.w = select(i32(0i), i32(-1i), r4.w < 0.5);
    // 113: movc r0.w, r0.w, l(0), l(1.00000000e+00)
    r0i.w = select(bitcast<i32>(1.0), 0i, (r0i.w != i32(0i)));
    // 114: mul r0.z, r0.w, r0.z
    r0.z = bitcast<f32>(r0i.w) * r0.z;
    // 115: mul r2.x, r0.z, cb4[8].w
    r2.x = r0.z * m.ext[8].w;
    // 116: mad r2.yzw, cb4[8].xxyz, r3.xxyz, -cb4[9].xxyz
    let t24 = m.ext[8].xyz * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[9].xyz);
    r2i.y = bitcast<i32>(t24.x);
    r2.z = t24.y;
    r2i.w = bitcast<i32>(t24.z);
    // 117: mad r2.xyz, r2.x, r2.yzwy, cb4[9].xyzx
    let t25 = r2.xxx * vec3<f32>(bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w)) + m.ext[9].xyz;
    r2.x = t25.x;
    r2i.y = bitcast<i32>(t25.y);
    r2.z = t25.z;
    // 118: ge r2.w, r3.y, r3.z
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r3i.y) >= bitcast<f32>(r3i.z));
    // 119: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 120: add r5.xy, -r3.zyzz, r3.yzyy
    let t26 = (-vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5.x = t26.x;
    r5.y = t26.y;
    // 121: mad r5.xy, r2.w, r5.xyxx, r3.zyzz
    let t27 = vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r5.xy + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r5.x = t27.x;
    r5.y = t27.y;
    // 122: ge r2.w, r3.x, r5.x
    r2i.w = select(i32(0i), i32(-1i), r3.x >= r5.x);
    // 123: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 124: mov r5.z, r3.x
    r5.z = r3.x;
    // 125: add r6.xyz, -r5.xyzx, r5.zyxz
    let t28 = (-r5.xyz) + r5.zyx;
    r6i.x = bitcast<i32>(t28.x);
    r6i.y = bitcast<i32>(t28.y);
    r6i.z = bitcast<i32>(t28.z);
    // 126: mad r5.xyz, r2.w, r6.xyzx, r5.xyzx
    let t29 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + r5.xyz;
    r5.x = t29.x;
    r5.y = t29.y;
    r5.z = t29.z;
    // 127: min r2.w, r5.y, r5.z
    let t30 = min(r5.y, r5.z);
    r2i.w = bitcast<i32>(t30);
    // 128: add r2.w, -r2.w, r5.x
    let t31 = (-bitcast<f32>(r2i.w)) + r5.x;
    r2i.w = bitcast<i32>(t31);
    // 129: add r3.w, r5.x, l(1.00000001e-10)
    let t32 = r5.x + 1.0e-10;
    r3i.w = bitcast<i32>(t32);
    // 130: div r2.w, r2.w, r3.w
    let t33 = bitcast<f32>(r2i.w) / bitcast<f32>(r3i.w);
    r2i.w = bitcast<i32>(t33);
    // 131: mad_sat r2.w, r2.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t34 = saturate(bitcast<f32>(r2i.w) * 10.0 + -0.05);
    r2i.w = bitcast<i32>(t34);
    // 132: mul r2.w, r2.w, cb4[8].w
    let t35 = bitcast<f32>(r2i.w) * m.ext[8].w;
    r2i.w = bitcast<i32>(t35);
    // 133: mul r0.z, r0.z, r2.w
    r0.z = r0.z * bitcast<f32>(r2i.w);
    // 134: add r3.xyz, -r2.xyzx, r3.xyzx
    let t36 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3.x = t36.x;
    r3i.y = bitcast<i32>(t36.y);
    r3i.z = bitcast<i32>(t36.z);
    // 135: mad r2.xyz, r0.z, r3.xyzx, r2.xyzx
    let t37 = r0.zzz * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r2.x = t37.x;
    r2i.y = bitcast<i32>(t37.y);
    r2.z = t37.z;
    // 136: add r2.xyz, r2.xyzx, -cb4[14].xyzx
    let t38 = vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) + (-m.ext[14].xyz);
    r2.x = t38.x;
    r2i.y = bitcast<i32>(t38.y);
    r2.z = t38.z;
    // 137: add r2.w, cb4[9].w, -cb4[14].w
    let t39 = m.ext[9].w + (-m.ext[14].w);
    r2i.w = bitcast<i32>(t39);
    // 138: mad r2.xyzw, r4.x, r2.xyzw, cb4[14].xyzw
    let t40 = r4.xxxx * vec4<f32>(r2.x, bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w)) + m.ext[14].xyzw;
    r2.x = t40.x;
    r2i.y = bitcast<i32>(t40.y);
    r2.z = t40.z;
    r2i.w = bitcast<i32>(t40.w);
    // 139: mul r3.xy, cb4[25].xzxx, cb4[27].zwzz
    let t41 = m.color2.xz * m.shadow.zw;
    r3.x = t41.x;
    r3i.y = bitcast<i32>(t41.y);
    // 140: mad r3.xy, r3.xyxx, r1.w, cb4[26].x
    let t42 = vec2<f32>(r3.x, bitcast<f32>(r3i.y)) * r1.ww + m.color3.xx;
    r3.x = t42.x;
    r3i.y = bitcast<i32>(t42.y);
    // 141: add r0.z, cb4[28].z, l(-5.00000000e-01)
    r0.z = m.over1.z + -0.5;
    // 142: mul r0.z, r0.z, l(6.28318548e+00)
    r0.z = r0.z * 6.2831855;
    // 143: sincos r4.x, r5.x, r0.z
    let sc143_sin = sin(r0.z);
    let sc143_cos = cos(r0.z);
    r4.x = sc143_sin;
    r5.x = sc143_cos;
    // 144: add r3.zw, cb4[28].xxxy, cb4[28].xxxy
    let t43 = m.over1.xy + m.over1.xy;
    r3i.z = bitcast<i32>(t43.x);
    r3i.w = bitcast<i32>(t43.y);
    // 145: mad r3.zw, v5.xxxy, r3.xxxy, r3.zzzw
    let t44 = v5.xy * vec2<f32>(r3.x, bitcast<f32>(r3i.y)) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.z = bitcast<i32>(t44.x);
    r3i.w = bitcast<i32>(t44.y);
    // 146: add r3.zw, r3.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t45 = vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec2<f32>(-1.0, -1.0);
    r3i.z = bitcast<i32>(t45.x);
    r3i.w = bitcast<i32>(t45.y);
    // 147: mad r3.xy, r3.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r3.zwzz
    let t46 = vec2<f32>(r3.x, bitcast<f32>(r3i.y)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3.x = t46.x;
    r3i.y = bitcast<i32>(t46.y);
    // 148: mov r6.x, -r4.x
    let t47 = (-r4.x);
    r6i.x = bitcast<i32>(t47);
    // 149: mov r6.y, r5.x
    r6i.y = bitcast<i32>(r5.x);
    // 150: mov r6.z, r4.x
    r6i.z = bitcast<i32>(r4.x);
    // 151: dp2 r5.x, r3.xyxx, r6.yzyy
    r5.x = dot(vec2<f32>(r3.x, bitcast<f32>(r3i.y)), vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    // 152: dp2 r5.y, r3.xyxx, r6.xyxx
    r5.y = dot(vec2<f32>(r3.x, bitcast<f32>(r3i.y)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    // 153: add r3.xy, r5.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t48 = r5.xy + vec2<f32>(0.5, 0.5);
    r3.x = t48.x;
    r3i.y = bitcast<i32>(t48.y);
    // 154: mov_sat r3.zw, r3.xxxy
    let t49 = saturate(vec2<f32>(r3.x, bitcast<f32>(r3i.y)));
    r3i.z = bitcast<i32>(t49.x);
    r3i.w = bitcast<i32>(t49.y);
    // 155: frc r3.zw, r3.zzzw
    let t50 = fract(vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r3i.z = bitcast<i32>(t50.x);
    r3i.w = bitcast<i32>(t50.y);
    // 156: add r3.zw, -r3.xxxy, r3.zzzw
    let t51 = (-vec2<f32>(r3.x, bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.z = bitcast<i32>(t51.x);
    r3i.w = bitcast<i32>(t51.y);
    // 157: mad r3.xy, cb4[28].w, r3.zwzz, r3.xyxx
    let t52 = m.over1.ww * vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec2<f32>(r3.x, bitcast<f32>(r3i.y));
    r3.x = t52.x;
    r3i.y = bitcast<i32>(t52.y);
    // 158: round_pi r3.zw, r3.xxxy
    let t53 = ceil(vec2<f32>(r3.x, bitcast<f32>(r3i.y)));
    r3i.z = bitcast<i32>(t53.x);
    r3i.w = bitcast<i32>(t53.y);
    // 159: min r0.z, r3.w, r3.z
    r0.z = min(bitcast<f32>(r3i.w), bitcast<f32>(r3i.z));
    // 160: add r0.z, r0.z, l(-1.00000000e+00)
    r0.z = r0.z + -1.0;
    // 161: mad r0.z, cb4[28].w, r0.z, l(1.00000000e+00)
    r0.z = m.over1.w * r0.z + 1.0;
    // 162: sample_indexable(texture2d) r3.xyzw, r3.xyxx, t2.xyzw, s3
    let t54 = ac_sample(over6_tex, 10u, vec2<f32>(r3.x, bitcast<f32>(r3i.y)), vec4<f32>(0.0)).xyzw;
    r3.x = t54.x;
    r3i.y = bitcast<i32>(t54.y);
    r3i.z = bitcast<i32>(t54.z);
    r3i.w = bitcast<i32>(t54.w);
    // 163: mul r0.z, r0.z, r3.w
    r0.z = r0.z * bitcast<f32>(r3i.w);
    // 164: mul r0.z, r0.w, r0.z
    r0.z = bitcast<f32>(r0i.w) * r0.z;
    // 165: mul r3.w, r0.z, cb4[15].w
    let t55 = r0.z * m.ext[15].w;
    r3i.w = bitcast<i32>(t55);
    // 166: mad r5.xyz, cb4[15].xyzx, r3.xyzx, -cb4[7].xyzx
    let t56 = m.ext[15].xyz * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[7].xyz);
    r5.x = t56.x;
    r5.y = t56.y;
    r5.z = t56.z;
    // 167: mad r5.xyz, r3.w, r5.xyzx, cb4[7].xyzx
    let t57 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r5.xyz + m.ext[7].xyz;
    r5.x = t57.x;
    r5.y = t57.y;
    r5.z = t57.z;
    // 168: ge r3.w, r3.y, r3.z
    r3i.w = select(i32(0i), i32(-1i), bitcast<f32>(r3i.y) >= bitcast<f32>(r3i.z));
    // 169: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 170: add r4.xw, -r3.zzzy, r3.yyyz
    let t58 = (-vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r4.x = t58.x;
    r4.w = t58.y;
    // 171: mad r6.xy, r3.w, r4.xwxx, r3.zyzz
    let t59 = vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r4.xw + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r6i.x = bitcast<i32>(t59.x);
    r6i.y = bitcast<i32>(t59.y);
    // 172: ge r3.w, r3.x, r6.x
    r3i.w = select(i32(0i), i32(-1i), r3.x >= bitcast<f32>(r6i.x));
    // 173: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 174: mov r6.z, r3.x
    r6i.z = bitcast<i32>(r3.x);
    // 175: add r7.xyz, -r6.xyzx, r6.zyxz
    let t60 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.y), bitcast<f32>(r6i.x));
    r7i.x = bitcast<i32>(t60.x);
    r7i.y = bitcast<i32>(t60.y);
    r7i.z = bitcast<i32>(t60.z);
    // 176: mad r6.xyz, r3.w, r7.xyzx, r6.xyzx
    let t61 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t61.x);
    r6i.y = bitcast<i32>(t61.y);
    r6i.z = bitcast<i32>(t61.z);
    // 177: min r3.w, r6.y, r6.z
    let t62 = min(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.w = bitcast<i32>(t62);
    // 178: add r3.w, -r3.w, r6.x
    let t63 = (-bitcast<f32>(r3i.w)) + bitcast<f32>(r6i.x);
    r3i.w = bitcast<i32>(t63);
    // 179: add r4.x, r6.x, l(1.00000001e-10)
    r4.x = bitcast<f32>(r6i.x) + 1.0e-10;
    // 180: div r3.w, r3.w, r4.x
    let t64 = bitcast<f32>(r3i.w) / r4.x;
    r3i.w = bitcast<i32>(t64);
    // 181: mad_sat r3.w, r3.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t65 = saturate(bitcast<f32>(r3i.w) * 10.0 + -0.05);
    r3i.w = bitcast<i32>(t65);
    // 182: mul r3.w, r3.w, cb4[15].w
    let t66 = bitcast<f32>(r3i.w) * m.ext[15].w;
    r3i.w = bitcast<i32>(t66);
    // 183: mul r0.z, r0.z, r3.w
    r0.z = r0.z * bitcast<f32>(r3i.w);
    // 184: add r3.xyz, r3.xyzx, -r5.xyzx
    let t67 = vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-r5.xyz);
    r3.x = t67.x;
    r3i.y = bitcast<i32>(t67.y);
    r3i.z = bitcast<i32>(t67.z);
    // 185: mad r3.xyz, r0.z, r3.xyzx, r5.xyzx
    let t68 = r0.zzz * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r5.xyz;
    r3.x = t68.x;
    r3i.y = bitcast<i32>(t68.y);
    r3i.z = bitcast<i32>(t68.z);
    // 186: add r3.xyz, -r2.xyzx, r3.xyzx
    let t69 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3.x = t69.x;
    r3i.y = bitcast<i32>(t69.y);
    r3i.z = bitcast<i32>(t69.z);
    // 187: add r3.w, -r2.w, cb4[7].w
    let t70 = (-bitcast<f32>(r2i.w)) + m.ext[7].w;
    r3i.w = bitcast<i32>(t70);
    // 188: mad r2.xyzw, r4.y, r3.xyzw, r2.xyzw
    let t71 = r4.yyyy * vec4<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec4<f32>(r2.x, bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w));
    r2.x = t71.x;
    r2i.y = bitcast<i32>(t71.y);
    r2.z = t71.z;
    r2i.w = bitcast<i32>(t71.w);
    // 189: mul r3.xy, cb4[25].xzxx, cb4[29].xyxx
    let t72 = m.color2.xz * m.over2.xy;
    r3.x = t72.x;
    r3i.y = bitcast<i32>(t72.y);
    // 190: mad r3.xy, r3.xyxx, r1.w, cb4[26].x
    let t73 = vec2<f32>(r3.x, bitcast<f32>(r3i.y)) * r1.ww + m.color3.xx;
    r3.x = t73.x;
    r3i.y = bitcast<i32>(t73.y);
    // 191: add r0.z, cb4[29].w, l(-5.00000000e-01)
    r0.z = m.over2.w + -0.5;
    // 192: mul r0.z, r0.z, l(6.28318548e+00)
    r0.z = r0.z * 6.2831855;
    // 193: sincos r4.x, r5.x, r0.z
    let sc193_sin = sin(r0.z);
    let sc193_cos = cos(r0.z);
    r4.x = sc193_sin;
    r5.x = sc193_cos;
    // 194: mov r6.x, cb4[22].w
    r6i.x = bitcast<i32>(m.ext[22].w);
    // 195: mov r6.y, cb4[29].z
    r6i.y = bitcast<i32>(m.over2.z);
    // 196: add r3.zw, r6.xxxy, r6.xxxy
    let t74 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y));
    r3i.z = bitcast<i32>(t74.x);
    r3i.w = bitcast<i32>(t74.y);
    // 197: mad r3.zw, v5.xxxy, r3.xxxy, r3.zzzw
    let t75 = v5.xy * vec2<f32>(r3.x, bitcast<f32>(r3i.y)) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.z = bitcast<i32>(t75.x);
    r3i.w = bitcast<i32>(t75.y);
    // 198: add r3.zw, r3.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t76 = vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec2<f32>(-1.0, -1.0);
    r3i.z = bitcast<i32>(t76.x);
    r3i.w = bitcast<i32>(t76.y);
    // 199: mad r3.xy, r3.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r3.zwzz
    let t77 = vec2<f32>(r3.x, bitcast<f32>(r3i.y)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3.x = t77.x;
    r3i.y = bitcast<i32>(t77.y);
    // 200: mov r6.x, -r4.x
    let t78 = (-r4.x);
    r6i.x = bitcast<i32>(t78);
    // 201: mov r6.y, r5.x
    r6i.y = bitcast<i32>(r5.x);
    // 202: mov r6.z, r4.x
    r6i.z = bitcast<i32>(r4.x);
    // 203: dp2 r4.x, r3.xyxx, r6.yzyy
    r4.x = dot(vec2<f32>(r3.x, bitcast<f32>(r3i.y)), vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    // 204: dp2 r4.y, r3.xyxx, r6.xyxx
    r4.y = dot(vec2<f32>(r3.x, bitcast<f32>(r3i.y)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    // 205: add r3.xy, r4.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t79 = r4.xy + vec2<f32>(0.5, 0.5);
    r3.x = t79.x;
    r3i.y = bitcast<i32>(t79.y);
    // 206: mov_sat r3.zw, r3.xxxy
    let t80 = saturate(vec2<f32>(r3.x, bitcast<f32>(r3i.y)));
    r3i.z = bitcast<i32>(t80.x);
    r3i.w = bitcast<i32>(t80.y);
    // 207: frc r3.zw, r3.zzzw
    let t81 = fract(vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r3i.z = bitcast<i32>(t81.x);
    r3i.w = bitcast<i32>(t81.y);
    // 208: add r3.zw, -r3.xxxy, r3.zzzw
    let t82 = (-vec2<f32>(r3.x, bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.z = bitcast<i32>(t82.x);
    r3i.w = bitcast<i32>(t82.y);
    // 209: mad r3.xy, cb4[23].x, r3.zwzz, r3.xyxx
    let t83 = m.ext[23].xx * vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec2<f32>(r3.x, bitcast<f32>(r3i.y));
    r3.x = t83.x;
    r3i.y = bitcast<i32>(t83.y);
    // 210: round_pi r3.zw, r3.xxxy
    let t84 = ceil(vec2<f32>(r3.x, bitcast<f32>(r3i.y)));
    r3i.z = bitcast<i32>(t84.x);
    r3i.w = bitcast<i32>(t84.y);
    // 211: min r0.z, r3.w, r3.z
    r0.z = min(bitcast<f32>(r3i.w), bitcast<f32>(r3i.z));
    // 212: add r0.z, r0.z, l(-1.00000000e+00)
    r0.z = r0.z + -1.0;
    // 213: mad r0.z, cb4[23].x, r0.z, l(1.00000000e+00)
    r0.z = m.ext[23].x * r0.z + 1.0;
    // 214: sample_indexable(texture2d) r3.xyzw, r3.xyxx, t3.xyzw, s4
    let t85 = vec4<f32>(0.0).xyzw;
    r3.x = t85.x;
    r3i.y = bitcast<i32>(t85.y);
    r3i.z = bitcast<i32>(t85.z);
    r3i.w = bitcast<i32>(t85.w);
    // 215: mul r0.z, r0.z, r3.w
    r0.z = r0.z * bitcast<f32>(r3i.w);
    // 216: mul r0.z, r0.w, r0.z
    r0.z = bitcast<f32>(r0i.w) * r0.z;
    // 217: mul r0.w, r0.z, cb4[12].w
    let t86 = r0.z * m.ext[12].w;
    r0i.w = bitcast<i32>(t86);
    // 218: mad r4.xyw, cb4[12].xyxz, r3.xyxz, -cb4[10].xyxz
    let t87 = m.ext[12].xyz * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[10].xyz);
    r4.x = t87.x;
    r4.y = t87.y;
    r4.w = t87.z;
    // 219: mad r4.xyw, r0.w, r4.xyxw, cb4[10].xyxz
    let t88 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r4.xyw + m.ext[10].xyz;
    r4.x = t88.x;
    r4.y = t88.y;
    r4.w = t88.z;
    // 220: ge r0.w, r3.y, r3.z
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r3i.y) >= bitcast<f32>(r3i.z));
    // 221: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 222: add r5.xy, -r3.zyzz, r3.yzyy
    let t89 = (-vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5.x = t89.x;
    r5.y = t89.y;
    // 223: mad r5.xy, r0.w, r5.xyxx, r3.zyzz
    let t90 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xy + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r5.x = t90.x;
    r5.y = t90.y;
    // 224: ge r0.w, r3.x, r5.x
    r0i.w = select(i32(0i), i32(-1i), r3.x >= r5.x);
    // 225: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 226: mov r5.z, r3.x
    r5.z = r3.x;
    // 227: add r6.xyz, -r5.xyzx, r5.zyxz
    let t91 = (-r5.xyz) + r5.zyx;
    r6i.x = bitcast<i32>(t91.x);
    r6i.y = bitcast<i32>(t91.y);
    r6i.z = bitcast<i32>(t91.z);
    // 228: mad r5.xyz, r0.w, r6.xyzx, r5.xyzx
    let t92 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + r5.xyz;
    r5.x = t92.x;
    r5.y = t92.y;
    r5.z = t92.z;
    // 229: min r0.w, r5.y, r5.z
    let t93 = min(r5.y, r5.z);
    r0i.w = bitcast<i32>(t93);
    // 230: add r0.w, -r0.w, r5.x
    let t94 = (-bitcast<f32>(r0i.w)) + r5.x;
    r0i.w = bitcast<i32>(t94);
    // 231: add r1.w, r5.x, l(1.00000001e-10)
    r1.w = r5.x + 1.0e-10;
    // 232: div r0.w, r0.w, r1.w
    let t95 = bitcast<f32>(r0i.w) / r1.w;
    r0i.w = bitcast<i32>(t95);
    // 233: mad_sat r0.w, r0.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t96 = saturate(bitcast<f32>(r0i.w) * 10.0 + -0.05);
    r0i.w = bitcast<i32>(t96);
    // 234: mul r0.w, r0.w, cb4[12].w
    let t97 = bitcast<f32>(r0i.w) * m.ext[12].w;
    r0i.w = bitcast<i32>(t97);
    // 235: mul r0.z, r0.z, r0.w
    r0.z = r0.z * bitcast<f32>(r0i.w);
    // 236: add r3.xyz, r3.xyzx, -r4.xywx
    let t98 = vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-r4.xyw);
    r3.x = t98.x;
    r3i.y = bitcast<i32>(t98.y);
    r3i.z = bitcast<i32>(t98.z);
    // 237: mad r3.xyz, r0.z, r3.xyzx, r4.xywx
    let t99 = r0.zzz * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r4.xyw;
    r3.x = t99.x;
    r3i.y = bitcast<i32>(t99.y);
    r3i.z = bitcast<i32>(t99.z);
    // 238: add r3.xyz, -r2.xyzx, r3.xyzx
    let t100 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3.x = t100.x;
    r3i.y = bitcast<i32>(t100.y);
    r3i.z = bitcast<i32>(t100.z);
    // 239: add r3.w, -r2.w, cb4[10].w
    let t101 = (-bitcast<f32>(r2i.w)) + m.ext[10].w;
    r3i.w = bitcast<i32>(t101);
    // 240: mad r2.xyzw, r4.z, r3.xyzw, r2.xyzw
    let t102 = r4.zzzz * vec4<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + vec4<f32>(r2.x, bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w));
    r2.x = t102.x;
    r2i.y = bitcast<i32>(t102.y);
    r2.z = t102.z;
    r2i.w = bitcast<i32>(t102.w);
    // 241: mad r0.zw, v5.xxxy, cb4[2].xxxy, cb4[2].zzzw
    let t103 = v5.xy * m.ext[2].xy + m.ext[2].zw;
    r0.z = t103.x;
    r0i.w = bitcast<i32>(t103.y);
    // 242: sample_b_indexable(texture2d) r3.xyzw, r0.zwzz, t4.xyzw, s5, cb4[30].x
    let t104 = ac_sample_bias(main_tex, 0u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.over3.x).xyzw;
    r3.x = t104.x;
    r3i.y = bitcast<i32>(t104.y);
    r3i.z = bitcast<i32>(t104.z);
    r3i.w = bitcast<i32>(t104.w);
    // 243: mul r4.xyzw, r2.xyzw, r3.xyzw
    r4 = vec4<f32>(r2.x, bitcast<f32>(r2i.y), r2.z, bitcast<f32>(r2i.w)) * vec4<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    // 244: mad r0.zw, v5.xxxy, cb4[0].xxxy, cb4[0].zzzw
    let t105 = v5.xy * m.ext[0].xy + m.ext[0].zw;
    r0.z = t105.x;
    r0i.w = bitcast<i32>(t105.y);
    // 245: sample_indexable(texture2d) r2.xyz, r0.zwzz, t5.xywz, s7
    let t106 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r2.x = t106.x;
    r2i.y = bitcast<i32>(t106.y);
    r2.z = t106.z;
    // 246: mul r2.x, r2.x, r2.z
    r2.x = r2.x * r2.z;
    // 247: mad r0.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t107 = vec2<f32>(r2.x, bitcast<f32>(r2i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r0.z = t107.x;
    r0i.w = bitcast<i32>(t107.y);
    // 248: dp2 r1.w, r0.zwzz, r0.zwzz
    r1.w = dot(vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec2<f32>(r0.z, bitcast<f32>(r0i.w)));
    // 249: min r1.w, r1.w, l(1.00000000e+00)
    r1.w = min(r1.w, 1.0);
    // 250: add r1.w, -r1.w, l(1.00000000e+00)
    r1.w = (-r1.w) + 1.0;
    // 251: sqrt r1.w, r1.w
    r1.w = sqrt(r1.w);
    // 252: max r1.w, r1.w, l(1.00000002e-16)
    r1.w = max(r1.w, 1.0e-16);
    // 253: mul r2.xy, r0.zwzz, cb4[18].z
    let t108 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * m.ext[18].zz;
    r2.x = t108.x;
    r2i.y = bitcast<i32>(t108.y);
    // 254: mov_sat r0.z, cb4[18].z
    r0.z = saturate(m.ext[18].z);
    // 255: add r0.w, r1.w, l(-1.00000000e+00)
    let t109 = r1.w + -1.0;
    r0i.w = bitcast<i32>(t109);
    // 256: mad r2.z, r0.z, r0.w, l(1.00000000e+00)
    r2.z = r0.z * bitcast<f32>(r0i.w) + 1.0;
    // 257: mov r3.x, v6.x
    r3.x = v6.x;
    // 258: mov r3.y, v8.x
    r3i.y = bitcast<i32>(v8.x);
    // 259: mov r3.z, v7.x
    r3i.z = bitcast<i32>(v7.x);
    // 260: dp3 r3.x, r3.xyzx, r2.xyzx
    r3.x = dot(vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    // 261: mov r5.x, v6.y
    r5.x = v6.y;
    // 262: mov r5.y, v8.y
    r5.y = v8.y;
    // 263: mov r5.z, v7.y
    r5.z = v7.y;
    // 264: dp3 r3.y, r5.xyzx, r2.xyzx
    let t110 = dot(r5.xyz, vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    r3i.y = bitcast<i32>(t110);
    // 265: mov r5.x, v6.z
    r5.x = v6.z;
    // 266: mov r5.y, v8.z
    r5.y = v8.z;
    // 267: mov r5.z, v7.z
    r5.z = v7.z;
    // 268: dp3 r3.z, r5.xyzx, r2.xyzx
    let t111 = dot(r5.xyz, vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    r3i.z = bitcast<i32>(t111);
    // 269: dp3 r0.z, r3.xyzx, r3.xyzx
    r0.z = dot(vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    // 270: rsq r0.z, r0.z
    r0.z = inverseSqrt(r0.z);
    // 271: mul r5.xyz, r0.z, r3.xyzx
    let t112 = r0.zzz * vec3<f32>(r3.x, bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5.x = t112.x;
    r5.y = t112.y;
    r5.z = t112.z;
    // 272: mul r0.zw, r5.y, cb0[65].xxxy
    let t113 = r5.yy * ac_view_col(1).xy;
    r0.z = t113.x;
    r0i.w = bitcast<i32>(t113.y);
    // 273: mad r0.zw, cb0[64].xxxy, r5.x, r0.zzzw
    let t114 = ac_view_col(0).xy * r5.xx + vec2<f32>(r0.z, bitcast<f32>(r0i.w));
    r0.z = t114.x;
    r0i.w = bitcast<i32>(t114.y);
    // 274: mad r0.zw, cb0[66].xxxy, r5.z, r0.zzzw
    let t115 = ac_view_col(2).xy * r5.zz + vec2<f32>(r0.z, bitcast<f32>(r0i.w));
    r0.z = t115.x;
    r0i.w = bitcast<i32>(t115.y);
    // 275: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t116 = vec2<f32>(r0.z, bitcast<f32>(r0i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0.z = t116.x;
    r0i.w = bitcast<i32>(t116.y);
    // 276: sample_indexable(texture2d) r6.xyzw, r0.zwzz, t6.xyzw, s9
    let t117 = ac_sample(over1_tex, 5u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r6i.x = bitcast<i32>(t117.x);
    r6i.y = bitcast<i32>(t117.y);
    r6i.z = bitcast<i32>(t117.z);
    r6i.w = bitcast<i32>(t117.w);
    // 277: mul r2.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t118 = r4.xyz * vec3<f32>(0.95, 0.95, 0.95);
    r2.x = t118.x;
    r2i.y = bitcast<i32>(t118.y);
    r2.z = t118.z;
    // 278: sample_indexable(texture2d) r3.xyz, v5.xyxx, t7.xyzw, s10
    let t119 = ac_sample(over4_tex, 8u, v5.xy, vec4<f32>(1.0)).xyz;
    r3.x = t119.x;
    r3i.y = bitcast<i32>(t119.y);
    r3i.z = bitcast<i32>(t119.z);
    // 279: mul r1.w, r3.x, cb4[18].x
    r1.w = r3.x * m.ext[18].x;
    // 280: mul r1.w, r6.w, r1.w
    r1.w = bitcast<f32>(r6i.w) * r1.w;
    // 281: mov_sat r3.x, r1.w
    r3.x = saturate(r1.w);
    // 282: lt r7.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r6.xyzx
    let t120 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = t120.x;
    r7i.y = t120.y;
    r7i.z = t120.z;
    // 283: mad r8.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t121 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r8i.x = bitcast<i32>(t121.x);
    r8i.y = bitcast<i32>(t121.y);
    r8i.z = bitcast<i32>(t121.z);
    // 284: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t122 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t122.x);
    r8i.y = bitcast<i32>(t122.y);
    r8i.z = bitcast<i32>(t122.z);
    // 285: add r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t123 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r6i.x = bitcast<i32>(t123.x);
    r6i.y = bitcast<i32>(t123.y);
    r6i.z = bitcast<i32>(t123.z);
    // 286: mad r6.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t124 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r6i.x = bitcast<i32>(t124.x);
    r6i.y = bitcast<i32>(t124.y);
    r6i.z = bitcast<i32>(t124.z);
    // 287: movc r6.xyz, r7.xyzx, r8.xyzx, r6.xyzx
    let t125 = select(r6i.xyz, r8i.xyz, (r7i.xyz != vec3<i32>(0i)));
    r6i.x = t125.x;
    r6i.y = t125.y;
    r6i.z = t125.z;
    // 288: mad r6.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r6.xyzx
    let t126 = (-r4.xyz) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t126.x);
    r6i.y = bitcast<i32>(t126.y);
    r6i.z = bitcast<i32>(t126.z);
    // 289: mad_sat r6.xyz, r3.x, r6.xyzx, r2.xyzx
    let t127 = saturate(r3.xxx * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z));
    r6i.x = bitcast<i32>(t127.x);
    r6i.y = bitcast<i32>(t127.y);
    r6i.z = bitcast<i32>(t127.z);
    // 290: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t8.xyzw, s8
    let t128 = ac_sample(over2_tex, 6u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t128.x);
    r7i.y = bitcast<i32>(t128.y);
    r7i.z = bitcast<i32>(t128.z);
    r7i.w = bitcast<i32>(t128.w);
    // 291: mul r3.xy, r3.yzyy, cb4[17].yxyy
    let t129 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * m.ext[17].yx;
    r3.x = t129.x;
    r3i.y = bitcast<i32>(t129.y);
    // 292: mul r3.x, r7.w, r3.x
    r3.x = bitcast<f32>(r7i.w) * r3.x;
    // 293: mov_sat r3.z, r3.x
    let t130 = saturate(r3.x);
    r3i.z = bitcast<i32>(t130);
    // 294: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t131 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = t131.x;
    r8i.y = t131.y;
    r8i.z = t131.z;
    // 295: mad r9.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t132 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r9.x = t132.x;
    r9.y = t132.y;
    r9.z = t132.z;
    // 296: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t133 = r9.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r9.x = t133.x;
    r9.y = t133.y;
    r9.z = t133.z;
    // 297: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t134 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t134.x);
    r7i.y = bitcast<i32>(t134.y);
    r7i.z = bitcast<i32>(t134.z);
    // 298: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t135 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t135.x);
    r7i.y = bitcast<i32>(t135.y);
    r7i.z = bitcast<i32>(t135.z);
    // 299: movc r7.xyz, r8.xyzx, r9.xyzx, r7.xyzx
    let t136 = select(r7i.xyz, vec3<i32>(bitcast<i32>(r9.x), bitcast<i32>(r9.y), bitcast<i32>(r9.z)), (r8i.xyz != vec3<i32>(0i)));
    r7i.x = t136.x;
    r7i.y = t136.y;
    r7i.z = t136.z;
    // 300: add r7.xyz, -r6.xyzx, r7.xyzx
    let t137 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t137.x);
    r7i.y = bitcast<i32>(t137.y);
    r7i.z = bitcast<i32>(t137.z);
    // 301: mad_sat r6.xyz, r3.z, r7.xyzx, r6.xyzx
    let t138 = saturate(vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t138.x);
    r6i.y = bitcast<i32>(t138.y);
    r6i.z = bitcast<i32>(t138.z);
    // 302: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t9.xyzw, s6
    let t139 = ac_sample(over3_tex, 7u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t139.x);
    r7i.y = bitcast<i32>(t139.y);
    r7i.z = bitcast<i32>(t139.z);
    r7i.w = bitcast<i32>(t139.w);
    // 303: mul r0.z, r3.y, r7.w
    r0.z = bitcast<f32>(r3i.y) * bitcast<f32>(r7i.w);
    // 304: mov_sat r0.w, r0.z
    let t140 = saturate(r0.z);
    r0i.w = bitcast<i32>(t140);
    // 305: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t141 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = t141.x;
    r8i.y = t141.y;
    r8i.z = t141.z;
    // 306: mad r9.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t142 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r9.x = t142.x;
    r9.y = t142.y;
    r9.z = t142.z;
    // 307: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t143 = r9.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r9.x = t143.x;
    r9.y = t143.y;
    r9.z = t143.z;
    // 308: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t144 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t144.x);
    r7i.y = bitcast<i32>(t144.y);
    r7i.z = bitcast<i32>(t144.z);
    // 309: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t145 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t145.x);
    r7i.y = bitcast<i32>(t145.y);
    r7i.z = bitcast<i32>(t145.z);
    // 310: movc r7.xyz, r8.xyzx, r9.xyzx, r7.xyzx
    let t146 = select(r7i.xyz, vec3<i32>(bitcast<i32>(r9.x), bitcast<i32>(r9.y), bitcast<i32>(r9.z)), (r8i.xyz != vec3<i32>(0i)));
    r7i.x = t146.x;
    r7i.y = t146.y;
    r7i.z = t146.z;
    // 311: add r7.xyz, -r6.xyzx, r7.xyzx
    let t147 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t147.x);
    r7i.y = bitcast<i32>(t147.y);
    r7i.z = bitcast<i32>(t147.z);
    // 312: mad_sat r6.xyz, r0.w, r7.xyzx, r6.xyzx
    let t148 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t148.x);
    r6i.y = bitcast<i32>(t148.y);
    r6i.z = bitcast<i32>(t148.z);
    // 313: mad r4.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r6.xyzx
    let t149 = (-r4.xyz) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r4.x = t149.x;
    r4.y = t149.y;
    r4.z = t149.z;
    // 314: mad r2.xyz, cb4[16].w, r4.xyzx, r2.xyzx
    let t150 = m.ext[16].www * r4.xyz + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r2.x = t150.x;
    r2i.y = bitcast<i32>(t150.y);
    r2.z = t150.z;
    // 315: mad r3.yz, v5.xxyx, cb4[11].xxyx, cb4[11].zzwz
    let t151 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r3i.y = bitcast<i32>(t151.x);
    r3i.z = bitcast<i32>(t151.y);
    // 316: sample_indexable(texture2d) r0.w, r3.yzyy, t10.yzwx, s11
    let t152 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec4<f32>(0.0)).x;
    r0i.w = bitcast<i32>(t152);
    // 317: mul r0.w, r0.w, cb4[6].w
    let t153 = bitcast<f32>(r0i.w) * m.ext[6].w;
    r0i.w = bitcast<i32>(t153);
    // 318: add r4.xyz, -r2.xyzx, cb4[6].xyzx
    let t154 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + m.ext[6].xyz;
    r4.x = t154.x;
    r4.y = t154.y;
    r4.z = t154.z;
    // 319: mad r2.xyz, r0.w, r4.xyzx, r2.xyzx
    let t155 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r4.xyz + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r2.x = t155.x;
    r2i.y = bitcast<i32>(t155.y);
    r2.z = t155.z;
    // 320: dp3 r0.w, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t156 = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t156);
    // 321: add r4.xyz, -r2.xyzx, r0.w
    let t157 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r4.x = t157.x;
    r4.y = t157.y;
    r4.z = t157.z;
    // 322: mad r4.xyz, r4.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r2.xyzx
    let t158 = r4.xyz * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r4.x = t158.x;
    r4.y = t158.y;
    r4.z = t158.z;
    // 323: add r6.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t159 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r6i.x = bitcast<i32>(t159.x);
    r6i.y = bitcast<i32>(t159.y);
    r6i.z = bitcast<i32>(t159.z);
    // 324: dp3 r0.w, r6.xyzx, r6.xyzx
    let t160 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r0i.w = bitcast<i32>(t160);
    // 325: rsq r0.w, r0.w
    let t161 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t161);
    // 326: mul r6.xyz, r0.w, r6.xyzx
    let t162 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t162.x);
    r6i.y = bitcast<i32>(t162.y);
    r6i.z = bitcast<i32>(t162.z);
    // 327: dp3 r0.w, r6.xyzx, r5.xyzx
    let t163 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), r5.xyz);
    r0i.w = bitcast<i32>(t163);
    // 328: add r0.w, r0.w, l(1.00000000e+00)
    let t164 = bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t164);
    // 329: mad_sat r6.y, r0.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t165 = saturate(bitcast<f32>(r0i.w) * -0.5 + 1.0);
    r6i.y = bitcast<i32>(t165);
    // 330: mul r0.w, r6.y, l(5.00000000e-01)
    let t166 = bitcast<f32>(r6i.y) * 0.5;
    r0i.w = bitcast<i32>(t166);
    // 331: add r4.xyz, r4.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t167 = r4.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r4.x = t167.x;
    r4.y = t167.y;
    r4.z = t167.z;
    // 332: mad r4.xyz, r0.w, r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t168 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r4.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t168.x;
    r4.y = t168.y;
    r4.z = t168.z;
    // 333: mul r4.xyz, r2.xyzx, r4.xyzx
    let t169 = vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) * r4.xyz;
    r4.x = t169.x;
    r4.y = t169.y;
    r4.z = t169.z;
    // 334: mad r7.xyz, r4.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t170 = r4.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r7i.x = bitcast<i32>(t170.x);
    r7i.y = bitcast<i32>(t170.y);
    r7i.z = bitcast<i32>(t170.z);
    // 335: add r0.w, r7.y, r7.x
    let t171 = bitcast<f32>(r7i.y) + bitcast<f32>(r7i.x);
    r0i.w = bitcast<i32>(t171);
    // 336: add r0.w, r7.z, r0.w
    let t172 = bitcast<f32>(r7i.z) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t172);
    // 337: mad r8.xyz, r0.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t173 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t173.x);
    r8i.y = bitcast<i32>(t173.y);
    r8i.z = bitcast<i32>(t173.z);
    // 338: mad r0.w, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    let t174 = bitcast<f32>(r8i.x) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t174);
    // 339: dp3 r3.y, v7.xyzx, v7.xyzx
    let t175 = dot(v7.xyz, v7.xyz);
    r3i.y = bitcast<i32>(t175);
    // 340: rsq r3.y, r3.y
    let t176 = inverseSqrt(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t176);
    // 341: mul r9.xyz, r3.y, v7.xyzx
    let t177 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * v7.xyz;
    r9.x = t177.x;
    r9.y = t177.y;
    r9.z = t177.z;
    // 342: max r3.z, cb0[7].y, cb0[7].x
    let t178 = max(ac_light_color().y, ac_light_color().x);
    r3i.z = bitcast<i32>(t178);
    // 343: max r3.z, r3.z, cb0[7].z
    let t179 = max(bitcast<f32>(r3i.z), ac_light_color().z);
    r3i.z = bitcast<i32>(t179);
    // 344: add r3.z, r3.z, l(1.00000001e-07)
    let t180 = bitcast<f32>(r3i.z) + 1.0e-7;
    r3i.z = bitcast<i32>(t180);
    // 345: div r10.xyz, cb0[7].xyzx, r3.z
    let t181 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z));
    r10.x = t181.x;
    r10.y = t181.y;
    r10.z = t181.z;
    // 346: dp3 r6.z, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t182 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r6i.z = bitcast<i32>(t182);
    // 347: mul_sat r6.z, r6.z, l(1.00000000e+01)
    let t183 = saturate(bitcast<f32>(r6i.z) * 10.0);
    r6i.z = bitcast<i32>(t183);
    // 348: mad r6.w, r6.z, l(-2.00000000e+00), l(3.00000000e+00)
    let t184 = bitcast<f32>(r6i.z) * -2.0 + 3.0;
    r6i.w = bitcast<i32>(t184);
    // 349: mul r6.z, r6.z, r6.z
    let t185 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t185);
    // 350: mul r6.z, r6.z, r6.w
    let t186 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.w);
    r6i.z = bitcast<i32>(t186);
    // 351: dp3 r6.w, cb0[6].xyzx, cb0[6].xyzx
    let t187 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r6i.w = bitcast<i32>(t187);
    // 352: max r6.w, r6.w, l(1.17549435e-38)
    let t188 = max(bitcast<f32>(r6i.w), 1.1754944e-38);
    r6i.w = bitcast<i32>(t188);
    // 353: rsq r6.w, r6.w
    let t189 = inverseSqrt(bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t189);
    // 354: mul r11.xyz, r6.w, cb0[6].xyzx
    let t190 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r11.x = t190.x;
    r11.y = t190.y;
    r11.z = t190.z;
    // 355: min r6.z, r6.z, l(1.00000000e+00)
    let t191 = min(bitcast<f32>(r6i.z), 1.0);
    r6i.z = bitcast<i32>(t191);
    // 356: mad r12.xyz, cb0[6].xyzx, r6.w, -r1.xyzx
    let t192 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r12.x = t192.x;
    r12.y = t192.y;
    r12.z = t192.z;
    // 357: mad r12.xyz, r6.z, r12.xyzx, r1.xyzx
    let t193 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r12.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r12.x = t193.x;
    r12.y = t193.y;
    r12.z = t193.z;
    // 358: dp3 r6.z, r12.xyzx, r5.xyzx
    let t194 = dot(r12.xyz, r5.xyz);
    r6i.z = bitcast<i32>(t194);
    // 359: mov_sat r6.w, r6.z
    let t195 = saturate(bitcast<f32>(r6i.z));
    r6i.w = bitcast<i32>(t195);
    // 360: mad r8.xw, v5.xxxy, cb4[3].xxxy, cb4[3].zzzw
    let t196 = v5.xy * m.ext[3].xy + m.ext[3].zw;
    r8i.x = bitcast<i32>(t196.x);
    r8i.w = bitcast<i32>(t196.y);
    // 361: sample_indexable(texture2d) r12.xyz, r8.xwxx, t11.xyzw, s13
    let t197 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.w)), vec4<f32>(0.0)).xyz;
    r12.x = t197.x;
    r12.y = t197.y;
    r12.z = t197.z;
    // 362: mov_sat r7.w, r12.y
    let t198 = saturate(r12.y);
    r7i.w = bitcast<i32>(t198);
    // 363: add r8.x, -r7.w, l(1.00000000e+00)
    let t199 = (-bitcast<f32>(r7i.w)) + 1.0;
    r8i.x = bitcast<i32>(t199);
    // 364: mul r6.w, r6.w, r8.x
    let t200 = bitcast<f32>(r6i.w) * bitcast<f32>(r8i.x);
    r6i.w = bitcast<i32>(t200);
    // 365: mul r6.w, r6.w, l(9.52381015e-01)
    let t201 = bitcast<f32>(r6i.w) * 0.952381;
    r6i.w = bitcast<i32>(t201);
    // 366: sample_c_lz_indexable(texture2d) r8.x, v4.xyxx, t14.x, s0, v4.z
    let t202 = ac_shadow;
    r8i.x = bitcast<i32>(t202);
    // 367: add r8.w, -cb3[27].x, l(1.00000000e+00)
    let t203 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r8i.w = bitcast<i32>(t203);
    // 368: mad r8.x, r8.x, cb3[27].x, r8.w
    let t204 = bitcast<f32>(r8i.x) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r8i.w);
    r8i.x = bitcast<i32>(t204);
    // 369: ge r8.w, l(0.00000000e+00), v4.z
    r8i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 370: ge r9.w, v4.z, l(1.00000000e+00)
    r9i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 371: or r8.w, r8.w, r9.w
    r8i.w = r8i.w | r9i.w;
    // 372: movc r8.x, r8.w, l(1.00000000e+00), r8.x
    r8i.x = select(r8i.x, bitcast<i32>(1.0), (r8i.w != i32(0i)));
    // 373: mul r8.x, r8.x, cb2[11].z
    let t205 = bitcast<f32>(r8i.x) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r8i.x = bitcast<i32>(t205);
    // 374: sample_indexable(texture2d) r6.w, r6.w, t12.xzwy, s12
    let t206 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), 0.0).y;
    r6i.w = bitcast<i32>(t206);
    // 375: div r0.xy, r0.xyxx, v1.w
    let t207 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t207.x);
    r0i.y = bitcast<i32>(t207.y);
    // 376: min r8.w, cb0[11].x, cb2[11].y
    let t208 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r8i.w = bitcast<i32>(t208);
    // 377: ftoi r8.w, r8.w
    r8i.w = i32(bitcast<f32>(r8i.w));
    // 378: add r13.xyz, v2.xyzx, -cb0[20].xyzx
    let t209 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r13i.x = bitcast<i32>(t209.x);
    r13i.y = bitcast<i32>(t209.y);
    r13i.z = bitcast<i32>(t209.z);
    // 379: dp3 r9.w, r13.xyzx, r13.xyzx
    let t210 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r9i.w = bitcast<i32>(t210);
    // 380: mad_sat r9.w, r9.w, cb3[31].x, cb3[31].y
    let t211 = saturate(bitcast<f32>(r9i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r9i.w = bitcast<i32>(t211);
    // 381: mov r13.xyz, l(0, 0, 0, 0)
    let t212 = vec3<i32>(0i, 0i, 0i);
    r13i.x = t212.x;
    r13i.y = t212.y;
    r13i.z = t212.z;
    // 382: mov r10.w, l(0)
    r10i.w = 0i;
    // 383: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 384: uge r11.w, r10.w, r8.w
        r11i.w = select(i32(0i), i32(-1i), bitcast<u32>(r10i.w) >= bitcast<u32>(r8i.w));
        // 385: breakp_nz r11.w
        if (r11i.w != 0i) { break; }
        // 386: ushr r11.w, r10.w, l(2)
        r11i.w = bitcast<i32>(bitcast<u32>(r10i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 387: and r12.w, r10.w, l(3)
        r12i.w = r10i.w & 3i;
        // 388: dp4 r11.w, cb2[r11.w + 12].xyzw, icb[r12.w + 0].xyzw
        let t213 = dot(ac_per_draw(r11i.w + 12).xyzw, ac_acs_alpha_glow_t_icb[r12i.w + 0].xyzw);
        r11i.w = bitcast<i32>(t213);
        // 389: ftoi r11.w, r11.w
        r11i.w = i32(bitcast<f32>(r11i.w));
        // 390: mad r14.xyz, -v2.xyzx, cb1[r11.w + 0].w, cb1[r11.w + 0].xyzx
        let t214 = (-v2.xyz) * ac_add_light(i, r11i.w, 0).www + ac_add_light(i, r11i.w, 0).xyz;
        r14i.x = bitcast<i32>(t214.x);
        r14i.y = bitcast<i32>(t214.y);
        r14i.z = bitcast<i32>(t214.z);
        // 391: dp3 r12.w, r14.xyzx, r14.xyzx
        let t215 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r12i.w = bitcast<i32>(t215);
        // 392: max r12.w, r12.w, l(6.10351563e-05)
        let t216 = max(bitcast<f32>(r12i.w), 6.1035156e-5);
        r12i.w = bitcast<i32>(t216);
        // 393: rsq r13.w, r12.w
        let t217 = inverseSqrt(bitcast<f32>(r12i.w));
        r13i.w = bitcast<i32>(t217);
        // 394: mul r14.xyz, r13.w, r14.xyzx
        let t218 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r14i.x = bitcast<i32>(t218.x);
        r14i.y = bitcast<i32>(t218.y);
        r14i.z = bitcast<i32>(t218.z);
        // 395: rcp r13.w, r12.w
        let t219 = 1.0 / bitcast<f32>(r12i.w);
        r13i.w = bitcast<i32>(t219);
        // 396: mul r12.w, r12.w, cb1[r11.w + 512].x
        let t220 = bitcast<f32>(r12i.w) * ac_add_light(i, r11i.w, 512).x;
        r12i.w = bitcast<i32>(t220);
        // 397: mad r12.w, -r12.w, r12.w, l(1.00000000e+00)
        let t221 = (-bitcast<f32>(r12i.w)) * bitcast<f32>(r12i.w) + 1.0;
        r12i.w = bitcast<i32>(t221);
        // 398: max r12.w, r12.w, l(0.00000000e+00)
        let t222 = max(bitcast<f32>(r12i.w), 0.0);
        r12i.w = bitcast<i32>(t222);
        // 399: mul r12.w, r12.w, r12.w
        let t223 = bitcast<f32>(r12i.w) * bitcast<f32>(r12i.w);
        r12i.w = bitcast<i32>(t223);
        // 400: mul r12.w, r12.w, r13.w
        let t224 = bitcast<f32>(r12i.w) * bitcast<f32>(r13i.w);
        r12i.w = bitcast<i32>(t224);
        // 401: dp3 r13.w, cb1[r11.w + 768].xyzx, r14.xyzx
        let t225 = dot(ac_add_light(i, r11i.w, 768).xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r13i.w = bitcast<i32>(t225);
        // 402: mad_sat r13.w, r13.w, cb1[r11.w + 512].z, cb1[r11.w + 512].w
        let t226 = saturate(bitcast<f32>(r13i.w) * ac_add_light(i, r11i.w, 512).z + ac_add_light(i, r11i.w, 512).w);
        r13i.w = bitcast<i32>(t226);
        // 403: mul r13.w, r13.w, r13.w
        let t227 = bitcast<f32>(r13i.w) * bitcast<f32>(r13i.w);
        r13i.w = bitcast<i32>(t227);
        // 404: mul r12.w, r12.w, r13.w
        let t228 = bitcast<f32>(r12i.w) * bitcast<f32>(r13i.w);
        r12i.w = bitcast<i32>(t228);
        // 405: ftoi r13.w, cb3[r11.w + 33].w
        r13i.w = i32(ac_add_shadow(r11i.w, 33).w);
        // 406: ige r14.w, r13.w, l(0)
        r14i.w = select(i32(0i), i32(-1i), r13i.w >= 0i);
        // 407: if_nz r14.w
        if (r14i.w != 0i) {
            // 408: ne r14.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r11.w + 33].z
            r14i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r11i.w, 33).z);
            // 409: if_nz r14.w
            if (r14i.w != 0i) {
                // 410: ge r15.xyz, |r14.zzyz|, |r14.xyxx|
                let t229 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))) >= abs(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))));
                r15i.x = t229.x;
                r15i.y = t229.y;
                r15i.z = t229.z;
                // 411: and r14.w, r15.y, r15.x
                r14i.w = r15i.y & r15i.x;
                // 412: lt r15.xyw, -r14.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t230 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r15i.x = t230.x;
                r15i.y = t230.y;
                r15i.w = t230.z;
                // 413: movc r15.xy, r15.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t231 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r15i.xy != vec2<i32>(0i)));
                r15i.x = t231.x;
                r15i.y = t231.y;
                // 414: and r15.w, r15.w, l(1065353216)
                r15i.w = r15i.w & 1065353216i;
                // 415: movc r15.y, r15.z, r15.y, r15.w
                r15i.y = select(r15i.w, r15i.y, (r15i.z != i32(0i)));
                // 416: movc r14.w, r14.w, r15.x, r15.y
                r14i.w = select(r15i.y, r15i.x, (r14i.w != i32(0i)));
                // 417: round_z r15.x, cb3[r11.w + 33].w
                let t232 = trunc(ac_add_shadow(r11i.w, 33).w);
                r15i.x = bitcast<i32>(t232);
                // 418: add r14.w, r14.w, r15.x
                let t233 = bitcast<f32>(r14i.w) + bitcast<f32>(r15i.x);
                r14i.w = bitcast<i32>(t233);
                // 419: ftoi r13.w, r14.w
                r13i.w = i32(bitcast<f32>(r14i.w));
                // 420: endif
            }
            // 421: ishl r13.w, r13.w, l(2)
            r13i.w = r13i.w << (bitcast<u32>(2i) & u32(31u));
            // 422: mul r15.xyzw, v2.y, cb3[r13.w + 290].xyzw
            let t234 = v2.yyyy * ac_add_shadow(r13i.w, 290).xyzw;
            r15i.x = bitcast<i32>(t234.x);
            r15i.y = bitcast<i32>(t234.y);
            r15i.z = bitcast<i32>(t234.z);
            r15i.w = bitcast<i32>(t234.w);
            // 423: mad r15.xyzw, cb3[r13.w + 289].xyzw, v2.x, r15.xyzw
            let t235 = ac_add_shadow(r13i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t235.x);
            r15i.y = bitcast<i32>(t235.y);
            r15i.z = bitcast<i32>(t235.z);
            r15i.w = bitcast<i32>(t235.w);
            // 424: mad r15.xyzw, cb3[r13.w + 291].xyzw, v2.z, r15.xyzw
            let t236 = ac_add_shadow(r13i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t236.x);
            r15i.y = bitcast<i32>(t236.y);
            r15i.z = bitcast<i32>(t236.z);
            r15i.w = bitcast<i32>(t236.w);
            // 425: add r15.xyzw, r15.xyzw, cb3[r13.w + 292].xyzw
            let t237 = vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + ac_add_shadow(r13i.w, 292).xyzw;
            r15i.x = bitcast<i32>(t237.x);
            r15i.y = bitcast<i32>(t237.y);
            r15i.z = bitcast<i32>(t237.z);
            r15i.w = bitcast<i32>(t237.w);
            // 426: div r15.xyz, r15.xyzx, r15.w
            let t238 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t238.x);
            r15i.y = bitcast<i32>(t238.y);
            r15i.z = bitcast<i32>(t238.z);
            // 427: sample_c_lz_indexable(texture2d) r13.w, r15.xyxx, t15.x, s0, r15.z
            let t239 = 1.0;
            r13i.w = bitcast<i32>(t239);
            // 428: add r14.w, l(1.00000000e+00), -cb3[r11.w + 33].x
            let t240 = 1.0 + (-ac_add_shadow(r11i.w, 33).x);
            r14i.w = bitcast<i32>(t240);
            // 429: mad r13.w, r13.w, cb3[r11.w + 33].x, r14.w
            let t241 = bitcast<f32>(r13i.w) * ac_add_shadow(r11i.w, 33).x + bitcast<f32>(r14i.w);
            r13i.w = bitcast<i32>(t241);
            // 430: ge r14.w, l(0.00000000e+00), r15.z
            r14i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r15i.z));
            // 431: ge r15.x, r15.z, l(1.00000000e+00)
            r15i.x = select(i32(0i), i32(-1i), bitcast<f32>(r15i.z) >= 1.0);
            // 432: or r14.w, r14.w, r15.x
            r14i.w = r14i.w | r15i.x;
            // 433: movc r13.w, r14.w, l(1.00000000e+00), r13.w
            r13i.w = select(r13i.w, bitcast<i32>(1.0), (r14i.w != i32(0i)));
            // 434: else
        } else {
            // 435: mov r13.w, l(1.00000000e+00)
            r13i.w = bitcast<i32>(1.0);
            // 436: endif
        }
        // 437: add r14.w, -r13.w, l(1.00000000e+00)
        let t242 = (-bitcast<f32>(r13i.w)) + 1.0;
        r14i.w = bitcast<i32>(t242);
        // 438: mad r13.w, r9.w, r14.w, r13.w
        let t243 = bitcast<f32>(r9i.w) * bitcast<f32>(r14i.w) + bitcast<f32>(r13i.w);
        r13i.w = bitcast<i32>(t243);
        // 439: and r14.w, cb2[10].x, cb1[r11.w + 1280].x
        r14i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r11i.w, 1280).x);
        // 440: mul r12.w, r12.w, r13.w
        let t244 = bitcast<f32>(r12i.w) * bitcast<f32>(r13i.w);
        r12i.w = bitcast<i32>(t244);
        // 441: mul r15.xyz, r12.w, cb1[r11.w + 256].xyzx
        let t245 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * ac_add_light(i, r11i.w, 256).xyz;
        r15i.x = bitcast<i32>(t245.x);
        r15i.y = bitcast<i32>(t245.y);
        r15i.z = bitcast<i32>(t245.z);
        // 442: dp3_sat r11.w, r5.xyzx, r14.xyzx
        let t246 = saturate(dot(r5.xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))));
        r11i.w = bitcast<i32>(t246);
        // 443: mad r14.xyz, r15.xyzx, r11.w, r13.xyzx
        let t247 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r14i.x = bitcast<i32>(t247.x);
        r14i.y = bitcast<i32>(t247.y);
        r14i.z = bitcast<i32>(t247.z);
        // 444: movc r13.xyz, r14.w, r14.xyzx, r13.xyzx
        let t248 = select(r13i.xyz, r14i.xyz, (r14i.www != vec3<i32>(0i)));
        r13i.x = t248.x;
        r13i.y = t248.y;
        r13i.z = t248.z;
        // 445: iadd r10.w, r10.w, l(1)
        r10i.w = r10i.w + 1i;
        // 446: endloop
    }
    // 447: mov r14.xyz, l(0, 0, 0, 0)
    let t249 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t249.x;
    r14i.y = t249.y;
    r14i.z = t249.z;
    // 448: mov r10.w, l(0)
    r10i.w = 0i;
    // 449: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 450: uge r11.w, r10.w, r8.w
        r11i.w = select(i32(0i), i32(-1i), bitcast<u32>(r10i.w) >= bitcast<u32>(r8i.w));
        // 451: breakp_nz r11.w
        if (r11i.w != 0i) { break; }
        // 452: ushr r11.w, r10.w, l(2)
        r11i.w = bitcast<i32>(bitcast<u32>(r10i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 453: and r12.w, r10.w, l(3)
        r12i.w = r10i.w & 3i;
        // 454: dp4 r11.w, cb2[r11.w + 12].xyzw, icb[r12.w + 0].xyzw
        let t250 = dot(ac_per_draw(r11i.w + 12).xyzw, ac_acs_alpha_glow_t_icb[r12i.w + 0].xyzw);
        r11i.w = bitcast<i32>(t250);
        // 455: ftoi r11.w, r11.w
        r11i.w = i32(bitcast<f32>(r11i.w));
        // 456: mad r15.xyz, -v2.xyzx, cb1[r11.w + 0].w, cb1[r11.w + 0].xyzx
        let t251 = (-v2.xyz) * ac_add_light(i, r11i.w, 0).www + ac_add_light(i, r11i.w, 0).xyz;
        r15i.x = bitcast<i32>(t251.x);
        r15i.y = bitcast<i32>(t251.y);
        r15i.z = bitcast<i32>(t251.z);
        // 457: dp3 r12.w, r15.xyzx, r15.xyzx
        let t252 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r12i.w = bitcast<i32>(t252);
        // 458: max r12.w, r12.w, l(6.10351563e-05)
        let t253 = max(bitcast<f32>(r12i.w), 6.1035156e-5);
        r12i.w = bitcast<i32>(t253);
        // 459: rsq r13.w, r12.w
        let t254 = inverseSqrt(bitcast<f32>(r12i.w));
        r13i.w = bitcast<i32>(t254);
        // 460: mul r15.xyz, r13.w, r15.xyzx
        let t255 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r15i.x = bitcast<i32>(t255.x);
        r15i.y = bitcast<i32>(t255.y);
        r15i.z = bitcast<i32>(t255.z);
        // 461: rcp r13.w, r12.w
        let t256 = 1.0 / bitcast<f32>(r12i.w);
        r13i.w = bitcast<i32>(t256);
        // 462: mul r12.w, r12.w, cb1[r11.w + 512].x
        let t257 = bitcast<f32>(r12i.w) * ac_add_light(i, r11i.w, 512).x;
        r12i.w = bitcast<i32>(t257);
        // 463: mad r12.w, -r12.w, r12.w, l(1.00000000e+00)
        let t258 = (-bitcast<f32>(r12i.w)) * bitcast<f32>(r12i.w) + 1.0;
        r12i.w = bitcast<i32>(t258);
        // 464: max r12.w, r12.w, l(0.00000000e+00)
        let t259 = max(bitcast<f32>(r12i.w), 0.0);
        r12i.w = bitcast<i32>(t259);
        // 465: mul r12.w, r12.w, r12.w
        let t260 = bitcast<f32>(r12i.w) * bitcast<f32>(r12i.w);
        r12i.w = bitcast<i32>(t260);
        // 466: mul r12.w, r12.w, r13.w
        let t261 = bitcast<f32>(r12i.w) * bitcast<f32>(r13i.w);
        r12i.w = bitcast<i32>(t261);
        // 467: dp3 r13.w, cb1[r11.w + 768].xyzx, r15.xyzx
        let t262 = dot(ac_add_light(i, r11i.w, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r13i.w = bitcast<i32>(t262);
        // 468: mad_sat r13.w, r13.w, cb1[r11.w + 512].z, cb1[r11.w + 512].w
        let t263 = saturate(bitcast<f32>(r13i.w) * ac_add_light(i, r11i.w, 512).z + ac_add_light(i, r11i.w, 512).w);
        r13i.w = bitcast<i32>(t263);
        // 469: mul r13.w, r13.w, r13.w
        let t264 = bitcast<f32>(r13i.w) * bitcast<f32>(r13i.w);
        r13i.w = bitcast<i32>(t264);
        // 470: mul r12.w, r12.w, r13.w
        let t265 = bitcast<f32>(r12i.w) * bitcast<f32>(r13i.w);
        r12i.w = bitcast<i32>(t265);
        // 471: ftoi r13.w, cb3[r11.w + 33].w
        r13i.w = i32(ac_add_shadow(r11i.w, 33).w);
        // 472: ige r14.w, r13.w, l(0)
        r14i.w = select(i32(0i), i32(-1i), r13i.w >= 0i);
        // 473: if_nz r14.w
        if (r14i.w != 0i) {
            // 474: ne r14.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r11.w + 33].z
            r14i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r11i.w, 33).z);
            // 475: if_nz r14.w
            if (r14i.w != 0i) {
                // 476: ge r16.xyz, |r15.zzyz|, |r15.xyxx|
                let t266 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.x = t266.x;
                r16i.y = t266.y;
                r16i.z = t266.z;
                // 477: and r14.w, r16.y, r16.x
                r14i.w = r16i.y & r16i.x;
                // 478: lt r16.xyw, -r15.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t267 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t267.x;
                r16i.y = t267.y;
                r16i.w = t267.z;
                // 479: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t268 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t268.x;
                r16i.y = t268.y;
                // 480: and r15.w, r16.w, l(1065353216)
                r15i.w = r16i.w & 1065353216i;
                // 481: movc r15.w, r16.z, r16.y, r15.w
                r15i.w = select(r15i.w, r16i.y, (r16i.z != i32(0i)));
                // 482: movc r14.w, r14.w, r16.x, r15.w
                r14i.w = select(r15i.w, r16i.x, (r14i.w != i32(0i)));
                // 483: round_z r15.w, cb3[r11.w + 33].w
                let t269 = trunc(ac_add_shadow(r11i.w, 33).w);
                r15i.w = bitcast<i32>(t269);
                // 484: add r14.w, r14.w, r15.w
                let t270 = bitcast<f32>(r14i.w) + bitcast<f32>(r15i.w);
                r14i.w = bitcast<i32>(t270);
                // 485: ftoi r13.w, r14.w
                r13i.w = i32(bitcast<f32>(r14i.w));
                // 486: endif
            }
            // 487: ishl r13.w, r13.w, l(2)
            r13i.w = r13i.w << (bitcast<u32>(2i) & u32(31u));
            // 488: mul r16.xyzw, v2.y, cb3[r13.w + 290].xyzw
            let t271 = v2.yyyy * ac_add_shadow(r13i.w, 290).xyzw;
            r16i.x = bitcast<i32>(t271.x);
            r16i.y = bitcast<i32>(t271.y);
            r16i.z = bitcast<i32>(t271.z);
            r16i.w = bitcast<i32>(t271.w);
            // 489: mad r16.xyzw, cb3[r13.w + 289].xyzw, v2.x, r16.xyzw
            let t272 = ac_add_shadow(r13i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t272.x);
            r16i.y = bitcast<i32>(t272.y);
            r16i.z = bitcast<i32>(t272.z);
            r16i.w = bitcast<i32>(t272.w);
            // 490: mad r16.xyzw, cb3[r13.w + 291].xyzw, v2.z, r16.xyzw
            let t273 = ac_add_shadow(r13i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t273.x);
            r16i.y = bitcast<i32>(t273.y);
            r16i.z = bitcast<i32>(t273.z);
            r16i.w = bitcast<i32>(t273.w);
            // 491: add r16.xyzw, r16.xyzw, cb3[r13.w + 292].xyzw
            let t274 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + ac_add_shadow(r13i.w, 292).xyzw;
            r16i.x = bitcast<i32>(t274.x);
            r16i.y = bitcast<i32>(t274.y);
            r16i.z = bitcast<i32>(t274.z);
            r16i.w = bitcast<i32>(t274.w);
            // 492: div r16.xyz, r16.xyzx, r16.w
            let t275 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t275.x);
            r16i.y = bitcast<i32>(t275.y);
            r16i.z = bitcast<i32>(t275.z);
            // 493: sample_c_lz_indexable(texture2d) r13.w, r16.xyxx, t15.x, s0, r16.z
            let t276 = 1.0;
            r13i.w = bitcast<i32>(t276);
            // 494: add r14.w, l(1.00000000e+00), -cb3[r11.w + 33].x
            let t277 = 1.0 + (-ac_add_shadow(r11i.w, 33).x);
            r14i.w = bitcast<i32>(t277);
            // 495: mad r13.w, r13.w, cb3[r11.w + 33].x, r14.w
            let t278 = bitcast<f32>(r13i.w) * ac_add_shadow(r11i.w, 33).x + bitcast<f32>(r14i.w);
            r13i.w = bitcast<i32>(t278);
            // 496: ge r14.w, l(0.00000000e+00), r16.z
            r14i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 497: ge r15.w, r16.z, l(1.00000000e+00)
            r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 498: or r14.w, r14.w, r15.w
            r14i.w = r14i.w | r15i.w;
            // 499: movc r13.w, r14.w, l(1.00000000e+00), r13.w
            r13i.w = select(r13i.w, bitcast<i32>(1.0), (r14i.w != i32(0i)));
            // 500: else
        } else {
            // 501: mov r13.w, l(1.00000000e+00)
            r13i.w = bitcast<i32>(1.0);
            // 502: endif
        }
        // 503: add r14.w, -r13.w, l(1.00000000e+00)
        let t279 = (-bitcast<f32>(r13i.w)) + 1.0;
        r14i.w = bitcast<i32>(t279);
        // 504: mad r13.w, r9.w, r14.w, r13.w
        let t280 = bitcast<f32>(r9i.w) * bitcast<f32>(r14i.w) + bitcast<f32>(r13i.w);
        r13i.w = bitcast<i32>(t280);
        // 505: and r14.w, cb2[10].x, cb1[r11.w + 1280].x
        r14i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r11i.w, 1280).x);
        // 506: mul r12.w, r12.w, r13.w
        let t281 = bitcast<f32>(r12i.w) * bitcast<f32>(r13i.w);
        r12i.w = bitcast<i32>(t281);
        // 507: mul r16.xyz, r12.w, cb1[r11.w + 256].xyzx
        let t282 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * ac_add_light(i, r11i.w, 256).xyz;
        r16i.x = bitcast<i32>(t282.x);
        r16i.y = bitcast<i32>(t282.y);
        r16i.z = bitcast<i32>(t282.z);
        // 508: dp3 r11.w, r15.xyzx, r5.xyzx
        let t283 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), r5.xyz);
        r11i.w = bitcast<i32>(t283);
        // 509: mad r11.w, r11.w, l(5.00000000e-01), l(5.00000000e-01)
        let t284 = bitcast<f32>(r11i.w) * 0.5 + 0.5;
        r11i.w = bitcast<i32>(t284);
        // 510: mad r15.xyz, r11.w, r16.xyzx, r14.xyzx
        let t285 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t285.x);
        r15i.y = bitcast<i32>(t285.y);
        r15i.z = bitcast<i32>(t285.z);
        // 511: movc r14.xyz, r14.w, r15.xyzx, r14.xyzx
        let t286 = select(r14i.xyz, r15i.xyz, (r14i.www != vec3<i32>(0i)));
        r14i.x = t286.x;
        r14i.y = t286.y;
        r14i.z = t286.z;
        // 512: iadd r10.w, r10.w, l(1)
        r10i.w = r10i.w + 1i;
        // 513: endloop
    }
    // 514: add r14.xyz, -r13.xyzx, r14.xyzx
    let t287 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t287.x);
    r14i.y = bitcast<i32>(t287.y);
    r14i.z = bitcast<i32>(t287.z);
    // 515: mad r13.xyz, r14.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r13.xyzx
    let t288 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t288.x);
    r13i.y = bitcast<i32>(t288.y);
    r13i.z = bitcast<i32>(t288.z);
    // 516: log r14.xyz, r13.xyzx
    let t289 = log2(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r14i.x = bitcast<i32>(t289.x);
    r14i.y = bitcast<i32>(t289.y);
    r14i.z = bitcast<i32>(t289.z);
    // 517: mul r14.xyz, r14.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t290 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r14i.x = bitcast<i32>(t290.x);
    r14i.y = bitcast<i32>(t290.y);
    r14i.z = bitcast<i32>(t290.z);
    // 518: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t291 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r14i.x = bitcast<i32>(t291.x);
    r14i.y = bitcast<i32>(t291.y);
    r14i.z = bitcast<i32>(t291.z);
    // 519: min r14.xyz, r14.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t292 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r14i.x = bitcast<i32>(t292.x);
    r14i.y = bitcast<i32>(t292.y);
    r14i.z = bitcast<i32>(t292.z);
    // 520: mov_sat r13.xyz, r13.xyzx
    let t293 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t293.x);
    r13i.y = bitcast<i32>(t293.y);
    r13i.z = bitcast<i32>(t293.z);
    // 521: add r13.xyz, r14.xyzx, r13.xyzx
    let t294 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t294.x);
    r13i.y = bitcast<i32>(t294.y);
    r13i.z = bitcast<i32>(t294.z);
    // 522: dp3 r8.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t295 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r8i.w = bitcast<i32>(t295);
    // 523: add r9.w, -r6.w, l(1.00000000e+00)
    let t296 = (-bitcast<f32>(r6i.w)) + 1.0;
    r9i.w = bitcast<i32>(t296);
    // 524: mad_sat r9.w, r8.x, r9.w, r8.w
    let t297 = saturate(bitcast<f32>(r8i.x) * bitcast<f32>(r9i.w) + bitcast<f32>(r8i.w));
    r9i.w = bitcast<i32>(t297);
    // 525: add r14.xy, r9.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t298 = vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec2<f32>(-0.7, -0.3);
    r14i.x = bitcast<i32>(t298.x);
    r14i.y = bitcast<i32>(t298.y);
    // 526: mul_sat r14.xy, r14.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t299 = saturate(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r14i.x = bitcast<i32>(t299.x);
    r14i.y = bitcast<i32>(t299.y);
    // 527: mad r14.zw, r14.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t300 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14i.z = bitcast<i32>(t300.x);
    r14i.w = bitcast<i32>(t300.y);
    // 528: mul r14.xy, r14.xyxx, r14.xyxx
    let t301 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r14i.x = bitcast<i32>(t301.x);
    r14i.y = bitcast<i32>(t301.y);
    // 529: mul r14.xy, r14.xyxx, r14.zwzz
    let t302 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t302.x);
    r14i.y = bitcast<i32>(t302.y);
    // 530: min r14.xy, r14.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t303 = min(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)), vec2<f32>(1.0, 1.0));
    r14i.x = bitcast<i32>(t303.x);
    r14i.y = bitcast<i32>(t303.y);
    // 531: max r10.w, r6.w, r14.x
    let t304 = max(bitcast<f32>(r6i.w), bitcast<f32>(r14i.x));
    r10i.w = bitcast<i32>(t304);
    // 532: mad r15.xyz, r11.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t305 = r11.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r15i.x = bitcast<i32>(t305.x);
    r15i.y = bitcast<i32>(t305.y);
    r15i.z = bitcast<i32>(t305.z);
    // 533: max r15.xyz, r15.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t306 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r15i.x = bitcast<i32>(t306.x);
    r15i.y = bitcast<i32>(t306.y);
    r15i.z = bitcast<i32>(t306.z);
    // 534: min r15.xyz, r15.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t307 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r15i.x = bitcast<i32>(t307.x);
    r15i.y = bitcast<i32>(t307.y);
    r15i.z = bitcast<i32>(t307.z);
    // 535: add r15.xyz, r1.xyzx, r15.xyzx
    let t308 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t308.x);
    r15i.y = bitcast<i32>(t308.y);
    r15i.z = bitcast<i32>(t308.z);
    // 536: dp3 r11.w, r15.xyzx, r15.xyzx
    let t309 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r11i.w = bitcast<i32>(t309);
    // 537: max r11.w, r11.w, l(1.17549435e-38)
    let t310 = max(bitcast<f32>(r11i.w), 1.1754944e-38);
    r11i.w = bitcast<i32>(t310);
    // 538: rsq r11.w, r11.w
    let t311 = inverseSqrt(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t311);
    // 539: mul r15.xyz, r11.w, r15.xyzx
    let t312 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t312.x);
    r15i.y = bitcast<i32>(t312.y);
    r15i.z = bitcast<i32>(t312.z);
    // 540: dp3 r11.w, r9.xyzx, r15.xyzx
    let t313 = dot(r9.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r11i.w = bitcast<i32>(t313);
    // 541: add r15.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t314 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r15i.x = bitcast<i32>(t314.x);
    r15i.y = bitcast<i32>(t314.y);
    r15i.z = bitcast<i32>(t314.z);
    r15i.w = bitcast<i32>(t314.w);
    // 542: dp3 r12.w, r15.yzwy, r15.yzwy
    let t315 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r12i.w = bitcast<i32>(t315);
    // 543: sqrt r12.w, r12.w
    let t316 = sqrt(bitcast<f32>(r12i.w));
    r12i.w = bitcast<i32>(t316);
    // 544: div_sat r12.w, r15.x, r12.w
    let t317 = saturate(bitcast<f32>(r15i.x) / bitcast<f32>(r12i.w));
    r12i.w = bitcast<i32>(t317);
    // 545: add r14.zw, r12.w, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t318 = vec2<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r14i.z = bitcast<i32>(t318.x);
    r14i.w = bitcast<i32>(t318.y);
    // 546: mul r14.zw, r14.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t319 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r14i.z = bitcast<i32>(t319.x);
    r14i.w = bitcast<i32>(t319.y);
    // 547: mov_sat r14.z, r14.z
    let t320 = saturate(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t320);
    // 548: mul r12.w, r14.z, l(5.00000000e-01)
    let t321 = bitcast<f32>(r14i.z) * 0.5;
    r12i.w = bitcast<i32>(t321);
    // 549: max r13.w, r14.w, l(0.00000000e+00)
    let t322 = max(bitcast<f32>(r14i.w), 0.0);
    r13i.w = bitcast<i32>(t322);
    // 550: mad r14.z, -r14.z, l(5.00000000e-01), l(1.00000000e+00)
    let t323 = (-bitcast<f32>(r14i.z)) * 0.5 + 1.0;
    r14i.z = bitcast<i32>(t323);
    // 551: mad r12.w, r13.w, r14.z, r12.w
    let t324 = bitcast<f32>(r13i.w) * bitcast<f32>(r14i.z) + bitcast<f32>(r12i.w);
    r12i.w = bitcast<i32>(t324);
    // 552: mul r13.w, r12.w, l(7.73993805e-02)
    let t325 = bitcast<f32>(r12i.w) * 0.07739938;
    r13i.w = bitcast<i32>(t325);
    // 553: add r14.z, r12.w, l(5.49999997e-02)
    let t326 = bitcast<f32>(r12i.w) + 0.055;
    r14i.z = bitcast<i32>(t326);
    // 554: mul r14.z, r14.z, l(9.47867334e-01)
    let t327 = bitcast<f32>(r14i.z) * 0.94786733;
    r14i.z = bitcast<i32>(t327);
    // 555: log r14.z, r14.z
    let t328 = log2(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t328);
    // 556: mul r14.z, r14.z, l(2.40000010e+00)
    let t329 = bitcast<f32>(r14i.z) * 2.4;
    r14i.z = bitcast<i32>(t329);
    // 557: exp r14.z, r14.z
    let t330 = exp2(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t330);
    // 558: ge r12.w, l(4.04499993e-02), r12.w
    r12i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r12i.w));
    // 559: movc r12.w, r12.w, r13.w, r14.z
    r12i.w = select(r14i.z, r13i.w, (r12i.w != i32(0i)));
    // 560: mad r13.w, -r12.w, l(-5.00000000e-01), r11.w
    let t331 = (-bitcast<f32>(r12i.w)) * -0.5 + bitcast<f32>(r11i.w);
    r13i.w = bitcast<i32>(t331);
    // 561: mad r14.z, -r12.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t332 = (-bitcast<f32>(r12i.w)) * -0.5 + 1.0;
    r14i.z = bitcast<i32>(t332);
    // 562: div r13.w, r13.w, r14.z
    let t333 = bitcast<f32>(r13i.w) / bitcast<f32>(r14i.z);
    r13i.w = bitcast<i32>(t333);
    // 563: add r14.z, r13.w, l(2.00000003e-01)
    let t334 = bitcast<f32>(r13i.w) + 0.2;
    r14i.z = bitcast<i32>(t334);
    // 564: mul r14.z, r14.z, l(7.69230783e-01)
    let t335 = bitcast<f32>(r14i.z) * 0.7692308;
    r14i.z = bitcast<i32>(t335);
    // 565: mul r13.w, r13.w, l(7.69230783e-01)
    let t336 = bitcast<f32>(r13i.w) * 0.7692308;
    r13i.w = bitcast<i32>(t336);
    // 566: max r15.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t337 = max(r10.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r15i.x = bitcast<i32>(t337.x);
    r15i.y = bitcast<i32>(t337.y);
    r15i.z = bitcast<i32>(t337.z);
    // 567: min r15.xyz, r15.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t338 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.x = bitcast<i32>(t338.x);
    r15i.y = bitcast<i32>(t338.y);
    r15i.z = bitcast<i32>(t338.z);
    // 568: dp3 r14.w, r15.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t339 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r14i.w = bitcast<i32>(t339);
    // 569: ge r15.w, r15.y, r15.z
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.y) >= bitcast<f32>(r15i.z));
    // 570: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 571: add r16.xy, -r15.zyzz, r15.yzyy
    let t340 = (-vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) + vec2<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r16i.x = bitcast<i32>(t340.x);
    r16i.y = bitcast<i32>(t340.y);
    // 572: mad r16.xy, r15.w, r16.xyxx, r15.zyzz
    let t341 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) + vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y));
    r16i.x = bitcast<i32>(t341.x);
    r16i.y = bitcast<i32>(t341.y);
    // 573: ge r15.w, r15.x, r16.x
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) >= bitcast<f32>(r16i.x));
    // 574: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 575: mov r16.z, r15.x
    r16i.z = r15i.x;
    // 576: add r17.xyz, -r16.xyzx, r16.zyxz
    let t342 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x));
    r17.x = t342.x;
    r17.y = t342.y;
    r17.z = t342.z;
    // 577: mad r16.xyz, r15.w, r17.xyzx, r16.xyzx
    let t343 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * r17.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t343.x);
    r16i.y = bitcast<i32>(t343.y);
    r16i.z = bitcast<i32>(t343.z);
    // 578: min r15.w, r16.y, r16.z
    let t344 = min(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r15i.w = bitcast<i32>(t344);
    // 579: add r15.w, -r15.w, r16.x
    let t345 = (-bitcast<f32>(r15i.w)) + bitcast<f32>(r16i.x);
    r15i.w = bitcast<i32>(t345);
    // 580: add r16.x, r16.x, l(1.00000001e-10)
    let t346 = bitcast<f32>(r16i.x) + 1.0e-10;
    r16i.x = bitcast<i32>(t346);
    // 581: div r15.w, r15.w, r16.x
    let t347 = bitcast<f32>(r15i.w) / bitcast<f32>(r16i.x);
    r15i.w = bitcast<i32>(t347);
    // 582: mad r14.w, r14.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t348 = bitcast<f32>(r14i.w) * -0.3 + 0.3;
    r14i.w = bitcast<i32>(t348);
    // 583: max r3.z, r3.z, l(0.00000000e+00)
    let t349 = max(bitcast<f32>(r3i.z), 0.0);
    r3i.z = bitcast<i32>(t349);
    // 584: max r14.w, r3.z, r14.w
    let t350 = max(bitcast<f32>(r3i.z), bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t350);
    // 585: mul r15.xyz, r14.w, r15.xyzx
    let t351 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t351.x);
    r15i.y = bitcast<i32>(t351.y);
    r15i.z = bitcast<i32>(t351.z);
    // 586: mad r14.w, r15.w, l(2.50000000e-01), l(1.00000000e+00)
    let t352 = bitcast<f32>(r15i.w) * 0.25 + 1.0;
    r14i.w = bitcast<i32>(t352);
    // 587: mul r15.xyz, r14.w, r15.xyzx
    let t353 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t353.x);
    r15i.y = bitcast<i32>(t353.y);
    r15i.z = bitcast<i32>(t353.z);
    // 588: log r16.xyz, r15.xyzx
    let t354 = log2(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = bitcast<i32>(t354.x);
    r16i.y = bitcast<i32>(t354.y);
    r16i.z = bitcast<i32>(t354.z);
    // 589: mul r17.xyz, r16.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t355 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r17.x = t355.x;
    r17.y = t355.y;
    r17.z = t355.z;
    // 590: max r17.xyz, r17.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t356 = max(r17.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r17.x = t356.x;
    r17.y = t356.y;
    r17.z = t356.z;
    // 591: min r17.xyz, r17.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t357 = min(r17.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r17.x = t357.x;
    r17.y = t357.y;
    r17.z = t357.z;
    // 592: mov_sat r15.xyzw, r15.xyzw
    let t358 = saturate(vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r15i.x = bitcast<i32>(t358.x);
    r15i.y = bitcast<i32>(t358.y);
    r15i.z = bitcast<i32>(t358.z);
    r15i.w = bitcast<i32>(t358.w);
    // 593: add r17.xyz, r17.xyzx, r15.xyzx
    let t359 = r17.xyz + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r17.x = t359.x;
    r17.y = t359.y;
    r17.z = t359.z;
    // 594: dp3 r14.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t360 = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r14i.w = bitcast<i32>(t360);
    // 595: mad r9.w, r9.w, l(6.99999988e-01), l(3.00000012e-01)
    let t361 = bitcast<f32>(r9i.w) * 0.7 + 0.3;
    r9i.w = bitcast<i32>(t361);
    // 596: mad r14.w, r14.w, l(8.00000012e-01), l(2.00000003e-01)
    let t362 = bitcast<f32>(r14i.w) * 0.8 + 0.2;
    r14i.w = bitcast<i32>(t362);
    // 597: mul r9.w, r9.w, r14.w
    let t363 = bitcast<f32>(r9i.w) * bitcast<f32>(r14i.w);
    r9i.w = bitcast<i32>(t363);
    // 598: min r18.xy, r9.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t364 = min(vec2<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)), vec2<f32>(1.0, 10.0));
    r18.x = t364.x;
    r18.y = t364.y;
    // 599: sample_indexable(texture2d) r9.w, r14.z, t12.xzwy, s12
    let t365 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)), 0.0).y;
    r9i.w = bitcast<i32>(t365);
    // 600: mad_sat r9.w, r9.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t366 = saturate(bitcast<f32>(r9i.w) * 1.2 + -0.3);
    r9i.w = bitcast<i32>(t366);
    // 601: sample_indexable(texture2d) r13.w, r13.w, t12.xzwy, s12
    let t367 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)), 0.0).y;
    r13i.w = bitcast<i32>(t367);
    // 602: mov_sat r13.w, r13.w
    let t368 = saturate(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t368);
    // 603: add r14.z, -r18.x, l(1.00000000e+00)
    let t369 = (-r18.x) + 1.0;
    r14i.z = bitcast<i32>(t369);
    // 604: max r14.z, r10.w, r14.z
    let t370 = max(bitcast<f32>(r10i.w), bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t370);
    // 605: add r13.w, -r9.w, r13.w
    let t371 = (-bitcast<f32>(r9i.w)) + bitcast<f32>(r13i.w);
    r13i.w = bitcast<i32>(t371);
    // 606: mad r9.w, r14.z, r13.w, r9.w
    let t372 = bitcast<f32>(r14i.z) * bitcast<f32>(r13i.w) + bitcast<f32>(r9i.w);
    r9i.w = bitcast<i32>(t372);
    // 607: mul r9.xyz, r9.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t373 = r9.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r9.x = t373.x;
    r9.y = t373.y;
    r9.z = t373.z;
    // 608: dp3 r9.x, r9.xyzx, r1.xyzx
    r9.x = dot(r9.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 609: add r9.yz, r6.z, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t374 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec2<f32>(0.5, 1.0);
    r9.y = t374.x;
    r9.z = t374.y;
    // 610: add_sat r9.y, r9.y, r9.y
    r9.y = saturate(r9.y + r9.y);
    // 611: add r13.w, -cb4[19].w, l(1.00000000e+00)
    let t375 = (-m.ext[19].w) + 1.0;
    r13i.w = bitcast<i32>(t375);
    // 612: add r14.zw, -r12.yyyz, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t376 = (-r12.yz) + vec2<f32>(1.0, 1.0);
    r14i.z = bitcast<i32>(t376.x);
    r14i.w = bitcast<i32>(t376.y);
    // 613: mov_sat r16.w, r14.z
    let t377 = saturate(bitcast<f32>(r14i.z));
    r16i.w = bitcast<i32>(t377);
    // 614: min r13.w, r13.w, r16.w
    let t378 = min(bitcast<f32>(r13i.w), bitcast<f32>(r16i.w));
    r13i.w = bitcast<i32>(t378);
    // 615: mad r3.y, v7.y, r3.y, l(1.00000000e+00)
    let t379 = v7.y * bitcast<f32>(r3i.y) + 1.0;
    r3i.y = bitcast<i32>(t379);
    // 616: mul_sat r3.y, r3.y, l(5.00000000e-01)
    let t380 = saturate(bitcast<f32>(r3i.y) * 0.5);
    r3i.y = bitcast<i32>(t380);
    // 617: add r17.w, -r10.w, l(1.00000000e+00)
    r17.w = (-bitcast<f32>(r10i.w)) + 1.0;
    // 618: max r3.y, r3.y, r17.w
    let t381 = max(bitcast<f32>(r3i.y), r17.w);
    r3i.y = bitcast<i32>(t381);
    // 619: mul r3.y, r9.w, r3.y
    let t382 = bitcast<f32>(r9i.w) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t382);
    // 620: add r9.x, r9.x, l(6.00000024e-01)
    r9.x = r9.x + 0.6;
    // 621: mad_sat r9.x, r9.x, l(-4.16666651e+00), l(5.00000000e+00)
    r9.x = saturate(r9.x * -4.1666665 + 5.0);
    // 622: mul r3.y, r3.y, r9.x
    let t383 = bitcast<f32>(r3i.y) * r9.x;
    r3i.y = bitcast<i32>(t383);
    // 623: mul r3.y, r9.y, r3.y
    let t384 = r9.y * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t384);
    // 624: mul r9.x, r13.w, r3.y
    r9.x = bitcast<f32>(r13i.w) * bitcast<f32>(r3i.y);
    // 625: mul r0.w, r0.w, r9.x
    let t385 = bitcast<f32>(r0i.w) * r9.x;
    r0i.w = bitcast<i32>(t385);
    // 626: mul r0.w, r3.y, r0.w
    let t386 = bitcast<f32>(r3i.y) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t386);
    // 627: mad r19.xyzw, r18.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r19 = r18.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 628: add r3.y, r18.y, l(-1.00000000e+00)
    let t387 = r18.y + -1.0;
    r3i.y = bitcast<i32>(t387);
    // 629: mul r3.y, r3.y, l(1.11111112e-01)
    let t388 = bitcast<f32>(r3i.y) * 0.11111111;
    r3i.y = bitcast<i32>(t388);
    // 630: max r3.y, r3.y, l(0.00000000e+00)
    let t389 = max(bitcast<f32>(r3i.y), 0.0);
    r3i.y = bitcast<i32>(t389);
    // 631: add r9.xyw, -r19.xyxz, l(1.43553495e-01, 1.47746399e-01, 0.00000000e+00, 2.64319092e-01)
    let t390 = (-r19.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r9.x = t390.x;
    r9.y = t390.y;
    r9i.w = bitcast<i32>(t390.z);
    // 632: mad r9.xyw, r3.y, r9.xyxw, r19.xyxz
    let t391 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w)) + r19.xyz;
    r9.x = t391.x;
    r9.y = t391.y;
    r9i.w = bitcast<i32>(t391.z);
    // 633: add_sat r9.xyw, r8.y, r9.xyxw
    let t392 = saturate(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w)));
    r9.x = t392.x;
    r9.y = t392.y;
    r9i.w = bitcast<i32>(t392.z);
    // 634: mad r18.yzw, v9.xxyz, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 2.50000000e-01), r5.xxyz
    let t393 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r5.xyz;
    r18.y = t393.x;
    r18.z = t393.y;
    r18.w = t393.z;
    // 635: dp3 r3.y, r18.yzwy, r18.yzwy
    let t394 = dot(r18.yzw, r18.yzw);
    r3i.y = bitcast<i32>(t394);
    // 636: max r3.y, r3.y, l(1.17549435e-38)
    let t395 = max(bitcast<f32>(r3i.y), 1.1754944e-38);
    r3i.y = bitcast<i32>(t395);
    // 637: rsq r3.y, r3.y
    let t396 = inverseSqrt(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t396);
    // 638: mul r18.yzw, r3.y, r18.yyzw
    let t397 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * r18.yzw;
    r18.y = t397.x;
    r18.z = t397.y;
    r18.w = t397.z;
    // 639: dp3 r3.y, r11.xyzx, r18.yzwy
    let t398 = dot(r11.xyz, r18.yzw);
    r3i.y = bitcast<i32>(t398);
    // 640: add r3.y, r3.y, l(3.00000000e+00)
    let t399 = bitcast<f32>(r3i.y) + 3.0;
    r3i.y = bitcast<i32>(t399);
    // 641: mul_sat r3.y, r3.y, l(2.50000000e-01)
    let t400 = saturate(bitcast<f32>(r3i.y) * 0.25);
    r3i.y = bitcast<i32>(t400);
    // 642: mad r18.yzw, r17.xxyz, r3.y, -r9.xxyw
    let t401 = r17.xyz * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + (-vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w)));
    r18.y = t401.x;
    r18.z = t401.y;
    r18.w = t401.z;
    // 643: mad r18.yzw, r18.x, r18.yyzw, r9.xxyw
    let t402 = r18.xxx * r18.yzw + vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w));
    r18.y = t402.x;
    r18.z = t402.y;
    r18.w = t402.z;
    // 644: max r3.y, r6.w, l(0.00000000e+00)
    let t403 = max(bitcast<f32>(r6i.w), 0.0);
    r3i.y = bitcast<i32>(t403);
    // 645: max r3.y, r7.w, r3.y
    let t404 = max(bitcast<f32>(r7i.w), bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t404);
    // 646: max r3.y, r7.w, r3.y
    let t405 = max(bitcast<f32>(r7i.w), bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t405);
    // 647: add r6.w, r3.y, r14.x
    let t406 = bitcast<f32>(r3i.y) + bitcast<f32>(r14i.x);
    r6i.w = bitcast<i32>(t406);
    // 648: mov_sat r19.xyz, r18.yzwy
    let t407 = saturate(r18.yzw);
    r19.x = t407.x;
    r19.y = t407.y;
    r19.z = t407.z;
    // 649: mad r20.xyz, r19.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t408 = r19.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r20.x = t408.x;
    r20.y = t408.y;
    r20.z = t408.z;
    // 650: dp3 r8.y, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t409 = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.y = bitcast<i32>(t409);
    // 651: add r21.xyz, -r20.xyzx, r8.y
    let t410 = (-r20.xyz) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y));
    r21i.x = bitcast<i32>(t410.x);
    r21.y = t410.y;
    r21.z = t410.z;
    // 652: mad r20.xyz, r21.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r20.xyzx
    let t411 = vec3<f32>(bitcast<f32>(r21i.x), r21.y, r21.z) * vec3<f32>(-0.3, -0.3, -0.3) + r20.xyz;
    r20.x = t411.x;
    r20.y = t411.y;
    r20.z = t411.z;
    // 653: mad r21.xyz, r19.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t412 = r19.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r21i.x = bitcast<i32>(t412.x);
    r21.y = t412.y;
    r21.z = t412.z;
    // 654: dp3 r8.y, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t413 = dot(vec3<f32>(bitcast<f32>(r21i.x), r21.y, r21.z), vec3<f32>(0.299, 0.587, 0.114));
    r8i.y = bitcast<i32>(t413);
    // 655: add r22.xyz, -r21.xyzx, r8.y
    let t414 = (-vec3<f32>(bitcast<f32>(r21i.x), r21.y, r21.z)) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y));
    r22.x = t414.x;
    r22.y = t414.y;
    r22.z = t414.z;
    // 656: mad r21.xyz, r22.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t415 = r22.xyz * vec3<f32>(0.3, 0.3, 0.3) + vec3<f32>(bitcast<f32>(r21i.x), r21.y, r21.z);
    r21i.x = bitcast<i32>(t415.x);
    r21.y = t415.y;
    r21.z = t415.z;
    // 657: add r21.xyz, -r20.xyzx, r21.xyzx
    let t416 = (-r20.xyz) + vec3<f32>(bitcast<f32>(r21i.x), r21.y, r21.z);
    r21i.x = bitcast<i32>(t416.x);
    r21.y = t416.y;
    r21.z = t416.z;
    // 658: mad r20.xyz, r10.w, r21.xyzx, r20.xyzx
    let t417 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r21i.x), r21.y, r21.z) + r20.xyz;
    r20.x = t417.x;
    r20.y = t417.y;
    r20.z = t417.z;
    // 659: mad r21.xyz, r12.y, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t418 = r12.yyy * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r21i.x = bitcast<i32>(t418.x);
    r21.y = t418.y;
    r21.z = t418.z;
    // 660: mov_sat r21.x, r21.x
    let t419 = saturate(bitcast<f32>(r21i.x));
    r21i.x = bitcast<i32>(t419);
    // 661: mad r8.y, r21.x, l(5.00000000e-01), l(5.00000000e-01)
    let t420 = bitcast<f32>(r21i.x) * 0.5 + 0.5;
    r8i.y = bitcast<i32>(t420);
    // 662: mul r22.xyz, r8.y, r13.xyzx
    let t421 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r22.x = t421.x;
    r22.y = t421.y;
    r22.z = t421.z;
    // 663: mul_sat r10.w, cb4[20].y, l(8.99999976e-01)
    let t422 = saturate(m.ext[20].y * 0.9);
    r10i.w = bitcast<i32>(t422);
    // 664: add r13.w, r10.w, l(5.00000000e-01)
    let t423 = bitcast<f32>(r10i.w) + 0.5;
    r13i.w = bitcast<i32>(t423);
    // 665: min r13.w, r13.w, l(1.00000000e+00)
    let t424 = min(bitcast<f32>(r13i.w), 1.0);
    r13i.w = bitcast<i32>(t424);
    // 666: add r17.w, r3.z, l(-1.00000000e+00)
    r17.w = bitcast<f32>(r3i.z) + -1.0;
    // 667: add_sat r20.w, -r17.w, l(1.00000000e+00)
    r20.w = saturate((-r17.w) + 1.0);
    // 668: and r21.x, v10.x, l(1065353216)
    r21i.x = select(0i, -1i, front) & 1065353216i;
    // 669: mul r0.w, r0.w, r21.x
    let t425 = bitcast<f32>(r0i.w) * bitcast<f32>(r21i.x);
    r0i.w = bitcast<i32>(t425);
    // 670: mad r13.xyz, r13.xyzx, r8.y, r20.xyzx
    let t426 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r20.xyz;
    r13i.x = bitcast<i32>(t426.x);
    r13i.y = bitcast<i32>(t426.y);
    r13i.z = bitcast<i32>(t426.z);
    // 671: mul r13.xyz, r0.w, r13.xyzx
    let t427 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t427.x);
    r13i.y = bitcast<i32>(t427.y);
    r13i.z = bitcast<i32>(t427.z);
    // 672: mul r13.xyz, r13.w, r13.xyzx
    let t428 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t428.x);
    r13i.y = bitcast<i32>(t428.y);
    r13i.z = bitcast<i32>(t428.z);
    // 673: add r20.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t429 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r20.x = t429.x;
    r20.y = t429.y;
    r20.z = t429.z;
    // 674: dp3 r0.w, r20.xyzx, r20.xyzx
    let t430 = dot(r20.xyz, r20.xyz);
    r0i.w = bitcast<i32>(t430);
    // 675: sqrt r0.w, r0.w
    let t431 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t431);
    // 676: mad r0.w, r0.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t432 = bitcast<f32>(r0i.w) * -0.06666667 + 1.0;
    r0i.w = bitcast<i32>(t432);
    // 677: max r0.w, r0.w, l(0.00000000e+00)
    let t433 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t433);
    // 678: mul r13.xyz, r0.w, r13.xyzx
    let t434 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t434.x);
    r13i.y = bitcast<i32>(t434.y);
    r13i.z = bitcast<i32>(t434.z);
    // 679: max r0.w, r14.y, r20.w
    let t435 = max(bitcast<f32>(r14i.y), r20.w);
    r0i.w = bitcast<i32>(t435);
    // 680: mul r13.xyz, r0.w, r13.xyzx
    let t436 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t436.x);
    r13i.y = bitcast<i32>(t436.y);
    r13i.z = bitcast<i32>(t436.z);
    // 681: mul_sat r13.xyz, r13.xyzx, cb0[7].xyzx
    let t437 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * ac_light_color().xyz);
    r13i.x = bitcast<i32>(t437.x);
    r13i.y = bitcast<i32>(t437.y);
    r13i.z = bitcast<i32>(t437.z);
    // 682: mul r20.xy, r10.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t438 = vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec2<f32>(-0.6, 0.8);
    r20.x = t438.x;
    r20.y = t438.y;
    // 683: mad r8.y, r10.w, l(6.70000017e-01), l(3.30000013e-01)
    let t439 = bitcast<f32>(r10i.w) * 0.67 + 0.33;
    r8i.y = bitcast<i32>(t439);
    // 684: dp3 r13.w, r5.xyzx, r1.xyzx
    let t440 = dot(r5.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r13i.w = bitcast<i32>(t440);
    // 685: add r20.z, -r13.w, l(1.00000000e+00)
    r20.z = (-bitcast<f32>(r13i.w)) + 1.0;
    // 686: max r20.z, r20.z, l(9.99999975e-05)
    r20.z = max(r20.z, 0.0001);
    // 687: mul r20.w, r20.z, r20.z
    r20.w = r20.z * r20.z;
    // 688: mul r20.z, r20.w, r20.z
    r20.z = r20.w * r20.z;
    // 689: mul r20.z, r20.z, l(2.50000000e-01)
    r20.z = r20.z * 0.25;
    // 690: min r6.x, r20.z, l(1.00000000e+00)
    let t441 = min(r20.z, 1.0);
    r6i.x = bitcast<i32>(t441);
    // 691: movc r20.z, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r20.z = select(0.25, 1.0, (select(0i, -1i, front) != i32(0i)));
    // 692: mul r6.xy, r6.xyxx, r20.z
    let t442 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * r20.zz;
    r6i.x = bitcast<i32>(t442.x);
    r6i.y = bitcast<i32>(t442.y);
    // 693: mul r20.zw, r6.xxxy, r8.y
    let t443 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y));
    r20.z = t443.x;
    r20.w = t443.y;
    // 694: ge r21.w, r2.y, r2.z
    r21i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.y) >= r2.z);
    // 695: and r21.w, r21.w, l(1065353216)
    r21i.w = r21i.w & 1065353216i;
    // 696: mov r23.xy, r2.zyzz
    let t444 = vec2<i32>(bitcast<i32>(r2.z), r2i.y);
    r23.x = bitcast<f32>(t444.x);
    r23i.y = t444.y;
    // 697: mov r23.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t445 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r23.z = bitcast<f32>(t445.x);
    r23i.w = t445.y;
    // 698: add r24.xy, r2.yzyy, -r23.xyxx
    let t446 = vec2<f32>(bitcast<f32>(r2i.y), r2.z) + (-vec2<f32>(r23.x, bitcast<f32>(r23i.y)));
    r24i.x = bitcast<i32>(t446.x);
    r24i.y = bitcast<i32>(t446.y);
    // 699: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t447 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r24i.z = t447.x;
    r24.w = bitcast<f32>(t447.y);
    // 700: mad r23.xyzw, r21.w, r24.xyzw, r23.xyzw
    let t448 = vec4<f32>(bitcast<f32>(r21i.w), bitcast<f32>(r21i.w), bitcast<f32>(r21i.w), bitcast<f32>(r21i.w)) * vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w) + vec4<f32>(r23.x, bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w));
    r23.x = t448.x;
    r23i.y = bitcast<i32>(t448.y);
    r23.z = t448.z;
    r23i.w = bitcast<i32>(t448.w);
    // 701: ge r21.w, r2.x, r23.x
    r21i.w = select(i32(0i), i32(-1i), r2.x >= r23.x);
    // 702: and r21.w, r21.w, l(1065353216)
    r21i.w = r21i.w & 1065353216i;
    // 703: mov r24.xyz, r23.xywx
    let t449 = vec3<i32>(bitcast<i32>(r23.x), r23i.y, r23i.w);
    r24i.x = t449.x;
    r24i.y = t449.y;
    r24i.z = t449.z;
    // 704: mov r24.w, r2.x
    r24.w = r2.x;
    // 705: mov r23.xyw, r24.wywx
    let t450 = vec3<i32>(bitcast<i32>(r24.w), r24i.y, r24i.x);
    r23.x = bitcast<f32>(t450.x);
    r23i.y = t450.y;
    r23i.w = t450.z;
    // 706: add r23.xyzw, -r24.xyzw, r23.xyzw
    let t451 = (-vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w)) + vec4<f32>(r23.x, bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w));
    r23.x = t451.x;
    r23i.y = bitcast<i32>(t451.y);
    r23.z = t451.z;
    r23i.w = bitcast<i32>(t451.w);
    // 707: mad r23.xyzw, r21.w, r23.xyzw, r24.xyzw
    let t452 = vec4<f32>(bitcast<f32>(r21i.w), bitcast<f32>(r21i.w), bitcast<f32>(r21i.w), bitcast<f32>(r21i.w)) * vec4<f32>(r23.x, bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w)) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w);
    r23.x = t452.x;
    r23i.y = bitcast<i32>(t452.y);
    r23.z = t452.z;
    r23i.w = bitcast<i32>(t452.w);
    // 708: min r21.w, r23.y, r23.w
    let t453 = min(bitcast<f32>(r23i.y), bitcast<f32>(r23i.w));
    r21i.w = bitcast<i32>(t453);
    // 709: add r21.w, -r21.w, r23.x
    let t454 = (-bitcast<f32>(r21i.w)) + r23.x;
    r21i.w = bitcast<i32>(t454);
    // 710: add r22.w, -r23.y, r23.w
    r22.w = (-bitcast<f32>(r23i.y)) + bitcast<f32>(r23i.w);
    // 711: mad r23.y, r21.w, l(6.00000000e+00), l(1.00000001e-10)
    let t455 = bitcast<f32>(r21i.w) * 6.0 + 1.0e-10;
    r23i.y = bitcast<i32>(t455);
    // 712: div r22.w, r22.w, r23.y
    r22.w = r22.w / bitcast<f32>(r23i.y);
    // 713: add r22.w, r22.w, r23.z
    r22.w = r22.w + r23.z;
    // 714: add r23.y, r23.x, l(1.00000001e-10)
    let t456 = r23.x + 1.0e-10;
    r23i.y = bitcast<i32>(t456);
    // 715: div r21.w, r21.w, r23.y
    let t457 = bitcast<f32>(r21i.w) / bitcast<f32>(r23i.y);
    r21i.w = bitcast<i32>(t457);
    // 716: mul r23.y, r23.x, l(5.00000000e+01)
    let t458 = r23.x * 50.0;
    r23i.y = bitcast<i32>(t458);
    // 717: mov_sat r23.y, r23.y
    let t459 = saturate(bitcast<f32>(r23i.y));
    r23i.y = bitcast<i32>(t459);
    // 718: mad r23.z, r21.w, l(5.00000000e-01), l(5.00000000e-01)
    r23.z = bitcast<f32>(r21i.w) * 0.5 + 0.5;
    // 719: mul r23.y, r23.y, r23.z
    let t460 = bitcast<f32>(r23i.y) * r23.z;
    r23i.y = bitcast<i32>(t460);
    // 720: mad r23.x, r23.x, l(-4.00000006e-01), l(1.20000005e+00)
    r23.x = r23.x * -0.4 + 1.2;
    // 721: mul_sat r23.x, r23.x, r23.y
    r23.x = saturate(r23.x * bitcast<f32>(r23i.y));
    // 722: add r23.yzw, |r22.w|, l(0.00000000e+00, 9.90000010e-01, 6.56666696e-01, 3.23333353e-01)
    let t461 = abs(r22.www) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r23i.y = bitcast<i32>(t461.x);
    r23.z = t461.y;
    r23i.w = bitcast<i32>(t461.z);
    // 723: frc r23.yzw, r23.yyzw
    let t462 = fract(vec3<f32>(bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w)));
    r23i.y = bitcast<i32>(t462.x);
    r23.z = t462.y;
    r23i.w = bitcast<i32>(t462.z);
    // 724: mad r23.yzw, r23.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t463 = vec3<f32>(bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r23i.y = bitcast<i32>(t463.x);
    r23.z = t463.y;
    r23i.w = bitcast<i32>(t463.z);
    // 725: add_sat r23.yzw, |r23.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t464 = saturate(abs(vec3<f32>(bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r23i.y = bitcast<i32>(t464.x);
    r23.z = t464.y;
    r23i.w = bitcast<i32>(t464.z);
    // 726: add r23.yzw, r23.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t465 = vec3<f32>(bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r23i.y = bitcast<i32>(t465.x);
    r23.z = t465.y;
    r23i.w = bitcast<i32>(t465.z);
    // 727: mad r23.xyz, r23.x, r23.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t466 = r23.xxx * vec3<f32>(bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r23.x = t466.x;
    r23i.y = bitcast<i32>(t466.y);
    r23.z = t466.z;
    // 728: add_sat r21.w, r21.w, r21.w
    let t467 = saturate(bitcast<f32>(r21i.w) + bitcast<f32>(r21i.w));
    r21i.w = bitcast<i32>(t467);
    // 729: mad r23.xyz, r23.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t468 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r23.x = t468.x;
    r23i.y = bitcast<i32>(t468.y);
    r23.z = t468.z;
    // 730: mad r23.xyz, r21.w, r23.xyzx, -r9.xywx
    let t469 = vec3<f32>(bitcast<f32>(r21i.w), bitcast<f32>(r21i.w), bitcast<f32>(r21i.w)) * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + (-vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w)));
    r23.x = t469.x;
    r23i.y = bitcast<i32>(t469.y);
    r23.z = t469.z;
    // 731: mad r24.xy, r18.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t470 = r18.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r24i.x = bitcast<i32>(t470.x);
    r24i.y = bitcast<i32>(t470.y);
    // 732: add r6.z, r6.z, r19.w
    let t471 = bitcast<f32>(r6i.z) + r19.w;
    r6i.z = bitcast<i32>(t471);
    // 733: add r21.w, -r24.x, l(1.00000000e+00)
    let t472 = (-bitcast<f32>(r24i.x)) + 1.0;
    r21i.w = bitcast<i32>(t472);
    // 734: mul r6.z, r6.z, r21.w
    let t473 = bitcast<f32>(r6i.z) * bitcast<f32>(r21i.w);
    r6i.z = bitcast<i32>(t473);
    // 735: add r19.w, r19.w, r19.w
    r19.w = r19.w + r19.w;
    // 736: div r6.z, r6.z, r19.w
    let t474 = bitcast<f32>(r6i.z) / r19.w;
    r6i.z = bitcast<i32>(t474);
    // 737: add_sat r6.z, r6.z, r24.x
    let t475 = saturate(bitcast<f32>(r6i.z) + bitcast<f32>(r24i.x));
    r6i.z = bitcast<i32>(t475);
    // 738: min r6.z, r18.x, r6.z
    let t476 = min(r18.x, bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t476);
    // 739: add r23.xyz, r23.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t477 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r23.x = t477.x;
    r23i.y = bitcast<i32>(t477.y);
    r23.z = t477.z;
    // 740: mad r23.xyz, r6.z, r23.xyzx, r9.xywx
    let t478 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w));
    r23.x = t478.x;
    r23i.y = bitcast<i32>(t478.y);
    r23.z = t478.z;
    // 741: dp2 r6.z, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t479 = dot(vec2<f32>(-0.1, -0.3), r10.xz);
    r6i.z = bitcast<i32>(t479);
    // 742: dp3 r19.w, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r19.w = dot(vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z), vec3<f32>(0.299, 0.587, 0.114));
    // 743: mad r20.x, r12.y, l(-5.00000000e-01), r20.x
    r20.x = r12.y * -0.5 + r20.x;
    // 744: add r6.z, r6.z, r20.x
    let t480 = bitcast<f32>(r6i.z) + r20.x;
    r6i.z = bitcast<i32>(t480);
    // 745: add r6.z, r6.z, l(3.00000012e-01)
    let t481 = bitcast<f32>(r6i.z) + 0.3;
    r6i.z = bitcast<i32>(t481);
    // 746: add r24.xzw, -r23.xxyz, r19.w
    let t482 = (-vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z)) + r19.www;
    r24i.x = bitcast<i32>(t482.x);
    r24i.z = bitcast<i32>(t482.y);
    r24.w = t482.z;
    // 747: mad r23.xyz, r6.z, r24.xzwx, r23.xyzx
    let t483 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.z), r24.w) + vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z);
    r23.x = t483.x;
    r23i.y = bitcast<i32>(t483.y);
    r23.z = t483.z;
    // 748: mov r5.w, l(1.00000000e+00)
    r5i.w = bitcast<i32>(1.0);
    // 749: dp4 r25.x, cb2[25].xyzw, r5.xyzw
    let t484 = dot(ac_sh(0).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r25i.x = bitcast<i32>(t484);
    // 750: dp4 r25.y, cb2[26].xyzw, r5.xyzw
    let t485 = dot(ac_sh(1).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r25i.y = bitcast<i32>(t485);
    // 751: dp4 r25.z, cb2[27].xyzw, r5.xyzw
    r25.z = dot(ac_sh(2).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    // 752: mul r26.xyzw, r5.yzzx, r5.xyzz
    r26 = r5.yzzx * r5.xyzz;
    // 753: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 754: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 755: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 756: mul r5.w, r5.y, r5.y
    let t486 = r5.y * r5.y;
    r5i.w = bitcast<i32>(t486);
    // 757: mad r5.w, r5.x, r5.x, -r5.w
    let t487 = r5.x * r5.x + (-bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t487);
    // 758: mad r24.xzw, cb2[31].xxyz, r5.w, r27.xxyz
    let t488 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r27.xyz;
    r24i.x = bitcast<i32>(t488.x);
    r24i.z = bitcast<i32>(t488.y);
    r24.w = t488.z;
    // 759: add r24.xzw, r24.xxzw, r25.xxyz
    let t489 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.z), r24.w) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z);
    r24i.x = bitcast<i32>(t489.x);
    r24i.z = bitcast<i32>(t489.y);
    r24.w = t489.z;
    // 760: max r24.xzw, r24.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t490 = max(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.z), r24.w), vec3<f32>(0.0, 0.0, 0.0));
    r24i.x = bitcast<i32>(t490.x);
    r24i.z = bitcast<i32>(t490.y);
    r24.w = t490.z;
    // 761: dp3 r5.w, r24.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t491 = dot(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.z), r24.w), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t491);
    // 762: add r25.xyz, -r24.xzwx, r5.w
    let t492 = (-vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.z), r24.w)) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r25i.x = bitcast<i32>(t492.x);
    r25i.y = bitcast<i32>(t492.y);
    r25.z = t492.z;
    // 763: mad_sat r24.xzw, r25.xxyz, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r24.xxzw
    let t493 = saturate(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z) * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.z), r24.w));
    r24i.x = bitcast<i32>(t493.x);
    r24i.z = bitcast<i32>(t493.y);
    r24.w = t493.z;
    // 764: max r5.w, r14.z, l(7.50000000e-01)
    let t494 = max(bitcast<f32>(r14i.z), 0.75);
    r5i.w = bitcast<i32>(t494);
    // 765: min r5.w, r5.w, l(1.00000000e+00)
    let t495 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t495);
    // 766: max r16.xyz, r16.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t496 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r16i.x = bitcast<i32>(t496.x);
    r16i.y = bitcast<i32>(t496.y);
    r16i.z = bitcast<i32>(t496.z);
    // 767: min r16.xyz, r16.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t497 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r16i.x = bitcast<i32>(t497.x);
    r16i.y = bitcast<i32>(t497.y);
    r16i.z = bitcast<i32>(t497.z);
    // 768: add r15.xyz, r15.xyzx, r16.xyzx
    let t498 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r15i.x = bitcast<i32>(t498.x);
    r15i.y = bitcast<i32>(t498.y);
    r15i.z = bitcast<i32>(t498.z);
    // 769: max r6.z, r15.y, r15.x
    let t499 = max(bitcast<f32>(r15i.y), bitcast<f32>(r15i.x));
    r6i.z = bitcast<i32>(t499);
    // 770: max r6.z, r15.z, r6.z
    let t500 = max(bitcast<f32>(r15i.z), bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t500);
    // 771: min r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.09999990e+00, 1.00000000e+00)
    let t501 = min(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(2.1, 1.0));
    r6i.z = bitcast<i32>(t501.x);
    r6i.w = bitcast<i32>(t501.y);
    // 772: add r6.z, r6.z, l(-1.00000000e+00)
    let t502 = bitcast<f32>(r6i.z) + -1.0;
    r6i.z = bitcast<i32>(t502);
    // 773: mad r6.z, r6.z, l(4.54545438e-01), l(5.00000000e-01)
    let t503 = bitcast<f32>(r6i.z) * 0.45454544 + 0.5;
    r6i.z = bitcast<i32>(t503);
    // 774: max r6.z, r6.z, l(5.00000000e-01)
    let t504 = max(bitcast<f32>(r6i.z), 0.5);
    r6i.z = bitcast<i32>(t504);
    // 775: mad r15.xyz, r24.xzwx, r5.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t505 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.z), r24.w) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r15i.x = bitcast<i32>(t505.x);
    r15i.y = bitcast<i32>(t505.y);
    r15i.z = bitcast<i32>(t505.z);
    // 776: mad r15.xyz, r6.z, r15.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t506 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r15i.x = bitcast<i32>(t506.x);
    r15i.y = bitcast<i32>(t506.y);
    r15i.z = bitcast<i32>(t506.z);
    // 777: add r5.w, -r21.y, r21.z
    let t507 = (-r21.y) + r21.z;
    r5i.w = bitcast<i32>(t507);
    // 778: mad r16.xyz, r15.xyzx, r5.w, r21.y
    let t508 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r21.yyy;
    r16i.x = bitcast<i32>(t508.x);
    r16i.y = bitcast<i32>(t508.y);
    r16i.z = bitcast<i32>(t508.z);
    // 779: mul r21.yzw, r3.z, r10.xxyz
    let t509 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz;
    r21.y = t509.x;
    r21.z = t509.y;
    r21i.w = bitcast<i32>(t509.z);
    // 780: max r5.w, r21.z, r21.y
    let t510 = max(r21.z, r21.y);
    r5i.w = bitcast<i32>(t510);
    // 781: max r5.w, r21.w, r5.w
    let t511 = max(bitcast<f32>(r21i.w), bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t511);
    // 782: mul r5.w, r3.z, r5.w
    let t512 = bitcast<f32>(r3i.z) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t512);
    // 783: max r5.w, r5.w, l(0.00000000e+00)
    let t513 = max(bitcast<f32>(r5i.w), 0.0);
    r5i.w = bitcast<i32>(t513);
    // 784: min r5.w, r5.w, l(2.00000000e+00)
    let t514 = min(bitcast<f32>(r5i.w), 2.0);
    r5i.w = bitcast<i32>(t514);
    // 785: mad r21.yzw, r23.xxyz, l(0.00000000e+00, 8.00000012e-01, 8.00000012e-01, 8.00000012e-01), l(0.00000000e+00, 1.99999988e-01, 1.99999988e-01, 1.99999988e-01)
    let t515 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r21.y = t515.x;
    r21.z = t515.y;
    r21i.w = bitcast<i32>(t515.z);
    // 786: add r5.w, r5.w, l(-1.00000000e+00)
    let t516 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t516);
    // 787: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    let t517 = bitcast<f32>(r5i.w) * 0.25 + 0.5;
    r5i.w = bitcast<i32>(t517);
    // 788: add r23.xyz, r16.xyzx, -r21.yzwy
    let t518 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + (-vec3<f32>(r21.y, r21.z, bitcast<f32>(r21i.w)));
    r23.x = t518.x;
    r23i.y = bitcast<i32>(t518.y);
    r23.z = t518.z;
    // 789: mad r21.yzw, r5.w, r23.xxyz, r21.yyzw
    let t519 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(r21.y, r21.z, bitcast<f32>(r21i.w));
    r21.y = t519.x;
    r21.z = t519.y;
    r21i.w = bitcast<i32>(t519.z);
    // 790: mad r6.xy, -r8.y, r6.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t520 = (-vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y))) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(1.0, 1.0);
    r6i.x = bitcast<i32>(t520.x);
    r6i.y = bitcast<i32>(t520.y);
    // 791: mad r23.xy, r12.y, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t521 = r12.yy * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r23.x = t521.x;
    r23i.y = bitcast<i32>(t521.y);
    // 792: add r5.w, -r23.x, l(1.00000000e+00)
    let t522 = (-r23.x) + 1.0;
    r5i.w = bitcast<i32>(t522);
    // 793: mad r15.xyz, r15.xyzx, r5.w, r23.x
    let t523 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r23.xxx;
    r15i.x = bitcast<i32>(t523.x);
    r15i.y = bitcast<i32>(t523.y);
    r15i.z = bitcast<i32>(t523.z);
    // 794: dp3 r5.w, r15.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t524 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t524);
    // 795: add r23.xzw, -r15.xxyz, r5.w
    let t525 = (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r23.x = t525.x;
    r23.z = t525.y;
    r23i.w = bitcast<i32>(t525.z);
    // 796: mad_sat r15.xyz, r23.y, r23.xzwx, r15.xyzx
    let t526 = saturate(vec3<f32>(bitcast<f32>(r23i.y), bitcast<f32>(r23i.y), bitcast<f32>(r23i.y)) * vec3<f32>(r23.x, r23.z, bitcast<f32>(r23i.w)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r15i.x = bitcast<i32>(t526.x);
    r15i.y = bitcast<i32>(t526.y);
    r15i.z = bitcast<i32>(t526.z);
    // 797: mul r5.w, r18.x, r6.w
    let t527 = r18.x * bitcast<f32>(r6i.w);
    r5i.w = bitcast<i32>(t527);
    // 798: mul r5.w, r10.w, r5.w
    let t528 = bitcast<f32>(r10i.w) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t528);
    // 799: mul r6.z, r5.w, l(7.50000000e-01)
    let t529 = bitcast<f32>(r5i.w) * 0.75;
    r6i.z = bitcast<i32>(t529);
    // 800: mad r5.w, -r5.w, l(7.50000000e-01), l(1.00000000e+00)
    let t530 = (-bitcast<f32>(r5i.w)) * 0.75 + 1.0;
    r5i.w = bitcast<i32>(t530);
    // 801: add r6.w, -r6.w, r8.w
    let t531 = (-bitcast<f32>(r6i.w)) + bitcast<f32>(r8i.w);
    r6i.w = bitcast<i32>(t531);
    // 802: add r6.w, r6.w, l(1.00000000e+00)
    let t532 = bitcast<f32>(r6i.w) + 1.0;
    r6i.w = bitcast<i32>(t532);
    // 803: min r6.w, r6.w, l(1.00000000e+00)
    let t533 = min(bitcast<f32>(r6i.w), 1.0);
    r6i.w = bitcast<i32>(t533);
    // 804: add r6.w, r6.w, l(-1.00000000e+00)
    let t534 = bitcast<f32>(r6i.w) + -1.0;
    r6i.w = bitcast<i32>(t534);
    // 805: mad r6.w, r20.y, r6.w, l(1.00000000e+00)
    let t535 = r20.y * bitcast<f32>(r6i.w) + 1.0;
    r6i.w = bitcast<i32>(t535);
    // 806: mad r7.w, r7.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t536 = bitcast<f32>(r7i.w) * -0.7 + 1.0;
    r7i.w = bitcast<i32>(t536);
    // 807: min r6.w, r6.w, r7.w
    let t537 = min(bitcast<f32>(r6i.w), bitcast<f32>(r7i.w));
    r6i.w = bitcast<i32>(t537);
    // 808: mul r6.w, r18.x, r6.w
    let t538 = r18.x * bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t538);
    // 809: add r23.xyz, -r21.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t539 = (-vec3<f32>(r21.y, r21.z, bitcast<f32>(r21i.w))) + vec3<f32>(1.0, 1.0, 1.0);
    r23.x = t539.x;
    r23i.y = bitcast<i32>(t539.y);
    r23.z = t539.z;
    // 810: mad r23.xyz, r6.w, r23.xyzx, r21.yzwy
    let t540 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(r21.y, r21.z, bitcast<f32>(r21i.w));
    r23.x = t540.x;
    r23i.y = bitcast<i32>(t540.y);
    r23.z = t540.z;
    // 811: mov_sat r16.xyz, r16.xyzx
    let t541 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t541.x);
    r16i.y = bitcast<i32>(t541.y);
    r16i.z = bitcast<i32>(t541.z);
    // 812: add r18.yzw, r18.yyzw, -r19.xxyz
    let t542 = r18.yzw + (-r19.xyz);
    r18.y = t542.x;
    r18.z = t542.y;
    r18.w = t542.z;
    // 813: mad r18.yzw, r14.y, r18.yyzw, r19.xxyz
    let t543 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)) * r18.yzw + r19.xyz;
    r18.y = t543.x;
    r18.z = t543.y;
    r18.w = t543.z;
    // 814: max r6.w, r17.y, r17.x
    let t544 = max(r17.y, r17.x);
    r6i.w = bitcast<i32>(t544);
    // 815: max r6.w, r17.z, r6.w
    let t545 = max(r17.z, bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t545);
    // 816: min r14.yz, r6.w, l(0.00000000e+00, 1.00000000e+01, 7.00000000e+00, 0.00000000e+00)
    let t546 = min(vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), vec2<f32>(10.0, 7.0));
    r14i.y = bitcast<i32>(t546.x);
    r14i.z = bitcast<i32>(t546.y);
    // 817: mad r17.xyz, r16.xyzx, r24.y, r18.yzwy
    let t547 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r24i.y), bitcast<f32>(r24i.y), bitcast<f32>(r24i.y)) + r18.yzw;
    r17.x = t547.x;
    r17.y = t547.y;
    r17.z = t547.z;
    // 818: dp3 r6.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t548 = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t548);
    // 819: add r7.w, r14.y, l(-1.00000000e+00)
    let t549 = bitcast<f32>(r14i.y) + -1.0;
    r7i.w = bitcast<i32>(t549);
    // 820: add r18.yzw, -r17.xxyz, r6.w
    let t550 = (-r17.xyz) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r18.y = t550.x;
    r18.z = t550.y;
    r18.w = t550.z;
    // 821: mad r18.yzw, -r7.w, r18.yyzw, r17.xxyz
    let t551 = (-vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w))) * r18.yzw + r17.xyz;
    r18.y = t551.x;
    r18.z = t551.y;
    r18.w = t551.z;
    // 822: min r3.yz, r3.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t552 = min(vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec2<f32>(1.0, 1.0));
    r3i.y = bitcast<i32>(t552.x);
    r3i.z = bitcast<i32>(t552.y);
    // 823: dp3 r6.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t553 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t553);
    // 824: add r24.xyz, -r19.xyzx, r6.w
    let t554 = (-r19.xyz) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r24i.x = bitcast<i32>(t554.x);
    r24i.y = bitcast<i32>(t554.y);
    r24i.z = bitcast<i32>(t554.z);
    // 825: mad r24.xyz, r3.z, r24.xyzx, r19.xyzx
    let t555 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z)) + r19.xyz;
    r24i.x = bitcast<i32>(t555.x);
    r24i.y = bitcast<i32>(t555.y);
    r24i.z = bitcast<i32>(t555.z);
    // 826: dp2 r3.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t556 = dot(vec2<f32>(0.2, 0.4), r10.xz);
    r3i.z = bitcast<i32>(t556);
    // 827: add r6.w, r15.w, r14.z
    let t557 = bitcast<f32>(r15i.w) + bitcast<f32>(r14i.z);
    r6i.w = bitcast<i32>(t557);
    // 828: add r3.z, r3.z, r6.w
    let t558 = bitcast<f32>(r3i.z) + bitcast<f32>(r6i.w);
    r3i.z = bitcast<i32>(t558);
    // 829: add r3.z, r3.z, l(-8.00000012e-01)
    let t559 = bitcast<f32>(r3i.z) + -0.8;
    r3i.z = bitcast<i32>(t559);
    // 830: mad r3.z, r3.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t560 = bitcast<f32>(r3i.z) * -0.16129033 + 1.0;
    r3i.z = bitcast<i32>(t560);
    // 831: max r3.z, r3.z, l(3.30000013e-01)
    let t561 = max(bitcast<f32>(r3i.z), 0.33);
    r3i.z = bitcast<i32>(t561);
    // 832: min r3.z, r3.z, l(1.00000000e+00)
    let t562 = min(bitcast<f32>(r3i.z), 1.0);
    r3i.z = bitcast<i32>(t562);
    // 833: dp3 r6.w, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t563 = dot(r10.xyz, vec3<f32>(0.8, 1.0, 0.6));
    r6i.w = bitcast<i32>(t563);
    // 834: add r10.xyz, r16.xyzx, r24.xyzx
    let t564 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z));
    r10.x = t564.x;
    r10.y = t564.y;
    r10.z = t564.z;
    // 835: mul_sat r10.xyz, r3.z, r10.xyzx
    let t565 = saturate(vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz);
    r10.x = t565.x;
    r10.y = t565.y;
    r10.z = t565.z;
    // 836: mul r3.z, r15.w, r18.x
    let t566 = bitcast<f32>(r15i.w) * r18.x;
    r3i.z = bitcast<i32>(t566);
    // 837: mul_sat r3.z, r6.w, r3.z
    let t567 = saturate(bitcast<f32>(r6i.w) * bitcast<f32>(r3i.z));
    r3i.z = bitcast<i32>(t567);
    // 838: add r16.xyz, r9.xywx, -r10.xyzx
    let t568 = vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w)) + (-r10.xyz);
    r16i.x = bitcast<i32>(t568.x);
    r16i.y = bitcast<i32>(t568.y);
    r16i.z = bitcast<i32>(t568.z);
    // 839: mad r24.xyw, r3.z, r16.yzyx, r10.yzyx
    let t569 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.x)) + r10.yzx;
    r24i.x = bitcast<i32>(t569.x);
    r24i.y = bitcast<i32>(t569.y);
    r24.w = t569.z;
    // 840: ge r3.z, r24.x, r24.y
    r3i.z = select(i32(0i), i32(-1i), bitcast<f32>(r24i.x) >= bitcast<f32>(r24i.y));
    // 841: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 842: mov r25.xy, r24.yxyy
    let t570 = r24i.yx;
    r25i.x = t570.x;
    r25i.y = t570.y;
    // 843: mov r25.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t571 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r25.z = bitcast<f32>(t571.x);
    r25i.w = t571.y;
    // 844: add r26.xy, r24.xyxx, -r25.xyxx
    let t572 = vec2<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y)) + (-vec2<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y)));
    r26.x = t572.x;
    r26.y = t572.y;
    // 845: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t573 = vec2<f32>(1.0, -1.0);
    r26.z = t573.x;
    r26.w = t573.y;
    // 846: mad r25.xyzw, r3.z, r26.xyzw, r25.xyzw
    let t574 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t574.x);
    r25i.y = bitcast<i32>(t574.y);
    r25.z = t574.z;
    r25i.w = bitcast<i32>(t574.w);
    // 847: ge r3.z, r24.w, r25.x
    r3i.z = select(i32(0i), i32(-1i), r24.w >= bitcast<f32>(r25i.x));
    // 848: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 849: mov r24.xyz, r25.xywx
    let t575 = r25i.xyw;
    r24i.x = t575.x;
    r24i.y = t575.y;
    r24i.z = t575.z;
    // 850: mov r25.xyw, r24.wywx
    let t576 = vec3<i32>(bitcast<i32>(r24.w), r24i.y, r24i.x);
    r25i.x = t576.x;
    r25i.y = t576.y;
    r25i.w = t576.z;
    // 851: add r25.xyzw, -r24.xyzw, r25.xyzw
    let t577 = (-vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w)) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t577.x);
    r25i.y = bitcast<i32>(t577.y);
    r25.z = t577.z;
    r25i.w = bitcast<i32>(t577.w);
    // 852: mad r24.xyzw, r3.z, r25.xyzw, r24.xyzw
    let t578 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w);
    r24i.x = bitcast<i32>(t578.x);
    r24i.y = bitcast<i32>(t578.y);
    r24i.z = bitcast<i32>(t578.z);
    r24.w = t578.w;
    // 853: min r3.z, r24.y, r24.w
    let t579 = min(bitcast<f32>(r24i.y), r24.w);
    r3i.z = bitcast<i32>(t579);
    // 854: add r3.z, -r3.z, r24.x
    let t580 = (-bitcast<f32>(r3i.z)) + bitcast<f32>(r24i.x);
    r3i.z = bitcast<i32>(t580);
    // 855: add r6.w, -r24.y, r24.w
    let t581 = (-bitcast<f32>(r24i.y)) + r24.w;
    r6i.w = bitcast<i32>(t581);
    // 856: mad r7.w, r3.z, l(6.00000000e+00), l(1.00000001e-10)
    let t582 = bitcast<f32>(r3i.z) * 6.0 + 1.0e-10;
    r7i.w = bitcast<i32>(t582);
    // 857: div r6.w, r6.w, r7.w
    let t583 = bitcast<f32>(r6i.w) / bitcast<f32>(r7i.w);
    r6i.w = bitcast<i32>(t583);
    // 858: add r6.w, r6.w, r24.z
    let t584 = bitcast<f32>(r6i.w) + bitcast<f32>(r24i.z);
    r6i.w = bitcast<i32>(t584);
    // 859: add r7.w, r24.x, l(1.00000001e-10)
    let t585 = bitcast<f32>(r24i.x) + 1.0e-10;
    r7i.w = bitcast<i32>(t585);
    // 860: div r3.z, r3.z, r7.w
    let t586 = bitcast<f32>(r3i.z) / bitcast<f32>(r7i.w);
    r3i.z = bitcast<i32>(t586);
    // 861: ge r7.w, r17.y, r17.z
    r7i.w = select(i32(0i), i32(-1i), r17.y >= r17.z);
    // 862: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 863: add r8.y, -r17.z, r17.y
    let t587 = (-r17.z) + r17.y;
    r8i.y = bitcast<i32>(t587);
    // 864: mad r7.w, r7.w, r8.y, r17.z
    let t588 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.y) + r17.z;
    r7i.w = bitcast<i32>(t588);
    // 865: ge r8.y, r17.x, r7.w
    r8i.y = select(i32(0i), i32(-1i), r17.x >= bitcast<f32>(r7i.w));
    // 866: and r8.y, r8.y, l(1065353216)
    r8i.y = r8i.y & 1065353216i;
    // 867: add r10.x, -r7.w, r17.x
    r10.x = (-bitcast<f32>(r7i.w)) + r17.x;
    // 868: mad r7.w, r8.y, r10.x, r7.w
    let t589 = bitcast<f32>(r8i.y) * r10.x + bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t589);
    // 869: min r7.w, r24.x, r7.w
    let t590 = min(bitcast<f32>(r24i.x), bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t590);
    // 870: add r10.xyz, |r6.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t591 = abs(vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10.x = t591.x;
    r10.y = t591.y;
    r10.z = t591.z;
    // 871: frc r10.xyz, r10.xyzx
    let t592 = fract(r10.xyz);
    r10.x = t592.x;
    r10.y = t592.y;
    r10.z = t592.z;
    // 872: mad r10.xyz, r10.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t593 = r10.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10.x = t593.x;
    r10.y = t593.y;
    r10.z = t593.z;
    // 873: add_sat r10.xyz, |r10.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t594 = saturate(abs(r10.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r10.x = t594.x;
    r10.y = t594.y;
    r10.z = t594.z;
    // 874: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t595 = r10.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r10.x = t595.x;
    r10.y = t595.y;
    r10.z = t595.z;
    // 875: mad r10.xyz, r3.z, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t596 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r10.x = t596.x;
    r10.y = t596.y;
    r10.z = t596.z;
    // 876: mul r3.z, r17.w, l(5.00000000e-01)
    let t597 = r17.w * 0.5;
    r3i.z = bitcast<i32>(t597);
    // 877: max r3.z, r3.z, l(0.00000000e+00)
    let t598 = max(bitcast<f32>(r3i.z), 0.0);
    r3i.z = bitcast<i32>(t598);
    // 878: min r3.z, r3.z, l(5.00000000e-01)
    let t599 = min(bitcast<f32>(r3i.z), 0.5);
    r3i.z = bitcast<i32>(t599);
    // 879: mad_sat r6.w, r9.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t600 = saturate(r9.z * -0.5 + 1.0);
    r6i.w = bitcast<i32>(t600);
    // 880: add r3.y, r3.y, -r6.w
    let t601 = bitcast<f32>(r3i.y) + (-bitcast<f32>(r6i.w));
    r3i.y = bitcast<i32>(t601);
    // 881: mad_sat r3.y, r3.z, r3.y, r6.w
    let t602 = saturate(bitcast<f32>(r3i.z) * bitcast<f32>(r3i.y) + bitcast<f32>(r6i.w));
    r3i.y = bitcast<i32>(t602);
    // 882: mov_sat r17.w, r17.w
    r17.w = saturate(r17.w);
    // 883: mul r3.z, r14.x, r17.w
    let t603 = bitcast<f32>(r14i.x) * r17.w;
    r3i.z = bitcast<i32>(t603);
    // 884: max r3.y, r3.z, r3.y
    let t604 = max(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t604);
    // 885: mad r10.xyz, r7.w, r10.xyzx, -r18.yzwy
    let t605 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r10.xyz + (-r18.yzw);
    r10.x = t605.x;
    r10.y = t605.y;
    r10.z = t605.z;
    // 886: mad r10.xyz, r3.y, r10.xyzx, r18.yzwy
    let t606 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * r10.xyz + r18.yzw;
    r10.x = t606.x;
    r10.y = t606.y;
    r10.z = t606.z;
    // 887: mad r3.y, r12.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t607 = bitcast<f32>(r12i.w) * -0.5 + 1.0;
    r3i.y = bitcast<i32>(t607);
    // 888: add_sat r3.z, r11.w, l(2.00000003e-01)
    let t608 = saturate(bitcast<f32>(r11i.w) + 0.2);
    r3i.z = bitcast<i32>(t608);
    // 889: add r3.z, r3.y, r3.z
    let t609 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t609);
    // 890: mul r3.z, r3.z, l(-4.00000006e-01)
    let t610 = bitcast<f32>(r3i.z) * -0.4;
    r3i.z = bitcast<i32>(t610);
    // 891: add r3.y, r3.y, r3.y
    let t611 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t611);
    // 892: div r3.y, r3.z, r3.y
    let t612 = bitcast<f32>(r3i.z) / bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t612);
    // 893: add_sat r3.y, r3.y, l(4.00000006e-01)
    let t613 = saturate(bitcast<f32>(r3i.y) + 0.4);
    r3i.y = bitcast<i32>(t613);
    // 894: mul r3.y, r8.z, r3.y
    let t614 = bitcast<f32>(r8i.z) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t614);
    // 895: mul r3.y, r21.x, r3.y
    let t615 = bitcast<f32>(r21i.x) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t615);
    // 896: mul r3.y, r10.w, r3.y
    let t616 = bitcast<f32>(r10i.w) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t616);
    // 897: mul r3.y, r16.w, r3.y
    let t617 = bitcast<f32>(r16i.w) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t617);
    // 898: mul r3.z, r0.w, r3.y
    let t618 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.y);
    r3i.z = bitcast<i32>(t618);
    // 899: mad r9.xyz, r9.xywx, r20.z, r6.x
    let t619 = vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w)) * r20.zzz + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x));
    r9.x = t619.x;
    r9.y = t619.y;
    r9.z = t619.z;
    // 900: mad r6.xyw, r21.yzyw, r20.w, r6.y
    let t620 = vec3<f32>(r21.y, r21.z, bitcast<f32>(r21i.w)) * r20.www + vec3<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.y), bitcast<f32>(r6i.y));
    r6i.x = bitcast<i32>(t620.x);
    r6i.y = bitcast<i32>(t620.y);
    r6i.w = bitcast<i32>(t620.z);
    // 901: mul r6.xyw, r6.xyxw, r9.xyxz
    let t621 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) * r9.xyz;
    r6i.x = bitcast<i32>(t621.x);
    r6i.y = bitcast<i32>(t621.y);
    r6i.w = bitcast<i32>(t621.z);
    // 902: mad r9.xyz, r15.xyzx, r6.z, r5.w
    let t622 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r9.x = t622.x;
    r9.y = t622.y;
    r9.z = t622.z;
    // 903: mul r6.xyz, r6.xywx, r9.xyzx
    let t623 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) * r9.xyz;
    r6i.x = bitcast<i32>(t623.x);
    r6i.y = bitcast<i32>(t623.y);
    r6i.z = bitcast<i32>(t623.z);
    // 904: mul r6.xyz, r23.xyzx, r6.xyzx
    let t624 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t624.x);
    r6i.y = bitcast<i32>(t624.y);
    r6i.z = bitcast<i32>(t624.z);
    // 905: mad r6.xyz, r6.xyzx, r10.xyzx, r22.xyzx
    let t625 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * r10.xyz + r22.xyz;
    r6i.x = bitcast<i32>(t625.x);
    r6i.y = bitcast<i32>(t625.y);
    r6i.z = bitcast<i32>(t625.z);
    // 906: lt r5.w, l(5.00000000e-01), r3.z
    r5i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r3i.z));
    // 907: mad r0.w, r3.y, r0.w, l(-5.00000000e-01)
    let t626 = bitcast<f32>(r3i.y) * bitcast<f32>(r0i.w) + -0.5;
    r0i.w = bitcast<i32>(t626);
    // 908: mad r0.w, -r0.w, l(2.00000000e+00), l(1.00000000e+00)
    let t627 = (-bitcast<f32>(r0i.w)) * 2.0 + 1.0;
    r0i.w = bitcast<i32>(t627);
    // 909: add r9.xyz, -r19.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t628 = (-r19.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r9.x = t628.x;
    r9.y = t628.y;
    r9.z = t628.z;
    // 910: mad r9.xyz, -r0.w, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t629 = (-vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * r9.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r9.x = t629.x;
    r9.y = t629.y;
    r9.z = t629.z;
    // 911: add r0.w, r3.z, r3.z
    let t630 = bitcast<f32>(r3i.z) + bitcast<f32>(r3i.z);
    r0i.w = bitcast<i32>(t630);
    // 912: mul r10.xyz, r19.xyzx, r0.w
    let t631 = r19.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r10.x = t631.x;
    r10.y = t631.y;
    r10.z = t631.z;
    // 913: movc_sat r9.xyz, r5.w, r9.xyzx, r10.xyzx
    let t632 = saturate(select(r10.xyz, r9.xyz, (r5i.www != vec3<i32>(0i))));
    r9.x = t632.x;
    r9.y = t632.y;
    r9.z = t632.z;
    // 914: mad r6.xyz, r7.xyzx, r6.xyzx, r9.xyzx
    let t633 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + r9.xyz;
    r6i.x = bitcast<i32>(t633.x);
    r6i.y = bitcast<i32>(t633.y);
    r6i.z = bitcast<i32>(t633.z);
    // 915: add r6.xyz, r6.xyzx, r13.xyzx
    let t634 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r6i.x = bitcast<i32>(t634.x);
    r6i.y = bitcast<i32>(t634.y);
    r6i.z = bitcast<i32>(t634.z);
    // 916: min r0.w, r8.w, l(1.00000000e+00)
    let t635 = min(bitcast<f32>(r8i.w), 1.0);
    r0i.w = bitcast<i32>(t635);
    // 917: max r0.w, r0.w, l(9.80000019e-01)
    let t636 = max(bitcast<f32>(r0i.w), 0.98);
    r0i.w = bitcast<i32>(t636);
    // 918: max r6.xyz, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t637 = max(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r6i.x = bitcast<i32>(t637.x);
    r6i.y = bitcast<i32>(t637.y);
    r6i.z = bitcast<i32>(t637.z);
    // 919: min r6.xyz, r0.w, r6.xyzx
    let t638 = min(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t638.x);
    r6i.y = bitcast<i32>(t638.y);
    r6i.z = bitcast<i32>(t638.z);
    // 920: mad r5.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r11.xyzx
    let t639 = r5.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r11.xyz;
    r5.x = t639.x;
    r5.y = t639.y;
    r5.z = t639.z;
    // 921: dp3 r0.w, r5.xyzx, r5.xyzx
    let t640 = dot(r5.xyz, r5.xyz);
    r0i.w = bitcast<i32>(t640);
    // 922: max r0.w, r0.w, l(1.17549435e-38)
    let t641 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t641);
    // 923: rsq r0.w, r0.w
    let t642 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t642);
    // 924: mul r5.xyz, r0.w, r5.xyzx
    let t643 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz;
    r5.x = t643.x;
    r5.y = t643.y;
    r5.z = t643.z;
    // 925: dp3 r0.w, -r5.xyzx, r1.xyzx
    let t644 = dot((-r5.xyz), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t644);
    // 926: dp3 r3.y, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t645 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.y = bitcast<i32>(t645);
    // 927: add r5.xyz, r3.y, -cb0[7].xyzx
    let t646 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + (-ac_light_color().xyz);
    r5.x = t646.x;
    r5.y = t646.y;
    r5.z = t646.z;
    // 928: mad_sat r5.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t647 = saturate(r5.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r5.x = t647.x;
    r5.y = t647.y;
    r5.z = t647.z;
    // 929: mad r4.xyz, r4.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t648 = r4.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t648.x;
    r4.y = t648.y;
    r4.z = t648.z;
    // 930: dp3 r3.y, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t649 = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.y = bitcast<i32>(t649);
    // 931: add r7.xyz, -r4.xyzx, r3.y
    let t650 = (-r4.xyz) + vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y));
    r7i.x = bitcast<i32>(t650.x);
    r7i.y = bitcast<i32>(t650.y);
    r7i.z = bitcast<i32>(t650.z);
    // 932: add_sat r4.xyz, r4.xyzx, -r7.xyzx
    let t651 = saturate(r4.xyz + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))));
    r4.x = t651.x;
    r4.y = t651.y;
    r4.z = t651.z;
    // 933: dp3 r1.x, v9.xyzx, r1.xyzx
    let t652 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t652);
    // 934: add_sat r0.w, r0.w, l(2.50000000e-01)
    let t653 = saturate(bitcast<f32>(r0i.w) + 0.25);
    r0i.w = bitcast<i32>(t653);
    // 935: mul r0.w, r0.w, cb4[20].z
    let t654 = bitcast<f32>(r0i.w) * m.ext[20].z;
    r0i.w = bitcast<i32>(t654);
    // 936: mul r5.xyz, r5.xyzx, r0.w
    let t655 = r5.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r5.x = t655.x;
    r5.y = t655.y;
    r5.z = t655.z;
    // 937: mul r4.xyz, r4.xyzx, r5.xyzx
    let t656 = r4.xyz * r5.xyz;
    r4.x = t656.x;
    r4.y = t656.y;
    r4.z = t656.z;
    // 938: max r0.w, r13.w, r1.x
    let t657 = max(bitcast<f32>(r13i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t657);
    // 939: add r0.w, r0.w, l(5.00000000e-01)
    let t658 = bitcast<f32>(r0i.w) + 0.5;
    r0i.w = bitcast<i32>(t658);
    // 940: add_sat r0.w, -r0.w, l(1.00000000e+00)
    let t659 = saturate((-bitcast<f32>(r0i.w)) + 1.0);
    r0i.w = bitcast<i32>(t659);
    // 941: mul r0.w, r0.w, r8.x
    let t660 = bitcast<f32>(r0i.w) * bitcast<f32>(r8i.x);
    r0i.w = bitcast<i32>(t660);
    // 942: mad r1.xyz, r4.xyzx, r0.w, r6.xyzx
    let t661 = r4.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r1i.x = bitcast<i32>(t661.x);
    r1.y = t661.y;
    r1i.z = bitcast<i32>(t661.z);
    // 943: mul r4.x, cb4[17].w, l(1.00001001e+00)
    r4.x = m.ext[17].w * 1.00001;
    // 944: mad r0.w, cb4[17].z, l(8.00000012e-01), l(2.00000003e-01)
    let t662 = m.ext[17].z * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t662);
    // 945: add r5.xyz, -r2.xyzx, cb4[16].xyzx
    let t663 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + m.ext[16].xyz;
    r5.x = t663.x;
    r5.y = t663.y;
    r5.z = t663.z;
    // 946: mad r5.xyz, r0.w, r5.xyzx, r2.xyzx
    let t664 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r5.x = t664.x;
    r5.y = t664.y;
    r5.z = t664.z;
    // 947: max r5.xyz, r5.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t665 = max(r5.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r5.x = t665.x;
    r5.y = t665.y;
    r5.z = t665.z;
    // 948: min r5.xyz, r5.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t666 = min(r5.xyz, vec3<f32>(0.95, 0.95, 0.95));
    r5.x = t666.x;
    r5.y = t666.y;
    r5.z = t666.z;
    // 949: mul r0.w, cb4[24].z, cb4[24].y
    let t667 = m.color1.z * m.color1.y;
    r0i.w = bitcast<i32>(t667);
    // 950: mul r0.w, r0.w, cb4[24].w
    let t668 = bitcast<f32>(r0i.w) * m.color1.w;
    r0i.w = bitcast<i32>(t668);
    // 951: mul r3.y, r0.w, l(3.49999994e-01)
    let t669 = bitcast<f32>(r0i.w) * 0.35;
    r3i.y = bitcast<i32>(t669);
    // 952: mad r0.w, r0.w, l(3.90000010e+00), l(1.00000001e-01)
    let t670 = bitcast<f32>(r0i.w) * 3.9 + 0.1;
    r0i.w = bitcast<i32>(t670);
    // 953: mad r0.w, r12.x, r0.w, r3.y
    let t671 = r12.x * bitcast<f32>(r0i.w) + bitcast<f32>(r3i.y);
    r0i.w = bitcast<i32>(t671);
    // 954: add r0.w, r0.w, l(-3.49999994e-01)
    let t672 = bitcast<f32>(r0i.w) + -0.35;
    r0i.w = bitcast<i32>(t672);
    // 955: max r0.w, r0.w, l(0.00000000e+00)
    let t673 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t673);
    // 956: min r0.w, r0.w, l(8.99999976e-01)
    let t674 = min(bitcast<f32>(r0i.w), 0.9);
    r0i.w = bitcast<i32>(t674);
    // 957: min r0.w, r0.w, cb4[20].w
    let t675 = min(bitcast<f32>(r0i.w), m.ext[20].w);
    r0i.w = bitcast<i32>(t675);
    // 958: add r5.xyz, -r1.xyzx, r5.xyzx
    let t676 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + r5.xyz;
    r5.x = t676.x;
    r5.y = t676.y;
    r5.z = t676.z;
    // 959: mad r1.xyz, r0.w, r5.xyzx, r1.xyzx
    let t677 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t677.x);
    r1.y = t677.y;
    r1i.z = bitcast<i32>(t677.z);
    // 960: add r5.xyz, -r1.xyzx, r2.xyzx
    let t678 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r5.x = t678.x;
    r5.y = t678.y;
    r5.z = t678.z;
    // 961: mad r1.xyz, cb4[21].x, r5.xyzx, r1.xyzx
    let t679 = m.ext[21].xxx * r5.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t679.x);
    r1.y = t679.y;
    r1i.z = bitcast<i32>(t679.z);
    // 962: mad r0.w, cb4[21].y, r14.w, r12.z
    let t680 = m.ext[21].y * bitcast<f32>(r14i.w) + r12.z;
    r0i.w = bitcast<i32>(t680);
    // 963: mad r3.yz, cb0[19].x, cb4[21].zzwz, v5.xxyx
    let t681 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).xx * m.ext[21].zw + v5.xy;
    r3i.y = bitcast<i32>(t681.x);
    r3i.z = bitcast<i32>(t681.y);
    // 964: sample_indexable(texture2d) r3.y, r3.yzyy, t13.yxzw, s14
    let t682 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec4<f32>(1.0)).x;
    r3i.y = bitcast<i32>(t682);
    // 965: min r0.w, r0.w, r3.y
    let t683 = min(bitcast<f32>(r0i.w), bitcast<f32>(r3i.y));
    r0i.w = bitcast<i32>(t683);
    // 966: dp3 r3.y, r2.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t684 = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r3i.y = bitcast<i32>(t684);
    // 967: mad r3.y, r3.y, l(-6.00000000e+00), l(1.00000000e+01)
    let t685 = bitcast<f32>(r3i.y) * -6.0 + 10.0;
    r3i.y = bitcast<i32>(t685);
    // 968: mad r3.y, cb4[22].x, r3.y, l(1.00000000e+00)
    let t686 = m.ext[22].x * bitcast<f32>(r3i.y) + 1.0;
    r3i.y = bitcast<i32>(t686);
    // 969: max r3.y, r3.y, l(1.00000000e+00)
    let t687 = max(bitcast<f32>(r3i.y), 1.0);
    r3i.y = bitcast<i32>(t687);
    // 970: min r3.y, r3.y, l(9.90000000e+01)
    let t688 = min(bitcast<f32>(r3i.y), 99.0);
    r3i.y = bitcast<i32>(t688);
    // 971: mul r2.xyz, r2.xyzx, r3.y
    let t689 = vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y));
    r2.x = t689.x;
    r2i.y = bitcast<i32>(t689.y);
    r2.z = t689.z;
    // 972: mul_sat r3.y, cb4[22].x, l(9.99824047e+00)
    let t690 = saturate(m.ext[22].x * 9.99824);
    r3i.y = bitcast<i32>(t690);
    // 973: mul r3.z, r3.y, l(7.73993805e-02)
    let t691 = bitcast<f32>(r3i.y) * 0.07739938;
    r3i.z = bitcast<i32>(t691);
    // 974: add r4.y, r3.y, l(5.49999997e-02)
    r4.y = bitcast<f32>(r3i.y) + 0.055;
    // 975: mul r4.y, r4.y, l(9.47867334e-01)
    r4.y = r4.y * 0.94786733;
    // 976: log r4.y, r4.y
    r4.y = log2(r4.y);
    // 977: mul r4.y, r4.y, l(2.40000010e+00)
    r4.y = r4.y * 2.4;
    // 978: exp r4.y, r4.y
    r4.y = exp2(r4.y);
    // 979: ge r3.y, l(4.04499993e-02), r3.y
    r3i.y = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r3i.y));
    // 980: movc r3.y, r3.y, r3.z, r4.y
    r3i.y = select(bitcast<i32>(r4.y), r3i.z, (r3i.y != i32(0i)));
    // 981: mul r3.y, r0.w, r3.y
    let t692 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t692);
    // 982: mad r2.xyz, r0.w, r2.xyzx, -r1.xyzx
    let t693 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) + (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r2.x = t693.x;
    r2i.y = bitcast<i32>(t693.y);
    r2.z = t693.z;
    // 983: mad o0.xyz, r3.y, r2.xyzx, r1.xyzx
    let t694 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    o0.x = t694.x;
    o0.y = t694.y;
    o0.z = t694.z;
    // 984: mul r0.xw, r0.xxxy, cb0[22].xxxy
    let t695 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t695.x);
    r0i.w = bitcast<i32>(t695.y);
    // 985: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 986: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t696 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t696);
    // 987: movc r0.y, r1.x, r0.y, r0.w
    r0i.y = select(r0i.w, r0i.y, (r1i.x != i32(0i)));
    // 988: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t697 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t697.x);
    r0i.y = bitcast<i32>(t697.y);
    // 989: ge r0.w, r0.x, -r0.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 990: frc r0.x, |r0.x|
    let t698 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t698);
    // 991: movc r0.x, r0.w, r0.x, -r0.x
    let t699 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.w != i32(0i)));
    r0i.x = bitcast<i32>(t699);
    // 992: ge r0.w, r0.y, -r0.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 993: frc r0.y, |r0.y|
    let t700 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t700);
    // 994: movc r0.y, r0.w, r0.y, -r0.y
    let t701 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.w != i32(0i)));
    r0i.y = bitcast<i32>(t701);
    // 995: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t702 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t702.x);
    r0i.y = bitcast<i32>(t702.y);
    // 996: ftoi r0.xy, r0.xyxx
    let t703 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t703.x;
    r0i.y = t703.y;
    // 997: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 998: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 999: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t704 = 0.0625 * ac_acs_alpha_glow_t_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t704);
    // 1000: mov_sat r4.x, r4.x
    r4.x = saturate(r4.x);
    // 1001: ge r0.y, r4.x, r0.x
    r0i.y = select(i32(0i), i32(-1i), r4.x >= bitcast<f32>(r0i.x));
    // 1002: max r0.w, r1.w, r3.x
    let t705 = max(r1.w, r3.x);
    r0i.w = bitcast<i32>(t705);
    // 1003: max r0.z, r0.z, r0.w
    r0.z = max(r0.z, bitcast<f32>(r0i.w));
    // 1004: max r0.z, r4.w, r0.z
    r0.z = max(r4.w, r0.z);
    // 1005: mad r0.z, -r2.w, r3.w, r0.z
    r0.z = (-bitcast<f32>(r2i.w)) * bitcast<f32>(r3i.w) + r0.z;
    // 1006: mad r0.z, cb4[18].y, r0.z, r4.w
    r0.z = m.ext[18].y * r0.z + r4.w;
    // 1007: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t706 = saturate(r0.z * 1.00001);
    r0i.w = bitcast<i32>(t706);
    // 1008: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1009: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t707 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t707.x;
    r0i.y = t707.y;
    // 1010: add r0.x, -r0.z, r0.x
    let t708 = (-r0.z) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t708);
    // 1011: mad r0.x, cb4[22].y, r0.x, r0.z
    let t709 = m.ext[22].y * bitcast<f32>(r0i.x) + r0.z;
    r0i.x = bitcast<i32>(t709);
    // 1012: min r0.x, r0.x, r0.z
    let t710 = min(bitcast<f32>(r0i.x), r0.z);
    r0i.x = bitcast<i32>(t710);
    // 1013: mul r0.x, r0.x, cb4[18].w
    let t711 = bitcast<f32>(r0i.x) * m.ext[18].w;
    r0i.x = bitcast<i32>(t711);
    // 1014: min r0.x, r0.x, r0.y
    let t712 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t712);
    // 1015: max r0.y, cb4[19].y, l(1.09999999e-02)
    let t713 = max(m.ext[19].y, 0.011);
    r0i.y = bitcast<i32>(t713);
    // 1016: min r0.y, r0.y, l(1.00000000e+00)
    let t714 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t714);
    // 1017: add r0.z, r0.x, l(-8.99999961e-03)
    r0.z = bitcast<f32>(r0i.x) + -0.009;
    // 1018: round_pi r0.z, r0.z
    r0.z = ceil(r0.z);
    // 1019: min r0.x, r0.z, r0.x
    let t715 = min(r0.z, bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t715);
    // 1020: add r0.y, -r0.y, r0.x
    let t716 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t716);
    // 1021: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 1022: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 1023: mov o0.w, r0.x
    let t717 = bitcast<f32>(r0i.x);
    o0.w = t717;
    // 1024: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs_alpha_glow_t(i, front, ac_main_shadow(i));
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
const ac_acs_alpha_glow_t_line_icb = array<vec4<f32>, 16>(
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
fn ac_acs_alpha_glow_t_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t105 = vec4<f32>(0.0).xyzw;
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
    let t228 = 0.0625 * ac_acs_alpha_glow_t_line_icb[r0i.y + 0].x;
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
const ac_acs_alpha_glow_t_cut_icb = array<vec4<f32>, 16>(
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
fn ac_acs_alpha_glow_t_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t61 = 0.0625 * ac_acs_alpha_glow_t_cut_icb[r0i.z + 0].x;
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
    _ = ac_acs_alpha_glow_t_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_alpha_glow_t_line(i, false, ac_main_shadow(i));
}
