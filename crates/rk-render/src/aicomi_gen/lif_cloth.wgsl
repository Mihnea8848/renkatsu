// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// LIF/lif_main_cloth, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const lif_cloth_icb = array<vec4<f32>, 19>(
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
fn lif_cloth(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = vec4<f32>(i.world, 1.0);
    let v2 = AC_SHADOW_COORD;
    let v3 = vec4<f32>(i.uv0, i.uv1);
    let v4 = vec4<f32>(i.tangent, 0.0);
    let v5 = vec4<f32>(i.normal, 0.0);
    let v6 = vec4<f32>(i.bitangent, 0.0);
    let v8 = vec4<f32>(i.clip.xy / g.screen.xy, 0.0, 1.0);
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
    // 62: add r0.xyz, -v1.xyzx, cb0[16].xyzx
    let t1 = (-v1.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    r0i.z = bitcast<i32>(t1.z);
    // 63: dp3 r0.w, r0.xyzx, r0.xyzx
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.w = bitcast<i32>(t2);
    // 64: rsq r0.w, r0.w
    let t3 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t3);
    // 65: mul r0.xyz, r0.w, r0.xyzx
    let t4 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    r0i.z = bitcast<i32>(t4.z);
    // 66: mad r1.xy, v3.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t5 = v3.xy * m.ext[9].xy + m.ext[9].zw;
    r1.x = t5.x;
    r1.y = t5.y;
    // 67: sample r1.xyzw, r1.xyxx, t0.xyzw, s3
    let t6 = ac_sample(detail_tex, 2u, r1.xy, vec4<f32>(0.0)).xyzw;
    r1.x = t6.x;
    r1.y = t6.y;
    r1i.z = bitcast<i32>(t6.z);
    r1i.w = bitcast<i32>(t6.w);
    // 68: add r0.w, -r1.y, l(1.00000000e+00)
    let t7 = (-r1.y) + 1.0;
    r0i.w = bitcast<i32>(t7);
    // 69: mad_sat r0.w, r0.w, l(3.00000000e+00), l(-2.50000000e+00)
    let t8 = saturate(bitcast<f32>(r0i.w) * 3.0 + -2.5);
    r0i.w = bitcast<i32>(t8);
    // 70: mov r1.x, v4.x
    r1.x = v4.x;
    // 71: mov r1.y, v6.x
    r1.y = v6.x;
    // 72: mov r1.z, v5.x
    r1i.z = bitcast<i32>(v5.x);
    // 73: mov r2.x, v4.y
    r2.x = v4.y;
    // 74: mov r2.y, v6.y
    r2.y = v6.y;
    // 75: mov r2.z, v5.y
    r2i.z = bitcast<i32>(v5.y);
    // 76: mul r3.xyz, r0.y, r2.xyzx
    let t9 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z));
    r3.x = t9.x;
    r3.y = t9.y;
    r3.z = t9.z;
    // 77: mad r3.xyz, r1.xyzx, r0.x, r3.xyzx
    let t10 = vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + r3.xyz;
    r3.x = t10.x;
    r3.y = t10.y;
    r3.z = t10.z;
    // 78: mov r4.x, v4.z
    r4.x = v4.z;
    // 79: mov r4.y, v6.z
    r4.y = v6.z;
    // 80: mov r4.z, v5.z
    r4.z = v5.z;
    // 81: mad r3.xyz, r4.xyzx, r0.z, r3.xyzx
    let t11 = r4.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r3.xyz;
    r3.x = t11.x;
    r3.y = t11.y;
    r3.z = t11.z;
    // 82: dp3 r1.w, r3.xyzx, r3.xyzx
    let t12 = dot(r3.xyz, r3.xyz);
    r1i.w = bitcast<i32>(t12);
    // 83: max r1.w, r1.w, l(1.17549435e-38)
    let t13 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t13);
    // 84: rsq r1.w, r1.w
    let t14 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t14);
    // 85: mul r3.xyz, r1.w, r3.xyzx
    let t15 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r3.xyz;
    r3.x = t15.x;
    r3.y = t15.y;
    r3.z = t15.z;
    // 86: mul r1.w, cb4[21].x, l(5.00000000e-01)
    let t16 = m.ext[21].x * 0.5;
    r1i.w = bitcast<i32>(t16);
    // 87: mad r0.w, r0.w, cb4[21].x, -r1.w
    let t17 = bitcast<f32>(r0i.w) * m.ext[21].x + (-bitcast<f32>(r1i.w));
    r0i.w = bitcast<i32>(t17);
    // 88: dp3 r1.w, r3.xyzx, r3.xyzx
    let t18 = dot(r3.xyz, r3.xyz);
    r1i.w = bitcast<i32>(t18);
    // 89: rsq r1.w, r1.w
    let t19 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t19);
    // 90: mul r3.xy, r1.w, r3.xyxx
    let t20 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r3.xy;
    r3.x = t20.x;
    r3.y = t20.y;
    // 91: mad r1.w, r3.z, r1.w, l(4.19999987e-01)
    let t21 = r3.z * bitcast<f32>(r1i.w) + 0.42;
    r1i.w = bitcast<i32>(t21);
    // 92: div r3.xy, r3.xyxx, r1.w
    let t22 = r3.xy / vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r3.x = t22.x;
    r3.y = t22.y;
    // 93: mad r3.yz, r0.w, r3.yyxy, v3.yyxy
    let t23 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.yx + v3.yx;
    r3.y = t23.x;
    r3.z = t23.y;
    // 94: sample r5.xyzw, r3.zyzz, t1.xyzw, s2
    r5 = ac_sample(alpha_mask_tex, 4u, r3.zy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyzw;
    // 95: mul r5.x, r5.x, r5.w
    r5.x = r5.x * r5.w;
    // 96: mad r5.xy, r5.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t24 = r5.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r5.x = t24.x;
    r5.y = t24.y;
    // 97: dp2 r0.w, r5.xyxx, r5.xyxx
    let t25 = dot(r5.xy, r5.xy);
    r0i.w = bitcast<i32>(t25);
    // 98: min r0.w, r0.w, l(1.00000000e+00)
    let t26 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t26);
    // 99: add r0.w, -r0.w, l(1.00000000e+00)
    let t27 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t27);
    // 100: sqrt r0.w, r0.w
    let t28 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t28);
    // 101: max r0.w, r0.w, l(1.00000002e-16)
    let t29 = max(bitcast<f32>(r0i.w), 1.0e-16);
    r0i.w = bitcast<i32>(t29);
    // 102: mul r5.xy, r5.xyxx, cb4[20].z
    let t30 = r5.xy * m.ext[20].zz;
    r5.x = t30.x;
    r5.y = t30.y;
    // 103: mov_sat r1.w, cb4[20].z
    let t31 = saturate(m.ext[20].z);
    r1i.w = bitcast<i32>(t31);
    // 104: add r0.w, r0.w, l(-1.00000000e+00)
    let t32 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t32);
    // 105: mad r0.w, r1.w, r0.w, l(1.00000000e+00)
    let t33 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t33);
    // 106: mad r6.xy, cb4[5].zwzz, v3.xyxx, cb4[5].xyxx
    let t34 = m.ext[5].zw * v3.xy + m.ext[5].xy;
    r6i.x = bitcast<i32>(t34.x);
    r6i.y = bitcast<i32>(t34.y);
    // 107: sample r7.xyzw, r6.xyxx, t2.xyzw, s4
    r7 = ac_sample(liquid_tex, 13u, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)), vec4<f32>(0.0)).xyzw;
    // 108: add_sat r5.zw, cb4[20].yyyx, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t35 = saturate(m.ext[20].yx + vec2<f32>(-1.0, -1.0));
    r5.z = t35.x;
    r5.w = t35.y;
    // 109: mad r7.zw, v3.xxxy, cb4[7].xxxy, cb4[7].zzzw
    let t36 = v3.xy * m.ext[7].xy + m.ext[7].zw;
    r7.z = t36.x;
    r7.w = t36.y;
    // 110: sample r8.xyzw, r7.zwzz, t3.xyzw, s5
    let t37 = ac_sample(over3_tex, 7u, r7.zw, vec4<f32>(0.0)).xyzw;
    r8i.x = bitcast<i32>(t37.x);
    r8i.y = bitcast<i32>(t37.y);
    r8.z = t37.z;
    r8.w = t37.w;
    // 111: max r9.xyz, r8.zzyz, r8.yxxy
    let t38 = max(vec3<f32>(r8.z, r8.z, bitcast<f32>(r8i.y)), vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)));
    r9.x = t38.x;
    r9.y = t38.y;
    r9.z = t38.z;
    // 112: add_sat r9.xyz, r8.xyzx, -r9.xyzx
    let t39 = saturate(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + (-r9.xyz));
    r9.x = t39.x;
    r9.y = t39.y;
    r9.z = t39.z;
    // 113: add_sat r10.xyz, cb4[19].wzyw, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t40 = saturate(m.ext[19].wzy + vec3<f32>(-1.0, -1.0, -1.0));
    r10i.x = bitcast<i32>(t40.x);
    r10i.y = bitcast<i32>(t40.y);
    r10.z = t40.z;
    // 114: min r7.zw, r8.yyyz, r8.xxxy
    let t41 = min(vec2<f32>(bitcast<f32>(r8i.y), r8.z), vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r7.z = t41.x;
    r7.w = t41.y;
    // 115: add r7.zw, r7.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000001e-01, -1.00000001e-01)
    let t42 = r7.zw + vec2<f32>(-0.1, -0.1);
    r7.z = t42.x;
    r7.w = t42.y;
    // 116: mul_sat r7.zw, r7.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.11111116e+00, 1.11111116e+00)
    let t43 = saturate(r7.zw * vec2<f32>(1.1111112, 1.1111112));
    r7.z = t43.x;
    r7.w = t43.y;
    // 117: mul r5.zw, r5.zzzw, r7.y
    let t44 = r5.zw * r7.yy;
    r5.z = t44.x;
    r5.w = t44.y;
    // 118: mul r8.xy, r7.x, cb4[20].yxyy
    let t45 = r7.xx * m.ext[20].yx;
    r8i.x = bitcast<i32>(t45.x);
    r8i.y = bitcast<i32>(t45.y);
    // 119: max r5.zw, r5.zzzw, r8.xxxy
    let t46 = max(r5.zw, vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r5.z = t46.x;
    r5.w = t46.y;
    // 120: min r5.zw, r9.xxxy, r5.zzzw
    let t47 = min(r9.xy, r5.zw);
    r5.z = t47.x;
    r5.w = t47.y;
    // 121: add r1.w, r5.w, r5.z
    let t48 = r5.w + r5.z;
    r1i.w = bitcast<i32>(t48);
    // 122: mul r8.xyz, r7.y, r10.xyzx
    let t49 = r7.yyy * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z);
    r8i.x = bitcast<i32>(t49.x);
    r8i.y = bitcast<i32>(t49.y);
    r8.z = t49.z;
    // 123: mul r9.xyw, r7.x, cb4[19].wzwy
    let t50 = r7.xxx * m.ext[19].wzy;
    r9.x = t50.x;
    r9.y = t50.y;
    r9i.w = bitcast<i32>(t50.z);
    // 124: max r8.xyz, r8.xyzx, r9.xywx
    let t51 = max(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(r9.x, r9.y, bitcast<f32>(r9i.w)));
    r8i.x = bitcast<i32>(t51.x);
    r8i.y = bitcast<i32>(t51.y);
    r8.z = t51.z;
    // 125: min r2.w, r9.z, r8.x
    let t52 = min(r9.z, bitcast<f32>(r8i.x));
    r2i.w = bitcast<i32>(t52);
    // 126: add r1.w, r1.w, r2.w
    let t53 = bitcast<f32>(r1i.w) + bitcast<f32>(r2i.w);
    r1i.w = bitcast<i32>(t53);
    // 127: min r5.zw, r7.zzzw, r8.yyyz
    let t54 = min(r7.zw, vec2<f32>(bitcast<f32>(r8i.y), r8.z));
    r5.z = t54.x;
    r5.w = t54.y;
    // 128: add r1.w, r1.w, r5.z
    let t55 = bitcast<f32>(r1i.w) + r5.z;
    r1i.w = bitcast<i32>(t55);
    // 129: add_sat r1.w, r5.w, r1.w
    let t56 = saturate(r5.w + bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t56);
    // 130: mad r2.w, r1.w, l(2.00000000e+00), l(-3.00000012e-01)
    let t57 = bitcast<f32>(r1i.w) * 2.0 + -0.3;
    r2i.w = bitcast<i32>(t57);
    // 131: mul r2.w, r2.w, l(3.00000000e+00)
    let t58 = bitcast<f32>(r2i.w) * 3.0;
    r2i.w = bitcast<i32>(t58);
    // 132: add r6.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 9.11249965e-03, 9.11249965e-03)
    let t59 = vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(0.0091125, 0.0091125);
    r6.z = t59.x;
    r6.w = t59.y;
    // 133: sample r8.xyzw, r6.zyzz, t2.xyzw, s4
    let t60 = ac_sample(liquid_tex, 13u, vec2<f32>(r6.z, bitcast<f32>(r6i.y)), vec4<f32>(0.0)).xyzw;
    r8i.x = bitcast<i32>(t60.x);
    r8i.y = bitcast<i32>(t60.y);
    r8.z = t60.z;
    r8.w = t60.w;
    // 134: add r4.w, -r7.y, r8.y
    r4.w = (-r7.y) + bitcast<f32>(r8i.y);
    // 135: mul r8.x, r2.w, r4.w
    let t61 = bitcast<f32>(r2i.w) * r4.w;
    r8i.x = bitcast<i32>(t61);
    // 136: sample r6.xyzw, r6.xwxx, t2.xyzw, s4
    let t62 = ac_sample(liquid_tex, 13u, vec2<f32>(bitcast<f32>(r6i.x), r6.w), vec4<f32>(0.0)).xyzw;
    r6i.x = bitcast<i32>(t62.x);
    r6i.y = bitcast<i32>(t62.y);
    r6.z = t62.z;
    r6.w = t62.w;
    // 137: add r4.w, -r7.y, r6.y
    r4.w = (-r7.y) + bitcast<f32>(r6i.y);
    // 138: mul r8.y, r2.w, r4.w
    let t63 = bitcast<f32>(r2i.w) * r4.w;
    r8i.y = bitcast<i32>(t63);
    // 139: mov r8.zw, l(0, 0, 0, 1.00000000e+00)
    let t64 = vec2<f32>(0.0, 1.0);
    r8.z = t64.x;
    r8.w = t64.y;
    // 140: add r6.xyz, -r8.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t65 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(0.0, 0.0, 1.0);
    r6i.x = bitcast<i32>(t65.x);
    r6i.y = bitcast<i32>(t65.y);
    r6.z = t65.z;
    // 141: dp3 r2.w, r6.xyzx, r6.xyzx
    let t66 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    r2i.w = bitcast<i32>(t66);
    // 142: rsq r2.w, r2.w
    let t67 = inverseSqrt(bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t67);
    // 143: mad r6.xyz, r6.xyzx, r2.w, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t68 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + vec3<f32>(-0.0, -0.0, -1.0);
    r6i.x = bitcast<i32>(t68.x);
    r6i.y = bitcast<i32>(t68.y);
    r6.z = t68.z;
    // 144: mad r6.xyz, r1.w, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t69 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + vec3<f32>(0.0, 0.0, 1.0);
    r6i.x = bitcast<i32>(t69.x);
    r6i.y = bitcast<i32>(t69.y);
    r6.z = t69.z;
    // 145: dp3 r2.w, r6.xyzx, r6.xyzx
    let t70 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    r2i.w = bitcast<i32>(t70);
    // 146: rsq r2.w, r2.w
    let t71 = inverseSqrt(bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t71);
    // 147: mul r6.xyz, r2.w, r6.xyzx
    let t72 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r6i.x = bitcast<i32>(t72.x);
    r6i.y = bitcast<i32>(t72.y);
    r6.z = t72.z;
    // 148: mul r7.xyz, r0.w, r6.xyzx
    let t73 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r7.x = t73.x;
    r7.y = t73.y;
    r7.z = t73.z;
    // 149: mad r7.xy, r5.xyxx, r6.z, r7.xyxx
    let t74 = r5.xy * r6.zz + r7.xy;
    r7.x = t74.x;
    r7.y = t74.y;
    // 150: dp3 r0.w, r7.xyzx, r7.xyzx
    let t75 = dot(r7.xyz, r7.xyz);
    r0i.w = bitcast<i32>(t75);
    // 151: rsq r0.w, r0.w
    let t76 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t76);
    // 152: mul r5.xyz, r0.w, r7.xyzx
    let t77 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r7.xyz;
    r5.x = t77.x;
    r5.y = t77.y;
    r5.z = t77.z;
    // 153: sample r7.xyzw, r3.zyzz, t0.xyzw, s3
    r7 = ac_sample(detail_tex, 2u, r3.zy, vec4<f32>(0.0)).xyzw;
    // 154: add r0.w, -r7.y, l(1.00000000e+00)
    let t78 = (-r7.y) + 1.0;
    r0i.w = bitcast<i32>(t78);
    // 155: add r2.w, -r0.w, l(1.00000000e+00)
    let t79 = (-bitcast<f32>(r0i.w)) + 1.0;
    r2i.w = bitcast<i32>(t79);
    // 156: add r4.w, -r2.w, l(1.00000000e+00)
    r4.w = (-bitcast<f32>(r2i.w)) + 1.0;
    // 157: dp3 r8.x, r1.xyzx, r5.xyzx
    let t80 = dot(vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)), r5.xyz);
    r8i.x = bitcast<i32>(t80);
    // 158: dp3 r8.y, r2.xyzx, r5.xyzx
    let t81 = dot(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)), r5.xyz);
    r8i.y = bitcast<i32>(t81);
    // 159: dp3 r8.z, r4.xyzx, r5.xyzx
    r8.z = dot(r4.xyz, r5.xyz);
    // 160: dp3 r5.x, -r0.xyzx, r8.xyzx
    r5.x = dot((-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z));
    // 161: add r5.x, r5.x, r5.x
    r5.x = r5.x + r5.x;
    // 162: mad r5.xyz, r8.xyzx, -r5.x, -r0.xyzx
    let t82 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * (-r5.xxx) + (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r5.x = t82.x;
    r5.y = t82.y;
    r5.z = t82.z;
    // 163: mul r9.xyzw, cb4[16].yxyx, l(2.50000000e-01, 5.00000000e-01, 1.00000001e-01, 1.00000001e-01)
    let t83 = m.ext[16].yxyx * vec4<f32>(0.25, 0.5, 0.1, 0.1);
    r9.x = t83.x;
    r9.y = t83.y;
    r9.z = t83.z;
    r9i.w = bitcast<i32>(t83.w);
    // 164: max r7.yz, r9.yywy, r9.xxzx
    let t84 = max(vec2<f32>(r9.y, bitcast<f32>(r9i.w)), r9.xz);
    r7.y = t84.x;
    r7.z = t84.y;
    // 165: mul r5.w, r4.w, r7.z
    r5.w = r4.w * r7.z;
    // 166: mad r6.w, -r7.y, r4.w, l(1.00000000e+00)
    r6.w = (-r7.y) * r4.w + 1.0;
    // 167: mad r7.y, -r6.w, l(6.99999988e-01), l(1.70000005e+00)
    r7.y = (-r6.w) * 0.7 + 1.7;
    // 168: mul r6.w, r6.w, r7.y
    r6.w = r6.w * r7.y;
    // 169: mul r6.w, r6.w, l(6.00000000e+00)
    r6.w = r6.w * 6.0;
    // 170: sample_l r9.xyzw, r5.xyzx, t10.xyzw, s0, r6.w
    let t85 = vec4<f32>(1.0).xyzw;
    r9.x = t85.x;
    r9.y = t85.y;
    r9.z = t85.z;
    r9i.w = bitcast<i32>(t85.w);
    // 171: add r5.x, r9.w, l(-1.00000000e+00)
    r5.x = bitcast<f32>(r9i.w) + -1.0;
    // 172: mad r5.x, cb2[15].w, r5.x, l(1.00000000e+00)
    r5.x = vec4<f32>(0.0).w * r5.x + 1.0;
    // 173: max r5.x, r5.x, l(0.00000000e+00)
    r5.x = max(r5.x, 0.0);
    // 174: log r5.x, r5.x
    r5.x = log2(r5.x);
    // 175: mul r5.x, r5.x, cb2[15].y
    r5.x = r5.x * vec4<f32>(0.0).y;
    // 176: exp r5.x, r5.x
    r5.x = exp2(r5.x);
    // 177: mul r5.x, r5.x, cb2[15].x
    r5.x = r5.x * vec4<f32>(0.0).x;
    // 178: mul r5.xyz, r9.xyzx, r5.x
    let t86 = r9.xyz * r5.xxx;
    r5.x = t86.x;
    r5.y = t86.y;
    r5.z = t86.z;
    // 179: mul r6.w, cb4[16].y, l(3.00000012e-01)
    r6.w = m.ext[16].y * 0.3;
    // 180: max r6.w, r6.w, cb4[16].x
    r6.w = max(r6.w, m.ext[16].x);
    // 181: mul r6.w, r4.w, r6.w
    r6.w = r4.w * r6.w;
    // 182: dp3 r7.y, r8.xyzx, r0.xyzx
    r7.y = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    // 183: add r7.y, -r7.y, l(1.00000000e+00)
    r7.y = (-r7.y) + 1.0;
    // 184: max r7.y, r7.y, l(9.99999975e-05)
    r7.y = max(r7.y, 0.0001);
    // 185: log r7.y, r7.y
    r7.y = log2(r7.y);
    // 186: mul r7.y, r7.y, l(1.00000000e+01)
    r7.y = r7.y * 10.0;
    // 187: exp r7.y, r7.y
    r7.y = exp2(r7.y);
    // 188: mad r7.y, r7.y, l(1.00000000e+01), l(-5.00000000e-01)
    r7.y = r7.y * 10.0 + -0.5;
    // 189: add_sat r7.y, r7.y, r7.y
    r7.y = saturate(r7.y + r7.y);
    // 190: mad r7.z, r7.y, l(-2.00000000e+00), l(3.00000000e+00)
    r7.z = r7.y * -2.0 + 3.0;
    // 191: mul r7.y, r7.y, r7.y
    r7.y = r7.y * r7.y;
    // 192: mul r7.y, r7.y, r7.z
    r7.y = r7.y * r7.z;
    // 193: min r7.y, r7.y, l(1.00000000e+00)
    r7.y = min(r7.y, 1.0);
    // 194: mul r7.y, r7.y, l(5.00000000e-01)
    r7.y = r7.y * 0.5;
    // 195: mov_sat r9.xyz, cb0[6].xyzx
    let t87 = saturate(ac_light_color().xyz);
    r9.x = t87.x;
    r9.y = t87.y;
    r9.z = t87.z;
    // 196: mul r7.yzw, r7.y, r9.xxyz
    let t88 = r7.yyy * r9.xyz;
    r7.y = t88.x;
    r7.z = t88.y;
    r7.w = t88.z;
    // 197: dp4 r9.x, cb2[25].xyzw, r8.xyzw
    r9.x = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, r8.w));
    // 198: dp4 r9.y, cb2[26].xyzw, r8.xyzw
    r9.y = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, r8.w));
    // 199: dp4 r9.z, cb2[27].xyzw, r8.xyzw
    r9.z = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, r8.w));
    // 200: mul r10.xyzw, r8.yzzx, r8.xyzz
    let t89 = vec4<f32>(bitcast<f32>(r8i.y), r8.z, r8.z, bitcast<f32>(r8i.x)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, r8.z);
    r10i.x = bitcast<i32>(t89.x);
    r10i.y = bitcast<i32>(t89.y);
    r10.z = t89.z;
    r10.w = t89.w;
    // 201: dp4 r11.x, cb2[28].xyzw, r10.xyzw
    let t90 = dot(ac_sh(3).xyzw, vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z, r10.w));
    r11i.x = bitcast<i32>(t90);
    // 202: dp4 r11.y, cb2[29].xyzw, r10.xyzw
    let t91 = dot(ac_sh(4).xyzw, vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z, r10.w));
    r11i.y = bitcast<i32>(t91);
    // 203: dp4 r11.z, cb2[30].xyzw, r10.xyzw
    r11.z = dot(ac_sh(5).xyzw, vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z, r10.w));
    // 204: mul r8.w, r8.y, r8.y
    r8.w = bitcast<f32>(r8i.y) * bitcast<f32>(r8i.y);
    // 205: mad r8.w, r8.x, r8.x, -r8.w
    r8.w = bitcast<f32>(r8i.x) * bitcast<f32>(r8i.x) + (-r8.w);
    // 206: mad r10.xyz, cb2[31].xyzx, r8.w, r11.xyzx
    let t92 = ac_sh(6).xyz * r8.www + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r10i.x = bitcast<i32>(t92.x);
    r10i.y = bitcast<i32>(t92.y);
    r10.z = t92.z;
    // 207: add_sat r9.xyz, r9.xyzx, r10.xyzx
    let t93 = saturate(r9.xyz + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z));
    r9.x = t93.x;
    r9.y = t93.y;
    r9.z = t93.z;
    // 208: sample_c_lz r8.w, v2.xyxx, t11.x, s1, v2.z
    r8.w = ac_shadow;
    // 209: add r9.w, -cb3[29].x, l(1.00000000e+00)
    let t94 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r9i.w = bitcast<i32>(t94);
    // 210: mad r8.w, r8.w, cb3[29].x, r9.w
    r8.w = r8.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r9i.w);
    // 211: ge r9.w, l(0.00000000e+00), v2.z
    r9i.w = select(i32(0i), i32(-1i), 0.0 >= v2.z);
    // 212: ge r10.x, v2.z, l(1.00000000e+00)
    r10i.x = select(i32(0i), i32(-1i), v2.z >= 1.0);
    // 213: or r9.w, r9.w, r10.x
    r9i.w = r9i.w | r10i.x;
    // 214: movc r8.w, r9.w, l(1.00000000e+00), r8.w
    r8.w = select(r8.w, 1.0, (r9i.w != i32(0i)));
    // 215: sample r10.xyzw, r3.zyzz, t4.xyzw, s6
    let t95 = ac_sample(main_tex, 0u, r3.zy, vec4<f32>(1.0)).xyzw;
    r10i.x = bitcast<i32>(t95.x);
    r10i.y = bitcast<i32>(t95.y);
    r10.z = t95.z;
    r10.w = t95.w;
    // 216: mad r11.xy, v3.xyxx, cb4[8].xyxx, cb4[8].zwzz
    let t96 = v3.xy * m.ext[8].xy + m.ext[8].zw;
    r11i.x = bitcast<i32>(t96.x);
    r11i.y = bitcast<i32>(t96.y);
    // 217: sample r11.xyzw, r11.xyxx, t5.xyzw, s7
    let t97 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)), vec4<f32>(0.0)).xyzw;
    r11i.x = bitcast<i32>(t97.x);
    r11i.y = bitcast<i32>(t97.y);
    r11.z = t97.z;
    r11i.w = bitcast<i32>(t97.w);
    // 218: add r12.xyz, -cb4[12].xyzx, cb4[14].xyzx
    let t98 = (-m.ext[12].xyz) + m.ext[14].xyz;
    r12i.x = bitcast<i32>(t98.x);
    r12i.y = bitcast<i32>(t98.y);
    r12i.z = bitcast<i32>(t98.z);
    // 219: mad r12.xyz, r11.x, r12.xyzx, cb4[12].xyzx
    let t99 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + m.ext[12].xyz;
    r12i.x = bitcast<i32>(t99.x);
    r12i.y = bitcast<i32>(t99.y);
    r12i.z = bitcast<i32>(t99.z);
    // 220: add r13.xyz, -r12.xyzx, cb4[11].xyzx
    let t100 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + m.ext[11].xyz;
    r13i.x = bitcast<i32>(t100.x);
    r13i.y = bitcast<i32>(t100.y);
    r13i.z = bitcast<i32>(t100.z);
    // 221: mad r11.xyw, r11.y, r13.xyxz, r12.xyxz
    let t101 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r11i.x = bitcast<i32>(t101.x);
    r11i.y = bitcast<i32>(t101.y);
    r11i.w = bitcast<i32>(t101.z);
    // 222: add r12.xyz, -r11.xywx, cb4[6].xyzx
    let t102 = (-vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.w))) + m.ext[6].xyz;
    r12i.x = bitcast<i32>(t102.x);
    r12i.y = bitcast<i32>(t102.y);
    r12i.z = bitcast<i32>(t102.z);
    // 223: mad r11.xyz, r11.z, r12.xyzx, r11.xywx
    let t103 = r11.zzz * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.w));
    r11i.x = bitcast<i32>(t103.x);
    r11i.y = bitcast<i32>(t103.y);
    r11.z = t103.z;
    // 224: ne r9.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[20].w
    r9i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[20].w);
    // 225: mul r11.xyz, r10.xyzx, r11.xyzx
    let t104 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r11i.x = bitcast<i32>(t104.x);
    r11i.y = bitcast<i32>(t104.y);
    r11.z = t104.z;
    // 226: movc r10.xyz, r9.w, r11.xyzx, r10.xyzx
    let t105 = select(vec3<i32>(r10i.x, r10i.y, bitcast<i32>(r10.z)), vec3<i32>(r11i.x, r11i.y, bitcast<i32>(r11.z)), (r9i.www != vec3<i32>(0i)));
    r10i.x = t105.x;
    r10i.y = t105.y;
    r10.z = bitcast<f32>(t105.z);
    // 227: sample r11.xyzw, r3.zyzz, t6.xyzw, s8
    let t106 = ac_sample(line_tex, 3u, r3.zy, vec4<f32>(0.0)).xyzw;
    r11i.x = bitcast<i32>(t106.x);
    r11i.y = bitcast<i32>(t106.y);
    r11.z = t106.z;
    r11i.w = bitcast<i32>(t106.w);
    // 228: mul r9.w, r11.x, cb4[2].w
    let t107 = bitcast<f32>(r11i.x) * m.ext[2].w;
    r9i.w = bitcast<i32>(t107);
    // 229: add r11.yzw, -r10.xxyz, cb4[2].xxyz
    let t108 = (-vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z)) + m.ext[2].xyz;
    r11i.y = bitcast<i32>(t108.x);
    r11.z = t108.y;
    r11i.w = bitcast<i32>(t108.z);
    // 230: mad r10.xyz, r9.w, r11.yzwy, r10.xyzx
    let t109 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z);
    r10i.x = bitcast<i32>(t109.x);
    r10i.y = bitcast<i32>(t109.y);
    r10.z = t109.z;
    // 231: add r1.w, r1.w, l(-4.99999989e-03)
    let t110 = bitcast<f32>(r1i.w) + -0.005;
    r1i.w = bitcast<i32>(t110);
    // 232: mul_sat r1.w, r1.w, l(1.05820107e+00)
    let t111 = saturate(bitcast<f32>(r1i.w) * 1.0582011);
    r1i.w = bitcast<i32>(t111);
    // 233: mad r9.w, r1.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t112 = bitcast<f32>(r1i.w) * -2.0 + 3.0;
    r9i.w = bitcast<i32>(t112);
    // 234: mul r1.w, r1.w, r1.w
    let t113 = bitcast<f32>(r1i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t113);
    // 235: mul r11.y, r1.w, r9.w
    let t114 = bitcast<f32>(r1i.w) * bitcast<f32>(r9i.w);
    r11i.y = bitcast<i32>(t114);
    // 236: mad r11.yzw, r11.y, l(0.00000000e+00, 3.49999964e-01, 3.10000002e-01, 3.60000014e-01), l(0.00000000e+00, 6.00000024e-01, 5.89999974e-01, 4.39999998e-01)
    let t115 = vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.y), bitcast<f32>(r11i.y)) * vec3<f32>(0.34999996, 0.31, 0.36) + vec3<f32>(0.6, 0.59, 0.44);
    r11i.y = bitcast<i32>(t115.x);
    r11.z = t115.y;
    r11i.w = bitcast<i32>(t115.z);
    // 237: dp3 r1.x, r1.xyzx, r6.xyzx
    r1.x = dot(vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    // 238: dp3 r1.y, r2.xyzx, r6.xyzx
    r1.y = dot(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    // 239: dp3 r1.z, r4.xyzx, r6.xyzx
    let t116 = dot(r4.xyz, vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    r1i.z = bitcast<i32>(t116);
    // 240: dp3 r0.x, r1.xyzx, r0.xyzx
    let t117 = dot(vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.x = bitcast<i32>(t117);
    // 241: add r0.x, -r0.x, l(1.00000000e+00)
    let t118 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t118);
    // 242: mul r0.y, r0.x, l(2.40000000e+01)
    let t119 = bitcast<f32>(r0i.x) * 24.0;
    r0i.y = bitcast<i32>(t119);
    // 243: mov_sat r0.y, r0.y
    let t120 = saturate(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t120);
    // 244: mad_sat r0.x, r0.x, l(-5.69999993e-01), l(1.27999997e+00)
    let t121 = saturate(bitcast<f32>(r0i.x) * -0.57 + 1.28);
    r0i.x = bitcast<i32>(t121);
    // 245: add r0.y, -r0.y, l(1.00000000e+00)
    let t122 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t122);
    // 246: add r1.xyz, r0.y, r11.yzwy
    let t123 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w));
    r1.x = t123.x;
    r1.y = t123.y;
    r1i.z = bitcast<i32>(t123.z);
    // 247: mul r0.xyz, r0.x, r1.xyzx
    let t124 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z));
    r0i.x = bitcast<i32>(t124.x);
    r0i.y = bitcast<i32>(t124.y);
    r0i.z = bitcast<i32>(t124.z);
    // 248: min r0.xyz, r0.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t125 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(1.0, 1.0, 1.0));
    r0i.x = bitcast<i32>(t125.x);
    r0i.y = bitcast<i32>(t125.y);
    r0i.z = bitcast<i32>(t125.z);
    // 249: mad r1.x, r9.w, r1.w, l(-5.00000007e-02)
    r1.x = bitcast<f32>(r9i.w) * bitcast<f32>(r1i.w) + -0.05;
    // 250: mul_sat r1.x, r1.x, l(1.63934422e+00)
    r1.x = saturate(r1.x * 1.6393442);
    // 251: mad r1.y, r1.x, l(-2.00000000e+00), l(3.00000000e+00)
    r1.y = r1.x * -2.0 + 3.0;
    // 252: mul r1.x, r1.x, r1.x
    r1.x = r1.x * r1.x;
    // 253: mul r1.x, r1.x, r1.y
    r1.x = r1.x * r1.y;
    // 254: add r0.xyz, -r10.xyzx, r0.xyzx
    let t126 = (-vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t126.x);
    r0i.y = bitcast<i32>(t126.y);
    r0i.z = bitcast<i32>(t126.z);
    // 255: mad r0.xyz, r1.x, r0.xyzx, r10.xyzx
    let t127 = r1.xxx * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z);
    r0i.x = bitcast<i32>(t127.x);
    r0i.y = bitcast<i32>(t127.y);
    r0i.z = bitcast<i32>(t127.z);
    // 256: max r1.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t128 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1.x = t128.x;
    r1.y = t128.y;
    r1i.z = bitcast<i32>(t128.z);
    // 257: min r1.xyz, r1.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t129 = min(vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r1.x = t129.x;
    r1.y = t129.y;
    r1i.z = bitcast<i32>(t129.z);
    // 258: and r1.w, v9.x, l(1065353216)
    r1i.w = select(0i, -1i, front) & 1065353216i;
    // 259: max r2.x, r2.w, l(0.00000000e+00)
    r2.x = max(bitcast<f32>(r2i.w), 0.0);
    // 260: dp3 r2.y, r8.xyzx, r8.xyzx
    r2.y = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z));
    // 261: rsq r2.y, r2.y
    r2.y = inverseSqrt(r2.y);
    // 262: mul r4.xyz, r2.y, r8.xyzx
    let t130 = r2.yyy * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r4.x = t130.x;
    r4.y = t130.y;
    r4.z = t130.z;
    // 263: dp3 r2.y, cb0[5].xyzx, cb0[5].xyzx
    r2.y = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    // 264: max r2.y, r2.y, l(1.17549435e-38)
    r2.y = max(r2.y, 1.1754944e-38);
    // 265: rsq r2.y, r2.y
    r2.y = inverseSqrt(r2.y);
    // 266: mul r6.xyz, r2.y, cb0[5].xyzx
    let t131 = r2.yyy * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r6i.x = bitcast<i32>(t131.x);
    r6i.y = bitcast<i32>(t131.y);
    r6.z = t131.z;
    // 267: dp3 r2.y, r6.xyzx, r4.xyzx
    r2.y = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), r4.xyz);
    // 268: mov_sat r2.z, r2.y
    let t132 = saturate(r2.y);
    r2i.z = bitcast<i32>(t132);
    // 269: mul r6.x, r11.x, cb4[15].x
    let t133 = bitcast<f32>(r11i.x) * m.ext[15].x;
    r6i.x = bitcast<i32>(t133);
    // 270: mad_sat r2.z, cb4[15].x, r11.x, r2.z
    let t134 = saturate(m.ext[15].x * bitcast<f32>(r11i.x) + bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t134);
    // 271: mad r2.w, -r2.w, cb4[4].z, l(1.00000000e+00)
    let t135 = (-bitcast<f32>(r2i.w)) * m.ext[4].z + 1.0;
    r2i.w = bitcast<i32>(t135);
    // 272: mul_sat r2.z, r2.w, r2.z
    let t136 = saturate(bitcast<f32>(r2i.w) * bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t136);
    // 273: sample r11.xyzw, r2.z, t7.xyzw, s9
    let t137 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)), 0.0).xyzw;
    r11i.x = bitcast<i32>(t137.x);
    r11i.y = bitcast<i32>(t137.y);
    r11.z = t137.z;
    r11i.w = bitcast<i32>(t137.w);
    // 274: mad r2.y, r2.y, l(8.00000012e-01), r4.y
    r2.y = r2.y * 0.8 + r4.y;
    // 275: mad_sat r2.y, r2.y, l(5.00000000e-01), l(3.00000012e-01)
    r2.y = saturate(r2.y * 0.5 + 0.3);
    // 276: mul r2.y, r2.w, r2.y
    r2.y = bitcast<f32>(r2i.w) * r2.y;
    // 277: mad_sat r2.y, r6.x, l(5.00000000e-01), r2.y
    r2.y = saturate(bitcast<f32>(r6i.x) * 0.5 + r2.y);
    // 278: sample r12.xyzw, r2.y, t7.xyzw, s9
    let t138 = textureSampleLevel(lamp_tex, ramp_samp, r2.yy, 0.0).xyzw;
    r12i.x = bitcast<i32>(t138.x);
    r12i.y = bitcast<i32>(t138.y);
    r12i.z = bitcast<i32>(t138.z);
    r12i.w = bitcast<i32>(t138.w);
    // 279: mul r2.y, r11.y, cb4[4].x
    r2.y = bitcast<f32>(r11i.y) * m.ext[4].x;
    // 280: mul r2.z, r12.z, cb4[17].y
    let t139 = bitcast<f32>(r12i.z) * m.ext[17].y;
    r2i.z = bitcast<i32>(t139);
    // 281: mul r2.z, r2.z, cb4[4].y
    let t140 = bitcast<f32>(r2i.z) * m.ext[4].y;
    r2i.z = bitcast<i32>(t140);
    // 282: max r2.y, r2.z, r2.y
    r2.y = max(bitcast<f32>(r2i.z), r2.y);
    // 283: mad r2.y, r2.x, cb4[4].w, r2.y
    r2.y = r2.x * m.ext[4].w + r2.y;
    // 284: add r2.z, -r2.y, l(1.00000000e+00)
    let t141 = (-r2.y) + 1.0;
    r2i.z = bitcast<i32>(t141);
    // 285: mad r0.w, r0.w, r2.z, l(-1.00000000e+00)
    let t142 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.z) + -1.0;
    r0i.w = bitcast<i32>(t142);
    // 286: mad r0.w, cb4[15].z, r0.w, l(1.00000000e+00)
    let t143 = m.ext[15].z * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t143);
    // 287: min r2.z, cb0[10].x, cb2[11].y
    let t144 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r2i.z = bitcast<i32>(t144);
    // 288: ftoi r2.z, r2.z
    r2i.z = i32(bitcast<f32>(r2i.z));
    // 289: mov r6.xyz, l(0, 0, 0, 0)
    let t145 = vec3<i32>(0i, 0i, 0i);
    r6i.x = t145.x;
    r6i.y = t145.y;
    r6.z = bitcast<f32>(t145.z);
    // 290: mov r2.w, l(0)
    r2i.w = 0i;
    // 291: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 292: uge r8.x, r2.w, r2.z
        r8i.x = select(i32(0i), i32(-1i), bitcast<u32>(r2i.w) >= bitcast<u32>(r2i.z));
        // 293: breakp_nz r8.x
        if (r8i.x != 0i) { break; }
        // 294: ushr r8.x, r2.w, l(2)
        r8i.x = bitcast<i32>(bitcast<u32>(r2i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 295: and r8.y, r2.w, l(3)
        r8i.y = r2i.w & 3i;
        // 296: dp4 r8.x, cb2[r8.x + 12].xyzw, icb[r8.y + 0].xyzw
        let t146 = dot(ac_per_draw(r8i.x + 12).xyzw, lif_cloth_icb[r8i.y + 0].xyzw);
        r8i.x = bitcast<i32>(t146);
        // 297: ftoi r8.x, r8.x
        r8i.x = i32(bitcast<f32>(r8i.x));
        // 298: mad r10.xyz, -v1.xyzx, cb1[r8.x + 0].w, cb1[r8.x + 0].xyzx
        let t147 = (-v1.xyz) * ac_add_light(i, r8i.x, 0).www + ac_add_light(i, r8i.x, 0).xyz;
        r10i.x = bitcast<i32>(t147.x);
        r10i.y = bitcast<i32>(t147.y);
        r10.z = t147.z;
        // 299: dp3 r8.y, r10.xyzx, r10.xyzx
        let t148 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z), vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z));
        r8i.y = bitcast<i32>(t148);
        // 300: max r8.y, r8.y, l(6.10351563e-05)
        let t149 = max(bitcast<f32>(r8i.y), 6.1035156e-5);
        r8i.y = bitcast<i32>(t149);
        // 301: rsq r8.z, r8.y
        r8.z = inverseSqrt(bitcast<f32>(r8i.y));
        // 302: mul r10.xyz, r8.z, r10.xyzx
        let t150 = r8.zzz * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z);
        r10i.x = bitcast<i32>(t150.x);
        r10i.y = bitcast<i32>(t150.y);
        r10.z = t150.z;
        // 303: div r8.z, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00), r8.y
        r8.z = 1.0 / bitcast<f32>(r8i.y);
        // 304: mul r8.y, r8.y, cb1[r8.x + 512].x
        let t151 = bitcast<f32>(r8i.y) * ac_add_light(i, r8i.x, 512).x;
        r8i.y = bitcast<i32>(t151);
        // 305: mad r8.y, -r8.y, r8.y, l(1.00000000e+00)
        let t152 = (-bitcast<f32>(r8i.y)) * bitcast<f32>(r8i.y) + 1.0;
        r8i.y = bitcast<i32>(t152);
        // 306: max r8.y, r8.y, l(0.00000000e+00)
        let t153 = max(bitcast<f32>(r8i.y), 0.0);
        r8i.y = bitcast<i32>(t153);
        // 307: mul r8.y, r8.y, r8.y
        let t154 = bitcast<f32>(r8i.y) * bitcast<f32>(r8i.y);
        r8i.y = bitcast<i32>(t154);
        // 308: mul r8.y, r8.y, r8.z
        let t155 = bitcast<f32>(r8i.y) * r8.z;
        r8i.y = bitcast<i32>(t155);
        // 309: dp3 r8.z, cb1[r8.x + 768].xyzx, r10.xyzx
        r8.z = dot(ac_add_light(i, r8i.x, 768).xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z));
        // 310: mad_sat r8.z, r8.z, cb1[r8.x + 512].z, cb1[r8.x + 512].w
        r8.z = saturate(r8.z * ac_add_light(i, r8i.x, 512).z + ac_add_light(i, r8i.x, 512).w);
        // 311: mul r8.z, r8.z, r8.z
        r8.z = r8.z * r8.z;
        // 312: mul r8.y, r8.z, r8.y
        let t156 = r8.z * bitcast<f32>(r8i.y);
        r8i.y = bitcast<i32>(t156);
        // 313: mul r8.xyz, r8.y, cb1[r8.x + 256].xyzx
        let t157 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * ac_add_light(i, r8i.x, 256).xyz;
        r8i.x = bitcast<i32>(t157.x);
        r8i.y = bitcast<i32>(t157.y);
        r8.z = t157.z;
        // 314: dp3_sat r9.w, r4.xyzx, r10.xyzx
        let t158 = saturate(dot(r4.xyz, vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z)));
        r9i.w = bitcast<i32>(t158);
        // 315: mad r6.xyz, r8.xyzx, r9.w, r6.xyzx
        let t159 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
        r6i.x = bitcast<i32>(t159.x);
        r6i.y = bitcast<i32>(t159.y);
        r6.z = t159.z;
        // 316: iadd r2.w, r2.w, l(1)
        r2i.w = r2i.w + 1i;
        // 317: endloop
    }
    // 318: mad r2.z, r4.w, l(9.90000000e+01), l(1.00000000e+00)
    let t160 = r4.w * 99.0 + 1.0;
    r2i.z = bitcast<i32>(t160);
    // 319: max r4.xyz, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t161 = max(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(0.0, 0.0, 0.0));
    r4.x = t161.x;
    r4.y = t161.y;
    r4.z = t161.z;
    // 320: min r4.xyz, r2.z, r4.xyzx
    let t162 = min(vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)), r4.xyz);
    r4.x = t162.x;
    r4.y = t162.y;
    r4.z = t162.z;
    // 321: mad r2.z, cb2[11].z, r8.w, l(-6.99999988e-01)
    let t163 = vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z * r8.w + -0.7;
    r2i.z = bitcast<i32>(t163);
    // 322: mul_sat r2.z, r2.z, l(-2.50000024e+00)
    let t164 = saturate(bitcast<f32>(r2i.z) * -2.5000002);
    r2i.z = bitcast<i32>(t164);
    // 323: mad r2.w, r2.z, l(-2.00000000e+00), l(3.00000000e+00)
    let t165 = bitcast<f32>(r2i.z) * -2.0 + 3.0;
    r2i.w = bitcast<i32>(t165);
    // 324: mul r2.z, r2.z, r2.z
    let t166 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t166);
    // 325: mul_sat r2.x, r2.x, cb4[16].w
    r2.x = saturate(r2.x * m.ext[16].w);
    // 326: mad_sat r2.y, r2.w, r2.z, r2.y
    r2.y = saturate(bitcast<f32>(r2i.w) * bitcast<f32>(r2i.z) + r2.y);
    // 327: add r2.z, cb0[6].y, cb0[6].x
    let t167 = ac_light_color().y + ac_light_color().x;
    r2i.z = bitcast<i32>(t167);
    // 328: add r2.z, r2.z, cb0[6].z
    let t168 = bitcast<f32>(r2i.z) + ac_light_color().z;
    r2i.z = bitcast<i32>(t168);
    // 329: mad_sat r2.w, -r2.z, l(3.33333343e-01), l(1.00000000e+00)
    let t169 = saturate((-bitcast<f32>(r2i.z)) * 0.33333334 + 1.0);
    r2i.w = bitcast<i32>(t169);
    // 330: dp3 r4.w, cb0[6].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r4.w = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 331: max r4.w, r4.w, l(1.00000000e+00)
    r4.w = max(r4.w, 1.0);
    // 332: min r4.w, r4.w, l(9.90000000e+01)
    r4.w = min(r4.w, 99.0);
    // 333: add r6.x, r9.y, r9.x
    let t170 = r9.y + r9.x;
    r6i.x = bitcast<i32>(t170);
    // 334: add r6.x, r9.z, r6.x
    let t171 = r9.z + bitcast<f32>(r6i.x);
    r6i.x = bitcast<i32>(t171);
    // 335: mad r6.x, r6.x, l(-1.00000009e-01), l(5.00000000e-01)
    let t172 = bitcast<f32>(r6i.x) * -0.10000001 + 0.5;
    r6i.x = bitcast<i32>(t172);
    // 336: mad r6.x, cb4[17].y, l(3.99999976e-01), r6.x
    let t173 = m.ext[17].y * 0.39999998 + bitcast<f32>(r6i.x);
    r6i.x = bitcast<i32>(t173);
    // 337: add r6.y, -r6.x, cb4[17].y
    let t174 = (-bitcast<f32>(r6i.x)) + m.ext[17].y;
    r6i.y = bitcast<i32>(t174);
    // 338: mad r6.x, cb4[15].w, r6.y, r6.x
    let t175 = m.ext[15].w * bitcast<f32>(r6i.y) + bitcast<f32>(r6i.x);
    r6i.x = bitcast<i32>(t175);
    // 339: max r2.y, r2.w, r2.y
    r2.y = max(bitcast<f32>(r2i.w), r2.y);
    // 340: add r2.w, r4.w, l(-1.00000000e+00)
    let t176 = r4.w + -1.0;
    r2i.w = bitcast<i32>(t176);
    // 341: mul r2.w, r2.w, l(-7.50000000e-01)
    let t177 = bitcast<f32>(r2i.w) * -0.75;
    r2i.w = bitcast<i32>(t177);
    // 342: mad r2.y, r2.y, r4.w, r2.w
    r2.y = r2.y * r4.w + bitcast<f32>(r2i.w);
    // 343: mul_sat r2.y, r6.x, r2.y
    r2.y = saturate(bitcast<f32>(r6i.x) * r2.y);
    // 344: mad r6.xyz, cb0[6].xyzx, l(7.50000000e-01, 7.50000000e-01, 7.50000000e-01, 0.00000000e+00), l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t178 = ac_light_color().xyz * vec3<f32>(0.75, 0.75, 0.75) + vec3<f32>(0.25, 0.25, 0.25);
    r6i.x = bitcast<i32>(t178.x);
    r6i.y = bitcast<i32>(t178.y);
    r6.z = t178.z;
    // 345: dp3 r2.w, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t179 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t179);
    // 346: mad r2.z, r2.z, l(3.33333343e-01), l(-1.00000000e+00)
    let t180 = bitcast<f32>(r2i.z) * 0.33333334 + -1.0;
    r2i.z = bitcast<i32>(t180);
    // 347: mul r2.z, r2.z, l(-2.50000000e-01)
    let t181 = bitcast<f32>(r2i.z) * -0.25;
    r2i.z = bitcast<i32>(t181);
    // 348: add r8.xyz, -r6.xyzx, r2.w
    let t182 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z)) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r8i.x = bitcast<i32>(t182.x);
    r8i.y = bitcast<i32>(t182.y);
    r8.z = t182.z;
    // 349: mad r8.xyz, r2.z, r8.xyzx, r6.xyzx
    let t183 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r8i.x = bitcast<i32>(t183.x);
    r8i.y = bitcast<i32>(t183.y);
    r8.z = t183.z;
    // 350: mov_sat r6.xyz, r6.xyzx
    let t184 = saturate(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    r6i.x = bitcast<i32>(t184.x);
    r6i.y = bitcast<i32>(t184.y);
    r6.z = t184.z;
    // 351: ge r2.z, r0.y, r0.z
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.z));
    // 352: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 353: mov r11.xy, r0.zyzz
    let t185 = r0i.zy;
    r11i.x = t185.x;
    r11i.y = t185.y;
    // 354: mov r11.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t186 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r11.z = bitcast<f32>(t186.x);
    r11i.w = t186.y;
    // 355: add r12.xy, r0.yzyy, -r11.xyxx
    let t187 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + (-vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)));
    r12i.x = bitcast<i32>(t187.x);
    r12i.y = bitcast<i32>(t187.y);
    // 356: mov r12.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t188 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r12i.z = t188.x;
    r12i.w = t188.y;
    // 357: mad r11.xyzw, r2.z, r12.xyzw, r11.xyzw
    let t189 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) + vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w));
    r11i.x = bitcast<i32>(t189.x);
    r11i.y = bitcast<i32>(t189.y);
    r11.z = t189.z;
    r11i.w = bitcast<i32>(t189.w);
    // 358: ge r2.z, r0.x, r11.x
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= bitcast<f32>(r11i.x));
    // 359: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 360: mov r12.xyz, r11.xywx
    let t190 = r11i.xyw;
    r12i.x = t190.x;
    r12i.y = t190.y;
    r12i.z = t190.z;
    // 361: mov r12.w, r0.x
    r12i.w = r0i.x;
    // 362: mov r11.xyw, r12.wywx
    let t191 = r12i.wyx;
    r11i.x = t191.x;
    r11i.y = t191.y;
    r11i.w = t191.z;
    // 363: add r11.xyzw, -r12.xyzw, r11.xyzw
    let t192 = (-vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w))) + vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w));
    r11i.x = bitcast<i32>(t192.x);
    r11i.y = bitcast<i32>(t192.y);
    r11.z = t192.z;
    r11i.w = bitcast<i32>(t192.w);
    // 364: mad r11.xyzw, r2.z, r11.xyzw, r12.xyzw
    let t193 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z, bitcast<f32>(r11i.w)) + vec4<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r11i.x = bitcast<i32>(t193.x);
    r11i.y = bitcast<i32>(t193.y);
    r11.z = t193.z;
    r11i.w = bitcast<i32>(t193.w);
    // 365: min r2.z, r11.y, r11.w
    let t194 = min(bitcast<f32>(r11i.y), bitcast<f32>(r11i.w));
    r2i.z = bitcast<i32>(t194);
    // 366: add r2.z, -r2.z, r11.x
    let t195 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r11i.x);
    r2i.z = bitcast<i32>(t195);
    // 367: add r2.w, -r11.y, r11.w
    let t196 = (-bitcast<f32>(r11i.y)) + bitcast<f32>(r11i.w);
    r2i.w = bitcast<i32>(t196);
    // 368: mad r4.w, r2.z, l(6.00000000e+00), l(1.00000001e-10)
    r4.w = bitcast<f32>(r2i.z) * 6.0 + 1.0e-10;
    // 369: div r2.w, r2.w, r4.w
    let t197 = bitcast<f32>(r2i.w) / r4.w;
    r2i.w = bitcast<i32>(t197);
    // 370: add r2.w, r2.w, r11.z
    let t198 = bitcast<f32>(r2i.w) + r11.z;
    r2i.w = bitcast<i32>(t198);
    // 371: add r4.w, r11.x, l(1.00000001e-10)
    r4.w = bitcast<f32>(r11i.x) + 1.0e-10;
    // 372: div r2.z, r2.z, r4.w
    let t199 = bitcast<f32>(r2i.z) / r4.w;
    r2i.z = bitcast<i32>(t199);
    // 373: sqrt r4.w, r2.z
    r4.w = sqrt(bitcast<f32>(r2i.z));
    // 374: mul r8.w, r11.x, l(9.90000010e-01)
    r8.w = bitcast<f32>(r11i.x) * 0.99;
    // 375: mad r9.w, r11.x, l(-2.00000000e+00), r4.w
    let t200 = bitcast<f32>(r11i.x) * -2.0 + r4.w;
    r9i.w = bitcast<i32>(t200);
    // 376: add r9.w, r9.w, l(2.00000000e+00)
    let t201 = bitcast<f32>(r9i.w) + 2.0;
    r9i.w = bitcast<i32>(t201);
    // 377: max r9.w, r9.w, l(0.00000000e+00)
    let t202 = max(bitcast<f32>(r9i.w), 0.0);
    r9i.w = bitcast<i32>(t202);
    // 378: min r9.w, r9.w, l(8.99999976e-01)
    let t203 = min(bitcast<f32>(r9i.w), 0.9);
    r9i.w = bitcast<i32>(t203);
    // 379: add r2.z, -r2.z, l(1.00000000e+00)
    let t204 = (-bitcast<f32>(r2i.z)) + 1.0;
    r2i.z = bitcast<i32>(t204);
    // 380: sqrt r2.z, r2.z
    let t205 = sqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t205);
    // 381: mul r2.z, r2.z, r8.w
    let t206 = bitcast<f32>(r2i.z) * r8.w;
    r2i.z = bitcast<i32>(t206);
    // 382: add r10.xyz, |r2.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t207 = abs(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10i.x = bitcast<i32>(t207.x);
    r10i.y = bitcast<i32>(t207.y);
    r10.z = t207.z;
    // 383: frc r10.xyz, r10.xyzx
    let t208 = fract(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z));
    r10i.x = bitcast<i32>(t208.x);
    r10i.y = bitcast<i32>(t208.y);
    r10.z = t208.z;
    // 384: mad r10.xyz, r10.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t209 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10i.x = bitcast<i32>(t209.x);
    r10i.y = bitcast<i32>(t209.y);
    r10.z = t209.z;
    // 385: add_sat r10.xyz, |r10.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t210 = saturate(abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r10i.x = bitcast<i32>(t210.x);
    r10i.y = bitcast<i32>(t210.y);
    r10.z = t210.z;
    // 386: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t211 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r10i.x = bitcast<i32>(t211.x);
    r10i.y = bitcast<i32>(t211.y);
    r10.z = t211.z;
    // 387: mad r10.xyz, r9.w, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t212 = vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) + vec3<f32>(1.0, 1.0, 1.0);
    r10i.x = bitcast<i32>(t212.x);
    r10i.y = bitcast<i32>(t212.y);
    r10.z = t212.z;
    // 388: mul r11.xyz, r2.z, r10.xyzx
    let t213 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z);
    r11i.x = bitcast<i32>(t213.x);
    r11i.y = bitcast<i32>(t213.y);
    r11.z = t213.z;
    // 389: dp3 r2.w, r0.xyzx, l(6.42824322e-02, 2.57129729e-01, 9.64236498e-01, 0.00000000e+00)
    let t214 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.06428243, 0.25712973, 0.9642365));
    r2i.w = bitcast<i32>(t214);
    // 390: add r4.w, -r4.w, l(1.00000000e+00)
    r4.w = (-r4.w) + 1.0;
    // 391: mad_sat r2.w, r2.w, l(1.00000000e+01), l(-7.50000000e+00)
    let t215 = saturate(bitcast<f32>(r2i.w) * 10.0 + -7.5);
    r2i.w = bitcast<i32>(t215);
    // 392: add_sat r2.w, r2.w, r4.w
    let t216 = saturate(bitcast<f32>(r2i.w) + r4.w);
    r2i.w = bitcast<i32>(t216);
    // 393: mad r10.xyz, -r2.z, r10.xyzx, l(9.53074992e-02, 4.13035095e-01, 1.00000000e+00, 0.00000000e+00)
    let t217 = (-vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z))) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) + vec3<f32>(0.0953075, 0.4130351, 1.0);
    r10i.x = bitcast<i32>(t217.x);
    r10i.y = bitcast<i32>(t217.y);
    r10.z = t217.z;
    // 394: mad r10.xyz, r2.w, r10.xyzx, r11.xyzx
    let t218 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z);
    r10i.x = bitcast<i32>(t218.x);
    r10i.y = bitcast<i32>(t218.y);
    r10.z = t218.z;
    // 395: mul r11.xyz, r6.xyzx, r10.xyzx
    let t219 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z);
    r11i.x = bitcast<i32>(t219.x);
    r11i.y = bitcast<i32>(t219.y);
    r11.z = t219.z;
    // 396: mad r12.xyz, r9.xyzx, l(6.99999988e-01, 6.99999988e-01, 6.99999988e-01, 0.00000000e+00), l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00)
    let t220 = r9.xyz * vec3<f32>(0.7, 0.7, 0.7) + vec3<f32>(0.1, 0.1, 0.1);
    r12i.x = bitcast<i32>(t220.x);
    r12i.y = bitcast<i32>(t220.y);
    r12i.z = bitcast<i32>(t220.z);
    // 397: lt r13.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r12.xyzx
    let t221 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r13i.x = t221.x;
    r13i.y = t221.y;
    r13i.z = t221.z;
    // 398: add r14.xyz, -r12.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t222 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r14.x = t222.x;
    r14.y = t222.y;
    r14.z = t222.z;
    // 399: add r14.xyz, r14.xyzx, r14.xyzx
    let t223 = r14.xyz + r14.xyz;
    r14.x = t223.x;
    r14.y = t223.y;
    r14.z = t223.z;
    // 400: mad r6.xyz, -r6.xyzx, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t224 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) + vec3<f32>(1.0, 1.0, 1.0);
    r6i.x = bitcast<i32>(t224.x);
    r6i.y = bitcast<i32>(t224.y);
    r6.z = t224.z;
    // 401: mad r6.xyz, -r14.xyzx, r6.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t225 = (-r14.xyz) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + vec3<f32>(1.0, 1.0, 1.0);
    r6i.x = bitcast<i32>(t225.x);
    r6i.y = bitcast<i32>(t225.y);
    r6.z = t225.z;
    // 402: mul r10.xyz, r11.xyzx, r12.xyzx
    let t226 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), r11.z) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r10i.x = bitcast<i32>(t226.x);
    r10i.y = bitcast<i32>(t226.y);
    r10.z = t226.z;
    // 403: add r10.xyz, r10.xyzx, r10.xyzx
    let t227 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z);
    r10i.x = bitcast<i32>(t227.x);
    r10i.y = bitcast<i32>(t227.y);
    r10.z = t227.z;
    // 404: movc_sat r6.xyz, r13.xyzx, r6.xyzx, r10.xyzx
    let t228 = saturate(select(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), (r13i.xyz != vec3<i32>(0i))));
    r6i.x = bitcast<i32>(t228.x);
    r6i.y = bitcast<i32>(t228.y);
    r6.z = t228.z;
    // 405: add r10.xyz, -r6.xyzx, cb4[10].xyzx
    let t229 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z)) + m.ext[10].xyz;
    r10i.x = bitcast<i32>(t229.x);
    r10i.y = bitcast<i32>(t229.y);
    r10.z = t229.z;
    // 406: mad r6.xyz, cb4[15].w, r10.xyzx, r6.xyzx
    let t230 = m.ext[15].www * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.z) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r6i.x = bitcast<i32>(t230.x);
    r6i.y = bitcast<i32>(t230.y);
    r6.z = t230.z;
    // 407: mad r8.xyz, r9.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t231 = r9.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t231.x);
    r8i.y = bitcast<i32>(t231.y);
    r8.z = t231.z;
    // 408: add r2.x, r2.y, r2.x
    r2.x = r2.y + r2.x;
    // 409: add r2.yzw, r6.xxyz, -r8.xxyz
    let t232 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z));
    r2.y = t232.x;
    r2i.z = bitcast<i32>(t232.y);
    r2i.w = bitcast<i32>(t232.z);
    // 410: mad r2.xyz, r2.x, r2.yzwy, r8.xyzx
    let t233 = r2.xxx * vec3<f32>(r2.y, bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r2.x = t233.x;
    r2.y = t233.y;
    r2i.z = bitcast<i32>(t233.z);
    // 411: mad r6.xyz, r9.xyzx, l(8.50000024e-01, 8.50000024e-01, 8.50000024e-01, 0.00000000e+00), l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t234 = r9.xyz * vec3<f32>(0.85, 0.85, 0.85) + vec3<f32>(0.15, 0.15, 0.15);
    r6i.x = bitcast<i32>(t234.x);
    r6i.y = bitcast<i32>(t234.y);
    r6.z = t234.z;
    // 412: mul r6.xyz, r6.xyzx, r7.yzwy
    let t235 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) * r7.yzw;
    r6i.x = bitcast<i32>(t235.x);
    r6i.y = bitcast<i32>(t235.y);
    r6.z = t235.z;
    // 413: mad r7.yzw, r1.xxyz, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 5.00000000e-01)
    let t236 = vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r7.y = t236.x;
    r7.z = t236.y;
    r7.w = t236.z;
    // 414: mul r6.xyz, r6.xyzx, r7.yzwy
    let t237 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) * r7.yzw;
    r6i.x = bitcast<i32>(t237.x);
    r6i.y = bitcast<i32>(t237.y);
    r6.z = t237.z;
    // 415: mul r6.xyz, r1.w, r6.xyzx
    let t238 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r6i.x = bitcast<i32>(t238.x);
    r6i.y = bitcast<i32>(t238.y);
    r6.z = t238.z;
    // 416: mul r6.xyz, r6.xyzx, cb4[17].z
    let t239 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) * m.ext[17].zzz;
    r6i.x = bitcast<i32>(t239.x);
    r6i.y = bitcast<i32>(t239.y);
    r6.z = t239.z;
    // 417: add r2.xyz, r2.xyzx, r4.xyzx
    let t240 = vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)) + r4.xyz;
    r2.x = t240.x;
    r2.y = t240.y;
    r2i.z = bitcast<i32>(t240.z);
    // 418: mul r1.xyz, r1.xyzx, r2.xyzx
    let t241 = vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)) * vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z));
    r1.x = t241.x;
    r1.y = t241.y;
    r1i.z = bitcast<i32>(t241.z);
    // 419: mad r1.xyz, r6.xyzx, r0.w, r1.xyzx
    let t242 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z));
    r1.x = t242.x;
    r1.y = t242.y;
    r1i.z = bitcast<i32>(t242.z);
    // 420: mad r0.w, cb4[18].y, l(8.00000012e-01), l(2.00000003e-01)
    let t243 = m.ext[18].y * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t243);
    // 421: add r2.xyz, -r0.xyzx, cb4[1].xyzx
    let t244 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[1].xyz;
    r2.x = t244.x;
    r2.y = t244.y;
    r2i.z = bitcast<i32>(t244.z);
    // 422: mad r0.xyz, r0.w, r2.xyzx, r0.xyzx
    let t245 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t245.x);
    r0i.y = bitcast<i32>(t245.y);
    r0i.z = bitcast<i32>(t245.z);
    // 423: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t246 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t246.x);
    r0i.y = bitcast<i32>(t246.y);
    r0i.z = bitcast<i32>(t246.z);
    // 424: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t247 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0i.x = bitcast<i32>(t247.x);
    r0i.y = bitcast<i32>(t247.y);
    r0i.z = bitcast<i32>(t247.z);
    // 425: round_ne r0.w, r10.w
    let t248 = round(r10.w);
    r0i.w = bitcast<i32>(t248);
    // 426: mad r1.w, r6.w, l(-3.00000012e-01), l(1.00000000e+00)
    let t249 = r6.w * -0.3 + 1.0;
    r1i.w = bitcast<i32>(t249);
    // 427: mul r1.xyz, r1.xyzx, r1.w
    let t250 = vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r1.x = t250.x;
    r1.y = t250.y;
    r1i.z = bitcast<i32>(t250.z);
    // 428: mad r1.xyz, r5.xyzx, r5.w, r1.xyzx
    let t251 = r5.xyz * r5.www + vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z));
    r1.x = t251.x;
    r1.y = t251.y;
    r1i.z = bitcast<i32>(t251.z);
    // 429: add r2.xyz, -r0.xyzx, r1.xyzx
    let t252 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z));
    r2.x = t252.x;
    r2.y = t252.y;
    r2i.z = bitcast<i32>(t252.z);
    // 430: mad r2.xyz, r0.w, r2.xyzx, r0.xyzx
    let t253 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r2.x = t253.x;
    r2.y = t253.y;
    r2i.z = bitcast<i32>(t253.z);
    // 431: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[16].z
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[16].z);
    // 432: movc r1.xyz, r0.w, r2.xyzx, r1.xyzx
    let t254 = select(vec3<i32>(bitcast<i32>(r1.x), bitcast<i32>(r1.y), r1i.z), vec3<i32>(bitcast<i32>(r2.x), bitcast<i32>(r2.y), r2i.z), (r0i.www != vec3<i32>(0i)));
    r1.x = bitcast<f32>(t254.x);
    r1.y = bitcast<f32>(t254.y);
    r1i.z = t254.z;
    // 433: mad r0.xyz, r7.x, r0.xyzx, -r1.xyzx
    let t255 = r7.xxx * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + (-vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z)));
    r0i.x = bitcast<i32>(t255.x);
    r0i.y = bitcast<i32>(t255.y);
    r0i.z = bitcast<i32>(t255.z);
    // 434: mad r0.xyz, r7.x, r0.xyzx, r1.xyzx
    let t256 = r7.xxx * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.z));
    r0i.x = bitcast<i32>(t256.x);
    r0i.y = bitcast<i32>(t256.y);
    r0i.z = bitcast<i32>(t256.z);
    // 435: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t257 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t257.x);
    r0i.y = bitcast<i32>(t257.y);
    r0i.z = bitcast<i32>(t257.z);
    // 436: min o0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t258 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    o0.x = t258.x;
    o0.y = t258.y;
    o0.z = t258.z;
    // 437: div r0.xy, v8.xyxx, v8.w
    let t259 = v8.xy / v8.ww;
    r0i.x = bitcast<i32>(t259.x);
    r0i.y = bitcast<i32>(t259.y);
    // 438: mul r0.xy, r0.xyxx, cb0[18].xyxx
    let t260 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t260.x);
    r0i.y = bitcast<i32>(t260.y);
    // 439: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t261 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t261.x);
    r0i.y = bitcast<i32>(t261.y);
    // 440: ge r0.zw, r0.xxxy, -r0.xxxy
    let t262 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) >= (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))));
    r0i.z = t262.x;
    r0i.w = t262.y;
    // 441: frc r0.xy, |r0.xyxx|
    let t263 = fract(abs(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))));
    r0i.x = bitcast<i32>(t263.x);
    r0i.y = bitcast<i32>(t263.y);
    // 442: movc r0.xy, r0.zwzz, r0.xyxx, -r0.xyxx
    let t264 = select((-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), (r0i.zw != vec2<i32>(0i)));
    r0i.x = bitcast<i32>(t264.x);
    r0i.y = bitcast<i32>(t264.y);
    // 443: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t265 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t265.x);
    r0i.y = bitcast<i32>(t265.y);
    // 444: ftoi r0.xy, r0.xyxx
    let t266 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t266.x;
    r0i.y = t266.y;
    // 445: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 446: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 447: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t267 = 0.0625 * lif_cloth_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t267);
    // 448: ge r0.x, cb4[18].x, r0.x
    r0i.x = select(i32(0i), i32(-1i), m.ext[18].x >= bitcast<f32>(r0i.x));
    // 449: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 450: mad r1.xyzw, v3.xyzw, cb4[13].xyxy, cb4[13].zwzw
    let t268 = v3.xyzw * m.ext[13].xyxy + m.ext[13].zwzw;
    r1.x = t268.x;
    r1.y = t268.y;
    r1i.z = bitcast<i32>(t268.z);
    r1i.w = bitcast<i32>(t268.w);
    // 451: add r0.yz, -r1.xxyx, r1.zzwz
    let t269 = (-r1.xy) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t269.x);
    r0i.z = bitcast<i32>(t269.y);
    // 452: mad r0.yz, cb4[15].y, r0.yyzy, r1.xxyx
    let t270 = m.ext[15].yy * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r1.xy;
    r0i.y = bitcast<i32>(t270.x);
    r0i.z = bitcast<i32>(t270.y);
    // 453: sample r1.xyzw, r0.yzyy, t8.xyzw, s10
    let t271 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    r1.x = t271.x;
    r1.y = t271.y;
    r1i.z = bitcast<i32>(t271.z);
    r1i.w = bitcast<i32>(t271.w);
    // 454: sample r2.xyzw, r0.yzyy, t9.xyzw, s11
    let t272 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    r2.x = t272.x;
    r2.y = t272.y;
    r2i.z = bitcast<i32>(t272.z);
    r2i.w = bitcast<i32>(t272.w);
    // 455: round_ne r0.y, cb4[21].y
    let t273 = round(m.ext[21].y);
    r0i.y = bitcast<i32>(t273);
    // 456: add r2.xyz, -r2.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t274 = (-vec3<f32>(r2.y, r2.x, bitcast<f32>(r2i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r2.x = t274.x;
    r2.y = t274.y;
    r2i.z = bitcast<i32>(t274.z);
    // 457: max r0.z, r0.y, r2.x
    let t275 = max(bitcast<f32>(r0i.y), r2.x);
    r0i.z = bitcast<i32>(t275);
    // 458: add_sat r0.z, r0.z, l(-1.00000000e+00)
    let t276 = saturate(bitcast<f32>(r0i.z) + -1.0);
    r0i.z = bitcast<i32>(t276);
    // 459: round_ne r0.w, cb4[17].x
    let t277 = round(m.ext[17].x);
    r0i.w = bitcast<i32>(t277);
    // 460: add r1.xyz, -r1.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t278 = (-vec3<f32>(r1.y, bitcast<f32>(r1i.z), r1.x)) + vec3<f32>(2.0, 1.0, 1.0);
    r1.x = t278.x;
    r1.y = t278.y;
    r1i.z = bitcast<i32>(t278.z);
    // 461: max r1.x, r0.w, r1.x
    r1.x = max(bitcast<f32>(r0i.w), r1.x);
    // 462: add_sat r1.x, r1.x, l(-1.00000000e+00)
    r1.x = saturate(r1.x + -1.0);
    // 463: min r1.yz, r2.yyzy, r1.yyzy
    let t279 = min(vec2<f32>(r2.y, bitcast<f32>(r2i.z)), vec2<f32>(r1.y, bitcast<f32>(r1i.z)));
    r1.y = t279.x;
    r1i.z = bitcast<i32>(t279.y);
    // 464: max r0.y, r0.y, r1.y
    let t280 = max(bitcast<f32>(r0i.y), r1.y);
    r0i.y = bitcast<i32>(t280);
    // 465: min r0.y, r0.z, r0.y
    let t281 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t281);
    // 466: max r0.z, r0.w, r1.z
    let t282 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.z));
    r0i.z = bitcast<i32>(t282);
    // 467: min r0.z, r1.x, r0.z
    let t283 = min(r1.x, bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t283);
    // 468: min r0.y, r0.z, r0.y
    let t284 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t284);
    // 469: mad r3.xw, cb4[21].z, l(1.79999997e-03, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03), r3.zzzy
    let t285 = m.ext[21].zz * vec2<f32>(0.0018, 0.0018) + r3.zy;
    r3.x = t285.x;
    r3.w = t285.y;
    // 470: sample r1.xyzw, r3.xyxx, t4.xyzw, s6
    let t286 = ac_sample(main_tex, 0u, r3.xy, vec4<f32>(1.0)).xyzw;
    r1.x = t286.x;
    r1.y = t286.y;
    r1i.z = bitcast<i32>(t286.z);
    r1i.w = bitcast<i32>(t286.w);
    // 471: sample r2.xyzw, r3.zwzz, t4.xyzw, s6
    let t287 = ac_sample(main_tex, 0u, r3.zw, vec4<f32>(1.0)).xyzw;
    r2.x = t287.x;
    r2.y = t287.y;
    r2i.z = bitcast<i32>(t287.z);
    r2i.w = bitcast<i32>(t287.w);
    // 472: max r0.z, r1.w, r2.w
    let t288 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t288);
    // 473: mad r1.xyz, cb4[21].z, l(1.79999997e-03, 1.79999997e-03, 1.79999997e-03, 0.00000000e+00), r3.zyzz
    let t289 = m.ext[21].zzz * vec3<f32>(0.0018, 0.0018, 0.0018) + r3.zyz;
    r1.x = t289.x;
    r1.y = t289.y;
    r1i.z = bitcast<i32>(t289.z);
    // 474: sample r2.xyzw, r1.xyxx, t4.xyzw, s6
    let t290 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t290.x;
    r2.y = t290.y;
    r2i.z = bitcast<i32>(t290.z);
    r2i.w = bitcast<i32>(t290.w);
    // 475: mad r1.w, -cb4[21].z, l(1.79999997e-03), r3.y
    let t291 = (-m.ext[21].z) * 0.0018 + r3.y;
    r1i.w = bitcast<i32>(t291);
    // 476: sample r1.xyzw, r1.zwzz, t4.xyzw, s6
    let t292 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)), vec4<f32>(1.0)).xyzw;
    r1.x = t292.x;
    r1.y = t292.y;
    r1i.z = bitcast<i32>(t292.z);
    r1i.w = bitcast<i32>(t292.w);
    // 477: max r0.w, r1.w, r2.w
    let t293 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    r0i.w = bitcast<i32>(t293);
    // 478: max r0.z, r0.w, r0.z
    let t294 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t294);
    // 479: mad r3.xw, -cb4[21].z, l(1.79999997e-03, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03), r3.zzzy
    let t295 = (-m.ext[21].zz) * vec2<f32>(0.0018, 0.0018) + r3.zy;
    r3.x = t295.x;
    r3.w = t295.y;
    // 480: sample r1.xyzw, r3.xyxx, t4.xyzw, s6
    let t296 = ac_sample(main_tex, 0u, r3.xy, vec4<f32>(1.0)).xyzw;
    r1.x = t296.x;
    r1.y = t296.y;
    r1i.z = bitcast<i32>(t296.z);
    r1i.w = bitcast<i32>(t296.w);
    // 481: sample r2.xyzw, r3.zwzz, t4.xyzw, s6
    let t297 = ac_sample(main_tex, 0u, r3.zw, vec4<f32>(1.0)).xyzw;
    r2.x = t297.x;
    r2.y = t297.y;
    r2i.z = bitcast<i32>(t297.z);
    r2i.w = bitcast<i32>(t297.w);
    // 482: max r0.w, r1.w, r2.w
    let t298 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    r0i.w = bitcast<i32>(t298);
    // 483: mad r1.xzw, -cb4[21].z, l(1.79999997e-03, 0.00000000e+00, 1.79999997e-03, 1.79999997e-03), r3.zzzy
    let t299 = (-m.ext[21].zzz) * vec3<f32>(0.0018, 0.0018, 0.0018) + r3.zzy;
    r1.x = t299.x;
    r1i.z = bitcast<i32>(t299.y);
    r1i.w = bitcast<i32>(t299.z);
    // 484: mad r1.y, cb4[21].z, l(1.79999997e-03), r3.y
    r1.y = m.ext[21].z * 0.0018 + r3.y;
    // 485: sample r2.xyzw, r1.xyxx, t4.xyzw, s6
    let t300 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t300.x;
    r2.y = t300.y;
    r2i.z = bitcast<i32>(t300.z);
    r2i.w = bitcast<i32>(t300.w);
    // 486: sample r1.xyzw, r1.zwzz, t4.xyzw, s6
    let t301 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)), vec4<f32>(1.0)).xyzw;
    r1.x = t301.x;
    r1.y = t301.y;
    r1i.z = bitcast<i32>(t301.z);
    r1i.w = bitcast<i32>(t301.w);
    // 487: max r1.x, r1.w, r2.w
    r1.x = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    // 488: max r0.w, r0.w, r1.x
    let t302 = max(bitcast<f32>(r0i.w), r1.x);
    r0i.w = bitcast<i32>(t302);
    // 489: max r0.z, r0.w, r0.z
    let t303 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t303);
    // 490: mad r0.z, r0.z, l(2.00000000e+00), l(-1.45000005e+00)
    let t304 = bitcast<f32>(r0i.z) * 2.0 + -1.45;
    r0i.z = bitcast<i32>(t304);
    // 491: round_ne r0.yz, r0.yyzy
    let t305 = round(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.y = bitcast<i32>(t305.x);
    r0i.z = bitcast<i32>(t305.y);
    // 492: sample_l r1.xyzw, r3.zyzz, t4.xyzw, s6, l(0.00000000e+00)
    let t306 = ac_sample_level(main_tex, 0u, r3.zy, vec4<f32>(1.0), 0.0).xyzw;
    r1.x = t306.x;
    r1.y = t306.y;
    r1i.z = bitcast<i32>(t306.z);
    r1i.w = bitcast<i32>(t306.w);
    // 493: max r0.z, r0.z, r1.w
    let t307 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t307);
    // 494: round_ne r0.z, r0.z
    let t308 = round(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t308);
    // 495: mul r0.x, r0.y, r0.x
    let t309 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t309);
    // 496: min r0.x, r0.z, r0.x
    let t310 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t310);
    // 497: add r0.y, r0.x, l(-5.00000000e-01)
    let t311 = bitcast<f32>(r0i.x) + -0.5;
    r0i.y = bitcast<i32>(t311);
    // 498: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 499: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 500: mov o0.w, r0.x
    let t312 = bitcast<f32>(r0i.x);
    o0.w = t312;
    // 501: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return lif_cloth(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sd = m.ext[9];
    let h = saturate((1.0 - ac_sample_level(detail_tex, 2u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0), 0.0).g) * 3.0 - 2.5);
    let hight = m.ext[21].x;
    let to_eye = normalize(g.eye.xyz - v.pos);
    let bitangent = cross(v.normal, v.tangent.xyz) * v.tangent.w;
    let view = normalize(vec3<f32>(dot(v.tangent.xyz, to_eye), dot(bitangent, to_eye), dot(v.normal, to_eye)));
    let uv = v.uv0 + view.xy / (view.z + 0.42) * (h * hight - hight * 0.5);
    let w = (1.0 - ac_sample_level(line_tex, 3u, uv, vec4<f32>(0.0), 0.0).b) * m.ext[21].z * 0.007;
    return v.pos + v.normal * w * reach;
}

// LIF/lif_main_cloth, the line pass, pixel program.
const lif_cloth_line_icb = array<vec4<f32>, 16>(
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
fn lif_cloth_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = vec4<f32>(i.world, 1.0);
    let v2 = vec4<f32>(i.uv0, i.uv1);
    let v3 = vec4<f32>(i.tangent, 0.0);
    let v4 = vec4<f32>(i.normal, 0.0);
    let v5 = vec4<f32>(i.bitangent, 0.0);
    let v6 = vec4<f32>(i.clip.xy / g.screen.xy, 0.0, 1.0);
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
    // 46: mad r0.xyzw, v2.xyzw, cb1[13].xyxy, cb1[13].zwzw
    let t1 = v2.xyzw * m.ext[13].xyxy + m.ext[13].zwzw;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    r0i.z = bitcast<i32>(t1.z);
    r0.w = t1.w;
    // 47: add r0.zw, -r0.xxxy, r0.zzzw
    let t2 = (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r0i.z), r0.w);
    r0i.z = bitcast<i32>(t2.x);
    r0.w = t2.y;
    // 48: mad r0.xy, cb1[15].y, r0.zwzz, r0.xyxx
    let t3 = m.ext[15].yy * vec2<f32>(bitcast<f32>(r0i.z), r0.w) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t3.x);
    r0i.y = bitcast<i32>(t3.y);
    // 49: sample r1.xyzw, r0.xyxx, t7.xyzw, s7
    let t4 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
    r1i.x = bitcast<i32>(t4.x);
    r1i.y = bitcast<i32>(t4.y);
    r1.z = t4.z;
    r1.w = t4.w;
    // 50: sample r0.xyzw, r0.xyxx, t6.xyzw, s6
    let t5 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    r0i.z = bitcast<i32>(t5.z);
    r0.w = t5.w;
    // 51: add r0.xyz, -r0.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t6 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0i.z = bitcast<i32>(t6.z);
    // 52: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t7 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), r1.z)) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t7.x);
    r1i.y = bitcast<i32>(t7.y);
    r1.z = t7.z;
    // 53: round_ne r0.w, cb1[21].y
    r0.w = round(m.ext[21].y);
    // 54: max r1.x, r1.x, r0.w
    let t8 = max(bitcast<f32>(r1i.x), r0.w);
    r1i.x = bitcast<i32>(t8);
    // 55: min r0.yz, r0.yyzy, r1.yyzy
    let t9 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec2<f32>(bitcast<f32>(r1i.y), r1.z));
    r0i.y = bitcast<i32>(t9.x);
    r0i.z = bitcast<i32>(t9.y);
    // 56: max r0.y, r0.y, r0.w
    let t10 = max(bitcast<f32>(r0i.y), r0.w);
    r0i.y = bitcast<i32>(t10);
    // 57: add_sat r0.w, r1.x, l(-1.00000000e+00)
    r0.w = saturate(bitcast<f32>(r1i.x) + -1.0);
    // 58: min r0.y, r0.w, r0.y
    let t11 = min(r0.w, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t11);
    // 59: round_ne r0.w, cb1[17].x
    r0.w = round(m.ext[17].x);
    // 60: max r0.xz, r0.xxzx, r0.w
    let t12 = max(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z)), r0.ww);
    r0i.x = bitcast<i32>(t12.x);
    r0i.z = bitcast<i32>(t12.y);
    // 61: add_sat r0.x, r0.x, l(-1.00000000e+00)
    let t13 = saturate(bitcast<f32>(r0i.x) + -1.0);
    r0i.x = bitcast<i32>(t13);
    // 62: min r0.x, r0.x, r0.z
    let t14 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t14);
    // 63: min r0.x, r0.x, r0.y
    let t15 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t15);
    // 64: round_ne r0.x, r0.x
    let t16 = round(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t16);
    // 65: div r0.yz, v6.xxyx, v6.w
    let t17 = v6.xy / v6.ww;
    r0i.y = bitcast<i32>(t17.x);
    r0i.z = bitcast<i32>(t17.y);
    // 66: mul r0.yz, r0.yyzy, cb0[18].xxyx
    let t18 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.y = bitcast<i32>(t18.x);
    r0i.z = bitcast<i32>(t18.y);
    // 67: mul r0.yz, r0.yyzy, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t19 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(0.25, 0.25);
    r0i.y = bitcast<i32>(t19.x);
    r0i.z = bitcast<i32>(t19.y);
    // 68: ge r1.xy, r0.yzyy, -r0.yzyy
    let t20 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) >= (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))));
    r1i.x = t20.x;
    r1i.y = t20.y;
    // 69: frc r0.yz, |r0.yyzy|
    let t21 = fract(abs(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))));
    r0i.y = bitcast<i32>(t21.x);
    r0i.z = bitcast<i32>(t21.y);
    // 70: movc r0.yz, r1.xxyx, r0.yyzy, -r0.yyzy
    let t22 = select((-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))), vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), (r1i.xy != vec2<i32>(0i)));
    r0i.y = bitcast<i32>(t22.x);
    r0i.z = bitcast<i32>(t22.y);
    // 71: mul r0.yz, r0.yyzy, l(0.00000000e+00, 4.00000000e+00, 4.00000000e+00, 0.00000000e+00)
    let t23 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(4.0, 4.0);
    r0i.y = bitcast<i32>(t23.x);
    r0i.z = bitcast<i32>(t23.y);
    // 72: ftoi r0.yz, r0.yyzy
    let t24 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.y = t24.x;
    r0i.z = t24.y;
    // 73: ishl r0.z, r0.z, l(2)
    r0i.z = r0i.z << (bitcast<u32>(2i) & u32(31u));
    // 74: iadd r0.y, r0.y, r0.z
    r0i.y = r0i.y + r0i.z;
    // 75: mul r0.y, l(6.25000000e-02), icb[r0.y + 0].x
    let t25 = 0.0625 * lif_cloth_line_icb[r0i.y + 0].x;
    r0i.y = bitcast<i32>(t25);
    // 76: ge r0.y, cb1[18].x, r0.y
    r0i.y = select(i32(0i), i32(-1i), m.ext[18].x >= bitcast<f32>(r0i.y));
    // 77: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 78: mul r0.x, r0.x, r0.y
    let t26 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t26);
    // 79: mov r1.z, l(0)
    r1.z = 0.0;
    // 80: mad r0.yz, v2.xxyx, cb1[9].xxyx, cb1[9].zzwz
    let t27 = v2.xy * m.ext[9].xy + m.ext[9].zw;
    r0i.y = bitcast<i32>(t27.x);
    r0i.z = bitcast<i32>(t27.y);
    // 81: sample r2.xyzw, r0.yzyy, t0.xyzw, s1
    r2 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    // 82: add r0.y, -r2.y, l(1.00000000e+00)
    let t28 = (-r2.y) + 1.0;
    r0i.y = bitcast<i32>(t28);
    // 83: mad_sat r0.y, r0.y, l(3.00000000e+00), l(-2.50000000e+00)
    let t29 = saturate(bitcast<f32>(r0i.y) * 3.0 + -2.5);
    r0i.y = bitcast<i32>(t29);
    // 84: mul r1.xw, cb1[21].xxxz, l(5.00000000e-01, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03)
    let t30 = m.ext[21].xz * vec2<f32>(0.5, 0.0018);
    r1i.x = bitcast<i32>(t30.x);
    r1.w = t30.y;
    // 85: mad r0.y, r0.y, cb1[21].x, -r1.x
    let t31 = bitcast<f32>(r0i.y) * m.ext[21].x + (-bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t31);
    // 86: add r2.xyz, -v1.xyzx, cb0[16].xyzx
    let t32 = (-v1.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r2.x = t32.x;
    r2.y = t32.y;
    r2.z = t32.z;
    // 87: dp3 r0.z, r2.xyzx, r2.xyzx
    let t33 = dot(r2.xyz, r2.xyz);
    r0i.z = bitcast<i32>(t33);
    // 88: rsq r0.z, r0.z
    let t34 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t34);
    // 89: mul r2.xyz, r0.z, r2.xyzx
    let t35 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r2.xyz;
    r2.x = t35.x;
    r2.y = t35.y;
    r2.z = t35.z;
    // 90: mov r3.x, v3.y
    r3.x = v3.y;
    // 91: mov r3.y, v5.y
    r3.y = v5.y;
    // 92: mov r3.z, v4.y
    r3.z = v4.y;
    // 93: mul r4.xyz, r2.y, r3.xyzx
    let t36 = r2.yyy * r3.xyz;
    r4.x = t36.x;
    r4.y = t36.y;
    r4.z = t36.z;
    // 94: mov r5.x, v3.x
    r5.x = v3.x;
    // 95: mov r5.y, v5.x
    r5.y = v5.x;
    // 96: mov r5.z, v4.x
    r5.z = v4.x;
    // 97: mad r4.xyz, r5.xyzx, r2.x, r4.xyzx
    let t37 = r5.xyz * r2.xxx + r4.xyz;
    r4.x = t37.x;
    r4.y = t37.y;
    r4.z = t37.z;
    // 98: mov r6.x, v3.z
    r6.x = v3.z;
    // 99: mov r6.y, v5.z
    r6.y = v5.z;
    // 100: mov r6.z, v4.z
    r6.z = v4.z;
    // 101: mad r4.xyz, r6.xyzx, r2.z, r4.xyzx
    let t38 = r6.xyz * r2.zzz + r4.xyz;
    r4.x = t38.x;
    r4.y = t38.y;
    r4.z = t38.z;
    // 102: dp3 r0.z, r4.xyzx, r4.xyzx
    let t39 = dot(r4.xyz, r4.xyz);
    r0i.z = bitcast<i32>(t39);
    // 103: max r0.z, r0.z, l(1.17549435e-38)
    let t40 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t40);
    // 104: rsq r0.z, r0.z
    let t41 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t41);
    // 105: mul r4.xyz, r0.z, r4.xyzx
    let t42 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz;
    r4.x = t42.x;
    r4.y = t42.y;
    r4.z = t42.z;
    // 106: dp3 r0.z, r4.xyzx, r4.xyzx
    let t43 = dot(r4.xyz, r4.xyz);
    r0i.z = bitcast<i32>(t43);
    // 107: rsq r0.z, r0.z
    let t44 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t44);
    // 108: mul r1.xy, r0.z, r4.xyxx
    let t45 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xy;
    r1i.x = bitcast<i32>(t45.x);
    r1i.y = bitcast<i32>(t45.y);
    // 109: mad r0.z, r4.z, r0.z, l(4.19999987e-01)
    let t46 = r4.z * bitcast<f32>(r0i.z) + 0.42;
    r0i.z = bitcast<i32>(t46);
    // 110: div r0.zw, r1.xxxy, r0.z
    let t47 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) / vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t47.x);
    r0.w = t47.y;
    // 111: mad r0.yz, r0.y, r0.zzwz, v2.xxyx
    let t48 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r0i.z), r0.w) + v2.xy;
    r0i.y = bitcast<i32>(t48.x);
    r0i.z = bitcast<i32>(t48.y);
    // 112: add r1.xyzw, r1.wzzw, r0.yzyz
    let t49 = r1.wzzw + vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t49.x);
    r1i.y = bitcast<i32>(t49.y);
    r1.z = t49.z;
    r1.w = t49.w;
    // 113: sample r4.xyzw, r1.xyxx, t1.xyzw, s2
    r4 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    // 114: sample r1.xyzw, r1.zwzz, t1.xyzw, s2
    let t50 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    r1i.x = bitcast<i32>(t50.x);
    r1i.y = bitcast<i32>(t50.y);
    r1.z = t50.z;
    r1.w = t50.w;
    // 115: max r0.w, r1.w, r4.w
    r0.w = max(r1.w, r4.w);
    // 116: mad r1.xy, cb1[21].z, l(1.79999997e-03, 1.79999997e-03, 0.00000000e+00, 0.00000000e+00), r0.yzyy
    let t51 = m.ext[21].zz * vec2<f32>(0.0018, 0.0018) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t51.x);
    r1i.y = bitcast<i32>(t51.y);
    // 117: sample r1.xyzw, r1.xyxx, t1.xyzw, s2
    let t52 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    r1i.x = bitcast<i32>(t52.x);
    r1i.y = bitcast<i32>(t52.y);
    r1.z = t52.z;
    r1.w = t52.w;
    // 118: mad r1.xy, cb1[21].z, l(1.79999997e-03, -1.79999997e-03, 0.00000000e+00, 0.00000000e+00), r0.yzyy
    let t53 = m.ext[21].zz * vec2<f32>(0.0018, -0.0018) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t53.x);
    r1i.y = bitcast<i32>(t53.y);
    // 119: sample r4.xyzw, r1.xyxx, t1.xyzw, s2
    r4 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    // 120: max r1.x, r1.w, r4.w
    let t54 = max(r1.w, r4.w);
    r1i.x = bitcast<i32>(t54);
    // 121: max r0.w, r0.w, r1.x
    r0.w = max(r0.w, bitcast<f32>(r1i.x));
    // 122: mad r1.xy, cb1[21].z, l(-1.79999997e-03, 1.79999997e-03, 0.00000000e+00, 0.00000000e+00), r0.yzyy
    let t55 = m.ext[21].zz * vec2<f32>(-0.0018, 0.0018) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t55.x);
    r1i.y = bitcast<i32>(t55.y);
    // 123: sample r1.xyzw, r1.xyxx, t1.xyzw, s2
    let t56 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    r1i.x = bitcast<i32>(t56.x);
    r1i.y = bitcast<i32>(t56.y);
    r1.z = t56.z;
    r1.w = t56.w;
    // 124: mad r1.xy, -cb1[21].z, l(1.79999997e-03, 1.79999997e-03, 0.00000000e+00, 0.00000000e+00), r0.yzyy
    let t57 = (-m.ext[21].zz) * vec2<f32>(0.0018, 0.0018) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t57.x);
    r1i.y = bitcast<i32>(t57.y);
    // 125: sample r4.xyzw, r1.xyxx, t1.xyzw, s2
    r4 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    // 126: max r1.x, r1.w, r4.w
    let t58 = max(r1.w, r4.w);
    r1i.x = bitcast<i32>(t58);
    // 127: mul r1.w, cb1[21].z, l(-1.79999997e-03)
    r1.w = m.ext[21].z * -0.0018;
    // 128: mov r1.z, l(0)
    r1.z = 0.0;
    // 129: add r4.xyzw, r0.yzyz, r1.wzzw
    r4 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r1.wzzw;
    // 130: sample r7.xyzw, r4.xyxx, t1.xyzw, s2
    r7 = ac_sample(main_tex, 0u, r4.xy, vec4<f32>(1.0)).xyzw;
    // 131: sample r4.xyzw, r4.zwzz, t1.xyzw, s2
    r4 = ac_sample(main_tex, 0u, r4.zw, vec4<f32>(1.0)).xyzw;
    // 132: max r1.y, r4.w, r7.w
    let t59 = max(r4.w, r7.w);
    r1i.y = bitcast<i32>(t59);
    // 133: max r1.x, r1.x, r1.y
    let t60 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t60);
    // 134: max r0.w, r0.w, r1.x
    r0.w = max(r0.w, bitcast<f32>(r1i.x));
    // 135: mad r0.w, r0.w, l(2.00000000e+00), l(-1.45000005e+00)
    r0.w = r0.w * 2.0 + -1.45;
    // 136: round_ne r0.w, r0.w
    r0.w = round(r0.w);
    // 137: sample_l r1.xyzw, r0.yzyy, t1.xyzw, s2, l(0.00000000e+00)
    let t61 = ac_sample_level(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(1.0), 0.0).xyzw;
    r1i.x = bitcast<i32>(t61.x);
    r1i.y = bitcast<i32>(t61.y);
    r1.z = t61.z;
    r1.w = t61.w;
    // 138: max r0.w, r0.w, r1.w
    r0.w = max(r0.w, r1.w);
    // 139: round_ne r0.w, r0.w
    r0.w = round(r0.w);
    // 140: min r0.x, r0.w, r0.x
    let t62 = min(r0.w, bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t62);
    // 141: add r0.w, cb1[21].z, l(-9.99999978e-03)
    r0.w = m.ext[21].z + -0.01;
    // 142: round_pi r0.w, r0.w
    r0.w = ceil(r0.w);
    // 143: mad r1.x, r0.x, r0.w, l(-5.00000000e-01)
    let t63 = bitcast<f32>(r0i.x) * r0.w + -0.5;
    r1i.x = bitcast<i32>(t63);
    // 144: mul r0.x, r0.w, r0.x
    let t64 = r0.w * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t64);
    // 145: mov o0.w, r0.x
    let t65 = bitcast<f32>(r0i.x);
    o0.w = t65;
    // 146: lt r0.x, r1.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) < 0.0);
    // 147: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 148: mad r0.xw, v2.xxxy, cb1[7].xxxy, cb1[7].zzzw
    let t66 = v2.xy * m.ext[7].xy + m.ext[7].zw;
    r0i.x = bitcast<i32>(t66.x);
    r0.w = t66.y;
    // 149: sample r1.xyzw, r0.xwxx, t4.xyzw, s5
    let t67 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r0i.x), r0.w), vec4<f32>(0.0)).xyzw;
    r1i.x = bitcast<i32>(t67.x);
    r1i.y = bitcast<i32>(t67.y);
    r1.z = t67.z;
    r1.w = t67.w;
    // 150: max r4.xyz, r1.zzyz, r1.yxxy
    let t68 = max(vec3<f32>(r1.z, r1.z, bitcast<f32>(r1i.y)), vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r4.x = t68.x;
    r4.y = t68.y;
    r4.z = t68.z;
    // 151: add_sat r4.xyz, r1.xyzx, -r4.xyzx
    let t69 = saturate(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + (-r4.xyz));
    r4.x = t69.x;
    r4.y = t69.y;
    r4.z = t69.z;
    // 152: min r0.xw, r1.yyyz, r1.xxxy
    let t70 = min(vec2<f32>(bitcast<f32>(r1i.y), r1.z), vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r0i.x = bitcast<i32>(t70.x);
    r0.w = t70.y;
    // 153: add r0.xw, r0.xxxw, l(-1.00000001e-01, 0.00000000e+00, 0.00000000e+00, -1.00000001e-01)
    let t71 = vec2<f32>(bitcast<f32>(r0i.x), r0.w) + vec2<f32>(-0.1, -0.1);
    r0i.x = bitcast<i32>(t71.x);
    r0.w = t71.y;
    // 154: mul_sat r0.xw, r0.xxxw, l(1.11111116e+00, 0.00000000e+00, 0.00000000e+00, 1.11111116e+00)
    let t72 = saturate(vec2<f32>(bitcast<f32>(r0i.x), r0.w) * vec2<f32>(1.1111112, 1.1111112));
    r0i.x = bitcast<i32>(t72.x);
    r0.w = t72.y;
    // 155: add_sat r1.xy, cb1[20].yxyy, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t73 = saturate(m.ext[20].yx + vec2<f32>(-1.0, -1.0));
    r1i.x = bitcast<i32>(t73.x);
    r1i.y = bitcast<i32>(t73.y);
    // 156: mad r7.xy, cb1[5].zwzz, v2.xyxx, cb1[5].xyxx
    let t74 = m.ext[5].zw * v2.xy + m.ext[5].xy;
    r7.x = t74.x;
    r7.y = t74.y;
    // 157: sample r8.xyzw, r7.xyxx, t3.xyzw, s4
    r8 = ac_sample(liquid_tex, 13u, r7.xy, vec4<f32>(0.0)).xyzw;
    // 158: mul r1.xy, r1.xyxx, r8.y
    let t75 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * r8.yy;
    r1i.x = bitcast<i32>(t75.x);
    r1i.y = bitcast<i32>(t75.y);
    // 159: mul r1.zw, r8.x, cb1[20].yyyx
    let t76 = r8.xx * m.ext[20].yx;
    r1.z = t76.x;
    r1.w = t76.y;
    // 160: max r1.xy, r1.zwzz, r1.xyxx
    let t77 = max(r1.zw, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r1i.x = bitcast<i32>(t77.x);
    r1i.y = bitcast<i32>(t77.y);
    // 161: min r1.xy, r4.xyxx, r1.xyxx
    let t78 = min(r4.xy, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r1i.x = bitcast<i32>(t78.x);
    r1i.y = bitcast<i32>(t78.y);
    // 162: add r1.x, r1.y, r1.x
    let t79 = bitcast<f32>(r1i.y) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t79);
    // 163: add_sat r1.yzw, cb1[19].wwzy, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t80 = saturate(m.ext[19].wzy + vec3<f32>(-1.0, -1.0, -1.0));
    r1i.y = bitcast<i32>(t80.x);
    r1.z = t80.y;
    r1.w = t80.z;
    // 164: mul r1.yzw, r1.yyzw, r8.y
    let t81 = vec3<f32>(bitcast<f32>(r1i.y), r1.z, r1.w) * r8.yyy;
    r1i.y = bitcast<i32>(t81.x);
    r1.z = t81.y;
    r1.w = t81.z;
    // 165: mul r4.xyw, r8.x, cb1[19].wzwy
    let t82 = r8.xxx * m.ext[19].wzy;
    r4.x = t82.x;
    r4.y = t82.y;
    r4.w = t82.z;
    // 166: max r1.yzw, r1.yyzw, r4.xxyw
    let t83 = max(vec3<f32>(bitcast<f32>(r1i.y), r1.z, r1.w), r4.xyw);
    r1i.y = bitcast<i32>(t83.x);
    r1.z = t83.y;
    r1.w = t83.z;
    // 167: min r1.y, r4.z, r1.y
    let t84 = min(r4.z, bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t84);
    // 168: min r0.xw, r0.xxxw, r1.zzzw
    let t85 = min(vec2<f32>(bitcast<f32>(r0i.x), r0.w), r1.zw);
    r0i.x = bitcast<i32>(t85.x);
    r0.w = t85.y;
    // 169: add r1.x, r1.y, r1.x
    let t86 = bitcast<f32>(r1i.y) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t86);
    // 170: add r0.x, r0.x, r1.x
    let t87 = bitcast<f32>(r0i.x) + bitcast<f32>(r1i.x);
    r0i.x = bitcast<i32>(t87);
    // 171: add_sat r0.x, r0.w, r0.x
    let t88 = saturate(r0.w + bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t88);
    // 172: mad r0.w, r0.x, l(2.00000000e+00), l(-3.00000012e-01)
    r0.w = bitcast<f32>(r0i.x) * 2.0 + -0.3;
    // 173: mul r0.w, r0.w, l(3.00000000e+00)
    r0.w = r0.w * 3.0;
    // 174: add r7.zw, r7.xxxy, l(0.00000000e+00, 0.00000000e+00, 9.11249965e-03, 9.11249965e-03)
    let t89 = r7.xy + vec2<f32>(0.0091125, 0.0091125);
    r7.z = t89.x;
    r7.w = t89.y;
    // 175: sample r1.xyzw, r7.zyzz, t3.xyzw, s4
    let t90 = ac_sample(liquid_tex, 13u, r7.zy, vec4<f32>(0.0)).xyzw;
    r1i.x = bitcast<i32>(t90.x);
    r1i.y = bitcast<i32>(t90.y);
    r1.z = t90.z;
    r1.w = t90.w;
    // 176: sample r4.xyzw, r7.xwxx, t3.xyzw, s4
    r4 = ac_sample(liquid_tex, 13u, r7.xw, vec4<f32>(0.0)).xyzw;
    // 177: add r1.x, -r8.y, r4.y
    let t91 = (-r8.y) + r4.y;
    r1i.x = bitcast<i32>(t91);
    // 178: add r1.y, -r8.y, r1.y
    let t92 = (-r8.y) + bitcast<f32>(r1i.y);
    r1i.y = bitcast<i32>(t92);
    // 179: mul r4.xy, r0.w, r1.yxyy
    let t93 = r0.ww * vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r4.x = t93.x;
    r4.y = t93.y;
    // 180: mov r4.z, l(0)
    r4.z = 0.0;
    // 181: add r1.xyz, -r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t94 = (-r4.xyz) + vec3<f32>(0.0, 0.0, 1.0);
    r1i.x = bitcast<i32>(t94.x);
    r1i.y = bitcast<i32>(t94.y);
    r1.z = t94.z;
    // 182: dp3 r0.w, r1.xyzx, r1.xyzx
    r0.w = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    // 183: rsq r0.w, r0.w
    r0.w = inverseSqrt(r0.w);
    // 184: mad r1.xyz, r1.xyzx, r0.w, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t95 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) * r0.www + vec3<f32>(-0.0, -0.0, -1.0);
    r1i.x = bitcast<i32>(t95.x);
    r1i.y = bitcast<i32>(t95.y);
    r1.z = t95.z;
    // 185: mad r1.xyz, r0.x, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t96 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec3<f32>(0.0, 0.0, 1.0);
    r1i.x = bitcast<i32>(t96.x);
    r1i.y = bitcast<i32>(t96.y);
    r1.z = t96.z;
    // 186: add r0.x, r0.x, l(-4.99999989e-03)
    let t97 = bitcast<f32>(r0i.x) + -0.005;
    r0i.x = bitcast<i32>(t97);
    // 187: mul_sat r0.x, r0.x, l(1.05820107e+00)
    let t98 = saturate(bitcast<f32>(r0i.x) * 1.0582011);
    r0i.x = bitcast<i32>(t98);
    // 188: dp3 r0.w, r1.xyzx, r1.xyzx
    r0.w = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    // 189: rsq r0.w, r0.w
    r0.w = inverseSqrt(r0.w);
    // 190: mul r1.xyz, r0.w, r1.xyzx
    let t99 = r0.www * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z);
    r1i.x = bitcast<i32>(t99.x);
    r1i.y = bitcast<i32>(t99.y);
    r1.z = t99.z;
    // 191: dp3 r4.x, r5.xyzx, r1.xyzx
    r4.x = dot(r5.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    // 192: dp3 r4.y, r3.xyzx, r1.xyzx
    r4.y = dot(r3.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    // 193: dp3 r4.z, r6.xyzx, r1.xyzx
    r4.z = dot(r6.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    // 194: dp3 r0.w, r4.xyzx, r2.xyzx
    r0.w = dot(r4.xyz, r2.xyz);
    // 195: add r0.w, -r0.w, l(1.00000000e+00)
    r0.w = (-r0.w) + 1.0;
    // 196: mad_sat r1.x, r0.w, l(-5.69999993e-01), l(1.27999997e+00)
    let t100 = saturate(r0.w * -0.57 + 1.28);
    r1i.x = bitcast<i32>(t100);
    // 197: mul r0.w, r0.w, l(2.40000000e+01)
    r0.w = r0.w * 24.0;
    // 198: mov_sat r0.w, r0.w
    r0.w = saturate(r0.w);
    // 199: add r0.w, -r0.w, l(1.00000000e+00)
    r0.w = (-r0.w) + 1.0;
    // 200: mad r1.y, r0.x, l(-2.00000000e+00), l(3.00000000e+00)
    let t101 = bitcast<f32>(r0i.x) * -2.0 + 3.0;
    r1i.y = bitcast<i32>(t101);
    // 201: mul r0.x, r0.x, r0.x
    let t102 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t102);
    // 202: mul r1.z, r0.x, r1.y
    r1.z = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.y);
    // 203: mad r0.x, r1.y, r0.x, l(-5.00000007e-02)
    let t103 = bitcast<f32>(r1i.y) * bitcast<f32>(r0i.x) + -0.05;
    r0i.x = bitcast<i32>(t103);
    // 204: mul_sat r0.x, r0.x, l(1.63934422e+00)
    let t104 = saturate(bitcast<f32>(r0i.x) * 1.6393442);
    r0i.x = bitcast<i32>(t104);
    // 205: mad r1.yzw, r1.z, l(0.00000000e+00, 3.49999964e-01, 3.10000002e-01, 3.60000014e-01), l(0.00000000e+00, 6.00000024e-01, 5.89999974e-01, 4.39999998e-01)
    let t105 = r1.zzz * vec3<f32>(0.34999996, 0.31, 0.36) + vec3<f32>(0.6, 0.59, 0.44);
    r1i.y = bitcast<i32>(t105.x);
    r1.z = t105.y;
    r1.w = t105.z;
    // 206: add r1.yzw, r0.w, r1.yyzw
    let t106 = r0.www + vec3<f32>(bitcast<f32>(r1i.y), r1.z, r1.w);
    r1i.y = bitcast<i32>(t106.x);
    r1.z = t106.y;
    r1.w = t106.z;
    // 207: mul r1.xyz, r1.x, r1.yzwy
    let t107 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r1i.y), r1.z, r1.w);
    r1i.x = bitcast<i32>(t107.x);
    r1i.y = bitcast<i32>(t107.y);
    r1.z = t107.z;
    // 208: min r1.xyz, r1.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t108 = min(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z), vec3<f32>(1.0, 1.0, 1.0));
    r1i.x = bitcast<i32>(t108.x);
    r1i.y = bitcast<i32>(t108.y);
    r1.z = t108.z;
    // 209: sample r2.xyzw, r0.yzyy, t5.xyzw, s0
    r2 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    // 210: sample r3.xyzw, r0.yzyy, t1.xyzw, s2
    r3 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(1.0)).xyzw;
    // 211: mul r0.y, r2.x, cb1[2].w
    let t109 = r2.x * m.ext[2].w;
    r0i.y = bitcast<i32>(t109);
    // 212: add r2.xyz, -cb1[12].xyzx, cb1[14].xyzx
    let t110 = (-m.ext[12].xyz) + m.ext[14].xyz;
    r2.x = t110.x;
    r2.y = t110.y;
    r2.z = t110.z;
    // 213: mad r0.zw, v2.xxxy, cb1[8].xxxy, cb1[8].zzzw
    let t111 = v2.xy * m.ext[8].xy + m.ext[8].zw;
    r0i.z = bitcast<i32>(t111.x);
    r0.w = t111.y;
    // 214: sample r4.xyzw, r0.zwzz, t2.xyzw, s3
    r4 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.z), r0.w), vec4<f32>(0.0)).xyzw;
    // 215: mad r2.xyz, r4.x, r2.xyzx, cb1[12].xyzx
    let t112 = r4.xxx * r2.xyz + m.ext[12].xyz;
    r2.x = t112.x;
    r2.y = t112.y;
    r2.z = t112.z;
    // 216: add r5.xyz, -r2.xyzx, cb1[11].xyzx
    let t113 = (-r2.xyz) + m.ext[11].xyz;
    r5.x = t113.x;
    r5.y = t113.y;
    r5.z = t113.z;
    // 217: mad r2.xyz, r4.y, r5.xyzx, r2.xyzx
    let t114 = r4.yyy * r5.xyz + r2.xyz;
    r2.x = t114.x;
    r2.y = t114.y;
    r2.z = t114.z;
    // 218: add r4.xyw, -r2.xyxz, cb1[6].xyxz
    let t115 = (-r2.xyz) + m.ext[6].xyz;
    r4.x = t115.x;
    r4.y = t115.y;
    r4.w = t115.z;
    // 219: mad r2.xyz, r4.z, r4.xywx, r2.xyzx
    let t116 = r4.zzz * r4.xyw + r2.xyz;
    r2.x = t116.x;
    r2.y = t116.y;
    r2.z = t116.z;
    // 220: mul r2.xyz, r3.xyzx, r2.xyzx
    let t117 = r3.xyz * r2.xyz;
    r2.x = t117.x;
    r2.y = t117.y;
    r2.z = t117.z;
    // 221: ne r0.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb1[20].w
    r0i.z = select(i32(0i), i32(-1i), 0.0 != m.ext[20].w);
    // 222: movc r2.xyz, r0.z, r2.xyzx, r3.xyzx
    let t118 = select(r3.xyz, r2.xyz, (r0i.zzz != vec3<i32>(0i)));
    r2.x = t118.x;
    r2.y = t118.y;
    r2.z = t118.z;
    // 223: add r3.xyz, -r2.xyzx, cb1[2].xyzx
    let t119 = (-r2.xyz) + m.ext[2].xyz;
    r3.x = t119.x;
    r3.y = t119.y;
    r3.z = t119.z;
    // 224: mad r0.yzw, r0.y, r3.xxyz, r2.xxyz
    let t120 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r3.xyz + r2.xyz;
    r0i.y = bitcast<i32>(t120.x);
    r0i.z = bitcast<i32>(t120.y);
    r0.w = t120.z;
    // 225: add r1.xyz, -r0.yzwy, r1.xyzx
    let t121 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z);
    r1i.x = bitcast<i32>(t121.x);
    r1i.y = bitcast<i32>(t121.y);
    r1.z = t121.z;
    // 226: mad r1.w, r0.x, l(-2.00000000e+00), l(3.00000000e+00)
    r1.w = bitcast<f32>(r0i.x) * -2.0 + 3.0;
    // 227: mul r0.x, r0.x, r0.x
    let t122 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t122);
    // 228: mul r0.x, r0.x, r1.w
    let t123 = bitcast<f32>(r0i.x) * r1.w;
    r0i.x = bitcast<i32>(t123);
    // 229: mad r0.xyz, r0.x, r1.xyzx, r0.yzwy
    let t124 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), r0.w);
    r0i.x = bitcast<i32>(t124.x);
    r0i.y = bitcast<i32>(t124.y);
    r0i.z = bitcast<i32>(t124.z);
    // 230: add r1.xyz, -r0.xyzx, cb1[1].xyzx
    let t125 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[1].xyz;
    r1i.x = bitcast<i32>(t125.x);
    r1i.y = bitcast<i32>(t125.y);
    r1.z = t125.z;
    // 231: mad r0.w, cb1[18].y, l(8.00000012e-01), l(2.00000003e-01)
    r0.w = m.ext[18].y * 0.8 + 0.2;
    // 232: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t126 = r0.www * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t126.x);
    r0i.y = bitcast<i32>(t126.y);
    r0i.z = bitcast<i32>(t126.z);
    // 233: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t127 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t127.x);
    r0i.y = bitcast<i32>(t127.y);
    r0i.z = bitcast<i32>(t127.z);
    // 234: min o0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t128 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    o0.x = t128.x;
    o0.y = t128.y;
    o0.z = t128.z;
    // 235: ret
    return o0;
}

// LIF/lif_main_cloth, pass ShadowCaster, pixel program.
const lif_cloth_cut_icb = array<vec4<f32>, 16>(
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
fn lif_cloth_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = vec4<f32>(i.world, 1.0);
    let v2 = vec4<f32>(i.clip.xy / g.screen.xy, 0.0, 1.0);
    let v3 = vec4<f32>(i.uv0, i.uv1);
    let v4 = vec4<f32>(i.tangent, 0.0);
    let v5 = vec4<f32>(i.normal, 0.0);
    let v6 = vec4<f32>(i.bitangent, 0.0);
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
    // 38: mov r0.x, v4.y
    r0i.x = bitcast<i32>(v4.y);
    // 39: mov r0.y, v6.y
    r0.y = v6.y;
    // 40: mov r0.z, v5.y
    r0i.z = bitcast<i32>(v5.y);
    // 41: add r1.xyz, -v1.xyzx, cb0[16].xyzx
    let t1 = (-v1.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r1i.x = bitcast<i32>(t1.x);
    r1i.y = bitcast<i32>(t1.y);
    r1.z = t1.z;
    // 42: dp3 r0.w, r1.xyzx, r1.xyzx
    let t2 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    r0i.w = bitcast<i32>(t2);
    // 43: rsq r0.w, r0.w
    let t3 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t3);
    // 44: mul r1.xyz, r0.w, r1.xyzx
    let t4 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z);
    r1i.x = bitcast<i32>(t4.x);
    r1i.y = bitcast<i32>(t4.y);
    r1.z = t4.z;
    // 45: mul r0.xyz, r0.xyzx, r1.y
    let t5 = vec3<f32>(bitcast<f32>(r0i.x), r0.y, bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y));
    r0i.x = bitcast<i32>(t5.x);
    r0.y = t5.y;
    r0i.z = bitcast<i32>(t5.z);
    // 46: mov r2.x, v4.x
    r2.x = v4.x;
    // 47: mov r2.y, v6.x
    r2.y = v6.x;
    // 48: mov r2.z, v5.x
    r2.z = v5.x;
    // 49: mad r0.xyz, r2.xyzx, r1.x, r0.xyzx
    let t6 = r2.xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + vec3<f32>(bitcast<f32>(r0i.x), r0.y, bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t6.x);
    r0.y = t6.y;
    r0i.z = bitcast<i32>(t6.z);
    // 50: mov r2.x, v4.z
    r2.x = v4.z;
    // 51: mov r2.y, v6.z
    r2.y = v6.z;
    // 52: mov r2.z, v5.z
    r2.z = v5.z;
    // 53: mad r0.xyz, r2.xyzx, r1.z, r0.xyzx
    let t7 = r2.xyz * r1.zzz + vec3<f32>(bitcast<f32>(r0i.x), r0.y, bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t7.x);
    r0.y = t7.y;
    r0i.z = bitcast<i32>(t7.z);
    // 54: dp3 r0.w, r0.xyzx, r0.xyzx
    let t8 = dot(vec3<f32>(bitcast<f32>(r0i.x), r0.y, bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), r0.y, bitcast<f32>(r0i.z)));
    r0i.w = bitcast<i32>(t8);
    // 55: max r0.w, r0.w, l(1.17549435e-38)
    let t9 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t9);
    // 56: rsq r0.w, r0.w
    let t10 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t10);
    // 57: mul r0.xyz, r0.w, r0.xyzx
    let t11 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), r0.y, bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t11.x);
    r0.y = t11.y;
    r0i.z = bitcast<i32>(t11.z);
    // 58: dp3 r0.w, r0.xyzx, r0.xyzx
    let t12 = dot(vec3<f32>(bitcast<f32>(r0i.x), r0.y, bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), r0.y, bitcast<f32>(r0i.z)));
    r0i.w = bitcast<i32>(t12);
    // 59: rsq r0.w, r0.w
    let t13 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t13);
    // 60: mul r0.xy, r0.w, r0.xyxx
    let t14 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r0i.x), r0.y);
    r0i.x = bitcast<i32>(t14.x);
    r0.y = t14.y;
    // 61: mad r0.z, r0.z, r0.w, l(4.19999987e-01)
    let t15 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w) + 0.42;
    r0i.z = bitcast<i32>(t15);
    // 62: div r0.xy, r0.xyxx, r0.z
    let t16 = vec2<f32>(bitcast<f32>(r0i.x), r0.y) / vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t16.x);
    r0.y = t16.y;
    // 63: mad r0.zw, v3.xxxy, cb1[9].xxxy, cb1[9].zzzw
    let t17 = v3.xy * m.ext[9].xy + m.ext[9].zw;
    r0i.z = bitcast<i32>(t17.x);
    r0i.w = bitcast<i32>(t17.y);
    // 64: sample r1.xyzw, r0.zwzz, t2.xyzw, s3
    let t18 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r1i.x = bitcast<i32>(t18.x);
    r1i.y = bitcast<i32>(t18.y);
    r1.z = t18.z;
    r1.w = t18.w;
    // 65: add r0.z, -r1.y, l(1.00000000e+00)
    let t19 = (-bitcast<f32>(r1i.y)) + 1.0;
    r0i.z = bitcast<i32>(t19);
    // 66: mad_sat r0.z, r0.z, l(3.00000000e+00), l(-2.50000000e+00)
    let t20 = saturate(bitcast<f32>(r0i.z) * 3.0 + -2.5);
    r0i.z = bitcast<i32>(t20);
    // 67: mul r0.w, cb1[21].x, l(5.00000000e-01)
    let t21 = m.ext[21].x * 0.5;
    r0i.w = bitcast<i32>(t21);
    // 68: mad r0.z, r0.z, cb1[21].x, -r0.w
    let t22 = bitcast<f32>(r0i.z) * m.ext[21].x + (-bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t22);
    // 69: mad r0.yz, r0.z, r0.yyxy, v3.yyxy
    let t23 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(r0.y, bitcast<f32>(r0i.x)) + v3.yx;
    r0.y = t23.x;
    r0i.z = bitcast<i32>(t23.y);
    // 70: mad r0.xw, cb1[21].z, l(1.79999997e-03, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03), r0.zzzy
    let t24 = m.ext[21].zz * vec2<f32>(0.0018, 0.0018) + vec2<f32>(bitcast<f32>(r0i.z), r0.y);
    r0i.x = bitcast<i32>(t24.x);
    r0i.w = bitcast<i32>(t24.y);
    // 71: sample r1.xyzw, r0.xyxx, t3.xyzw, s2
    let t25 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.x), r0.y), vec4<f32>(1.0)).xyzw;
    r1i.x = bitcast<i32>(t25.x);
    r1i.y = bitcast<i32>(t25.y);
    r1.z = t25.z;
    r1.w = t25.w;
    // 72: sample r2.xyzw, r0.zwzz, t3.xyzw, s2
    r2 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0)).xyzw;
    // 73: max r1.x, r1.w, r2.w
    let t26 = max(r1.w, r2.w);
    r1i.x = bitcast<i32>(t26);
    // 74: mad r2.w, -cb1[21].z, l(1.79999997e-03), r0.y
    r2.w = (-m.ext[21].z) * 0.0018 + r0.y;
    // 75: mad r2.xyz, cb1[21].z, l(1.79999997e-03, 1.79999997e-03, 1.79999997e-03, 0.00000000e+00), r0.zyzz
    let t27 = m.ext[21].zzz * vec3<f32>(0.0018, 0.0018, 0.0018) + vec3<f32>(bitcast<f32>(r0i.z), r0.y, bitcast<f32>(r0i.z));
    r2.x = t27.x;
    r2.y = t27.y;
    r2.z = t27.z;
    // 76: sample r3.xyzw, r2.zwzz, t3.xyzw, s2
    r3 = ac_sample(main_tex, 0u, r2.zw, vec4<f32>(1.0)).xyzw;
    // 77: sample r2.xyzw, r2.xyxx, t3.xyzw, s2
    r2 = ac_sample(main_tex, 0u, r2.xy, vec4<f32>(1.0)).xyzw;
    // 78: max r1.y, r3.w, r2.w
    let t28 = max(r3.w, r2.w);
    r1i.y = bitcast<i32>(t28);
    // 79: max r1.x, r1.y, r1.x
    let t29 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t29);
    // 80: mad r0.xw, -cb1[21].z, l(1.79999997e-03, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03), r0.zzzy
    let t30 = (-m.ext[21].zz) * vec2<f32>(0.0018, 0.0018) + vec2<f32>(bitcast<f32>(r0i.z), r0.y);
    r0i.x = bitcast<i32>(t30.x);
    r0i.w = bitcast<i32>(t30.y);
    // 81: sample r2.xyzw, r0.xyxx, t3.xyzw, s2
    r2 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.x), r0.y), vec4<f32>(1.0)).xyzw;
    // 82: sample r3.xyzw, r0.zwzz, t3.xyzw, s2
    r3 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0)).xyzw;
    // 83: max r0.x, r2.w, r3.w
    let t31 = max(r2.w, r3.w);
    r0i.x = bitcast<i32>(t31);
    // 84: mad r2.y, cb1[21].z, l(1.79999997e-03), r0.y
    r2.y = m.ext[21].z * 0.0018 + r0.y;
    // 85: mad r2.xzw, -cb1[21].z, l(1.79999997e-03, 0.00000000e+00, 1.79999997e-03, 1.79999997e-03), r0.zzzy
    let t32 = (-m.ext[21].zzz) * vec3<f32>(0.0018, 0.0018, 0.0018) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), r0.y);
    r2.x = t32.x;
    r2.z = t32.y;
    r2.w = t32.z;
    // 86: sample_l r3.xyzw, r0.zyzz, t3.xyzw, s2, l(0.00000000e+00)
    r3 = ac_sample_level(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), r0.y), vec4<f32>(1.0), 0.0).xyzw;
    // 87: sample r4.xyzw, r2.xyxx, t3.xyzw, s2
    r4 = ac_sample(main_tex, 0u, r2.xy, vec4<f32>(1.0)).xyzw;
    // 88: sample r2.xyzw, r2.zwzz, t3.xyzw, s2
    r2 = ac_sample(main_tex, 0u, r2.zw, vec4<f32>(1.0)).xyzw;
    // 89: max r0.y, r2.w, r4.w
    r0.y = max(r2.w, r4.w);
    // 90: max r0.x, r0.y, r0.x
    let t33 = max(r0.y, bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t33);
    // 91: max r0.x, r0.x, r1.x
    let t34 = max(bitcast<f32>(r0i.x), bitcast<f32>(r1i.x));
    r0i.x = bitcast<i32>(t34);
    // 92: mad r0.x, r0.x, l(2.00000000e+00), l(-1.45000005e+00)
    let t35 = bitcast<f32>(r0i.x) * 2.0 + -1.45;
    r0i.x = bitcast<i32>(t35);
    // 93: round_ne r0.x, r0.x
    let t36 = round(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t36);
    // 94: max r0.x, r3.w, r0.x
    let t37 = max(r3.w, bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t37);
    // 95: mad r1.xyzw, v3.xyzw, cb1[13].xyxy, cb1[13].zwzw
    let t38 = v3.xyzw * m.ext[13].xyxy + m.ext[13].zwzw;
    r1i.x = bitcast<i32>(t38.x);
    r1i.y = bitcast<i32>(t38.y);
    r1.z = t38.z;
    r1.w = t38.w;
    // 96: add r0.yz, -r1.xxyx, r1.zzwz
    let t39 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + r1.zw;
    r0.y = t39.x;
    r0i.z = bitcast<i32>(t39.y);
    // 97: mad r0.yz, cb1[15].y, r0.yyzy, r1.xxyx
    let t40 = m.ext[15].yy * vec2<f32>(r0.y, bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r0.y = t40.x;
    r0i.z = bitcast<i32>(t40.y);
    // 98: sample r1.xyzw, r0.yzyy, t1.xyzw, s1
    let t41 = ac_sample(over1_tex, 5u, vec2<f32>(r0.y, bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    r1i.x = bitcast<i32>(t41.x);
    r1i.y = bitcast<i32>(t41.y);
    r1.z = t41.z;
    r1.w = t41.w;
    // 99: sample r2.xyzw, r0.yzyy, t0.xyzw, s0
    r2 = ac_sample(over2_tex, 6u, vec2<f32>(r0.y, bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    // 100: add r0.yzw, -r2.yyzx, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t42 = (-r2.yzx) + vec3<f32>(2.0, 1.0, 1.0);
    r0.y = t42.x;
    r0i.z = bitcast<i32>(t42.y);
    r0i.w = bitcast<i32>(t42.z);
    // 101: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t43 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), r1.z)) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t43.x);
    r1i.y = bitcast<i32>(t43.y);
    r1.z = t43.z;
    // 102: round_ne r1.w, cb1[21].y
    r1.w = round(m.ext[21].y);
    // 103: max r1.x, r1.x, r1.w
    let t44 = max(bitcast<f32>(r1i.x), r1.w);
    r1i.x = bitcast<i32>(t44);
    // 104: min r0.zw, r0.zzzw, r1.yyyz
    let t45 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r1i.y), r1.z));
    r0i.z = bitcast<i32>(t45.x);
    r0i.w = bitcast<i32>(t45.y);
    // 105: max r0.z, r0.z, r1.w
    let t46 = max(bitcast<f32>(r0i.z), r1.w);
    r0i.z = bitcast<i32>(t46);
    // 106: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t47 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t47);
    // 107: min r0.z, r0.z, r1.x
    let t48 = min(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t48);
    // 108: round_ne r1.x, cb1[17].x
    let t49 = round(m.ext[17].x);
    r1i.x = bitcast<i32>(t49);
    // 109: max r0.yw, r0.yyyw, r1.x
    let t50 = max(vec2<f32>(r0.y, bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r0.y = t50.x;
    r0i.w = bitcast<i32>(t50.y);
    // 110: add_sat r0.y, r0.y, l(-1.00000000e+00)
    r0.y = saturate(r0.y + -1.0);
    // 111: min r0.y, r0.y, r0.w
    r0.y = min(r0.y, bitcast<f32>(r0i.w));
    // 112: min r0.y, r0.y, r0.z
    r0.y = min(r0.y, bitcast<f32>(r0i.z));
    // 113: round_ne r0.xy, r0.xyxx
    let t51 = round(vec2<f32>(bitcast<f32>(r0i.x), r0.y));
    r0i.x = bitcast<i32>(t51.x);
    r0.y = t51.y;
    // 114: div r0.zw, v2.xxxy, v2.w
    let t52 = v2.xy / v2.ww;
    r0i.z = bitcast<i32>(t52.x);
    r0i.w = bitcast<i32>(t52.y);
    // 115: mul r0.zw, r0.zzzw, cb0[18].xxxy
    let t53 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.z = bitcast<i32>(t53.x);
    r0i.w = bitcast<i32>(t53.y);
    // 116: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.50000000e-01, 2.50000000e-01)
    let t54 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.25, 0.25);
    r0i.z = bitcast<i32>(t54.x);
    r0i.w = bitcast<i32>(t54.y);
    // 117: ge r1.xy, r0.zwzz, -r0.zwzz
    let t55 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) >= (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))));
    r1i.x = t55.x;
    r1i.y = t55.y;
    // 118: frc r0.zw, |r0.zzzw|
    let t56 = fract(abs(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))));
    r0i.z = bitcast<i32>(t56.x);
    r0i.w = bitcast<i32>(t56.y);
    // 119: movc r0.zw, r1.xxxy, r0.zzzw, -r0.zzzw
    let t57 = select((-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))), vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), (r1i.xy != vec2<i32>(0i)));
    r0i.z = bitcast<i32>(t57.x);
    r0i.w = bitcast<i32>(t57.y);
    // 120: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00000000e+00, 4.00000000e+00)
    let t58 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(4.0, 4.0);
    r0i.z = bitcast<i32>(t58.x);
    r0i.w = bitcast<i32>(t58.y);
    // 121: ftoi r0.zw, r0.zzzw
    let t59 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.z = t59.x;
    r0i.w = t59.y;
    // 122: ishl r0.w, r0.w, l(2)
    r0i.w = r0i.w << (bitcast<u32>(2i) & u32(31u));
    // 123: iadd r0.z, r0.z, r0.w
    r0i.z = r0i.z + r0i.w;
    // 124: mul r0.z, l(6.25000000e-02), icb[r0.z + 0].x
    let t60 = 0.0625 * lif_cloth_cut_icb[r0i.z + 0].x;
    r0i.z = bitcast<i32>(t60);
    // 125: ge r0.z, cb1[18].x, r0.z
    r0i.z = select(i32(0i), i32(-1i), m.ext[18].x >= bitcast<f32>(r0i.z));
    // 126: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 127: mul r0.y, r0.y, r0.z
    r0.y = r0.y * bitcast<f32>(r0i.z);
    // 128: min r0.x, r0.x, r0.y
    let t61 = min(bitcast<f32>(r0i.x), r0.y);
    r0i.x = bitcast<i32>(t61);
    // 129: add r0.x, r0.x, l(-5.00000000e-01)
    let t62 = bitcast<f32>(r0i.x) + -0.5;
    r0i.x = bitcast<i32>(t62);
    // 130: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 131: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 132: mov o0.xyzw, l(0, 0, 0, 0)
    o0 = vec4<f32>(0.0, 0.0, 0.0, 0.0);
    // 133: ret
    return o0;
}

// What casts no shadow.
fn ac_cut(i: VsOut) {
    _ = lif_cloth_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return lif_cloth_line(i, false, ac_main_shadow(i));
}
