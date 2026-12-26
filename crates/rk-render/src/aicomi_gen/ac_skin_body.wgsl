// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/skin_body, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_skin_body_icb = array<vec4<f32>, 19>(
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
fn ac_skin_body(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.world, 1.0);
    let v4 = AC_SHADOW_COORD;
    let v5 = vec4<f32>(i.uv0, i.uv1);
    let v6 = vec4<f32>(i.tangent, 0.0);
    let v7 = vec4<f32>(i.normal, 0.0);
    let v8 = vec4<f32>(i.bitangent, 0.0);
    let v9 = i.color;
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
    var r25 = vec4<f32>(0.0);
    var r25i = vec4<i32>(0i);
    var r26 = vec4<f32>(0.0);
    var r26i = vec4<i32>(0i);
    // 72: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 73: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 74: dp3 r1.x, r0.yzwy, r0.yzwy
    r1.x = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    // 75: rsq r1.x, r1.x
    r1.x = inverseSqrt(r1.x);
    // 76: mul r1.xyz, r0.yzwy, r1.x
    let t2 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * r1.xxx;
    r1.x = t2.x;
    r1.y = t2.y;
    r1.z = t2.z;
    // 77: movc r2.x, r0.x, r1.x, cb0[64].z
    r2.x = select(ac_view_col(0).z, r1.x, (r0i.x != i32(0i)));
    // 78: movc r2.y, r0.x, r1.y, cb0[65].z
    r2.y = select(ac_view_col(1).z, r1.y, (r0i.x != i32(0i)));
    // 79: movc r2.z, r0.x, r1.z, cb0[66].z
    r2.z = select(ac_view_col(2).z, r1.z, (r0i.x != i32(0i)));
    // 80: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t3 = vec2<f32>(0.5, 0.5);
    r1.x = t3.x;
    r1.z = t3.y;
    // 81: mov r1.y, cb0[21].x
    r1.y = vec4<f32>(1.0, 0.01, 1000.0, 0.001).x;
    // 82: mul r1.xyz, r1.xyzx, v1.xywx
    let t4 = r1.xyz * v1.xyw;
    r1.x = t4.x;
    r1.y = t4.y;
    r1.z = t4.z;
    // 83: mul r1.w, r1.y, l(5.00000000e-01)
    let t5 = r1.y * 0.5;
    r1i.w = bitcast<i32>(t5);
    // 84: add r1.xy, r1.z, r1.xwxx
    let t6 = r1.zz + vec2<f32>(r1.x, bitcast<f32>(r1i.w));
    r1.x = t6.x;
    r1.y = t6.y;
    // 85: mov r3.x, v6.x
    r3i.x = bitcast<i32>(v6.x);
    // 86: mov r3.y, v8.x
    r3i.y = bitcast<i32>(v8.x);
    // 87: mov r3.z, v7.x
    r3.z = v7.x;
    // 88: mov r4.x, v6.y
    r4.x = v6.y;
    // 89: mov r4.y, v8.y
    r4.y = v8.y;
    // 90: mov r4.z, v7.y
    r4.z = v7.y;
    // 91: mul r5.xyz, r0.z, r4.xyzx
    let t7 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz;
    r5i.x = bitcast<i32>(t7.x);
    r5.y = t7.y;
    r5i.z = bitcast<i32>(t7.z);
    // 92: mad r0.xyz, r3.xyzx, r0.y, r5.xyzx
    let t8 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    r0i.z = bitcast<i32>(t8.z);
    // 93: mov r5.x, v6.z
    r5i.x = bitcast<i32>(v6.z);
    // 94: mov r5.y, v8.z
    r5.y = v8.z;
    // 95: mov r5.z, v7.z
    r5i.z = bitcast<i32>(v7.z);
    // 96: mad r0.xyz, r5.xyzx, r0.w, r0.xyzx
    let t9 = vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t9.x);
    r0i.y = bitcast<i32>(t9.y);
    r0i.z = bitcast<i32>(t9.z);
    // 97: dp3 r0.z, r0.xyzx, r0.xyzx
    let t10 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.z = bitcast<i32>(t10);
    // 98: rsq r0.z, r0.z
    let t11 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t11);
    // 99: dp3 r0.w, cb0[6].xyzx, cb0[6].xyzx
    let t12 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r0i.w = bitcast<i32>(t12);
    // 100: max r0.w, r0.w, l(1.17549435e-38)
    let t13 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t13);
    // 101: rsq r0.w, r0.w
    let t14 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t14);
    // 102: mul r1.zw, r0.w, cb0[6].xxxy
    let t15 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xy;
    r1.z = t15.x;
    r1i.w = bitcast<i32>(t15.y);
    // 103: mul r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t16 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(0.5, 0.5);
    r1.z = t16.x;
    r1i.w = bitcast<i32>(t16.y);
    // 104: mad r0.xy, r0.xyxx, r0.z, r1.zwzz
    let t17 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r0i.x = bitcast<i32>(t17.x);
    r0i.y = bitcast<i32>(t17.y);
    // 105: mad r0.xy, r0.xyxx, l(-4.00000028e-02, -4.00000028e-02, 0.00000000e+00, 0.00000000e+00), v5.xyxx
    let t18 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(-0.040000003, -0.040000003) + v5.xy;
    r0i.x = bitcast<i32>(t18.x);
    r0i.y = bitcast<i32>(t18.y);
    // 106: sample_indexable(texture2d) r0.x, r0.xyxx, t0.zxyw, s2
    let t19 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).z;
    r0i.x = bitcast<i32>(t19);
    // 107: mul_sat r0.x, r0.x, l(1.66666663e+00)
    let t20 = saturate(bitcast<f32>(r0i.x) * 1.6666666);
    r0i.x = bitcast<i32>(t20);
    // 108: mad r0.yz, v5.xxyx, cb4[16].xxyx, cb4[16].zzwz
    let t21 = v5.xy * m.ext[16].xy + m.ext[16].zw;
    r0i.y = bitcast<i32>(t21.x);
    r0i.z = bitcast<i32>(t21.y);
    // 109: sample_indexable(texture2d) r0.yz, r0.yzyy, t1.zxyw, s3
    let t22 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xy;
    r0i.y = bitcast<i32>(t22.x);
    r0i.z = bitcast<i32>(t22.y);
    // 110: mul r1.zw, r0.zzzy, cb4[25].wwwy
    let t23 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y)) * m.color2.wy;
    r1.z = t23.x;
    r1i.w = bitcast<i32>(t23.y);
    // 111: sample_indexable(texture2d) r0.y, v5.xyxx, t2.yxzw, s1
    let t24 = ac_sample(over4_tex, 8u, v5.xy, vec4<f32>(0.0)).x;
    r0i.y = bitcast<i32>(t24);
    // 112: sqrt r2.w, cb4[22].y
    let t25 = sqrt(m.ext[22].y);
    r2i.w = bitcast<i32>(t25);
    // 113: mul r0.y, r0.y, r2.w
    let t26 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.w);
    r0i.y = bitcast<i32>(t26);
    // 114: mad r0.y, r0.y, l(1.50000000e+00), l(-5.00000000e-01)
    let t27 = bitcast<f32>(r0i.y) * 1.5 + -0.5;
    r0i.y = bitcast<i32>(t27);
    // 115: max r0.y, r0.y, l(0.00000000e+00)
    let t28 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t28);
    // 116: min r0.y, r0.y, l(1.20000005e+00)
    let t29 = min(bitcast<f32>(r0i.y), 1.2);
    r0i.y = bitcast<i32>(t29);
    // 117: add r6.xyz, cb4[22].wzyw, l(-1.00000000e+00, -1.00000000e+00, -5.00000000e-01, 0.00000000e+00)
    let t30 = m.ext[22].wzy + vec3<f32>(-1.0, -1.0, -0.5);
    r6.x = t30.x;
    r6.y = t30.y;
    r6i.z = bitcast<i32>(t30.z);
    // 118: mul_sat r2.w, r6.z, l(2.22222224e-01)
    let t31 = saturate(bitcast<f32>(r6i.z) * 0.22222222);
    r2i.w = bitcast<i32>(t31);
    // 119: ne r3.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[19].w
    r3i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[19].w);
    // 120: and r2.w, r2.w, r3.w
    r2i.w = r2i.w & r3i.w;
    // 121: mul r0.y, r0.y, r2.w
    let t32 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.w);
    r0i.y = bitcast<i32>(t32);
    // 122: mul r0.y, r0.y, l(7.09999990e+00)
    let t33 = bitcast<f32>(r0i.y) * 7.1;
    r0i.y = bitcast<i32>(t33);
    // 123: max r2.w, r0.y, r1.z
    let t34 = max(bitcast<f32>(r0i.y), r1.z);
    r2i.w = bitcast<i32>(t34);
    // 124: mul r0.x, r0.x, cb4[24].x
    let t35 = bitcast<f32>(r0i.x) * m.color1.x;
    r0i.x = bitcast<i32>(t35);
    // 125: add r3.w, -r2.w, l(1.00000000e+00)
    let t36 = (-bitcast<f32>(r2i.w)) + 1.0;
    r3i.w = bitcast<i32>(t36);
    // 126: mul r0.x, r0.x, r3.w
    let t37 = bitcast<f32>(r0i.x) * bitcast<f32>(r3i.w);
    r0i.x = bitcast<i32>(t37);
    // 127: max r3.w, cb0[7].y, cb0[7].x
    let t38 = max(ac_light_color().y, ac_light_color().x);
    r3i.w = bitcast<i32>(t38);
    // 128: max r3.w, r3.w, cb0[7].z
    let t39 = max(bitcast<f32>(r3i.w), ac_light_color().z);
    r3i.w = bitcast<i32>(t39);
    // 129: add r3.w, r3.w, l(1.00000001e-07)
    let t40 = bitcast<f32>(r3i.w) + 1.0e-7;
    r3i.w = bitcast<i32>(t40);
    // 130: div r7.xyz, cb0[7].xyzx, r3.w
    let t41 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r7.x = t41.x;
    r7.y = t41.y;
    r7.z = t41.z;
    // 131: add r4.w, cb0[7].y, cb0[7].x
    r4.w = ac_light_color().y + ac_light_color().x;
    // 132: add r4.w, r4.w, cb0[7].z
    r4.w = r4.w + ac_light_color().z;
    // 133: mul_sat r4.w, r4.w, l(3.33333343e-01)
    r4.w = saturate(r4.w * 0.33333334);
    // 134: sample_c_lz_indexable(texture2d) r5.w, v4.xyxx, t14.x, s0, v4.z
    r5.w = ac_shadow;
    // 135: add r6.z, -cb3[27].x, l(1.00000000e+00)
    let t42 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r6i.z = bitcast<i32>(t42);
    // 136: mad r5.w, r5.w, cb3[27].x, r6.z
    r5.w = r5.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r6i.z);
    // 137: ge r6.z, l(0.00000000e+00), v4.z
    r6i.z = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 138: ge r6.w, v4.z, l(1.00000000e+00)
    r6i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 139: or r6.z, r6.w, r6.z
    r6i.z = r6i.w | r6i.z;
    // 140: movc r5.w, r6.z, l(1.00000000e+00), r5.w
    r5.w = select(r5.w, 1.0, (r6i.z != i32(0i)));
    // 141: mul r5.w, r5.w, cb2[11].z
    r5.w = r5.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 142: add r8.xyz, r2.xyzx, l(1.00000001e-01, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t43 = r2.xyz + vec3<f32>(0.1, 0.0, 0.0);
    r8.x = t43.x;
    r8.y = t43.y;
    r8.z = t43.z;
    // 143: dp3 r6.z, r8.xyzx, r8.xyzx
    let t44 = dot(r8.xyz, r8.xyz);
    r6i.z = bitcast<i32>(t44);
    // 144: rsq r6.z, r6.z
    let t45 = inverseSqrt(bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t45);
    // 145: mul r8.xyz, r6.z, r8.xyzx
    let t46 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r8.xyz;
    r8.x = t46.x;
    r8.y = t46.y;
    r8.z = t46.z;
    // 146: mad r6.zw, v5.xxxy, cb4[13].xxxy, cb4[13].zzzw
    let t47 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r6i.z = bitcast<i32>(t47.x);
    r6i.w = bitcast<i32>(t47.y);
    // 147: sample_indexable(texture2d) r9.xyz, r6.zwzz, t3.xywz, s4
    let t48 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r9.x = t48.x;
    r9.y = t48.y;
    r9.z = t48.z;
    // 148: mul r9.x, r9.x, r9.z
    r9.x = r9.x * r9.z;
    // 149: mad r6.zw, r9.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t49 = r9.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r6i.z = bitcast<i32>(t49.x);
    r6i.w = bitcast<i32>(t49.y);
    // 150: dp2 r7.w, r6.zwzz, r6.zwzz
    let t50 = dot(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)));
    r7i.w = bitcast<i32>(t50);
    // 151: min r7.w, r7.w, l(1.00000000e+00)
    let t51 = min(bitcast<f32>(r7i.w), 1.0);
    r7i.w = bitcast<i32>(t51);
    // 152: add r7.w, -r7.w, l(1.00000000e+00)
    let t52 = (-bitcast<f32>(r7i.w)) + 1.0;
    r7i.w = bitcast<i32>(t52);
    // 153: sqrt r7.w, r7.w
    let t53 = sqrt(bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t53);
    // 154: max r7.w, r7.w, l(1.00000002e-16)
    let t54 = max(bitcast<f32>(r7i.w), 1.0e-16);
    r7i.w = bitcast<i32>(t54);
    // 155: mul r9.xy, r6.zwzz, cb4[25].w
    let t55 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * m.color2.ww;
    r9.x = t55.x;
    r9.y = t55.y;
    // 156: mov_sat r6.z, cb4[25].w
    let t56 = saturate(m.color2.w);
    r6i.z = bitcast<i32>(t56);
    // 157: add r6.w, r7.w, l(-1.00000000e+00)
    let t57 = bitcast<f32>(r7i.w) + -1.0;
    r6i.w = bitcast<i32>(t57);
    // 158: mad r9.zw, r6.z, r6.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t58 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + vec2<f32>(1.0, 1.0);
    r9.z = t58.x;
    r9.w = t58.y;
    // 159: dp3 r10.x, r3.xyzx, r9.xywx
    r10.x = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), r9.xyw);
    // 160: dp3 r10.y, r4.xyzx, r9.xywx
    r10.y = dot(r4.xyz, r9.xyw);
    // 161: dp3 r10.z, r5.xyzx, r9.xywx
    r10.z = dot(vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)), r9.xyw);
    // 162: dp3 r6.z, r10.xyzx, r10.xyzx
    let t59 = dot(r10.xyz, r10.xyz);
    r6i.z = bitcast<i32>(t59);
    // 163: rsq r6.z, r6.z
    let t60 = inverseSqrt(bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t60);
    // 164: mul r10.xyz, r6.z, r10.xyzx
    let t61 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r10.xyz;
    r10.x = t61.x;
    r10.y = t61.y;
    r10.z = t61.z;
    // 165: dp3 r6.z, r8.xyzx, r10.xyzx
    let t62 = dot(r8.xyz, r10.xyz);
    r6i.z = bitcast<i32>(t62);
    // 166: add r6.z, r6.z, l(-9.85000014e-01)
    let t63 = bitcast<f32>(r6i.z) + -0.985;
    r6i.z = bitcast<i32>(t63);
    // 167: mul_sat r6.z, r6.z, l(1.00000010e+01)
    let t64 = saturate(bitcast<f32>(r6i.z) * 10.000001);
    r6i.z = bitcast<i32>(t64);
    // 168: mul r6.z, r6.z, cb4[18].w
    let t65 = bitcast<f32>(r6i.z) * m.ext[18].w;
    r6i.z = bitcast<i32>(t65);
    // 169: mad r8.xy, v5.zwzz, cb4[15].xyxx, cb4[15].zwzz
    let t66 = v5.zw * m.ext[15].xy + m.ext[15].zw;
    r8.x = t66.x;
    r8.y = t66.y;
    // 170: sample_indexable(texture2d) r8.xyzw, r8.xyxx, t4.xyzw, s5
    let t67 = ac_sample(over1_tex, 5u, r8.xy, vec4<f32>(0.0)).xyzw;
    r8.x = t67.x;
    r8.y = t67.y;
    r8.z = t67.z;
    r8i.w = bitcast<i32>(t67.w);
    // 171: mul r6.w, r8.w, cb4[11].w
    let t68 = bitcast<f32>(r8i.w) * m.ext[11].w;
    r6i.w = bitcast<i32>(t68);
    // 172: mul r7.w, r6.w, v9.x
    let t69 = bitcast<f32>(r6i.w) * v9.x;
    r7i.w = bitcast<i32>(t69);
    // 173: mad r6.w, -r6.w, v9.x, l(1.00000000e+00)
    let t70 = (-bitcast<f32>(r6i.w)) * v9.x + 1.0;
    r6i.w = bitcast<i32>(t70);
    // 174: mad r2.w, r2.w, l(-2.50000000e+00), l(1.00000000e+00)
    let t71 = bitcast<f32>(r2i.w) * -2.5 + 1.0;
    r2i.w = bitcast<i32>(t71);
    // 175: max r2.w, r2.w, l(0.00000000e+00)
    let t72 = max(bitcast<f32>(r2i.w), 0.0);
    r2i.w = bitcast<i32>(t72);
    // 176: mul r11.xyz, r0.x, cb4[17].xyzx
    let t73 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * m.ext[17].xyz;
    r11.x = t73.x;
    r11.y = t73.y;
    r11.z = t73.z;
    // 177: mul r11.xyz, r11.xyzx, cb4[26].x
    let t74 = r11.xyz * m.color3.xxx;
    r11.x = t74.x;
    r11.y = t74.y;
    r11.z = t74.z;
    // 178: mul r11.xyz, r4.w, r11.xyzx
    let t75 = r4.www * r11.xyz;
    r11.x = t75.x;
    r11.y = t75.y;
    r11.z = t75.z;
    // 179: mul r12.xyzw, r6.z, cb4[17].xyzw
    r12 = vec4<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * m.ext[17].xyzw;
    // 180: mul r12.xyz, r6.w, r12.xyzx
    let t76 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r12.xyz;
    r12.x = t76.x;
    r12.y = t76.y;
    r12.z = t76.z;
    // 181: mul r12.xyz, r4.w, r12.xyzx
    let t77 = r4.www * r12.xyz;
    r12.x = t77.x;
    r12.y = t77.y;
    r12.z = t77.z;
    // 182: mul r12.xyz, r5.w, r12.xyzx
    let t78 = r5.www * r12.xyz;
    r12.x = t78.x;
    r12.y = t78.y;
    r12.z = t78.z;
    // 183: mad_sat r11.xyz, r11.xyzx, r5.w, r12.xyzx
    let t79 = saturate(r11.xyz * r5.www + r12.xyz);
    r11.x = t79.x;
    r11.y = t79.y;
    r11.z = t79.z;
    // 184: mul r11.xyz, r11.xyzx, cb4[17].w
    let t80 = r11.xyz * m.ext[17].www;
    r11.x = t80.x;
    r11.y = t80.y;
    r11.z = t80.z;
    // 185: mul r12.xyz, r0.w, cb0[6].xyzx
    let t81 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r12.x = t81.x;
    r12.y = t81.y;
    r12.z = t81.z;
    // 186: mad r13.xyz, cb0[6].xyzx, r0.w, r2.xyzx
    let t82 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r2.xyz;
    r13i.x = bitcast<i32>(t82.x);
    r13.y = t82.y;
    r13.z = t82.z;
    // 187: mul r13.xyz, r13.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t83 = vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z) * vec3<f32>(0.5, 0.5, 0.5);
    r13i.x = bitcast<i32>(t83.x);
    r13.y = t83.y;
    r13.z = t83.z;
    // 188: dp3 r4.w, r13.xyzx, r13.xyzx
    r4.w = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z), vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z));
    // 189: max r4.w, r4.w, l(1.17549435e-38)
    r4.w = max(r4.w, 1.1754944e-38);
    // 190: rsq r4.w, r4.w
    r4.w = inverseSqrt(r4.w);
    // 191: mul r13.xyz, r4.w, r13.xyzx
    let t84 = r4.www * vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z);
    r13i.x = bitcast<i32>(t84.x);
    r13.y = t84.y;
    r13.z = t84.z;
    // 192: mad r4.w, cb0[19].x, l(-2.00000003e-01), l(1.20000000e+01)
    r4.w = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * -0.2 + 12.0;
    // 193: mul r6.z, v2.y, cb2[5].y
    let t85 = v2.y * ac_world_to_object(1).y;
    r6i.z = bitcast<i32>(t85);
    // 194: mad r6.z, cb2[4].y, v2.x, r6.z
    let t86 = ac_world_to_object(0).y * v2.x + bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t86);
    // 195: mad r6.z, cb2[6].y, v2.z, r6.z
    let t87 = ac_world_to_object(2).y * v2.z + bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t87);
    // 196: add r6.z, r6.z, cb2[7].y
    let t88 = bitcast<f32>(r6i.z) + ac_world_to_object(3).y;
    r6i.z = bitcast<i32>(t88);
    // 197: add r14.y, r6.z, -v5.y
    let t89 = bitcast<f32>(r6i.z) + (-v5.y);
    r14i.y = bitcast<i32>(t89);
    // 198: mov r14.xz, l(0, 0, 0, 0)
    let t90 = vec2<i32>(0i, 0i);
    r14i.x = t90.x;
    r14i.z = t90.y;
    // 199: mad r14.xy, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00), r14.xyxx, v5.xyxx
    let t91 = vec2<f32>(-0.1, -0.1) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) + v5.xy;
    r14i.x = bitcast<i32>(t91.x);
    r14i.y = bitcast<i32>(t91.y);
    // 200: mul r14.w, cb0[19].x, l(-1.00000005e-03)
    let t92 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * -0.001;
    r14i.w = bitcast<i32>(t92);
    // 201: mad r14.xy, r14.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00), r14.zwzz
    let t93 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-0.1, -0.1) + vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t93.x);
    r14i.y = bitcast<i32>(t93.y);
    // 202: mul r14.xy, r14.xyxx, l(2.00000000e+02, 2.00000000e+02, 0.00000000e+00, 0.00000000e+00)
    let t94 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(200.0, 200.0);
    r14i.x = bitcast<i32>(t94.x);
    r14i.y = bitcast<i32>(t94.y);
    // 203: round_ni r14.zw, r14.xxxy
    let t95 = floor(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)));
    r14i.z = bitcast<i32>(t95.x);
    r14i.w = bitcast<i32>(t95.y);
    // 204: frc r14.xy, r14.xyxx
    let t96 = fract(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)));
    r14i.x = bitcast<i32>(t96.x);
    r14i.y = bitcast<i32>(t96.y);
    // 205: mov r15.xy, l(8.00000000e+00, 8.00000000e+00, 0, 0)
    let t97 = vec2<i32>(bitcast<i32>(8.0), bitcast<i32>(8.0));
    r15i.x = t97.x;
    r15i.y = t97.y;
    // 206: mov r6.z, l(0xffffffff)
    r6i.z = -1i;
    // 207: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 208: ilt r8.w, l(1), r6.z
        r8i.w = select(i32(0i), i32(-1i), 1i < r6i.z);
        // 209: breakp_nz r8.w
        if (r8i.w != 0i) { break; }
        // 210: itof r16.y, r6.z
        let t98 = f32(r6i.z);
        r16i.y = bitcast<i32>(t98);
        // 211: mov r15.zw, r15.xxxy
        let t99 = r15i.xy;
        r15i.z = t99.x;
        r15i.w = t99.y;
        // 212: mov r8.w, l(0xffffffff)
        r8i.w = -1i;
        // 213: loop
        var guard2 = 0i;
        loop {
            guard2 += 1i;
            if (guard2 > 16i) { break; }
            // 214: ilt r10.w, l(1), r8.w
            r10i.w = select(i32(0i), i32(-1i), 1i < r8i.w);
            // 215: breakp_nz r10.w
            if (r10i.w != 0i) { break; }
            // 216: itof r16.x, r8.w
            let t100 = f32(r8i.w);
            r16i.x = bitcast<i32>(t100);
            // 217: add r16.zw, r14.zzzw, r16.xxxy
            let t101 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y));
            r16i.z = bitcast<i32>(t101.x);
            r16i.w = bitcast<i32>(t101.y);
            // 218: dp2 r10.w, r16.zwzz, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t102 = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(127.1, 311.7));
            r10i.w = bitcast<i32>(t102);
            // 219: dp2 r11.w, r16.zwzz, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t103 = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(269.5, 183.3));
            r11i.w = bitcast<i32>(t103);
            // 220: sincos r17.x, null, r10.w
            let sc220_sin = sin(bitcast<f32>(r10i.w));
            r17.x = sc220_sin;
            // 221: sincos r17.y, null, r11.w
            let sc221_sin = sin(bitcast<f32>(r11i.w));
            let t104 = sc221_sin;
            r17i.y = bitcast<i32>(t104);
            // 222: mul r16.zw, r17.xxxy, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
            let t105 = vec2<f32>(r17.x, bitcast<f32>(r17i.y)) * vec2<f32>(43758.547, 43758.547);
            r16i.z = bitcast<i32>(t105.x);
            r16i.w = bitcast<i32>(t105.y);
            // 223: frc r16.zw, r16.zzzw
            let t106 = fract(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
            r16i.z = bitcast<i32>(t106.x);
            r16i.w = bitcast<i32>(t106.y);
            // 224: mad r16.zw, r16.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28310013e+00, 6.28310013e+00), r4.w
            let t107 = vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r16i.z = bitcast<i32>(t107.x);
            r16i.w = bitcast<i32>(t107.y);
            // 225: sincos r16.zw, null, r16.zzzw
            let sc225_sin = sin(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
            let t108 = sc225_sin;
            r16i.z = bitcast<i32>(t108.x);
            r16i.w = bitcast<i32>(t108.y);
            // 226: mad r16.zw, r16.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
            let t109 = vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r16i.z = bitcast<i32>(t109.x);
            r16i.w = bitcast<i32>(t109.y);
            // 227: add r17.xy, r14.xyxx, -r16.xyxx
            let t110 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) + (-vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)));
            r17.x = t110.x;
            r17i.y = bitcast<i32>(t110.y);
            // 228: add r16.xz, -r16.zzwz, r17.xxyx
            let t111 = (-vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w))) + vec2<f32>(r17.x, bitcast<f32>(r17i.y));
            r16i.x = bitcast<i32>(t111.x);
            r16i.z = bitcast<i32>(t111.y);
            // 229: dp2 r10.w, r16.xzxx, r16.xzxx
            let t112 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z)), vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z)));
            r10i.w = bitcast<i32>(t112);
            // 230: mul r17.x, r10.w, l(5.00000000e-01)
            r17.x = bitcast<f32>(r10i.w) * 0.5;
            // 231: lt r16.xz, r17.x, r15.zzwz
            let t113 = select(vec2<i32>(0i), vec2<i32>(-1i), r17.xx < vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
            r16i.x = t113.x;
            r16i.z = t113.y;
            // 232: movc r17.z, r16.z, r17.x, r15.w
            r17i.z = select(r15i.w, bitcast<i32>(r17.x), (r16i.z != i32(0i)));
            // 233: mov r17.y, r15.z
            r17i.y = r15i.z;
            // 234: movc r15.zw, r16.x, r17.xxxy, r17.yyyz
            let t114 = select(r17i.yz, vec2<i32>(bitcast<i32>(r17.x), r17i.y), (r16i.xx != vec2<i32>(0i)));
            r15i.z = t114.x;
            r15i.w = t114.y;
            // 235: iadd r8.w, r8.w, l(1)
            r8i.w = r8i.w + 1i;
            // 236: endloop
        }
        // 237: mov r15.xy, r15.zwzz
        let t115 = r15i.zw;
        r15i.x = t115.x;
        r15i.y = t115.y;
        // 238: iadd r6.z, r6.z, l(1)
        r6i.z = r6i.z + 1i;
        // 239: endloop
    }
    // 240: add r6.z, r15.x, r15.y
    let t116 = bitcast<f32>(r15i.x) + bitcast<f32>(r15i.y);
    r6i.z = bitcast<i32>(t116);
    // 241: mad_sat r6.z, r6.z, l(2.00000000e+00), l(-5.00000000e-01)
    let t117 = saturate(bitcast<f32>(r6i.z) * 2.0 + -0.5);
    r6i.z = bitcast<i32>(t117);
    // 242: mov r8.w, l(8.00000000e+00)
    r8i.w = bitcast<i32>(8.0);
    // 243: mov r10.w, l(0xffffffff)
    r10i.w = -1i;
    // 244: loop
    var guard3 = 0i;
    loop {
        guard3 += 1i;
        if (guard3 > 16i) { break; }
        // 245: ilt r11.w, l(1), r10.w
        r11i.w = select(i32(0i), i32(-1i), 1i < r10i.w);
        // 246: breakp_nz r11.w
        if (r11i.w != 0i) { break; }
        // 247: itof r15.y, r10.w
        let t118 = f32(r10i.w);
        r15i.y = bitcast<i32>(t118);
        // 248: mov r11.w, r8.w
        r11i.w = r8i.w;
        // 249: mov r13.w, l(0xffffffff)
        r13i.w = -1i;
        // 250: loop
        var guard4 = 0i;
        loop {
            guard4 += 1i;
            if (guard4 > 16i) { break; }
            // 251: ilt r15.z, l(1), r13.w
            r15i.z = select(i32(0i), i32(-1i), 1i < r13i.w);
            // 252: breakp_nz r15.z
            if (r15i.z != 0i) { break; }
            // 253: itof r15.x, r13.w
            let t119 = f32(r13i.w);
            r15i.x = bitcast<i32>(t119);
            // 254: add r15.zw, r14.zzzw, r15.xxxy
            let t120 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
            r15i.z = bitcast<i32>(t120.x);
            r15i.w = bitcast<i32>(t120.y);
            // 255: dp2 r16.x, r15.zwzz, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t121 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(127.1, 311.7));
            r16i.x = bitcast<i32>(t121);
            // 256: dp2 r15.z, r15.zwzz, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t122 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(269.5, 183.3));
            r15i.z = bitcast<i32>(t122);
            // 257: sincos r16.x, null, r16.x
            let sc257_sin = sin(bitcast<f32>(r16i.x));
            let t123 = sc257_sin;
            r16i.x = bitcast<i32>(t123);
            // 258: sincos r16.y, null, r15.z
            let sc258_sin = sin(bitcast<f32>(r15i.z));
            let t124 = sc258_sin;
            r16i.y = bitcast<i32>(t124);
            // 259: mul r15.zw, r16.xxxy, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
            let t125 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(43758.547, 43758.547);
            r15i.z = bitcast<i32>(t125.x);
            r15i.w = bitcast<i32>(t125.y);
            // 260: frc r15.zw, r15.zzzw
            let t126 = fract(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
            r15i.z = bitcast<i32>(t126.x);
            r15i.w = bitcast<i32>(t126.y);
            // 261: mad r15.zw, r15.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28310013e+00, 6.28310013e+00), r4.w
            let t127 = vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r15i.z = bitcast<i32>(t127.x);
            r15i.w = bitcast<i32>(t127.y);
            // 262: sincos r15.zw, null, r15.zzzw
            let sc262_sin = sin(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
            let t128 = sc262_sin;
            r15i.z = bitcast<i32>(t128.x);
            r15i.w = bitcast<i32>(t128.y);
            // 263: mad r15.zw, r15.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
            let t129 = vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r15i.z = bitcast<i32>(t129.x);
            r15i.w = bitcast<i32>(t129.y);
            // 264: add r16.xy, r14.xyxx, -r15.xyxx
            let t130 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) + (-vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)));
            r16i.x = bitcast<i32>(t130.x);
            r16i.y = bitcast<i32>(t130.y);
            // 265: add r15.xz, -r15.zzwz, r16.xxyx
            let t131 = (-vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w))) + vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y));
            r15i.x = bitcast<i32>(t131.x);
            r15i.z = bitcast<i32>(t131.y);
            // 266: dp2 r15.x, r15.xzxx, r15.xzxx
            let t132 = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z)), vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z)));
            r15i.x = bitcast<i32>(t132);
            // 267: mul r15.x, r15.x, l(5.00000000e-01)
            let t133 = bitcast<f32>(r15i.x) * 0.5;
            r15i.x = bitcast<i32>(t133);
            // 268: lt r15.z, r15.x, r11.w
            r15i.z = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) < bitcast<f32>(r11i.w));
            // 269: movc r11.w, r15.z, r15.x, r11.w
            r11i.w = select(r11i.w, r15i.x, (r15i.z != i32(0i)));
            // 270: iadd r13.w, r13.w, l(1)
            r13i.w = r13i.w + 1i;
            // 271: endloop
        }
        // 272: mov r8.w, r11.w
        r8i.w = r11i.w;
        // 273: iadd r10.w, r10.w, l(1)
        r10i.w = r10i.w + 1i;
        // 274: endloop
    }
    // 275: mad r8.w, r8.w, l(-6.00000000e+02), l(3.00000012e-01)
    let t134 = bitcast<f32>(r8i.w) * -600.0 + 0.3;
    r8i.w = bitcast<i32>(t134);
    // 276: max r8.w, r8.w, l(0.00000000e+00)
    let t135 = max(bitcast<f32>(r8i.w), 0.0);
    r8i.w = bitcast<i32>(t135);
    // 277: mov r10.w, l(8.00000000e+00)
    r10i.w = bitcast<i32>(8.0);
    // 278: mov r11.w, l(0xffffffff)
    r11i.w = -1i;
    // 279: loop
    var guard5 = 0i;
    loop {
        guard5 += 1i;
        if (guard5 > 16i) { break; }
        // 280: ilt r13.w, l(1), r11.w
        r13i.w = select(i32(0i), i32(-1i), 1i < r11i.w);
        // 281: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 282: itof r15.y, r11.w
        let t136 = f32(r11i.w);
        r15i.y = bitcast<i32>(t136);
        // 283: mov r13.w, r10.w
        r13i.w = r10i.w;
        // 284: mov r15.z, l(0xffffffff)
        r15i.z = -1i;
        // 285: loop
        var guard6 = 0i;
        loop {
            guard6 += 1i;
            if (guard6 > 16i) { break; }
            // 286: ilt r15.w, l(1), r15.z
            r15i.w = select(i32(0i), i32(-1i), 1i < r15i.z);
            // 287: breakp_nz r15.w
            if (r15i.w != 0i) { break; }
            // 288: itof r15.x, r15.z
            let t137 = f32(r15i.z);
            r15i.x = bitcast<i32>(t137);
            // 289: add r16.xy, r14.zwzz, r15.xyxx
            let t138 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
            r16i.x = bitcast<i32>(t138.x);
            r16i.y = bitcast<i32>(t138.y);
            // 290: dp2 r15.w, r16.xyxx, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t139 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(127.1, 311.7));
            r15i.w = bitcast<i32>(t139);
            // 291: dp2 r16.x, r16.xyxx, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t140 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(269.5, 183.3));
            r16i.x = bitcast<i32>(t140);
            // 292: sincos r17.x, null, r15.w
            let sc292_sin = sin(bitcast<f32>(r15i.w));
            r17.x = sc292_sin;
            // 293: sincos r17.y, null, r16.x
            let sc293_sin = sin(bitcast<f32>(r16i.x));
            let t141 = sc293_sin;
            r17i.y = bitcast<i32>(t141);
            // 294: mul r16.xy, r17.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
            let t142 = vec2<f32>(r17.x, bitcast<f32>(r17i.y)) * vec2<f32>(43758.547, 43758.547);
            r16i.x = bitcast<i32>(t142.x);
            r16i.y = bitcast<i32>(t142.y);
            // 295: frc r16.xy, r16.xyxx
            let t143 = fract(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)));
            r16i.x = bitcast<i32>(t143.x);
            r16i.y = bitcast<i32>(t143.y);
            // 296: mad r16.xy, r16.xyxx, l(6.28310013e+00, 6.28310013e+00, 0.00000000e+00, 0.00000000e+00), r4.w
            let t144 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r16i.x = bitcast<i32>(t144.x);
            r16i.y = bitcast<i32>(t144.y);
            // 297: sincos r16.xy, null, r16.xyxx
            let sc297_sin = sin(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)));
            let t145 = sc297_sin;
            r16i.x = bitcast<i32>(t145.x);
            r16i.y = bitcast<i32>(t145.y);
            // 298: mad r16.xy, r16.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
            let t146 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r16i.x = bitcast<i32>(t146.x);
            r16i.y = bitcast<i32>(t146.y);
            // 299: add r15.xw, r14.xxxy, -r15.xxxy
            let t147 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) + (-vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)));
            r15i.x = bitcast<i32>(t147.x);
            r15i.w = bitcast<i32>(t147.y);
            // 300: add r15.xw, -r16.xxxy, r15.xxxw
            let t148 = (-vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y))) + vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t148.x);
            r15i.w = bitcast<i32>(t148.y);
            // 301: dp2 r15.x, r15.xwxx, r15.xwxx
            let t149 = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w)), vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w)));
            r15i.x = bitcast<i32>(t149);
            // 302: mul r15.x, r15.x, l(5.00000000e-01)
            let t150 = bitcast<f32>(r15i.x) * 0.5;
            r15i.x = bitcast<i32>(t150);
            // 303: lt r15.w, r15.x, r13.w
            r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) < bitcast<f32>(r13i.w));
            // 304: movc r13.w, r15.w, r15.x, r13.w
            r13i.w = select(r13i.w, r15i.x, (r15i.w != i32(0i)));
            // 305: iadd r15.z, r15.z, l(1)
            r15i.z = r15i.z + 1i;
            // 306: endloop
        }
        // 307: mov r10.w, r13.w
        r10i.w = r13i.w;
        // 308: iadd r11.w, r11.w, l(1)
        r11i.w = r11i.w + 1i;
        // 309: endloop
    }
    // 310: mad r10.w, r10.w, l(-6.00000000e+02), l(7.50000000e-01)
    let t151 = bitcast<f32>(r10i.w) * -600.0 + 0.75;
    r10i.w = bitcast<i32>(t151);
    // 311: max r10.w, r10.w, l(0.00000000e+00)
    let t152 = max(bitcast<f32>(r10i.w), 0.0);
    r10i.w = bitcast<i32>(t152);
    // 312: mov r11.w, l(8.00000000e+00)
    r11i.w = bitcast<i32>(8.0);
    // 313: mov r13.w, l(0xffffffff)
    r13i.w = -1i;
    // 314: loop
    var guard7 = 0i;
    loop {
        guard7 += 1i;
        if (guard7 > 16i) { break; }
        // 315: ilt r15.x, l(1), r13.w
        r15i.x = select(i32(0i), i32(-1i), 1i < r13i.w);
        // 316: breakp_nz r15.x
        if (r15i.x != 0i) { break; }
        // 317: itof r15.y, r13.w
        let t153 = f32(r13i.w);
        r15i.y = bitcast<i32>(t153);
        // 318: mov r15.z, r11.w
        r15i.z = r11i.w;
        // 319: mov r15.w, l(0xffffffff)
        r15i.w = -1i;
        // 320: loop
        var guard8 = 0i;
        loop {
            guard8 += 1i;
            if (guard8 > 16i) { break; }
            // 321: ilt r16.x, l(1), r15.w
            r16i.x = select(i32(0i), i32(-1i), 1i < r15i.w);
            // 322: breakp_nz r16.x
            if (r16i.x != 0i) { break; }
            // 323: itof r15.x, r15.w
            let t154 = f32(r15i.w);
            r15i.x = bitcast<i32>(t154);
            // 324: add r16.xy, r14.zwzz, r15.xyxx
            let t155 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
            r16i.x = bitcast<i32>(t155.x);
            r16i.y = bitcast<i32>(t155.y);
            // 325: dp2 r16.z, r16.xyxx, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t156 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(127.1, 311.7));
            r16i.z = bitcast<i32>(t156);
            // 326: dp2 r16.x, r16.xyxx, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t157 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(269.5, 183.3));
            r16i.x = bitcast<i32>(t157);
            // 327: sincos r17.xy, null, r16.zxzz
            let sc327_sin = sin(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.x)));
            let t158 = sc327_sin;
            r17.x = t158.x;
            r17i.y = bitcast<i32>(t158.y);
            // 328: mul r16.xy, r17.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
            let t159 = vec2<f32>(r17.x, bitcast<f32>(r17i.y)) * vec2<f32>(43758.547, 43758.547);
            r16i.x = bitcast<i32>(t159.x);
            r16i.y = bitcast<i32>(t159.y);
            // 329: frc r16.xy, r16.xyxx
            let t160 = fract(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)));
            r16i.x = bitcast<i32>(t160.x);
            r16i.y = bitcast<i32>(t160.y);
            // 330: mad r16.xy, r16.xyxx, l(6.28310013e+00, 6.28310013e+00, 0.00000000e+00, 0.00000000e+00), r4.w
            let t161 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r16i.x = bitcast<i32>(t161.x);
            r16i.y = bitcast<i32>(t161.y);
            // 331: sincos r16.xy, null, r16.xyxx
            let sc331_sin = sin(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)));
            let t162 = sc331_sin;
            r16i.x = bitcast<i32>(t162.x);
            r16i.y = bitcast<i32>(t162.y);
            // 332: mad r16.xy, r16.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
            let t163 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r16i.x = bitcast<i32>(t163.x);
            r16i.y = bitcast<i32>(t163.y);
            // 333: add r16.zw, r14.xxxy, -r15.xxxy
            let t164 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) + (-vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)));
            r16i.z = bitcast<i32>(t164.x);
            r16i.w = bitcast<i32>(t164.y);
            // 334: add r16.xy, -r16.xyxx, r16.zwzz
            let t165 = (-vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y))) + vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t165.x);
            r16i.y = bitcast<i32>(t165.y);
            // 335: dp2 r15.x, r16.xyxx, r16.xyxx
            let t166 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)));
            r15i.x = bitcast<i32>(t166);
            // 336: mul r15.x, r15.x, l(5.00000000e-01)
            let t167 = bitcast<f32>(r15i.x) * 0.5;
            r15i.x = bitcast<i32>(t167);
            // 337: lt r16.x, r15.x, r15.z
            r16i.x = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) < bitcast<f32>(r15i.z));
            // 338: movc r15.z, r16.x, r15.x, r15.z
            r15i.z = select(r15i.z, r15i.x, (r16i.x != i32(0i)));
            // 339: iadd r15.w, r15.w, l(1)
            r15i.w = r15i.w + 1i;
            // 340: endloop
        }
        // 341: mov r11.w, r15.z
        r11i.w = r15i.z;
        // 342: iadd r13.w, r13.w, l(1)
        r13i.w = r13i.w + 1i;
        // 343: endloop
    }
    // 344: mad r11.w, r11.w, l(-6.00000000e+02), l(3.00000012e-01)
    let t168 = bitcast<f32>(r11i.w) * -600.0 + 0.3;
    r11i.w = bitcast<i32>(t168);
    // 345: max r11.w, r11.w, l(0.00000000e+00)
    let t169 = max(bitcast<f32>(r11i.w), 0.0);
    r11i.w = bitcast<i32>(t169);
    // 346: min r8.w, r6.z, r8.w
    let t170 = min(bitcast<f32>(r6i.z), bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t170);
    // 347: add r10.w, r10.w, r11.w
    let t171 = bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t171);
    // 348: min r10.w, r10.w, l(1.00000000e+00)
    let t172 = min(bitcast<f32>(r10i.w), 1.0);
    r10i.w = bitcast<i32>(t172);
    // 349: min r10.w, r6.z, r10.w
    let t173 = min(bitcast<f32>(r6i.z), bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t173);
    // 350: add r8.w, r8.w, -r10.w
    let t174 = bitcast<f32>(r8i.w) + (-bitcast<f32>(r10i.w));
    r8i.w = bitcast<i32>(t174);
    // 351: mul r8.w, r8.w, l(3.00000000e+00)
    let t175 = bitcast<f32>(r8i.w) * 3.0;
    r8i.w = bitcast<i32>(t175);
    // 352: mad r0.z, -r0.z, cb4[25].w, l(1.00000000e+00)
    let t176 = (-bitcast<f32>(r0i.z)) * m.color2.w + 1.0;
    r0i.z = bitcast<i32>(t176);
    // 353: mul r8.w, r0.z, r8.w
    let t177 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.w);
    r8i.w = bitcast<i32>(t177);
    // 354: mul r15.x, r8.w, cb4[21].w
    let t178 = bitcast<f32>(r8i.w) * m.ext[21].w;
    r15i.x = bitcast<i32>(t178);
    // 355: mov r8.w, l(8.00000000e+00)
    r8i.w = bitcast<i32>(8.0);
    // 356: mov r11.w, l(0xffffffff)
    r11i.w = -1i;
    // 357: loop
    var guard9 = 0i;
    loop {
        guard9 += 1i;
        if (guard9 > 16i) { break; }
        // 358: ilt r13.w, l(1), r11.w
        r13i.w = select(i32(0i), i32(-1i), 1i < r11i.w);
        // 359: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 360: itof r16.y, r11.w
        let t179 = f32(r11i.w);
        r16i.y = bitcast<i32>(t179);
        // 361: mov r13.w, r8.w
        r13i.w = r8i.w;
        // 362: mov r16.z, l(0xffffffff)
        r16i.z = -1i;
        // 363: loop
        var guard10 = 0i;
        loop {
            guard10 += 1i;
            if (guard10 > 16i) { break; }
            // 364: ilt r16.w, l(1), r16.z
            r16i.w = select(i32(0i), i32(-1i), 1i < r16i.z);
            // 365: breakp_nz r16.w
            if (r16i.w != 0i) { break; }
            // 366: itof r16.x, r16.z
            let t180 = f32(r16i.z);
            r16i.x = bitcast<i32>(t180);
            // 367: add r17.xy, r14.zwzz, r16.xyxx
            let t181 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y));
            r17.x = t181.x;
            r17i.y = bitcast<i32>(t181.y);
            // 368: dp2 r16.w, r17.xyxx, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t182 = dot(vec2<f32>(r17.x, bitcast<f32>(r17i.y)), vec2<f32>(127.1, 311.7));
            r16i.w = bitcast<i32>(t182);
            // 369: dp2 r17.x, r17.xyxx, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            r17.x = dot(vec2<f32>(r17.x, bitcast<f32>(r17i.y)), vec2<f32>(269.5, 183.3));
            // 370: sincos r18.x, null, r16.w
            let sc370_sin = sin(bitcast<f32>(r16i.w));
            r18.x = sc370_sin;
            // 371: sincos r18.y, null, r17.x
            let sc371_sin = sin(r17.x);
            r18.y = sc371_sin;
            // 372: mul r17.xy, r18.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
            let t183 = r18.xy * vec2<f32>(43758.547, 43758.547);
            r17.x = t183.x;
            r17i.y = bitcast<i32>(t183.y);
            // 373: frc r17.xy, r17.xyxx
            let t184 = fract(vec2<f32>(r17.x, bitcast<f32>(r17i.y)));
            r17.x = t184.x;
            r17i.y = bitcast<i32>(t184.y);
            // 374: mad r17.xy, r17.xyxx, l(6.28310013e+00, 6.28310013e+00, 0.00000000e+00, 0.00000000e+00), r4.w
            let t185 = vec2<f32>(r17.x, bitcast<f32>(r17i.y)) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r17.x = t185.x;
            r17i.y = bitcast<i32>(t185.y);
            // 375: sincos r17.xy, null, r17.xyxx
            let sc375_sin = sin(vec2<f32>(r17.x, bitcast<f32>(r17i.y)));
            let t186 = sc375_sin;
            r17.x = t186.x;
            r17i.y = bitcast<i32>(t186.y);
            // 376: mad r17.xy, r17.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
            let t187 = vec2<f32>(r17.x, bitcast<f32>(r17i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r17.x = t187.x;
            r17i.y = bitcast<i32>(t187.y);
            // 377: add r16.xw, r14.xxxy, -r16.xxxy
            let t188 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) + (-vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)));
            r16i.x = bitcast<i32>(t188.x);
            r16i.w = bitcast<i32>(t188.y);
            // 378: add r16.xw, -r17.xxxy, r16.xxxw
            let t189 = (-vec2<f32>(r17.x, bitcast<f32>(r17i.y))) + vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t189.x);
            r16i.w = bitcast<i32>(t189.y);
            // 379: dp2 r16.x, r16.xwxx, r16.xwxx
            let t190 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)), vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)));
            r16i.x = bitcast<i32>(t190);
            // 380: mul r16.x, r16.x, l(5.00000000e-01)
            let t191 = bitcast<f32>(r16i.x) * 0.5;
            r16i.x = bitcast<i32>(t191);
            // 381: lt r16.w, r16.x, r13.w
            r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) < bitcast<f32>(r13i.w));
            // 382: movc r13.w, r16.w, r16.x, r13.w
            r13i.w = select(r13i.w, r16i.x, (r16i.w != i32(0i)));
            // 383: iadd r16.z, r16.z, l(1)
            r16i.z = r16i.z + 1i;
            // 384: endloop
        }
        // 385: mov r8.w, r13.w
        r8i.w = r13i.w;
        // 386: iadd r11.w, r11.w, l(1)
        r11i.w = r11i.w + 1i;
        // 387: endloop
    }
    // 388: mad r4.w, r8.w, l(-6.00000000e+02), l(3.00000012e-01)
    r4.w = bitcast<f32>(r8i.w) * -600.0 + 0.3;
    // 389: max r4.w, r4.w, l(0.00000000e+00)
    r4.w = max(r4.w, 0.0);
    // 390: min r4.w, r4.w, r6.z
    r4.w = min(r4.w, bitcast<f32>(r6i.z));
    // 391: add r4.w, -r10.w, r4.w
    r4.w = (-bitcast<f32>(r10i.w)) + r4.w;
    // 392: mul r4.w, r4.w, l(3.00000000e+00)
    r4.w = r4.w * 3.0;
    // 393: mul r4.w, r0.z, r4.w
    r4.w = bitcast<f32>(r0i.z) * r4.w;
    // 394: mul r15.y, r4.w, cb4[21].w
    let t192 = r4.w * m.ext[21].w;
    r15i.y = bitcast<i32>(t192);
    // 395: mov r15.zw, l(0, 0, 0, 0)
    let t193 = vec2<i32>(0i, 0i);
    r15i.z = t193.x;
    r15i.w = t193.y;
    // 396: add r14.xyzw, -r15.xyzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t194 = (-vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w))) + vec4<f32>(0.0, 0.0, 1.0, 1.0);
    r14i.x = bitcast<i32>(t194.x);
    r14i.y = bitcast<i32>(t194.y);
    r14i.z = bitcast<i32>(t194.z);
    r14i.w = bitcast<i32>(t194.w);
    // 397: mul r4.w, r0.z, r10.w
    r4.w = bitcast<f32>(r0i.z) * bitcast<f32>(r10i.w);
    // 398: mul r4.w, r4.w, cb4[21].w
    r4.w = r4.w * m.ext[21].w;
    // 399: add r14.xyzw, -r9.xyww, r14.xyzw
    let t195 = (-r9.xyww) + vec4<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t195.x);
    r14i.y = bitcast<i32>(t195.y);
    r14i.z = bitcast<i32>(t195.z);
    r14i.w = bitcast<i32>(t195.w);
    // 400: mad r15.xyz, r4.w, r14.xywx, r9.xywx
    let t196 = r4.www * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)) + r9.xyw;
    r15i.x = bitcast<i32>(t196.x);
    r15i.y = bitcast<i32>(t196.y);
    r15i.z = bitcast<i32>(t196.z);
    // 401: dp3 r16.x, r3.xyzx, r15.xyzx
    let t197 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = bitcast<i32>(t197);
    // 402: dp3 r16.y, r4.xyzx, r15.xyzx
    let t198 = dot(r4.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.y = bitcast<i32>(t198);
    // 403: dp3 r16.z, r5.xyzx, r15.xyzx
    let t199 = dot(vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.z = bitcast<i32>(t199);
    // 404: dp3 r6.z, r16.xyzx, r16.xyzx
    let t200 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r6i.z = bitcast<i32>(t200);
    // 405: rsq r6.z, r6.z
    let t201 = inverseSqrt(bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t201);
    // 406: mul r15.xyz, r6.z, r16.xyzx
    let t202 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r15i.x = bitcast<i32>(t202.x);
    r15i.y = bitcast<i32>(t202.y);
    r15i.z = bitcast<i32>(t202.z);
    // 407: dp3 r6.z, r13.xyzx, r15.xyzx
    let t203 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r6i.z = bitcast<i32>(t203);
    arp.n = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    // 408: mad r13.xyz, r12.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r2.xyzx
    let t204 = r12.xyz * vec3<f32>(0.1, 0.1, 0.1) + r2.xyz;
    r13i.x = bitcast<i32>(t204.x);
    r13.y = t204.y;
    r13.z = t204.z;
    // 409: dp3 r8.w, r13.xyzx, r13.xyzx
    let t205 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z), vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z));
    r8i.w = bitcast<i32>(t205);
    // 410: max r8.w, r8.w, l(1.17549435e-38)
    let t206 = max(bitcast<f32>(r8i.w), 1.1754944e-38);
    r8i.w = bitcast<i32>(t206);
    // 411: rsq r8.w, r8.w
    let t207 = inverseSqrt(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t207);
    // 412: mul r13.xyz, r8.w, r13.xyzx
    let t208 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z);
    r13i.x = bitcast<i32>(t208.x);
    r13.y = t208.y;
    r13.z = t208.z;
    // 413: dp3 r8.w, r13.xyzx, r15.xyzx
    let t209 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r8i.w = bitcast<i32>(t209);
    // 414: add r6.z, r6.z, l(-9.49999988e-01)
    let t210 = bitcast<f32>(r6i.z) + -0.95;
    r6i.z = bitcast<i32>(t210);
    // 415: mul_sat r6.z, r6.z, l(3.00000000e+00)
    let t211 = saturate(bitcast<f32>(r6i.z) * 3.0);
    r6i.z = bitcast<i32>(t211);
    // 416: mad_sat r8.w, r8.w, l(-3.00000012e-01), l(1.50000006e-01)
    let t212 = saturate(bitcast<f32>(r8i.w) * -0.3 + 0.15);
    r8i.w = bitcast<i32>(t212);
    // 417: max r6.z, r6.z, r8.w
    let t213 = max(bitcast<f32>(r6i.z), bitcast<f32>(r8i.w));
    r6i.z = bitcast<i32>(t213);
    // 418: mul r8.w, r6.z, cb4[21].w
    let t214 = bitcast<f32>(r6i.z) * m.ext[21].w;
    r8i.w = bitcast<i32>(t214);
    // 419: mul r8.w, r8.w, l(5.00000000e-01)
    let t215 = bitcast<f32>(r8i.w) * 0.5;
    r8i.w = bitcast<i32>(t215);
    // 420: mad r13.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t216 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r13i.x = bitcast<i32>(t216.x);
    r13.y = t216.y;
    r13.z = t216.z;
    // 421: mul r13.xyz, r6.z, r13.xyzx
    let t217 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z);
    r13i.x = bitcast<i32>(t217.x);
    r13.y = t217.y;
    r13.z = t217.z;
    // 422: min r6.z, r4.w, cb4[21].w
    let t218 = min(r4.w, m.ext[21].w);
    r6i.z = bitcast<i32>(t218);
    // 423: max r6.z, r6.z, cb4[23].z
    let t219 = max(bitcast<f32>(r6i.z), m.ext[23].z);
    r6i.z = bitcast<i32>(t219);
    // 424: mad r13.xyz, r13.xyzx, r0.z, -r8.w
    let t220 = vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + (-vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)));
    r13i.x = bitcast<i32>(t220.x);
    r13.y = t220.y;
    r13.z = t220.z;
    // 425: mad r13.xyz, r6.z, r13.xyzx, r8.w
    let t221 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z) + vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w));
    r13i.x = bitcast<i32>(t221.x);
    r13.y = t221.y;
    r13.z = t221.z;
    // 426: mad r16.xy, v5.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t222 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r16i.x = bitcast<i32>(t222.x);
    r16i.y = bitcast<i32>(t222.y);
    // 427: sample_indexable(texture2d) r16.xyzw, r16.xyxx, t5.xyzw, s6
    let t223 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec4<f32>(0.0)).xyzw;
    r16i.x = bitcast<i32>(t223.x);
    r16i.y = bitcast<i32>(t223.y);
    r16i.z = bitcast<i32>(t223.z);
    r16i.w = bitcast<i32>(t223.w);
    // 428: add r16.xyz, r16.xyzx, -cb4[10].xyzx
    let t224 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + (-m.ext[10].xyz);
    r16i.x = bitcast<i32>(t224.x);
    r16i.y = bitcast<i32>(t224.y);
    r16i.z = bitcast<i32>(t224.z);
    // 429: mad r16.xyz, r16.w, r16.xyzx, cb4[10].xyzx
    let t225 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + m.ext[10].xyz;
    r16i.x = bitcast<i32>(t225.x);
    r16i.y = bitcast<i32>(t225.y);
    r16i.z = bitcast<i32>(t225.z);
    // 430: mad r17.xy, cb4[25].z, l(2.70000011e-01, 2.70000011e-01, 0.00000000e+00, 0.00000000e+00), l(5.40000021e-01, 4.00000215e-02, 0.00000000e+00, 0.00000000e+00)
    let t226 = m.color2.zz * vec2<f32>(0.27, 0.27) + vec2<f32>(0.54, 0.04000002);
    r17.x = t226.x;
    r17i.y = bitcast<i32>(t226.y);
    // 431: add r17.zw, v5.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t227 = v5.zw + vec2<f32>(-0.5, -0.5);
    r17i.z = bitcast<i32>(t227.x);
    r17i.w = bitcast<i32>(t227.y);
    // 432: dp2 r0.z, r17.zwzz, r17.zwzz
    let t228 = dot(vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r0i.z = bitcast<i32>(t228);
    // 433: sqrt r0.z, r0.z
    let t229 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t229);
    // 434: add r0.z, r0.z, l(1.50000006e-01)
    let t230 = bitcast<f32>(r0i.z) + 0.15;
    r0i.z = bitcast<i32>(t230);
    // 435: mad_sat r0.z, r0.z, l(6.06060600e+00), l(-1.00000000e+00)
    let t231 = saturate(bitcast<f32>(r0i.z) * 6.060606 + -1.0);
    r0i.z = bitcast<i32>(t231);
    // 436: mad r6.z, r17.x, l(-2.00000000e+00), l(2.00000000e+00)
    let t232 = r17.x * -2.0 + 2.0;
    r6i.z = bitcast<i32>(t232);
    // 437: mad r17.xy, v5.zwzz, r6.z, r17.y
    let t233 = v5.zw * vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.y));
    r17.x = t233.x;
    r17i.y = bitcast<i32>(t233.y);
    // 438: add r17.xy, r17.xyxx, -v5.zwzz
    let t234 = vec2<f32>(r17.x, bitcast<f32>(r17i.y)) + (-v5.zw);
    r17.x = t234.x;
    r17i.y = bitcast<i32>(t234.y);
    // 439: mad r17.xy, r0.z, r17.xyxx, v5.zwzz
    let t235 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(r17.x, bitcast<f32>(r17i.y)) + v5.zw;
    r17.x = t235.x;
    r17i.y = bitcast<i32>(t235.y);
    // 440: sample_indexable(texture2d) r17.xyz, r17.xyxx, t6.xywz, s7
    let t236 = ac_sample(over2_tex, 6u, vec2<f32>(r17.x, bitcast<f32>(r17i.y)), vec4<f32>(0.0)).xyw;
    r17.x = t236.x;
    r17i.y = bitcast<i32>(t236.y);
    r17i.z = bitcast<i32>(t236.z);
    // 441: add r18.xyz, -r16.xyzx, cb4[8].xyzx
    let t237 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + m.ext[8].xyz;
    r18.x = t237.x;
    r18.y = t237.y;
    r18.z = t237.z;
    // 442: mad r18.xyz, r17.x, r18.xyzx, r16.xyzx
    let t238 = r17.xxx * r18.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r18.x = t238.x;
    r18.y = t238.y;
    r18.z = t238.z;
    // 443: mul r19.xyz, cb4[7].xyzx, cb4[8].xyzx
    let t239 = m.ext[7].xyz * m.ext[8].xyz;
    r19i.x = bitcast<i32>(t239.x);
    r19i.y = bitcast<i32>(t239.y);
    r19i.z = bitcast<i32>(t239.z);
    // 444: mad r19.xyz, r19.xyzx, r18.xyzx, -r18.xyzx
    let t240 = vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) * r18.xyz + (-r18.xyz);
    r19i.x = bitcast<i32>(t240.x);
    r19i.y = bitcast<i32>(t240.y);
    r19i.z = bitcast<i32>(t240.z);
    // 445: mad_sat r17.xyw, r17.y, r19.xyxz, r18.xyxz
    let t241 = saturate(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.y), bitcast<f32>(r17i.y)) * vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) + r18.xyz);
    r17.x = t241.x;
    r17i.y = bitcast<i32>(t241.y);
    r17i.w = bitcast<i32>(t241.z);
    // 446: mul r0.z, r17.z, cb4[8].w
    let t242 = bitcast<f32>(r17i.z) * m.ext[8].w;
    r0i.z = bitcast<i32>(t242);
    // 447: add r6.z, -v9.x, l(1.00000000e+00)
    let t243 = (-v9.x) + 1.0;
    r6i.z = bitcast<i32>(t243);
    // 448: mul r0.z, r0.z, r6.z
    let t244 = bitcast<f32>(r0i.z) * bitcast<f32>(r6i.z);
    r0i.z = bitcast<i32>(t244);
    // 449: add r17.xyz, -r16.xyzx, r17.xywx
    let t245 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(r17.x, bitcast<f32>(r17i.y), bitcast<f32>(r17i.w));
    r17.x = t245.x;
    r17i.y = bitcast<i32>(t245.y);
    r17i.z = bitcast<i32>(t245.z);
    // 450: mad r17.xyz, r0.z, r17.xyzx, r16.xyzx
    let t246 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r17.x, bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r17.x = t246.x;
    r17i.y = bitcast<i32>(t246.y);
    r17i.z = bitcast<i32>(t246.z);
    // 451: dp3 r0.z, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t247 = dot(vec3<f32>(r17.x, bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t247);
    // 452: add r18.xyz, -r17.xyzx, r0.z
    let t248 = (-vec3<f32>(r17.x, bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r18.x = t248.x;
    r18.y = t248.y;
    r18.z = t248.z;
    // 453: mad r17.xyz, r18.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00), r17.xyzx
    let t249 = r18.xyz * vec3<f32>(0.15, 0.15, 0.15) + vec3<f32>(r17.x, bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17.x = t249.x;
    r17i.y = bitcast<i32>(t249.y);
    r17i.z = bitcast<i32>(t249.z);
    // 454: mad r8.xyz, r8.xyzx, cb4[11].xyzx, -r17.xyzx
    let t250 = r8.xyz * m.ext[11].xyz + (-vec3<f32>(r17.x, bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r8.x = t250.x;
    r8.y = t250.y;
    r8.z = t250.z;
    // 455: mad r8.xyz, r7.w, r8.xyzx, r17.xyzx
    let t251 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r8.xyz + vec3<f32>(r17.x, bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r8.x = t251.x;
    r8.y = t251.y;
    r8.z = t251.z;
    // 456: mul r0.z, r1.w, cb4[6].w
    let t252 = bitcast<f32>(r1i.w) * m.ext[6].w;
    r0i.z = bitcast<i32>(t252);
    // 457: add r17.xyz, -r8.xyzx, cb4[6].xyzx
    let t253 = (-r8.xyz) + m.ext[6].xyz;
    r17.x = t253.x;
    r17i.y = bitcast<i32>(t253.y);
    r17i.z = bitcast<i32>(t253.z);
    // 458: mad r8.xyz, r0.z, r17.xyzx, r8.xyzx
    let t254 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r17.x, bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + r8.xyz;
    r8.x = t254.x;
    r8.y = t254.y;
    r8.z = t254.z;
    // 459: dp3 r0.z, r16.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t255 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r0i.z = bitcast<i32>(t255);
    // 460: sqrt r0.z, r0.z
    let t256 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t256);
    // 461: mad r0.z, r0.z, l(5.00000000e-01), l(-3.00000012e-01)
    let t257 = bitcast<f32>(r0i.z) * 0.5 + -0.3;
    r0i.z = bitcast<i32>(t257);
    // 462: add_sat r16.xyz, r0.z, cb4[12].xyzx
    let t258 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.ext[12].xyz);
    r16i.x = bitcast<i32>(t258.x);
    r16i.y = bitcast<i32>(t258.y);
    r16i.z = bitcast<i32>(t258.z);
    // 463: mad r17.xy, v5.xyxx, cb4[0].xyxx, cb4[0].zwzz
    let t259 = v5.xy * m.ext[0].xy + m.ext[0].zw;
    r17.x = t259.x;
    r17i.y = bitcast<i32>(t259.y);
    // 464: sample_indexable(texture2d) r17.xyz, r17.xyxx, t7.xyzw, s8
    let t260 = ac_sample(over3_tex, 7u, vec2<f32>(r17.x, bitcast<f32>(r17i.y)), vec4<f32>(0.0)).xyz;
    r17.x = t260.x;
    r17i.y = bitcast<i32>(t260.y);
    r17i.z = bitcast<i32>(t260.z);
    // 465: mul r0.z, r17.z, cb4[24].w
    let t261 = bitcast<f32>(r17i.z) * m.color1.w;
    r0i.z = bitcast<i32>(t261);
    // 466: mul r0.z, r0.z, cb4[12].w
    let t262 = bitcast<f32>(r0i.z) * m.ext[12].w;
    r0i.z = bitcast<i32>(t262);
    // 467: add r16.xyz, -r8.xyzx, r16.xyzx
    let t263 = (-r8.xyz) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t263.x);
    r16i.y = bitcast<i32>(t263.y);
    r16i.z = bitcast<i32>(t263.z);
    // 468: mad r8.xyz, r0.z, r16.xyzx, r8.xyzx
    let t264 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + r8.xyz;
    r8.x = t264.x;
    r8.y = t264.y;
    r8.z = t264.z;
    // 469: ne r0.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[24].y
    r0i.z = select(i32(0i), i32(-1i), 0.0 != m.color1.y);
    // 470: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 471: mul r0.z, r0.z, cb4[24].z
    let t265 = bitcast<f32>(r0i.z) * m.color1.z;
    r0i.z = bitcast<i32>(t265);
    // 472: mul r0.z, r0.z, r17.y
    let t266 = bitcast<f32>(r0i.z) * bitcast<f32>(r17i.y);
    r0i.z = bitcast<i32>(t266);
    // 473: mul r16.xy, r0.z, l(1.50000000e+00, 2.25000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t267 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(1.5, 2.25);
    r16i.x = bitcast<i32>(t267.x);
    r16i.y = bitcast<i32>(t267.y);
    // 474: add r17.yzw, r2.xxyz, l(0.00000000e+00, 0.00000000e+00, 3.60000014e-01, -2.99999993e-02)
    let t268 = r2.xyz + vec3<f32>(0.0, 0.36, -0.03);
    r17i.y = bitcast<i32>(t268.x);
    r17i.z = bitcast<i32>(t268.y);
    r17i.w = bitcast<i32>(t268.z);
    // 475: dp3 r0.z, r17.yzwy, r17.yzwy
    let t269 = dot(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r0i.z = bitcast<i32>(t269);
    // 476: rsq r0.z, r0.z
    let t270 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t270);
    // 477: mul r17.yzw, r0.z, r17.yyzw
    let t271 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.y = bitcast<i32>(t271.x);
    r17i.z = bitcast<i32>(t271.y);
    r17i.w = bitcast<i32>(t271.z);
    // 478: dp3 r0.z, r17.yzwy, r10.xyzx
    let t272 = dot(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), r10.xyz);
    r0i.z = bitcast<i32>(t272);
    // 479: add r0.z, r0.z, l(1.00000000e+00)
    let t273 = bitcast<f32>(r0i.z) + 1.0;
    r0i.z = bitcast<i32>(t273);
    // 480: mad_sat r18.y, r0.z, l(-5.00000000e-01), l(1.00000000e+00)
    r18.y = saturate(bitcast<f32>(r0i.z) * -0.5 + 1.0);
    // 481: mul r0.z, r18.y, cb4[18].w
    let t274 = r18.y * m.ext[18].w;
    r0i.z = bitcast<i32>(t274);
    // 482: max r0.z, r0.z, r16.x
    let t275 = max(bitcast<f32>(r0i.z), bitcast<f32>(r16i.x));
    r0i.z = bitcast<i32>(t275);
    // 483: add r16.xzw, cb4[18].xxyz, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t276 = m.ext[18].xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t276.x);
    r16i.z = bitcast<i32>(t276.y);
    r16i.w = bitcast<i32>(t276.z);
    // 484: mad r16.xzw, r0.z, r16.xxzw, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t277 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t277.x);
    r16i.z = bitcast<i32>(t277.y);
    r16i.w = bitcast<i32>(t277.z);
    // 485: mad r19.xy, cb4[5].zwzz, v5.xyxx, cb4[5].xyxx
    let t278 = m.ext[5].zw * v5.xy + m.ext[5].xy;
    r19i.x = bitcast<i32>(t278.x);
    r19i.y = bitcast<i32>(t278.y);
    // 486: sample_indexable(texture2d) r17.yz, r19.xyxx, t8.zxyw, s9
    let t279 = ac_sample(liquid_tex, 13u, vec2<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y)), vec4<f32>(0.0)).xy;
    r17i.y = bitcast<i32>(t279.x);
    r17i.z = bitcast<i32>(t279.y);
    // 487: add r17.yw, r17.zzzy, l(0.00000000e+00, -1.00000001e-01, 0.00000000e+00, -1.00000001e-01)
    let t280 = vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y)) + vec2<f32>(-0.1, -0.1);
    r17i.y = bitcast<i32>(t280.x);
    r17i.w = bitcast<i32>(t280.y);
    // 488: add_sat r17.yw, r17.yyyw, r17.yyyw
    let t281 = saturate(vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)));
    r17i.y = bitcast<i32>(t281.x);
    r17i.w = bitcast<i32>(t281.y);
    // 489: mad r18.zw, r17.yyyw, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t282 = vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r18.z = t282.x;
    r18.w = t282.y;
    // 490: mul r17.yw, r17.yyyw, r17.yyyw
    let t283 = vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)) * vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w));
    r17i.y = bitcast<i32>(t283.x);
    r17i.w = bitcast<i32>(t283.y);
    // 491: add_sat r20.xyz, cb4[23].wyxw, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t284 = saturate(m.ext[23].wyx + vec3<f32>(-1.0, -1.0, -1.0));
    r20.x = t284.x;
    r20.y = t284.y;
    r20.z = t284.z;
    // 492: mul r17.yw, r17.yyyw, r18.zzzw
    let t285 = vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)) * r18.zw;
    r17i.y = bitcast<i32>(t285.x);
    r17i.w = bitcast<i32>(t285.y);
    // 493: mad r18.zw, v5.xxxy, cb4[4].xxxy, cb4[4].zzzw
    let t286 = v5.xy * m.ext[4].xy + m.ext[4].zw;
    r18.z = t286.x;
    r18.w = t286.y;
    // 494: sample_indexable(texture2d) r21.xyz, r18.zwzz, t9.xyzw, s10
    let t287 = ac_sample(over7_tex, 11u, r18.zw, vec4<f32>(0.0)).xyz;
    r21.x = t287.x;
    r21.y = t287.y;
    r21.z = t287.z;
    // 495: max r22.xyz, r21.zzyz, r21.yxxy
    let t288 = max(r21.zzy, r21.yxx);
    r22.x = t288.x;
    r22.y = t288.y;
    r22.z = t288.z;
    // 496: add_sat r22.xyz, r21.xyzx, -r22.xyzx
    let t289 = saturate(r21.xyz + (-r22.xyz));
    r22.x = t289.x;
    r22.y = t289.y;
    r22.z = t289.z;
    // 497: min r18.zw, r21.yyyz, r21.xxxy
    let t290 = min(r21.yz, r21.xy);
    r18.z = t290.x;
    r18.w = t290.y;
    // 498: add r18.zw, r18.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000001e-01, -1.00000001e-01)
    let t291 = r18.zw + vec2<f32>(-0.1, -0.1);
    r18.z = t291.x;
    r18.w = t291.y;
    // 499: mul_sat r18.zw, r18.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.11111116e+00, 1.11111116e+00)
    let t292 = saturate(r18.zw * vec2<f32>(1.1111112, 1.1111112));
    r18.z = t292.x;
    r18.w = t292.y;
    // 500: mov_sat r6.xy, r6.xyxx
    let t293 = saturate(r6.xy);
    r6.x = t293.x;
    r6.y = t293.y;
    // 501: mul r20.xyz, r20.xyzx, r17.y
    let t294 = r20.xyz * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.y), bitcast<f32>(r17i.y));
    r20.x = t294.x;
    r20.y = t294.y;
    r20.z = t294.z;
    // 502: mul r21.xyz, r17.w, cb4[23].wyxw
    let t295 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * m.ext[23].wyx;
    r21.x = t295.x;
    r21.y = t295.y;
    r21.z = t295.z;
    // 503: max r20.xyz, r20.xyzx, r21.xyzx
    let t296 = max(r20.xyz, r21.xyz);
    r20.x = t296.x;
    r20.y = t296.y;
    r20.z = t296.z;
    // 504: min r20.xyz, r22.xyzx, r20.xyzx
    let t297 = min(r22.xyz, r20.xyz);
    r20.x = t297.x;
    r20.y = t297.y;
    r20.z = t297.z;
    // 505: add r0.z, r20.y, r20.x
    let t298 = r20.y + r20.x;
    r0i.z = bitcast<i32>(t298);
    // 506: add r0.z, r20.z, r0.z
    let t299 = r20.z + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t299);
    // 507: mul r6.xy, r6.xyxx, r17.y
    let t300 = r6.xy * vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.y));
    r6.x = t300.x;
    r6.y = t300.y;
    // 508: mul r17.yw, r17.w, cb4[22].wwwz
    let t301 = vec2<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * m.ext[22].wz;
    r17i.y = bitcast<i32>(t301.x);
    r17i.w = bitcast<i32>(t301.y);
    // 509: max r6.xy, r6.xyxx, r17.ywyy
    let t302 = max(r6.xy, vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)));
    r6.x = t302.x;
    r6.y = t302.y;
    // 510: min r6.xy, r18.zwzz, r6.xyxx
    let t303 = min(r18.zw, r6.xy);
    r6.x = t303.x;
    r6.y = t303.y;
    // 511: add r0.z, r0.z, r6.x
    let t304 = bitcast<f32>(r0i.z) + r6.x;
    r0i.z = bitcast<i32>(t304);
    // 512: add r0.z, r6.y, r0.z
    let t305 = r6.y + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t305);
    // 513: min r0.z, r0.z, l(1.00000000e+00)
    let t306 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t306);
    // 514: add r1.w, r0.z, l(-1.00000001e-01)
    let t307 = bitcast<f32>(r0i.z) + -0.1;
    r1i.w = bitcast<i32>(t307);
    // 515: mul_sat r1.w, r1.w, l(1.17647064e+00)
    let t308 = saturate(bitcast<f32>(r1i.w) * 1.1764706);
    r1i.w = bitcast<i32>(t308);
    // 516: mad r6.x, r1.w, l(-2.00000000e+00), l(3.00000000e+00)
    r6.x = bitcast<f32>(r1i.w) * -2.0 + 3.0;
    // 517: mul r1.w, r1.w, r1.w
    let t309 = bitcast<f32>(r1i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t309);
    // 518: mul r1.w, r1.w, r6.x
    let t310 = bitcast<f32>(r1i.w) * r6.x;
    r1i.w = bitcast<i32>(t310);
    // 519: min r1.w, r1.w, l(1.00000000e+00)
    let t311 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t311);
    // 520: mad r6.xyz, r1.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t312 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r6.x = t312.x;
    r6.y = t312.y;
    r6i.z = bitcast<i32>(t312.z);
    // 521: mad r0.z, r0.z, l(2.00000000e+00), l(-3.00000012e-01)
    let t313 = bitcast<f32>(r0i.z) * 2.0 + -0.3;
    r0i.z = bitcast<i32>(t313);
    // 522: add r19.zw, r19.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t314 = vec2<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y)) + vec2<f32>(0.0125, 0.0125);
    r19i.z = bitcast<i32>(t314.x);
    r19i.w = bitcast<i32>(t314.y);
    // 523: sample_indexable(texture2d) r7.w, r19.zyzz, t8.xzwy, s9
    let t315 = ac_sample(liquid_tex, 13u, vec2<f32>(bitcast<f32>(r19i.z), bitcast<f32>(r19i.y)), vec4<f32>(0.0)).y;
    r7i.w = bitcast<i32>(t315);
    // 524: add r7.w, -r17.z, r7.w
    let t316 = (-bitcast<f32>(r17i.z)) + bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t316);
    // 525: mul r20.z, r0.z, r7.w
    r20.z = bitcast<f32>(r0i.z) * bitcast<f32>(r7i.w);
    // 526: sample_indexable(texture2d) r7.w, r19.xwxx, t8.xzwy, s9
    let t317 = ac_sample(liquid_tex, 13u, vec2<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.w)), vec4<f32>(0.0)).y;
    r7i.w = bitcast<i32>(t317);
    // 527: add r7.w, -r17.z, r7.w
    let t318 = (-bitcast<f32>(r17i.z)) + bitcast<f32>(r7i.w);
    r7i.w = bitcast<i32>(t318);
    // 528: mul r20.w, r0.z, r7.w
    r20.w = bitcast<f32>(r0i.z) * bitcast<f32>(r7i.w);
    // 529: mov r20.xy, l(0, 0, 0, 0)
    let t319 = vec2<f32>(0.0, 0.0);
    r20.x = t319.x;
    r20.y = t319.y;
    // 530: add r19.xyzw, -r20.xyzw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t320 = (-r20.xyzw) + vec4<f32>(1.0, 1.0, 0.0, 0.0);
    r19i.x = bitcast<i32>(t320.x);
    r19i.y = bitcast<i32>(t320.y);
    r19i.z = bitcast<i32>(t320.z);
    r19i.w = bitcast<i32>(t320.w);
    // 531: dp3 r0.z, r19.yzwy, r19.yzwy
    let t321 = dot(vec3<f32>(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)), vec3<f32>(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)));
    r0i.z = bitcast<i32>(t321);
    // 532: rsq r0.z, r0.z
    let t322 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t322);
    // 533: mad r19.xyzw, r19.xyzw, r0.z, l(-1.00000000e+00, -1.00000000e+00, -0.00000000e+00, -0.00000000e+00)
    let t323 = vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)) * vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec4<f32>(-1.0, -1.0, -0.0, -0.0);
    r19i.x = bitcast<i32>(t323.x);
    r19i.y = bitcast<i32>(t323.y);
    r19i.z = bitcast<i32>(t323.z);
    r19i.w = bitcast<i32>(t323.w);
    // 534: mad r19.xyzw, r1.w, r19.xyzw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t324 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)) + vec4<f32>(1.0, 1.0, 0.0, 0.0);
    r19i.x = bitcast<i32>(t324.x);
    r19i.y = bitcast<i32>(t324.y);
    r19i.z = bitcast<i32>(t324.z);
    r19i.w = bitcast<i32>(t324.w);
    // 535: dp3 r0.z, r19.yzwy, r19.yzwy
    let t325 = dot(vec3<f32>(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)), vec3<f32>(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)));
    r0i.z = bitcast<i32>(t325);
    // 536: rsq r0.z, r0.z
    let t326 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t326);
    // 537: mul r19.xyzw, r0.z, r19.xyzw
    let t327 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w));
    r19i.x = bitcast<i32>(t327.x);
    r19i.y = bitcast<i32>(t327.y);
    r19i.z = bitcast<i32>(t327.z);
    r19i.w = bitcast<i32>(t327.w);
    // 538: dp3 r20.x, r3.zxyz, r19.yzwy
    r20.x = dot(vec3<f32>(r3.z, bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec3<f32>(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)));
    // 539: dp3 r20.y, r4.zxyz, r19.yzwy
    r20.y = dot(r4.zxy, vec3<f32>(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)));
    // 540: dp3 r20.z, r5.zxyz, r19.yzwy
    r20.z = dot(vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.x), r5.y), vec3<f32>(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)));
    // 541: dp3 r0.z, r20.xyzx, r2.xyzx
    let t328 = dot(r20.xyz, r2.xyz);
    r0i.z = bitcast<i32>(t328);
    // 542: add r0.z, -r0.z, l(1.00000000e+00)
    let t329 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t329);
    // 543: max r7.w, r0.z, l(9.99999975e-05)
    let t330 = max(bitcast<f32>(r0i.z), 0.0001);
    r7i.w = bitcast<i32>(t330);
    // 544: mul r8.w, r7.w, r7.w
    let t331 = bitcast<f32>(r7i.w) * bitcast<f32>(r7i.w);
    r8i.w = bitcast<i32>(t331);
    // 545: mul r7.w, r7.w, r8.w
    let t332 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w);
    r7i.w = bitcast<i32>(t332);
    // 546: mad r7.w, r7.w, l(1.20000000e+01), l(3.00000012e-01)
    let t333 = bitcast<f32>(r7i.w) * 12.0 + 0.3;
    r7i.w = bitcast<i32>(t333);
    // 547: mul r20.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r20 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 548: round_ni r21.xyzw, r20.xyzw
    r21 = floor(r20.xyzw);
    // 549: frc r20.xyzw, r20.xyzw
    r20 = fract(r20.xyzw);
    // 550: mul r22.xyzw, r20.xyzw, r20.xyzw
    r22 = r20.xyzw * r20.xyzw;
    // 551: mad r20.xyzw, -r20.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r20 = (-r20.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 552: mul r23.xyzw, r20.xyzw, r22.xyzw
    r23 = r20.xyzw * r22.xyzw;
    // 553: add r24.xyzw, r21.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    r24 = r21.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    // 554: add r25.xyzw, r21.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    r25 = r21.xyzw + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    // 555: dp2 r8.w, r21.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t334 = dot(r21.xy, vec2<f32>(12.9898, 78.233));
    r8i.w = bitcast<i32>(t334);
    // 556: sincos r8.w, null, r8.w
    let sc556_sin = sin(bitcast<f32>(r8i.w));
    let t335 = sc556_sin;
    r8i.w = bitcast<i32>(t335);
    // 557: mul r8.w, r8.w, l(4.37585469e+04)
    let t336 = bitcast<f32>(r8i.w) * 43758.547;
    r8i.w = bitcast<i32>(t336);
    // 558: frc r8.w, r8.w
    let t337 = fract(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t337);
    // 559: dp2 r10.w, r24.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t338 = dot(r24.xy, vec2<f32>(12.9898, 78.233));
    r10i.w = bitcast<i32>(t338);
    // 560: sincos r10.w, null, r10.w
    let sc560_sin = sin(bitcast<f32>(r10i.w));
    let t339 = sc560_sin;
    r10i.w = bitcast<i32>(t339);
    // 561: mul r10.w, r10.w, l(4.37585469e+04)
    let t340 = bitcast<f32>(r10i.w) * 43758.547;
    r10i.w = bitcast<i32>(t340);
    // 562: frc r10.w, r10.w
    let t341 = fract(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t341);
    // 563: dp2 r11.w, r24.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t342 = dot(r24.zw, vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t342);
    // 564: sincos r11.w, null, r11.w
    let sc564_sin = sin(bitcast<f32>(r11i.w));
    let t343 = sc564_sin;
    r11i.w = bitcast<i32>(t343);
    // 565: mul r11.w, r11.w, l(4.37585469e+04)
    let t344 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t344);
    // 566: frc r11.w, r11.w
    let t345 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t345);
    // 567: dp2 r13.w, r25.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t346 = dot(r25.xy, vec2<f32>(12.9898, 78.233));
    r13i.w = bitcast<i32>(t346);
    // 568: sincos r13.w, null, r13.w
    let sc568_sin = sin(bitcast<f32>(r13i.w));
    let t347 = sc568_sin;
    r13i.w = bitcast<i32>(t347);
    // 569: mul r13.w, r13.w, l(4.37585469e+04)
    let t348 = bitcast<f32>(r13i.w) * 43758.547;
    r13i.w = bitcast<i32>(t348);
    // 570: frc r13.w, r13.w
    let t349 = fract(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t349);
    // 571: mad r20.xyzw, -r22.xyzw, r20.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r20 = (-r22.xyzw) * r20.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 572: mul r10.w, r10.w, r23.x
    let t350 = bitcast<f32>(r10i.w) * r23.x;
    r10i.w = bitcast<i32>(t350);
    // 573: mad r8.w, r20.x, r8.w, r10.w
    let t351 = r20.x * bitcast<f32>(r8i.w) + bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t351);
    // 574: mul r10.w, r13.w, r23.x
    let t352 = bitcast<f32>(r13i.w) * r23.x;
    r10i.w = bitcast<i32>(t352);
    // 575: mad r10.w, r20.x, r11.w, r10.w
    let t353 = r20.x * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w);
    r10i.w = bitcast<i32>(t353);
    // 576: mul r10.w, r10.w, r23.y
    let t354 = bitcast<f32>(r10i.w) * r23.y;
    r10i.w = bitcast<i32>(t354);
    // 577: mad r8.w, r20.y, r8.w, r10.w
    let t355 = r20.y * bitcast<f32>(r8i.w) + bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t355);
    // 578: add r22.xyzw, r21.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r22 = r21.zwzw + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    // 579: dp2 r10.w, r21.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t356 = dot(r21.zw, vec2<f32>(12.9898, 78.233));
    r10i.w = bitcast<i32>(t356);
    // 580: sincos r10.w, null, r10.w
    let sc580_sin = sin(bitcast<f32>(r10i.w));
    let t357 = sc580_sin;
    r10i.w = bitcast<i32>(t357);
    // 581: mul r10.w, r10.w, l(4.37585469e+04)
    let t358 = bitcast<f32>(r10i.w) * 43758.547;
    r10i.w = bitcast<i32>(t358);
    // 582: frc r10.w, r10.w
    let t359 = fract(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t359);
    // 583: dp2 r11.w, r25.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t360 = dot(r25.zw, vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t360);
    // 584: sincos r11.w, null, r11.w
    let sc584_sin = sin(bitcast<f32>(r11i.w));
    let t361 = sc584_sin;
    r11i.w = bitcast<i32>(t361);
    // 585: mul r11.w, r11.w, l(4.37585469e+04)
    let t362 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t362);
    // 586: frc r11.w, r11.w
    let t363 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t363);
    // 587: dp2 r13.w, r22.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t364 = dot(r22.xy, vec2<f32>(12.9898, 78.233));
    r13i.w = bitcast<i32>(t364);
    // 588: sincos r13.w, null, r13.w
    let sc588_sin = sin(bitcast<f32>(r13i.w));
    let t365 = sc588_sin;
    r13i.w = bitcast<i32>(t365);
    // 589: mul r13.w, r13.w, l(4.37585469e+04)
    let t366 = bitcast<f32>(r13i.w) * 43758.547;
    r13i.w = bitcast<i32>(t366);
    // 590: frc r13.w, r13.w
    let t367 = fract(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t367);
    // 591: dp2 r15.w, r22.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t368 = dot(r22.zw, vec2<f32>(12.9898, 78.233));
    r15i.w = bitcast<i32>(t368);
    // 592: sincos r15.w, null, r15.w
    let sc592_sin = sin(bitcast<f32>(r15i.w));
    let t369 = sc592_sin;
    r15i.w = bitcast<i32>(t369);
    // 593: mul r15.w, r15.w, l(4.37585469e+04)
    let t370 = bitcast<f32>(r15i.w) * 43758.547;
    r15i.w = bitcast<i32>(t370);
    // 594: frc r15.w, r15.w
    let t371 = fract(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t371);
    // 595: mul r11.w, r11.w, r23.z
    let t372 = bitcast<f32>(r11i.w) * r23.z;
    r11i.w = bitcast<i32>(t372);
    // 596: mad r10.w, r20.z, r10.w, r11.w
    let t373 = r20.z * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t373);
    // 597: mul r11.w, r15.w, r23.z
    let t374 = bitcast<f32>(r15i.w) * r23.z;
    r11i.w = bitcast<i32>(t374);
    // 598: mad r11.w, r20.z, r13.w, r11.w
    let t375 = r20.z * bitcast<f32>(r13i.w) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t375);
    // 599: mul r11.w, r11.w, r23.w
    let t376 = bitcast<f32>(r11i.w) * r23.w;
    r11i.w = bitcast<i32>(t376);
    // 600: mad r10.w, r20.w, r10.w, r11.w
    let t377 = r20.w * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t377);
    // 601: mul r10.w, r10.w, l(2.50000000e-01)
    let t378 = bitcast<f32>(r10i.w) * 0.25;
    r10i.w = bitcast<i32>(t378);
    // 602: mad r8.w, r8.w, l(1.25000000e-01), r10.w
    let t379 = bitcast<f32>(r8i.w) * 0.125 + bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t379);
    // 603: mul r17.yz, v5.xxyx, l(0.00000000e+00, 3.20000000e+01, 3.20000000e+01, 0.00000000e+00)
    let t380 = v5.xy * vec2<f32>(32.0, 32.0);
    r17i.y = bitcast<i32>(t380.x);
    r17i.z = bitcast<i32>(t380.y);
    // 604: round_ni r18.zw, r17.yyyz
    let t381 = floor(vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r18.z = t381.x;
    r18.w = t381.y;
    // 605: frc r17.yz, r17.yyzy
    let t382 = fract(vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.y = bitcast<i32>(t382.x);
    r17i.z = bitcast<i32>(t382.y);
    // 606: mul r20.xy, r17.yzyy, r17.yzyy
    let t383 = vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r20.x = t383.x;
    r20.y = t383.y;
    // 607: mad r17.yz, -r17.yyzy, l(0.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 3.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t384 = (-vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r17i.y = bitcast<i32>(t384.x);
    r17i.z = bitcast<i32>(t384.y);
    // 608: mul r20.zw, r17.yyyz, r20.xxxy
    let t385 = vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r20.xy;
    r20.z = t385.x;
    r20.w = t385.y;
    // 609: add r21.xyzw, r18.zwzw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    r21 = r18.zwzw + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    // 610: add r22.xy, r18.zwzz, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t386 = r18.zw + vec2<f32>(1.0, 1.0);
    r22.x = t386.x;
    r22.y = t386.y;
    // 611: dp2 r10.w, r18.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t387 = dot(r18.zw, vec2<f32>(12.9898, 78.233));
    r10i.w = bitcast<i32>(t387);
    // 612: sincos r10.w, null, r10.w
    let sc612_sin = sin(bitcast<f32>(r10i.w));
    let t388 = sc612_sin;
    r10i.w = bitcast<i32>(t388);
    // 613: mul r10.w, r10.w, l(4.37585469e+04)
    let t389 = bitcast<f32>(r10i.w) * 43758.547;
    r10i.w = bitcast<i32>(t389);
    // 614: frc r10.w, r10.w
    let t390 = fract(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t390);
    // 615: dp2 r11.w, r21.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t391 = dot(r21.xy, vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t391);
    // 616: sincos r11.w, null, r11.w
    let sc616_sin = sin(bitcast<f32>(r11i.w));
    let t392 = sc616_sin;
    r11i.w = bitcast<i32>(t392);
    // 617: mul r11.w, r11.w, l(4.37585469e+04)
    let t393 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t393);
    // 618: frc r11.w, r11.w
    let t394 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t394);
    // 619: dp2 r13.w, r21.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t395 = dot(r21.zw, vec2<f32>(12.9898, 78.233));
    r13i.w = bitcast<i32>(t395);
    // 620: sincos r13.w, null, r13.w
    let sc620_sin = sin(bitcast<f32>(r13i.w));
    let t396 = sc620_sin;
    r13i.w = bitcast<i32>(t396);
    // 621: mul r13.w, r13.w, l(4.37585469e+04)
    let t397 = bitcast<f32>(r13i.w) * 43758.547;
    r13i.w = bitcast<i32>(t397);
    // 622: frc r13.w, r13.w
    let t398 = fract(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t398);
    // 623: dp2 r15.w, r22.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t399 = dot(r22.xy, vec2<f32>(12.9898, 78.233));
    r15i.w = bitcast<i32>(t399);
    // 624: sincos r15.w, null, r15.w
    let sc624_sin = sin(bitcast<f32>(r15i.w));
    let t400 = sc624_sin;
    r15i.w = bitcast<i32>(t400);
    // 625: mul r15.w, r15.w, l(4.37585469e+04)
    let t401 = bitcast<f32>(r15i.w) * 43758.547;
    r15i.w = bitcast<i32>(t401);
    // 626: frc r15.w, r15.w
    let t402 = fract(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t402);
    // 627: mad r17.yz, -r20.xxyx, r17.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t403 = (-r20.xy) * vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec2<f32>(1.0, 1.0);
    r17i.y = bitcast<i32>(t403.x);
    r17i.z = bitcast<i32>(t403.y);
    // 628: mul r11.w, r11.w, r20.z
    let t404 = bitcast<f32>(r11i.w) * r20.z;
    r11i.w = bitcast<i32>(t404);
    // 629: mad r10.w, r17.y, r10.w, r11.w
    let t405 = bitcast<f32>(r17i.y) * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t405);
    // 630: mul r11.w, r15.w, r20.z
    let t406 = bitcast<f32>(r15i.w) * r20.z;
    r11i.w = bitcast<i32>(t406);
    // 631: mad r11.w, r17.y, r13.w, r11.w
    let t407 = bitcast<f32>(r17i.y) * bitcast<f32>(r13i.w) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t407);
    // 632: mul r11.w, r11.w, r20.w
    let t408 = bitcast<f32>(r11i.w) * r20.w;
    r11i.w = bitcast<i32>(t408);
    // 633: mad r10.w, r17.z, r10.w, r11.w
    let t409 = bitcast<f32>(r17i.z) * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t409);
    // 634: mad r8.w, r10.w, l(5.00000000e-01), r8.w
    let t410 = bitcast<f32>(r10i.w) * 0.5 + bitcast<f32>(r8i.w);
    r8i.w = bitcast<i32>(t410);
    // 635: mul r17.yzw, r8.xxyz, r16.xxzw
    let t411 = r8.xyz * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r17i.y = bitcast<i32>(t411.x);
    r17i.z = bitcast<i32>(t411.y);
    r17i.w = bitcast<i32>(t411.z);
    // 636: min r7.w, r7.w, l(1.00000000e+00)
    let t412 = min(bitcast<f32>(r7i.w), 1.0);
    r7i.w = bitcast<i32>(t412);
    // 637: mul r8.w, r8.w, l(7.50000000e-01)
    let t413 = bitcast<f32>(r8i.w) * 0.75;
    r8i.w = bitcast<i32>(t413);
    // 638: max r7.w, r7.w, r8.w
    let t414 = max(bitcast<f32>(r7i.w), bitcast<f32>(r8i.w));
    r7i.w = bitcast<i32>(t414);
    // 639: mad r6.xyz, -r8.xyzx, r16.xzwx, r6.xyzx
    let t415 = (-r8.xyz) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t415.x;
    r6.y = t415.y;
    r6i.z = bitcast<i32>(t415.z);
    // 640: mad r6.xyz, r7.w, r6.xyzx, r17.yzwy
    let t416 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r6.x = t416.x;
    r6.y = t416.y;
    r6i.z = bitcast<i32>(t416.z);
    // 641: mul_sat r0.z, r0.z, l(2.40000000e+01)
    let t417 = saturate(bitcast<f32>(r0i.z) * 24.0);
    r0i.z = bitcast<i32>(t417);
    // 642: add r0.z, -r0.z, l(1.00000000e+00)
    let t418 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t418);
    // 643: add_sat r6.xyz, r0.z, r6.xyzx
    let t419 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)));
    r6.x = t419.x;
    r6.y = t419.y;
    r6i.z = bitcast<i32>(t419.z);
    // 644: mad r6.xyz, -r8.xyzx, r16.xzwx, r6.xyzx
    let t420 = (-r8.xyz) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t420.x;
    r6.y = t420.y;
    r6i.z = bitcast<i32>(t420.z);
    // 645: mad r6.xyz, r1.w, r6.xyzx, r17.yzwy
    let t421 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r6.x = t421.x;
    r6.y = t421.y;
    r6i.z = bitcast<i32>(t421.z);
    // 646: dp3 r0.z, r2.xyzx, r15.xyzx
    let t422 = dot(r2.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r0i.z = bitcast<i32>(t422);
    // 647: mad r0.z, r0.z, l(-3.00000012e-01), l(8.99999976e-01)
    let t423 = bitcast<f32>(r0i.z) * -0.3 + 0.9;
    r0i.z = bitcast<i32>(t423);
    // 648: mul r7.w, r4.w, l(4.00000000e+00)
    let t424 = r4.w * 4.0;
    r7i.w = bitcast<i32>(t424);
    // 649: mad r0.z, -r4.w, l(5.00000000e-01), r0.z
    let t425 = (-r4.w) * 0.5 + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t425);
    // 650: add r0.z, r0.z, l(-1.00000000e+00)
    let t426 = bitcast<f32>(r0i.z) + -1.0;
    r0i.z = bitcast<i32>(t426);
    // 651: mad_sat r0.z, r4.w, r0.z, l(1.00000000e+00)
    let t427 = saturate(r4.w * bitcast<f32>(r0i.z) + 1.0);
    r0i.z = bitcast<i32>(t427);
    // 652: mul r15.xy, cb4[21].ywyy, l(8.99999976e-01, 3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t428 = m.ext[21].yw * vec2<f32>(0.9, 0.3);
    r15i.x = bitcast<i32>(t428.x);
    r15i.y = bitcast<i32>(t428.y);
    // 653: max r4.w, r15.y, cb4[23].z
    r4.w = max(bitcast<f32>(r15i.y), m.ext[23].z);
    // 654: mad r15.yzw, r6.xxyz, r0.z, -r6.xxyz
    let t429 = vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + (-vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)));
    r15i.y = bitcast<i32>(t429.x);
    r15i.z = bitcast<i32>(t429.y);
    r15i.w = bitcast<i32>(t429.z);
    // 655: mad r6.xyz, r4.w, r15.yzwy, r6.xyzx
    let t430 = r4.www * vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t430.x;
    r6.y = t430.y;
    r6i.z = bitcast<i32>(t430.z);
    // 656: add_sat r6.xyz, r6.xyzx, r13.xyzx
    let t431 = saturate(vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r13i.x), r13.y, r13.z));
    r6.x = t431.x;
    r6.y = t431.y;
    r6i.z = bitcast<i32>(t431.z);
    // 657: mad r11.xyz, r11.xyzx, r2.w, r6.xyzx
    let t432 = r11.xyz * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r11.x = t432.x;
    r11.y = t432.y;
    r11.z = t432.z;
    // 658: mad r11.xyz, r11.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t433 = r11.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r11.x = t433.x;
    r11.y = t433.y;
    r11.z = t433.z;
    // 659: add r0.z, r11.y, r11.x
    let t434 = r11.y + r11.x;
    r0i.z = bitcast<i32>(t434);
    // 660: add r0.z, r11.z, r0.z
    let t435 = r11.z + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t435);
    // 661: mad r13.xyz, r0.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t436 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r13i.x = bitcast<i32>(t436.x);
    r13.y = t436.y;
    r13.z = t436.z;
    // 662: mad r0.z, r13.x, l(8.50000024e-01), l(1.00000000e+00)
    let t437 = bitcast<f32>(r13i.x) * 0.85 + 1.0;
    r0i.z = bitcast<i32>(t437);
    // 663: dp3 r4.w, v7.xyzx, v7.xyzx
    r4.w = dot(v7.xyz, v7.xyz);
    // 664: rsq r4.w, r4.w
    r4.w = inverseSqrt(r4.w);
    // 665: mul r15.yzw, r4.w, v7.xxyz
    let t438 = r4.www * v7.xyz;
    r15i.y = bitcast<i32>(t438.x);
    r15i.z = bitcast<i32>(t438.y);
    r15i.w = bitcast<i32>(t438.z);
    // 666: dp3 r8.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t439 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r8i.w = bitcast<i32>(t439);
    // 667: mul_sat r8.w, r8.w, l(1.00000000e+01)
    let t440 = saturate(bitcast<f32>(r8i.w) * 10.0);
    r8i.w = bitcast<i32>(t440);
    // 668: mad r10.w, r8.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t441 = bitcast<f32>(r8i.w) * -2.0 + 3.0;
    r10i.w = bitcast<i32>(t441);
    // 669: mul r8.w, r8.w, r8.w
    let t442 = bitcast<f32>(r8i.w) * bitcast<f32>(r8i.w);
    r8i.w = bitcast<i32>(t442);
    // 670: mul r8.w, r8.w, r10.w
    let t443 = bitcast<f32>(r8i.w) * bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t443);
    // 671: min r8.w, r8.w, l(1.00000000e+00)
    let t444 = min(bitcast<f32>(r8i.w), 1.0);
    r8i.w = bitcast<i32>(t444);
    // 672: mad r16.xzw, cb0[6].xxyz, r0.w, -r2.xxyz
    let t445 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-r2.xyz);
    r16i.x = bitcast<i32>(t445.x);
    r16i.z = bitcast<i32>(t445.y);
    r16i.w = bitcast<i32>(t445.z);
    // 673: mad r16.xzw, r8.w, r16.xxzw, r2.xxyz
    let t446 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + r2.xyz;
    r16i.x = bitcast<i32>(t446.x);
    r16i.z = bitcast<i32>(t446.y);
    r16i.w = bitcast<i32>(t446.z);
    // 674: mad r9.xyzw, r7.w, r14.xyzw, r9.xyzw
    r9 = vec4<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec4<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) + r9.xyzw;
    // 675: mul r14.xyzw, r19.xyzw, r9.xyzw
    let t447 = vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)) * r9.xyzw;
    r14i.x = bitcast<i32>(t447.x);
    r14i.y = bitcast<i32>(t447.y);
    r14i.z = bitcast<i32>(t447.z);
    r14i.w = bitcast<i32>(t447.w);
    // 676: add r9.xy, r14.zwzz, r14.xyxx
    let t448 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r9.x = t448.x;
    r9.y = t448.y;
    // 677: mul r9.z, r19.y, r9.w
    r9.z = bitcast<f32>(r19i.y) * r9.w;
    // 678: dp3 r0.w, r9.xyzx, r9.xyzx
    let t449 = dot(r9.xyz, r9.xyz);
    r0i.w = bitcast<i32>(t449);
    // 679: rsq r0.w, r0.w
    let t450 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t450);
    // 680: mul r9.xyz, r0.w, r9.xyzx
    let t451 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r9.xyz;
    r9.x = t451.x;
    r9.y = t451.y;
    r9.z = t451.z;
    // 681: dp3 r3.x, r3.xyzx, r9.xyzx
    let t452 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), r9.xyz);
    r3i.x = bitcast<i32>(t452);
    // 682: dp3 r3.y, r4.xyzx, r9.xyzx
    let t453 = dot(r4.xyz, r9.xyz);
    r3i.y = bitcast<i32>(t453);
    // 683: dp3 r3.z, r5.xyzx, r9.xyzx
    r3.z = dot(vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)), r9.xyz);
    // 684: dp3 r0.w, r3.xyzx, r3.xyzx
    let t454 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z));
    r0i.w = bitcast<i32>(t454);
    // 685: rsq r0.w, r0.w
    let t455 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t455);
    // 686: mul r9.xyz, r0.w, r3.xyzx
    let t456 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z);
    r9.x = t456.x;
    r9.y = t456.y;
    r9.z = t456.z;
    // 687: dp3 r0.w, r16.xzwx, r9.xyzx
    let t457 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), r9.xyz);
    r0i.w = bitcast<i32>(t457);
    // 688: mov_sat r3.x, r0.w
    let t458 = saturate(bitcast<f32>(r0i.w));
    r3i.x = bitcast<i32>(t458);
    // 689: mad r3.yz, v5.xxyx, cb4[14].xxyx, cb4[14].zzwz
    let t459 = v5.xy * m.ext[14].xy + m.ext[14].zw;
    r3i.y = bitcast<i32>(t459.x);
    r3.z = t459.y;
    // 690: sample_indexable(texture2d) r3.yz, r3.yzyy, t0.zxyw, s2
    let t460 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r3i.y), r3.z), vec4<f32>(0.0)).xy;
    r3i.y = bitcast<i32>(t460.x);
    r3.z = t460.y;
    // 691: add r3.yz, -r3.zzyz, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t461 = (-vec2<f32>(r3.z, bitcast<f32>(r3i.y))) + vec2<f32>(1.0, 1.0);
    r3i.y = bitcast<i32>(t461.x);
    r3.z = t461.y;
    // 692: mad r4.xy, v5.xyxx, cb4[3].xyxx, cb4[3].zwzz
    let t462 = v5.xy * m.ext[3].xy + m.ext[3].zw;
    r4.x = t462.x;
    r4.y = t462.y;
    // 693: sample_indexable(texture2d) r4.x, r4.xyxx, t10.yxzw, s12
    r4.x = ac_sample(line_tex, 3u, r4.xy, vec4<f32>(0.0)).y;
    // 694: max r4.y, cb4[22].x, l(1.00000005e-03)
    r4.y = max(m.ext[22].x, 0.001);
    // 695: min r4.y, r4.y, l(1.00000000e+00)
    r4.y = min(r4.y, 1.0);
    // 696: mad_sat r1.z, r3.y, l(2.00000003e-01), r1.z
    r1.z = saturate(bitcast<f32>(r3i.y) * 0.2 + r1.z);
    // 697: max r1.z, r4.x, r1.z
    r1.z = max(r4.x, r1.z);
    // 698: max r1.z, r1.z, r16.y
    r1.z = max(r1.z, bitcast<f32>(r16i.y));
    // 699: mul r3.y, r4.y, r1.z
    let t463 = r4.y * r1.z;
    r3i.y = bitcast<i32>(t463);
    // 700: mul r4.xz, r3.y, cb4[2].zzwz
    let t464 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * m.ext[2].zw;
    r4.x = t464.x;
    r4.z = t464.y;
    // 701: mov_sat r4.xz, r4.xxzx
    let t465 = saturate(r4.xz);
    r4.x = t465.x;
    r4.z = t465.y;
    // 702: add r4.x, -r4.x, l(1.00000000e+00)
    r4.x = (-r4.x) + 1.0;
    // 703: mul r3.x, r3.x, r4.x
    let t466 = bitcast<f32>(r3i.x) * r4.x;
    r3i.x = bitcast<i32>(t466);
    // 704: mul r3.x, r3.x, l(9.52381015e-01)
    let t467 = bitcast<f32>(r3i.x) * 0.952381;
    r3i.x = bitcast<i32>(t467);
    // 705: sample_indexable(texture2d) r3.x, r3.x, t11.yxzw, s11
    let t468 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)), 0.0).y;
    r3i.x = bitcast<i32>(t468);
    // 706: div r1.xy, r1.xyxx, v1.w
    let t469 = r1.xy / v1.ww;
    r1.x = t469.x;
    r1.y = t469.y;
    // 707: min r5.x, cb0[11].x, cb2[11].y
    let t470 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r5i.x = bitcast<i32>(t470);
    // 708: ftoi r5.x, r5.x
    r5i.x = i32(bitcast<f32>(r5i.x));
    // 709: add r14.xyz, v2.xyzx, -cb0[20].xyzx
    let t471 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r14i.x = bitcast<i32>(t471.x);
    r14i.y = bitcast<i32>(t471.y);
    r14i.z = bitcast<i32>(t471.z);
    // 710: dp3 r5.y, r14.xyzx, r14.xyzx
    r5.y = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    // 711: mad_sat r5.y, r5.y, cb3[31].x, cb3[31].y
    r5.y = saturate(r5.y * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    // 712: mov r14.xyz, l(0, 0, 0, 0)
    let t472 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t472.x;
    r14i.y = t472.y;
    r14i.z = t472.z;
    // 713: mov r5.z, l(0)
    r5i.z = 0i;
    // 714: loop
    var guard11 = 0i;
    loop {
        guard11 += 1i;
        if (guard11 > 16i) { break; }
        // 715: uge r7.w, r5.z, r5.x
        r7i.w = select(i32(0i), i32(-1i), bitcast<u32>(r5i.z) >= bitcast<u32>(r5i.x));
        // 716: breakp_nz r7.w
        if (r7i.w != 0i) { break; }
        // 717: ushr r7.w, r5.z, l(2)
        r7i.w = bitcast<i32>(bitcast<u32>(r5i.z) >> (bitcast<u32>(2i) & u32(31u)));
        // 718: and r8.w, r5.z, l(3)
        r8i.w = r5i.z & 3i;
        // 719: dp4 r7.w, cb2[r7.w + 12].xyzw, icb[r8.w + 0].xyzw
        let t473 = dot(ac_per_draw(r7i.w + 12).xyzw, ac_skin_body_icb[r8i.w + 0].xyzw);
        r7i.w = bitcast<i32>(t473);
        // 720: ftoi r7.w, r7.w
        r7i.w = i32(bitcast<f32>(r7i.w));
        // 721: mad r16.xyz, -v2.xyzx, cb1[r7.w + 0].w, cb1[r7.w + 0].xyzx
        let t474 = (-v2.xyz) * ac_add_light(i, r7i.w, 0).www + ac_add_light(i, r7i.w, 0).xyz;
        r16i.x = bitcast<i32>(t474.x);
        r16i.y = bitcast<i32>(t474.y);
        r16i.z = bitcast<i32>(t474.z);
        // 722: dp3 r8.w, r16.xyzx, r16.xyzx
        let t475 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r8i.w = bitcast<i32>(t475);
        // 723: max r8.w, r8.w, l(6.10351563e-05)
        let t476 = max(bitcast<f32>(r8i.w), 6.1035156e-5);
        r8i.w = bitcast<i32>(t476);
        // 724: rsq r10.w, r8.w
        let t477 = inverseSqrt(bitcast<f32>(r8i.w));
        r10i.w = bitcast<i32>(t477);
        // 725: mul r16.xyz, r10.w, r16.xyzx
        let t478 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
        r16i.x = bitcast<i32>(t478.x);
        r16i.y = bitcast<i32>(t478.y);
        r16i.z = bitcast<i32>(t478.z);
        // 726: rcp r10.w, r8.w
        let t479 = 1.0 / bitcast<f32>(r8i.w);
        r10i.w = bitcast<i32>(t479);
        // 727: mul r8.w, r8.w, cb1[r7.w + 512].x
        let t480 = bitcast<f32>(r8i.w) * ac_add_light(i, r7i.w, 512).x;
        r8i.w = bitcast<i32>(t480);
        // 728: mad r8.w, -r8.w, r8.w, l(1.00000000e+00)
        let t481 = (-bitcast<f32>(r8i.w)) * bitcast<f32>(r8i.w) + 1.0;
        r8i.w = bitcast<i32>(t481);
        // 729: max r8.w, r8.w, l(0.00000000e+00)
        let t482 = max(bitcast<f32>(r8i.w), 0.0);
        r8i.w = bitcast<i32>(t482);
        // 730: mul r8.w, r8.w, r8.w
        let t483 = bitcast<f32>(r8i.w) * bitcast<f32>(r8i.w);
        r8i.w = bitcast<i32>(t483);
        // 731: mul r8.w, r8.w, r10.w
        let t484 = bitcast<f32>(r8i.w) * bitcast<f32>(r10i.w);
        r8i.w = bitcast<i32>(t484);
        // 732: dp3 r10.w, cb1[r7.w + 768].xyzx, r16.xyzx
        let t485 = dot(ac_add_light(i, r7i.w, 768).xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r10i.w = bitcast<i32>(t485);
        // 733: mad_sat r10.w, r10.w, cb1[r7.w + 512].z, cb1[r7.w + 512].w
        let t486 = saturate(bitcast<f32>(r10i.w) * ac_add_light(i, r7i.w, 512).z + ac_add_light(i, r7i.w, 512).w);
        r10i.w = bitcast<i32>(t486);
        // 734: mul r10.w, r10.w, r10.w
        let t487 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t487);
        // 735: mul r8.w, r8.w, r10.w
        let t488 = bitcast<f32>(r8i.w) * bitcast<f32>(r10i.w);
        r8i.w = bitcast<i32>(t488);
        // 736: ftoi r10.w, cb3[r7.w + 33].w
        r10i.w = i32(ac_add_shadow(r7i.w, 33).w);
        // 737: ige r11.w, r10.w, l(0)
        r11i.w = select(i32(0i), i32(-1i), r10i.w >= 0i);
        // 738: if_nz r11.w
        if (r11i.w != 0i) {
            // 739: ne r11.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r7.w + 33].z
            r11i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r7i.w, 33).z);
            // 740: if_nz r11.w
            if (r11i.w != 0i) {
                // 741: ge r17.yzw, |r16.zzzy|, |r16.xxyx|
                let t489 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) >= abs(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))));
                r17i.y = t489.x;
                r17i.z = t489.y;
                r17i.w = t489.z;
                // 742: and r11.w, r17.z, r17.y
                r11i.w = r17i.z & r17i.y;
                // 743: lt r19.xyz, -r16.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t490 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r19i.x = t490.x;
                r19i.y = t490.y;
                r19i.z = t490.z;
                // 744: movc r13.xw, r19.xxxy, l(5.00000000e+00, 0, 0, 3.00000000e+00), l(4.00000000e+00, 0, 0, 2.00000000e+00)
                let t491 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r19i.xy != vec2<i32>(0i)));
                r13i.x = t491.x;
                r13i.w = t491.y;
                // 745: and r14.w, r19.z, l(1065353216)
                r14i.w = r19i.z & 1065353216i;
                // 746: movc r13.w, r17.w, r13.w, r14.w
                r13i.w = select(r14i.w, r13i.w, (r17i.w != i32(0i)));
                // 747: movc r11.w, r11.w, r13.x, r13.w
                r11i.w = select(r13i.w, r13i.x, (r11i.w != i32(0i)));
                // 748: round_z r13.x, cb3[r7.w + 33].w
                let t492 = trunc(ac_add_shadow(r7i.w, 33).w);
                r13i.x = bitcast<i32>(t492);
                // 749: add r11.w, r11.w, r13.x
                let t493 = bitcast<f32>(r11i.w) + bitcast<f32>(r13i.x);
                r11i.w = bitcast<i32>(t493);
                // 750: ftoi r10.w, r11.w
                r10i.w = i32(bitcast<f32>(r11i.w));
                // 751: endif
            }
            // 752: ishl r10.w, r10.w, l(2)
            r10i.w = r10i.w << (bitcast<u32>(2i) & u32(31u));
            // 753: mul r19.xyzw, v2.y, cb3[r10.w + 290].xyzw
            let t494 = v2.yyyy * ac_add_shadow(r10i.w, 290).xyzw;
            r19i.x = bitcast<i32>(t494.x);
            r19i.y = bitcast<i32>(t494.y);
            r19i.z = bitcast<i32>(t494.z);
            r19i.w = bitcast<i32>(t494.w);
            // 754: mad r19.xyzw, cb3[r10.w + 289].xyzw, v2.x, r19.xyzw
            let t495 = ac_add_shadow(r10i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w));
            r19i.x = bitcast<i32>(t495.x);
            r19i.y = bitcast<i32>(t495.y);
            r19i.z = bitcast<i32>(t495.z);
            r19i.w = bitcast<i32>(t495.w);
            // 755: mad r19.xyzw, cb3[r10.w + 291].xyzw, v2.z, r19.xyzw
            let t496 = ac_add_shadow(r10i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w));
            r19i.x = bitcast<i32>(t496.x);
            r19i.y = bitcast<i32>(t496.y);
            r19i.z = bitcast<i32>(t496.z);
            r19i.w = bitcast<i32>(t496.w);
            // 756: add r19.xyzw, r19.xyzw, cb3[r10.w + 292].xyzw
            let t497 = vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)) + ac_add_shadow(r10i.w, 292).xyzw;
            r19i.x = bitcast<i32>(t497.x);
            r19i.y = bitcast<i32>(t497.y);
            r19i.z = bitcast<i32>(t497.z);
            r19i.w = bitcast<i32>(t497.w);
            // 757: div r17.yzw, r19.xxyz, r19.w
            let t498 = vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) / vec3<f32>(bitcast<f32>(r19i.w), bitcast<f32>(r19i.w), bitcast<f32>(r19i.w));
            r17i.y = bitcast<i32>(t498.x);
            r17i.z = bitcast<i32>(t498.y);
            r17i.w = bitcast<i32>(t498.z);
            // 758: sample_c_lz_indexable(texture2d) r10.w, r17.yzyy, t15.x, s0, r17.w
            let t499 = 1.0;
            r10i.w = bitcast<i32>(t499);
            // 759: add r11.w, l(1.00000000e+00), -cb3[r7.w + 33].x
            let t500 = 1.0 + (-ac_add_shadow(r7i.w, 33).x);
            r11i.w = bitcast<i32>(t500);
            // 760: mad r10.w, r10.w, cb3[r7.w + 33].x, r11.w
            let t501 = bitcast<f32>(r10i.w) * ac_add_shadow(r7i.w, 33).x + bitcast<f32>(r11i.w);
            r10i.w = bitcast<i32>(t501);
            // 761: ge r11.w, l(0.00000000e+00), r17.w
            r11i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r17i.w));
            // 762: ge r13.x, r17.w, l(1.00000000e+00)
            r13i.x = select(i32(0i), i32(-1i), bitcast<f32>(r17i.w) >= 1.0);
            // 763: or r11.w, r11.w, r13.x
            r11i.w = r11i.w | r13i.x;
            // 764: movc r10.w, r11.w, l(1.00000000e+00), r10.w
            r10i.w = select(r10i.w, bitcast<i32>(1.0), (r11i.w != i32(0i)));
            // 765: else
        } else {
            // 766: mov r10.w, l(1.00000000e+00)
            r10i.w = bitcast<i32>(1.0);
            // 767: endif
        }
        // 768: add r11.w, -r10.w, l(1.00000000e+00)
        let t502 = (-bitcast<f32>(r10i.w)) + 1.0;
        r11i.w = bitcast<i32>(t502);
        // 769: mad r10.w, r5.y, r11.w, r10.w
        let t503 = r5.y * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t503);
        // 770: and r11.w, cb2[10].x, cb1[r7.w + 1280].x
        r11i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r7i.w, 1280).x);
        // 771: mul r8.w, r8.w, r10.w
        let t504 = bitcast<f32>(r8i.w) * bitcast<f32>(r10i.w);
        r8i.w = bitcast<i32>(t504);
        // 772: mul r17.yzw, r8.w, cb1[r7.w + 256].xxyz
        let t505 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * ac_add_light(i, r7i.w, 256).xyz;
        r17i.y = bitcast<i32>(t505.x);
        r17i.z = bitcast<i32>(t505.y);
        r17i.w = bitcast<i32>(t505.z);
        // 773: dp3_sat r7.w, r9.xyzx, r16.xyzx
        let t506 = saturate(dot(r9.xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))));
        r7i.w = bitcast<i32>(t506);
        // 774: mad r16.xyz, r17.yzwy, r7.w, r14.xyzx
        let t507 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r16i.x = bitcast<i32>(t507.x);
        r16i.y = bitcast<i32>(t507.y);
        r16i.z = bitcast<i32>(t507.z);
        // 775: movc r14.xyz, r11.w, r16.xyzx, r14.xyzx
        let t508 = select(r14i.xyz, r16i.xyz, (r11i.www != vec3<i32>(0i)));
        r14i.x = t508.x;
        r14i.y = t508.y;
        r14i.z = t508.z;
        // 776: iadd r5.z, r5.z, l(1)
        r5i.z = r5i.z + 1i;
        // 777: endloop
    }
    // 778: mov r16.xyz, l(0, 0, 0, 0)
    let t509 = vec3<i32>(0i, 0i, 0i);
    r16i.x = t509.x;
    r16i.y = t509.y;
    r16i.z = t509.z;
    // 779: mov r5.z, l(0)
    r5i.z = 0i;
    // 780: loop
    var guard12 = 0i;
    loop {
        guard12 += 1i;
        if (guard12 > 16i) { break; }
        // 781: uge r7.w, r5.z, r5.x
        r7i.w = select(i32(0i), i32(-1i), bitcast<u32>(r5i.z) >= bitcast<u32>(r5i.x));
        // 782: breakp_nz r7.w
        if (r7i.w != 0i) { break; }
        // 783: ushr r7.w, r5.z, l(2)
        r7i.w = bitcast<i32>(bitcast<u32>(r5i.z) >> (bitcast<u32>(2i) & u32(31u)));
        // 784: and r8.w, r5.z, l(3)
        r8i.w = r5i.z & 3i;
        // 785: dp4 r7.w, cb2[r7.w + 12].xyzw, icb[r8.w + 0].xyzw
        let t510 = dot(ac_per_draw(r7i.w + 12).xyzw, ac_skin_body_icb[r8i.w + 0].xyzw);
        r7i.w = bitcast<i32>(t510);
        // 786: ftoi r7.w, r7.w
        r7i.w = i32(bitcast<f32>(r7i.w));
        // 787: mad r17.yzw, -v2.xxyz, cb1[r7.w + 0].w, cb1[r7.w + 0].xxyz
        let t511 = (-v2.xyz) * ac_add_light(i, r7i.w, 0).www + ac_add_light(i, r7i.w, 0).xyz;
        r17i.y = bitcast<i32>(t511.x);
        r17i.z = bitcast<i32>(t511.y);
        r17i.w = bitcast<i32>(t511.z);
        // 788: dp3 r8.w, r17.yzwy, r17.yzwy
        let t512 = dot(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
        r8i.w = bitcast<i32>(t512);
        // 789: max r8.w, r8.w, l(6.10351563e-05)
        let t513 = max(bitcast<f32>(r8i.w), 6.1035156e-5);
        r8i.w = bitcast<i32>(t513);
        // 790: rsq r10.w, r8.w
        let t514 = inverseSqrt(bitcast<f32>(r8i.w));
        r10i.w = bitcast<i32>(t514);
        // 791: mul r17.yzw, r10.w, r17.yyzw
        let t515 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
        r17i.y = bitcast<i32>(t515.x);
        r17i.z = bitcast<i32>(t515.y);
        r17i.w = bitcast<i32>(t515.z);
        // 792: rcp r10.w, r8.w
        let t516 = 1.0 / bitcast<f32>(r8i.w);
        r10i.w = bitcast<i32>(t516);
        // 793: mul r8.w, r8.w, cb1[r7.w + 512].x
        let t517 = bitcast<f32>(r8i.w) * ac_add_light(i, r7i.w, 512).x;
        r8i.w = bitcast<i32>(t517);
        // 794: mad r8.w, -r8.w, r8.w, l(1.00000000e+00)
        let t518 = (-bitcast<f32>(r8i.w)) * bitcast<f32>(r8i.w) + 1.0;
        r8i.w = bitcast<i32>(t518);
        // 795: max r8.w, r8.w, l(0.00000000e+00)
        let t519 = max(bitcast<f32>(r8i.w), 0.0);
        r8i.w = bitcast<i32>(t519);
        // 796: mul r8.w, r8.w, r8.w
        let t520 = bitcast<f32>(r8i.w) * bitcast<f32>(r8i.w);
        r8i.w = bitcast<i32>(t520);
        // 797: mul r8.w, r8.w, r10.w
        let t521 = bitcast<f32>(r8i.w) * bitcast<f32>(r10i.w);
        r8i.w = bitcast<i32>(t521);
        // 798: dp3 r10.w, cb1[r7.w + 768].xyzx, r17.yzwy
        let t522 = dot(ac_add_light(i, r7i.w, 768).xyz, vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
        r10i.w = bitcast<i32>(t522);
        // 799: mad_sat r10.w, r10.w, cb1[r7.w + 512].z, cb1[r7.w + 512].w
        let t523 = saturate(bitcast<f32>(r10i.w) * ac_add_light(i, r7i.w, 512).z + ac_add_light(i, r7i.w, 512).w);
        r10i.w = bitcast<i32>(t523);
        // 800: mul r10.w, r10.w, r10.w
        let t524 = bitcast<f32>(r10i.w) * bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t524);
        // 801: mul r8.w, r8.w, r10.w
        let t525 = bitcast<f32>(r8i.w) * bitcast<f32>(r10i.w);
        r8i.w = bitcast<i32>(t525);
        // 802: ftoi r10.w, cb3[r7.w + 33].w
        r10i.w = i32(ac_add_shadow(r7i.w, 33).w);
        // 803: ige r11.w, r10.w, l(0)
        r11i.w = select(i32(0i), i32(-1i), r10i.w >= 0i);
        // 804: if_nz r11.w
        if (r11i.w != 0i) {
            // 805: ne r11.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r7.w + 33].z
            r11i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r7i.w, 33).z);
            // 806: if_nz r11.w
            if (r11i.w != 0i) {
                // 807: ge r19.xyz, |r17.wwzw|, |r17.yzyy|
                let t526 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.z))) >= abs(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))));
                r19i.x = t526.x;
                r19i.y = t526.y;
                r19i.z = t526.z;
                // 808: and r11.w, r19.y, r19.x
                r11i.w = r19i.y & r19i.x;
                // 809: lt r19.xyw, -r17.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t527 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r19i.x = t527.x;
                r19i.y = t527.y;
                r19i.w = t527.z;
                // 810: movc r13.xw, r19.xxxy, l(5.00000000e+00, 0, 0, 3.00000000e+00), l(4.00000000e+00, 0, 0, 2.00000000e+00)
                let t528 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r19i.xy != vec2<i32>(0i)));
                r13i.x = t528.x;
                r13i.w = t528.y;
                // 811: and r14.w, r19.w, l(1065353216)
                r14i.w = r19i.w & 1065353216i;
                // 812: movc r13.w, r19.z, r13.w, r14.w
                r13i.w = select(r14i.w, r13i.w, (r19i.z != i32(0i)));
                // 813: movc r11.w, r11.w, r13.x, r13.w
                r11i.w = select(r13i.w, r13i.x, (r11i.w != i32(0i)));
                // 814: round_z r13.x, cb3[r7.w + 33].w
                let t529 = trunc(ac_add_shadow(r7i.w, 33).w);
                r13i.x = bitcast<i32>(t529);
                // 815: add r11.w, r11.w, r13.x
                let t530 = bitcast<f32>(r11i.w) + bitcast<f32>(r13i.x);
                r11i.w = bitcast<i32>(t530);
                // 816: ftoi r10.w, r11.w
                r10i.w = i32(bitcast<f32>(r11i.w));
                // 817: endif
            }
            // 818: ishl r10.w, r10.w, l(2)
            r10i.w = r10i.w << (bitcast<u32>(2i) & u32(31u));
            // 819: mul r19.xyzw, v2.y, cb3[r10.w + 290].xyzw
            let t531 = v2.yyyy * ac_add_shadow(r10i.w, 290).xyzw;
            r19i.x = bitcast<i32>(t531.x);
            r19i.y = bitcast<i32>(t531.y);
            r19i.z = bitcast<i32>(t531.z);
            r19i.w = bitcast<i32>(t531.w);
            // 820: mad r19.xyzw, cb3[r10.w + 289].xyzw, v2.x, r19.xyzw
            let t532 = ac_add_shadow(r10i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w));
            r19i.x = bitcast<i32>(t532.x);
            r19i.y = bitcast<i32>(t532.y);
            r19i.z = bitcast<i32>(t532.z);
            r19i.w = bitcast<i32>(t532.w);
            // 821: mad r19.xyzw, cb3[r10.w + 291].xyzw, v2.z, r19.xyzw
            let t533 = ac_add_shadow(r10i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w));
            r19i.x = bitcast<i32>(t533.x);
            r19i.y = bitcast<i32>(t533.y);
            r19i.z = bitcast<i32>(t533.z);
            r19i.w = bitcast<i32>(t533.w);
            // 822: add r19.xyzw, r19.xyzw, cb3[r10.w + 292].xyzw
            let t534 = vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)) + ac_add_shadow(r10i.w, 292).xyzw;
            r19i.x = bitcast<i32>(t534.x);
            r19i.y = bitcast<i32>(t534.y);
            r19i.z = bitcast<i32>(t534.z);
            r19i.w = bitcast<i32>(t534.w);
            // 823: div r19.xyz, r19.xyzx, r19.w
            let t535 = vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) / vec3<f32>(bitcast<f32>(r19i.w), bitcast<f32>(r19i.w), bitcast<f32>(r19i.w));
            r19i.x = bitcast<i32>(t535.x);
            r19i.y = bitcast<i32>(t535.y);
            r19i.z = bitcast<i32>(t535.z);
            // 824: sample_c_lz_indexable(texture2d) r10.w, r19.xyxx, t15.x, s0, r19.z
            let t536 = 1.0;
            r10i.w = bitcast<i32>(t536);
            // 825: add r11.w, l(1.00000000e+00), -cb3[r7.w + 33].x
            let t537 = 1.0 + (-ac_add_shadow(r7i.w, 33).x);
            r11i.w = bitcast<i32>(t537);
            // 826: mad r10.w, r10.w, cb3[r7.w + 33].x, r11.w
            let t538 = bitcast<f32>(r10i.w) * ac_add_shadow(r7i.w, 33).x + bitcast<f32>(r11i.w);
            r10i.w = bitcast<i32>(t538);
            // 827: ge r11.w, l(0.00000000e+00), r19.z
            r11i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r19i.z));
            // 828: ge r13.x, r19.z, l(1.00000000e+00)
            r13i.x = select(i32(0i), i32(-1i), bitcast<f32>(r19i.z) >= 1.0);
            // 829: or r11.w, r11.w, r13.x
            r11i.w = r11i.w | r13i.x;
            // 830: movc r10.w, r11.w, l(1.00000000e+00), r10.w
            r10i.w = select(r10i.w, bitcast<i32>(1.0), (r11i.w != i32(0i)));
            // 831: else
        } else {
            // 832: mov r10.w, l(1.00000000e+00)
            r10i.w = bitcast<i32>(1.0);
            // 833: endif
        }
        // 834: add r11.w, -r10.w, l(1.00000000e+00)
        let t539 = (-bitcast<f32>(r10i.w)) + 1.0;
        r11i.w = bitcast<i32>(t539);
        // 835: mad r10.w, r5.y, r11.w, r10.w
        let t540 = r5.y * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w);
        r10i.w = bitcast<i32>(t540);
        // 836: and r11.w, cb2[10].x, cb1[r7.w + 1280].x
        r11i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r7i.w, 1280).x);
        // 837: mul r8.w, r8.w, r10.w
        let t541 = bitcast<f32>(r8i.w) * bitcast<f32>(r10i.w);
        r8i.w = bitcast<i32>(t541);
        // 838: mul r19.xyz, r8.w, cb1[r7.w + 256].xyzx
        let t542 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * ac_add_light(i, r7i.w, 256).xyz;
        r19i.x = bitcast<i32>(t542.x);
        r19i.y = bitcast<i32>(t542.y);
        r19i.z = bitcast<i32>(t542.z);
        // 839: dp3 r7.w, r17.yzwy, r9.xyzx
        let t543 = dot(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), r9.xyz);
        r7i.w = bitcast<i32>(t543);
        // 840: mad r7.w, r7.w, l(5.00000000e-01), l(5.00000000e-01)
        let t544 = bitcast<f32>(r7i.w) * 0.5 + 0.5;
        r7i.w = bitcast<i32>(t544);
        // 841: mad r17.yzw, r7.w, r19.xxyz, r16.xxyz
        let t545 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
        r17i.y = bitcast<i32>(t545.x);
        r17i.z = bitcast<i32>(t545.y);
        r17i.w = bitcast<i32>(t545.z);
        // 842: movc r16.xyz, r11.w, r17.yzwy, r16.xyzx
        let t546 = select(r16i.xyz, r17i.yzw, (r11i.www != vec3<i32>(0i)));
        r16i.x = t546.x;
        r16i.y = t546.y;
        r16i.z = t546.z;
        // 843: iadd r5.z, r5.z, l(1)
        r5i.z = r5i.z + 1i;
        // 844: endloop
    }
    // 845: add r5.xyz, -r14.xyzx, r16.xyzx
    let t547 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r5i.x = bitcast<i32>(t547.x);
    r5.y = t547.y;
    r5i.z = bitcast<i32>(t547.z);
    // 846: mad r5.xyz, r5.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t548 = vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r5i.x = bitcast<i32>(t548.x);
    r5.y = t548.y;
    r5i.z = bitcast<i32>(t548.z);
    // 847: log r14.xyz, r5.xyzx
    let t549 = log2(vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)));
    r14i.x = bitcast<i32>(t549.x);
    r14i.y = bitcast<i32>(t549.y);
    r14i.z = bitcast<i32>(t549.z);
    // 848: mul r14.xyz, r14.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t550 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r14i.x = bitcast<i32>(t550.x);
    r14i.y = bitcast<i32>(t550.y);
    r14i.z = bitcast<i32>(t550.z);
    // 849: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t551 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r14i.x = bitcast<i32>(t551.x);
    r14i.y = bitcast<i32>(t551.y);
    r14i.z = bitcast<i32>(t551.z);
    // 850: min r14.xyz, r14.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t552 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r14i.x = bitcast<i32>(t552.x);
    r14i.y = bitcast<i32>(t552.y);
    r14i.z = bitcast<i32>(t552.z);
    // 851: mov_sat r5.xyz, r5.xyzx
    let t553 = saturate(vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)));
    r5i.x = bitcast<i32>(t553.x);
    r5.y = t553.y;
    r5i.z = bitcast<i32>(t553.z);
    // 852: add r5.xyz, r14.xyzx, r5.xyzx
    let t554 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t554.x);
    r5.y = t554.y;
    r5i.z = bitcast<i32>(t554.z);
    // 853: dp3 r7.w, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t555 = dot(vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r7i.w = bitcast<i32>(t555);
    // 854: add r8.w, -r3.x, l(1.00000000e+00)
    let t556 = (-bitcast<f32>(r3i.x)) + 1.0;
    r8i.w = bitcast<i32>(t556);
    // 855: mad_sat r8.w, r5.w, r8.w, r7.w
    let t557 = saturate(r5.w * bitcast<f32>(r8i.w) + bitcast<f32>(r7i.w));
    r8i.w = bitcast<i32>(t557);
    // 856: add r13.xw, r8.w, l(-6.99999988e-01, 0.00000000e+00, 0.00000000e+00, -3.00000012e-01)
    let t558 = vec2<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + vec2<f32>(-0.7, -0.3);
    r13i.x = bitcast<i32>(t558.x);
    r13i.w = bitcast<i32>(t558.y);
    // 857: mul_sat r13.xw, r13.xxxw, l(-2.50000024e+00, 0.00000000e+00, 0.00000000e+00, 2.50000024e+00)
    let t559 = saturate(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.w)) * vec2<f32>(-2.5000002, 2.5000002));
    r13i.x = bitcast<i32>(t559.x);
    r13i.w = bitcast<i32>(t559.y);
    // 858: mad r14.xy, r13.xwxx, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t560 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.w)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14i.x = bitcast<i32>(t560.x);
    r14i.y = bitcast<i32>(t560.y);
    // 859: mul r13.xw, r13.xxxw, r13.xxxw
    let t561 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.w)) * vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t561.x);
    r13i.w = bitcast<i32>(t561.y);
    // 860: mul r13.xw, r13.xxxw, r14.xxxy
    let t562 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.w)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r13i.x = bitcast<i32>(t562.x);
    r13i.w = bitcast<i32>(t562.y);
    // 861: min r13.xw, r13.xxxw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t563 = min(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.w)), vec2<f32>(1.0, 1.0));
    r13i.x = bitcast<i32>(t563.x);
    r13i.w = bitcast<i32>(t563.y);
    // 862: max r10.w, r3.x, r13.x
    let t564 = max(bitcast<f32>(r3i.x), bitcast<f32>(r13i.x));
    r10i.w = bitcast<i32>(t564);
    // 863: mad r14.xyz, r12.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t565 = r12.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r14i.x = bitcast<i32>(t565.x);
    r14i.y = bitcast<i32>(t565.y);
    r14i.z = bitcast<i32>(t565.z);
    // 864: max r14.xyz, r14.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t566 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r14i.x = bitcast<i32>(t566.x);
    r14i.y = bitcast<i32>(t566.y);
    r14i.z = bitcast<i32>(t566.z);
    // 865: min r14.xyz, r14.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t567 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r14i.x = bitcast<i32>(t567.x);
    r14i.y = bitcast<i32>(t567.y);
    r14i.z = bitcast<i32>(t567.z);
    // 866: add r14.xyz, r2.xyzx, r14.xyzx
    let t568 = r2.xyz + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t568.x);
    r14i.y = bitcast<i32>(t568.y);
    r14i.z = bitcast<i32>(t568.z);
    // 867: dp3 r11.w, r14.xyzx, r14.xyzx
    let t569 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r11i.w = bitcast<i32>(t569);
    // 868: max r11.w, r11.w, l(1.17549435e-38)
    let t570 = max(bitcast<f32>(r11i.w), 1.1754944e-38);
    r11i.w = bitcast<i32>(t570);
    // 869: rsq r11.w, r11.w
    let t571 = inverseSqrt(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t571);
    // 870: mul r14.xyz, r11.w, r14.xyzx
    let t572 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t572.x);
    r14i.y = bitcast<i32>(t572.y);
    r14i.z = bitcast<i32>(t572.z);
    // 871: dp3 r11.w, r15.yzwy, r14.xyzx
    let t573 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r11i.w = bitcast<i32>(t573);
    // 872: add r14.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t574 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r14i.x = bitcast<i32>(t574.x);
    r14i.y = bitcast<i32>(t574.y);
    r14i.z = bitcast<i32>(t574.z);
    r14i.w = bitcast<i32>(t574.w);
    // 873: dp3 r14.y, r14.yzwy, r14.yzwy
    let t575 = dot(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
    r14i.y = bitcast<i32>(t575);
    // 874: sqrt r14.y, r14.y
    let t576 = sqrt(bitcast<f32>(r14i.y));
    r14i.y = bitcast<i32>(t576);
    // 875: div_sat r14.x, r14.x, r14.y
    let t577 = saturate(bitcast<f32>(r14i.x) / bitcast<f32>(r14i.y));
    r14i.x = bitcast<i32>(t577);
    // 876: add r14.xy, r14.x, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t578 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) + vec2<f32>(-0.5000076, -0.7499962);
    r14i.x = bitcast<i32>(t578.x);
    r14i.y = bitcast<i32>(t578.y);
    // 877: mul r14.xy, r14.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t579 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r14i.x = bitcast<i32>(t579.x);
    r14i.y = bitcast<i32>(t579.y);
    // 878: mov_sat r14.x, r14.x
    let t580 = saturate(bitcast<f32>(r14i.x));
    r14i.x = bitcast<i32>(t580);
    // 879: mul r14.z, r14.x, l(5.00000000e-01)
    let t581 = bitcast<f32>(r14i.x) * 0.5;
    r14i.z = bitcast<i32>(t581);
    // 880: max r14.y, r14.y, l(0.00000000e+00)
    let t582 = max(bitcast<f32>(r14i.y), 0.0);
    r14i.y = bitcast<i32>(t582);
    // 881: mad r14.x, -r14.x, l(5.00000000e-01), l(1.00000000e+00)
    let t583 = (-bitcast<f32>(r14i.x)) * 0.5 + 1.0;
    r14i.x = bitcast<i32>(t583);
    // 882: mad r14.x, r14.y, r14.x, r14.z
    let t584 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.x) + bitcast<f32>(r14i.z);
    r14i.x = bitcast<i32>(t584);
    // 883: add r14.z, r14.x, l(5.49999997e-02)
    let t585 = bitcast<f32>(r14i.x) + 0.055;
    r14i.z = bitcast<i32>(t585);
    // 884: mul r14.yz, r14.xxzx, l(0.00000000e+00, 7.73993805e-02, 9.47867334e-01, 0.00000000e+00)
    let t586 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.z)) * vec2<f32>(0.07739938, 0.94786733);
    r14i.y = bitcast<i32>(t586.x);
    r14i.z = bitcast<i32>(t586.y);
    // 885: log r14.z, r14.z
    let t587 = log2(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t587);
    // 886: mul r14.z, r14.z, l(2.40000010e+00)
    let t588 = bitcast<f32>(r14i.z) * 2.4;
    r14i.z = bitcast<i32>(t588);
    // 887: exp r14.z, r14.z
    let t589 = exp2(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t589);
    // 888: ge r14.x, l(4.04499993e-02), r14.x
    r14i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.x));
    // 889: movc r14.x, r14.x, r14.y, r14.z
    r14i.x = select(r14i.z, r14i.y, (r14i.x != i32(0i)));
    // 890: mad r14.y, -r14.x, l(-5.00000000e-01), r11.w
    let t590 = (-bitcast<f32>(r14i.x)) * -0.5 + bitcast<f32>(r11i.w);
    r14i.y = bitcast<i32>(t590);
    // 891: mad r14.z, -r14.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t591 = (-bitcast<f32>(r14i.x)) * -0.5 + 1.0;
    r14i.z = bitcast<i32>(t591);
    // 892: div r14.y, r14.y, r14.z
    let t592 = bitcast<f32>(r14i.y) / bitcast<f32>(r14i.z);
    r14i.y = bitcast<i32>(t592);
    // 893: add r14.z, r14.y, l(2.00000003e-01)
    let t593 = bitcast<f32>(r14i.y) + 0.2;
    r14i.z = bitcast<i32>(t593);
    // 894: mul r14.yz, r14.yyzy, l(0.00000000e+00, 7.69230783e-01, 7.69230783e-01, 0.00000000e+00)
    let t594 = vec2<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec2<f32>(0.7692308, 0.7692308);
    r14i.y = bitcast<i32>(t594.x);
    r14i.z = bitcast<i32>(t594.y);
    // 895: max r16.xyz, r7.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t595 = max(r7.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r16i.x = bitcast<i32>(t595.x);
    r16i.y = bitcast<i32>(t595.y);
    r16i.z = bitcast<i32>(t595.z);
    // 896: min r16.xyz, r16.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t596 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r16i.x = bitcast<i32>(t596.x);
    r16i.y = bitcast<i32>(t596.y);
    r16i.z = bitcast<i32>(t596.z);
    // 897: dp3 r14.w, r16.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t597 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r14i.w = bitcast<i32>(t597);
    // 898: ge r16.w, r16.y, r16.z
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 899: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 900: add r17.yz, -r16.zzyz, r16.yyzy
    let t598 = (-vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) + vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r17i.y = bitcast<i32>(t598.x);
    r17i.z = bitcast<i32>(t598.y);
    // 901: mad r19.xy, r16.w, r17.yzyy, r16.zyzz
    let t599 = vec2<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y));
    r19i.x = bitcast<i32>(t599.x);
    r19i.y = bitcast<i32>(t599.y);
    // 902: ge r16.w, r16.x, r19.x
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r19i.x));
    // 903: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 904: mov r19.z, r16.x
    r19i.z = r16i.x;
    // 905: add r17.yzw, -r19.xxyz, r19.zzyx
    let t600 = (-vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z))) + vec3<f32>(bitcast<f32>(r19i.z), bitcast<f32>(r19i.y), bitcast<f32>(r19i.x));
    r17i.y = bitcast<i32>(t600.x);
    r17i.z = bitcast<i32>(t600.y);
    r17i.w = bitcast<i32>(t600.z);
    // 906: mad r17.yzw, r16.w, r17.yyzw, r19.xxyz
    let t601 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z));
    r17i.y = bitcast<i32>(t601.x);
    r17i.z = bitcast<i32>(t601.y);
    r17i.w = bitcast<i32>(t601.z);
    // 907: min r16.w, r17.z, r17.w
    let t602 = min(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r16i.w = bitcast<i32>(t602);
    // 908: add r16.w, -r16.w, r17.y
    let t603 = (-bitcast<f32>(r16i.w)) + bitcast<f32>(r17i.y);
    r16i.w = bitcast<i32>(t603);
    // 909: add r17.y, r17.y, l(1.00000001e-10)
    let t604 = bitcast<f32>(r17i.y) + 1.0e-10;
    r17i.y = bitcast<i32>(t604);
    // 910: div r16.w, r16.w, r17.y
    let t605 = bitcast<f32>(r16i.w) / bitcast<f32>(r17i.y);
    r16i.w = bitcast<i32>(t605);
    // 911: mad r14.w, r14.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t606 = bitcast<f32>(r14i.w) * -0.3 + 0.3;
    r14i.w = bitcast<i32>(t606);
    // 912: max r3.w, r3.w, l(0.00000000e+00)
    let t607 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t607);
    // 913: max r14.w, r3.w, r14.w
    let t608 = max(bitcast<f32>(r3i.w), bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t608);
    // 914: mul r16.xyz, r14.w, r16.xyzx
    let t609 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t609.x);
    r16i.y = bitcast<i32>(t609.y);
    r16i.z = bitcast<i32>(t609.z);
    // 915: mad r14.w, r16.w, l(2.50000000e-01), l(1.00000000e+00)
    let t610 = bitcast<f32>(r16i.w) * 0.25 + 1.0;
    r14i.w = bitcast<i32>(t610);
    // 916: mul r16.xyz, r14.w, r16.xyzx
    let t611 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t611.x);
    r16i.y = bitcast<i32>(t611.y);
    r16i.z = bitcast<i32>(t611.z);
    // 917: log r17.yzw, r16.xxyz
    let t612 = log2(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r17i.y = bitcast<i32>(t612.x);
    r17i.z = bitcast<i32>(t612.y);
    r17i.w = bitcast<i32>(t612.z);
    // 918: mul r19.xyz, r17.yzwy, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t613 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r19i.x = bitcast<i32>(t613.x);
    r19i.y = bitcast<i32>(t613.y);
    r19i.z = bitcast<i32>(t613.z);
    // 919: max r19.xyz, r19.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t614 = max(vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r19i.x = bitcast<i32>(t614.x);
    r19i.y = bitcast<i32>(t614.y);
    r19i.z = bitcast<i32>(t614.z);
    // 920: min r19.xyz, r19.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t615 = min(vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r19i.x = bitcast<i32>(t615.x);
    r19i.y = bitcast<i32>(t615.y);
    r19i.z = bitcast<i32>(t615.z);
    // 921: mov_sat r16.xyzw, r16.xyzw
    let t616 = saturate(vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
    r16i.x = bitcast<i32>(t616.x);
    r16i.y = bitcast<i32>(t616.y);
    r16i.z = bitcast<i32>(t616.z);
    r16i.w = bitcast<i32>(t616.w);
    // 922: add r19.xyz, r19.xyzx, r16.xyzx
    let t617 = vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r19i.x = bitcast<i32>(t617.x);
    r19i.y = bitcast<i32>(t617.y);
    r19i.z = bitcast<i32>(t617.z);
    // 923: dp3 r14.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t618 = dot(vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r14i.w = bitcast<i32>(t618);
    // 924: mad r8.w, r8.w, l(6.99999988e-01), l(3.00000012e-01)
    let t619 = bitcast<f32>(r8i.w) * 0.7 + 0.3;
    r8i.w = bitcast<i32>(t619);
    // 925: mad r14.w, r14.w, l(8.00000012e-01), l(2.00000003e-01)
    let t620 = bitcast<f32>(r14i.w) * 0.8 + 0.2;
    r14i.w = bitcast<i32>(t620);
    // 926: mul r8.w, r8.w, r14.w
    let t621 = bitcast<f32>(r8i.w) * bitcast<f32>(r14i.w);
    r8i.w = bitcast<i32>(t621);
    // 927: min r18.zw, r8.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+01)
    let t622 = min(vec2<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)), vec2<f32>(1.0, 10.0));
    r18.z = t622.x;
    r18.w = t622.y;
    // 928: sample_indexable(texture2d) r8.w, r14.z, t11.xzwy, s11
    let t623 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)), 0.0).y;
    r8i.w = bitcast<i32>(t623);
    // 929: mad_sat r8.w, r8.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t624 = saturate(bitcast<f32>(r8i.w) * 1.2 + -0.3);
    r8i.w = bitcast<i32>(t624);
    // 930: sample_indexable(texture2d) r14.y, r14.y, t11.xyzw, s11
    let t625 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)), 0.0).y;
    r14i.y = bitcast<i32>(t625);
    // 931: mov_sat r14.y, r14.y
    let t626 = saturate(bitcast<f32>(r14i.y));
    r14i.y = bitcast<i32>(t626);
    // 932: add r14.z, -r18.z, l(1.00000000e+00)
    let t627 = (-r18.z) + 1.0;
    r14i.z = bitcast<i32>(t627);
    // 933: max r14.z, r10.w, r14.z
    let t628 = max(bitcast<f32>(r10i.w), bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t628);
    // 934: add r14.y, -r8.w, r14.y
    let t629 = (-bitcast<f32>(r8i.w)) + bitcast<f32>(r14i.y);
    r14i.y = bitcast<i32>(t629);
    // 935: mad r8.w, r14.z, r14.y, r8.w
    let t630 = bitcast<f32>(r14i.z) * bitcast<f32>(r14i.y) + bitcast<f32>(r8i.w);
    r8i.w = bitcast<i32>(t630);
    // 936: mul r14.yzw, r15.yyzw, l(0.00000000e+00, 1.00000000e+00, -1.10000002e+00, 1.00000000e+00)
    let t631 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(1.0, -1.1, 1.0);
    r14i.y = bitcast<i32>(t631.x);
    r14i.z = bitcast<i32>(t631.y);
    r14i.w = bitcast<i32>(t631.z);
    // 937: dp3 r14.y, r14.yzwy, r2.xyzx
    let t632 = dot(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), r2.xyz);
    r14i.y = bitcast<i32>(t632);
    // 938: add r14.zw, r0.w, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t633 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r14i.z = bitcast<i32>(t633.x);
    r14i.w = bitcast<i32>(t633.y);
    // 939: add_sat r14.z, r14.z, r14.z
    let t634 = saturate(bitcast<f32>(r14i.z) + bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t634);
    // 940: mad r1.z, -r1.z, r4.y, l(1.00000000e+00)
    r1.z = (-r1.z) * r4.y + 1.0;
    // 941: max r1.z, r1.z, l(0.00000000e+00)
    r1.z = max(r1.z, 0.0);
    // 942: mad r4.y, v7.y, r4.w, l(1.00000000e+00)
    r4.y = v7.y * r4.w + 1.0;
    // 943: mul_sat r4.y, r4.y, l(5.00000000e-01)
    r4.y = saturate(r4.y * 0.5);
    // 944: add r4.w, -r10.w, l(1.00000000e+00)
    r4.w = (-bitcast<f32>(r10i.w)) + 1.0;
    // 945: max r4.y, r4.w, r4.y
    r4.y = max(r4.w, r4.y);
    // 946: mul r4.y, r8.w, r4.y
    r4.y = bitcast<f32>(r8i.w) * r4.y;
    // 947: add r4.w, r14.y, l(6.00000024e-01)
    r4.w = bitcast<f32>(r14i.y) + 0.6;
    // 948: mad_sat r4.w, r4.w, l(-4.16666651e+00), l(5.00000000e+00)
    r4.w = saturate(r4.w * -4.1666665 + 5.0);
    // 949: mul r4.y, r4.w, r4.y
    r4.y = r4.w * r4.y;
    // 950: mul r4.y, r14.z, r4.y
    r4.y = bitcast<f32>(r14i.z) * r4.y;
    // 951: mul r4.w, r1.z, r4.y
    r4.w = r1.z * r4.y;
    // 952: mul r0.z, r0.z, r4.w
    let t635 = bitcast<f32>(r0i.z) * r4.w;
    r0i.z = bitcast<i32>(t635);
    // 953: mul r0.z, r4.y, r0.z
    let t636 = r4.y * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t636);
    // 954: mad r20.xyzw, r18.z, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r20 = r18.zzzz * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 955: add r4.y, r18.w, l(-1.00000000e+00)
    r4.y = r18.w + -1.0;
    // 956: mul r4.y, r4.y, l(1.11111112e-01)
    r4.y = r4.y * 0.11111111;
    // 957: max r4.y, r4.y, l(0.00000000e+00)
    r4.y = max(r4.y, 0.0);
    // 958: add r15.yzw, -r20.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t637 = (-r20.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r15i.y = bitcast<i32>(t637.x);
    r15i.z = bitcast<i32>(t637.y);
    r15i.w = bitcast<i32>(t637.z);
    // 959: mad r15.yzw, r4.y, r15.yyzw, r20.xxyz
    let t638 = r4.yyy * vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + r20.xyz;
    r15i.y = bitcast<i32>(t638.x);
    r15i.z = bitcast<i32>(t638.y);
    r15i.w = bitcast<i32>(t638.z);
    // 960: add_sat r15.yzw, r13.y, r15.yyzw
    let t639 = saturate(r13.yyy + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r15i.y = bitcast<i32>(t639.x);
    r15i.z = bitcast<i32>(t639.y);
    r15i.w = bitcast<i32>(t639.z);
    // 961: mad r20.xyz, v10.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r9.xyzx
    let t640 = v10.xyz * vec3<f32>(0.25, 0.25, 0.25) + r9.xyz;
    r20.x = t640.x;
    r20.y = t640.y;
    r20.z = t640.z;
    // 962: dp3 r4.y, r20.xyzx, r20.xyzx
    r4.y = dot(r20.xyz, r20.xyz);
    // 963: max r4.y, r4.y, l(1.17549435e-38)
    r4.y = max(r4.y, 1.1754944e-38);
    // 964: rsq r4.y, r4.y
    r4.y = inverseSqrt(r4.y);
    // 965: mul r20.xyz, r4.y, r20.xyzx
    let t641 = r4.yyy * r20.xyz;
    r20.x = t641.x;
    r20.y = t641.y;
    r20.z = t641.z;
    // 966: dp3 r4.y, r12.xyzx, r20.xyzx
    r4.y = dot(r12.xyz, r20.xyz);
    // 967: add r4.y, r4.y, l(3.00000000e+00)
    r4.y = r4.y + 3.0;
    // 968: mul_sat r4.y, r4.y, l(2.50000000e-01)
    r4.y = saturate(r4.y * 0.25);
    // 969: mad r20.xyz, r19.xyzx, r4.y, -r15.yzwy
    let t642 = vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) * r4.yyy + (-vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r20.x = t642.x;
    r20.y = t642.y;
    r20.z = t642.z;
    // 970: mad r20.xyz, r18.z, r20.xyzx, r15.yzwy
    let t643 = r18.zzz * r20.xyz + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r20.x = t643.x;
    r20.y = t643.y;
    r20.z = t643.z;
    // 971: mad r4.y, r0.w, l(8.00000012e-01), r9.y
    r4.y = bitcast<f32>(r0i.w) * 0.8 + r9.y;
    // 972: mad_sat r4.y, r4.y, l(5.00000000e-01), l(3.00000012e-01)
    r4.y = saturate(r4.y * 0.5 + 0.3);
    // 973: mul r4.x, r4.x, r4.y
    r4.x = r4.x * r4.y;
    // 974: mul_sat r4.y, r3.y, cb4[21].z
    r4.y = saturate(bitcast<f32>(r3i.y) * m.ext[21].z);
    // 975: mul r3.x, r3.x, cb4[2].x
    let t644 = bitcast<f32>(r3i.x) * m.ext[2].x;
    r3i.x = bitcast<i32>(t644);
    // 976: sample_indexable(texture2d) r4.x, r4.x, t11.zxyw, s11
    r4.x = textureSampleLevel(lamp_tex, ramp_samp, r4.xx, 0.0).z;
    // 977: mul r4.x, r4.x, cb4[2].y
    r4.x = r4.x * m.ext[2].y;
    // 978: max r3.x, r3.x, r4.x
    let t645 = max(bitcast<f32>(r3i.x), r4.x);
    r3i.x = bitcast<i32>(t645);
    // 979: max r3.x, r4.z, r3.x
    let t646 = max(r4.z, bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t646);
    // 980: max r3.x, r4.y, r3.x
    let t647 = max(r4.y, bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t647);
    // 981: max r0.y, r0.y, r3.x
    let t648 = max(bitcast<f32>(r0i.y), bitcast<f32>(r3i.x));
    r0i.y = bitcast<i32>(t648);
    // 982: add r3.x, r0.y, r13.x
    let t649 = bitcast<f32>(r0i.y) + bitcast<f32>(r13i.x);
    r3i.x = bitcast<i32>(t649);
    // 983: min r3.x, r3.x, l(1.00000000e+00)
    let t650 = min(bitcast<f32>(r3i.x), 1.0);
    r3i.x = bitcast<i32>(t650);
    // 984: add r4.x, cb4[17].y, cb4[17].x
    r4.x = m.ext[17].y + m.ext[17].x;
    // 985: add r4.x, r4.x, cb4[17].z
    r4.x = r4.x + m.ext[17].z;
    // 986: mul r4.x, r4.x, l(3.33333343e-01)
    r4.x = r4.x * 0.33333334;
    // 987: mul r0.x, r0.x, r4.x
    let t651 = bitcast<f32>(r0i.x) * r4.x;
    r0i.x = bitcast<i32>(t651);
    // 988: mul r0.x, r0.x, cb4[17].w
    let t652 = bitcast<f32>(r0i.x) * m.ext[17].w;
    r0i.x = bitcast<i32>(t652);
    // 989: mul r0.x, r0.x, cb4[26].x
    let t653 = bitcast<f32>(r0i.x) * m.color3.x;
    r0i.x = bitcast<i32>(t653);
    // 990: mul r2.w, r2.w, r12.w
    let t654 = bitcast<f32>(r2i.w) * r12.w;
    r2i.w = bitcast<i32>(t654);
    // 991: mul r2.w, r6.w, r2.w
    let t655 = bitcast<f32>(r6i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t655);
    // 992: max r0.x, r0.x, r2.w
    let t656 = max(bitcast<f32>(r0i.x), bitcast<f32>(r2i.w));
    r0i.x = bitcast<i32>(t656);
    // 993: dp3 r2.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t657 = dot(r11.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t657);
    // 994: add r4.x, -r3.x, l(1.00000000e+00)
    r4.x = (-bitcast<f32>(r3i.x)) + 1.0;
    // 995: min r4.z, r0.x, r4.x
    r4.z = min(bitcast<f32>(r0i.x), r4.x);
    // 996: add r2.w, r2.w, l(-2.50000000e-01)
    let t658 = bitcast<f32>(r2i.w) + -0.25;
    r2i.w = bitcast<i32>(t658);
    // 997: add_sat r2.w, r2.w, r2.w
    let t659 = saturate(bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t659);
    // 998: mul r2.w, r2.w, r4.z
    let t660 = bitcast<f32>(r2i.w) * r4.z;
    r2i.w = bitcast<i32>(t660);
    // 999: mul r2.w, r5.w, r2.w
    let t661 = r5.w * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t661);
    // 1000: mad r2.w, r2.w, l(5.00000000e-01), l(1.00000000e+00)
    let t662 = bitcast<f32>(r2i.w) * 0.5 + 1.0;
    r2i.w = bitcast<i32>(t662);
    // 1001: mul_sat r21.xyz, r2.w, r20.xyzx
    let t663 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r20.xyz);
    r21.x = t663.x;
    r21.y = t663.y;
    r21.z = t663.z;
    // 1002: mad r22.xyz, r21.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t664 = r21.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r22.x = t664.x;
    r22.y = t664.y;
    r22.z = t664.z;
    // 1003: dp3 r2.w, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t665 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t665);
    // 1004: add r23.xyz, -r22.xyzx, r2.w
    let t666 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r23.x = t666.x;
    r23.y = t666.y;
    r23.z = t666.z;
    // 1005: mad r22.xyz, r23.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t667 = r23.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r22.xyz;
    r22.x = t667.x;
    r22.y = t667.y;
    r22.z = t667.z;
    // 1006: mad r23.xyz, r21.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t668 = r21.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r23.x = t668.x;
    r23.y = t668.y;
    r23.z = t668.z;
    // 1007: dp3 r2.w, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t669 = dot(r23.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t669);
    // 1008: add r24.xyz, -r23.xyzx, r2.w
    let t670 = (-r23.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r24.x = t670.x;
    r24.y = t670.y;
    r24.z = t670.z;
    // 1009: mad r23.xyz, r24.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r23.xyzx
    let t671 = r24.xyz * vec3<f32>(0.3, 0.3, 0.3) + r23.xyz;
    r23.x = t671.x;
    r23.y = t671.y;
    r23.z = t671.z;
    // 1010: add r23.xyz, -r22.xyzx, r23.xyzx
    let t672 = (-r22.xyz) + r23.xyz;
    r23.x = t672.x;
    r23.y = t672.y;
    r23.z = t672.z;
    // 1011: mad r22.xyz, r10.w, r23.xyzx, r22.xyzx
    let t673 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * r23.xyz + r22.xyz;
    r22.x = t673.x;
    r22.y = t673.y;
    r22.z = t673.z;
    // 1012: mad r23.xyz, r3.y, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t674 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r23.x = t674.x;
    r23.y = t674.y;
    r23.z = t674.z;
    // 1013: max r2.w, r23.x, l(0.00000000e+00)
    let t675 = max(r23.x, 0.0);
    r2i.w = bitcast<i32>(t675);
    // 1014: mad r2.w, r2.w, l(2.50000000e-01), l(7.50000000e-01)
    let t676 = bitcast<f32>(r2i.w) * 0.25 + 0.75;
    r2i.w = bitcast<i32>(t676);
    // 1015: mul r24.xyz, r2.w, r5.xyzx
    let t677 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z));
    r24.x = t677.x;
    r24.y = t677.y;
    r24.z = t677.z;
    // 1016: mov_sat r15.x, r15.x
    let t678 = saturate(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t678);
    // 1017: add r4.z, r15.x, l(5.00000000e-01)
    r4.z = bitcast<f32>(r15i.x) + 0.5;
    // 1018: min r4.z, r4.z, l(1.00000000e+00)
    r4.z = min(r4.z, 1.0);
    // 1019: add r4.w, r3.w, l(-1.00000000e+00)
    r4.w = bitcast<f32>(r3i.w) + -1.0;
    // 1020: add_sat r6.w, -r4.w, l(1.00000000e+00)
    let t679 = saturate((-r4.w) + 1.0);
    r6i.w = bitcast<i32>(t679);
    // 1021: and r8.w, v11.x, l(1065353216)
    r8i.w = select(0i, -1i, front) & 1065353216i;
    // 1022: mul r0.z, r0.z, r8.w
    let t680 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.w);
    r0i.z = bitcast<i32>(t680);
    // 1023: mad r5.xyz, r5.xyzx, r2.w, r22.xyzx
    let t681 = vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + r22.xyz;
    r5i.x = bitcast<i32>(t681.x);
    r5.y = t681.y;
    r5i.z = bitcast<i32>(t681.z);
    // 1024: mul r5.xyz, r0.z, r5.xyzx
    let t682 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t682.x);
    r5.y = t682.y;
    r5i.z = bitcast<i32>(t682.z);
    // 1025: mul r5.xyz, r4.z, r5.xyzx
    let t683 = r4.zzz * vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t683.x);
    r5.y = t683.y;
    r5i.z = bitcast<i32>(t683.z);
    // 1026: add r22.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t684 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r22.x = t684.x;
    r22.y = t684.y;
    r22.z = t684.z;
    // 1027: dp3 r0.z, r22.xyzx, r22.xyzx
    let t685 = dot(r22.xyz, r22.xyz);
    r0i.z = bitcast<i32>(t685);
    // 1028: sqrt r0.z, r0.z
    let t686 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t686);
    // 1029: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t687 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t687);
    // 1030: max r0.z, r0.z, l(0.00000000e+00)
    let t688 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t688);
    // 1031: mul r5.xyz, r0.z, r5.xyzx
    let t689 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t689.x);
    r5.y = t689.y;
    r5i.z = bitcast<i32>(t689.z);
    // 1032: max r0.z, r6.w, r13.w
    let t690 = max(bitcast<f32>(r6i.w), bitcast<f32>(r13i.w));
    r0i.z = bitcast<i32>(t690);
    // 1033: mul r5.xyz, r0.z, r5.xyzx
    let t691 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t691.x);
    r5.y = t691.y;
    r5i.z = bitcast<i32>(t691.z);
    // 1034: mul_sat r5.xyz, r5.xyzx, cb0[7].xyzx
    let t692 = saturate(vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)) * ac_light_color().xyz);
    r5i.x = bitcast<i32>(t692.x);
    r5.y = t692.y;
    r5i.z = bitcast<i32>(t692.z);
    // 1035: mul r2.w, r15.x, l(8.00000012e-01)
    let t693 = bitcast<f32>(r15i.x) * 0.8;
    r2i.w = bitcast<i32>(t693);
    // 1036: mad r14.yz, r15.x, l(0.00000000e+00, 6.70000017e-01, -6.00000024e-01, 0.00000000e+00), l(0.00000000e+00, 3.30000013e-01, 3.00000012e-01, 0.00000000e+00)
    let t694 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)) * vec2<f32>(0.67, -0.6) + vec2<f32>(0.33, 0.3);
    r14i.y = bitcast<i32>(t694.x);
    r14i.z = bitcast<i32>(t694.y);
    // 1037: dp3 r4.z, r10.xyzx, r2.xyzx
    r4.z = dot(r10.xyz, r2.xyz);
    // 1038: add r4.z, -r4.z, l(1.00000000e+00)
    r4.z = (-r4.z) + 1.0;
    // 1039: max r4.z, r4.z, l(9.99999975e-05)
    r4.z = max(r4.z, 0.0001);
    // 1040: mul r6.w, r4.z, r4.z
    let t695 = r4.z * r4.z;
    r6i.w = bitcast<i32>(t695);
    // 1041: mul r4.z, r4.z, r6.w
    r4.z = r4.z * bitcast<f32>(r6i.w);
    // 1042: mul r4.z, r4.z, l(2.50000000e-01)
    r4.z = r4.z * 0.25;
    // 1043: min r18.x, r4.z, l(1.00000000e+00)
    r18.x = min(r4.z, 1.0);
    // 1044: movc r4.z, v11.x, l(1.00000000e+00), l(2.50000000e-01)
    r4.z = select(0.25, 1.0, (select(0i, -1i, front) != i32(0i)));
    // 1045: mul r10.xy, r4.z, r18.xyxx
    let t696 = r4.zz * r18.xy;
    r10.x = t696.x;
    r10.y = t696.y;
    // 1046: mul r10.zw, r10.xxxy, r14.y
    let t697 = r10.xy * vec2<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y));
    r10.z = t697.x;
    r10i.w = bitcast<i32>(t697.y);
    // 1047: dp3 r4.z, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.z = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 1048: add r18.xyw, -r8.xyxz, r4.z
    let t698 = (-r8.xyz) + r4.zzz;
    r18.x = t698.x;
    r18.y = t698.y;
    r18.w = t698.z;
    // 1049: mad r8.xyz, r18.xywx, l(-5.00000000e+00, -5.00000000e+00, -5.00000000e+00, 0.00000000e+00), r8.xyzx
    let t699 = r18.xyw * vec3<f32>(-5.0, -5.0, -5.0) + r8.xyz;
    r8.x = t699.x;
    r8.y = t699.y;
    r8.z = t699.z;
    // 1050: mad r4.z, r4.z, l(-7.50000000e-01), l(7.50000000e-01)
    r4.z = r4.z * -0.75 + 0.75;
    // 1051: add_sat r8.xyz, r4.z, r8.xyzx
    let t700 = saturate(r4.zzz + r8.xyz);
    r8.x = t700.x;
    r8.y = t700.y;
    r8.z = t700.z;
    // 1052: mad r18.xy, r18.z, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t701 = r18.zz * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r18.x = t701.x;
    r18.y = t701.y;
    // 1053: add r0.w, r0.w, r20.w
    let t702 = bitcast<f32>(r0i.w) + r20.w;
    r0i.w = bitcast<i32>(t702);
    // 1054: add r4.z, -r18.x, l(1.00000000e+00)
    r4.z = (-r18.x) + 1.0;
    // 1055: mul r0.w, r0.w, r4.z
    let t703 = bitcast<f32>(r0i.w) * r4.z;
    r0i.w = bitcast<i32>(t703);
    // 1056: add r4.z, r20.w, r20.w
    r4.z = r20.w + r20.w;
    // 1057: div r0.w, r0.w, r4.z
    let t704 = bitcast<f32>(r0i.w) / r4.z;
    r0i.w = bitcast<i32>(t704);
    // 1058: add_sat r0.w, r0.w, r18.x
    let t705 = saturate(bitcast<f32>(r0i.w) + r18.x);
    r0i.w = bitcast<i32>(t705);
    // 1059: min r0.w, r18.z, r0.w
    let t706 = min(r18.z, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t706);
    // 1060: add r8.xyz, -r15.yzwy, r8.xyzx
    let t707 = (-vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w))) + r8.xyz;
    r8.x = t707.x;
    r8.y = t707.y;
    r8.z = t707.z;
    // 1061: mad r8.xyz, r0.w, r8.xyzx, r15.yzwy
    let t708 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r8.xyz + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r8.x = t708.x;
    r8.y = t708.y;
    r8.z = t708.z;
    // 1062: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r7.xzxx
    let t709 = dot(vec2<f32>(-0.1, -0.3), r7.xz);
    r0i.w = bitcast<i32>(t709);
    // 1063: dp3 r4.z, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r4.z = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 1064: mad r6.w, r3.y, l(-5.00000000e-01), r14.z
    let t710 = bitcast<f32>(r3i.y) * -0.5 + bitcast<f32>(r14i.z);
    r6i.w = bitcast<i32>(t710);
    // 1065: add r0.w, r0.w, r6.w
    let t711 = bitcast<f32>(r0i.w) + bitcast<f32>(r6i.w);
    r0i.w = bitcast<i32>(t711);
    // 1066: add r22.xyz, -r8.xyzx, r4.z
    let t712 = (-r8.xyz) + r4.zzz;
    r22.x = t712.x;
    r22.y = t712.y;
    r22.z = t712.z;
    // 1067: mad r8.xyz, r0.w, r22.xyzx, r8.xyzx
    let t713 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r22.xyz + r8.xyz;
    r8.x = t713.x;
    r8.y = t713.y;
    r8.z = t713.z;
    // 1068: mov r9.w, l(1.00000000e+00)
    r9.w = 1.0;
    // 1069: dp4 r22.x, cb2[25].xyzw, r9.xyzw
    r22.x = dot(ac_sh(0).xyzw, r9.xyzw);
    // 1070: dp4 r22.y, cb2[26].xyzw, r9.xyzw
    r22.y = dot(ac_sh(1).xyzw, r9.xyzw);
    // 1071: dp4 r22.z, cb2[27].xyzw, r9.xyzw
    r22.z = dot(ac_sh(2).xyzw, r9.xyzw);
    // 1072: mul r25.xyzw, r9.yzzx, r9.xyzz
    r25 = r9.yzzx * r9.xyzz;
    // 1073: dp4 r26.x, cb2[28].xyzw, r25.xyzw
    r26.x = dot(ac_sh(3).xyzw, r25.xyzw);
    // 1074: dp4 r26.y, cb2[29].xyzw, r25.xyzw
    r26.y = dot(ac_sh(4).xyzw, r25.xyzw);
    // 1075: dp4 r26.z, cb2[30].xyzw, r25.xyzw
    r26.z = dot(ac_sh(5).xyzw, r25.xyzw);
    // 1076: mul r0.w, r9.y, r9.y
    let t714 = r9.y * r9.y;
    r0i.w = bitcast<i32>(t714);
    // 1077: mad r0.w, r9.x, r9.x, -r0.w
    let t715 = r9.x * r9.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t715);
    // 1078: mad r25.xyz, cb2[31].xyzx, r0.w, r26.xyzx
    let t716 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r26.xyz;
    r25.x = t716.x;
    r25.y = t716.y;
    r25.z = t716.z;
    // 1079: add r22.xyz, r22.xyzx, r25.xyzx
    let t717 = r22.xyz + r25.xyz;
    r22.x = t717.x;
    r22.y = t717.y;
    r22.z = t717.z;
    // 1080: max r22.xyz, r22.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t718 = max(r22.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r22.x = t718.x;
    r22.y = t718.y;
    r22.z = t718.z;
    // 1081: mul r25.xyz, r22.xyzx, l(1.29999995e+00, 9.49999988e-01, 7.50000000e-01, 0.00000000e+00)
    let t719 = r22.xyz * vec3<f32>(1.3, 0.95, 0.75);
    r25.x = t719.x;
    r25.y = t719.y;
    r25.z = t719.z;
    // 1082: dp3 r0.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t720 = dot(r25.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t720);
    // 1083: mad r22.xyz, -r22.xyzx, l(1.29999995e+00, 9.49999988e-01, 7.50000000e-01, 0.00000000e+00), r0.w
    let t721 = (-r22.xyz) * vec3<f32>(1.3, 0.95, 0.75) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r22.x = t721.x;
    r22.y = t721.y;
    r22.z = t721.z;
    // 1084: mad_sat r22.xyz, r22.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r25.xyzx
    let t722 = saturate(r22.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r25.xyz);
    r22.x = t722.x;
    r22.y = t722.y;
    r22.z = t722.z;
    // 1085: mad r0.w, -r3.y, cb4[2].z, l(1.00000000e+00)
    let t723 = (-bitcast<f32>(r3i.y)) * m.ext[2].z + 1.0;
    r0i.w = bitcast<i32>(t723);
    // 1086: max r0.w, r0.w, l(7.50000000e-01)
    let t724 = max(bitcast<f32>(r0i.w), 0.75);
    r0i.w = bitcast<i32>(t724);
    // 1087: min r0.yw, r0.yyyw, l(0.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t725 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 1.0));
    r0i.y = bitcast<i32>(t725.x);
    r0i.w = bitcast<i32>(t725.y);
    // 1088: max r17.yzw, r17.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t726 = max(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r17i.y = bitcast<i32>(t726.x);
    r17i.z = bitcast<i32>(t726.y);
    r17i.w = bitcast<i32>(t726.z);
    // 1089: min r17.yzw, r17.yyzw, l(0.00000000e+00, 9.90000000e+01, 9.90000000e+01, 9.90000000e+01)
    let t727 = min(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r17i.y = bitcast<i32>(t727.x);
    r17i.z = bitcast<i32>(t727.y);
    r17i.w = bitcast<i32>(t727.z);
    // 1090: add r16.xyz, r16.xyzx, r17.yzwy
    let t728 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r16i.x = bitcast<i32>(t728.x);
    r16i.y = bitcast<i32>(t728.y);
    r16i.z = bitcast<i32>(t728.z);
    // 1091: max r4.z, r16.y, r16.x
    r4.z = max(bitcast<f32>(r16i.y), bitcast<f32>(r16i.x));
    // 1092: max r4.z, r16.z, r4.z
    r4.z = max(bitcast<f32>(r16i.z), r4.z);
    // 1093: min r4.z, r4.z, l(2.09999990e+00)
    r4.z = min(r4.z, 2.1);
    // 1094: add r4.z, r4.z, l(-1.00000000e+00)
    r4.z = r4.z + -1.0;
    // 1095: mad r4.z, r4.z, l(4.54545438e-01), l(5.00000000e-01)
    r4.z = r4.z * 0.45454544 + 0.5;
    // 1096: max r4.z, r4.z, l(5.00000000e-01)
    r4.z = max(r4.z, 0.5);
    // 1097: mad r16.xyz, r22.xyzx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t729 = r22.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t729.x);
    r16i.y = bitcast<i32>(t729.y);
    r16i.z = bitcast<i32>(t729.z);
    // 1098: mad r16.xyz, r4.z, r16.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t730 = r4.zzz * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t730.x);
    r16i.y = bitcast<i32>(t730.y);
    r16i.z = bitcast<i32>(t730.z);
    // 1099: add r0.w, -r23.y, r23.z
    let t731 = (-r23.y) + r23.z;
    r0i.w = bitcast<i32>(t731);
    // 1100: mad r17.yzw, r16.xxyz, r0.w, r23.y
    let t732 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r23.yyy;
    r17i.y = bitcast<i32>(t732.x);
    r17i.z = bitcast<i32>(t732.y);
    r17i.w = bitcast<i32>(t732.z);
    // 1101: mul r22.xyz, r3.w, r7.xyzx
    let t733 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r7.xyz;
    r22.x = t733.x;
    r22.y = t733.y;
    r22.z = t733.z;
    // 1102: max r0.w, r22.y, r22.x
    let t734 = max(r22.y, r22.x);
    r0i.w = bitcast<i32>(t734);
    // 1103: max r0.w, r22.z, r0.w
    let t735 = max(r22.z, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t735);
    // 1104: mul r0.w, r0.w, r3.w
    let t736 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.w);
    r0i.w = bitcast<i32>(t736);
    // 1105: max r0.w, r0.w, l(0.00000000e+00)
    let t737 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t737);
    // 1106: min r0.w, r0.w, l(2.00000000e+00)
    let t738 = min(bitcast<f32>(r0i.w), 2.0);
    r0i.w = bitcast<i32>(t738);
    // 1107: mad r8.xyz, r8.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t739 = r8.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r8.x = t739.x;
    r8.y = t739.y;
    r8.z = t739.z;
    // 1108: add r0.w, r0.w, l(-1.00000000e+00)
    let t740 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t740);
    // 1109: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t741 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t741);
    // 1110: add r22.xyz, -r8.xyzx, r17.yzwy
    let t742 = (-r8.xyz) + vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r22.x = t742.x;
    r22.y = t742.y;
    r22.z = t742.z;
    // 1111: mad r8.xyz, r0.w, r22.xyzx, r8.xyzx
    let t743 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r22.xyz + r8.xyz;
    r8.x = t743.x;
    r8.y = t743.y;
    r8.z = t743.z;
    // 1112: mad r10.xy, -r14.y, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t744 = (-vec2<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y))) * r10.xy + vec2<f32>(1.0, 1.0);
    r10.x = t744.x;
    r10.y = t744.y;
    // 1113: mad r14.yz, r3.y, l(0.00000000e+00, -9.99999940e-02, -2.50000000e-01, 0.00000000e+00), l(0.00000000e+00, 5.00000000e-01, -2.50000000e-01, 0.00000000e+00)
    let t745 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r14i.y = bitcast<i32>(t745.x);
    r14i.z = bitcast<i32>(t745.y);
    // 1114: add r0.w, -r14.y, l(1.00000000e+00)
    let t746 = (-bitcast<f32>(r14i.y)) + 1.0;
    r0i.w = bitcast<i32>(t746);
    // 1115: mad r16.xyz, r16.xyzx, r0.w, r14.y
    let t747 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y));
    r16i.x = bitcast<i32>(t747.x);
    r16i.y = bitcast<i32>(t747.y);
    r16i.z = bitcast<i32>(t747.z);
    // 1116: dp3 r0.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t748 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t748);
    // 1117: add r22.xyz, -r16.xyzx, r0.w
    let t749 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r22.x = t749.x;
    r22.y = t749.y;
    r22.z = t749.z;
    // 1118: mad_sat r16.xyz, r14.z, r22.xyzx, r16.xyzx
    let t750 = saturate(vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * r22.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t750.x);
    r16i.y = bitcast<i32>(t750.y);
    r16i.z = bitcast<i32>(t750.z);
    // 1119: mul r0.w, r18.z, r3.x
    let t751 = r18.z * bitcast<f32>(r3i.x);
    r0i.w = bitcast<i32>(t751);
    // 1120: mul r0.w, r15.x, r0.w
    let t752 = bitcast<f32>(r15i.x) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t752);
    // 1121: mul r3.x, r0.w, l(7.50000000e-01)
    let t753 = bitcast<f32>(r0i.w) * 0.75;
    r3i.x = bitcast<i32>(t753);
    // 1122: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t754 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t754);
    // 1123: add r3.y, r7.w, r4.x
    let t755 = bitcast<f32>(r7i.w) + r4.x;
    r3i.y = bitcast<i32>(t755);
    // 1124: min r3.y, r3.y, l(1.00000000e+00)
    let t756 = min(bitcast<f32>(r3i.y), 1.0);
    r3i.y = bitcast<i32>(t756);
    // 1125: add r3.y, r3.y, l(-1.00000000e+00)
    let t757 = bitcast<f32>(r3i.y) + -1.0;
    r3i.y = bitcast<i32>(t757);
    // 1126: mad r2.w, r2.w, r3.y, l(1.00000000e+00)
    let t758 = bitcast<f32>(r2i.w) * bitcast<f32>(r3i.y) + 1.0;
    r2i.w = bitcast<i32>(t758);
    // 1127: mad r3.y, r4.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t759 = r4.y * -0.7 + 1.0;
    r3i.y = bitcast<i32>(t759);
    // 1128: min r2.w, r2.w, r3.y
    let t760 = min(bitcast<f32>(r2i.w), bitcast<f32>(r3i.y));
    r2i.w = bitcast<i32>(t760);
    // 1129: mul r2.w, r18.z, r2.w
    let t761 = r18.z * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t761);
    // 1130: add r4.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t762 = (-r8.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t762.x;
    r4.y = t762.y;
    r4.z = t762.z;
    // 1131: mad r4.xyz, r2.w, r4.xyzx, r8.xyzx
    let t763 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r4.xyz + r8.xyz;
    r4.x = t763.x;
    r4.y = t763.y;
    r4.z = t763.z;
    // 1132: mov_sat r17.yzw, r17.yyzw
    let t764 = saturate(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r17i.y = bitcast<i32>(t764.x);
    r17i.z = bitcast<i32>(t764.y);
    r17i.w = bitcast<i32>(t764.z);
    // 1133: mov_sat r22.xyz, r20.xyzx
    let t765 = saturate(r20.xyz);
    r22.x = t765.x;
    r22.y = t765.y;
    r22.z = t765.z;
    // 1134: add r20.xyz, r20.xyzx, -r22.xyzx
    let t766 = r20.xyz + (-r22.xyz);
    r20.x = t766.x;
    r20.y = t766.y;
    r20.z = t766.z;
    // 1135: mad r20.xyz, r13.w, r20.xyzx, r22.xyzx
    let t767 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * r20.xyz + r22.xyz;
    r20.x = t767.x;
    r20.y = t767.y;
    r20.z = t767.z;
    // 1136: max r2.w, r19.y, r19.x
    let t768 = max(bitcast<f32>(r19i.y), bitcast<f32>(r19i.x));
    r2i.w = bitcast<i32>(t768);
    // 1137: max r2.w, r19.z, r2.w
    let t769 = max(bitcast<f32>(r19i.z), bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t769);
    // 1138: min r13.yw, r2.w, l(0.00000000e+00, 1.00000000e+01, 0.00000000e+00, 7.00000000e+00)
    let t770 = min(vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)), vec2<f32>(10.0, 7.0));
    r13.y = t770.x;
    r13i.w = bitcast<i32>(t770.y);
    // 1139: mad r18.xyw, r17.yzyw, r18.y, r20.xyxz
    let t771 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * r18.yyy + r20.xyz;
    r18.x = t771.x;
    r18.y = t771.y;
    r18.w = t771.z;
    // 1140: dp3 r2.w, r18.xywx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t772 = dot(r18.xyw, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t772);
    // 1141: add r3.y, r13.y, l(-1.00000000e+00)
    let t773 = r13.y + -1.0;
    r3i.y = bitcast<i32>(t773);
    // 1142: add r19.xyz, -r18.xywx, r2.w
    let t774 = (-r18.xyw) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r19i.x = bitcast<i32>(t774.x);
    r19i.y = bitcast<i32>(t774.y);
    r19i.z = bitcast<i32>(t774.z);
    // 1143: mad r19.xyz, -r3.y, r19.xyzx, r18.xywx
    let t775 = (-vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y))) * vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) + r18.xyw;
    r19i.x = bitcast<i32>(t775.x);
    r19i.y = bitcast<i32>(t775.y);
    r19i.z = bitcast<i32>(t775.z);
    // 1144: add r20.xyz, -r21.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t776 = (-r21.xyz) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r20.x = t776.x;
    r20.y = t776.y;
    r20.z = t776.z;
    // 1145: mad_sat r20.xyz, r1.w, r20.xyzx, r21.xyzx
    let t777 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r20.xyz + r21.xyz);
    r20.x = t777.x;
    r20.y = t777.y;
    r20.z = t777.z;
    // 1146: min r1.w, r3.w, l(1.00000000e+00)
    let t778 = min(bitcast<f32>(r3i.w), 1.0);
    r1i.w = bitcast<i32>(t778);
    // 1147: dp3 r2.w, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t779 = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t779);
    // 1148: add r22.xyz, -r20.xyzx, r2.w
    let t780 = (-r20.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r22.x = t780.x;
    r22.y = t780.y;
    r22.z = t780.z;
    // 1149: mad r20.xyz, r1.w, r22.xyzx, r20.xyzx
    let t781 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r22.xyz + r20.xyz;
    r20.x = t781.x;
    r20.y = t781.y;
    r20.z = t781.z;
    // 1150: dp2 r1.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r7.xzxx
    let t782 = dot(vec2<f32>(0.2, 0.4), r7.xz);
    r1i.w = bitcast<i32>(t782);
    // 1151: add r2.w, r16.w, r13.w
    let t783 = bitcast<f32>(r16i.w) + bitcast<f32>(r13i.w);
    r2i.w = bitcast<i32>(t783);
    // 1152: add r1.w, r1.w, r2.w
    let t784 = bitcast<f32>(r1i.w) + bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t784);
    // 1153: add r1.w, r1.w, l(-8.00000012e-01)
    let t785 = bitcast<f32>(r1i.w) + -0.8;
    r1i.w = bitcast<i32>(t785);
    // 1154: mad r1.w, r1.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t786 = bitcast<f32>(r1i.w) * -0.16129033 + 1.0;
    r1i.w = bitcast<i32>(t786);
    // 1155: max r1.w, r1.w, l(3.30000013e-01)
    let t787 = max(bitcast<f32>(r1i.w), 0.33);
    r1i.w = bitcast<i32>(t787);
    // 1156: min r1.w, r1.w, l(1.00000000e+00)
    let t788 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t788);
    // 1157: dp3 r2.w, r7.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t789 = dot(r7.xyz, vec3<f32>(0.8, 1.0, 0.6));
    r2i.w = bitcast<i32>(t789);
    // 1158: add r7.xyz, r17.yzwy, r20.xyzx
    let t790 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + r20.xyz;
    r7.x = t790.x;
    r7.y = t790.y;
    r7.z = t790.z;
    // 1159: mul_sat r7.xyz, r1.w, r7.xyzx
    let t791 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r7.xyz);
    r7.x = t791.x;
    r7.y = t791.y;
    r7.z = t791.z;
    // 1160: mul r1.w, r16.w, r18.z
    let t792 = bitcast<f32>(r16i.w) * r18.z;
    r1i.w = bitcast<i32>(t792);
    // 1161: mul_sat r1.w, r2.w, r1.w
    let t793 = saturate(bitcast<f32>(r2i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t793);
    // 1162: add r17.yzw, -r7.xxyz, r15.yyzw
    let t794 = (-r7.xyz) + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r17i.y = bitcast<i32>(t794.x);
    r17i.z = bitcast<i32>(t794.y);
    r17i.w = bitcast<i32>(t794.z);
    // 1163: mad r20.xyw, r1.w, r17.zwzy, r7.yzyx
    let t795 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w), bitcast<f32>(r17i.y)) + r7.yzx;
    r20.x = t795.x;
    r20.y = t795.y;
    r20.w = t795.z;
    // 1164: ge r1.w, r20.x, r20.y
    r1i.w = select(i32(0i), i32(-1i), r20.x >= r20.y);
    // 1165: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 1166: mov r22.xy, r20.yxyy
    let t796 = r20.yx;
    r22.x = t796.x;
    r22.y = t796.y;
    // 1167: mov r22.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t797 = vec2<f32>(-1.0, 0.6666667);
    r22.z = t797.x;
    r22.w = t797.y;
    // 1168: add r23.xy, r20.xyxx, -r22.xyxx
    let t798 = r20.xy + (-r22.xy);
    r23.x = t798.x;
    r23.y = t798.y;
    // 1169: mov r23.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t799 = vec2<f32>(1.0, -1.0);
    r23.z = t799.x;
    r23.w = t799.y;
    // 1170: mad r22.xyzw, r1.w, r23.xyzw, r22.xyzw
    r22 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r23.xyzw + r22.xyzw;
    // 1171: ge r1.w, r20.w, r22.x
    r1i.w = select(i32(0i), i32(-1i), r20.w >= r22.x);
    // 1172: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 1173: mov r20.xyz, r22.xywx
    let t800 = r22.xyw;
    r20.x = t800.x;
    r20.y = t800.y;
    r20.z = t800.z;
    // 1174: mov r22.xyw, r20.wywx
    let t801 = r20.wyx;
    r22.x = t801.x;
    r22.y = t801.y;
    r22.w = t801.z;
    // 1175: add r22.xyzw, -r20.xyzw, r22.xyzw
    r22 = (-r20.xyzw) + r22.xyzw;
    // 1176: mad r20.xyzw, r1.w, r22.xyzw, r20.xyzw
    r20 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r22.xyzw + r20.xyzw;
    // 1177: min r1.w, r20.y, r20.w
    let t802 = min(r20.y, r20.w);
    r1i.w = bitcast<i32>(t802);
    // 1178: add r1.w, -r1.w, r20.x
    let t803 = (-bitcast<f32>(r1i.w)) + r20.x;
    r1i.w = bitcast<i32>(t803);
    // 1179: add r2.w, -r20.y, r20.w
    let t804 = (-r20.y) + r20.w;
    r2i.w = bitcast<i32>(t804);
    // 1180: mad r3.y, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t805 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r3i.y = bitcast<i32>(t805);
    // 1181: div r2.w, r2.w, r3.y
    let t806 = bitcast<f32>(r2i.w) / bitcast<f32>(r3i.y);
    r2i.w = bitcast<i32>(t806);
    // 1182: add r2.w, r2.w, r20.z
    let t807 = bitcast<f32>(r2i.w) + r20.z;
    r2i.w = bitcast<i32>(t807);
    // 1183: add r3.y, r20.x, l(1.00000001e-10)
    let t808 = r20.x + 1.0e-10;
    r3i.y = bitcast<i32>(t808);
    // 1184: div r1.w, r1.w, r3.y
    let t809 = bitcast<f32>(r1i.w) / bitcast<f32>(r3i.y);
    r1i.w = bitcast<i32>(t809);
    // 1185: ge r3.y, r18.y, r18.w
    r3i.y = select(i32(0i), i32(-1i), r18.y >= r18.w);
    // 1186: and r3.y, r3.y, l(1065353216)
    r3i.y = r3i.y & 1065353216i;
    // 1187: add r3.w, -r18.w, r18.y
    let t810 = (-r18.w) + r18.y;
    r3i.w = bitcast<i32>(t810);
    // 1188: mad r3.y, r3.y, r3.w, r18.w
    let t811 = bitcast<f32>(r3i.y) * bitcast<f32>(r3i.w) + r18.w;
    r3i.y = bitcast<i32>(t811);
    // 1189: ge r3.w, r18.x, r3.y
    r3i.w = select(i32(0i), i32(-1i), r18.x >= bitcast<f32>(r3i.y));
    // 1190: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 1191: add r6.w, -r3.y, r18.x
    let t812 = (-bitcast<f32>(r3i.y)) + r18.x;
    r6i.w = bitcast<i32>(t812);
    // 1192: mad r3.y, r3.w, r6.w, r3.y
    let t813 = bitcast<f32>(r3i.w) * bitcast<f32>(r6i.w) + bitcast<f32>(r3i.y);
    r3i.y = bitcast<i32>(t813);
    // 1193: min r3.y, r20.x, r3.y
    let t814 = min(r20.x, bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t814);
    // 1194: add r7.xyz, |r2.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t815 = abs(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r7.x = t815.x;
    r7.y = t815.y;
    r7.z = t815.z;
    // 1195: frc r7.xyz, r7.xyzx
    let t816 = fract(r7.xyz);
    r7.x = t816.x;
    r7.y = t816.y;
    r7.z = t816.z;
    // 1196: mad r7.xyz, r7.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t817 = r7.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r7.x = t817.x;
    r7.y = t817.y;
    r7.z = t817.z;
    // 1197: add_sat r7.xyz, |r7.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t818 = saturate(abs(r7.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r7.x = t818.x;
    r7.y = t818.y;
    r7.z = t818.z;
    // 1198: add r7.xyz, r7.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t819 = r7.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r7.x = t819.x;
    r7.y = t819.y;
    r7.z = t819.z;
    // 1199: mad r7.xyz, r1.w, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t820 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r7.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t820.x;
    r7.y = t820.y;
    r7.z = t820.z;
    // 1200: mul r1.w, r4.w, l(5.00000000e-01)
    let t821 = r4.w * 0.5;
    r1i.w = bitcast<i32>(t821);
    // 1201: max r1.w, r1.w, l(0.00000000e+00)
    let t822 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t822);
    // 1202: min r1.w, r1.w, l(5.00000000e-01)
    let t823 = min(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t823);
    // 1203: mad_sat r2.w, r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t824 = saturate(bitcast<f32>(r14i.w) * -0.5 + 1.0);
    r2i.w = bitcast<i32>(t824);
    // 1204: add r0.y, r0.y, -r2.w
    let t825 = bitcast<f32>(r0i.y) + (-bitcast<f32>(r2i.w));
    r0i.y = bitcast<i32>(t825);
    // 1205: mad_sat r0.y, r1.w, r0.y, r2.w
    let t826 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r0i.y) + bitcast<f32>(r2i.w));
    r0i.y = bitcast<i32>(t826);
    // 1206: mov_sat r4.w, r4.w
    r4.w = saturate(r4.w);
    // 1207: mul r1.w, r4.w, r13.x
    let t827 = r4.w * bitcast<f32>(r13i.x);
    r1i.w = bitcast<i32>(t827);
    // 1208: max r0.y, r0.y, r1.w
    let t828 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t828);
    // 1209: mad r7.xyz, r3.y, r7.xyzx, -r19.xyzx
    let t829 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * r7.xyz + (-vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)));
    r7.x = t829.x;
    r7.y = t829.y;
    r7.z = t829.z;
    // 1210: mad r7.xyz, r0.y, r7.xyzx, r19.xyzx
    let t830 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r7.xyz + vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z));
    r7.x = t830.x;
    r7.y = t830.y;
    r7.z = t830.z;
    // 1211: mul r13.xyw, r24.xyxz, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 4.00000000e+00)
    let t831 = r24.xyz * vec3<f32>(4.0, 4.0, 4.0);
    r13i.x = bitcast<i32>(t831.x);
    r13.y = t831.y;
    r13i.w = bitcast<i32>(t831.z);
    // 1212: min r13.xyw, r13.xyxw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t832 = min(vec3<f32>(bitcast<f32>(r13i.x), r13.y, bitcast<f32>(r13i.w)), vec3<f32>(1.0, 1.0, 1.0));
    r13i.x = bitcast<i32>(t832.x);
    r13.y = t832.y;
    r13i.w = bitcast<i32>(t832.z);
    // 1213: mad r0.y, r14.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t833 = bitcast<f32>(r14i.x) * -0.5 + 1.0;
    r0i.y = bitcast<i32>(t833);
    // 1214: add_sat r1.w, r11.w, l(2.00000003e-01)
    let t834 = saturate(bitcast<f32>(r11i.w) + 0.2);
    r1i.w = bitcast<i32>(t834);
    // 1215: add r1.w, r0.y, r1.w
    let t835 = bitcast<f32>(r0i.y) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t835);
    // 1216: mul r1.w, r1.w, l(-4.00000006e-01)
    let t836 = bitcast<f32>(r1i.w) * -0.4;
    r1i.w = bitcast<i32>(t836);
    // 1217: add r0.y, r0.y, r0.y
    let t837 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t837);
    // 1218: div r0.y, r1.w, r0.y
    let t838 = bitcast<f32>(r1i.w) / bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t838);
    // 1219: add_sat r0.y, r0.y, l(4.00000006e-01)
    let t839 = saturate(bitcast<f32>(r0i.y) + 0.4);
    r0i.y = bitcast<i32>(t839);
    // 1220: mul r0.y, r13.z, r0.y
    let t840 = r13.z * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t840);
    // 1221: mul r0.y, r8.w, r0.y
    let t841 = bitcast<f32>(r8i.w) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t841);
    // 1222: mul r0.y, r15.x, r0.y
    let t842 = bitcast<f32>(r15i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t842);
    // 1223: mul r0.y, r1.z, r0.y
    let t843 = r1.z * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t843);
    // 1224: mul r1.z, r0.z, r0.y
    r1.z = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.y);
    // 1225: mad r14.xyz, r15.yzwy, r10.z, r10.x
    let t844 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * r10.zzz + r10.xxx;
    r14i.x = bitcast<i32>(t844.x);
    r14i.y = bitcast<i32>(t844.y);
    r14i.z = bitcast<i32>(t844.z);
    // 1226: mad r8.xyz, r8.xyzx, r10.w, r10.y
    let t845 = r8.xyz * vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) + r10.yyy;
    r8.x = t845.x;
    r8.y = t845.y;
    r8.z = t845.z;
    // 1227: mul r8.xyz, r8.xyzx, r14.xyzx
    let t846 = r8.xyz * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r8.x = t846.x;
    r8.y = t846.y;
    r8.z = t846.z;
    // 1228: mad r3.xyw, r16.xyxz, r3.x, r0.w
    let t847 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r3i.x = bitcast<i32>(t847.x);
    r3i.y = bitcast<i32>(t847.y);
    r3i.w = bitcast<i32>(t847.z);
    // 1229: mul r3.xyw, r3.xyxw, r8.xyxz
    let t848 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) * r8.xyz;
    r3i.x = bitcast<i32>(t848.x);
    r3i.y = bitcast<i32>(t848.y);
    r3i.w = bitcast<i32>(t848.z);
    // 1230: mul r3.xyw, r4.xyxz, r3.xyxw
    let t849 = r4.xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w));
    r3i.x = bitcast<i32>(t849.x);
    r3i.y = bitcast<i32>(t849.y);
    r3i.w = bitcast<i32>(t849.z);
    // 1231: mad r3.xyw, r3.xyxw, r7.xyxz, r24.xyxz
    let t850 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) * r7.xyz + r24.xyz;
    r3i.x = bitcast<i32>(t850.x);
    r3i.y = bitcast<i32>(t850.y);
    r3i.w = bitcast<i32>(t850.z);
    // 1232: mad r3.xyw, r0.x, r13.xyxw, r3.xyxw
    let t851 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r13i.x), r13.y, bitcast<f32>(r13i.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w));
    r3i.x = bitcast<i32>(t851.x);
    r3i.y = bitcast<i32>(t851.y);
    r3i.w = bitcast<i32>(t851.z);
    // 1233: lt r0.w, l(5.00000000e-01), r1.z
    r0i.w = select(i32(0i), i32(-1i), 0.5 < r1.z);
    // 1234: mad r0.y, r0.y, r0.z, l(-5.00000000e-01)
    let t852 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.z) + -0.5;
    r0i.y = bitcast<i32>(t852);
    // 1235: mad r0.y, -r0.y, l(2.00000000e+00), l(1.00000000e+00)
    let t853 = (-bitcast<f32>(r0i.y)) * 2.0 + 1.0;
    r0i.y = bitcast<i32>(t853);
    // 1236: add r4.xyz, -r21.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t854 = (-r21.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t854.x;
    r4.y = t854.y;
    r4.z = t854.z;
    // 1237: mad r4.xyz, -r0.y, r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t855 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y))) * r4.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t855.x;
    r4.y = t855.y;
    r4.z = t855.z;
    // 1238: add r0.y, r1.z, r1.z
    let t856 = r1.z + r1.z;
    r0i.y = bitcast<i32>(t856);
    // 1239: mul r7.xyz, r21.xyzx, r0.y
    let t857 = r21.xyz * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r7.x = t857.x;
    r7.y = t857.y;
    r7.z = t857.z;
    // 1240: movc_sat r0.yzw, r0.w, r4.xxyz, r7.xxyz
    let t858 = saturate(select(r7.xyz, r4.xyz, (r0i.www != vec3<i32>(0i))));
    r0i.y = bitcast<i32>(t858.x);
    r0i.z = bitcast<i32>(t858.y);
    r0i.w = bitcast<i32>(t858.z);
    // 1241: mad r0.yzw, r11.xxyz, r3.xxyw, r0.yyzw
    let t859 = r11.xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t859.x);
    r0i.z = bitcast<i32>(t859.y);
    r0i.w = bitcast<i32>(t859.z);
    // 1242: add r0.yzw, r0.yyzw, r5.xxyz
    let t860 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z));
    r0i.y = bitcast<i32>(t860.x);
    r0i.z = bitcast<i32>(t860.y);
    r0i.w = bitcast<i32>(t860.z);
    // 1243: mad r0.x, r0.x, l(1.50000036e-01), l(9.49999988e-01)
    let t861 = bitcast<f32>(r0i.x) * 0.15000004 + 0.95;
    r0i.x = bitcast<i32>(t861);
    // 1244: min r1.z, r7.w, l(1.00000000e+00)
    r1.z = min(bitcast<f32>(r7i.w), 1.0);
    // 1245: max r0.x, r0.x, r1.z
    let t862 = max(bitcast<f32>(r0i.x), r1.z);
    r0i.x = bitcast<i32>(t862);
    // 1246: max r0.yzw, r0.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t863 = max(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.y = bitcast<i32>(t863.x);
    r0i.z = bitcast<i32>(t863.y);
    r0i.w = bitcast<i32>(t863.z);
    // 1247: min r0.xyz, r0.x, r0.yzwy
    let t864 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.x = bitcast<i32>(t864.x);
    r0i.y = bitcast<i32>(t864.y);
    r0i.z = bitcast<i32>(t864.z);
    // 1248: mad r3.xyw, r9.xyxz, l(2.58205593e-01, 2.58205593e-01, 0.00000000e+00, 2.58205593e-01), r12.xyxz
    let t865 = r9.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r12.xyz;
    r3i.x = bitcast<i32>(t865.x);
    r3i.y = bitcast<i32>(t865.y);
    r3i.w = bitcast<i32>(t865.z);
    // 1249: dp3 r0.w, r3.xywx, r3.xywx
    let t866 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)));
    r0i.w = bitcast<i32>(t866);
    // 1250: max r0.w, r0.w, l(1.17549435e-38)
    let t867 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t867);
    // 1251: rsq r0.w, r0.w
    let t868 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t868);
    // 1252: mul r3.xyw, r0.w, r3.xyxw
    let t869 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w));
    r3i.x = bitcast<i32>(t869.x);
    r3i.y = bitcast<i32>(t869.y);
    r3i.w = bitcast<i32>(t869.z);
    // 1253: dp3 r0.w, -r3.xywx, r2.xyzx
    let t870 = dot((-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w))), r2.xyz);
    r0i.w = bitcast<i32>(t870);
    // 1254: dp3 r1.z, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r1.z = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 1255: add r3.xyw, r1.z, -cb0[7].xyxz
    let t871 = r1.zzz + (-ac_light_color().xyz);
    r3i.x = bitcast<i32>(t871.x);
    r3i.y = bitcast<i32>(t871.y);
    r3i.w = bitcast<i32>(t871.z);
    // 1256: mad_sat r3.xyw, r3.xyxw, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, -5.00000000e-01), cb0[7].xyxz
    let t872 = saturate(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3i.x = bitcast<i32>(t872.x);
    r3i.y = bitcast<i32>(t872.y);
    r3i.w = bitcast<i32>(t872.z);
    // 1257: mad r4.xyz, r6.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t873 = vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r4.x = t873.x;
    r4.y = t873.y;
    r4.z = t873.z;
    // 1258: dp3 r1.z, r4.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r1.z = dot(r4.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 1259: add r5.xyz, -r4.xyzx, r1.z
    let t874 = (-r4.xyz) + r1.zzz;
    r5i.x = bitcast<i32>(t874.x);
    r5.y = t874.y;
    r5i.z = bitcast<i32>(t874.z);
    // 1260: mad_sat r4.xyz, r5.xyzx, l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00), r4.xyzx
    let t875 = saturate(vec3<f32>(bitcast<f32>(r5i.x), r5.y, bitcast<f32>(r5i.z)) * vec3<f32>(-3.0, -3.0, -3.0) + r4.xyz);
    r4.x = t875.x;
    r4.y = t875.y;
    r4.z = t875.z;
    // 1261: dp3 r1.z, v10.xyzx, r2.xyzx
    r1.z = dot(v10.xyz, r2.xyz);
    // 1262: dp3 r1.w, r9.xyzx, r2.xyzx
    let t876 = dot(r9.xyz, r2.xyz);
    r1i.w = bitcast<i32>(t876);
    // 1263: mad r2.x, cb4[21].x, l(8.00000012e-01), l(2.00000003e-01)
    r2.x = m.ext[21].x * 0.8 + 0.2;
    // 1264: add r2.yzw, -r0.xxyz, cb4[19].xxyz
    let t877 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[19].xyz;
    r2.y = t877.x;
    r2.z = t877.y;
    r2i.w = bitcast<i32>(t877.z);
    // 1265: mad r2.xyz, r2.x, r2.yzwy, r0.xyzx
    let t878 = r2.xxx * vec3<f32>(r2.y, r2.z, bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r2.x = t878.x;
    r2.y = t878.y;
    r2.z = t878.z;
    // 1266: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t879 = max(r2.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r2.x = t879.x;
    r2.y = t879.y;
    r2.z = t879.z;
    // 1267: min r2.xyz, r2.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t880 = min(r2.xyz, vec3<f32>(0.95, 0.95, 0.95));
    r2.x = t880.x;
    r2.y = t880.y;
    r2.z = t880.z;
    // 1268: mul r2.w, r3.z, cb4[20].y
    let t881 = r3.z * m.ext[20].y;
    r2i.w = bitcast<i32>(t881);
    // 1269: round_pi r2.w, r2.w
    let t882 = ceil(bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t882);
    // 1270: add r2.w, r2.w, r2.w
    let t883 = bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t883);
    // 1271: mad_sat r2.w, r17.x, r2.w, l(3.00000012e-01)
    let t884 = saturate(r17.x * bitcast<f32>(r2i.w) + 0.3);
    r2i.w = bitcast<i32>(t884);
    // 1272: add_sat r0.w, r0.w, l(2.50000000e-01)
    let t885 = saturate(bitcast<f32>(r0i.w) + 0.25);
    r0i.w = bitcast<i32>(t885);
    // 1273: mul r3.xyz, r3.xywx, r0.w
    let t886 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r3i.x = bitcast<i32>(t886.x);
    r3i.y = bitcast<i32>(t886.y);
    r3.z = t886.z;
    // 1274: mul r3.xyz, r4.xyzx, r3.xyzx
    let t887 = r4.xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z);
    r3i.x = bitcast<i32>(t887.x);
    r3i.y = bitcast<i32>(t887.y);
    r3.z = t887.z;
    // 1275: max r0.w, r1.w, r1.z
    let t888 = max(bitcast<f32>(r1i.w), r1.z);
    r0i.w = bitcast<i32>(t888);
    // 1276: add r0.w, r0.w, l(5.00000000e-01)
    let t889 = bitcast<f32>(r0i.w) + 0.5;
    r0i.w = bitcast<i32>(t889);
    // 1277: add_sat r0.w, -r0.w, l(1.00000000e+00)
    let t890 = saturate((-bitcast<f32>(r0i.w)) + 1.0);
    r0i.w = bitcast<i32>(t890);
    // 1278: mul r0.w, r0.w, r5.w
    let t891 = bitcast<f32>(r0i.w) * r5.w;
    r0i.w = bitcast<i32>(t891);
    // 1279: mad r0.xyz, r3.xyzx, r0.w, r0.xyzx
    let t892 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t892.x);
    r0i.y = bitcast<i32>(t892.y);
    r0i.z = bitcast<i32>(t892.z);
    // 1280: round_ne r0.w, r2.w
    let t893 = round(bitcast<f32>(r2i.w));
    r0i.w = bitcast<i32>(t893);
    // 1281: min r0.w, r17.x, r0.w
    let t894 = min(r17.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t894);
    // 1282: mul r0.w, r0.w, cb4[26].y
    let t895 = bitcast<f32>(r0i.w) * m.color3.y;
    r0i.w = bitcast<i32>(t895);
    // 1283: add r2.xyz, -r0.xyzx, r2.xyzx
    let t896 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + r2.xyz;
    r2.x = t896.x;
    r2.y = t896.y;
    r2.z = t896.z;
    // 1284: mad o0.xyz, r0.w, r2.xyzx, r0.xyzx
    let t897 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    o0.x = t897.x;
    o0.y = t897.y;
    o0.z = t897.z;
    // 1285: mul r0.xy, r1.xyxx, cb0[22].xyxx
    let t898 = r1.xy * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t898.x);
    r0i.y = bitcast<i32>(t898.y);
    // 1286: lt r0.z, cb0[21].x, l(0.00000000e+00)
    r0i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1287: mad r0.w, -r1.y, cb0[22].y, cb0[22].y
    let t899 = (-r1.y) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.w = bitcast<i32>(t899);
    // 1288: movc r0.y, r0.z, r0.w, r0.y
    r0i.y = select(r0i.y, r0i.w, (r0i.z != i32(0i)));
    // 1289: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t900 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t900.x);
    r0i.y = bitcast<i32>(t900.y);
    // 1290: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1291: frc r0.x, |r0.x|
    let t901 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t901);
    // 1292: movc r0.x, r0.z, r0.x, -r0.x
    let t902 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t902);
    // 1293: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1294: frc r0.y, |r0.y|
    let t903 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t903);
    // 1295: movc r0.y, r0.z, r0.y, -r0.y
    let t904 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t904);
    // 1296: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t905 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t905.x);
    r0i.y = bitcast<i32>(t905.y);
    // 1297: ftoi r0.xy, r0.xyxx
    let t906 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t906.x;
    r0i.y = t906.y;
    // 1298: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1299: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1300: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t907 = 0.0625 * ac_skin_body_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t907);
    // 1301: mul_sat r0.y, cb4[20].w, l(1.00001001e+00)
    let t908 = saturate(m.ext[20].w * 1.00001);
    r0i.y = bitcast<i32>(t908);
    // 1302: ge r0.x, r0.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1303: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 1304: mad r1.xyzw, v5.xyzw, cb4[1].xyxy, cb4[1].zwzw
    let t909 = v5.xyzw * m.ext[1].xyxy + m.ext[1].zwzw;
    r1.x = t909.x;
    r1.y = t909.y;
    r1.z = t909.z;
    r1i.w = bitcast<i32>(t909.w);
    // 1305: add r0.yz, -r1.xxyx, r1.zzwz
    let t910 = (-r1.xy) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t910.x);
    r0i.z = bitcast<i32>(t910.y);
    // 1306: mad r0.yz, cb4[20].x, r0.yyzy, r1.xxyx
    let t911 = m.ext[20].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r1.xy;
    r0i.y = bitcast<i32>(t911.x);
    r0i.z = bitcast<i32>(t911.y);
    // 1307: sample_indexable(texture2d) r1.xyz, r0.yzyy, t12.xyzw, s13
    let t912 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1.x = t912.x;
    r1.y = t912.y;
    r1.z = t912.z;
    // 1308: sample_indexable(texture2d) r0.yzw, r0.yzyy, t13.wxyz, s14
    let t913 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t913.x);
    r0i.z = bitcast<i32>(t913.y);
    r0i.w = bitcast<i32>(t913.z);
    // 1309: round_ne r1.w, cb4[20].z
    let t914 = round(m.ext[20].z);
    r1i.w = bitcast<i32>(t914);
    // 1310: add r0.yzw, -r0.zzyw, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t915 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t915.x);
    r0i.z = bitcast<i32>(t915.y);
    r0i.w = bitcast<i32>(t915.z);
    // 1311: max r0.y, r0.y, r1.w
    let t916 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t916);
    // 1312: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t917 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t917);
    // 1313: round_ne r2.x, cb4[25].x
    r2.x = round(m.color2.x);
    // 1314: add r1.xyz, -r1.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t918 = (-r1.yzx) + vec3<f32>(2.0, 1.0, 1.0);
    r1.x = t918.x;
    r1.y = t918.y;
    r1.z = t918.z;
    // 1315: max r1.x, r1.x, r2.x
    r1.x = max(r1.x, r2.x);
    // 1316: add_sat r1.x, r1.x, l(-1.00000000e+00)
    r1.x = saturate(r1.x + -1.0);
    // 1317: min r0.zw, r0.zzzw, r1.yyyz
    let t919 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), r1.yz);
    r0i.z = bitcast<i32>(t919.x);
    r0i.w = bitcast<i32>(t919.y);
    // 1318: max r0.z, r0.z, r1.w
    let t920 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t920);
    // 1319: min r0.y, r0.y, r0.z
    let t921 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t921);
    // 1320: max r0.z, r0.w, r2.x
    let t922 = max(bitcast<f32>(r0i.w), r2.x);
    r0i.z = bitcast<i32>(t922);
    // 1321: min r0.z, r1.x, r0.z
    let t923 = min(r1.x, bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t923);
    // 1322: min r0.y, r0.z, r0.y
    let t924 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t924);
    // 1323: round_ne r0.y, r0.y
    let t925 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t925);
    // 1324: mul r0.z, r0.y, r0.x
    let t926 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.z = bitcast<i32>(t926);
    // 1325: mad r0.x, r0.x, r0.y, l(-5.00000000e-01)
    let t927 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + -0.5;
    r0i.x = bitcast<i32>(t927);
    // 1326: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 1327: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 1328: mov o0.w, r0.z
    let t928 = bitcast<f32>(r0i.z);
    o0.w = t928;
    // 1329: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_skin_body(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let x = ac_sample_level(over4_tex, 8u, v.uv0, vec4<f32>(0.0), 0.0).r * m.ext[22].y * -0.006;
    return v.pos + v.normal * min(max(x, -1.0), 0.0);
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let st = m.ext[0];
    var w = (ac_sample_level(over3_tex, 7u, v.uv0 * st.xy + st.zw, vec4<f32>(0.0), 0.0).a - 0.5) * 1.4 + 0.30000001;
    let sd = m.ext[14];
    w = w * ((1.0 - ac_sample_level(color_mask_tex, 1u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0), 0.0).r) * m.ext[20].y) * 0.0080000004 * reach;
    let d = ac_sample_level(over4_tex, 8u, v.uv0, vec4<f32>(0.0), 0.0).r * m.ext[22].y;
    w = d * (d * -0.006 - w) + w;
    return v.pos + v.normal * w;
}

// AC/skin_body, the line pass, pixel program.
const ac_skin_body_line_icb = array<vec4<f32>, 16>(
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
fn ac_skin_body_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.world, 1.0);
    let v3 = AC_SHADOW_COORD;
    let v5 = vec4<f32>(i.uv0, i.uv1);
    let v6 = vec4<f32>(i.tangent, ac_view_depth(i));
    let v7 = vec4<f32>(i.normal, 0.0);
    let v8 = vec4<f32>(i.bitangent, 0.0);
    let v9 = i.color;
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
    // 67: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 68: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 69: dp3 r1.x, r0.yzwy, r0.yzwy
    r1.x = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    // 70: rsq r1.x, r1.x
    r1.x = inverseSqrt(r1.x);
    // 71: mul r1.xyz, r0.yzwy, r1.x
    let t2 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * r1.xxx;
    r1.x = t2.x;
    r1.y = t2.y;
    r1.z = t2.z;
    // 72: movc r2.x, r0.x, r1.x, cb0[64].z
    r2.x = select(ac_view_col(0).z, r1.x, (r0i.x != i32(0i)));
    // 73: movc r2.y, r0.x, r1.y, cb0[65].z
    r2.y = select(ac_view_col(1).z, r1.y, (r0i.x != i32(0i)));
    // 74: movc r2.z, r0.x, r1.z, cb0[66].z
    r2.z = select(ac_view_col(2).z, r1.z, (r0i.x != i32(0i)));
    // 75: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t3 = vec2<f32>(0.5, 0.5);
    r1.x = t3.x;
    r1.z = t3.y;
    // 76: mov r1.y, cb0[21].x
    r1.y = vec4<f32>(1.0, 0.01, 1000.0, 0.001).x;
    // 77: mul r1.xyz, r1.xyzx, v1.xywx
    let t4 = r1.xyz * v1.xyw;
    r1.x = t4.x;
    r1.y = t4.y;
    r1.z = t4.z;
    // 78: mul r1.w, r1.y, l(5.00000000e-01)
    let t5 = r1.y * 0.5;
    r1i.w = bitcast<i32>(t5);
    // 79: add r1.xy, r1.z, r1.xwxx
    let t6 = r1.zz + vec2<f32>(r1.x, bitcast<f32>(r1i.w));
    r1.x = t6.x;
    r1.y = t6.y;
    // 80: mov r3.x, v6.x
    r3i.x = bitcast<i32>(v6.x);
    // 81: mov r3.y, v8.x
    r3i.y = bitcast<i32>(v8.x);
    // 82: mov r3.z, v7.x
    r3.z = v7.x;
    // 83: mov r4.x, v6.y
    r4.x = v6.y;
    // 84: mov r4.y, v8.y
    r4.y = v8.y;
    // 85: mov r4.z, v7.y
    r4.z = v7.y;
    // 86: mul r5.xyz, r0.z, r4.xyzx
    let t7 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz;
    r5.x = t7.x;
    r5.y = t7.y;
    r5.z = t7.z;
    // 87: mad r0.xyz, r3.xyzx, r0.y, r5.xyzx
    let t8 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + r5.xyz;
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    r0i.z = bitcast<i32>(t8.z);
    // 88: mov r5.x, v6.z
    r5.x = v6.z;
    // 89: mov r5.y, v8.z
    r5.y = v8.z;
    // 90: mov r5.z, v7.z
    r5.z = v7.z;
    // 91: mad r0.xyz, r5.xyzx, r0.w, r0.xyzx
    let t9 = r5.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t9.x);
    r0i.y = bitcast<i32>(t9.y);
    r0i.z = bitcast<i32>(t9.z);
    // 92: dp3 r0.z, r0.xyzx, r0.xyzx
    let t10 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.z = bitcast<i32>(t10);
    // 93: rsq r0.z, r0.z
    let t11 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t11);
    // 94: dp3 r0.w, cb0[6].xyzx, cb0[6].xyzx
    let t12 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r0i.w = bitcast<i32>(t12);
    // 95: max r0.w, r0.w, l(1.17549435e-38)
    let t13 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t13);
    // 96: rsq r0.w, r0.w
    let t14 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t14);
    // 97: mul r1.zw, r0.w, cb0[6].xxxy
    let t15 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xy;
    r1.z = t15.x;
    r1i.w = bitcast<i32>(t15.y);
    // 98: mul r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t16 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(0.5, 0.5);
    r1.z = t16.x;
    r1i.w = bitcast<i32>(t16.y);
    // 99: mad r0.xy, r0.xyxx, r0.z, r1.zwzz
    let t17 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r0i.x = bitcast<i32>(t17.x);
    r0i.y = bitcast<i32>(t17.y);
    // 100: mad r0.xy, r0.xyxx, l(-4.00000028e-02, -4.00000028e-02, 0.00000000e+00, 0.00000000e+00), v5.xyxx
    let t18 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(-0.040000003, -0.040000003) + v5.xy;
    r0i.x = bitcast<i32>(t18.x);
    r0i.y = bitcast<i32>(t18.y);
    // 101: sample_indexable(texture2d) r0.x, r0.xyxx, t0.zxyw, s2
    let t19 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).z;
    r0i.x = bitcast<i32>(t19);
    // 102: mul_sat r0.x, r0.x, l(1.66666663e+00)
    let t20 = saturate(bitcast<f32>(r0i.x) * 1.6666666);
    r0i.x = bitcast<i32>(t20);
    // 103: mad r0.yz, v5.xxyx, cb3[16].xxyx, cb3[16].zzwz
    let t21 = v5.xy * m.ext[16].xy + m.ext[16].zw;
    r0i.y = bitcast<i32>(t21.x);
    r0i.z = bitcast<i32>(t21.y);
    // 104: sample_indexable(texture2d) r0.yz, r0.yzyy, t1.zxyw, s4
    let t22 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xy;
    r0i.y = bitcast<i32>(t22.x);
    r0i.z = bitcast<i32>(t22.y);
    // 105: mul r1.zw, r0.zzzy, cb3[25].wwwy
    let t23 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y)) * m.color2.wy;
    r1.z = t23.x;
    r1i.w = bitcast<i32>(t23.y);
    // 106: sample_indexable(texture2d) r0.y, v5.xyxx, t2.yxzw, s3
    let t24 = ac_sample(over4_tex, 8u, v5.xy, vec4<f32>(0.0)).x;
    r0i.y = bitcast<i32>(t24);
    // 107: sqrt r2.w, cb3[22].y
    let t25 = sqrt(m.ext[22].y);
    r2i.w = bitcast<i32>(t25);
    // 108: mul r0.y, r0.y, r2.w
    let t26 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.w);
    r0i.y = bitcast<i32>(t26);
    // 109: mad r0.y, r0.y, l(1.50000000e+00), l(-5.00000000e-01)
    let t27 = bitcast<f32>(r0i.y) * 1.5 + -0.5;
    r0i.y = bitcast<i32>(t27);
    // 110: max r0.y, r0.y, l(0.00000000e+00)
    let t28 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t28);
    // 111: min r0.y, r0.y, l(1.20000005e+00)
    let t29 = min(bitcast<f32>(r0i.y), 1.2);
    r0i.y = bitcast<i32>(t29);
    // 112: add r6.xyz, cb3[22].wzyw, l(-1.00000000e+00, -1.00000000e+00, -5.00000000e-01, 0.00000000e+00)
    let t30 = m.ext[22].wzy + vec3<f32>(-1.0, -1.0, -0.5);
    r6.x = t30.x;
    r6.y = t30.y;
    r6i.z = bitcast<i32>(t30.z);
    // 113: mul_sat r2.w, r6.z, l(2.22222224e-01)
    let t31 = saturate(bitcast<f32>(r6i.z) * 0.22222222);
    r2i.w = bitcast<i32>(t31);
    // 114: ne r3.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[19].w
    r3i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[19].w);
    // 115: and r2.w, r2.w, r3.w
    r2i.w = r2i.w & r3i.w;
    // 116: mul r0.y, r0.y, r2.w
    let t32 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.w);
    r0i.y = bitcast<i32>(t32);
    // 117: mul r0.y, r0.y, l(7.09999990e+00)
    let t33 = bitcast<f32>(r0i.y) * 7.1;
    r0i.y = bitcast<i32>(t33);
    // 118: max r2.w, r0.y, r1.z
    let t34 = max(bitcast<f32>(r0i.y), r1.z);
    r2i.w = bitcast<i32>(t34);
    // 119: mul r0.x, r0.x, cb3[24].x
    let t35 = bitcast<f32>(r0i.x) * m.color1.x;
    r0i.x = bitcast<i32>(t35);
    // 120: add r3.w, -r2.w, l(1.00000000e+00)
    let t36 = (-bitcast<f32>(r2i.w)) + 1.0;
    r3i.w = bitcast<i32>(t36);
    // 121: mul r0.x, r0.x, r3.w
    let t37 = bitcast<f32>(r0i.x) * bitcast<f32>(r3i.w);
    r0i.x = bitcast<i32>(t37);
    // 122: max r3.w, cb0[7].y, cb0[7].x
    let t38 = max(ac_light_color().y, ac_light_color().x);
    r3i.w = bitcast<i32>(t38);
    // 123: max r3.w, r3.w, cb0[7].z
    let t39 = max(bitcast<f32>(r3i.w), ac_light_color().z);
    r3i.w = bitcast<i32>(t39);
    // 124: add r3.w, r3.w, l(1.00000001e-07)
    let t40 = bitcast<f32>(r3i.w) + 1.0e-7;
    r3i.w = bitcast<i32>(t40);
    // 125: div r7.xyz, cb0[7].xyzx, r3.w
    let t41 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r7i.x = bitcast<i32>(t41.x);
    r7i.y = bitcast<i32>(t41.y);
    r7i.z = bitcast<i32>(t41.z);
    // 126: add r4.w, cb0[7].y, cb0[7].x
    r4.w = ac_light_color().y + ac_light_color().x;
    // 127: add r4.w, r4.w, cb0[7].z
    r4.w = r4.w + ac_light_color().z;
    // 128: mul_sat r4.w, r4.w, l(3.33333343e-01)
    r4.w = saturate(r4.w * 0.33333334);
    // 129: sample_c_lz_indexable(texture2d) r5.w, v3.xyxx, t14.x, s0, v3.z
    r5.w = ac_shadow;
    // 130: add r6.z, -cb2[27].x, l(1.00000000e+00)
    let t42 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r6i.z = bitcast<i32>(t42);
    // 131: mad r5.w, r5.w, cb2[27].x, r6.z
    r5.w = r5.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r6i.z);
    // 132: ge r6.z, l(0.00000000e+00), v3.z
    r6i.z = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 133: ge r6.w, v3.z, l(1.00000000e+00)
    r6i.w = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 134: or r6.z, r6.w, r6.z
    r6i.z = r6i.w | r6i.z;
    // 135: movc r5.w, r6.z, l(1.00000000e+00), r5.w
    r5.w = select(r5.w, 1.0, (r6i.z != i32(0i)));
    // 136: mul r5.w, r5.w, cb1[11].z
    r5.w = r5.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 137: add r8.xyz, r2.xyzx, l(1.00000001e-01, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t43 = r2.xyz + vec3<f32>(0.1, 0.0, 0.0);
    r8.x = t43.x;
    r8.y = t43.y;
    r8.z = t43.z;
    // 138: dp3 r6.z, r8.xyzx, r8.xyzx
    let t44 = dot(r8.xyz, r8.xyz);
    r6i.z = bitcast<i32>(t44);
    // 139: rsq r6.z, r6.z
    let t45 = inverseSqrt(bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t45);
    // 140: mul r8.xyz, r6.z, r8.xyzx
    let t46 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r8.xyz;
    r8.x = t46.x;
    r8.y = t46.y;
    r8.z = t46.z;
    // 141: mad r6.zw, v5.xxxy, cb3[13].xxxy, cb3[13].zzzw
    let t47 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r6i.z = bitcast<i32>(t47.x);
    r6i.w = bitcast<i32>(t47.y);
    // 142: sample_indexable(texture2d) r9.xyz, r6.zwzz, t3.xywz, s5
    let t48 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r9.x = t48.x;
    r9.y = t48.y;
    r9.z = t48.z;
    // 143: mul r9.x, r9.x, r9.z
    r9.x = r9.x * r9.z;
    // 144: mad r6.zw, r9.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t49 = r9.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r6i.z = bitcast<i32>(t49.x);
    r6i.w = bitcast<i32>(t49.y);
    // 145: dp2 r7.w, r6.zwzz, r6.zwzz
    r7.w = dot(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)));
    // 146: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 147: add r7.w, -r7.w, l(1.00000000e+00)
    r7.w = (-r7.w) + 1.0;
    // 148: sqrt r7.w, r7.w
    r7.w = sqrt(r7.w);
    // 149: max r7.w, r7.w, l(1.00000002e-16)
    r7.w = max(r7.w, 1.0e-16);
    // 150: mul r9.xy, r6.zwzz, cb3[25].w
    let t50 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * m.color2.ww;
    r9.x = t50.x;
    r9.y = t50.y;
    // 151: mov_sat r6.z, cb3[25].w
    let t51 = saturate(m.color2.w);
    r6i.z = bitcast<i32>(t51);
    // 152: add r6.w, r7.w, l(-1.00000000e+00)
    let t52 = r7.w + -1.0;
    r6i.w = bitcast<i32>(t52);
    // 153: mad r9.zw, r6.z, r6.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t53 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) + vec2<f32>(1.0, 1.0);
    r9.z = t53.x;
    r9.w = t53.y;
    // 154: dp3 r10.x, r3.xyzx, r9.xywx
    r10.x = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), r9.xyw);
    // 155: dp3 r10.y, r4.xyzx, r9.xywx
    r10.y = dot(r4.xyz, r9.xyw);
    // 156: dp3 r10.z, r5.xyzx, r9.xywx
    r10.z = dot(r5.xyz, r9.xyw);
    // 157: dp3 r6.z, r10.xyzx, r10.xyzx
    let t54 = dot(r10.xyz, r10.xyz);
    r6i.z = bitcast<i32>(t54);
    // 158: rsq r6.z, r6.z
    let t55 = inverseSqrt(bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t55);
    // 159: mul r10.xyz, r6.z, r10.xyzx
    let t56 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r10.xyz;
    r10.x = t56.x;
    r10.y = t56.y;
    r10.z = t56.z;
    // 160: dp3 r6.z, r8.xyzx, r10.xyzx
    let t57 = dot(r8.xyz, r10.xyz);
    r6i.z = bitcast<i32>(t57);
    // 161: add r6.z, r6.z, l(-9.85000014e-01)
    let t58 = bitcast<f32>(r6i.z) + -0.985;
    r6i.z = bitcast<i32>(t58);
    // 162: mul_sat r6.z, r6.z, l(1.00000010e+01)
    let t59 = saturate(bitcast<f32>(r6i.z) * 10.000001);
    r6i.z = bitcast<i32>(t59);
    // 163: mul r6.z, r6.z, cb3[18].w
    let t60 = bitcast<f32>(r6i.z) * m.ext[18].w;
    r6i.z = bitcast<i32>(t60);
    // 164: mad r8.xy, v5.zwzz, cb3[15].xyxx, cb3[15].zwzz
    let t61 = v5.zw * m.ext[15].xy + m.ext[15].zw;
    r8.x = t61.x;
    r8.y = t61.y;
    // 165: sample_indexable(texture2d) r8.xyzw, r8.xyxx, t4.xyzw, s6
    let t62 = ac_sample(over1_tex, 5u, r8.xy, vec4<f32>(0.0)).xyzw;
    r8.x = t62.x;
    r8.y = t62.y;
    r8.z = t62.z;
    r8i.w = bitcast<i32>(t62.w);
    // 166: mul r6.w, r8.w, cb3[11].w
    let t63 = bitcast<f32>(r8i.w) * m.ext[11].w;
    r6i.w = bitcast<i32>(t63);
    // 167: mul r7.w, r6.w, v9.x
    r7.w = bitcast<f32>(r6i.w) * v9.x;
    // 168: mad r6.w, -r6.w, v9.x, l(1.00000000e+00)
    let t64 = (-bitcast<f32>(r6i.w)) * v9.x + 1.0;
    r6i.w = bitcast<i32>(t64);
    // 169: mad r2.w, r2.w, l(-2.50000000e+00), l(1.00000000e+00)
    let t65 = bitcast<f32>(r2i.w) * -2.5 + 1.0;
    r2i.w = bitcast<i32>(t65);
    // 170: max r2.w, r2.w, l(0.00000000e+00)
    let t66 = max(bitcast<f32>(r2i.w), 0.0);
    r2i.w = bitcast<i32>(t66);
    // 171: mul r11.xyz, r0.x, cb3[17].xyzx
    let t67 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * m.ext[17].xyz;
    r11.x = t67.x;
    r11.y = t67.y;
    r11.z = t67.z;
    // 172: mul r11.xyz, r11.xyzx, cb3[26].x
    let t68 = r11.xyz * m.color3.xxx;
    r11.x = t68.x;
    r11.y = t68.y;
    r11.z = t68.z;
    // 173: mul r11.xyz, r4.w, r11.xyzx
    let t69 = r4.www * r11.xyz;
    r11.x = t69.x;
    r11.y = t69.y;
    r11.z = t69.z;
    // 174: mul r12.xyzw, r6.z, cb3[17].xyzw
    r12 = vec4<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * m.ext[17].xyzw;
    // 175: mul r12.xyz, r6.w, r12.xyzx
    let t70 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r12.xyz;
    r12.x = t70.x;
    r12.y = t70.y;
    r12.z = t70.z;
    // 176: mul r12.xyz, r4.w, r12.xyzx
    let t71 = r4.www * r12.xyz;
    r12.x = t71.x;
    r12.y = t71.y;
    r12.z = t71.z;
    // 177: mul r12.xyz, r5.w, r12.xyzx
    let t72 = r5.www * r12.xyz;
    r12.x = t72.x;
    r12.y = t72.y;
    r12.z = t72.z;
    // 178: mad_sat r11.xyz, r11.xyzx, r5.w, r12.xyzx
    let t73 = saturate(r11.xyz * r5.www + r12.xyz);
    r11.x = t73.x;
    r11.y = t73.y;
    r11.z = t73.z;
    // 179: mul r11.xyz, r11.xyzx, cb3[17].w
    let t74 = r11.xyz * m.ext[17].www;
    r11.x = t74.x;
    r11.y = t74.y;
    r11.z = t74.z;
    // 180: mul r12.xyz, r0.w, cb0[6].xyzx
    let t75 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r12.x = t75.x;
    r12.y = t75.y;
    r12.z = t75.z;
    // 181: mad r13.xyz, cb0[6].xyzx, r0.w, r2.xyzx
    let t76 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r2.xyz;
    r13.x = t76.x;
    r13.y = t76.y;
    r13.z = t76.z;
    // 182: mul r13.xyz, r13.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t77 = r13.xyz * vec3<f32>(0.5, 0.5, 0.5);
    r13.x = t77.x;
    r13.y = t77.y;
    r13.z = t77.z;
    // 183: dp3 r4.w, r13.xyzx, r13.xyzx
    r4.w = dot(r13.xyz, r13.xyz);
    // 184: max r4.w, r4.w, l(1.17549435e-38)
    r4.w = max(r4.w, 1.1754944e-38);
    // 185: rsq r4.w, r4.w
    r4.w = inverseSqrt(r4.w);
    // 186: mul r13.xyz, r4.w, r13.xyzx
    let t78 = r4.www * r13.xyz;
    r13.x = t78.x;
    r13.y = t78.y;
    r13.z = t78.z;
    // 187: mad r4.w, cb0[19].x, l(-2.00000003e-01), l(1.20000000e+01)
    r4.w = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * -0.2 + 12.0;
    // 188: mul r6.z, v2.y, cb1[5].y
    let t79 = v2.y * ac_world_to_object(1).y;
    r6i.z = bitcast<i32>(t79);
    // 189: mad r6.z, cb1[4].y, v2.x, r6.z
    let t80 = ac_world_to_object(0).y * v2.x + bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t80);
    // 190: mad r6.z, cb1[6].y, v2.z, r6.z
    let t81 = ac_world_to_object(2).y * v2.z + bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t81);
    // 191: add r6.z, r6.z, cb1[7].y
    let t82 = bitcast<f32>(r6i.z) + ac_world_to_object(3).y;
    r6i.z = bitcast<i32>(t82);
    // 192: add r14.y, r6.z, -v5.y
    r14.y = bitcast<f32>(r6i.z) + (-v5.y);
    // 193: mov r14.xz, l(0, 0, 0, 0)
    let t83 = vec2<f32>(0.0, 0.0);
    r14.x = t83.x;
    r14.z = t83.y;
    // 194: mad r14.xy, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00), r14.xyxx, v5.xyxx
    let t84 = vec2<f32>(-0.1, -0.1) * r14.xy + v5.xy;
    r14.x = t84.x;
    r14.y = t84.y;
    // 195: mul r14.w, cb0[19].x, l(-1.00000005e-03)
    let t85 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * -0.001;
    r14i.w = bitcast<i32>(t85);
    // 196: mad r14.xy, r14.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00), r14.zwzz
    let t86 = r14.xy * vec2<f32>(-0.1, -0.1) + vec2<f32>(r14.z, bitcast<f32>(r14i.w));
    r14.x = t86.x;
    r14.y = t86.y;
    // 197: mul r14.xy, r14.xyxx, l(2.00000000e+02, 2.00000000e+02, 0.00000000e+00, 0.00000000e+00)
    let t87 = r14.xy * vec2<f32>(200.0, 200.0);
    r14.x = t87.x;
    r14.y = t87.y;
    // 198: round_ni r14.zw, r14.xxxy
    let t88 = floor(r14.xy);
    r14.z = t88.x;
    r14i.w = bitcast<i32>(t88.y);
    // 199: frc r14.xy, r14.xyxx
    let t89 = fract(r14.xy);
    r14.x = t89.x;
    r14.y = t89.y;
    // 200: mov r15.xy, l(8.00000000e+00, 8.00000000e+00, 0, 0)
    let t90 = vec2<i32>(bitcast<i32>(8.0), bitcast<i32>(8.0));
    r15i.x = t90.x;
    r15i.y = t90.y;
    // 201: mov r6.z, l(0xffffffff)
    r6i.z = -1i;
    // 202: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 203: ilt r8.w, l(1), r6.z
        r8i.w = select(i32(0i), i32(-1i), 1i < r6i.z);
        // 204: breakp_nz r8.w
        if (r8i.w != 0i) { break; }
        // 205: itof r16.y, r6.z
        r16.y = f32(r6i.z);
        // 206: mov r15.zw, r15.xxxy
        let t91 = r15i.xy;
        r15i.z = t91.x;
        r15i.w = t91.y;
        // 207: mov r8.w, l(0xffffffff)
        r8i.w = -1i;
        // 208: loop
        var guard2 = 0i;
        loop {
            guard2 += 1i;
            if (guard2 > 16i) { break; }
            // 209: ilt r10.w, l(1), r8.w
            r10i.w = select(i32(0i), i32(-1i), 1i < r8i.w);
            // 210: breakp_nz r10.w
            if (r10i.w != 0i) { break; }
            // 211: itof r16.x, r8.w
            let t92 = f32(r8i.w);
            r16i.x = bitcast<i32>(t92);
            // 212: add r16.zw, r14.zzzw, r16.xxxy
            let t93 = vec2<f32>(r14.z, bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r16i.x), r16.y);
            r16i.z = bitcast<i32>(t93.x);
            r16i.w = bitcast<i32>(t93.y);
            // 213: dp2 r10.w, r16.zwzz, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t94 = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(127.1, 311.7));
            r10i.w = bitcast<i32>(t94);
            // 214: dp2 r11.w, r16.zwzz, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t95 = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(269.5, 183.3));
            r11i.w = bitcast<i32>(t95);
            // 215: sincos r17.x, null, r10.w
            let sc215_sin = sin(bitcast<f32>(r10i.w));
            let t96 = sc215_sin;
            r17i.x = bitcast<i32>(t96);
            // 216: sincos r17.y, null, r11.w
            let sc216_sin = sin(bitcast<f32>(r11i.w));
            let t97 = sc216_sin;
            r17i.y = bitcast<i32>(t97);
            // 217: mul r16.zw, r17.xxxy, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
            let t98 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) * vec2<f32>(43758.547, 43758.547);
            r16i.z = bitcast<i32>(t98.x);
            r16i.w = bitcast<i32>(t98.y);
            // 218: frc r16.zw, r16.zzzw
            let t99 = fract(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
            r16i.z = bitcast<i32>(t99.x);
            r16i.w = bitcast<i32>(t99.y);
            // 219: mad r16.zw, r16.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28310013e+00, 6.28310013e+00), r4.w
            let t100 = vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r16i.z = bitcast<i32>(t100.x);
            r16i.w = bitcast<i32>(t100.y);
            // 220: sincos r16.zw, null, r16.zzzw
            let sc220_sin = sin(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
            let t101 = sc220_sin;
            r16i.z = bitcast<i32>(t101.x);
            r16i.w = bitcast<i32>(t101.y);
            // 221: mad r16.zw, r16.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
            let t102 = vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r16i.z = bitcast<i32>(t102.x);
            r16i.w = bitcast<i32>(t102.y);
            // 222: add r17.xy, r14.xyxx, -r16.xyxx
            let t103 = r14.xy + (-vec2<f32>(bitcast<f32>(r16i.x), r16.y));
            r17i.x = bitcast<i32>(t103.x);
            r17i.y = bitcast<i32>(t103.y);
            // 223: add r16.xz, -r16.zzwz, r17.xxyx
            let t104 = (-vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w))) + vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y));
            r16i.x = bitcast<i32>(t104.x);
            r16i.z = bitcast<i32>(t104.y);
            // 224: dp2 r10.w, r16.xzxx, r16.xzxx
            let t105 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z)), vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z)));
            r10i.w = bitcast<i32>(t105);
            // 225: mul r17.x, r10.w, l(5.00000000e-01)
            let t106 = bitcast<f32>(r10i.w) * 0.5;
            r17i.x = bitcast<i32>(t106);
            // 226: lt r16.xz, r17.x, r15.zzwz
            let t107 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.x)) < vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
            r16i.x = t107.x;
            r16i.z = t107.y;
            // 227: movc r17.z, r16.z, r17.x, r15.w
            r17i.z = select(r15i.w, r17i.x, (r16i.z != i32(0i)));
            // 228: mov r17.y, r15.z
            r17i.y = r15i.z;
            // 229: movc r15.zw, r16.x, r17.xxxy, r17.yyyz
            let t108 = select(r17i.yz, r17i.xy, (r16i.xx != vec2<i32>(0i)));
            r15i.z = t108.x;
            r15i.w = t108.y;
            // 230: iadd r8.w, r8.w, l(1)
            r8i.w = r8i.w + 1i;
            // 231: endloop
        }
        // 232: mov r15.xy, r15.zwzz
        let t109 = r15i.zw;
        r15i.x = t109.x;
        r15i.y = t109.y;
        // 233: iadd r6.z, r6.z, l(1)
        r6i.z = r6i.z + 1i;
        // 234: endloop
    }
    // 235: add r6.z, r15.x, r15.y
    let t110 = bitcast<f32>(r15i.x) + bitcast<f32>(r15i.y);
    r6i.z = bitcast<i32>(t110);
    // 236: mad_sat r6.z, r6.z, l(2.00000000e+00), l(-5.00000000e-01)
    let t111 = saturate(bitcast<f32>(r6i.z) * 2.0 + -0.5);
    r6i.z = bitcast<i32>(t111);
    // 237: mov r8.w, l(8.00000000e+00)
    r8i.w = bitcast<i32>(8.0);
    // 238: mov r10.w, l(0xffffffff)
    r10i.w = -1i;
    // 239: loop
    var guard3 = 0i;
    loop {
        guard3 += 1i;
        if (guard3 > 16i) { break; }
        // 240: ilt r11.w, l(1), r10.w
        r11i.w = select(i32(0i), i32(-1i), 1i < r10i.w);
        // 241: breakp_nz r11.w
        if (r11i.w != 0i) { break; }
        // 242: itof r15.y, r10.w
        let t112 = f32(r10i.w);
        r15i.y = bitcast<i32>(t112);
        // 243: mov r11.w, r8.w
        r11i.w = r8i.w;
        // 244: mov r13.w, l(0xffffffff)
        r13i.w = -1i;
        // 245: loop
        var guard4 = 0i;
        loop {
            guard4 += 1i;
            if (guard4 > 16i) { break; }
            // 246: ilt r15.z, l(1), r13.w
            r15i.z = select(i32(0i), i32(-1i), 1i < r13i.w);
            // 247: breakp_nz r15.z
            if (r15i.z != 0i) { break; }
            // 248: itof r15.x, r13.w
            let t113 = f32(r13i.w);
            r15i.x = bitcast<i32>(t113);
            // 249: add r15.zw, r14.zzzw, r15.xxxy
            let t114 = vec2<f32>(r14.z, bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
            r15i.z = bitcast<i32>(t114.x);
            r15i.w = bitcast<i32>(t114.y);
            // 250: dp2 r16.x, r15.zwzz, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t115 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(127.1, 311.7));
            r16i.x = bitcast<i32>(t115);
            // 251: dp2 r15.z, r15.zwzz, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t116 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(269.5, 183.3));
            r15i.z = bitcast<i32>(t116);
            // 252: sincos r16.x, null, r16.x
            let sc252_sin = sin(bitcast<f32>(r16i.x));
            let t117 = sc252_sin;
            r16i.x = bitcast<i32>(t117);
            // 253: sincos r16.y, null, r15.z
            let sc253_sin = sin(bitcast<f32>(r15i.z));
            r16.y = sc253_sin;
            // 254: mul r15.zw, r16.xxxy, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
            let t118 = vec2<f32>(bitcast<f32>(r16i.x), r16.y) * vec2<f32>(43758.547, 43758.547);
            r15i.z = bitcast<i32>(t118.x);
            r15i.w = bitcast<i32>(t118.y);
            // 255: frc r15.zw, r15.zzzw
            let t119 = fract(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
            r15i.z = bitcast<i32>(t119.x);
            r15i.w = bitcast<i32>(t119.y);
            // 256: mad r15.zw, r15.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28310013e+00, 6.28310013e+00), r4.w
            let t120 = vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r15i.z = bitcast<i32>(t120.x);
            r15i.w = bitcast<i32>(t120.y);
            // 257: sincos r15.zw, null, r15.zzzw
            let sc257_sin = sin(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
            let t121 = sc257_sin;
            r15i.z = bitcast<i32>(t121.x);
            r15i.w = bitcast<i32>(t121.y);
            // 258: mad r15.zw, r15.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
            let t122 = vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r15i.z = bitcast<i32>(t122.x);
            r15i.w = bitcast<i32>(t122.y);
            // 259: add r16.xy, r14.xyxx, -r15.xyxx
            let t123 = r14.xy + (-vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)));
            r16i.x = bitcast<i32>(t123.x);
            r16.y = t123.y;
            // 260: add r15.xz, -r15.zzwz, r16.xxyx
            let t124 = (-vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w))) + vec2<f32>(bitcast<f32>(r16i.x), r16.y);
            r15i.x = bitcast<i32>(t124.x);
            r15i.z = bitcast<i32>(t124.y);
            // 261: dp2 r15.x, r15.xzxx, r15.xzxx
            let t125 = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z)), vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z)));
            r15i.x = bitcast<i32>(t125);
            // 262: mul r15.x, r15.x, l(5.00000000e-01)
            let t126 = bitcast<f32>(r15i.x) * 0.5;
            r15i.x = bitcast<i32>(t126);
            // 263: lt r15.z, r15.x, r11.w
            r15i.z = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) < bitcast<f32>(r11i.w));
            // 264: movc r11.w, r15.z, r15.x, r11.w
            r11i.w = select(r11i.w, r15i.x, (r15i.z != i32(0i)));
            // 265: iadd r13.w, r13.w, l(1)
            r13i.w = r13i.w + 1i;
            // 266: endloop
        }
        // 267: mov r8.w, r11.w
        r8i.w = r11i.w;
        // 268: iadd r10.w, r10.w, l(1)
        r10i.w = r10i.w + 1i;
        // 269: endloop
    }
    // 270: mad r8.w, r8.w, l(-6.00000000e+02), l(3.00000012e-01)
    let t127 = bitcast<f32>(r8i.w) * -600.0 + 0.3;
    r8i.w = bitcast<i32>(t127);
    // 271: max r8.w, r8.w, l(0.00000000e+00)
    let t128 = max(bitcast<f32>(r8i.w), 0.0);
    r8i.w = bitcast<i32>(t128);
    // 272: mov r10.w, l(8.00000000e+00)
    r10i.w = bitcast<i32>(8.0);
    // 273: mov r11.w, l(0xffffffff)
    r11i.w = -1i;
    // 274: loop
    var guard5 = 0i;
    loop {
        guard5 += 1i;
        if (guard5 > 16i) { break; }
        // 275: ilt r13.w, l(1), r11.w
        r13i.w = select(i32(0i), i32(-1i), 1i < r11i.w);
        // 276: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 277: itof r15.y, r11.w
        let t129 = f32(r11i.w);
        r15i.y = bitcast<i32>(t129);
        // 278: mov r13.w, r10.w
        r13i.w = r10i.w;
        // 279: mov r15.z, l(0xffffffff)
        r15i.z = -1i;
        // 280: loop
        var guard6 = 0i;
        loop {
            guard6 += 1i;
            if (guard6 > 16i) { break; }
            // 281: ilt r15.w, l(1), r15.z
            r15i.w = select(i32(0i), i32(-1i), 1i < r15i.z);
            // 282: breakp_nz r15.w
            if (r15i.w != 0i) { break; }
            // 283: itof r15.x, r15.z
            let t130 = f32(r15i.z);
            r15i.x = bitcast<i32>(t130);
            // 284: add r16.xy, r14.zwzz, r15.xyxx
            let t131 = vec2<f32>(r14.z, bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
            r16i.x = bitcast<i32>(t131.x);
            r16.y = t131.y;
            // 285: dp2 r15.w, r16.xyxx, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t132 = dot(vec2<f32>(bitcast<f32>(r16i.x), r16.y), vec2<f32>(127.1, 311.7));
            r15i.w = bitcast<i32>(t132);
            // 286: dp2 r16.x, r16.xyxx, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t133 = dot(vec2<f32>(bitcast<f32>(r16i.x), r16.y), vec2<f32>(269.5, 183.3));
            r16i.x = bitcast<i32>(t133);
            // 287: sincos r17.x, null, r15.w
            let sc287_sin = sin(bitcast<f32>(r15i.w));
            let t134 = sc287_sin;
            r17i.x = bitcast<i32>(t134);
            // 288: sincos r17.y, null, r16.x
            let sc288_sin = sin(bitcast<f32>(r16i.x));
            let t135 = sc288_sin;
            r17i.y = bitcast<i32>(t135);
            // 289: mul r16.xy, r17.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
            let t136 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) * vec2<f32>(43758.547, 43758.547);
            r16i.x = bitcast<i32>(t136.x);
            r16.y = t136.y;
            // 290: frc r16.xy, r16.xyxx
            let t137 = fract(vec2<f32>(bitcast<f32>(r16i.x), r16.y));
            r16i.x = bitcast<i32>(t137.x);
            r16.y = t137.y;
            // 291: mad r16.xy, r16.xyxx, l(6.28310013e+00, 6.28310013e+00, 0.00000000e+00, 0.00000000e+00), r4.w
            let t138 = vec2<f32>(bitcast<f32>(r16i.x), r16.y) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r16i.x = bitcast<i32>(t138.x);
            r16.y = t138.y;
            // 292: sincos r16.xy, null, r16.xyxx
            let sc292_sin = sin(vec2<f32>(bitcast<f32>(r16i.x), r16.y));
            let t139 = sc292_sin;
            r16i.x = bitcast<i32>(t139.x);
            r16.y = t139.y;
            // 293: mad r16.xy, r16.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
            let t140 = vec2<f32>(bitcast<f32>(r16i.x), r16.y) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r16i.x = bitcast<i32>(t140.x);
            r16.y = t140.y;
            // 294: add r15.xw, r14.xxxy, -r15.xxxy
            let t141 = r14.xy + (-vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)));
            r15i.x = bitcast<i32>(t141.x);
            r15i.w = bitcast<i32>(t141.y);
            // 295: add r15.xw, -r16.xxxy, r15.xxxw
            let t142 = (-vec2<f32>(bitcast<f32>(r16i.x), r16.y)) + vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t142.x);
            r15i.w = bitcast<i32>(t142.y);
            // 296: dp2 r15.x, r15.xwxx, r15.xwxx
            let t143 = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w)), vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w)));
            r15i.x = bitcast<i32>(t143);
            // 297: mul r15.x, r15.x, l(5.00000000e-01)
            let t144 = bitcast<f32>(r15i.x) * 0.5;
            r15i.x = bitcast<i32>(t144);
            // 298: lt r15.w, r15.x, r13.w
            r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) < bitcast<f32>(r13i.w));
            // 299: movc r13.w, r15.w, r15.x, r13.w
            r13i.w = select(r13i.w, r15i.x, (r15i.w != i32(0i)));
            // 300: iadd r15.z, r15.z, l(1)
            r15i.z = r15i.z + 1i;
            // 301: endloop
        }
        // 302: mov r10.w, r13.w
        r10i.w = r13i.w;
        // 303: iadd r11.w, r11.w, l(1)
        r11i.w = r11i.w + 1i;
        // 304: endloop
    }
    // 305: mad r10.w, r10.w, l(-6.00000000e+02), l(7.50000000e-01)
    let t145 = bitcast<f32>(r10i.w) * -600.0 + 0.75;
    r10i.w = bitcast<i32>(t145);
    // 306: max r10.w, r10.w, l(0.00000000e+00)
    let t146 = max(bitcast<f32>(r10i.w), 0.0);
    r10i.w = bitcast<i32>(t146);
    // 307: mov r11.w, l(8.00000000e+00)
    r11i.w = bitcast<i32>(8.0);
    // 308: mov r13.w, l(0xffffffff)
    r13i.w = -1i;
    // 309: loop
    var guard7 = 0i;
    loop {
        guard7 += 1i;
        if (guard7 > 16i) { break; }
        // 310: ilt r15.x, l(1), r13.w
        r15i.x = select(i32(0i), i32(-1i), 1i < r13i.w);
        // 311: breakp_nz r15.x
        if (r15i.x != 0i) { break; }
        // 312: itof r15.y, r13.w
        let t147 = f32(r13i.w);
        r15i.y = bitcast<i32>(t147);
        // 313: mov r15.z, r11.w
        r15i.z = r11i.w;
        // 314: mov r15.w, l(0xffffffff)
        r15i.w = -1i;
        // 315: loop
        var guard8 = 0i;
        loop {
            guard8 += 1i;
            if (guard8 > 16i) { break; }
            // 316: ilt r16.x, l(1), r15.w
            r16i.x = select(i32(0i), i32(-1i), 1i < r15i.w);
            // 317: breakp_nz r16.x
            if (r16i.x != 0i) { break; }
            // 318: itof r15.x, r15.w
            let t148 = f32(r15i.w);
            r15i.x = bitcast<i32>(t148);
            // 319: add r16.xy, r14.zwzz, r15.xyxx
            let t149 = vec2<f32>(r14.z, bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
            r16i.x = bitcast<i32>(t149.x);
            r16.y = t149.y;
            // 320: dp2 r16.z, r16.xyxx, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t150 = dot(vec2<f32>(bitcast<f32>(r16i.x), r16.y), vec2<f32>(127.1, 311.7));
            r16i.z = bitcast<i32>(t150);
            // 321: dp2 r16.x, r16.xyxx, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t151 = dot(vec2<f32>(bitcast<f32>(r16i.x), r16.y), vec2<f32>(269.5, 183.3));
            r16i.x = bitcast<i32>(t151);
            // 322: sincos r17.xy, null, r16.zxzz
            let sc322_sin = sin(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.x)));
            let t152 = sc322_sin;
            r17i.x = bitcast<i32>(t152.x);
            r17i.y = bitcast<i32>(t152.y);
            // 323: mul r16.xy, r17.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
            let t153 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) * vec2<f32>(43758.547, 43758.547);
            r16i.x = bitcast<i32>(t153.x);
            r16.y = t153.y;
            // 324: frc r16.xy, r16.xyxx
            let t154 = fract(vec2<f32>(bitcast<f32>(r16i.x), r16.y));
            r16i.x = bitcast<i32>(t154.x);
            r16.y = t154.y;
            // 325: mad r16.xy, r16.xyxx, l(6.28310013e+00, 6.28310013e+00, 0.00000000e+00, 0.00000000e+00), r4.w
            let t155 = vec2<f32>(bitcast<f32>(r16i.x), r16.y) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r16i.x = bitcast<i32>(t155.x);
            r16.y = t155.y;
            // 326: sincos r16.xy, null, r16.xyxx
            let sc326_sin = sin(vec2<f32>(bitcast<f32>(r16i.x), r16.y));
            let t156 = sc326_sin;
            r16i.x = bitcast<i32>(t156.x);
            r16.y = t156.y;
            // 327: mad r16.xy, r16.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
            let t157 = vec2<f32>(bitcast<f32>(r16i.x), r16.y) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r16i.x = bitcast<i32>(t157.x);
            r16.y = t157.y;
            // 328: add r16.zw, r14.xxxy, -r15.xxxy
            let t158 = r14.xy + (-vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)));
            r16i.z = bitcast<i32>(t158.x);
            r16i.w = bitcast<i32>(t158.y);
            // 329: add r16.xy, -r16.xyxx, r16.zwzz
            let t159 = (-vec2<f32>(bitcast<f32>(r16i.x), r16.y)) + vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t159.x);
            r16.y = t159.y;
            // 330: dp2 r15.x, r16.xyxx, r16.xyxx
            let t160 = dot(vec2<f32>(bitcast<f32>(r16i.x), r16.y), vec2<f32>(bitcast<f32>(r16i.x), r16.y));
            r15i.x = bitcast<i32>(t160);
            // 331: mul r15.x, r15.x, l(5.00000000e-01)
            let t161 = bitcast<f32>(r15i.x) * 0.5;
            r15i.x = bitcast<i32>(t161);
            // 332: lt r16.x, r15.x, r15.z
            r16i.x = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) < bitcast<f32>(r15i.z));
            // 333: movc r15.z, r16.x, r15.x, r15.z
            r15i.z = select(r15i.z, r15i.x, (r16i.x != i32(0i)));
            // 334: iadd r15.w, r15.w, l(1)
            r15i.w = r15i.w + 1i;
            // 335: endloop
        }
        // 336: mov r11.w, r15.z
        r11i.w = r15i.z;
        // 337: iadd r13.w, r13.w, l(1)
        r13i.w = r13i.w + 1i;
        // 338: endloop
    }
    // 339: mad r11.w, r11.w, l(-6.00000000e+02), l(3.00000012e-01)
    let t162 = bitcast<f32>(r11i.w) * -600.0 + 0.3;
    r11i.w = bitcast<i32>(t162);
    // 340: max r11.w, r11.w, l(0.00000000e+00)
    let t163 = max(bitcast<f32>(r11i.w), 0.0);
    r11i.w = bitcast<i32>(t163);
    // 341: min r8.w, r6.z, r8.w
    let t164 = min(bitcast<f32>(r6i.z), bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t164);
    // 342: add r10.w, r10.w, r11.w
    let t165 = bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t165);
    // 343: min r10.w, r10.w, l(1.00000000e+00)
    let t166 = min(bitcast<f32>(r10i.w), 1.0);
    r10i.w = bitcast<i32>(t166);
    // 344: min r10.w, r6.z, r10.w
    let t167 = min(bitcast<f32>(r6i.z), bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t167);
    // 345: add r8.w, r8.w, -r10.w
    let t168 = bitcast<f32>(r8i.w) + (-bitcast<f32>(r10i.w));
    r8i.w = bitcast<i32>(t168);
    // 346: mul r8.w, r8.w, l(3.00000000e+00)
    let t169 = bitcast<f32>(r8i.w) * 3.0;
    r8i.w = bitcast<i32>(t169);
    // 347: mad r0.z, -r0.z, cb3[25].w, l(1.00000000e+00)
    let t170 = (-bitcast<f32>(r0i.z)) * m.color2.w + 1.0;
    r0i.z = bitcast<i32>(t170);
    // 348: mul r8.w, r0.z, r8.w
    let t171 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.w);
    r8i.w = bitcast<i32>(t171);
    // 349: mul r15.x, r8.w, cb3[21].w
    let t172 = bitcast<f32>(r8i.w) * m.ext[21].w;
    r15i.x = bitcast<i32>(t172);
    // 350: mov r8.w, l(8.00000000e+00)
    r8i.w = bitcast<i32>(8.0);
    // 351: mov r11.w, l(0xffffffff)
    r11i.w = -1i;
    // 352: loop
    var guard9 = 0i;
    loop {
        guard9 += 1i;
        if (guard9 > 16i) { break; }
        // 353: ilt r13.w, l(1), r11.w
        r13i.w = select(i32(0i), i32(-1i), 1i < r11i.w);
        // 354: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 355: itof r16.y, r11.w
        r16.y = f32(r11i.w);
        // 356: mov r13.w, r8.w
        r13i.w = r8i.w;
        // 357: mov r16.z, l(0xffffffff)
        r16i.z = -1i;
        // 358: loop
        var guard10 = 0i;
        loop {
            guard10 += 1i;
            if (guard10 > 16i) { break; }
            // 359: ilt r16.w, l(1), r16.z
            r16i.w = select(i32(0i), i32(-1i), 1i < r16i.z);
            // 360: breakp_nz r16.w
            if (r16i.w != 0i) { break; }
            // 361: itof r16.x, r16.z
            let t173 = f32(r16i.z);
            r16i.x = bitcast<i32>(t173);
            // 362: add r17.xy, r14.zwzz, r16.xyxx
            let t174 = vec2<f32>(r14.z, bitcast<f32>(r14i.w)) + vec2<f32>(bitcast<f32>(r16i.x), r16.y);
            r17i.x = bitcast<i32>(t174.x);
            r17i.y = bitcast<i32>(t174.y);
            // 363: dp2 r16.w, r17.xyxx, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t175 = dot(vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)), vec2<f32>(127.1, 311.7));
            r16i.w = bitcast<i32>(t175);
            // 364: dp2 r17.x, r17.xyxx, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t176 = dot(vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)), vec2<f32>(269.5, 183.3));
            r17i.x = bitcast<i32>(t176);
            // 365: sincos r18.x, null, r16.w
            let sc365_sin = sin(bitcast<f32>(r16i.w));
            r18.x = sc365_sin;
            // 366: sincos r18.y, null, r17.x
            let sc366_sin = sin(bitcast<f32>(r17i.x));
            r18.y = sc366_sin;
            // 367: mul r17.xy, r18.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
            let t177 = r18.xy * vec2<f32>(43758.547, 43758.547);
            r17i.x = bitcast<i32>(t177.x);
            r17i.y = bitcast<i32>(t177.y);
            // 368: frc r17.xy, r17.xyxx
            let t178 = fract(vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)));
            r17i.x = bitcast<i32>(t178.x);
            r17i.y = bitcast<i32>(t178.y);
            // 369: mad r17.xy, r17.xyxx, l(6.28310013e+00, 6.28310013e+00, 0.00000000e+00, 0.00000000e+00), r4.w
            let t179 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) * vec2<f32>(6.2831, 6.2831) + r4.ww;
            r17i.x = bitcast<i32>(t179.x);
            r17i.y = bitcast<i32>(t179.y);
            // 370: sincos r17.xy, null, r17.xyxx
            let sc370_sin = sin(vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)));
            let t180 = sc370_sin;
            r17i.x = bitcast<i32>(t180.x);
            r17i.y = bitcast<i32>(t180.y);
            // 371: mad r17.xy, r17.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
            let t181 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r17i.x = bitcast<i32>(t181.x);
            r17i.y = bitcast<i32>(t181.y);
            // 372: add r16.xw, r14.xxxy, -r16.xxxy
            let t182 = r14.xy + (-vec2<f32>(bitcast<f32>(r16i.x), r16.y));
            r16i.x = bitcast<i32>(t182.x);
            r16i.w = bitcast<i32>(t182.y);
            // 373: add r16.xw, -r17.xxxy, r16.xxxw
            let t183 = (-vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y))) + vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t183.x);
            r16i.w = bitcast<i32>(t183.y);
            // 374: dp2 r16.x, r16.xwxx, r16.xwxx
            let t184 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)), vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)));
            r16i.x = bitcast<i32>(t184);
            // 375: mul r16.x, r16.x, l(5.00000000e-01)
            let t185 = bitcast<f32>(r16i.x) * 0.5;
            r16i.x = bitcast<i32>(t185);
            // 376: lt r16.w, r16.x, r13.w
            r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) < bitcast<f32>(r13i.w));
            // 377: movc r13.w, r16.w, r16.x, r13.w
            r13i.w = select(r13i.w, r16i.x, (r16i.w != i32(0i)));
            // 378: iadd r16.z, r16.z, l(1)
            r16i.z = r16i.z + 1i;
            // 379: endloop
        }
        // 380: mov r8.w, r13.w
        r8i.w = r13i.w;
        // 381: iadd r11.w, r11.w, l(1)
        r11i.w = r11i.w + 1i;
        // 382: endloop
    }
    // 383: mad r4.w, r8.w, l(-6.00000000e+02), l(3.00000012e-01)
    r4.w = bitcast<f32>(r8i.w) * -600.0 + 0.3;
    // 384: max r4.w, r4.w, l(0.00000000e+00)
    r4.w = max(r4.w, 0.0);
    // 385: min r4.w, r4.w, r6.z
    r4.w = min(r4.w, bitcast<f32>(r6i.z));
    // 386: add r4.w, -r10.w, r4.w
    r4.w = (-bitcast<f32>(r10i.w)) + r4.w;
    // 387: mul r4.w, r4.w, l(3.00000000e+00)
    r4.w = r4.w * 3.0;
    // 388: mul r4.w, r0.z, r4.w
    r4.w = bitcast<f32>(r0i.z) * r4.w;
    // 389: mul r15.y, r4.w, cb3[21].w
    let t186 = r4.w * m.ext[21].w;
    r15i.y = bitcast<i32>(t186);
    // 390: mov r15.zw, l(0, 0, 0, 0)
    let t187 = vec2<i32>(0i, 0i);
    r15i.z = t187.x;
    r15i.w = t187.y;
    // 391: add r14.xyzw, -r15.xyzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t188 = (-vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w))) + vec4<f32>(0.0, 0.0, 1.0, 1.0);
    r14.x = t188.x;
    r14.y = t188.y;
    r14.z = t188.z;
    r14i.w = bitcast<i32>(t188.w);
    // 392: mul r4.w, r0.z, r10.w
    r4.w = bitcast<f32>(r0i.z) * bitcast<f32>(r10i.w);
    // 393: mul r4.w, r4.w, cb3[21].w
    r4.w = r4.w * m.ext[21].w;
    // 394: add r14.xyzw, -r9.xyww, r14.xyzw
    let t189 = (-r9.xyww) + vec4<f32>(r14.x, r14.y, r14.z, bitcast<f32>(r14i.w));
    r14.x = t189.x;
    r14.y = t189.y;
    r14.z = t189.z;
    r14i.w = bitcast<i32>(t189.w);
    // 395: mad r15.xyz, r4.w, r14.xywx, r9.xywx
    let t190 = r4.www * vec3<f32>(r14.x, r14.y, bitcast<f32>(r14i.w)) + r9.xyw;
    r15i.x = bitcast<i32>(t190.x);
    r15i.y = bitcast<i32>(t190.y);
    r15i.z = bitcast<i32>(t190.z);
    // 396: dp3 r16.x, r3.xyzx, r15.xyzx
    let t191 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = bitcast<i32>(t191);
    // 397: dp3 r16.y, r4.xyzx, r15.xyzx
    r16.y = dot(r4.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    // 398: dp3 r16.z, r5.xyzx, r15.xyzx
    let t192 = dot(r5.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.z = bitcast<i32>(t192);
    // 399: dp3 r6.z, r16.xyzx, r16.xyzx
    let t193 = dot(vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)));
    r6i.z = bitcast<i32>(t193);
    // 400: rsq r6.z, r6.z
    let t194 = inverseSqrt(bitcast<f32>(r6i.z));
    r6i.z = bitcast<i32>(t194);
    // 401: mul r15.xyz, r6.z, r16.xyzx
    let t195 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z));
    r15i.x = bitcast<i32>(t195.x);
    r15i.y = bitcast<i32>(t195.y);
    r15i.z = bitcast<i32>(t195.z);
    // 402: dp3 r6.z, r13.xyzx, r15.xyzx
    let t196 = dot(r13.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r6i.z = bitcast<i32>(t196);
    // 403: mad r13.xyz, r12.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r2.xyzx
    let t197 = r12.xyz * vec3<f32>(0.1, 0.1, 0.1) + r2.xyz;
    r13.x = t197.x;
    r13.y = t197.y;
    r13.z = t197.z;
    // 404: dp3 r8.w, r13.xyzx, r13.xyzx
    let t198 = dot(r13.xyz, r13.xyz);
    r8i.w = bitcast<i32>(t198);
    // 405: max r8.w, r8.w, l(1.17549435e-38)
    let t199 = max(bitcast<f32>(r8i.w), 1.1754944e-38);
    r8i.w = bitcast<i32>(t199);
    // 406: rsq r8.w, r8.w
    let t200 = inverseSqrt(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t200);
    // 407: mul r13.xyz, r8.w, r13.xyzx
    let t201 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r13.xyz;
    r13.x = t201.x;
    r13.y = t201.y;
    r13.z = t201.z;
    // 408: dp3 r8.w, r13.xyzx, r15.xyzx
    let t202 = dot(r13.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r8i.w = bitcast<i32>(t202);
    // 409: add r6.z, r6.z, l(-9.49999988e-01)
    let t203 = bitcast<f32>(r6i.z) + -0.95;
    r6i.z = bitcast<i32>(t203);
    // 410: mul_sat r6.z, r6.z, l(3.00000000e+00)
    let t204 = saturate(bitcast<f32>(r6i.z) * 3.0);
    r6i.z = bitcast<i32>(t204);
    // 411: mad_sat r8.w, r8.w, l(-3.00000012e-01), l(1.50000006e-01)
    let t205 = saturate(bitcast<f32>(r8i.w) * -0.3 + 0.15);
    r8i.w = bitcast<i32>(t205);
    // 412: max r6.z, r6.z, r8.w
    let t206 = max(bitcast<f32>(r6i.z), bitcast<f32>(r8i.w));
    r6i.z = bitcast<i32>(t206);
    // 413: mul r8.w, r6.z, cb3[21].w
    let t207 = bitcast<f32>(r6i.z) * m.ext[21].w;
    r8i.w = bitcast<i32>(t207);
    // 414: mul r8.w, r8.w, l(5.00000000e-01)
    let t208 = bitcast<f32>(r8i.w) * 0.5;
    r8i.w = bitcast<i32>(t208);
    // 415: mad r13.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t209 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r13.x = t209.x;
    r13.y = t209.y;
    r13.z = t209.z;
    // 416: mul r13.xyz, r6.z, r13.xyzx
    let t210 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r13.xyz;
    r13.x = t210.x;
    r13.y = t210.y;
    r13.z = t210.z;
    // 417: min r6.z, r4.w, cb3[21].w
    let t211 = min(r4.w, m.ext[21].w);
    r6i.z = bitcast<i32>(t211);
    // 418: max r6.z, r6.z, cb3[23].z
    let t212 = max(bitcast<f32>(r6i.z), m.ext[23].z);
    r6i.z = bitcast<i32>(t212);
    // 419: mad r13.xyz, r13.xyzx, r0.z, -r8.w
    let t213 = r13.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + (-vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)));
    r13.x = t213.x;
    r13.y = t213.y;
    r13.z = t213.z;
    // 420: mad r13.xyz, r6.z, r13.xyzx, r8.w
    let t214 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r13.xyz + vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w));
    r13.x = t214.x;
    r13.y = t214.y;
    r13.z = t214.z;
    // 421: mad r16.xy, v5.xyxx, cb3[9].xyxx, cb3[9].zwzz
    let t215 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r16i.x = bitcast<i32>(t215.x);
    r16.y = t215.y;
    // 422: sample_indexable(texture2d) r16.xyzw, r16.xyxx, t5.xyzw, s7
    let t216 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r16i.x), r16.y), vec4<f32>(0.0)).xyzw;
    r16i.x = bitcast<i32>(t216.x);
    r16.y = t216.y;
    r16i.z = bitcast<i32>(t216.z);
    r16i.w = bitcast<i32>(t216.w);
    // 423: add r16.xyz, r16.xyzx, -cb3[10].xyzx
    let t217 = vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)) + (-m.ext[10].xyz);
    r16i.x = bitcast<i32>(t217.x);
    r16.y = t217.y;
    r16i.z = bitcast<i32>(t217.z);
    // 424: mad r16.xyz, r16.w, r16.xyzx, cb3[10].xyzx
    let t218 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)) + m.ext[10].xyz;
    r16i.x = bitcast<i32>(t218.x);
    r16.y = t218.y;
    r16i.z = bitcast<i32>(t218.z);
    // 425: mad r17.xy, cb3[25].z, l(2.70000011e-01, 2.70000011e-01, 0.00000000e+00, 0.00000000e+00), l(5.40000021e-01, 4.00000215e-02, 0.00000000e+00, 0.00000000e+00)
    let t219 = m.color2.zz * vec2<f32>(0.27, 0.27) + vec2<f32>(0.54, 0.04000002);
    r17i.x = bitcast<i32>(t219.x);
    r17i.y = bitcast<i32>(t219.y);
    // 426: add r17.zw, v5.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t220 = v5.zw + vec2<f32>(-0.5, -0.5);
    r17i.z = bitcast<i32>(t220.x);
    r17i.w = bitcast<i32>(t220.y);
    // 427: dp2 r0.z, r17.zwzz, r17.zwzz
    let t221 = dot(vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r0i.z = bitcast<i32>(t221);
    // 428: sqrt r0.z, r0.z
    let t222 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t222);
    // 429: add r0.z, r0.z, l(1.50000006e-01)
    let t223 = bitcast<f32>(r0i.z) + 0.15;
    r0i.z = bitcast<i32>(t223);
    // 430: mad_sat r0.z, r0.z, l(6.06060600e+00), l(-1.00000000e+00)
    let t224 = saturate(bitcast<f32>(r0i.z) * 6.060606 + -1.0);
    r0i.z = bitcast<i32>(t224);
    // 431: mad r6.z, r17.x, l(-2.00000000e+00), l(2.00000000e+00)
    let t225 = bitcast<f32>(r17i.x) * -2.0 + 2.0;
    r6i.z = bitcast<i32>(t225);
    // 432: mad r17.xy, v5.zwzz, r6.z, r17.y
    let t226 = v5.zw * vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.y));
    r17i.x = bitcast<i32>(t226.x);
    r17i.y = bitcast<i32>(t226.y);
    // 433: add r17.xy, r17.xyxx, -v5.zwzz
    let t227 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) + (-v5.zw);
    r17i.x = bitcast<i32>(t227.x);
    r17i.y = bitcast<i32>(t227.y);
    // 434: mad r17.xy, r0.z, r17.xyxx, v5.zwzz
    let t228 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) + v5.zw;
    r17i.x = bitcast<i32>(t228.x);
    r17i.y = bitcast<i32>(t228.y);
    // 435: sample_indexable(texture2d) r17.xyz, r17.xyxx, t6.xywz, s8
    let t229 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)), vec4<f32>(0.0)).xyw;
    r17i.x = bitcast<i32>(t229.x);
    r17i.y = bitcast<i32>(t229.y);
    r17i.z = bitcast<i32>(t229.z);
    // 436: add r18.xyz, -r16.xyzx, cb3[8].xyzx
    let t230 = (-vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z))) + m.ext[8].xyz;
    r18.x = t230.x;
    r18.y = t230.y;
    r18.z = t230.z;
    // 437: mad r18.xyz, r17.x, r18.xyzx, r16.xyzx
    let t231 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.x), bitcast<f32>(r17i.x)) * r18.xyz + vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z));
    r18.x = t231.x;
    r18.y = t231.y;
    r18.z = t231.z;
    // 438: mul r19.xyz, cb3[7].xyzx, cb3[8].xyzx
    let t232 = m.ext[7].xyz * m.ext[8].xyz;
    r19.x = t232.x;
    r19.y = t232.y;
    r19.z = t232.z;
    // 439: mad r19.xyz, r19.xyzx, r18.xyzx, -r18.xyzx
    let t233 = r19.xyz * r18.xyz + (-r18.xyz);
    r19.x = t233.x;
    r19.y = t233.y;
    r19.z = t233.z;
    // 440: mad_sat r17.xyw, r17.y, r19.xyxz, r18.xyxz
    let t234 = saturate(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.y), bitcast<f32>(r17i.y)) * r19.xyz + r18.xyz);
    r17i.x = bitcast<i32>(t234.x);
    r17i.y = bitcast<i32>(t234.y);
    r17i.w = bitcast<i32>(t234.z);
    // 441: mul r0.z, r17.z, cb3[8].w
    let t235 = bitcast<f32>(r17i.z) * m.ext[8].w;
    r0i.z = bitcast<i32>(t235);
    // 442: add r6.z, -v9.x, l(1.00000000e+00)
    let t236 = (-v9.x) + 1.0;
    r6i.z = bitcast<i32>(t236);
    // 443: mul r0.z, r0.z, r6.z
    let t237 = bitcast<f32>(r0i.z) * bitcast<f32>(r6i.z);
    r0i.z = bitcast<i32>(t237);
    // 444: add r17.xyz, -r16.xyzx, r17.xywx
    let t238 = (-vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t238.x);
    r17i.y = bitcast<i32>(t238.y);
    r17i.z = bitcast<i32>(t238.z);
    // 445: mad r17.xyz, r0.z, r17.xyzx, r16.xyzx
    let t239 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z));
    r17i.x = bitcast<i32>(t239.x);
    r17i.y = bitcast<i32>(t239.y);
    r17i.z = bitcast<i32>(t239.z);
    // 446: dp3 r0.z, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t240 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t240);
    // 447: add r18.xyz, -r17.xyzx, r0.z
    let t241 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r18.x = t241.x;
    r18.y = t241.y;
    r18.z = t241.z;
    // 448: mad r17.xyz, r18.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00), r17.xyzx
    let t242 = r18.xyz * vec3<f32>(0.15, 0.15, 0.15) + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t242.x);
    r17i.y = bitcast<i32>(t242.y);
    r17i.z = bitcast<i32>(t242.z);
    // 449: mad r8.xyz, r8.xyzx, cb3[11].xyzx, -r17.xyzx
    let t243 = r8.xyz * m.ext[11].xyz + (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r8.x = t243.x;
    r8.y = t243.y;
    r8.z = t243.z;
    // 450: mad r8.xyz, r7.w, r8.xyzx, r17.xyzx
    let t244 = r7.www * r8.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r8.x = t244.x;
    r8.y = t244.y;
    r8.z = t244.z;
    // 451: mul r0.z, r1.w, cb3[6].w
    let t245 = bitcast<f32>(r1i.w) * m.ext[6].w;
    r0i.z = bitcast<i32>(t245);
    // 452: add r17.xyz, -r8.xyzx, cb3[6].xyzx
    let t246 = (-r8.xyz) + m.ext[6].xyz;
    r17i.x = bitcast<i32>(t246.x);
    r17i.y = bitcast<i32>(t246.y);
    r17i.z = bitcast<i32>(t246.z);
    // 453: mad r8.xyz, r0.z, r17.xyzx, r8.xyzx
    let t247 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + r8.xyz;
    r8.x = t247.x;
    r8.y = t247.y;
    r8.z = t247.z;
    // 454: dp3 r0.z, r16.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t248 = dot(vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r0i.z = bitcast<i32>(t248);
    // 455: sqrt r0.z, r0.z
    let t249 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t249);
    // 456: mad r0.z, r0.z, l(5.00000000e-01), l(-3.00000012e-01)
    let t250 = bitcast<f32>(r0i.z) * 0.5 + -0.3;
    r0i.z = bitcast<i32>(t250);
    // 457: add_sat r16.xyz, r0.z, cb3[12].xyzx
    let t251 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.ext[12].xyz);
    r16i.x = bitcast<i32>(t251.x);
    r16.y = t251.y;
    r16i.z = bitcast<i32>(t251.z);
    // 458: mad r17.xy, v5.xyxx, cb3[0].xyxx, cb3[0].zwzz
    let t252 = v5.xy * m.ext[0].xy + m.ext[0].zw;
    r17i.x = bitcast<i32>(t252.x);
    r17i.y = bitcast<i32>(t252.y);
    // 459: sample_indexable(texture2d) r17.xy, r17.xyxx, t7.yzxw, s1
    let t253 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)), vec4<f32>(0.0)).yz;
    r17i.x = bitcast<i32>(t253.x);
    r17i.y = bitcast<i32>(t253.y);
    // 460: mul r0.z, r17.y, cb3[24].w
    let t254 = bitcast<f32>(r17i.y) * m.color1.w;
    r0i.z = bitcast<i32>(t254);
    // 461: mul r0.z, r0.z, cb3[12].w
    let t255 = bitcast<f32>(r0i.z) * m.ext[12].w;
    r0i.z = bitcast<i32>(t255);
    // 462: add r16.xyz, -r8.xyzx, r16.xyzx
    let t256 = (-r8.xyz) + vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t256.x);
    r16.y = t256.y;
    r16i.z = bitcast<i32>(t256.z);
    // 463: mad r8.xyz, r0.z, r16.xyzx, r8.xyzx
    let t257 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)) + r8.xyz;
    r8.x = t257.x;
    r8.y = t257.y;
    r8.z = t257.z;
    // 464: ne r0.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[24].y
    r0i.z = select(i32(0i), i32(-1i), 0.0 != m.color1.y);
    // 465: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 466: mul r0.z, r0.z, cb3[24].z
    let t258 = bitcast<f32>(r0i.z) * m.color1.z;
    r0i.z = bitcast<i32>(t258);
    // 467: mul r0.z, r0.z, r17.x
    let t259 = bitcast<f32>(r0i.z) * bitcast<f32>(r17i.x);
    r0i.z = bitcast<i32>(t259);
    // 468: mul r16.xy, r0.z, l(1.50000000e+00, 2.25000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t260 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(1.5, 2.25);
    r16i.x = bitcast<i32>(t260.x);
    r16.y = t260.y;
    // 469: add r17.xyz, r2.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t261 = r2.xyz + vec3<f32>(0.0, 0.36, -0.03);
    r17i.x = bitcast<i32>(t261.x);
    r17i.y = bitcast<i32>(t261.y);
    r17i.z = bitcast<i32>(t261.z);
    // 470: dp3 r0.z, r17.xyzx, r17.xyzx
    let t262 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r0i.z = bitcast<i32>(t262);
    // 471: rsq r0.z, r0.z
    let t263 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t263);
    // 472: mul r17.xyz, r0.z, r17.xyzx
    let t264 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t264.x);
    r17i.y = bitcast<i32>(t264.y);
    r17i.z = bitcast<i32>(t264.z);
    // 473: dp3 r0.z, r17.xyzx, r10.xyzx
    let t265 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), r10.xyz);
    r0i.z = bitcast<i32>(t265);
    // 474: add r0.z, r0.z, l(1.00000000e+00)
    let t266 = bitcast<f32>(r0i.z) + 1.0;
    r0i.z = bitcast<i32>(t266);
    // 475: mad_sat r17.y, r0.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t267 = saturate(bitcast<f32>(r0i.z) * -0.5 + 1.0);
    r17i.y = bitcast<i32>(t267);
    // 476: mul r0.z, r17.y, cb3[18].w
    let t268 = bitcast<f32>(r17i.y) * m.ext[18].w;
    r0i.z = bitcast<i32>(t268);
    // 477: max r0.z, r0.z, r16.x
    let t269 = max(bitcast<f32>(r0i.z), bitcast<f32>(r16i.x));
    r0i.z = bitcast<i32>(t269);
    // 478: add r16.xzw, cb3[18].xxyz, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t270 = m.ext[18].xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t270.x);
    r16i.z = bitcast<i32>(t270.y);
    r16i.w = bitcast<i32>(t270.z);
    // 479: mad r16.xzw, r0.z, r16.xxzw, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t271 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t271.x);
    r16i.z = bitcast<i32>(t271.y);
    r16i.w = bitcast<i32>(t271.z);
    // 480: mad r18.xy, cb3[5].zwzz, v5.xyxx, cb3[5].xyxx
    let t272 = m.ext[5].zw * v5.xy + m.ext[5].xy;
    r18.x = t272.x;
    r18.y = t272.y;
    // 481: sample_indexable(texture2d) r17.zw, r18.xyxx, t8.zwxy, s9
    let t273 = ac_sample(liquid_tex, 13u, r18.xy, vec4<f32>(0.0)).xy;
    r17i.z = bitcast<i32>(t273.x);
    r17i.w = bitcast<i32>(t273.y);
    // 482: add r19.xy, r17.wzww, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t274 = vec2<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.z)) + vec2<f32>(-0.1, -0.1);
    r19.x = t274.x;
    r19.y = t274.y;
    // 483: add_sat r19.xy, r19.xyxx, r19.xyxx
    let t275 = saturate(r19.xy + r19.xy);
    r19.x = t275.x;
    r19.y = t275.y;
    // 484: mad r19.zw, r19.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t276 = r19.xy * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r19.z = t276.x;
    r19.w = t276.y;
    // 485: mul r19.xy, r19.xyxx, r19.xyxx
    let t277 = r19.xy * r19.xy;
    r19.x = t277.x;
    r19.y = t277.y;
    // 486: add_sat r20.xyz, cb3[23].wyxw, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t278 = saturate(m.ext[23].wyx + vec3<f32>(-1.0, -1.0, -1.0));
    r20.x = t278.x;
    r20.y = t278.y;
    r20.z = t278.z;
    // 487: mul r19.xy, r19.xyxx, r19.zwzz
    let t279 = r19.xy * r19.zw;
    r19.x = t279.x;
    r19.y = t279.y;
    // 488: mad r19.zw, v5.xxxy, cb3[4].xxxy, cb3[4].zzzw
    let t280 = v5.xy * m.ext[4].xy + m.ext[4].zw;
    r19.z = t280.x;
    r19.w = t280.y;
    // 489: sample_indexable(texture2d) r21.xyz, r19.zwzz, t9.xyzw, s10
    let t281 = ac_sample(over7_tex, 11u, r19.zw, vec4<f32>(0.0)).xyz;
    r21.x = t281.x;
    r21.y = t281.y;
    r21.z = t281.z;
    // 490: max r22.xyz, r21.zzyz, r21.yxxy
    let t282 = max(r21.zzy, r21.yxx);
    r22.x = t282.x;
    r22.y = t282.y;
    r22.z = t282.z;
    // 491: add_sat r22.xyz, r21.xyzx, -r22.xyzx
    let t283 = saturate(r21.xyz + (-r22.xyz));
    r22.x = t283.x;
    r22.y = t283.y;
    r22.z = t283.z;
    // 492: min r19.zw, r21.yyyz, r21.xxxy
    let t284 = min(r21.yz, r21.xy);
    r19.z = t284.x;
    r19.w = t284.y;
    // 493: add r19.zw, r19.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000001e-01, -1.00000001e-01)
    let t285 = r19.zw + vec2<f32>(-0.1, -0.1);
    r19.z = t285.x;
    r19.w = t285.y;
    // 494: mul_sat r19.zw, r19.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.11111116e+00, 1.11111116e+00)
    let t286 = saturate(r19.zw * vec2<f32>(1.1111112, 1.1111112));
    r19.z = t286.x;
    r19.w = t286.y;
    // 495: mov_sat r6.xy, r6.xyxx
    let t287 = saturate(r6.xy);
    r6.x = t287.x;
    r6.y = t287.y;
    // 496: mul r20.xyz, r20.xyzx, r19.x
    let t288 = r20.xyz * r19.xxx;
    r20.x = t288.x;
    r20.y = t288.y;
    r20.z = t288.z;
    // 497: mul r21.xyz, r19.y, cb3[23].wyxw
    let t289 = r19.yyy * m.ext[23].wyx;
    r21.x = t289.x;
    r21.y = t289.y;
    r21.z = t289.z;
    // 498: max r20.xyz, r20.xyzx, r21.xyzx
    let t290 = max(r20.xyz, r21.xyz);
    r20.x = t290.x;
    r20.y = t290.y;
    r20.z = t290.z;
    // 499: min r20.xyz, r22.xyzx, r20.xyzx
    let t291 = min(r22.xyz, r20.xyz);
    r20.x = t291.x;
    r20.y = t291.y;
    r20.z = t291.z;
    // 500: add r0.z, r20.y, r20.x
    let t292 = r20.y + r20.x;
    r0i.z = bitcast<i32>(t292);
    // 501: add r0.z, r20.z, r0.z
    let t293 = r20.z + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t293);
    // 502: mul r6.xy, r6.xyxx, r19.x
    let t294 = r6.xy * r19.xx;
    r6.x = t294.x;
    r6.y = t294.y;
    // 503: mul r19.xy, r19.y, cb3[22].wzww
    let t295 = r19.yy * m.ext[22].wz;
    r19.x = t295.x;
    r19.y = t295.y;
    // 504: max r6.xy, r6.xyxx, r19.xyxx
    let t296 = max(r6.xy, r19.xy);
    r6.x = t296.x;
    r6.y = t296.y;
    // 505: min r6.xy, r19.zwzz, r6.xyxx
    let t297 = min(r19.zw, r6.xy);
    r6.x = t297.x;
    r6.y = t297.y;
    // 506: add r0.z, r0.z, r6.x
    let t298 = bitcast<f32>(r0i.z) + r6.x;
    r0i.z = bitcast<i32>(t298);
    // 507: add r0.z, r6.y, r0.z
    let t299 = r6.y + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t299);
    // 508: min r0.z, r0.z, l(1.00000000e+00)
    let t300 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t300);
    // 509: add r1.w, r0.z, l(-1.00000001e-01)
    let t301 = bitcast<f32>(r0i.z) + -0.1;
    r1i.w = bitcast<i32>(t301);
    // 510: mul_sat r1.w, r1.w, l(1.17647064e+00)
    let t302 = saturate(bitcast<f32>(r1i.w) * 1.1764706);
    r1i.w = bitcast<i32>(t302);
    // 511: mad r6.x, r1.w, l(-2.00000000e+00), l(3.00000000e+00)
    r6.x = bitcast<f32>(r1i.w) * -2.0 + 3.0;
    // 512: mul r1.w, r1.w, r1.w
    let t303 = bitcast<f32>(r1i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t303);
    // 513: mul r1.w, r1.w, r6.x
    let t304 = bitcast<f32>(r1i.w) * r6.x;
    r1i.w = bitcast<i32>(t304);
    // 514: min r1.w, r1.w, l(1.00000000e+00)
    let t305 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t305);
    // 515: mad r6.xyz, r1.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t306 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r6.x = t306.x;
    r6.y = t306.y;
    r6i.z = bitcast<i32>(t306.z);
    // 516: mad r0.z, r0.z, l(2.00000000e+00), l(-3.00000012e-01)
    let t307 = bitcast<f32>(r0i.z) * 2.0 + -0.3;
    r0i.z = bitcast<i32>(t307);
    // 517: add r18.zw, r18.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t308 = r18.xy + vec2<f32>(0.0125, 0.0125);
    r18.z = t308.x;
    r18.w = t308.y;
    // 518: sample_indexable(texture2d) r7.w, r18.zyzz, t8.xzwy, s9
    r7.w = ac_sample(liquid_tex, 13u, r18.zy, vec4<f32>(0.0)).y;
    // 519: add r7.w, -r17.w, r7.w
    r7.w = (-bitcast<f32>(r17i.w)) + r7.w;
    // 520: mul r19.z, r0.z, r7.w
    r19.z = bitcast<f32>(r0i.z) * r7.w;
    // 521: sample_indexable(texture2d) r7.w, r18.xwxx, t8.xzwy, s9
    r7.w = ac_sample(liquid_tex, 13u, r18.xw, vec4<f32>(0.0)).y;
    // 522: add r7.w, -r17.w, r7.w
    r7.w = (-bitcast<f32>(r17i.w)) + r7.w;
    // 523: mul r19.w, r0.z, r7.w
    r19.w = bitcast<f32>(r0i.z) * r7.w;
    // 524: mov r19.xy, l(0, 0, 0, 0)
    let t309 = vec2<f32>(0.0, 0.0);
    r19.x = t309.x;
    r19.y = t309.y;
    // 525: add r18.xyzw, -r19.xyzw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    r18 = (-r19.xyzw) + vec4<f32>(1.0, 1.0, 0.0, 0.0);
    // 526: dp3 r0.z, r18.yzwy, r18.yzwy
    let t310 = dot(r18.yzw, r18.yzw);
    r0i.z = bitcast<i32>(t310);
    // 527: rsq r0.z, r0.z
    let t311 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t311);
    // 528: mad r18.xyzw, r18.xyzw, r0.z, l(-1.00000000e+00, -1.00000000e+00, -0.00000000e+00, -0.00000000e+00)
    r18 = r18.xyzw * vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec4<f32>(-1.0, -1.0, -0.0, -0.0);
    // 529: mad r18.xyzw, r1.w, r18.xyzw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    r18 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.xyzw + vec4<f32>(1.0, 1.0, 0.0, 0.0);
    // 530: dp3 r0.z, r18.yzwy, r18.yzwy
    let t312 = dot(r18.yzw, r18.yzw);
    r0i.z = bitcast<i32>(t312);
    // 531: rsq r0.z, r0.z
    let t313 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t313);
    // 532: mul r18.xyzw, r0.z, r18.xyzw
    r18 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r18.xyzw;
    // 533: dp3 r19.x, r3.zxyz, r18.yzwy
    r19.x = dot(vec3<f32>(r3.z, bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), r18.yzw);
    // 534: dp3 r19.y, r4.zxyz, r18.yzwy
    r19.y = dot(r4.zxy, r18.yzw);
    // 535: dp3 r19.z, r5.zxyz, r18.yzwy
    r19.z = dot(r5.zxy, r18.yzw);
    // 536: dp3 r0.z, r19.xyzx, r2.xyzx
    let t314 = dot(r19.xyz, r2.xyz);
    r0i.z = bitcast<i32>(t314);
    // 537: add r0.z, -r0.z, l(1.00000000e+00)
    let t315 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t315);
    // 538: max r7.w, r0.z, l(9.99999975e-05)
    r7.w = max(bitcast<f32>(r0i.z), 0.0001);
    // 539: mul r8.w, r7.w, r7.w
    let t316 = r7.w * r7.w;
    r8i.w = bitcast<i32>(t316);
    // 540: mul r7.w, r7.w, r8.w
    r7.w = r7.w * bitcast<f32>(r8i.w);
    // 541: mad r7.w, r7.w, l(1.20000000e+01), l(3.00000012e-01)
    r7.w = r7.w * 12.0 + 0.3;
    // 542: mul r19.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r19 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 543: round_ni r20.xyzw, r19.xyzw
    r20 = floor(r19.xyzw);
    // 544: frc r19.xyzw, r19.xyzw
    r19 = fract(r19.xyzw);
    // 545: mul r21.xyzw, r19.xyzw, r19.xyzw
    r21 = r19.xyzw * r19.xyzw;
    // 546: mad r19.xyzw, -r19.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r19 = (-r19.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 547: mul r22.xyzw, r19.xyzw, r21.xyzw
    r22 = r19.xyzw * r21.xyzw;
    // 548: add r23.xyzw, r20.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    r23 = r20.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    // 549: add r24.xyzw, r20.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    r24 = r20.xyzw + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    // 550: dp2 r8.w, r20.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t317 = dot(r20.xy, vec2<f32>(12.9898, 78.233));
    r8i.w = bitcast<i32>(t317);
    // 551: sincos r8.w, null, r8.w
    let sc551_sin = sin(bitcast<f32>(r8i.w));
    let t318 = sc551_sin;
    r8i.w = bitcast<i32>(t318);
    // 552: mul r8.w, r8.w, l(4.37585469e+04)
    let t319 = bitcast<f32>(r8i.w) * 43758.547;
    r8i.w = bitcast<i32>(t319);
    // 553: frc r8.w, r8.w
    let t320 = fract(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t320);
    // 554: dp2 r10.w, r23.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t321 = dot(r23.xy, vec2<f32>(12.9898, 78.233));
    r10i.w = bitcast<i32>(t321);
    // 555: sincos r10.w, null, r10.w
    let sc555_sin = sin(bitcast<f32>(r10i.w));
    let t322 = sc555_sin;
    r10i.w = bitcast<i32>(t322);
    // 556: mul r10.w, r10.w, l(4.37585469e+04)
    let t323 = bitcast<f32>(r10i.w) * 43758.547;
    r10i.w = bitcast<i32>(t323);
    // 557: frc r10.w, r10.w
    let t324 = fract(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t324);
    // 558: dp2 r11.w, r23.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t325 = dot(r23.zw, vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t325);
    // 559: sincos r11.w, null, r11.w
    let sc559_sin = sin(bitcast<f32>(r11i.w));
    let t326 = sc559_sin;
    r11i.w = bitcast<i32>(t326);
    // 560: mul r11.w, r11.w, l(4.37585469e+04)
    let t327 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t327);
    // 561: frc r11.w, r11.w
    let t328 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t328);
    // 562: dp2 r13.w, r24.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t329 = dot(r24.xy, vec2<f32>(12.9898, 78.233));
    r13i.w = bitcast<i32>(t329);
    // 563: sincos r13.w, null, r13.w
    let sc563_sin = sin(bitcast<f32>(r13i.w));
    let t330 = sc563_sin;
    r13i.w = bitcast<i32>(t330);
    // 564: mul r13.w, r13.w, l(4.37585469e+04)
    let t331 = bitcast<f32>(r13i.w) * 43758.547;
    r13i.w = bitcast<i32>(t331);
    // 565: frc r13.w, r13.w
    let t332 = fract(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t332);
    // 566: mad r19.xyzw, -r21.xyzw, r19.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r19 = (-r21.xyzw) * r19.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 567: mul r10.w, r10.w, r22.x
    let t333 = bitcast<f32>(r10i.w) * r22.x;
    r10i.w = bitcast<i32>(t333);
    // 568: mad r8.w, r19.x, r8.w, r10.w
    let t334 = r19.x * bitcast<f32>(r8i.w) + bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t334);
    // 569: mul r10.w, r13.w, r22.x
    let t335 = bitcast<f32>(r13i.w) * r22.x;
    r10i.w = bitcast<i32>(t335);
    // 570: mad r10.w, r19.x, r11.w, r10.w
    let t336 = r19.x * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w);
    r10i.w = bitcast<i32>(t336);
    // 571: mul r10.w, r10.w, r22.y
    let t337 = bitcast<f32>(r10i.w) * r22.y;
    r10i.w = bitcast<i32>(t337);
    // 572: mad r8.w, r19.y, r8.w, r10.w
    let t338 = r19.y * bitcast<f32>(r8i.w) + bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t338);
    // 573: add r21.xyzw, r20.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r21 = r20.zwzw + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    // 574: dp2 r10.w, r20.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t339 = dot(r20.zw, vec2<f32>(12.9898, 78.233));
    r10i.w = bitcast<i32>(t339);
    // 575: sincos r10.w, null, r10.w
    let sc575_sin = sin(bitcast<f32>(r10i.w));
    let t340 = sc575_sin;
    r10i.w = bitcast<i32>(t340);
    // 576: mul r10.w, r10.w, l(4.37585469e+04)
    let t341 = bitcast<f32>(r10i.w) * 43758.547;
    r10i.w = bitcast<i32>(t341);
    // 577: frc r10.w, r10.w
    let t342 = fract(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t342);
    // 578: dp2 r11.w, r24.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t343 = dot(r24.zw, vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t343);
    // 579: sincos r11.w, null, r11.w
    let sc579_sin = sin(bitcast<f32>(r11i.w));
    let t344 = sc579_sin;
    r11i.w = bitcast<i32>(t344);
    // 580: mul r11.w, r11.w, l(4.37585469e+04)
    let t345 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t345);
    // 581: frc r11.w, r11.w
    let t346 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t346);
    // 582: dp2 r13.w, r21.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t347 = dot(r21.xy, vec2<f32>(12.9898, 78.233));
    r13i.w = bitcast<i32>(t347);
    // 583: sincos r13.w, null, r13.w
    let sc583_sin = sin(bitcast<f32>(r13i.w));
    let t348 = sc583_sin;
    r13i.w = bitcast<i32>(t348);
    // 584: mul r13.w, r13.w, l(4.37585469e+04)
    let t349 = bitcast<f32>(r13i.w) * 43758.547;
    r13i.w = bitcast<i32>(t349);
    // 585: frc r13.w, r13.w
    let t350 = fract(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t350);
    // 586: dp2 r15.w, r21.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t351 = dot(r21.zw, vec2<f32>(12.9898, 78.233));
    r15i.w = bitcast<i32>(t351);
    // 587: sincos r15.w, null, r15.w
    let sc587_sin = sin(bitcast<f32>(r15i.w));
    let t352 = sc587_sin;
    r15i.w = bitcast<i32>(t352);
    // 588: mul r15.w, r15.w, l(4.37585469e+04)
    let t353 = bitcast<f32>(r15i.w) * 43758.547;
    r15i.w = bitcast<i32>(t353);
    // 589: frc r15.w, r15.w
    let t354 = fract(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t354);
    // 590: mul r11.w, r11.w, r22.z
    let t355 = bitcast<f32>(r11i.w) * r22.z;
    r11i.w = bitcast<i32>(t355);
    // 591: mad r10.w, r19.z, r10.w, r11.w
    let t356 = r19.z * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t356);
    // 592: mul r11.w, r15.w, r22.z
    let t357 = bitcast<f32>(r15i.w) * r22.z;
    r11i.w = bitcast<i32>(t357);
    // 593: mad r11.w, r19.z, r13.w, r11.w
    let t358 = r19.z * bitcast<f32>(r13i.w) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t358);
    // 594: mul r11.w, r11.w, r22.w
    let t359 = bitcast<f32>(r11i.w) * r22.w;
    r11i.w = bitcast<i32>(t359);
    // 595: mad r10.w, r19.w, r10.w, r11.w
    let t360 = r19.w * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t360);
    // 596: mul r10.w, r10.w, l(2.50000000e-01)
    let t361 = bitcast<f32>(r10i.w) * 0.25;
    r10i.w = bitcast<i32>(t361);
    // 597: mad r8.w, r8.w, l(1.25000000e-01), r10.w
    let t362 = bitcast<f32>(r8i.w) * 0.125 + bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t362);
    // 598: mul r17.zw, v5.xxxy, l(0.00000000e+00, 0.00000000e+00, 3.20000000e+01, 3.20000000e+01)
    let t363 = v5.xy * vec2<f32>(32.0, 32.0);
    r17i.z = bitcast<i32>(t363.x);
    r17i.w = bitcast<i32>(t363.y);
    // 599: round_ni r19.xy, r17.zwzz
    let t364 = floor(vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r19.x = t364.x;
    r19.y = t364.y;
    // 600: frc r17.zw, r17.zzzw
    let t365 = fract(vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r17i.z = bitcast<i32>(t365.x);
    r17i.w = bitcast<i32>(t365.y);
    // 601: mul r19.zw, r17.zzzw, r17.zzzw
    let t366 = vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r19.z = t366.x;
    r19.w = t366.y;
    // 602: mad r17.zw, -r17.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t367 = (-vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w))) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r17i.z = bitcast<i32>(t367.x);
    r17i.w = bitcast<i32>(t367.y);
    // 603: mul r20.xy, r17.zwzz, r19.zwzz
    let t368 = vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * r19.zw;
    r20.x = t368.x;
    r20.y = t368.y;
    // 604: add r21.xyzw, r19.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    r21 = r19.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    // 605: add r20.zw, r19.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t369 = r19.xy + vec2<f32>(1.0, 1.0);
    r20.z = t369.x;
    r20.w = t369.y;
    // 606: dp2 r10.w, r19.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t370 = dot(r19.xy, vec2<f32>(12.9898, 78.233));
    r10i.w = bitcast<i32>(t370);
    // 607: sincos r10.w, null, r10.w
    let sc607_sin = sin(bitcast<f32>(r10i.w));
    let t371 = sc607_sin;
    r10i.w = bitcast<i32>(t371);
    // 608: mul r10.w, r10.w, l(4.37585469e+04)
    let t372 = bitcast<f32>(r10i.w) * 43758.547;
    r10i.w = bitcast<i32>(t372);
    // 609: frc r10.w, r10.w
    let t373 = fract(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t373);
    // 610: dp2 r11.w, r21.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t374 = dot(r21.xy, vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t374);
    // 611: sincos r11.w, null, r11.w
    let sc611_sin = sin(bitcast<f32>(r11i.w));
    let t375 = sc611_sin;
    r11i.w = bitcast<i32>(t375);
    // 612: mul r11.w, r11.w, l(4.37585469e+04)
    let t376 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t376);
    // 613: frc r11.w, r11.w
    let t377 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t377);
    // 614: dp2 r13.w, r21.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t378 = dot(r21.zw, vec2<f32>(12.9898, 78.233));
    r13i.w = bitcast<i32>(t378);
    // 615: sincos r13.w, null, r13.w
    let sc615_sin = sin(bitcast<f32>(r13i.w));
    let t379 = sc615_sin;
    r13i.w = bitcast<i32>(t379);
    // 616: mul r13.w, r13.w, l(4.37585469e+04)
    let t380 = bitcast<f32>(r13i.w) * 43758.547;
    r13i.w = bitcast<i32>(t380);
    // 617: frc r13.w, r13.w
    let t381 = fract(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t381);
    // 618: dp2 r15.w, r20.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t382 = dot(r20.zw, vec2<f32>(12.9898, 78.233));
    r15i.w = bitcast<i32>(t382);
    // 619: sincos r15.w, null, r15.w
    let sc619_sin = sin(bitcast<f32>(r15i.w));
    let t383 = sc619_sin;
    r15i.w = bitcast<i32>(t383);
    // 620: mul r15.w, r15.w, l(4.37585469e+04)
    let t384 = bitcast<f32>(r15i.w) * 43758.547;
    r15i.w = bitcast<i32>(t384);
    // 621: frc r15.w, r15.w
    let t385 = fract(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t385);
    // 622: mad r17.zw, -r19.zzzw, r17.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t386 = (-r19.zw) * vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + vec2<f32>(1.0, 1.0);
    r17i.z = bitcast<i32>(t386.x);
    r17i.w = bitcast<i32>(t386.y);
    // 623: mul r11.w, r11.w, r20.x
    let t387 = bitcast<f32>(r11i.w) * r20.x;
    r11i.w = bitcast<i32>(t387);
    // 624: mad r10.w, r17.z, r10.w, r11.w
    let t388 = bitcast<f32>(r17i.z) * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t388);
    // 625: mul r11.w, r15.w, r20.x
    let t389 = bitcast<f32>(r15i.w) * r20.x;
    r11i.w = bitcast<i32>(t389);
    // 626: mad r11.w, r17.z, r13.w, r11.w
    let t390 = bitcast<f32>(r17i.z) * bitcast<f32>(r13i.w) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t390);
    // 627: mul r11.w, r11.w, r20.y
    let t391 = bitcast<f32>(r11i.w) * r20.y;
    r11i.w = bitcast<i32>(t391);
    // 628: mad r10.w, r17.w, r10.w, r11.w
    let t392 = bitcast<f32>(r17i.w) * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t392);
    // 629: mad r8.w, r10.w, l(5.00000000e-01), r8.w
    let t393 = bitcast<f32>(r10i.w) * 0.5 + bitcast<f32>(r8i.w);
    r8i.w = bitcast<i32>(t393);
    // 630: mul r19.xyz, r8.xyzx, r16.xzwx
    let t394 = r8.xyz * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r19.x = t394.x;
    r19.y = t394.y;
    r19.z = t394.z;
    // 631: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 632: mul r8.w, r8.w, l(7.50000000e-01)
    let t395 = bitcast<f32>(r8i.w) * 0.75;
    r8i.w = bitcast<i32>(t395);
    // 633: max r7.w, r7.w, r8.w
    r7.w = max(r7.w, bitcast<f32>(r8i.w));
    // 634: mad r6.xyz, -r8.xyzx, r16.xzwx, r6.xyzx
    let t396 = (-r8.xyz) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t396.x;
    r6.y = t396.y;
    r6i.z = bitcast<i32>(t396.z);
    // 635: mad r6.xyz, r7.w, r6.xyzx, r19.xyzx
    let t397 = r7.www * vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) + r19.xyz;
    r6.x = t397.x;
    r6.y = t397.y;
    r6i.z = bitcast<i32>(t397.z);
    // 636: mul_sat r0.z, r0.z, l(2.40000000e+01)
    let t398 = saturate(bitcast<f32>(r0i.z) * 24.0);
    r0i.z = bitcast<i32>(t398);
    // 637: add r0.z, -r0.z, l(1.00000000e+00)
    let t399 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t399);
    // 638: add_sat r6.xyz, r0.z, r6.xyzx
    let t400 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)));
    r6.x = t400.x;
    r6.y = t400.y;
    r6i.z = bitcast<i32>(t400.z);
    // 639: mad r6.xyz, -r8.xyzx, r16.xzwx, r6.xyzx
    let t401 = (-r8.xyz) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t401.x;
    r6.y = t401.y;
    r6i.z = bitcast<i32>(t401.z);
    // 640: mad r6.xyz, r1.w, r6.xyzx, r19.xyzx
    let t402 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) + r19.xyz;
    r6.x = t402.x;
    r6.y = t402.y;
    r6i.z = bitcast<i32>(t402.z);
    // 641: dp3 r0.z, r2.xyzx, r15.xyzx
    let t403 = dot(r2.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r0i.z = bitcast<i32>(t403);
    // 642: mad r0.z, r0.z, l(-3.00000012e-01), l(8.99999976e-01)
    let t404 = bitcast<f32>(r0i.z) * -0.3 + 0.9;
    r0i.z = bitcast<i32>(t404);
    // 643: mul r7.w, r4.w, l(4.00000000e+00)
    r7.w = r4.w * 4.0;
    // 644: mad r0.z, -r4.w, l(5.00000000e-01), r0.z
    let t405 = (-r4.w) * 0.5 + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t405);
    // 645: add r0.z, r0.z, l(-1.00000000e+00)
    let t406 = bitcast<f32>(r0i.z) + -1.0;
    r0i.z = bitcast<i32>(t406);
    // 646: mad_sat r0.z, r4.w, r0.z, l(1.00000000e+00)
    let t407 = saturate(r4.w * bitcast<f32>(r0i.z) + 1.0);
    r0i.z = bitcast<i32>(t407);
    // 647: mul r15.xy, cb3[21].ywyy, l(8.99999976e-01, 3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t408 = m.ext[21].yw * vec2<f32>(0.9, 0.3);
    r15i.x = bitcast<i32>(t408.x);
    r15i.y = bitcast<i32>(t408.y);
    // 648: max r4.w, r15.y, cb3[23].z
    r4.w = max(bitcast<f32>(r15i.y), m.ext[23].z);
    // 649: mad r15.yzw, r6.xxyz, r0.z, -r6.xxyz
    let t409 = vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + (-vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)));
    r15i.y = bitcast<i32>(t409.x);
    r15i.z = bitcast<i32>(t409.y);
    r15i.w = bitcast<i32>(t409.z);
    // 650: mad r6.xyz, r4.w, r15.yzwy, r6.xyzx
    let t410 = r4.www * vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t410.x;
    r6.y = t410.y;
    r6i.z = bitcast<i32>(t410.z);
    // 651: add_sat r6.xyz, r6.xyzx, r13.xyzx
    let t411 = saturate(vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) + r13.xyz);
    r6.x = t411.x;
    r6.y = t411.y;
    r6i.z = bitcast<i32>(t411.z);
    // 652: mad r6.xyz, r11.xyzx, r2.w, r6.xyzx
    let t412 = r11.xyz * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t412.x;
    r6.y = t412.y;
    r6i.z = bitcast<i32>(t412.z);
    // 653: mad r6.xyz, r6.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t413 = vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r6.x = t413.x;
    r6.y = t413.y;
    r6i.z = bitcast<i32>(t413.z);
    // 654: add r0.z, r6.y, r6.x
    let t414 = r6.y + r6.x;
    r0i.z = bitcast<i32>(t414);
    // 655: add r0.z, r6.z, r0.z
    let t415 = bitcast<f32>(r6i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t415);
    // 656: mad r11.xyz, r0.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t416 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r11.x = t416.x;
    r11.y = t416.y;
    r11.z = t416.z;
    // 657: mad r0.z, r11.x, l(8.50000024e-01), l(1.00000000e+00)
    let t417 = r11.x * 0.85 + 1.0;
    r0i.z = bitcast<i32>(t417);
    // 658: dp3 r4.w, v7.xyzx, v7.xyzx
    r4.w = dot(v7.xyz, v7.xyz);
    // 659: rsq r4.w, r4.w
    r4.w = inverseSqrt(r4.w);
    // 660: mul r13.xyz, r4.w, v7.xyzx
    let t418 = r4.www * v7.xyz;
    r13.x = t418.x;
    r13.y = t418.y;
    r13.z = t418.z;
    // 661: dp3 r8.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t419 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r8i.w = bitcast<i32>(t419);
    // 662: mul_sat r8.w, r8.w, l(1.00000000e+01)
    let t420 = saturate(bitcast<f32>(r8i.w) * 10.0);
    r8i.w = bitcast<i32>(t420);
    // 663: mad r10.w, r8.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t421 = bitcast<f32>(r8i.w) * -2.0 + 3.0;
    r10i.w = bitcast<i32>(t421);
    // 664: mul r8.w, r8.w, r8.w
    let t422 = bitcast<f32>(r8i.w) * bitcast<f32>(r8i.w);
    r8i.w = bitcast<i32>(t422);
    // 665: mul r8.w, r8.w, r10.w
    let t423 = bitcast<f32>(r8i.w) * bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t423);
    // 666: min r8.w, r8.w, l(1.00000000e+00)
    let t424 = min(bitcast<f32>(r8i.w), 1.0);
    r8i.w = bitcast<i32>(t424);
    // 667: mad r15.yzw, cb0[6].xxyz, r0.w, -r2.xxyz
    let t425 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-r2.xyz);
    r15i.y = bitcast<i32>(t425.x);
    r15i.z = bitcast<i32>(t425.y);
    r15i.w = bitcast<i32>(t425.z);
    // 668: mad r15.yzw, r8.w, r15.yyzw, r2.xxyz
    let t426 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + r2.xyz;
    r15i.y = bitcast<i32>(t426.x);
    r15i.z = bitcast<i32>(t426.y);
    r15i.w = bitcast<i32>(t426.z);
    // 669: mad r9.xyzw, r7.w, r14.xyzw, r9.xyzw
    r9 = r7.wwww * vec4<f32>(r14.x, r14.y, r14.z, bitcast<f32>(r14i.w)) + r9.xyzw;
    // 670: mul r14.xyzw, r18.xyzw, r9.xyzw
    let t427 = r18.xyzw * r9.xyzw;
    r14.x = t427.x;
    r14.y = t427.y;
    r14.z = t427.z;
    r14i.w = bitcast<i32>(t427.w);
    // 671: add r9.xy, r14.zwzz, r14.xyxx
    let t428 = vec2<f32>(r14.z, bitcast<f32>(r14i.w)) + r14.xy;
    r9.x = t428.x;
    r9.y = t428.y;
    // 672: mul r9.z, r18.y, r9.w
    r9.z = r18.y * r9.w;
    // 673: dp3 r0.w, r9.xyzx, r9.xyzx
    let t429 = dot(r9.xyz, r9.xyz);
    r0i.w = bitcast<i32>(t429);
    // 674: rsq r0.w, r0.w
    let t430 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t430);
    // 675: mul r9.xyz, r0.w, r9.xyzx
    let t431 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r9.xyz;
    r9.x = t431.x;
    r9.y = t431.y;
    r9.z = t431.z;
    // 676: dp3 r3.x, r3.xyzx, r9.xyzx
    let t432 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), r9.xyz);
    r3i.x = bitcast<i32>(t432);
    // 677: dp3 r3.y, r4.xyzx, r9.xyzx
    let t433 = dot(r4.xyz, r9.xyz);
    r3i.y = bitcast<i32>(t433);
    // 678: dp3 r3.z, r5.xyzx, r9.xyzx
    r3.z = dot(r5.xyz, r9.xyz);
    // 679: dp3 r0.w, r3.xyzx, r3.xyzx
    let t434 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z));
    r0i.w = bitcast<i32>(t434);
    // 680: rsq r0.w, r0.w
    let t435 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t435);
    // 681: mul r9.xyz, r0.w, r3.xyzx
    let t436 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z);
    r9.x = t436.x;
    r9.y = t436.y;
    r9.z = t436.z;
    // 682: dp3 r0.w, r15.yzwy, r9.xyzx
    let t437 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), r9.xyz);
    r0i.w = bitcast<i32>(t437);
    // 683: mov_sat r3.x, r0.w
    let t438 = saturate(bitcast<f32>(r0i.w));
    r3i.x = bitcast<i32>(t438);
    // 684: mad r3.yz, v5.xxyx, cb3[14].xxyx, cb3[14].zzwz
    let t439 = v5.xy * m.ext[14].xy + m.ext[14].zw;
    r3i.y = bitcast<i32>(t439.x);
    r3.z = t439.y;
    // 685: sample_indexable(texture2d) r3.yz, r3.yzyy, t0.zxyw, s2
    let t440 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r3i.y), r3.z), vec4<f32>(0.0)).xy;
    r3i.y = bitcast<i32>(t440.x);
    r3.z = t440.y;
    // 686: add r3.yz, -r3.zzyz, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t441 = (-vec2<f32>(r3.z, bitcast<f32>(r3i.y))) + vec2<f32>(1.0, 1.0);
    r3i.y = bitcast<i32>(t441.x);
    r3.z = t441.y;
    // 687: mad r4.xy, v5.xyxx, cb3[3].xyxx, cb3[3].zwzz
    let t442 = v5.xy * m.ext[3].xy + m.ext[3].zw;
    r4.x = t442.x;
    r4.y = t442.y;
    // 688: sample_indexable(texture2d) r4.x, r4.xyxx, t10.yxzw, s12
    r4.x = ac_sample(line_tex, 3u, r4.xy, vec4<f32>(0.0)).y;
    // 689: max r4.y, cb3[22].x, l(1.00000005e-03)
    r4.y = max(m.ext[22].x, 0.001);
    // 690: min r4.y, r4.y, l(1.00000000e+00)
    r4.y = min(r4.y, 1.0);
    // 691: mad_sat r1.z, r3.y, l(2.00000003e-01), r1.z
    r1.z = saturate(bitcast<f32>(r3i.y) * 0.2 + r1.z);
    // 692: max r1.z, r4.x, r1.z
    r1.z = max(r4.x, r1.z);
    // 693: max r1.z, r1.z, r16.y
    r1.z = max(r1.z, r16.y);
    // 694: mul r3.y, r4.y, r1.z
    let t443 = r4.y * r1.z;
    r3i.y = bitcast<i32>(t443);
    // 695: mul r4.xz, r3.y, cb3[2].zzwz
    let t444 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * m.ext[2].zw;
    r4.x = t444.x;
    r4.z = t444.y;
    // 696: mov_sat r4.xz, r4.xxzx
    let t445 = saturate(r4.xz);
    r4.x = t445.x;
    r4.z = t445.y;
    // 697: add r4.x, -r4.x, l(1.00000000e+00)
    r4.x = (-r4.x) + 1.0;
    // 698: mul r3.x, r3.x, r4.x
    let t446 = bitcast<f32>(r3i.x) * r4.x;
    r3i.x = bitcast<i32>(t446);
    // 699: mul r3.x, r3.x, l(9.52381015e-01)
    let t447 = bitcast<f32>(r3i.x) * 0.952381;
    r3i.x = bitcast<i32>(t447);
    // 700: sample_indexable(texture2d) r3.x, r3.x, t11.yxzw, s11
    let t448 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)), 0.0).y;
    r3i.x = bitcast<i32>(t448);
    // 701: div r1.xy, r1.xyxx, v1.w
    let t449 = r1.xy / v1.ww;
    r1.x = t449.x;
    r1.y = t449.y;
    // 702: add r5.x, -r3.x, l(1.00000000e+00)
    r5.x = (-bitcast<f32>(r3i.x)) + 1.0;
    // 703: mul_sat r5.x, r5.x, r5.w
    r5.x = saturate(r5.x * r5.w);
    // 704: add r5.yz, r5.x, l(0.00000000e+00, -6.99999988e-01, -3.00000012e-01, 0.00000000e+00)
    let t450 = r5.xx + vec2<f32>(-0.7, -0.3);
    r5.y = t450.x;
    r5.z = t450.y;
    // 705: mul_sat r5.yz, r5.yyzy, l(0.00000000e+00, -2.50000024e+00, 2.50000024e+00, 0.00000000e+00)
    let t451 = saturate(r5.yz * vec2<f32>(-2.5000002, 2.5000002));
    r5.y = t451.x;
    r5.z = t451.y;
    // 706: mad r11.xw, r5.yyyz, l(-2.00000000e+00, 0.00000000e+00, 0.00000000e+00, -2.00000000e+00), l(3.00000000e+00, 0.00000000e+00, 0.00000000e+00, 3.00000000e+00)
    let t452 = r5.yz * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r11.x = t452.x;
    r11i.w = bitcast<i32>(t452.y);
    // 707: mul r5.yz, r5.yyzy, r5.yyzy
    let t453 = r5.yz * r5.yz;
    r5.y = t453.x;
    r5.z = t453.y;
    // 708: mul r5.yz, r5.yyzy, r11.xxwx
    let t454 = r5.yz * vec2<f32>(r11.x, bitcast<f32>(r11i.w));
    r5.y = t454.x;
    r5.z = t454.y;
    // 709: min r5.yz, r5.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t455 = min(r5.yz, vec2<f32>(1.0, 1.0));
    r5.y = t455.x;
    r5.z = t455.y;
    // 710: max r7.w, r3.x, r5.y
    r7.w = max(bitcast<f32>(r3i.x), r5.y);
    // 711: mad r14.xyz, r12.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t456 = r12.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r14.x = t456.x;
    r14.y = t456.y;
    r14.z = t456.z;
    // 712: max r14.xyz, r14.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t457 = max(r14.xyz, vec3<f32>(-0.15, -0.15, -0.15));
    r14.x = t457.x;
    r14.y = t457.y;
    r14.z = t457.z;
    // 713: min r14.xyz, r14.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t458 = min(r14.xyz, vec3<f32>(0.15, 0.15, 0.15));
    r14.x = t458.x;
    r14.y = t458.y;
    r14.z = t458.z;
    // 714: add r14.xyz, r2.xyzx, r14.xyzx
    let t459 = r2.xyz + r14.xyz;
    r14.x = t459.x;
    r14.y = t459.y;
    r14.z = t459.z;
    // 715: dp3 r8.w, r14.xyzx, r14.xyzx
    let t460 = dot(r14.xyz, r14.xyz);
    r8i.w = bitcast<i32>(t460);
    // 716: max r8.w, r8.w, l(1.17549435e-38)
    let t461 = max(bitcast<f32>(r8i.w), 1.1754944e-38);
    r8i.w = bitcast<i32>(t461);
    // 717: rsq r8.w, r8.w
    let t462 = inverseSqrt(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t462);
    // 718: mul r14.xyz, r8.w, r14.xyzx
    let t463 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r14.xyz;
    r14.x = t463.x;
    r14.y = t463.y;
    r14.z = t463.z;
    // 719: dp3 r8.w, r13.xyzx, r14.xyzx
    let t464 = dot(r13.xyz, r14.xyz);
    r8i.w = bitcast<i32>(t464);
    // 720: add r14.xyzw, cb0[20].yxyz, -cb1[3].yxyz
    let t465 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r14.x = t465.x;
    r14.y = t465.y;
    r14.z = t465.z;
    r14i.w = bitcast<i32>(t465.w);
    // 721: dp3 r10.w, r14.yzwy, r14.yzwy
    let t466 = dot(vec3<f32>(r14.y, r14.z, bitcast<f32>(r14i.w)), vec3<f32>(r14.y, r14.z, bitcast<f32>(r14i.w)));
    r10i.w = bitcast<i32>(t466);
    // 722: sqrt r10.w, r10.w
    let t467 = sqrt(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t467);
    // 723: div_sat r10.w, r14.x, r10.w
    let t468 = saturate(r14.x / bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t468);
    // 724: add r11.xw, r10.w, l(-5.00007629e-01, 0.00000000e+00, 0.00000000e+00, -7.49996185e-01)
    let t469 = vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r11.x = t469.x;
    r11i.w = bitcast<i32>(t469.y);
    // 725: mul r11.xw, r11.xxxw, l(4.00002337e+00, 0.00000000e+00, 0.00000000e+00, 3.99977875e+00)
    let t470 = vec2<f32>(r11.x, bitcast<f32>(r11i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r11.x = t470.x;
    r11i.w = bitcast<i32>(t470.y);
    // 726: mov_sat r11.x, r11.x
    r11.x = saturate(r11.x);
    // 727: mul r10.w, r11.x, l(5.00000000e-01)
    let t471 = r11.x * 0.5;
    r10i.w = bitcast<i32>(t471);
    // 728: max r11.w, r11.w, l(0.00000000e+00)
    let t472 = max(bitcast<f32>(r11i.w), 0.0);
    r11i.w = bitcast<i32>(t472);
    // 729: mad r11.x, -r11.x, l(5.00000000e-01), l(1.00000000e+00)
    r11.x = (-r11.x) * 0.5 + 1.0;
    // 730: mad r10.w, r11.w, r11.x, r10.w
    let t473 = bitcast<f32>(r11i.w) * r11.x + bitcast<f32>(r10i.w);
    r10i.w = bitcast<i32>(t473);
    // 731: mul r11.x, r10.w, l(7.73993805e-02)
    r11.x = bitcast<f32>(r10i.w) * 0.07739938;
    // 732: add r11.w, r10.w, l(5.49999997e-02)
    let t474 = bitcast<f32>(r10i.w) + 0.055;
    r11i.w = bitcast<i32>(t474);
    // 733: mul r11.w, r11.w, l(9.47867334e-01)
    let t475 = bitcast<f32>(r11i.w) * 0.94786733;
    r11i.w = bitcast<i32>(t475);
    // 734: log r11.w, r11.w
    let t476 = log2(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t476);
    // 735: mul r11.w, r11.w, l(2.40000010e+00)
    let t477 = bitcast<f32>(r11i.w) * 2.4;
    r11i.w = bitcast<i32>(t477);
    // 736: exp r11.w, r11.w
    let t478 = exp2(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t478);
    // 737: ge r10.w, l(4.04499993e-02), r10.w
    r10i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r10i.w));
    // 738: movc r10.w, r10.w, r11.x, r11.w
    r10i.w = select(r11i.w, bitcast<i32>(r11.x), (r10i.w != i32(0i)));
    // 739: mad r11.x, -r10.w, l(-5.00000000e-01), r8.w
    r11.x = (-bitcast<f32>(r10i.w)) * -0.5 + bitcast<f32>(r8i.w);
    // 740: mad r11.w, -r10.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t479 = (-bitcast<f32>(r10i.w)) * -0.5 + 1.0;
    r11i.w = bitcast<i32>(t479);
    // 741: div r11.x, r11.x, r11.w
    r11.x = r11.x / bitcast<f32>(r11i.w);
    // 742: add r11.w, r11.x, l(2.00000003e-01)
    let t480 = r11.x + 0.2;
    r11i.w = bitcast<i32>(t480);
    // 743: mul r11.xw, r11.xxxw, l(7.69230783e-01, 0.00000000e+00, 0.00000000e+00, 7.69230783e-01)
    let t481 = vec2<f32>(r11.x, bitcast<f32>(r11i.w)) * vec2<f32>(0.7692308, 0.7692308);
    r11.x = t481.x;
    r11i.w = bitcast<i32>(t481.y);
    // 744: max r14.xyz, r7.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t482 = max(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r14.x = t482.x;
    r14.y = t482.y;
    r14.z = t482.z;
    // 745: min r14.xyz, r14.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t483 = min(r14.xyz, vec3<f32>(999.0, 999.0, 999.0));
    r14.x = t483.x;
    r14.y = t483.y;
    r14.z = t483.z;
    // 746: dp3 r13.w, r14.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t484 = dot(r14.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r13i.w = bitcast<i32>(t484);
    // 747: ge r14.w, r14.y, r14.z
    r14i.w = select(i32(0i), i32(-1i), r14.y >= r14.z);
    // 748: and r14.w, r14.w, l(1065353216)
    r14i.w = r14i.w & 1065353216i;
    // 749: add r15.yz, -r14.zzyz, r14.yyzy
    let t485 = (-r14.zy) + r14.yz;
    r15i.y = bitcast<i32>(t485.x);
    r15i.z = bitcast<i32>(t485.y);
    // 750: mad r16.xy, r14.w, r15.yzyy, r14.zyzz
    let t486 = vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec2<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + r14.zy;
    r16i.x = bitcast<i32>(t486.x);
    r16.y = t486.y;
    // 751: ge r14.w, r14.x, r16.x
    r14i.w = select(i32(0i), i32(-1i), r14.x >= bitcast<f32>(r16i.x));
    // 752: and r14.w, r14.w, l(1065353216)
    r14i.w = r14i.w & 1065353216i;
    // 753: mov r16.z, r14.x
    r16i.z = bitcast<i32>(r14.x);
    // 754: add r15.yzw, -r16.xxyz, r16.zzyx
    let t487 = (-vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r16i.z), r16.y, bitcast<f32>(r16i.x));
    r15i.y = bitcast<i32>(t487.x);
    r15i.z = bitcast<i32>(t487.y);
    r15i.w = bitcast<i32>(t487.z);
    // 755: mad r15.yzw, r14.w, r15.yyzw, r16.xxyz
    let t488 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z));
    r15i.y = bitcast<i32>(t488.x);
    r15i.z = bitcast<i32>(t488.y);
    r15i.w = bitcast<i32>(t488.z);
    // 756: min r14.w, r15.z, r15.w
    let t489 = min(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r14i.w = bitcast<i32>(t489);
    // 757: add r14.w, -r14.w, r15.y
    let t490 = (-bitcast<f32>(r14i.w)) + bitcast<f32>(r15i.y);
    r14i.w = bitcast<i32>(t490);
    // 758: add r15.y, r15.y, l(1.00000001e-10)
    let t491 = bitcast<f32>(r15i.y) + 1.0e-10;
    r15i.y = bitcast<i32>(t491);
    // 759: div r14.w, r14.w, r15.y
    let t492 = bitcast<f32>(r14i.w) / bitcast<f32>(r15i.y);
    r14i.w = bitcast<i32>(t492);
    // 760: mad r13.w, r13.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t493 = bitcast<f32>(r13i.w) * -0.3 + 0.3;
    r13i.w = bitcast<i32>(t493);
    // 761: max r3.w, r3.w, l(0.00000000e+00)
    let t494 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t494);
    // 762: max r13.w, r3.w, r13.w
    let t495 = max(bitcast<f32>(r3i.w), bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t495);
    // 763: mul r14.xyz, r13.w, r14.xyzx
    let t496 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * r14.xyz;
    r14.x = t496.x;
    r14.y = t496.y;
    r14.z = t496.z;
    // 764: mad r13.w, r14.w, l(2.50000000e-01), l(1.00000000e+00)
    let t497 = bitcast<f32>(r14i.w) * 0.25 + 1.0;
    r13i.w = bitcast<i32>(t497);
    // 765: mul r14.xyz, r13.w, r14.xyzx
    let t498 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * r14.xyz;
    r14.x = t498.x;
    r14.y = t498.y;
    r14.z = t498.z;
    // 766: log r15.yzw, r14.xxyz
    let t499 = log2(r14.xyz);
    r15i.y = bitcast<i32>(t499.x);
    r15i.z = bitcast<i32>(t499.y);
    r15i.w = bitcast<i32>(t499.z);
    // 767: mul r16.xyz, r15.yzwy, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t500 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r16i.x = bitcast<i32>(t500.x);
    r16.y = t500.y;
    r16i.z = bitcast<i32>(t500.z);
    // 768: max r16.xyz, r16.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t501 = max(vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r16i.x = bitcast<i32>(t501.x);
    r16.y = t501.y;
    r16i.z = bitcast<i32>(t501.z);
    // 769: min r16.xyz, r16.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t502 = min(vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r16i.x = bitcast<i32>(t502.x);
    r16.y = t502.y;
    r16i.z = bitcast<i32>(t502.z);
    // 770: mov_sat r14.xyzw, r14.xyzw
    let t503 = saturate(vec4<f32>(r14.x, r14.y, r14.z, bitcast<f32>(r14i.w)));
    r14.x = t503.x;
    r14.y = t503.y;
    r14.z = t503.z;
    r14i.w = bitcast<i32>(t503.w);
    // 771: add r16.xyz, r16.xyzx, r14.xyzx
    let t504 = vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)) + r14.xyz;
    r16i.x = bitcast<i32>(t504.x);
    r16.y = t504.y;
    r16i.z = bitcast<i32>(t504.z);
    // 772: dp3 r13.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t505 = dot(vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r13i.w = bitcast<i32>(t505);
    // 773: mad r5.x, r5.x, l(6.99999988e-01), l(3.00000012e-01)
    r5.x = r5.x * 0.7 + 0.3;
    // 774: mad r13.w, r13.w, l(8.00000012e-01), l(2.00000003e-01)
    let t506 = bitcast<f32>(r13i.w) * 0.8 + 0.2;
    r13i.w = bitcast<i32>(t506);
    // 775: mul r5.x, r5.x, r13.w
    r5.x = r5.x * bitcast<f32>(r13i.w);
    // 776: min r17.zw, r5.x, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+01)
    let t507 = min(r5.xx, vec2<f32>(1.0, 10.0));
    r17i.z = bitcast<i32>(t507.x);
    r17i.w = bitcast<i32>(t507.y);
    // 777: sample_indexable(texture2d) r5.x, r11.w, t11.yxzw, s11
    r5.x = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)), 0.0).y;
    // 778: mad_sat r5.x, r5.x, l(1.20000005e+00), l(-3.00000012e-01)
    r5.x = saturate(r5.x * 1.2 + -0.3);
    // 779: sample_indexable(texture2d) r11.x, r11.x, t11.yxzw, s11
    r11.x = textureSampleLevel(lamp_tex, ramp_samp, r11.xx, 0.0).y;
    // 780: mov_sat r11.x, r11.x
    r11.x = saturate(r11.x);
    // 781: add r11.w, -r17.z, l(1.00000000e+00)
    let t508 = (-bitcast<f32>(r17i.z)) + 1.0;
    r11i.w = bitcast<i32>(t508);
    // 782: max r11.w, r7.w, r11.w
    let t509 = max(r7.w, bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t509);
    // 783: add r11.x, -r5.x, r11.x
    r11.x = (-r5.x) + r11.x;
    // 784: mad r5.x, r11.w, r11.x, r5.x
    r5.x = bitcast<f32>(r11i.w) * r11.x + r5.x;
    // 785: mul r13.xyz, r13.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t510 = r13.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r13.x = t510.x;
    r13.y = t510.y;
    r13.z = t510.z;
    // 786: dp3 r11.x, r13.xyzx, r2.xyzx
    r11.x = dot(r13.xyz, r2.xyz);
    // 787: add r13.xy, r0.w, l(5.00000000e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t511 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r13.x = t511.x;
    r13.y = t511.y;
    // 788: add_sat r11.w, r13.x, r13.x
    let t512 = saturate(r13.x + r13.x);
    r11i.w = bitcast<i32>(t512);
    // 789: mad r1.z, -r1.z, r4.y, l(1.00000000e+00)
    r1.z = (-r1.z) * r4.y + 1.0;
    // 790: max r1.z, r1.z, l(0.00000000e+00)
    r1.z = max(r1.z, 0.0);
    // 791: mad r4.y, v7.y, r4.w, l(1.00000000e+00)
    r4.y = v7.y * r4.w + 1.0;
    // 792: mul_sat r4.y, r4.y, l(5.00000000e-01)
    r4.y = saturate(r4.y * 0.5);
    // 793: add r4.w, -r7.w, l(1.00000000e+00)
    r4.w = (-r7.w) + 1.0;
    // 794: max r4.y, r4.w, r4.y
    r4.y = max(r4.w, r4.y);
    // 795: mul r4.y, r5.x, r4.y
    r4.y = r5.x * r4.y;
    // 796: add r4.w, r11.x, l(6.00000024e-01)
    r4.w = r11.x + 0.6;
    // 797: mad_sat r4.w, r4.w, l(-4.16666651e+00), l(5.00000000e+00)
    r4.w = saturate(r4.w * -4.1666665 + 5.0);
    // 798: mul r4.y, r4.w, r4.y
    r4.y = r4.w * r4.y;
    // 799: mul r4.y, r11.w, r4.y
    r4.y = bitcast<f32>(r11i.w) * r4.y;
    // 800: mul r4.w, r1.z, r4.y
    r4.w = r1.z * r4.y;
    // 801: mul r0.z, r0.z, r4.w
    let t513 = bitcast<f32>(r0i.z) * r4.w;
    r0i.z = bitcast<i32>(t513);
    // 802: mul r0.z, r4.y, r0.z
    let t514 = r4.y * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t514);
    // 803: mad r18.xyzw, r17.z, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r18 = vec4<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.z), bitcast<f32>(r17i.z), bitcast<f32>(r17i.z)) * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 804: add r4.y, r17.w, l(-1.00000000e+00)
    r4.y = bitcast<f32>(r17i.w) + -1.0;
    // 805: mul r4.y, r4.y, l(1.11111112e-01)
    r4.y = r4.y * 0.11111111;
    // 806: max r4.y, r4.y, l(0.00000000e+00)
    r4.y = max(r4.y, 0.0);
    // 807: add r13.xzw, -r18.xxyz, l(1.43553495e-01, 0.00000000e+00, 1.47746399e-01, 2.64319092e-01)
    let t515 = (-r18.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13.x = t515.x;
    r13.z = t515.y;
    r13i.w = bitcast<i32>(t515.z);
    // 808: mad r13.xzw, r4.y, r13.xxzw, r18.xxyz
    let t516 = r4.yyy * vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w)) + r18.xyz;
    r13.x = t516.x;
    r13.z = t516.y;
    r13i.w = bitcast<i32>(t516.z);
    // 809: add_sat r11.xyw, r11.y, r13.xzxw
    let t517 = saturate(r11.yyy + vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w)));
    r11.x = t517.x;
    r11.y = t517.y;
    r11i.w = bitcast<i32>(t517.z);
    // 810: mad r13.xzw, v10.xxyz, l(2.50000000e-01, 0.00000000e+00, 2.50000000e-01, 2.50000000e-01), r9.xxyz
    let t518 = v10.xyz * vec3<f32>(0.25, 0.25, 0.25) + r9.xyz;
    r13.x = t518.x;
    r13.z = t518.y;
    r13i.w = bitcast<i32>(t518.z);
    // 811: dp3 r4.y, r13.xzwx, r13.xzwx
    r4.y = dot(vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w)), vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w)));
    // 812: max r4.y, r4.y, l(1.17549435e-38)
    r4.y = max(r4.y, 1.1754944e-38);
    // 813: rsq r4.y, r4.y
    r4.y = inverseSqrt(r4.y);
    // 814: mul r13.xzw, r4.y, r13.xxzw
    let t519 = r4.yyy * vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w));
    r13.x = t519.x;
    r13.z = t519.y;
    r13i.w = bitcast<i32>(t519.z);
    // 815: dp3 r4.y, r12.xyzx, r13.xzwx
    r4.y = dot(r12.xyz, vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w)));
    // 816: add r4.y, r4.y, l(3.00000000e+00)
    r4.y = r4.y + 3.0;
    // 817: mul_sat r4.y, r4.y, l(2.50000000e-01)
    r4.y = saturate(r4.y * 0.25);
    // 818: mad r12.xyz, r16.xyzx, r4.y, -r11.xywx
    let t520 = vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)) * r4.yyy + (-vec3<f32>(r11.x, r11.y, bitcast<f32>(r11i.w)));
    r12.x = t520.x;
    r12.y = t520.y;
    r12.z = t520.z;
    // 819: mad r12.xyz, r17.z, r12.xyzx, r11.xywx
    let t521 = vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.z), bitcast<f32>(r17i.z)) * r12.xyz + vec3<f32>(r11.x, r11.y, bitcast<f32>(r11i.w));
    r12.x = t521.x;
    r12.y = t521.y;
    r12.z = t521.z;
    // 820: mad r4.y, r0.w, l(8.00000012e-01), r9.y
    r4.y = bitcast<f32>(r0i.w) * 0.8 + r9.y;
    // 821: mad_sat r4.y, r4.y, l(5.00000000e-01), l(3.00000012e-01)
    r4.y = saturate(r4.y * 0.5 + 0.3);
    // 822: mul r4.x, r4.x, r4.y
    r4.x = r4.x * r4.y;
    // 823: mul_sat r4.y, r3.y, cb3[21].z
    r4.y = saturate(bitcast<f32>(r3i.y) * m.ext[21].z);
    // 824: mul r3.x, r3.x, cb3[2].x
    let t522 = bitcast<f32>(r3i.x) * m.ext[2].x;
    r3i.x = bitcast<i32>(t522);
    // 825: sample_indexable(texture2d) r4.x, r4.x, t11.zxyw, s11
    r4.x = textureSampleLevel(lamp_tex, ramp_samp, r4.xx, 0.0).z;
    // 826: mul r4.x, r4.x, cb3[2].y
    r4.x = r4.x * m.ext[2].y;
    // 827: max r3.x, r3.x, r4.x
    let t523 = max(bitcast<f32>(r3i.x), r4.x);
    r3i.x = bitcast<i32>(t523);
    // 828: max r3.x, r4.z, r3.x
    let t524 = max(r4.z, bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t524);
    // 829: max r3.x, r4.y, r3.x
    let t525 = max(r4.y, bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t525);
    // 830: max r0.y, r0.y, r3.x
    let t526 = max(bitcast<f32>(r0i.y), bitcast<f32>(r3i.x));
    r0i.y = bitcast<i32>(t526);
    // 831: add r3.x, r0.y, r5.y
    let t527 = bitcast<f32>(r0i.y) + r5.y;
    r3i.x = bitcast<i32>(t527);
    // 832: min r3.x, r3.x, l(1.00000000e+00)
    let t528 = min(bitcast<f32>(r3i.x), 1.0);
    r3i.x = bitcast<i32>(t528);
    // 833: add r4.x, cb3[17].y, cb3[17].x
    r4.x = m.ext[17].y + m.ext[17].x;
    // 834: add r4.x, r4.x, cb3[17].z
    r4.x = r4.x + m.ext[17].z;
    // 835: mul r4.x, r4.x, l(3.33333343e-01)
    r4.x = r4.x * 0.33333334;
    // 836: mul r0.x, r0.x, r4.x
    let t529 = bitcast<f32>(r0i.x) * r4.x;
    r0i.x = bitcast<i32>(t529);
    // 837: mul r0.x, r0.x, cb3[17].w
    let t530 = bitcast<f32>(r0i.x) * m.ext[17].w;
    r0i.x = bitcast<i32>(t530);
    // 838: mul r0.x, r0.x, cb3[26].x
    let t531 = bitcast<f32>(r0i.x) * m.color3.x;
    r0i.x = bitcast<i32>(t531);
    // 839: mul r2.w, r2.w, r12.w
    let t532 = bitcast<f32>(r2i.w) * r12.w;
    r2i.w = bitcast<i32>(t532);
    // 840: mul r2.w, r6.w, r2.w
    let t533 = bitcast<f32>(r6i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t533);
    // 841: max r0.x, r0.x, r2.w
    let t534 = max(bitcast<f32>(r0i.x), bitcast<f32>(r2i.w));
    r0i.x = bitcast<i32>(t534);
    // 842: dp3 r2.w, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t535 = dot(vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t535);
    // 843: add r4.x, -r3.x, l(1.00000000e+00)
    r4.x = (-bitcast<f32>(r3i.x)) + 1.0;
    // 844: min r4.x, r0.x, r4.x
    r4.x = min(bitcast<f32>(r0i.x), r4.x);
    // 845: add r2.w, r2.w, l(-2.50000000e-01)
    let t536 = bitcast<f32>(r2i.w) + -0.25;
    r2i.w = bitcast<i32>(t536);
    // 846: add_sat r2.w, r2.w, r2.w
    let t537 = saturate(bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t537);
    // 847: mul r2.w, r2.w, r4.x
    let t538 = bitcast<f32>(r2i.w) * r4.x;
    r2i.w = bitcast<i32>(t538);
    // 848: mul r2.w, r5.w, r2.w
    let t539 = r5.w * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t539);
    // 849: mad r2.w, r2.w, l(5.00000000e-01), l(1.00000000e+00)
    let t540 = bitcast<f32>(r2i.w) * 0.5 + 1.0;
    r2i.w = bitcast<i32>(t540);
    // 850: mul_sat r4.xzw, r2.w, r12.xxyz
    let t541 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r12.xyz);
    r4.x = t541.x;
    r4.z = t541.y;
    r4.w = t541.z;
    // 851: mad r13.xzw, r4.xxzw, l(5.00000000e-01, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(5.00000000e-01, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t542 = r4.xzw * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r13.x = t542.x;
    r13.z = t542.y;
    r13i.w = bitcast<i32>(t542.z);
    // 852: dp3 r2.w, r13.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t543 = dot(vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t543);
    // 853: add r18.xyz, -r13.xzwx, r2.w
    let t544 = (-vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w))) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r18.x = t544.x;
    r18.y = t544.y;
    r18.z = t544.z;
    // 854: mad r13.xzw, r18.xxyz, l(-3.00000012e-01, 0.00000000e+00, -3.00000012e-01, -3.00000012e-01), r13.xxzw
    let t545 = r18.xyz * vec3<f32>(-0.3, -0.3, -0.3) + vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w));
    r13.x = t545.x;
    r13.z = t545.y;
    r13i.w = bitcast<i32>(t545.z);
    // 855: mad r18.xyz, r4.xzwx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t546 = r4.xzw * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r18.x = t546.x;
    r18.y = t546.y;
    r18.z = t546.z;
    // 856: dp3 r2.w, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t547 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t547);
    // 857: add r19.xyz, -r18.xyzx, r2.w
    let t548 = (-r18.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r19.x = t548.x;
    r19.y = t548.y;
    r19.z = t548.z;
    // 858: mad r18.xyz, r19.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r18.xyzx
    let t549 = r19.xyz * vec3<f32>(0.3, 0.3, 0.3) + r18.xyz;
    r18.x = t549.x;
    r18.y = t549.y;
    r18.z = t549.z;
    // 859: add r18.xyz, -r13.xzwx, r18.xyzx
    let t550 = (-vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w))) + r18.xyz;
    r18.x = t550.x;
    r18.y = t550.y;
    r18.z = t550.z;
    // 860: mad r13.xzw, r7.w, r18.xxyz, r13.xxzw
    let t551 = r7.www * r18.xyz + vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w));
    r13.x = t551.x;
    r13.z = t551.y;
    r13i.w = bitcast<i32>(t551.z);
    // 861: mov_sat r15.x, r15.x
    let t552 = saturate(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t552);
    // 862: add r2.w, r15.x, l(5.00000000e-01)
    let t553 = bitcast<f32>(r15i.x) + 0.5;
    r2i.w = bitcast<i32>(t553);
    // 863: min r2.w, r2.w, l(1.00000000e+00)
    let t554 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t554);
    // 864: add r5.x, r3.w, l(-1.00000000e+00)
    r5.x = bitcast<f32>(r3i.w) + -1.0;
    // 865: add_sat r5.w, -r5.x, l(1.00000000e+00)
    r5.w = saturate((-r5.x) + 1.0);
    // 866: and r6.w, v12.x, l(1065353216)
    r6i.w = select(0i, -1i, front) & 1065353216i;
    // 867: mul r0.z, r0.z, r6.w
    let t555 = bitcast<f32>(r0i.z) * bitcast<f32>(r6i.w);
    r0i.z = bitcast<i32>(t555);
    // 868: mul r13.xzw, r13.xxzw, r0.z
    let t556 = vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r13.x = t556.x;
    r13.z = t556.y;
    r13i.w = bitcast<i32>(t556.z);
    // 869: mul r13.xzw, r2.w, r13.xxzw
    let t557 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w));
    r13.x = t557.x;
    r13.z = t557.y;
    r13i.w = bitcast<i32>(t557.z);
    // 870: add r18.xyz, -cb0[20].xyzx, cb1[3].xyzx
    let t558 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r18.x = t558.x;
    r18.y = t558.y;
    r18.z = t558.z;
    // 871: dp3 r0.z, r18.xyzx, r18.xyzx
    let t559 = dot(r18.xyz, r18.xyz);
    r0i.z = bitcast<i32>(t559);
    // 872: sqrt r0.z, r0.z
    let t560 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t560);
    // 873: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t561 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t561);
    // 874: max r0.z, r0.z, l(0.00000000e+00)
    let t562 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t562);
    // 875: mul r13.xzw, r0.z, r13.xxzw
    let t563 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w));
    r13.x = t563.x;
    r13.z = t563.y;
    r13i.w = bitcast<i32>(t563.z);
    // 876: max r0.z, r5.w, r5.z
    let t564 = max(r5.w, r5.z);
    r0i.z = bitcast<i32>(t564);
    // 877: mul r13.xzw, r0.z, r13.xxzw
    let t565 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w));
    r13.x = t565.x;
    r13.z = t565.y;
    r13i.w = bitcast<i32>(t565.z);
    // 878: mul_sat r13.xzw, r13.xxzw, cb0[7].xxyz
    let t566 = saturate(vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w)) * ac_light_color().xyz);
    r13.x = t566.x;
    r13.z = t566.y;
    r13i.w = bitcast<i32>(t566.z);
    // 879: mul r18.xy, r15.x, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t567 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)) * vec2<f32>(-0.6, 0.8);
    r18.x = t567.x;
    r18.y = t567.y;
    // 880: mad r2.w, r15.x, l(6.70000017e-01), l(3.30000013e-01)
    let t568 = bitcast<f32>(r15i.x) * 0.67 + 0.33;
    r2i.w = bitcast<i32>(t568);
    // 881: dp3 r2.x, r10.xyzx, r2.xyzx
    r2.x = dot(r10.xyz, r2.xyz);
    // 882: add r2.x, -r2.x, l(1.00000000e+00)
    r2.x = (-r2.x) + 1.0;
    // 883: max r2.x, r2.x, l(9.99999975e-05)
    r2.x = max(r2.x, 0.0001);
    // 884: mul r2.y, r2.x, r2.x
    r2.y = r2.x * r2.x;
    // 885: mul r2.x, r2.y, r2.x
    r2.x = r2.y * r2.x;
    // 886: mul r2.x, r2.x, l(2.50000000e-01)
    r2.x = r2.x * 0.25;
    // 887: min r17.x, r2.x, l(1.00000000e+00)
    let t569 = min(r2.x, 1.0);
    r17i.x = bitcast<i32>(t569);
    // 888: movc r2.x, v12.x, l(1.00000000e+00), l(2.50000000e-01)
    r2.x = select(0.25, 1.0, (select(0i, -1i, front) != i32(0i)));
    // 889: mul r2.xy, r2.x, r17.xyxx
    let t570 = r2.xx * vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y));
    r2.x = t570.x;
    r2.y = t570.y;
    // 890: mul r10.xy, r2.xyxx, r2.w
    let t571 = r2.xy * vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r10.x = t571.x;
    r10.y = t571.y;
    // 891: dp3 r2.z, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r2.z = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 892: add r17.xyw, -r8.xyxz, r2.z
    let t572 = (-r8.xyz) + r2.zzz;
    r17i.x = bitcast<i32>(t572.x);
    r17i.y = bitcast<i32>(t572.y);
    r17i.w = bitcast<i32>(t572.z);
    // 893: mad r8.xyz, r17.xywx, l(-5.00000000e+00, -5.00000000e+00, -5.00000000e+00, 0.00000000e+00), r8.xyzx
    let t573 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)) * vec3<f32>(-5.0, -5.0, -5.0) + r8.xyz;
    r8.x = t573.x;
    r8.y = t573.y;
    r8.z = t573.z;
    // 894: mad r2.z, r2.z, l(-7.50000000e-01), l(7.50000000e-01)
    r2.z = r2.z * -0.75 + 0.75;
    // 895: add_sat r8.xyz, r2.z, r8.xyzx
    let t574 = saturate(r2.zzz + r8.xyz);
    r8.x = t574.x;
    r8.y = t574.y;
    r8.z = t574.z;
    // 896: mad r17.xy, r17.z, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t575 = vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.z)) * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r17i.x = bitcast<i32>(t575.x);
    r17i.y = bitcast<i32>(t575.y);
    // 897: add r0.w, r0.w, r18.w
    let t576 = bitcast<f32>(r0i.w) + r18.w;
    r0i.w = bitcast<i32>(t576);
    // 898: add r2.z, -r17.x, l(1.00000000e+00)
    r2.z = (-bitcast<f32>(r17i.x)) + 1.0;
    // 899: mul r0.w, r0.w, r2.z
    let t577 = bitcast<f32>(r0i.w) * r2.z;
    r0i.w = bitcast<i32>(t577);
    // 900: add r2.z, r18.w, r18.w
    r2.z = r18.w + r18.w;
    // 901: div r0.w, r0.w, r2.z
    let t578 = bitcast<f32>(r0i.w) / r2.z;
    r0i.w = bitcast<i32>(t578);
    // 902: add_sat r0.w, r0.w, r17.x
    let t579 = saturate(bitcast<f32>(r0i.w) + bitcast<f32>(r17i.x));
    r0i.w = bitcast<i32>(t579);
    // 903: min r0.w, r17.z, r0.w
    let t580 = min(bitcast<f32>(r17i.z), bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t580);
    // 904: add r8.xyz, -r11.xywx, r8.xyzx
    let t581 = (-vec3<f32>(r11.x, r11.y, bitcast<f32>(r11i.w))) + r8.xyz;
    r8.x = t581.x;
    r8.y = t581.y;
    r8.z = t581.z;
    // 905: mad r8.xyz, r0.w, r8.xyzx, r11.xywx
    let t582 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r8.xyz + vec3<f32>(r11.x, r11.y, bitcast<f32>(r11i.w));
    r8.x = t582.x;
    r8.y = t582.y;
    r8.z = t582.z;
    // 906: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r7.xzxx
    let t583 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.z)));
    r0i.w = bitcast<i32>(t583);
    // 907: dp3 r2.z, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r2.z = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 908: mad r5.w, r3.y, l(-5.00000000e-01), r18.x
    r5.w = bitcast<f32>(r3i.y) * -0.5 + r18.x;
    // 909: add r0.w, r0.w, r5.w
    let t584 = bitcast<f32>(r0i.w) + r5.w;
    r0i.w = bitcast<i32>(t584);
    // 910: add r0.w, r0.w, l(3.00000012e-01)
    let t585 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t585);
    // 911: add r18.xzw, -r8.xxyz, r2.z
    let t586 = (-r8.xyz) + r2.zzz;
    r18.x = t586.x;
    r18.z = t586.y;
    r18.w = t586.z;
    // 912: mad r8.xyz, r0.w, r18.xzwx, r8.xyzx
    let t587 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r18.xzw + r8.xyz;
    r8.x = t587.x;
    r8.y = t587.y;
    r8.z = t587.z;
    // 913: mov r9.w, l(1.00000000e+00)
    r9.w = 1.0;
    // 914: dp4 r19.x, cb1[25].xyzw, r9.xyzw
    r19.x = dot(ac_sh(0).xyzw, r9.xyzw);
    // 915: dp4 r19.y, cb1[26].xyzw, r9.xyzw
    r19.y = dot(ac_sh(1).xyzw, r9.xyzw);
    // 916: dp4 r19.z, cb1[27].xyzw, r9.xyzw
    r19.z = dot(ac_sh(2).xyzw, r9.xyzw);
    // 917: mul r20.xyzw, r9.yzzx, r9.xyzz
    r20 = r9.yzzx * r9.xyzz;
    // 918: dp4 r21.x, cb1[28].xyzw, r20.xyzw
    r21.x = dot(ac_sh(3).xyzw, r20.xyzw);
    // 919: dp4 r21.y, cb1[29].xyzw, r20.xyzw
    r21.y = dot(ac_sh(4).xyzw, r20.xyzw);
    // 920: dp4 r21.z, cb1[30].xyzw, r20.xyzw
    r21.z = dot(ac_sh(5).xyzw, r20.xyzw);
    // 921: mul r0.w, r9.y, r9.y
    let t588 = r9.y * r9.y;
    r0i.w = bitcast<i32>(t588);
    // 922: mad r0.w, r9.x, r9.x, -r0.w
    let t589 = r9.x * r9.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t589);
    // 923: mad r9.xyz, cb1[31].xyzx, r0.w, r21.xyzx
    let t590 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r21.xyz;
    r9.x = t590.x;
    r9.y = t590.y;
    r9.z = t590.z;
    // 924: add r9.xyz, r9.xyzx, r19.xyzx
    let t591 = r9.xyz + r19.xyz;
    r9.x = t591.x;
    r9.y = t591.y;
    r9.z = t591.z;
    // 925: max r9.xyz, r9.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t592 = max(r9.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r9.x = t592.x;
    r9.y = t592.y;
    r9.z = t592.z;
    // 926: mul r18.xzw, r9.xxyz, l(1.29999995e+00, 0.00000000e+00, 9.49999988e-01, 7.50000000e-01)
    let t593 = r9.xyz * vec3<f32>(1.3, 0.95, 0.75);
    r18.x = t593.x;
    r18.z = t593.y;
    r18.w = t593.z;
    // 927: dp3 r0.w, r18.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t594 = dot(r18.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t594);
    // 928: mad r9.xyz, -r9.xyzx, l(1.29999995e+00, 9.49999988e-01, 7.50000000e-01, 0.00000000e+00), r0.w
    let t595 = (-r9.xyz) * vec3<f32>(1.3, 0.95, 0.75) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r9.x = t595.x;
    r9.y = t595.y;
    r9.z = t595.z;
    // 929: mad_sat r9.xyz, r9.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r18.xzwx
    let t596 = saturate(r9.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r18.xzw);
    r9.x = t596.x;
    r9.y = t596.y;
    r9.z = t596.z;
    // 930: mad r0.w, -r3.y, cb3[2].z, l(1.00000000e+00)
    let t597 = (-bitcast<f32>(r3i.y)) * m.ext[2].z + 1.0;
    r0i.w = bitcast<i32>(t597);
    // 931: max r0.w, r0.w, l(7.50000000e-01)
    let t598 = max(bitcast<f32>(r0i.w), 0.75);
    r0i.w = bitcast<i32>(t598);
    // 932: min r0.yw, r0.yyyw, l(0.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t599 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 1.0));
    r0i.y = bitcast<i32>(t599.x);
    r0i.w = bitcast<i32>(t599.y);
    // 933: max r15.yzw, r15.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t600 = max(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r15i.y = bitcast<i32>(t600.x);
    r15i.z = bitcast<i32>(t600.y);
    r15i.w = bitcast<i32>(t600.z);
    // 934: min r15.yzw, r15.yyzw, l(0.00000000e+00, 9.90000000e+01, 9.90000000e+01, 9.90000000e+01)
    let t601 = min(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r15i.y = bitcast<i32>(t601.x);
    r15i.z = bitcast<i32>(t601.y);
    r15i.w = bitcast<i32>(t601.z);
    // 935: add r14.xyz, r14.xyzx, r15.yzwy
    let t602 = r14.xyz + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r14.x = t602.x;
    r14.y = t602.y;
    r14.z = t602.z;
    // 936: max r2.z, r14.y, r14.x
    r2.z = max(r14.y, r14.x);
    // 937: max r2.z, r14.z, r2.z
    r2.z = max(r14.z, r2.z);
    // 938: min r2.z, r2.z, l(2.09999990e+00)
    r2.z = min(r2.z, 2.1);
    // 939: add r2.z, r2.z, l(-1.00000000e+00)
    r2.z = r2.z + -1.0;
    // 940: mad r2.z, r2.z, l(4.54545438e-01), l(5.00000000e-01)
    r2.z = r2.z * 0.45454544 + 0.5;
    // 941: max r2.z, r2.z, l(5.00000000e-01)
    r2.z = max(r2.z, 0.5);
    // 942: mad r9.xyz, r9.xyzx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t603 = r9.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9.x = t603.x;
    r9.y = t603.y;
    r9.z = t603.z;
    // 943: mad r9.xyz, r2.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t604 = r2.zzz * r9.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r9.x = t604.x;
    r9.y = t604.y;
    r9.z = t604.z;
    // 944: mad r14.xyz, r3.y, l(-1.00000001e-01, -1.00000024e-01, -9.99999940e-02, 0.00000000e+00), l(1.00000001e-01, 1.00000000e+00, 5.00000000e-01, 0.00000000e+00)
    let t605 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(-0.1, -0.100000024, -0.099999994) + vec3<f32>(0.1, 1.0, 0.5);
    r14.x = t605.x;
    r14.y = t605.y;
    r14.z = t605.z;
    // 945: add r0.w, -r14.x, r14.y
    let t606 = (-r14.x) + r14.y;
    r0i.w = bitcast<i32>(t606);
    // 946: mad r15.yzw, r9.xxyz, r0.w, r14.x
    let t607 = r9.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r14.xxx;
    r15i.y = bitcast<i32>(t607.x);
    r15i.z = bitcast<i32>(t607.y);
    r15i.w = bitcast<i32>(t607.z);
    // 947: mul r18.xzw, r3.w, r7.xxyz
    let t608 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r18.x = t608.x;
    r18.z = t608.y;
    r18.w = t608.z;
    // 948: max r0.w, r18.z, r18.x
    let t609 = max(r18.z, r18.x);
    r0i.w = bitcast<i32>(t609);
    // 949: max r0.w, r18.w, r0.w
    let t610 = max(r18.w, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t610);
    // 950: mul r0.w, r0.w, r3.w
    let t611 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.w);
    r0i.w = bitcast<i32>(t611);
    // 951: max r0.w, r0.w, l(0.00000000e+00)
    let t612 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t612);
    // 952: min r0.w, r0.w, l(2.00000000e+00)
    let t613 = min(bitcast<f32>(r0i.w), 2.0);
    r0i.w = bitcast<i32>(t613);
    // 953: mad r8.xyz, r8.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t614 = r8.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r8.x = t614.x;
    r8.y = t614.y;
    r8.z = t614.z;
    // 954: add r0.w, r0.w, l(-1.00000000e+00)
    let t615 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t615);
    // 955: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t616 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t616);
    // 956: add r18.xzw, -r8.xxyz, r15.yyzw
    let t617 = (-r8.xyz) + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r18.x = t617.x;
    r18.z = t617.y;
    r18.w = t617.z;
    // 957: mad r8.xyz, r0.w, r18.xzwx, r8.xyzx
    let t618 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r18.xzw + r8.xyz;
    r8.x = t618.x;
    r8.y = t618.y;
    r8.z = t618.z;
    // 958: mad r2.xy, -r2.w, r2.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t619 = (-vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w))) * r2.xy + vec2<f32>(1.0, 1.0);
    r2.x = t619.x;
    r2.y = t619.y;
    // 959: mad r0.w, r3.y, l(-2.50000000e-01), l(-2.50000000e-01)
    let t620 = bitcast<f32>(r3i.y) * -0.25 + -0.25;
    r0i.w = bitcast<i32>(t620);
    // 960: add r2.z, -r14.z, l(1.00000000e+00)
    r2.z = (-r14.z) + 1.0;
    // 961: mad r9.xyz, r9.xyzx, r2.z, r14.z
    let t621 = r9.xyz * r2.zzz + r14.zzz;
    r9.x = t621.x;
    r9.y = t621.y;
    r9.z = t621.z;
    // 962: dp3 r2.z, r9.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r2.z = dot(r9.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 963: add r14.xyz, -r9.xyzx, r2.z
    let t622 = (-r9.xyz) + r2.zzz;
    r14.x = t622.x;
    r14.y = t622.y;
    r14.z = t622.z;
    // 964: mad_sat r9.xyz, r0.w, r14.xyzx, r9.xyzx
    let t623 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r14.xyz + r9.xyz);
    r9.x = t623.x;
    r9.y = t623.y;
    r9.z = t623.z;
    // 965: mul r0.w, r17.z, r3.x
    let t624 = bitcast<f32>(r17i.z) * bitcast<f32>(r3i.x);
    r0i.w = bitcast<i32>(t624);
    // 966: mul r0.w, r15.x, r0.w
    let t625 = bitcast<f32>(r15i.x) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t625);
    // 967: mul r2.z, r0.w, l(7.50000000e-01)
    r2.z = bitcast<f32>(r0i.w) * 0.75;
    // 968: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t626 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t626);
    // 969: mad r2.w, r18.y, -r3.x, l(1.00000000e+00)
    let t627 = r18.y * (-bitcast<f32>(r3i.x)) + 1.0;
    r2i.w = bitcast<i32>(t627);
    // 970: mad r3.x, r4.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t628 = r4.y * -0.7 + 1.0;
    r3i.x = bitcast<i32>(t628);
    // 971: min r2.w, r2.w, r3.x
    let t629 = min(bitcast<f32>(r2i.w), bitcast<f32>(r3i.x));
    r2i.w = bitcast<i32>(t629);
    // 972: mul r2.w, r17.z, r2.w
    let t630 = bitcast<f32>(r17i.z) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t630);
    // 973: add r14.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t631 = (-r8.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r14.x = t631.x;
    r14.y = t631.y;
    r14.z = t631.z;
    // 974: mad r14.xyz, r2.w, r14.xyzx, r8.xyzx
    let t632 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r14.xyz + r8.xyz;
    r14.x = t632.x;
    r14.y = t632.y;
    r14.z = t632.z;
    // 975: mov_sat r15.yzw, r15.yyzw
    let t633 = saturate(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r15i.y = bitcast<i32>(t633.x);
    r15i.z = bitcast<i32>(t633.y);
    r15i.w = bitcast<i32>(t633.z);
    // 976: mov_sat r18.xyz, r12.xyzx
    let t634 = saturate(r12.xyz);
    r18.x = t634.x;
    r18.y = t634.y;
    r18.z = t634.z;
    // 977: add r12.xyz, r12.xyzx, -r18.xyzx
    let t635 = r12.xyz + (-r18.xyz);
    r12.x = t635.x;
    r12.y = t635.y;
    r12.z = t635.z;
    // 978: mad r12.xyz, r5.z, r12.xyzx, r18.xyzx
    let t636 = r5.zzz * r12.xyz + r18.xyz;
    r12.x = t636.x;
    r12.y = t636.y;
    r12.z = t636.z;
    // 979: max r2.w, r16.y, r16.x
    let t637 = max(r16.y, bitcast<f32>(r16i.x));
    r2i.w = bitcast<i32>(t637);
    // 980: max r2.w, r16.z, r2.w
    let t638 = max(bitcast<f32>(r16i.z), bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t638);
    // 981: min r3.xy, r2.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t639 = min(vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)), vec2<f32>(10.0, 7.0));
    r3i.x = bitcast<i32>(t639.x);
    r3i.y = bitcast<i32>(t639.y);
    // 982: mad r12.xyz, r15.yzwy, r17.y, r12.xyzx
    let t640 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.y), bitcast<f32>(r17i.y)) + r12.xyz;
    r12.x = t640.x;
    r12.y = t640.y;
    r12.z = t640.z;
    // 983: dp3 r2.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t641 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t641);
    // 984: add r3.x, r3.x, l(-1.00000000e+00)
    let t642 = bitcast<f32>(r3i.x) + -1.0;
    r3i.x = bitcast<i32>(t642);
    // 985: add r16.xyz, -r12.xyzx, r2.w
    let t643 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r16i.x = bitcast<i32>(t643.x);
    r16.y = t643.y;
    r16i.z = bitcast<i32>(t643.z);
    // 986: mad r16.xyz, -r3.x, r16.xyzx, r12.xyzx
    let t644 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x))) * vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)) + r12.xyz;
    r16i.x = bitcast<i32>(t644.x);
    r16.y = t644.y;
    r16i.z = bitcast<i32>(t644.z);
    // 987: add r17.xyw, -r4.xzxw, l(8.90005529e-01, 7.66020119e-01, 0.00000000e+00, 6.24307871e-01)
    let t645 = (-r4.xzw) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r17i.x = bitcast<i32>(t645.x);
    r17i.y = bitcast<i32>(t645.y);
    r17i.w = bitcast<i32>(t645.z);
    // 988: mad_sat r17.xyw, r1.w, r17.xyxw, r4.xzxw
    let t646 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)) + r4.xzw);
    r17i.x = bitcast<i32>(t646.x);
    r17i.y = bitcast<i32>(t646.y);
    r17i.w = bitcast<i32>(t646.z);
    // 989: min r1.w, r3.w, l(1.00000000e+00)
    let t647 = min(bitcast<f32>(r3i.w), 1.0);
    r1i.w = bitcast<i32>(t647);
    // 990: dp3 r2.w, r17.xywx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t648 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t648);
    // 991: add r18.xyz, -r17.xywx, r2.w
    let t649 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.w))) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r18.x = t649.x;
    r18.y = t649.y;
    r18.z = t649.z;
    // 992: mad r17.xyw, r1.w, r18.xyxz, r17.xyxw
    let t650 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t650.x);
    r17i.y = bitcast<i32>(t650.y);
    r17i.w = bitcast<i32>(t650.z);
    // 993: dp2 r1.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r7.xzxx
    let t651 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.z)));
    r1i.w = bitcast<i32>(t651);
    // 994: add r2.w, r14.w, r3.y
    let t652 = bitcast<f32>(r14i.w) + bitcast<f32>(r3i.y);
    r2i.w = bitcast<i32>(t652);
    // 995: add r1.w, r1.w, r2.w
    let t653 = bitcast<f32>(r1i.w) + bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t653);
    // 996: add r1.w, r1.w, l(-8.00000012e-01)
    let t654 = bitcast<f32>(r1i.w) + -0.8;
    r1i.w = bitcast<i32>(t654);
    // 997: mad r1.w, r1.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t655 = bitcast<f32>(r1i.w) * -0.16129033 + 1.0;
    r1i.w = bitcast<i32>(t655);
    // 998: max r1.w, r1.w, l(3.30000013e-01)
    let t656 = max(bitcast<f32>(r1i.w), 0.33);
    r1i.w = bitcast<i32>(t656);
    // 999: min r1.w, r1.w, l(1.00000000e+00)
    let t657 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t657);
    // 1000: dp3 r2.w, r7.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t658 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.w = bitcast<i32>(t658);
    // 1001: add r3.xyw, r15.yzyw, r17.xyxw
    let t659 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.w));
    r3i.x = bitcast<i32>(t659.x);
    r3i.y = bitcast<i32>(t659.y);
    r3i.w = bitcast<i32>(t659.z);
    // 1002: mul_sat r3.xyw, r1.w, r3.xyxw
    let t660 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)));
    r3i.x = bitcast<i32>(t660.x);
    r3i.y = bitcast<i32>(t660.y);
    r3i.w = bitcast<i32>(t660.z);
    // 1003: mul r1.w, r14.w, r17.z
    let t661 = bitcast<f32>(r14i.w) * bitcast<f32>(r17i.z);
    r1i.w = bitcast<i32>(t661);
    // 1004: mul_sat r1.w, r2.w, r1.w
    let t662 = saturate(bitcast<f32>(r2i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t662);
    // 1005: add r7.xyz, -r3.xywx, r11.xywx
    let t663 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w))) + vec3<f32>(r11.x, r11.y, bitcast<f32>(r11i.w));
    r7i.x = bitcast<i32>(t663.x);
    r7i.y = bitcast<i32>(t663.y);
    r7i.z = bitcast<i32>(t663.z);
    // 1006: mad r7.xyw, r1.w, r7.yzyx, r3.ywyx
    let t664 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.x)) + vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.w), bitcast<f32>(r3i.x));
    r7i.x = bitcast<i32>(t664.x);
    r7i.y = bitcast<i32>(t664.y);
    r7.w = t664.z;
    // 1007: ge r1.w, r7.x, r7.y
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r7i.x) >= bitcast<f32>(r7i.y));
    // 1008: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 1009: mov r17.xy, r7.yxyy
    let t665 = r7i.yx;
    r17i.x = t665.x;
    r17i.y = t665.y;
    // 1010: mov r17.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t666 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r17i.z = t666.x;
    r17i.w = t666.y;
    // 1011: add r18.xy, r7.xyxx, -r17.xyxx
    let t667 = vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)) + (-vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)));
    r18.x = t667.x;
    r18.y = t667.y;
    // 1012: mov r18.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t668 = vec2<f32>(1.0, -1.0);
    r18.z = t668.x;
    r18.w = t668.y;
    // 1013: mad r17.xyzw, r1.w, r18.xyzw, r17.xyzw
    let t669 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.xyzw + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t669.x);
    r17i.y = bitcast<i32>(t669.y);
    r17i.z = bitcast<i32>(t669.z);
    r17i.w = bitcast<i32>(t669.w);
    // 1014: ge r1.w, r7.w, r17.x
    r1i.w = select(i32(0i), i32(-1i), r7.w >= bitcast<f32>(r17i.x));
    // 1015: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 1016: mov r7.xyz, r17.xywx
    let t670 = r17i.xyw;
    r7i.x = t670.x;
    r7i.y = t670.y;
    r7i.z = t670.z;
    // 1017: mov r17.xyw, r7.wywx
    let t671 = vec3<i32>(bitcast<i32>(r7.w), r7i.y, r7i.x);
    r17i.x = t671.x;
    r17i.y = t671.y;
    r17i.w = t671.z;
    // 1018: add r17.xyzw, -r7.xyzw, r17.xyzw
    let t672 = (-vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w)) + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t672.x);
    r17i.y = bitcast<i32>(t672.y);
    r17i.z = bitcast<i32>(t672.z);
    r17i.w = bitcast<i32>(t672.w);
    // 1019: mad r7.xyzw, r1.w, r17.xyzw, r7.xyzw
    let t673 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w);
    r7i.x = bitcast<i32>(t673.x);
    r7i.y = bitcast<i32>(t673.y);
    r7i.z = bitcast<i32>(t673.z);
    r7.w = t673.w;
    // 1020: min r1.w, r7.y, r7.w
    let t674 = min(bitcast<f32>(r7i.y), r7.w);
    r1i.w = bitcast<i32>(t674);
    // 1021: add r1.w, -r1.w, r7.x
    let t675 = (-bitcast<f32>(r1i.w)) + bitcast<f32>(r7i.x);
    r1i.w = bitcast<i32>(t675);
    // 1022: add r2.w, -r7.y, r7.w
    let t676 = (-bitcast<f32>(r7i.y)) + r7.w;
    r2i.w = bitcast<i32>(t676);
    // 1023: mad r3.x, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t677 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r3i.x = bitcast<i32>(t677);
    // 1024: div r2.w, r2.w, r3.x
    let t678 = bitcast<f32>(r2i.w) / bitcast<f32>(r3i.x);
    r2i.w = bitcast<i32>(t678);
    // 1025: add r2.w, r2.w, r7.z
    let t679 = bitcast<f32>(r2i.w) + bitcast<f32>(r7i.z);
    r2i.w = bitcast<i32>(t679);
    // 1026: add r3.x, r7.x, l(1.00000001e-10)
    let t680 = bitcast<f32>(r7i.x) + 1.0e-10;
    r3i.x = bitcast<i32>(t680);
    // 1027: div r1.w, r1.w, r3.x
    let t681 = bitcast<f32>(r1i.w) / bitcast<f32>(r3i.x);
    r1i.w = bitcast<i32>(t681);
    // 1028: ge r3.x, r12.y, r12.z
    r3i.x = select(i32(0i), i32(-1i), r12.y >= r12.z);
    // 1029: and r3.x, r3.x, l(1065353216)
    r3i.x = r3i.x & 1065353216i;
    // 1030: add r3.y, -r12.z, r12.y
    let t682 = (-r12.z) + r12.y;
    r3i.y = bitcast<i32>(t682);
    // 1031: mad r3.x, r3.x, r3.y, r12.z
    let t683 = bitcast<f32>(r3i.x) * bitcast<f32>(r3i.y) + r12.z;
    r3i.x = bitcast<i32>(t683);
    // 1032: ge r3.y, r12.x, r3.x
    r3i.y = select(i32(0i), i32(-1i), r12.x >= bitcast<f32>(r3i.x));
    // 1033: and r3.y, r3.y, l(1065353216)
    r3i.y = r3i.y & 1065353216i;
    // 1034: add r3.w, -r3.x, r12.x
    let t684 = (-bitcast<f32>(r3i.x)) + r12.x;
    r3i.w = bitcast<i32>(t684);
    // 1035: mad r3.x, r3.y, r3.w, r3.x
    let t685 = bitcast<f32>(r3i.y) * bitcast<f32>(r3i.w) + bitcast<f32>(r3i.x);
    r3i.x = bitcast<i32>(t685);
    // 1036: min r3.x, r7.x, r3.x
    let t686 = min(bitcast<f32>(r7i.x), bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t686);
    // 1037: add r7.xyz, |r2.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t687 = abs(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r7i.x = bitcast<i32>(t687.x);
    r7i.y = bitcast<i32>(t687.y);
    r7i.z = bitcast<i32>(t687.z);
    // 1038: frc r7.xyz, r7.xyzx
    let t688 = fract(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r7i.x = bitcast<i32>(t688.x);
    r7i.y = bitcast<i32>(t688.y);
    r7i.z = bitcast<i32>(t688.z);
    // 1039: mad r7.xyz, r7.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t689 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r7i.x = bitcast<i32>(t689.x);
    r7i.y = bitcast<i32>(t689.y);
    r7i.z = bitcast<i32>(t689.z);
    // 1040: add_sat r7.xyz, |r7.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t690 = saturate(abs(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r7i.x = bitcast<i32>(t690.x);
    r7i.y = bitcast<i32>(t690.y);
    r7i.z = bitcast<i32>(t690.z);
    // 1041: add r7.xyz, r7.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t691 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r7i.x = bitcast<i32>(t691.x);
    r7i.y = bitcast<i32>(t691.y);
    r7i.z = bitcast<i32>(t691.z);
    // 1042: mad r7.xyz, r1.w, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t692 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t692.x);
    r7i.y = bitcast<i32>(t692.y);
    r7i.z = bitcast<i32>(t692.z);
    // 1043: mul r1.w, r5.x, l(5.00000000e-01)
    let t693 = r5.x * 0.5;
    r1i.w = bitcast<i32>(t693);
    // 1044: max r1.w, r1.w, l(0.00000000e+00)
    let t694 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t694);
    // 1045: min r1.w, r1.w, l(5.00000000e-01)
    let t695 = min(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t695);
    // 1046: mad_sat r2.w, r13.y, l(-5.00000000e-01), l(1.00000000e+00)
    let t696 = saturate(r13.y * -0.5 + 1.0);
    r2i.w = bitcast<i32>(t696);
    // 1047: add r0.y, r0.y, -r2.w
    let t697 = bitcast<f32>(r0i.y) + (-bitcast<f32>(r2i.w));
    r0i.y = bitcast<i32>(t697);
    // 1048: mad_sat r0.y, r1.w, r0.y, r2.w
    let t698 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r0i.y) + bitcast<f32>(r2i.w));
    r0i.y = bitcast<i32>(t698);
    // 1049: mov_sat r5.x, r5.x
    r5.x = saturate(r5.x);
    // 1050: mul r1.w, r5.x, r5.y
    let t699 = r5.x * r5.y;
    r1i.w = bitcast<i32>(t699);
    // 1051: max r0.y, r0.y, r1.w
    let t700 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t700);
    // 1052: mad r3.xyw, r3.x, r7.xyxz, -r16.xyxz
    let t701 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + (-vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z)));
    r3i.x = bitcast<i32>(t701.x);
    r3i.y = bitcast<i32>(t701.y);
    r3i.w = bitcast<i32>(t701.z);
    // 1053: mad r3.xyw, r0.y, r3.xyxw, r16.xyxz
    let t702 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) + vec3<f32>(bitcast<f32>(r16i.x), r16.y, bitcast<f32>(r16i.z));
    r3i.x = bitcast<i32>(t702.x);
    r3i.y = bitcast<i32>(t702.y);
    r3i.w = bitcast<i32>(t702.z);
    // 1054: mad r0.y, r10.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t703 = bitcast<f32>(r10i.w) * -0.5 + 1.0;
    r0i.y = bitcast<i32>(t703);
    // 1055: add_sat r1.w, r8.w, l(2.00000003e-01)
    let t704 = saturate(bitcast<f32>(r8i.w) + 0.2);
    r1i.w = bitcast<i32>(t704);
    // 1056: add r1.w, r0.y, r1.w
    let t705 = bitcast<f32>(r0i.y) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t705);
    // 1057: mul r1.w, r1.w, l(-4.00000006e-01)
    let t706 = bitcast<f32>(r1i.w) * -0.4;
    r1i.w = bitcast<i32>(t706);
    // 1058: add r0.y, r0.y, r0.y
    let t707 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t707);
    // 1059: div r0.y, r1.w, r0.y
    let t708 = bitcast<f32>(r1i.w) / bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t708);
    // 1060: add_sat r0.y, r0.y, l(4.00000006e-01)
    let t709 = saturate(bitcast<f32>(r0i.y) + 0.4);
    r0i.y = bitcast<i32>(t709);
    // 1061: mul r0.y, r11.z, r0.y
    let t710 = r11.z * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t710);
    // 1062: mul r0.y, r6.w, r0.y
    let t711 = bitcast<f32>(r6i.w) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t711);
    // 1063: mul r0.y, r15.x, r0.y
    let t712 = bitcast<f32>(r15i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t712);
    // 1064: mul r0.y, r1.z, r0.y
    let t713 = r1.z * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t713);
    // 1065: mul r1.z, r0.z, r0.y
    r1.z = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.y);
    // 1066: mad r5.xyz, r11.xywx, r10.x, r2.x
    let t714 = vec3<f32>(r11.x, r11.y, bitcast<f32>(r11i.w)) * r10.xxx + r2.xxx;
    r5.x = t714.x;
    r5.y = t714.y;
    r5.z = t714.z;
    // 1067: mad r2.xyw, r8.xyxz, r10.y, r2.y
    let t715 = r8.xyz * r10.yyy + r2.yyy;
    r2.x = t715.x;
    r2.y = t715.y;
    r2i.w = bitcast<i32>(t715.z);
    // 1068: mul r2.xyw, r2.xyxw, r5.xyxz
    let t716 = vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.w)) * r5.xyz;
    r2.x = t716.x;
    r2.y = t716.y;
    r2i.w = bitcast<i32>(t716.z);
    // 1069: mad r5.xyz, r9.xyzx, r2.z, r0.w
    let t717 = r9.xyz * r2.zzz + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r5.x = t717.x;
    r5.y = t717.y;
    r5.z = t717.z;
    // 1070: mul r2.xyz, r2.xywx, r5.xyzx
    let t718 = vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.w)) * r5.xyz;
    r2.x = t718.x;
    r2.y = t718.y;
    r2.z = t718.z;
    // 1071: mul r2.xyz, r14.xyzx, r2.xyzx
    let t719 = r14.xyz * r2.xyz;
    r2.x = t719.x;
    r2.y = t719.y;
    r2.z = t719.z;
    // 1072: mul r2.xyz, r3.xywx, r2.xyzx
    let t720 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) * r2.xyz;
    r2.x = t720.x;
    r2.y = t720.y;
    r2.z = t720.z;
    // 1073: lt r0.w, l(5.00000000e-01), r1.z
    r0i.w = select(i32(0i), i32(-1i), 0.5 < r1.z);
    // 1074: mad r0.y, r0.y, r0.z, l(-5.00000000e-01)
    let t721 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.z) + -0.5;
    r0i.y = bitcast<i32>(t721);
    // 1075: mad r0.y, -r0.y, l(2.00000000e+00), l(1.00000000e+00)
    let t722 = (-bitcast<f32>(r0i.y)) * 2.0 + 1.0;
    r0i.y = bitcast<i32>(t722);
    // 1076: add r3.xyw, -r4.xzxw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t723 = (-r4.xzw) + vec3<f32>(1.0, 1.0, 1.0);
    r3i.x = bitcast<i32>(t723.x);
    r3i.y = bitcast<i32>(t723.y);
    r3i.w = bitcast<i32>(t723.z);
    // 1077: mad r3.xyw, -r0.y, r3.xyxw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t724 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y))) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r3i.x = bitcast<i32>(t724.x);
    r3i.y = bitcast<i32>(t724.y);
    r3i.w = bitcast<i32>(t724.z);
    // 1078: add r0.y, r1.z, r1.z
    let t725 = r1.z + r1.z;
    r0i.y = bitcast<i32>(t725);
    // 1079: mul r4.xyz, r4.xzwx, r0.y
    let t726 = r4.xzw * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r4.x = t726.x;
    r4.y = t726.y;
    r4.z = t726.z;
    // 1080: movc_sat r0.yzw, r0.w, r3.xxyw, r4.xxyz
    let t727 = saturate(select(r4.xyz, vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)), (r0i.www != vec3<i32>(0i))));
    r0i.y = bitcast<i32>(t727.x);
    r0i.z = bitcast<i32>(t727.y);
    r0i.w = bitcast<i32>(t727.z);
    // 1081: mad r0.yzw, r6.xxyz, r2.xxyz, r0.yyzw
    let t728 = vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)) * r2.xyz + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t728.x);
    r0i.z = bitcast<i32>(t728.y);
    r0i.w = bitcast<i32>(t728.z);
    // 1082: add r0.yzw, r0.yyzw, r13.xxzw
    let t729 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(r13.x, r13.z, bitcast<f32>(r13i.w));
    r0i.y = bitcast<i32>(t729.x);
    r0i.z = bitcast<i32>(t729.y);
    r0i.w = bitcast<i32>(t729.z);
    // 1083: mad r0.x, r0.x, l(1.50000036e-01), l(9.49999988e-01)
    let t730 = bitcast<f32>(r0i.x) * 0.15000004 + 0.95;
    r0i.x = bitcast<i32>(t730);
    // 1084: max r0.xyzw, r0.xyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t731 = max(vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t731.x);
    r0i.y = bitcast<i32>(t731.y);
    r0i.z = bitcast<i32>(t731.z);
    r0i.w = bitcast<i32>(t731.w);
    // 1085: min r0.xyz, r0.x, r0.yzwy
    let t732 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.x = bitcast<i32>(t732.x);
    r0i.y = bitcast<i32>(t732.y);
    r0i.z = bitcast<i32>(t732.z);
    // 1086: mad r0.w, cb3[21].x, l(8.00000012e-01), l(2.00000003e-01)
    let t733 = m.ext[21].x * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t733);
    // 1087: add r2.xyz, -r0.xyzx, cb3[19].xyzx
    let t734 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[19].xyz;
    r2.x = t734.x;
    r2.y = t734.y;
    r2.z = t734.z;
    // 1088: mad r0.xyz, r0.w, r2.xyzx, r0.xyzx
    let t735 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t735.x);
    r0i.y = bitcast<i32>(t735.y);
    r0i.z = bitcast<i32>(t735.z);
    // 1089: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t736 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t736.x);
    r0i.y = bitcast<i32>(t736.y);
    r0i.z = bitcast<i32>(t736.z);
    // 1090: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t737 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0i.x = bitcast<i32>(t737.x);
    r0i.y = bitcast<i32>(t737.y);
    r0i.z = bitcast<i32>(t737.z);
    // 1091: mad_sat r2.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t738 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r2.x = t738.x;
    r2.y = t738.y;
    r2.z = t738.z;
    // 1092: mul r3.xyw, r0.xyxz, r2.xyxz
    let t739 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r2.xyz;
    r3i.x = bitcast<i32>(t739.x);
    r3i.y = bitcast<i32>(t739.y);
    r3i.w = bitcast<i32>(t739.z);
    // 1093: mov_sat r0.w, cb0[58].x
    let t740 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t740);
    // 1094: mad r0.xyz, -r0.xyzx, r2.xyzx, cb0[59].xyzx
    let t741 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * r2.xyz + vec4<f32>(0.0).xyz;
    r0i.x = bitcast<i32>(t741.x);
    r0i.y = bitcast<i32>(t741.y);
    r0i.z = bitcast<i32>(t741.z);
    // 1095: mad o0.xyz, r0.w, r0.xyzx, r3.xywx
    let t742 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.w));
    o0.x = t742.x;
    o0.y = t742.y;
    o0.z = t742.z;
    // 1096: mul r0.xy, r1.xyxx, cb0[22].xyxx
    let t743 = r1.xy * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t743.x);
    r0i.y = bitcast<i32>(t743.y);
    // 1097: lt r0.z, cb0[21].x, l(0.00000000e+00)
    r0i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1098: mad r0.w, -r1.y, cb0[22].y, cb0[22].y
    let t744 = (-r1.y) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.w = bitcast<i32>(t744);
    // 1099: movc r0.y, r0.z, r0.w, r0.y
    r0i.y = select(r0i.y, r0i.w, (r0i.z != i32(0i)));
    // 1100: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t745 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t745.x);
    r0i.y = bitcast<i32>(t745.y);
    // 1101: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1102: frc r0.x, |r0.x|
    let t746 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t746);
    // 1103: movc r0.x, r0.z, r0.x, -r0.x
    let t747 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t747);
    // 1104: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1105: frc r0.y, |r0.y|
    let t748 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t748);
    // 1106: movc r0.y, r0.z, r0.y, -r0.y
    let t749 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t749);
    // 1107: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t750 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t750.x);
    r0i.y = bitcast<i32>(t750.y);
    // 1108: ftoi r0.xy, r0.xyxx
    let t751 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t751.x;
    r0i.y = t751.y;
    // 1109: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1110: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1111: mul r0.x, l(6.25000000e-02), icb[r0.x + 0].x
    let t752 = 0.0625 * ac_skin_body_line_icb[r0i.x + 0].x;
    r0i.x = bitcast<i32>(t752);
    // 1112: mul_sat r0.y, cb3[20].w, l(1.00001001e+00)
    let t753 = saturate(m.ext[20].w * 1.00001);
    r0i.y = bitcast<i32>(t753);
    // 1113: ge r0.x, r0.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1114: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 1115: mad r1.xyzw, v5.xyzw, cb3[1].xyxy, cb3[1].zwzw
    let t754 = v5.xyzw * m.ext[1].xyxy + m.ext[1].zwzw;
    r1.x = t754.x;
    r1.y = t754.y;
    r1.z = t754.z;
    r1i.w = bitcast<i32>(t754.w);
    // 1116: add r0.yz, -r1.xxyx, r1.zzwz
    let t755 = (-r1.xy) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t755.x);
    r0i.z = bitcast<i32>(t755.y);
    // 1117: mad r0.yz, cb3[20].x, r0.yyzy, r1.xxyx
    let t756 = m.ext[20].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r1.xy;
    r0i.y = bitcast<i32>(t756.x);
    r0i.z = bitcast<i32>(t756.y);
    // 1118: sample_indexable(texture2d) r1.xyz, r0.yzyy, t12.xyzw, s13
    let t757 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1.x = t757.x;
    r1.y = t757.y;
    r1.z = t757.z;
    // 1119: sample_indexable(texture2d) r0.yzw, r0.yzyy, t13.wxyz, s14
    let t758 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t758.x);
    r0i.z = bitcast<i32>(t758.y);
    r0i.w = bitcast<i32>(t758.z);
    // 1120: round_ne r1.w, cb3[20].z
    let t759 = round(m.ext[20].z);
    r1i.w = bitcast<i32>(t759);
    // 1121: add r0.yzw, -r0.zzyw, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t760 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t760.x);
    r0i.z = bitcast<i32>(t760.y);
    r0i.w = bitcast<i32>(t760.z);
    // 1122: max r0.y, r0.y, r1.w
    let t761 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t761);
    // 1123: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t762 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t762);
    // 1124: round_ne r2.x, cb3[25].x
    r2.x = round(m.color2.x);
    // 1125: add r1.xyz, -r1.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t763 = (-r1.yzx) + vec3<f32>(2.0, 1.0, 1.0);
    r1.x = t763.x;
    r1.y = t763.y;
    r1.z = t763.z;
    // 1126: max r1.x, r1.x, r2.x
    r1.x = max(r1.x, r2.x);
    // 1127: add_sat r1.x, r1.x, l(-1.00000000e+00)
    r1.x = saturate(r1.x + -1.0);
    // 1128: min r0.zw, r0.zzzw, r1.yyyz
    let t764 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), r1.yz);
    r0i.z = bitcast<i32>(t764.x);
    r0i.w = bitcast<i32>(t764.y);
    // 1129: max r0.z, r0.z, r1.w
    let t765 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t765);
    // 1130: min r0.y, r0.y, r0.z
    let t766 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t766);
    // 1131: max r0.z, r0.w, r2.x
    let t767 = max(bitcast<f32>(r0i.w), r2.x);
    r0i.z = bitcast<i32>(t767);
    // 1132: min r0.z, r1.x, r0.z
    let t768 = min(r1.x, bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t768);
    // 1133: min r0.y, r0.z, r0.y
    let t769 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t769);
    // 1134: round_ne r0.y, r0.y
    let t770 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t770);
    // 1135: mul r0.x, r0.y, r0.x
    let t771 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t771);
    // 1136: mul r0.y, r3.z, cb3[20].y
    let t772 = r3.z * m.ext[20].y;
    r0i.y = bitcast<i32>(t772);
    // 1137: round_pi r0.y, r0.y
    let t773 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t773);
    // 1138: add r0.z, v6.w, -cb0[21].y
    let t774 = v6.w + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r0i.z = bitcast<i32>(t774);
    // 1139: add r0.z, r0.z, l(-5.00000000e+00)
    let t775 = bitcast<f32>(r0i.z) + -5.0;
    r0i.z = bitcast<i32>(t775);
    // 1140: mul_sat r0.z, r0.z, l(1.00000001e-01)
    let t776 = saturate(bitcast<f32>(r0i.z) * 0.1);
    r0i.z = bitcast<i32>(t776);
    // 1141: mul r0.x, r0.y, r0.x
    let t777 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t777);
    // 1142: add r0.y, -r0.z, l(1.00000000e+00)
    let t778 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.y = bitcast<i32>(t778);
    // 1143: mul_sat o0.w, r0.y, r0.x
    let t779 = saturate(bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x));
    o0.w = t779;
    // 1144: ret
    return o0;
}

// AC/skin_body, pass ShadowCaster, pixel program.
const ac_skin_body_cut_icb = array<vec4<f32>, 16>(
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
fn ac_skin_body_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 31: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t1 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t1.x;
    r0i.z = t1.y;
    // 32: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 33: mul r0.xyz, r0.xyzx, v1.xywx
    let t2 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t2.x);
    r0i.y = bitcast<i32>(t2.y);
    r0i.z = bitcast<i32>(t2.z);
    // 34: mul r0.w, r0.y, l(5.00000000e-01)
    let t3 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t3);
    // 35: add r0.xy, r0.z, r0.xwxx
    let t4 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    // 36: div r0.xy, r0.xyxx, v1.w
    let t5 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    // 37: mad r0.z, -r0.y, cb0[22].y, cb0[22].y
    let t6 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.z = bitcast<i32>(t6);
    // 38: mul r0.xy, r0.xyxx, cb0[22].xyxx
    let t7 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    // 39: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 40: movc r0.y, r0.w, r0.z, r0.y
    r0i.y = select(r0i.y, r0i.z, (r0i.w != i32(0i)));
    // 41: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t8 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 42: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 43: frc r0.y, |r0.y|
    let t9 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t9);
    // 44: movc r0.y, r0.z, r0.y, -r0.y
    let t10 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t10);
    // 45: mul r0.y, r0.y, l(4.00000000e+00)
    let t11 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t11);
    // 46: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 47: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 48: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 49: frc r0.x, |r0.x|
    let t12 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t12);
    // 50: movc r0.x, r0.z, r0.x, -r0.x
    let t13 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t13);
    // 51: mul r0.x, r0.x, l(4.00000000e+00)
    let t14 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t14);
    // 52: ftoi r0.x, r0.x
    r0i.x = i32(bitcast<f32>(r0i.x));
    // 53: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 54: mul r0.x, l(6.25000000e-02), icb[r0.x + 0].x
    let t15 = 0.0625 * ac_skin_body_cut_icb[r0i.x + 0].x;
    r0i.x = bitcast<i32>(t15);
    // 55: mul_sat r0.y, cb1[20].w, l(1.00001001e+00)
    let t16 = saturate(m.ext[20].w * 1.00001);
    r0i.y = bitcast<i32>(t16);
    // 56: ge r0.x, r0.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 57: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 58: mad r1.xyzw, v2.xyzw, cb1[1].xyxy, cb1[1].zwzw
    r1 = v2.xyzw * m.ext[1].xyxy + m.ext[1].zwzw;
    // 59: add r0.yz, -r1.xxyx, r1.zzwz
    let t17 = (-r1.xy) + r1.zw;
    r0i.y = bitcast<i32>(t17.x);
    r0i.z = bitcast<i32>(t17.y);
    // 60: mad r0.yz, cb1[20].x, r0.yyzy, r1.xxyx
    let t18 = m.ext[20].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r1.xy;
    r0i.y = bitcast<i32>(t18.x);
    r0i.z = bitcast<i32>(t18.y);
    // 61: sample_indexable(texture2d) r1.xyz, r0.yzyy, t1.xyzw, s1
    let t19 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1.x = t19.x;
    r1.y = t19.y;
    r1.z = t19.z;
    // 62: sample_indexable(texture2d) r0.yzw, r0.yzyy, t0.wxyz, s0
    let t20 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t20.x);
    r0i.z = bitcast<i32>(t20.y);
    r0i.w = bitcast<i32>(t20.z);
    // 63: add r0.yzw, -r0.zzwy, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t21 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w), bitcast<f32>(r0i.y))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t21.x);
    r0i.z = bitcast<i32>(t21.y);
    r0i.w = bitcast<i32>(t21.z);
    // 64: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t22 = (-r1.yxz) + vec3<f32>(2.0, 1.0, 1.0);
    r1.x = t22.x;
    r1.y = t22.y;
    r1.z = t22.z;
    // 65: round_ne r1.w, cb1[20].z
    r1.w = round(m.ext[20].z);
    // 66: max r1.x, r1.x, r1.w
    r1.x = max(r1.x, r1.w);
    // 67: min r0.zw, r0.zzzw, r1.yyyz
    let t23 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), r1.yz);
    r0i.z = bitcast<i32>(t23.x);
    r0i.w = bitcast<i32>(t23.y);
    // 68: max r0.z, r0.z, r1.w
    let t24 = max(bitcast<f32>(r0i.z), r1.w);
    r0i.z = bitcast<i32>(t24);
    // 69: add_sat r1.x, r1.x, l(-1.00000000e+00)
    r1.x = saturate(r1.x + -1.0);
    // 70: min r0.z, r0.z, r1.x
    let t25 = min(bitcast<f32>(r0i.z), r1.x);
    r0i.z = bitcast<i32>(t25);
    // 71: round_ne r1.x, cb1[25].x
    r1.x = round(m.color2.x);
    // 72: max r0.yw, r0.yyyw, r1.x
    let t26 = max(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), r1.xx);
    r0i.y = bitcast<i32>(t26.x);
    r0i.w = bitcast<i32>(t26.y);
    // 73: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t27 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t27);
    // 74: min r0.y, r0.y, r0.w
    let t28 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t28);
    // 75: min r0.y, r0.y, r0.z
    let t29 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t29);
    // 76: round_ne r0.y, r0.y
    let t30 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t30);
    // 77: mad r0.x, r0.x, r0.y, l(-5.00000000e-01)
    let t31 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + -0.5;
    r0i.x = bitcast<i32>(t31);
    // 78: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 79: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 80: mov o0.xyzw, l(0, 0, 0, 0)
    o0 = vec4<f32>(0.0, 0.0, 0.0, 0.0);
    // 81: ret
    return o0;
}

// What casts no shadow.
fn ac_cut(i: VsOut) {
    _ = ac_skin_body_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_skin_body_line(i, false, ac_main_shadow(i));
}
