// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/acs_alpha, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_acs_alpha_icb = array<vec4<f32>, 19>(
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
fn ac_acs_alpha(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r12.x = t189.x;
    r12.y = t189.y;
    r12i.z = bitcast<i32>(t189.z);
    // 355: mad r12.xyz, r6.z, r12.xyzx, r1.xyzx
    let t190 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(r12.x, r12.y, bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r12.x = t190.x;
    r12.y = t190.y;
    r12i.z = bitcast<i32>(t190.z);
    // 356: dp3 r6.z, r12.xyzx, r5.xyzx
    let t191 = dot(vec3<f32>(r12.x, r12.y, bitcast<f32>(r12i.z)), r5.xyz);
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
    // 360: max r12.xy, cb4[19].zyzz, l(1.00000005e-03, 1.09999999e-02, 0.00000000e+00, 0.00000000e+00)
    let t195 = max(m.ext[19].zy, vec2<f32>(0.001, 0.011));
    r12.x = t195.x;
    r12.y = t195.y;
    // 361: min r12.xy, r12.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t196 = min(r12.xy, vec2<f32>(1.0, 1.0));
    r12.x = t196.x;
    r12.y = t196.y;
    // 362: mul r7.w, r8.w, r12.x
    let t197 = r8.w * r12.x;
    r7i.w = bitcast<i32>(t197);
    // 363: mul r9.w, r7.w, cb4[4].z
    r9.w = bitcast<f32>(r7i.w) * m.ext[4].z;
    // 364: mov_sat r9.w, r9.w
    r9.w = saturate(r9.w);
    // 365: add r9.w, -r9.w, l(1.00000000e+00)
    r9.w = (-r9.w) + 1.0;
    // 366: mul r6.w, r6.w, r9.w
    let t198 = bitcast<f32>(r6i.w) * r9.w;
    r6i.w = bitcast<i32>(t198);
    // 367: mul r6.w, r6.w, l(9.52381015e-01)
    let t199 = bitcast<f32>(r6i.w) * 0.952381;
    r6i.w = bitcast<i32>(t199);
    // 368: sample_c_lz_indexable(texture2d) r10.w, v4.xyxx, t13.x, s0, v4.z
    r10.w = ac_shadow;
    // 369: add r11.w, -cb3[27].x, l(1.00000000e+00)
    let t200 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r11i.w = bitcast<i32>(t200);
    // 370: mad r10.w, r10.w, cb3[27].x, r11.w
    r10.w = r10.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r11i.w);
    // 371: ge r11.w, l(0.00000000e+00), v4.z
    r11i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 372: ge r12.z, v4.z, l(1.00000000e+00)
    r12i.z = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 373: or r11.w, r11.w, r12.z
    r11i.w = r11i.w | r12i.z;
    // 374: movc r10.w, r11.w, l(1.00000000e+00), r10.w
    r10.w = select(r10.w, 1.0, (r11i.w != i32(0i)));
    // 375: mul r10.w, r10.w, cb2[11].z
    r10.w = r10.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 376: sample_indexable(texture2d) r6.w, r6.w, t12.xzwy, s12
    let t201 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), 0.0).y;
    r6i.w = bitcast<i32>(t201);
    // 377: div r0.xy, r0.xyxx, v1.w
    let t202 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t202.x);
    r0i.y = bitcast<i32>(t202.y);
    // 378: min r11.w, cb0[11].x, cb2[11].y
    let t203 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r11i.w = bitcast<i32>(t203);
    // 379: ftoi r11.w, r11.w
    r11i.w = i32(bitcast<f32>(r11i.w));
    // 380: add r13.xyz, v2.xyzx, -cb0[20].xyzx
    let t204 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r13i.x = bitcast<i32>(t204.x);
    r13i.y = bitcast<i32>(t204.y);
    r13i.z = bitcast<i32>(t204.z);
    // 381: dp3 r12.z, r13.xyzx, r13.xyzx
    let t205 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r12i.z = bitcast<i32>(t205);
    // 382: mad_sat r12.z, r12.z, cb3[31].x, cb3[31].y
    let t206 = saturate(bitcast<f32>(r12i.z) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r12i.z = bitcast<i32>(t206);
    // 383: mov r13.xyz, l(0, 0, 0, 0)
    let t207 = vec3<i32>(0i, 0i, 0i);
    r13i.x = t207.x;
    r13i.y = t207.y;
    r13i.z = t207.z;
    // 384: mov r12.w, l(0)
    r12i.w = 0i;
    // 385: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 386: uge r13.w, r12.w, r11.w
        r13i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r11i.w));
        // 387: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 388: ushr r13.w, r12.w, l(2)
        r13i.w = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 389: and r14.x, r12.w, l(3)
        r14i.x = r12i.w & 3i;
        // 390: dp4 r13.w, cb2[r13.w + 12].xyzw, icb[r14.x + 0].xyzw
        let t208 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_acs_alpha_icb[r14i.x + 0].xyzw);
        r13i.w = bitcast<i32>(t208);
        // 391: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 392: mad r14.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t209 = (-v2.xyz) * ac_add_light(i, r13i.w, 0).www + ac_add_light(i, r13i.w, 0).xyz;
        r14i.x = bitcast<i32>(t209.x);
        r14i.y = bitcast<i32>(t209.y);
        r14i.z = bitcast<i32>(t209.z);
        // 393: dp3 r14.w, r14.xyzx, r14.xyzx
        let t210 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r14i.w = bitcast<i32>(t210);
        // 394: max r14.w, r14.w, l(6.10351563e-05)
        let t211 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t211);
        // 395: rsq r15.x, r14.w
        let t212 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.x = bitcast<i32>(t212);
        // 396: mul r14.xyz, r14.xyzx, r15.x
        let t213 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x));
        r14i.x = bitcast<i32>(t213.x);
        r14i.y = bitcast<i32>(t213.y);
        r14i.z = bitcast<i32>(t213.z);
        // 397: rcp r15.x, r14.w
        let t214 = 1.0 / bitcast<f32>(r14i.w);
        r15i.x = bitcast<i32>(t214);
        // 398: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t215 = bitcast<f32>(r14i.w) * ac_add_light(i, r13i.w, 512).x;
        r14i.w = bitcast<i32>(t215);
        // 399: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t216 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t216);
        // 400: max r14.w, r14.w, l(0.00000000e+00)
        let t217 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t217);
        // 401: mul r14.w, r14.w, r14.w
        let t218 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t218);
        // 402: mul r14.w, r14.w, r15.x
        let t219 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t219);
        // 403: dp3 r15.x, cb1[r13.w + 768].xyzx, r14.xyzx
        let t220 = dot(ac_add_light(i, r13i.w, 768).xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r15i.x = bitcast<i32>(t220);
        // 404: mad_sat r15.x, r15.x, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t221 = saturate(bitcast<f32>(r15i.x) * ac_add_light(i, r13i.w, 512).z + ac_add_light(i, r13i.w, 512).w);
        r15i.x = bitcast<i32>(t221);
        // 405: mul r15.x, r15.x, r15.x
        let t222 = bitcast<f32>(r15i.x) * bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t222);
        // 406: mul r14.w, r14.w, r15.x
        let t223 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t223);
        // 407: ftoi r15.x, cb3[r13.w + 33].w
        r15i.x = i32(ac_add_shadow(r13i.w, 33).w);
        // 408: ige r15.y, r15.x, l(0)
        r15i.y = select(i32(0i), i32(-1i), r15i.x >= 0i);
        // 409: if_nz r15.y
        if (r15i.y != 0i) {
            // 410: ne r15.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r15i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.w, 33).z);
            // 411: if_nz r15.y
            if (r15i.y != 0i) {
                // 412: ge r15.yzw, |r14.zzzy|, |r14.xxyx|
                let t224 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))) >= abs(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))));
                r15i.y = t224.x;
                r15i.z = t224.y;
                r15i.w = t224.z;
                // 413: and r15.y, r15.z, r15.y
                r15i.y = r15i.z & r15i.y;
                // 414: lt r16.xyz, -r14.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t225 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t225.x;
                r16i.y = t225.y;
                r16i.z = t225.z;
                // 415: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t226 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t226.x;
                r16i.y = t226.y;
                // 416: and r15.z, r16.z, l(1065353216)
                r15i.z = r16i.z & 1065353216i;
                // 417: movc r15.z, r15.w, r16.y, r15.z
                r15i.z = select(r15i.z, r16i.y, (r15i.w != i32(0i)));
                // 418: movc r15.y, r15.y, r16.x, r15.z
                r15i.y = select(r15i.z, r16i.x, (r15i.y != i32(0i)));
                // 419: round_z r15.z, cb3[r13.w + 33].w
                let t227 = trunc(ac_add_shadow(r13i.w, 33).w);
                r15i.z = bitcast<i32>(t227);
                // 420: add r15.y, r15.y, r15.z
                let t228 = bitcast<f32>(r15i.y) + bitcast<f32>(r15i.z);
                r15i.y = bitcast<i32>(t228);
                // 421: ftoi r15.x, r15.y
                r15i.x = i32(bitcast<f32>(r15i.y));
                // 422: endif
            }
            // 423: ishl r15.x, r15.x, l(2)
            r15i.x = r15i.x << (bitcast<u32>(2i) & u32(31u));
            // 424: mul r16.xyzw, v2.y, cb3[r15.x + 290].xyzw
            let t229 = v2.yyyy * ac_add_shadow(r15i.x, 290).xyzw;
            r16i.x = bitcast<i32>(t229.x);
            r16i.y = bitcast<i32>(t229.y);
            r16i.z = bitcast<i32>(t229.z);
            r16.w = t229.w;
            // 425: mad r16.xyzw, cb3[r15.x + 289].xyzw, v2.x, r16.xyzw
            let t230 = ac_add_shadow(r15i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t230.x);
            r16i.y = bitcast<i32>(t230.y);
            r16i.z = bitcast<i32>(t230.z);
            r16.w = t230.w;
            // 426: mad r16.xyzw, cb3[r15.x + 291].xyzw, v2.z, r16.xyzw
            let t231 = ac_add_shadow(r15i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t231.x);
            r16i.y = bitcast<i32>(t231.y);
            r16i.z = bitcast<i32>(t231.z);
            r16.w = t231.w;
            // 427: add r15.xyzw, r16.xyzw, cb3[r15.x + 292].xyzw
            let t232 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + ac_add_shadow(r15i.x, 292).xyzw;
            r15i.x = bitcast<i32>(t232.x);
            r15i.y = bitcast<i32>(t232.y);
            r15i.z = bitcast<i32>(t232.z);
            r15i.w = bitcast<i32>(t232.w);
            // 428: div r15.xyz, r15.xyzx, r15.w
            let t233 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t233.x);
            r15i.y = bitcast<i32>(t233.y);
            r15i.z = bitcast<i32>(t233.z);
            // 429: sample_c_lz_indexable(texture2d) r15.x, r15.xyxx, t14.x, s0, r15.z
            let t234 = 1.0;
            r15i.x = bitcast<i32>(t234);
            // 430: add r15.y, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t235 = 1.0 + (-ac_add_shadow(r13i.w, 33).x);
            r15i.y = bitcast<i32>(t235);
            // 431: mad r15.x, r15.x, cb3[r13.w + 33].x, r15.y
            let t236 = bitcast<f32>(r15i.x) * ac_add_shadow(r13i.w, 33).x + bitcast<f32>(r15i.y);
            r15i.x = bitcast<i32>(t236);
            // 432: ge r15.y, l(0.00000000e+00), r15.z
            r15i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r15i.z));
            // 433: ge r15.z, r15.z, l(1.00000000e+00)
            r15i.z = select(i32(0i), i32(-1i), bitcast<f32>(r15i.z) >= 1.0);
            // 434: or r15.y, r15.z, r15.y
            r15i.y = r15i.z | r15i.y;
            // 435: movc r15.x, r15.y, l(1.00000000e+00), r15.x
            r15i.x = select(r15i.x, bitcast<i32>(1.0), (r15i.y != i32(0i)));
            // 436: else
        } else {
            // 437: mov r15.x, l(1.00000000e+00)
            r15i.x = bitcast<i32>(1.0);
            // 438: endif
        }
        // 439: add r15.y, -r15.x, l(1.00000000e+00)
        let t237 = (-bitcast<f32>(r15i.x)) + 1.0;
        r15i.y = bitcast<i32>(t237);
        // 440: mad r15.x, r12.z, r15.y, r15.x
        let t238 = bitcast<f32>(r12i.z) * bitcast<f32>(r15i.y) + bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t238);
        // 441: and r15.y, cb2[10].x, cb1[r13.w + 1280].x
        r15i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.w, 1280).x);
        // 442: mul r14.w, r14.w, r15.x
        let t239 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t239);
        // 443: mul r15.xzw, r14.w, cb1[r13.w + 256].xxyz
        let t240 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * ac_add_light(i, r13i.w, 256).xyz;
        r15i.x = bitcast<i32>(t240.x);
        r15i.z = bitcast<i32>(t240.y);
        r15i.w = bitcast<i32>(t240.z);
        // 444: dp3_sat r13.w, r5.xyzx, r14.xyzx
        let t241 = saturate(dot(r5.xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))));
        r13i.w = bitcast<i32>(t241);
        // 445: mad r14.xyz, r15.xzwx, r13.w, r13.xyzx
        let t242 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r14i.x = bitcast<i32>(t242.x);
        r14i.y = bitcast<i32>(t242.y);
        r14i.z = bitcast<i32>(t242.z);
        // 446: movc r13.xyz, r15.y, r14.xyzx, r13.xyzx
        let t243 = select(r13i.xyz, r14i.xyz, (r15i.yyy != vec3<i32>(0i)));
        r13i.x = t243.x;
        r13i.y = t243.y;
        r13i.z = t243.z;
        // 447: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 448: endloop
    }
    // 449: mov r14.xyz, l(0, 0, 0, 0)
    let t244 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t244.x;
    r14i.y = t244.y;
    r14i.z = t244.z;
    // 450: mov r12.w, l(0)
    r12i.w = 0i;
    // 451: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 452: uge r13.w, r12.w, r11.w
        r13i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r11i.w));
        // 453: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 454: ushr r13.w, r12.w, l(2)
        r13i.w = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 455: and r14.w, r12.w, l(3)
        r14i.w = r12i.w & 3i;
        // 456: dp4 r13.w, cb2[r13.w + 12].xyzw, icb[r14.w + 0].xyzw
        let t245 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_acs_alpha_icb[r14i.w + 0].xyzw);
        r13i.w = bitcast<i32>(t245);
        // 457: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 458: mad r15.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t246 = (-v2.xyz) * ac_add_light(i, r13i.w, 0).www + ac_add_light(i, r13i.w, 0).xyz;
        r15i.x = bitcast<i32>(t246.x);
        r15i.y = bitcast<i32>(t246.y);
        r15i.z = bitcast<i32>(t246.z);
        // 459: dp3 r14.w, r15.xyzx, r15.xyzx
        let t247 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r14i.w = bitcast<i32>(t247);
        // 460: max r14.w, r14.w, l(6.10351563e-05)
        let t248 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t248);
        // 461: rsq r15.w, r14.w
        let t249 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.w = bitcast<i32>(t249);
        // 462: mul r15.xyz, r15.w, r15.xyzx
        let t250 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r15i.x = bitcast<i32>(t250.x);
        r15i.y = bitcast<i32>(t250.y);
        r15i.z = bitcast<i32>(t250.z);
        // 463: rcp r15.w, r14.w
        let t251 = 1.0 / bitcast<f32>(r14i.w);
        r15i.w = bitcast<i32>(t251);
        // 464: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t252 = bitcast<f32>(r14i.w) * ac_add_light(i, r13i.w, 512).x;
        r14i.w = bitcast<i32>(t252);
        // 465: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t253 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t253);
        // 466: max r14.w, r14.w, l(0.00000000e+00)
        let t254 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t254);
        // 467: mul r14.w, r14.w, r14.w
        let t255 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t255);
        // 468: mul r14.w, r14.w, r15.w
        let t256 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t256);
        // 469: dp3 r15.w, cb1[r13.w + 768].xyzx, r15.xyzx
        let t257 = dot(ac_add_light(i, r13i.w, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r15i.w = bitcast<i32>(t257);
        // 470: mad_sat r15.w, r15.w, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t258 = saturate(bitcast<f32>(r15i.w) * ac_add_light(i, r13i.w, 512).z + ac_add_light(i, r13i.w, 512).w);
        r15i.w = bitcast<i32>(t258);
        // 471: mul r15.w, r15.w, r15.w
        let t259 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t259);
        // 472: mul r14.w, r14.w, r15.w
        let t260 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t260);
        // 473: ftoi r15.w, cb3[r13.w + 33].w
        r15i.w = i32(ac_add_shadow(r13i.w, 33).w);
        // 474: ige r16.x, r15.w, l(0)
        r16i.x = select(i32(0i), i32(-1i), r15i.w >= 0i);
        // 475: if_nz r16.x
        if (r16i.x != 0i) {
            // 476: ne r16.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r16i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.w, 33).z);
            // 477: if_nz r16.x
            if (r16i.x != 0i) {
                // 478: ge r16.xyz, |r15.zzyz|, |r15.xyxx|
                let t261 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.x = t261.x;
                r16i.y = t261.y;
                r16i.z = t261.z;
                // 479: and r16.x, r16.y, r16.x
                r16i.x = r16i.y & r16i.x;
                // 480: lt r17.xyz, -r15.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t262 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t262.x;
                r17i.y = t262.y;
                r17i.z = t262.z;
                // 481: movc r16.yw, r17.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t263 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r16i.y = t263.x;
                r16.w = bitcast<f32>(t263.y);
                // 482: and r17.x, r17.z, l(1065353216)
                r17i.x = r17i.z & 1065353216i;
                // 483: movc r16.z, r16.z, r16.w, r17.x
                r16i.z = select(r17i.x, bitcast<i32>(r16.w), (r16i.z != i32(0i)));
                // 484: movc r16.x, r16.x, r16.y, r16.z
                r16i.x = select(r16i.z, r16i.y, (r16i.x != i32(0i)));
                // 485: round_z r16.y, cb3[r13.w + 33].w
                let t264 = trunc(ac_add_shadow(r13i.w, 33).w);
                r16i.y = bitcast<i32>(t264);
                // 486: add r16.x, r16.x, r16.y
                let t265 = bitcast<f32>(r16i.x) + bitcast<f32>(r16i.y);
                r16i.x = bitcast<i32>(t265);
                // 487: ftoi r15.w, r16.x
                r15i.w = i32(bitcast<f32>(r16i.x));
                // 488: endif
            }
            // 489: ishl r15.w, r15.w, l(2)
            r15i.w = r15i.w << (bitcast<u32>(2i) & u32(31u));
            // 490: mul r16.xyzw, v2.y, cb3[r15.w + 290].xyzw
            let t266 = v2.yyyy * ac_add_shadow(r15i.w, 290).xyzw;
            r16i.x = bitcast<i32>(t266.x);
            r16i.y = bitcast<i32>(t266.y);
            r16i.z = bitcast<i32>(t266.z);
            r16.w = t266.w;
            // 491: mad r16.xyzw, cb3[r15.w + 289].xyzw, v2.x, r16.xyzw
            let t267 = ac_add_shadow(r15i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t267.x);
            r16i.y = bitcast<i32>(t267.y);
            r16i.z = bitcast<i32>(t267.z);
            r16.w = t267.w;
            // 492: mad r16.xyzw, cb3[r15.w + 291].xyzw, v2.z, r16.xyzw
            let t268 = ac_add_shadow(r15i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t268.x);
            r16i.y = bitcast<i32>(t268.y);
            r16i.z = bitcast<i32>(t268.z);
            r16.w = t268.w;
            // 493: add r16.xyzw, r16.xyzw, cb3[r15.w + 292].xyzw
            let t269 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + ac_add_shadow(r15i.w, 292).xyzw;
            r16i.x = bitcast<i32>(t269.x);
            r16i.y = bitcast<i32>(t269.y);
            r16i.z = bitcast<i32>(t269.z);
            r16.w = t269.w;
            // 494: div r16.xyz, r16.xyzx, r16.w
            let t270 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / r16.www;
            r16i.x = bitcast<i32>(t270.x);
            r16i.y = bitcast<i32>(t270.y);
            r16i.z = bitcast<i32>(t270.z);
            // 495: sample_c_lz_indexable(texture2d) r15.w, r16.xyxx, t14.x, s0, r16.z
            let t271 = 1.0;
            r15i.w = bitcast<i32>(t271);
            // 496: add r16.x, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t272 = 1.0 + (-ac_add_shadow(r13i.w, 33).x);
            r16i.x = bitcast<i32>(t272);
            // 497: mad r15.w, r15.w, cb3[r13.w + 33].x, r16.x
            let t273 = bitcast<f32>(r15i.w) * ac_add_shadow(r13i.w, 33).x + bitcast<f32>(r16i.x);
            r15i.w = bitcast<i32>(t273);
            // 498: ge r16.x, l(0.00000000e+00), r16.z
            r16i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 499: ge r16.y, r16.z, l(1.00000000e+00)
            r16i.y = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 500: or r16.x, r16.y, r16.x
            r16i.x = r16i.y | r16i.x;
            // 501: movc r15.w, r16.x, l(1.00000000e+00), r15.w
            r15i.w = select(r15i.w, bitcast<i32>(1.0), (r16i.x != i32(0i)));
            // 502: else
        } else {
            // 503: mov r15.w, l(1.00000000e+00)
            r15i.w = bitcast<i32>(1.0);
            // 504: endif
        }
        // 505: add r16.x, -r15.w, l(1.00000000e+00)
        let t274 = (-bitcast<f32>(r15i.w)) + 1.0;
        r16i.x = bitcast<i32>(t274);
        // 506: mad r15.w, r12.z, r16.x, r15.w
        let t275 = bitcast<f32>(r12i.z) * bitcast<f32>(r16i.x) + bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t275);
        // 507: and r16.x, cb2[10].x, cb1[r13.w + 1280].x
        r16i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.w, 1280).x);
        // 508: mul r14.w, r14.w, r15.w
        let t276 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t276);
        // 509: mul r16.yzw, r14.w, cb1[r13.w + 256].xxyz
        let t277 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * ac_add_light(i, r13i.w, 256).xyz;
        r16i.y = bitcast<i32>(t277.x);
        r16i.z = bitcast<i32>(t277.y);
        r16.w = t277.z;
        // 510: dp3 r13.w, r15.xyzx, r5.xyzx
        let t278 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), r5.xyz);
        r13i.w = bitcast<i32>(t278);
        // 511: mad r13.w, r13.w, l(5.00000000e-01), l(5.00000000e-01)
        let t279 = bitcast<f32>(r13i.w) * 0.5 + 0.5;
        r13i.w = bitcast<i32>(t279);
        // 512: mad r15.xyz, r13.w, r16.yzwy, r14.xyzx
        let t280 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t280.x);
        r15i.y = bitcast<i32>(t280.y);
        r15i.z = bitcast<i32>(t280.z);
        // 513: movc r14.xyz, r16.x, r15.xyzx, r14.xyzx
        let t281 = select(r14i.xyz, r15i.xyz, (r16i.xxx != vec3<i32>(0i)));
        r14i.x = t281.x;
        r14i.y = t281.y;
        r14i.z = t281.z;
        // 514: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 515: endloop
    }
    // 516: add r14.xyz, -r13.xyzx, r14.xyzx
    let t282 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t282.x);
    r14i.y = bitcast<i32>(t282.y);
    r14i.z = bitcast<i32>(t282.z);
    // 517: mad r13.xyz, r14.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r13.xyzx
    let t283 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t283.x);
    r13i.y = bitcast<i32>(t283.y);
    r13i.z = bitcast<i32>(t283.z);
    // 518: log r14.xyz, r13.xyzx
    let t284 = log2(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r14i.x = bitcast<i32>(t284.x);
    r14i.y = bitcast<i32>(t284.y);
    r14i.z = bitcast<i32>(t284.z);
    // 519: mul r14.xyz, r14.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t285 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r14i.x = bitcast<i32>(t285.x);
    r14i.y = bitcast<i32>(t285.y);
    r14i.z = bitcast<i32>(t285.z);
    // 520: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t286 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r14i.x = bitcast<i32>(t286.x);
    r14i.y = bitcast<i32>(t286.y);
    r14i.z = bitcast<i32>(t286.z);
    // 521: min r14.xyz, r14.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t287 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r14i.x = bitcast<i32>(t287.x);
    r14i.y = bitcast<i32>(t287.y);
    r14i.z = bitcast<i32>(t287.z);
    // 522: mov_sat r13.xyz, r13.xyzx
    let t288 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t288.x);
    r13i.y = bitcast<i32>(t288.y);
    r13i.z = bitcast<i32>(t288.z);
    // 523: add r13.xyz, r14.xyzx, r13.xyzx
    let t289 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t289.x);
    r13i.y = bitcast<i32>(t289.y);
    r13i.z = bitcast<i32>(t289.z);
    // 524: dp3 r11.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t290 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t290);
    // 525: add r12.z, -r6.w, l(1.00000000e+00)
    let t291 = (-bitcast<f32>(r6i.w)) + 1.0;
    r12i.z = bitcast<i32>(t291);
    // 526: mad_sat r12.z, r10.w, r12.z, r11.w
    let t292 = saturate(r10.w * bitcast<f32>(r12i.z) + bitcast<f32>(r11i.w));
    r12i.z = bitcast<i32>(t292);
    // 527: add r14.xy, r12.z, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t293 = vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.z)) + vec2<f32>(-0.7, -0.3);
    r14i.x = bitcast<i32>(t293.x);
    r14i.y = bitcast<i32>(t293.y);
    // 528: mul_sat r14.xy, r14.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t294 = saturate(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r14i.x = bitcast<i32>(t294.x);
    r14i.y = bitcast<i32>(t294.y);
    // 529: mad r14.zw, r14.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t295 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14i.z = bitcast<i32>(t295.x);
    r14i.w = bitcast<i32>(t295.y);
    // 530: mul r14.xy, r14.xyxx, r14.xyxx
    let t296 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r14i.x = bitcast<i32>(t296.x);
    r14i.y = bitcast<i32>(t296.y);
    // 531: mul r14.xy, r14.xyxx, r14.zwzz
    let t297 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t297.x);
    r14i.y = bitcast<i32>(t297.y);
    // 532: min r14.xy, r14.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t298 = min(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)), vec2<f32>(1.0, 1.0));
    r14i.x = bitcast<i32>(t298.x);
    r14i.y = bitcast<i32>(t298.y);
    // 533: max r12.w, r6.w, r14.x
    let t299 = max(bitcast<f32>(r6i.w), bitcast<f32>(r14i.x));
    r12i.w = bitcast<i32>(t299);
    // 534: mad r15.xyz, r11.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t300 = r11.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r15i.x = bitcast<i32>(t300.x);
    r15i.y = bitcast<i32>(t300.y);
    r15i.z = bitcast<i32>(t300.z);
    // 535: max r15.xyz, r15.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t301 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r15i.x = bitcast<i32>(t301.x);
    r15i.y = bitcast<i32>(t301.y);
    r15i.z = bitcast<i32>(t301.z);
    // 536: min r15.xyz, r15.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t302 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r15i.x = bitcast<i32>(t302.x);
    r15i.y = bitcast<i32>(t302.y);
    r15i.z = bitcast<i32>(t302.z);
    // 537: add r15.xyz, r1.xyzx, r15.xyzx
    let t303 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t303.x);
    r15i.y = bitcast<i32>(t303.y);
    r15i.z = bitcast<i32>(t303.z);
    // 538: dp3 r13.w, r15.xyzx, r15.xyzx
    let t304 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r13i.w = bitcast<i32>(t304);
    // 539: max r13.w, r13.w, l(1.17549435e-38)
    let t305 = max(bitcast<f32>(r13i.w), 1.1754944e-38);
    r13i.w = bitcast<i32>(t305);
    // 540: rsq r13.w, r13.w
    let t306 = inverseSqrt(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t306);
    // 541: mul r15.xyz, r13.w, r15.xyzx
    let t307 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t307.x);
    r15i.y = bitcast<i32>(t307.y);
    r15i.z = bitcast<i32>(t307.z);
    // 542: dp3 r13.w, r9.xyzx, r15.xyzx
    let t308 = dot(r9.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r13i.w = bitcast<i32>(t308);
    // 543: add r15.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t309 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r15i.x = bitcast<i32>(t309.x);
    r15i.y = bitcast<i32>(t309.y);
    r15i.z = bitcast<i32>(t309.z);
    r15i.w = bitcast<i32>(t309.w);
    // 544: dp3 r14.z, r15.yzwy, r15.yzwy
    let t310 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r14i.z = bitcast<i32>(t310);
    // 545: sqrt r14.z, r14.z
    let t311 = sqrt(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t311);
    // 546: div_sat r14.z, r15.x, r14.z
    let t312 = saturate(bitcast<f32>(r15i.x) / bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t312);
    // 547: add r14.zw, r14.z, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t313 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) + vec2<f32>(-0.5000076, -0.7499962);
    r14i.z = bitcast<i32>(t313.x);
    r14i.w = bitcast<i32>(t313.y);
    // 548: mul r14.zw, r14.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t314 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r14i.z = bitcast<i32>(t314.x);
    r14i.w = bitcast<i32>(t314.y);
    // 549: mov_sat r14.z, r14.z
    let t315 = saturate(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t315);
    // 550: mul r15.x, r14.z, l(5.00000000e-01)
    let t316 = bitcast<f32>(r14i.z) * 0.5;
    r15i.x = bitcast<i32>(t316);
    // 551: max r14.w, r14.w, l(0.00000000e+00)
    let t317 = max(bitcast<f32>(r14i.w), 0.0);
    r14i.w = bitcast<i32>(t317);
    // 552: mad r14.z, -r14.z, l(5.00000000e-01), l(1.00000000e+00)
    let t318 = (-bitcast<f32>(r14i.z)) * 0.5 + 1.0;
    r14i.z = bitcast<i32>(t318);
    // 553: mad r14.z, r14.w, r14.z, r15.x
    let t319 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z) + bitcast<f32>(r15i.x);
    r14i.z = bitcast<i32>(t319);
    // 554: mul r14.w, r14.z, l(7.73993805e-02)
    let t320 = bitcast<f32>(r14i.z) * 0.07739938;
    r14i.w = bitcast<i32>(t320);
    // 555: add r15.x, r14.z, l(5.49999997e-02)
    let t321 = bitcast<f32>(r14i.z) + 0.055;
    r15i.x = bitcast<i32>(t321);
    // 556: mul r15.x, r15.x, l(9.47867334e-01)
    let t322 = bitcast<f32>(r15i.x) * 0.94786733;
    r15i.x = bitcast<i32>(t322);
    // 557: log r15.x, r15.x
    let t323 = log2(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t323);
    // 558: mul r15.x, r15.x, l(2.40000010e+00)
    let t324 = bitcast<f32>(r15i.x) * 2.4;
    r15i.x = bitcast<i32>(t324);
    // 559: exp r15.x, r15.x
    let t325 = exp2(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t325);
    // 560: ge r14.z, l(4.04499993e-02), r14.z
    r14i.z = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.z));
    // 561: movc r14.z, r14.z, r14.w, r15.x
    r14i.z = select(r15i.x, r14i.w, (r14i.z != i32(0i)));
    // 562: mad r14.w, -r14.z, l(-5.00000000e-01), r13.w
    let t326 = (-bitcast<f32>(r14i.z)) * -0.5 + bitcast<f32>(r13i.w);
    r14i.w = bitcast<i32>(t326);
    // 563: mad r15.x, -r14.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t327 = (-bitcast<f32>(r14i.z)) * -0.5 + 1.0;
    r15i.x = bitcast<i32>(t327);
    // 564: div r14.w, r14.w, r15.x
    let t328 = bitcast<f32>(r14i.w) / bitcast<f32>(r15i.x);
    r14i.w = bitcast<i32>(t328);
    // 565: add r15.x, r14.w, l(2.00000003e-01)
    let t329 = bitcast<f32>(r14i.w) + 0.2;
    r15i.x = bitcast<i32>(t329);
    // 566: mul r15.x, r15.x, l(7.69230783e-01)
    let t330 = bitcast<f32>(r15i.x) * 0.7692308;
    r15i.x = bitcast<i32>(t330);
    // 567: mul r14.w, r14.w, l(7.69230783e-01)
    let t331 = bitcast<f32>(r14i.w) * 0.7692308;
    r14i.w = bitcast<i32>(t331);
    // 568: max r15.yzw, r10.xxyz, l(0.00000000e+00, 9.99999978e-03, 9.99999978e-03, 9.99999978e-03)
    let t332 = max(r10.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r15i.y = bitcast<i32>(t332.x);
    r15i.z = bitcast<i32>(t332.y);
    r15i.w = bitcast<i32>(t332.z);
    // 569: min r15.yzw, r15.yyzw, l(0.00000000e+00, 9.99000000e+02, 9.99000000e+02, 9.99000000e+02)
    let t333 = min(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.y = bitcast<i32>(t333.x);
    r15i.z = bitcast<i32>(t333.y);
    r15i.w = bitcast<i32>(t333.z);
    // 570: dp3 r16.x, r15.yzwy, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t334 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.x = bitcast<i32>(t334);
    // 571: ge r16.y, r15.z, r15.w
    r16i.y = select(i32(0i), i32(-1i), bitcast<f32>(r15i.z) >= bitcast<f32>(r15i.w));
    // 572: and r16.y, r16.y, l(1065353216)
    r16i.y = r16i.y & 1065353216i;
    // 573: add r16.zw, -r15.wwwz, r15.zzzw
    let t335 = (-vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.z))) + vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r16i.z = bitcast<i32>(t335.x);
    r16.w = t335.y;
    // 574: mad r17.xy, r16.y, r16.zwzz, r15.wzww
    let t336 = vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)) * vec2<f32>(bitcast<f32>(r16i.z), r16.w) + vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.z));
    r17i.x = bitcast<i32>(t336.x);
    r17i.y = bitcast<i32>(t336.y);
    // 575: ge r16.y, r15.y, r17.x
    r16i.y = select(i32(0i), i32(-1i), bitcast<f32>(r15i.y) >= bitcast<f32>(r17i.x));
    // 576: and r16.y, r16.y, l(1065353216)
    r16i.y = r16i.y & 1065353216i;
    // 577: mov r17.z, r15.y
    r17i.z = r15i.y;
    // 578: add r18.xyz, -r17.xyzx, r17.zyxz
    let t337 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    r18.x = t337.x;
    r18.y = t337.y;
    r18.z = t337.z;
    // 579: mad r16.yzw, r16.y, r18.xxyz, r17.xxyz
    let t338 = vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)) * r18.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r16i.y = bitcast<i32>(t338.x);
    r16i.z = bitcast<i32>(t338.y);
    r16.w = t338.z;
    // 580: min r16.z, r16.z, r16.w
    let t339 = min(bitcast<f32>(r16i.z), r16.w);
    r16i.z = bitcast<i32>(t339);
    // 581: add r16.z, -r16.z, r16.y
    let t340 = (-bitcast<f32>(r16i.z)) + bitcast<f32>(r16i.y);
    r16i.z = bitcast<i32>(t340);
    // 582: add r16.y, r16.y, l(1.00000001e-10)
    let t341 = bitcast<f32>(r16i.y) + 1.0e-10;
    r16i.y = bitcast<i32>(t341);
    // 583: div r16.y, r16.z, r16.y
    let t342 = bitcast<f32>(r16i.z) / bitcast<f32>(r16i.y);
    r16i.y = bitcast<i32>(t342);
    // 584: mad r16.x, r16.x, l(-3.00000012e-01), l(3.00000012e-01)
    let t343 = bitcast<f32>(r16i.x) * -0.3 + 0.3;
    r16i.x = bitcast<i32>(t343);
    // 585: max r3.z, r3.z, l(0.00000000e+00)
    let t344 = max(bitcast<f32>(r3i.z), 0.0);
    r3i.z = bitcast<i32>(t344);
    // 586: max r16.x, r3.z, r16.x
    let t345 = max(bitcast<f32>(r3i.z), bitcast<f32>(r16i.x));
    r16i.x = bitcast<i32>(t345);
    // 587: mul r15.yzw, r15.yyzw, r16.x
    let t346 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x));
    r15i.y = bitcast<i32>(t346.x);
    r15i.z = bitcast<i32>(t346.y);
    r15i.w = bitcast<i32>(t346.z);
    // 588: mad r16.x, r16.y, l(2.50000000e-01), l(1.00000000e+00)
    let t347 = bitcast<f32>(r16i.y) * 0.25 + 1.0;
    r16i.x = bitcast<i32>(t347);
    // 589: mul r15.yzw, r15.yyzw, r16.x
    let t348 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x));
    r15i.y = bitcast<i32>(t348.x);
    r15i.z = bitcast<i32>(t348.y);
    r15i.w = bitcast<i32>(t348.z);
    // 590: log r16.xzw, r15.yyzw
    let t349 = log2(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r16i.x = bitcast<i32>(t349.x);
    r16i.z = bitcast<i32>(t349.y);
    r16.w = t349.z;
    // 591: mul r17.xyz, r16.xzwx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t350 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), r16.w) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r17i.x = bitcast<i32>(t350.x);
    r17i.y = bitcast<i32>(t350.y);
    r17i.z = bitcast<i32>(t350.z);
    // 592: max r17.xyz, r17.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t351 = max(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r17i.x = bitcast<i32>(t351.x);
    r17i.y = bitcast<i32>(t351.y);
    r17i.z = bitcast<i32>(t351.z);
    // 593: min r17.xyz, r17.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t352 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r17i.x = bitcast<i32>(t352.x);
    r17i.y = bitcast<i32>(t352.y);
    r17i.z = bitcast<i32>(t352.z);
    // 594: mov_sat r15.yzw, r15.yyzw
    let t353 = saturate(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r15i.y = bitcast<i32>(t353.x);
    r15i.z = bitcast<i32>(t353.y);
    r15i.w = bitcast<i32>(t353.z);
    // 595: add r17.xyz, r17.xyzx, r15.yzwy
    let t354 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r17i.x = bitcast<i32>(t354.x);
    r17i.y = bitcast<i32>(t354.y);
    r17i.z = bitcast<i32>(t354.z);
    // 596: dp3 r17.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t355 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r17i.w = bitcast<i32>(t355);
    // 597: mad r12.z, r12.z, l(6.99999988e-01), l(3.00000012e-01)
    let t356 = bitcast<f32>(r12i.z) * 0.7 + 0.3;
    r12i.z = bitcast<i32>(t356);
    // 598: mad r17.w, r17.w, l(8.00000012e-01), l(2.00000003e-01)
    let t357 = bitcast<f32>(r17i.w) * 0.8 + 0.2;
    r17i.w = bitcast<i32>(t357);
    // 599: mul r12.z, r12.z, r17.w
    let t358 = bitcast<f32>(r12i.z) * bitcast<f32>(r17i.w);
    r12i.z = bitcast<i32>(t358);
    // 600: min r18.xy, r12.z, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t359 = min(vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.z)), vec2<f32>(1.0, 10.0));
    r18.x = t359.x;
    r18.y = t359.y;
    // 601: sample_indexable(texture2d) r12.z, r15.x, t12.xzyw, s12
    let t360 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)), 0.0).y;
    r12i.z = bitcast<i32>(t360);
    // 602: mad_sat r12.z, r12.z, l(1.20000005e+00), l(-3.00000012e-01)
    let t361 = saturate(bitcast<f32>(r12i.z) * 1.2 + -0.3);
    r12i.z = bitcast<i32>(t361);
    // 603: sample_indexable(texture2d) r14.w, r14.w, t12.xzwy, s12
    let t362 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)), 0.0).y;
    r14i.w = bitcast<i32>(t362);
    // 604: mov_sat r14.w, r14.w
    let t363 = saturate(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t363);
    // 605: add r15.x, -r18.x, l(1.00000000e+00)
    let t364 = (-r18.x) + 1.0;
    r15i.x = bitcast<i32>(t364);
    // 606: max r15.x, r12.w, r15.x
    let t365 = max(bitcast<f32>(r12i.w), bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t365);
    // 607: add r14.w, -r12.z, r14.w
    let t366 = (-bitcast<f32>(r12i.z)) + bitcast<f32>(r14i.w);
    r14i.w = bitcast<i32>(t366);
    // 608: mad r12.z, r15.x, r14.w, r12.z
    let t367 = bitcast<f32>(r15i.x) * bitcast<f32>(r14i.w) + bitcast<f32>(r12i.z);
    r12i.z = bitcast<i32>(t367);
    // 609: mul r9.xyz, r9.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t368 = r9.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r9.x = t368.x;
    r9.y = t368.y;
    r9.z = t368.z;
    // 610: dp3 r9.x, r9.xyzx, r1.xyzx
    r9.x = dot(r9.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 611: add r9.yz, r6.z, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t369 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec2<f32>(0.5, 1.0);
    r9.y = t369.x;
    r9.z = t369.y;
    // 612: add_sat r9.y, r9.y, r9.y
    r9.y = saturate(r9.y + r9.y);
    // 613: add r14.w, -cb4[19].w, l(1.00000000e+00)
    let t370 = (-m.ext[19].w) + 1.0;
    r14i.w = bitcast<i32>(t370);
    // 614: mad_sat r8.w, -r8.w, r12.x, l(1.00000000e+00)
    r8.w = saturate((-r8.w) * r12.x + 1.0);
    // 615: min r12.x, r8.w, r14.w
    r12.x = min(r8.w, bitcast<f32>(r14i.w));
    // 616: mad r3.y, v7.y, r3.y, l(1.00000000e+00)
    r3.y = v7.y * r3.y + 1.0;
    // 617: mul_sat r3.y, r3.y, l(5.00000000e-01)
    r3.y = saturate(r3.y * 0.5);
    // 618: add r14.w, -r12.w, l(1.00000000e+00)
    let t371 = (-bitcast<f32>(r12i.w)) + 1.0;
    r14i.w = bitcast<i32>(t371);
    // 619: max r3.y, r3.y, r14.w
    r3.y = max(r3.y, bitcast<f32>(r14i.w));
    // 620: mul r3.y, r12.z, r3.y
    r3.y = bitcast<f32>(r12i.z) * r3.y;
    // 621: add r9.x, r9.x, l(6.00000024e-01)
    r9.x = r9.x + 0.6;
    // 622: mad_sat r9.x, r9.x, l(-4.16666651e+00), l(5.00000000e+00)
    r9.x = saturate(r9.x * -4.1666665 + 5.0);
    // 623: mul r3.y, r3.y, r9.x
    r3.y = r3.y * r9.x;
    // 624: mul r3.y, r9.y, r3.y
    r3.y = r9.y * r3.y;
    // 625: mul r9.x, r12.x, r3.y
    r9.x = r12.x * r3.y;
    // 626: mul r0.w, r0.w, r9.x
    let t372 = bitcast<f32>(r0i.w) * r9.x;
    r0i.w = bitcast<i32>(t372);
    // 627: mul r0.w, r3.y, r0.w
    let t373 = r3.y * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t373);
    // 628: mad r19.xyzw, r18.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r19 = r18.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 629: add r3.y, r18.y, l(-1.00000000e+00)
    r3.y = r18.y + -1.0;
    // 630: mul r3.y, r3.y, l(1.11111112e-01)
    r3.y = r3.y * 0.11111111;
    // 631: max r3.y, r3.y, l(0.00000000e+00)
    r3.y = max(r3.y, 0.0);
    // 632: add r18.yzw, -r19.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t374 = (-r19.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r18.y = t374.x;
    r18.z = t374.y;
    r18.w = t374.z;
    // 633: mad r18.yzw, r3.y, r18.yyzw, r19.xxyz
    let t375 = r3.yyy * r18.yzw + r19.xyz;
    r18.y = t375.x;
    r18.z = t375.y;
    r18.w = t375.z;
    // 634: add_sat r18.yzw, r8.y, r18.yyzw
    let t376 = saturate(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r18.yzw);
    r18.y = t376.x;
    r18.z = t376.y;
    r18.w = t376.z;
    // 635: mad r19.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r5.xyzx
    let t377 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r5.xyz;
    r19.x = t377.x;
    r19.y = t377.y;
    r19.z = t377.z;
    // 636: dp3 r3.y, r19.xyzx, r19.xyzx
    r3.y = dot(r19.xyz, r19.xyz);
    // 637: max r3.y, r3.y, l(1.17549435e-38)
    r3.y = max(r3.y, 1.1754944e-38);
    // 638: rsq r3.y, r3.y
    r3.y = inverseSqrt(r3.y);
    // 639: mul r19.xyz, r3.y, r19.xyzx
    let t378 = r3.yyy * r19.xyz;
    r19.x = t378.x;
    r19.y = t378.y;
    r19.z = t378.z;
    // 640: dp3 r3.y, r11.xyzx, r19.xyzx
    r3.y = dot(r11.xyz, r19.xyz);
    // 641: add r3.y, r3.y, l(3.00000000e+00)
    r3.y = r3.y + 3.0;
    // 642: mul_sat r3.y, r3.y, l(2.50000000e-01)
    r3.y = saturate(r3.y * 0.25);
    // 643: mad r19.xyz, r17.xyzx, r3.y, -r18.yzwy
    let t379 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r3.yyy + (-r18.yzw);
    r19.x = t379.x;
    r19.y = t379.y;
    r19.z = t379.z;
    // 644: mad r19.xyz, r18.x, r19.xyzx, r18.yzwy
    let t380 = r18.xxx * r19.xyz + r18.yzw;
    r19.x = t380.x;
    r19.y = t380.y;
    r19.z = t380.z;
    // 645: mad r3.y, r6.z, l(8.00000012e-01), r5.y
    r3.y = bitcast<f32>(r6i.z) * 0.8 + r5.y;
    // 646: mad_sat r3.y, r3.y, l(5.00000000e-01), l(3.00000012e-01)
    r3.y = saturate(r3.y * 0.5 + 0.3);
    // 647: mul r3.y, r9.w, r3.y
    r3.y = r9.w * r3.y;
    // 648: mul_sat r8.y, r7.w, cb4[20].x
    let t381 = saturate(bitcast<f32>(r7i.w) * m.ext[20].x);
    r8i.y = bitcast<i32>(t381);
    // 649: mul r6.w, r6.w, cb4[4].x
    let t382 = bitcast<f32>(r6i.w) * m.ext[4].x;
    r6i.w = bitcast<i32>(t382);
    // 650: sample_indexable(texture2d) r3.y, r3.y, t12.xzyw, s12
    r3.y = textureSampleLevel(lamp_tex, ramp_samp, r3.yy, 0.0).z;
    // 651: mul r3.y, r3.y, cb4[4].y
    r3.y = r3.y * m.ext[4].y;
    // 652: max r3.y, r3.y, r6.w
    r3.y = max(r3.y, bitcast<f32>(r6i.w));
    // 653: max r6.w, r7.w, l(0.00000000e+00)
    let t383 = max(bitcast<f32>(r7i.w), 0.0);
    r6i.w = bitcast<i32>(t383);
    // 654: mul_sat r6.w, r6.w, cb4[4].w
    let t384 = saturate(bitcast<f32>(r6i.w) * m.ext[4].w);
    r6i.w = bitcast<i32>(t384);
    // 655: max r3.y, r3.y, r6.w
    r3.y = max(r3.y, bitcast<f32>(r6i.w));
    // 656: max r3.y, r8.y, r3.y
    r3.y = max(bitcast<f32>(r8i.y), r3.y);
    // 657: add r6.w, r3.y, r14.x
    let t385 = r3.y + bitcast<f32>(r14i.x);
    r6i.w = bitcast<i32>(t385);
    // 658: mov_sat r9.xyw, r19.xyxz
    let t386 = saturate(r19.xyz);
    r9.x = t386.x;
    r9.y = t386.y;
    r9.w = t386.z;
    // 659: mad r20.xyz, r9.xywx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t387 = r9.xyw * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r20.x = t387.x;
    r20.y = t387.y;
    r20.z = t387.z;
    // 660: dp3 r12.x, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r12.x = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 661: add r21.xyz, -r20.xyzx, r12.x
    let t388 = (-r20.xyz) + r12.xxx;
    r21.x = t388.x;
    r21.y = t388.y;
    r21.z = t388.z;
    // 662: mad r20.xyz, r21.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r20.xyzx
    let t389 = r21.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r20.xyz;
    r20.x = t389.x;
    r20.y = t389.y;
    r20.z = t389.z;
    // 663: mad r21.xyz, r9.xywx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t390 = r9.xyw * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r21.x = t390.x;
    r21.y = t390.y;
    r21.z = t390.z;
    // 664: dp3 r12.x, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r12.x = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 665: add r22.xyz, -r21.xyzx, r12.x
    let t391 = (-r21.xyz) + r12.xxx;
    r22.x = t391.x;
    r22.y = t391.y;
    r22.z = t391.z;
    // 666: mad r21.xyz, r22.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t392 = r22.xyz * vec3<f32>(0.3, 0.3, 0.3) + r21.xyz;
    r21.x = t392.x;
    r21.y = t392.y;
    r21.z = t392.z;
    // 667: add r21.xyz, -r20.xyzx, r21.xyzx
    let t393 = (-r20.xyz) + r21.xyz;
    r21.x = t393.x;
    r21.y = t393.y;
    r21.z = t393.z;
    // 668: mad r12.xzw, r12.w, r21.xxyz, r20.xxyz
    let t394 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * r21.xyz + r20.xyz;
    r12.x = t394.x;
    r12i.z = bitcast<i32>(t394.y);
    r12i.w = bitcast<i32>(t394.z);
    // 669: mad r20.xyz, r7.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t395 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r20.x = t395.x;
    r20.y = t395.y;
    r20.z = t395.z;
    // 670: mov_sat r20.x, r20.x
    r20.x = saturate(r20.x);
    // 671: mad r14.w, r20.x, l(5.00000000e-01), l(5.00000000e-01)
    let t396 = r20.x * 0.5 + 0.5;
    r14i.w = bitcast<i32>(t396);
    // 672: mul r21.xyz, r13.xyzx, r14.w
    let t397 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w));
    r21.x = t397.x;
    r21.y = t397.y;
    r21.z = t397.z;
    // 673: mul_sat r15.x, cb4[20].y, l(8.99999976e-01)
    let t398 = saturate(m.ext[20].y * 0.9);
    r15i.x = bitcast<i32>(t398);
    // 674: add r17.w, r15.x, l(5.00000000e-01)
    let t399 = bitcast<f32>(r15i.x) + 0.5;
    r17i.w = bitcast<i32>(t399);
    // 675: min r17.w, r17.w, l(1.00000000e+00)
    let t400 = min(bitcast<f32>(r17i.w), 1.0);
    r17i.w = bitcast<i32>(t400);
    // 676: add r20.x, r3.z, l(-1.00000000e+00)
    r20.x = bitcast<f32>(r3i.z) + -1.0;
    // 677: add_sat r20.w, -r20.x, l(1.00000000e+00)
    r20.w = saturate((-r20.x) + 1.0);
    // 678: and r21.w, v10.x, l(1065353216)
    r21i.w = select(0i, -1i, front) & 1065353216i;
    // 679: mul r0.w, r0.w, r21.w
    let t401 = bitcast<f32>(r0i.w) * bitcast<f32>(r21i.w);
    r0i.w = bitcast<i32>(t401);
    // 680: mad r12.xzw, r13.xxyz, r14.w, r12.xxzw
    let t402 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec3<f32>(r12.x, bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12.x = t402.x;
    r12i.z = bitcast<i32>(t402.y);
    r12i.w = bitcast<i32>(t402.z);
    // 681: mul r12.xzw, r0.w, r12.xxzw
    let t403 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r12.x, bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12.x = t403.x;
    r12i.z = bitcast<i32>(t403.y);
    r12i.w = bitcast<i32>(t403.z);
    // 682: mul r12.xzw, r17.w, r12.xxzw
    let t404 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec3<f32>(r12.x, bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12.x = t404.x;
    r12i.z = bitcast<i32>(t404.y);
    r12i.w = bitcast<i32>(t404.z);
    // 683: add r13.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t405 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r13i.x = bitcast<i32>(t405.x);
    r13i.y = bitcast<i32>(t405.y);
    r13i.z = bitcast<i32>(t405.z);
    // 684: dp3 r0.w, r13.xyzx, r13.xyzx
    let t406 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r0i.w = bitcast<i32>(t406);
    // 685: sqrt r0.w, r0.w
    let t407 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t407);
    // 686: mad r0.w, r0.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t408 = bitcast<f32>(r0i.w) * -0.06666667 + 1.0;
    r0i.w = bitcast<i32>(t408);
    // 687: max r0.w, r0.w, l(0.00000000e+00)
    let t409 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t409);
    // 688: mul r12.xzw, r0.w, r12.xxzw
    let t410 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r12.x, bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12.x = t410.x;
    r12i.z = bitcast<i32>(t410.y);
    r12i.w = bitcast<i32>(t410.z);
    // 689: max r0.w, r14.y, r20.w
    let t411 = max(bitcast<f32>(r14i.y), r20.w);
    r0i.w = bitcast<i32>(t411);
    // 690: mul r12.xzw, r0.w, r12.xxzw
    let t412 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r12.x, bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12.x = t412.x;
    r12i.z = bitcast<i32>(t412.y);
    r12i.w = bitcast<i32>(t412.z);
    // 691: mul_sat r12.xzw, r12.xxzw, cb0[7].xxyz
    let t413 = saturate(vec3<f32>(r12.x, bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * ac_light_color().xyz);
    r12.x = t413.x;
    r12i.z = bitcast<i32>(t413.y);
    r12i.w = bitcast<i32>(t413.z);
    // 692: mul r13.xy, r15.x, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t414 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)) * vec2<f32>(-0.6, 0.8);
    r13i.x = bitcast<i32>(t414.x);
    r13i.y = bitcast<i32>(t414.y);
    // 693: mad r13.z, r15.x, l(6.70000017e-01), l(3.30000013e-01)
    let t415 = bitcast<f32>(r15i.x) * 0.67 + 0.33;
    r13i.z = bitcast<i32>(t415);
    // 694: dp3 r14.w, r5.xyzx, r1.xyzx
    let t416 = dot(r5.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r14i.w = bitcast<i32>(t416);
    // 695: add r17.w, -r14.w, l(1.00000000e+00)
    let t417 = (-bitcast<f32>(r14i.w)) + 1.0;
    r17i.w = bitcast<i32>(t417);
    // 696: max r17.w, r17.w, l(9.99999975e-05)
    let t418 = max(bitcast<f32>(r17i.w), 0.0001);
    r17i.w = bitcast<i32>(t418);
    // 697: mul r20.w, r17.w, r17.w
    r20.w = bitcast<f32>(r17i.w) * bitcast<f32>(r17i.w);
    // 698: mul r17.w, r17.w, r20.w
    let t419 = bitcast<f32>(r17i.w) * r20.w;
    r17i.w = bitcast<i32>(t419);
    // 699: mul r17.w, r17.w, l(2.50000000e-01)
    let t420 = bitcast<f32>(r17i.w) * 0.25;
    r17i.w = bitcast<i32>(t420);
    // 700: min r6.x, r17.w, l(1.00000000e+00)
    let t421 = min(bitcast<f32>(r17i.w), 1.0);
    r6i.x = bitcast<i32>(t421);
    // 701: movc r17.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r17i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 702: mul r6.xy, r6.xyxx, r17.w
    let t422 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * vec2<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r6i.x = bitcast<i32>(t422.x);
    r6i.y = bitcast<i32>(t422.y);
    // 703: mul r22.xy, r6.xyxx, r13.z
    let t423 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) * vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.z));
    r22.x = t423.x;
    r22.y = t423.y;
    // 704: ge r17.w, r2.y, r2.z
    r17i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.y) >= r2.z);
    // 705: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 706: mov r23.xy, r2.zyzz
    let t424 = vec2<i32>(bitcast<i32>(r2.z), r2i.y);
    r23i.x = t424.x;
    r23i.y = t424.y;
    // 707: mov r23.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t425 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r23.z = bitcast<f32>(t425.x);
    r23i.w = t425.y;
    // 708: add r24.xy, r2.yzyy, -r23.xyxx
    let t426 = vec2<f32>(bitcast<f32>(r2i.y), r2.z) + (-vec2<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y)));
    r24i.x = bitcast<i32>(t426.x);
    r24i.y = bitcast<i32>(t426.y);
    // 709: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t427 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r24i.z = t427.x;
    r24.w = bitcast<f32>(t427.y);
    // 710: mad r23.xyzw, r17.w, r24.xyzw, r23.xyzw
    let t428 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w) + vec4<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w));
    r23i.x = bitcast<i32>(t428.x);
    r23i.y = bitcast<i32>(t428.y);
    r23.z = t428.z;
    r23i.w = bitcast<i32>(t428.w);
    // 711: ge r17.w, r2.x, r23.x
    r17i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r23i.x));
    // 712: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 713: mov r24.xyz, r23.xywx
    let t429 = r23i.xyw;
    r24i.x = t429.x;
    r24i.y = t429.y;
    r24i.z = t429.z;
    // 714: mov r24.w, r2.x
    r24.w = r2.x;
    // 715: mov r23.xyw, r24.wywx
    let t430 = vec3<i32>(bitcast<i32>(r24.w), r24i.y, r24i.x);
    r23i.x = t430.x;
    r23i.y = t430.y;
    r23i.w = t430.z;
    // 716: add r23.xyzw, -r24.xyzw, r23.xyzw
    let t431 = (-vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w)) + vec4<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w));
    r23i.x = bitcast<i32>(t431.x);
    r23i.y = bitcast<i32>(t431.y);
    r23.z = t431.z;
    r23i.w = bitcast<i32>(t431.w);
    // 717: mad r23.xyzw, r17.w, r23.xyzw, r24.xyzw
    let t432 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w)) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w);
    r23i.x = bitcast<i32>(t432.x);
    r23i.y = bitcast<i32>(t432.y);
    r23.z = t432.z;
    r23i.w = bitcast<i32>(t432.w);
    // 718: min r17.w, r23.y, r23.w
    let t433 = min(bitcast<f32>(r23i.y), bitcast<f32>(r23i.w));
    r17i.w = bitcast<i32>(t433);
    // 719: add r17.w, -r17.w, r23.x
    let t434 = (-bitcast<f32>(r17i.w)) + bitcast<f32>(r23i.x);
    r17i.w = bitcast<i32>(t434);
    // 720: add r20.w, -r23.y, r23.w
    r20.w = (-bitcast<f32>(r23i.y)) + bitcast<f32>(r23i.w);
    // 721: mad r22.z, r17.w, l(6.00000000e+00), l(1.00000001e-10)
    r22.z = bitcast<f32>(r17i.w) * 6.0 + 1.0e-10;
    // 722: div r20.w, r20.w, r22.z
    r20.w = r20.w / r22.z;
    // 723: add r20.w, r20.w, r23.z
    r20.w = r20.w + r23.z;
    // 724: add r22.z, r23.x, l(1.00000001e-10)
    r22.z = bitcast<f32>(r23i.x) + 1.0e-10;
    // 725: div r17.w, r17.w, r22.z
    let t435 = bitcast<f32>(r17i.w) / r22.z;
    r17i.w = bitcast<i32>(t435);
    // 726: mul r22.z, r23.x, l(5.00000000e+01)
    r22.z = bitcast<f32>(r23i.x) * 50.0;
    // 727: mov_sat r22.z, r22.z
    r22.z = saturate(r22.z);
    // 728: mad r22.w, r17.w, l(5.00000000e-01), l(5.00000000e-01)
    r22.w = bitcast<f32>(r17i.w) * 0.5 + 0.5;
    // 729: mul r22.z, r22.z, r22.w
    r22.z = r22.z * r22.w;
    // 730: mad r22.w, r23.x, l(-4.00000006e-01), l(1.20000005e+00)
    r22.w = bitcast<f32>(r23i.x) * -0.4 + 1.2;
    // 731: mul_sat r22.z, r22.w, r22.z
    r22.z = saturate(r22.w * r22.z);
    // 732: add r23.xyz, |r20.w|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t436 = abs(r20.www) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r23i.x = bitcast<i32>(t436.x);
    r23i.y = bitcast<i32>(t436.y);
    r23.z = t436.z;
    // 733: frc r23.xyz, r23.xyzx
    let t437 = fract(vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z));
    r23i.x = bitcast<i32>(t437.x);
    r23i.y = bitcast<i32>(t437.y);
    r23.z = t437.z;
    // 734: mad r23.xyz, r23.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t438 = vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r23i.x = bitcast<i32>(t438.x);
    r23i.y = bitcast<i32>(t438.y);
    r23.z = t438.z;
    // 735: add_sat r23.xyz, |r23.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t439 = saturate(abs(vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r23i.x = bitcast<i32>(t439.x);
    r23i.y = bitcast<i32>(t439.y);
    r23.z = t439.z;
    // 736: add r23.xyz, r23.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t440 = vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r23i.x = bitcast<i32>(t440.x);
    r23i.y = bitcast<i32>(t440.y);
    r23.z = t440.z;
    // 737: mad r23.xyz, r22.z, r23.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t441 = r22.zzz * vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) + vec3<f32>(1.0, 1.0, 1.0);
    r23i.x = bitcast<i32>(t441.x);
    r23i.y = bitcast<i32>(t441.y);
    r23.z = t441.z;
    // 738: add_sat r17.w, r17.w, r17.w
    let t442 = saturate(bitcast<f32>(r17i.w) + bitcast<f32>(r17i.w));
    r17i.w = bitcast<i32>(t442);
    // 739: mad r23.xyz, r23.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t443 = vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r23i.x = bitcast<i32>(t443.x);
    r23i.y = bitcast<i32>(t443.y);
    r23.z = t443.z;
    // 740: mad r23.xyz, r17.w, r23.xyzx, -r18.yzwy
    let t444 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) + (-r18.yzw);
    r23i.x = bitcast<i32>(t444.x);
    r23i.y = bitcast<i32>(t444.y);
    r23.z = t444.z;
    // 741: mad r22.zw, r18.x, l(0.00000000e+00, 0.00000000e+00, 2.00000003e-01, -8.99999976e-01), l(0.00000000e+00, 0.00000000e+00, 4.00000006e-01, 1.00000000e+00)
    let t445 = r18.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.z = t445.x;
    r22.w = t445.y;
    // 742: add r6.z, r6.z, r19.w
    let t446 = bitcast<f32>(r6i.z) + r19.w;
    r6i.z = bitcast<i32>(t446);
    // 743: add r17.w, -r22.z, l(1.00000000e+00)
    let t447 = (-r22.z) + 1.0;
    r17i.w = bitcast<i32>(t447);
    // 744: mul r6.z, r6.z, r17.w
    let t448 = bitcast<f32>(r6i.z) * bitcast<f32>(r17i.w);
    r6i.z = bitcast<i32>(t448);
    // 745: add r17.w, r19.w, r19.w
    let t449 = r19.w + r19.w;
    r17i.w = bitcast<i32>(t449);
    // 746: div r6.z, r6.z, r17.w
    let t450 = bitcast<f32>(r6i.z) / bitcast<f32>(r17i.w);
    r6i.z = bitcast<i32>(t450);
    // 747: add_sat r6.z, r6.z, r22.z
    let t451 = saturate(bitcast<f32>(r6i.z) + r22.z);
    r6i.z = bitcast<i32>(t451);
    // 748: min r6.z, r18.x, r6.z
    let t452 = min(r18.x, bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t452);
    // 749: add r23.xyz, r23.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t453 = vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r23i.x = bitcast<i32>(t453.x);
    r23i.y = bitcast<i32>(t453.y);
    r23.z = t453.z;
    // 750: mad r23.xyz, r6.z, r23.xyzx, r18.yzwy
    let t454 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) + r18.yzw;
    r23i.x = bitcast<i32>(t454.x);
    r23i.y = bitcast<i32>(t454.y);
    r23.z = t454.z;
    // 751: dp2 r6.z, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t455 = dot(vec2<f32>(-0.1, -0.3), r10.xz);
    r6i.z = bitcast<i32>(t455);
    // 752: dp3 r17.w, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t456 = dot(vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z), vec3<f32>(0.299, 0.587, 0.114));
    r17i.w = bitcast<i32>(t456);
    // 753: mad r13.x, r7.w, l(-5.00000000e-01), r13.x
    let t457 = bitcast<f32>(r7i.w) * -0.5 + bitcast<f32>(r13i.x);
    r13i.x = bitcast<i32>(t457);
    // 754: add r6.z, r6.z, r13.x
    let t458 = bitcast<f32>(r6i.z) + bitcast<f32>(r13i.x);
    r6i.z = bitcast<i32>(t458);
    // 755: add r6.z, r6.z, l(3.00000012e-01)
    let t459 = bitcast<f32>(r6i.z) + 0.3;
    r6i.z = bitcast<i32>(t459);
    // 756: add r24.xyz, -r23.xyzx, r17.w
    let t460 = (-vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z)) + vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r24i.x = bitcast<i32>(t460.x);
    r24i.y = bitcast<i32>(t460.y);
    r24i.z = bitcast<i32>(t460.z);
    // 757: mad r23.xyz, r6.z, r24.xyzx, r23.xyzx
    let t461 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z)) + vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z);
    r23i.x = bitcast<i32>(t461.x);
    r23i.y = bitcast<i32>(t461.y);
    r23.z = t461.z;
    // 758: mov r5.w, l(1.00000000e+00)
    r5i.w = bitcast<i32>(1.0);
    // 759: dp4 r24.x, cb2[25].xyzw, r5.xyzw
    let t462 = dot(ac_sh(0).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r24i.x = bitcast<i32>(t462);
    // 760: dp4 r24.y, cb2[26].xyzw, r5.xyzw
    let t463 = dot(ac_sh(1).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r24i.y = bitcast<i32>(t463);
    // 761: dp4 r24.z, cb2[27].xyzw, r5.xyzw
    let t464 = dot(ac_sh(2).xyzw, vec4<f32>(r5.x, r5.y, r5.z, bitcast<f32>(r5i.w)));
    r24i.z = bitcast<i32>(t464);
    // 762: mul r25.xyzw, r5.yzzx, r5.xyzz
    r25 = r5.yzzx * r5.xyzz;
    // 763: dp4 r26.x, cb2[28].xyzw, r25.xyzw
    r26.x = dot(ac_sh(3).xyzw, r25.xyzw);
    // 764: dp4 r26.y, cb2[29].xyzw, r25.xyzw
    r26.y = dot(ac_sh(4).xyzw, r25.xyzw);
    // 765: dp4 r26.z, cb2[30].xyzw, r25.xyzw
    r26.z = dot(ac_sh(5).xyzw, r25.xyzw);
    // 766: mul r5.w, r5.y, r5.y
    let t465 = r5.y * r5.y;
    r5i.w = bitcast<i32>(t465);
    // 767: mad r5.w, r5.x, r5.x, -r5.w
    let t466 = r5.x * r5.x + (-bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t466);
    // 768: mad r25.xyz, cb2[31].xyzx, r5.w, r26.xyzx
    let t467 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r26.xyz;
    r25.x = t467.x;
    r25.y = t467.y;
    r25.z = t467.z;
    // 769: add r24.xyz, r24.xyzx, r25.xyzx
    let t468 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z)) + r25.xyz;
    r24i.x = bitcast<i32>(t468.x);
    r24i.y = bitcast<i32>(t468.y);
    r24i.z = bitcast<i32>(t468.z);
    // 770: max r24.xyz, r24.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t469 = max(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r24i.x = bitcast<i32>(t469.x);
    r24i.y = bitcast<i32>(t469.y);
    r24i.z = bitcast<i32>(t469.z);
    // 771: dp3 r5.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t470 = dot(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t470);
    // 772: add r25.xyz, -r24.xyzx, r5.w
    let t471 = (-vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r25.x = t471.x;
    r25.y = t471.y;
    r25.z = t471.z;
    // 773: mad_sat r24.xyz, r25.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r24.xyzx
    let t472 = saturate(r25.xyz * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z)));
    r24i.x = bitcast<i32>(t472.x);
    r24i.y = bitcast<i32>(t472.y);
    r24i.z = bitcast<i32>(t472.z);
    // 774: mad r5.w, -r7.w, cb4[4].z, l(1.00000000e+00)
    let t473 = (-bitcast<f32>(r7i.w)) * m.ext[4].z + 1.0;
    r5i.w = bitcast<i32>(t473);
    // 775: max r5.w, r5.w, l(7.50000000e-01)
    let t474 = max(bitcast<f32>(r5i.w), 0.75);
    r5i.w = bitcast<i32>(t474);
    // 776: min r5.w, r5.w, l(1.00000000e+00)
    let t475 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t475);
    // 777: max r16.xzw, r16.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t476 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), r16.w), vec3<f32>(0.0, 0.0, 0.0));
    r16i.x = bitcast<i32>(t476.x);
    r16i.z = bitcast<i32>(t476.y);
    r16.w = t476.z;
    // 778: min r16.xzw, r16.xxzw, l(9.90000000e+01, 0.00000000e+00, 9.90000000e+01, 9.90000000e+01)
    let t477 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), r16.w), vec3<f32>(99.0, 99.0, 99.0));
    r16i.x = bitcast<i32>(t477.x);
    r16i.z = bitcast<i32>(t477.y);
    r16.w = t477.z;
    // 779: add r15.yzw, r15.yyzw, r16.xxzw
    let t478 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), r16.w);
    r15i.y = bitcast<i32>(t478.x);
    r15i.z = bitcast<i32>(t478.y);
    r15i.w = bitcast<i32>(t478.z);
    // 780: max r6.z, r15.z, r15.y
    let t479 = max(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y));
    r6i.z = bitcast<i32>(t479);
    // 781: max r6.z, r15.w, r6.z
    let t480 = max(bitcast<f32>(r15i.w), bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t480);
    // 782: min r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.09999990e+00, 1.00000000e+00)
    let t481 = min(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(2.1, 1.0));
    r6i.z = bitcast<i32>(t481.x);
    r6i.w = bitcast<i32>(t481.y);
    // 783: add r6.z, r6.z, l(-1.00000000e+00)
    let t482 = bitcast<f32>(r6i.z) + -1.0;
    r6i.z = bitcast<i32>(t482);
    // 784: mad r6.z, r6.z, l(4.54545438e-01), l(5.00000000e-01)
    let t483 = bitcast<f32>(r6i.z) * 0.45454544 + 0.5;
    r6i.z = bitcast<i32>(t483);
    // 785: max r6.z, r6.z, l(5.00000000e-01)
    let t484 = max(bitcast<f32>(r6i.z), 0.5);
    r6i.z = bitcast<i32>(t484);
    // 786: mad r15.yzw, r24.xxyz, r5.w, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t485 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r15i.y = bitcast<i32>(t485.x);
    r15i.z = bitcast<i32>(t485.y);
    r15i.w = bitcast<i32>(t485.z);
    // 787: mad r15.yzw, r6.z, r15.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t486 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r15i.y = bitcast<i32>(t486.x);
    r15i.z = bitcast<i32>(t486.y);
    r15i.w = bitcast<i32>(t486.z);
    // 788: add r5.w, -r20.y, r20.z
    let t487 = (-r20.y) + r20.z;
    r5i.w = bitcast<i32>(t487);
    // 789: mad r16.xzw, r15.yyzw, r5.w, r20.y
    let t488 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r20.yyy;
    r16i.x = bitcast<i32>(t488.x);
    r16i.z = bitcast<i32>(t488.y);
    r16.w = t488.z;
    // 790: mul r20.yzw, r3.z, r10.xxyz
    let t489 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz;
    r20.y = t489.x;
    r20.z = t489.y;
    r20.w = t489.z;
    // 791: max r5.w, r20.z, r20.y
    let t490 = max(r20.z, r20.y);
    r5i.w = bitcast<i32>(t490);
    // 792: max r5.w, r20.w, r5.w
    let t491 = max(r20.w, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t491);
    // 793: mul r5.w, r3.z, r5.w
    let t492 = bitcast<f32>(r3i.z) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t492);
    // 794: max r5.w, r5.w, l(0.00000000e+00)
    let t493 = max(bitcast<f32>(r5i.w), 0.0);
    r5i.w = bitcast<i32>(t493);
    // 795: min r5.w, r5.w, l(2.00000000e+00)
    let t494 = min(bitcast<f32>(r5i.w), 2.0);
    r5i.w = bitcast<i32>(t494);
    // 796: mad r20.yzw, r23.xxyz, l(0.00000000e+00, 8.00000012e-01, 8.00000012e-01, 8.00000012e-01), l(0.00000000e+00, 1.99999988e-01, 1.99999988e-01, 1.99999988e-01)
    let t495 = vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r20.y = t495.x;
    r20.z = t495.y;
    r20.w = t495.z;
    // 797: add r5.w, r5.w, l(-1.00000000e+00)
    let t496 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t496);
    // 798: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    let t497 = bitcast<f32>(r5i.w) * 0.25 + 0.5;
    r5i.w = bitcast<i32>(t497);
    // 799: add r23.xyz, r16.xzwx, -r20.yzwy
    let t498 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), r16.w) + (-r20.yzw);
    r23i.x = bitcast<i32>(t498.x);
    r23i.y = bitcast<i32>(t498.y);
    r23.z = t498.z;
    // 800: mad r20.yzw, r5.w, r23.xxyz, r20.yyzw
    let t499 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) + r20.yzw;
    r20.y = t499.x;
    r20.z = t499.y;
    r20.w = t499.z;
    // 801: mad r6.xy, -r13.z, r6.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t500 = (-vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.z))) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(1.0, 1.0);
    r6i.x = bitcast<i32>(t500.x);
    r6i.y = bitcast<i32>(t500.y);
    // 802: mad r13.xz, r7.w, l(-9.99999940e-02, 0.00000000e+00, -2.50000000e-01, 0.00000000e+00), l(5.00000000e-01, 0.00000000e+00, -2.50000000e-01, 0.00000000e+00)
    let t501 = vec2<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r13i.x = bitcast<i32>(t501.x);
    r13i.z = bitcast<i32>(t501.y);
    // 803: add r5.w, -r13.x, l(1.00000000e+00)
    let t502 = (-bitcast<f32>(r13i.x)) + 1.0;
    r5i.w = bitcast<i32>(t502);
    // 804: mad r15.yzw, r15.yyzw, r5.w, r13.x
    let t503 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x));
    r15i.y = bitcast<i32>(t503.x);
    r15i.z = bitcast<i32>(t503.y);
    r15i.w = bitcast<i32>(t503.z);
    // 805: dp3 r5.w, r15.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t504 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t504);
    // 806: add r23.xyz, -r15.yzwy, r5.w
    let t505 = (-vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r23i.x = bitcast<i32>(t505.x);
    r23i.y = bitcast<i32>(t505.y);
    r23.z = t505.z;
    // 807: mad_sat r15.yzw, r13.z, r23.xxyz, r15.yyzw
    let t506 = saturate(vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.z), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r15i.y = bitcast<i32>(t506.x);
    r15i.z = bitcast<i32>(t506.y);
    r15i.w = bitcast<i32>(t506.z);
    // 808: mul r5.w, r18.x, r6.w
    let t507 = r18.x * bitcast<f32>(r6i.w);
    r5i.w = bitcast<i32>(t507);
    // 809: mul r5.w, r15.x, r5.w
    let t508 = bitcast<f32>(r15i.x) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t508);
    // 810: mul r6.z, r5.w, l(7.50000000e-01)
    let t509 = bitcast<f32>(r5i.w) * 0.75;
    r6i.z = bitcast<i32>(t509);
    // 811: mad r5.w, -r5.w, l(7.50000000e-01), l(1.00000000e+00)
    let t510 = (-bitcast<f32>(r5i.w)) * 0.75 + 1.0;
    r5i.w = bitcast<i32>(t510);
    // 812: add r6.w, -r6.w, r11.w
    let t511 = (-bitcast<f32>(r6i.w)) + bitcast<f32>(r11i.w);
    r6i.w = bitcast<i32>(t511);
    // 813: add r6.w, r6.w, l(1.00000000e+00)
    let t512 = bitcast<f32>(r6i.w) + 1.0;
    r6i.w = bitcast<i32>(t512);
    // 814: min r6.w, r6.w, l(1.00000000e+00)
    let t513 = min(bitcast<f32>(r6i.w), 1.0);
    r6i.w = bitcast<i32>(t513);
    // 815: add r6.w, r6.w, l(-1.00000000e+00)
    let t514 = bitcast<f32>(r6i.w) + -1.0;
    r6i.w = bitcast<i32>(t514);
    // 816: mad r6.w, r13.y, r6.w, l(1.00000000e+00)
    let t515 = bitcast<f32>(r13i.y) * bitcast<f32>(r6i.w) + 1.0;
    r6i.w = bitcast<i32>(t515);
    // 817: mad r7.w, r8.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t516 = bitcast<f32>(r8i.y) * -0.7 + 1.0;
    r7i.w = bitcast<i32>(t516);
    // 818: min r6.w, r6.w, r7.w
    let t517 = min(bitcast<f32>(r6i.w), bitcast<f32>(r7i.w));
    r6i.w = bitcast<i32>(t517);
    // 819: mul r6.w, r18.x, r6.w
    let t518 = r18.x * bitcast<f32>(r6i.w);
    r6i.w = bitcast<i32>(t518);
    // 820: add r13.xyz, -r20.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t519 = (-r20.yzw) + vec3<f32>(1.0, 1.0, 1.0);
    r13i.x = bitcast<i32>(t519.x);
    r13i.y = bitcast<i32>(t519.y);
    r13i.z = bitcast<i32>(t519.z);
    // 821: mad r13.xyz, r6.w, r13.xyzx, r20.yzwy
    let t520 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + r20.yzw;
    r13i.x = bitcast<i32>(t520.x);
    r13i.y = bitcast<i32>(t520.y);
    r13i.z = bitcast<i32>(t520.z);
    // 822: mov_sat r16.xyzw, r16.xyzw
    let t521 = saturate(vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w));
    r16i.x = bitcast<i32>(t521.x);
    r16i.y = bitcast<i32>(t521.y);
    r16i.z = bitcast<i32>(t521.z);
    r16.w = t521.w;
    // 823: add r19.xyz, -r9.xywx, r19.xyzx
    let t522 = (-r9.xyw) + r19.xyz;
    r19.x = t522.x;
    r19.y = t522.y;
    r19.z = t522.z;
    // 824: mad r19.xyz, r14.y, r19.xyzx, r9.xywx
    let t523 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)) * r19.xyz + r9.xyw;
    r19.x = t523.x;
    r19.y = t523.y;
    r19.z = t523.z;
    // 825: max r6.w, r17.y, r17.x
    let t524 = max(bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    r6i.w = bitcast<i32>(t524);
    // 826: max r6.w, r17.z, r6.w
    let t525 = max(bitcast<f32>(r17i.z), bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t525);
    // 827: min r17.xy, r6.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t526 = min(vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)), vec2<f32>(10.0, 7.0));
    r17i.x = bitcast<i32>(t526.x);
    r17i.y = bitcast<i32>(t526.y);
    // 828: mad r19.xyz, r16.xzwx, r22.w, r19.xyzx
    let t527 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), r16.w) * r22.www + r19.xyz;
    r19.x = t527.x;
    r19.y = t527.y;
    r19.z = t527.z;
    // 829: dp3 r6.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t528 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t528);
    // 830: add r7.w, r17.x, l(-1.00000000e+00)
    let t529 = bitcast<f32>(r17i.x) + -1.0;
    r7i.w = bitcast<i32>(t529);
    // 831: add r17.xzw, -r19.xxyz, r6.w
    let t530 = (-r19.xyz) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r17i.x = bitcast<i32>(t530.x);
    r17i.z = bitcast<i32>(t530.y);
    r17i.w = bitcast<i32>(t530.z);
    // 832: mad r17.xzw, -r7.w, r17.xxzw, r19.xxyz
    let t531 = (-vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w))) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + r19.xyz;
    r17i.x = bitcast<i32>(t531.x);
    r17i.z = bitcast<i32>(t531.y);
    r17i.w = bitcast<i32>(t531.z);
    // 833: min r3.yz, r3.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t532 = min(vec2<f32>(r3.y, bitcast<f32>(r3i.z)), vec2<f32>(1.0, 1.0));
    r3.y = t532.x;
    r3i.z = bitcast<i32>(t532.y);
    // 834: dp3 r6.w, r9.xywx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t533 = dot(r9.xyw, vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t533);
    // 835: add r23.xyz, -r9.xywx, r6.w
    let t534 = (-r9.xyw) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r23i.x = bitcast<i32>(t534.x);
    r23i.y = bitcast<i32>(t534.y);
    r23.z = t534.z;
    // 836: mad r23.xyz, r3.z, r23.xyzx, r9.xywx
    let t535 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z) + r9.xyw;
    r23i.x = bitcast<i32>(t535.x);
    r23i.y = bitcast<i32>(t535.y);
    r23.z = t535.z;
    // 837: dp2 r3.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t536 = dot(vec2<f32>(0.2, 0.4), r10.xz);
    r3i.z = bitcast<i32>(t536);
    // 838: add r6.w, r16.y, r17.y
    let t537 = bitcast<f32>(r16i.y) + bitcast<f32>(r17i.y);
    r6i.w = bitcast<i32>(t537);
    // 839: add r3.z, r3.z, r6.w
    let t538 = bitcast<f32>(r3i.z) + bitcast<f32>(r6i.w);
    r3i.z = bitcast<i32>(t538);
    // 840: add r3.z, r3.z, l(-8.00000012e-01)
    let t539 = bitcast<f32>(r3i.z) + -0.8;
    r3i.z = bitcast<i32>(t539);
    // 841: mad r3.z, r3.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t540 = bitcast<f32>(r3i.z) * -0.16129033 + 1.0;
    r3i.z = bitcast<i32>(t540);
    // 842: max r3.z, r3.z, l(3.30000013e-01)
    let t541 = max(bitcast<f32>(r3i.z), 0.33);
    r3i.z = bitcast<i32>(t541);
    // 843: min r3.z, r3.z, l(1.00000000e+00)
    let t542 = min(bitcast<f32>(r3i.z), 1.0);
    r3i.z = bitcast<i32>(t542);
    // 844: dp3 r6.w, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t543 = dot(r10.xyz, vec3<f32>(0.8, 1.0, 0.6));
    r6i.w = bitcast<i32>(t543);
    // 845: add r10.xyz, r16.xzwx, r23.xyzx
    let t544 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), r16.w) + vec3<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z);
    r10.x = t544.x;
    r10.y = t544.y;
    r10.z = t544.z;
    // 846: mul_sat r10.xyz, r3.z, r10.xyzx
    let t545 = saturate(vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz);
    r10.x = t545.x;
    r10.y = t545.y;
    r10.z = t545.z;
    // 847: mul r3.z, r18.x, r16.y
    let t546 = r18.x * bitcast<f32>(r16i.y);
    r3i.z = bitcast<i32>(t546);
    // 848: mul_sat r3.z, r6.w, r3.z
    let t547 = saturate(bitcast<f32>(r6i.w) * bitcast<f32>(r3i.z));
    r3i.z = bitcast<i32>(t547);
    // 849: add r16.xyz, -r10.xyzx, r18.yzwy
    let t548 = (-r10.xyz) + r18.yzw;
    r16i.x = bitcast<i32>(t548.x);
    r16i.y = bitcast<i32>(t548.y);
    r16i.z = bitcast<i32>(t548.z);
    // 850: mad r16.xyw, r3.z, r16.yzyx, r10.yzyx
    let t549 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.x)) + r10.yzx;
    r16i.x = bitcast<i32>(t549.x);
    r16i.y = bitcast<i32>(t549.y);
    r16.w = t549.z;
    // 851: ge r3.z, r16.x, r16.y
    r3i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r16i.y));
    // 852: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 853: mov r23.xy, r16.yxyy
    let t550 = r16i.yx;
    r23i.x = t550.x;
    r23i.y = t550.y;
    // 854: mov r23.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t551 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r23.z = bitcast<f32>(t551.x);
    r23i.w = t551.y;
    // 855: add r24.xy, r16.xyxx, -r23.xyxx
    let t552 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) + (-vec2<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y)));
    r24i.x = bitcast<i32>(t552.x);
    r24i.y = bitcast<i32>(t552.y);
    // 856: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t553 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r24i.z = t553.x;
    r24.w = bitcast<f32>(t553.y);
    // 857: mad r23.xyzw, r3.z, r24.xyzw, r23.xyzw
    let t554 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), bitcast<f32>(r24i.z), r24.w) + vec4<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w));
    r23i.x = bitcast<i32>(t554.x);
    r23i.y = bitcast<i32>(t554.y);
    r23.z = t554.z;
    r23i.w = bitcast<i32>(t554.w);
    // 858: ge r3.z, r16.w, r23.x
    r3i.z = select(i32(0i), i32(-1i), r16.w >= bitcast<f32>(r23i.x));
    // 859: and r3.z, r3.z, l(1065353216)
    r3i.z = r3i.z & 1065353216i;
    // 860: mov r16.xyz, r23.xywx
    let t555 = r23i.xyw;
    r16i.x = t555.x;
    r16i.y = t555.y;
    r16i.z = t555.z;
    // 861: mov r23.xyw, r16.wywx
    let t556 = vec3<i32>(bitcast<i32>(r16.w), r16i.y, r16i.x);
    r23i.x = t556.x;
    r23i.y = t556.y;
    r23i.w = t556.z;
    // 862: add r23.xyzw, -r16.xyzw, r23.xyzw
    let t557 = (-vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w)) + vec4<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w));
    r23i.x = bitcast<i32>(t557.x);
    r23i.y = bitcast<i32>(t557.y);
    r23.z = t557.z;
    r23i.w = bitcast<i32>(t557.w);
    // 863: mad r16.xyzw, r3.z, r23.xyzw, r16.xyzw
    let t558 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r23i.x), bitcast<f32>(r23i.y), r23.z, bitcast<f32>(r23i.w)) + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
    r16i.x = bitcast<i32>(t558.x);
    r16i.y = bitcast<i32>(t558.y);
    r16i.z = bitcast<i32>(t558.z);
    r16.w = t558.w;
    // 864: min r3.z, r16.y, r16.w
    let t559 = min(bitcast<f32>(r16i.y), r16.w);
    r3i.z = bitcast<i32>(t559);
    // 865: add r3.z, -r3.z, r16.x
    let t560 = (-bitcast<f32>(r3i.z)) + bitcast<f32>(r16i.x);
    r3i.z = bitcast<i32>(t560);
    // 866: add r6.w, -r16.y, r16.w
    let t561 = (-bitcast<f32>(r16i.y)) + r16.w;
    r6i.w = bitcast<i32>(t561);
    // 867: mad r7.w, r3.z, l(6.00000000e+00), l(1.00000001e-10)
    let t562 = bitcast<f32>(r3i.z) * 6.0 + 1.0e-10;
    r7i.w = bitcast<i32>(t562);
    // 868: div r6.w, r6.w, r7.w
    let t563 = bitcast<f32>(r6i.w) / bitcast<f32>(r7i.w);
    r6i.w = bitcast<i32>(t563);
    // 869: add r6.w, r6.w, r16.z
    let t564 = bitcast<f32>(r6i.w) + bitcast<f32>(r16i.z);
    r6i.w = bitcast<i32>(t564);
    // 870: add r7.w, r16.x, l(1.00000001e-10)
    let t565 = bitcast<f32>(r16i.x) + 1.0e-10;
    r7i.w = bitcast<i32>(t565);
    // 871: div r3.z, r3.z, r7.w
    let t566 = bitcast<f32>(r3i.z) / bitcast<f32>(r7i.w);
    r3i.z = bitcast<i32>(t566);
    // 872: ge r7.w, r19.y, r19.z
    r7i.w = select(i32(0i), i32(-1i), r19.y >= r19.z);
    // 873: and r7.w, r7.w, l(1065353216)
    r7i.w = r7i.w & 1065353216i;
    // 874: add r8.y, -r19.z, r19.y
    let t567 = (-r19.z) + r19.y;
    r8i.y = bitcast<i32>(t567);
    // 875: mad r7.w, r7.w, r8.y, r19.z
    let t568 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.y) + r19.z;
    r7i.w = bitcast<i32>(t568);
    // 876: ge r8.y, r19.x, r7.w
    r8i.y = select(i32(0i), i32(-1i), r19.x >= bitcast<f32>(r7i.w));
    // 877: and r8.y, r8.y, l(1065353216)
    r8i.y = r8i.y & 1065353216i;
    // 878: add r10.x, -r7.w, r19.x
    r10.x = (-bitcast<f32>(r7i.w)) + r19.x;
    // 879: mad r7.w, r8.y, r10.x, r7.w
    let t569 = bitcast<f32>(r8i.y) * r10.x + bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t569);
    // 880: min r7.w, r16.x, r7.w
    let t570 = min(bitcast<f32>(r16i.x), bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t570);
    // 881: add r10.xyz, |r6.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t571 = abs(vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10.x = t571.x;
    r10.y = t571.y;
    r10.z = t571.z;
    // 882: frc r10.xyz, r10.xyzx
    let t572 = fract(r10.xyz);
    r10.x = t572.x;
    r10.y = t572.y;
    r10.z = t572.z;
    // 883: mad r10.xyz, r10.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t573 = r10.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10.x = t573.x;
    r10.y = t573.y;
    r10.z = t573.z;
    // 884: add_sat r10.xyz, |r10.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t574 = saturate(abs(r10.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r10.x = t574.x;
    r10.y = t574.y;
    r10.z = t574.z;
    // 885: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t575 = r10.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r10.x = t575.x;
    r10.y = t575.y;
    r10.z = t575.z;
    // 886: mad r10.xyz, r3.z, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t576 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * r10.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r10.x = t576.x;
    r10.y = t576.y;
    r10.z = t576.z;
    // 887: mul r3.z, r20.x, l(5.00000000e-01)
    let t577 = r20.x * 0.5;
    r3i.z = bitcast<i32>(t577);
    // 888: max r3.z, r3.z, l(0.00000000e+00)
    let t578 = max(bitcast<f32>(r3i.z), 0.0);
    r3i.z = bitcast<i32>(t578);
    // 889: min r3.z, r3.z, l(5.00000000e-01)
    let t579 = min(bitcast<f32>(r3i.z), 0.5);
    r3i.z = bitcast<i32>(t579);
    // 890: mad_sat r6.w, r9.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t580 = saturate(r9.z * -0.5 + 1.0);
    r6i.w = bitcast<i32>(t580);
    // 891: add r3.y, r3.y, -r6.w
    r3.y = r3.y + (-bitcast<f32>(r6i.w));
    // 892: mad_sat r3.y, r3.z, r3.y, r6.w
    r3.y = saturate(bitcast<f32>(r3i.z) * r3.y + bitcast<f32>(r6i.w));
    // 893: mov_sat r20.x, r20.x
    r20.x = saturate(r20.x);
    // 894: mul r3.z, r14.x, r20.x
    let t581 = bitcast<f32>(r14i.x) * r20.x;
    r3i.z = bitcast<i32>(t581);
    // 895: max r3.y, r3.z, r3.y
    r3.y = max(bitcast<f32>(r3i.z), r3.y);
    // 896: mad r10.xyz, r7.w, r10.xyzx, -r17.xzwx
    let t582 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r10.xyz + (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r10.x = t582.x;
    r10.y = t582.y;
    r10.z = t582.z;
    // 897: mad r10.xyz, r3.y, r10.xyzx, r17.xzwx
    let t583 = r3.yyy * r10.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r10.x = t583.x;
    r10.y = t583.y;
    r10.z = t583.z;
    // 898: mad r3.y, r14.z, l(-5.00000000e-01), l(1.00000000e+00)
    r3.y = bitcast<f32>(r14i.z) * -0.5 + 1.0;
    // 899: add_sat r3.z, r13.w, l(2.00000003e-01)
    let t584 = saturate(bitcast<f32>(r13i.w) + 0.2);
    r3i.z = bitcast<i32>(t584);
    // 900: add r3.z, r3.y, r3.z
    let t585 = r3.y + bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t585);
    // 901: mul r3.z, r3.z, l(-4.00000006e-01)
    let t586 = bitcast<f32>(r3i.z) * -0.4;
    r3i.z = bitcast<i32>(t586);
    // 902: add r3.y, r3.y, r3.y
    r3.y = r3.y + r3.y;
    // 903: div r3.y, r3.z, r3.y
    r3.y = bitcast<f32>(r3i.z) / r3.y;
    // 904: add_sat r3.y, r3.y, l(4.00000006e-01)
    r3.y = saturate(r3.y + 0.4);
    // 905: mul r3.y, r8.z, r3.y
    r3.y = bitcast<f32>(r8i.z) * r3.y;
    // 906: mul r3.y, r21.w, r3.y
    r3.y = bitcast<f32>(r21i.w) * r3.y;
    // 907: mul r3.y, r15.x, r3.y
    r3.y = bitcast<f32>(r15i.x) * r3.y;
    // 908: mul r3.y, r8.w, r3.y
    r3.y = r8.w * r3.y;
    // 909: mul r3.z, r0.w, r3.y
    let t587 = bitcast<f32>(r0i.w) * r3.y;
    r3i.z = bitcast<i32>(t587);
    // 910: mad r8.yzw, r18.yyzw, r22.x, r6.x
    let t588 = r18.yzw * r22.xxx + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x));
    r8i.y = bitcast<i32>(t588.x);
    r8i.z = bitcast<i32>(t588.y);
    r8.w = t588.z;
    // 911: mad r6.xyw, r20.yzyw, r22.y, r6.y
    let t589 = r20.yzw * r22.yyy + vec3<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.y), bitcast<f32>(r6i.y));
    r6i.x = bitcast<i32>(t589.x);
    r6i.y = bitcast<i32>(t589.y);
    r6i.w = bitcast<i32>(t589.z);
    // 912: mul r6.xyw, r6.xyxw, r8.yzyw
    let t590 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w);
    r6i.x = bitcast<i32>(t590.x);
    r6i.y = bitcast<i32>(t590.y);
    r6i.w = bitcast<i32>(t590.z);
    // 913: mad r8.yzw, r15.yyzw, r6.z, r5.w
    let t591 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r8i.y = bitcast<i32>(t591.x);
    r8i.z = bitcast<i32>(t591.y);
    r8.w = t591.z;
    // 914: mul r6.xyz, r6.xywx, r8.yzwy
    let t592 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w)) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w);
    r6i.x = bitcast<i32>(t592.x);
    r6i.y = bitcast<i32>(t592.y);
    r6i.z = bitcast<i32>(t592.z);
    // 915: mul r6.xyz, r13.xyzx, r6.xyzx
    let t593 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t593.x);
    r6i.y = bitcast<i32>(t593.y);
    r6i.z = bitcast<i32>(t593.z);
    // 916: mad r6.xyz, r6.xyzx, r10.xyzx, r21.xyzx
    let t594 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * r10.xyz + r21.xyz;
    r6i.x = bitcast<i32>(t594.x);
    r6i.y = bitcast<i32>(t594.y);
    r6i.z = bitcast<i32>(t594.z);
    // 917: lt r5.w, l(5.00000000e-01), r3.z
    r5i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r3i.z));
    // 918: mad r0.w, r3.y, r0.w, l(-5.00000000e-01)
    let t595 = r3.y * bitcast<f32>(r0i.w) + -0.5;
    r0i.w = bitcast<i32>(t595);
    // 919: mad r0.w, -r0.w, l(2.00000000e+00), l(1.00000000e+00)
    let t596 = (-bitcast<f32>(r0i.w)) * 2.0 + 1.0;
    r0i.w = bitcast<i32>(t596);
    // 920: add r8.yzw, -r9.xxyw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t597 = (-r9.xyw) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.y = bitcast<i32>(t597.x);
    r8i.z = bitcast<i32>(t597.y);
    r8.w = t597.z;
    // 921: mad r8.yzw, -r0.w, r8.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t598 = (-vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.y = bitcast<i32>(t598.x);
    r8i.z = bitcast<i32>(t598.y);
    r8.w = t598.z;
    // 922: add r0.w, r3.z, r3.z
    let t599 = bitcast<f32>(r3i.z) + bitcast<f32>(r3i.z);
    r0i.w = bitcast<i32>(t599);
    // 923: mul r9.xyz, r9.xywx, r0.w
    let t600 = r9.xyw * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r9.x = t600.x;
    r9.y = t600.y;
    r9.z = t600.z;
    // 924: movc_sat r8.yzw, r5.w, r8.yyzw, r9.xxyz
    let t601 = saturate(select(r9.xyz, vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w), (r5i.www != vec3<i32>(0i))));
    r8i.y = bitcast<i32>(t601.x);
    r8i.z = bitcast<i32>(t601.y);
    r8.w = t601.z;
    // 925: mad r6.xyz, r7.xyzx, r6.xyzx, r8.yzwy
    let t602 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w);
    r6i.x = bitcast<i32>(t602.x);
    r6i.y = bitcast<i32>(t602.y);
    r6i.z = bitcast<i32>(t602.z);
    // 926: add r6.xyz, r6.xyzx, r12.xzwx
    let t603 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(r12.x, bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r6i.x = bitcast<i32>(t603.x);
    r6i.y = bitcast<i32>(t603.y);
    r6i.z = bitcast<i32>(t603.z);
    // 927: min r0.w, r11.w, l(1.00000000e+00)
    let t604 = min(bitcast<f32>(r11i.w), 1.0);
    r0i.w = bitcast<i32>(t604);
    // 928: max r0.w, r0.w, l(9.80000019e-01)
    let t605 = max(bitcast<f32>(r0i.w), 0.98);
    r0i.w = bitcast<i32>(t605);
    // 929: max r6.xyz, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t606 = max(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r6i.x = bitcast<i32>(t606.x);
    r6i.y = bitcast<i32>(t606.y);
    r6i.z = bitcast<i32>(t606.z);
    // 930: min r6.xyz, r0.w, r6.xyzx
    let t607 = min(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t607.x);
    r6i.y = bitcast<i32>(t607.y);
    r6i.z = bitcast<i32>(t607.z);
    // 931: mad r5.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r11.xyzx
    let t608 = r5.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r11.xyz;
    r5.x = t608.x;
    r5.y = t608.y;
    r5.z = t608.z;
    // 932: dp3 r0.w, r5.xyzx, r5.xyzx
    let t609 = dot(r5.xyz, r5.xyz);
    r0i.w = bitcast<i32>(t609);
    // 933: max r0.w, r0.w, l(1.17549435e-38)
    let t610 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t610);
    // 934: rsq r0.w, r0.w
    let t611 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t611);
    // 935: mul r5.xyz, r0.w, r5.xyzx
    let t612 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz;
    r5.x = t612.x;
    r5.y = t612.y;
    r5.z = t612.z;
    // 936: dp3 r0.w, -r5.xyzx, r1.xyzx
    let t613 = dot((-r5.xyz), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t613);
    // 937: dp3 r3.y, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.y = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 938: add r5.xyz, r3.y, -cb0[7].xyzx
    let t614 = r3.yyy + (-ac_light_color().xyz);
    r5.x = t614.x;
    r5.y = t614.y;
    r5.z = t614.z;
    // 939: mad_sat r5.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t615 = saturate(r5.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r5.x = t615.x;
    r5.y = t615.y;
    r5.z = t615.z;
    // 940: mad r4.xyz, r4.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t616 = r4.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t616.x;
    r4.y = t616.y;
    r4.z = t616.z;
    // 941: dp3 r3.y, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.y = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 942: add r7.xyz, -r4.xyzx, r3.y
    let t617 = (-r4.xyz) + r3.yyy;
    r7i.x = bitcast<i32>(t617.x);
    r7i.y = bitcast<i32>(t617.y);
    r7i.z = bitcast<i32>(t617.z);
    // 943: add_sat r4.xyz, r4.xyzx, -r7.xyzx
    let t618 = saturate(r4.xyz + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))));
    r4.x = t618.x;
    r4.y = t618.y;
    r4.z = t618.z;
    // 944: dp3 r1.x, v9.xyzx, r1.xyzx
    let t619 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t619);
    // 945: add_sat r0.w, r0.w, l(2.50000000e-01)
    let t620 = saturate(bitcast<f32>(r0i.w) + 0.25);
    r0i.w = bitcast<i32>(t620);
    // 946: mul r0.w, r0.w, cb4[20].z
    let t621 = bitcast<f32>(r0i.w) * m.ext[20].z;
    r0i.w = bitcast<i32>(t621);
    // 947: mul r5.xyz, r5.xyzx, r0.w
    let t622 = r5.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r5.x = t622.x;
    r5.y = t622.y;
    r5.z = t622.z;
    // 948: mul r4.xyz, r4.xyzx, r5.xyzx
    let t623 = r4.xyz * r5.xyz;
    r4.x = t623.x;
    r4.y = t623.y;
    r4.z = t623.z;
    // 949: max r0.w, r14.w, r1.x
    let t624 = max(bitcast<f32>(r14i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t624);
    // 950: add r0.w, r0.w, l(5.00000000e-01)
    let t625 = bitcast<f32>(r0i.w) + 0.5;
    r0i.w = bitcast<i32>(t625);
    // 951: add_sat r0.w, -r0.w, l(1.00000000e+00)
    let t626 = saturate((-bitcast<f32>(r0i.w)) + 1.0);
    r0i.w = bitcast<i32>(t626);
    // 952: mul r0.w, r0.w, r10.w
    let t627 = bitcast<f32>(r0i.w) * r10.w;
    r0i.w = bitcast<i32>(t627);
    // 953: mad r1.xyz, r4.xyzx, r0.w, r6.xyzx
    let t628 = r4.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r1i.x = bitcast<i32>(t628.x);
    r1.y = t628.y;
    r1i.z = bitcast<i32>(t628.z);
    // 954: mul r4.x, cb4[17].w, l(1.00001001e+00)
    r4.x = m.ext[17].w * 1.00001;
    // 955: mad r0.w, cb4[17].z, l(8.00000012e-01), l(2.00000003e-01)
    let t629 = m.ext[17].z * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t629);
    // 956: add r5.xyz, -r2.xyzx, cb4[16].xyzx
    let t630 = (-vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z)) + m.ext[16].xyz;
    r5.x = t630.x;
    r5.y = t630.y;
    r5.z = t630.z;
    // 957: mad r5.xyz, r0.w, r5.xyzx, r2.xyzx
    let t631 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r5.x = t631.x;
    r5.y = t631.y;
    r5.z = t631.z;
    // 958: max r5.xyz, r5.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t632 = max(r5.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r5.x = t632.x;
    r5.y = t632.y;
    r5.z = t632.z;
    // 959: min r5.xyz, r5.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t633 = min(r5.xyz, vec3<f32>(0.95, 0.95, 0.95));
    r5.x = t633.x;
    r5.y = t633.y;
    r5.z = t633.z;
    // 960: mul r0.w, cb4[24].z, cb4[24].y
    let t634 = m.color1.z * m.color1.y;
    r0i.w = bitcast<i32>(t634);
    // 961: mul r0.w, r0.w, cb4[24].w
    let t635 = bitcast<f32>(r0i.w) * m.color1.w;
    r0i.w = bitcast<i32>(t635);
    // 962: mul r3.y, r0.w, l(3.49999994e-01)
    r3.y = bitcast<f32>(r0i.w) * 0.35;
    // 963: mad r0.w, r0.w, l(3.90000010e+00), l(1.00000001e-01)
    let t636 = bitcast<f32>(r0i.w) * 3.9 + 0.1;
    r0i.w = bitcast<i32>(t636);
    // 964: mad r0.w, r8.x, r0.w, r3.y
    let t637 = bitcast<f32>(r8i.x) * bitcast<f32>(r0i.w) + r3.y;
    r0i.w = bitcast<i32>(t637);
    // 965: add r0.w, r0.w, l(-3.49999994e-01)
    let t638 = bitcast<f32>(r0i.w) + -0.35;
    r0i.w = bitcast<i32>(t638);
    // 966: max r0.w, r0.w, l(0.00000000e+00)
    let t639 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t639);
    // 967: min r0.w, r0.w, l(8.99999976e-01)
    let t640 = min(bitcast<f32>(r0i.w), 0.9);
    r0i.w = bitcast<i32>(t640);
    // 968: min r0.w, r0.w, cb4[20].w
    let t641 = min(bitcast<f32>(r0i.w), m.ext[20].w);
    r0i.w = bitcast<i32>(t641);
    // 969: add r5.xyz, -r1.xyzx, r5.xyzx
    let t642 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + r5.xyz;
    r5.x = t642.x;
    r5.y = t642.y;
    r5.z = t642.z;
    // 970: mad r1.xyz, r0.w, r5.xyzx, r1.xyzx
    let t643 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r5.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t643.x);
    r1.y = t643.y;
    r1i.z = bitcast<i32>(t643.z);
    // 971: add r2.xyz, -r1.xyzx, r2.xyzx
    let t644 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z);
    r2.x = t644.x;
    r2i.y = bitcast<i32>(t644.y);
    r2.z = t644.z;
    // 972: mad o0.xyz, cb4[21].x, r2.xyzx, r1.xyzx
    let t645 = m.ext[21].xxx * vec3<f32>(r2.x, bitcast<f32>(r2i.y), r2.z) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    o0.x = t645.x;
    o0.y = t645.y;
    o0.z = t645.z;
    // 973: mul r0.xw, r0.xxxy, cb0[22].xxxy
    let t646 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t646.x);
    r0i.w = bitcast<i32>(t646.y);
    // 974: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 975: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t647 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t647);
    // 976: movc r0.y, r1.x, r0.y, r0.w
    r0i.y = select(r0i.w, r0i.y, (r1i.x != i32(0i)));
    // 977: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t648 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t648.x);
    r0i.y = bitcast<i32>(t648.y);
    // 978: ge r0.w, r0.x, -r0.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 979: frc r0.x, |r0.x|
    let t649 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t649);
    // 980: movc r0.x, r0.w, r0.x, -r0.x
    let t650 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.w != i32(0i)));
    r0i.x = bitcast<i32>(t650);
    // 981: ge r0.w, r0.y, -r0.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 982: frc r0.y, |r0.y|
    let t651 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t651);
    // 983: movc r0.y, r0.w, r0.y, -r0.y
    let t652 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.w != i32(0i)));
    r0i.y = bitcast<i32>(t652);
    // 984: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t653 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t653.x);
    r0i.y = bitcast<i32>(t653.y);
    // 985: ftoi r0.xy, r0.xyxx
    let t654 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t654.x;
    r0i.y = t654.y;
    // 986: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 987: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 988: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t655 = 0.0625 * ac_acs_alpha_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t655);
    // 989: mov_sat r4.x, r4.x
    r4.x = saturate(r4.x);
    // 990: ge r0.y, r4.x, r0.x
    r0i.y = select(i32(0i), i32(-1i), r4.x >= bitcast<f32>(r0i.x));
    // 991: max r0.w, r1.w, r3.x
    let t656 = max(r1.w, r3.x);
    r0i.w = bitcast<i32>(t656);
    // 992: max r0.z, r0.z, r0.w
    r0.z = max(r0.z, bitcast<f32>(r0i.w));
    // 993: max r0.z, r4.w, r0.z
    r0.z = max(r4.w, r0.z);
    // 994: mad r0.z, -r2.w, r3.w, r0.z
    r0.z = (-bitcast<f32>(r2i.w)) * bitcast<f32>(r3i.w) + r0.z;
    // 995: mad r0.z, cb4[18].y, r0.z, r4.w
    r0.z = m.ext[18].y * r0.z + r4.w;
    // 996: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t657 = saturate(r0.z * 1.00001);
    r0i.w = bitcast<i32>(t657);
    // 997: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 998: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t658 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t658.x;
    r0i.y = t658.y;
    // 999: add r0.x, -r0.z, r0.x
    let t659 = (-r0.z) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t659);
    // 1000: mad r0.x, cb4[22].y, r0.x, r0.z
    let t660 = m.ext[22].y * bitcast<f32>(r0i.x) + r0.z;
    r0i.x = bitcast<i32>(t660);
    // 1001: min r0.x, r0.x, r0.z
    let t661 = min(bitcast<f32>(r0i.x), r0.z);
    r0i.x = bitcast<i32>(t661);
    // 1002: mul r0.x, r0.x, cb4[18].w
    let t662 = bitcast<f32>(r0i.x) * m.ext[18].w;
    r0i.x = bitcast<i32>(t662);
    // 1003: min r0.x, r0.x, r0.y
    let t663 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t663);
    // 1004: add r0.y, r0.x, l(-8.99999961e-03)
    let t664 = bitcast<f32>(r0i.x) + -0.009;
    r0i.y = bitcast<i32>(t664);
    // 1005: round_pi r0.y, r0.y
    let t665 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t665);
    // 1006: min r0.x, r0.y, r0.x
    let t666 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t666);
    // 1007: add r0.y, -r12.y, r0.x
    let t667 = (-r12.y) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t667);
    // 1008: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 1009: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 1010: mov o0.w, r0.x
    let t668 = bitcast<f32>(r0i.x);
    o0.w = t668;
    // 1011: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs_alpha(i, front, ac_main_shadow(i));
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
const ac_acs_alpha_line_icb = array<vec4<f32>, 16>(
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
fn ac_acs_alpha_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t228 = 0.0625 * ac_acs_alpha_line_icb[r0i.y + 0].x;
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
const ac_acs_alpha_cut_icb = array<vec4<f32>, 16>(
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
fn ac_acs_alpha_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t61 = 0.0625 * ac_acs_alpha_cut_icb[r0i.z + 0].x;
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
    _ = ac_acs_alpha_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_alpha_line(i, false, ac_main_shadow(i));
}
