// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/acs_alpha, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_acs_alpha_glow_icb = array<vec4<f32>, 19>(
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
fn ac_acs_alpha_glow(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r8.w = t196.y;
    // 361: sample_indexable(texture2d) r12.xyz, r8.xwxx, t11.xyzw, s13
    let t197 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r8i.x), r8.w), vec4<f32>(0.0)).xyz;
    r12.x = t197.x;
    r12.y = t197.y;
    r12.z = t197.z;
    // 362: max r8.xw, cb4[19].zzzy, l(1.00000005e-03, 0.00000000e+00, 0.00000000e+00, 1.09999999e-02)
    let t198 = max(m.ext[19].zy, vec2<f32>(0.001, 0.011));
    r8i.x = bitcast<i32>(t198.x);
    r8.w = t198.y;
    // 363: min r8.xw, r8.xxxw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t199 = min(vec2<f32>(bitcast<f32>(r8i.x), r8.w), vec2<f32>(1.0, 1.0));
    r8i.x = bitcast<i32>(t199.x);
    r8.w = t199.y;
    // 364: mul r7.w, r8.x, r12.y
    let t200 = bitcast<f32>(r8i.x) * r12.y;
    r7i.w = bitcast<i32>(t200);
    // 365: mul r9.w, r7.w, cb4[4].z
    r9.w = bitcast<f32>(r7i.w) * m.ext[4].z;
    // 366: mov_sat r9.w, r9.w
    r9.w = saturate(r9.w);
    // 367: add r9.w, -r9.w, l(1.00000000e+00)
    r9.w = (-r9.w) + 1.0;
    // 368: mul r6.w, r6.w, r9.w
    let t201 = bitcast<f32>(r6i.w) * r9.w;
    r6i.w = bitcast<i32>(t201);
    // 369: mul r6.w, r6.w, l(9.52381015e-01)
    let t202 = bitcast<f32>(r6i.w) * 0.952381;
    r6i.w = bitcast<i32>(t202);
    // 370: sample_c_lz_indexable(texture2d) r10.w, v4.xyxx, t14.x, s0, v4.z
    r10.w = ac_shadow;
    // 371: add r11.w, -cb3[27].x, l(1.00000000e+00)
    let t203 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r11i.w = bitcast<i32>(t203);
    // 372: mad r10.w, r10.w, cb3[27].x, r11.w
    r10.w = r10.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r11i.w);
    // 373: ge r11.w, l(0.00000000e+00), v4.z
    r11i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 374: ge r12.w, v4.z, l(1.00000000e+00)
    r12i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 375: or r11.w, r11.w, r12.w
    r11i.w = r11i.w | r12i.w;
    // 376: movc r10.w, r11.w, l(1.00000000e+00), r10.w
    r10.w = select(r10.w, 1.0, (r11i.w != i32(0i)));
    // 377: mul r10.w, r10.w, cb2[11].z
    r10.w = r10.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 378: sample_indexable(texture2d) r6.w, r6.w, t12.xzwy, s12
    let t204 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), 0.0).y;
    r6i.w = bitcast<i32>(t204);
    // 379: div r0.xy, r0.xyxx, v1.w
    let t205 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t205.x);
    r0i.y = bitcast<i32>(t205.y);
    // 380: min r11.w, cb0[11].x, cb2[11].y
    let t206 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r11i.w = bitcast<i32>(t206);
    // 381: ftoi r11.w, r11.w
    r11i.w = i32(bitcast<f32>(r11i.w));
    // 382: add r13.xyz, v2.xyzx, -cb0[20].xyzx
    let t207 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r13i.x = bitcast<i32>(t207.x);
    r13i.y = bitcast<i32>(t207.y);
    r13i.z = bitcast<i32>(t207.z);
    // 383: dp3 r12.w, r13.xyzx, r13.xyzx
    let t208 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r12i.w = bitcast<i32>(t208);
    // 384: mad_sat r12.w, r12.w, cb3[31].x, cb3[31].y
    let t209 = saturate(bitcast<f32>(r12i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r12i.w = bitcast<i32>(t209);
    // 385: mov r13.xyzw, l(0, 0, 0, 0)
    r13i = vec4<i32>(0i, 0i, 0i, 0i);
    // 386: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 387: uge r14.x, r13.w, r11.w
        r14i.x = select(i32(0i), i32(-1i), bitcast<u32>(r13i.w) >= bitcast<u32>(r11i.w));
        // 388: breakp_nz r14.x
        if (r14i.x != 0i) { break; }
        // 389: ushr r14.x, r13.w, l(2)
        r14i.x = bitcast<i32>(bitcast<u32>(r13i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 390: and r14.y, r13.w, l(3)
        r14i.y = r13i.w & 3i;
        // 391: dp4 r14.x, cb2[r14.x + 12].xyzw, icb[r14.y + 0].xyzw
        let t210 = dot(ac_per_draw(r14i.x + 12).xyzw, ac_acs_alpha_glow_icb[r14i.y + 0].xyzw);
        r14i.x = bitcast<i32>(t210);
        // 392: ftoi r14.x, r14.x
        r14i.x = i32(bitcast<f32>(r14i.x));
        // 393: mad r14.yzw, -v2.xxyz, cb1[r14.x + 0].w, cb1[r14.x + 0].xxyz
        let t211 = (-v2.xyz) * ac_add_light(i, r14i.x, 0).www + ac_add_light(i, r14i.x, 0).xyz;
        r14i.y = bitcast<i32>(t211.x);
        r14i.z = bitcast<i32>(t211.y);
        r14i.w = bitcast<i32>(t211.z);
        // 394: dp3 r15.x, r14.yzwy, r14.yzwy
        let t212 = dot(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
        r15i.x = bitcast<i32>(t212);
        // 395: max r15.x, r15.x, l(6.10351563e-05)
        let t213 = max(bitcast<f32>(r15i.x), 6.1035156e-5);
        r15i.x = bitcast<i32>(t213);
        // 396: rsq r15.y, r15.x
        let t214 = inverseSqrt(bitcast<f32>(r15i.x));
        r15i.y = bitcast<i32>(t214);
        // 397: mul r14.yzw, r14.yyzw, r15.y
        let t215 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y), bitcast<f32>(r15i.y));
        r14i.y = bitcast<i32>(t215.x);
        r14i.z = bitcast<i32>(t215.y);
        r14i.w = bitcast<i32>(t215.z);
        // 398: rcp r15.y, r15.x
        let t216 = 1.0 / bitcast<f32>(r15i.x);
        r15i.y = bitcast<i32>(t216);
        // 399: mul r15.x, r15.x, cb1[r14.x + 512].x
        let t217 = bitcast<f32>(r15i.x) * ac_add_light(i, r14i.x, 512).x;
        r15i.x = bitcast<i32>(t217);
        // 400: mad r15.x, -r15.x, r15.x, l(1.00000000e+00)
        let t218 = (-bitcast<f32>(r15i.x)) * bitcast<f32>(r15i.x) + 1.0;
        r15i.x = bitcast<i32>(t218);
        // 401: max r15.x, r15.x, l(0.00000000e+00)
        let t219 = max(bitcast<f32>(r15i.x), 0.0);
        r15i.x = bitcast<i32>(t219);
        // 402: mul r15.x, r15.x, r15.x
        let t220 = bitcast<f32>(r15i.x) * bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t220);
        // 403: mul r15.x, r15.x, r15.y
        let t221 = bitcast<f32>(r15i.x) * bitcast<f32>(r15i.y);
        r15i.x = bitcast<i32>(t221);
        // 404: dp3 r15.y, cb1[r14.x + 768].xyzx, r14.yzwy
        let t222 = dot(ac_add_light(i, r14i.x, 768).xyz, vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
        r15i.y = bitcast<i32>(t222);
        // 405: mad_sat r15.y, r15.y, cb1[r14.x + 512].z, cb1[r14.x + 512].w
        let t223 = saturate(bitcast<f32>(r15i.y) * ac_add_light(i, r14i.x, 512).z + ac_add_light(i, r14i.x, 512).w);
        r15i.y = bitcast<i32>(t223);
        // 406: mul r15.y, r15.y, r15.y
        let t224 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.y);
        r15i.y = bitcast<i32>(t224);
        // 407: mul r15.x, r15.y, r15.x
        let t225 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t225);
        // 408: ftoi r15.y, cb3[r14.x + 33].w
        r15i.y = i32(ac_add_shadow(r14i.x, 33).w);
        // 409: ige r15.z, r15.y, l(0)
        r15i.z = select(i32(0i), i32(-1i), r15i.y >= 0i);
        // 410: if_nz r15.z
        if (r15i.z != 0i) {
            // 411: ne r15.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.x + 33].z
            r15i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r14i.x, 33).z);
            // 412: if_nz r15.z
            if (r15i.z != 0i) {
                // 413: ge r16.xyz, |r14.wwzw|, |r14.yzyy|
                let t226 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.z))) >= abs(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))));
                r16i.x = t226.x;
                r16i.y = t226.y;
                r16i.z = t226.z;
                // 414: and r15.z, r16.y, r16.x
                r15i.z = r16i.y & r16i.x;
                // 415: lt r16.xyw, -r14.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t227 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t227.x;
                r16i.y = t227.y;
                r16i.w = t227.z;
                // 416: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t228 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t228.x;
                r16i.y = t228.y;
                // 417: and r15.w, r16.w, l(1065353216)
                r15i.w = r16i.w & 1065353216i;
                // 418: movc r15.w, r16.z, r16.y, r15.w
                r15i.w = select(r15i.w, r16i.y, (r16i.z != i32(0i)));
                // 419: movc r15.z, r15.z, r16.x, r15.w
                r15i.z = select(r15i.w, r16i.x, (r15i.z != i32(0i)));
                // 420: round_z r15.w, cb3[r14.x + 33].w
                let t229 = trunc(ac_add_shadow(r14i.x, 33).w);
                r15i.w = bitcast<i32>(t229);
                // 421: add r15.z, r15.z, r15.w
                let t230 = bitcast<f32>(r15i.z) + bitcast<f32>(r15i.w);
                r15i.z = bitcast<i32>(t230);
                // 422: ftoi r15.y, r15.z
                r15i.y = i32(bitcast<f32>(r15i.z));
                // 423: endif
            }
            // 424: ishl r15.y, r15.y, l(2)
            r15i.y = r15i.y << (bitcast<u32>(2i) & u32(31u));
            // 425: mul r16.xyzw, v2.y, cb3[r15.y + 290].xyzw
            let t231 = v2.yyyy * ac_add_shadow(r15i.y, 290).xyzw;
            r16i.x = bitcast<i32>(t231.x);
            r16i.y = bitcast<i32>(t231.y);
            r16i.z = bitcast<i32>(t231.z);
            r16i.w = bitcast<i32>(t231.w);
            // 426: mad r16.xyzw, cb3[r15.y + 289].xyzw, v2.x, r16.xyzw
            let t232 = ac_add_shadow(r15i.y, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t232.x);
            r16i.y = bitcast<i32>(t232.y);
            r16i.z = bitcast<i32>(t232.z);
            r16i.w = bitcast<i32>(t232.w);
            // 427: mad r16.xyzw, cb3[r15.y + 291].xyzw, v2.z, r16.xyzw
            let t233 = ac_add_shadow(r15i.y, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t233.x);
            r16i.y = bitcast<i32>(t233.y);
            r16i.z = bitcast<i32>(t233.z);
            r16i.w = bitcast<i32>(t233.w);
            // 428: add r16.xyzw, r16.xyzw, cb3[r15.y + 292].xyzw
            let t234 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + ac_add_shadow(r15i.y, 292).xyzw;
            r16i.x = bitcast<i32>(t234.x);
            r16i.y = bitcast<i32>(t234.y);
            r16i.z = bitcast<i32>(t234.z);
            r16i.w = bitcast<i32>(t234.w);
            // 429: div r15.yzw, r16.xxyz, r16.w
            let t235 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r15i.y = bitcast<i32>(t235.x);
            r15i.z = bitcast<i32>(t235.y);
            r15i.w = bitcast<i32>(t235.z);
            // 430: sample_c_lz_indexable(texture2d) r15.y, r15.yzyy, t15.x, s0, r15.w
            let t236 = 1.0;
            r15i.y = bitcast<i32>(t236);
            // 431: add r15.z, l(1.00000000e+00), -cb3[r14.x + 33].x
            let t237 = 1.0 + (-ac_add_shadow(r14i.x, 33).x);
            r15i.z = bitcast<i32>(t237);
            // 432: mad r15.y, r15.y, cb3[r14.x + 33].x, r15.z
            let t238 = bitcast<f32>(r15i.y) * ac_add_shadow(r14i.x, 33).x + bitcast<f32>(r15i.z);
            r15i.y = bitcast<i32>(t238);
            // 433: ge r15.z, l(0.00000000e+00), r15.w
            r15i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r15i.w));
            // 434: ge r15.w, r15.w, l(1.00000000e+00)
            r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.w) >= 1.0);
            // 435: or r15.z, r15.w, r15.z
            r15i.z = r15i.w | r15i.z;
            // 436: movc r15.y, r15.z, l(1.00000000e+00), r15.y
            r15i.y = select(r15i.y, bitcast<i32>(1.0), (r15i.z != i32(0i)));
            // 437: else
        } else {
            // 438: mov r15.y, l(1.00000000e+00)
            r15i.y = bitcast<i32>(1.0);
            // 439: endif
        }
        // 440: add r15.z, -r15.y, l(1.00000000e+00)
        let t239 = (-bitcast<f32>(r15i.y)) + 1.0;
        r15i.z = bitcast<i32>(t239);
        // 441: mad r15.y, r12.w, r15.z, r15.y
        let t240 = bitcast<f32>(r12i.w) * bitcast<f32>(r15i.z) + bitcast<f32>(r15i.y);
        r15i.y = bitcast<i32>(t240);
        // 442: and r15.z, cb2[10].x, cb1[r14.x + 1280].x
        r15i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r14i.x, 1280).x);
        // 443: mul r15.x, r15.y, r15.x
        let t241 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t241);
        // 444: mul r15.xyw, r15.x, cb1[r14.x + 256].xyxz
        let t242 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)) * ac_add_light(i, r14i.x, 256).xyz;
        r15i.x = bitcast<i32>(t242.x);
        r15i.y = bitcast<i32>(t242.y);
        r15i.w = bitcast<i32>(t242.z);
        // 445: dp3_sat r14.x, r5.xyzx, r14.yzwy
        let t243 = saturate(dot(r5.xyz, vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w))));
        r14i.x = bitcast<i32>(t243);
        // 446: mad r14.xyz, r15.xywx, r14.x, r13.xyzx
        let t244 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r14i.x = bitcast<i32>(t244.x);
        r14i.y = bitcast<i32>(t244.y);
        r14i.z = bitcast<i32>(t244.z);
        // 447: movc r13.xyz, r15.z, r14.xyzx, r13.xyzx
        let t245 = select(r13i.xyz, r14i.xyz, (r15i.zzz != vec3<i32>(0i)));
        r13i.x = t245.x;
        r13i.y = t245.y;
        r13i.z = t245.z;
        // 448: iadd r13.w, r13.w, l(1)
        r13i.w = r13i.w + 1i;
        // 449: endloop
    }
    // 450: mov r14.xyz, l(0, 0, 0, 0)
    let t246 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t246.x;
    r14i.y = t246.y;
    r14i.z = t246.z;
    // 451: mov r13.w, l(0)
    r13i.w = 0i;
    // 452: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 453: uge r14.w, r13.w, r11.w
        r14i.w = select(i32(0i), i32(-1i), bitcast<u32>(r13i.w) >= bitcast<u32>(r11i.w));
        // 454: breakp_nz r14.w
        if (r14i.w != 0i) { break; }
        // 455: ushr r14.w, r13.w, l(2)
        r14i.w = bitcast<i32>(bitcast<u32>(r13i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 456: and r15.x, r13.w, l(3)
        r15i.x = r13i.w & 3i;
        // 457: dp4 r14.w, cb2[r14.w + 12].xyzw, icb[r15.x + 0].xyzw
        let t247 = dot(ac_per_draw(r14i.w + 12).xyzw, ac_acs_alpha_glow_icb[r15i.x + 0].xyzw);
        r14i.w = bitcast<i32>(t247);
        // 458: ftoi r14.w, r14.w
        r14i.w = i32(bitcast<f32>(r14i.w));
        // 459: mad r15.xyz, -v2.xyzx, cb1[r14.w + 0].w, cb1[r14.w + 0].xyzx
        let t248 = (-v2.xyz) * ac_add_light(i, r14i.w, 0).www + ac_add_light(i, r14i.w, 0).xyz;
        r15i.x = bitcast<i32>(t248.x);
        r15i.y = bitcast<i32>(t248.y);
        r15i.z = bitcast<i32>(t248.z);
        // 460: dp3 r15.w, r15.xyzx, r15.xyzx
        let t249 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r15i.w = bitcast<i32>(t249);
        // 461: max r15.w, r15.w, l(6.10351563e-05)
        let t250 = max(bitcast<f32>(r15i.w), 6.1035156e-5);
        r15i.w = bitcast<i32>(t250);
        // 462: rsq r16.x, r15.w
        let t251 = inverseSqrt(bitcast<f32>(r15i.w));
        r16i.x = bitcast<i32>(t251);
        // 463: mul r15.xyz, r15.xyzx, r16.x
        let t252 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x));
        r15i.x = bitcast<i32>(t252.x);
        r15i.y = bitcast<i32>(t252.y);
        r15i.z = bitcast<i32>(t252.z);
        // 464: rcp r16.x, r15.w
        let t253 = 1.0 / bitcast<f32>(r15i.w);
        r16i.x = bitcast<i32>(t253);
        // 465: mul r15.w, r15.w, cb1[r14.w + 512].x
        let t254 = bitcast<f32>(r15i.w) * ac_add_light(i, r14i.w, 512).x;
        r15i.w = bitcast<i32>(t254);
        // 466: mad r15.w, -r15.w, r15.w, l(1.00000000e+00)
        let t255 = (-bitcast<f32>(r15i.w)) * bitcast<f32>(r15i.w) + 1.0;
        r15i.w = bitcast<i32>(t255);
        // 467: max r15.w, r15.w, l(0.00000000e+00)
        let t256 = max(bitcast<f32>(r15i.w), 0.0);
        r15i.w = bitcast<i32>(t256);
        // 468: mul r15.w, r15.w, r15.w
        let t257 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t257);
        // 469: mul r15.w, r15.w, r16.x
        let t258 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t258);
        // 470: dp3 r16.x, cb1[r14.w + 768].xyzx, r15.xyzx
        let t259 = dot(ac_add_light(i, r14i.w, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r16i.x = bitcast<i32>(t259);
        // 471: mad_sat r16.x, r16.x, cb1[r14.w + 512].z, cb1[r14.w + 512].w
        let t260 = saturate(bitcast<f32>(r16i.x) * ac_add_light(i, r14i.w, 512).z + ac_add_light(i, r14i.w, 512).w);
        r16i.x = bitcast<i32>(t260);
        // 472: mul r16.x, r16.x, r16.x
        let t261 = bitcast<f32>(r16i.x) * bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t261);
        // 473: mul r15.w, r15.w, r16.x
        let t262 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t262);
        // 474: ftoi r16.x, cb3[r14.w + 33].w
        r16i.x = i32(ac_add_shadow(r14i.w, 33).w);
        // 475: ige r16.y, r16.x, l(0)
        r16i.y = select(i32(0i), i32(-1i), r16i.x >= 0i);
        // 476: if_nz r16.y
        if (r16i.y != 0i) {
            // 477: ne r16.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.w + 33].z
            r16i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r14i.w, 33).z);
            // 478: if_nz r16.y
            if (r16i.y != 0i) {
                // 479: ge r16.yzw, |r15.zzzy|, |r15.xxyx|
                let t263 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.y = t263.x;
                r16i.z = t263.y;
                r16i.w = t263.z;
                // 480: and r16.y, r16.z, r16.y
                r16i.y = r16i.z & r16i.y;
                // 481: lt r17.xyz, -r15.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t264 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t264.x;
                r17i.y = t264.y;
                r17i.z = t264.z;
                // 482: movc r17.xy, r17.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t265 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r17i.x = t265.x;
                r17i.y = t265.y;
                // 483: and r16.z, r17.z, l(1065353216)
                r16i.z = r17i.z & 1065353216i;
                // 484: movc r16.z, r16.w, r17.y, r16.z
                r16i.z = select(r16i.z, r17i.y, (r16i.w != i32(0i)));
                // 485: movc r16.y, r16.y, r17.x, r16.z
                r16i.y = select(r16i.z, r17i.x, (r16i.y != i32(0i)));
                // 486: round_z r16.z, cb3[r14.w + 33].w
                let t266 = trunc(ac_add_shadow(r14i.w, 33).w);
                r16i.z = bitcast<i32>(t266);
                // 487: add r16.y, r16.y, r16.z
                let t267 = bitcast<f32>(r16i.y) + bitcast<f32>(r16i.z);
                r16i.y = bitcast<i32>(t267);
                // 488: ftoi r16.x, r16.y
                r16i.x = i32(bitcast<f32>(r16i.y));
                // 489: endif
            }
            // 490: ishl r16.x, r16.x, l(2)
            r16i.x = r16i.x << (bitcast<u32>(2i) & u32(31u));
            // 491: mul r17.xyzw, v2.y, cb3[r16.x + 290].xyzw
            let t268 = v2.yyyy * ac_add_shadow(r16i.x, 290).xyzw;
            r17i.x = bitcast<i32>(t268.x);
            r17i.y = bitcast<i32>(t268.y);
            r17i.z = bitcast<i32>(t268.z);
            r17i.w = bitcast<i32>(t268.w);
            // 492: mad r17.xyzw, cb3[r16.x + 289].xyzw, v2.x, r17.xyzw
            let t269 = ac_add_shadow(r16i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t269.x);
            r17i.y = bitcast<i32>(t269.y);
            r17i.z = bitcast<i32>(t269.z);
            r17i.w = bitcast<i32>(t269.w);
            // 493: mad r17.xyzw, cb3[r16.x + 291].xyzw, v2.z, r17.xyzw
            let t270 = ac_add_shadow(r16i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t270.x);
            r17i.y = bitcast<i32>(t270.y);
            r17i.z = bitcast<i32>(t270.z);
            r17i.w = bitcast<i32>(t270.w);
            // 494: add r16.xyzw, r17.xyzw, cb3[r16.x + 292].xyzw
            let t271 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + ac_add_shadow(r16i.x, 292).xyzw;
            r16i.x = bitcast<i32>(t271.x);
            r16i.y = bitcast<i32>(t271.y);
            r16i.z = bitcast<i32>(t271.z);
            r16i.w = bitcast<i32>(t271.w);
            // 495: div r16.xyz, r16.xyzx, r16.w
            let t272 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t272.x);
            r16i.y = bitcast<i32>(t272.y);
            r16i.z = bitcast<i32>(t272.z);
            // 496: sample_c_lz_indexable(texture2d) r16.x, r16.xyxx, t15.x, s0, r16.z
            let t273 = 1.0;
            r16i.x = bitcast<i32>(t273);
            // 497: add r16.y, l(1.00000000e+00), -cb3[r14.w + 33].x
            let t274 = 1.0 + (-ac_add_shadow(r14i.w, 33).x);
            r16i.y = bitcast<i32>(t274);
            // 498: mad r16.x, r16.x, cb3[r14.w + 33].x, r16.y
            let t275 = bitcast<f32>(r16i.x) * ac_add_shadow(r14i.w, 33).x + bitcast<f32>(r16i.y);
            r16i.x = bitcast<i32>(t275);
            // 499: ge r16.y, l(0.00000000e+00), r16.z
            r16i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 500: ge r16.z, r16.z, l(1.00000000e+00)
            r16i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 501: or r16.y, r16.z, r16.y
            r16i.y = r16i.z | r16i.y;
            // 502: movc r16.x, r16.y, l(1.00000000e+00), r16.x
            r16i.x = select(r16i.x, bitcast<i32>(1.0), (r16i.y != i32(0i)));
            // 503: else
        } else {
            // 504: mov r16.x, l(1.00000000e+00)
            r16i.x = bitcast<i32>(1.0);
            // 505: endif
        }
        // 506: add r16.y, -r16.x, l(1.00000000e+00)
        let t276 = (-bitcast<f32>(r16i.x)) + 1.0;
        r16i.y = bitcast<i32>(t276);
        // 507: mad r16.x, r12.w, r16.y, r16.x
        let t277 = bitcast<f32>(r12i.w) * bitcast<f32>(r16i.y) + bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t277);
        // 508: and r16.y, cb2[10].x, cb1[r14.w + 1280].x
        r16i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r14i.w, 1280).x);
        // 509: mul r15.w, r15.w, r16.x
        let t278 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t278);
        // 510: mul r16.xzw, r15.w, cb1[r14.w + 256].xxyz
        let t279 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * ac_add_light(i, r14i.w, 256).xyz;
        r16i.x = bitcast<i32>(t279.x);
        r16i.z = bitcast<i32>(t279.y);
        r16i.w = bitcast<i32>(t279.z);
        // 511: dp3 r14.w, r15.xyzx, r5.xyzx
        let t280 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), r5.xyz);
        r14i.w = bitcast<i32>(t280);
        // 512: mad r14.w, r14.w, l(5.00000000e-01), l(5.00000000e-01)
        let t281 = bitcast<f32>(r14i.w) * 0.5 + 0.5;
        r14i.w = bitcast<i32>(t281);
        // 513: mad r15.xyz, r14.w, r16.xzwx, r14.xyzx
        let t282 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t282.x);
        r15i.y = bitcast<i32>(t282.y);
        r15i.z = bitcast<i32>(t282.z);
        // 514: movc r14.xyz, r16.y, r15.xyzx, r14.xyzx
        let t283 = select(r14i.xyz, r15i.xyz, (r16i.yyy != vec3<i32>(0i)));
        r14i.x = t283.x;
        r14i.y = t283.y;
        r14i.z = t283.z;
        // 515: iadd r13.w, r13.w, l(1)
        r13i.w = r13i.w + 1i;
        // 516: endloop
    }
    // 517: add r14.xyz, -r13.xyzx, r14.xyzx
    let t284 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t284.x);
    r14i.y = bitcast<i32>(t284.y);
    r14i.z = bitcast<i32>(t284.z);
    // 518: mad r13.xyz, r14.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r13.xyzx
    let t285 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t285.x);
    r13i.y = bitcast<i32>(t285.y);
    r13i.z = bitcast<i32>(t285.z);
    // 519: log r14.xyz, r13.xyzx
    let t286 = log2(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r14i.x = bitcast<i32>(t286.x);
    r14i.y = bitcast<i32>(t286.y);
    r14i.z = bitcast<i32>(t286.z);
    // 520: mul r14.xyz, r14.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t287 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r14i.x = bitcast<i32>(t287.x);
    r14i.y = bitcast<i32>(t287.y);
    r14i.z = bitcast<i32>(t287.z);
    // 521: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t288 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r14i.x = bitcast<i32>(t288.x);
    r14i.y = bitcast<i32>(t288.y);
    r14i.z = bitcast<i32>(t288.z);
    // 522: min r14.xyz, r14.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t289 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r14i.x = bitcast<i32>(t289.x);
    r14i.y = bitcast<i32>(t289.y);
    r14i.z = bitcast<i32>(t289.z);
    // 523: mov_sat r13.xyz, r13.xyzx
    let t290 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t290.x);
    r13i.y = bitcast<i32>(t290.y);
    r13i.z = bitcast<i32>(t290.z);
    // 524: add r13.xyz, r14.xyzx, r13.xyzx
    let t291 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t291.x);
    r13i.y = bitcast<i32>(t291.y);
    r13i.z = bitcast<i32>(t291.z);
    // 525: dp3 r11.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t292 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t292);
    // 526: add r12.w, -r6.w, l(1.00000000e+00)
    let t293 = (-bitcast<f32>(r6i.w)) + 1.0;
    r12i.w = bitcast<i32>(t293);
    // 527: mad_sat r12.w, r10.w, r12.w, r11.w
    let t294 = saturate(r10.w * bitcast<f32>(r12i.w) + bitcast<f32>(r11i.w));
    r12i.w = bitcast<i32>(t294);
    // 528: add r14.xy, r12.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t295 = vec2<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) + vec2<f32>(-0.7, -0.3);
    r14i.x = bitcast<i32>(t295.x);
    r14i.y = bitcast<i32>(t295.y);
    // 529: mul_sat r14.xy, r14.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t296 = saturate(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r14i.x = bitcast<i32>(t296.x);
    r14i.y = bitcast<i32>(t296.y);
    // 530: mad r14.zw, r14.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t297 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14i.z = bitcast<i32>(t297.x);
    r14i.w = bitcast<i32>(t297.y);
    // 531: mul r14.xy, r14.xyxx, r14.xyxx
    let t298 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r14i.x = bitcast<i32>(t298.x);
    r14i.y = bitcast<i32>(t298.y);
    // 532: mul r14.xy, r14.xyxx, r14.zwzz
    let t299 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t299.x);
    r14i.y = bitcast<i32>(t299.y);
    // 533: min r14.xy, r14.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t300 = min(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)), vec2<f32>(1.0, 1.0));
    r14i.x = bitcast<i32>(t300.x);
    r14i.y = bitcast<i32>(t300.y);
    // 534: max r13.w, r6.w, r14.x
    let t301 = max(bitcast<f32>(r6i.w), bitcast<f32>(r14i.x));
    r13i.w = bitcast<i32>(t301);
    // 535: mad r15.xyz, r11.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t302 = r11.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r15i.x = bitcast<i32>(t302.x);
    r15i.y = bitcast<i32>(t302.y);
    r15i.z = bitcast<i32>(t302.z);
    // 536: max r15.xyz, r15.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t303 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r15i.x = bitcast<i32>(t303.x);
    r15i.y = bitcast<i32>(t303.y);
    r15i.z = bitcast<i32>(t303.z);
    // 537: min r15.xyz, r15.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t304 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r15i.x = bitcast<i32>(t304.x);
    r15i.y = bitcast<i32>(t304.y);
    r15i.z = bitcast<i32>(t304.z);
    // 538: add r15.xyz, r1.xyzx, r15.xyzx
    let t305 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t305.x);
    r15i.y = bitcast<i32>(t305.y);
    r15i.z = bitcast<i32>(t305.z);
    // 539: dp3 r14.z, r15.xyzx, r15.xyzx
    let t306 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r14i.z = bitcast<i32>(t306);
    // 540: max r14.z, r14.z, l(1.17549435e-38)
    let t307 = max(bitcast<f32>(r14i.z), 1.1754944e-38);
    r14i.z = bitcast<i32>(t307);
    // 541: rsq r14.z, r14.z
    let t308 = inverseSqrt(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t308);
    // 542: mul r15.xyz, r14.z, r15.xyzx
    let t309 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t309.x);
    r15i.y = bitcast<i32>(t309.y);
    r15i.z = bitcast<i32>(t309.z);
    // 543: dp3 r14.z, r9.xyzx, r15.xyzx
    let t310 = dot(r9.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r14i.z = bitcast<i32>(t310);
    // 544: add r15.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t311 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r15i.x = bitcast<i32>(t311.x);
    r15i.y = bitcast<i32>(t311.y);
    r15i.z = bitcast<i32>(t311.z);
    r15i.w = bitcast<i32>(t311.w);
    // 545: dp3 r14.w, r15.yzwy, r15.yzwy
    let t312 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r14i.w = bitcast<i32>(t312);
    // 546: sqrt r14.w, r14.w
    let t313 = sqrt(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t313);
    // 547: div_sat r14.w, r15.x, r14.w
    let t314 = saturate(bitcast<f32>(r15i.x) / bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t314);
    // 548: add r15.xy, r14.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t315 = vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r15i.x = bitcast<i32>(t315.x);
    r15i.y = bitcast<i32>(t315.y);
    // 549: mul r15.xy, r15.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t316 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r15i.x = bitcast<i32>(t316.x);
    r15i.y = bitcast<i32>(t316.y);
    // 550: mov_sat r15.x, r15.x
    let t317 = saturate(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t317);
    // 551: mul r14.w, r15.x, l(5.00000000e-01)
    let t318 = bitcast<f32>(r15i.x) * 0.5;
    r14i.w = bitcast<i32>(t318);
    // 552: max r15.y, r15.y, l(0.00000000e+00)
    let t319 = max(bitcast<f32>(r15i.y), 0.0);
    r15i.y = bitcast<i32>(t319);
    // 553: mad r15.x, -r15.x, l(5.00000000e-01), l(1.00000000e+00)
    let t320 = (-bitcast<f32>(r15i.x)) * 0.5 + 1.0;
    r15i.x = bitcast<i32>(t320);
    // 554: mad r14.w, r15.y, r15.x, r14.w
    let t321 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.x) + bitcast<f32>(r14i.w);
    r14i.w = bitcast<i32>(t321);
    // 555: mul r15.x, r14.w, l(7.73993805e-02)
    let t322 = bitcast<f32>(r14i.w) * 0.07739938;
    r15i.x = bitcast<i32>(t322);
    // 556: add r15.y, r14.w, l(5.49999997e-02)
    let t323 = bitcast<f32>(r14i.w) + 0.055;
    r15i.y = bitcast<i32>(t323);
    // 557: mul r15.y, r15.y, l(9.47867334e-01)
    let t324 = bitcast<f32>(r15i.y) * 0.94786733;
    r15i.y = bitcast<i32>(t324);
    // 558: log r15.y, r15.y
    let t325 = log2(bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t325);
    // 559: mul r15.y, r15.y, l(2.40000010e+00)
    let t326 = bitcast<f32>(r15i.y) * 2.4;
    r15i.y = bitcast<i32>(t326);
    // 560: exp r15.y, r15.y
    let t327 = exp2(bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t327);
    // 561: ge r14.w, l(4.04499993e-02), r14.w
    r14i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.w));
    // 562: movc r14.w, r14.w, r15.x, r15.y
    r14i.w = select(r15i.y, r15i.x, (r14i.w != i32(0i)));
    // 563: mad r15.x, -r14.w, l(-5.00000000e-01), r14.z
    let t328 = (-bitcast<f32>(r14i.w)) * -0.5 + bitcast<f32>(r14i.z);
    r15i.x = bitcast<i32>(t328);
    // 564: mad r15.y, -r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t329 = (-bitcast<f32>(r14i.w)) * -0.5 + 1.0;
    r15i.y = bitcast<i32>(t329);
    // 565: div r15.x, r15.x, r15.y
    let t330 = bitcast<f32>(r15i.x) / bitcast<f32>(r15i.y);
    r15i.x = bitcast<i32>(t330);
    // 566: add r15.y, r15.x, l(2.00000003e-01)
    let t331 = bitcast<f32>(r15i.x) + 0.2;
    r15i.y = bitcast<i32>(t331);
    // 567: mul r15.xy, r15.xyxx, l(7.69230783e-01, 7.69230783e-01, 0.00000000e+00, 0.00000000e+00)
    let t332 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(0.7692308, 0.7692308);
    r15i.x = bitcast<i32>(t332.x);
    r15i.y = bitcast<i32>(t332.y);
    // 568: max r16.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t333 = max(r10.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r16i.x = bitcast<i32>(t333.x);
    r16i.y = bitcast<i32>(t333.y);
    r16i.z = bitcast<i32>(t333.z);
    // 569: min r16.xyz, r16.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t334 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r16i.x = bitcast<i32>(t334.x);
    r16i.y = bitcast<i32>(t334.y);
    r16i.z = bitcast<i32>(t334.z);
    // 570: dp3 r15.z, r16.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t335 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r15i.z = bitcast<i32>(t335);
    // 571: ge r15.w, r16.y, r16.z
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 572: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 573: add r17.xy, -r16.zyzz, r16.yzyy
    let t336 = (-vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) + vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r17i.x = bitcast<i32>(t336.x);
    r17i.y = bitcast<i32>(t336.y);
    // 574: mad r17.xy, r15.w, r17.xyxx, r16.zyzz
    let t337 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) + vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y));
    r17i.x = bitcast<i32>(t337.x);
    r17i.y = bitcast<i32>(t337.y);
    // 575: ge r15.w, r16.x, r17.x
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r17i.x));
    // 576: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 577: mov r17.z, r16.x
    r17i.z = r16i.x;
    // 578: add r18.xyz, -r17.xyzx, r17.zyxz
    let t338 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    r18.x = t338.x;
    r18.y = t338.y;
    r18.z = t338.z;
    // 579: mad r17.xyz, r15.w, r18.xyzx, r17.xyzx
    let t339 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * r18.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t339.x);
    r17i.y = bitcast<i32>(t339.y);
    r17i.z = bitcast<i32>(t339.z);
    // 580: min r15.w, r17.y, r17.z
    let t340 = min(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r15i.w = bitcast<i32>(t340);
    // 581: add r15.w, -r15.w, r17.x
    let t341 = (-bitcast<f32>(r15i.w)) + bitcast<f32>(r17i.x);
    r15i.w = bitcast<i32>(t341);
    // 582: add r16.w, r17.x, l(1.00000001e-10)
    let t342 = bitcast<f32>(r17i.x) + 1.0e-10;
    r16i.w = bitcast<i32>(t342);
    // 583: div r15.w, r15.w, r16.w
    let t343 = bitcast<f32>(r15i.w) / bitcast<f32>(r16i.w);
    r15i.w = bitcast<i32>(t343);
    // 584: mad r15.z, r15.z, l(-3.00000012e-01), l(3.00000012e-01)
    let t344 = bitcast<f32>(r15i.z) * -0.3 + 0.3;
    r15i.z = bitcast<i32>(t344);
    // 585: max r3.z, r3.z, l(0.00000000e+00)
    let t345 = max(bitcast<f32>(r3i.z), 0.0);
    r3i.z = bitcast<i32>(t345);
    // 586: max r15.z, r3.z, r15.z
    let t346 = max(bitcast<f32>(r3i.z), bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t346);
    // 587: mul r16.xyz, r15.z, r16.xyzx
    let t347 = vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t347.x);
    r16i.y = bitcast<i32>(t347.y);
    r16i.z = bitcast<i32>(t347.z);
    // 588: mad r15.z, r15.w, l(2.50000000e-01), l(1.00000000e+00)
    let t348 = bitcast<f32>(r15i.w) * 0.25 + 1.0;
    r15i.z = bitcast<i32>(t348);
    // 589: mul r16.xyz, r15.z, r16.xyzx
    let t349 = vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t349.x);
    r16i.y = bitcast<i32>(t349.y);
    r16i.z = bitcast<i32>(t349.z);
    // 590: log r17.xyz, r16.xyzx
    let t350 = log2(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r17i.x = bitcast<i32>(t350.x);
    r17i.y = bitcast<i32>(t350.y);
    r17i.z = bitcast<i32>(t350.z);
    // 591: mul r18.xyz, r17.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t351 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r18.x = t351.x;
    r18.y = t351.y;
    r18.z = t351.z;
    // 592: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t352 = max(r18.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r18.x = t352.x;
    r18.y = t352.y;
    r18.z = t352.z;
    // 593: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t353 = min(r18.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r18.x = t353.x;
    r18.y = t353.y;
    r18.z = t353.z;
    // 594: mov_sat r16.xyz, r16.xyzx
    let t354 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t354.x);
    r16i.y = bitcast<i32>(t354.y);
    r16i.z = bitcast<i32>(t354.z);
    // 595: add r18.xyz, r18.xyzx, r16.xyzx
    let t355 = r18.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r18.x = t355.x;
    r18.y = t355.y;
    r18.z = t355.z;
    // 596: dp3 r15.z, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t356 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r15i.z = bitcast<i32>(t356);
    // 597: mad r12.w, r12.w, l(6.99999988e-01), l(3.00000012e-01)
    let t357 = bitcast<f32>(r12i.w) * 0.7 + 0.3;
    r12i.w = bitcast<i32>(t357);
    // 598: mad r15.z, r15.z, l(8.00000012e-01), l(2.00000003e-01)
    let t358 = bitcast<f32>(r15i.z) * 0.8 + 0.2;
    r15i.z = bitcast<i32>(t358);
    // 599: mul r12.w, r12.w, r15.z
    let t359 = bitcast<f32>(r12i.w) * bitcast<f32>(r15i.z);
    r12i.w = bitcast<i32>(t359);
    // 600: min r19.xy, r12.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t360 = min(vec2<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)), vec2<f32>(1.0, 10.0));
    r19.x = t360.x;
    r19.y = t360.y;
    // 601: sample_indexable(texture2d) r12.w, r15.y, t12.xzwy, s12
    let t361 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y)), 0.0).y;
    r12i.w = bitcast<i32>(t361);
    // 602: mad_sat r12.w, r12.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t362 = saturate(bitcast<f32>(r12i.w) * 1.2 + -0.3);
    r12i.w = bitcast<i32>(t362);
    // 603: sample_indexable(texture2d) r15.x, r15.x, t12.yxzw, s12
    let t363 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)), 0.0).y;
    r15i.x = bitcast<i32>(t363);
    // 604: mov_sat r15.xw, r15.xxxw
    let t364 = saturate(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w)));
    r15i.x = bitcast<i32>(t364.x);
    r15i.w = bitcast<i32>(t364.y);
    // 605: add r15.y, -r19.x, l(1.00000000e+00)
    let t365 = (-r19.x) + 1.0;
    r15i.y = bitcast<i32>(t365);
    // 606: max r15.y, r13.w, r15.y
    let t366 = max(bitcast<f32>(r13i.w), bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t366);
    // 607: add r15.x, -r12.w, r15.x
    let t367 = (-bitcast<f32>(r12i.w)) + bitcast<f32>(r15i.x);
    r15i.x = bitcast<i32>(t367);
    // 608: mad r12.w, r15.y, r15.x, r12.w
    let t368 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.x) + bitcast<f32>(r12i.w);
    r12i.w = bitcast<i32>(t368);
    // 609: mul r9.xyz, r9.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t369 = r9.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r9.x = t369.x;
    r9.y = t369.y;
    r9.z = t369.z;
    // 610: dp3 r9.x, r9.xyzx, r1.xyzx
    r9.x = dot(r9.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 611: add r9.yz, r6.z, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t370 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec2<f32>(0.5, 1.0);
    r9.y = t370.x;
    r9.z = t370.y;
    // 612: add_sat r9.y, r9.y, r9.y
    r9.y = saturate(r9.y + r9.y);
    // 613: add r15.x, -cb4[19].w, l(1.00000000e+00)
    let t371 = (-m.ext[19].w) + 1.0;
    r15i.x = bitcast<i32>(t371);
    // 614: mad_sat r8.x, -r12.y, r8.x, l(1.00000000e+00)
    let t372 = saturate((-r12.y) * bitcast<f32>(r8i.x) + 1.0);
    r8i.x = bitcast<i32>(t372);
    // 615: min r12.y, r8.x, r15.x
    r12.y = min(bitcast<f32>(r8i.x), bitcast<f32>(r15i.x));
    // 616: mad r3.y, v7.y, r3.y, l(1.00000000e+00)
    let t373 = v7.y * bitcast<f32>(r3i.y) + 1.0;
    r3i.y = bitcast<i32>(t373);
    // 617: mul_sat r3.y, r3.y, l(5.00000000e-01)
    let t374 = saturate(bitcast<f32>(r3i.y) * 0.5);
    r3i.y = bitcast<i32>(t374);
    // 618: add r15.x, -r13.w, l(1.00000000e+00)
    let t375 = (-bitcast<f32>(r13i.w)) + 1.0;
    r15i.x = bitcast<i32>(t375);
    // 619: max r3.y, r3.y, r15.x
    let t376 = max(bitcast<f32>(r3i.y), bitcast<f32>(r15i.x));
    r3i.y = bitcast<i32>(t376);
    // 620: mul r3.y, r12.w, r3.y
    let t377 = bitcast<f32>(r12i.w) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t377);
    // 621: add r9.x, r9.x, l(6.00000024e-01)
    r9.x = r9.x + 0.6;
    // 622: mad_sat r9.x, r9.x, l(-4.16666651e+00), l(5.00000000e+00)
    r9.x = saturate(r9.x * -4.1666665 + 5.0);
    // 623: mul r3.y, r3.y, r9.x
    let t378 = bitcast<f32>(r3i.y) * r9.x;
    r3i.y = bitcast<i32>(t378);
    // 624: mul r3.y, r9.y, r3.y
    let t379 = r9.y * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t379);
    // 625: mul r9.x, r12.y, r3.y
    r9.x = r12.y * bitcast<f32>(r3i.y);
    // 626: mul r0.w, r0.w, r9.x
    let t380 = bitcast<f32>(r0i.w) * r9.x;
    r0i.w = bitcast<i32>(t380);
    // 627: mul r0.w, r3.y, r0.w
    let t381 = bitcast<f32>(r3i.y) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t381);
    // 628: mad r20.xyzw, r19.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r20 = r19.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 629: add r3.y, r19.y, l(-1.00000000e+00)
    let t382 = r19.y + -1.0;
    r3i.y = bitcast<i32>(t382);
    // 630: mul r3.y, r3.y, l(1.11111112e-01)
    let t383 = bitcast<f32>(r3i.y) * 0.11111111;
    r3i.y = bitcast<i32>(t383);
    // 631: max r3.y, r3.y, l(0.00000000e+00)
    let t384 = max(bitcast<f32>(r3i.y), 0.0);
    r3i.y = bitcast<i32>(t384);
    // 632: add r15.xyz, -r20.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t385 = (-r20.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r15i.x = bitcast<i32>(t385.x);
    r15i.y = bitcast<i32>(t385.y);
    r15i.z = bitcast<i32>(t385.z);
    // 633: mad r15.xyz, r3.y, r15.xyzx, r20.xyzx
    let t386 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + r20.xyz;
    r15i.x = bitcast<i32>(t386.x);
    r15i.y = bitcast<i32>(t386.y);
    r15i.z = bitcast<i32>(t386.z);
    // 634: add_sat r15.xyz, r8.y, r15.xyzx
    let t387 = saturate(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r15i.x = bitcast<i32>(t387.x);
    r15i.y = bitcast<i32>(t387.y);
    r15i.z = bitcast<i32>(t387.z);
    // 635: mad r19.yzw, v9.xxyz, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 2.50000000e-01), r5.xxyz
    let t388 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r5.xyz;
    r19.y = t388.x;
    r19.z = t388.y;
    r19.w = t388.z;
    // 636: dp3 r3.y, r19.yzwy, r19.yzwy
    let t389 = dot(r19.yzw, r19.yzw);
    r3i.y = bitcast<i32>(t389);
    // 637: max r3.y, r3.y, l(1.17549435e-38)
    let t390 = max(bitcast<f32>(r3i.y), 1.1754944e-38);
    r3i.y = bitcast<i32>(t390);
    // 638: rsq r3.y, r3.y
    let t391 = inverseSqrt(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t391);
    // 639: mul r19.yzw, r3.y, r19.yyzw
    let t392 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * r19.yzw;
    r19.y = t392.x;
    r19.z = t392.y;
    r19.w = t392.z;
    // 640: dp3 r3.y, r11.xyzx, r19.yzwy
    let t393 = dot(r11.xyz, r19.yzw);
    r3i.y = bitcast<i32>(t393);
    // 641: add r3.y, r3.y, l(3.00000000e+00)
    let t394 = bitcast<f32>(r3i.y) + 3.0;
    r3i.y = bitcast<i32>(t394);
    // 642: mul_sat r3.y, r3.y, l(2.50000000e-01)
    let t395 = saturate(bitcast<f32>(r3i.y) * 0.25);
    r3i.y = bitcast<i32>(t395);
    // 643: mad r19.yzw, r18.xxyz, r3.y, -r15.xxyz
    let t396 = r18.xyz * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r19.y = t396.x;
    r19.z = t396.y;
    r19.w = t396.z;
    // 644: mad r19.yzw, r19.x, r19.yyzw, r15.xxyz
    let t397 = r19.xxx * r19.yzw + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r19.y = t397.x;
    r19.z = t397.y;
    r19.w = t397.z;
    // 645: mad r3.y, r6.z, l(8.00000012e-01), r5.y
    let t398 = bitcast<f32>(r6i.z) * 0.8 + r5.y;
    r3i.y = bitcast<i32>(t398);
    // 646: mad_sat r3.y, r3.y, l(5.00000000e-01), l(3.00000012e-01)
    let t399 = saturate(bitcast<f32>(r3i.y) * 0.5 + 0.3);
    r3i.y = bitcast<i32>(t399);
    // 647: mul r3.y, r9.w, r3.y
    let t400 = r9.w * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t400);
    // 648: mul_sat r8.y, r7.w, cb4[20].x
    let t401 = saturate(bitcast<f32>(r7i.w) * m.ext[20].x);
    r8i.y = bitcast<i32>(t401);
    // 649: mul r6.w, r6.w, cb4[4].x
    let t402 = bitcast<f32>(r6i.w) * m.ext[4].x;
    r6i.w = bitcast<i32>(t402);
    // 650: sample_indexable(texture2d) r3.y, r3.y, t12.xzyw, s12
    let t403 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)), 0.0).z;
    r3i.y = bitcast<i32>(t403);
    // 651: mul r3.y, r3.y, cb4[4].y
    let t404 = bitcast<f32>(r3i.y) * m.ext[4].y;
    r3i.y = bitcast<i32>(t404);
    // 652: max r3.y, r3.y, r6.w
    let t405 = max(bitcast<f32>(r3i.y), bitcast<f32>(r6i.w));
    r3i.y = bitcast<i32>(t405);
    // 653: max r6.w, r7.w, l(0.00000000e+00)
    let t406 = max(bitcast<f32>(r7i.w), 0.0);
    r6i.w = bitcast<i32>(t406);
    // 654: mul_sat r6.w, r6.w, cb4[4].w
    let t407 = saturate(bitcast<f32>(r6i.w) * m.ext[4].w);
    r6i.w = bitcast<i32>(t407);
    // 655: max r3.y, r3.y, r6.w
    let t408 = max(bitcast<f32>(r3i.y), bitcast<f32>(r6i.w));
    r3i.y = bitcast<i32>(t408);
    // 656: max r3.y, r8.y, r3.y
    let t409 = max(bitcast<f32>(r8i.y), bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t409);
    // 657: add r6.w, r3.y, r14.x
    let t410 = bitcast<f32>(r3i.y) + bitcast<f32>(r14i.x);
    r6i.w = bitcast<i32>(t410);
    // 658: mov_sat r9.xyw, r19.yzyw
    let t411 = saturate(r19.yzw);
    r9.x = t411.x;
    r9.y = t411.y;
    r9.w = t411.z;
    // 659: mad r20.xyz, r9.xywx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t412 = r9.xyw * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r20.x = t412.x;
    r20.y = t412.y;
    r20.z = t412.z;
    // 660: dp3 r12.y, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r12.y = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 661: add r21.xyz, -r20.xyzx, r12.y
    let t413 = (-r20.xyz) + r12.yyy;
    r21.x = t413.x;
    r21.y = t413.y;
    r21.z = t413.z;
    // 662: mad r20.xyz, r21.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r20.xyzx
    let t414 = r21.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r20.xyz;
    r20.x = t414.x;
    r20.y = t414.y;
    r20.z = t414.z;
    // 663: mad r21.xyz, r9.xywx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t415 = r9.xyw * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r21.x = t415.x;
    r21.y = t415.y;
    r21.z = t415.z;
    // 664: dp3 r12.y, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r12.y = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 665: add r22.xyz, -r21.xyzx, r12.y
    let t416 = (-r21.xyz) + r12.yyy;
    r22.x = t416.x;
    r22.y = t416.y;
    r22.z = t416.z;
    // 666: mad r21.xyz, r22.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t417 = r22.xyz * vec3<f32>(0.3, 0.3, 0.3) + r21.xyz;
    r21.x = t417.x;
    r21.y = t417.y;
    r21.z = t417.z;
    // 667: add r21.xyz, -r20.xyzx, r21.xyzx
    let t418 = (-r20.xyz) + r21.xyz;
    r21.x = t418.x;
    r21.y = t418.y;
    r21.z = t418.z;
    // 668: mad r20.xyz, r13.w, r21.xyzx, r20.xyzx
    let t419 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * r21.xyz + r20.xyz;
    r20.x = t419.x;
    r20.y = t419.y;
    r20.z = t419.z;
    // 669: mad r21.xyz, r7.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t420 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r21.x = t420.x;
    r21.y = t420.y;
    r21.z = t420.z;
    // 670: mov_sat r21.x, r21.x
    r21.x = saturate(r21.x);
    // 671: mad r12.y, r21.x, l(5.00000000e-01), l(5.00000000e-01)
    r12.y = r21.x * 0.5 + 0.5;
    // 672: mul r22.xyz, r12.y, r13.xyzx
    let t421 = r12.yyy * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r22.x = t421.x;
    r22.y = t421.y;
    r22.z = t421.z;
    // 673: mul_sat r12.w, cb4[20].y, l(8.99999976e-01)
    let t422 = saturate(m.ext[20].y * 0.9);
    r12i.w = bitcast<i32>(t422);
    // 674: add r13.w, r12.w, l(5.00000000e-01)
    let t423 = bitcast<f32>(r12i.w) + 0.5;
    r13i.w = bitcast<i32>(t423);
    // 675: min r13.w, r13.w, l(1.00000000e+00)
    let t424 = min(bitcast<f32>(r13i.w), 1.0);
    r13i.w = bitcast<i32>(t424);
    // 676: add r16.w, r3.z, l(-1.00000000e+00)
    let t425 = bitcast<f32>(r3i.z) + -1.0;
    r16i.w = bitcast<i32>(t425);
    // 677: add_sat r17.w, -r16.w, l(1.00000000e+00)
    let t426 = saturate((-bitcast<f32>(r16i.w)) + 1.0);
    r17i.w = bitcast<i32>(t426);
    // 678: and r18.w, v10.x, l(1065353216)
    r18i.w = select(0i, -1i, front) & 1065353216i;
    // 679: mul r0.w, r0.w, r18.w
    let t427 = bitcast<f32>(r0i.w) * bitcast<f32>(r18i.w);
    r0i.w = bitcast<i32>(t427);
    // 680: mad r13.xyz, r13.xyzx, r12.y, r20.xyzx
    let t428 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * r12.yyy + r20.xyz;
    r13i.x = bitcast<i32>(t428.x);
    r13i.y = bitcast<i32>(t428.y);
    r13i.z = bitcast<i32>(t428.z);
    // 681: mul r13.xyz, r0.w, r13.xyzx
    let t429 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t429.x);
    r13i.y = bitcast<i32>(t429.y);
    r13i.z = bitcast<i32>(t429.z);
    // 682: mul r13.xyz, r13.w, r13.xyzx
    let t430 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t430.x);
    r13i.y = bitcast<i32>(t430.y);
    r13i.z = bitcast<i32>(t430.z);
    // 683: add r20.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t431 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r20.x = t431.x;
    r20.y = t431.y;
    r20.z = t431.z;
    // 684: dp3 r0.w, r20.xyzx, r20.xyzx
    let t432 = dot(r20.xyz, r20.xyz);
    r0i.w = bitcast<i32>(t432);
    // 685: sqrt r0.w, r0.w
    let t433 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t433);
    // 686: mad r0.w, r0.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t434 = bitcast<f32>(r0i.w) * -0.06666667 + 1.0;
    r0i.w = bitcast<i32>(t434);
    // 687: max r0.w, r0.w, l(0.00000000e+00)
    let t435 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t435);
    // 688: mul r13.xyz, r0.w, r13.xyzx
    let t436 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t436.x);
    r13i.y = bitcast<i32>(t436.y);
    r13i.z = bitcast<i32>(t436.z);
    // 689: max r0.w, r14.y, r17.w
    let t437 = max(bitcast<f32>(r14i.y), bitcast<f32>(r17i.w));
    r0i.w = bitcast<i32>(t437);
    // 690: mul r13.xyz, r0.w, r13.xyzx
    let t438 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t438.x);
    r13i.y = bitcast<i32>(t438.y);
    r13i.z = bitcast<i32>(t438.z);
    // 691: mul_sat r13.xyz, r13.xyzx, cb0[7].xyzx
    let t439 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * ac_light_color().xyz);
    r13i.x = bitcast<i32>(t439.x);
    r13i.y = bitcast<i32>(t439.y);
    r13i.z = bitcast<i32>(t439.z);
    // 692: mul r20.xy, r12.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t440 = vec2<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec2<f32>(-0.6, 0.8);
    r20.x = t440.x;
    r20.y = t440.y;
    // 693: mad r12.y, r12.w, l(6.70000017e-01), l(3.30000013e-01)
    r12.y = bitcast<f32>(r12i.w) * 0.67 + 0.33;
    // 694: dp3 r13.w, r5.xyzx, r1.xyzx
    let t441 = dot(r5.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r13i.w = bitcast<i32>(t441);
    // 695: add r17.w, -r13.w, l(1.00000000e+00)
    let t442 = (-bitcast<f32>(r13i.w)) + 1.0;
    r17i.w = bitcast<i32>(t442);
    // 696: max r17.xyzw, r17.xyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 9.99999975e-05)
    let t443 = max(vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec4<f32>(0.0, 0.0, 0.0, 0.0001));
    r17i.x = bitcast<i32>(t443.x);
    r17i.y = bitcast<i32>(t443.y);
    r17i.z = bitcast<i32>(t443.z);
    r17i.w = bitcast<i32>(t443.w);
    // 697: mul r20.z, r17.w, r17.w
    r20.z = bitcast<f32>(r17i.w) * bitcast<f32>(r17i.w);
    // 698: mul r17.w, r17.w, r20.z
    let t444 = bitcast<f32>(r17i.w) * r20.z;
    r17i.w = bitcast<i32>(t444);
    // 699: mul r17.w, r17.w, l(2.50000000e-01)
    let t445 = bitcast<f32>(r17i.w) * 0.25;
    r17i.w = bitcast<i32>(t445);
    // 700: min r6.x, r17.w, l(1.00000000e+00)
    let t446 = min(bitcast<f32>(r17i.w), 1.0);
    r6i.x = bitcast<i32>(t446);
    // 701: movc r17.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r17i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 702: mul r6.xy, r6.xyxx, r17.w
    let t447 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * vec2<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r6i.x = bitcast<i32>(t447.x);
    r6i.y = bitcast<i32>(t447.y);
    // 703: mul r21.xw, r6.xxxy, r12.y
    let t448 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * r12.yy;
    r21.x = t448.x;
    r21.w = t448.y;
    // 704: ge r17.w, r2.y, r2.z
    r17i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.y) >= r2.z);
    // 705: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 706: mov r23.xy, r2.zyzz
    let t449 = vec2<i32>(bitcast<i32>(r2.z), r2i.y);
    r23.x = bitcast<f32>(t449.x);
    r23i.y = t449.y;
    // 707: mov r23.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t450 = vec2<f32>(-1.0, 0.6666667);
    r23.z = t450.x;
    r23.w = t450.y;
    // 708: add r24.xy, r2.yzyy, -r23.xyxx
    let t451 = vec2<f32>(bitcast<f32>(r2i.y), r2.z) + (-vec2<f32>(r23.x, bitcast<f32>(r23i.y)));
    r24.x = t451.x;
    r24i.y = bitcast<i32>(t451.y);
    // 709: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t452 = vec2<f32>(1.0, -1.0);
    r24.z = t452.x;
    r24.w = t452.y;
    // 710: mad r23.xyzw, r17.w, r24.xyzw, r23.xyzw
    let t453 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(r24.x, bitcast<f32>(r24i.y), r24.z, r24.w) + vec4<f32>(r23.x, bitcast<f32>(r23i.y), r23.z, r23.w);
    r23.x = t453.x;
    r23i.y = bitcast<i32>(t453.y);
    r23.z = t453.z;
    r23.w = t453.w;
    // 711: ge r17.w, r2.x, r23.x
    r17i.w = select(i32(0i), i32(-1i), r2.x >= r23.x);
    // 712: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 713: mov r24.xyz, r23.xywx
    let t454 = vec3<i32>(bitcast<i32>(r23.x), r23i.y, bitcast<i32>(r23.w));
    r24.x = bitcast<f32>(t454.x);
    r24i.y = t454.y;
    r24.z = bitcast<f32>(t454.z);
    // 714: mov r24.w, r2.x
    r24.w = r2.x;
    // 715: mov r23.xyw, r24.wywx
    let t455 = vec3<i32>(bitcast<i32>(r24.w), r24i.y, bitcast<i32>(r24.x));
    r23.x = bitcast<f32>(t455.x);
    r23i.y = t455.y;
    r23.w = bitcast<f32>(t455.z);
    // 716: add r23.xyzw, -r24.xyzw, r23.xyzw
    let t456 = (-vec4<f32>(r24.x, bitcast<f32>(r24i.y), r24.z, r24.w)) + vec4<f32>(r23.x, bitcast<f32>(r23i.y), r23.z, r23.w);
    r23.x = t456.x;
    r23i.y = bitcast<i32>(t456.y);
    r23.z = t456.z;
    r23.w = t456.w;
    // 717: mad r23.xyzw, r17.w, r23.xyzw, r24.xyzw
    let t457 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(r23.x, bitcast<f32>(r23i.y), r23.z, r23.w) + vec4<f32>(r24.x, bitcast<f32>(r24i.y), r24.z, r24.w);
    r23.x = t457.x;
    r23i.y = bitcast<i32>(t457.y);
    r23.z = t457.z;
    r23.w = t457.w;
    // 718: min r17.w, r23.y, r23.w
    let t458 = min(bitcast<f32>(r23i.y), r23.w);
    r17i.w = bitcast<i32>(t458);
    // 719: add r17.w, -r17.w, r23.x
    let t459 = (-bitcast<f32>(r17i.w)) + r23.x;
    r17i.w = bitcast<i32>(t459);
    // 720: add r20.z, -r23.y, r23.w
    r20.z = (-bitcast<f32>(r23i.y)) + r23.w;
    // 721: mad r22.w, r17.w, l(6.00000000e+00), l(1.00000001e-10)
    r22.w = bitcast<f32>(r17i.w) * 6.0 + 1.0e-10;
    // 722: div r20.z, r20.z, r22.w
    r20.z = r20.z / r22.w;
    // 723: add r20.z, r20.z, r23.z
    r20.z = r20.z + r23.z;
    // 724: add r22.w, r23.x, l(1.00000001e-10)
    r22.w = r23.x + 1.0e-10;
    // 725: div r17.w, r17.w, r22.w
    let t460 = bitcast<f32>(r17i.w) / r22.w;
    r17i.w = bitcast<i32>(t460);
    // 726: mul r22.w, r23.x, l(5.00000000e+01)
    r22.w = r23.x * 50.0;
    // 727: mov_sat r22.w, r22.w
    r22.w = saturate(r22.w);
    // 728: mad r23.y, r17.w, l(5.00000000e-01), l(5.00000000e-01)
    let t461 = bitcast<f32>(r17i.w) * 0.5 + 0.5;
    r23i.y = bitcast<i32>(t461);
    // 729: mul r22.w, r22.w, r23.y
    r22.w = r22.w * bitcast<f32>(r23i.y);
    // 730: mad r23.x, r23.x, l(-4.00000006e-01), l(1.20000005e+00)
    r23.x = r23.x * -0.4 + 1.2;
    // 731: mul_sat r22.w, r22.w, r23.x
    r22.w = saturate(r22.w * r23.x);
    // 732: add r23.xyz, |r20.z|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t462 = abs(r20.zzz) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r23.x = t462.x;
    r23i.y = bitcast<i32>(t462.y);
    r23.z = t462.z;
    // 733: frc r23.xyz, r23.xyzx
    let t463 = fract(vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z));
    r23.x = t463.x;
    r23i.y = bitcast<i32>(t463.y);
    r23.z = t463.z;
    // 734: mad r23.xyz, r23.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t464 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r23.x = t464.x;
    r23i.y = bitcast<i32>(t464.y);
    r23.z = t464.z;
    // 735: add_sat r23.xyz, |r23.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t465 = saturate(abs(vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r23.x = t465.x;
    r23i.y = bitcast<i32>(t465.y);
    r23.z = t465.z;
    // 736: add r23.xyz, r23.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t466 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r23.x = t466.x;
    r23i.y = bitcast<i32>(t466.y);
    r23.z = t466.z;
    // 737: mad r23.xyz, r22.w, r23.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t467 = r22.www * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(1.0, 1.0, 1.0);
    r23.x = t467.x;
    r23i.y = bitcast<i32>(t467.y);
    r23.z = t467.z;
    // 738: add_sat r17.w, r17.w, r17.w
    let t468 = saturate(bitcast<f32>(r17i.w) + bitcast<f32>(r17i.w));
    r17i.w = bitcast<i32>(t468);
    // 739: mad r23.xyz, r23.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t469 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r23.x = t469.x;
    r23i.y = bitcast<i32>(t469.y);
    r23.z = t469.z;
    // 740: mad r23.xyz, r17.w, r23.xyzx, -r15.xyzx
    let t470 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r23.x = t470.x;
    r23i.y = bitcast<i32>(t470.y);
    r23.z = t470.z;
    // 741: mad r24.xy, r19.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t471 = r19.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r24.x = t471.x;
    r24i.y = bitcast<i32>(t471.y);
    // 742: add r6.z, r6.z, r20.w
    let t472 = bitcast<f32>(r6i.z) + r20.w;
    r6i.z = bitcast<i32>(t472);
    // 743: add r17.w, -r24.x, l(1.00000000e+00)
    let t473 = (-r24.x) + 1.0;
    r17i.w = bitcast<i32>(t473);
    // 744: mul r6.z, r6.z, r17.w
    let t474 = bitcast<f32>(r6i.z) * bitcast<f32>(r17i.w);
    r6i.z = bitcast<i32>(t474);
    // 745: add r17.w, r20.w, r20.w
    let t475 = r20.w + r20.w;
    r17i.w = bitcast<i32>(t475);
    // 746: div r6.z, r6.z, r17.w
    let t476 = bitcast<f32>(r6i.z) / bitcast<f32>(r17i.w);
    r6i.z = bitcast<i32>(t476);
    // 747: add_sat r6.z, r6.z, r24.x
    let t477 = saturate(bitcast<f32>(r6i.z) + r24.x);
    r6i.z = bitcast<i32>(t477);
    // 748: min r6.z, r19.x, r6.z
    let t478 = min(r19.x, bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t478);
    // 749: add r23.xyz, r23.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t479 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r23.x = t479.x;
    r23i.y = bitcast<i32>(t479.y);
    r23.z = t479.z;
    // 750: mad r23.xyz, r6.z, r23.xyzx, r15.xyzx
    let t480 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r23.x = t480.x;
    r23i.y = bitcast<i32>(t480.y);
    r23.z = t480.z;
    // 751: dp2 r6.z, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t481 = dot(vec2<f32>(-0.1, -0.3), r10.xz);
    r6i.z = bitcast<i32>(t481);
    // 752: dp3 r17.w, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t482 = dot(vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z), vec3<f32>(0.299, 0.587, 0.114));
    r17i.w = bitcast<i32>(t482);
    // 753: mad r20.x, r7.w, l(-5.00000000e-01), r20.x
    r20.x = bitcast<f32>(r7i.w) * -0.5 + r20.x;
    // 754: add r6.z, r6.z, r20.x
    let t483 = bitcast<f32>(r6i.z) + r20.x;
    r6i.z = bitcast<i32>(t483);
    // 755: add r6.z, r6.z, l(3.00000012e-01)
    let t484 = bitcast<f32>(r6i.z) + 0.3;
    r6i.z = bitcast<i32>(t484);
    // 756: add r20.xzw, -r23.xxyz, r17.w
    let t485 = (-vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z)) + vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r20.x = t485.x;
    r20.z = t485.y;
    r20.w = t485.z;
    // 757: mad r20.xzw, r6.z, r20.xxzw, r23.xxyz
    let t486 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r20.xzw + vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z);
    r20.x = t486.x;
    r20.z = t486.y;
    r20.w = t486.z;
    // 758: mov r5.w, l(1.00000000e+00)
    r5i.w = bitcast<i32>(1.0);
    // 759: dp4 r23.x, cb2[25].xyzw, r5.xyzw
    r23.x = dot(ac_sh(0).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    // 760: dp4 r23.y, cb2[26].xyzw, r5.xyzw
    let t487 = dot(ac_sh(1).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r23i.y = bitcast<i32>(t487);
    // 761: dp4 r23.z, cb2[27].xyzw, r5.xyzw
    r23.z = dot(ac_sh(2).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    // 762: mul r25.xyzw, r5.yzzx, r5.xyzz
    let t488 = r5.yzzx * r5.xyzz;
    r25i.x = bitcast<i32>(t488.x);
    r25i.y = bitcast<i32>(t488.y);
    r25.z = t488.z;
    r25i.w = bitcast<i32>(t488.w);
    // 763: dp4 r26.x, cb2[28].xyzw, r25.xyzw
    r26.x = dot(ac_sh(3).xyzw, vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w)));
    // 764: dp4 r26.y, cb2[29].xyzw, r25.xyzw
    r26.y = dot(ac_sh(4).xyzw, vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w)));
    // 765: dp4 r26.z, cb2[30].xyzw, r25.xyzw
    r26.z = dot(ac_sh(5).xyzw, vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w)));
    // 766: mul r5.w, r5.y, r5.y
    let t489 = r5.y * r5.y;
    r5i.w = bitcast<i32>(t489);
    // 767: mad r5.w, r5.x, r5.x, -r5.w
    let t490 = r5.x * r5.x + (-bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t490);
    // 768: mad r24.xzw, cb2[31].xxyz, r5.w, r26.xxyz
    let t491 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r26.xyz;
    r24.x = t491.x;
    r24.z = t491.y;
    r24.w = t491.z;
    // 769: add r23.xyz, r23.xyzx, r24.xzwx
    let t492 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + r24.xzw;
    r23.x = t492.x;
    r23i.y = bitcast<i32>(t492.y);
    r23.z = t492.z;
    // 770: max r23.xyz, r23.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t493 = max(vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z), vec3<f32>(0.0, 0.0, 0.0));
    r23.x = t493.x;
    r23i.y = bitcast<i32>(t493.y);
    r23.z = t493.z;
    // 771: dp3 r5.w, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t494 = dot(vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t494);
    // 772: add r24.xzw, -r23.xxyz, r5.w
    let t495 = (-vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z)) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r24.x = t495.x;
    r24.z = t495.y;
    r24.w = t495.z;
    // 773: mad_sat r23.xyz, r24.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r23.xyzx
    let t496 = saturate(r24.xzw * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z));
    r23.x = t496.x;
    r23i.y = bitcast<i32>(t496.y);
    r23.z = t496.z;
    // 774: mad r5.w, -r7.w, cb4[4].z, l(1.00000000e+00)
    let t497 = (-bitcast<f32>(r7i.w)) * m.ext[4].z + 1.0;
    r5i.w = bitcast<i32>(t497);
    // 775: max r5.w, r5.w, l(7.50000000e-01)
    let t498 = max(bitcast<f32>(r5i.w), 0.75);
    r5i.w = bitcast<i32>(t498);
    // 776: min r5.w, r5.w, l(1.00000000e+00)
    let t499 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t499);
    // 777: min r17.xyz, r17.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t500 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r17i.x = bitcast<i32>(t500.x);
    r17i.y = bitcast<i32>(t500.y);
    r17i.z = bitcast<i32>(t500.z);
    // 778: add r16.xyz, r16.xyzx, r17.xyzx
    let t501 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r16i.x = bitcast<i32>(t501.x);
    r16i.y = bitcast<i32>(t501.y);
    r16i.z = bitcast<i32>(t501.z);
    // 779: max r6.z, r16.y, r16.x
    let t502 = max(bitcast<f32>(r16i.y), bitcast<f32>(r16i.x));
    r6i.z = bitcast<i32>(t502);
    // 780: max r6.z, r16.z, r6.z
    let t503 = max(bitcast<f32>(r16i.z), bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t503);
    // 781: min r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.09999990e+00, 1.00000000e+00)
    let t504 = min(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(2.1, 1.0));
    r6i.z = bitcast<i32>(t504.x);
    r6i.w = bitcast<i32>(t504.y);
    // 782: add r6.z, r6.z, l(-1.00000000e+00)
    let t505 = bitcast<f32>(r6i.z) + -1.0;
    r6i.z = bitcast<i32>(t505);
    // 783: mad r6.z, r6.z, l(4.54545438e-01), l(5.00000000e-01)
    let t506 = bitcast<f32>(r6i.z) * 0.45454544 + 0.5;
    r6i.z = bitcast<i32>(t506);
    // 784: max r6.z, r6.z, l(5.00000000e-01)
    let t507 = max(bitcast<f32>(r6i.z), 0.5);
    r6i.z = bitcast<i32>(t507);
    // 785: mad r16.xyz, r23.xyzx, r5.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t508 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t508.x);
    r16i.y = bitcast<i32>(t508.y);
    r16i.z = bitcast<i32>(t508.z);
    // 786: mad r16.xyz, r6.z, r16.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t509 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t509.x);
    r16i.y = bitcast<i32>(t509.y);
    r16i.z = bitcast<i32>(t509.z);
    // 787: add r5.w, -r21.y, r21.z
    let t510 = (-r21.y) + r21.z;
    r5i.w = bitcast<i32>(t510);
    // 788: mad r17.xyz, r16.xyzx, r5.w, r21.y
    let t511 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r21.yyy;
    r17i.x = bitcast<i32>(t511.x);
    r17i.y = bitcast<i32>(t511.y);
    r17i.z = bitcast<i32>(t511.z);
    // 789: mul r23.xyz, r3.z, r10.xyzx
    let t512 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz;
    r23.x = t512.x;
    r23i.y = bitcast<i32>(t512.y);
    r23.z = t512.z;
    // 790: max r5.w, r23.y, r23.x
    let t513 = max(bitcast<f32>(r23i.y), r23.x);
    r5i.w = bitcast<i32>(t513);
    // 791: max r5.w, r23.z, r5.w
    let t514 = max(r23.z, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t514);
    // 792: mul r5.w, r3.z, r5.w
    let t515 = bitcast<f32>(r3i.z) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t515);
    // 793: max r5.w, r5.w, l(0.00000000e+00)
    let t516 = max(bitcast<f32>(r5i.w), 0.0);
    r5i.w = bitcast<i32>(t516);
    // 794: min r5.w, r5.w, l(2.00000000e+00)
    let t517 = min(bitcast<f32>(r5i.w), 2.0);
    r5i.w = bitcast<i32>(t517);
    // 795: mad r20.xzw, r20.xxzw, l(8.00000012e-01, 0.00000000e+00, 8.00000012e-01, 8.00000012e-01), l(1.99999988e-01, 0.00000000e+00, 1.99999988e-01, 1.99999988e-01)
    let t518 = r20.xzw * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r20.x = t518.x;
    r20.z = t518.y;
    r20.w = t518.z;
    // 796: add r5.w, r5.w, l(-1.00000000e+00)
    let t519 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t519);
    // 797: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    let t520 = bitcast<f32>(r5i.w) * 0.25 + 0.5;
    r5i.w = bitcast<i32>(t520);
    // 798: add r23.xyz, r17.xyzx, -r20.xzwx
    let t521 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + (-r20.xzw);
    r23.x = t521.x;
    r23i.y = bitcast<i32>(t521.y);
    r23.z = t521.z;
    // 799: mad r20.xzw, r5.w, r23.xxyz, r20.xxzw
    let t522 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + r20.xzw;
    r20.x = t522.x;
    r20.z = t522.y;
    r20.w = t522.z;
    // 800: mad r6.xy, -r12.y, r6.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t523 = (-r12.yy) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(1.0, 1.0);
    r6i.x = bitcast<i32>(t523.x);
    r6i.y = bitcast<i32>(t523.y);
    // 801: mad r21.yz, r7.w, l(0.00000000e+00, -9.99999940e-02, -2.50000000e-01, 0.00000000e+00), l(0.00000000e+00, 5.00000000e-01, -2.50000000e-01, 0.00000000e+00)
    let t524 = vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r21.y = t524.x;
    r21.z = t524.y;
    // 802: add r5.w, -r21.y, l(1.00000000e+00)
    let t525 = (-r21.y) + 1.0;
    r5i.w = bitcast<i32>(t525);
    // 803: mad r16.xyz, r16.xyzx, r5.w, r21.y
    let t526 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r21.yyy;
    r16i.x = bitcast<i32>(t526.x);
    r16i.y = bitcast<i32>(t526.y);
    r16i.z = bitcast<i32>(t526.z);
    // 804: dp3 r5.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t527 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t527);
    // 805: add r23.xyz, -r16.xyzx, r5.w
    let t528 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r23.x = t528.x;
    r23i.y = bitcast<i32>(t528.y);
    r23.z = t528.z;
    // 806: mad_sat r16.xyz, r21.z, r23.xyzx, r16.xyzx
    let t529 = saturate(r21.zzz * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t529.x);
    r16i.y = bitcast<i32>(t529.y);
    r16i.z = bitcast<i32>(t529.z);
    // 807: mul r5.w, r19.x, r6.w
    let t530 = r19.x * bitcast<f32>(r6i.w);
    r5i.w = bitcast<i32>(t530);
    // 808: mul r5.w, r12.w, r5.w
    let t531 = bitcast<f32>(r12i.w) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t531);
    // 809: mul r6.z, r5.w, l(7.50000000e-01)
    let t532 = bitcast<f32>(r5i.w) * 0.75;
    r6i.z = bitcast<i32>(t532);
    // 810: mad r5.w, -r5.w, l(7.50000000e-01), l(1.00000000e+00)
    let t533 = (-bitcast<f32>(r5i.w)) * 0.75 + 1.0;
    r5i.w = bitcast<i32>(t533);
    // 811: add r6.w, -r6.w, r11.w
    let t534 = (-bitcast<f32>(r6i.w)) + bitcast<f32>(r11i.w);
    r6i.w = bitcast<i32>(t534);
    // 812: add r6.w, r6.w, l(1.00000000e+00)
    let t535 = bitcast<f32>(r6i.w) + 1.0;
    r6i.w = bitcast<i32>(t535);
    // 813: min r6.w, r6.w, l(1.00000000e+00)
    let t536 = min(bitcast<f32>(r6i.w), 1.0);
    r6i.w = bitcast<i32>(t536);
    // 814: add r6.w, r6.w, l(-1.00000000e+00)
    let t537 = bitcast<f32>(r6i.w) + -1.0;
    r6i.w = bitcast<i32>(t537);
    // 815: mad r6.w, r20.y, r6.w, l(1.00000000e+00)
    let t538 = r20.y * bitcast<f32>(r6i.w) + 1.0;
    r6i.w = bitcast<i32>(t538);
    // 816: mad r7.w, r8.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t539 = bitcast<f32>(r8i.y) * -0.7 + 1.0;
    r7i.w = bitcast<i32>(t539);
    // 817: min r6.w, r6.w, r7.w
    let t540 = min(bitcast<f32>(r6i.w), bitcast<f32>(r7i.w));
    r6i.w = bitcast<i32>(t540);
    // 818: mul r6.w, r19.x, r6.w
    let t541 = r19.x * bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t541);
    // 819: add r23.xyz, -r20.xzwx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t542 = (-r20.xzw) + vec3<f32>(1.0, 1.0, 1.0);
    r23.x = t542.x;
    r23i.y = bitcast<i32>(t542.y);
    r23.z = t542.z;
    // 820: mad r23.xyz, r6.w, r23.xyzx, r20.xzwx
    let t543 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) + r20.xzw;
    r23.x = t543.x;
    r23i.y = bitcast<i32>(t543.y);
    r23.z = t543.z;
    // 821: mov_sat r17.xyz, r17.xyzx
    let t544 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t544.x);
    r17i.y = bitcast<i32>(t544.y);
    r17i.z = bitcast<i32>(t544.z);
    // 822: add r19.yzw, -r9.xxyw, r19.yyzw
    let t545 = (-r9.xyw) + r19.yzw;
    r19.y = t545.x;
    r19.z = t545.y;
    r19.w = t545.z;
    // 823: mad r19.yzw, r14.y, r19.yyzw, r9.xxyw
    let t546 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)) * r19.yzw + r9.xyw;
    r19.y = t546.x;
    r19.z = t546.y;
    r19.w = t546.z;
    // 824: max r6.w, r18.y, r18.x
    let t547 = max(r18.y, r18.x);
    r6i.w = bitcast<i32>(t547);
    // 825: max r6.w, r18.z, r6.w
    let t548 = max(r18.z, bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t548);
    // 826: min r18.xy, r6.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t549 = min(vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), vec2<f32>(10.0, 7.0));
    r18.x = t549.x;
    r18.y = t549.y;
    // 827: mad r19.yzw, r17.xxyz, r24.y, r19.yyzw
    let t550 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r24i.y), bitcast<f32>(r24i.y), bitcast<f32>(r24i.y)) + r19.yzw;
    r19.y = t550.x;
    r19.z = t550.y;
    r19.w = t550.z;
    // 828: dp3 r6.w, r19.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t551 = dot(r19.yzw, vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t551);
    // 829: add r7.w, r18.x, l(-1.00000000e+00)
    let t552 = r18.x + -1.0;
    r7i.w = bitcast<i32>(t552);
    // 830: add r24.xyz, -r19.yzwy, r6.w
    let t553 = (-r19.yzw) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r24.x = t553.x;
    r24i.y = bitcast<i32>(t553.y);
    r24.z = t553.z;
    // 831: mad r24.xyz, -r7.w, r24.xyzx, r19.yzwy
    let t554 = (-vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w))) * vec3<f32>(r24.x, bitcast<f32>(r24i.y), r24.z) + r19.yzw;
    r24.x = t554.x;
    r24i.y = bitcast<i32>(t554.y);
    r24.z = t554.z;
    // 832: min r3.yz, r3.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t555 = min(vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec2<f32>(1.0, 1.0));
    r3i.y = bitcast<i32>(t555.x);
    r3i.z = bitcast<i32>(t555.y);
    // 833: dp3 r6.w, r9.xywx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t556 = dot(r9.xyw, vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t556);
    // 834: add r25.xyz, -r9.xywx, r6.w
    let t557 = (-r9.xyw) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r25i.x = bitcast<i32>(t557.x);
    r25i.y = bitcast<i32>(t557.y);
    r25.z = t557.z;
    // 835: mad r25.xyz, r3.z, r25.xyzx, r9.xywx
    let t558 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z) + r9.xyw;
    r25i.x = bitcast<i32>(t558.x);
    r25i.y = bitcast<i32>(t558.y);
    r25.z = t558.z;
    // 836: dp2 r3.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t559 = dot(vec2<f32>(0.2, 0.4), r10.xz);
    r3i.z = bitcast<i32>(t559);
    // 837: add r6.w, r15.w, r18.y
    let t560 = bitcast<f32>(r15i.w) + r18.y;
    r6i.w = bitcast<i32>(t560);
    // 838: add r3.z, r3.z, r6.w
    let t561 = bitcast<f32>(r3i.z) + bitcast<f32>(r6i.w);
    r3i.z = bitcast<i32>(t561);
    // 839: add r3.z, r3.z, l(-8.00000012e-01)
    let t562 = bitcast<f32>(r3i.z) + -0.8;
    r3i.z = bitcast<i32>(t562);
    // 840: mad r3.z, r3.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t563 = bitcast<f32>(r3i.z) * -0.16129033 + 1.0;
    r3i.z = bitcast<i32>(t563);
    // 841: max r3.z, r3.z, l(3.30000013e-01)
    let t564 = max(bitcast<f32>(r3i.z), 0.33);
    r3i.z = bitcast<i32>(t564);
    // 842: min r3.z, r3.z, l(1.00000000e+00)
    let t565 = min(bitcast<f32>(r3i.z), 1.0);
    r3i.z = bitcast<i32>(t565);
    // 843: dp3 r6.w, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t566 = dot(r10.xyz, vec3<f32>(0.8, 1.0, 0.6));
    r6i.w = bitcast<i32>(t566);
    // 844: add r10.xyz, r17.xyzx, r25.xyzx
    let t567 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z);
    r10.x = t567.x;
    r10.y = t567.y;
    r10.z = t567.z;
    // 845: mul_sat r10.xyz, r3.z, r10.xyzx
    let t568 = saturate(vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz);
    r10.x = t568.x;
    r10.y = t568.y;
    r10.z = t568.z;
    // 846: mul r3.z, r19.x, r15.w
    let t569 = r19.x * bitcast<f32>(r15i.w);
    r3i.z = bitcast<i32>(t569);
    // 847: mul_sat r3.z, r6.w, r3.z
    let t570 = saturate(bitcast<f32>(r6i.w) * bitcast<f32>(r3i.z));
    r3i.z = bitcast<i32>(t570);
    // 848: add r17.xyz, -r10.xyzx, r15.xyzx
    let t571 = (-r10.xyz) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r17i.x = bitcast<i32>(t571.x);
    r17i.y = bitcast<i32>(t571.y);
    r17i.z = bitcast<i32>(t571.z);
    // 849: mad r17.xyw, r3.z, r17.yzyx, r10.yzyx
    let t572 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.x)) + r10.yzx;
    r17i.x = bitcast<i32>(t572.x);
    r17i.y = bitcast<i32>(t572.y);
    r17i.w = bitcast<i32>(t572.z);
    // 850: ge r3.z, r17.x, r17.y
    r3i.z = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r17i.y));
    // 851: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 852: mov r25.xy, r17.yxyy
    let t573 = r17i.yx;
    r25i.x = t573.x;
    r25i.y = t573.y;
    // 853: mov r25.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t574 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r25.z = bitcast<f32>(t574.x);
    r25i.w = t574.y;
    // 854: add r26.xy, r17.xyxx, -r25.xyxx
    let t575 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) + (-vec2<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y)));
    r26.x = t575.x;
    r26.y = t575.y;
    // 855: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t576 = vec2<f32>(1.0, -1.0);
    r26.z = t576.x;
    r26.w = t576.y;
    // 856: mad r25.xyzw, r3.z, r26.xyzw, r25.xyzw
    let t577 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t577.x);
    r25i.y = bitcast<i32>(t577.y);
    r25.z = t577.z;
    r25i.w = bitcast<i32>(t577.w);
    // 857: ge r3.z, r17.w, r25.x
    r3i.z = select(i32(0i), i32(-1i), bitcast<f32>(r17i.w) >= bitcast<f32>(r25i.x));
    // 858: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 859: mov r17.xyz, r25.xywx
    let t578 = r25i.xyw;
    r17i.x = t578.x;
    r17i.y = t578.y;
    r17i.z = t578.z;
    // 860: mov r25.xyw, r17.wywx
    let t579 = r17i.wyx;
    r25i.x = t579.x;
    r25i.y = t579.y;
    r25i.w = t579.z;
    // 861: add r25.xyzw, -r17.xyzw, r25.xyzw
    let t580 = (-vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w))) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t580.x);
    r25i.y = bitcast<i32>(t580.y);
    r25.z = t580.z;
    r25i.w = bitcast<i32>(t580.w);
    // 862: mad r17.xyzw, r3.z, r25.xyzw, r17.xyzw
    let t581 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), r25.z, bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t581.x);
    r17i.y = bitcast<i32>(t581.y);
    r17i.z = bitcast<i32>(t581.z);
    r17i.w = bitcast<i32>(t581.w);
    // 863: min r3.z, r17.y, r17.w
    let t582 = min(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w));
    r3i.z = bitcast<i32>(t582);
    // 864: add r3.z, -r3.z, r17.x
    let t583 = (-bitcast<f32>(r3i.z)) + bitcast<f32>(r17i.x);
    r3i.z = bitcast<i32>(t583);
    // 865: add r6.w, -r17.y, r17.w
    let t584 = (-bitcast<f32>(r17i.y)) + bitcast<f32>(r17i.w);
    r6i.w = bitcast<i32>(t584);
    // 866: mad r7.w, r3.z, l(6.00000000e+00), l(1.00000001e-10)
    let t585 = bitcast<f32>(r3i.z) * 6.0 + 1.0e-10;
    r7i.w = bitcast<i32>(t585);
    // 867: div r6.w, r6.w, r7.w
    let t586 = bitcast<f32>(r6i.w) / bitcast<f32>(r7i.w);
    r6i.w = bitcast<i32>(t586);
    // 868: add r6.w, r6.w, r17.z
    let t587 = bitcast<f32>(r6i.w) + bitcast<f32>(r17i.z);
    r6i.w = bitcast<i32>(t587);
    // 869: add r7.w, r17.x, l(1.00000001e-10)
    let t588 = bitcast<f32>(r17i.x) + 1.0e-10;
    r7i.w = bitcast<i32>(t588);
    // 870: div r3.z, r3.z, r7.w
    let t589 = bitcast<f32>(r3i.z) / bitcast<f32>(r7i.w);
    r3i.z = bitcast<i32>(t589);
    // 871: ge r7.w, r19.z, r19.w
    r7i.w = select(i32(0i), i32(-1i), r19.z >= r19.w);
    // 872: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 873: add r8.y, -r19.w, r19.z
    let t590 = (-r19.w) + r19.z;
    r8i.y = bitcast<i32>(t590);
    // 874: mad r7.w, r7.w, r8.y, r19.w
    let t591 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.y) + r19.w;
    r7i.w = bitcast<i32>(t591);
    // 875: ge r8.y, r19.y, r7.w
    r8i.y = select(i32(0i), i32(-1i), r19.y >= bitcast<f32>(r7i.w));
    // 876: and r8.y, r8.y, l(1065353216)
    r8i.y = r8i.y & 1065353216i;
    // 877: add r10.x, -r7.w, r19.y
    r10.x = (-bitcast<f32>(r7i.w)) + r19.y;
    // 878: mad r7.w, r8.y, r10.x, r7.w
    let t592 = bitcast<f32>(r8i.y) * r10.x + bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t592);
    // 879: min r7.w, r17.x, r7.w
    let t593 = min(bitcast<f32>(r17i.x), bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t593);
    // 880: add r10.xyz, |r6.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t594 = abs(vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10.x = t594.x;
    r10.y = t594.y;
    r10.z = t594.z;
    // 881: frc r10.xyz, r10.xyzx
    let t595 = fract(r10.xyz);
    r10.x = t595.x;
    r10.y = t595.y;
    r10.z = t595.z;
    // 882: mad r10.xyz, r10.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t596 = r10.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10.x = t596.x;
    r10.y = t596.y;
    r10.z = t596.z;
    // 883: add_sat r10.xyz, |r10.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t597 = saturate(abs(r10.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r10.x = t597.x;
    r10.y = t597.y;
    r10.z = t597.z;
    // 884: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t598 = r10.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r10.x = t598.x;
    r10.y = t598.y;
    r10.z = t598.z;
    // 885: mad r10.xyz, r3.z, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t599 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r10.x = t599.x;
    r10.y = t599.y;
    r10.z = t599.z;
    // 886: mul r3.z, r16.w, l(5.00000000e-01)
    let t600 = bitcast<f32>(r16i.w) * 0.5;
    r3i.z = bitcast<i32>(t600);
    // 887: max r3.z, r3.z, l(0.00000000e+00)
    let t601 = max(bitcast<f32>(r3i.z), 0.0);
    r3i.z = bitcast<i32>(t601);
    // 888: min r3.z, r3.z, l(5.00000000e-01)
    let t602 = min(bitcast<f32>(r3i.z), 0.5);
    r3i.z = bitcast<i32>(t602);
    // 889: mad_sat r6.w, r9.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t603 = saturate(r9.z * -0.5 + 1.0);
    r6i.w = bitcast<i32>(t603);
    // 890: add r3.y, r3.y, -r6.w
    let t604 = bitcast<f32>(r3i.y) + (-bitcast<f32>(r6i.w));
    r3i.y = bitcast<i32>(t604);
    // 891: mad_sat r3.y, r3.z, r3.y, r6.w
    let t605 = saturate(bitcast<f32>(r3i.z) * bitcast<f32>(r3i.y) + bitcast<f32>(r6i.w));
    r3i.y = bitcast<i32>(t605);
    // 892: mov_sat r16.w, r16.w
    let t606 = saturate(bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t606);
    // 893: mul r3.z, r14.x, r16.w
    let t607 = bitcast<f32>(r14i.x) * bitcast<f32>(r16i.w);
    r3i.z = bitcast<i32>(t607);
    // 894: max r3.y, r3.z, r3.y
    let t608 = max(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t608);
    // 895: mad r10.xyz, r7.w, r10.xyzx, -r24.xyzx
    let t609 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r10.xyz + (-vec3<f32>(r24.x, bitcast<f32>(r24i.y), r24.z));
    r10.x = t609.x;
    r10.y = t609.y;
    r10.z = t609.z;
    // 896: mad r10.xyz, r3.y, r10.xyzx, r24.xyzx
    let t610 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * r10.xyz + vec3<f32>(r24.x, bitcast<f32>(r24i.y), r24.z);
    r10.x = t610.x;
    r10.y = t610.y;
    r10.z = t610.z;
    // 897: mad r3.y, r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t611 = bitcast<f32>(r14i.w) * -0.5 + 1.0;
    r3i.y = bitcast<i32>(t611);
    // 898: add_sat r3.z, r14.z, l(2.00000003e-01)
    let t612 = saturate(bitcast<f32>(r14i.z) + 0.2);
    r3i.z = bitcast<i32>(t612);
    // 899: add r3.z, r3.y, r3.z
    let t613 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t613);
    // 900: mul r3.z, r3.z, l(-4.00000006e-01)
    let t614 = bitcast<f32>(r3i.z) * -0.4;
    r3i.z = bitcast<i32>(t614);
    // 901: add r3.y, r3.y, r3.y
    let t615 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t615);
    // 902: div r3.y, r3.z, r3.y
    let t616 = bitcast<f32>(r3i.z) / bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t616);
    // 903: add_sat r3.y, r3.y, l(4.00000006e-01)
    let t617 = saturate(bitcast<f32>(r3i.y) + 0.4);
    r3i.y = bitcast<i32>(t617);
    // 904: mul r3.y, r8.z, r3.y
    let t618 = bitcast<f32>(r8i.z) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t618);
    // 905: mul r3.y, r18.w, r3.y
    let t619 = bitcast<f32>(r18i.w) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t619);
    // 906: mul r3.y, r12.w, r3.y
    let t620 = bitcast<f32>(r12i.w) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t620);
    // 907: mul r3.y, r8.x, r3.y
    let t621 = bitcast<f32>(r8i.x) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t621);
    // 908: mul r3.z, r0.w, r3.y
    let t622 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.y);
    r3i.z = bitcast<i32>(t622);
    // 909: mad r8.xyz, r15.xyzx, r21.x, r6.x
    let t623 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r21.xxx + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x));
    r8i.x = bitcast<i32>(t623.x);
    r8i.y = bitcast<i32>(t623.y);
    r8i.z = bitcast<i32>(t623.z);
    // 910: mad r6.xyw, r20.xzxw, r21.w, r6.y
    let t624 = r20.xzw * r21.www + vec3<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.y), bitcast<f32>(r6i.y));
    r6i.x = bitcast<i32>(t624.x);
    r6i.y = bitcast<i32>(t624.y);
    r6i.w = bitcast<i32>(t624.z);
    // 911: mul r6.xyw, r6.xyxw, r8.xyxz
    let t625 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r6i.x = bitcast<i32>(t625.x);
    r6i.y = bitcast<i32>(t625.y);
    r6i.w = bitcast<i32>(t625.z);
    // 912: mad r8.xyz, r16.xyzx, r6.z, r5.w
    let t626 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r8i.x = bitcast<i32>(t626.x);
    r8i.y = bitcast<i32>(t626.y);
    r8i.z = bitcast<i32>(t626.z);
    // 913: mul r6.xyz, r6.xywx, r8.xyzx
    let t627 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r6i.x = bitcast<i32>(t627.x);
    r6i.y = bitcast<i32>(t627.y);
    r6i.z = bitcast<i32>(t627.z);
    // 914: mul r6.xyz, r23.xyzx, r6.xyzx
    let t628 = vec3<f32>(r23.x, bitcast<f32>(r23i.y), r23.z) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t628.x);
    r6i.y = bitcast<i32>(t628.y);
    r6i.z = bitcast<i32>(t628.z);
    // 915: mad r6.xyz, r6.xyzx, r10.xyzx, r22.xyzx
    let t629 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * r10.xyz + r22.xyz;
    r6i.x = bitcast<i32>(t629.x);
    r6i.y = bitcast<i32>(t629.y);
    r6i.z = bitcast<i32>(t629.z);
    // 916: lt r5.w, l(5.00000000e-01), r3.z
    r5i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r3i.z));
    // 917: mad r0.w, r3.y, r0.w, l(-5.00000000e-01)
    let t630 = bitcast<f32>(r3i.y) * bitcast<f32>(r0i.w) + -0.5;
    r0i.w = bitcast<i32>(t630);
    // 918: mad r0.w, -r0.w, l(2.00000000e+00), l(1.00000000e+00)
    let t631 = (-bitcast<f32>(r0i.w)) * 2.0 + 1.0;
    r0i.w = bitcast<i32>(t631);
    // 919: add r8.xyz, -r9.xywx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t632 = (-r9.xyw) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t632.x);
    r8i.y = bitcast<i32>(t632.y);
    r8i.z = bitcast<i32>(t632.z);
    // 920: mad r8.xyz, -r0.w, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t633 = (-vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t633.x);
    r8i.y = bitcast<i32>(t633.y);
    r8i.z = bitcast<i32>(t633.z);
    // 921: add r0.w, r3.z, r3.z
    let t634 = bitcast<f32>(r3i.z) + bitcast<f32>(r3i.z);
    r0i.w = bitcast<i32>(t634);
    // 922: mul r9.xyz, r9.xywx, r0.w
    let t635 = r9.xyw * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r9.x = t635.x;
    r9.y = t635.y;
    r9.z = t635.z;
    // 923: movc_sat r8.xyz, r5.w, r8.xyzx, r9.xyzx
    let t636 = saturate(select(r9.xyz, vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), (r5i.www != vec3<i32>(0i))));
    r8i.x = bitcast<i32>(t636.x);
    r8i.y = bitcast<i32>(t636.y);
    r8i.z = bitcast<i32>(t636.z);
    // 924: mad r6.xyz, r7.xyzx, r6.xyzx, r8.xyzx
    let t637 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r6i.x = bitcast<i32>(t637.x);
    r6i.y = bitcast<i32>(t637.y);
    r6i.z = bitcast<i32>(t637.z);
    // 925: add r6.xyz, r6.xyzx, r13.xyzx
    let t638 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r6i.x = bitcast<i32>(t638.x);
    r6i.y = bitcast<i32>(t638.y);
    r6i.z = bitcast<i32>(t638.z);
    // 926: min r0.w, r11.w, l(1.00000000e+00)
    let t639 = min(bitcast<f32>(r11i.w), 1.0);
    r0i.w = bitcast<i32>(t639);
    // 927: max r0.w, r0.w, l(9.80000019e-01)
    let t640 = max(bitcast<f32>(r0i.w), 0.98);
    r0i.w = bitcast<i32>(t640);
    // 928: max r6.xyz, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t641 = max(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r6i.x = bitcast<i32>(t641.x);
    r6i.y = bitcast<i32>(t641.y);
    r6i.z = bitcast<i32>(t641.z);
    // 929: min r6.xyz, r0.w, r6.xyzx
    let t642 = min(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t642.x);
    r6i.y = bitcast<i32>(t642.y);
    r6i.z = bitcast<i32>(t642.z);
    // 930: mad r5.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r11.xyzx
    let t643 = r5.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r11.xyz;
    r5.x = t643.x;
    r5.y = t643.y;
    r5.z = t643.z;
    // 931: dp3 r0.w, r5.xyzx, r5.xyzx
    let t644 = dot(r5.xyz, r5.xyz);
    r0i.w = bitcast<i32>(t644);
    // 932: max r0.w, r0.w, l(1.17549435e-38)
    let t645 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t645);
    // 933: rsq r0.w, r0.w
    let t646 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t646);
    // 934: mul r5.xyz, r0.w, r5.xyzx
    let t647 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz;
    r5.x = t647.x;
    r5.y = t647.y;
    r5.z = t647.z;
    // 935: dp3 r0.w, -r5.xyzx, r1.xyzx
    let t648 = dot((-r5.xyz), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t648);
    // 936: dp3 r3.y, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t649 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.y = bitcast<i32>(t649);
    // 937: add r5.xyz, r3.y, -cb0[7].xyzx
    let t650 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + (-ac_light_color().xyz);
    r5.x = t650.x;
    r5.y = t650.y;
    r5.z = t650.z;
    // 938: mad_sat r5.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t651 = saturate(r5.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r5.x = t651.x;
    r5.y = t651.y;
    r5.z = t651.z;
    // 939: mad r4.xyz, r4.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t652 = r4.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t652.x;
    r4.y = t652.y;
    r4.z = t652.z;
    // 940: dp3 r3.y, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t653 = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.y = bitcast<i32>(t653);
    // 941: add r7.xyz, -r4.xyzx, r3.y
    let t654 = (-r4.xyz) + vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y));
    r7i.x = bitcast<i32>(t654.x);
    r7i.y = bitcast<i32>(t654.y);
    r7i.z = bitcast<i32>(t654.z);
    // 942: add_sat r4.xyz, r4.xyzx, -r7.xyzx
    let t655 = saturate(r4.xyz + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))));
    r4.x = t655.x;
    r4.y = t655.y;
    r4.z = t655.z;
    // 943: dp3 r1.x, v9.xyzx, r1.xyzx
    let t656 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t656);
    // 944: add_sat r0.w, r0.w, l(2.50000000e-01)
    let t657 = saturate(bitcast<f32>(r0i.w) + 0.25);
    r0i.w = bitcast<i32>(t657);
    // 945: mul r0.w, r0.w, cb4[20].z
    let t658 = bitcast<f32>(r0i.w) * m.ext[20].z;
    r0i.w = bitcast<i32>(t658);
    // 946: mul r5.xyz, r5.xyzx, r0.w
    let t659 = r5.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r5.x = t659.x;
    r5.y = t659.y;
    r5.z = t659.z;
    // 947: mul r4.xyz, r4.xyzx, r5.xyzx
    let t660 = r4.xyz * r5.xyz;
    r4.x = t660.x;
    r4.y = t660.y;
    r4.z = t660.z;
    // 948: max r0.w, r13.w, r1.x
    let t661 = max(bitcast<f32>(r13i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t661);
    // 949: add r0.w, r0.w, l(5.00000000e-01)
    let t662 = bitcast<f32>(r0i.w) + 0.5;
    r0i.w = bitcast<i32>(t662);
    // 950: add_sat r0.w, -r0.w, l(1.00000000e+00)
    let t663 = saturate((-bitcast<f32>(r0i.w)) + 1.0);
    r0i.w = bitcast<i32>(t663);
    // 951: mul r0.w, r0.w, r10.w
    let t664 = bitcast<f32>(r0i.w) * r10.w;
    r0i.w = bitcast<i32>(t664);
    // 952: mad r1.xyz, r4.xyzx, r0.w, r6.xyzx
    let t665 = r4.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r1i.x = bitcast<i32>(t665.x);
    r1.y = t665.y;
    r1i.z = bitcast<i32>(t665.z);
    // 953: mul r4.x, cb4[17].w, l(1.00001001e+00)
    r4.x = m.ext[17].w * 1.00001;
    // 954: mad r0.w, cb4[17].z, l(8.00000012e-01), l(2.00000003e-01)
    let t666 = m.ext[17].z * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t666);
    // 955: add r5.xyz, -r2.xyzx, cb4[16].xyzx
    let t667 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + m.ext[16].xyz;
    r5.x = t667.x;
    r5.y = t667.y;
    r5.z = t667.z;
    // 956: mad r5.xyz, r0.w, r5.xyzx, r2.xyzx
    let t668 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r5.x = t668.x;
    r5.y = t668.y;
    r5.z = t668.z;
    // 957: max r5.xyz, r5.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t669 = max(r5.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r5.x = t669.x;
    r5.y = t669.y;
    r5.z = t669.z;
    // 958: min r5.xyz, r5.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t670 = min(r5.xyz, vec3<f32>(0.95, 0.95, 0.95));
    r5.x = t670.x;
    r5.y = t670.y;
    r5.z = t670.z;
    // 959: mul r0.w, cb4[24].z, cb4[24].y
    let t671 = m.color1.z * m.color1.y;
    r0i.w = bitcast<i32>(t671);
    // 960: mul r0.w, r0.w, cb4[24].w
    let t672 = bitcast<f32>(r0i.w) * m.color1.w;
    r0i.w = bitcast<i32>(t672);
    // 961: mul r3.y, r0.w, l(3.49999994e-01)
    let t673 = bitcast<f32>(r0i.w) * 0.35;
    r3i.y = bitcast<i32>(t673);
    // 962: mad r0.w, r0.w, l(3.90000010e+00), l(1.00000001e-01)
    let t674 = bitcast<f32>(r0i.w) * 3.9 + 0.1;
    r0i.w = bitcast<i32>(t674);
    // 963: mad r0.w, r12.x, r0.w, r3.y
    let t675 = r12.x * bitcast<f32>(r0i.w) + bitcast<f32>(r3i.y);
    r0i.w = bitcast<i32>(t675);
    // 964: add r0.w, r0.w, l(-3.49999994e-01)
    let t676 = bitcast<f32>(r0i.w) + -0.35;
    r0i.w = bitcast<i32>(t676);
    // 965: max r0.w, r0.w, l(0.00000000e+00)
    let t677 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t677);
    // 966: min r0.w, r0.w, l(8.99999976e-01)
    let t678 = min(bitcast<f32>(r0i.w), 0.9);
    r0i.w = bitcast<i32>(t678);
    // 967: min r0.w, r0.w, cb4[20].w
    let t679 = min(bitcast<f32>(r0i.w), m.ext[20].w);
    r0i.w = bitcast<i32>(t679);
    // 968: add r5.xyz, -r1.xyzx, r5.xyzx
    let t680 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + r5.xyz;
    r5.x = t680.x;
    r5.y = t680.y;
    r5.z = t680.z;
    // 969: mad r1.xyz, r0.w, r5.xyzx, r1.xyzx
    let t681 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t681.x);
    r1.y = t681.y;
    r1i.z = bitcast<i32>(t681.z);
    // 970: add r5.xyz, -r1.xyzx, r2.xyzx
    let t682 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r5.x = t682.x;
    r5.y = t682.y;
    r5.z = t682.z;
    // 971: mad r1.xyz, cb4[21].x, r5.xyzx, r1.xyzx
    let t683 = m.ext[21].xxx * r5.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t683.x);
    r1.y = t683.y;
    r1i.z = bitcast<i32>(t683.z);
    // 972: add r0.w, -r12.z, l(1.00000000e+00)
    let t684 = (-r12.z) + 1.0;
    r0i.w = bitcast<i32>(t684);
    // 973: mad r0.w, cb4[21].y, r0.w, r12.z
    let t685 = m.ext[21].y * bitcast<f32>(r0i.w) + r12.z;
    r0i.w = bitcast<i32>(t685);
    // 974: mad r3.yz, cb0[19].x, cb4[21].zzwz, v5.xxyx
    let t686 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).xx * m.ext[21].zw + v5.xy;
    r3i.y = bitcast<i32>(t686.x);
    r3i.z = bitcast<i32>(t686.y);
    // 975: sample_indexable(texture2d) r3.y, r3.yzyy, t13.yxzw, s14
    let t687 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec4<f32>(1.0)).x;
    r3i.y = bitcast<i32>(t687);
    // 976: min r0.w, r0.w, r3.y
    let t688 = min(bitcast<f32>(r0i.w), bitcast<f32>(r3i.y));
    r0i.w = bitcast<i32>(t688);
    // 977: dp3 r3.y, r2.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t689 = dot(vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r3i.y = bitcast<i32>(t689);
    // 978: mad r3.y, r3.y, l(-6.00000000e+00), l(1.00000000e+01)
    let t690 = bitcast<f32>(r3i.y) * -6.0 + 10.0;
    r3i.y = bitcast<i32>(t690);
    // 979: mad r3.y, cb4[22].x, r3.y, l(1.00000000e+00)
    let t691 = m.ext[22].x * bitcast<f32>(r3i.y) + 1.0;
    r3i.y = bitcast<i32>(t691);
    // 980: max r3.y, r3.y, l(1.00000000e+00)
    let t692 = max(bitcast<f32>(r3i.y), 1.0);
    r3i.y = bitcast<i32>(t692);
    // 981: min r3.y, r3.y, l(9.90000000e+01)
    let t693 = min(bitcast<f32>(r3i.y), 99.0);
    r3i.y = bitcast<i32>(t693);
    // 982: mul r2.xyz, r2.xyzx, r3.y
    let t694 = vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y));
    r2.x = t694.x;
    r2i.y = bitcast<i32>(t694.y);
    r2.z = t694.z;
    // 983: mul_sat r3.y, cb4[22].x, l(9.99824047e+00)
    let t695 = saturate(m.ext[22].x * 9.99824);
    r3i.y = bitcast<i32>(t695);
    // 984: mul r3.z, r3.y, l(7.73993805e-02)
    let t696 = bitcast<f32>(r3i.y) * 0.07739938;
    r3i.z = bitcast<i32>(t696);
    // 985: add r4.y, r3.y, l(5.49999997e-02)
    r4.y = bitcast<f32>(r3i.y) + 0.055;
    // 986: mul r4.y, r4.y, l(9.47867334e-01)
    r4.y = r4.y * 0.94786733;
    // 987: log r4.y, r4.y
    r4.y = log2(r4.y);
    // 988: mul r4.y, r4.y, l(2.40000010e+00)
    r4.y = r4.y * 2.4;
    // 989: exp r4.y, r4.y
    r4.y = exp2(r4.y);
    // 990: ge r3.y, l(4.04499993e-02), r3.y
    r3i.y = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r3i.y));
    // 991: movc r3.y, r3.y, r3.z, r4.y
    r3i.y = select(bitcast<i32>(r4.y), r3i.z, (r3i.y != i32(0i)));
    // 992: mul r3.y, r0.w, r3.y
    let t697 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t697);
    // 993: mad r2.xyz, r0.w, r2.xyzx, -r1.xyzx
    let t698 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) + (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r2.x = t698.x;
    r2i.y = bitcast<i32>(t698.y);
    r2.z = t698.z;
    // 994: mad o0.xyz, r3.y, r2.xyzx, r1.xyzx
    let t699 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    o0.x = t699.x;
    o0.y = t699.y;
    o0.z = t699.z;
    // 995: mul r0.xw, r0.xxxy, cb0[22].xxxy
    let t700 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t700.x);
    r0i.w = bitcast<i32>(t700.y);
    // 996: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 997: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t701 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t701);
    // 998: movc r0.y, r1.x, r0.y, r0.w
    r0i.y = select(r0i.w, r0i.y, (r1i.x != i32(0i)));
    // 999: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t702 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t702.x);
    r0i.y = bitcast<i32>(t702.y);
    // 1000: ge r0.w, r0.x, -r0.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1001: frc r0.x, |r0.x|
    let t703 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t703);
    // 1002: movc r0.x, r0.w, r0.x, -r0.x
    let t704 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.w != i32(0i)));
    r0i.x = bitcast<i32>(t704);
    // 1003: ge r0.w, r0.y, -r0.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1004: frc r0.y, |r0.y|
    let t705 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t705);
    // 1005: movc r0.y, r0.w, r0.y, -r0.y
    let t706 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.w != i32(0i)));
    r0i.y = bitcast<i32>(t706);
    // 1006: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t707 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t707.x);
    r0i.y = bitcast<i32>(t707.y);
    // 1007: ftoi r0.xy, r0.xyxx
    let t708 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t708.x;
    r0i.y = t708.y;
    // 1008: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1009: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1010: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t709 = 0.0625 * ac_acs_alpha_glow_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t709);
    // 1011: mov_sat r4.x, r4.x
    r4.x = saturate(r4.x);
    // 1012: ge r0.y, r4.x, r0.x
    r0i.y = select(i32(0i), i32(-1i), r4.x >= bitcast<f32>(r0i.x));
    // 1013: max r0.w, r1.w, r3.x
    let t710 = max(r1.w, r3.x);
    r0i.w = bitcast<i32>(t710);
    // 1014: max r0.z, r0.z, r0.w
    r0.z = max(r0.z, bitcast<f32>(r0i.w));
    // 1015: max r0.z, r4.w, r0.z
    r0.z = max(r4.w, r0.z);
    // 1016: mad r0.z, -r2.w, r3.w, r0.z
    r0.z = (-bitcast<f32>(r2i.w)) * bitcast<f32>(r3i.w) + r0.z;
    // 1017: mad r0.z, cb4[18].y, r0.z, r4.w
    r0.z = m.ext[18].y * r0.z + r4.w;
    // 1018: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t711 = saturate(r0.z * 1.00001);
    r0i.w = bitcast<i32>(t711);
    // 1019: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1020: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t712 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t712.x;
    r0i.y = t712.y;
    // 1021: add r0.x, -r0.z, r0.x
    let t713 = (-r0.z) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t713);
    // 1022: mad r0.x, cb4[22].y, r0.x, r0.z
    let t714 = m.ext[22].y * bitcast<f32>(r0i.x) + r0.z;
    r0i.x = bitcast<i32>(t714);
    // 1023: min r0.x, r0.x, r0.z
    let t715 = min(bitcast<f32>(r0i.x), r0.z);
    r0i.x = bitcast<i32>(t715);
    // 1024: mul r0.x, r0.x, cb4[18].w
    let t716 = bitcast<f32>(r0i.x) * m.ext[18].w;
    r0i.x = bitcast<i32>(t716);
    // 1025: min r0.x, r0.x, r0.y
    let t717 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t717);
    // 1026: add r0.y, r0.x, l(-8.99999961e-03)
    let t718 = bitcast<f32>(r0i.x) + -0.009;
    r0i.y = bitcast<i32>(t718);
    // 1027: round_pi r0.y, r0.y
    let t719 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t719);
    // 1028: min r0.x, r0.y, r0.x
    let t720 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t720);
    // 1029: add r0.y, -r8.w, r0.x
    let t721 = (-r8.w) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t721);
    // 1030: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 1031: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 1032: mov o0.w, r0.x
    let t722 = bitcast<f32>(r0i.x);
    o0.w = t722;
    // 1033: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs_alpha_glow(i, front, ac_main_shadow(i));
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
const ac_acs_alpha_glow_line_icb = array<vec4<f32>, 16>(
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
fn ac_acs_alpha_glow_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t228 = 0.0625 * ac_acs_alpha_glow_line_icb[r0i.y + 0].x;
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
const ac_acs_alpha_glow_cut_icb = array<vec4<f32>, 16>(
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
fn ac_acs_alpha_glow_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t61 = 0.0625 * ac_acs_alpha_glow_cut_icb[r0i.z + 0].x;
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
    _ = ac_acs_alpha_glow_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_alpha_glow_line(i, false, ac_main_shadow(i));
}
