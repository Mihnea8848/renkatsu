// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/eyelash_up, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_eyelash_up_icb = array<vec4<f32>, 19>(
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
fn ac_eyelash_up(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 44: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 45: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0.z = t1.y;
    r0i.w = bitcast<i32>(t1.z);
    // 46: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 47: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 48: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0.z = t4.y;
    r0i.w = bitcast<i32>(t4.z);
    // 49: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 50: movc r1.y, r0.x, r0.z, cb0[65].z
    r1i.y = select(bitcast<i32>(ac_view_col(1).z), bitcast<i32>(r0.z), (r0i.x != i32(0i)));
    // 51: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 52: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0.z = bitcast<f32>(t5.y);
    // 53: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 54: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), r0.z) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0.z = t6.z;
    // 55: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 56: add r0.xy, r0.z, r0.xwxx
    let t8 = r0.zz + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 57: mad r0.zw, v5.xxxy, cb4[2].xxxy, cb4[2].zzzw
    let t9 = v5.xy * m.ext[2].xy + m.ext[2].zw;
    r0.z = t9.x;
    r0i.w = bitcast<i32>(t9.y);
    // 58: sample_indexable(texture2d) r2.xyzw, r0.zwzz, t0.xyzw, s1
    r2 = ac_sample(main_tex, 0u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    // 59: mad r0.zw, v5.xxxy, cb4[3].xxxy, cb4[3].zzzw
    let t10 = v5.xy * m.ext[3].xy + m.ext[3].zw;
    r0.z = t10.x;
    r0i.w = bitcast<i32>(t10.y);
    // 60: sample_indexable(texture2d) r3.xyzw, r0.zwzz, t1.xyzw, s2
    r3 = ac_sample(color_mask_tex, 1u, vec2<f32>(r0.z, bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    // 61: add r3.xyz, -r2.xyzx, r3.xyzx
    let t11 = (-r2.xyz) + r3.xyz;
    r3.x = t11.x;
    r3.y = t11.y;
    r3.z = t11.z;
    // 62: mad r2.xyz, r3.w, r3.xyzx, r2.xyzx
    let t12 = r3.www * r3.xyz + r2.xyz;
    r2.x = t12.x;
    r2.y = t12.y;
    r2.z = t12.z;
    // 63: mul r0.z, r2.x, cb4[1].w
    r0.z = r2.x * m.ext[1].w;
    // 64: add r3.xyz, -cb4[0].xyzx, cb4[1].xyzx
    let t13 = (-m.ext[0].xyz) + m.ext[1].xyz;
    r3.x = t13.x;
    r3.y = t13.y;
    r3.z = t13.z;
    // 65: mad r3.xyz, r0.z, r3.xyzx, cb4[0].xyzx
    let t14 = r0.zzz * r3.xyz + m.ext[0].xyz;
    r3.x = t14.x;
    r3.y = t14.y;
    r3.z = t14.z;
    // 66: mul r0.z, r2.y, cb4[4].w
    r0.z = r2.y * m.ext[4].w;
    // 67: add r4.xyz, -r3.xyzx, cb4[4].xyzx
    let t15 = (-r3.xyz) + m.ext[4].xyz;
    r4i.x = bitcast<i32>(t15.x);
    r4i.y = bitcast<i32>(t15.y);
    r4i.z = bitcast<i32>(t15.z);
    // 68: mad r3.xyz, r0.z, r4.xyzx, r3.xyzx
    let t16 = r0.zzz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r3.xyz;
    r3.x = t16.x;
    r3.y = t16.y;
    r3.z = t16.z;
    // 69: mul r0.z, r2.z, cb4[5].w
    r0.z = r2.z * m.ext[5].w;
    // 70: add r2.xyz, -r3.xyzx, cb4[5].xyzx
    let t17 = (-r3.xyz) + m.ext[5].xyz;
    r2.x = t17.x;
    r2.y = t17.y;
    r2.z = t17.z;
    // 71: mad r2.xyz, r0.z, r2.xyzx, r3.xyzx
    let t18 = r0.zzz * r2.xyz + r3.xyz;
    r2.x = t18.x;
    r2.y = t18.y;
    r2.z = t18.z;
    // 72: mad r3.xyz, r2.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t19 = r2.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r3.x = t19.x;
    r3.y = t19.y;
    r3.z = t19.z;
    // 73: sample_c_lz_indexable(texture2d) r0.z, v4.xyxx, t2.x, s0, v4.z
    r0.z = ac_shadow;
    // 74: add r0.w, -cb3[27].x, l(1.00000000e+00)
    let t20 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r0i.w = bitcast<i32>(t20);
    // 75: mad r0.z, r0.z, cb3[27].x, r0.w
    r0.z = r0.z * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r0i.w);
    // 76: ge r0.w, l(0.00000000e+00), v4.z
    r0i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 77: ge r1.w, v4.z, l(1.00000000e+00)
    r1i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 78: or r0.w, r0.w, r1.w
    r0i.w = r0i.w | r1i.w;
    // 79: movc r0.z, r0.w, l(1.00000000e+00), r0.z
    r0.z = select(r0.z, 1.0, (r0i.w != i32(0i)));
    // 80: mul r0.z, r0.z, cb2[11].z
    r0.z = r0.z * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 81: max r0.w, cb0[7].y, cb0[7].x
    let t21 = max(ac_light_color().y, ac_light_color().x);
    r0i.w = bitcast<i32>(t21);
    // 82: max r0.w, r0.w, cb0[7].z
    let t22 = max(bitcast<f32>(r0i.w), ac_light_color().z);
    r0i.w = bitcast<i32>(t22);
    // 83: add r0.w, r0.w, l(1.00000001e-07)
    let t23 = bitcast<f32>(r0i.w) + 1.0e-7;
    r0i.w = bitcast<i32>(t23);
    // 84: div r4.xyz, cb0[7].xyzx, r0.w
    let t24 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r4i.x = bitcast<i32>(t24.x);
    r4i.y = bitcast<i32>(t24.y);
    r4i.z = bitcast<i32>(t24.z);
    // 85: dp3 r1.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t25 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r1i.w = bitcast<i32>(t25);
    // 86: mul_sat r1.w, r1.w, l(1.00000000e+01)
    let t26 = saturate(bitcast<f32>(r1i.w) * 10.0);
    r1i.w = bitcast<i32>(t26);
    // 87: mad r4.w, r1.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t27 = bitcast<f32>(r1i.w) * -2.0 + 3.0;
    r4i.w = bitcast<i32>(t27);
    // 88: mul r1.w, r1.w, r1.w
    let t28 = bitcast<f32>(r1i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t28);
    // 89: mul r1.w, r1.w, r4.w
    let t29 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.w);
    r1i.w = bitcast<i32>(t29);
    // 90: dp3 r4.w, cb0[6].xyzx, cb0[6].xyzx
    let t30 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r4i.w = bitcast<i32>(t30);
    // 91: max r4.w, r4.w, l(1.17549435e-38)
    let t31 = max(bitcast<f32>(r4i.w), 1.1754944e-38);
    r4i.w = bitcast<i32>(t31);
    // 92: rsq r4.w, r4.w
    let t32 = inverseSqrt(bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t32);
    // 93: mul r5.xyz, r4.w, cb0[6].xyzx
    let t33 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r5.x = t33.x;
    r5.y = t33.y;
    r5.z = t33.z;
    // 94: min r1.w, r1.w, l(1.00000000e+00)
    let t34 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t34);
    // 95: mad r6.xyz, cb0[6].xyzx, r4.w, -r1.xyzx
    let t35 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r6i.x = bitcast<i32>(t35.x);
    r6i.y = bitcast<i32>(t35.y);
    r6.z = t35.z;
    // 96: mad r1.xyz, r1.w, r6.xyzx, r1.xyzx
    let t36 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t36.x);
    r1i.y = bitcast<i32>(t36.y);
    r1i.z = bitcast<i32>(t36.z);
    // 97: dp3 r1.w, v7.xyzx, v7.xyzx
    let t37 = dot(v7.xyz, v7.xyz);
    r1i.w = bitcast<i32>(t37);
    // 98: rsq r1.w, r1.w
    let t38 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t38);
    // 99: mul r6.xyz, r1.w, v7.xyzx
    let t39 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * v7.xyz;
    r6i.x = bitcast<i32>(t39.x);
    r6i.y = bitcast<i32>(t39.y);
    r6.z = t39.z;
    // 100: dp3 r1.x, r1.xyzx, r6.xyzx
    let t40 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    r1i.x = bitcast<i32>(t40);
    // 101: mov_sat r1.y, r1.x
    let t41 = saturate(bitcast<f32>(r1i.x));
    r1i.y = bitcast<i32>(t41);
    // 102: add r1.y, r1.y, l(3.00000012e-01)
    let t42 = bitcast<f32>(r1i.y) + 0.3;
    r1i.y = bitcast<i32>(t42);
    // 103: mad r1.y, r1.y, l(-7.40740716e-01), l(1.00000000e+00)
    let t43 = bitcast<f32>(r1i.y) * -0.7407407 + 1.0;
    r1i.y = bitcast<i32>(t43);
    // 104: div r0.xy, r0.xyxx, v1.w
    let t44 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t44.x);
    r0i.y = bitcast<i32>(t44.y);
    // 105: min r1.z, cb0[11].x, cb2[11].y
    let t45 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r1i.z = bitcast<i32>(t45);
    // 106: ftoi r1.z, r1.z
    r1i.z = i32(bitcast<f32>(r1i.z));
    // 107: add r7.xyz, v2.xyzx, -cb0[20].xyzx
    let t46 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r7i.x = bitcast<i32>(t46.x);
    r7i.y = bitcast<i32>(t46.y);
    r7i.z = bitcast<i32>(t46.z);
    // 108: dp3 r1.w, r7.xyzx, r7.xyzx
    let t47 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r1i.w = bitcast<i32>(t47);
    // 109: mad_sat r1.w, r1.w, cb3[31].x, cb3[31].y
    let t48 = saturate(bitcast<f32>(r1i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r1i.w = bitcast<i32>(t48);
    // 110: mov r7.xyz, l(0, 0, 0, 0)
    let t49 = vec3<i32>(0i, 0i, 0i);
    r7i.x = t49.x;
    r7i.y = t49.y;
    r7i.z = t49.z;
    // 111: mov r4.w, l(0)
    r4i.w = 0i;
    // 112: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 113: uge r5.w, r4.w, r1.z
        r5i.w = select(i32(0i), i32(-1i), bitcast<u32>(r4i.w) >= bitcast<u32>(r1i.z));
        // 114: breakp_nz r5.w
        if (r5i.w != 0i) { break; }
        // 115: ushr r5.w, r4.w, l(2)
        r5i.w = bitcast<i32>(bitcast<u32>(r4i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 116: and r7.w, r4.w, l(3)
        r7i.w = r4i.w & 3i;
        // 117: dp4 r5.w, cb2[r5.w + 12].xyzw, icb[r7.w + 0].xyzw
        let t50 = dot(ac_per_draw(r5i.w + 12).xyzw, ac_eyelash_up_icb[r7i.w + 0].xyzw);
        r5i.w = bitcast<i32>(t50);
        // 118: ftoi r5.w, r5.w
        r5i.w = i32(bitcast<f32>(r5i.w));
        // 119: mad r8.xyz, -v2.xyzx, cb1[r5.w + 0].w, cb1[r5.w + 0].xyzx
        let t51 = (-v2.xyz) * ac_add_light(i, r5i.w, 0).www + ac_add_light(i, r5i.w, 0).xyz;
        r8i.x = bitcast<i32>(t51.x);
        r8i.y = bitcast<i32>(t51.y);
        r8i.z = bitcast<i32>(t51.z);
        // 120: dp3 r7.w, r8.xyzx, r8.xyzx
        let t52 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
        r7i.w = bitcast<i32>(t52);
        // 121: max r7.w, r7.w, l(6.10351563e-05)
        let t53 = max(bitcast<f32>(r7i.w), 6.1035156e-5);
        r7i.w = bitcast<i32>(t53);
        // 122: rsq r8.w, r7.w
        let t54 = inverseSqrt(bitcast<f32>(r7i.w));
        r8i.w = bitcast<i32>(t54);
        // 123: mul r8.xyz, r8.w, r8.xyzx
        let t55 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
        r8i.x = bitcast<i32>(t55.x);
        r8i.y = bitcast<i32>(t55.y);
        r8i.z = bitcast<i32>(t55.z);
        // 124: rcp r8.w, r7.w
        let t56 = 1.0 / bitcast<f32>(r7i.w);
        r8i.w = bitcast<i32>(t56);
        // 125: mul r7.w, r7.w, cb1[r5.w + 512].x
        let t57 = bitcast<f32>(r7i.w) * ac_add_light(i, r5i.w, 512).x;
        r7i.w = bitcast<i32>(t57);
        // 126: mad r7.w, -r7.w, r7.w, l(1.00000000e+00)
        let t58 = (-bitcast<f32>(r7i.w)) * bitcast<f32>(r7i.w) + 1.0;
        r7i.w = bitcast<i32>(t58);
        // 127: max r7.w, r7.w, l(0.00000000e+00)
        let t59 = max(bitcast<f32>(r7i.w), 0.0);
        r7i.w = bitcast<i32>(t59);
        // 128: mul r7.w, r7.w, r7.w
        let t60 = bitcast<f32>(r7i.w) * bitcast<f32>(r7i.w);
        r7i.w = bitcast<i32>(t60);
        // 129: mul r7.w, r7.w, r8.w
        let t61 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w);
        r7i.w = bitcast<i32>(t61);
        // 130: dp3 r8.w, cb1[r5.w + 768].xyzx, r8.xyzx
        let t62 = dot(ac_add_light(i, r5i.w, 768).xyz, vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
        r8i.w = bitcast<i32>(t62);
        // 131: mad_sat r8.w, r8.w, cb1[r5.w + 512].z, cb1[r5.w + 512].w
        let t63 = saturate(bitcast<f32>(r8i.w) * ac_add_light(i, r5i.w, 512).z + ac_add_light(i, r5i.w, 512).w);
        r8i.w = bitcast<i32>(t63);
        // 132: mul r8.w, r8.w, r8.w
        let t64 = bitcast<f32>(r8i.w) * bitcast<f32>(r8i.w);
        r8i.w = bitcast<i32>(t64);
        // 133: mul r7.w, r7.w, r8.w
        let t65 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w);
        r7i.w = bitcast<i32>(t65);
        // 134: ftoi r8.w, cb3[r5.w + 33].w
        r8i.w = i32(ac_add_shadow(r5i.w, 33).w);
        // 135: ige r9.x, r8.w, l(0)
        r9i.x = select(i32(0i), i32(-1i), r8i.w >= 0i);
        // 136: if_nz r9.x
        if (r9i.x != 0i) {
            // 137: ne r9.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r5.w + 33].z
            r9i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r5i.w, 33).z);
            // 138: if_nz r9.x
            if (r9i.x != 0i) {
                // 139: ge r9.xyz, |r8.zzyz|, |r8.xyxx|
                let t66 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.z), bitcast<f32>(r8i.y))) >= abs(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.x))));
                r9i.x = t66.x;
                r9i.y = t66.y;
                r9i.z = t66.z;
                // 140: and r9.x, r9.y, r9.x
                r9i.x = r9i.y & r9i.x;
                // 141: lt r10.xyz, -r8.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t67 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.y), bitcast<f32>(r8i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r10i.x = t67.x;
                r10i.y = t67.y;
                r10i.z = t67.z;
                // 142: movc r9.yw, r10.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t68 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r10i.xy != vec2<i32>(0i)));
                r9i.y = t68.x;
                r9i.w = t68.y;
                // 143: and r10.x, r10.z, l(1065353216)
                r10i.x = r10i.z & 1065353216i;
                // 144: movc r9.z, r9.z, r9.w, r10.x
                r9i.z = select(r10i.x, r9i.w, (r9i.z != i32(0i)));
                // 145: movc r9.x, r9.x, r9.y, r9.z
                r9i.x = select(r9i.z, r9i.y, (r9i.x != i32(0i)));
                // 146: round_z r9.y, cb3[r5.w + 33].w
                let t69 = trunc(ac_add_shadow(r5i.w, 33).w);
                r9i.y = bitcast<i32>(t69);
                // 147: add r9.x, r9.x, r9.y
                let t70 = bitcast<f32>(r9i.x) + bitcast<f32>(r9i.y);
                r9i.x = bitcast<i32>(t70);
                // 148: ftoi r8.w, r9.x
                r8i.w = i32(bitcast<f32>(r9i.x));
                // 149: endif
            }
            // 150: ishl r8.w, r8.w, l(2)
            r8i.w = r8i.w << (bitcast<u32>(2i) & u32(31u));
            // 151: mul r9.xyzw, v2.y, cb3[r8.w + 290].xyzw
            let t71 = v2.yyyy * ac_add_shadow(r8i.w, 290).xyzw;
            r9i.x = bitcast<i32>(t71.x);
            r9i.y = bitcast<i32>(t71.y);
            r9i.z = bitcast<i32>(t71.z);
            r9i.w = bitcast<i32>(t71.w);
            // 152: mad r9.xyzw, cb3[r8.w + 289].xyzw, v2.x, r9.xyzw
            let t72 = ac_add_shadow(r8i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
            r9i.x = bitcast<i32>(t72.x);
            r9i.y = bitcast<i32>(t72.y);
            r9i.z = bitcast<i32>(t72.z);
            r9i.w = bitcast<i32>(t72.w);
            // 153: mad r9.xyzw, cb3[r8.w + 291].xyzw, v2.z, r9.xyzw
            let t73 = ac_add_shadow(r8i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
            r9i.x = bitcast<i32>(t73.x);
            r9i.y = bitcast<i32>(t73.y);
            r9i.z = bitcast<i32>(t73.z);
            r9i.w = bitcast<i32>(t73.w);
            // 154: add r9.xyzw, r9.xyzw, cb3[r8.w + 292].xyzw
            let t74 = vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + ac_add_shadow(r8i.w, 292).xyzw;
            r9i.x = bitcast<i32>(t74.x);
            r9i.y = bitcast<i32>(t74.y);
            r9i.z = bitcast<i32>(t74.z);
            r9i.w = bitcast<i32>(t74.w);
            // 155: div r9.xyz, r9.xyzx, r9.w
            let t75 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) / vec3<f32>(bitcast<f32>(r9i.w), bitcast<f32>(r9i.w), bitcast<f32>(r9i.w));
            r9i.x = bitcast<i32>(t75.x);
            r9i.y = bitcast<i32>(t75.y);
            r9i.z = bitcast<i32>(t75.z);
            // 156: sample_c_lz_indexable(texture2d) r8.w, r9.xyxx, t3.x, s0, r9.z
            let t76 = 1.0;
            r8i.w = bitcast<i32>(t76);
            // 157: add r9.x, l(1.00000000e+00), -cb3[r5.w + 33].x
            let t77 = 1.0 + (-ac_add_shadow(r5i.w, 33).x);
            r9i.x = bitcast<i32>(t77);
            // 158: mad r8.w, r8.w, cb3[r5.w + 33].x, r9.x
            let t78 = bitcast<f32>(r8i.w) * ac_add_shadow(r5i.w, 33).x + bitcast<f32>(r9i.x);
            r8i.w = bitcast<i32>(t78);
            // 159: ge r9.x, l(0.00000000e+00), r9.z
            r9i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r9i.z));
            // 160: ge r9.y, r9.z, l(1.00000000e+00)
            r9i.y = select(i32(0i), i32(-1i), bitcast<f32>(r9i.z) >= 1.0);
            // 161: or r9.x, r9.y, r9.x
            r9i.x = r9i.y | r9i.x;
            // 162: movc r8.w, r9.x, l(1.00000000e+00), r8.w
            r8i.w = select(r8i.w, bitcast<i32>(1.0), (r9i.x != i32(0i)));
            // 163: else
        } else {
            // 164: mov r8.w, l(1.00000000e+00)
            r8i.w = bitcast<i32>(1.0);
            // 165: endif
        }
        // 166: add r9.x, -r8.w, l(1.00000000e+00)
        let t79 = (-bitcast<f32>(r8i.w)) + 1.0;
        r9i.x = bitcast<i32>(t79);
        // 167: mad r8.w, r1.w, r9.x, r8.w
        let t80 = bitcast<f32>(r1i.w) * bitcast<f32>(r9i.x) + bitcast<f32>(r8i.w);
        r8i.w = bitcast<i32>(t80);
        // 168: and r9.x, cb2[10].x, cb1[r5.w + 1280].x
        r9i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r5i.w, 1280).x);
        // 169: mul r7.w, r7.w, r8.w
        let t81 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w);
        r7i.w = bitcast<i32>(t81);
        // 170: mul r9.yzw, r7.w, cb1[r5.w + 256].xxyz
        let t82 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * ac_add_light(i, r5i.w, 256).xyz;
        r9i.y = bitcast<i32>(t82.x);
        r9i.z = bitcast<i32>(t82.y);
        r9i.w = bitcast<i32>(t82.z);
        // 171: dp3_sat r5.w, r6.xyzx, r8.xyzx
        let t83 = saturate(dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))));
        r5i.w = bitcast<i32>(t83);
        // 172: mad r8.xyz, r9.yzwy, r5.w, r7.xyzx
        let t84 = vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
        r8i.x = bitcast<i32>(t84.x);
        r8i.y = bitcast<i32>(t84.y);
        r8i.z = bitcast<i32>(t84.z);
        // 173: movc r7.xyz, r9.x, r8.xyzx, r7.xyzx
        let t85 = select(r7i.xyz, r8i.xyz, (r9i.xxx != vec3<i32>(0i)));
        r7i.x = t85.x;
        r7i.y = t85.y;
        r7i.z = t85.z;
        // 174: iadd r4.w, r4.w, l(1)
        r4i.w = r4i.w + 1i;
        // 175: endloop
    }
    // 176: mov r8.xyz, l(0, 0, 0, 0)
    let t86 = vec3<i32>(0i, 0i, 0i);
    r8i.x = t86.x;
    r8i.y = t86.y;
    r8i.z = t86.z;
    // 177: mov r4.w, l(0)
    r4i.w = 0i;
    // 178: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 179: uge r5.w, r4.w, r1.z
        r5i.w = select(i32(0i), i32(-1i), bitcast<u32>(r4i.w) >= bitcast<u32>(r1i.z));
        // 180: breakp_nz r5.w
        if (r5i.w != 0i) { break; }
        // 181: ushr r5.w, r4.w, l(2)
        r5i.w = bitcast<i32>(bitcast<u32>(r4i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 182: and r7.w, r4.w, l(3)
        r7i.w = r4i.w & 3i;
        // 183: dp4 r5.w, cb2[r5.w + 12].xyzw, icb[r7.w + 0].xyzw
        let t87 = dot(ac_per_draw(r5i.w + 12).xyzw, ac_eyelash_up_icb[r7i.w + 0].xyzw);
        r5i.w = bitcast<i32>(t87);
        // 184: ftoi r5.w, r5.w
        r5i.w = i32(bitcast<f32>(r5i.w));
        // 185: mad r9.xyz, -v2.xyzx, cb1[r5.w + 0].w, cb1[r5.w + 0].xyzx
        let t88 = (-v2.xyz) * ac_add_light(i, r5i.w, 0).www + ac_add_light(i, r5i.w, 0).xyz;
        r9i.x = bitcast<i32>(t88.x);
        r9i.y = bitcast<i32>(t88.y);
        r9i.z = bitcast<i32>(t88.z);
        // 186: dp3 r7.w, r9.xyzx, r9.xyzx
        let t89 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
        r7i.w = bitcast<i32>(t89);
        // 187: max r7.w, r7.w, l(6.10351563e-05)
        let t90 = max(bitcast<f32>(r7i.w), 6.1035156e-5);
        r7i.w = bitcast<i32>(t90);
        // 188: rsq r8.w, r7.w
        let t91 = inverseSqrt(bitcast<f32>(r7i.w));
        r8i.w = bitcast<i32>(t91);
        // 189: mul r9.xyz, r8.w, r9.xyzx
        let t92 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
        r9i.x = bitcast<i32>(t92.x);
        r9i.y = bitcast<i32>(t92.y);
        r9i.z = bitcast<i32>(t92.z);
        // 190: rcp r8.w, r7.w
        let t93 = 1.0 / bitcast<f32>(r7i.w);
        r8i.w = bitcast<i32>(t93);
        // 191: mul r7.w, r7.w, cb1[r5.w + 512].x
        let t94 = bitcast<f32>(r7i.w) * ac_add_light(i, r5i.w, 512).x;
        r7i.w = bitcast<i32>(t94);
        // 192: mad r7.w, -r7.w, r7.w, l(1.00000000e+00)
        let t95 = (-bitcast<f32>(r7i.w)) * bitcast<f32>(r7i.w) + 1.0;
        r7i.w = bitcast<i32>(t95);
        // 193: max r7.w, r7.w, l(0.00000000e+00)
        let t96 = max(bitcast<f32>(r7i.w), 0.0);
        r7i.w = bitcast<i32>(t96);
        // 194: mul r7.w, r7.w, r7.w
        let t97 = bitcast<f32>(r7i.w) * bitcast<f32>(r7i.w);
        r7i.w = bitcast<i32>(t97);
        // 195: mul r7.w, r7.w, r8.w
        let t98 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w);
        r7i.w = bitcast<i32>(t98);
        // 196: dp3 r8.w, cb1[r5.w + 768].xyzx, r9.xyzx
        let t99 = dot(ac_add_light(i, r5i.w, 768).xyz, vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
        r8i.w = bitcast<i32>(t99);
        // 197: mad_sat r8.w, r8.w, cb1[r5.w + 512].z, cb1[r5.w + 512].w
        let t100 = saturate(bitcast<f32>(r8i.w) * ac_add_light(i, r5i.w, 512).z + ac_add_light(i, r5i.w, 512).w);
        r8i.w = bitcast<i32>(t100);
        // 198: mul r8.w, r8.w, r8.w
        let t101 = bitcast<f32>(r8i.w) * bitcast<f32>(r8i.w);
        r8i.w = bitcast<i32>(t101);
        // 199: mul r7.w, r7.w, r8.w
        let t102 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w);
        r7i.w = bitcast<i32>(t102);
        // 200: ftoi r8.w, cb3[r5.w + 33].w
        r8i.w = i32(ac_add_shadow(r5i.w, 33).w);
        // 201: ige r9.w, r8.w, l(0)
        r9i.w = select(i32(0i), i32(-1i), r8i.w >= 0i);
        // 202: if_nz r9.w
        if (r9i.w != 0i) {
            // 203: ne r9.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r5.w + 33].z
            r9i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r5i.w, 33).z);
            // 204: if_nz r9.w
            if (r9i.w != 0i) {
                // 205: ge r10.xyz, |r9.zzyz|, |r9.xyxx|
                let t103 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.y))) >= abs(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.x))));
                r10i.x = t103.x;
                r10i.y = t103.y;
                r10i.z = t103.z;
                // 206: and r9.w, r10.y, r10.x
                r9i.w = r10i.y & r10i.x;
                // 207: lt r10.xyw, -r9.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t104 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.y), bitcast<f32>(r9i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r10i.x = t104.x;
                r10i.y = t104.y;
                r10i.w = t104.z;
                // 208: movc r10.xy, r10.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t105 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r10i.xy != vec2<i32>(0i)));
                r10i.x = t105.x;
                r10i.y = t105.y;
                // 209: and r10.w, r10.w, l(1065353216)
                r10i.w = r10i.w & 1065353216i;
                // 210: movc r10.y, r10.z, r10.y, r10.w
                r10i.y = select(r10i.w, r10i.y, (r10i.z != i32(0i)));
                // 211: movc r9.w, r9.w, r10.x, r10.y
                r9i.w = select(r10i.y, r10i.x, (r9i.w != i32(0i)));
                // 212: round_z r10.x, cb3[r5.w + 33].w
                let t106 = trunc(ac_add_shadow(r5i.w, 33).w);
                r10i.x = bitcast<i32>(t106);
                // 213: add r9.w, r9.w, r10.x
                let t107 = bitcast<f32>(r9i.w) + bitcast<f32>(r10i.x);
                r9i.w = bitcast<i32>(t107);
                // 214: ftoi r8.w, r9.w
                r8i.w = i32(bitcast<f32>(r9i.w));
                // 215: endif
            }
            // 216: ishl r8.w, r8.w, l(2)
            r8i.w = r8i.w << (bitcast<u32>(2i) & u32(31u));
            // 217: mul r10.xyzw, v2.y, cb3[r8.w + 290].xyzw
            let t108 = v2.yyyy * ac_add_shadow(r8i.w, 290).xyzw;
            r10i.x = bitcast<i32>(t108.x);
            r10i.y = bitcast<i32>(t108.y);
            r10i.z = bitcast<i32>(t108.z);
            r10i.w = bitcast<i32>(t108.w);
            // 218: mad r10.xyzw, cb3[r8.w + 289].xyzw, v2.x, r10.xyzw
            let t109 = ac_add_shadow(r8i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
            r10i.x = bitcast<i32>(t109.x);
            r10i.y = bitcast<i32>(t109.y);
            r10i.z = bitcast<i32>(t109.z);
            r10i.w = bitcast<i32>(t109.w);
            // 219: mad r10.xyzw, cb3[r8.w + 291].xyzw, v2.z, r10.xyzw
            let t110 = ac_add_shadow(r8i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
            r10i.x = bitcast<i32>(t110.x);
            r10i.y = bitcast<i32>(t110.y);
            r10i.z = bitcast<i32>(t110.z);
            r10i.w = bitcast<i32>(t110.w);
            // 220: add r10.xyzw, r10.xyzw, cb3[r8.w + 292].xyzw
            let t111 = vec4<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) + ac_add_shadow(r8i.w, 292).xyzw;
            r10i.x = bitcast<i32>(t111.x);
            r10i.y = bitcast<i32>(t111.y);
            r10i.z = bitcast<i32>(t111.z);
            r10i.w = bitcast<i32>(t111.w);
            // 221: div r10.xyz, r10.xyzx, r10.w
            let t112 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) / vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w));
            r10i.x = bitcast<i32>(t112.x);
            r10i.y = bitcast<i32>(t112.y);
            r10i.z = bitcast<i32>(t112.z);
            // 222: sample_c_lz_indexable(texture2d) r8.w, r10.xyxx, t3.x, s0, r10.z
            let t113 = 1.0;
            r8i.w = bitcast<i32>(t113);
            // 223: add r9.w, l(1.00000000e+00), -cb3[r5.w + 33].x
            let t114 = 1.0 + (-ac_add_shadow(r5i.w, 33).x);
            r9i.w = bitcast<i32>(t114);
            // 224: mad r8.w, r8.w, cb3[r5.w + 33].x, r9.w
            let t115 = bitcast<f32>(r8i.w) * ac_add_shadow(r5i.w, 33).x + bitcast<f32>(r9i.w);
            r8i.w = bitcast<i32>(t115);
            // 225: ge r9.w, l(0.00000000e+00), r10.z
            r9i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r10i.z));
            // 226: ge r10.x, r10.z, l(1.00000000e+00)
            r10i.x = select(i32(0i), i32(-1i), bitcast<f32>(r10i.z) >= 1.0);
            // 227: or r9.w, r9.w, r10.x
            r9i.w = r9i.w | r10i.x;
            // 228: movc r8.w, r9.w, l(1.00000000e+00), r8.w
            r8i.w = select(r8i.w, bitcast<i32>(1.0), (r9i.w != i32(0i)));
            // 229: else
        } else {
            // 230: mov r8.w, l(1.00000000e+00)
            r8i.w = bitcast<i32>(1.0);
            // 231: endif
        }
        // 232: add r9.w, -r8.w, l(1.00000000e+00)
        let t116 = (-bitcast<f32>(r8i.w)) + 1.0;
        r9i.w = bitcast<i32>(t116);
        // 233: mad r8.w, r1.w, r9.w, r8.w
        let t117 = bitcast<f32>(r1i.w) * bitcast<f32>(r9i.w) + bitcast<f32>(r8i.w);
        r8i.w = bitcast<i32>(t117);
        // 234: and r9.w, cb2[10].x, cb1[r5.w + 1280].x
        r9i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r5i.w, 1280).x);
        // 235: mul r7.w, r7.w, r8.w
        let t118 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w);
        r7i.w = bitcast<i32>(t118);
        // 236: mul r10.xyz, r7.w, cb1[r5.w + 256].xyzx
        let t119 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * ac_add_light(i, r5i.w, 256).xyz;
        r10i.x = bitcast<i32>(t119.x);
        r10i.y = bitcast<i32>(t119.y);
        r10i.z = bitcast<i32>(t119.z);
        // 237: dp3 r5.w, r9.xyzx, r6.xyzx
        let t120 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
        r5i.w = bitcast<i32>(t120);
        // 238: mad r5.w, r5.w, l(5.00000000e-01), l(5.00000000e-01)
        let t121 = bitcast<f32>(r5i.w) * 0.5 + 0.5;
        r5i.w = bitcast<i32>(t121);
        // 239: mad r9.xyz, r5.w, r10.xyzx, r8.xyzx
        let t122 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
        r9i.x = bitcast<i32>(t122.x);
        r9i.y = bitcast<i32>(t122.y);
        r9i.z = bitcast<i32>(t122.z);
        // 240: movc r8.xyz, r9.w, r9.xyzx, r8.xyzx
        let t123 = select(r8i.xyz, r9i.xyz, (r9i.www != vec3<i32>(0i)));
        r8i.x = t123.x;
        r8i.y = t123.y;
        r8i.z = t123.z;
        // 241: iadd r4.w, r4.w, l(1)
        r4i.w = r4i.w + 1i;
        // 242: endloop
    }
    // 243: add r8.xyz, -r7.xyzx, r8.xyzx
    let t124 = (-vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t124.x);
    r8i.y = bitcast<i32>(t124.y);
    r8i.z = bitcast<i32>(t124.z);
    // 244: mad r7.xyz, r8.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t125 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t125.x);
    r7i.y = bitcast<i32>(t125.y);
    r7i.z = bitcast<i32>(t125.z);
    // 245: log r8.xyz, r7.xyzx
    let t126 = log2(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = bitcast<i32>(t126.x);
    r8i.y = bitcast<i32>(t126.y);
    r8i.z = bitcast<i32>(t126.z);
    // 246: mul r8.xyz, r8.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t127 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r8i.x = bitcast<i32>(t127.x);
    r8i.y = bitcast<i32>(t127.y);
    r8i.z = bitcast<i32>(t127.z);
    // 247: max r8.xyz, r8.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t128 = max(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r8i.x = bitcast<i32>(t128.x);
    r8i.y = bitcast<i32>(t128.y);
    r8i.z = bitcast<i32>(t128.z);
    // 248: min r8.xyz, r8.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t129 = min(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r8i.x = bitcast<i32>(t129.x);
    r8i.y = bitcast<i32>(t129.y);
    r8i.z = bitcast<i32>(t129.z);
    // 249: mov_sat r7.xyz, r7.xyzx
    let t130 = saturate(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r7i.x = bitcast<i32>(t130.x);
    r7i.y = bitcast<i32>(t130.y);
    r7i.z = bitcast<i32>(t130.z);
    // 250: add r7.xyz, r8.xyzx, r7.xyzx
    let t131 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t131.x);
    r7i.y = bitcast<i32>(t131.y);
    r7i.z = bitcast<i32>(t131.z);
    // 251: dp3 r1.z, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t132 = dot(vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.z = bitcast<i32>(t132);
    // 252: add r1.w, -r1.y, l(1.00000000e+00)
    let t133 = (-bitcast<f32>(r1i.y)) + 1.0;
    r1i.w = bitcast<i32>(t133);
    // 253: mad_sat r0.z, r0.z, r1.w, r1.z
    r0.z = saturate(r0.z * bitcast<f32>(r1i.w) + bitcast<f32>(r1i.z));
    // 254: max r8.xyz, r4.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t134 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r8i.x = bitcast<i32>(t134.x);
    r8i.y = bitcast<i32>(t134.y);
    r8i.z = bitcast<i32>(t134.z);
    // 255: min r8.xyz, r8.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t135 = min(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r8i.x = bitcast<i32>(t135.x);
    r8i.y = bitcast<i32>(t135.y);
    r8i.z = bitcast<i32>(t135.z);
    // 256: dp3 r1.w, r8.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t136 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r1i.w = bitcast<i32>(t136);
    // 257: ge r4.w, r8.y, r8.z
    r4i.w = select(i32(0i), i32(-1i), bitcast<f32>(r8i.y) >= bitcast<f32>(r8i.z));
    // 258: and r4.w, r4.w, l(1065353216)
    r4i.w = r4i.w & 1065353216i;
    // 259: add r9.xy, -r8.zyzz, r8.yzyy
    let t137 = (-vec2<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.y))) + vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r9i.x = bitcast<i32>(t137.x);
    r9i.y = bitcast<i32>(t137.y);
    // 260: mad r9.xy, r4.w, r9.xyxx, r8.zyzz
    let t138 = vec2<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.y));
    r9i.x = bitcast<i32>(t138.x);
    r9i.y = bitcast<i32>(t138.y);
    // 261: ge r4.w, r8.x, r9.x
    r4i.w = select(i32(0i), i32(-1i), bitcast<f32>(r8i.x) >= bitcast<f32>(r9i.x));
    // 262: and r4.w, r4.w, l(1065353216)
    r4i.w = r4i.w & 1065353216i;
    // 263: mov r9.z, r8.x
    r9i.z = r8i.x;
    // 264: add r10.xyz, -r9.xyzx, r9.zyxz
    let t139 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.y), bitcast<f32>(r9i.x));
    r10i.x = bitcast<i32>(t139.x);
    r10i.y = bitcast<i32>(t139.y);
    r10i.z = bitcast<i32>(t139.z);
    // 265: mad r9.xyz, r4.w, r10.xyzx, r9.xyzx
    let t140 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t140.x);
    r9i.y = bitcast<i32>(t140.y);
    r9i.z = bitcast<i32>(t140.z);
    // 266: min r4.w, r9.y, r9.z
    let t141 = min(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r4i.w = bitcast<i32>(t141);
    // 267: add r4.w, -r4.w, r9.x
    let t142 = (-bitcast<f32>(r4i.w)) + bitcast<f32>(r9i.x);
    r4i.w = bitcast<i32>(t142);
    // 268: add r5.w, r9.x, l(1.00000001e-10)
    let t143 = bitcast<f32>(r9i.x) + 1.0e-10;
    r5i.w = bitcast<i32>(t143);
    // 269: div r4.w, r4.w, r5.w
    let t144 = bitcast<f32>(r4i.w) / bitcast<f32>(r5i.w);
    r4i.w = bitcast<i32>(t144);
    // 270: mad r1.w, r1.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t145 = bitcast<f32>(r1i.w) * -0.3 + 0.3;
    r1i.w = bitcast<i32>(t145);
    // 271: max r0.w, r0.w, l(0.00000000e+00)
    let t146 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t146);
    // 272: max r1.w, r0.w, r1.w
    let t147 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t147);
    // 273: mul r8.xyz, r1.w, r8.xyzx
    let t148 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t148.x);
    r8i.y = bitcast<i32>(t148.y);
    r8i.z = bitcast<i32>(t148.z);
    // 274: mad r1.w, r4.w, l(2.50000000e-01), l(1.00000000e+00)
    let t149 = bitcast<f32>(r4i.w) * 0.25 + 1.0;
    r1i.w = bitcast<i32>(t149);
    // 275: mul r8.xyz, r1.w, r8.xyzx
    let t150 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t150.x);
    r8i.y = bitcast<i32>(t150.y);
    r8i.z = bitcast<i32>(t150.z);
    // 276: log r9.xyz, r8.xyzx
    let t151 = log2(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r9i.x = bitcast<i32>(t151.x);
    r9i.y = bitcast<i32>(t151.y);
    r9i.z = bitcast<i32>(t151.z);
    // 277: mul r10.xyz, r9.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t152 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r10i.x = bitcast<i32>(t152.x);
    r10i.y = bitcast<i32>(t152.y);
    r10i.z = bitcast<i32>(t152.z);
    // 278: max r10.xyz, r10.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t153 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r10i.x = bitcast<i32>(t153.x);
    r10i.y = bitcast<i32>(t153.y);
    r10i.z = bitcast<i32>(t153.z);
    // 279: min r10.xyz, r10.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t154 = min(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r10i.x = bitcast<i32>(t154.x);
    r10i.y = bitcast<i32>(t154.y);
    r10i.z = bitcast<i32>(t154.z);
    // 280: mov_sat r8.xyz, r8.xyzx
    let t155 = saturate(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r8i.x = bitcast<i32>(t155.x);
    r8i.y = bitcast<i32>(t155.y);
    r8i.z = bitcast<i32>(t155.z);
    // 281: add r10.xyz, r10.xyzx, r8.xyzx
    let t156 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r10i.x = bitcast<i32>(t156.x);
    r10i.y = bitcast<i32>(t156.y);
    r10i.z = bitcast<i32>(t156.z);
    // 282: dp3 r1.w, r10.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t157 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t157);
    // 283: mad r5.w, r0.z, l(6.99999988e-01), l(3.00000012e-01)
    let t158 = r0.z * 0.7 + 0.3;
    r5i.w = bitcast<i32>(t158);
    // 284: mad r1.w, r1.w, l(8.00000012e-01), l(2.00000003e-01)
    let t159 = bitcast<f32>(r1i.w) * 0.8 + 0.2;
    r1i.w = bitcast<i32>(t159);
    // 285: mul r1.w, r1.w, r5.w
    let t160 = bitcast<f32>(r1i.w) * bitcast<f32>(r5i.w);
    r1i.w = bitcast<i32>(t160);
    // 286: min r11.xy, r1.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t161 = min(vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), vec2<f32>(1.0, 10.0));
    r11.x = t161.x;
    r11.y = t161.y;
    // 287: mad r12.xyzw, r11.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r12 = r11.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 288: add r1.w, r11.y, l(-1.00000000e+00)
    let t162 = r11.y + -1.0;
    r1i.w = bitcast<i32>(t162);
    // 289: mul r1.w, r1.w, l(1.11111112e-01)
    let t163 = bitcast<f32>(r1i.w) * 0.11111111;
    r1i.w = bitcast<i32>(t163);
    // 290: max r1.w, r1.w, l(0.00000000e+00)
    let t164 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t164);
    // 291: add r11.yzw, -r12.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t165 = (-r12.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r11.y = t165.x;
    r11.z = t165.y;
    r11.w = t165.z;
    // 292: mad r11.yzw, r1.w, r11.yyzw, r12.xxyz
    let t166 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r11.yzw + r12.xyz;
    r11.y = t166.x;
    r11.z = t166.y;
    r11.w = t166.z;
    // 293: add r1.w, r3.y, r3.x
    let t167 = r3.y + r3.x;
    r1i.w = bitcast<i32>(t167);
    // 294: add r1.w, r3.z, r1.w
    let t168 = r3.z + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t168);
    // 295: mad r1.w, r1.w, l(-6.66666701e-02), l(2.00000003e-01)
    let t169 = bitcast<f32>(r1i.w) * -0.06666667 + 0.2;
    r1i.w = bitcast<i32>(t169);
    // 296: add_sat r11.yzw, r1.w, r11.yyzw
    let t170 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r11.yzw);
    r11.y = t170.x;
    r11.z = t170.y;
    r11.w = t170.z;
    // 297: mul_sat r12.xy, cb4[8].xyxx, l(8.99999976e-01, 1.00001001e+00, 0.00000000e+00, 0.00000000e+00)
    let t171 = saturate(m.ext[8].xy * vec2<f32>(0.9, 1.00001));
    r12.x = t171.x;
    r12.y = t171.y;
    // 298: ge r1.w, r2.y, r2.z
    r1i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 299: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 300: mov r13.xy, r2.zyzz
    let t172 = r2.zy;
    r13.x = t172.x;
    r13.y = t172.y;
    // 301: mov r13.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t173 = vec2<f32>(-1.0, 0.6666667);
    r13.z = t173.x;
    r13.w = t173.y;
    // 302: add r14.xy, r2.yzyy, -r13.xyxx
    let t174 = r2.yz + (-r13.xy);
    r14.x = t174.x;
    r14.y = t174.y;
    // 303: mov r14.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t175 = vec2<f32>(1.0, -1.0);
    r14.z = t175.x;
    r14.w = t175.y;
    // 304: mad r13.xyzw, r1.w, r14.xyzw, r13.xyzw
    r13 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xyzw + r13.xyzw;
    // 305: ge r1.w, r2.x, r13.x
    r1i.w = select(i32(0i), i32(-1i), r2.x >= r13.x);
    // 306: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 307: mov r14.xyz, r13.xywx
    let t176 = r13.xyw;
    r14.x = t176.x;
    r14.y = t176.y;
    r14.z = t176.z;
    // 308: mov r14.w, r2.x
    r14.w = r2.x;
    // 309: mov r13.xyw, r14.wywx
    let t177 = r14.wyx;
    r13.x = t177.x;
    r13.y = t177.y;
    r13.w = t177.z;
    // 310: add r13.xyzw, -r14.xyzw, r13.xyzw
    r13 = (-r14.xyzw) + r13.xyzw;
    // 311: mad r13.xyzw, r1.w, r13.xyzw, r14.xyzw
    r13 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r13.xyzw + r14.xyzw;
    // 312: min r1.w, r13.y, r13.w
    let t178 = min(r13.y, r13.w);
    r1i.w = bitcast<i32>(t178);
    // 313: add r1.w, -r1.w, r13.x
    let t179 = (-bitcast<f32>(r1i.w)) + r13.x;
    r1i.w = bitcast<i32>(t179);
    // 314: add r5.w, -r13.y, r13.w
    let t180 = (-r13.y) + r13.w;
    r5i.w = bitcast<i32>(t180);
    // 315: mad r7.w, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t181 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r7i.w = bitcast<i32>(t181);
    // 316: div r5.w, r5.w, r7.w
    let t182 = bitcast<f32>(r5i.w) / bitcast<f32>(r7i.w);
    r5i.w = bitcast<i32>(t182);
    // 317: add r5.w, r5.w, r13.z
    let t183 = bitcast<f32>(r5i.w) + r13.z;
    r5i.w = bitcast<i32>(t183);
    // 318: add r7.w, r13.x, l(1.00000001e-10)
    let t184 = r13.x + 1.0e-10;
    r7i.w = bitcast<i32>(t184);
    // 319: div r1.w, r1.w, r7.w
    let t185 = bitcast<f32>(r1i.w) / bitcast<f32>(r7i.w);
    r1i.w = bitcast<i32>(t185);
    // 320: mul r7.w, r13.x, l(5.00000000e+01)
    let t186 = r13.x * 50.0;
    r7i.w = bitcast<i32>(t186);
    // 321: mov_sat r7.w, r7.w
    let t187 = saturate(bitcast<f32>(r7i.w));
    r7i.w = bitcast<i32>(t187);
    // 322: mad r8.w, r1.w, l(5.00000000e-01), l(5.00000000e-01)
    let t188 = bitcast<f32>(r1i.w) * 0.5 + 0.5;
    r8i.w = bitcast<i32>(t188);
    // 323: mul r7.w, r7.w, r8.w
    let t189 = bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w);
    r7i.w = bitcast<i32>(t189);
    // 324: mad r8.w, r13.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t190 = r13.x * -0.4 + 1.2;
    r8i.w = bitcast<i32>(t190);
    // 325: mul_sat r7.w, r7.w, r8.w
    let t191 = saturate(bitcast<f32>(r7i.w) * bitcast<f32>(r8i.w));
    r7i.w = bitcast<i32>(t191);
    // 326: add r13.xyz, |r5.w|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t192 = abs(vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r13.x = t192.x;
    r13.y = t192.y;
    r13.z = t192.z;
    // 327: frc r13.xyz, r13.xyzx
    let t193 = fract(r13.xyz);
    r13.x = t193.x;
    r13.y = t193.y;
    r13.z = t193.z;
    // 328: mad r13.xyz, r13.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t194 = r13.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r13.x = t194.x;
    r13.y = t194.y;
    r13.z = t194.z;
    // 329: add_sat r13.xyz, |r13.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t195 = saturate(abs(r13.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r13.x = t195.x;
    r13.y = t195.y;
    r13.z = t195.z;
    // 330: add r13.xyz, r13.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t196 = r13.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r13.x = t196.x;
    r13.y = t196.y;
    r13.z = t196.z;
    // 331: mad r13.xyz, r7.w, r13.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t197 = vec3<f32>(bitcast<f32>(r7i.w), bitcast<f32>(r7i.w), bitcast<f32>(r7i.w)) * r13.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r13.x = t197.x;
    r13.y = t197.y;
    r13.z = t197.z;
    // 332: add_sat r1.w, r1.w, r1.w
    let t198 = saturate(bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t198);
    // 333: mad r13.xyz, r13.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t199 = r13.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r13.x = t199.x;
    r13.y = t199.y;
    r13.z = t199.z;
    // 334: mad r13.xyz, r1.w, r13.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t200 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r13.xyz + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r13.x = t200.x;
    r13.y = t200.y;
    r13.z = t200.z;
    // 335: mad r14.xy, r11.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t201 = r11.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r14.x = t201.x;
    r14.y = t201.y;
    // 336: add r1.w, r1.x, r12.w
    let t202 = bitcast<f32>(r1i.x) + r12.w;
    r1i.w = bitcast<i32>(t202);
    // 337: add r5.w, -r14.x, l(1.00000000e+00)
    let t203 = (-r14.x) + 1.0;
    r5i.w = bitcast<i32>(t203);
    // 338: mul r1.w, r1.w, r5.w
    let t204 = bitcast<f32>(r1i.w) * bitcast<f32>(r5i.w);
    r1i.w = bitcast<i32>(t204);
    // 339: add r5.w, r12.w, r12.w
    let t205 = r12.w + r12.w;
    r5i.w = bitcast<i32>(t205);
    // 340: div r1.w, r1.w, r5.w
    let t206 = bitcast<f32>(r1i.w) / bitcast<f32>(r5i.w);
    r1i.w = bitcast<i32>(t206);
    // 341: add_sat r1.w, r1.w, r14.x
    let t207 = saturate(bitcast<f32>(r1i.w) + r14.x);
    r1i.w = bitcast<i32>(t207);
    // 342: min r1.w, r11.x, r1.w
    let t208 = min(r11.x, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t208);
    // 343: add r13.xyz, -r11.yzwy, r13.xyzx
    let t209 = (-r11.yzw) + r13.xyz;
    r13.x = t209.x;
    r13.y = t209.y;
    r13.z = t209.z;
    // 344: mad r13.xyz, r1.w, r13.xyzx, r11.yzwy
    let t210 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r13.xyz + r11.yzw;
    r13.x = t210.x;
    r13.y = t210.y;
    r13.z = t210.z;
    // 345: dp2 r1.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r4.xzxx
    let t211 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.z)));
    r1i.w = bitcast<i32>(t211);
    // 346: dp3 r5.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t212 = dot(r13.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t212);
    // 347: mul r7.w, r12.x, l(8.00000012e-01)
    let t213 = r12.x * 0.8;
    r7i.w = bitcast<i32>(t213);
    // 348: mad r1.w, r12.x, l(-6.00000024e-01), r1.w
    let t214 = r12.x * -0.6 + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t214);
    // 349: add r1.xw, r1.xxxw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 3.00000012e-01)
    let t215 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w)) + vec2<f32>(1.0, 0.3);
    r1i.x = bitcast<i32>(t215.x);
    r1i.w = bitcast<i32>(t215.y);
    // 350: add r14.xzw, -r13.xxyz, r5.w
    let t216 = (-r13.xyz) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r14.x = t216.x;
    r14.z = t216.y;
    r14.w = t216.z;
    // 351: mad r13.xyz, r1.w, r14.xzwx, r13.xyzx
    let t217 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xzw + r13.xyz;
    r13.x = t217.x;
    r13.y = t217.y;
    r13.z = t217.z;
    // 352: mov r6.w, l(1.00000000e+00)
    r6i.w = bitcast<i32>(1.0);
    // 353: dp4 r15.x, cb2[25].xyzw, r6.xyzw
    r15.x = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z, bitcast<f32>(r6i.w)));
    // 354: dp4 r15.y, cb2[26].xyzw, r6.xyzw
    r15.y = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z, bitcast<f32>(r6i.w)));
    // 355: dp4 r15.z, cb2[27].xyzw, r6.xyzw
    r15.z = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z, bitcast<f32>(r6i.w)));
    // 356: mul r16.xyzw, r6.yzzx, r6.xyzz
    r16 = vec4<f32>(bitcast<f32>(r6i.y), r6.z, r6.z, bitcast<f32>(r6i.x)) * vec4<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z, r6.z);
    // 357: dp4 r17.x, cb2[28].xyzw, r16.xyzw
    r17.x = dot(ac_sh(3).xyzw, r16.xyzw);
    // 358: dp4 r17.y, cb2[29].xyzw, r16.xyzw
    r17.y = dot(ac_sh(4).xyzw, r16.xyzw);
    // 359: dp4 r17.z, cb2[30].xyzw, r16.xyzw
    r17.z = dot(ac_sh(5).xyzw, r16.xyzw);
    // 360: mul r1.w, r6.y, r6.y
    let t218 = bitcast<f32>(r6i.y) * bitcast<f32>(r6i.y);
    r1i.w = bitcast<i32>(t218);
    // 361: mad r1.w, r6.x, r6.x, -r1.w
    let t219 = bitcast<f32>(r6i.x) * bitcast<f32>(r6i.x) + (-bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t219);
    // 362: mad r14.xzw, cb2[31].xxyz, r1.w, r17.xxyz
    let t220 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r17.xyz;
    r14.x = t220.x;
    r14.z = t220.y;
    r14.w = t220.z;
    // 363: add r14.xzw, r14.xxzw, r15.xxyz
    let t221 = r14.xzw + r15.xyz;
    r14.x = t221.x;
    r14.z = t221.y;
    r14.w = t221.z;
    // 364: max r14.xzw, r14.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t222 = max(r14.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t222.x;
    r14.z = t222.y;
    r14.w = t222.z;
    // 365: dp3 r1.w, r14.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t223 = dot(r14.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t223);
    // 366: add r15.xyz, -r14.xzwx, r1.w
    let t224 = (-r14.xzw) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t224.x;
    r15.y = t224.y;
    r15.z = t224.z;
    // 367: mad_sat r14.xzw, r15.xxyz, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r14.xxzw
    let t225 = saturate(r15.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r14.xzw);
    r14.x = t225.x;
    r14.z = t225.y;
    r14.w = t225.z;
    // 368: max r9.xyz, r9.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t226 = max(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r9i.x = bitcast<i32>(t226.x);
    r9i.y = bitcast<i32>(t226.y);
    r9i.z = bitcast<i32>(t226.z);
    // 369: min r9.xyz, r9.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t227 = min(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r9i.x = bitcast<i32>(t227.x);
    r9i.y = bitcast<i32>(t227.y);
    r9i.z = bitcast<i32>(t227.z);
    // 370: add r8.xyz, r8.xyzx, r9.xyzx
    let t228 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r8i.x = bitcast<i32>(t228.x);
    r8i.y = bitcast<i32>(t228.y);
    r8i.z = bitcast<i32>(t228.z);
    // 371: max r1.w, r8.y, r8.x
    let t229 = max(bitcast<f32>(r8i.y), bitcast<f32>(r8i.x));
    r1i.w = bitcast<i32>(t229);
    // 372: max r1.w, r8.z, r1.w
    let t230 = max(bitcast<f32>(r8i.z), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t230);
    // 373: min r1.w, r1.w, l(2.09999990e+00)
    let t231 = min(bitcast<f32>(r1i.w), 2.1);
    r1i.w = bitcast<i32>(t231);
    // 374: add r1.w, r1.w, l(-1.00000000e+00)
    let t232 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t232);
    // 375: mad r1.w, r1.w, l(4.54545438e-01), l(5.00000000e-01)
    let t233 = bitcast<f32>(r1i.w) * 0.45454544 + 0.5;
    r1i.w = bitcast<i32>(t233);
    // 376: max r1.w, r1.w, l(5.00000000e-01)
    let t234 = max(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t234);
    // 377: add r8.xyz, r14.xzwx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t235 = r14.xzw + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t235.x);
    r8i.y = bitcast<i32>(t235.y);
    r8i.z = bitcast<i32>(t235.z);
    // 378: mad r8.xyz, r1.w, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t236 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t236.x);
    r8i.y = bitcast<i32>(t236.y);
    r8i.z = bitcast<i32>(t236.z);
    // 379: mad r9.xyz, r8.xyzx, l(8.99999976e-01, 8.99999976e-01, 8.99999976e-01, 0.00000000e+00), l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00)
    let t237 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(0.9, 0.9, 0.9) + vec3<f32>(0.1, 0.1, 0.1);
    r9i.x = bitcast<i32>(t237.x);
    r9i.y = bitcast<i32>(t237.y);
    r9i.z = bitcast<i32>(t237.z);
    // 380: mul r14.xzw, r0.w, r4.xxyz
    let t238 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r14.x = t238.x;
    r14.z = t238.y;
    r14.w = t238.z;
    // 381: max r1.w, r14.z, r14.x
    let t239 = max(r14.z, r14.x);
    r1i.w = bitcast<i32>(t239);
    // 382: max r1.w, r14.w, r1.w
    let t240 = max(r14.w, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t240);
    // 383: mul r1.w, r0.w, r1.w
    let t241 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t241);
    // 384: max r1.w, r1.w, l(0.00000000e+00)
    let t242 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t242);
    // 385: min r1.w, r1.w, l(2.00000000e+00)
    let t243 = min(bitcast<f32>(r1i.w), 2.0);
    r1i.w = bitcast<i32>(t243);
    // 386: mad r13.xyz, r13.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t244 = r13.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r13.x = t244.x;
    r13.y = t244.y;
    r13.z = t244.z;
    // 387: add r1.w, r1.w, l(-1.00000000e+00)
    let t245 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t245);
    // 388: mad r1.w, r1.w, l(2.50000000e-01), l(5.00000000e-01)
    let t246 = bitcast<f32>(r1i.w) * 0.25 + 0.5;
    r1i.w = bitcast<i32>(t246);
    // 389: add r14.xzw, r9.xxyz, -r13.xxyz
    let t247 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + (-r13.xyz);
    r14.x = t247.x;
    r14.z = t247.y;
    r14.w = t247.z;
    // 390: mad r13.xyz, r1.w, r14.xzwx, r13.xyzx
    let t248 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xzw + r13.xyz;
    r13.x = t248.x;
    r13.y = t248.y;
    r13.z = t248.z;
    // 391: mad r8.xyz, r8.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t249 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r8i.x = bitcast<i32>(t249.x);
    r8i.y = bitcast<i32>(t249.y);
    r8i.z = bitcast<i32>(t249.z);
    // 392: dp3 r1.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t250 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t250);
    // 393: add r14.xzw, -r8.xxyz, r1.w
    let t251 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r14.x = t251.x;
    r14.z = t251.y;
    r14.w = t251.z;
    // 394: mad r8.xyz, r14.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r8.xyzx
    let t252 = r14.xzw * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t252.x);
    r8i.y = bitcast<i32>(t252.y);
    r8i.z = bitcast<i32>(t252.z);
    // 395: min r8.xyz, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t253 = min(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(1.0, 1.0, 1.0));
    r8i.x = bitcast<i32>(t253.x);
    r8i.y = bitcast<i32>(t253.y);
    r8i.z = bitcast<i32>(t253.z);
    // 396: add r12.zw, r0.z, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t254 = r0.zz + vec2<f32>(-0.7, -0.3);
    r12.z = t254.x;
    r12.w = t254.y;
    // 397: mul_sat r12.zw, r12.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t255 = saturate(r12.zw * vec2<f32>(-2.5000002, 2.5000002));
    r12.z = t255.x;
    r12.w = t255.y;
    // 398: mad r14.xz, r12.zzwz, l(-2.00000000e+00, 0.00000000e+00, -2.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 0.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t256 = r12.zw * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14.x = t256.x;
    r14.z = t256.y;
    // 399: mul r12.zw, r12.zzzw, r12.zzzw
    let t257 = r12.zw * r12.zw;
    r12.z = t257.x;
    r12.w = t257.y;
    // 400: mul r12.zw, r12.zzzw, r14.xxxz
    let t258 = r12.zw * r14.xz;
    r12.z = t258.x;
    r12.w = t258.y;
    // 401: min r12.zw, r12.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t259 = min(r12.zw, vec2<f32>(1.0, 1.0));
    r12.z = t259.x;
    r12.w = t259.y;
    // 402: add r0.z, r1.y, r12.z
    r0.z = bitcast<f32>(r1i.y) + r12.z;
    // 403: min r0.z, r0.z, l(1.00000000e+00)
    r0.z = min(r0.z, 1.0);
    // 404: mul r1.w, r11.x, r0.z
    let t260 = r11.x * r0.z;
    r1i.w = bitcast<i32>(t260);
    // 405: mul r1.w, r12.x, r1.w
    let t261 = r12.x * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t261);
    // 406: mul r5.w, r1.w, l(7.50000000e-01)
    let t262 = bitcast<f32>(r1i.w) * 0.75;
    r5i.w = bitcast<i32>(t262);
    // 407: mad r1.w, -r1.w, l(7.50000000e-01), l(1.00000000e+00)
    let t263 = (-bitcast<f32>(r1i.w)) * 0.75 + 1.0;
    r1i.w = bitcast<i32>(t263);
    // 408: add r0.z, -r0.z, r1.z
    r0.z = (-r0.z) + bitcast<f32>(r1i.z);
    // 409: add r0.z, r0.z, l(1.00000000e+00)
    r0.z = r0.z + 1.0;
    // 410: min r0.z, r0.z, l(1.00000000e+00)
    r0.z = min(r0.z, 1.0);
    // 411: add r0.z, r0.z, l(-1.00000000e+00)
    r0.z = r0.z + -1.0;
    // 412: mad r0.z, r7.w, r0.z, l(1.00000000e+00)
    r0.z = bitcast<f32>(r7i.w) * r0.z + 1.0;
    // 413: mul r0.z, r11.x, r0.z
    r0.z = r11.x * r0.z;
    // 414: add r14.xzw, -r13.xxyz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t264 = (-r13.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r14.x = t264.x;
    r14.z = t264.y;
    r14.w = t264.z;
    // 415: mad r13.xyz, r0.z, r14.xzwx, r13.xyzx
    let t265 = r0.zzz * r14.xzw + r13.xyz;
    r13.x = t265.x;
    r13.y = t265.y;
    r13.z = t265.z;
    // 416: mad r6.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r6.xyzx
    let t266 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r6i.x = bitcast<i32>(t266.x);
    r6i.y = bitcast<i32>(t266.y);
    r6.z = t266.z;
    // 417: dp3 r0.z, r6.xyzx, r6.xyzx
    r0.z = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    // 418: max r0.z, r0.z, l(1.17549435e-38)
    r0.z = max(r0.z, 1.1754944e-38);
    // 419: rsq r0.z, r0.z
    r0.z = inverseSqrt(r0.z);
    // 420: mul r6.xyz, r0.z, r6.xyzx
    let t267 = r0.zzz * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r6i.x = bitcast<i32>(t267.x);
    r6i.y = bitcast<i32>(t267.y);
    r6.z = t267.z;
    // 421: dp3 r0.z, r5.xyzx, r6.xyzx
    r0.z = dot(r5.xyz, vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    // 422: add r0.z, r0.z, l(3.00000000e+00)
    r0.z = r0.z + 3.0;
    // 423: mul_sat r0.z, r0.z, l(2.50000000e-01)
    r0.z = saturate(r0.z * 0.25);
    // 424: mad r5.xyz, r10.xyzx, r0.z, -r11.yzwy
    let t268 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * r0.zzz + (-r11.yzw);
    r5.x = t268.x;
    r5.y = t268.y;
    r5.z = t268.z;
    // 425: mad r5.xyz, r11.x, r5.xyzx, r11.yzwy
    let t269 = r11.xxx * r5.xyz + r11.yzw;
    r5.x = t269.x;
    r5.y = t269.y;
    r5.z = t269.z;
    // 426: mov_sat r6.xyz, r5.xyzx
    let t270 = saturate(r5.xyz);
    r6i.x = bitcast<i32>(t270.x);
    r6i.y = bitcast<i32>(t270.y);
    r6.z = t270.z;
    // 427: add r5.xyz, r5.xyzx, -r6.xyzx
    let t271 = r5.xyz + (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    r5.x = t271.x;
    r5.y = t271.y;
    r5.z = t271.z;
    // 428: mad r5.xyz, r12.w, r5.xyzx, r6.xyzx
    let t272 = r12.www * r5.xyz + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r5.x = t272.x;
    r5.y = t272.y;
    r5.z = t272.z;
    // 429: max r0.z, r10.y, r10.x
    r0.z = max(bitcast<f32>(r10i.y), bitcast<f32>(r10i.x));
    // 430: max r0.z, r10.z, r0.z
    r0.z = max(bitcast<f32>(r10i.z), r0.z);
    // 431: min r10.xy, r0.z, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t273 = min(r0.zz, vec2<f32>(10.0, 7.0));
    r10i.x = bitcast<i32>(t273.x);
    r10i.y = bitcast<i32>(t273.y);
    // 432: mad r5.xyz, r9.xyzx, r14.y, r5.xyzx
    let t274 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * r14.yyy + r5.xyz;
    r5.x = t274.x;
    r5.y = t274.y;
    r5.z = t274.z;
    // 433: dp3 r0.z, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r0.z = dot(r5.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 434: add r6.w, r10.x, l(-1.00000000e+00)
    let t275 = bitcast<f32>(r10i.x) + -1.0;
    r6i.w = bitcast<i32>(t275);
    // 435: add r10.xzw, -r5.xxyz, r0.z
    let t276 = (-r5.xyz) + r0.zzz;
    r10i.x = bitcast<i32>(t276.x);
    r10i.z = bitcast<i32>(t276.y);
    r10i.w = bitcast<i32>(t276.z);
    // 436: mad r10.xzw, -r6.w, r10.xxzw, r5.xxyz
    let t277 = (-vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w))) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)) + r5.xyz;
    r10i.x = bitcast<i32>(t277.x);
    r10i.z = bitcast<i32>(t277.y);
    r10i.w = bitcast<i32>(t277.z);
    // 437: add r0.z, r0.w, l(-1.00000000e+00)
    r0.z = bitcast<f32>(r0i.w) + -1.0;
    // 438: min r0.w, r0.w, l(1.00000000e+00)
    let t278 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t278);
    // 439: dp3 r6.w, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t279 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z), vec3<f32>(0.299, 0.587, 0.114));
    r6i.w = bitcast<i32>(t279);
    // 440: add r14.xyz, -r6.xyzx, r6.w
    let t280 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z)) + vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w));
    r14.x = t280.x;
    r14.y = t280.y;
    r14.z = t280.z;
    // 441: mad r6.xyz, r0.w, r14.xyzx, r6.xyzx
    let t281 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r14.xyz + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z);
    r6i.x = bitcast<i32>(t281.x);
    r6i.y = bitcast<i32>(t281.y);
    r6.z = t281.z;
    // 442: mov_sat r4.w, r4.w
    let t282 = saturate(bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t282);
    // 443: dp2 r0.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r4.xzxx
    let t283 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.z)));
    r0i.w = bitcast<i32>(t283);
    // 444: add r6.w, r4.w, r10.y
    let t284 = bitcast<f32>(r4i.w) + bitcast<f32>(r10i.y);
    r6i.w = bitcast<i32>(t284);
    // 445: add r0.w, r0.w, r6.w
    let t285 = bitcast<f32>(r0i.w) + bitcast<f32>(r6i.w);
    r0i.w = bitcast<i32>(t285);
    // 446: add r0.w, r0.w, l(-8.00000012e-01)
    let t286 = bitcast<f32>(r0i.w) + -0.8;
    r0i.w = bitcast<i32>(t286);
    // 447: mad r0.w, r0.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t287 = bitcast<f32>(r0i.w) * -0.16129033 + 1.0;
    r0i.w = bitcast<i32>(t287);
    // 448: max r0.w, r0.w, l(3.30000013e-01)
    let t288 = max(bitcast<f32>(r0i.w), 0.33);
    r0i.w = bitcast<i32>(t288);
    // 449: min r0.w, r0.w, l(1.00000000e+00)
    let t289 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t289);
    // 450: dp3 r4.x, r4.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t290 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r4i.x = bitcast<i32>(t290);
    // 451: add r6.xyz, r6.xyzx, r9.xyzx
    let t291 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r6i.x = bitcast<i32>(t291.x);
    r6i.y = bitcast<i32>(t291.y);
    r6.z = t291.z;
    // 452: mul_sat r6.xyz, r0.w, r6.xyzx
    let t292 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z));
    r6i.x = bitcast<i32>(t292.x);
    r6i.y = bitcast<i32>(t292.y);
    r6.z = t292.z;
    // 453: mul r0.w, r11.x, r4.w
    let t293 = r11.x * bitcast<f32>(r4i.w);
    r0i.w = bitcast<i32>(t293);
    // 454: mul_sat r0.w, r4.x, r0.w
    let t294 = saturate(bitcast<f32>(r4i.x) * bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t294);
    // 455: add r4.xyz, -r6.xyzx, r11.yzwy
    let t295 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z)) + r11.yzw;
    r4i.x = bitcast<i32>(t295.x);
    r4i.y = bitcast<i32>(t295.y);
    r4i.z = bitcast<i32>(t295.z);
    // 456: mad r4.xyw, r0.w, r4.yzyx, r6.yzyx
    let t296 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.x)) + vec3<f32>(bitcast<f32>(r6i.y), r6.z, bitcast<f32>(r6i.x));
    r4i.x = bitcast<i32>(t296.x);
    r4i.y = bitcast<i32>(t296.y);
    r4i.w = bitcast<i32>(t296.z);
    // 457: ge r0.w, r4.x, r4.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.x) >= bitcast<f32>(r4i.y));
    // 458: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 459: mov r6.xy, r4.yxyy
    let t297 = r4i.yx;
    r6i.x = t297.x;
    r6i.y = t297.y;
    // 460: mov r6.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t298 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r6.z = bitcast<f32>(t298.x);
    r6i.w = t298.y;
    // 461: add r9.xy, r4.xyxx, -r6.xyxx
    let t299 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + (-vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    r9i.x = bitcast<i32>(t299.x);
    r9i.y = bitcast<i32>(t299.y);
    // 462: mov r9.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t300 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r9i.z = t300.x;
    r9i.w = t300.y;
    // 463: mad r6.xyzw, r0.w, r9.xyzw, r6.xyzw
    let t301 = vec4<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec4<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z, bitcast<f32>(r6i.w));
    r6i.x = bitcast<i32>(t301.x);
    r6i.y = bitcast<i32>(t301.y);
    r6.z = t301.z;
    r6i.w = bitcast<i32>(t301.w);
    // 464: ge r0.w, r4.w, r6.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.w) >= bitcast<f32>(r6i.x));
    // 465: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 466: mov r4.xyz, r6.xywx
    let t302 = r6i.xyw;
    r4i.x = t302.x;
    r4i.y = t302.y;
    r4i.z = t302.z;
    // 467: mov r6.xyw, r4.wywx
    let t303 = r4i.wyx;
    r6i.x = t303.x;
    r6i.y = t303.y;
    r6i.w = t303.z;
    // 468: add r6.xyzw, -r4.xyzw, r6.xyzw
    let t304 = (-vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w))) + vec4<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z, bitcast<f32>(r6i.w));
    r6i.x = bitcast<i32>(t304.x);
    r6i.y = bitcast<i32>(t304.y);
    r6.z = t304.z;
    r6i.w = bitcast<i32>(t304.w);
    // 469: mad r4.xyzw, r0.w, r6.xyzw, r4.xyzw
    let t305 = vec4<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), r6.z, bitcast<f32>(r6i.w)) + vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w));
    r4i.x = bitcast<i32>(t305.x);
    r4i.y = bitcast<i32>(t305.y);
    r4i.z = bitcast<i32>(t305.z);
    r4i.w = bitcast<i32>(t305.w);
    // 470: min r0.w, r4.y, r4.w
    let t306 = min(bitcast<f32>(r4i.y), bitcast<f32>(r4i.w));
    r0i.w = bitcast<i32>(t306);
    // 471: add r0.w, -r0.w, r4.x
    let t307 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r4i.x);
    r0i.w = bitcast<i32>(t307);
    // 472: add r4.y, -r4.y, r4.w
    let t308 = (-bitcast<f32>(r4i.y)) + bitcast<f32>(r4i.w);
    r4i.y = bitcast<i32>(t308);
    // 473: mad r4.w, r0.w, l(6.00000000e+00), l(1.00000001e-10)
    let t309 = bitcast<f32>(r0i.w) * 6.0 + 1.0e-10;
    r4i.w = bitcast<i32>(t309);
    // 474: div r4.y, r4.y, r4.w
    let t310 = bitcast<f32>(r4i.y) / bitcast<f32>(r4i.w);
    r4i.y = bitcast<i32>(t310);
    // 475: add r4.y, r4.y, r4.z
    let t311 = bitcast<f32>(r4i.y) + bitcast<f32>(r4i.z);
    r4i.y = bitcast<i32>(t311);
    // 476: add r4.z, r4.x, l(1.00000001e-10)
    let t312 = bitcast<f32>(r4i.x) + 1.0e-10;
    r4i.z = bitcast<i32>(t312);
    // 477: div r0.w, r0.w, r4.z
    let t313 = bitcast<f32>(r0i.w) / bitcast<f32>(r4i.z);
    r0i.w = bitcast<i32>(t313);
    // 478: ge r4.z, r5.y, r5.z
    r4i.z = select(i32(0i), i32(-1i), r5.y >= r5.z);
    // 479: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 480: add r4.w, -r5.z, r5.y
    let t314 = (-r5.z) + r5.y;
    r4i.w = bitcast<i32>(t314);
    // 481: mad r4.z, r4.z, r4.w, r5.z
    let t315 = bitcast<f32>(r4i.z) * bitcast<f32>(r4i.w) + r5.z;
    r4i.z = bitcast<i32>(t315);
    // 482: ge r4.w, r5.x, r4.z
    r4i.w = select(i32(0i), i32(-1i), r5.x >= bitcast<f32>(r4i.z));
    // 483: and r4.w, r4.w, l(1065353216)
    r4i.w = r4i.w & 1065353216i;
    // 484: add r5.x, -r4.z, r5.x
    r5.x = (-bitcast<f32>(r4i.z)) + r5.x;
    // 485: mad r4.z, r4.w, r5.x, r4.z
    let t316 = bitcast<f32>(r4i.w) * r5.x + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t316);
    // 486: min r4.x, r4.x, r4.z
    let t317 = min(bitcast<f32>(r4i.x), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t317);
    // 487: add r4.yzw, |r4.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t318 = abs(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r4i.y = bitcast<i32>(t318.x);
    r4i.z = bitcast<i32>(t318.y);
    r4i.w = bitcast<i32>(t318.z);
    // 488: frc r4.yzw, r4.yyzw
    let t319 = fract(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)));
    r4i.y = bitcast<i32>(t319.x);
    r4i.z = bitcast<i32>(t319.y);
    r4i.w = bitcast<i32>(t319.z);
    // 489: mad r4.yzw, r4.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t320 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r4i.y = bitcast<i32>(t320.x);
    r4i.z = bitcast<i32>(t320.y);
    r4i.w = bitcast<i32>(t320.z);
    // 490: add_sat r4.yzw, |r4.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t321 = saturate(abs(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r4i.y = bitcast<i32>(t321.x);
    r4i.z = bitcast<i32>(t321.y);
    r4i.w = bitcast<i32>(t321.z);
    // 491: add r4.yzw, r4.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t322 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r4i.y = bitcast<i32>(t322.x);
    r4i.z = bitcast<i32>(t322.y);
    r4i.w = bitcast<i32>(t322.z);
    // 492: mad r4.yzw, r0.w, r4.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t323 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r4i.y = bitcast<i32>(t323.x);
    r4i.z = bitcast<i32>(t323.y);
    r4i.w = bitcast<i32>(t323.z);
    // 493: mul r0.w, r0.z, l(5.00000000e-01)
    let t324 = r0.z * 0.5;
    r0i.w = bitcast<i32>(t324);
    // 494: max r0.w, r0.w, l(0.00000000e+00)
    let t325 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t325);
    // 495: min r0.w, r0.w, l(5.00000000e-01)
    let t326 = min(bitcast<f32>(r0i.w), 0.5);
    r0i.w = bitcast<i32>(t326);
    // 496: mad_sat r1.x, r1.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t327 = saturate(bitcast<f32>(r1i.x) * -0.5 + 1.0);
    r1i.x = bitcast<i32>(t327);
    // 497: add r1.y, -r1.x, r1.y
    let t328 = (-bitcast<f32>(r1i.x)) + bitcast<f32>(r1i.y);
    r1i.y = bitcast<i32>(t328);
    // 498: mad r0.w, r0.w, r1.y, r1.x
    let t329 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.y) + bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t329);
    // 499: dp3 r1.x, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t330 = dot(r2.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.x = bitcast<i32>(t330);
    // 500: add r1.y, r1.x, l(-2.50000000e-01)
    let t331 = bitcast<f32>(r1i.x) + -0.25;
    r1i.y = bitcast<i32>(t331);
    // 501: mad r1.y, r1.y, l(-1.33333337e+00), l(1.00000000e+00)
    let t332 = bitcast<f32>(r1i.y) * -1.3333334 + 1.0;
    r1i.y = bitcast<i32>(t332);
    // 502: max r0.w, r0.w, r1.y
    let t333 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.y));
    r0i.w = bitcast<i32>(t333);
    // 503: min r0.w, r0.w, l(1.00000000e+00)
    let t334 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t334);
    // 504: mov_sat r0.z, r0.z
    r0.z = saturate(r0.z);
    // 505: mul r0.z, r0.z, r12.z
    r0.z = r0.z * r12.z;
    // 506: max r0.z, r0.z, r0.w
    r0.z = max(r0.z, bitcast<f32>(r0i.w));
    // 507: mad r2.xyz, r4.x, r4.yzwy, -r10.xzwx
    let t335 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)) * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + (-vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)));
    r2.x = t335.x;
    r2.y = t335.y;
    r2.z = t335.z;
    // 508: mad r2.xyz, r0.z, r2.xyzx, r10.xzwx
    let t336 = r0.zzz * r2.xyz + vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r2.x = t336.x;
    r2.y = t336.y;
    r2.z = t336.z;
    // 509: mul r4.xyz, r1.x, r7.xyzx
    let t337 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r4i.x = bitcast<i32>(t337.x);
    r4i.y = bitcast<i32>(t337.y);
    r4i.z = bitcast<i32>(t337.z);
    // 510: min r0.z, r1.z, l(1.00000000e+00)
    r0.z = min(bitcast<f32>(r1i.z), 1.0);
    // 511: max r0.z, r0.z, l(9.80000019e-01)
    r0.z = max(r0.z, 0.98);
    // 512: mad r1.xyz, r8.xyzx, r5.w, r1.w
    let t338 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t338.x);
    r1i.y = bitcast<i32>(t338.y);
    r1i.z = bitcast<i32>(t338.z);
    // 513: mul r1.xyz, r13.xyzx, r1.xyzx
    let t339 = r13.xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t339.x);
    r1i.y = bitcast<i32>(t339.y);
    r1i.z = bitcast<i32>(t339.z);
    // 514: mad r1.xyz, r1.xyzx, r2.xyzx, r4.xyzx
    let t340 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * r2.xyz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r1i.x = bitcast<i32>(t340.x);
    r1i.y = bitcast<i32>(t340.y);
    r1i.z = bitcast<i32>(t340.z);
    // 515: mul r1.xyz, r1.xyzx, r3.xyzx
    let t341 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * r3.xyz;
    r1i.x = bitcast<i32>(t341.x);
    r1i.y = bitcast<i32>(t341.y);
    r1i.z = bitcast<i32>(t341.z);
    // 516: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t342 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t342.x);
    r1i.y = bitcast<i32>(t342.y);
    r1i.z = bitcast<i32>(t342.z);
    // 517: min o0.xyz, r0.z, r1.xyzx
    let t343 = min(r0.zzz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    o0.x = t343.x;
    o0.y = t343.y;
    o0.z = t343.z;
    // 518: max r0.z, r2.w, r3.w
    r0.z = max(r2.w, r3.w);
    // 519: mul r0.xw, r0.xxxy, cb0[22].xxxy
    let t344 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t344.x);
    r0i.w = bitcast<i32>(t344.y);
    // 520: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 521: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t345 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t345);
    // 522: movc r0.y, r1.x, r0.y, r0.w
    r0i.y = select(r0i.w, r0i.y, (r1i.x != i32(0i)));
    // 523: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t346 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t346.x);
    r0i.y = bitcast<i32>(t346.y);
    // 524: ge r0.w, r0.x, -r0.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 525: frc r0.x, |r0.x|
    let t347 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t347);
    // 526: movc r0.x, r0.w, r0.x, -r0.x
    let t348 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.w != i32(0i)));
    r0i.x = bitcast<i32>(t348);
    // 527: ge r0.w, r0.y, -r0.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 528: frc r0.y, |r0.y|
    let t349 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t349);
    // 529: movc r0.y, r0.w, r0.y, -r0.y
    let t350 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.w != i32(0i)));
    r0i.y = bitcast<i32>(t350);
    // 530: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t351 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t351.x);
    r0i.y = bitcast<i32>(t351.y);
    // 531: ftoi r0.xy, r0.xyxx
    let t352 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t352.x;
    r0i.y = t352.y;
    // 532: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 533: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 534: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t353 = 0.0625 * ac_eyelash_up_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t353);
    // 535: ge r0.x, r12.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), r12.y >= bitcast<f32>(r0i.x));
    // 536: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 537: mul r0.y, r0.x, r0.z
    let t354 = bitcast<f32>(r0i.x) * r0.z;
    r0i.y = bitcast<i32>(t354);
    // 538: mad r0.x, r0.z, r0.x, l(-8.99999976e-01)
    let t355 = r0.z * bitcast<f32>(r0i.x) + -0.9;
    r0i.x = bitcast<i32>(t355);
    // 539: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 540: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 541: mov o0.w, r0.y
    let t356 = bitcast<f32>(r0i.y);
    o0.w = t356;
    // 542: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_eyelash_up(i, front, ac_main_shadow(i));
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
