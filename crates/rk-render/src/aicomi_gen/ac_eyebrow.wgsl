// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/eyebrow, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_eyebrow_icb = array<vec4<f32>, 19>(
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
fn ac_eyebrow(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 42: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 43: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 44: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 45: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 46: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0i.z = bitcast<i32>(t4.y);
    r0i.w = bitcast<i32>(t4.z);
    // 47: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 48: movc r1.y, r0.x, r0.z, cb0[65].z
    r1i.y = select(bitcast<i32>(ac_view_col(1).z), r0i.z, (r0i.x != i32(0i)));
    // 49: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 50: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0i.z = t5.y;
    // 51: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 52: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0i.z = bitcast<i32>(t6.z);
    // 53: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 54: add r0.xy, r0.z, r0.xwxx
    let t8 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 55: mad r0.zw, cb4[5].w, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -4.00000006e-01), l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 1.20000005e+00)
    let t9 = m.ext[5].ww * vec2<f32>(-2.0, -0.4) + vec2<f32>(2.0, 1.2);
    r0i.z = bitcast<i32>(t9.x);
    r0i.w = bitcast<i32>(t9.y);
    // 56: round_ne r1.w, cb4[5].w
    let t10 = round(m.ext[5].w);
    r1i.w = bitcast<i32>(t10);
    // 57: add r0.w, -r0.z, r0.w
    let t11 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t11);
    // 58: mad r0.z, r1.w, r0.w, r0.z
    let t12 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t12);
    // 59: mul r2.xy, cb4[6].zwzz, l(8.99999976e-01, 1.00001001e+00, 0.00000000e+00, 0.00000000e+00)
    let t13 = m.ext[6].zw * vec2<f32>(0.9, 1.00001);
    r2.x = t13.x;
    r2.y = t13.y;
    // 60: add r0.w, r0.z, l(-1.00000000e+00)
    let t14 = bitcast<f32>(r0i.z) + -1.0;
    r0i.w = bitcast<i32>(t14);
    // 61: mul r0.w, r0.w, l(-2.00000003e-01)
    let t15 = bitcast<f32>(r0i.w) * -0.2;
    r0i.w = bitcast<i32>(t15);
    // 62: mad r2.zw, cb4[6].x, l(0.00000000e+00, 0.00000000e+00, -6.00000024e-01, -6.00000024e-01), l(0.00000000e+00, 0.00000000e+00, 1.29999995e+00, 2.99999952e-01)
    let t16 = m.ext[6].xx * vec2<f32>(-0.6, -0.6) + vec2<f32>(1.3, 0.29999995);
    r2i.z = bitcast<i32>(t16.x);
    r2i.w = bitcast<i32>(t16.y);
    // 63: mul r1.w, r2.w, l(-5.00000000e-01)
    let t17 = bitcast<f32>(r2i.w) * -0.5;
    r1i.w = bitcast<i32>(t17);
    // 64: mad r3.x, v5.x, r0.z, r0.w
    r3.x = v5.x * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.w);
    // 65: mad r3.y, v5.y, r2.z, r1.w
    r3.y = v5.y * bitcast<f32>(r2i.z) + bitcast<f32>(r1i.w);
    // 66: sample_b_indexable(texture2d) r3.xyzw, r3.xyxx, t0.xyzw, s1, l(-3.00000000e+00)
    r3 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(0.0), -3.0).xyzw;
    // 67: mul r0.z, r3.x, cb4[1].w
    let t18 = r3.x * m.ext[1].w;
    r0i.z = bitcast<i32>(t18);
    // 68: mul r0.z, r3.w, r0.z
    let t19 = r3.w * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t19);
    // 69: add r4.xyz, -cb4[0].xyzx, cb4[1].xyzx
    let t20 = (-m.ext[0].xyz) + m.ext[1].xyz;
    r4.x = t20.x;
    r4.y = t20.y;
    r4.z = t20.z;
    // 70: mad r4.xyz, r0.z, r4.xyzx, cb4[0].xyzx
    let t21 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz + m.ext[0].xyz;
    r4.x = t21.x;
    r4.y = t21.y;
    r4.z = t21.z;
    // 71: mul r0.z, r3.y, cb4[2].w
    let t22 = r3.y * m.ext[2].w;
    r0i.z = bitcast<i32>(t22);
    // 72: mul r0.z, r3.w, r0.z
    let t23 = r3.w * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t23);
    // 73: add r5.xyz, -r4.xyzx, cb4[2].xyzx
    let t24 = (-r4.xyz) + m.ext[2].xyz;
    r5i.x = bitcast<i32>(t24.x);
    r5i.y = bitcast<i32>(t24.y);
    r5i.z = bitcast<i32>(t24.z);
    // 74: mad r4.xyz, r0.z, r5.xyzx, r4.xyzx
    let t25 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + r4.xyz;
    r4.x = t25.x;
    r4.y = t25.y;
    r4.z = t25.z;
    // 75: mul r0.z, r3.z, cb4[3].w
    let t26 = r3.z * m.ext[3].w;
    r0i.z = bitcast<i32>(t26);
    // 76: mul r0.z, r3.w, r0.z
    let t27 = r3.w * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t27);
    // 77: add r3.xyz, -r4.xyzx, cb4[3].xyzx
    let t28 = (-r4.xyz) + m.ext[3].xyz;
    r3.x = t28.x;
    r3.y = t28.y;
    r3.z = t28.z;
    // 78: mad r3.xyz, r0.z, r3.xyzx, r4.xyzx
    let t29 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz + r4.xyz;
    r3.x = t29.x;
    r3.y = t29.y;
    r3.z = t29.z;
    // 79: mad r4.xyz, r3.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t30 = r3.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r4.x = t30.x;
    r4.y = t30.y;
    r4.z = t30.z;
    // 80: sample_c_lz_indexable(texture2d) r0.z, v4.xyxx, t1.x, s0, v4.z
    let t31 = ac_shadow;
    r0i.z = bitcast<i32>(t31);
    // 81: add r0.w, -cb3[27].x, l(1.00000000e+00)
    let t32 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r0i.w = bitcast<i32>(t32);
    // 82: mad r0.z, r0.z, cb3[27].x, r0.w
    let t33 = bitcast<f32>(r0i.z) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t33);
    // 83: ge r0.w, l(0.00000000e+00), v4.z
    r0i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 84: ge r1.w, v4.z, l(1.00000000e+00)
    r1i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 85: or r0.w, r0.w, r1.w
    r0i.w = r0i.w | r1i.w;
    // 86: movc r0.z, r0.w, l(1.00000000e+00), r0.z
    r0i.z = select(r0i.z, bitcast<i32>(1.0), (r0i.w != i32(0i)));
    // 87: mul r0.z, r0.z, cb2[11].z
    let t34 = bitcast<f32>(r0i.z) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r0i.z = bitcast<i32>(t34);
    // 88: max r0.w, cb0[7].y, cb0[7].x
    let t35 = max(ac_light_color().y, ac_light_color().x);
    r0i.w = bitcast<i32>(t35);
    // 89: max r0.w, r0.w, cb0[7].z
    let t36 = max(bitcast<f32>(r0i.w), ac_light_color().z);
    r0i.w = bitcast<i32>(t36);
    // 90: add r0.w, r0.w, l(1.00000001e-07)
    let t37 = bitcast<f32>(r0i.w) + 1.0e-7;
    r0i.w = bitcast<i32>(t37);
    // 91: div r5.xyz, cb0[7].xyzx, r0.w
    let t38 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r5i.x = bitcast<i32>(t38.x);
    r5i.y = bitcast<i32>(t38.y);
    r5i.z = bitcast<i32>(t38.z);
    // 92: dp3 r1.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t39 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r1i.w = bitcast<i32>(t39);
    // 93: mul_sat r1.w, r1.w, l(1.00000000e+01)
    let t40 = saturate(bitcast<f32>(r1i.w) * 10.0);
    r1i.w = bitcast<i32>(t40);
    // 94: mad r2.z, r1.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t41 = bitcast<f32>(r1i.w) * -2.0 + 3.0;
    r2i.z = bitcast<i32>(t41);
    // 95: mul r1.w, r1.w, r1.w
    let t42 = bitcast<f32>(r1i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t42);
    // 96: mul r1.w, r1.w, r2.z
    let t43 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.z);
    r1i.w = bitcast<i32>(t43);
    // 97: dp3 r2.z, cb0[6].xyzx, cb0[6].xyzx
    let t44 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r2i.z = bitcast<i32>(t44);
    // 98: max r2.z, r2.z, l(1.17549435e-38)
    let t45 = max(bitcast<f32>(r2i.z), 1.1754944e-38);
    r2i.z = bitcast<i32>(t45);
    // 99: rsq r2.z, r2.z
    let t46 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t46);
    // 100: mul r6.xyz, r2.z, cb0[6].xyzx
    let t47 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r6.x = t47.x;
    r6.y = t47.y;
    r6.z = t47.z;
    // 101: min r1.w, r1.w, l(1.00000000e+00)
    let t48 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t48);
    // 102: mad r7.xyz, cb0[6].xyzx, r2.z, -r1.xyzx
    let t49 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r7i.x = bitcast<i32>(t49.x);
    r7i.y = bitcast<i32>(t49.y);
    r7.z = t49.z;
    // 103: mad r1.xyz, r1.w, r7.xyzx, r1.xyzx
    let t50 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t50.x);
    r1i.y = bitcast<i32>(t50.y);
    r1i.z = bitcast<i32>(t50.z);
    // 104: dp3 r1.w, v7.xyzx, v7.xyzx
    let t51 = dot(v7.xyz, v7.xyz);
    r1i.w = bitcast<i32>(t51);
    // 105: rsq r1.w, r1.w
    let t52 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t52);
    // 106: mul r7.xyz, r1.w, v7.xyzx
    let t53 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * v7.xyz;
    r7i.x = bitcast<i32>(t53.x);
    r7i.y = bitcast<i32>(t53.y);
    r7.z = t53.z;
    // 107: dp3 r1.x, r1.xyzx, r7.xyzx
    let t54 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z));
    r1i.x = bitcast<i32>(t54);
    // 108: mov_sat r1.y, r1.x
    let t55 = saturate(bitcast<f32>(r1i.x));
    r1i.y = bitcast<i32>(t55);
    // 109: add r1.y, r1.y, l(3.00000012e-01)
    let t56 = bitcast<f32>(r1i.y) + 0.3;
    r1i.y = bitcast<i32>(t56);
    // 110: mad r1.y, r1.y, l(-7.40740716e-01), l(1.00000000e+00)
    let t57 = bitcast<f32>(r1i.y) * -0.7407407 + 1.0;
    r1i.y = bitcast<i32>(t57);
    // 111: div r0.xy, r0.xyxx, v1.w
    let t58 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t58.x);
    r0i.y = bitcast<i32>(t58.y);
    // 112: min r1.z, cb0[11].x, cb2[11].y
    let t59 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r1i.z = bitcast<i32>(t59);
    // 113: ftoi r1.z, r1.z
    r1i.z = i32(bitcast<f32>(r1i.z));
    // 114: add r8.xyz, v2.xyzx, -cb0[20].xyzx
    let t60 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r8i.x = bitcast<i32>(t60.x);
    r8i.y = bitcast<i32>(t60.y);
    r8i.z = bitcast<i32>(t60.z);
    // 115: dp3 r1.w, r8.xyzx, r8.xyzx
    let t61 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r1i.w = bitcast<i32>(t61);
    // 116: mad_sat r1.w, r1.w, cb3[31].x, cb3[31].y
    let t62 = saturate(bitcast<f32>(r1i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r1i.w = bitcast<i32>(t62);
    // 117: mov r8.xyz, l(0, 0, 0, 0)
    let t63 = vec3<i32>(0i, 0i, 0i);
    r8i.x = t63.x;
    r8i.y = t63.y;
    r8i.z = t63.z;
    // 118: mov r2.z, l(0)
    r2i.z = 0i;
    // 119: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 120: uge r2.w, r2.z, r1.z
        r2i.w = select(i32(0i), i32(-1i), bitcast<u32>(r2i.z) >= bitcast<u32>(r1i.z));
        // 121: breakp_nz r2.w
        if (r2i.w != 0i) { break; }
        // 122: ushr r2.w, r2.z, l(2)
        r2i.w = bitcast<i32>(bitcast<u32>(r2i.z) >> (bitcast<u32>(2i) & u32(31u)));
        // 123: and r4.w, r2.z, l(3)
        r4i.w = r2i.z & 3i;
        // 124: dp4 r2.w, cb2[r2.w + 12].xyzw, icb[r4.w + 0].xyzw
        let t64 = dot(ac_per_draw(r2i.w + 12).xyzw, ac_eyebrow_icb[r4i.w + 0].xyzw);
        r2i.w = bitcast<i32>(t64);
        // 125: ftoi r2.w, r2.w
        r2i.w = i32(bitcast<f32>(r2i.w));
        // 126: mad r9.xyz, -v2.xyzx, cb1[r2.w + 0].w, cb1[r2.w + 0].xyzx
        let t65 = (-v2.xyz) * ac_add_light(i, r2i.w, 0).www + ac_add_light(i, r2i.w, 0).xyz;
        r9i.x = bitcast<i32>(t65.x);
        r9i.y = bitcast<i32>(t65.y);
        r9i.z = bitcast<i32>(t65.z);
        // 127: dp3 r4.w, r9.xyzx, r9.xyzx
        let t66 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
        r4i.w = bitcast<i32>(t66);
        // 128: max r4.w, r4.w, l(6.10351563e-05)
        let t67 = max(bitcast<f32>(r4i.w), 6.1035156e-5);
        r4i.w = bitcast<i32>(t67);
        // 129: rsq r5.w, r4.w
        let t68 = inverseSqrt(bitcast<f32>(r4i.w));
        r5i.w = bitcast<i32>(t68);
        // 130: mul r9.xyz, r5.w, r9.xyzx
        let t69 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r9i.x = bitcast<i32>(t69.x);
        r9i.y = bitcast<i32>(t69.y);
        r9i.z = bitcast<i32>(t69.z);
        // 131: rcp r5.w, r4.w
        let t70 = 1.0 / bitcast<f32>(r4i.w);
        r5i.w = bitcast<i32>(t70);
        // 132: mul r4.w, r4.w, cb1[r2.w + 512].x
        let t71 = bitcast<f32>(r4i.w) * ac_add_light(i, r2i.w, 512).x;
        r4i.w = bitcast<i32>(t71);
        // 133: mad r4.w, -r4.w, r4.w, l(1.00000000e+00)
        let t72 = (-bitcast<f32>(r4i.w)) * bitcast<f32>(r4i.w) + 1.0;
        r4i.w = bitcast<i32>(t72);
        // 134: max r4.w, r4.w, l(0.00000000e+00)
        let t73 = max(bitcast<f32>(r4i.w), 0.0);
        r4i.w = bitcast<i32>(t73);
        // 135: mul r4.w, r4.w, r4.w
        let t74 = bitcast<f32>(r4i.w) * bitcast<f32>(r4i.w);
        r4i.w = bitcast<i32>(t74);
        // 136: mul r4.w, r4.w, r5.w
        let t75 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w);
        r4i.w = bitcast<i32>(t75);
        // 137: dp3 r5.w, cb1[r2.w + 768].xyzx, r9.xyzx
        let t76 = dot(ac_add_light(i, r2i.w, 768).xyz, vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
        r5i.w = bitcast<i32>(t76);
        // 138: mad_sat r5.w, r5.w, cb1[r2.w + 512].z, cb1[r2.w + 512].w
        let t77 = saturate(bitcast<f32>(r5i.w) * ac_add_light(i, r2i.w, 512).z + ac_add_light(i, r2i.w, 512).w);
        r5i.w = bitcast<i32>(t77);
        // 139: mul r5.w, r5.w, r5.w
        let t78 = bitcast<f32>(r5i.w) * bitcast<f32>(r5i.w);
        r5i.w = bitcast<i32>(t78);
        // 140: mul r4.w, r4.w, r5.w
        let t79 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w);
        r4i.w = bitcast<i32>(t79);
        // 141: ftoi r5.w, cb3[r2.w + 33].w
        r5i.w = i32(ac_add_shadow(r2i.w, 33).w);
        // 142: ige r6.w, r5.w, l(0)
        r6i.w = select(i32(0i), i32(-1i), r5i.w >= 0i);
        // 143: if_nz r6.w
        if (r6i.w != 0i) {
            // 144: ne r6.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r2.w + 33].z
            r6i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r2i.w, 33).z);
            // 145: if_nz r6.w
            if (r6i.w != 0i) {
                // 146: ge r10.xyz, |r9.zzyz|, |r9.xyxx|
                let t80 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.y))) >= abs(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.x))));
                r10i.x = t80.x;
                r10i.y = t80.y;
                r10i.z = t80.z;
                // 147: and r6.w, r10.y, r10.x
                r6i.w = r10i.y & r10i.x;
                // 148: lt r10.xyw, -r9.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t81 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.y), bitcast<f32>(r9i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r10i.x = t81.x;
                r10i.y = t81.y;
                r10i.w = t81.z;
                // 149: movc r10.xy, r10.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t82 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r10i.xy != vec2<i32>(0i)));
                r10i.x = t82.x;
                r10i.y = t82.y;
                // 150: and r8.w, r10.w, l(1065353216)
                r8i.w = r10i.w & 1065353216i;
                // 151: movc r8.w, r10.z, r10.y, r8.w
                r8i.w = select(r8i.w, r10i.y, (r10i.z != i32(0i)));
                // 152: movc r6.w, r6.w, r10.x, r8.w
                r6i.w = select(r8i.w, r10i.x, (r6i.w != i32(0i)));
                // 153: round_z r8.w, cb3[r2.w + 33].w
                let t83 = trunc(ac_add_shadow(r2i.w, 33).w);
                r8i.w = bitcast<i32>(t83);
                // 154: add r6.w, r6.w, r8.w
                let t84 = bitcast<f32>(r6i.w) + bitcast<f32>(r8i.w);
                r6i.w = bitcast<i32>(t84);
                // 155: ftoi r5.w, r6.w
                r5i.w = i32(bitcast<f32>(r6i.w));
                // 156: endif
            }
            // 157: ishl r5.w, r5.w, l(2)
            r5i.w = r5i.w << (bitcast<u32>(2i) & u32(31u));
            // 158: mul r10.xyzw, v2.y, cb3[r5.w + 290].xyzw
            let t85 = v2.yyyy * ac_add_shadow(r5i.w, 290).xyzw;
            r10i.x = bitcast<i32>(t85.x);
            r10i.y = bitcast<i32>(t85.y);
            r10i.z = bitcast<i32>(t85.z);
            r10i.w = bitcast<i32>(t85.w);
            // 159: mad r10.xyzw, cb3[r5.w + 289].xyzw, v2.x, r10.xyzw
            let t86 = ac_add_shadow(r5i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
            r10i.x = bitcast<i32>(t86.x);
            r10i.y = bitcast<i32>(t86.y);
            r10i.z = bitcast<i32>(t86.z);
            r10i.w = bitcast<i32>(t86.w);
            // 160: mad r10.xyzw, cb3[r5.w + 291].xyzw, v2.z, r10.xyzw
            let t87 = ac_add_shadow(r5i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
            r10i.x = bitcast<i32>(t87.x);
            r10i.y = bitcast<i32>(t87.y);
            r10i.z = bitcast<i32>(t87.z);
            r10i.w = bitcast<i32>(t87.w);
            // 161: add r10.xyzw, r10.xyzw, cb3[r5.w + 292].xyzw
            let t88 = vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) + ac_add_shadow(r5i.w, 292).xyzw;
            r10i.x = bitcast<i32>(t88.x);
            r10i.y = bitcast<i32>(t88.y);
            r10i.z = bitcast<i32>(t88.z);
            r10i.w = bitcast<i32>(t88.w);
            // 162: div r10.xyz, r10.xyzx, r10.w
            let t89 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) / vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w));
            r10i.x = bitcast<i32>(t89.x);
            r10i.y = bitcast<i32>(t89.y);
            r10i.z = bitcast<i32>(t89.z);
            // 163: sample_c_lz_indexable(texture2d) r5.w, r10.xyxx, t2.x, s0, r10.z
            let t90 = 1.0;
            r5i.w = bitcast<i32>(t90);
            // 164: add r6.w, l(1.00000000e+00), -cb3[r2.w + 33].x
            let t91 = 1.0 + (-ac_add_shadow(r2i.w, 33).x);
            r6i.w = bitcast<i32>(t91);
            // 165: mad r5.w, r5.w, cb3[r2.w + 33].x, r6.w
            let t92 = bitcast<f32>(r5i.w) * ac_add_shadow(r2i.w, 33).x + bitcast<f32>(r6i.w);
            r5i.w = bitcast<i32>(t92);
            // 166: ge r6.w, l(0.00000000e+00), r10.z
            r6i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r10i.z));
            // 167: ge r8.w, r10.z, l(1.00000000e+00)
            r8i.w = select(i32(0i), i32(-1i), bitcast<f32>(r10i.z) >= 1.0);
            // 168: or r6.w, r6.w, r8.w
            r6i.w = r6i.w | r8i.w;
            // 169: movc r5.w, r6.w, l(1.00000000e+00), r5.w
            r5i.w = select(r5i.w, bitcast<i32>(1.0), (r6i.w != i32(0i)));
            // 170: else
        } else {
            // 171: mov r5.w, l(1.00000000e+00)
            r5i.w = bitcast<i32>(1.0);
            // 172: endif
        }
        // 173: add r6.w, -r5.w, l(1.00000000e+00)
        let t93 = (-bitcast<f32>(r5i.w)) + 1.0;
        r6i.w = bitcast<i32>(t93);
        // 174: mad r5.w, r1.w, r6.w, r5.w
        let t94 = bitcast<f32>(r1i.w) * bitcast<f32>(r6i.w) + bitcast<f32>(r5i.w);
        r5i.w = bitcast<i32>(t94);
        // 175: and r6.w, cb2[10].x, cb1[r2.w + 1280].x
        r6i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r2i.w, 1280).x);
        // 176: mul r4.w, r4.w, r5.w
        let t95 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w);
        r4i.w = bitcast<i32>(t95);
        // 177: mul r10.xyz, r4.w, cb1[r2.w + 256].xyzx
        let t96 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * ac_add_light(i, r2i.w, 256).xyz;
        r10i.x = bitcast<i32>(t96.x);
        r10i.y = bitcast<i32>(t96.y);
        r10i.z = bitcast<i32>(t96.z);
        // 178: dp3_sat r2.w, r7.xyzx, r9.xyzx
        let t97 = saturate(dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))));
        r2i.w = bitcast<i32>(t97);
        // 179: mad r9.xyz, r10.xyzx, r2.w, r8.xyzx
        let t98 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
        r9i.x = bitcast<i32>(t98.x);
        r9i.y = bitcast<i32>(t98.y);
        r9i.z = bitcast<i32>(t98.z);
        // 180: movc r8.xyz, r6.w, r9.xyzx, r8.xyzx
        let t99 = select(r8i.xyz, r9i.xyz, (r6i.www != vec3<i32>(0i)));
        r8i.x = t99.x;
        r8i.y = t99.y;
        r8i.z = t99.z;
        // 181: iadd r2.z, r2.z, l(1)
        r2i.z = r2i.z + 1i;
        // 182: endloop
    }
    // 183: mov r9.xyz, l(0, 0, 0, 0)
    let t100 = vec3<i32>(0i, 0i, 0i);
    r9i.x = t100.x;
    r9i.y = t100.y;
    r9i.z = t100.z;
    // 184: mov r2.z, l(0)
    r2i.z = 0i;
    // 185: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 186: uge r2.w, r2.z, r1.z
        r2i.w = select(i32(0i), i32(-1i), bitcast<u32>(r2i.z) >= bitcast<u32>(r1i.z));
        // 187: breakp_nz r2.w
        if (r2i.w != 0i) { break; }
        // 188: ushr r2.w, r2.z, l(2)
        r2i.w = bitcast<i32>(bitcast<u32>(r2i.z) >> (bitcast<u32>(2i) & u32(31u)));
        // 189: and r4.w, r2.z, l(3)
        r4i.w = r2i.z & 3i;
        // 190: dp4 r2.w, cb2[r2.w + 12].xyzw, icb[r4.w + 0].xyzw
        let t101 = dot(ac_per_draw(r2i.w + 12).xyzw, ac_eyebrow_icb[r4i.w + 0].xyzw);
        r2i.w = bitcast<i32>(t101);
        // 191: ftoi r2.w, r2.w
        r2i.w = i32(bitcast<f32>(r2i.w));
        // 192: mad r10.xyz, -v2.xyzx, cb1[r2.w + 0].w, cb1[r2.w + 0].xyzx
        let t102 = (-v2.xyz) * ac_add_light(i, r2i.w, 0).www + ac_add_light(i, r2i.w, 0).xyz;
        r10i.x = bitcast<i32>(t102.x);
        r10i.y = bitcast<i32>(t102.y);
        r10i.z = bitcast<i32>(t102.z);
        // 193: dp3 r4.w, r10.xyzx, r10.xyzx
        let t103 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r4i.w = bitcast<i32>(t103);
        // 194: max r4.w, r4.w, l(6.10351563e-05)
        let t104 = max(bitcast<f32>(r4i.w), 6.1035156e-5);
        r4i.w = bitcast<i32>(t104);
        // 195: rsq r5.w, r4.w
        let t105 = inverseSqrt(bitcast<f32>(r4i.w));
        r5i.w = bitcast<i32>(t105);
        // 196: mul r10.xyz, r5.w, r10.xyzx
        let t106 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
        r10i.x = bitcast<i32>(t106.x);
        r10i.y = bitcast<i32>(t106.y);
        r10i.z = bitcast<i32>(t106.z);
        // 197: rcp r5.w, r4.w
        let t107 = 1.0 / bitcast<f32>(r4i.w);
        r5i.w = bitcast<i32>(t107);
        // 198: mul r4.w, r4.w, cb1[r2.w + 512].x
        let t108 = bitcast<f32>(r4i.w) * ac_add_light(i, r2i.w, 512).x;
        r4i.w = bitcast<i32>(t108);
        // 199: mad r4.w, -r4.w, r4.w, l(1.00000000e+00)
        let t109 = (-bitcast<f32>(r4i.w)) * bitcast<f32>(r4i.w) + 1.0;
        r4i.w = bitcast<i32>(t109);
        // 200: max r4.w, r4.w, l(0.00000000e+00)
        let t110 = max(bitcast<f32>(r4i.w), 0.0);
        r4i.w = bitcast<i32>(t110);
        // 201: mul r4.w, r4.w, r4.w
        let t111 = bitcast<f32>(r4i.w) * bitcast<f32>(r4i.w);
        r4i.w = bitcast<i32>(t111);
        // 202: mul r4.w, r4.w, r5.w
        let t112 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w);
        r4i.w = bitcast<i32>(t112);
        // 203: dp3 r5.w, cb1[r2.w + 768].xyzx, r10.xyzx
        let t113 = dot(ac_add_light(i, r2i.w, 768).xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
        r5i.w = bitcast<i32>(t113);
        // 204: mad_sat r5.w, r5.w, cb1[r2.w + 512].z, cb1[r2.w + 512].w
        let t114 = saturate(bitcast<f32>(r5i.w) * ac_add_light(i, r2i.w, 512).z + ac_add_light(i, r2i.w, 512).w);
        r5i.w = bitcast<i32>(t114);
        // 205: mul r5.w, r5.w, r5.w
        let t115 = bitcast<f32>(r5i.w) * bitcast<f32>(r5i.w);
        r5i.w = bitcast<i32>(t115);
        // 206: mul r4.w, r4.w, r5.w
        let t116 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w);
        r4i.w = bitcast<i32>(t116);
        // 207: ftoi r5.w, cb3[r2.w + 33].w
        r5i.w = i32(ac_add_shadow(r2i.w, 33).w);
        // 208: ige r6.w, r5.w, l(0)
        r6i.w = select(i32(0i), i32(-1i), r5i.w >= 0i);
        // 209: if_nz r6.w
        if (r6i.w != 0i) {
            // 210: ne r6.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r2.w + 33].z
            r6i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r2i.w, 33).z);
            // 211: if_nz r6.w
            if (r6i.w != 0i) {
                // 212: ge r11.xyz, |r10.zzyz|, |r10.xyxx|
                let t117 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.y))) >= abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))));
                r11i.x = t117.x;
                r11i.y = t117.y;
                r11i.z = t117.z;
                // 213: and r6.w, r11.y, r11.x
                r6i.w = r11i.y & r11i.x;
                // 214: lt r11.xyw, -r10.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t118 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r11i.x = t118.x;
                r11i.y = t118.y;
                r11i.w = t118.z;
                // 215: movc r11.xy, r11.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t119 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r11i.xy != vec2<i32>(0i)));
                r11i.x = t119.x;
                r11i.y = t119.y;
                // 216: and r8.w, r11.w, l(1065353216)
                r8i.w = r11i.w & 1065353216i;
                // 217: movc r8.w, r11.z, r11.y, r8.w
                r8i.w = select(r8i.w, r11i.y, (r11i.z != i32(0i)));
                // 218: movc r6.w, r6.w, r11.x, r8.w
                r6i.w = select(r8i.w, r11i.x, (r6i.w != i32(0i)));
                // 219: round_z r8.w, cb3[r2.w + 33].w
                let t120 = trunc(ac_add_shadow(r2i.w, 33).w);
                r8i.w = bitcast<i32>(t120);
                // 220: add r6.w, r6.w, r8.w
                let t121 = bitcast<f32>(r6i.w) + bitcast<f32>(r8i.w);
                r6i.w = bitcast<i32>(t121);
                // 221: ftoi r5.w, r6.w
                r5i.w = i32(bitcast<f32>(r6i.w));
                // 222: endif
            }
            // 223: ishl r5.w, r5.w, l(2)
            r5i.w = r5i.w << (bitcast<u32>(2i) & u32(31u));
            // 224: mul r11.xyzw, v2.y, cb3[r5.w + 290].xyzw
            let t122 = v2.yyyy * ac_add_shadow(r5i.w, 290).xyzw;
            r11i.x = bitcast<i32>(t122.x);
            r11i.y = bitcast<i32>(t122.y);
            r11i.z = bitcast<i32>(t122.z);
            r11i.w = bitcast<i32>(t122.w);
            // 225: mad r11.xyzw, cb3[r5.w + 289].xyzw, v2.x, r11.xyzw
            let t123 = ac_add_shadow(r5i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t123.x);
            r11i.y = bitcast<i32>(t123.y);
            r11i.z = bitcast<i32>(t123.z);
            r11i.w = bitcast<i32>(t123.w);
            // 226: mad r11.xyzw, cb3[r5.w + 291].xyzw, v2.z, r11.xyzw
            let t124 = ac_add_shadow(r5i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t124.x);
            r11i.y = bitcast<i32>(t124.y);
            r11i.z = bitcast<i32>(t124.z);
            r11i.w = bitcast<i32>(t124.w);
            // 227: add r11.xyzw, r11.xyzw, cb3[r5.w + 292].xyzw
            let t125 = vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) + ac_add_shadow(r5i.w, 292).xyzw;
            r11i.x = bitcast<i32>(t125.x);
            r11i.y = bitcast<i32>(t125.y);
            r11i.z = bitcast<i32>(t125.z);
            r11i.w = bitcast<i32>(t125.w);
            // 228: div r11.xyz, r11.xyzx, r11.w
            let t126 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) / vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
            r11i.x = bitcast<i32>(t126.x);
            r11i.y = bitcast<i32>(t126.y);
            r11i.z = bitcast<i32>(t126.z);
            // 229: sample_c_lz_indexable(texture2d) r5.w, r11.xyxx, t2.x, s0, r11.z
            let t127 = 1.0;
            r5i.w = bitcast<i32>(t127);
            // 230: add r6.w, l(1.00000000e+00), -cb3[r2.w + 33].x
            let t128 = 1.0 + (-ac_add_shadow(r2i.w, 33).x);
            r6i.w = bitcast<i32>(t128);
            // 231: mad r5.w, r5.w, cb3[r2.w + 33].x, r6.w
            let t129 = bitcast<f32>(r5i.w) * ac_add_shadow(r2i.w, 33).x + bitcast<f32>(r6i.w);
            r5i.w = bitcast<i32>(t129);
            // 232: ge r6.w, l(0.00000000e+00), r11.z
            r6i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r11i.z));
            // 233: ge r8.w, r11.z, l(1.00000000e+00)
            r8i.w = select(i32(0i), i32(-1i), bitcast<f32>(r11i.z) >= 1.0);
            // 234: or r6.w, r6.w, r8.w
            r6i.w = r6i.w | r8i.w;
            // 235: movc r5.w, r6.w, l(1.00000000e+00), r5.w
            r5i.w = select(r5i.w, bitcast<i32>(1.0), (r6i.w != i32(0i)));
            // 236: else
        } else {
            // 237: mov r5.w, l(1.00000000e+00)
            r5i.w = bitcast<i32>(1.0);
            // 238: endif
        }
        // 239: add r6.w, -r5.w, l(1.00000000e+00)
        let t130 = (-bitcast<f32>(r5i.w)) + 1.0;
        r6i.w = bitcast<i32>(t130);
        // 240: mad r5.w, r1.w, r6.w, r5.w
        let t131 = bitcast<f32>(r1i.w) * bitcast<f32>(r6i.w) + bitcast<f32>(r5i.w);
        r5i.w = bitcast<i32>(t131);
        // 241: and r6.w, cb2[10].x, cb1[r2.w + 1280].x
        r6i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r2i.w, 1280).x);
        // 242: mul r4.w, r4.w, r5.w
        let t132 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w);
        r4i.w = bitcast<i32>(t132);
        // 243: mul r11.xyz, r4.w, cb1[r2.w + 256].xyzx
        let t133 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * ac_add_light(i, r2i.w, 256).xyz;
        r11i.x = bitcast<i32>(t133.x);
        r11i.y = bitcast<i32>(t133.y);
        r11i.z = bitcast<i32>(t133.z);
        // 244: dp3 r2.w, r10.xyzx, r7.xyzx
        let t134 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z));
        r2i.w = bitcast<i32>(t134);
        // 245: mad r2.w, r2.w, l(5.00000000e-01), l(5.00000000e-01)
        let t135 = bitcast<f32>(r2i.w) * 0.5 + 0.5;
        r2i.w = bitcast<i32>(t135);
        // 246: mad r10.xyz, r2.w, r11.xyzx, r9.xyzx
        let t136 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r10i.x = bitcast<i32>(t136.x);
        r10i.y = bitcast<i32>(t136.y);
        r10i.z = bitcast<i32>(t136.z);
        // 247: movc r9.xyz, r6.w, r10.xyzx, r9.xyzx
        let t137 = select(r9i.xyz, r10i.xyz, (r6i.www != vec3<i32>(0i)));
        r9i.x = t137.x;
        r9i.y = t137.y;
        r9i.z = t137.z;
        // 248: iadd r2.z, r2.z, l(1)
        r2i.z = r2i.z + 1i;
        // 249: endloop
    }
    // 250: add r9.xyz, -r8.xyzx, r9.xyzx
    let t138 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t138.x);
    r9i.y = bitcast<i32>(t138.y);
    r9i.z = bitcast<i32>(t138.z);
    // 251: mad r8.xyz, r9.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t139 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t139.x);
    r8i.y = bitcast<i32>(t139.y);
    r8i.z = bitcast<i32>(t139.z);
    // 252: log r9.xyz, r8.xyzx
    let t140 = log2(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r9i.x = bitcast<i32>(t140.x);
    r9i.y = bitcast<i32>(t140.y);
    r9i.z = bitcast<i32>(t140.z);
    // 253: mul r9.xyz, r9.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t141 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r9i.x = bitcast<i32>(t141.x);
    r9i.y = bitcast<i32>(t141.y);
    r9i.z = bitcast<i32>(t141.z);
    // 254: max r9.xyz, r9.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t142 = max(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r9i.x = bitcast<i32>(t142.x);
    r9i.y = bitcast<i32>(t142.y);
    r9i.z = bitcast<i32>(t142.z);
    // 255: min r9.xyz, r9.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t143 = min(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r9i.x = bitcast<i32>(t143.x);
    r9i.y = bitcast<i32>(t143.y);
    r9i.z = bitcast<i32>(t143.z);
    // 256: mov_sat r8.xyz, r8.xyzx
    let t144 = saturate(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r8i.x = bitcast<i32>(t144.x);
    r8i.y = bitcast<i32>(t144.y);
    r8i.z = bitcast<i32>(t144.z);
    // 257: add r8.xyz, r9.xyzx, r8.xyzx
    let t145 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t145.x);
    r8i.y = bitcast<i32>(t145.y);
    r8i.z = bitcast<i32>(t145.z);
    // 258: dp3 r1.z, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t146 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.z = bitcast<i32>(t146);
    // 259: add r1.w, -r1.y, l(1.00000000e+00)
    let t147 = (-bitcast<f32>(r1i.y)) + 1.0;
    r1i.w = bitcast<i32>(t147);
    // 260: mad_sat r0.z, r0.z, r1.w, r1.z
    let t148 = saturate(bitcast<f32>(r0i.z) * bitcast<f32>(r1i.w) + bitcast<f32>(r1i.z));
    r0i.z = bitcast<i32>(t148);
    // 261: max r9.xyz, r5.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t149 = max(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r9i.x = bitcast<i32>(t149.x);
    r9i.y = bitcast<i32>(t149.y);
    r9i.z = bitcast<i32>(t149.z);
    // 262: min r9.xyz, r9.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t150 = min(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r9i.x = bitcast<i32>(t150.x);
    r9i.y = bitcast<i32>(t150.y);
    r9i.z = bitcast<i32>(t150.z);
    // 263: dp3 r1.w, r9.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t151 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r1i.w = bitcast<i32>(t151);
    // 264: ge r2.z, r9.y, r9.z
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r9i.y) >= bitcast<f32>(r9i.z));
    // 265: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 266: add r10.xy, -r9.zyzz, r9.yzyy
    let t152 = (-vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.y))) + vec2<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r10i.x = bitcast<i32>(t152.x);
    r10i.y = bitcast<i32>(t152.y);
    // 267: mad r10.xy, r2.z, r10.xyxx, r9.zyzz
    let t153 = vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y)) + vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.y));
    r10i.x = bitcast<i32>(t153.x);
    r10i.y = bitcast<i32>(t153.y);
    // 268: ge r2.z, r9.x, r10.x
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r9i.x) >= bitcast<f32>(r10i.x));
    // 269: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 270: mov r10.z, r9.x
    r10i.z = r9i.x;
    // 271: add r11.xyz, -r10.xyzx, r10.zyxz
    let t154 = (-vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))) + vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.y), bitcast<f32>(r10i.x));
    r11i.x = bitcast<i32>(t154.x);
    r11i.y = bitcast<i32>(t154.y);
    r11i.z = bitcast<i32>(t154.z);
    // 272: mad r10.xyz, r2.z, r11.xyzx, r10.xyzx
    let t155 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r10i.x = bitcast<i32>(t155.x);
    r10i.y = bitcast<i32>(t155.y);
    r10i.z = bitcast<i32>(t155.z);
    // 273: min r2.z, r10.y, r10.z
    let t156 = min(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r2i.z = bitcast<i32>(t156);
    // 274: add r2.z, -r2.z, r10.x
    let t157 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r10i.x);
    r2i.z = bitcast<i32>(t157);
    // 275: add r2.w, r10.x, l(1.00000001e-10)
    let t158 = bitcast<f32>(r10i.x) + 1.0e-10;
    r2i.w = bitcast<i32>(t158);
    // 276: div r2.z, r2.z, r2.w
    let t159 = bitcast<f32>(r2i.z) / bitcast<f32>(r2i.w);
    r2i.z = bitcast<i32>(t159);
    // 277: mad r1.w, r1.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t160 = bitcast<f32>(r1i.w) * -0.3 + 0.3;
    r1i.w = bitcast<i32>(t160);
    // 278: max r0.w, r0.w, l(0.00000000e+00)
    let t161 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t161);
    // 279: max r1.w, r0.w, r1.w
    let t162 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t162);
    // 280: mul r9.xyz, r1.w, r9.xyzx
    let t163 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t163.x);
    r9i.y = bitcast<i32>(t163.y);
    r9i.z = bitcast<i32>(t163.z);
    // 281: mad r1.w, r2.z, l(2.50000000e-01), l(1.00000000e+00)
    let t164 = bitcast<f32>(r2i.z) * 0.25 + 1.0;
    r1i.w = bitcast<i32>(t164);
    // 282: mul r9.xyz, r1.w, r9.xyzx
    let t165 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t165.x);
    r9i.y = bitcast<i32>(t165.y);
    r9i.z = bitcast<i32>(t165.z);
    // 283: log r10.xyz, r9.xyzx
    let t166 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r10i.x = bitcast<i32>(t166.x);
    r10i.y = bitcast<i32>(t166.y);
    r10i.z = bitcast<i32>(t166.z);
    // 284: mul r11.xyz, r10.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t167 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r11i.x = bitcast<i32>(t167.x);
    r11i.y = bitcast<i32>(t167.y);
    r11i.z = bitcast<i32>(t167.z);
    // 285: max r11.xyz, r11.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t168 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r11i.x = bitcast<i32>(t168.x);
    r11i.y = bitcast<i32>(t168.y);
    r11i.z = bitcast<i32>(t168.z);
    // 286: min r11.xyz, r11.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t169 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r11i.x = bitcast<i32>(t169.x);
    r11i.y = bitcast<i32>(t169.y);
    r11i.z = bitcast<i32>(t169.z);
    // 287: mov_sat r9.xyz, r9.xyzx
    let t170 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t170.x);
    r9i.y = bitcast<i32>(t170.y);
    r9i.z = bitcast<i32>(t170.z);
    // 288: add r11.xyz, r11.xyzx, r9.xyzx
    let t171 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r11i.x = bitcast<i32>(t171.x);
    r11i.y = bitcast<i32>(t171.y);
    r11i.z = bitcast<i32>(t171.z);
    // 289: dp3 r1.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t172 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t172);
    // 290: mad r2.w, r0.z, l(6.99999988e-01), l(3.00000012e-01)
    let t173 = bitcast<f32>(r0i.z) * 0.7 + 0.3;
    r2i.w = bitcast<i32>(t173);
    // 291: mad r1.w, r1.w, l(8.00000012e-01), l(2.00000003e-01)
    let t174 = bitcast<f32>(r1i.w) * 0.8 + 0.2;
    r1i.w = bitcast<i32>(t174);
    // 292: mul r1.w, r1.w, r2.w
    let t175 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t175);
    // 293: min r12.xy, r1.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t176 = min(vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), vec2<f32>(1.0, 10.0));
    r12.x = t176.x;
    r12.y = t176.y;
    // 294: mad r13.xyzw, r12.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r13 = r12.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 295: add r1.w, r12.y, l(-1.00000000e+00)
    let t177 = r12.y + -1.0;
    r1i.w = bitcast<i32>(t177);
    // 296: mul r1.w, r1.w, l(1.11111112e-01)
    let t178 = bitcast<f32>(r1i.w) * 0.11111111;
    r1i.w = bitcast<i32>(t178);
    // 297: max r1.w, r1.w, l(0.00000000e+00)
    let t179 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t179);
    // 298: add r12.yzw, -r13.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t180 = (-r13.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r12.y = t180.x;
    r12.z = t180.y;
    r12.w = t180.z;
    // 299: mad r12.yzw, r1.w, r12.yyzw, r13.xxyz
    let t181 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r12.yzw + r13.xyz;
    r12.y = t181.x;
    r12.z = t181.y;
    r12.w = t181.z;
    // 300: add r1.w, r4.y, r4.x
    let t182 = r4.y + r4.x;
    r1i.w = bitcast<i32>(t182);
    // 301: add r1.w, r4.z, r1.w
    let t183 = r4.z + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t183);
    // 302: mad r1.w, r1.w, l(-6.66666701e-02), l(2.00000003e-01)
    let t184 = bitcast<f32>(r1i.w) * -0.06666667 + 0.2;
    r1i.w = bitcast<i32>(t184);
    // 303: add_sat r12.yzw, r1.w, r12.yyzw
    let t185 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r12.yzw);
    r12.y = t185.x;
    r12.z = t185.y;
    r12.w = t185.z;
    // 304: mov_sat r2.xyz, r2.xyzx
    let t186 = saturate(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)));
    r2.x = t186.x;
    r2.y = t186.y;
    r2i.z = bitcast<i32>(t186.z);
    // 305: ge r1.w, r3.y, r3.z
    r1i.w = select(i32(0i), i32(-1i), r3.y >= r3.z);
    // 306: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 307: mov r14.xy, r3.zyzz
    let t187 = r3.zy;
    r14.x = t187.x;
    r14.y = t187.y;
    // 308: mov r14.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t188 = vec2<f32>(-1.0, 0.6666667);
    r14.z = t188.x;
    r14.w = t188.y;
    // 309: add r15.xy, r3.yzyy, -r14.xyxx
    let t189 = r3.yz + (-r14.xy);
    r15.x = t189.x;
    r15.y = t189.y;
    // 310: mov r15.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t190 = vec2<f32>(1.0, -1.0);
    r15.z = t190.x;
    r15.w = t190.y;
    // 311: mad r14.xyzw, r1.w, r15.xyzw, r14.xyzw
    r14 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r15.xyzw + r14.xyzw;
    // 312: ge r1.w, r3.x, r14.x
    r1i.w = select(i32(0i), i32(-1i), r3.x >= r14.x);
    // 313: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 314: mov r15.xyz, r14.xywx
    let t191 = r14.xyw;
    r15.x = t191.x;
    r15.y = t191.y;
    r15.z = t191.z;
    // 315: mov r15.w, r3.x
    r15.w = r3.x;
    // 316: mov r14.xyw, r15.wywx
    let t192 = r15.wyx;
    r14.x = t192.x;
    r14.y = t192.y;
    r14.w = t192.z;
    // 317: add r14.xyzw, -r15.xyzw, r14.xyzw
    r14 = (-r15.xyzw) + r14.xyzw;
    // 318: mad r14.xyzw, r1.w, r14.xyzw, r15.xyzw
    r14 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xyzw + r15.xyzw;
    // 319: min r1.w, r14.y, r14.w
    let t193 = min(r14.y, r14.w);
    r1i.w = bitcast<i32>(t193);
    // 320: add r1.w, -r1.w, r14.x
    let t194 = (-bitcast<f32>(r1i.w)) + r14.x;
    r1i.w = bitcast<i32>(t194);
    // 321: add r2.w, -r14.y, r14.w
    let t195 = (-r14.y) + r14.w;
    r2i.w = bitcast<i32>(t195);
    // 322: mad r4.w, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t196 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r4i.w = bitcast<i32>(t196);
    // 323: div r2.w, r2.w, r4.w
    let t197 = bitcast<f32>(r2i.w) / bitcast<f32>(r4i.w);
    r2i.w = bitcast<i32>(t197);
    // 324: add r2.w, r2.w, r14.z
    let t198 = bitcast<f32>(r2i.w) + r14.z;
    r2i.w = bitcast<i32>(t198);
    // 325: add r4.w, r14.x, l(1.00000001e-10)
    let t199 = r14.x + 1.0e-10;
    r4i.w = bitcast<i32>(t199);
    // 326: div r1.w, r1.w, r4.w
    let t200 = bitcast<f32>(r1i.w) / bitcast<f32>(r4i.w);
    r1i.w = bitcast<i32>(t200);
    // 327: mul r4.w, r14.x, l(5.00000000e+01)
    let t201 = r14.x * 50.0;
    r4i.w = bitcast<i32>(t201);
    // 328: mov_sat r4.w, r4.w
    let t202 = saturate(bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t202);
    // 329: mad r5.w, r1.w, l(5.00000000e-01), l(5.00000000e-01)
    let t203 = bitcast<f32>(r1i.w) * 0.5 + 0.5;
    r5i.w = bitcast<i32>(t203);
    // 330: mul r4.w, r4.w, r5.w
    let t204 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w);
    r4i.w = bitcast<i32>(t204);
    // 331: mad r5.w, r14.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t205 = r14.x * -0.4 + 1.2;
    r5i.w = bitcast<i32>(t205);
    // 332: mul_sat r4.w, r4.w, r5.w
    let t206 = saturate(bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w));
    r4i.w = bitcast<i32>(t206);
    // 333: add r13.xyz, |r2.w|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t207 = abs(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r13.x = t207.x;
    r13.y = t207.y;
    r13.z = t207.z;
    // 334: frc r13.xyz, r13.xyzx
    let t208 = fract(r13.xyz);
    r13.x = t208.x;
    r13.y = t208.y;
    r13.z = t208.z;
    // 335: mad r13.xyz, r13.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t209 = r13.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r13.x = t209.x;
    r13.y = t209.y;
    r13.z = t209.z;
    // 336: add_sat r13.xyz, |r13.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t210 = saturate(abs(r13.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r13.x = t210.x;
    r13.y = t210.y;
    r13.z = t210.z;
    // 337: add r13.xyz, r13.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t211 = r13.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r13.x = t211.x;
    r13.y = t211.y;
    r13.z = t211.z;
    // 338: mad r13.xyz, r4.w, r13.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t212 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r13.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r13.x = t212.x;
    r13.y = t212.y;
    r13.z = t212.z;
    // 339: add_sat r1.w, r1.w, r1.w
    let t213 = saturate(bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t213);
    // 340: mad r13.xyz, r13.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t214 = r13.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r13.x = t214.x;
    r13.y = t214.y;
    r13.z = t214.z;
    // 341: mad r13.xyz, r1.w, r13.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t215 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r13.xyz + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r13.x = t215.x;
    r13.y = t215.y;
    r13.z = t215.z;
    // 342: mad r14.xy, r12.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t216 = r12.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r14.x = t216.x;
    r14.y = t216.y;
    // 343: add r1.w, r1.x, r13.w
    let t217 = bitcast<f32>(r1i.x) + r13.w;
    r1i.w = bitcast<i32>(t217);
    // 344: add r2.w, -r14.x, l(1.00000000e+00)
    let t218 = (-r14.x) + 1.0;
    r2i.w = bitcast<i32>(t218);
    // 345: mul r1.w, r1.w, r2.w
    let t219 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t219);
    // 346: add r2.w, r13.w, r13.w
    let t220 = r13.w + r13.w;
    r2i.w = bitcast<i32>(t220);
    // 347: div r1.w, r1.w, r2.w
    let t221 = bitcast<f32>(r1i.w) / bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t221);
    // 348: add_sat r1.w, r1.w, r14.x
    let t222 = saturate(bitcast<f32>(r1i.w) + r14.x);
    r1i.w = bitcast<i32>(t222);
    // 349: min r1.w, r12.x, r1.w
    let t223 = min(r12.x, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t223);
    // 350: add r13.xyz, -r12.yzwy, r13.xyzx
    let t224 = (-r12.yzw) + r13.xyz;
    r13.x = t224.x;
    r13.y = t224.y;
    r13.z = t224.z;
    // 351: mad r13.xyz, r1.w, r13.xyzx, r12.yzwy
    let t225 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r13.xyz + r12.yzw;
    r13.x = t225.x;
    r13.y = t225.y;
    r13.z = t225.z;
    // 352: dp2 r1.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r5.xzxx
    let t226 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z)));
    r1i.w = bitcast<i32>(t226);
    // 353: dp3 r2.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t227 = dot(r13.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t227);
    // 354: mul r4.w, r2.x, l(8.00000012e-01)
    let t228 = r2.x * 0.8;
    r4i.w = bitcast<i32>(t228);
    // 355: mad r1.w, r2.x, l(-6.00000024e-01), r1.w
    let t229 = r2.x * -0.6 + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t229);
    // 356: add r1.xw, r1.xxxw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 3.00000012e-01)
    let t230 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w)) + vec2<f32>(1.0, 0.3);
    r1i.x = bitcast<i32>(t230.x);
    r1i.w = bitcast<i32>(t230.y);
    // 357: add r14.xzw, -r13.xxyz, r2.w
    let t231 = (-r13.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r14.x = t231.x;
    r14.z = t231.y;
    r14.w = t231.z;
    // 358: mad r13.xyz, r1.w, r14.xzwx, r13.xyzx
    let t232 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xzw + r13.xyz;
    r13.x = t232.x;
    r13.y = t232.y;
    r13.z = t232.z;
    // 359: mov r7.w, l(1.00000000e+00)
    r7i.w = bitcast<i32>(1.0);
    // 360: dp4 r15.x, cb2[25].xyzw, r7.xyzw
    r15.x = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)));
    // 361: dp4 r15.y, cb2[26].xyzw, r7.xyzw
    r15.y = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)));
    // 362: dp4 r15.z, cb2[27].xyzw, r7.xyzw
    r15.z = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)));
    // 363: mul r16.xyzw, r7.yzzx, r7.xyzz
    r16 = vec4<f32>(bitcast<f32>(r7i.y), r7.z, r7.z, bitcast<f32>(r7i.x)) * vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, r7.z);
    // 364: dp4 r17.x, cb2[28].xyzw, r16.xyzw
    r17.x = dot(ac_sh(3).xyzw, r16.xyzw);
    // 365: dp4 r17.y, cb2[29].xyzw, r16.xyzw
    r17.y = dot(ac_sh(4).xyzw, r16.xyzw);
    // 366: dp4 r17.z, cb2[30].xyzw, r16.xyzw
    r17.z = dot(ac_sh(5).xyzw, r16.xyzw);
    // 367: mul r1.w, r7.y, r7.y
    let t233 = bitcast<f32>(r7i.y) * bitcast<f32>(r7i.y);
    r1i.w = bitcast<i32>(t233);
    // 368: mad r1.w, r7.x, r7.x, -r1.w
    let t234 = bitcast<f32>(r7i.x) * bitcast<f32>(r7i.x) + (-bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t234);
    // 369: mad r14.xzw, cb2[31].xxyz, r1.w, r17.xxyz
    let t235 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r17.xyz;
    r14.x = t235.x;
    r14.z = t235.y;
    r14.w = t235.z;
    // 370: add r14.xzw, r14.xxzw, r15.xxyz
    let t236 = r14.xzw + r15.xyz;
    r14.x = t236.x;
    r14.z = t236.y;
    r14.w = t236.z;
    // 371: max r14.xzw, r14.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t237 = max(r14.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t237.x;
    r14.z = t237.y;
    r14.w = t237.z;
    // 372: dp3 r1.w, r14.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t238 = dot(r14.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t238);
    // 373: add r15.xyz, -r14.xzwx, r1.w
    let t239 = (-r14.xzw) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t239.x;
    r15.y = t239.y;
    r15.z = t239.z;
    // 374: mad_sat r14.xzw, r15.xxyz, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r14.xxzw
    let t240 = saturate(r15.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r14.xzw);
    r14.x = t240.x;
    r14.z = t240.y;
    r14.w = t240.z;
    // 375: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t241 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t241.x);
    r10i.y = bitcast<i32>(t241.y);
    r10i.z = bitcast<i32>(t241.z);
    // 376: min r10.xyz, r10.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t242 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r10i.x = bitcast<i32>(t242.x);
    r10i.y = bitcast<i32>(t242.y);
    r10i.z = bitcast<i32>(t242.z);
    // 377: add r9.xyz, r9.xyzx, r10.xyzx
    let t243 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r9i.x = bitcast<i32>(t243.x);
    r9i.y = bitcast<i32>(t243.y);
    r9i.z = bitcast<i32>(t243.z);
    // 378: max r1.w, r9.y, r9.x
    let t244 = max(bitcast<f32>(r9i.y), bitcast<f32>(r9i.x));
    r1i.w = bitcast<i32>(t244);
    // 379: max r1.w, r9.z, r1.w
    let t245 = max(bitcast<f32>(r9i.z), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t245);
    // 380: min r1.w, r1.w, l(2.09999990e+00)
    let t246 = min(bitcast<f32>(r1i.w), 2.1);
    r1i.w = bitcast<i32>(t246);
    // 381: add r1.w, r1.w, l(-1.00000000e+00)
    let t247 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t247);
    // 382: mad r1.w, r1.w, l(4.54545438e-01), l(5.00000000e-01)
    let t248 = bitcast<f32>(r1i.w) * 0.45454544 + 0.5;
    r1i.w = bitcast<i32>(t248);
    // 383: max r1.w, r1.w, l(5.00000000e-01)
    let t249 = max(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t249);
    // 384: add r9.xyz, r14.xzwx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t250 = r14.xzw + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t250.x);
    r9i.y = bitcast<i32>(t250.y);
    r9i.z = bitcast<i32>(t250.z);
    // 385: mad r9.xyz, r1.w, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t251 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t251.x);
    r9i.y = bitcast<i32>(t251.y);
    r9i.z = bitcast<i32>(t251.z);
    // 386: mad r10.xyz, r9.xyzx, l(8.99999976e-01, 8.99999976e-01, 8.99999976e-01, 0.00000000e+00), l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00)
    let t252 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.9, 0.9, 0.9) + vec3<f32>(0.1, 0.1, 0.1);
    r10i.x = bitcast<i32>(t252.x);
    r10i.y = bitcast<i32>(t252.y);
    r10i.z = bitcast<i32>(t252.z);
    // 387: mul r14.xzw, r0.w, r5.xxyz
    let t253 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r14.x = t253.x;
    r14.z = t253.y;
    r14.w = t253.z;
    // 388: max r1.w, r14.z, r14.x
    let t254 = max(r14.z, r14.x);
    r1i.w = bitcast<i32>(t254);
    // 389: max r1.w, r14.w, r1.w
    let t255 = max(r14.w, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t255);
    // 390: mul r1.w, r0.w, r1.w
    let t256 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t256);
    // 391: max r1.w, r1.w, l(0.00000000e+00)
    let t257 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t257);
    // 392: min r1.w, r1.w, l(2.00000000e+00)
    let t258 = min(bitcast<f32>(r1i.w), 2.0);
    r1i.w = bitcast<i32>(t258);
    // 393: mad r13.xyz, r13.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t259 = r13.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r13.x = t259.x;
    r13.y = t259.y;
    r13.z = t259.z;
    // 394: add r1.w, r1.w, l(-1.00000000e+00)
    let t260 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t260);
    // 395: mad r1.w, r1.w, l(2.50000000e-01), l(5.00000000e-01)
    let t261 = bitcast<f32>(r1i.w) * 0.25 + 0.5;
    r1i.w = bitcast<i32>(t261);
    // 396: add r14.xzw, r10.xxyz, -r13.xxyz
    let t262 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + (-r13.xyz);
    r14.x = t262.x;
    r14.z = t262.y;
    r14.w = t262.z;
    // 397: mad r13.xyz, r1.w, r14.xzwx, r13.xyzx
    let t263 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xzw + r13.xyz;
    r13.x = t263.x;
    r13.y = t263.y;
    r13.z = t263.z;
    // 398: mad r9.xyz, r9.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t264 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r9i.x = bitcast<i32>(t264.x);
    r9i.y = bitcast<i32>(t264.y);
    r9i.z = bitcast<i32>(t264.z);
    // 399: dp3 r1.w, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t265 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t265);
    // 400: add r14.xzw, -r9.xxyz, r1.w
    let t266 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r14.x = t266.x;
    r14.z = t266.y;
    r14.w = t266.z;
    // 401: mad r9.xyz, r14.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r9.xyzx
    let t267 = r14.xzw * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t267.x);
    r9i.y = bitcast<i32>(t267.y);
    r9i.z = bitcast<i32>(t267.z);
    // 402: min r9.xyz, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t268 = min(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(1.0, 1.0, 1.0));
    r9i.x = bitcast<i32>(t268.x);
    r9i.y = bitcast<i32>(t268.y);
    r9i.z = bitcast<i32>(t268.z);
    // 403: add r14.xz, r0.z, l(-6.99999988e-01, 0.00000000e+00, -3.00000012e-01, 0.00000000e+00)
    let t269 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(-0.7, -0.3);
    r14.x = t269.x;
    r14.z = t269.y;
    // 404: mul_sat r14.xz, r14.xxzx, l(-2.50000024e+00, 0.00000000e+00, 2.50000024e+00, 0.00000000e+00)
    let t270 = saturate(r14.xz * vec2<f32>(-2.5000002, 2.5000002));
    r14.x = t270.x;
    r14.z = t270.y;
    // 405: mad r15.xy, r14.xzxx, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t271 = r14.xz * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r15.x = t271.x;
    r15.y = t271.y;
    // 406: mul r14.xz, r14.xxzx, r14.xxzx
    let t272 = r14.xz * r14.xz;
    r14.x = t272.x;
    r14.z = t272.y;
    // 407: mul r14.xz, r14.xxzx, r15.xxyx
    let t273 = r14.xz * r15.xy;
    r14.x = t273.x;
    r14.z = t273.y;
    // 408: min r14.xz, r14.xxzx, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t274 = min(r14.xz, vec2<f32>(1.0, 1.0));
    r14.x = t274.x;
    r14.z = t274.y;
    // 409: add r0.z, r1.y, r14.x
    let t275 = bitcast<f32>(r1i.y) + r14.x;
    r0i.z = bitcast<i32>(t275);
    // 410: min r0.z, r0.z, l(1.00000000e+00)
    let t276 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t276);
    // 411: mul r1.w, r12.x, r0.z
    let t277 = r12.x * bitcast<f32>(r0i.z);
    r1i.w = bitcast<i32>(t277);
    // 412: mul r1.w, r2.x, r1.w
    let t278 = r2.x * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t278);
    // 413: mul r2.x, r1.w, l(7.50000000e-01)
    r2.x = bitcast<f32>(r1i.w) * 0.75;
    // 414: mad r1.w, -r1.w, l(7.50000000e-01), l(1.00000000e+00)
    let t279 = (-bitcast<f32>(r1i.w)) * 0.75 + 1.0;
    r1i.w = bitcast<i32>(t279);
    // 415: add r0.z, -r0.z, r1.z
    let t280 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.z);
    r0i.z = bitcast<i32>(t280);
    // 416: add r0.z, r0.z, l(1.00000000e+00)
    let t281 = bitcast<f32>(r0i.z) + 1.0;
    r0i.z = bitcast<i32>(t281);
    // 417: min r0.z, r0.z, l(1.00000000e+00)
    let t282 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t282);
    // 418: add r0.z, r0.z, l(-1.00000000e+00)
    let t283 = bitcast<f32>(r0i.z) + -1.0;
    r0i.z = bitcast<i32>(t283);
    // 419: mad r0.z, r4.w, r0.z, l(1.00000000e+00)
    let t284 = bitcast<f32>(r4i.w) * bitcast<f32>(r0i.z) + 1.0;
    r0i.z = bitcast<i32>(t284);
    // 420: mul r0.z, r12.x, r0.z
    let t285 = r12.x * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t285);
    // 421: add r15.xyz, -r13.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t286 = (-r13.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r15.x = t286.x;
    r15.y = t286.y;
    r15.z = t286.z;
    // 422: mad r13.xyz, r0.z, r15.xyzx, r13.xyzx
    let t287 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r15.xyz + r13.xyz;
    r13.x = t287.x;
    r13.y = t287.y;
    r13.z = t287.z;
    // 423: mad r7.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r7.xyzx
    let t288 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z);
    r7i.x = bitcast<i32>(t288.x);
    r7i.y = bitcast<i32>(t288.y);
    r7.z = t288.z;
    // 424: dp3 r0.z, r7.xyzx, r7.xyzx
    let t289 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z));
    r0i.z = bitcast<i32>(t289);
    // 425: max r0.z, r0.z, l(1.17549435e-38)
    let t290 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t290);
    // 426: rsq r0.z, r0.z
    let t291 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t291);
    // 427: mul r7.xyz, r0.z, r7.xyzx
    let t292 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z);
    r7i.x = bitcast<i32>(t292.x);
    r7i.y = bitcast<i32>(t292.y);
    r7.z = t292.z;
    // 428: dp3 r0.z, r6.xyzx, r7.xyzx
    let t293 = dot(r6.xyz, vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z));
    r0i.z = bitcast<i32>(t293);
    // 429: add r0.z, r0.z, l(3.00000000e+00)
    let t294 = bitcast<f32>(r0i.z) + 3.0;
    r0i.z = bitcast<i32>(t294);
    // 430: mul_sat r0.z, r0.z, l(2.50000000e-01)
    let t295 = saturate(bitcast<f32>(r0i.z) * 0.25);
    r0i.z = bitcast<i32>(t295);
    // 431: mad r6.xyz, r11.xyzx, r0.z, -r12.yzwy
    let t296 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + (-r12.yzw);
    r6.x = t296.x;
    r6.y = t296.y;
    r6.z = t296.z;
    // 432: mad r6.xyz, r12.x, r6.xyzx, r12.yzwy
    let t297 = r12.xxx * r6.xyz + r12.yzw;
    r6.x = t297.x;
    r6.y = t297.y;
    r6.z = t297.z;
    // 433: mov_sat r7.xyz, r6.xyzx
    let t298 = saturate(r6.xyz);
    r7i.x = bitcast<i32>(t298.x);
    r7i.y = bitcast<i32>(t298.y);
    r7.z = t298.z;
    // 434: add r6.xyz, r6.xyzx, -r7.xyzx
    let t299 = r6.xyz + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z));
    r6.x = t299.x;
    r6.y = t299.y;
    r6.z = t299.z;
    // 435: mad r6.xyz, r14.z, r6.xyzx, r7.xyzx
    let t300 = r14.zzz * r6.xyz + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z);
    r6.x = t300.x;
    r6.y = t300.y;
    r6.z = t300.z;
    // 436: max r0.z, r11.y, r11.x
    let t301 = max(bitcast<f32>(r11i.y), bitcast<f32>(r11i.x));
    r0i.z = bitcast<i32>(t301);
    // 437: max r0.z, r11.z, r0.z
    let t302 = max(bitcast<f32>(r11i.z), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t302);
    // 438: min r11.xy, r0.z, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t303 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec2<f32>(10.0, 7.0));
    r11i.x = bitcast<i32>(t303.x);
    r11i.y = bitcast<i32>(t303.y);
    // 439: mad r6.xyz, r10.xyzx, r14.y, r6.xyzx
    let t304 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * r14.yyy + r6.xyz;
    r6.x = t304.x;
    r6.y = t304.y;
    r6.z = t304.z;
    // 440: dp3 r0.z, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t305 = dot(r6.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t305);
    // 441: add r2.w, r11.x, l(-1.00000000e+00)
    let t306 = bitcast<f32>(r11i.x) + -1.0;
    r2i.w = bitcast<i32>(t306);
    // 442: add r11.xzw, -r6.xxyz, r0.z
    let t307 = (-r6.xyz) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r11i.x = bitcast<i32>(t307.x);
    r11i.z = bitcast<i32>(t307.y);
    r11i.w = bitcast<i32>(t307.z);
    // 443: mad r11.xzw, -r2.w, r11.xxzw, r6.xxyz
    let t308 = (-vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w))) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)) + r6.xyz;
    r11i.x = bitcast<i32>(t308.x);
    r11i.z = bitcast<i32>(t308.y);
    r11i.w = bitcast<i32>(t308.z);
    // 444: add r0.z, r0.w, l(-1.00000000e+00)
    let t309 = bitcast<f32>(r0i.w) + -1.0;
    r0i.z = bitcast<i32>(t309);
    // 445: min r0.w, r0.w, l(1.00000000e+00)
    let t310 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t310);
    // 446: dp3 r2.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t311 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t311);
    // 447: add r14.yzw, -r7.xxyz, r2.w
    let t312 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z)) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r14.y = t312.x;
    r14.z = t312.y;
    r14.w = t312.z;
    // 448: mad r7.xyz, r0.w, r14.yzwy, r7.xyzx
    let t313 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r14.yzw + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z);
    r7i.x = bitcast<i32>(t313.x);
    r7i.y = bitcast<i32>(t313.y);
    r7.z = t313.z;
    // 449: dp2 r0.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r5.xzxx
    let t314 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z)));
    r0i.w = bitcast<i32>(t314);
    // 450: add r2.w, r2.z, r11.y
    let t315 = bitcast<f32>(r2i.z) + bitcast<f32>(r11i.y);
    r2i.w = bitcast<i32>(t315);
    // 451: add r0.w, r0.w, r2.w
    let t316 = bitcast<f32>(r0i.w) + bitcast<f32>(r2i.w);
    r0i.w = bitcast<i32>(t316);
    // 452: add r0.w, r0.w, l(-8.00000012e-01)
    let t317 = bitcast<f32>(r0i.w) + -0.8;
    r0i.w = bitcast<i32>(t317);
    // 453: mad r0.w, r0.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t318 = bitcast<f32>(r0i.w) * -0.16129033 + 1.0;
    r0i.w = bitcast<i32>(t318);
    // 454: max r0.w, r0.w, l(3.30000013e-01)
    let t319 = max(bitcast<f32>(r0i.w), 0.33);
    r0i.w = bitcast<i32>(t319);
    // 455: min r0.w, r0.w, l(1.00000000e+00)
    let t320 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t320);
    // 456: dp3 r2.w, r5.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t321 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.w = bitcast<i32>(t321);
    // 457: add r5.xyz, r7.xyzx, r10.xyzx
    let t322 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r5i.x = bitcast<i32>(t322.x);
    r5i.y = bitcast<i32>(t322.y);
    r5i.z = bitcast<i32>(t322.z);
    // 458: mul_sat r5.xyz, r0.w, r5.xyzx
    let t323 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = bitcast<i32>(t323.x);
    r5i.y = bitcast<i32>(t323.y);
    r5i.z = bitcast<i32>(t323.z);
    // 459: mul r0.w, r12.x, r2.z
    let t324 = r12.x * bitcast<f32>(r2i.z);
    r0i.w = bitcast<i32>(t324);
    // 460: mul_sat r0.w, r2.w, r0.w
    let t325 = saturate(bitcast<f32>(r2i.w) * bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t325);
    // 461: add r7.xyz, -r5.xyzx, r12.yzwy
    let t326 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + r12.yzw;
    r7i.x = bitcast<i32>(t326.x);
    r7i.y = bitcast<i32>(t326.y);
    r7.z = t326.z;
    // 462: mad r5.xyw, r0.w, r7.yzyx, r5.yzyx
    let t327 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.x)) + vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t327.x);
    r5i.y = bitcast<i32>(t327.y);
    r5i.w = bitcast<i32>(t327.z);
    // 463: ge r0.w, r5.x, r5.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r5i.x) >= bitcast<f32>(r5i.y));
    // 464: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 465: mov r7.xy, r5.yxyy
    let t328 = r5i.yx;
    r7i.x = t328.x;
    r7i.y = t328.y;
    // 466: mov r7.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t329 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r7.z = bitcast<f32>(t329.x);
    r7i.w = t329.y;
    // 467: add r10.xy, r5.xyxx, -r7.xyxx
    let t330 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + (-vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)));
    r10i.x = bitcast<i32>(t330.x);
    r10i.y = bitcast<i32>(t330.y);
    // 468: mov r10.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t331 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r10i.z = t331.x;
    r10i.w = t331.y;
    // 469: mad r7.xyzw, r0.w, r10.xyzw, r7.xyzw
    let t332 = vec4<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) + vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w));
    r7i.x = bitcast<i32>(t332.x);
    r7i.y = bitcast<i32>(t332.y);
    r7.z = t332.z;
    r7i.w = bitcast<i32>(t332.w);
    // 470: ge r0.w, r5.w, r7.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r5i.w) >= bitcast<f32>(r7i.x));
    // 471: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 472: mov r5.xyz, r7.xywx
    let t333 = r7i.xyw;
    r5i.x = t333.x;
    r5i.y = t333.y;
    r5i.z = t333.z;
    // 473: mov r7.xyw, r5.wywx
    let t334 = r5i.wyx;
    r7i.x = t334.x;
    r7i.y = t334.y;
    r7i.w = t334.z;
    // 474: add r7.xyzw, -r5.xyzw, r7.xyzw
    let t335 = (-vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w));
    r7i.x = bitcast<i32>(t335.x);
    r7i.y = bitcast<i32>(t335.y);
    r7.z = t335.z;
    r7i.w = bitcast<i32>(t335.w);
    // 475: mad r5.xyzw, r0.w, r7.xyzw, r5.xyzw
    let t336 = vec4<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t336.x);
    r5i.y = bitcast<i32>(t336.y);
    r5i.z = bitcast<i32>(t336.z);
    r5i.w = bitcast<i32>(t336.w);
    // 476: min r0.w, r5.y, r5.w
    let t337 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.w));
    r0i.w = bitcast<i32>(t337);
    // 477: add r0.w, -r0.w, r5.x
    let t338 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r5i.x);
    r0i.w = bitcast<i32>(t338);
    // 478: add r2.z, -r5.y, r5.w
    let t339 = (-bitcast<f32>(r5i.y)) + bitcast<f32>(r5i.w);
    r2i.z = bitcast<i32>(t339);
    // 479: mad r2.w, r0.w, l(6.00000000e+00), l(1.00000001e-10)
    let t340 = bitcast<f32>(r0i.w) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t340);
    // 480: div r2.z, r2.z, r2.w
    let t341 = bitcast<f32>(r2i.z) / bitcast<f32>(r2i.w);
    r2i.z = bitcast<i32>(t341);
    // 481: add r2.z, r2.z, r5.z
    let t342 = bitcast<f32>(r2i.z) + bitcast<f32>(r5i.z);
    r2i.z = bitcast<i32>(t342);
    // 482: add r2.w, r5.x, l(1.00000001e-10)
    let t343 = bitcast<f32>(r5i.x) + 1.0e-10;
    r2i.w = bitcast<i32>(t343);
    // 483: div r0.w, r0.w, r2.w
    let t344 = bitcast<f32>(r0i.w) / bitcast<f32>(r2i.w);
    r0i.w = bitcast<i32>(t344);
    // 484: ge r2.w, r6.y, r6.z
    r2i.w = select(i32(0i), i32(-1i), r6.y >= r6.z);
    // 485: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 486: add r4.w, -r6.z, r6.y
    let t345 = (-r6.z) + r6.y;
    r4i.w = bitcast<i32>(t345);
    // 487: mad r2.w, r2.w, r4.w, r6.z
    let t346 = bitcast<f32>(r2i.w) * bitcast<f32>(r4i.w) + r6.z;
    r2i.w = bitcast<i32>(t346);
    // 488: ge r4.w, r6.x, r2.w
    r4i.w = select(i32(0i), i32(-1i), r6.x >= bitcast<f32>(r2i.w));
    // 489: and r4.w, r4.w, l(1065353216)
    r4i.w = r4i.w & 1065353216i;
    // 490: add r5.y, -r2.w, r6.x
    let t347 = (-bitcast<f32>(r2i.w)) + r6.x;
    r5i.y = bitcast<i32>(t347);
    // 491: mad r2.w, r4.w, r5.y, r2.w
    let t348 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.y) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t348);
    // 492: min r2.w, r5.x, r2.w
    let t349 = min(bitcast<f32>(r5i.x), bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t349);
    // 493: add r5.xyz, |r2.z|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t350 = abs(vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r5i.x = bitcast<i32>(t350.x);
    r5i.y = bitcast<i32>(t350.y);
    r5i.z = bitcast<i32>(t350.z);
    // 494: frc r5.xyz, r5.xyzx
    let t351 = fract(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = bitcast<i32>(t351.x);
    r5i.y = bitcast<i32>(t351.y);
    r5i.z = bitcast<i32>(t351.z);
    // 495: mad r5.xyz, r5.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t352 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r5i.x = bitcast<i32>(t352.x);
    r5i.y = bitcast<i32>(t352.y);
    r5i.z = bitcast<i32>(t352.z);
    // 496: add_sat r5.xyz, |r5.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t353 = saturate(abs(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r5i.x = bitcast<i32>(t353.x);
    r5i.y = bitcast<i32>(t353.y);
    r5i.z = bitcast<i32>(t353.z);
    // 497: add r5.xyz, r5.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t354 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.x = bitcast<i32>(t354.x);
    r5i.y = bitcast<i32>(t354.y);
    r5i.z = bitcast<i32>(t354.z);
    // 498: mad r5.xyz, r0.w, r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t355 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t355.x);
    r5i.y = bitcast<i32>(t355.y);
    r5i.z = bitcast<i32>(t355.z);
    // 499: mul r0.w, r0.z, l(5.00000000e-01)
    let t356 = bitcast<f32>(r0i.z) * 0.5;
    r0i.w = bitcast<i32>(t356);
    // 500: max r0.w, r0.w, l(0.00000000e+00)
    let t357 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t357);
    // 501: min r0.w, r0.w, l(5.00000000e-01)
    let t358 = min(bitcast<f32>(r0i.w), 0.5);
    r0i.w = bitcast<i32>(t358);
    // 502: mad_sat r1.x, r1.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t359 = saturate(bitcast<f32>(r1i.x) * -0.5 + 1.0);
    r1i.x = bitcast<i32>(t359);
    // 503: add r1.y, -r1.x, r1.y
    let t360 = (-bitcast<f32>(r1i.x)) + bitcast<f32>(r1i.y);
    r1i.y = bitcast<i32>(t360);
    // 504: mad r0.w, r0.w, r1.y, r1.x
    let t361 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.y) + bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t361);
    // 505: dp3 r1.x, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t362 = dot(r3.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.x = bitcast<i32>(t362);
    // 506: add r1.y, r1.x, l(-2.50000000e-01)
    let t363 = bitcast<f32>(r1i.x) + -0.25;
    r1i.y = bitcast<i32>(t363);
    // 507: mad r1.y, r1.y, l(-1.33333337e+00), l(1.00000000e+00)
    let t364 = bitcast<f32>(r1i.y) * -1.3333334 + 1.0;
    r1i.y = bitcast<i32>(t364);
    // 508: max r0.w, r0.w, r1.y
    let t365 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.y));
    r0i.w = bitcast<i32>(t365);
    // 509: min r0.w, r0.w, l(1.00000000e+00)
    let t366 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t366);
    // 510: mov_sat r0.z, r0.z
    let t367 = saturate(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t367);
    // 511: mul r0.z, r0.z, r14.x
    let t368 = bitcast<f32>(r0i.z) * r14.x;
    r0i.z = bitcast<i32>(t368);
    // 512: max r0.z, r0.z, r0.w
    let t369 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t369);
    // 513: mad r3.xyz, r2.w, r5.xyzx, -r11.xzwx
    let t370 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + (-vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w)));
    r3.x = t370.x;
    r3.y = t370.y;
    r3.z = t370.z;
    // 514: mad r3.xyz, r0.z, r3.xyzx, r11.xzwx
    let t371 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r3.x = t371.x;
    r3.y = t371.y;
    r3.z = t371.z;
    // 515: mul r5.xyz, r1.x, r8.xyzx
    let t372 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r5i.x = bitcast<i32>(t372.x);
    r5i.y = bitcast<i32>(t372.y);
    r5i.z = bitcast<i32>(t372.z);
    // 516: min r0.z, r1.z, l(1.00000000e+00)
    let t373 = min(bitcast<f32>(r1i.z), 1.0);
    r0i.z = bitcast<i32>(t373);
    // 517: max r0.z, r0.z, l(9.80000019e-01)
    let t374 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t374);
    // 518: mad r1.xyz, r9.xyzx, r2.x, r1.w
    let t375 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * r2.xxx + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t375.x);
    r1i.y = bitcast<i32>(t375.y);
    r1i.z = bitcast<i32>(t375.z);
    // 519: mul r1.xyz, r13.xyzx, r1.xyzx
    let t376 = r13.xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t376.x);
    r1i.y = bitcast<i32>(t376.y);
    r1i.z = bitcast<i32>(t376.z);
    // 520: mad r1.xyz, r1.xyzx, r3.xyzx, r5.xyzx
    let t377 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * r3.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r1i.x = bitcast<i32>(t377.x);
    r1i.y = bitcast<i32>(t377.y);
    r1i.z = bitcast<i32>(t377.z);
    // 521: mul r1.xyz, r1.xyzx, r4.xyzx
    let t378 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * r4.xyz;
    r1i.x = bitcast<i32>(t378.x);
    r1i.y = bitcast<i32>(t378.y);
    r1i.z = bitcast<i32>(t378.z);
    // 522: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t379 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t379.x);
    r1i.y = bitcast<i32>(t379.y);
    r1i.z = bitcast<i32>(t379.z);
    // 523: min o0.xyz, r0.z, r1.xyzx
    let t380 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    o0.x = t380.x;
    o0.y = t380.y;
    o0.z = t380.z;
    // 524: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t381 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t381.x);
    r0i.z = bitcast<i32>(t381.y);
    // 525: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 526: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t382 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t382);
    // 527: movc r0.y, r0.w, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r0i.w != i32(0i)));
    // 528: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t383 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t383.x);
    r0i.y = bitcast<i32>(t383.y);
    // 529: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 530: frc r0.x, |r0.x|
    let t384 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t384);
    // 531: movc r0.x, r0.z, r0.x, -r0.x
    let t385 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t385);
    // 532: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 533: frc r0.y, |r0.y|
    let t386 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t386);
    // 534: movc r0.y, r0.z, r0.y, -r0.y
    let t387 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t387);
    // 535: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t388 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t388.x);
    r0i.y = bitcast<i32>(t388.y);
    // 536: ftoi r0.xy, r0.xyxx
    let t389 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t389.x;
    r0i.y = t389.y;
    // 537: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 538: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 539: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t390 = 0.0625 * ac_eyebrow_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t390);
    // 540: ge r0.x, r2.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), r2.y >= bitcast<f32>(r0i.x));
    // 541: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 542: mul r0.y, r0.x, r3.w
    let t391 = bitcast<f32>(r0i.x) * r3.w;
    r0i.y = bitcast<i32>(t391);
    // 543: mad r0.x, r3.w, r0.x, l(-5.00000000e-01)
    let t392 = r3.w * bitcast<f32>(r0i.x) + -0.5;
    r0i.x = bitcast<i32>(t392);
    // 544: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 545: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 546: mov o0.w, r0.y
    let t393 = bitcast<f32>(r0i.y);
    o0.w = t393;
    // 547: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_eyebrow(i, front, ac_main_shadow(i));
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
