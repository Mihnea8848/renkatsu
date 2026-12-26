// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/sub/namida, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_tears_icb = array<vec4<f32>, 4>(
    vec4<f32>(1.0, 0.0, 0.0, 0.0),
    vec4<f32>(0.0, 1.0, 0.0, 0.0),
    vec4<f32>(0.0, 0.0, 1.0, 0.0),
    vec4<f32>(0.0, 0.0, 0.0, 1.0),
);
fn ac_tears(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v2 = vec4<f32>(i.world, 1.0);
    let v3 = AC_SHADOW_COORD;
    let v5 = vec4<f32>(i.normal, 0.0);
    let v7 = vec4<f32>(object_normal(i.normal), 0.0);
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
    // 26: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 27: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 28: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 29: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 30: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0i.z = bitcast<i32>(t4.y);
    r0i.w = bitcast<i32>(t4.z);
    // 31: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 32: movc r1.y, r0.x, r0.z, cb0[65].z
    r1i.y = select(bitcast<i32>(ac_view_col(1).z), r0i.z, (r0i.x != i32(0i)));
    // 33: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 34: dp3 r0.x, v5.xyzx, v5.xyzx
    let t5 = dot(v5.xyz, v5.xyz);
    r0i.x = bitcast<i32>(t5);
    // 35: rsq r0.x, r0.x
    let t6 = inverseSqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t6);
    // 36: mul r0.xyz, r0.x, v5.xyzx
    let t7 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * v5.xyz;
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    r0i.z = bitcast<i32>(t7.z);
    // 37: min r0.w, cb0[11].x, cb2[11].y
    let t8 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r0i.w = bitcast<i32>(t8);
    // 38: ftoi r0.w, r0.w
    r0i.w = i32(bitcast<f32>(r0i.w));
    // 39: add r2.xyz, v2.xyzx, -cb0[20].xyzx
    let t9 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r2i.x = bitcast<i32>(t9.x);
    r2i.y = bitcast<i32>(t9.y);
    r2i.z = bitcast<i32>(t9.z);
    // 40: dp3 r1.w, r2.xyzx, r2.xyzx
    let t10 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.w = bitcast<i32>(t10);
    // 41: mad_sat r1.w, r1.w, cb3[31].x, cb3[31].y
    let t11 = saturate(bitcast<f32>(r1i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r1i.w = bitcast<i32>(t11);
    // 42: mov r2.xyzw, l(0, 0, 0, 0)
    r2i = vec4<i32>(0i, 0i, 0i, 0i);
    // 43: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 44: uge r3.x, r2.w, r0.w
        r3i.x = select(i32(0i), i32(-1i), bitcast<u32>(r2i.w) >= bitcast<u32>(r0i.w));
        // 45: breakp_nz r3.x
        if (r3i.x != 0i) { break; }
        // 46: ushr r3.x, r2.w, l(2)
        r3i.x = bitcast<i32>(bitcast<u32>(r2i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 47: and r3.y, r2.w, l(3)
        r3i.y = r2i.w & 3i;
        // 48: dp4 r3.x, cb2[r3.x + 12].xyzw, icb[r3.y + 0].xyzw
        let t12 = dot(ac_per_draw(r3i.x + 12).xyzw, ac_tears_icb[r3i.y + 0].xyzw);
        r3i.x = bitcast<i32>(t12);
        // 49: ftoi r3.x, r3.x
        r3i.x = i32(bitcast<f32>(r3i.x));
        // 50: mad r3.yzw, -v2.xxyz, cb1[r3.x + 0].w, cb1[r3.x + 0].xxyz
        let t13 = (-v2.xyz) * ac_add_light(i, r3i.x, 0).www + ac_add_light(i, r3i.x, 0).xyz;
        r3i.y = bitcast<i32>(t13.x);
        r3i.z = bitcast<i32>(t13.y);
        r3.w = t13.z;
        // 51: dp3 r4.x, r3.yzwy, r3.yzwy
        r4.x = dot(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w), vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w));
        // 52: max r4.x, r4.x, l(6.10351563e-05)
        r4.x = max(r4.x, 6.1035156e-5);
        // 53: rsq r4.y, r4.x
        let t14 = inverseSqrt(r4.x);
        r4i.y = bitcast<i32>(t14);
        // 54: mul r3.yzw, r3.yyzw, r4.y
        let t15 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y));
        r3i.y = bitcast<i32>(t15.x);
        r3i.z = bitcast<i32>(t15.y);
        r3.w = t15.z;
        // 55: rcp r4.y, r4.x
        let t16 = 1.0 / r4.x;
        r4i.y = bitcast<i32>(t16);
        // 56: mul r4.x, r4.x, cb1[r3.x + 512].x
        r4.x = r4.x * ac_add_light(i, r3i.x, 512).x;
        // 57: mad r4.x, -r4.x, r4.x, l(1.00000000e+00)
        r4.x = (-r4.x) * r4.x + 1.0;
        // 58: max r4.x, r4.x, l(0.00000000e+00)
        r4.x = max(r4.x, 0.0);
        // 59: mul r4.x, r4.x, r4.x
        r4.x = r4.x * r4.x;
        // 60: mul r4.x, r4.x, r4.y
        r4.x = r4.x * bitcast<f32>(r4i.y);
        // 61: dp3 r4.y, cb1[r3.x + 768].xyzx, r3.yzwy
        let t17 = dot(ac_add_light(i, r3i.x, 768).xyz, vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w));
        r4i.y = bitcast<i32>(t17);
        // 62: mad_sat r4.y, r4.y, cb1[r3.x + 512].z, cb1[r3.x + 512].w
        let t18 = saturate(bitcast<f32>(r4i.y) * ac_add_light(i, r3i.x, 512).z + ac_add_light(i, r3i.x, 512).w);
        r4i.y = bitcast<i32>(t18);
        // 63: mul r4.y, r4.y, r4.y
        let t19 = bitcast<f32>(r4i.y) * bitcast<f32>(r4i.y);
        r4i.y = bitcast<i32>(t19);
        // 64: mul r4.x, r4.y, r4.x
        r4.x = bitcast<f32>(r4i.y) * r4.x;
        // 65: ftoi r4.y, cb3[r3.x + 33].w
        r4i.y = i32(ac_add_shadow(r3i.x, 33).w);
        // 66: ige r4.z, r4.y, l(0)
        r4i.z = select(i32(0i), i32(-1i), r4i.y >= 0i);
        // 67: if_nz r4.z
        if (r4i.z != 0i) {
            // 68: ne r4.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r3.x + 33].z
            r4i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r3i.x, 33).z);
            // 69: if_nz r4.z
            if (r4i.z != 0i) {
                // 70: ge r5.xyz, |r3.wwzw|, |r3.yzyy|
                let t20 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(r3.w, r3.w, bitcast<f32>(r3i.z))) >= abs(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))));
                r5i.x = t20.x;
                r5i.y = t20.y;
                r5i.z = t20.z;
                // 71: and r4.z, r5.y, r5.x
                r4i.z = r5i.y & r5i.x;
                // 72: lt r5.xyw, -r3.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t21 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(r3.w, bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r5i.x = t21.x;
                r5i.y = t21.y;
                r5i.w = t21.z;
                // 73: movc r5.xy, r5.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t22 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r5i.xy != vec2<i32>(0i)));
                r5i.x = t22.x;
                r5i.y = t22.y;
                // 74: and r4.w, r5.w, l(1065353216)
                r4i.w = r5i.w & 1065353216i;
                // 75: movc r4.w, r5.z, r5.y, r4.w
                r4i.w = select(r4i.w, r5i.y, (r5i.z != i32(0i)));
                // 76: movc r4.z, r4.z, r5.x, r4.w
                r4i.z = select(r4i.w, r5i.x, (r4i.z != i32(0i)));
                // 77: round_z r4.w, cb3[r3.x + 33].w
                let t23 = trunc(ac_add_shadow(r3i.x, 33).w);
                r4i.w = bitcast<i32>(t23);
                // 78: add r4.z, r4.z, r4.w
                let t24 = bitcast<f32>(r4i.z) + bitcast<f32>(r4i.w);
                r4i.z = bitcast<i32>(t24);
                // 79: ftoi r4.y, r4.z
                r4i.y = i32(bitcast<f32>(r4i.z));
                // 80: endif
            }
            // 81: ishl r4.y, r4.y, l(2)
            r4i.y = r4i.y << (bitcast<u32>(2i) & u32(31u));
            // 82: mul r5.xyzw, v2.y, cb3[r4.y + 290].xyzw
            let t25 = v2.yyyy * ac_add_shadow(r4i.y, 290).xyzw;
            r5i.x = bitcast<i32>(t25.x);
            r5i.y = bitcast<i32>(t25.y);
            r5i.z = bitcast<i32>(t25.z);
            r5i.w = bitcast<i32>(t25.w);
            // 83: mad r5.xyzw, cb3[r4.y + 289].xyzw, v2.x, r5.xyzw
            let t26 = ac_add_shadow(r4i.y, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w));
            r5i.x = bitcast<i32>(t26.x);
            r5i.y = bitcast<i32>(t26.y);
            r5i.z = bitcast<i32>(t26.z);
            r5i.w = bitcast<i32>(t26.w);
            // 84: mad r5.xyzw, cb3[r4.y + 291].xyzw, v2.z, r5.xyzw
            let t27 = ac_add_shadow(r4i.y, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w));
            r5i.x = bitcast<i32>(t27.x);
            r5i.y = bitcast<i32>(t27.y);
            r5i.z = bitcast<i32>(t27.z);
            r5i.w = bitcast<i32>(t27.w);
            // 85: add r5.xyzw, r5.xyzw, cb3[r4.y + 292].xyzw
            let t28 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) + ac_add_shadow(r4i.y, 292).xyzw;
            r5i.x = bitcast<i32>(t28.x);
            r5i.y = bitcast<i32>(t28.y);
            r5i.z = bitcast<i32>(t28.z);
            r5i.w = bitcast<i32>(t28.w);
            // 86: div r4.yzw, r5.xxyz, r5.w
            let t29 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) / vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
            r4i.y = bitcast<i32>(t29.x);
            r4i.z = bitcast<i32>(t29.y);
            r4i.w = bitcast<i32>(t29.z);
            // 87: sample_c_lz_indexable(texture2d) r4.y, r4.yzyy, t2.x, s0, r4.w
            let t30 = 1.0;
            r4i.y = bitcast<i32>(t30);
            // 88: add r4.z, l(1.00000000e+00), -cb3[r3.x + 33].x
            let t31 = 1.0 + (-ac_add_shadow(r3i.x, 33).x);
            r4i.z = bitcast<i32>(t31);
            // 89: mad r4.y, r4.y, cb3[r3.x + 33].x, r4.z
            let t32 = bitcast<f32>(r4i.y) * ac_add_shadow(r3i.x, 33).x + bitcast<f32>(r4i.z);
            r4i.y = bitcast<i32>(t32);
            // 90: ge r4.z, l(0.00000000e+00), r4.w
            r4i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r4i.w));
            // 91: ge r4.w, r4.w, l(1.00000000e+00)
            r4i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.w) >= 1.0);
            // 92: or r4.z, r4.w, r4.z
            r4i.z = r4i.w | r4i.z;
            // 93: movc r4.y, r4.z, l(1.00000000e+00), r4.y
            r4i.y = select(r4i.y, bitcast<i32>(1.0), (r4i.z != i32(0i)));
            // 94: else
        } else {
            // 95: mov r4.y, l(1.00000000e+00)
            r4i.y = bitcast<i32>(1.0);
            // 96: endif
        }
        // 97: add r4.z, -r4.y, l(1.00000000e+00)
        let t33 = (-bitcast<f32>(r4i.y)) + 1.0;
        r4i.z = bitcast<i32>(t33);
        // 98: mad r4.y, r1.w, r4.z, r4.y
        let t34 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.z) + bitcast<f32>(r4i.y);
        r4i.y = bitcast<i32>(t34);
        // 99: and r4.z, cb2[10].x, cb1[r3.x + 1280].x
        r4i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r3i.x, 1280).x);
        // 100: mul r4.x, r4.y, r4.x
        r4.x = bitcast<f32>(r4i.y) * r4.x;
        // 101: mul r4.xyw, r4.x, cb1[r3.x + 256].xyxz
        let t35 = r4.xxx * ac_add_light(i, r3i.x, 256).xyz;
        r4.x = t35.x;
        r4i.y = bitcast<i32>(t35.y);
        r4i.w = bitcast<i32>(t35.z);
        // 102: dp3_sat r3.x, r0.xyzx, r3.yzwy
        let t36 = saturate(dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w)));
        r3i.x = bitcast<i32>(t36);
        // 103: mad r3.xyz, r4.xywx, r3.x, r2.xyzx
        let t37 = vec3<f32>(r4.x, bitcast<f32>(r4i.y), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
        r3i.x = bitcast<i32>(t37.x);
        r3i.y = bitcast<i32>(t37.y);
        r3i.z = bitcast<i32>(t37.z);
        // 104: movc r2.xyz, r4.z, r3.xyzx, r2.xyzx
        let t38 = select(r2i.xyz, r3i.xyz, (r4i.zzz != vec3<i32>(0i)));
        r2i.x = t38.x;
        r2i.y = t38.y;
        r2i.z = t38.z;
        // 105: iadd r2.w, r2.w, l(1)
        r2i.w = r2i.w + 1i;
        // 106: endloop
    }
    // 107: sample_c_lz_indexable(texture2d) r0.w, v3.xyxx, t1.x, s0, v3.z
    let t39 = ac_shadow;
    r0i.w = bitcast<i32>(t39);
    // 108: add r1.w, -cb3[27].x, l(1.00000000e+00)
    let t40 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r1i.w = bitcast<i32>(t40);
    // 109: mad r0.w, r0.w, cb3[27].x, r1.w
    let t41 = bitcast<f32>(r0i.w) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t41);
    // 110: ge r1.w, l(0.00000000e+00), v3.z
    r1i.w = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 111: ge r2.w, v3.z, l(1.00000000e+00)
    r2i.w = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 112: or r1.w, r1.w, r2.w
    r1i.w = r1i.w | r2i.w;
    // 113: movc r0.w, r1.w, l(1.00000000e+00), r0.w
    r0i.w = select(r0i.w, bitcast<i32>(1.0), (r1i.w != i32(0i)));
    // 114: mul_sat r0.w, r0.w, cb2[11].z
    let t42 = saturate(bitcast<f32>(r0i.w) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z);
    r0i.w = bitcast<i32>(t42);
    // 115: mad r1.w, r0.w, l(-3.00000012e-01), l(6.00000024e-01)
    let t43 = bitcast<f32>(r0i.w) * -0.3 + 0.6;
    r1i.w = bitcast<i32>(t43);
    // 116: dp3 r2.w, r0.xyzx, r1.xyzx
    let t44 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r2i.w = bitcast<i32>(t44);
    // 117: add r2.w, -r2.w, l(1.00000000e+00)
    let t45 = (-bitcast<f32>(r2i.w)) + 1.0;
    r2i.w = bitcast<i32>(t45);
    // 118: max r2.w, r2.w, l(9.99999975e-05)
    let t46 = max(bitcast<f32>(r2i.w), 0.0001);
    r2i.w = bitcast<i32>(t46);
    // 119: mul r3.x, r2.w, r2.w
    let t47 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r3i.x = bitcast<i32>(t47);
    // 120: mul r3.x, r3.x, r3.x
    let t48 = bitcast<f32>(r3i.x) * bitcast<f32>(r3i.x);
    r3i.x = bitcast<i32>(t48);
    // 121: mul r2.w, r2.w, r3.x
    let t49 = bitcast<f32>(r2i.w) * bitcast<f32>(r3i.x);
    r2i.w = bitcast<i32>(t49);
    // 122: mov_sat r3.xyz, cb0[7].xyzx
    let t50 = saturate(ac_light_color().xyz);
    r3i.x = bitcast<i32>(t50.x);
    r3i.y = bitcast<i32>(t50.y);
    r3i.z = bitcast<i32>(t50.z);
    // 123: dp3 r3.w, cb0[6].xyzx, cb0[6].xyzx
    r3.w = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    // 124: max r3.w, r3.w, l(1.17549435e-38)
    r3.w = max(r3.w, 1.1754944e-38);
    // 125: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 126: mul r4.xyz, r3.w, cb0[6].xyzx
    let t51 = r3.www * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r4.x = t51.x;
    r4i.y = bitcast<i32>(t51.y);
    r4i.z = bitcast<i32>(t51.z);
    // 127: dp3 r4.x, r4.xyzx, v7.xyzx
    r4.x = dot(vec3<f32>(r4.x, bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), v7.xyz);
    // 128: mad r1.xyz, cb0[6].xyzx, r3.w, r1.xyzx
    let t52 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * r3.www + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t52.x);
    r1i.y = bitcast<i32>(t52.y);
    r1i.z = bitcast<i32>(t52.z);
    // 129: dp3 r3.w, r1.xyzx, r1.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 130: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 131: mul r1.xyz, r1.xyzx, r3.w
    let t53 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * r3.www;
    r1i.x = bitcast<i32>(t53.x);
    r1i.y = bitcast<i32>(t53.y);
    r1i.z = bitcast<i32>(t53.z);
    // 132: dp3 r1.x, r1.xyzx, r0.xyzx
    let t54 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r1i.x = bitcast<i32>(t54);
    // 133: add r1.x, r1.x, l(1.00000000e+00)
    let t55 = bitcast<f32>(r1i.x) + 1.0;
    r1i.x = bitcast<i32>(t55);
    // 134: mul r1.x, r1.x, l(5.00000000e-01)
    let t56 = bitcast<f32>(r1i.x) * 0.5;
    r1i.x = bitcast<i32>(t56);
    // 135: mul r1.yz, r0.y, cb0[65].xxyx
    let t57 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * ac_view_col(1).xy;
    r1i.y = bitcast<i32>(t57.x);
    r1i.z = bitcast<i32>(t57.y);
    // 136: mad r0.xy, cb0[64].xyxx, r0.x, r1.yzyy
    let t58 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r0i.x = bitcast<i32>(t58.x);
    r0i.y = bitcast<i32>(t58.y);
    // 137: mad r0.xy, cb0[66].xyxx, r0.z, r0.xyxx
    let t59 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t59.x);
    r0i.y = bitcast<i32>(t59.y);
    // 138: mad r0.xy, r0.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t60 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0i.x = bitcast<i32>(t60.x);
    r0i.y = bitcast<i32>(t60.y);
    // 139: sample_indexable(texture2d) r5.xyzw, r0.xyxx, t0.xyzw, s1
    let t61 = ac_sample(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(1.0)).xyzw;
    r5i.x = bitcast<i32>(t61.x);
    r5i.y = bitcast<i32>(t61.y);
    r5i.z = bitcast<i32>(t61.z);
    r5i.w = bitcast<i32>(t61.w);
    // 140: mul r0.x, r0.w, r4.x
    let t62 = bitcast<f32>(r0i.w) * r4.x;
    r0i.x = bitcast<i32>(t62);
    // 141: mad_sat r0.x, r0.x, l(8.99999976e-01), l(1.00000001e-01)
    let t63 = saturate(bitcast<f32>(r0i.x) * 0.9 + 0.1);
    r0i.x = bitcast<i32>(t63);
    // 142: add r0.yzw, r3.xxyz, l(0.00000000e+00, -1.82571098e-01, -1.67790398e-01, -3.13988805e-01)
    let t64 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-0.1825711, -0.1677904, -0.3139888);
    r0i.y = bitcast<i32>(t64.x);
    r0i.z = bitcast<i32>(t64.y);
    r0i.w = bitcast<i32>(t64.z);
    // 143: mad r0.xyz, r0.x, r0.yzwy, l(1.82571098e-01, 1.67790398e-01, 3.13988805e-01, 0.00000000e+00)
    let t65 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(0.1825711, 0.1677904, 0.3139888);
    r0i.x = bitcast<i32>(t65.x);
    r0i.y = bitcast<i32>(t65.y);
    r0i.z = bitcast<i32>(t65.z);
    // 144: mul r4.yzw, r2.w, r3.xxyz
    let t66 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r4i.y = bitcast<i32>(t66.x);
    r4i.z = bitcast<i32>(t66.y);
    r4i.w = bitcast<i32>(t66.z);
    // 145: log r0.w, |r1.x|
    let t67 = log2(abs(bitcast<f32>(r1i.x)));
    r0i.w = bitcast<i32>(t67);
    // 146: mul r0.w, r0.w, l(5.12000000e+02)
    let t68 = bitcast<f32>(r0i.w) * 512.0;
    r0i.w = bitcast<i32>(t68);
    // 147: exp r0.w, r0.w
    let t69 = exp2(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t69);
    // 148: mul r0.w, r0.w, l(3.00000000e+00)
    let t70 = bitcast<f32>(r0i.w) * 3.0;
    r0i.w = bitcast<i32>(t70);
    // 149: mul r1.xyz, r3.xyzx, r0.w
    let t71 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r1i.x = bitcast<i32>(t71.x);
    r1i.y = bitcast<i32>(t71.y);
    r1i.z = bitcast<i32>(t71.z);
    // 150: mul_sat r1.xyz, r4.x, r1.xyzx
    let t72 = saturate(r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t72.x);
    r1i.y = bitcast<i32>(t72.y);
    r1i.z = bitcast<i32>(t72.z);
    // 151: mad_sat r1.xyz, r4.yzwy, r4.x, r1.xyzx
    let t73 = saturate(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) * r4.xxx + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t73.x);
    r1i.y = bitcast<i32>(t73.y);
    r1i.z = bitcast<i32>(t73.z);
    // 152: and r0.w, v8.x, l(1065353216)
    r0i.w = select(0i, -1i, front) & 1065353216i;
    // 153: mul r3.xyzw, r5.xyzw, cb4[0].xyzw
    let t74 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) * m.ext[0].xyzw;
    r3i.x = bitcast<i32>(t74.x);
    r3i.y = bitcast<i32>(t74.y);
    r3i.z = bitcast<i32>(t74.z);
    r3.w = t74.w;
    // 154: mad r1.xyz, r1.xyzx, r0.w, r3.xyzx
    let t75 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t75.x);
    r1i.y = bitcast<i32>(t75.y);
    r1i.z = bitcast<i32>(t75.z);
    // 155: lt r3.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r0.xyzx
    let t76 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r3i.x = t76.x;
    r3i.y = t76.y;
    r3i.z = t76.z;
    // 156: add r4.xyz, -r0.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t77 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t77.x;
    r4i.y = bitcast<i32>(t77.y);
    r4i.z = bitcast<i32>(t77.z);
    // 157: add r4.xyz, r4.xyzx, r4.xyzx
    let t78 = vec3<f32>(r4.x, bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(r4.x, bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4.x = t78.x;
    r4i.y = bitcast<i32>(t78.y);
    r4i.z = bitcast<i32>(t78.z);
    // 158: add r5.xyz, -r1.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t79 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t79.x);
    r5i.y = bitcast<i32>(t79.y);
    r5i.z = bitcast<i32>(t79.z);
    // 159: mad r4.xyz, -r4.xyzx, r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t80 = (-vec3<f32>(r4.x, bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r4.x = t80.x;
    r4i.y = bitcast<i32>(t80.y);
    r4i.z = bitcast<i32>(t80.z);
    // 160: mul r0.xyz, r0.xyzx, r1.xyzx
    let t81 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r0i.x = bitcast<i32>(t81.x);
    r0i.y = bitcast<i32>(t81.y);
    r0i.z = bitcast<i32>(t81.z);
    // 161: add r0.xyz, r0.xyzx, r0.xyzx
    let t82 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t82.x);
    r0i.y = bitcast<i32>(t82.y);
    r0i.z = bitcast<i32>(t82.z);
    // 162: movc_sat r0.xyz, r3.xyzx, r4.xyzx, r0.xyzx
    let t83 = saturate(select(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(r4.x, bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), (r3i.xyz != vec3<i32>(0i))));
    r0i.x = bitcast<i32>(t83.x);
    r0i.y = bitcast<i32>(t83.y);
    r0i.z = bitcast<i32>(t83.z);
    // 163: max r0.xyz, r0.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t84 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.25, 0.25, 0.25));
    r0i.x = bitcast<i32>(t84.x);
    r0i.y = bitcast<i32>(t84.y);
    r0i.z = bitcast<i32>(t84.z);
    // 164: mad o0.xyz, r2.xyzx, r1.w, r0.xyzx
    let t85 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    o0.x = t85.x;
    o0.y = t85.y;
    o0.z = t85.z;
    // 165: mad r0.x, r5.w, cb4[0].w, -cb4[1].x
    let t86 = bitcast<f32>(r5i.w) * m.ext[0].w + (-m.ext[1].x);
    r0i.x = bitcast<i32>(t86);
    // 166: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 167: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 168: mov o0.w, r3.w
    let t87 = r3.w;
    o0.w = t87;
    // 169: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_tears(i, front, ac_main_shadow(i));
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
