// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/hair_outline, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_hair_outline_icb = array<vec4<f32>, 16>(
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
fn ac_hair_outline(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v3 = AC_SHADOW_COORD;
    let v4 = vec4<f32>(i.normal, 0.0);
    let v5 = vec4<f32>(i.uv0, i.uv1);
    var o0 = vec4<f32>(0.0);
    var r0 = vec4<f32>(0.0);
    var r0i = vec4<i32>(0i);
    var r1 = vec4<f32>(0.0);
    var r1i = vec4<i32>(0i);
    var r2 = vec4<f32>(0.0);
    var r2i = vec4<i32>(0i);
    // 37: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t1 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t1.x;
    r0i.z = t1.y;
    // 38: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 39: mul r0.xyz, r0.xyzx, v1.xywx
    let t2 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t2.x);
    r0i.y = bitcast<i32>(t2.y);
    r0i.z = bitcast<i32>(t2.z);
    // 40: mul r0.w, r0.y, l(5.00000000e-01)
    let t3 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t3);
    // 41: add r0.xy, r0.z, r0.xwxx
    let t4 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    // 42: div r0.xy, r0.xyxx, v1.w
    let t5 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    // 43: mad r0.z, -r0.y, cb0[22].y, cb0[22].y
    let t6 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.z = bitcast<i32>(t6);
    // 44: mul r0.xy, r0.xyxx, cb0[22].xyxx
    let t7 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    // 45: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 46: movc r0.y, r0.w, r0.z, r0.y
    r0i.y = select(r0i.y, r0i.z, (r0i.w != i32(0i)));
    // 47: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t8 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 48: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 49: frc r0.y, |r0.y|
    let t9 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t9);
    // 50: movc r0.y, r0.z, r0.y, -r0.y
    r0i.y = select((-r0i.y), r0i.y, (r0i.z != i32(0i)));
    // 51: mul r0.y, r0.y, l(4.00000000e+00)
    let t10 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t10);
    // 52: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 53: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 54: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 55: frc r0.x, |r0.x|
    let t11 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t11);
    // 56: movc r0.x, r0.z, r0.x, -r0.x
    r0i.x = select((-r0i.x), r0i.x, (r0i.z != i32(0i)));
    // 57: mul r0.x, r0.x, l(4.00000000e+00)
    let t12 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t12);
    // 58: ftoi r0.x, r0.x
    r0i.x = i32(bitcast<f32>(r0i.x));
    // 59: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 60: mul r0.x, l(6.25000000e-02), icb[r0.x + 0].x
    let t13 = 0.0625 * ac_hair_outline_icb[r0i.x + 0].x;
    r0i.x = bitcast<i32>(t13);
    // 61: mul r1.x, cb3[8].z, l(1.00001001e+00)
    r1.x = m.ext[8].z * 1.00001;
    // 62: mov_sat r1.x, r1.x
    r1.x = saturate(r1.x);
    // 63: ge r0.x, r1.x, r0.x
    r0i.x = select(i32(0i), i32(-1i), r1.x >= bitcast<f32>(r0i.x));
    // 64: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 65: mad r0.yz, v5.xxyx, cb3[0].xxyx, cb3[0].zzwz
    let t14 = v5.xy * m.ext[0].xy + m.ext[0].zw;
    r0i.y = bitcast<i32>(t14.x);
    r0i.z = bitcast<i32>(t14.y);
    // 66: sample_indexable(texture2d) r0.y, r0.yzyy, t1.xzyw, s1
    let t15 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).z;
    r0i.y = bitcast<i32>(t15);
    // 67: add r0.y, -r0.y, l(1.00000000e+00)
    let t16 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t16);
    // 68: round_pi r0.y, r0.y
    let t17 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t17);
    // 69: round_pi r0.z, cb3[7].w
    let t18 = ceil(m.ext[7].w);
    r0i.z = bitcast<i32>(t18);
    // 70: min r0.y, r0.y, r0.z
    let t19 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t19);
    // 71: min r0.x, r0.x, r0.y
    let t20 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t20);
    // 72: add r0.y, r0.x, l(-5.00000000e-01)
    let t21 = bitcast<f32>(r0i.x) + -0.5;
    r0i.y = bitcast<i32>(t21);
    // 73: mov o0.w, r0.x
    let t22 = bitcast<f32>(r0i.x);
    o0.w = t22;
    // 74: lt r0.x, r0.y, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 75: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 76: add r0.xyz, -cb3[1].xyzx, cb3[2].xyzx
    let t23 = (-m.ext[1].xyz) + m.ext[2].xyz;
    r0i.x = bitcast<i32>(t23.x);
    r0i.y = bitcast<i32>(t23.y);
    r0i.z = bitcast<i32>(t23.z);
    // 77: mad r1.xy, v5.xyxx, cb3[3].xyxx, cb3[3].zwzz
    let t24 = v5.xy * m.ext[3].xy + m.ext[3].zw;
    r1.x = t24.x;
    r1i.y = bitcast<i32>(t24.y);
    // 78: sample_indexable(texture2d) r1.xyz, r1.xyxx, t0.xyzw, s2
    let t25 = ac_sample(color_mask_tex, 1u, vec2<f32>(r1.x, bitcast<f32>(r1i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyz;
    r1.x = t25.x;
    r1i.y = bitcast<i32>(t25.y);
    r1i.z = bitcast<i32>(t25.z);
    // 79: mul r0.w, r1.x, cb3[2].w
    let t26 = r1.x * m.ext[2].w;
    r0i.w = bitcast<i32>(t26);
    // 80: mad r0.xyz, r0.w, r0.xyzx, cb3[1].xyzx
    let t27 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + m.ext[1].xyz;
    r0i.x = bitcast<i32>(t27.x);
    r0i.y = bitcast<i32>(t27.y);
    r0i.z = bitcast<i32>(t27.z);
    // 81: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[8].x
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[8].x);
    // 82: movc r0.xyz, r0.w, r0.xyzx, cb3[1].xyzx
    let t28 = select(bitcast<vec3<i32>>(m.ext[1].xyz), r0i.xyz, (r0i.www != vec3<i32>(0i)));
    r0i.x = t28.x;
    r0i.y = t28.y;
    r0i.z = t28.z;
    // 83: add r2.xyz, -r0.xyzx, cb3[4].xyzx
    let t29 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[4].xyz;
    r2.x = t29.x;
    r2.y = t29.y;
    r2.z = t29.z;
    // 84: mul r0.w, r1.y, cb3[4].w
    let t30 = bitcast<f32>(r1i.y) * m.ext[4].w;
    r0i.w = bitcast<i32>(t30);
    // 85: mul r1.x, r1.z, cb3[5].w
    r1.x = bitcast<f32>(r1i.z) * m.ext[5].w;
    // 86: mad r0.xyz, r0.w, r2.xyzx, r0.xyzx
    let t31 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t31.x);
    r0i.y = bitcast<i32>(t31.y);
    r0i.z = bitcast<i32>(t31.z);
    // 87: add r1.yzw, -r0.xxyz, cb3[5].xxyz
    let t32 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[5].xyz;
    r1i.y = bitcast<i32>(t32.x);
    r1i.z = bitcast<i32>(t32.y);
    r1.w = t32.z;
    // 88: mad r0.xyz, r1.x, r1.yzwy, r0.xyzx
    let t33 = r1.xxx * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), r1.w) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t33.x);
    r0i.y = bitcast<i32>(t33.y);
    r0i.z = bitcast<i32>(t33.z);
    // 89: mul r1.xyz, r0.xyzx, l(5.69999993e-01, 5.69999993e-01, 5.69999993e-01, 0.00000000e+00)
    let t34 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(0.57, 0.57, 0.57);
    r1.x = t34.x;
    r1i.y = bitcast<i32>(t34.y);
    r1i.z = bitcast<i32>(t34.z);
    // 90: mad r0.xyz, -r0.xyzx, l(5.69999993e-01, 5.69999993e-01, 5.69999993e-01, 0.00000000e+00), cb3[7].xyzx
    let t35 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * vec3<f32>(0.57, 0.57, 0.57) + m.ext[7].xyz;
    r0i.x = bitcast<i32>(t35.x);
    r0i.y = bitcast<i32>(t35.y);
    r0i.z = bitcast<i32>(t35.z);
    // 91: mad r0.w, cb3[8].y, l(8.00000012e-01), l(2.00000003e-01)
    let t36 = m.ext[8].y * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t36);
    // 92: mad r0.xyz, r0.w, r0.xyzx, r1.xyzx
    let t37 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(r1.x, bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r0i.x = bitcast<i32>(t37.x);
    r0i.y = bitcast<i32>(t37.y);
    r0i.z = bitcast<i32>(t37.z);
    // 93: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t38 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t38.x);
    r0i.y = bitcast<i32>(t38.y);
    r0i.z = bitcast<i32>(t38.z);
    // 94: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t39 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0i.x = bitcast<i32>(t39.x);
    r0i.y = bitcast<i32>(t39.y);
    r0i.z = bitcast<i32>(t39.z);
    // 95: dp3 r0.w, cb0[6].xyzx, cb0[6].xyzx
    let t40 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r0i.w = bitcast<i32>(t40);
    // 96: max r0.w, r0.w, l(1.17549435e-38)
    let t41 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t41);
    // 97: rsq r0.w, r0.w
    let t42 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t42);
    // 98: mul r1.xyz, r0.w, cb0[6].xyzx
    let t43 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r1.x = t43.x;
    r1i.y = bitcast<i32>(t43.y);
    r1i.z = bitcast<i32>(t43.z);
    // 99: dp3 r0.w, v4.xyzx, v4.xyzx
    let t44 = dot(v4.xyz, v4.xyz);
    r0i.w = bitcast<i32>(t44);
    // 100: rsq r0.w, r0.w
    let t45 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t45);
    // 101: mul r2.xyz, r0.w, v4.xyzx
    let t46 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * v4.xyz;
    r2.x = t46.x;
    r2.y = t46.y;
    r2.z = t46.z;
    // 102: dp3_sat r0.w, r2.xyzx, r1.xyzx
    let t47 = saturate(dot(r2.xyz, vec3<f32>(r1.x, bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))));
    r0i.w = bitcast<i32>(t47);
    // 103: sample_c_lz_indexable(texture2d) r1.x, v3.xyxx, t2.x, s0, v3.z
    r1.x = ac_shadow;
    // 104: add r1.y, -cb2[27].x, l(1.00000000e+00)
    let t48 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r1i.y = bitcast<i32>(t48);
    // 105: mad r1.x, r1.x, cb2[27].x, r1.y
    r1.x = r1.x * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r1i.y);
    // 106: ge r1.y, l(0.00000000e+00), v3.z
    r1i.y = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 107: ge r1.z, v3.z, l(1.00000000e+00)
    r1i.z = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 108: or r1.y, r1.z, r1.y
    r1i.y = r1i.z | r1i.y;
    // 109: movc r1.x, r1.y, l(1.00000000e+00), r1.x
    r1.x = select(r1.x, 1.0, (r1i.y != i32(0i)));
    // 110: mul r1.x, r1.x, cb1[11].z
    r1.x = r1.x * vec4<f32>(0.0, 0.0, 1.0, 0.0).z;
    // 111: min r0.w, r0.w, r1.x
    let t49 = min(bitcast<f32>(r0i.w), r1.x);
    r0i.w = bitcast<i32>(t49);
    // 112: mul r1.xyz, r0.w, cb0[7].xyzx
    let t50 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * ac_light_color().xyz;
    r1.x = t50.x;
    r1i.y = bitcast<i32>(t50.y);
    r1i.z = bitcast<i32>(t50.z);
    // 113: mad_sat r1.xyz, r1.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t51 = saturate(vec3<f32>(r1.x, bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1.x = t51.x;
    r1i.y = bitcast<i32>(t51.y);
    r1i.z = bitcast<i32>(t51.z);
    // 114: mul r2.xyz, r0.xyzx, r1.xyzx
    let t52 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(r1.x, bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r2.x = t52.x;
    r2.y = t52.y;
    r2.z = t52.z;
    // 115: mad r0.xyz, -r1.xyzx, r0.xyzx, cb0[59].xyzx
    let t53 = (-vec3<f32>(r1.x, bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec4<f32>(0.0).xyz;
    r0i.x = bitcast<i32>(t53.x);
    r0i.y = bitcast<i32>(t53.y);
    r0i.z = bitcast<i32>(t53.z);
    // 116: mov_sat r0.w, cb0[58].x
    let t54 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t54);
    // 117: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t55 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r2.xyz;
    o0.x = t55.x;
    o0.y = t55.y;
    o0.z = t55.z;
    // 118: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_hair_outline(i, front, shadow_mask(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sd = m.ext[0];
    var lw = m.ext[7].w;
    if (lw == 0.0) { lw = 1.0; }
    let w = (1.0 - ac_sample_level(main_tex, 0u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0, 0.0, 0.0, 1.0), 0.0).b) * lw * 0.0049999999;
    return v.pos + v.normal * w * reach;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return vec4<f32>(0.0);
}
