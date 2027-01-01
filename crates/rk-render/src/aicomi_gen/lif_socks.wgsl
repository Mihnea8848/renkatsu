// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// LIF/lif_main_cloth_socks, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const lif_socks_icb = array<vec4<f32>, 19>(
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
fn lif_socks(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 64: add r0.xyz, -v1.xyzx, cb0[16].xyzx
    let t1 = (-v1.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    r0i.z = bitcast<i32>(t1.z);
    // 65: dp3 r0.w, r0.xyzx, r0.xyzx
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.w = bitcast<i32>(t2);
    // 66: rsq r0.w, r0.w
    let t3 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t3);
    // 67: mul r0.xyz, r0.w, r0.xyzx
    let t4 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    r0i.z = bitcast<i32>(t4.z);
    // 68: mad r1.xy, v3.xyxx, cb4[13].xyxx, cb4[13].zwzz
    let t5 = v3.xy * m.ext[13].xy + m.ext[13].zw;
    r1.x = t5.x;
    r1.y = t5.y;
    // 69: sample r1.xyzw, r1.xyxx, t0.xyzw, s2
    r1 = ac_sample(alpha_mask_tex, 4u, r1.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyzw;
    // 70: mul r1.x, r1.x, r1.w
    r1.x = r1.x * r1.w;
    // 71: mad r1.xy, r1.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t6 = r1.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r1.x = t6.x;
    r1.y = t6.y;
    // 72: dp2 r0.w, r1.xyxx, r1.xyxx
    let t7 = dot(r1.xy, r1.xy);
    r0i.w = bitcast<i32>(t7);
    // 73: min r0.w, r0.w, l(1.00000000e+00)
    let t8 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t8);
    // 74: add r0.w, -r0.w, l(1.00000000e+00)
    let t9 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t9);
    // 75: sqrt r0.w, r0.w
    let t10 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t10);
    // 76: max r1.z, r0.w, l(1.00000002e-16)
    r1.z = max(bitcast<f32>(r0i.w), 1.0e-16);
    // 77: mad r2.xy, v3.xyxx, cb4[0].xyxx, cb4[0].zwzz
    let t11 = v3.xy * m.ext[0].xy + m.ext[0].zw;
    r2.x = t11.x;
    r2i.y = bitcast<i32>(t11.y);
    // 78: sample r2.xyzw, r2.xyxx, t1.xyzw, s3
    let t12 = ac_sample(detail_tex, 2u, vec2<f32>(r2.x, bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r2.x = t12.x;
    r2i.y = bitcast<i32>(t12.y);
    r2.z = t12.z;
    r2.w = t12.w;
    // 79: add r0.w, -r2.y, l(1.00000000e+00)
    let t13 = (-bitcast<f32>(r2i.y)) + 1.0;
    r0i.w = bitcast<i32>(t13);
    // 80: add r1.w, -r0.w, l(1.00000000e+00)
    r1.w = (-bitcast<f32>(r0i.w)) + 1.0;
    // 81: add r2.y, -r1.w, l(1.00000000e+00)
    let t14 = (-r1.w) + 1.0;
    r2i.y = bitcast<i32>(t14);
    // 82: mov r3.x, v4.x
    r3.x = v4.x;
    // 83: mov r3.y, v6.x
    r3.y = v6.x;
    // 84: mov r3.z, v5.x
    r3.z = v5.x;
    // 85: dp3 r3.x, r3.xyzx, r1.xyzx
    r3.x = dot(r3.xyz, r1.xyz);
    // 86: mov r4.x, v4.y
    r4.x = v4.y;
    // 87: mov r4.y, v6.y
    r4.y = v6.y;
    // 88: mov r4.z, v5.y
    r4.z = v5.y;
    // 89: dp3 r3.y, r4.xyzx, r1.xyzx
    r3.y = dot(r4.xyz, r1.xyz);
    // 90: mov r4.x, v4.z
    r4.x = v4.z;
    // 91: mov r4.y, v6.z
    r4.y = v6.z;
    // 92: mov r4.z, v5.z
    r4.z = v5.z;
    // 93: dp3 r3.z, r4.xyzx, r1.xyzx
    r3.z = dot(r4.xyz, r1.xyz);
    // 94: dp3 r1.x, -r0.xyzx, r3.xyzx
    r1.x = dot((-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))), r3.xyz);
    // 95: add r1.x, r1.x, r1.x
    r1.x = r1.x + r1.x;
    // 96: mad r1.xyz, r3.xyzx, -r1.x, -r0.xyzx
    let t15 = r3.xyz * (-r1.xxx) + (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r1.x = t15.x;
    r1.y = t15.y;
    r1.z = t15.z;
    // 97: mul r4.xyzw, cb4[16].yxyx, l(2.50000000e-01, 5.00000000e-01, 1.00000001e-01, 1.00000001e-01)
    let t16 = m.ext[16].yxyx * vec4<f32>(0.25, 0.5, 0.1, 0.1);
    r4.x = t16.x;
    r4.y = t16.y;
    r4.z = t16.z;
    r4i.w = bitcast<i32>(t16.w);
    // 98: max r2.zw, r4.yyyw, r4.xxxz
    let t17 = max(vec2<f32>(r4.y, bitcast<f32>(r4i.w)), r4.xz);
    r2.z = t17.x;
    r2.w = t17.y;
    // 99: mad r2.z, -r2.z, r2.y, l(1.00000000e+00)
    r2.z = (-r2.z) * bitcast<f32>(r2i.y) + 1.0;
    // 100: mad r4.x, -r2.z, l(6.99999988e-01), l(1.70000005e+00)
    r4.x = (-r2.z) * 0.7 + 1.7;
    // 101: mul r2.z, r2.z, r4.x
    r2.z = r2.z * r4.x;
    // 102: mul r2.z, r2.z, l(6.00000000e+00)
    r2.z = r2.z * 6.0;
    // 103: sample_l r4.xyzw, r1.xyzx, t11.xyzw, s0, r2.z
    let t18 = vec4<f32>(1.0).xyzw;
    r4.x = t18.x;
    r4.y = t18.y;
    r4.z = t18.z;
    r4i.w = bitcast<i32>(t18.w);
    // 104: add r1.x, r4.w, l(-1.00000000e+00)
    r1.x = bitcast<f32>(r4i.w) + -1.0;
    // 105: mad r1.x, cb2[15].w, r1.x, l(1.00000000e+00)
    r1.x = vec4<f32>(0.0).w * r1.x + 1.0;
    // 106: max r1.x, r1.x, l(0.00000000e+00)
    r1.x = max(r1.x, 0.0);
    // 107: log r1.x, r1.x
    r1.x = log2(r1.x);
    // 108: mul r1.x, r1.x, cb2[15].y
    r1.x = r1.x * vec4<f32>(0.0).y;
    // 109: exp r1.x, r1.x
    r1.x = exp2(r1.x);
    // 110: mul r1.x, r1.x, cb2[15].x
    r1.x = r1.x * vec4<f32>(0.0).x;
    // 111: mul r1.xyz, r4.xyzx, r1.x
    let t19 = r4.xyz * r1.xxx;
    r1.x = t19.x;
    r1.y = t19.y;
    r1.z = t19.z;
    // 112: mul r2.z, cb4[16].y, l(3.00000012e-01)
    r2.z = m.ext[16].y * 0.3;
    // 113: max r2.z, r2.z, cb4[16].x
    r2.z = max(r2.z, m.ext[16].x);
    // 114: mul r2.zw, r2.zzzy, r2.yyyw
    let t20 = vec2<f32>(r2.z, bitcast<f32>(r2i.y)) * vec2<f32>(bitcast<f32>(r2i.y), r2.w);
    r2.z = t20.x;
    r2.w = t20.y;
    // 115: dp3 r0.x, r3.xyzx, r0.xyzx
    let t21 = dot(r3.xyz, vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.x = bitcast<i32>(t21);
    // 116: add r0.x, -r0.x, l(1.00000000e+00)
    let t22 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t22);
    // 117: max r0.x, r0.x, l(9.99999975e-05)
    let t23 = max(bitcast<f32>(r0i.x), 0.0001);
    r0i.x = bitcast<i32>(t23);
    // 118: log r0.x, r0.x
    let t24 = log2(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t24);
    // 119: mul r0.x, r0.x, l(1.00000000e+01)
    let t25 = bitcast<f32>(r0i.x) * 10.0;
    r0i.x = bitcast<i32>(t25);
    // 120: exp r0.x, r0.x
    let t26 = exp2(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t26);
    // 121: mad r0.x, r0.x, l(1.00000000e+01), l(-5.00000000e-01)
    let t27 = bitcast<f32>(r0i.x) * 10.0 + -0.5;
    r0i.x = bitcast<i32>(t27);
    // 122: add_sat r0.x, r0.x, r0.x
    let t28 = saturate(bitcast<f32>(r0i.x) + bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t28);
    // 123: mad r0.y, r0.x, l(-2.00000000e+00), l(3.00000000e+00)
    let t29 = bitcast<f32>(r0i.x) * -2.0 + 3.0;
    r0i.y = bitcast<i32>(t29);
    // 124: mul r0.x, r0.x, r0.x
    let t30 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t30);
    // 125: mul r0.x, r0.x, r0.y
    let t31 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t31);
    // 126: min r0.x, r0.x, l(1.00000000e+00)
    let t32 = min(bitcast<f32>(r0i.x), 1.0);
    r0i.x = bitcast<i32>(t32);
    // 127: mul r0.x, r0.x, l(5.00000000e-01)
    let t33 = bitcast<f32>(r0i.x) * 0.5;
    r0i.x = bitcast<i32>(t33);
    // 128: mov_sat r4.xyz, cb0[6].xyzx
    let t34 = saturate(ac_light_color().xyz);
    r4.x = t34.x;
    r4.y = t34.y;
    r4.z = t34.z;
    // 129: mul r0.xyz, r0.x, r4.xyzx
    let t35 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * r4.xyz;
    r0i.x = bitcast<i32>(t35.x);
    r0i.y = bitcast<i32>(t35.y);
    r0i.z = bitcast<i32>(t35.z);
    // 130: mov r3.w, l(1.00000000e+00)
    r3.w = 1.0;
    // 131: dp4 r4.x, cb2[25].xyzw, r3.xyzw
    r4.x = dot(ac_sh(0).xyzw, r3.xyzw);
    // 132: dp4 r4.y, cb2[26].xyzw, r3.xyzw
    r4.y = dot(ac_sh(1).xyzw, r3.xyzw);
    // 133: dp4 r4.z, cb2[27].xyzw, r3.xyzw
    r4.z = dot(ac_sh(2).xyzw, r3.xyzw);
    // 134: mul r5.xyzw, r3.yzzx, r3.xyzz
    let t36 = r3.yzzx * r3.xyzz;
    r5i.x = bitcast<i32>(t36.x);
    r5i.y = bitcast<i32>(t36.y);
    r5i.z = bitcast<i32>(t36.z);
    r5.w = t36.w;
    // 135: dp4 r6.x, cb2[28].xyzw, r5.xyzw
    let t37 = dot(ac_sh(3).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r6i.x = bitcast<i32>(t37);
    // 136: dp4 r6.y, cb2[29].xyzw, r5.xyzw
    let t38 = dot(ac_sh(4).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r6i.y = bitcast<i32>(t38);
    // 137: dp4 r6.z, cb2[30].xyzw, r5.xyzw
    let t39 = dot(ac_sh(5).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r6i.z = bitcast<i32>(t39);
    // 138: mul r3.w, r3.y, r3.y
    r3.w = r3.y * r3.y;
    // 139: mad r3.w, r3.x, r3.x, -r3.w
    r3.w = r3.x * r3.x + (-r3.w);
    // 140: mad r5.xyz, cb2[31].xyzx, r3.w, r6.xyzx
    let t40 = ac_sh(6).xyz * r3.www + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r5i.x = bitcast<i32>(t40.x);
    r5i.y = bitcast<i32>(t40.y);
    r5i.z = bitcast<i32>(t40.z);
    // 141: add_sat r4.xyz, r4.xyzx, r5.xyzx
    let t41 = saturate(r4.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4.x = t41.x;
    r4.y = t41.y;
    r4.z = t41.z;
    // 142: sample_c_lz r3.w, v2.xyxx, t12.x, s1, v2.z
    r3.w = ac_shadow;
    // 143: add r4.w, -cb3[29].x, l(1.00000000e+00)
    let t42 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r4i.w = bitcast<i32>(t42);
    // 144: mad r3.w, r3.w, cb3[29].x, r4.w
    r3.w = r3.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r4i.w);
    // 145: ge r4.w, l(0.00000000e+00), v2.z
    r4i.w = select(i32(0i), i32(-1i), 0.0 >= v2.z);
    // 146: ge r5.x, v2.z, l(1.00000000e+00)
    r5i.x = select(i32(0i), i32(-1i), v2.z >= 1.0);
    // 147: or r4.w, r4.w, r5.x
    r4i.w = r4i.w | r5i.x;
    // 148: movc r3.w, r4.w, l(1.00000000e+00), r3.w
    r3.w = select(r3.w, 1.0, (r4i.w != i32(0i)));
    // 149: mad r5.xy, v3.xyxx, cb4[11].xyxx, cb4[11].zwzz
    let t43 = v3.xy * m.ext[11].xy + m.ext[11].zw;
    r5i.x = bitcast<i32>(t43.x);
    r5i.y = bitcast<i32>(t43.y);
    // 150: sample r5.xyzw, r5.xyxx, t2.xyzw, s4
    let t44 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0)).xyzw;
    r5i.x = bitcast<i32>(t44.x);
    r5i.y = bitcast<i32>(t44.y);
    r5i.z = bitcast<i32>(t44.z);
    r5.w = t44.w;
    // 151: mad r6.xy, v3.xyxx, cb4[8].xyxx, cb4[8].zwzz
    let t45 = v3.xy * m.ext[8].xy + m.ext[8].zw;
    r6i.x = bitcast<i32>(t45.x);
    r6i.y = bitcast<i32>(t45.y);
    // 152: sample r6.xyzw, r6.xyxx, t3.xyzw, s5
    let t46 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)), vec4<f32>(0.0)).xyzw;
    r6i.x = bitcast<i32>(t46.x);
    r6i.y = bitcast<i32>(t46.y);
    r6i.z = bitcast<i32>(t46.z);
    r6i.w = bitcast<i32>(t46.w);
    // 153: add r7.xyz, -cb4[10].xyzx, cb4[14].xyzx
    let t47 = (-m.ext[10].xyz) + m.ext[14].xyz;
    r7i.x = bitcast<i32>(t47.x);
    r7i.y = bitcast<i32>(t47.y);
    r7i.z = bitcast<i32>(t47.z);
    // 154: mad r7.xyz, r6.x, r7.xyzx, cb4[10].xyzx
    let t48 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.x), bitcast<f32>(r6i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + m.ext[10].xyz;
    r7i.x = bitcast<i32>(t48.x);
    r7i.y = bitcast<i32>(t48.y);
    r7i.z = bitcast<i32>(t48.z);
    // 155: add r8.xyz, -r7.xyzx, cb4[7].xyzx
    let t49 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + m.ext[7].xyz;
    r8i.x = bitcast<i32>(t49.x);
    r8i.y = bitcast<i32>(t49.y);
    r8i.z = bitcast<i32>(t49.z);
    // 156: mad r6.xyw, r6.y, r8.xyxz, r7.xyxz
    let t50 = vec3<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.y), bitcast<f32>(r6i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r6i.x = bitcast<i32>(t50.x);
    r6i.y = bitcast<i32>(t50.y);
    r6i.w = bitcast<i32>(t50.z);
    // 157: add r7.xyz, -r6.xywx, cb4[6].xyzx
    let t51 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w))) + m.ext[6].xyz;
    r7i.x = bitcast<i32>(t51.x);
    r7i.y = bitcast<i32>(t51.y);
    r7i.z = bitcast<i32>(t51.z);
    // 158: mad r6.xyz, r6.z, r7.xyzx, r6.xywx
    let t52 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.w));
    r6i.x = bitcast<i32>(t52.x);
    r6i.y = bitcast<i32>(t52.y);
    r6i.z = bitcast<i32>(t52.z);
    // 159: dp3 r4.w, r3.xyzx, r3.xyzx
    let t53 = dot(r3.xyz, r3.xyz);
    r4i.w = bitcast<i32>(t53);
    // 160: rsq r4.w, r4.w
    let t54 = inverseSqrt(bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t54);
    // 161: mul r3.xyz, r3.xyzx, r4.w
    let t55 = r3.xyz * vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w));
    r3.x = t55.x;
    r3.y = t55.y;
    r3.z = t55.z;
    // 162: mul r7.xy, r3.y, cb0[62].xyxx
    let t56 = r3.yy * ac_view_col(1).xy;
    r7i.x = bitcast<i32>(t56.x);
    r7i.y = bitcast<i32>(t56.y);
    // 163: mad r7.xy, cb0[61].xyxx, r3.x, r7.xyxx
    let t57 = ac_view_col(0).xy * r3.xx + vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y));
    r7i.x = bitcast<i32>(t57.x);
    r7i.y = bitcast<i32>(t57.y);
    // 164: mad r7.xy, cb0[63].xyxx, r3.z, r7.xyxx
    let t58 = ac_view_col(2).xy * r3.zz + vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y));
    r7i.x = bitcast<i32>(t58.x);
    r7i.y = bitcast<i32>(t58.y);
    // 165: mad r7.xy, r7.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t59 = vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r7i.x = bitcast<i32>(t59.x);
    r7i.y = bitcast<i32>(t59.y);
    // 166: sample r8.xyzw, r7.xyxx, t4.xyzw, s6
    let t60 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)), vec4<f32>(0.0)).xyzw;
    r8i.x = bitcast<i32>(t60.x);
    r8i.y = bitcast<i32>(t60.y);
    r8i.z = bitcast<i32>(t60.z);
    r8.w = t60.w;
    // 167: sample r9.xyzw, r7.xyxx, t5.xyzw, s7
    let t61 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)), vec4<f32>(0.0)).xyzw;
    r9i.x = bitcast<i32>(t61.x);
    r9i.y = bitcast<i32>(t61.y);
    r9.z = t61.z;
    r9i.w = bitcast<i32>(t61.w);
    // 168: sample r7.xyzw, r7.xyxx, t6.xyzw, s8
    let t62 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t62.x);
    r7i.y = bitcast<i32>(t62.y);
    r7i.z = bitcast<i32>(t62.z);
    r7.w = t62.w;
    // 169: ne r4.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[20].y
    r4i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[20].y);
    // 170: mul r6.xyz, r5.xyzx, r6.xyzx
    let t63 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t63.x);
    r6i.y = bitcast<i32>(t63.y);
    r6i.z = bitcast<i32>(t63.z);
    // 171: movc r5.xyz, r4.w, r6.xyzx, r5.xyzx
    let t64 = select(r5i.xyz, r6i.xyz, (r4i.www != vec3<i32>(0i)));
    r5i.x = t64.x;
    r5i.y = t64.y;
    r5i.z = t64.z;
    // 172: mad r6.xy, v3.xyxx, cb4[5].xyxx, cb4[5].zwzz
    let t65 = v3.xy * m.ext[5].xy + m.ext[5].zw;
    r6i.x = bitcast<i32>(t65.x);
    r6i.y = bitcast<i32>(t65.y);
    // 173: sample r6.xyzw, r6.xyxx, t7.xyzw, s9
    let t66 = ac_sample(over4_tex, 8u, vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)), vec4<f32>(1.0)).xyzw;
    r6i.x = bitcast<i32>(t66.x);
    r6i.y = bitcast<i32>(t66.y);
    r6i.z = bitcast<i32>(t66.z);
    r6i.w = bitcast<i32>(t66.w);
    // 174: mul r4.w, r6.x, cb4[20].x
    let t67 = bitcast<f32>(r6i.x) * m.ext[20].x;
    r4i.w = bitcast<i32>(t67);
    // 175: mul_sat r4.w, r7.w, r4.w
    let t68 = saturate(r7.w * bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t68);
    // 176: lt r10.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t69 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r10i.x = t69.x;
    r10i.y = t69.y;
    r10i.z = t69.z;
    // 177: mad r11.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t70 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r11i.x = bitcast<i32>(t70.x);
    r11i.y = bitcast<i32>(t70.y);
    r11i.z = bitcast<i32>(t70.z);
    // 178: add r11.xyz, r11.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t71 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r11i.x = bitcast<i32>(t71.x);
    r11i.y = bitcast<i32>(t71.y);
    r11i.z = bitcast<i32>(t71.z);
    // 179: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t72 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t72.x);
    r7i.y = bitcast<i32>(t72.y);
    r7i.z = bitcast<i32>(t72.z);
    // 180: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t73 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r7i.x = bitcast<i32>(t73.x);
    r7i.y = bitcast<i32>(t73.y);
    r7i.z = bitcast<i32>(t73.z);
    // 181: movc r7.xyz, r10.xyzx, r11.xyzx, r7.xyzx
    let t74 = select(r7i.xyz, r11i.xyz, (r10i.xyz != vec3<i32>(0i)));
    r7i.x = t74.x;
    r7i.y = t74.y;
    r7i.z = t74.z;
    // 182: add r7.xyz, -r5.xyzx, r7.xyzx
    let t75 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t75.x);
    r7i.y = bitcast<i32>(t75.y);
    r7i.z = bitcast<i32>(t75.z);
    // 183: mad_sat r5.xyz, r4.w, r7.xyzx, r5.xyzx
    let t76 = saturate(vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = bitcast<i32>(t76.x);
    r5i.y = bitcast<i32>(t76.y);
    r5i.z = bitcast<i32>(t76.z);
    // 184: mul r6.xy, r6.yzyy, cb4[19].wzww
    let t77 = vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * m.ext[19].wz;
    r6i.x = bitcast<i32>(t77.x);
    r6i.y = bitcast<i32>(t77.y);
    // 185: mul_sat r4.w, r9.w, r6.x
    let t78 = saturate(bitcast<f32>(r9i.w) * bitcast<f32>(r6i.x));
    r4i.w = bitcast<i32>(t78);
    // 186: lt r6.xzw, l(5.00000000e-01, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), r9.xxyz
    let t79 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z));
    r6i.x = t79.x;
    r6i.z = t79.y;
    r6i.w = t79.z;
    // 187: mad r7.xyz, r9.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t80 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r7i.x = bitcast<i32>(t80.x);
    r7i.y = bitcast<i32>(t80.y);
    r7i.z = bitcast<i32>(t80.z);
    // 188: add r7.xyz, r7.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t81 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r7i.x = bitcast<i32>(t81.x);
    r7i.y = bitcast<i32>(t81.y);
    r7i.z = bitcast<i32>(t81.z);
    // 189: add r9.xyz, r9.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t82 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z) + vec3<f32>(-0.5, -0.5, -0.5);
    r9i.x = bitcast<i32>(t82.x);
    r9i.y = bitcast<i32>(t82.y);
    r9.z = t82.z;
    // 190: mad r9.xyz, r9.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t83 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r9i.x = bitcast<i32>(t83.x);
    r9i.y = bitcast<i32>(t83.y);
    r9.z = t83.z;
    // 191: movc r6.xzw, r6.xxzw, r7.xxyz, r9.xxyz
    let t84 = select(vec3<i32>(r9i.x, r9i.y, bitcast<i32>(r9.z)), r7i.xyz, (r6i.xzw != vec3<i32>(0i)));
    r6i.x = t84.x;
    r6i.z = t84.y;
    r6i.w = t84.z;
    // 192: add r6.xzw, -r5.xxyz, r6.xxzw
    let t85 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w));
    r6i.x = bitcast<i32>(t85.x);
    r6i.z = bitcast<i32>(t85.y);
    r6i.w = bitcast<i32>(t85.z);
    // 193: mad_sat r5.xyz, r4.w, r6.xzwx, r5.xyzx
    let t86 = saturate(vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = bitcast<i32>(t86.x);
    r5i.y = bitcast<i32>(t86.y);
    r5i.z = bitcast<i32>(t86.z);
    // 194: mul_sat r4.w, r8.w, r6.y
    let t87 = saturate(r8.w * bitcast<f32>(r6i.y));
    r4i.w = bitcast<i32>(t87);
    // 195: lt r6.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t88 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r6i.x = t88.x;
    r6i.y = t88.y;
    r6i.z = t88.z;
    // 196: mad r7.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t89 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r7i.x = bitcast<i32>(t89.x);
    r7i.y = bitcast<i32>(t89.y);
    r7i.z = bitcast<i32>(t89.z);
    // 197: add r7.xyz, r7.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t90 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r7i.x = bitcast<i32>(t90.x);
    r7i.y = bitcast<i32>(t90.y);
    r7i.z = bitcast<i32>(t90.z);
    // 198: add r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t91 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r8i.x = bitcast<i32>(t91.x);
    r8i.y = bitcast<i32>(t91.y);
    r8i.z = bitcast<i32>(t91.z);
    // 199: mad r8.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t92 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r8i.x = bitcast<i32>(t92.x);
    r8i.y = bitcast<i32>(t92.y);
    r8i.z = bitcast<i32>(t92.z);
    // 200: movc r6.xyz, r6.xyzx, r7.xyzx, r8.xyzx
    let t93 = select(r8i.xyz, r7i.xyz, (r6i.xyz != vec3<i32>(0i)));
    r6i.x = t93.x;
    r6i.y = t93.y;
    r6i.z = t93.z;
    // 201: add r6.xyz, -r5.xyzx, r6.xyzx
    let t94 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t94.x);
    r6i.y = bitcast<i32>(t94.y);
    r6i.z = bitcast<i32>(t94.z);
    // 202: mad r5.xyz, r4.w, r6.xyzx, r5.xyzx
    let t95 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t95.x);
    r5i.y = bitcast<i32>(t95.y);
    r5i.z = bitcast<i32>(t95.z);
    // 203: max r5.xyz, r5.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t96 = max(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r5i.x = bitcast<i32>(t96.x);
    r5i.y = bitcast<i32>(t96.y);
    r5i.z = bitcast<i32>(t96.z);
    // 204: min r6.xyz, r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t97 = min(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(1.0, 1.0, 1.0));
    r6i.x = bitcast<i32>(t97.x);
    r6i.y = bitcast<i32>(t97.y);
    r6i.z = bitcast<i32>(t97.z);
    // 205: min r5.xyz, r5.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t98 = min(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r5i.x = bitcast<i32>(t98.x);
    r5i.y = bitcast<i32>(t98.y);
    r5i.z = bitcast<i32>(t98.z);
    // 206: and r4.w, v9.x, l(1065353216)
    r4i.w = select(0i, -1i, front) & 1065353216i;
    // 207: max r6.w, r1.w, l(0.00000000e+00)
    let t99 = max(r1.w, 0.0);
    r6i.w = bitcast<i32>(t99);
    // 208: dp3 r7.x, cb0[5].xyzx, cb0[5].xyzx
    let t100 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r7i.x = bitcast<i32>(t100);
    // 209: max r7.x, r7.x, l(1.17549435e-38)
    let t101 = max(bitcast<f32>(r7i.x), 1.1754944e-38);
    r7i.x = bitcast<i32>(t101);
    // 210: rsq r7.x, r7.x
    let t102 = inverseSqrt(bitcast<f32>(r7i.x));
    r7i.x = bitcast<i32>(t102);
    // 211: mul r7.xyz, r7.x, cb0[5].xyzx
    let t103 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r7i.x = bitcast<i32>(t103.x);
    r7i.y = bitcast<i32>(t103.y);
    r7i.z = bitcast<i32>(t103.z);
    // 212: dp3 r7.x, r7.xyzx, r3.xyzx
    let t104 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), r3.xyz);
    r7i.x = bitcast<i32>(t104);
    // 213: mov_sat r7.y, r7.x
    let t105 = saturate(bitcast<f32>(r7i.x));
    r7i.y = bitcast<i32>(t105);
    // 214: mad r1.w, -r1.w, cb4[4].z, l(1.00000000e+00)
    r1.w = (-r1.w) * m.ext[4].z + 1.0;
    // 215: mul_sat r7.y, r1.w, r7.y
    let t106 = saturate(r1.w * bitcast<f32>(r7i.y));
    r7i.y = bitcast<i32>(t106);
    // 216: sample r8.xyzw, r7.y, t8.xyzw, s10
    let t107 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)), 0.0).xyzw;
    r8i.x = bitcast<i32>(t107.x);
    r8i.y = bitcast<i32>(t107.y);
    r8i.z = bitcast<i32>(t107.z);
    r8.w = t107.w;
    // 217: mad r7.x, r7.x, l(8.00000012e-01), r3.y
    let t108 = bitcast<f32>(r7i.x) * 0.8 + r3.y;
    r7i.x = bitcast<i32>(t108);
    // 218: mad_sat r7.x, r7.x, l(5.00000000e-01), l(3.00000012e-01)
    let t109 = saturate(bitcast<f32>(r7i.x) * 0.5 + 0.3);
    r7i.x = bitcast<i32>(t109);
    // 219: mul_sat r1.w, r1.w, r7.x
    r1.w = saturate(r1.w * bitcast<f32>(r7i.x));
    // 220: sample r7.xyzw, r1.w, t8.xyzw, s10
    let t110 = textureSampleLevel(lamp_tex, ramp_samp, r1.ww, 0.0).xyzw;
    r7i.x = bitcast<i32>(t110.x);
    r7i.y = bitcast<i32>(t110.y);
    r7i.z = bitcast<i32>(t110.z);
    r7.w = t110.w;
    // 221: mul r1.w, r8.y, cb4[4].x
    r1.w = bitcast<f32>(r8i.y) * m.ext[4].x;
    // 222: mul r7.x, r7.z, cb4[18].w
    let t111 = bitcast<f32>(r7i.z) * m.ext[18].w;
    r7i.x = bitcast<i32>(t111);
    // 223: mul r7.x, r7.x, cb4[4].y
    let t112 = bitcast<f32>(r7i.x) * m.ext[4].y;
    r7i.x = bitcast<i32>(t112);
    // 224: max r1.w, r1.w, r7.x
    r1.w = max(r1.w, bitcast<f32>(r7i.x));
    // 225: mad r1.w, r6.w, cb4[4].w, r1.w
    r1.w = bitcast<f32>(r6i.w) * m.ext[4].w + r1.w;
    // 226: add r7.x, -r1.w, l(1.00000000e+00)
    let t113 = (-r1.w) + 1.0;
    r7i.x = bitcast<i32>(t113);
    // 227: mad r0.w, r0.w, r7.x, l(-1.00000000e+00)
    let t114 = bitcast<f32>(r0i.w) * bitcast<f32>(r7i.x) + -1.0;
    r0i.w = bitcast<i32>(t114);
    // 228: mad r0.w, cb4[18].z, r0.w, l(1.00000000e+00)
    let t115 = m.ext[18].z * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t115);
    // 229: min r7.x, cb0[10].x, cb2[11].y
    let t116 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r7i.x = bitcast<i32>(t116);
    // 230: ftoi r7.x, r7.x
    r7i.x = i32(bitcast<f32>(r7i.x));
    // 231: mov r7.yzw, l(0, 0, 0, 0)
    let t117 = vec3<i32>(0i, 0i, 0i);
    r7i.y = t117.x;
    r7i.z = t117.y;
    r7.w = bitcast<f32>(t117.z);
    // 232: mov r8.x, l(0)
    r8i.x = 0i;
    // 233: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 234: uge r8.y, r8.x, r7.x
        r8i.y = select(i32(0i), i32(-1i), bitcast<u32>(r8i.x) >= bitcast<u32>(r7i.x));
        // 235: breakp_nz r8.y
        if (r8i.y != 0i) { break; }
        // 236: ushr r8.y, r8.x, l(2)
        r8i.y = bitcast<i32>(bitcast<u32>(r8i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 237: and r8.z, r8.x, l(3)
        r8i.z = r8i.x & 3i;
        // 238: dp4 r8.y, cb2[r8.y + 12].xyzw, icb[r8.z + 0].xyzw
        let t118 = dot(ac_per_draw(r8i.y + 12).xyzw, lif_socks_icb[r8i.z + 0].xyzw);
        r8i.y = bitcast<i32>(t118);
        // 239: ftoi r8.y, r8.y
        r8i.y = i32(bitcast<f32>(r8i.y));
        // 240: mad r9.xyz, -v1.xyzx, cb1[r8.y + 0].w, cb1[r8.y + 0].xyzx
        let t119 = (-v1.xyz) * ac_add_light(i, r8i.y, 0).www + ac_add_light(i, r8i.y, 0).xyz;
        r9i.x = bitcast<i32>(t119.x);
        r9i.y = bitcast<i32>(t119.y);
        r9.z = t119.z;
        // 241: dp3 r8.z, r9.xyzx, r9.xyzx
        let t120 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z));
        r8i.z = bitcast<i32>(t120);
        // 242: max r8.z, r8.z, l(6.10351563e-05)
        let t121 = max(bitcast<f32>(r8i.z), 6.1035156e-5);
        r8i.z = bitcast<i32>(t121);
        // 243: rsq r8.w, r8.z
        r8.w = inverseSqrt(bitcast<f32>(r8i.z));
        // 244: mul r9.xyz, r8.w, r9.xyzx
        let t122 = r8.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z);
        r9i.x = bitcast<i32>(t122.x);
        r9i.y = bitcast<i32>(t122.y);
        r9.z = t122.z;
        // 245: div r8.w, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00), r8.z
        r8.w = 1.0 / bitcast<f32>(r8i.z);
        // 246: mul r8.z, r8.z, cb1[r8.y + 512].x
        let t123 = bitcast<f32>(r8i.z) * ac_add_light(i, r8i.y, 512).x;
        r8i.z = bitcast<i32>(t123);
        // 247: mad r8.z, -r8.z, r8.z, l(1.00000000e+00)
        let t124 = (-bitcast<f32>(r8i.z)) * bitcast<f32>(r8i.z) + 1.0;
        r8i.z = bitcast<i32>(t124);
        // 248: max r8.z, r8.z, l(0.00000000e+00)
        let t125 = max(bitcast<f32>(r8i.z), 0.0);
        r8i.z = bitcast<i32>(t125);
        // 249: mul r8.z, r8.z, r8.z
        let t126 = bitcast<f32>(r8i.z) * bitcast<f32>(r8i.z);
        r8i.z = bitcast<i32>(t126);
        // 250: mul r8.z, r8.z, r8.w
        let t127 = bitcast<f32>(r8i.z) * r8.w;
        r8i.z = bitcast<i32>(t127);
        // 251: dp3 r8.w, cb1[r8.y + 768].xyzx, r9.xyzx
        r8.w = dot(ac_add_light(i, r8i.y, 768).xyz, vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z));
        // 252: mad_sat r8.w, r8.w, cb1[r8.y + 512].z, cb1[r8.y + 512].w
        r8.w = saturate(r8.w * ac_add_light(i, r8i.y, 512).z + ac_add_light(i, r8i.y, 512).w);
        // 253: mul r8.w, r8.w, r8.w
        r8.w = r8.w * r8.w;
        // 254: mul r8.z, r8.w, r8.z
        let t128 = r8.w * bitcast<f32>(r8i.z);
        r8i.z = bitcast<i32>(t128);
        // 255: mul r8.yzw, r8.z, cb1[r8.y + 256].xxyz
        let t129 = vec3<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.z), bitcast<f32>(r8i.z)) * ac_add_light(i, r8i.y, 256).xyz;
        r8i.y = bitcast<i32>(t129.x);
        r8i.z = bitcast<i32>(t129.y);
        r8.w = t129.z;
        // 256: dp3_sat r9.x, r3.xyzx, r9.xyzx
        let t130 = saturate(dot(r3.xyz, vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z)));
        r9i.x = bitcast<i32>(t130);
        // 257: mad r7.yzw, r8.yyzw, r9.x, r7.yyzw
        let t131 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), r8.w) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x)) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w);
        r7i.y = bitcast<i32>(t131.x);
        r7i.z = bitcast<i32>(t131.y);
        r7.w = t131.z;
        // 258: iadd r8.x, r8.x, l(1)
        r8i.x = r8i.x + 1i;
        // 259: endloop
    }
    // 260: mad r2.y, r2.y, l(9.90000000e+01), l(1.00000000e+00)
    let t132 = bitcast<f32>(r2i.y) * 99.0 + 1.0;
    r2i.y = bitcast<i32>(t132);
    // 261: max r3.xyz, r7.yzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t133 = max(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w), vec3<f32>(0.0, 0.0, 0.0));
    r3.x = t133.x;
    r3.y = t133.y;
    r3.z = t133.z;
    // 262: min r3.xyz, r2.y, r3.xyzx
    let t134 = min(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)), r3.xyz);
    r3.x = t134.x;
    r3.y = t134.y;
    r3.z = t134.z;
    // 263: mad r2.y, cb2[11].z, r3.w, l(-6.99999988e-01)
    let t135 = vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z * r3.w + -0.7;
    r2i.y = bitcast<i32>(t135);
    // 264: mul_sat r2.y, r2.y, l(-2.50000024e+00)
    let t136 = saturate(bitcast<f32>(r2i.y) * -2.5000002);
    r2i.y = bitcast<i32>(t136);
    // 265: mad r3.w, r2.y, l(-2.00000000e+00), l(3.00000000e+00)
    r3.w = bitcast<f32>(r2i.y) * -2.0 + 3.0;
    // 266: mul r2.y, r2.y, r2.y
    let t137 = bitcast<f32>(r2i.y) * bitcast<f32>(r2i.y);
    r2i.y = bitcast<i32>(t137);
    // 267: mul_sat r6.w, r6.w, cb4[18].y
    let t138 = saturate(bitcast<f32>(r6i.w) * m.ext[18].y);
    r6i.w = bitcast<i32>(t138);
    // 268: mad_sat r1.w, r3.w, r2.y, r1.w
    r1.w = saturate(r3.w * bitcast<f32>(r2i.y) + r1.w);
    // 269: add r2.y, cb0[6].y, cb0[6].x
    let t139 = ac_light_color().y + ac_light_color().x;
    r2i.y = bitcast<i32>(t139);
    // 270: add r2.y, r2.y, cb0[6].z
    let t140 = bitcast<f32>(r2i.y) + ac_light_color().z;
    r2i.y = bitcast<i32>(t140);
    // 271: mad_sat r3.w, -r2.y, l(3.33333343e-01), l(1.00000000e+00)
    r3.w = saturate((-bitcast<f32>(r2i.y)) * 0.33333334 + 1.0);
    // 272: dp3 r7.x, cb0[6].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t141 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r7i.x = bitcast<i32>(t141);
    // 273: max r7.x, r7.x, l(1.00000000e+00)
    let t142 = max(bitcast<f32>(r7i.x), 1.0);
    r7i.x = bitcast<i32>(t142);
    // 274: min r7.x, r7.x, l(9.90000000e+01)
    let t143 = min(bitcast<f32>(r7i.x), 99.0);
    r7i.x = bitcast<i32>(t143);
    // 275: add r7.y, r4.y, r4.x
    let t144 = r4.y + r4.x;
    r7i.y = bitcast<i32>(t144);
    // 276: add r7.y, r4.z, r7.y
    let t145 = r4.z + bitcast<f32>(r7i.y);
    r7i.y = bitcast<i32>(t145);
    // 277: mad r7.y, r7.y, l(-1.00000009e-01), l(5.00000000e-01)
    let t146 = bitcast<f32>(r7i.y) * -0.10000001 + 0.5;
    r7i.y = bitcast<i32>(t146);
    // 278: mad r7.y, cb4[18].w, l(3.99999976e-01), r7.y
    let t147 = m.ext[18].w * 0.39999998 + bitcast<f32>(r7i.y);
    r7i.y = bitcast<i32>(t147);
    // 279: add r7.z, -r7.y, cb4[18].w
    let t148 = (-bitcast<f32>(r7i.y)) + m.ext[18].w;
    r7i.z = bitcast<i32>(t148);
    // 280: mad r7.y, cb4[18].x, r7.z, r7.y
    let t149 = m.ext[18].x * bitcast<f32>(r7i.z) + bitcast<f32>(r7i.y);
    r7i.y = bitcast<i32>(t149);
    // 281: max r1.w, r1.w, r3.w
    r1.w = max(r1.w, r3.w);
    // 282: add r3.w, r7.x, l(-1.00000000e+00)
    r3.w = bitcast<f32>(r7i.x) + -1.0;
    // 283: mul r3.w, r3.w, l(-7.50000000e-01)
    r3.w = r3.w * -0.75;
    // 284: mad r1.w, r1.w, r7.x, r3.w
    r1.w = r1.w * bitcast<f32>(r7i.x) + r3.w;
    // 285: mul_sat r1.w, r7.y, r1.w
    r1.w = saturate(bitcast<f32>(r7i.y) * r1.w);
    // 286: mad r7.xyz, cb0[6].xyzx, l(7.50000000e-01, 7.50000000e-01, 7.50000000e-01, 0.00000000e+00), l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t150 = ac_light_color().xyz * vec3<f32>(0.75, 0.75, 0.75) + vec3<f32>(0.25, 0.25, 0.25);
    r7i.x = bitcast<i32>(t150.x);
    r7i.y = bitcast<i32>(t150.y);
    r7i.z = bitcast<i32>(t150.z);
    // 287: dp3 r3.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.w = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 288: mad r2.y, r2.y, l(3.33333343e-01), l(-1.00000000e+00)
    let t151 = bitcast<f32>(r2i.y) * 0.33333334 + -1.0;
    r2i.y = bitcast<i32>(t151);
    // 289: mul r2.y, r2.y, l(-2.50000000e-01)
    let t152 = bitcast<f32>(r2i.y) * -0.25;
    r2i.y = bitcast<i32>(t152);
    // 290: add r8.xyz, -r7.xyzx, r3.w
    let t153 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + r3.www;
    r8i.x = bitcast<i32>(t153.x);
    r8i.y = bitcast<i32>(t153.y);
    r8i.z = bitcast<i32>(t153.z);
    // 291: mad r8.xyz, r2.y, r8.xyzx, r7.xyzx
    let t154 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r8i.x = bitcast<i32>(t154.x);
    r8i.y = bitcast<i32>(t154.y);
    r8i.z = bitcast<i32>(t154.z);
    // 292: mov_sat r7.xyz, r7.xyzx
    let t155 = saturate(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r7i.x = bitcast<i32>(t155.x);
    r7i.y = bitcast<i32>(t155.y);
    r7i.z = bitcast<i32>(t155.z);
    // 293: ge r2.y, r6.y, r6.z
    r2i.y = select(i32(0i), i32(-1i), bitcast<f32>(r6i.y) >= bitcast<f32>(r6i.z));
    // 294: and r2.y, r2.y, l(1065353216)
    r2i.y = r2i.y & 1065353216i;
    // 295: mov r9.xy, r6.zyzz
    let t156 = r6i.zy;
    r9i.x = t156.x;
    r9i.y = t156.y;
    // 296: mov r9.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t157 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r9.z = bitcast<f32>(t157.x);
    r9i.w = t157.y;
    // 297: add r10.xy, r6.yzyy, -r9.xyxx
    let t158 = vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + (-vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)));
    r10i.x = bitcast<i32>(t158.x);
    r10i.y = bitcast<i32>(t158.y);
    // 298: mov r10.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t159 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r10i.z = t159.x;
    r10i.w = t159.y;
    // 299: mad r9.xyzw, r2.y, r10.xyzw, r9.xyzw
    let t160 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z, bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t160.x);
    r9i.y = bitcast<i32>(t160.y);
    r9.z = t160.z;
    r9i.w = bitcast<i32>(t160.w);
    // 300: ge r2.y, r6.x, r9.x
    r2i.y = select(i32(0i), i32(-1i), bitcast<f32>(r6i.x) >= bitcast<f32>(r9i.x));
    // 301: and r2.y, r2.y, l(1065353216)
    r2i.y = r2i.y & 1065353216i;
    // 302: mov r10.xyz, r9.xywx
    let t161 = r9i.xyw;
    r10i.x = t161.x;
    r10i.y = t161.y;
    r10i.z = t161.z;
    // 303: mov r10.w, r6.x
    r10i.w = r6i.x;
    // 304: mov r9.xyw, r10.wywx
    let t162 = r10i.wyx;
    r9i.x = t162.x;
    r9i.y = t162.y;
    r9i.w = t162.z;
    // 305: add r9.xyzw, -r10.xyzw, r9.xyzw
    let t163 = (-vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w))) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z, bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t163.x);
    r9i.y = bitcast<i32>(t163.y);
    r9.z = t163.z;
    r9i.w = bitcast<i32>(t163.w);
    // 306: mad r9.xyzw, r2.y, r9.xyzw, r10.xyzw
    let t164 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z, bitcast<f32>(r9i.w)) + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r9i.x = bitcast<i32>(t164.x);
    r9i.y = bitcast<i32>(t164.y);
    r9.z = t164.z;
    r9i.w = bitcast<i32>(t164.w);
    // 307: min r2.y, r9.y, r9.w
    let t165 = min(bitcast<f32>(r9i.y), bitcast<f32>(r9i.w));
    r2i.y = bitcast<i32>(t165);
    // 308: add r2.y, -r2.y, r9.x
    let t166 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r9i.x);
    r2i.y = bitcast<i32>(t166);
    // 309: add r3.w, -r9.y, r9.w
    r3.w = (-bitcast<f32>(r9i.y)) + bitcast<f32>(r9i.w);
    // 310: mad r7.w, r2.y, l(6.00000000e+00), l(1.00000001e-10)
    r7.w = bitcast<f32>(r2i.y) * 6.0 + 1.0e-10;
    // 311: div r3.w, r3.w, r7.w
    r3.w = r3.w / r7.w;
    // 312: add r3.w, r3.w, r9.z
    r3.w = r3.w + r9.z;
    // 313: add r7.w, r9.x, l(1.00000001e-10)
    r7.w = bitcast<f32>(r9i.x) + 1.0e-10;
    // 314: div r2.y, r2.y, r7.w
    let t167 = bitcast<f32>(r2i.y) / r7.w;
    r2i.y = bitcast<i32>(t167);
    // 315: sqrt r7.w, r2.y
    r7.w = sqrt(bitcast<f32>(r2i.y));
    // 316: mul r8.w, r9.x, l(9.90000010e-01)
    r8.w = bitcast<f32>(r9i.x) * 0.99;
    // 317: mad r9.x, r9.x, l(-2.00000000e+00), r7.w
    let t168 = bitcast<f32>(r9i.x) * -2.0 + r7.w;
    r9i.x = bitcast<i32>(t168);
    // 318: add r9.x, r9.x, l(2.00000000e+00)
    let t169 = bitcast<f32>(r9i.x) + 2.0;
    r9i.x = bitcast<i32>(t169);
    // 319: min r9.x, r9.x, l(8.99999976e-01)
    let t170 = min(bitcast<f32>(r9i.x), 0.9);
    r9i.x = bitcast<i32>(t170);
    // 320: add r2.y, -r2.y, l(1.00000000e+00)
    let t171 = (-bitcast<f32>(r2i.y)) + 1.0;
    r2i.y = bitcast<i32>(t171);
    // 321: sqrt r2.y, r2.y
    let t172 = sqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t172);
    // 322: mul r2.y, r2.y, r8.w
    let t173 = bitcast<f32>(r2i.y) * r8.w;
    r2i.y = bitcast<i32>(t173);
    // 323: add r9.yzw, |r3.w|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t174 = abs(r3.www) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r9i.y = bitcast<i32>(t174.x);
    r9.z = t174.y;
    r9i.w = bitcast<i32>(t174.z);
    // 324: frc r9.yzw, r9.yyzw
    let t175 = fract(vec3<f32>(bitcast<f32>(r9i.y), r9.z, bitcast<f32>(r9i.w)));
    r9i.y = bitcast<i32>(t175.x);
    r9.z = t175.y;
    r9i.w = bitcast<i32>(t175.z);
    // 325: mad r9.yzw, r9.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t176 = vec3<f32>(bitcast<f32>(r9i.y), r9.z, bitcast<f32>(r9i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r9i.y = bitcast<i32>(t176.x);
    r9.z = t176.y;
    r9i.w = bitcast<i32>(t176.z);
    // 326: add_sat r9.yzw, |r9.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t177 = saturate(abs(vec3<f32>(bitcast<f32>(r9i.y), r9.z, bitcast<f32>(r9i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r9i.y = bitcast<i32>(t177.x);
    r9.z = t177.y;
    r9i.w = bitcast<i32>(t177.z);
    // 327: add r9.yzw, r9.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t178 = vec3<f32>(bitcast<f32>(r9i.y), r9.z, bitcast<f32>(r9i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.y = bitcast<i32>(t178.x);
    r9.z = t178.y;
    r9i.w = bitcast<i32>(t178.z);
    // 328: mad r9.xyz, r9.x, r9.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t179 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x)) * vec3<f32>(bitcast<f32>(r9i.y), r9.z, bitcast<f32>(r9i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t179.x);
    r9i.y = bitcast<i32>(t179.y);
    r9.z = t179.z;
    // 329: mul r10.xyz, r2.y, r9.xyzx
    let t180 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z);
    r10i.x = bitcast<i32>(t180.x);
    r10i.y = bitcast<i32>(t180.y);
    r10i.z = bitcast<i32>(t180.z);
    // 330: dp3 r3.w, r6.xyzx, l(6.42824322e-02, 2.57129729e-01, 9.64236498e-01, 0.00000000e+00)
    r3.w = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(0.06428243, 0.25712973, 0.9642365));
    // 331: add r6.x, -r7.w, l(1.00000000e+00)
    let t181 = (-r7.w) + 1.0;
    r6i.x = bitcast<i32>(t181);
    // 332: mad_sat r3.w, r3.w, l(1.00000000e+01), l(-7.50000000e+00)
    r3.w = saturate(r3.w * 10.0 + -7.5);
    // 333: add_sat r3.w, r3.w, r6.x
    r3.w = saturate(r3.w + bitcast<f32>(r6i.x));
    // 334: mad r6.xyz, -r2.y, r9.xyzx, l(9.53074992e-02, 4.13035095e-01, 1.00000000e+00, 0.00000000e+00)
    let t182 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z) + vec3<f32>(0.0953075, 0.4130351, 1.0);
    r6i.x = bitcast<i32>(t182.x);
    r6i.y = bitcast<i32>(t182.y);
    r6i.z = bitcast<i32>(t182.z);
    // 335: mad r6.xyz, r3.w, r6.xyzx, r10.xyzx
    let t183 = r3.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r6i.x = bitcast<i32>(t183.x);
    r6i.y = bitcast<i32>(t183.y);
    r6i.z = bitcast<i32>(t183.z);
    // 336: mul r9.xyz, r6.xyzx, r7.xyzx
    let t184 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r9i.x = bitcast<i32>(t184.x);
    r9i.y = bitcast<i32>(t184.y);
    r9.z = t184.z;
    // 337: mad r10.xyz, r4.xyzx, l(6.99999988e-01, 6.99999988e-01, 6.99999988e-01, 0.00000000e+00), l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00)
    let t185 = r4.xyz * vec3<f32>(0.7, 0.7, 0.7) + vec3<f32>(0.1, 0.1, 0.1);
    r10i.x = bitcast<i32>(t185.x);
    r10i.y = bitcast<i32>(t185.y);
    r10i.z = bitcast<i32>(t185.z);
    // 338: lt r11.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r10.xyzx
    let t186 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r11i.x = t186.x;
    r11i.y = t186.y;
    r11i.z = t186.z;
    // 339: add r12.xyz, -r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t187 = (-vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t187.x;
    r12.y = t187.y;
    r12.z = t187.z;
    // 340: add r12.xyz, r12.xyzx, r12.xyzx
    let t188 = r12.xyz + r12.xyz;
    r12.x = t188.x;
    r12.y = t188.y;
    r12.z = t188.z;
    // 341: mad r6.xyz, -r7.xyzx, r6.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t189 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r6i.x = bitcast<i32>(t189.x);
    r6i.y = bitcast<i32>(t189.y);
    r6i.z = bitcast<i32>(t189.z);
    // 342: mad r6.xyz, -r12.xyzx, r6.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t190 = (-r12.xyz) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r6i.x = bitcast<i32>(t190.x);
    r6i.y = bitcast<i32>(t190.y);
    r6i.z = bitcast<i32>(t190.z);
    // 343: mul r7.xyz, r9.xyzx, r10.xyzx
    let t191 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.z) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r7i.x = bitcast<i32>(t191.x);
    r7i.y = bitcast<i32>(t191.y);
    r7i.z = bitcast<i32>(t191.z);
    // 344: add r7.xyz, r7.xyzx, r7.xyzx
    let t192 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t192.x);
    r7i.y = bitcast<i32>(t192.y);
    r7i.z = bitcast<i32>(t192.z);
    // 345: movc_sat r6.xyz, r11.xyzx, r6.xyzx, r7.xyzx
    let t193 = saturate(select(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), (r11i.xyz != vec3<i32>(0i))));
    r6i.x = bitcast<i32>(t193.x);
    r6i.y = bitcast<i32>(t193.y);
    r6i.z = bitcast<i32>(t193.z);
    // 346: add r7.xyz, -r6.xyzx, cb4[3].xyzx
    let t194 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + m.ext[3].xyz;
    r7i.x = bitcast<i32>(t194.x);
    r7i.y = bitcast<i32>(t194.y);
    r7i.z = bitcast<i32>(t194.z);
    // 347: mad r6.xyz, cb4[18].x, r7.xyzx, r6.xyzx
    let t195 = m.ext[18].xxx * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t195.x);
    r6i.y = bitcast<i32>(t195.y);
    r6i.z = bitcast<i32>(t195.z);
    // 348: mad r7.xyz, r4.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t196 = r4.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r7i.x = bitcast<i32>(t196.x);
    r7i.y = bitcast<i32>(t196.y);
    r7i.z = bitcast<i32>(t196.z);
    // 349: add r1.w, r1.w, r6.w
    r1.w = r1.w + bitcast<f32>(r6i.w);
    // 350: add r6.xyz, r6.xyzx, -r7.xyzx
    let t197 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r6i.x = bitcast<i32>(t197.x);
    r6i.y = bitcast<i32>(t197.y);
    r6i.z = bitcast<i32>(t197.z);
    // 351: mad r6.xyz, r1.w, r6.xyzx, r7.xyzx
    let t198 = r1.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r6i.x = bitcast<i32>(t198.x);
    r6i.y = bitcast<i32>(t198.y);
    r6i.z = bitcast<i32>(t198.z);
    // 352: mad r4.xyz, r4.xyzx, l(8.50000024e-01, 8.50000024e-01, 8.50000024e-01, 0.00000000e+00), l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t199 = r4.xyz * vec3<f32>(0.85, 0.85, 0.85) + vec3<f32>(0.15, 0.15, 0.15);
    r4.x = t199.x;
    r4.y = t199.y;
    r4.z = t199.z;
    // 353: mul r0.xyz, r0.xyzx, r4.xyzx
    let t200 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r4.xyz;
    r0i.x = bitcast<i32>(t200.x);
    r0i.y = bitcast<i32>(t200.y);
    r0i.z = bitcast<i32>(t200.z);
    // 354: mad r4.xyz, r5.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t201 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r4.x = t201.x;
    r4.y = t201.y;
    r4.z = t201.z;
    // 355: mul r0.xyz, r0.xyzx, r4.xyzx
    let t202 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r4.xyz;
    r0i.x = bitcast<i32>(t202.x);
    r0i.y = bitcast<i32>(t202.y);
    r0i.z = bitcast<i32>(t202.z);
    // 356: mul r0.xyz, r4.w, r0.xyzx
    let t203 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t203.x);
    r0i.y = bitcast<i32>(t203.y);
    r0i.z = bitcast<i32>(t203.z);
    // 357: mul r0.xyz, r0.xyzx, cb4[19].y
    let t204 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * m.ext[19].yyy;
    r0i.x = bitcast<i32>(t204.x);
    r0i.y = bitcast<i32>(t204.y);
    r0i.z = bitcast<i32>(t204.z);
    // 358: add r3.xyz, r3.xyzx, r6.xyzx
    let t205 = r3.xyz + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3.x = t205.x;
    r3.y = t205.y;
    r3.z = t205.z;
    // 359: mul r3.xyz, r5.xyzx, r3.xyzx
    let t206 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * r3.xyz;
    r3.x = t206.x;
    r3.y = t206.y;
    r3.z = t206.z;
    // 360: mad r0.xyz, r0.xyzx, r0.w, r3.xyzx
    let t207 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r3.xyz;
    r0i.x = bitcast<i32>(t207.x);
    r0i.y = bitcast<i32>(t207.y);
    r0i.z = bitcast<i32>(t207.z);
    // 361: mad r0.w, cb4[17].w, l(8.00000012e-01), l(2.00000003e-01)
    let t208 = m.ext[17].w * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t208);
    // 362: add r3.xyz, -r0.xyzx, cb4[2].xyzx
    let t209 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[2].xyz;
    r3.x = t209.x;
    r3.y = t209.y;
    r3.z = t209.z;
    // 363: mad r3.xyz, r0.w, r3.xyzx, r0.xyzx
    let t210 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r3.x = t210.x;
    r3.y = t210.y;
    r3.z = t210.z;
    // 364: max r3.xyz, r3.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t211 = max(r3.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r3.x = t211.x;
    r3.y = t211.y;
    r3.z = t211.z;
    // 365: min r3.xyz, r3.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t212 = min(r3.xyz, vec3<f32>(0.95, 0.95, 0.95));
    r3.x = t212.x;
    r3.y = t212.y;
    r3.z = t212.z;
    // 366: mad r0.w, r2.z, l(-3.00000012e-01), l(1.00000000e+00)
    let t213 = r2.z * -0.3 + 1.0;
    r0i.w = bitcast<i32>(t213);
    // 367: mul r0.xyz, r0.xyzx, r0.w
    let t214 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t214.x);
    r0i.y = bitcast<i32>(t214.y);
    r0i.z = bitcast<i32>(t214.z);
    // 368: mad r0.xyz, r1.xyzx, r2.w, r0.xyzx
    let t215 = r1.xyz * r2.www + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t215.x);
    r0i.y = bitcast<i32>(t215.y);
    r0i.z = bitcast<i32>(t215.z);
    // 369: add r1.xyz, -r3.xyzx, r0.xyzx
    let t216 = (-r3.xyz) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1.x = t216.x;
    r1.y = t216.y;
    r1.z = t216.z;
    // 370: mad r1.xyz, r5.w, r1.xyzx, r3.xyzx
    let t217 = r5.www * r1.xyz + r3.xyz;
    r1.x = t217.x;
    r1.y = t217.y;
    r1.z = t217.z;
    // 371: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[16].z
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[16].z);
    // 372: movc r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t218 = select(r0i.xyz, vec3<i32>(bitcast<i32>(r1.x), bitcast<i32>(r1.y), bitcast<i32>(r1.z)), (r0i.www != vec3<i32>(0i)));
    r0i.x = t218.x;
    r0i.y = t218.y;
    r0i.z = t218.z;
    // 373: mad r1.xyz, r2.x, r3.xyzx, -r0.xyzx
    let t219 = r2.xxx * r3.xyz + (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r1.x = t219.x;
    r1.y = t219.y;
    r1.z = t219.z;
    // 374: mad r0.xyz, r2.x, r1.xyzx, r0.xyzx
    let t220 = r2.xxx * r1.xyz + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t220.x);
    r0i.y = bitcast<i32>(t220.y);
    r0i.z = bitcast<i32>(t220.z);
    // 375: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t221 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t221.x);
    r0i.y = bitcast<i32>(t221.y);
    r0i.z = bitcast<i32>(t221.z);
    // 376: min o0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t222 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    o0.x = t222.x;
    o0.y = t222.y;
    o0.z = t222.z;
    // 377: div r0.xy, v8.xyxx, v8.w
    let t223 = v8.xy / v8.ww;
    r0i.x = bitcast<i32>(t223.x);
    r0i.y = bitcast<i32>(t223.y);
    // 378: mul r0.xy, r0.xyxx, cb0[18].xyxx
    let t224 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t224.x);
    r0i.y = bitcast<i32>(t224.y);
    // 379: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t225 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t225.x);
    r0i.y = bitcast<i32>(t225.y);
    // 380: ge r0.zw, r0.xxxy, -r0.xxxy
    let t226 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) >= (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))));
    r0i.z = t226.x;
    r0i.w = t226.y;
    // 381: frc r0.xy, |r0.xyxx|
    let t227 = fract(abs(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))));
    r0i.x = bitcast<i32>(t227.x);
    r0i.y = bitcast<i32>(t227.y);
    // 382: movc r0.xy, r0.zwzz, r0.xyxx, -r0.xyxx
    let t228 = select((-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), (r0i.zw != vec2<i32>(0i)));
    r0i.x = bitcast<i32>(t228.x);
    r0i.y = bitcast<i32>(t228.y);
    // 383: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t229 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t229.x);
    r0i.y = bitcast<i32>(t229.y);
    // 384: ftoi r0.xy, r0.xyxx
    let t230 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t230.x;
    r0i.y = t230.y;
    // 385: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 386: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 387: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t231 = 0.0625 * lif_socks_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t231);
    // 388: ge r0.x, cb4[17].z, r0.x
    r0i.x = select(i32(0i), i32(-1i), m.ext[17].z >= bitcast<f32>(r0i.x));
    // 389: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 390: mad r1.xyzw, v3.xyzw, cb4[1].xyxy, cb4[1].zwzw
    r1 = v3.xyzw * m.ext[1].xyxy + m.ext[1].zwzw;
    // 391: add r0.yz, -r1.xxyx, r1.zzwz
    let t232 = (-r1.xy) + r1.zw;
    r0i.y = bitcast<i32>(t232.x);
    r0i.z = bitcast<i32>(t232.y);
    // 392: mad r0.yz, cb4[17].x, r0.yyzy, r1.xxyx
    let t233 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r1.xy;
    r0i.y = bitcast<i32>(t233.x);
    r0i.z = bitcast<i32>(t233.y);
    // 393: sample r1.xyzw, r0.yzyy, t9.xyzw, s11
    r1 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    // 394: sample r2.xyzw, r0.yzyy, t10.xyzw, s12
    let t234 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    r2.x = t234.x;
    r2i.y = bitcast<i32>(t234.y);
    r2.z = t234.z;
    r2.w = t234.w;
    // 395: round_ne r0.y, cb4[17].y
    let t235 = round(m.ext[17].y);
    r0i.y = bitcast<i32>(t235);
    // 396: add r2.xyz, -r2.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t236 = (-vec3<f32>(bitcast<f32>(r2i.y), r2.x, r2.z)) + vec3<f32>(2.0, 1.0, 1.0);
    r2.x = t236.x;
    r2i.y = bitcast<i32>(t236.y);
    r2.z = t236.z;
    // 397: max r0.z, r0.y, r2.x
    let t237 = max(bitcast<f32>(r0i.y), r2.x);
    r0i.z = bitcast<i32>(t237);
    // 398: add_sat r0.z, r0.z, l(-1.00000000e+00)
    let t238 = saturate(bitcast<f32>(r0i.z) + -1.0);
    r0i.z = bitcast<i32>(t238);
    // 399: round_ne r0.w, cb4[16].w
    let t239 = round(m.ext[16].w);
    r0i.w = bitcast<i32>(t239);
    // 400: add r1.xyz, -r1.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t240 = (-r1.yzx) + vec3<f32>(2.0, 1.0, 1.0);
    r1.x = t240.x;
    r1.y = t240.y;
    r1.z = t240.z;
    // 401: max r1.x, r0.w, r1.x
    r1.x = max(bitcast<f32>(r0i.w), r1.x);
    // 402: add_sat r1.x, r1.x, l(-1.00000000e+00)
    r1.x = saturate(r1.x + -1.0);
    // 403: min r1.yz, r2.yyzy, r1.yyzy
    let t241 = min(vec2<f32>(bitcast<f32>(r2i.y), r2.z), r1.yz);
    r1.y = t241.x;
    r1.z = t241.y;
    // 404: max r0.y, r0.y, r1.y
    let t242 = max(bitcast<f32>(r0i.y), r1.y);
    r0i.y = bitcast<i32>(t242);
    // 405: min r0.y, r0.z, r0.y
    let t243 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t243);
    // 406: max r0.z, r0.w, r1.z
    let t244 = max(bitcast<f32>(r0i.w), r1.z);
    r0i.z = bitcast<i32>(t244);
    // 407: min r0.z, r1.x, r0.z
    let t245 = min(r1.x, bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t245);
    // 408: min r0.y, r0.z, r0.y
    let t246 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t246);
    // 409: mad r1.xw, cb4[20].w, l(1.79999997e-03, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03), v3.xxxy
    let t247 = m.ext[20].ww * vec2<f32>(0.0018, 0.0018) + v3.xy;
    r1.x = t247.x;
    r1.w = t247.y;
    // 410: mov r1.yz, v3.yyxy
    let t248 = v3.yx;
    r1.y = t248.x;
    r1.z = t248.y;
    // 411: sample r2.xyzw, r1.xyxx, t2.xyzw, s4
    let t249 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t249.x;
    r2i.y = bitcast<i32>(t249.y);
    r2.z = t249.z;
    r2.w = t249.w;
    // 412: sample r1.xyzw, r1.zwzz, t2.xyzw, s4
    r1 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    // 413: max r0.z, r1.w, r2.w
    let t250 = max(r1.w, r2.w);
    r0i.z = bitcast<i32>(t250);
    // 414: mad r1.xyz, cb4[20].w, l(1.79999997e-03, 1.79999997e-03, 1.79999997e-03, 0.00000000e+00), v3.xyxx
    let t251 = m.ext[20].www * vec3<f32>(0.0018, 0.0018, 0.0018) + v3.xyx;
    r1.x = t251.x;
    r1.y = t251.y;
    r1.z = t251.z;
    // 415: sample r2.xyzw, r1.xyxx, t2.xyzw, s4
    let t252 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t252.x;
    r2i.y = bitcast<i32>(t252.y);
    r2.z = t252.z;
    r2.w = t252.w;
    // 416: mad r1.w, -cb4[20].w, l(1.79999997e-03), v3.y
    r1.w = (-m.ext[20].w) * 0.0018 + v3.y;
    // 417: sample r1.xyzw, r1.zwzz, t2.xyzw, s4
    r1 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    // 418: max r0.w, r1.w, r2.w
    let t253 = max(r1.w, r2.w);
    r0i.w = bitcast<i32>(t253);
    // 419: max r0.z, r0.w, r0.z
    let t254 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t254);
    // 420: mad r1.xw, -cb4[20].w, l(1.79999997e-03, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03), v3.xxxy
    let t255 = (-m.ext[20].ww) * vec2<f32>(0.0018, 0.0018) + v3.xy;
    r1.x = t255.x;
    r1.w = t255.y;
    // 421: mov r1.yz, v3.yyxy
    let t256 = v3.yx;
    r1.y = t256.x;
    r1.z = t256.y;
    // 422: sample r2.xyzw, r1.xyxx, t2.xyzw, s4
    let t257 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t257.x;
    r2i.y = bitcast<i32>(t257.y);
    r2.z = t257.z;
    r2.w = t257.w;
    // 423: sample r1.xyzw, r1.zwzz, t2.xyzw, s4
    r1 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    // 424: max r0.w, r1.w, r2.w
    let t258 = max(r1.w, r2.w);
    r0i.w = bitcast<i32>(t258);
    // 425: mad r1.xzw, -cb4[20].w, l(1.79999997e-03, 0.00000000e+00, 1.79999997e-03, 1.79999997e-03), v3.xxxy
    let t259 = (-m.ext[20].www) * vec3<f32>(0.0018, 0.0018, 0.0018) + v3.xxy;
    r1.x = t259.x;
    r1.z = t259.y;
    r1.w = t259.z;
    // 426: mad r1.y, cb4[20].w, l(1.79999997e-03), v3.y
    r1.y = m.ext[20].w * 0.0018 + v3.y;
    // 427: sample r2.xyzw, r1.xyxx, t2.xyzw, s4
    let t260 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t260.x;
    r2i.y = bitcast<i32>(t260.y);
    r2.z = t260.z;
    r2.w = t260.w;
    // 428: sample r1.xyzw, r1.zwzz, t2.xyzw, s4
    r1 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    // 429: max r1.x, r1.w, r2.w
    r1.x = max(r1.w, r2.w);
    // 430: max r0.w, r0.w, r1.x
    let t261 = max(bitcast<f32>(r0i.w), r1.x);
    r0i.w = bitcast<i32>(t261);
    // 431: max r0.z, r0.w, r0.z
    let t262 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t262);
    // 432: mad r0.z, r0.z, l(2.00000000e+00), l(-1.45000005e+00)
    let t263 = bitcast<f32>(r0i.z) * 2.0 + -1.45;
    r0i.z = bitcast<i32>(t263);
    // 433: round_ne r0.yz, r0.yyzy
    let t264 = round(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.y = bitcast<i32>(t264.x);
    r0i.z = bitcast<i32>(t264.y);
    // 434: sample_l r1.xyzw, v3.xyxx, t2.xyzw, s4, l(0.00000000e+00)
    r1 = ac_sample_level(main_tex, 0u, v3.xy, vec4<f32>(1.0), 0.0).xyzw;
    // 435: max r0.z, r0.z, r1.w
    let t265 = max(bitcast<f32>(r0i.z), r1.w);
    r0i.z = bitcast<i32>(t265);
    // 436: mul r0.x, r0.y, r0.x
    let t266 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t266);
    // 437: min r0.x, r0.z, r0.x
    let t267 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t267);
    // 438: add r0.y, r0.x, l(-5.00000000e-01)
    let t268 = bitcast<f32>(r0i.x) + -0.5;
    r0i.y = bitcast<i32>(t268);
    // 439: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 440: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 441: mov o0.w, r0.x
    let t269 = bitcast<f32>(r0i.x);
    o0.w = t269;
    // 442: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return lif_socks(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sn = m.ext[15];
    let x = ac_sample_level(over7_tex, 11u, v.uv1 * sn.xy + sn.zw, vec4<f32>(0.0), 0.0).r * m.ext[20].z * -0.006;
    return v.pos + v.normal * min(max(x, -1.0), 0.0);
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sd = m.ext[12];
    let sn = m.ext[15];
    let lw = m.ext[20].w;
    let z = (1.0 - ac_sample_level(line_tex, 3u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0), 0.0).b) * lw * 0.0035 + 0.5;
    let d = ac_sample_level(over7_tex, 11u, v.uv1 * sn.xy + sn.zw, vec4<f32>(0.0), 0.0).r * m.ext[20].z;
    let x = d * -0.006;
    var y = min(max(x, -1.0), 0.0);
    let k = -y * (lw * -3.0 + 4.0);
    y = k * (y * 0.5 - z) + z;
    y = min(max(y * 2.0 - 1.0, -1.0), 1.0);
    return v.pos + v.normal * (y * reach + x * d);
}

// LIF/lif_main_cloth_socks, the line pass, pixel program.
const lif_socks_line_icb = array<vec4<f32>, 19>(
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
fn lif_socks_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 66: mad r1.xy, v3.xyxx, cb4[13].xyxx, cb4[13].zwzz
    let t5 = v3.xy * m.ext[13].xy + m.ext[13].zw;
    r1.x = t5.x;
    r1.y = t5.y;
    // 67: sample r1.xyzw, r1.xyxx, t0.xyzw, s1
    let t6 = ac_sample(alpha_mask_tex, 4u, r1.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyzw;
    r1.x = t6.x;
    r1.y = t6.y;
    r1.z = t6.z;
    r1i.w = bitcast<i32>(t6.w);
    // 68: mul r1.x, r1.x, r1.w
    r1.x = r1.x * bitcast<f32>(r1i.w);
    // 69: mad r1.xy, r1.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t7 = r1.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r1.x = t7.x;
    r1.y = t7.y;
    // 70: dp2 r0.w, r1.xyxx, r1.xyxx
    let t8 = dot(r1.xy, r1.xy);
    r0i.w = bitcast<i32>(t8);
    // 71: min r0.w, r0.w, l(1.00000000e+00)
    let t9 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t9);
    // 72: add r0.w, -r0.w, l(1.00000000e+00)
    let t10 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t10);
    // 73: sqrt r0.w, r0.w
    let t11 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t11);
    // 74: max r1.z, r0.w, l(1.00000002e-16)
    r1.z = max(bitcast<f32>(r0i.w), 1.0e-16);
    // 75: mov r2.x, v4.x
    r2.x = v4.x;
    // 76: mov r2.y, v6.x
    r2.y = v6.x;
    // 77: mov r2.z, v5.x
    r2.z = v5.x;
    // 78: dp3 r2.x, r2.xyzx, r1.xyzx
    r2.x = dot(r2.xyz, r1.xyz);
    // 79: mov r3.x, v4.y
    r3i.x = bitcast<i32>(v4.y);
    // 80: mov r3.y, v6.y
    r3i.y = bitcast<i32>(v6.y);
    // 81: mov r3.z, v5.y
    r3i.z = bitcast<i32>(v5.y);
    // 82: dp3 r2.y, r3.xyzx, r1.xyzx
    r2.y = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), r1.xyz);
    // 83: mov r3.x, v4.z
    r3i.x = bitcast<i32>(v4.z);
    // 84: mov r3.y, v6.z
    r3i.y = bitcast<i32>(v6.z);
    // 85: mov r3.z, v5.z
    r3i.z = bitcast<i32>(v5.z);
    // 86: dp3 r2.z, r3.xyzx, r1.xyzx
    r2.z = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), r1.xyz);
    // 87: dp3 r0.x, r2.xyzx, r0.xyzx
    let t12 = dot(r2.xyz, vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.x = bitcast<i32>(t12);
    // 88: add r0.x, -r0.x, l(1.00000000e+00)
    let t13 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t13);
    // 89: max r0.x, r0.x, l(9.99999975e-05)
    let t14 = max(bitcast<f32>(r0i.x), 0.0001);
    r0i.x = bitcast<i32>(t14);
    // 90: log r0.x, r0.x
    let t15 = log2(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t15);
    // 91: mul r0.x, r0.x, l(1.00000000e+01)
    let t16 = bitcast<f32>(r0i.x) * 10.0;
    r0i.x = bitcast<i32>(t16);
    // 92: exp r0.x, r0.x
    let t17 = exp2(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t17);
    // 93: mad r0.x, r0.x, l(1.00000000e+01), l(-5.00000000e-01)
    let t18 = bitcast<f32>(r0i.x) * 10.0 + -0.5;
    r0i.x = bitcast<i32>(t18);
    // 94: add_sat r0.x, r0.x, r0.x
    let t19 = saturate(bitcast<f32>(r0i.x) + bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t19);
    // 95: mad r0.y, r0.x, l(-2.00000000e+00), l(3.00000000e+00)
    let t20 = bitcast<f32>(r0i.x) * -2.0 + 3.0;
    r0i.y = bitcast<i32>(t20);
    // 96: mul r0.x, r0.x, r0.x
    let t21 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t21);
    // 97: mul r0.x, r0.x, r0.y
    let t22 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t22);
    // 98: min r0.x, r0.x, l(1.00000000e+00)
    let t23 = min(bitcast<f32>(r0i.x), 1.0);
    r0i.x = bitcast<i32>(t23);
    // 99: mul r0.x, r0.x, l(5.00000000e-01)
    let t24 = bitcast<f32>(r0i.x) * 0.5;
    r0i.x = bitcast<i32>(t24);
    // 100: mov_sat r0.yzw, cb0[6].xxyz
    let t25 = saturate(ac_light_color().xyz);
    r0i.y = bitcast<i32>(t25.x);
    r0i.z = bitcast<i32>(t25.y);
    r0i.w = bitcast<i32>(t25.z);
    // 101: mul r0.xyz, r0.yzwy, r0.x
    let t26 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t26.x);
    r0i.y = bitcast<i32>(t26.y);
    r0i.z = bitcast<i32>(t26.z);
    // 102: mov r2.w, l(1.00000000e+00)
    r2i.w = bitcast<i32>(1.0);
    // 103: dp4 r1.x, cb2[25].xyzw, r2.xyzw
    r1.x = dot(ac_sh(0).xyzw, vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)));
    // 104: dp4 r1.y, cb2[26].xyzw, r2.xyzw
    r1.y = dot(ac_sh(1).xyzw, vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)));
    // 105: dp4 r1.z, cb2[27].xyzw, r2.xyzw
    r1.z = dot(ac_sh(2).xyzw, vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)));
    // 106: mul r3.xyzw, r2.yzzx, r2.xyzz
    let t27 = r2.yzzx * r2.xyzz;
    r3i.x = bitcast<i32>(t27.x);
    r3i.y = bitcast<i32>(t27.y);
    r3i.z = bitcast<i32>(t27.z);
    r3i.w = bitcast<i32>(t27.w);
    // 107: dp4 r4.x, cb2[28].xyzw, r3.xyzw
    let t28 = dot(ac_sh(3).xyzw, vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r4i.x = bitcast<i32>(t28);
    // 108: dp4 r4.y, cb2[29].xyzw, r3.xyzw
    let t29 = dot(ac_sh(4).xyzw, vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r4i.y = bitcast<i32>(t29);
    // 109: dp4 r4.z, cb2[30].xyzw, r3.xyzw
    let t30 = dot(ac_sh(5).xyzw, vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)));
    r4i.z = bitcast<i32>(t30);
    // 110: mul r0.w, r2.y, r2.y
    let t31 = r2.y * r2.y;
    r0i.w = bitcast<i32>(t31);
    // 111: mad r0.w, r2.x, r2.x, -r0.w
    let t32 = r2.x * r2.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t32);
    // 112: mad r3.xyz, cb2[31].xyzx, r0.w, r4.xyzx
    let t33 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t33.x);
    r3i.y = bitcast<i32>(t33.y);
    r3i.z = bitcast<i32>(t33.z);
    // 113: add_sat r1.xyz, r1.xyzx, r3.xyzx
    let t34 = saturate(r1.xyz + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1.x = t34.x;
    r1.y = t34.y;
    r1.z = t34.z;
    // 114: sample_c_lz r0.w, v2.xyxx, t11.x, s0, v2.z
    let t35 = ac_shadow;
    r0i.w = bitcast<i32>(t35);
    // 115: add r1.w, -cb3[29].x, l(1.00000000e+00)
    let t36 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r1i.w = bitcast<i32>(t36);
    // 116: mad r0.w, r0.w, cb3[29].x, r1.w
    let t37 = bitcast<f32>(r0i.w) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t37);
    // 117: ge r1.w, l(0.00000000e+00), v2.z
    r1i.w = select(i32(0i), i32(-1i), 0.0 >= v2.z);
    // 118: ge r2.w, v2.z, l(1.00000000e+00)
    r2i.w = select(i32(0i), i32(-1i), v2.z >= 1.0);
    // 119: or r1.w, r1.w, r2.w
    r1i.w = r1i.w | r2i.w;
    // 120: movc r0.w, r1.w, l(1.00000000e+00), r0.w
    r0i.w = select(r0i.w, bitcast<i32>(1.0), (r1i.w != i32(0i)));
    // 121: mad r3.xy, v3.xyxx, cb4[11].xyxx, cb4[11].zwzz
    let t38 = v3.xy * m.ext[11].xy + m.ext[11].zw;
    r3i.x = bitcast<i32>(t38.x);
    r3i.y = bitcast<i32>(t38.y);
    // 122: sample r3.xyzw, r3.xyxx, t1.xyzw, s2
    let t39 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0)).xyzw;
    r3i.x = bitcast<i32>(t39.x);
    r3i.y = bitcast<i32>(t39.y);
    r3i.z = bitcast<i32>(t39.z);
    r3i.w = bitcast<i32>(t39.w);
    // 123: mad r4.xy, v3.xyxx, cb4[8].xyxx, cb4[8].zwzz
    let t40 = v3.xy * m.ext[8].xy + m.ext[8].zw;
    r4i.x = bitcast<i32>(t40.x);
    r4i.y = bitcast<i32>(t40.y);
    // 124: sample r4.xyzw, r4.xyxx, t2.xyzw, s3
    let t41 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(0.0)).xyzw;
    r4i.x = bitcast<i32>(t41.x);
    r4i.y = bitcast<i32>(t41.y);
    r4i.z = bitcast<i32>(t41.z);
    r4i.w = bitcast<i32>(t41.w);
    // 125: add r5.xyz, -cb4[10].xyzx, cb4[14].xyzx
    let t42 = (-m.ext[10].xyz) + m.ext[14].xyz;
    r5i.x = bitcast<i32>(t42.x);
    r5i.y = bitcast<i32>(t42.y);
    r5i.z = bitcast<i32>(t42.z);
    // 126: mad r5.xyz, r4.x, r5.xyzx, cb4[10].xyzx
    let t43 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + m.ext[10].xyz;
    r5i.x = bitcast<i32>(t43.x);
    r5i.y = bitcast<i32>(t43.y);
    r5i.z = bitcast<i32>(t43.z);
    // 127: add r6.xyz, -r5.xyzx, cb4[7].xyzx
    let t44 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + m.ext[7].xyz;
    r6.x = t44.x;
    r6.y = t44.y;
    r6.z = t44.z;
    // 128: mad r4.xyw, r4.y, r6.xyxz, r5.xyxz
    let t45 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y)) * r6.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r4i.x = bitcast<i32>(t45.x);
    r4i.y = bitcast<i32>(t45.y);
    r4i.w = bitcast<i32>(t45.z);
    // 129: add r5.xyz, -r4.xywx, cb4[6].xyzx
    let t46 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.w))) + m.ext[6].xyz;
    r5i.x = bitcast<i32>(t46.x);
    r5i.y = bitcast<i32>(t46.y);
    r5i.z = bitcast<i32>(t46.z);
    // 130: mad r4.xyz, r4.z, r5.xyzx, r4.xywx
    let t47 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.w));
    r4i.x = bitcast<i32>(t47.x);
    r4i.y = bitcast<i32>(t47.y);
    r4i.z = bitcast<i32>(t47.z);
    // 131: dp3 r1.w, r2.xyzx, r2.xyzx
    let t48 = dot(r2.xyz, r2.xyz);
    r1i.w = bitcast<i32>(t48);
    // 132: rsq r1.w, r1.w
    let t49 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t49);
    // 133: mul r2.xyz, r1.w, r2.xyzx
    let t50 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r2.xyz;
    r2.x = t50.x;
    r2.y = t50.y;
    r2.z = t50.z;
    // 134: mul r5.xy, r2.y, cb0[62].xyxx
    let t51 = r2.yy * ac_view_col(1).xy;
    r5i.x = bitcast<i32>(t51.x);
    r5i.y = bitcast<i32>(t51.y);
    // 135: mad r5.xy, cb0[61].xyxx, r2.x, r5.xyxx
    let t52 = ac_view_col(0).xy * r2.xx + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t52.x);
    r5i.y = bitcast<i32>(t52.y);
    // 136: mad r5.xy, cb0[63].xyxx, r2.z, r5.xyxx
    let t53 = ac_view_col(2).xy * r2.zz + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t53.x);
    r5i.y = bitcast<i32>(t53.y);
    // 137: mad r5.xy, r5.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t54 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r5i.x = bitcast<i32>(t54.x);
    r5i.y = bitcast<i32>(t54.y);
    // 138: sample r6.xyzw, r5.xyxx, t3.xyzw, s4
    let t55 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(0.0)).xyzw;
    r6.x = t55.x;
    r6.y = t55.y;
    r6.z = t55.z;
    r6i.w = bitcast<i32>(t55.w);
    // 139: sample r7.xyzw, r5.xyxx, t4.xyzw, s5
    let t56 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t56.x);
    r7i.y = bitcast<i32>(t56.y);
    r7.z = t56.z;
    r7i.w = bitcast<i32>(t56.w);
    // 140: sample r5.xyzw, r5.xyxx, t5.xyzw, s6
    let t57 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(0.0)).xyzw;
    r5i.x = bitcast<i32>(t57.x);
    r5i.y = bitcast<i32>(t57.y);
    r5i.z = bitcast<i32>(t57.z);
    r5i.w = bitcast<i32>(t57.w);
    // 141: ne r1.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[20].y
    r1i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[20].y);
    // 142: mul r4.xyz, r3.xyzx, r4.xyzx
    let t58 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t58.x);
    r4i.y = bitcast<i32>(t58.y);
    r4i.z = bitcast<i32>(t58.z);
    // 143: movc r3.xyz, r1.w, r4.xyzx, r3.xyzx
    let t59 = select(r3i.xyz, r4i.xyz, (r1i.www != vec3<i32>(0i)));
    r3i.x = t59.x;
    r3i.y = t59.y;
    r3i.z = t59.z;
    // 144: mad r4.xy, v3.xyxx, cb4[5].xyxx, cb4[5].zwzz
    let t60 = v3.xy * m.ext[5].xy + m.ext[5].zw;
    r4i.x = bitcast<i32>(t60.x);
    r4i.y = bitcast<i32>(t60.y);
    // 145: sample r4.xyzw, r4.xyxx, t6.xyzw, s7
    let t61 = ac_sample(over4_tex, 8u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(1.0)).xyzw;
    r4i.x = bitcast<i32>(t61.x);
    r4i.y = bitcast<i32>(t61.y);
    r4i.z = bitcast<i32>(t61.z);
    r4i.w = bitcast<i32>(t61.w);
    // 146: mul r1.w, r4.x, cb4[20].x
    let t62 = bitcast<f32>(r4i.x) * m.ext[20].x;
    r1i.w = bitcast<i32>(t62);
    // 147: mul_sat r1.w, r5.w, r1.w
    let t63 = saturate(bitcast<f32>(r5i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t63);
    // 148: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t64 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r8i.x = t64.x;
    r8i.y = t64.y;
    r8i.z = t64.z;
    // 149: mad r9.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t65 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r9i.x = bitcast<i32>(t65.x);
    r9i.y = bitcast<i32>(t65.y);
    r9i.z = bitcast<i32>(t65.z);
    // 150: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t66 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t66.x);
    r9i.y = bitcast<i32>(t66.y);
    r9i.z = bitcast<i32>(t66.z);
    // 151: add r5.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t67 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r5i.x = bitcast<i32>(t67.x);
    r5i.y = bitcast<i32>(t67.y);
    r5i.z = bitcast<i32>(t67.z);
    // 152: mad r5.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t68 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5i.x = bitcast<i32>(t68.x);
    r5i.y = bitcast<i32>(t68.y);
    r5i.z = bitcast<i32>(t68.z);
    // 153: movc r5.xyz, r8.xyzx, r9.xyzx, r5.xyzx
    let t69 = select(r5i.xyz, r9i.xyz, (r8i.xyz != vec3<i32>(0i)));
    r5i.x = t69.x;
    r5i.y = t69.y;
    r5i.z = t69.z;
    // 154: add r5.xyz, -r3.xyzx, r5.xyzx
    let t70 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t70.x);
    r5i.y = bitcast<i32>(t70.y);
    r5i.z = bitcast<i32>(t70.z);
    // 155: mad_sat r3.xyz, r1.w, r5.xyzx, r3.xyzx
    let t71 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r3i.x = bitcast<i32>(t71.x);
    r3i.y = bitcast<i32>(t71.y);
    r3i.z = bitcast<i32>(t71.z);
    // 156: mul r4.xy, r4.yzyy, cb4[19].wzww
    let t72 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * m.ext[19].wz;
    r4i.x = bitcast<i32>(t72.x);
    r4i.y = bitcast<i32>(t72.y);
    // 157: mul_sat r1.w, r7.w, r4.x
    let t73 = saturate(bitcast<f32>(r7i.w) * bitcast<f32>(r4i.x));
    r1i.w = bitcast<i32>(t73);
    // 158: lt r4.xzw, l(5.00000000e-01, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), r7.xxyz
    let t74 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z));
    r4i.x = t74.x;
    r4i.z = t74.y;
    r4i.w = t74.z;
    // 159: mad r5.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t75 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5i.x = bitcast<i32>(t75.x);
    r5i.y = bitcast<i32>(t75.y);
    r5i.z = bitcast<i32>(t75.z);
    // 160: add r5.xyz, r5.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t76 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.x = bitcast<i32>(t76.x);
    r5i.y = bitcast<i32>(t76.y);
    r5i.z = bitcast<i32>(t76.z);
    // 161: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t77 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t77.x);
    r7i.y = bitcast<i32>(t77.y);
    r7.z = t77.z;
    // 162: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t78 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r7i.x = bitcast<i32>(t78.x);
    r7i.y = bitcast<i32>(t78.y);
    r7.z = t78.z;
    // 163: movc r4.xzw, r4.xxzw, r5.xxyz, r7.xxyz
    let t79 = select(vec3<i32>(r7i.x, r7i.y, bitcast<i32>(r7.z)), r5i.xyz, (r4i.xzw != vec3<i32>(0i)));
    r4i.x = t79.x;
    r4i.z = t79.y;
    r4i.w = t79.z;
    // 164: add r4.xzw, -r3.xxyz, r4.xxzw
    let t80 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w));
    r4i.x = bitcast<i32>(t80.x);
    r4i.z = bitcast<i32>(t80.y);
    r4i.w = bitcast<i32>(t80.z);
    // 165: mad_sat r3.xyz, r1.w, r4.xzwx, r3.xyzx
    let t81 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r3i.x = bitcast<i32>(t81.x);
    r3i.y = bitcast<i32>(t81.y);
    r3i.z = bitcast<i32>(t81.z);
    // 166: mul_sat r1.w, r6.w, r4.y
    let t82 = saturate(bitcast<f32>(r6i.w) * bitcast<f32>(r4i.y));
    r1i.w = bitcast<i32>(t82);
    // 167: lt r4.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r6.xyzx
    let t83 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < r6.xyz);
    r4i.x = t83.x;
    r4i.y = t83.y;
    r4i.z = t83.z;
    // 168: mad r5.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t84 = r6.xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5i.x = bitcast<i32>(t84.x);
    r5i.y = bitcast<i32>(t84.y);
    r5i.z = bitcast<i32>(t84.z);
    // 169: add r5.xyz, r5.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t85 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.x = bitcast<i32>(t85.x);
    r5i.y = bitcast<i32>(t85.y);
    r5i.z = bitcast<i32>(t85.z);
    // 170: add r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t86 = r6.xyz + vec3<f32>(-0.5, -0.5, -0.5);
    r6.x = t86.x;
    r6.y = t86.y;
    r6.z = t86.z;
    // 171: mad r6.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t87 = r6.xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r6.x = t87.x;
    r6.y = t87.y;
    r6.z = t87.z;
    // 172: movc r4.xyz, r4.xyzx, r5.xyzx, r6.xyzx
    let t88 = select(vec3<i32>(bitcast<i32>(r6.x), bitcast<i32>(r6.y), bitcast<i32>(r6.z)), r5i.xyz, (r4i.xyz != vec3<i32>(0i)));
    r4i.x = t88.x;
    r4i.y = t88.y;
    r4i.z = t88.z;
    // 173: add r4.xyz, -r3.xyzx, r4.xyzx
    let t89 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t89.x);
    r4i.y = bitcast<i32>(t89.y);
    r4i.z = bitcast<i32>(t89.z);
    // 174: mad r3.xyz, r1.w, r4.xyzx, r3.xyzx
    let t90 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t90.x);
    r3i.y = bitcast<i32>(t90.y);
    r3i.z = bitcast<i32>(t90.z);
    // 175: max r3.xyz, r3.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t91 = max(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r3i.x = bitcast<i32>(t91.x);
    r3i.y = bitcast<i32>(t91.y);
    r3i.z = bitcast<i32>(t91.z);
    // 176: min r4.xyz, r3.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t92 = min(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(1.0, 1.0, 1.0));
    r4i.x = bitcast<i32>(t92.x);
    r4i.y = bitcast<i32>(t92.y);
    r4i.z = bitcast<i32>(t92.z);
    // 177: min r3.xyz, r3.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t93 = min(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r3i.x = bitcast<i32>(t93.x);
    r3i.y = bitcast<i32>(t93.y);
    r3i.z = bitcast<i32>(t93.z);
    // 178: and r1.w, v9.x, l(1065353216)
    r1i.w = select(0i, -1i, front) & 1065353216i;
    // 179: mad r5.xy, v3.xyxx, cb4[0].xyxx, cb4[0].zwzz
    let t94 = v3.xy * m.ext[0].xy + m.ext[0].zw;
    r5i.x = bitcast<i32>(t94.x);
    r5i.y = bitcast<i32>(t94.y);
    // 180: sample r5.xyzw, r5.xyxx, t7.xyzw, s8
    let t95 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(0.0)).xyzw;
    r5i.x = bitcast<i32>(t95.x);
    r5i.y = bitcast<i32>(t95.y);
    r5i.z = bitcast<i32>(t95.z);
    r5i.w = bitcast<i32>(t95.w);
    // 181: add r2.w, -r5.y, l(1.00000000e+00)
    let t96 = (-bitcast<f32>(r5i.y)) + 1.0;
    r2i.w = bitcast<i32>(t96);
    // 182: add r3.w, -r2.w, l(1.00000000e+00)
    let t97 = (-bitcast<f32>(r2i.w)) + 1.0;
    r3i.w = bitcast<i32>(t97);
    // 183: max r4.w, r3.w, l(0.00000000e+00)
    let t98 = max(bitcast<f32>(r3i.w), 0.0);
    r4i.w = bitcast<i32>(t98);
    // 184: dp3 r5.x, cb0[5].xyzx, cb0[5].xyzx
    let t99 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r5i.x = bitcast<i32>(t99);
    // 185: max r5.x, r5.x, l(1.17549435e-38)
    let t100 = max(bitcast<f32>(r5i.x), 1.1754944e-38);
    r5i.x = bitcast<i32>(t100);
    // 186: rsq r5.x, r5.x
    let t101 = inverseSqrt(bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t101);
    // 187: mul r5.xyz, r5.x, cb0[5].xyzx
    let t102 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r5i.x = bitcast<i32>(t102.x);
    r5i.y = bitcast<i32>(t102.y);
    r5i.z = bitcast<i32>(t102.z);
    // 188: dp3 r5.x, r5.xyzx, r2.xyzx
    let t103 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r2.xyz);
    r5i.x = bitcast<i32>(t103);
    // 189: mov_sat r5.y, r5.x
    let t104 = saturate(bitcast<f32>(r5i.x));
    r5i.y = bitcast<i32>(t104);
    // 190: mad r5.z, -r3.w, cb4[4].z, l(1.00000000e+00)
    let t105 = (-bitcast<f32>(r3i.w)) * m.ext[4].z + 1.0;
    r5i.z = bitcast<i32>(t105);
    // 191: mul_sat r5.y, r5.z, r5.y
    let t106 = saturate(bitcast<f32>(r5i.z) * bitcast<f32>(r5i.y));
    r5i.y = bitcast<i32>(t106);
    // 192: sample r6.xyzw, r5.y, t8.xyzw, s9
    let t107 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)), 0.0).xyzw;
    r6.x = t107.x;
    r6.y = t107.y;
    r6.z = t107.z;
    r6i.w = bitcast<i32>(t107.w);
    // 193: mad r5.x, r5.x, l(8.00000012e-01), r2.y
    let t108 = bitcast<f32>(r5i.x) * 0.8 + r2.y;
    r5i.x = bitcast<i32>(t108);
    // 194: mad_sat r5.x, r5.x, l(5.00000000e-01), l(3.00000012e-01)
    let t109 = saturate(bitcast<f32>(r5i.x) * 0.5 + 0.3);
    r5i.x = bitcast<i32>(t109);
    // 195: mul_sat r5.x, r5.z, r5.x
    let t110 = saturate(bitcast<f32>(r5i.z) * bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t110);
    // 196: sample r5.xyzw, r5.x, t8.xyzw, s9
    let t111 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)), 0.0).xyzw;
    r5i.x = bitcast<i32>(t111.x);
    r5i.y = bitcast<i32>(t111.y);
    r5i.z = bitcast<i32>(t111.z);
    r5i.w = bitcast<i32>(t111.w);
    // 197: mul r5.x, r6.y, cb4[4].x
    let t112 = r6.y * m.ext[4].x;
    r5i.x = bitcast<i32>(t112);
    // 198: mul r5.y, r5.z, cb4[18].w
    let t113 = bitcast<f32>(r5i.z) * m.ext[18].w;
    r5i.y = bitcast<i32>(t113);
    // 199: mul r5.y, r5.y, cb4[4].y
    let t114 = bitcast<f32>(r5i.y) * m.ext[4].y;
    r5i.y = bitcast<i32>(t114);
    // 200: max r5.x, r5.y, r5.x
    let t115 = max(bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t115);
    // 201: mad r5.x, r4.w, cb4[4].w, r5.x
    let t116 = bitcast<f32>(r4i.w) * m.ext[4].w + bitcast<f32>(r5i.x);
    r5i.x = bitcast<i32>(t116);
    // 202: add r5.y, -r5.x, l(1.00000000e+00)
    let t117 = (-bitcast<f32>(r5i.x)) + 1.0;
    r5i.y = bitcast<i32>(t117);
    // 203: mad r2.w, r2.w, r5.y, l(-1.00000000e+00)
    let t118 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.y) + -1.0;
    r2i.w = bitcast<i32>(t118);
    // 204: mad r2.w, cb4[18].z, r2.w, l(1.00000000e+00)
    let t119 = m.ext[18].z * bitcast<f32>(r2i.w) + 1.0;
    r2i.w = bitcast<i32>(t119);
    // 205: min r5.y, cb0[10].x, cb2[11].y
    let t120 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r5i.y = bitcast<i32>(t120);
    // 206: ftoi r5.y, r5.y
    r5i.y = i32(bitcast<f32>(r5i.y));
    // 207: mov r6.xyz, l(0, 0, 0, 0)
    let t121 = vec3<f32>(0.0, 0.0, 0.0);
    r6.x = t121.x;
    r6.y = t121.y;
    r6.z = t121.z;
    // 208: mov r5.z, l(0)
    r5i.z = 0i;
    // 209: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 210: uge r5.w, r5.z, r5.y
        r5i.w = select(i32(0i), i32(-1i), bitcast<u32>(r5i.z) >= bitcast<u32>(r5i.y));
        // 211: breakp_nz r5.w
        if (r5i.w != 0i) { break; }
        // 212: ushr r5.w, r5.z, l(2)
        r5i.w = bitcast<i32>(bitcast<u32>(r5i.z) >> (bitcast<u32>(2i) & u32(31u)));
        // 213: and r6.w, r5.z, l(3)
        r6i.w = r5i.z & 3i;
        // 214: dp4 r5.w, cb2[r5.w + 12].xyzw, icb[r6.w + 0].xyzw
        let t122 = dot(ac_per_draw(r5i.w + 12).xyzw, lif_socks_line_icb[r6i.w + 0].xyzw);
        r5i.w = bitcast<i32>(t122);
        // 215: ftoi r5.w, r5.w
        r5i.w = i32(bitcast<f32>(r5i.w));
        // 216: mad r7.xyz, -v1.xyzx, cb1[r5.w + 0].w, cb1[r5.w + 0].xyzx
        let t123 = (-v1.xyz) * ac_add_light(i, r5i.w, 0).www + ac_add_light(i, r5i.w, 0).xyz;
        r7i.x = bitcast<i32>(t123.x);
        r7i.y = bitcast<i32>(t123.y);
        r7.z = t123.z;
        // 217: dp3 r6.w, r7.xyzx, r7.xyzx
        let t124 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z));
        r6i.w = bitcast<i32>(t124);
        // 218: max r6.w, r6.w, l(6.10351563e-05)
        let t125 = max(bitcast<f32>(r6i.w), 6.1035156e-5);
        r6i.w = bitcast<i32>(t125);
        // 219: rsq r7.w, r6.w
        let t126 = inverseSqrt(bitcast<f32>(r6i.w));
        r7i.w = bitcast<i32>(t126);
        // 220: mul r7.xyz, r7.w, r7.xyzx
        let t127 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z);
        r7i.x = bitcast<i32>(t127.x);
        r7i.y = bitcast<i32>(t127.y);
        r7.z = t127.z;
        // 221: div r7.w, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00), r6.w
        let t128 = 1.0 / bitcast<f32>(r6i.w);
        r7i.w = bitcast<i32>(t128);
        // 222: mul r6.w, r6.w, cb1[r5.w + 512].x
        let t129 = bitcast<f32>(r6i.w) * ac_add_light(i, r5i.w, 512).x;
        r6i.w = bitcast<i32>(t129);
        // 223: mad r6.w, -r6.w, r6.w, l(1.00000000e+00)
        let t130 = (-bitcast<f32>(r6i.w)) * bitcast<f32>(r6i.w) + 1.0;
        r6i.w = bitcast<i32>(t130);
        // 224: max r6.w, r6.w, l(0.00000000e+00)
        let t131 = max(bitcast<f32>(r6i.w), 0.0);
        r6i.w = bitcast<i32>(t131);
        // 225: mul r6.w, r6.w, r6.w
        let t132 = bitcast<f32>(r6i.w) * bitcast<f32>(r6i.w);
        r6i.w = bitcast<i32>(t132);
        // 226: mul r6.w, r6.w, r7.w
        let t133 = bitcast<f32>(r6i.w) * bitcast<f32>(r7i.w);
        r6i.w = bitcast<i32>(t133);
        // 227: dp3 r7.w, cb1[r5.w + 768].xyzx, r7.xyzx
        let t134 = dot(ac_add_light(i, r5i.w, 768).xyz, vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z));
        r7i.w = bitcast<i32>(t134);
        // 228: mad_sat r7.w, r7.w, cb1[r5.w + 512].z, cb1[r5.w + 512].w
        let t135 = saturate(bitcast<f32>(r7i.w) * ac_add_light(i, r5i.w, 512).z + ac_add_light(i, r5i.w, 512).w);
        r7i.w = bitcast<i32>(t135);
        // 229: mul r7.w, r7.w, r7.w
        let t136 = bitcast<f32>(r7i.w) * bitcast<f32>(r7i.w);
        r7i.w = bitcast<i32>(t136);
        // 230: mul r6.w, r6.w, r7.w
        let t137 = bitcast<f32>(r6i.w) * bitcast<f32>(r7i.w);
        r6i.w = bitcast<i32>(t137);
        // 231: mul r8.xyz, r6.w, cb1[r5.w + 256].xyzx
        let t138 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * ac_add_light(i, r5i.w, 256).xyz;
        r8i.x = bitcast<i32>(t138.x);
        r8i.y = bitcast<i32>(t138.y);
        r8i.z = bitcast<i32>(t138.z);
        // 232: dp3_sat r5.w, r2.xyzx, r7.xyzx
        let t139 = saturate(dot(r2.xyz, vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z)));
        r5i.w = bitcast<i32>(t139);
        // 233: mad r6.xyz, r8.xyzx, r5.w, r6.xyzx
        let t140 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + r6.xyz;
        r6.x = t140.x;
        r6.y = t140.y;
        r6.z = t140.z;
        // 234: iadd r5.z, r5.z, l(1)
        r5i.z = r5i.z + 1i;
        // 235: endloop
    }
    // 236: add r2.x, -r3.w, l(1.00000000e+00)
    r2.x = (-bitcast<f32>(r3i.w)) + 1.0;
    // 237: mad r2.x, r2.x, l(9.90000000e+01), l(1.00000000e+00)
    r2.x = r2.x * 99.0 + 1.0;
    // 238: max r5.yzw, r6.xxyz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t141 = max(r6.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r5i.y = bitcast<i32>(t141.x);
    r5i.z = bitcast<i32>(t141.y);
    r5i.w = bitcast<i32>(t141.z);
    // 239: min r2.xyz, r2.x, r5.yzwy
    let t142 = min(r2.xxx, vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)));
    r2.x = t142.x;
    r2.y = t142.y;
    r2.z = t142.z;
    // 240: mad r0.w, cb2[11].z, r0.w, l(-6.99999988e-01)
    let t143 = vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z * bitcast<f32>(r0i.w) + -0.7;
    r0i.w = bitcast<i32>(t143);
    // 241: mul_sat r0.w, r0.w, l(-2.50000024e+00)
    let t144 = saturate(bitcast<f32>(r0i.w) * -2.5000002);
    r0i.w = bitcast<i32>(t144);
    // 242: mad r3.w, r0.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t145 = bitcast<f32>(r0i.w) * -2.0 + 3.0;
    r3i.w = bitcast<i32>(t145);
    // 243: mul r0.w, r0.w, r0.w
    let t146 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t146);
    // 244: mul_sat r4.w, r4.w, cb4[18].y
    let t147 = saturate(bitcast<f32>(r4i.w) * m.ext[18].y);
    r4i.w = bitcast<i32>(t147);
    // 245: mad_sat r0.w, r3.w, r0.w, r5.x
    let t148 = saturate(bitcast<f32>(r3i.w) * bitcast<f32>(r0i.w) + bitcast<f32>(r5i.x));
    r0i.w = bitcast<i32>(t148);
    // 246: add r3.w, cb0[6].y, cb0[6].x
    let t149 = ac_light_color().y + ac_light_color().x;
    r3i.w = bitcast<i32>(t149);
    // 247: add r3.w, r3.w, cb0[6].z
    let t150 = bitcast<f32>(r3i.w) + ac_light_color().z;
    r3i.w = bitcast<i32>(t150);
    // 248: mad_sat r5.x, -r3.w, l(3.33333343e-01), l(1.00000000e+00)
    let t151 = saturate((-bitcast<f32>(r3i.w)) * 0.33333334 + 1.0);
    r5i.x = bitcast<i32>(t151);
    // 249: dp3 r5.y, cb0[6].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t152 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r5i.y = bitcast<i32>(t152);
    // 250: max r5.y, r5.y, l(1.00000000e+00)
    let t153 = max(bitcast<f32>(r5i.y), 1.0);
    r5i.y = bitcast<i32>(t153);
    // 251: min r5.y, r5.y, l(9.90000000e+01)
    let t154 = min(bitcast<f32>(r5i.y), 99.0);
    r5i.y = bitcast<i32>(t154);
    // 252: add r5.z, r1.y, r1.x
    let t155 = r1.y + r1.x;
    r5i.z = bitcast<i32>(t155);
    // 253: add r5.z, r1.z, r5.z
    let t156 = r1.z + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t156);
    // 254: mad r5.z, r5.z, l(-1.00000009e-01), l(5.00000000e-01)
    let t157 = bitcast<f32>(r5i.z) * -0.10000001 + 0.5;
    r5i.z = bitcast<i32>(t157);
    // 255: mad r5.z, cb4[18].w, l(3.99999976e-01), r5.z
    let t158 = m.ext[18].w * 0.39999998 + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t158);
    // 256: add r5.w, -r5.z, cb4[18].w
    let t159 = (-bitcast<f32>(r5i.z)) + m.ext[18].w;
    r5i.w = bitcast<i32>(t159);
    // 257: mad r5.z, cb4[18].x, r5.w, r5.z
    let t160 = m.ext[18].x * bitcast<f32>(r5i.w) + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t160);
    // 258: max r0.w, r0.w, r5.x
    let t161 = max(bitcast<f32>(r0i.w), bitcast<f32>(r5i.x));
    r0i.w = bitcast<i32>(t161);
    // 259: add r5.x, r5.y, l(-1.00000000e+00)
    let t162 = bitcast<f32>(r5i.y) + -1.0;
    r5i.x = bitcast<i32>(t162);
    // 260: mul r5.x, r5.x, l(-7.50000000e-01)
    let t163 = bitcast<f32>(r5i.x) * -0.75;
    r5i.x = bitcast<i32>(t163);
    // 261: mad r0.w, r0.w, r5.y, r5.x
    let t164 = bitcast<f32>(r0i.w) * bitcast<f32>(r5i.y) + bitcast<f32>(r5i.x);
    r0i.w = bitcast<i32>(t164);
    // 262: mul_sat r0.w, r5.z, r0.w
    let t165 = saturate(bitcast<f32>(r5i.z) * bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t165);
    // 263: mad r5.xyz, cb0[6].xyzx, l(7.50000000e-01, 7.50000000e-01, 7.50000000e-01, 0.00000000e+00), l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t166 = ac_light_color().xyz * vec3<f32>(0.75, 0.75, 0.75) + vec3<f32>(0.25, 0.25, 0.25);
    r5i.x = bitcast<i32>(t166.x);
    r5i.y = bitcast<i32>(t166.y);
    r5i.z = bitcast<i32>(t166.z);
    // 264: dp3 r5.w, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t167 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t167);
    // 265: mad r3.w, r3.w, l(3.33333343e-01), l(-1.00000000e+00)
    let t168 = bitcast<f32>(r3i.w) * 0.33333334 + -1.0;
    r3i.w = bitcast<i32>(t168);
    // 266: mul r3.w, r3.w, l(-2.50000000e-01)
    let t169 = bitcast<f32>(r3i.w) * -0.25;
    r3i.w = bitcast<i32>(t169);
    // 267: add r6.xyz, -r5.xyzx, r5.w
    let t170 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r6.x = t170.x;
    r6.y = t170.y;
    r6.z = t170.z;
    // 268: mad r6.xyz, r3.w, r6.xyzx, r5.xyzx
    let t171 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r6.x = t171.x;
    r6.y = t171.y;
    r6.z = t171.z;
    // 269: mov_sat r5.xyz, r5.xyzx
    let t172 = saturate(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = bitcast<i32>(t172.x);
    r5i.y = bitcast<i32>(t172.y);
    r5i.z = bitcast<i32>(t172.z);
    // 270: ge r3.w, r4.y, r4.z
    r3i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.y) >= bitcast<f32>(r4i.z));
    // 271: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 272: mov r7.xy, r4.zyzz
    let t173 = r4i.zy;
    r7i.x = t173.x;
    r7i.y = t173.y;
    // 273: mov r7.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t174 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r7.z = bitcast<f32>(t174.x);
    r7i.w = t174.y;
    // 274: add r8.xy, r4.yzyy, -r7.xyxx
    let t175 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec2<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y)));
    r8i.x = bitcast<i32>(t175.x);
    r8i.y = bitcast<i32>(t175.y);
    // 275: mov r8.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t176 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r8i.z = t176.x;
    r8i.w = t176.y;
    // 276: mad r7.xyzw, r3.w, r8.xyzw, r7.xyzw
    let t177 = vec4<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w));
    r7i.x = bitcast<i32>(t177.x);
    r7i.y = bitcast<i32>(t177.y);
    r7.z = t177.z;
    r7i.w = bitcast<i32>(t177.w);
    // 277: ge r3.w, r4.x, r7.x
    r3i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.x) >= bitcast<f32>(r7i.x));
    // 278: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 279: mov r8.xyz, r7.xywx
    let t178 = r7i.xyw;
    r8i.x = t178.x;
    r8i.y = t178.y;
    r8i.z = t178.z;
    // 280: mov r8.w, r4.x
    r8i.w = r4i.x;
    // 281: mov r7.xyw, r8.wywx
    let t179 = r8i.wyx;
    r7i.x = t179.x;
    r7i.y = t179.y;
    r7i.w = t179.z;
    // 282: add r7.xyzw, -r8.xyzw, r7.xyzw
    let t180 = (-vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w))) + vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w));
    r7i.x = bitcast<i32>(t180.x);
    r7i.y = bitcast<i32>(t180.y);
    r7.z = t180.z;
    r7i.w = bitcast<i32>(t180.w);
    // 283: mad r7.xyzw, r3.w, r7.xyzw, r8.xyzw
    let t181 = vec4<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec4<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r7i.x = bitcast<i32>(t181.x);
    r7i.y = bitcast<i32>(t181.y);
    r7.z = t181.z;
    r7i.w = bitcast<i32>(t181.w);
    // 284: min r3.w, r7.y, r7.w
    let t182 = min(bitcast<f32>(r7i.y), bitcast<f32>(r7i.w));
    r3i.w = bitcast<i32>(t182);
    // 285: add r3.w, -r3.w, r7.x
    let t183 = (-bitcast<f32>(r3i.w)) + bitcast<f32>(r7i.x);
    r3i.w = bitcast<i32>(t183);
    // 286: add r5.w, -r7.y, r7.w
    let t184 = (-bitcast<f32>(r7i.y)) + bitcast<f32>(r7i.w);
    r5i.w = bitcast<i32>(t184);
    // 287: mad r6.w, r3.w, l(6.00000000e+00), l(1.00000001e-10)
    let t185 = bitcast<f32>(r3i.w) * 6.0 + 1.0e-10;
    r6i.w = bitcast<i32>(t185);
    // 288: div r5.w, r5.w, r6.w
    let t186 = bitcast<f32>(r5i.w) / bitcast<f32>(r6i.w);
    r5i.w = bitcast<i32>(t186);
    // 289: add r5.w, r5.w, r7.z
    let t187 = bitcast<f32>(r5i.w) + r7.z;
    r5i.w = bitcast<i32>(t187);
    // 290: add r6.w, r7.x, l(1.00000001e-10)
    let t188 = bitcast<f32>(r7i.x) + 1.0e-10;
    r6i.w = bitcast<i32>(t188);
    // 291: div r3.w, r3.w, r6.w
    let t189 = bitcast<f32>(r3i.w) / bitcast<f32>(r6i.w);
    r3i.w = bitcast<i32>(t189);
    // 292: sqrt r6.w, r3.w
    let t190 = sqrt(bitcast<f32>(r3i.w));
    r6i.w = bitcast<i32>(t190);
    // 293: mul r7.y, r7.x, l(9.90000010e-01)
    let t191 = bitcast<f32>(r7i.x) * 0.99;
    r7i.y = bitcast<i32>(t191);
    // 294: mad r7.x, r7.x, l(-2.00000000e+00), r6.w
    let t192 = bitcast<f32>(r7i.x) * -2.0 + bitcast<f32>(r6i.w);
    r7i.x = bitcast<i32>(t192);
    // 295: add r7.x, r7.x, l(2.00000000e+00)
    let t193 = bitcast<f32>(r7i.x) + 2.0;
    r7i.x = bitcast<i32>(t193);
    // 296: min r7.x, r7.x, l(8.99999976e-01)
    let t194 = min(bitcast<f32>(r7i.x), 0.9);
    r7i.x = bitcast<i32>(t194);
    // 297: add r3.w, -r3.w, l(1.00000000e+00)
    let t195 = (-bitcast<f32>(r3i.w)) + 1.0;
    r3i.w = bitcast<i32>(t195);
    // 298: sqrt r3.w, r3.w
    let t196 = sqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t196);
    // 299: mul r3.w, r3.w, r7.y
    let t197 = bitcast<f32>(r3i.w) * bitcast<f32>(r7i.y);
    r3i.w = bitcast<i32>(t197);
    // 300: add r7.yzw, |r5.w|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t198 = abs(vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r7i.y = bitcast<i32>(t198.x);
    r7.z = t198.y;
    r7i.w = bitcast<i32>(t198.z);
    // 301: frc r7.yzw, r7.yyzw
    let t199 = fract(vec3<f32>(bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)));
    r7i.y = bitcast<i32>(t199.x);
    r7.z = t199.y;
    r7i.w = bitcast<i32>(t199.z);
    // 302: mad r7.yzw, r7.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t200 = vec3<f32>(bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r7i.y = bitcast<i32>(t200.x);
    r7.z = t200.y;
    r7i.w = bitcast<i32>(t200.z);
    // 303: add_sat r7.yzw, |r7.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t201 = saturate(abs(vec3<f32>(bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r7i.y = bitcast<i32>(t201.x);
    r7.z = t201.y;
    r7i.w = bitcast<i32>(t201.z);
    // 304: add r7.yzw, r7.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t202 = vec3<f32>(bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r7i.y = bitcast<i32>(t202.x);
    r7.z = t202.y;
    r7i.w = bitcast<i32>(t202.z);
    // 305: mad r7.xyz, r7.x, r7.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t203 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) * vec3<f32>(bitcast<f32>(r7i.y), r7.z, bitcast<f32>(r7i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r7i.x = bitcast<i32>(t203.x);
    r7i.y = bitcast<i32>(t203.y);
    r7.z = t203.z;
    // 306: mul r8.xyz, r3.w, r7.xyzx
    let t204 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z);
    r8i.x = bitcast<i32>(t204.x);
    r8i.y = bitcast<i32>(t204.y);
    r8i.z = bitcast<i32>(t204.z);
    // 307: dp3 r4.x, r4.xyzx, l(6.42824322e-02, 2.57129729e-01, 9.64236498e-01, 0.00000000e+00)
    let t205 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.06428243, 0.25712973, 0.9642365));
    r4i.x = bitcast<i32>(t205);
    // 308: add r4.y, -r6.w, l(1.00000000e+00)
    let t206 = (-bitcast<f32>(r6i.w)) + 1.0;
    r4i.y = bitcast<i32>(t206);
    // 309: mad_sat r4.x, r4.x, l(1.00000000e+01), l(-7.50000000e+00)
    let t207 = saturate(bitcast<f32>(r4i.x) * 10.0 + -7.5);
    r4i.x = bitcast<i32>(t207);
    // 310: add_sat r4.x, r4.x, r4.y
    let t208 = saturate(bitcast<f32>(r4i.x) + bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t208);
    // 311: mad r7.xyz, -r3.w, r7.xyzx, l(9.53074992e-02, 4.13035095e-01, 1.00000000e+00, 0.00000000e+00)
    let t209 = (-vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z) + vec3<f32>(0.0953075, 0.4130351, 1.0);
    r7i.x = bitcast<i32>(t209.x);
    r7i.y = bitcast<i32>(t209.y);
    r7.z = t209.z;
    // 312: mad r4.xyz, r4.x, r7.xyzx, r8.xyzx
    let t210 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r4i.x = bitcast<i32>(t210.x);
    r4i.y = bitcast<i32>(t210.y);
    r4i.z = bitcast<i32>(t210.z);
    // 313: mul r7.xyz, r4.xyzx, r5.xyzx
    let t211 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r7i.x = bitcast<i32>(t211.x);
    r7i.y = bitcast<i32>(t211.y);
    r7.z = t211.z;
    // 314: mad r8.xyz, r1.xyzx, l(6.99999988e-01, 6.99999988e-01, 6.99999988e-01, 0.00000000e+00), l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00)
    let t212 = r1.xyz * vec3<f32>(0.7, 0.7, 0.7) + vec3<f32>(0.1, 0.1, 0.1);
    r8i.x = bitcast<i32>(t212.x);
    r8i.y = bitcast<i32>(t212.y);
    r8i.z = bitcast<i32>(t212.z);
    // 315: lt r9.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t213 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r9i.x = t213.x;
    r9i.y = t213.y;
    r9i.z = t213.z;
    // 316: add r10.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t214 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r10.x = t214.x;
    r10.y = t214.y;
    r10.z = t214.z;
    // 317: add r10.xyz, r10.xyzx, r10.xyzx
    let t215 = r10.xyz + r10.xyz;
    r10.x = t215.x;
    r10.y = t215.y;
    r10.z = t215.z;
    // 318: mad r4.xyz, -r5.xyzx, r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t216 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r4i.x = bitcast<i32>(t216.x);
    r4i.y = bitcast<i32>(t216.y);
    r4i.z = bitcast<i32>(t216.z);
    // 319: mad r4.xyz, -r10.xyzx, r4.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t217 = (-r10.xyz) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r4i.x = bitcast<i32>(t217.x);
    r4i.y = bitcast<i32>(t217.y);
    r4i.z = bitcast<i32>(t217.z);
    // 320: mul r5.xyz, r7.xyzx, r8.xyzx
    let t218 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), r7.z) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r5i.x = bitcast<i32>(t218.x);
    r5i.y = bitcast<i32>(t218.y);
    r5i.z = bitcast<i32>(t218.z);
    // 321: add r5.xyz, r5.xyzx, r5.xyzx
    let t219 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t219.x);
    r5i.y = bitcast<i32>(t219.y);
    r5i.z = bitcast<i32>(t219.z);
    // 322: movc_sat r4.xyz, r9.xyzx, r4.xyzx, r5.xyzx
    let t220 = saturate(select(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), (r9i.xyz != vec3<i32>(0i))));
    r4i.x = bitcast<i32>(t220.x);
    r4i.y = bitcast<i32>(t220.y);
    r4i.z = bitcast<i32>(t220.z);
    // 323: add r5.xyz, -r4.xyzx, cb4[3].xyzx
    let t221 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + m.ext[3].xyz;
    r5i.x = bitcast<i32>(t221.x);
    r5i.y = bitcast<i32>(t221.y);
    r5i.z = bitcast<i32>(t221.z);
    // 324: mad r4.xyz, cb4[18].x, r5.xyzx, r4.xyzx
    let t222 = m.ext[18].xxx * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t222.x);
    r4i.y = bitcast<i32>(t222.y);
    r4i.z = bitcast<i32>(t222.z);
    // 325: mad r5.xyz, r1.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r6.xyzx
    let t223 = r1.xyz * vec3<f32>(0.5, 0.5, 0.5) + r6.xyz;
    r5i.x = bitcast<i32>(t223.x);
    r5i.y = bitcast<i32>(t223.y);
    r5i.z = bitcast<i32>(t223.z);
    // 326: add r0.w, r0.w, r4.w
    let t224 = bitcast<f32>(r0i.w) + bitcast<f32>(r4i.w);
    r0i.w = bitcast<i32>(t224);
    // 327: add r4.xyz, r4.xyzx, -r5.xyzx
    let t225 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.x = bitcast<i32>(t225.x);
    r4i.y = bitcast<i32>(t225.y);
    r4i.z = bitcast<i32>(t225.z);
    // 328: mad r4.xyz, r0.w, r4.xyzx, r5.xyzx
    let t226 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r4i.x = bitcast<i32>(t226.x);
    r4i.y = bitcast<i32>(t226.y);
    r4i.z = bitcast<i32>(t226.z);
    // 329: mad r1.xyz, r1.xyzx, l(8.50000024e-01, 8.50000024e-01, 8.50000024e-01, 0.00000000e+00), l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t227 = r1.xyz * vec3<f32>(0.85, 0.85, 0.85) + vec3<f32>(0.15, 0.15, 0.15);
    r1.x = t227.x;
    r1.y = t227.y;
    r1.z = t227.z;
    // 330: mul r0.xyz, r0.xyzx, r1.xyzx
    let t228 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r1.xyz;
    r0i.x = bitcast<i32>(t228.x);
    r0i.y = bitcast<i32>(t228.y);
    r0i.z = bitcast<i32>(t228.z);
    // 331: mad r1.xyz, r3.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t229 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r1.x = t229.x;
    r1.y = t229.y;
    r1.z = t229.z;
    // 332: mul r0.xyz, r0.xyzx, r1.xyzx
    let t230 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r1.xyz;
    r0i.x = bitcast<i32>(t230.x);
    r0i.y = bitcast<i32>(t230.y);
    r0i.z = bitcast<i32>(t230.z);
    // 333: mul r0.xyz, r1.w, r0.xyzx
    let t231 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t231.x);
    r0i.y = bitcast<i32>(t231.y);
    r0i.z = bitcast<i32>(t231.z);
    // 334: mul r0.xyz, r0.xyzx, cb4[19].y
    let t232 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * m.ext[19].yyy;
    r0i.x = bitcast<i32>(t232.x);
    r0i.y = bitcast<i32>(t232.y);
    r0i.z = bitcast<i32>(t232.z);
    // 335: add r1.xyz, r2.xyzx, r4.xyzx
    let t233 = r2.xyz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r1.x = t233.x;
    r1.y = t233.y;
    r1.z = t233.z;
    // 336: mul r1.xyz, r3.xyzx, r1.xyzx
    let t234 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * r1.xyz;
    r1.x = t234.x;
    r1.y = t234.y;
    r1.z = t234.z;
    // 337: mad r0.xyz, r0.xyzx, r2.w, r1.xyzx
    let t235 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + r1.xyz;
    r0i.x = bitcast<i32>(t235.x);
    r0i.y = bitcast<i32>(t235.y);
    r0i.z = bitcast<i32>(t235.z);
    // 338: mad r0.w, cb4[17].w, l(8.00000012e-01), l(2.00000003e-01)
    let t236 = m.ext[17].w * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t236);
    // 339: add r1.xyz, -r0.xyzx, cb4[2].xyzx
    let t237 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[2].xyz;
    r1.x = t237.x;
    r1.y = t237.y;
    r1.z = t237.z;
    // 340: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t238 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t238.x);
    r0i.y = bitcast<i32>(t238.y);
    r0i.z = bitcast<i32>(t238.z);
    // 341: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t239 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t239.x);
    r0i.y = bitcast<i32>(t239.y);
    r0i.z = bitcast<i32>(t239.z);
    // 342: min o0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t240 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    o0.x = t240.x;
    o0.y = t240.y;
    o0.z = t240.z;
    // 343: div r0.xy, v8.xyxx, v8.w
    let t241 = v8.xy / v8.ww;
    r0i.x = bitcast<i32>(t241.x);
    r0i.y = bitcast<i32>(t241.y);
    // 344: mul r0.xy, r0.xyxx, cb0[18].xyxx
    let t242 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t242.x);
    r0i.y = bitcast<i32>(t242.y);
    // 345: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t243 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t243.x);
    r0i.y = bitcast<i32>(t243.y);
    // 346: ge r0.zw, r0.xxxy, -r0.xxxy
    let t244 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) >= (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))));
    r0i.z = t244.x;
    r0i.w = t244.y;
    // 347: frc r0.xy, |r0.xyxx|
    let t245 = fract(abs(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))));
    r0i.x = bitcast<i32>(t245.x);
    r0i.y = bitcast<i32>(t245.y);
    // 348: movc r0.xy, r0.zwzz, r0.xyxx, -r0.xyxx
    let t246 = select((-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), (r0i.zw != vec2<i32>(0i)));
    r0i.x = bitcast<i32>(t246.x);
    r0i.y = bitcast<i32>(t246.y);
    // 349: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t247 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t247.x);
    r0i.y = bitcast<i32>(t247.y);
    // 350: ftoi r0.xy, r0.xyxx
    let t248 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t248.x;
    r0i.y = t248.y;
    // 351: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 352: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 353: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t249 = 0.0625 * lif_socks_line_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t249);
    // 354: ge r0.x, cb4[17].z, r0.x
    r0i.x = select(i32(0i), i32(-1i), m.ext[17].z >= bitcast<f32>(r0i.x));
    // 355: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 356: mad r1.xyzw, v3.xyzw, cb4[1].xyxy, cb4[1].zwzw
    let t250 = v3.xyzw * m.ext[1].xyxy + m.ext[1].zwzw;
    r1.x = t250.x;
    r1.y = t250.y;
    r1.z = t250.z;
    r1i.w = bitcast<i32>(t250.w);
    // 357: add r0.yz, -r1.xxyx, r1.zzwz
    let t251 = (-r1.xy) + vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t251.x);
    r0i.z = bitcast<i32>(t251.y);
    // 358: mad r0.yz, cb4[17].x, r0.yyzy, r1.xxyx
    let t252 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r1.xy;
    r0i.y = bitcast<i32>(t252.x);
    r0i.z = bitcast<i32>(t252.y);
    // 359: sample r1.xyzw, r0.yzyy, t9.xyzw, s10
    let t253 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    r1.x = t253.x;
    r1.y = t253.y;
    r1.z = t253.z;
    r1i.w = bitcast<i32>(t253.w);
    // 360: sample r2.xyzw, r0.yzyy, t10.xyzw, s11
    let t254 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyzw;
    r2.x = t254.x;
    r2.y = t254.y;
    r2.z = t254.z;
    r2i.w = bitcast<i32>(t254.w);
    // 361: round_ne r0.y, cb4[17].y
    let t255 = round(m.ext[17].y);
    r0i.y = bitcast<i32>(t255);
    // 362: add r2.xyz, -r2.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t256 = (-r2.yxz) + vec3<f32>(2.0, 1.0, 1.0);
    r2.x = t256.x;
    r2.y = t256.y;
    r2.z = t256.z;
    // 363: max r0.z, r0.y, r2.x
    let t257 = max(bitcast<f32>(r0i.y), r2.x);
    r0i.z = bitcast<i32>(t257);
    // 364: add_sat r0.z, r0.z, l(-1.00000000e+00)
    let t258 = saturate(bitcast<f32>(r0i.z) + -1.0);
    r0i.z = bitcast<i32>(t258);
    // 365: round_ne r0.w, cb4[16].w
    let t259 = round(m.ext[16].w);
    r0i.w = bitcast<i32>(t259);
    // 366: add r1.xyz, -r1.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t260 = (-r1.yzx) + vec3<f32>(2.0, 1.0, 1.0);
    r1.x = t260.x;
    r1.y = t260.y;
    r1.z = t260.z;
    // 367: max r1.x, r0.w, r1.x
    r1.x = max(bitcast<f32>(r0i.w), r1.x);
    // 368: add_sat r1.x, r1.x, l(-1.00000000e+00)
    r1.x = saturate(r1.x + -1.0);
    // 369: min r1.yz, r2.yyzy, r1.yyzy
    let t261 = min(r2.yz, r1.yz);
    r1.y = t261.x;
    r1.z = t261.y;
    // 370: max r0.y, r0.y, r1.y
    let t262 = max(bitcast<f32>(r0i.y), r1.y);
    r0i.y = bitcast<i32>(t262);
    // 371: min r0.y, r0.z, r0.y
    let t263 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t263);
    // 372: max r0.z, r0.w, r1.z
    let t264 = max(bitcast<f32>(r0i.w), r1.z);
    r0i.z = bitcast<i32>(t264);
    // 373: min r0.z, r1.x, r0.z
    let t265 = min(r1.x, bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t265);
    // 374: min r0.y, r0.z, r0.y
    let t266 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t266);
    // 375: mul r1.z, cb4[20].w, l(1.79999997e-03)
    r1.z = m.ext[20].w * 0.0018;
    // 376: mov r1.y, l(0)
    r1.y = 0.0;
    // 377: add r1.xyzw, r1.zyyz, v3.xyxy
    let t267 = r1.zyyz + v3.xyxy;
    r1.x = t267.x;
    r1.y = t267.y;
    r1.z = t267.z;
    r1i.w = bitcast<i32>(t267.w);
    // 378: sample r2.xyzw, r1.xyxx, t1.xyzw, s2
    let t268 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t268.x;
    r2.y = t268.y;
    r2.z = t268.z;
    r2i.w = bitcast<i32>(t268.w);
    // 379: sample r1.xyzw, r1.zwzz, t1.xyzw, s2
    let t269 = ac_sample(main_tex, 0u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(1.0)).xyzw;
    r1.x = t269.x;
    r1.y = t269.y;
    r1.z = t269.z;
    r1i.w = bitcast<i32>(t269.w);
    // 380: max r0.z, r1.w, r2.w
    let t270 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t270);
    // 381: mad r1.xy, cb4[20].w, l(1.79999997e-03, 1.79999997e-03, 0.00000000e+00, 0.00000000e+00), v3.xyxx
    let t271 = m.ext[20].ww * vec2<f32>(0.0018, 0.0018) + v3.xy;
    r1.x = t271.x;
    r1.y = t271.y;
    // 382: sample r1.xyzw, r1.xyxx, t1.xyzw, s2
    let t272 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r1.x = t272.x;
    r1.y = t272.y;
    r1.z = t272.z;
    r1i.w = bitcast<i32>(t272.w);
    // 383: mul r2.w, cb4[20].w, l(-1.79999997e-03)
    let t273 = m.ext[20].w * -0.0018;
    r2i.w = bitcast<i32>(t273);
    // 384: mad r1.xy, cb4[20].w, l(1.79999997e-03, -1.79999997e-03, 0.00000000e+00, 0.00000000e+00), v3.xyxx
    let t274 = m.ext[20].ww * vec2<f32>(0.0018, -0.0018) + v3.xy;
    r1.x = t274.x;
    r1.y = t274.y;
    // 385: sample r3.xyzw, r1.xyxx, t1.xyzw, s2
    let t275 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r3i.x = bitcast<i32>(t275.x);
    r3i.y = bitcast<i32>(t275.y);
    r3i.z = bitcast<i32>(t275.z);
    r3i.w = bitcast<i32>(t275.w);
    // 386: max r0.w, r1.w, r3.w
    let t276 = max(bitcast<f32>(r1i.w), bitcast<f32>(r3i.w));
    r0i.w = bitcast<i32>(t276);
    // 387: max r0.z, r0.w, r0.z
    let t277 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t277);
    // 388: mov r2.z, l(0)
    r2.z = 0.0;
    // 389: add r1.xyzw, r2.wzzw, v3.xyxy
    let t278 = vec4<f32>(bitcast<f32>(r2i.w), r2.z, r2.z, bitcast<f32>(r2i.w)) + v3.xyxy;
    r1.x = t278.x;
    r1.y = t278.y;
    r1.z = t278.z;
    r1i.w = bitcast<i32>(t278.w);
    // 390: sample r2.xyzw, r1.xyxx, t1.xyzw, s2
    let t279 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t279.x;
    r2.y = t279.y;
    r2.z = t279.z;
    r2i.w = bitcast<i32>(t279.w);
    // 391: sample r1.xyzw, r1.zwzz, t1.xyzw, s2
    let t280 = ac_sample(main_tex, 0u, vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec4<f32>(1.0)).xyzw;
    r1.x = t280.x;
    r1.y = t280.y;
    r1.z = t280.z;
    r1i.w = bitcast<i32>(t280.w);
    // 392: max r0.w, r1.w, r2.w
    let t281 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    r0i.w = bitcast<i32>(t281);
    // 393: mad r1.xy, cb4[20].w, l(-1.79999997e-03, 1.79999997e-03, 0.00000000e+00, 0.00000000e+00), v3.xyxx
    let t282 = m.ext[20].ww * vec2<f32>(-0.0018, 0.0018) + v3.xy;
    r1.x = t282.x;
    r1.y = t282.y;
    // 394: sample r1.xyzw, r1.xyxx, t1.xyzw, s2
    let t283 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r1.x = t283.x;
    r1.y = t283.y;
    r1.z = t283.z;
    r1i.w = bitcast<i32>(t283.w);
    // 395: mad r1.xy, -cb4[20].w, l(1.79999997e-03, 1.79999997e-03, 0.00000000e+00, 0.00000000e+00), v3.xyxx
    let t284 = (-m.ext[20].ww) * vec2<f32>(0.0018, 0.0018) + v3.xy;
    r1.x = t284.x;
    r1.y = t284.y;
    // 396: sample r2.xyzw, r1.xyxx, t1.xyzw, s2
    let t285 = ac_sample(main_tex, 0u, r1.xy, vec4<f32>(1.0)).xyzw;
    r2.x = t285.x;
    r2.y = t285.y;
    r2.z = t285.z;
    r2i.w = bitcast<i32>(t285.w);
    // 397: max r1.x, r1.w, r2.w
    r1.x = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    // 398: max r0.w, r0.w, r1.x
    let t286 = max(bitcast<f32>(r0i.w), r1.x);
    r0i.w = bitcast<i32>(t286);
    // 399: max r0.z, r0.w, r0.z
    let t287 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t287);
    // 400: mad r0.z, r0.z, l(2.00000000e+00), l(-1.45000005e+00)
    let t288 = bitcast<f32>(r0i.z) * 2.0 + -1.45;
    r0i.z = bitcast<i32>(t288);
    // 401: round_ne r0.yz, r0.yyzy
    let t289 = round(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.y = bitcast<i32>(t289.x);
    r0i.z = bitcast<i32>(t289.y);
    // 402: sample_l r1.xyzw, v3.xyxx, t1.xyzw, s2, l(0.00000000e+00)
    let t290 = ac_sample_level(main_tex, 0u, v3.xy, vec4<f32>(1.0), 0.0).xyzw;
    r1.x = t290.x;
    r1.y = t290.y;
    r1.z = t290.z;
    r1i.w = bitcast<i32>(t290.w);
    // 403: max r0.z, r0.z, r1.w
    let t291 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t291);
    // 404: mul r0.x, r0.y, r0.x
    let t292 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t292);
    // 405: min r0.x, r0.z, r0.x
    let t293 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t293);
    // 406: add r0.y, cb4[20].w, l(-9.99999978e-03)
    let t294 = m.ext[20].w + -0.01;
    r0i.y = bitcast<i32>(t294);
    // 407: round_pi r0.y, r0.y
    let t295 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t295);
    // 408: mul r0.z, r0.y, r0.x
    let t296 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.z = bitcast<i32>(t296);
    // 409: mad r0.x, r0.x, r0.y, l(-5.00000000e-01)
    let t297 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + -0.5;
    r0i.x = bitcast<i32>(t297);
    // 410: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 411: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 412: mov o0.w, r0.z
    let t298 = bitcast<f32>(r0i.z);
    o0.w = t298;
    // 413: ret
    return o0;
}

// LIF/lif_main_cloth_socks, pass ShadowCaster, pixel program.
const lif_socks_cut_icb = array<vec4<f32>, 16>(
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
fn lif_socks_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = vec4<f32>(i.clip.xy / g.screen.xy, 0.0, 1.0);
    let v2 = vec4<f32>(i.uv0, i.uv1);
    var o0 = vec4<f32>(0.0);
    var r0 = vec4<f32>(0.0);
    var r0i = vec4<i32>(0i);
    var r1 = vec4<f32>(0.0);
    var r1i = vec4<i32>(0i);
    var r2 = vec4<f32>(0.0);
    var r2i = vec4<i32>(0i);
    // 32: mad r0.xyzw, v2.xyzw, cb1[1].xyxy, cb1[1].zwzw
    let t1 = v2.xyzw * m.ext[1].xyxy + m.ext[1].zwzw;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    r0i.z = bitcast<i32>(t1.z);
    r0.w = t1.w;
    // 33: add r0.zw, -r0.xxxy, r0.zzzw
    let t2 = (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r0i.z), r0.w);
    r0i.z = bitcast<i32>(t2.x);
    r0.w = t2.y;
    // 34: mad r0.xy, cb1[17].x, r0.zwzz, r0.xyxx
    let t3 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.z), r0.w) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t3.x);
    r0i.y = bitcast<i32>(t3.y);
    // 35: sample r1.xyzw, r0.xyxx, t1.xyzw, s1
    let t4 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
    r1i.x = bitcast<i32>(t4.x);
    r1i.y = bitcast<i32>(t4.y);
    r1.z = t4.z;
    r1.w = t4.w;
    // 36: sample r0.xyzw, r0.xyxx, t0.xyzw, s0
    let t5 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    r0i.z = bitcast<i32>(t5.z);
    r0.w = t5.w;
    // 37: add r0.xyz, -r0.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t6 = (-vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0i.z = bitcast<i32>(t6.z);
    // 38: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t7 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), r1.z)) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t7.x);
    r1i.y = bitcast<i32>(t7.y);
    r1.z = t7.z;
    // 39: round_ne r0.w, cb1[17].y
    r0.w = round(m.ext[17].y);
    // 40: max r1.x, r1.x, r0.w
    let t8 = max(bitcast<f32>(r1i.x), r0.w);
    r1i.x = bitcast<i32>(t8);
    // 41: min r0.yz, r0.yyzy, r1.yyzy
    let t9 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec2<f32>(bitcast<f32>(r1i.y), r1.z));
    r0i.y = bitcast<i32>(t9.x);
    r0i.z = bitcast<i32>(t9.y);
    // 42: max r0.y, r0.y, r0.w
    let t10 = max(bitcast<f32>(r0i.y), r0.w);
    r0i.y = bitcast<i32>(t10);
    // 43: add_sat r0.w, r1.x, l(-1.00000000e+00)
    r0.w = saturate(bitcast<f32>(r1i.x) + -1.0);
    // 44: min r0.y, r0.w, r0.y
    let t11 = min(r0.w, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t11);
    // 45: round_ne r0.w, cb1[16].w
    r0.w = round(m.ext[16].w);
    // 46: max r0.xz, r0.xxzx, r0.w
    let t12 = max(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z)), r0.ww);
    r0i.x = bitcast<i32>(t12.x);
    r0i.z = bitcast<i32>(t12.y);
    // 47: add_sat r0.x, r0.x, l(-1.00000000e+00)
    let t13 = saturate(bitcast<f32>(r0i.x) + -1.0);
    r0i.x = bitcast<i32>(t13);
    // 48: min r0.x, r0.x, r0.z
    let t14 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t14);
    // 49: min r0.x, r0.x, r0.y
    let t15 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t15);
    // 50: round_ne r0.x, r0.x
    let t16 = round(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t16);
    // 51: div r0.yz, v1.xxyx, v1.w
    let t17 = v1.xy / v1.ww;
    r0i.y = bitcast<i32>(t17.x);
    r0i.z = bitcast<i32>(t17.y);
    // 52: mul r0.yz, r0.yyzy, cb0[18].xxyx
    let t18 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.y = bitcast<i32>(t18.x);
    r0i.z = bitcast<i32>(t18.y);
    // 53: mul r0.yz, r0.yyzy, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t19 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(0.25, 0.25);
    r0i.y = bitcast<i32>(t19.x);
    r0i.z = bitcast<i32>(t19.y);
    // 54: ge r1.xy, r0.yzyy, -r0.yzyy
    let t20 = select(vec2<i32>(0i), vec2<i32>(-1i), vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) >= (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))));
    r1i.x = t20.x;
    r1i.y = t20.y;
    // 55: frc r0.yz, |r0.yyzy|
    let t21 = fract(abs(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))));
    r0i.y = bitcast<i32>(t21.x);
    r0i.z = bitcast<i32>(t21.y);
    // 56: movc r0.yz, r1.xxyx, r0.yyzy, -r0.yyzy
    let t22 = select((-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))), vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), (r1i.xy != vec2<i32>(0i)));
    r0i.y = bitcast<i32>(t22.x);
    r0i.z = bitcast<i32>(t22.y);
    // 57: mul r0.yz, r0.yyzy, l(0.00000000e+00, 4.00000000e+00, 4.00000000e+00, 0.00000000e+00)
    let t23 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(4.0, 4.0);
    r0i.y = bitcast<i32>(t23.x);
    r0i.z = bitcast<i32>(t23.y);
    // 58: ftoi r0.yz, r0.yyzy
    let t24 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.y = t24.x;
    r0i.z = t24.y;
    // 59: ishl r0.z, r0.z, l(2)
    r0i.z = r0i.z << (bitcast<u32>(2i) & u32(31u));
    // 60: iadd r0.y, r0.y, r0.z
    r0i.y = r0i.y + r0i.z;
    // 61: mul r0.y, l(6.25000000e-02), icb[r0.y + 0].x
    let t25 = 0.0625 * lif_socks_cut_icb[r0i.y + 0].x;
    r0i.y = bitcast<i32>(t25);
    // 62: ge r0.y, cb1[17].z, r0.y
    r0i.y = select(i32(0i), i32(-1i), m.ext[17].z >= bitcast<f32>(r0i.y));
    // 63: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 64: mul r0.x, r0.x, r0.y
    let t26 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t26);
    // 65: mad r1.xw, cb1[20].w, l(1.79999997e-03, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03), v2.xxxy
    let t27 = m.ext[20].ww * vec2<f32>(0.0018, 0.0018) + v2.xy;
    r1i.x = bitcast<i32>(t27.x);
    r1.w = t27.y;
    // 66: mov r1.yz, v2.yyxy
    let t28 = bitcast<vec2<i32>>(v2.yx);
    r1i.y = t28.x;
    r1.z = bitcast<f32>(t28.y);
    // 67: sample r2.xyzw, r1.xyxx, t2.xyzw, s2
    r2 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    // 68: sample r1.xyzw, r1.zwzz, t2.xyzw, s2
    let t29 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    r1i.x = bitcast<i32>(t29.x);
    r1i.y = bitcast<i32>(t29.y);
    r1.z = t29.z;
    r1.w = t29.w;
    // 69: max r0.y, r1.w, r2.w
    let t30 = max(r1.w, r2.w);
    r0i.y = bitcast<i32>(t30);
    // 70: mad r1.w, -cb1[20].w, l(1.79999997e-03), v2.y
    r1.w = (-m.ext[20].w) * 0.0018 + v2.y;
    // 71: mad r1.xyz, cb1[20].w, l(1.79999997e-03, 1.79999997e-03, 1.79999997e-03, 0.00000000e+00), v2.xyxx
    let t31 = m.ext[20].www * vec3<f32>(0.0018, 0.0018, 0.0018) + v2.xyx;
    r1i.x = bitcast<i32>(t31.x);
    r1i.y = bitcast<i32>(t31.y);
    r1.z = t31.z;
    // 72: sample r2.xyzw, r1.zwzz, t2.xyzw, s2
    r2 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    // 73: sample r1.xyzw, r1.xyxx, t2.xyzw, s2
    let t32 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    r1i.x = bitcast<i32>(t32.x);
    r1i.y = bitcast<i32>(t32.y);
    r1.z = t32.z;
    r1.w = t32.w;
    // 74: max r0.z, r2.w, r1.w
    let t33 = max(r2.w, r1.w);
    r0i.z = bitcast<i32>(t33);
    // 75: max r0.y, r0.z, r0.y
    let t34 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t34);
    // 76: mad r1.xw, -cb1[20].w, l(1.79999997e-03, 0.00000000e+00, 0.00000000e+00, 1.79999997e-03), v2.xxxy
    let t35 = (-m.ext[20].ww) * vec2<f32>(0.0018, 0.0018) + v2.xy;
    r1i.x = bitcast<i32>(t35.x);
    r1.w = t35.y;
    // 77: mov r1.yz, v2.yyxy
    let t36 = bitcast<vec2<i32>>(v2.yx);
    r1i.y = t36.x;
    r1.z = bitcast<f32>(t36.y);
    // 78: sample r2.xyzw, r1.xyxx, t2.xyzw, s2
    r2 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    // 79: sample r1.xyzw, r1.zwzz, t2.xyzw, s2
    let t37 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    r1i.x = bitcast<i32>(t37.x);
    r1i.y = bitcast<i32>(t37.y);
    r1.z = t37.z;
    r1.w = t37.w;
    // 80: max r0.z, r1.w, r2.w
    let t38 = max(r1.w, r2.w);
    r0i.z = bitcast<i32>(t38);
    // 81: mad r1.y, cb1[20].w, l(1.79999997e-03), v2.y
    let t39 = m.ext[20].w * 0.0018 + v2.y;
    r1i.y = bitcast<i32>(t39);
    // 82: mad r1.xzw, -cb1[20].w, l(1.79999997e-03, 0.00000000e+00, 1.79999997e-03, 1.79999997e-03), v2.xxxy
    let t40 = (-m.ext[20].www) * vec3<f32>(0.0018, 0.0018, 0.0018) + v2.xxy;
    r1i.x = bitcast<i32>(t40.x);
    r1.z = t40.y;
    r1.w = t40.z;
    // 83: sample r2.xyzw, r1.xyxx, t2.xyzw, s2
    r2 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0)).xyzw;
    // 84: sample r1.xyzw, r1.zwzz, t2.xyzw, s2
    let t41 = ac_sample(main_tex, 0u, r1.zw, vec4<f32>(1.0)).xyzw;
    r1i.x = bitcast<i32>(t41.x);
    r1i.y = bitcast<i32>(t41.y);
    r1.z = t41.z;
    r1.w = t41.w;
    // 85: max r0.w, r1.w, r2.w
    r0.w = max(r1.w, r2.w);
    // 86: max r0.z, r0.w, r0.z
    let t42 = max(r0.w, bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t42);
    // 87: max r0.y, r0.z, r0.y
    let t43 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t43);
    // 88: mad r0.y, r0.y, l(2.00000000e+00), l(-1.45000005e+00)
    let t44 = bitcast<f32>(r0i.y) * 2.0 + -1.45;
    r0i.y = bitcast<i32>(t44);
    // 89: round_ne r0.y, r0.y
    let t45 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t45);
    // 90: sample_l r1.xyzw, v2.xyxx, t2.xyzw, s2, l(0.00000000e+00)
    let t46 = ac_sample_level(main_tex, 0u, v2.xy, vec4<f32>(1.0), 0.0).xyzw;
    r1i.x = bitcast<i32>(t46.x);
    r1i.y = bitcast<i32>(t46.y);
    r1.z = t46.z;
    r1.w = t46.w;
    // 91: max r0.y, r0.y, r1.w
    let t47 = max(bitcast<f32>(r0i.y), r1.w);
    r0i.y = bitcast<i32>(t47);
    // 92: min r0.x, r0.y, r0.x
    let t48 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t48);
    // 93: add r0.x, r0.x, l(-5.00000000e-01)
    let t49 = bitcast<f32>(r0i.x) + -0.5;
    r0i.x = bitcast<i32>(t49);
    // 94: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 95: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 96: mov o0.xyzw, l(0, 0, 0, 0)
    o0 = vec4<f32>(0.0, 0.0, 0.0, 0.0);
    // 97: ret
    return o0;
}

// What casts no shadow.
fn ac_cut(i: VsOut) {
    _ = lif_socks_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return lif_socks_line(i, false, ac_main_shadow(i));
}
