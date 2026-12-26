// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/skin_head, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_skin_head_icb = array<vec4<f32>, 19>(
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
fn ac_skin_head(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.world, 1.0);
    let v4 = AC_SHADOW_COORD;
    let v5 = vec4<f32>(i.uv0, i.uv1);
    let v6 = vec4<f32>(i.tangent, 0.0);
    let v7 = vec4<f32>(i.normal, 0.0);
    let v8 = vec4<f32>(i.bitangent, 0.0);
    let v9 = vec4<f32>(i.uv3, i.uv2);
    let v10 = vec4<f32>(ac_light_object(), 0.0);
    let v11 = vec4<f32>(object_position(i.world), 1.0);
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
    var r28 = vec4<f32>(0.0);
    var r28i = vec4<i32>(0i);
    var r29 = vec4<f32>(0.0);
    var r29i = vec4<i32>(0i);
    var r30 = vec4<f32>(0.0);
    var r30i = vec4<i32>(0i);
    // 69: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 70: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 71: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 72: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 73: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0i.z = bitcast<i32>(t4.y);
    r0i.w = bitcast<i32>(t4.z);
    // 74: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 75: movc r1.y, r0.x, r0.z, cb0[65].z
    r1i.y = select(bitcast<i32>(ac_view_col(1).z), r0i.z, (r0i.x != i32(0i)));
    // 76: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 77: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0i.z = t5.y;
    // 78: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 79: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0i.z = bitcast<i32>(t6.z);
    // 80: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 81: add r0.xy, r0.z, r0.xwxx
    let t8 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 82: dp3 r0.z, cb0[6].xyzx, cb0[6].xyzx
    let t9 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r0i.z = bitcast<i32>(t9);
    // 83: max r0.z, r0.z, l(1.17549435e-38)
    let t10 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t10);
    // 84: rsq r0.z, r0.z
    let t11 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t11);
    // 85: mul r2.xyz, r0.z, cb0[6].xyzx
    let t12 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r2.x = t12.x;
    r2.y = t12.y;
    r2.z = t12.z;
    // 86: mad r3.xyz, cb0[6].xyzx, r0.z, r1.xyzx
    let t13 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3i.x = bitcast<i32>(t13.x);
    r3i.y = bitcast<i32>(t13.y);
    r3i.z = bitcast<i32>(t13.z);
    // 87: mul r3.xyz, r3.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t14 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.5, 0.5, 0.5);
    r3i.x = bitcast<i32>(t14.x);
    r3i.y = bitcast<i32>(t14.y);
    r3i.z = bitcast<i32>(t14.z);
    // 88: dp3 r0.w, r3.xyzx, r3.xyzx
    let t15 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r0i.w = bitcast<i32>(t15);
    // 89: max r0.w, r0.w, l(1.17549435e-38)
    let t16 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t16);
    // 90: rsq r0.w, r0.w
    let t17 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t17);
    // 91: mul r3.xyz, r0.w, r3.xyzx
    let t18 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t18.x);
    r3i.y = bitcast<i32>(t18.y);
    r3i.z = bitcast<i32>(t18.z);
    // 92: mad r0.w, cb0[19].x, l(-2.00000003e-01), l(1.20000000e+01)
    let t19 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * -0.2 + 12.0;
    r0i.w = bitcast<i32>(t19);
    // 93: mul r1.w, v2.y, cb2[5].y
    let t20 = v2.y * ac_world_to_object(1).y;
    r1i.w = bitcast<i32>(t20);
    // 94: mad r1.w, cb2[4].y, v2.x, r1.w
    let t21 = ac_world_to_object(0).y * v2.x + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t21);
    // 95: mad r1.w, cb2[6].y, v2.z, r1.w
    let t22 = ac_world_to_object(2).y * v2.z + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t22);
    // 96: add r1.w, r1.w, cb2[7].y
    let t23 = bitcast<f32>(r1i.w) + ac_world_to_object(3).y;
    r1i.w = bitcast<i32>(t23);
    // 97: add r4.y, r1.w, -v5.y
    r4.y = bitcast<f32>(r1i.w) + (-v5.y);
    // 98: mov r4.xz, l(0, 0, 0, 0)
    let t24 = vec2<f32>(0.0, 0.0);
    r4.x = t24.x;
    r4.z = t24.y;
    // 99: mad r4.xy, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r4.xyxx, v5.xyxx
    let t25 = vec2<f32>(0.5, 0.5) * r4.xy + v5.xy;
    r4.x = t25.x;
    r4.y = t25.y;
    // 100: mul r4.w, cb0[19].x, l(-1.00000005e-03)
    r4.w = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * -0.001;
    // 101: mad r4.xy, r4.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00), r4.zwzz
    let t26 = r4.xy * vec2<f32>(-0.1, -0.1) + r4.zw;
    r4.x = t26.x;
    r4.y = t26.y;
    // 102: mul r4.xy, r4.xyxx, l(2.00000000e+02, 2.00000000e+02, 0.00000000e+00, 0.00000000e+00)
    let t27 = r4.xy * vec2<f32>(200.0, 200.0);
    r4.x = t27.x;
    r4.y = t27.y;
    // 103: round_ni r4.zw, r4.xxxy
    let t28 = floor(r4.xy);
    r4.z = t28.x;
    r4.w = t28.y;
    // 104: frc r4.xy, r4.xyxx
    let t29 = fract(r4.xy);
    r4.x = t29.x;
    r4.y = t29.y;
    // 105: mov r5.xy, l(8.00000000e+00, 8.00000000e+00, 0, 0)
    let t30 = vec2<i32>(bitcast<i32>(8.0), bitcast<i32>(8.0));
    r5i.x = t30.x;
    r5i.y = t30.y;
    // 106: mov r1.w, l(0xffffffff)
    r1i.w = -1i;
    // 107: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 108: ilt r2.w, l(1), r1.w
        r2i.w = select(i32(0i), i32(-1i), 1i < r1i.w);
        // 109: breakp_nz r2.w
        if (r2i.w != 0i) { break; }
        // 110: itof r6.y, r1.w
        r6.y = f32(r1i.w);
        // 111: mov r5.zw, r5.xxxy
        let t31 = r5i.xy;
        r5i.z = t31.x;
        r5i.w = t31.y;
        // 112: mov r2.w, l(0xffffffff)
        r2i.w = -1i;
        // 113: loop
        var guard2 = 0i;
        loop {
            guard2 += 1i;
            if (guard2 > 16i) { break; }
            // 114: ilt r3.w, l(1), r2.w
            r3i.w = select(i32(0i), i32(-1i), 1i < r2i.w);
            // 115: breakp_nz r3.w
            if (r3i.w != 0i) { break; }
            // 116: itof r6.x, r2.w
            let t32 = f32(r2i.w);
            r6i.x = bitcast<i32>(t32);
            // 117: add r6.zw, r4.zzzw, r6.xxxy
            let t33 = r4.zw + vec2<f32>(bitcast<f32>(r6i.x), r6.y);
            r6i.z = bitcast<i32>(t33.x);
            r6i.w = bitcast<i32>(t33.y);
            // 118: dp2 r3.w, r6.zwzz, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t34 = dot(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(127.1, 311.7));
            r3i.w = bitcast<i32>(t34);
            // 119: dp2 r6.z, r6.zwzz, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t35 = dot(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(269.5, 183.3));
            r6i.z = bitcast<i32>(t35);
            // 120: sincos r7.x, null, r3.w
            let sc120_sin = sin(bitcast<f32>(r3i.w));
            r7.x = sc120_sin;
            // 121: sincos r7.y, null, r6.z
            let sc121_sin = sin(bitcast<f32>(r6i.z));
            let t36 = sc121_sin;
            r7i.y = bitcast<i32>(t36);
            // 122: mul r6.zw, r7.xxxy, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
            let t37 = vec2<f32>(r7.x, bitcast<f32>(r7i.y)) * vec2<f32>(43758.547, 43758.547);
            r6i.z = bitcast<i32>(t37.x);
            r6i.w = bitcast<i32>(t37.y);
            // 123: frc r6.zw, r6.zzzw
            let t38 = fract(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)));
            r6i.z = bitcast<i32>(t38.x);
            r6i.w = bitcast<i32>(t38.y);
            // 124: mad r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28310013e+00, 6.28310013e+00), r0.w
            let t39 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec2<f32>(6.2831, 6.2831) + vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
            r6i.z = bitcast<i32>(t39.x);
            r6i.w = bitcast<i32>(t39.y);
            // 125: sincos r6.zw, null, r6.zzzw
            let sc125_sin = sin(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)));
            let t40 = sc125_sin;
            r6i.z = bitcast<i32>(t40.x);
            r6i.w = bitcast<i32>(t40.y);
            // 126: mad r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
            let t41 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r6i.z = bitcast<i32>(t41.x);
            r6i.w = bitcast<i32>(t41.y);
            // 127: add r7.xy, r4.xyxx, -r6.xyxx
            let t42 = r4.xy + (-vec2<f32>(bitcast<f32>(r6i.x), r6.y));
            r7.x = t42.x;
            r7i.y = bitcast<i32>(t42.y);
            // 128: add r6.xz, -r6.zzwz, r7.xxyx
            let t43 = (-vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w))) + vec2<f32>(r7.x, bitcast<f32>(r7i.y));
            r6i.x = bitcast<i32>(t43.x);
            r6i.z = bitcast<i32>(t43.y);
            // 129: dp2 r3.w, r6.xzxx, r6.xzxx
            let t44 = dot(vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z)));
            r3i.w = bitcast<i32>(t44);
            // 130: mul r7.x, r3.w, l(5.00000000e-01)
            r7.x = bitcast<f32>(r3i.w) * 0.5;
            // 131: lt r6.xz, r7.x, r5.zzwz
            let t45 = select(vec2<i32>(0i), vec2<i32>(-1i), r7.xx < vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)));
            r6i.x = t45.x;
            r6i.z = t45.y;
            // 132: movc r7.z, r6.z, r7.x, r5.w
            r7i.z = select(r5i.w, bitcast<i32>(r7.x), (r6i.z != i32(0i)));
            // 133: mov r7.y, r5.z
            r7i.y = r5i.z;
            // 134: movc r5.zw, r6.x, r7.xxxy, r7.yyyz
            let t46 = select(r7i.yz, vec2<i32>(bitcast<i32>(r7.x), r7i.y), (r6i.xx != vec2<i32>(0i)));
            r5i.z = t46.x;
            r5i.w = t46.y;
            // 135: iadd r2.w, r2.w, l(1)
            r2i.w = r2i.w + 1i;
            // 136: endloop
        }
        // 137: mov r5.xy, r5.zwzz
        let t47 = r5i.zw;
        r5i.x = t47.x;
        r5i.y = t47.y;
        // 138: iadd r1.w, r1.w, l(1)
        r1i.w = r1i.w + 1i;
        // 139: endloop
    }
    // 140: add r1.w, r5.x, r5.y
    let t48 = bitcast<f32>(r5i.x) + bitcast<f32>(r5i.y);
    r1i.w = bitcast<i32>(t48);
    // 141: mad_sat r1.w, r1.w, l(2.00000000e+00), l(-5.00000000e-01)
    let t49 = saturate(bitcast<f32>(r1i.w) * 2.0 + -0.5);
    r1i.w = bitcast<i32>(t49);
    // 142: mov r2.w, l(8.00000000e+00)
    r2i.w = bitcast<i32>(8.0);
    // 143: mov r3.w, l(0xffffffff)
    r3i.w = -1i;
    // 144: loop
    var guard3 = 0i;
    loop {
        guard3 += 1i;
        if (guard3 > 16i) { break; }
        // 145: ilt r5.x, l(1), r3.w
        r5i.x = select(i32(0i), i32(-1i), 1i < r3i.w);
        // 146: breakp_nz r5.x
        if (r5i.x != 0i) { break; }
        // 147: itof r5.y, r3.w
        let t50 = f32(r3i.w);
        r5i.y = bitcast<i32>(t50);
        // 148: mov r5.z, r2.w
        r5i.z = r2i.w;
        // 149: mov r5.w, l(0xffffffff)
        r5i.w = -1i;
        // 150: loop
        var guard4 = 0i;
        loop {
            guard4 += 1i;
            if (guard4 > 16i) { break; }
            // 151: ilt r6.x, l(1), r5.w
            r6i.x = select(i32(0i), i32(-1i), 1i < r5i.w);
            // 152: breakp_nz r6.x
            if (r6i.x != 0i) { break; }
            // 153: itof r5.x, r5.w
            let t51 = f32(r5i.w);
            r5i.x = bitcast<i32>(t51);
            // 154: add r6.xy, r4.zwzz, r5.xyxx
            let t52 = r4.zw + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
            r6i.x = bitcast<i32>(t52.x);
            r6.y = t52.y;
            // 155: dp2 r6.z, r6.xyxx, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t53 = dot(vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec2<f32>(127.1, 311.7));
            r6i.z = bitcast<i32>(t53);
            // 156: dp2 r6.x, r6.xyxx, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t54 = dot(vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec2<f32>(269.5, 183.3));
            r6i.x = bitcast<i32>(t54);
            // 157: sincos r7.xy, null, r6.zxzz
            let sc157_sin = sin(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.x)));
            let t55 = sc157_sin;
            r7.x = t55.x;
            r7i.y = bitcast<i32>(t55.y);
            // 158: mul r6.xy, r7.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
            let t56 = vec2<f32>(r7.x, bitcast<f32>(r7i.y)) * vec2<f32>(43758.547, 43758.547);
            r6i.x = bitcast<i32>(t56.x);
            r6.y = t56.y;
            // 159: frc r6.xy, r6.xyxx
            let t57 = fract(vec2<f32>(bitcast<f32>(r6i.x), r6.y));
            r6i.x = bitcast<i32>(t57.x);
            r6.y = t57.y;
            // 160: mad r6.xy, r6.xyxx, l(6.28310013e+00, 6.28310013e+00, 0.00000000e+00, 0.00000000e+00), r0.w
            let t58 = vec2<f32>(bitcast<f32>(r6i.x), r6.y) * vec2<f32>(6.2831, 6.2831) + vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
            r6i.x = bitcast<i32>(t58.x);
            r6.y = t58.y;
            // 161: sincos r6.xy, null, r6.xyxx
            let sc161_sin = sin(vec2<f32>(bitcast<f32>(r6i.x), r6.y));
            let t59 = sc161_sin;
            r6i.x = bitcast<i32>(t59.x);
            r6.y = t59.y;
            // 162: mad r6.xy, r6.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
            let t60 = vec2<f32>(bitcast<f32>(r6i.x), r6.y) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r6i.x = bitcast<i32>(t60.x);
            r6.y = t60.y;
            // 163: add r6.zw, r4.xxxy, -r5.xxxy
            let t61 = r4.xy + (-vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
            r6i.z = bitcast<i32>(t61.x);
            r6i.w = bitcast<i32>(t61.y);
            // 164: add r6.xy, -r6.xyxx, r6.zwzz
            let t62 = (-vec2<f32>(bitcast<f32>(r6i.x), r6.y)) + vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w));
            r6i.x = bitcast<i32>(t62.x);
            r6.y = t62.y;
            // 165: dp2 r5.x, r6.xyxx, r6.xyxx
            let t63 = dot(vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec2<f32>(bitcast<f32>(r6i.x), r6.y));
            r5i.x = bitcast<i32>(t63);
            // 166: mul r5.x, r5.x, l(5.00000000e-01)
            let t64 = bitcast<f32>(r5i.x) * 0.5;
            r5i.x = bitcast<i32>(t64);
            // 167: lt r6.x, r5.x, r5.z
            r6i.x = select(i32(0i), i32(-1i), bitcast<f32>(r5i.x) < bitcast<f32>(r5i.z));
            // 168: movc r5.z, r6.x, r5.x, r5.z
            r5i.z = select(r5i.z, r5i.x, (r6i.x != i32(0i)));
            // 169: iadd r5.w, r5.w, l(1)
            r5i.w = r5i.w + 1i;
            // 170: endloop
        }
        // 171: mov r2.w, r5.z
        r2i.w = r5i.z;
        // 172: iadd r3.w, r3.w, l(1)
        r3i.w = r3i.w + 1i;
        // 173: endloop
    }
    // 174: mad r2.w, r2.w, l(-6.00000000e+02), l(3.00000012e-01)
    let t65 = bitcast<f32>(r2i.w) * -600.0 + 0.3;
    r2i.w = bitcast<i32>(t65);
    // 175: max r2.w, r2.w, l(0.00000000e+00)
    let t66 = max(bitcast<f32>(r2i.w), 0.0);
    r2i.w = bitcast<i32>(t66);
    // 176: mov r3.w, l(8.00000000e+00)
    r3i.w = bitcast<i32>(8.0);
    // 177: mov r5.x, l(0xffffffff)
    r5i.x = -1i;
    // 178: loop
    var guard5 = 0i;
    loop {
        guard5 += 1i;
        if (guard5 > 16i) { break; }
        // 179: ilt r5.y, l(1), r5.x
        r5i.y = select(i32(0i), i32(-1i), 1i < r5i.x);
        // 180: breakp_nz r5.y
        if (r5i.y != 0i) { break; }
        // 181: itof r6.y, r5.x
        r6.y = f32(r5i.x);
        // 182: mov r5.y, r3.w
        r5i.y = r3i.w;
        // 183: mov r5.z, l(0xffffffff)
        r5i.z = -1i;
        // 184: loop
        var guard6 = 0i;
        loop {
            guard6 += 1i;
            if (guard6 > 16i) { break; }
            // 185: ilt r5.w, l(1), r5.z
            r5i.w = select(i32(0i), i32(-1i), 1i < r5i.z);
            // 186: breakp_nz r5.w
            if (r5i.w != 0i) { break; }
            // 187: itof r6.x, r5.z
            let t67 = f32(r5i.z);
            r6i.x = bitcast<i32>(t67);
            // 188: add r6.zw, r4.zzzw, r6.xxxy
            let t68 = r4.zw + vec2<f32>(bitcast<f32>(r6i.x), r6.y);
            r6i.z = bitcast<i32>(t68.x);
            r6i.w = bitcast<i32>(t68.y);
            // 189: dp2 r5.w, r6.zwzz, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t69 = dot(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(127.1, 311.7));
            r5i.w = bitcast<i32>(t69);
            // 190: dp2 r6.z, r6.zwzz, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t70 = dot(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(269.5, 183.3));
            r6i.z = bitcast<i32>(t70);
            // 191: sincos r7.x, null, r5.w
            let sc191_sin = sin(bitcast<f32>(r5i.w));
            r7.x = sc191_sin;
            // 192: sincos r7.y, null, r6.z
            let sc192_sin = sin(bitcast<f32>(r6i.z));
            let t71 = sc192_sin;
            r7i.y = bitcast<i32>(t71);
            // 193: mul r6.zw, r7.xxxy, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
            let t72 = vec2<f32>(r7.x, bitcast<f32>(r7i.y)) * vec2<f32>(43758.547, 43758.547);
            r6i.z = bitcast<i32>(t72.x);
            r6i.w = bitcast<i32>(t72.y);
            // 194: frc r6.zw, r6.zzzw
            let t73 = fract(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)));
            r6i.z = bitcast<i32>(t73.x);
            r6i.w = bitcast<i32>(t73.y);
            // 195: mad r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28310013e+00, 6.28310013e+00), r0.w
            let t74 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec2<f32>(6.2831, 6.2831) + vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
            r6i.z = bitcast<i32>(t74.x);
            r6i.w = bitcast<i32>(t74.y);
            // 196: sincos r6.zw, null, r6.zzzw
            let sc196_sin = sin(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)));
            let t75 = sc196_sin;
            r6i.z = bitcast<i32>(t75.x);
            r6i.w = bitcast<i32>(t75.y);
            // 197: mad r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
            let t76 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r6i.z = bitcast<i32>(t76.x);
            r6i.w = bitcast<i32>(t76.y);
            // 198: add r7.xy, r4.xyxx, -r6.xyxx
            let t77 = r4.xy + (-vec2<f32>(bitcast<f32>(r6i.x), r6.y));
            r7.x = t77.x;
            r7i.y = bitcast<i32>(t77.y);
            // 199: add r6.xz, -r6.zzwz, r7.xxyx
            let t78 = (-vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w))) + vec2<f32>(r7.x, bitcast<f32>(r7i.y));
            r6i.x = bitcast<i32>(t78.x);
            r6i.z = bitcast<i32>(t78.y);
            // 200: dp2 r5.w, r6.xzxx, r6.xzxx
            let t79 = dot(vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z)));
            r5i.w = bitcast<i32>(t79);
            // 201: mul r5.w, r5.w, l(5.00000000e-01)
            let t80 = bitcast<f32>(r5i.w) * 0.5;
            r5i.w = bitcast<i32>(t80);
            // 202: lt r6.x, r5.w, r5.y
            r6i.x = select(i32(0i), i32(-1i), bitcast<f32>(r5i.w) < bitcast<f32>(r5i.y));
            // 203: movc r5.y, r6.x, r5.w, r5.y
            r5i.y = select(r5i.y, r5i.w, (r6i.x != i32(0i)));
            // 204: iadd r5.z, r5.z, l(1)
            r5i.z = r5i.z + 1i;
            // 205: endloop
        }
        // 206: mov r3.w, r5.y
        r3i.w = r5i.y;
        // 207: iadd r5.x, r5.x, l(1)
        r5i.x = r5i.x + 1i;
        // 208: endloop
    }
    // 209: mad_sat r3.w, r3.w, l(-6.00000000e+02), l(2.00000000e+00)
    let t81 = saturate(bitcast<f32>(r3i.w) * -600.0 + 2.0);
    r3i.w = bitcast<i32>(t81);
    // 210: mov r5.xy, l(8.00000000e+00, 0xffffffff, 0, 0)
    let t82 = vec2<i32>(bitcast<i32>(8.0), -1i);
    r5i.x = t82.x;
    r5i.y = t82.y;
    // 211: loop
    var guard7 = 0i;
    loop {
        guard7 += 1i;
        if (guard7 > 16i) { break; }
        // 212: ilt r5.z, l(1), r5.y
        r5i.z = select(i32(0i), i32(-1i), 1i < r5i.y);
        // 213: breakp_nz r5.z
        if (r5i.z != 0i) { break; }
        // 214: itof r6.y, r5.y
        r6.y = f32(r5i.y);
        // 215: mov r5.z, r5.x
        r5i.z = r5i.x;
        // 216: mov r5.w, l(0xffffffff)
        r5i.w = -1i;
        // 217: loop
        var guard8 = 0i;
        loop {
            guard8 += 1i;
            if (guard8 > 16i) { break; }
            // 218: ilt r6.z, l(1), r5.w
            r6i.z = select(i32(0i), i32(-1i), 1i < r5i.w);
            // 219: breakp_nz r6.z
            if (r6i.z != 0i) { break; }
            // 220: itof r6.x, r5.w
            let t83 = f32(r5i.w);
            r6i.x = bitcast<i32>(t83);
            // 221: add r6.zw, r4.zzzw, r6.xxxy
            let t84 = r4.zw + vec2<f32>(bitcast<f32>(r6i.x), r6.y);
            r6i.z = bitcast<i32>(t84.x);
            r6i.w = bitcast<i32>(t84.y);
            // 222: dp2 r7.x, r6.zwzz, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            r7.x = dot(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(127.1, 311.7));
            // 223: dp2 r6.z, r6.zwzz, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t85 = dot(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)), vec2<f32>(269.5, 183.3));
            r6i.z = bitcast<i32>(t85);
            // 224: sincos r7.x, null, r7.x
            let sc224_sin = sin(r7.x);
            r7.x = sc224_sin;
            // 225: sincos r7.y, null, r6.z
            let sc225_sin = sin(bitcast<f32>(r6i.z));
            let t86 = sc225_sin;
            r7i.y = bitcast<i32>(t86);
            // 226: mul r6.zw, r7.xxxy, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
            let t87 = vec2<f32>(r7.x, bitcast<f32>(r7i.y)) * vec2<f32>(43758.547, 43758.547);
            r6i.z = bitcast<i32>(t87.x);
            r6i.w = bitcast<i32>(t87.y);
            // 227: frc r6.zw, r6.zzzw
            let t88 = fract(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)));
            r6i.z = bitcast<i32>(t88.x);
            r6i.w = bitcast<i32>(t88.y);
            // 228: mad r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28310013e+00, 6.28310013e+00), r0.w
            let t89 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec2<f32>(6.2831, 6.2831) + vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
            r6i.z = bitcast<i32>(t89.x);
            r6i.w = bitcast<i32>(t89.y);
            // 229: sincos r6.zw, null, r6.zzzw
            let sc229_sin = sin(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)));
            let t90 = sc229_sin;
            r6i.z = bitcast<i32>(t90.x);
            r6i.w = bitcast<i32>(t90.y);
            // 230: mad r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
            let t91 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r6i.z = bitcast<i32>(t91.x);
            r6i.w = bitcast<i32>(t91.y);
            // 231: add r7.xy, r4.xyxx, -r6.xyxx
            let t92 = r4.xy + (-vec2<f32>(bitcast<f32>(r6i.x), r6.y));
            r7.x = t92.x;
            r7i.y = bitcast<i32>(t92.y);
            // 232: add r6.xz, -r6.zzwz, r7.xxyx
            let t93 = (-vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w))) + vec2<f32>(r7.x, bitcast<f32>(r7i.y));
            r6i.x = bitcast<i32>(t93.x);
            r6i.z = bitcast<i32>(t93.y);
            // 233: dp2 r6.x, r6.xzxx, r6.xzxx
            let t94 = dot(vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z)), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z)));
            r6i.x = bitcast<i32>(t94);
            // 234: mul r6.x, r6.x, l(5.00000000e-01)
            let t95 = bitcast<f32>(r6i.x) * 0.5;
            r6i.x = bitcast<i32>(t95);
            // 235: lt r6.z, r6.x, r5.z
            r6i.z = select(i32(0i), i32(-1i), bitcast<f32>(r6i.x) < bitcast<f32>(r5i.z));
            // 236: movc r5.z, r6.z, r6.x, r5.z
            r5i.z = select(r5i.z, r6i.x, (r6i.z != i32(0i)));
            // 237: iadd r5.w, r5.w, l(1)
            r5i.w = r5i.w + 1i;
            // 238: endloop
        }
        // 239: mov r5.x, r5.z
        r5i.x = r5i.z;
        // 240: iadd r5.y, r5.y, l(1)
        r5i.y = r5i.y + 1i;
        // 241: endloop
    }
    // 242: mad r5.x, r5.x, l(-6.00000000e+02), l(3.00000012e-01)
    let t96 = bitcast<f32>(r5i.x) * -600.0 + 0.3;
    r5i.x = bitcast<i32>(t96);
    // 243: max r5.x, r5.x, l(0.00000000e+00)
    let t97 = max(bitcast<f32>(r5i.x), 0.0);
    r5i.x = bitcast<i32>(t97);
    // 244: mad r5.yz, v5.xxyx, cb4[15].xxyx, cb4[15].zzwz
    let t98 = v5.xy * m.ext[15].xy + m.ext[15].zw;
    r5i.y = bitcast<i32>(t98.x);
    r5i.z = bitcast<i32>(t98.y);
    // 245: sample_indexable(texture2d) r5.yz, r5.yzyy, t0.xyzw, s1
    let t99 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec4<f32>(0.0)).yz;
    r5i.y = bitcast<i32>(t99.x);
    r5i.z = bitcast<i32>(t99.y);
    // 246: mad r6.xy, r5.z, l(-1.20000005e+00, -4.79999989e-01, 0.00000000e+00, 0.00000000e+00), l(1.00000000e+00, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t100 = vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * vec2<f32>(-1.2, -0.48) + vec2<f32>(1.0, 0.5);
    r6i.x = bitcast<i32>(t100.x);
    r6.y = t100.y;
    // 247: mov_sat r6.x, r6.x
    let t101 = saturate(bitcast<f32>(r6i.x));
    r6i.x = bitcast<i32>(t101);
    // 248: min r2.w, r1.w, r2.w
    let t102 = min(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t102);
    // 249: add r3.w, r3.w, r5.x
    let t103 = bitcast<f32>(r3i.w) + bitcast<f32>(r5i.x);
    r3i.w = bitcast<i32>(t103);
    // 250: min r3.w, r3.w, l(1.00000000e+00)
    let t104 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t104);
    // 251: min r3.w, r1.w, r3.w
    let t105 = min(bitcast<f32>(r1i.w), bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t105);
    // 252: add r2.w, r2.w, -r3.w
    let t106 = bitcast<f32>(r2i.w) + (-bitcast<f32>(r3i.w));
    r2i.w = bitcast<i32>(t106);
    // 253: mul r2.w, r2.w, l(3.00000000e+01)
    let t107 = bitcast<f32>(r2i.w) * 30.0;
    r2i.w = bitcast<i32>(t107);
    // 254: add r5.x, -r6.x, l(1.00000000e+00)
    let t108 = (-bitcast<f32>(r6i.x)) + 1.0;
    r5i.x = bitcast<i32>(t108);
    // 255: mul r2.w, r2.w, r5.x
    let t109 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.x);
    r2i.w = bitcast<i32>(t109);
    // 256: mul r7.x, r2.w, cb4[27].w
    r7.x = bitcast<f32>(r2i.w) * m.shadow.w;
    // 257: mov r2.w, l(8.00000000e+00)
    r2i.w = bitcast<i32>(8.0);
    // 258: mov r5.w, l(0xffffffff)
    r5i.w = -1i;
    // 259: loop
    var guard9 = 0i;
    loop {
        guard9 += 1i;
        if (guard9 > 16i) { break; }
        // 260: ilt r6.x, l(1), r5.w
        r6i.x = select(i32(0i), i32(-1i), 1i < r5i.w);
        // 261: breakp_nz r6.x
        if (r6i.x != 0i) { break; }
        // 262: itof r8.y, r5.w
        r8.y = f32(r5i.w);
        // 263: mov r6.x, r2.w
        r6i.x = r2i.w;
        // 264: mov r6.z, l(0xffffffff)
        r6i.z = -1i;
        // 265: loop
        var guard10 = 0i;
        loop {
            guard10 += 1i;
            if (guard10 > 16i) { break; }
            // 266: ilt r6.w, l(1), r6.z
            r6i.w = select(i32(0i), i32(-1i), 1i < r6i.z);
            // 267: breakp_nz r6.w
            if (r6i.w != 0i) { break; }
            // 268: itof r8.x, r6.z
            r8.x = f32(r6i.z);
            // 269: add r7.zw, r4.zzzw, r8.xxxy
            let t110 = r4.zw + r8.xy;
            r7i.z = bitcast<i32>(t110.x);
            r7.w = t110.y;
            // 270: dp2 r6.w, r7.zwzz, l(1.27099998e+02, 3.11700012e+02, 0.00000000e+00, 0.00000000e+00)
            let t111 = dot(vec2<f32>(bitcast<f32>(r7i.z), r7.w), vec2<f32>(127.1, 311.7));
            r6i.w = bitcast<i32>(t111);
            // 271: dp2 r7.z, r7.zwzz, l(2.69500000e+02, 1.83300003e+02, 0.00000000e+00, 0.00000000e+00)
            let t112 = dot(vec2<f32>(bitcast<f32>(r7i.z), r7.w), vec2<f32>(269.5, 183.3));
            r7i.z = bitcast<i32>(t112);
            // 272: sincos r9.x, null, r6.w
            let sc272_sin = sin(bitcast<f32>(r6i.w));
            r9.x = sc272_sin;
            // 273: sincos r9.y, null, r7.z
            let sc273_sin = sin(bitcast<f32>(r7i.z));
            r9.y = sc273_sin;
            // 274: mul r7.zw, r9.xxxy, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
            let t113 = r9.xy * vec2<f32>(43758.547, 43758.547);
            r7i.z = bitcast<i32>(t113.x);
            r7.w = t113.y;
            // 275: frc r7.zw, r7.zzzw
            let t114 = fract(vec2<f32>(bitcast<f32>(r7i.z), r7.w));
            r7i.z = bitcast<i32>(t114.x);
            r7.w = t114.y;
            // 276: mad r7.zw, r7.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28310013e+00, 6.28310013e+00), r0.w
            let t115 = vec2<f32>(bitcast<f32>(r7i.z), r7.w) * vec2<f32>(6.2831, 6.2831) + vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
            r7i.z = bitcast<i32>(t115.x);
            r7.w = t115.y;
            // 277: sincos r7.zw, null, r7.zzzw
            let sc277_sin = sin(vec2<f32>(bitcast<f32>(r7i.z), r7.w));
            let t116 = sc277_sin;
            r7i.z = bitcast<i32>(t116.x);
            r7.w = t116.y;
            // 278: mad r7.zw, r7.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
            let t117 = vec2<f32>(bitcast<f32>(r7i.z), r7.w) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
            r7i.z = bitcast<i32>(t117.x);
            r7.w = t117.y;
            // 279: add r8.xz, r4.xxyx, -r8.xxyx
            let t118 = r4.xy + (-r8.xy);
            r8.x = t118.x;
            r8.z = t118.y;
            // 280: add r7.zw, -r7.zzzw, r8.xxxz
            let t119 = (-vec2<f32>(bitcast<f32>(r7i.z), r7.w)) + r8.xz;
            r7i.z = bitcast<i32>(t119.x);
            r7.w = t119.y;
            // 281: dp2 r6.w, r7.zwzz, r7.zwzz
            let t120 = dot(vec2<f32>(bitcast<f32>(r7i.z), r7.w), vec2<f32>(bitcast<f32>(r7i.z), r7.w));
            r6i.w = bitcast<i32>(t120);
            // 282: mul r6.w, r6.w, l(5.00000000e-01)
            let t121 = bitcast<f32>(r6i.w) * 0.5;
            r6i.w = bitcast<i32>(t121);
            // 283: lt r7.z, r6.w, r6.x
            r7i.z = select(i32(0i), i32(-1i), bitcast<f32>(r6i.w) < bitcast<f32>(r6i.x));
            // 284: movc r6.x, r7.z, r6.w, r6.x
            r6i.x = select(r6i.x, r6i.w, (r7i.z != i32(0i)));
            // 285: iadd r6.z, r6.z, l(1)
            r6i.z = r6i.z + 1i;
            // 286: endloop
        }
        // 287: mov r2.w, r6.x
        r2i.w = r6i.x;
        // 288: iadd r5.w, r5.w, l(1)
        r5i.w = r5i.w + 1i;
        // 289: endloop
    }
    // 290: mad r0.w, r2.w, l(-6.00000000e+02), l(3.00000012e-01)
    let t122 = bitcast<f32>(r2i.w) * -600.0 + 0.3;
    r0i.w = bitcast<i32>(t122);
    // 291: max r0.w, r0.w, l(0.00000000e+00)
    let t123 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t123);
    // 292: min r0.w, r0.w, r1.w
    let t124 = min(bitcast<f32>(r0i.w), bitcast<f32>(r1i.w));
    r0i.w = bitcast<i32>(t124);
    // 293: add r0.w, -r3.w, r0.w
    let t125 = (-bitcast<f32>(r3i.w)) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t125);
    // 294: mul r0.w, r5.x, r0.w
    let t126 = bitcast<f32>(r5i.x) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t126);
    // 295: mul r7.y, r0.w, cb4[27].w
    let t127 = bitcast<f32>(r0i.w) * m.shadow.w;
    r7i.y = bitcast<i32>(t127);
    // 296: mul r4.xy, r7.xyxx, l(1.00000000e+00, 3.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t128 = vec2<f32>(r7.x, bitcast<f32>(r7i.y)) * vec2<f32>(1.0, 30.0);
    r4.x = t128.x;
    r4.y = t128.y;
    // 297: mov r4.z, l(0)
    r4.z = 0.0;
    // 298: add r7.xyzw, -r4.xyzz, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t129 = (-r4.xyzz) + vec4<f32>(0.0, 0.0, 1.0, 1.0);
    r7.x = t129.x;
    r7i.y = bitcast<i32>(t129.y);
    r7i.z = bitcast<i32>(t129.z);
    r7.w = t129.w;
    // 299: mul r0.w, r3.w, r5.x
    let t130 = bitcast<f32>(r3i.w) * bitcast<f32>(r5i.x);
    r0i.w = bitcast<i32>(t130);
    // 300: mul r0.w, r0.w, cb4[27].w
    let t131 = bitcast<f32>(r0i.w) * m.shadow.w;
    r0i.w = bitcast<i32>(t131);
    // 301: mad r4.xyz, r0.w, -r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t132 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * (-r4.xyz) + vec3<f32>(0.0, 0.0, 1.0);
    r4.x = t132.x;
    r4.y = t132.y;
    r4.z = t132.z;
    // 302: mov r8.x, v6.x
    r8.x = v6.x;
    // 303: mov r8.y, v8.x
    r8.y = v8.x;
    // 304: mov r8.z, v7.x
    r8.z = v7.x;
    // 305: dp3 r9.x, r8.xyzx, r4.xyzx
    r9.x = dot(r8.xyz, r4.xyz);
    // 306: mov r10.x, v6.y
    r10.x = v6.y;
    // 307: mov r10.y, v8.y
    r10.y = v8.y;
    // 308: mov r10.z, v7.y
    r10.z = v7.y;
    // 309: dp3 r9.y, r10.xyzx, r4.xyzx
    r9.y = dot(r10.xyz, r4.xyz);
    // 310: mov r11.x, v6.z
    r11i.x = bitcast<i32>(v6.z);
    // 311: mov r11.y, v8.z
    r11i.y = bitcast<i32>(v8.z);
    // 312: mov r11.z, v7.z
    r11i.z = bitcast<i32>(v7.z);
    // 313: dp3 r9.z, r11.xyzx, r4.xyzx
    r9.z = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r4.xyz);
    // 314: dp3 r1.w, r9.xyzx, r9.xyzx
    let t133 = dot(r9.xyz, r9.xyz);
    r1i.w = bitcast<i32>(t133);
    // 315: rsq r1.w, r1.w
    let t134 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t134);
    // 316: mul r4.xyz, r1.w, r9.xyzx
    let t135 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r9.xyz;
    r4.x = t135.x;
    r4.y = t135.y;
    r4.z = t135.z;
    // 317: dp3 r1.w, r3.xyzx, r4.xyzx
    let t136 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), r4.xyz);
    r1i.w = bitcast<i32>(t136);
    arp.n = r4.xyz;
    // 318: mad r3.xyz, r2.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r1.xyzx
    let t137 = r2.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3i.x = bitcast<i32>(t137.x);
    r3i.y = bitcast<i32>(t137.y);
    r3i.z = bitcast<i32>(t137.z);
    // 319: dp3 r2.w, r3.xyzx, r3.xyzx
    let t138 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r2i.w = bitcast<i32>(t138);
    // 320: max r2.w, r2.w, l(1.17549435e-38)
    let t139 = max(bitcast<f32>(r2i.w), 1.1754944e-38);
    r2i.w = bitcast<i32>(t139);
    // 321: rsq r2.w, r2.w
    let t140 = inverseSqrt(bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t140);
    // 322: mul r3.xyz, r2.w, r3.xyzx
    let t141 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t141.x);
    r3i.y = bitcast<i32>(t141.y);
    r3i.z = bitcast<i32>(t141.z);
    // 323: dp3 r2.w, r3.xyzx, r4.xyzx
    let t142 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), r4.xyz);
    r2i.w = bitcast<i32>(t142);
    // 324: add r1.w, r1.w, l(-9.49999988e-01)
    let t143 = bitcast<f32>(r1i.w) + -0.95;
    r1i.w = bitcast<i32>(t143);
    // 325: mul_sat r1.w, r1.w, l(3.00000000e+00)
    let t144 = saturate(bitcast<f32>(r1i.w) * 3.0);
    r1i.w = bitcast<i32>(t144);
    // 326: mad_sat r2.w, r2.w, l(-3.00000012e-01), l(1.50000006e-01)
    let t145 = saturate(bitcast<f32>(r2i.w) * -0.3 + 0.15);
    r2i.w = bitcast<i32>(t145);
    // 327: max r1.w, r1.w, r2.w
    let t146 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.w));
    r1i.w = bitcast<i32>(t146);
    // 328: mul r2.w, r1.w, cb4[27].w
    let t147 = bitcast<f32>(r1i.w) * m.shadow.w;
    r2i.w = bitcast<i32>(t147);
    // 329: mul r2.w, r2.w, l(5.00000000e-01)
    let t148 = bitcast<f32>(r2i.w) * 0.5;
    r2i.w = bitcast<i32>(t148);
    // 330: max r3.x, cb0[7].y, cb0[7].x
    let t149 = max(ac_light_color().y, ac_light_color().x);
    r3i.x = bitcast<i32>(t149);
    // 331: max r3.x, r3.x, cb0[7].z
    let t150 = max(bitcast<f32>(r3i.x), ac_light_color().z);
    r3i.x = bitcast<i32>(t150);
    // 332: add r3.x, r3.x, l(1.00000001e-07)
    let t151 = bitcast<f32>(r3i.x) + 1.0e-7;
    r3i.x = bitcast<i32>(t151);
    // 333: div r3.yzw, cb0[7].xxyz, r3.x
    let t152 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x));
    r3i.y = bitcast<i32>(t152.x);
    r3i.z = bitcast<i32>(t152.y);
    r3i.w = bitcast<i32>(t152.z);
    // 334: mad r5.xw, v5.xxxy, cb4[19].xxxy, cb4[19].zzzw
    let t153 = v5.xy * m.ext[19].xy + m.ext[19].zw;
    r5i.x = bitcast<i32>(t153.x);
    r5i.w = bitcast<i32>(t153.y);
    // 335: sample_indexable(texture2d) r5.xw, r5.xwxx, t1.xzwy, s2
    let t154 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.w)), vec4<f32>(0.0)).xy;
    r5i.x = bitcast<i32>(t154.x);
    r5i.w = bitcast<i32>(t154.y);
    // 336: add r4.w, -r5.w, l(1.00000000e+00)
    r4.w = (-bitcast<f32>(r5i.w)) + 1.0;
    // 337: mad r6.xzw, cb0[7].xxyz, l(8.00000012e-01, 0.00000000e+00, 8.00000012e-01, 8.00000012e-01), l(2.00000003e-01, 0.00000000e+00, 2.00000003e-01, 2.00000003e-01)
    let t155 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r6i.x = bitcast<i32>(t155.x);
    r6i.z = bitcast<i32>(t155.y);
    r6i.w = bitcast<i32>(t155.z);
    // 338: mul r6.xzw, r1.w, r6.xxzw
    let t156 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w));
    r6i.x = bitcast<i32>(t156.x);
    r6i.z = bitcast<i32>(t156.y);
    r6i.w = bitcast<i32>(t156.z);
    // 339: min r1.w, r0.w, cb4[27].w
    let t157 = min(bitcast<f32>(r0i.w), m.shadow.w);
    r1i.w = bitcast<i32>(t157);
    // 340: max r1.w, r1.w, cb4[25].x
    let t158 = max(bitcast<f32>(r1i.w), m.color2.x);
    r1i.w = bitcast<i32>(t158);
    // 341: mad r6.xzw, r6.xxzw, r4.w, -r2.w
    let t159 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * r4.www + (-vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)));
    r6i.x = bitcast<i32>(t159.x);
    r6i.z = bitcast<i32>(t159.y);
    r6i.w = bitcast<i32>(t159.z);
    // 342: mad r6.xzw, r1.w, r6.xxzw, r2.w
    let t160 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r6i.x = bitcast<i32>(t160.x);
    r6i.z = bitcast<i32>(t160.y);
    r6i.w = bitcast<i32>(t160.z);
    // 343: add r9.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t161 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r9.x = t161.x;
    r9.y = t161.y;
    r9.z = t161.z;
    // 344: dp3 r1.w, r9.xyzx, r9.xyzx
    let t162 = dot(r9.xyz, r9.xyz);
    r1i.w = bitcast<i32>(t162);
    // 345: rsq r1.w, r1.w
    let t163 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t163);
    // 346: mul r9.xyz, r1.w, r9.xyzx
    let t164 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r9.xyz;
    r9.x = t164.x;
    r9.y = t164.y;
    r9.z = t164.z;
    // 347: mad r12.xy, v5.xyxx, cb4[17].xyxx, cb4[17].zwzz
    let t165 = v5.xy * m.ext[17].xy + m.ext[17].zw;
    r12.x = t165.x;
    r12.y = t165.y;
    // 348: sample_indexable(texture2d) r12.xyz, r12.xyxx, t2.xywz, s3
    let t166 = ac_sample(line_tex, 3u, r12.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r12.x = t166.x;
    r12.y = t166.y;
    r12.z = t166.z;
    // 349: mul r12.x, r12.x, r12.z
    r12.x = r12.x * r12.z;
    // 350: mad r12.xy, r12.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t167 = r12.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r12.x = t167.x;
    r12.y = t167.y;
    // 351: dp2 r1.w, r12.xyxx, r12.xyxx
    let t168 = dot(r12.xy, r12.xy);
    r1i.w = bitcast<i32>(t168);
    // 352: min r1.w, r1.w, l(1.00000000e+00)
    let t169 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t169);
    // 353: add r1.w, -r1.w, l(1.00000000e+00)
    let t170 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t170);
    // 354: sqrt r1.w, r1.w
    let t171 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t171);
    // 355: max r1.w, r1.w, l(1.00000002e-16)
    let t172 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t172);
    // 356: mul r13.xy, r12.xyxx, cb4[27].z
    let t173 = r12.xy * m.shadow.zz;
    r13i.x = bitcast<i32>(t173.x);
    r13i.y = bitcast<i32>(t173.y);
    // 357: mov_sat r2.w, cb4[27].z
    let t174 = saturate(m.shadow.z);
    r2i.w = bitcast<i32>(t174);
    // 358: add r1.w, r1.w, l(-1.00000000e+00)
    let t175 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t175);
    // 359: mad r13.zw, r2.w, r1.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t176 = vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + vec2<f32>(1.0, 1.0);
    r13i.z = bitcast<i32>(t176.x);
    r13i.w = bitcast<i32>(t176.y);
    // 360: dp3 r14.x, r8.xyzx, r13.xywx
    r14.x = dot(r8.xyz, vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    // 361: dp3 r14.y, r10.xyzx, r13.xywx
    r14.y = dot(r10.xyz, vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    // 362: dp3 r14.z, r11.xyzx, r13.xywx
    r14.z = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    // 363: dp3 r2.w, r14.xyzx, r14.xyzx
    let t177 = dot(r14.xyz, r14.xyz);
    r2i.w = bitcast<i32>(t177);
    // 364: rsq r2.w, r2.w
    let t178 = inverseSqrt(bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t178);
    // 365: mul r14.xyz, r2.w, r14.xyzx
    let t179 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r14.xyz;
    r14.x = t179.x;
    r14.y = t179.y;
    r14.z = t179.z;
    // 366: dp3 r2.w, r9.xyzx, r14.xyzx
    let t180 = dot(r9.xyz, r14.xyz);
    r2i.w = bitcast<i32>(t180);
    // 367: add r2.w, r2.w, l(1.00000000e+00)
    let t181 = bitcast<f32>(r2i.w) + 1.0;
    r2i.w = bitcast<i32>(t181);
    // 368: mad_sat r9.y, r2.w, l(-5.00000000e-01), l(1.00000000e+00)
    r9.y = saturate(bitcast<f32>(r2i.w) * -0.5 + 1.0);
    // 369: add r5.yw, -r5.zzzy, l(0.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t182 = (-vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.y))) + vec2<f32>(1.0, 1.0);
    r5i.y = bitcast<i32>(t182.x);
    r5i.w = bitcast<i32>(t182.y);
    // 370: mul r2.w, r9.y, cb4[18].w
    let t183 = r9.y * m.ext[18].w;
    r2i.w = bitcast<i32>(t183);
    // 371: mul r2.w, r5.y, r2.w
    let t184 = bitcast<f32>(r5i.y) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t184);
    // 372: add r15.xyz, cb4[18].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t185 = m.ext[18].xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r15.x = t185.x;
    r15.y = t185.y;
    r15.z = t185.z;
    // 373: mad r15.xyz, r2.w, r15.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t186 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r15.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r15.x = t186.x;
    r15.y = t186.y;
    r15.z = t186.z;
    // 374: mad r9.zw, v5.xxxy, cb4[12].xxxy, cb4[12].zzzw
    let t187 = v5.xy * m.ext[12].xy + m.ext[12].zw;
    r9.z = t187.x;
    r9.w = t187.y;
    // 375: sample_indexable(texture2d) r16.xyzw, r9.zwzz, t3.xyzw, s4
    let t188 = ac_sample(main_tex, 0u, r9.zw, vec4<f32>(0.0)).xyzw;
    r16i.x = bitcast<i32>(t188.x);
    r16i.y = bitcast<i32>(t188.y);
    r16i.z = bitcast<i32>(t188.z);
    r16i.w = bitcast<i32>(t188.w);
    // 376: add r16.xyz, r16.xyzx, -cb4[13].xyzx
    let t189 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + (-m.ext[13].xyz);
    r16i.x = bitcast<i32>(t189.x);
    r16i.y = bitcast<i32>(t189.y);
    r16i.z = bitcast<i32>(t189.z);
    // 377: mad r16.xyw, r16.w, r16.yzyx, cb4[13].yzyx
    let t190 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.x)) + m.ext[13].yzx;
    r16i.x = bitcast<i32>(t190.x);
    r16i.y = bitcast<i32>(t190.y);
    r16i.w = bitcast<i32>(t190.z);
    // 378: mad r9.zw, v5.xxxy, cb4[9].xxxy, cb4[9].zzzw
    let t191 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r9.z = t191.x;
    r9.w = t191.y;
    // 379: sample_indexable(texture2d) r17.xyz, r9.zwzz, t4.xyzw, s5
    let t192 = ac_sample(alpha_mask_tex, 4u, r9.zw, vec4<f32>(0.0)).xyz;
    r17.x = t192.x;
    r17.y = t192.y;
    r17.z = t192.z;
    // 380: mul r9.zw, r17.xxxy, cb4[27].y
    let t193 = r17.xy * m.shadow.yy;
    r9.z = t193.x;
    r9.w = t193.y;
    // 381: add r17.xyw, -r16.wxwy, cb4[11].xyxz
    let t194 = (-vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.x), bitcast<f32>(r16i.y))) + m.ext[11].xyz;
    r17.x = t194.x;
    r17.y = t194.y;
    r17.w = t194.z;
    // 382: mad r17.xyw, r9.z, r17.xyxw, r16.wxwy
    let t195 = r9.zzz * r17.xyw + vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.x), bitcast<f32>(r16i.y));
    r17.x = t195.x;
    r17.y = t195.y;
    r17.w = t195.z;
    // 383: dp3 r2.w, r17.xywx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t196 = dot(r17.xyw, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r2i.w = bitcast<i32>(t196);
    // 384: sqrt r2.w, r2.w
    let t197 = sqrt(bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t197);
    // 385: max r2.w, r2.w, l(1.00000001e-01)
    let t198 = max(bitcast<f32>(r2i.w), 0.1);
    r2i.w = bitcast<i32>(t198);
    // 386: min r2.w, r2.w, l(1.00000000e+00)
    let t199 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t199);
    // 387: mad r12.zw, v5.xxxy, cb4[7].xxxy, cb4[7].zzzw
    let t200 = v5.xy * m.ext[7].xy + m.ext[7].zw;
    r12.z = t200.x;
    r12i.w = bitcast<i32>(t200.y);
    // 388: sample_indexable(texture2d) r5.y, r12.zwzz, t5.yxzw, s6
    let t201 = ac_sample(over1_tex, 5u, vec2<f32>(r12.z, bitcast<f32>(r12i.w)), vec4<f32>(0.0)).x;
    r5i.y = bitcast<i32>(t201);
    // 389: mul r5.y, r5.y, cb4[27].x
    let t202 = bitcast<f32>(r5i.y) * m.shadow.x;
    r5i.y = bitcast<i32>(t202);
    // 390: mul r5.y, r5.y, cb4[10].w
    let t203 = bitcast<f32>(r5i.y) * m.ext[10].w;
    r5i.y = bitcast<i32>(t203);
    // 391: mad r18.xyz, cb4[10].xyzx, r2.w, -r17.xywx
    let t204 = m.ext[10].xyz * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + (-r17.xyw);
    r18i.x = bitcast<i32>(t204.x);
    r18i.y = bitcast<i32>(t204.y);
    r18i.z = bitcast<i32>(t204.z);
    // 392: mad r17.xyw, r5.y, r18.xyxz, r17.xyxw
    let t205 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r17.xyw;
    r17.x = t205.x;
    r17.y = t205.y;
    r17.w = t205.z;
    // 393: mad r18.xyz, cb4[26].wzyw, l(2.00000003e-01, 2.39999995e-01, -2.00000003e-01, 0.00000000e+00), cb4[4].wxyw
    let t206 = m.color3.wzy * vec3<f32>(0.2, 0.24, -0.2) + m.ext[4].wxy;
    r18i.x = bitcast<i32>(t206.x);
    r18i.y = bitcast<i32>(t206.y);
    r18i.z = bitcast<i32>(t206.z);
    // 394: add r18.xyz, r18.xyzx, l(-1.00000001e-01, -1.19999997e-01, 1.00000001e-01, 0.00000000e+00)
    let t207 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + vec3<f32>(-0.1, -0.12, 0.1);
    r18i.x = bitcast<i32>(t207.x);
    r18i.y = bitcast<i32>(t207.y);
    r18i.z = bitcast<i32>(t207.z);
    // 395: mad r2.w, r18.x, l(-2.00000000e+00), l(2.00000000e+00)
    let t208 = bitcast<f32>(r18i.x) * -2.0 + 2.0;
    r2i.w = bitcast<i32>(t208);
    // 396: add r5.y, r2.w, r2.w
    let t209 = bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w);
    r5i.y = bitcast<i32>(t209);
    // 397: add r8.w, -cb4[25].y, l(5.00000000e-01)
    let t210 = (-m.color2.y) + 0.5;
    r8i.w = bitcast<i32>(t210);
    // 398: add r8.w, r8.w, cb4[4].z
    let t211 = bitcast<f32>(r8i.w) + m.ext[4].z;
    r8i.w = bitcast<i32>(t211);
    // 399: mul r8.w, r8.w, l(6.28318548e+00)
    let t212 = bitcast<f32>(r8i.w) * 6.2831855;
    r8i.w = bitcast<i32>(t212);
    // 400: sincos r18.x, r19.x, r8.w
    let sc400_sin = sin(bitcast<f32>(r8i.w));
    let sc400_cos = cos(bitcast<f32>(r8i.w));
    let t213 = sc400_sin;
    r18i.x = bitcast<i32>(t213);
    let t214 = sc400_cos;
    r19i.x = bitcast<i32>(t214);
    // 401: add r2.w, -r2.w, l(5.00000000e-01)
    let t215 = (-bitcast<f32>(r2i.w)) + 0.5;
    r2i.w = bitcast<i32>(t215);
    // 402: add r12.zw, r18.yyyz, v5.zzzw
    let t216 = vec2<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + v5.zw;
    r12.z = t216.x;
    r12i.w = bitcast<i32>(t216.y);
    // 403: mad r12.zw, r5.y, r12.zzzw, r2.w
    let t217 = vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * vec2<f32>(r12.z, bitcast<f32>(r12i.w)) + vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r12.z = t217.x;
    r12i.w = bitcast<i32>(t217.y);
    // 404: add r12.zw, r12.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01)
    let t218 = vec2<f32>(r12.z, bitcast<f32>(r12i.w)) + vec2<f32>(-0.5, -0.5);
    r12.z = t218.x;
    r12i.w = bitcast<i32>(t218.y);
    // 405: mov r20.x, -r18.x
    let t219 = (-bitcast<f32>(r18i.x));
    r20i.x = bitcast<i32>(t219);
    // 406: mov r20.y, r19.x
    r20i.y = r19i.x;
    // 407: mov r20.z, r18.x
    r20i.z = r18i.x;
    // 408: dp2 r18.x, r12.zwzz, r20.yzyy
    let t220 = dot(vec2<f32>(r12.z, bitcast<f32>(r12i.w)), vec2<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z)));
    r18i.x = bitcast<i32>(t220);
    // 409: dp2 r18.y, r12.zwzz, r20.xyxx
    let t221 = dot(vec2<f32>(r12.z, bitcast<f32>(r12i.w)), vec2<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.y)));
    r18i.y = bitcast<i32>(t221);
    // 410: add r12.zw, r18.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t222 = vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) + vec2<f32>(0.5, 0.5);
    r12.z = t222.x;
    r12i.w = bitcast<i32>(t222.y);
    // 411: sample_indexable(texture2d) r12.zw, r12.zwzz, t6.ywxz, s7
    let t223 = ac_sample(over2_tex, 6u, vec2<f32>(r12.z, bitcast<f32>(r12i.w)), vec4<f32>(0.0)).xz;
    r12.z = t223.x;
    r12i.w = bitcast<i32>(t223.y);
    // 412: mul r2.w, r12.z, cb4[5].w
    let t224 = r12.z * m.ext[5].w;
    r2i.w = bitcast<i32>(t224);
    // 413: add r18.xyz, -r17.xywx, cb4[5].xyzx
    let t225 = (-r17.xyw) + m.ext[5].xyz;
    r18i.x = bitcast<i32>(t225.x);
    r18i.y = bitcast<i32>(t225.y);
    r18i.z = bitcast<i32>(t225.z);
    // 414: mad r17.xyw, r2.w, r18.xyxz, r17.xyxw
    let t226 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r17.xyw;
    r17.x = t226.x;
    r17.y = t226.y;
    r17.w = t226.z;
    // 415: mul r2.w, r12.w, cb4[14].w
    let t227 = bitcast<f32>(r12i.w) * m.ext[14].w;
    r2i.w = bitcast<i32>(t227);
    // 416: add r18.xyz, -cb4[14].xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t228 = (-m.ext[14].xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r18i.x = bitcast<i32>(t228.x);
    r18i.y = bitcast<i32>(t228.y);
    r18i.z = bitcast<i32>(t228.z);
    // 417: add r19.xyz, -r17.xywx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t229 = (-r17.xyw) + vec3<f32>(1.0, 1.0, 1.0);
    r19i.x = bitcast<i32>(t229.x);
    r19i.y = bitcast<i32>(t229.y);
    r19i.z = bitcast<i32>(t229.z);
    // 418: mad r18.xyz, -r18.xyzx, r19.xyzx, -r17.xywx
    let t230 = (-vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z))) * vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) + (-r17.xyw);
    r18i.x = bitcast<i32>(t230.x);
    r18i.y = bitcast<i32>(t230.y);
    r18i.z = bitcast<i32>(t230.z);
    // 419: add r18.xyz, r18.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t231 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r18i.x = bitcast<i32>(t231.x);
    r18i.y = bitcast<i32>(t231.y);
    r18i.z = bitcast<i32>(t231.z);
    // 420: mad_sat r17.xyw, r2.w, r18.xyxz, r17.xyxw
    let t232 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r17.xyw);
    r17.x = t232.x;
    r17.y = t232.y;
    r17.w = t232.z;
    // 421: mad r12.zw, v9.xxxy, cb4[1].xxxy, cb4[1].zzzw
    let t233 = v9.xy * m.ext[1].xy + m.ext[1].zw;
    r12.z = t233.x;
    r12i.w = bitcast<i32>(t233.y);
    // 422: sample_indexable(texture2d) r12.zw, r12.zwzz, t7.ywxz, s8
    let t234 = ac_sample(over3_tex, 7u, vec2<f32>(r12.z, bitcast<f32>(r12i.w)), vec4<f32>(0.0)).xz;
    r12.z = t234.x;
    r12i.w = bitcast<i32>(t234.y);
    // 423: mul r5.y, r12.z, cb4[2].w
    let t235 = r12.z * m.ext[2].w;
    r5i.y = bitcast<i32>(t235);
    // 424: add r18.xyz, -r17.xywx, cb4[2].xyzx
    let t236 = (-r17.xyw) + m.ext[2].xyz;
    r18i.x = bitcast<i32>(t236.x);
    r18i.y = bitcast<i32>(t236.y);
    r18i.z = bitcast<i32>(t236.z);
    // 425: mad r17.xyw, r5.y, r18.xyxz, r17.xyxw
    let t237 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r17.xyw;
    r17.x = t237.x;
    r17.y = t237.y;
    r17.w = t237.z;
    // 426: mul r5.y, r12.w, cb4[8].w
    let t238 = bitcast<f32>(r12i.w) * m.ext[8].w;
    r5i.y = bitcast<i32>(t238);
    // 427: ge r8.w, r16.x, r16.y
    r8i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r16i.y));
    // 428: and r8.w, r8.w, l(1065353216)
    r8i.w = r8i.w & 1065353216i;
    // 429: mov r18.xy, r16.yxyy
    let t239 = r16i.yx;
    r18i.x = t239.x;
    r18i.y = t239.y;
    // 430: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t240 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r18i.z = t240.x;
    r18i.w = t240.y;
    // 431: add r19.xy, r16.xyxx, -r18.xyxx
    let t241 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) + (-vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r19i.x = bitcast<i32>(t241.x);
    r19i.y = bitcast<i32>(t241.y);
    // 432: mov r19.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t242 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r19i.z = t242.x;
    r19i.w = t242.y;
    // 433: mad r18.xyzw, r8.w, r19.xyzw, r18.xyzw
    let t243 = vec4<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t243.x);
    r18i.y = bitcast<i32>(t243.y);
    r18i.z = bitcast<i32>(t243.z);
    r18i.w = bitcast<i32>(t243.w);
    // 434: ge r8.w, r16.w, r18.x
    r8i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.w) >= bitcast<f32>(r18i.x));
    // 435: and r8.w, r8.w, l(1065353216)
    r8i.w = r8i.w & 1065353216i;
    // 436: mov r16.xyz, r18.xywx
    let t244 = r18i.xyw;
    r16i.x = t244.x;
    r16i.y = t244.y;
    r16i.z = t244.z;
    // 437: mov r18.xyw, r16.wywx
    let t245 = r16i.wyx;
    r18i.x = t245.x;
    r18i.y = t245.y;
    r18i.w = t245.z;
    // 438: add r18.xyzw, -r16.xyzw, r18.xyzw
    let t246 = (-vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w))) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t246.x);
    r18i.y = bitcast<i32>(t246.y);
    r18i.z = bitcast<i32>(t246.z);
    r18i.w = bitcast<i32>(t246.w);
    // 439: mad r16.xyzw, r8.w, r18.xyzw, r16.xyzw
    let t247 = vec4<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r16i.x = bitcast<i32>(t247.x);
    r16i.y = bitcast<i32>(t247.y);
    r16i.z = bitcast<i32>(t247.z);
    r16i.w = bitcast<i32>(t247.w);
    // 440: min r8.w, r16.y, r16.w
    let t248 = min(bitcast<f32>(r16i.y), bitcast<f32>(r16i.w));
    r8i.w = bitcast<i32>(t248);
    // 441: add r8.w, -r8.w, r16.x
    let t249 = (-bitcast<f32>(r8i.w)) + bitcast<f32>(r16i.x);
    r8i.w = bitcast<i32>(t249);
    // 442: add r9.z, -r16.y, r16.w
    r9.z = (-bitcast<f32>(r16i.y)) + bitcast<f32>(r16i.w);
    // 443: mad r10.w, r8.w, l(6.00000000e+00), l(1.00000001e-10)
    let t250 = bitcast<f32>(r8i.w) * 6.0 + 1.0e-10;
    r10i.w = bitcast<i32>(t250);
    // 444: div r9.z, r9.z, r10.w
    r9.z = r9.z / bitcast<f32>(r10i.w);
    // 445: add r9.z, r9.z, r16.z
    r9.z = r9.z + bitcast<f32>(r16i.z);
    // 446: add r10.w, r16.x, l(1.00000001e-10)
    let t251 = bitcast<f32>(r16i.x) + 1.0e-10;
    r10i.w = bitcast<i32>(t251);
    // 447: div r8.w, r8.w, r10.w
    let t252 = bitcast<f32>(r8i.w) / bitcast<f32>(r10i.w);
    r8i.w = bitcast<i32>(t252);
    // 448: add_sat r9.z, |r9.z|, l(-2.99999993e-02)
    r9.z = saturate(abs(r9.z) + -0.03);
    // 449: sqrt r8.w, r8.w
    let t253 = sqrt(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t253);
    // 450: sqrt r10.w, r16.x
    let t254 = sqrt(bitcast<f32>(r16i.x));
    r10i.w = bitcast<i32>(t254);
    // 451: mad r10.w, r10.w, l(5.00000000e-01), l(5.00000000e-01)
    let t255 = bitcast<f32>(r10i.w) * 0.5 + 0.5;
    r10i.w = bitcast<i32>(t255);
    // 452: add r16.xyz, r9.z, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t256 = r9.zzz + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r16i.x = bitcast<i32>(t256.x);
    r16i.y = bitcast<i32>(t256.y);
    r16i.z = bitcast<i32>(t256.z);
    // 453: frc r16.xyz, r16.xyzx
    let t257 = fract(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t257.x);
    r16i.y = bitcast<i32>(t257.y);
    r16i.z = bitcast<i32>(t257.z);
    // 454: mad r16.xyz, r16.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t258 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r16i.x = bitcast<i32>(t258.x);
    r16i.y = bitcast<i32>(t258.y);
    r16i.z = bitcast<i32>(t258.z);
    // 455: add_sat r16.xyz, |r16.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t259 = saturate(abs(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r16i.x = bitcast<i32>(t259.x);
    r16i.y = bitcast<i32>(t259.y);
    r16i.z = bitcast<i32>(t259.z);
    // 456: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t260 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t260.x);
    r16i.y = bitcast<i32>(t260.y);
    r16i.z = bitcast<i32>(t260.z);
    // 457: mad r16.xyz, r8.w, r16.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t261 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t261.x);
    r16i.y = bitcast<i32>(t261.y);
    r16i.z = bitcast<i32>(t261.z);
    // 458: sample_indexable(texture2d) r18.xyzw, v9.zwzz, t8.xyzw, s9
    let t262 = ac_sample(over4_tex, 8u, v9.zw, vec4<f32>(0.0)).xyzw;
    r18i.x = bitcast<i32>(t262.x);
    r18i.y = bitcast<i32>(t262.y);
    r18i.z = bitcast<i32>(t262.z);
    r18i.w = bitcast<i32>(t262.w);
    // 459: add r19.xyzw, r18.wxyz, l(-4.49999988e-01, -4.49999988e-01, -4.49999988e-01, -3.00000012e-01)
    let t263 = vec4<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + vec4<f32>(-0.45, -0.45, -0.45, -0.3);
    r19i.x = bitcast<i32>(t263.x);
    r19i.y = bitcast<i32>(t263.y);
    r19i.z = bitcast<i32>(t263.z);
    r19i.w = bitcast<i32>(t263.w);
    // 460: round_pi r8.w, r19.x
    let t264 = ceil(bitcast<f32>(r19i.x));
    r8i.w = bitcast<i32>(t264);
    // 461: mul r20.xyz, r18.xyzx, r8.w
    let t265 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w));
    r20i.x = bitcast<i32>(t265.x);
    r20i.y = bitcast<i32>(t265.y);
    r20i.z = bitcast<i32>(t265.z);
    // 462: mul r8.w, r20.x, cb4[20].w
    let t266 = bitcast<f32>(r20i.x) * m.ext[20].w;
    r8i.w = bitcast<i32>(t266);
    // 463: mad r16.xyz, r10.w, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t267 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t267.x);
    r16i.y = bitcast<i32>(t267.y);
    r16i.z = bitcast<i32>(t267.z);
    // 464: mad r16.xyz, r8.w, r16.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t268 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t268.x);
    r16i.y = bitcast<i32>(t268.y);
    r16i.z = bitcast<i32>(t268.z);
    // 465: mad r17.xyw, cb4[8].xyxz, r5.y, r17.xyxw
    let t269 = m.ext[8].xyz * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) + r17.xyw;
    r17.x = t269.x;
    r17.y = t269.y;
    r17.w = t269.z;
    // 466: mul r21.xyz, r16.xyzx, r17.xywx
    let t270 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r17.xyw;
    r21.x = t270.x;
    r21.y = t270.y;
    r21.z = t270.z;
    // 467: mul r8.w, r20.z, cb4[3].w
    let t271 = bitcast<f32>(r20i.z) * m.ext[3].w;
    r8i.w = bitcast<i32>(t271);
    // 468: mad r16.xyz, -r17.xywx, r16.xyzx, cb4[3].xyzx
    let t272 = (-r17.xyw) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + m.ext[3].xyz;
    r16i.x = bitcast<i32>(t272.x);
    r16i.y = bitcast<i32>(t272.y);
    r16i.z = bitcast<i32>(t272.z);
    // 469: mad r16.xyz, r8.w, r16.xyzx, r21.xyzx
    let t273 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + r21.xyz;
    r16i.x = bitcast<i32>(t273.x);
    r16i.y = bitcast<i32>(t273.y);
    r16i.z = bitcast<i32>(t273.z);
    // 470: dp3 r8.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t274 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r8i.w = bitcast<i32>(t274);
    // 471: add r17.xyw, -r16.xyxz, r8.w
    let t275 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w));
    r17.x = t275.x;
    r17.y = t275.y;
    r17.w = t275.z;
    // 472: mad r16.xyz, r17.xywx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00), r16.xyzx
    let t276 = r17.xyw * vec3<f32>(0.15, 0.15, 0.15) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t276.x);
    r16i.y = bitcast<i32>(t276.y);
    r16i.z = bitcast<i32>(t276.z);
    // 473: mul r17.xyw, r15.xyxz, r16.xyxz
    let t277 = r15.xyz * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r17.x = t277.x;
    r17.y = t277.y;
    r17.w = t277.z;
    // 474: mad r21.xy, cb4[6].zwzz, v5.xyxx, cb4[6].xyxx
    let t278 = m.ext[6].zw * v5.xy + m.ext[6].xy;
    r21.x = t278.x;
    r21.y = t278.y;
    // 475: sample_indexable(texture2d) r12.zw, r21.xyxx, t9.zwxy, s10
    let t279 = ac_sample(liquid_tex, 13u, r21.xy, vec4<f32>(0.0)).xy;
    r12.z = t279.x;
    r12i.w = bitcast<i32>(t279.y);
    // 476: add r18.xy, r12.wzww, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t280 = vec2<f32>(bitcast<f32>(r12i.w), r12.z) + vec2<f32>(-0.1, -0.1);
    r18i.x = bitcast<i32>(t280.x);
    r18i.y = bitcast<i32>(t280.y);
    // 477: add_sat r18.xy, r18.xyxx, r18.xyxx
    let t281 = saturate(vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) + vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r18i.x = bitcast<i32>(t281.x);
    r18i.y = bitcast<i32>(t281.y);
    // 478: mad r20.xz, r18.xxyx, l(-2.00000000e+00, 0.00000000e+00, -2.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 0.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t282 = vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r20i.x = bitcast<i32>(t282.x);
    r20i.z = bitcast<i32>(t282.y);
    // 479: mul r18.xy, r18.xyxx, r18.xyxx
    let t283 = vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) * vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y));
    r18i.x = bitcast<i32>(t283.x);
    r18i.y = bitcast<i32>(t283.y);
    // 480: add_sat r8.w, cb4[23].w, l(-1.00000000e+00)
    let t284 = saturate(m.ext[23].w + -1.0);
    r8i.w = bitcast<i32>(t284);
    // 481: mul r18.xy, r18.xyxx, r20.xzxx
    let t285 = vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) * vec2<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z));
    r18i.x = bitcast<i32>(t285.x);
    r18i.y = bitcast<i32>(t285.y);
    // 482: mad r9.z, r4.w, l(1.23000002e+00), l(-3.10000002e-01)
    r9.z = r4.w * 1.23 + -0.31;
    // 483: add r5.x, -r5.z, r5.x
    let t286 = (-bitcast<f32>(r5i.z)) + bitcast<f32>(r5i.x);
    r5i.x = bitcast<i32>(t286);
    // 484: add_sat r5.x, -r5.x, r9.z
    let t287 = saturate((-bitcast<f32>(r5i.x)) + r9.z);
    r5i.x = bitcast<i32>(t287);
    // 485: mul r8.w, r8.w, r18.x
    let t288 = bitcast<f32>(r8i.w) * bitcast<f32>(r18i.x);
    r8i.w = bitcast<i32>(t288);
    // 486: mul r9.z, r18.y, cb4[23].w
    r9.z = bitcast<f32>(r18i.y) * m.ext[23].w;
    // 487: max r8.w, r8.w, r9.z
    let t289 = max(bitcast<f32>(r8i.w), r9.z);
    r8i.w = bitcast<i32>(t289);
    // 488: min r5.x, r5.x, r8.w
    let t290 = min(bitcast<f32>(r5i.x), bitcast<f32>(r8i.w));
    r5i.x = bitcast<i32>(t290);
    // 489: mad r20.xzw, r5.x, l(1.59999967e-01, 0.00000000e+00, 2.20000029e-01, 2.69999981e-01), l(8.00000012e-01, 0.00000000e+00, 6.99999988e-01, 5.50000012e-01)
    let t291 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r20i.x = bitcast<i32>(t291.x);
    r20i.z = bitcast<i32>(t291.y);
    r20.w = t291.z;
    // 490: add r21.zw, r21.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t292 = r21.xy + vec2<f32>(0.0125, 0.0125);
    r21.z = t292.x;
    r21.w = t292.y;
    // 491: sample_indexable(texture2d) r8.w, r21.zyzz, t9.xzwy, s10
    let t293 = ac_sample(liquid_tex, 13u, r21.zy, vec4<f32>(0.0)).y;
    r8i.w = bitcast<i32>(t293);
    // 492: add r22.z, -r12.w, r8.w
    r22.z = (-bitcast<f32>(r12i.w)) + bitcast<f32>(r8i.w);
    // 493: sample_indexable(texture2d) r8.w, r21.xwxx, t9.xzwy, s10
    let t294 = ac_sample(liquid_tex, 13u, r21.xw, vec4<f32>(0.0)).y;
    r8i.w = bitcast<i32>(t294);
    // 494: add r22.w, -r12.w, r8.w
    r22.w = (-bitcast<f32>(r12i.w)) + bitcast<f32>(r8i.w);
    // 495: mul r21.zw, r22.zzzw, l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t295 = r22.zw * vec2<f32>(3.0, 3.0);
    r21.z = t295.x;
    r21.w = t295.y;
    // 496: mov r21.xy, l(0, 0, 0, 0)
    let t296 = vec2<f32>(0.0, 0.0);
    r21.x = t296.x;
    r21.y = t296.y;
    // 497: add r21.xyzw, -r21.xyzw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    r21 = (-r21.xyzw) + vec4<f32>(1.0, 1.0, 0.0, 0.0);
    // 498: dp3 r8.w, r21.yzwy, r21.yzwy
    let t297 = dot(r21.yzw, r21.yzw);
    r8i.w = bitcast<i32>(t297);
    // 499: rsq r8.w, r8.w
    let t298 = inverseSqrt(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t298);
    // 500: mad r21.xyzw, r21.xyzw, r8.w, l(-1.00000000e+00, -1.00000000e+00, -0.00000000e+00, -0.00000000e+00)
    r21 = r21.xyzw * vec4<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + vec4<f32>(-1.0, -1.0, -0.0, -0.0);
    // 501: mad r21.xyzw, r5.x, r21.xyzw, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    r21 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * r21.xyzw + vec4<f32>(1.0, 1.0, 0.0, 0.0);
    // 502: dp3 r8.w, r21.yzwy, r21.yzwy
    let t299 = dot(r21.yzw, r21.yzw);
    r8i.w = bitcast<i32>(t299);
    // 503: rsq r8.w, r8.w
    let t300 = inverseSqrt(bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t300);
    // 504: mul r21.xyzw, r8.w, r21.xyzw
    r21 = vec4<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r21.xyzw;
    // 505: dp3 r22.x, r8.zxyz, r21.yzwy
    r22.x = dot(r8.zxy, r21.yzw);
    // 506: dp3 r22.y, r10.zxyz, r21.yzwy
    r22.y = dot(r10.zxy, r21.yzw);
    // 507: dp3 r22.z, r11.zxyz, r21.yzwy
    r22.z = dot(vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.x), bitcast<f32>(r11i.y)), r21.yzw);
    // 508: dp3 r8.w, r22.xyzx, r1.xyzx
    let t301 = dot(r22.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8i.w = bitcast<i32>(t301);
    // 509: add r8.w, -r8.w, l(1.00000000e+00)
    let t302 = (-bitcast<f32>(r8i.w)) + 1.0;
    r8i.w = bitcast<i32>(t302);
    // 510: max r9.z, r8.w, l(9.99999975e-05)
    r9.z = max(bitcast<f32>(r8i.w), 0.0001);
    // 511: mul r10.w, r9.z, r9.z
    let t303 = r9.z * r9.z;
    r10i.w = bitcast<i32>(t303);
    // 512: mul r9.z, r9.z, r10.w
    r9.z = r9.z * bitcast<f32>(r10i.w);
    // 513: mad r9.z, r9.z, l(1.20000000e+01), l(3.00000012e-01)
    r9.z = r9.z * 12.0 + 0.3;
    // 514: mul r22.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r22 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 515: round_ni r23.xyzw, r22.xyzw
    r23 = floor(r22.xyzw);
    // 516: frc r22.xyzw, r22.xyzw
    r22 = fract(r22.xyzw);
    // 517: mul r24.xyzw, r22.xyzw, r22.xyzw
    r24 = r22.xyzw * r22.xyzw;
    // 518: mad r22.xyzw, -r22.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r22 = (-r22.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 519: mul r25.xyzw, r22.xyzw, r24.xyzw
    r25 = r22.xyzw * r24.xyzw;
    // 520: add r26.xyzw, r23.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    r26 = r23.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    // 521: add r27.xyzw, r23.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    r27 = r23.xyzw + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    // 522: dp2 r10.w, r23.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t304 = dot(r23.xy, vec2<f32>(12.9898, 78.233));
    r10i.w = bitcast<i32>(t304);
    // 523: sincos r10.w, null, r10.w
    let sc523_sin = sin(bitcast<f32>(r10i.w));
    let t305 = sc523_sin;
    r10i.w = bitcast<i32>(t305);
    // 524: mul r10.w, r10.w, l(4.37585469e+04)
    let t306 = bitcast<f32>(r10i.w) * 43758.547;
    r10i.w = bitcast<i32>(t306);
    // 525: frc r10.w, r10.w
    let t307 = fract(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t307);
    // 526: dp2 r11.w, r26.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t308 = dot(r26.xy, vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t308);
    // 527: sincos r11.w, null, r11.w
    let sc527_sin = sin(bitcast<f32>(r11i.w));
    let t309 = sc527_sin;
    r11i.w = bitcast<i32>(t309);
    // 528: mul r11.w, r11.w, l(4.37585469e+04)
    let t310 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t310);
    // 529: frc r11.w, r11.w
    let t311 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t311);
    // 530: dp2 r12.z, r26.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r12.z = dot(r26.zw, vec2<f32>(12.9898, 78.233));
    // 531: sincos r12.z, null, r12.z
    let sc531_sin = sin(r12.z);
    r12.z = sc531_sin;
    // 532: mul r12.z, r12.z, l(4.37585469e+04)
    r12.z = r12.z * 43758.547;
    // 533: dp2 r12.w, r27.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t312 = dot(r27.xy, vec2<f32>(12.9898, 78.233));
    r12i.w = bitcast<i32>(t312);
    // 534: sincos r12.w, null, r12.w
    let sc534_sin = sin(bitcast<f32>(r12i.w));
    let t313 = sc534_sin;
    r12i.w = bitcast<i32>(t313);
    // 535: mul r12.w, r12.w, l(4.37585469e+04)
    let t314 = bitcast<f32>(r12i.w) * 43758.547;
    r12i.w = bitcast<i32>(t314);
    // 536: frc r12.zw, r12.zzzw
    let t315 = fract(vec2<f32>(r12.z, bitcast<f32>(r12i.w)));
    r12.z = t315.x;
    r12i.w = bitcast<i32>(t315.y);
    // 537: mad r22.xyzw, -r24.xyzw, r22.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r22 = (-r24.xyzw) * r22.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 538: mul r11.w, r11.w, r25.x
    let t316 = bitcast<f32>(r11i.w) * r25.x;
    r11i.w = bitcast<i32>(t316);
    // 539: mad r10.w, r22.x, r10.w, r11.w
    let t317 = r22.x * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t317);
    // 540: mul r11.w, r12.w, r25.x
    let t318 = bitcast<f32>(r12i.w) * r25.x;
    r11i.w = bitcast<i32>(t318);
    // 541: mad r11.w, r22.x, r12.z, r11.w
    let t319 = r22.x * r12.z + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t319);
    // 542: mul r11.w, r11.w, r25.y
    let t320 = bitcast<f32>(r11i.w) * r25.y;
    r11i.w = bitcast<i32>(t320);
    // 543: mad r10.w, r22.y, r10.w, r11.w
    let t321 = r22.y * bitcast<f32>(r10i.w) + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t321);
    // 544: add r24.xyzw, r23.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r24 = r23.zwzw + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    // 545: dp2 r11.w, r23.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t322 = dot(r23.zw, vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t322);
    // 546: sincos r11.w, null, r11.w
    let sc546_sin = sin(bitcast<f32>(r11i.w));
    let t323 = sc546_sin;
    r11i.w = bitcast<i32>(t323);
    // 547: mul r11.w, r11.w, l(4.37585469e+04)
    let t324 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t324);
    // 548: frc r11.w, r11.w
    let t325 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t325);
    // 549: dp2 r12.z, r27.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r12.z = dot(r27.zw, vec2<f32>(12.9898, 78.233));
    // 550: sincos r12.z, null, r12.z
    let sc550_sin = sin(r12.z);
    r12.z = sc550_sin;
    // 551: mul r12.z, r12.z, l(4.37585469e+04)
    r12.z = r12.z * 43758.547;
    // 552: dp2 r12.w, r24.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t326 = dot(r24.xy, vec2<f32>(12.9898, 78.233));
    r12i.w = bitcast<i32>(t326);
    // 553: sincos r12.w, null, r12.w
    let sc553_sin = sin(bitcast<f32>(r12i.w));
    let t327 = sc553_sin;
    r12i.w = bitcast<i32>(t327);
    // 554: mul r12.w, r12.w, l(4.37585469e+04)
    let t328 = bitcast<f32>(r12i.w) * 43758.547;
    r12i.w = bitcast<i32>(t328);
    // 555: frc r12.zw, r12.zzzw
    let t329 = fract(vec2<f32>(r12.z, bitcast<f32>(r12i.w)));
    r12.z = t329.x;
    r12i.w = bitcast<i32>(t329.y);
    // 556: dp2 r14.w, r24.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t330 = dot(r24.zw, vec2<f32>(12.9898, 78.233));
    r14i.w = bitcast<i32>(t330);
    // 557: sincos r14.w, null, r14.w
    let sc557_sin = sin(bitcast<f32>(r14i.w));
    let t331 = sc557_sin;
    r14i.w = bitcast<i32>(t331);
    // 558: mul r14.w, r14.w, l(4.37585469e+04)
    let t332 = bitcast<f32>(r14i.w) * 43758.547;
    r14i.w = bitcast<i32>(t332);
    // 559: frc r14.w, r14.w
    let t333 = fract(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t333);
    // 560: mul r12.z, r12.z, r25.z
    r12.z = r12.z * r25.z;
    // 561: mad r11.w, r22.z, r11.w, r12.z
    let t334 = r22.z * bitcast<f32>(r11i.w) + r12.z;
    r11i.w = bitcast<i32>(t334);
    // 562: mul r12.z, r14.w, r25.z
    r12.z = bitcast<f32>(r14i.w) * r25.z;
    // 563: mad r12.z, r22.z, r12.w, r12.z
    r12.z = r22.z * bitcast<f32>(r12i.w) + r12.z;
    // 564: mul r12.z, r12.z, r25.w
    r12.z = r12.z * r25.w;
    // 565: mad r11.w, r22.w, r11.w, r12.z
    let t335 = r22.w * bitcast<f32>(r11i.w) + r12.z;
    r11i.w = bitcast<i32>(t335);
    // 566: mul r11.w, r11.w, l(2.50000000e-01)
    let t336 = bitcast<f32>(r11i.w) * 0.25;
    r11i.w = bitcast<i32>(t336);
    // 567: mad r10.w, r10.w, l(1.25000000e-01), r11.w
    let t337 = bitcast<f32>(r10i.w) * 0.125 + bitcast<f32>(r11i.w);
    r10i.w = bitcast<i32>(t337);
    // 568: mul r12.zw, v5.xxxy, l(0.00000000e+00, 0.00000000e+00, 3.20000000e+01, 3.20000000e+01)
    let t338 = v5.xy * vec2<f32>(32.0, 32.0);
    r12.z = t338.x;
    r12i.w = bitcast<i32>(t338.y);
    // 569: round_ni r18.xy, r12.zwzz
    let t339 = floor(vec2<f32>(r12.z, bitcast<f32>(r12i.w)));
    r18i.x = bitcast<i32>(t339.x);
    r18i.y = bitcast<i32>(t339.y);
    // 570: frc r12.zw, r12.zzzw
    let t340 = fract(vec2<f32>(r12.z, bitcast<f32>(r12i.w)));
    r12.z = t340.x;
    r12i.w = bitcast<i32>(t340.y);
    // 571: mul r22.xy, r12.zwzz, r12.zwzz
    let t341 = vec2<f32>(r12.z, bitcast<f32>(r12i.w)) * vec2<f32>(r12.z, bitcast<f32>(r12i.w));
    r22.x = t341.x;
    r22.y = t341.y;
    // 572: mad r12.zw, -r12.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t342 = (-vec2<f32>(r12.z, bitcast<f32>(r12i.w))) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r12.z = t342.x;
    r12i.w = bitcast<i32>(t342.y);
    // 573: mul r22.zw, r12.zzzw, r22.xxxy
    let t343 = vec2<f32>(r12.z, bitcast<f32>(r12i.w)) * r22.xy;
    r22.z = t343.x;
    r22.w = t343.y;
    // 574: add r23.xyzw, r18.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    r23 = vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    // 575: add r24.xy, r18.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t344 = vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) + vec2<f32>(1.0, 1.0);
    r24.x = t344.x;
    r24.y = t344.y;
    // 576: dp2 r11.w, r18.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t345 = dot(vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)), vec2<f32>(12.9898, 78.233));
    r11i.w = bitcast<i32>(t345);
    // 577: sincos r11.w, null, r11.w
    let sc577_sin = sin(bitcast<f32>(r11i.w));
    let t346 = sc577_sin;
    r11i.w = bitcast<i32>(t346);
    // 578: mul r11.w, r11.w, l(4.37585469e+04)
    let t347 = bitcast<f32>(r11i.w) * 43758.547;
    r11i.w = bitcast<i32>(t347);
    // 579: frc r11.w, r11.w
    let t348 = fract(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t348);
    // 580: dp2 r14.w, r23.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t349 = dot(r23.xy, vec2<f32>(12.9898, 78.233));
    r14i.w = bitcast<i32>(t349);
    // 581: sincos r14.w, null, r14.w
    let sc581_sin = sin(bitcast<f32>(r14i.w));
    let t350 = sc581_sin;
    r14i.w = bitcast<i32>(t350);
    // 582: mul r14.w, r14.w, l(4.37585469e+04)
    let t351 = bitcast<f32>(r14i.w) * 43758.547;
    r14i.w = bitcast<i32>(t351);
    // 583: frc r14.w, r14.w
    let t352 = fract(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t352);
    // 584: dp2 r15.w, r23.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t353 = dot(r23.zw, vec2<f32>(12.9898, 78.233));
    r15i.w = bitcast<i32>(t353);
    // 585: sincos r15.w, null, r15.w
    let sc585_sin = sin(bitcast<f32>(r15i.w));
    let t354 = sc585_sin;
    r15i.w = bitcast<i32>(t354);
    // 586: mul r15.w, r15.w, l(4.37585469e+04)
    let t355 = bitcast<f32>(r15i.w) * 43758.547;
    r15i.w = bitcast<i32>(t355);
    // 587: frc r15.w, r15.w
    let t356 = fract(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t356);
    // 588: dp2 r16.w, r24.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t357 = dot(r24.xy, vec2<f32>(12.9898, 78.233));
    r16i.w = bitcast<i32>(t357);
    // 589: sincos r16.w, null, r16.w
    let sc589_sin = sin(bitcast<f32>(r16i.w));
    let t358 = sc589_sin;
    r16i.w = bitcast<i32>(t358);
    // 590: mul r16.w, r16.w, l(4.37585469e+04)
    let t359 = bitcast<f32>(r16i.w) * 43758.547;
    r16i.w = bitcast<i32>(t359);
    // 591: frc r16.w, r16.w
    let t360 = fract(bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t360);
    // 592: mad r12.zw, -r22.xxxy, r12.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t361 = (-r22.xy) * vec2<f32>(r12.z, bitcast<f32>(r12i.w)) + vec2<f32>(1.0, 1.0);
    r12.z = t361.x;
    r12i.w = bitcast<i32>(t361.y);
    // 593: mul r14.w, r14.w, r22.z
    let t362 = bitcast<f32>(r14i.w) * r22.z;
    r14i.w = bitcast<i32>(t362);
    // 594: mad r11.w, r12.z, r11.w, r14.w
    let t363 = r12.z * bitcast<f32>(r11i.w) + bitcast<f32>(r14i.w);
    r11i.w = bitcast<i32>(t363);
    // 595: mul r14.w, r16.w, r22.z
    let t364 = bitcast<f32>(r16i.w) * r22.z;
    r14i.w = bitcast<i32>(t364);
    // 596: mad r12.z, r12.z, r15.w, r14.w
    r12.z = r12.z * bitcast<f32>(r15i.w) + bitcast<f32>(r14i.w);
    // 597: mul r12.z, r12.z, r22.w
    r12.z = r12.z * r22.w;
    // 598: mad r11.w, r12.w, r11.w, r12.z
    let t365 = bitcast<f32>(r12i.w) * bitcast<f32>(r11i.w) + r12.z;
    r11i.w = bitcast<i32>(t365);
    // 599: mad r10.w, r11.w, l(5.00000000e-01), r10.w
    let t366 = bitcast<f32>(r11i.w) * 0.5 + bitcast<f32>(r10i.w);
    r10i.w = bitcast<i32>(t366);
    // 600: min r9.z, r9.z, l(1.00000000e+00)
    r9.z = min(r9.z, 1.0);
    // 601: mul r10.w, r10.w, l(7.50000000e-01)
    let t367 = bitcast<f32>(r10i.w) * 0.75;
    r10i.w = bitcast<i32>(t367);
    // 602: max r9.z, r9.z, r10.w
    r9.z = max(r9.z, bitcast<f32>(r10i.w));
    // 603: mad r20.xzw, -r15.xxyz, r16.xxyz, r20.xxzw
    let t368 = (-r15.xyz) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w);
    r20i.x = bitcast<i32>(t368.x);
    r20i.z = bitcast<i32>(t368.y);
    r20.w = t368.z;
    // 604: mad r20.xzw, r9.z, r20.xxzw, r17.xxyw
    let t369 = r9.zzz * vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w) + r17.xyw;
    r20i.x = bitcast<i32>(t369.x);
    r20i.z = bitcast<i32>(t369.y);
    r20.w = t369.z;
    // 605: mul_sat r8.w, r8.w, l(2.40000000e+01)
    let t370 = saturate(bitcast<f32>(r8i.w) * 24.0);
    r8i.w = bitcast<i32>(t370);
    // 606: add r8.w, -r8.w, l(1.00000000e+00)
    let t371 = (-bitcast<f32>(r8i.w)) + 1.0;
    r8i.w = bitcast<i32>(t371);
    // 607: add_sat r20.xzw, r8.w, r20.xxzw
    let t372 = saturate(vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w));
    r20i.x = bitcast<i32>(t372.x);
    r20i.z = bitcast<i32>(t372.y);
    r20.w = t372.z;
    // 608: mad r20.xzw, -r15.xxyz, r16.xxyz, r20.xxzw
    let t373 = (-r15.xyz) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w);
    r20i.x = bitcast<i32>(t373.x);
    r20i.z = bitcast<i32>(t373.y);
    r20.w = t373.z;
    // 609: mad r20.xzw, r5.x, r20.xxzw, r17.xxyw
    let t374 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w) + r17.xyw;
    r20i.x = bitcast<i32>(t374.x);
    r20i.z = bitcast<i32>(t374.y);
    r20.w = t374.z;
    // 610: dp3 r4.x, r1.xyzx, r4.xyzx
    r4.x = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r4.xyz);
    // 611: mad r4.x, r4.x, l(-3.00000012e-01), l(8.99999976e-01)
    r4.x = r4.x * -0.3 + 0.9;
    // 612: mul r4.y, r0.w, l(4.00000000e+00)
    r4.y = bitcast<f32>(r0i.w) * 4.0;
    // 613: mad r4.x, -r0.w, l(5.00000000e-01), r4.x
    r4.x = (-bitcast<f32>(r0i.w)) * 0.5 + r4.x;
    // 614: add r4.x, r4.x, l(-1.00000000e+00)
    r4.x = r4.x + -1.0;
    // 615: mad_sat r0.w, r0.w, r4.x, l(1.00000000e+00)
    let t375 = saturate(bitcast<f32>(r0i.w) * r4.x + 1.0);
    r0i.w = bitcast<i32>(t375);
    // 616: mul r4.x, cb4[27].w, l(3.00000012e-01)
    r4.x = m.shadow.w * 0.3;
    // 617: max r4.x, r4.x, cb4[25].x
    r4.x = max(r4.x, m.color2.x);
    // 618: mad r22.xyz, r20.xzwx, r0.w, -r20.xzwx
    let t376 = vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w));
    r22.x = t376.x;
    r22.y = t376.y;
    r22.z = t376.z;
    // 619: mad r20.xzw, r4.x, r22.xxyz, r20.xxzw
    let t377 = r4.xxx * r22.xyz + vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w);
    r20i.x = bitcast<i32>(t377.x);
    r20i.z = bitcast<i32>(t377.y);
    r20.w = t377.z;
    // 620: add_sat r6.xzw, r6.xxzw, r20.xxzw
    let t378 = saturate(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) + vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w));
    r6i.x = bitcast<i32>(t378.x);
    r6i.z = bitcast<i32>(t378.y);
    r6i.w = bitcast<i32>(t378.z);
    // 621: mad r20.xzw, r6.xxzw, l(9.80000019e-01, 0.00000000e+00, 9.80000019e-01, 9.80000019e-01), l(9.99999978e-03, 0.00000000e+00, 9.99999978e-03, 9.99999978e-03)
    let t379 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r20i.x = bitcast<i32>(t379.x);
    r20i.z = bitcast<i32>(t379.y);
    r20.w = t379.z;
    // 622: add r0.w, r20.z, r20.x
    let t380 = bitcast<f32>(r20i.z) + bitcast<f32>(r20i.x);
    r0i.w = bitcast<i32>(t380);
    // 623: add r0.w, r20.w, r0.w
    let t381 = r20.w + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t381);
    // 624: mad r22.xyz, r0.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t382 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r22.x = t382.x;
    r22.y = t382.y;
    r22.z = t382.z;
    // 625: mad r0.w, r22.x, l(8.50000024e-01), l(1.00000000e+00)
    let t383 = r22.x * 0.85 + 1.0;
    r0i.w = bitcast<i32>(t383);
    // 626: mul r12.xy, r12.xyxx, cb4[24].w
    let t384 = r12.xy * m.color1.ww;
    r12.x = t384.x;
    r12.y = t384.y;
    // 627: mov_sat r4.x, cb4[24].w
    r4.x = saturate(m.color1.w);
    // 628: mad r12.z, r4.x, r1.w, l(1.00000000e+00)
    r12.z = r4.x * bitcast<f32>(r1i.w) + 1.0;
    // 629: dp3 r23.x, r8.xyzx, r12.xyzx
    r23.x = dot(r8.xyz, r12.xyz);
    // 630: dp3 r23.y, r10.xyzx, r12.xyzx
    r23.y = dot(r10.xyz, r12.xyz);
    // 631: dp3 r23.z, r11.xyzx, r12.xyzx
    r23.z = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r12.xyz);
    // 632: dp3 r1.w, r23.xyzx, r23.xyzx
    let t385 = dot(r23.xyz, r23.xyz);
    r1i.w = bitcast<i32>(t385);
    // 633: rsq r1.w, r1.w
    let t386 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t386);
    // 634: mul r12.xyz, r1.w, r23.xyzx
    let t387 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r23.xyz;
    r12.x = t387.x;
    r12.y = t387.y;
    r12.z = t387.z;
    // 635: dp3 r4.x, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r4.x = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 636: mul_sat r4.x, r4.x, l(1.00000000e+01)
    r4.x = saturate(r4.x * 10.0);
    // 637: mad r4.z, r4.x, l(-2.00000000e+00), l(3.00000000e+00)
    r4.z = r4.x * -2.0 + 3.0;
    // 638: mul r4.x, r4.x, r4.x
    r4.x = r4.x * r4.x;
    // 639: mul r4.x, r4.x, r4.z
    r4.x = r4.x * r4.z;
    // 640: min r4.x, r4.x, l(1.00000000e+00)
    r4.x = min(r4.x, 1.0);
    // 641: mad r23.xzw, cb0[6].xxyz, r0.z, -r1.xxyz
    let t388 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r23.x = t388.x;
    r23.z = t388.y;
    r23.w = t388.z;
    // 642: mad r23.xzw, r4.x, r23.xxzw, r1.xxyz
    let t389 = r4.xxx * r23.xzw + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r23.x = t389.x;
    r23.z = t389.y;
    r23.w = t389.z;
    // 643: add r7.xyzw, r7.xyzw, -r13.xyww
    let t390 = vec4<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w) + (-vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)));
    r7.x = t390.x;
    r7i.y = bitcast<i32>(t390.y);
    r7i.z = bitcast<i32>(t390.z);
    r7.w = t390.w;
    // 644: mad r7.xyzw, r4.y, r7.xyzw, r13.xyzw
    let t391 = r4.yyyy * vec4<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w) + vec4<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
    r7.x = t391.x;
    r7i.y = bitcast<i32>(t391.y);
    r7i.z = bitcast<i32>(t391.z);
    r7.w = t391.w;
    // 645: mul r13.xyzw, r21.xyzw, r7.xyzw
    let t392 = r21.xyzw * vec4<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w);
    r13i.x = bitcast<i32>(t392.x);
    r13i.y = bitcast<i32>(t392.y);
    r13i.z = bitcast<i32>(t392.z);
    r13i.w = bitcast<i32>(t392.w);
    // 646: add r4.xy, r13.zwzz, r13.xyxx
    let t393 = vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) + vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y));
    r4.x = t393.x;
    r4.y = t393.y;
    // 647: mul r4.z, r21.y, r7.w
    r4.z = r21.y * r7.w;
    // 648: dp3 r0.z, r4.xyzx, r4.xyzx
    let t394 = dot(r4.xyz, r4.xyz);
    r0i.z = bitcast<i32>(t394);
    // 649: rsq r0.z, r0.z
    let t395 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t395);
    // 650: mul r4.xyz, r0.z, r4.xyzx
    let t396 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r4.xyz;
    r4.x = t396.x;
    r4.y = t396.y;
    r4.z = t396.z;
    // 651: dp3 r7.x, r8.xyzx, r4.xyzx
    r7.x = dot(r8.xyz, r4.xyz);
    // 652: dp3 r7.y, r10.xyzx, r4.xyzx
    let t397 = dot(r10.xyz, r4.xyz);
    r7i.y = bitcast<i32>(t397);
    // 653: dp3 r7.z, r11.xyzx, r4.xyzx
    let t398 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r4.xyz);
    r7i.z = bitcast<i32>(t398);
    // 654: dp3 r0.z, r7.xyzx, r7.xyzx
    let t399 = dot(vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r0i.z = bitcast<i32>(t399);
    // 655: rsq r0.z, r0.z
    let t400 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t400);
    // 656: mul r4.xyz, r0.z, r7.xyzx
    let t401 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r4.x = t401.x;
    r4.y = t401.y;
    r4.z = t401.z;
    // 657: dp3 r0.z, v7.xyzx, v7.xyzx
    let t402 = dot(v7.xyz, v7.xyz);
    r0i.z = bitcast<i32>(t402);
    // 658: rsq r0.z, r0.z
    let t403 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t403);
    // 659: mul r7.xyz, r0.z, v7.xyzx
    let t404 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * v7.xyz;
    r7.x = t404.x;
    r7i.y = bitcast<i32>(t404.y);
    r7i.z = bitcast<i32>(t404.z);
    // 660: mul r8.xyz, r7.xyzx, cb4[22].xyzx
    let t405 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * m.ext[22].xyz;
    r8.x = t405.x;
    r8.y = t405.y;
    r8.z = t405.z;
    // 661: mad r7.xyz, r7.xyzx, cb4[23].xyzx, r8.xyzx
    let t406 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * m.ext[23].xyz + r8.xyz;
    r7.x = t406.x;
    r7i.y = bitcast<i32>(t406.y);
    r7i.z = bitcast<i32>(t406.z);
    // 662: dp3 r0.z, r7.xyzx, r7.xyzx
    let t407 = dot(vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r0i.z = bitcast<i32>(t407);
    // 663: max r0.z, r0.z, l(1.17549435e-38)
    let t408 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t408);
    // 664: rsq r0.z, r0.z
    let t409 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t409);
    // 665: mul r8.xyz, r0.z, r7.xyzx
    let t410 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r8.x = t410.x;
    r8.y = t410.y;
    r8.z = t410.z;
    // 666: mad r8.xyz, cb4[24].y, r1.xyzx, r8.xyzx
    let t411 = m.color1.yyy * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + r8.xyz;
    r8.x = t411.x;
    r8.y = t411.y;
    r8.z = t411.z;
    // 667: dp3 r7.w, r8.xyzx, r8.xyzx
    r7.w = dot(r8.xyz, r8.xyz);
    // 668: max r7.w, r7.w, l(1.17549435e-38)
    r7.w = max(r7.w, 1.1754944e-38);
    // 669: rsq r7.w, r7.w
    r7.w = inverseSqrt(r7.w);
    // 670: mad r8.xyz, r8.xyzx, r7.w, -r4.xyzx
    let t412 = r8.xyz * r7.www + (-r4.xyz);
    r8.x = t412.x;
    r8.y = t412.y;
    r8.z = t412.z;
    // 671: mad r8.xyz, r5.z, r8.xyzx, r4.xyzx
    let t413 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * r8.xyz + r4.xyz;
    r8.x = t413.x;
    r8.y = t413.y;
    r8.z = t413.z;
    // 672: dp3 r7.w, r23.xzwx, r8.xyzx
    r7.w = dot(r23.xzw, r8.xyz);
    // 673: mov_sat r8.w, r7.w
    let t414 = saturate(r7.w);
    r8i.w = bitcast<i32>(t414);
    // 674: max r9.z, r9.w, r20.y
    r9.z = max(r9.w, bitcast<f32>(r20i.y));
    // 675: mad r10.xy, v9.xyxx, cb4[0].xyxx, cb4[0].zwzz
    let t415 = v9.xy * m.ext[0].xy + m.ext[0].zw;
    r10.x = t415.x;
    r10.y = t415.y;
    // 676: sample_indexable(texture2d) r10.xy, r10.xyxx, t10.xzyw, s12
    let t416 = ac_sample(over5_tex, 9u, r10.xy, vec4<f32>(0.0)).xz;
    r10.x = t416.x;
    r10.y = t416.y;
    // 677: max r11.xyz, v10.xyzx, l(-5.00000000e+00, -5.00000000e+00, -5.00000000e+00, 0.00000000e+00)
    let t417 = max(v10.xyz, vec3<f32>(-5.0, -5.0, -5.0));
    r11i.x = bitcast<i32>(t417.x);
    r11i.y = bitcast<i32>(t417.y);
    r11i.z = bitcast<i32>(t417.z);
    // 678: min r11.xyz, r11.xyzx, l(5.00000000e+00, 5.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t418 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(5.0, 5.0, -1.0));
    r11i.x = bitcast<i32>(t418.x);
    r11i.y = bitcast<i32>(t418.y);
    r11i.z = bitcast<i32>(t418.z);
    // 679: mad r13.xyz, r19.yzwy, l(2.00000000e+01, 2.00000000e+01, -2.50000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t419 = vec3<f32>(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)) * vec3<f32>(20.0, 20.0, -2.5) + vec3<f32>(-1.0, -1.0, 1.0);
    r13i.x = bitcast<i32>(t419.x);
    r13i.y = bitcast<i32>(t419.y);
    r13i.z = bitcast<i32>(t419.z);
    // 680: dp3 r9.w, r11.xyzx, r13.xyzx
    r9.w = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    // 681: add r9.w, r9.w, l(-4.00000006e-01)
    r9.w = r9.w + -0.4;
    // 682: mul_sat r9.w, r9.w, l(5.00000000e+00)
    r9.w = saturate(r9.w * 5.0);
    // 683: add r10.z, r18.w, l(-4.00000006e-01)
    r10.z = bitcast<f32>(r18i.w) + -0.4;
    // 684: mul_sat r10.z, r10.z, l(5.00000000e+00)
    r10.z = saturate(r10.z * 5.0);
    // 685: add r9.w, r9.w, -r10.z
    r9.w = r9.w + (-r10.z);
    // 686: max r9.w, r9.w, l(0.00000000e+00)
    r9.w = max(r9.w, 0.0);
    // 687: max r9.w, r18.z, r9.w
    r9.w = max(bitcast<f32>(r18i.z), r9.w);
    // 688: round_ni r10.z, r18.w
    r10.z = floor(bitcast<f32>(r18i.w));
    // 689: mad r9.w, r10.z, -r9.w, r9.w
    r9.w = r10.z * (-r9.w) + r9.w;
    // 690: round_pi r10.z, r18.w
    r10.z = ceil(bitcast<f32>(r18i.w));
    // 691: min r9.w, r9.w, r10.z
    r9.w = min(r9.w, r10.z);
    // 692: max r9.z, r9.z, r10.x
    r9.z = max(r9.z, r10.x);
    // 693: max r9.z, r9.w, r9.z
    r9.z = max(r9.w, r9.z);
    // 694: max r9.w, cb4[24].z, l(1.00000005e-03)
    r9.w = max(m.color1.z, 0.001);
    // 695: min r9.w, r9.w, l(1.00000000e+00)
    r9.w = min(r9.w, 1.0);
    // 696: add r4.w, -r4.w, l(1.00000000e+00)
    r4.w = (-r4.w) + 1.0;
    // 697: max r4.w, r4.w, r9.z
    r4.w = max(r4.w, r9.z);
    // 698: mul r9.z, r9.w, r4.w
    r9.z = r9.w * r4.w;
    // 699: mul r10.z, r9.z, cb4[16].z
    r10.z = r9.z * m.ext[16].z;
    // 700: mov_sat r10.z, r10.z
    r10.z = saturate(r10.z);
    // 701: add r10.z, -r10.z, l(1.00000000e+00)
    r10.z = (-r10.z) + 1.0;
    // 702: mul r8.w, r8.w, r10.z
    let t420 = bitcast<f32>(r8i.w) * r10.z;
    r8i.w = bitcast<i32>(t420);
    // 703: mad_sat r8.w, r8.w, l(9.52381015e-01), -r10.x
    let t421 = saturate(bitcast<f32>(r8i.w) * 0.952381 + (-r10.x));
    r8i.w = bitcast<i32>(t421);
    // 704: sample_c_lz_indexable(texture2d) r10.z, v4.xyxx, t12.x, s0, v4.z
    r10.z = ac_shadow;
    // 705: add r10.w, -cb3[27].x, l(1.00000000e+00)
    let t422 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r10i.w = bitcast<i32>(t422);
    // 706: mad r10.z, r10.z, cb3[27].x, r10.w
    r10.z = r10.z * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r10i.w);
    // 707: ge r10.w, l(0.00000000e+00), v4.z
    r10i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 708: ge r11.x, v4.z, l(1.00000000e+00)
    r11i.x = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 709: or r10.w, r10.w, r11.x
    r10i.w = r10i.w | r11i.x;
    // 710: movc r10.z, r10.w, l(1.00000000e+00), r10.z
    r10.z = select(r10.z, 1.0, (r10i.w != i32(0i)));
    // 711: mul r10.z, r10.z, cb2[11].z
    r10.z = r10.z * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 712: sample_indexable(texture2d) r8.w, r8.w, t11.xzwy, s11
    let t423 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)), 0.0).y;
    r8i.w = bitcast<i32>(t423);
    // 713: div r0.xy, r0.xyxx, v1.w
    let t424 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t424.x);
    r0i.y = bitcast<i32>(t424.y);
    // 714: min r10.w, cb0[11].x, cb2[11].y
    let t425 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r10i.w = bitcast<i32>(t425);
    // 715: ftoi r10.w, r10.w
    r10i.w = i32(bitcast<f32>(r10i.w));
    // 716: add r11.xyz, v2.xyzx, -cb0[20].xyzx
    let t426 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r11i.x = bitcast<i32>(t426.x);
    r11i.y = bitcast<i32>(t426.y);
    r11i.z = bitcast<i32>(t426.z);
    // 717: dp3 r11.x, r11.xyzx, r11.xyzx
    let t427 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r11i.x = bitcast<i32>(t427);
    // 718: mad_sat r11.x, r11.x, cb3[31].x, cb3[31].y
    let t428 = saturate(bitcast<f32>(r11i.x) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r11i.x = bitcast<i32>(t428);
    // 719: mov r11.yzw, l(0, 0, 0, 0)
    let t429 = vec3<i32>(0i, 0i, 0i);
    r11i.y = t429.x;
    r11i.z = t429.y;
    r11i.w = t429.z;
    // 720: mov r12.w, l(0)
    r12i.w = 0i;
    // 721: loop
    var guard11 = 0i;
    loop {
        guard11 += 1i;
        if (guard11 > 16i) { break; }
        // 722: uge r13.x, r12.w, r10.w
        r13i.x = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r10i.w));
        // 723: breakp_nz r13.x
        if (r13i.x != 0i) { break; }
        // 724: ushr r13.x, r12.w, l(2)
        r13i.x = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 725: and r13.y, r12.w, l(3)
        r13i.y = r12i.w & 3i;
        // 726: dp4 r13.x, cb2[r13.x + 12].xyzw, icb[r13.y + 0].xyzw
        let t430 = dot(ac_per_draw(r13i.x + 12).xyzw, ac_skin_head_icb[r13i.y + 0].xyzw);
        r13i.x = bitcast<i32>(t430);
        // 727: ftoi r13.x, r13.x
        r13i.x = i32(bitcast<f32>(r13i.x));
        // 728: mad r13.yzw, -v2.xxyz, cb1[r13.x + 0].w, cb1[r13.x + 0].xxyz
        let t431 = (-v2.xyz) * ac_add_light(i, r13i.x, 0).www + ac_add_light(i, r13i.x, 0).xyz;
        r13i.y = bitcast<i32>(t431.x);
        r13i.z = bitcast<i32>(t431.y);
        r13i.w = bitcast<i32>(t431.z);
        // 729: dp3 r14.w, r13.yzwy, r13.yzwy
        let t432 = dot(vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)));
        r14i.w = bitcast<i32>(t432);
        // 730: max r14.w, r14.w, l(6.10351563e-05)
        let t433 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t433);
        // 731: rsq r15.w, r14.w
        let t434 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.w = bitcast<i32>(t434);
        // 732: mul r13.yzw, r13.yyzw, r15.w
        let t435 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
        r13i.y = bitcast<i32>(t435.x);
        r13i.z = bitcast<i32>(t435.y);
        r13i.w = bitcast<i32>(t435.z);
        // 733: rcp r15.w, r14.w
        let t436 = 1.0 / bitcast<f32>(r14i.w);
        r15i.w = bitcast<i32>(t436);
        // 734: mul r14.w, r14.w, cb1[r13.x + 512].x
        let t437 = bitcast<f32>(r14i.w) * ac_add_light(i, r13i.x, 512).x;
        r14i.w = bitcast<i32>(t437);
        // 735: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t438 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t438);
        // 736: max r14.w, r14.w, l(0.00000000e+00)
        let t439 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t439);
        // 737: mul r14.w, r14.w, r14.w
        let t440 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t440);
        // 738: mul r14.w, r14.w, r15.w
        let t441 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t441);
        // 739: dp3 r15.w, cb1[r13.x + 768].xyzx, r13.yzwy
        let t442 = dot(ac_add_light(i, r13i.x, 768).xyz, vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)));
        r15i.w = bitcast<i32>(t442);
        // 740: mad_sat r15.w, r15.w, cb1[r13.x + 512].z, cb1[r13.x + 512].w
        let t443 = saturate(bitcast<f32>(r15i.w) * ac_add_light(i, r13i.x, 512).z + ac_add_light(i, r13i.x, 512).w);
        r15i.w = bitcast<i32>(t443);
        // 741: mul r15.w, r15.w, r15.w
        let t444 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t444);
        // 742: mul r14.w, r14.w, r15.w
        let t445 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t445);
        // 743: ftoi r15.w, cb3[r13.x + 33].w
        r15i.w = i32(ac_add_shadow(r13i.x, 33).w);
        // 744: ige r16.w, r15.w, l(0)
        r16i.w = select(i32(0i), i32(-1i), r15i.w >= 0i);
        // 745: if_nz r16.w
        if (r16i.w != 0i) {
            // 746: ne r16.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.x + 33].z
            r16i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.x, 33).z);
            // 747: if_nz r16.w
            if (r16i.w != 0i) {
                // 748: ge r18.xyz, |r13.wwzw|, |r13.yzyy|
                let t446 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.z))) >= abs(vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.y))));
                r18i.x = t446.x;
                r18i.y = t446.y;
                r18i.z = t446.z;
                // 749: and r16.w, r18.y, r18.x
                r16i.w = r18i.y & r18i.x;
                // 750: lt r18.xyw, -r13.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t447 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.z), bitcast<f32>(r13i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r18i.x = t447.x;
                r18i.y = t447.y;
                r18i.w = t447.z;
                // 751: movc r18.xy, r18.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t448 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r18i.xy != vec2<i32>(0i)));
                r18i.x = t448.x;
                r18i.y = t448.y;
                // 752: and r18.w, r18.w, l(1065353216)
                r18i.w = r18i.w & 1065353216i;
                // 753: movc r18.y, r18.z, r18.y, r18.w
                r18i.y = select(r18i.w, r18i.y, (r18i.z != i32(0i)));
                // 754: movc r16.w, r16.w, r18.x, r18.y
                r16i.w = select(r18i.y, r18i.x, (r16i.w != i32(0i)));
                // 755: round_z r18.x, cb3[r13.x + 33].w
                let t449 = trunc(ac_add_shadow(r13i.x, 33).w);
                r18i.x = bitcast<i32>(t449);
                // 756: add r16.w, r16.w, r18.x
                let t450 = bitcast<f32>(r16i.w) + bitcast<f32>(r18i.x);
                r16i.w = bitcast<i32>(t450);
                // 757: ftoi r15.w, r16.w
                r15i.w = i32(bitcast<f32>(r16i.w));
                // 758: endif
            }
            // 759: ishl r15.w, r15.w, l(2)
            r15i.w = r15i.w << (bitcast<u32>(2i) & u32(31u));
            // 760: mul r18.xyzw, v2.y, cb3[r15.w + 290].xyzw
            let t451 = v2.yyyy * ac_add_shadow(r15i.w, 290).xyzw;
            r18i.x = bitcast<i32>(t451.x);
            r18i.y = bitcast<i32>(t451.y);
            r18i.z = bitcast<i32>(t451.z);
            r18i.w = bitcast<i32>(t451.w);
            // 761: mad r18.xyzw, cb3[r15.w + 289].xyzw, v2.x, r18.xyzw
            let t452 = ac_add_shadow(r15i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t452.x);
            r18i.y = bitcast<i32>(t452.y);
            r18i.z = bitcast<i32>(t452.z);
            r18i.w = bitcast<i32>(t452.w);
            // 762: mad r18.xyzw, cb3[r15.w + 291].xyzw, v2.z, r18.xyzw
            let t453 = ac_add_shadow(r15i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t453.x);
            r18i.y = bitcast<i32>(t453.y);
            r18i.z = bitcast<i32>(t453.z);
            r18i.w = bitcast<i32>(t453.w);
            // 763: add r18.xyzw, r18.xyzw, cb3[r15.w + 292].xyzw
            let t454 = vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + ac_add_shadow(r15i.w, 292).xyzw;
            r18i.x = bitcast<i32>(t454.x);
            r18i.y = bitcast<i32>(t454.y);
            r18i.z = bitcast<i32>(t454.z);
            r18i.w = bitcast<i32>(t454.w);
            // 764: div r18.xyz, r18.xyzx, r18.w
            let t455 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) / vec3<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t455.x);
            r18i.y = bitcast<i32>(t455.y);
            r18i.z = bitcast<i32>(t455.z);
            // 765: sample_c_lz_indexable(texture2d) r15.w, r18.xyxx, t13.x, s0, r18.z
            let t456 = 1.0;
            r15i.w = bitcast<i32>(t456);
            // 766: add r16.w, l(1.00000000e+00), -cb3[r13.x + 33].x
            let t457 = 1.0 + (-ac_add_shadow(r13i.x, 33).x);
            r16i.w = bitcast<i32>(t457);
            // 767: mad r15.w, r15.w, cb3[r13.x + 33].x, r16.w
            let t458 = bitcast<f32>(r15i.w) * ac_add_shadow(r13i.x, 33).x + bitcast<f32>(r16i.w);
            r15i.w = bitcast<i32>(t458);
            // 768: ge r16.w, l(0.00000000e+00), r18.z
            r16i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r18i.z));
            // 769: ge r18.x, r18.z, l(1.00000000e+00)
            r18i.x = select(i32(0i), i32(-1i), bitcast<f32>(r18i.z) >= 1.0);
            // 770: or r16.w, r16.w, r18.x
            r16i.w = r16i.w | r18i.x;
            // 771: movc r15.w, r16.w, l(1.00000000e+00), r15.w
            r15i.w = select(r15i.w, bitcast<i32>(1.0), (r16i.w != i32(0i)));
            // 772: else
        } else {
            // 773: mov r15.w, l(1.00000000e+00)
            r15i.w = bitcast<i32>(1.0);
            // 774: endif
        }
        // 775: add r16.w, -r15.w, l(1.00000000e+00)
        let t459 = (-bitcast<f32>(r15i.w)) + 1.0;
        r16i.w = bitcast<i32>(t459);
        // 776: mad r15.w, r11.x, r16.w, r15.w
        let t460 = bitcast<f32>(r11i.x) * bitcast<f32>(r16i.w) + bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t460);
        // 777: and r16.w, cb2[10].x, cb1[r13.x + 1280].x
        r16i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.x, 1280).x);
        // 778: mul r14.w, r14.w, r15.w
        let t461 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t461);
        // 779: mul r18.xyz, r14.w, cb1[r13.x + 256].xyzx
        let t462 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * ac_add_light(i, r13i.x, 256).xyz;
        r18i.x = bitcast<i32>(t462.x);
        r18i.y = bitcast<i32>(t462.y);
        r18i.z = bitcast<i32>(t462.z);
        // 780: dp3_sat r13.x, r8.xyzx, r13.yzwy
        let t463 = saturate(dot(r8.xyz, vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w))));
        r13i.x = bitcast<i32>(t463);
        // 781: mad r13.xyz, r18.xyzx, r13.x, r11.yzwy
        let t464 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) + vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
        r13i.x = bitcast<i32>(t464.x);
        r13i.y = bitcast<i32>(t464.y);
        r13i.z = bitcast<i32>(t464.z);
        // 782: movc r11.yzw, r16.w, r13.xxyz, r11.yyzw
        let t465 = select(r11i.yzw, r13i.xyz, (r16i.www != vec3<i32>(0i)));
        r11i.y = t465.x;
        r11i.z = t465.y;
        r11i.w = t465.z;
        // 783: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 784: endloop
    }
    // 785: mov r13.xyz, l(0, 0, 0, 0)
    let t466 = vec3<i32>(0i, 0i, 0i);
    r13i.x = t466.x;
    r13i.y = t466.y;
    r13i.z = t466.z;
    // 786: mov r12.w, l(0)
    r12i.w = 0i;
    // 787: loop
    var guard12 = 0i;
    loop {
        guard12 += 1i;
        if (guard12 > 16i) { break; }
        // 788: uge r13.w, r12.w, r10.w
        r13i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r10i.w));
        // 789: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 790: ushr r13.w, r12.w, l(2)
        r13i.w = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 791: and r14.w, r12.w, l(3)
        r14i.w = r12i.w & 3i;
        // 792: dp4 r13.w, cb2[r13.w + 12].xyzw, icb[r14.w + 0].xyzw
        let t467 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_skin_head_icb[r14i.w + 0].xyzw);
        r13i.w = bitcast<i32>(t467);
        // 793: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 794: mad r18.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t468 = (-v2.xyz) * ac_add_light(i, r13i.w, 0).www + ac_add_light(i, r13i.w, 0).xyz;
        r18i.x = bitcast<i32>(t468.x);
        r18i.y = bitcast<i32>(t468.y);
        r18i.z = bitcast<i32>(t468.z);
        // 795: dp3 r14.w, r18.xyzx, r18.xyzx
        let t469 = dot(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
        r14i.w = bitcast<i32>(t469);
        // 796: max r14.w, r14.w, l(6.10351563e-05)
        let t470 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t470);
        // 797: rsq r15.w, r14.w
        let t471 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.w = bitcast<i32>(t471);
        // 798: mul r18.xyz, r15.w, r18.xyzx
        let t472 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
        r18i.x = bitcast<i32>(t472.x);
        r18i.y = bitcast<i32>(t472.y);
        r18i.z = bitcast<i32>(t472.z);
        // 799: rcp r15.w, r14.w
        let t473 = 1.0 / bitcast<f32>(r14i.w);
        r15i.w = bitcast<i32>(t473);
        // 800: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t474 = bitcast<f32>(r14i.w) * ac_add_light(i, r13i.w, 512).x;
        r14i.w = bitcast<i32>(t474);
        // 801: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t475 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t475);
        // 802: max r14.w, r14.w, l(0.00000000e+00)
        let t476 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t476);
        // 803: mul r14.w, r14.w, r14.w
        let t477 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t477);
        // 804: mul r14.w, r14.w, r15.w
        let t478 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t478);
        // 805: dp3 r15.w, cb1[r13.w + 768].xyzx, r18.xyzx
        let t479 = dot(ac_add_light(i, r13i.w, 768).xyz, vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
        r15i.w = bitcast<i32>(t479);
        // 806: mad_sat r15.w, r15.w, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t480 = saturate(bitcast<f32>(r15i.w) * ac_add_light(i, r13i.w, 512).z + ac_add_light(i, r13i.w, 512).w);
        r15i.w = bitcast<i32>(t480);
        // 807: mul r15.w, r15.w, r15.w
        let t481 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t481);
        // 808: mul r14.w, r14.w, r15.w
        let t482 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t482);
        // 809: ftoi r15.w, cb3[r13.w + 33].w
        r15i.w = i32(ac_add_shadow(r13i.w, 33).w);
        // 810: ige r16.w, r15.w, l(0)
        r16i.w = select(i32(0i), i32(-1i), r15i.w >= 0i);
        // 811: if_nz r16.w
        if (r16i.w != 0i) {
            // 812: ne r16.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r16i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.w, 33).z);
            // 813: if_nz r16.w
            if (r16i.w != 0i) {
                // 814: ge r19.xyz, |r18.zzyz|, |r18.xyxx|
                let t483 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.z), bitcast<f32>(r18i.y))) >= abs(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x))));
                r19i.x = t483.x;
                r19i.y = t483.y;
                r19i.z = t483.z;
                // 815: and r16.w, r19.y, r19.x
                r16i.w = r19i.y & r19i.x;
                // 816: lt r19.xyw, -r18.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t484 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r19i.x = t484.x;
                r19i.y = t484.y;
                r19i.w = t484.z;
                // 817: movc r19.xy, r19.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t485 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r19i.xy != vec2<i32>(0i)));
                r19i.x = t485.x;
                r19i.y = t485.y;
                // 818: and r18.w, r19.w, l(1065353216)
                r18i.w = r19i.w & 1065353216i;
                // 819: movc r18.w, r19.z, r19.y, r18.w
                r18i.w = select(r18i.w, r19i.y, (r19i.z != i32(0i)));
                // 820: movc r16.w, r16.w, r19.x, r18.w
                r16i.w = select(r18i.w, r19i.x, (r16i.w != i32(0i)));
                // 821: round_z r18.w, cb3[r13.w + 33].w
                let t486 = trunc(ac_add_shadow(r13i.w, 33).w);
                r18i.w = bitcast<i32>(t486);
                // 822: add r16.w, r16.w, r18.w
                let t487 = bitcast<f32>(r16i.w) + bitcast<f32>(r18i.w);
                r16i.w = bitcast<i32>(t487);
                // 823: ftoi r15.w, r16.w
                r15i.w = i32(bitcast<f32>(r16i.w));
                // 824: endif
            }
            // 825: ishl r15.w, r15.w, l(2)
            r15i.w = r15i.w << (bitcast<u32>(2i) & u32(31u));
            // 826: mul r19.xyzw, v2.y, cb3[r15.w + 290].xyzw
            let t488 = v2.yyyy * ac_add_shadow(r15i.w, 290).xyzw;
            r19i.x = bitcast<i32>(t488.x);
            r19i.y = bitcast<i32>(t488.y);
            r19i.z = bitcast<i32>(t488.z);
            r19i.w = bitcast<i32>(t488.w);
            // 827: mad r19.xyzw, cb3[r15.w + 289].xyzw, v2.x, r19.xyzw
            let t489 = ac_add_shadow(r15i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w));
            r19i.x = bitcast<i32>(t489.x);
            r19i.y = bitcast<i32>(t489.y);
            r19i.z = bitcast<i32>(t489.z);
            r19i.w = bitcast<i32>(t489.w);
            // 828: mad r19.xyzw, cb3[r15.w + 291].xyzw, v2.z, r19.xyzw
            let t490 = ac_add_shadow(r15i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w));
            r19i.x = bitcast<i32>(t490.x);
            r19i.y = bitcast<i32>(t490.y);
            r19i.z = bitcast<i32>(t490.z);
            r19i.w = bitcast<i32>(t490.w);
            // 829: add r19.xyzw, r19.xyzw, cb3[r15.w + 292].xyzw
            let t491 = vec4<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z), bitcast<f32>(r19i.w)) + ac_add_shadow(r15i.w, 292).xyzw;
            r19i.x = bitcast<i32>(t491.x);
            r19i.y = bitcast<i32>(t491.y);
            r19i.z = bitcast<i32>(t491.z);
            r19i.w = bitcast<i32>(t491.w);
            // 830: div r19.xyz, r19.xyzx, r19.w
            let t492 = vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) / vec3<f32>(bitcast<f32>(r19i.w), bitcast<f32>(r19i.w), bitcast<f32>(r19i.w));
            r19i.x = bitcast<i32>(t492.x);
            r19i.y = bitcast<i32>(t492.y);
            r19i.z = bitcast<i32>(t492.z);
            // 831: sample_c_lz_indexable(texture2d) r15.w, r19.xyxx, t13.x, s0, r19.z
            let t493 = 1.0;
            r15i.w = bitcast<i32>(t493);
            // 832: add r16.w, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t494 = 1.0 + (-ac_add_shadow(r13i.w, 33).x);
            r16i.w = bitcast<i32>(t494);
            // 833: mad r15.w, r15.w, cb3[r13.w + 33].x, r16.w
            let t495 = bitcast<f32>(r15i.w) * ac_add_shadow(r13i.w, 33).x + bitcast<f32>(r16i.w);
            r15i.w = bitcast<i32>(t495);
            // 834: ge r16.w, l(0.00000000e+00), r19.z
            r16i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r19i.z));
            // 835: ge r18.w, r19.z, l(1.00000000e+00)
            r18i.w = select(i32(0i), i32(-1i), bitcast<f32>(r19i.z) >= 1.0);
            // 836: or r16.w, r16.w, r18.w
            r16i.w = r16i.w | r18i.w;
            // 837: movc r15.w, r16.w, l(1.00000000e+00), r15.w
            r15i.w = select(r15i.w, bitcast<i32>(1.0), (r16i.w != i32(0i)));
            // 838: else
        } else {
            // 839: mov r15.w, l(1.00000000e+00)
            r15i.w = bitcast<i32>(1.0);
            // 840: endif
        }
        // 841: add r16.w, -r15.w, l(1.00000000e+00)
        let t496 = (-bitcast<f32>(r15i.w)) + 1.0;
        r16i.w = bitcast<i32>(t496);
        // 842: mad r15.w, r11.x, r16.w, r15.w
        let t497 = bitcast<f32>(r11i.x) * bitcast<f32>(r16i.w) + bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t497);
        // 843: and r16.w, cb2[10].x, cb1[r13.w + 1280].x
        r16i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.w, 1280).x);
        // 844: mul r14.w, r14.w, r15.w
        let t498 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t498);
        // 845: mul r19.xyz, r14.w, cb1[r13.w + 256].xyzx
        let t499 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * ac_add_light(i, r13i.w, 256).xyz;
        r19i.x = bitcast<i32>(t499.x);
        r19i.y = bitcast<i32>(t499.y);
        r19i.z = bitcast<i32>(t499.z);
        // 846: dp3 r13.w, r18.xyzx, r8.xyzx
        let t500 = dot(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), r8.xyz);
        r13i.w = bitcast<i32>(t500);
        // 847: mad r13.w, r13.w, l(5.00000000e-01), l(5.00000000e-01)
        let t501 = bitcast<f32>(r13i.w) * 0.5 + 0.5;
        r13i.w = bitcast<i32>(t501);
        // 848: mad r18.xyz, r13.w, r19.xyzx, r13.xyzx
        let t502 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r18i.x = bitcast<i32>(t502.x);
        r18i.y = bitcast<i32>(t502.y);
        r18i.z = bitcast<i32>(t502.z);
        // 849: movc r13.xyz, r16.w, r18.xyzx, r13.xyzx
        let t503 = select(r13i.xyz, r18i.xyz, (r16i.www != vec3<i32>(0i)));
        r13i.x = t503.x;
        r13i.y = t503.y;
        r13i.z = t503.z;
        // 850: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 851: endloop
    }
    // 852: add r13.xyz, -r11.yzwy, r13.xyzx
    let t504 = (-vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t504.x);
    r13i.y = bitcast<i32>(t504.y);
    r13i.z = bitcast<i32>(t504.z);
    // 853: mad r11.xyz, r13.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r11.yzwy
    let t505 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z), bitcast<f32>(r11i.w));
    r11i.x = bitcast<i32>(t505.x);
    r11i.y = bitcast<i32>(t505.y);
    r11i.z = bitcast<i32>(t505.z);
    // 854: log r13.xyz, r11.xyzx
    let t506 = log2(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r13i.x = bitcast<i32>(t506.x);
    r13i.y = bitcast<i32>(t506.y);
    r13i.z = bitcast<i32>(t506.z);
    // 855: mul r13.xyz, r13.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t507 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13i.x = bitcast<i32>(t507.x);
    r13i.y = bitcast<i32>(t507.y);
    r13i.z = bitcast<i32>(t507.z);
    // 856: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t508 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t508.x);
    r13i.y = bitcast<i32>(t508.y);
    r13i.z = bitcast<i32>(t508.z);
    // 857: min r13.xyz, r13.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t509 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r13i.x = bitcast<i32>(t509.x);
    r13i.y = bitcast<i32>(t509.y);
    r13i.z = bitcast<i32>(t509.z);
    // 858: mov_sat r11.xyz, r11.xyzx
    let t510 = saturate(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r11i.x = bitcast<i32>(t510.x);
    r11i.y = bitcast<i32>(t510.y);
    r11i.z = bitcast<i32>(t510.z);
    // 859: add r11.xyz, r13.xyzx, r11.xyzx
    let t511 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t511.x);
    r11i.y = bitcast<i32>(t511.y);
    r11i.z = bitcast<i32>(t511.z);
    // 860: dp3 r10.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t512 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r10i.w = bitcast<i32>(t512);
    // 861: add r11.w, -r8.w, l(1.00000000e+00)
    let t513 = (-bitcast<f32>(r8i.w)) + 1.0;
    r11i.w = bitcast<i32>(t513);
    // 862: mad_sat r11.w, r10.z, r11.w, r10.w
    let t514 = saturate(r10.z * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w));
    r11i.w = bitcast<i32>(t514);
    // 863: add r13.xy, r11.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t515 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + vec2<f32>(-0.7, -0.3);
    r13i.x = bitcast<i32>(t515.x);
    r13i.y = bitcast<i32>(t515.y);
    // 864: mul_sat r13.xy, r13.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t516 = saturate(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r13i.x = bitcast<i32>(t516.x);
    r13i.y = bitcast<i32>(t516.y);
    // 865: mad r13.zw, r13.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t517 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r13i.z = bitcast<i32>(t517.x);
    r13i.w = bitcast<i32>(t517.y);
    // 866: mul r13.xy, r13.xyxx, r13.xyxx
    let t518 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y));
    r13i.x = bitcast<i32>(t518.x);
    r13i.y = bitcast<i32>(t518.y);
    // 867: mul r13.xy, r13.xyxx, r13.zwzz
    let t519 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t519.x);
    r13i.y = bitcast<i32>(t519.y);
    // 868: min r13.xy, r13.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t520 = min(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)), vec2<f32>(1.0, 1.0));
    r13i.x = bitcast<i32>(t520.x);
    r13i.y = bitcast<i32>(t520.y);
    // 869: max r12.w, r8.w, r13.x
    let t521 = max(bitcast<f32>(r8i.w), bitcast<f32>(r13i.x));
    r12i.w = bitcast<i32>(t521);
    // 870: mad r18.xyz, r2.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t522 = r2.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r18i.x = bitcast<i32>(t522.x);
    r18i.y = bitcast<i32>(t522.y);
    r18i.z = bitcast<i32>(t522.z);
    // 871: max r18.xyz, r18.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t523 = max(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r18i.x = bitcast<i32>(t523.x);
    r18i.y = bitcast<i32>(t523.y);
    r18i.z = bitcast<i32>(t523.z);
    // 872: min r18.xyz, r18.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t524 = min(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r18i.x = bitcast<i32>(t524.x);
    r18i.y = bitcast<i32>(t524.y);
    r18i.z = bitcast<i32>(t524.z);
    // 873: add r18.xyz, r1.xyzx, r18.xyzx
    let t525 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t525.x);
    r18i.y = bitcast<i32>(t525.y);
    r18i.z = bitcast<i32>(t525.z);
    // 874: dp3 r13.z, r18.xyzx, r18.xyzx
    let t526 = dot(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r13i.z = bitcast<i32>(t526);
    // 875: max r13.z, r13.z, l(1.17549435e-38)
    let t527 = max(bitcast<f32>(r13i.z), 1.1754944e-38);
    r13i.z = bitcast<i32>(t527);
    // 876: rsq r13.z, r13.z
    let t528 = inverseSqrt(bitcast<f32>(r13i.z));
    r13i.z = bitcast<i32>(t528);
    // 877: mul r18.xyz, r13.z, r18.xyzx
    let t529 = vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.z), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t529.x);
    r18i.y = bitcast<i32>(t529.y);
    r18i.z = bitcast<i32>(t529.z);
    // 878: dp3 r13.z, r12.xyzx, r18.xyzx
    let t530 = dot(r12.xyz, vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r13i.z = bitcast<i32>(t530);
    // 879: add r18.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t531 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r18i.x = bitcast<i32>(t531.x);
    r18i.y = bitcast<i32>(t531.y);
    r18i.z = bitcast<i32>(t531.z);
    r18i.w = bitcast<i32>(t531.w);
    // 880: dp3 r13.w, r18.yzwy, r18.yzwy
    let t532 = dot(vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)), vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)));
    r13i.w = bitcast<i32>(t532);
    // 881: sqrt r13.w, r13.w
    let t533 = sqrt(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t533);
    // 882: div_sat r13.w, r18.x, r13.w
    let t534 = saturate(bitcast<f32>(r18i.x) / bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t534);
    // 883: add r18.xy, r13.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t535 = vec2<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r18i.x = bitcast<i32>(t535.x);
    r18i.y = bitcast<i32>(t535.y);
    // 884: mul r18.xy, r18.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t536 = vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r18i.x = bitcast<i32>(t536.x);
    r18i.y = bitcast<i32>(t536.y);
    // 885: mov_sat r18.x, r18.x
    let t537 = saturate(bitcast<f32>(r18i.x));
    r18i.x = bitcast<i32>(t537);
    // 886: mul r13.w, r18.x, l(5.00000000e-01)
    let t538 = bitcast<f32>(r18i.x) * 0.5;
    r13i.w = bitcast<i32>(t538);
    // 887: max r14.w, r18.y, l(0.00000000e+00)
    let t539 = max(bitcast<f32>(r18i.y), 0.0);
    r14i.w = bitcast<i32>(t539);
    // 888: mad r15.w, -r18.x, l(5.00000000e-01), l(1.00000000e+00)
    let t540 = (-bitcast<f32>(r18i.x)) * 0.5 + 1.0;
    r15i.w = bitcast<i32>(t540);
    // 889: mad r13.w, r14.w, r15.w, r13.w
    let t541 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w) + bitcast<f32>(r13i.w);
    r13i.w = bitcast<i32>(t541);
    // 890: mul r14.w, r13.w, l(7.73993805e-02)
    let t542 = bitcast<f32>(r13i.w) * 0.07739938;
    r14i.w = bitcast<i32>(t542);
    // 891: add r15.w, r13.w, l(5.49999997e-02)
    let t543 = bitcast<f32>(r13i.w) + 0.055;
    r15i.w = bitcast<i32>(t543);
    // 892: mul r15.w, r15.w, l(9.47867334e-01)
    let t544 = bitcast<f32>(r15i.w) * 0.94786733;
    r15i.w = bitcast<i32>(t544);
    // 893: log r15.w, r15.w
    let t545 = log2(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t545);
    // 894: mul r15.w, r15.w, l(2.40000010e+00)
    let t546 = bitcast<f32>(r15i.w) * 2.4;
    r15i.w = bitcast<i32>(t546);
    // 895: exp r15.w, r15.w
    let t547 = exp2(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t547);
    // 896: ge r13.w, l(4.04499993e-02), r13.w
    r13i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r13i.w));
    // 897: movc r13.w, r13.w, r14.w, r15.w
    r13i.w = select(r15i.w, r14i.w, (r13i.w != i32(0i)));
    // 898: mad r14.w, -r13.w, l(-5.00000000e-01), r13.z
    let t548 = (-bitcast<f32>(r13i.w)) * -0.5 + bitcast<f32>(r13i.z);
    r14i.w = bitcast<i32>(t548);
    // 899: mad r15.w, -r13.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t549 = (-bitcast<f32>(r13i.w)) * -0.5 + 1.0;
    r15i.w = bitcast<i32>(t549);
    // 900: div r14.w, r14.w, r15.w
    let t550 = bitcast<f32>(r14i.w) / bitcast<f32>(r15i.w);
    r14i.w = bitcast<i32>(t550);
    // 901: add r15.w, r14.w, l(2.00000003e-01)
    let t551 = bitcast<f32>(r14i.w) + 0.2;
    r15i.w = bitcast<i32>(t551);
    // 902: mul r15.w, r15.w, l(7.69230783e-01)
    let t552 = bitcast<f32>(r15i.w) * 0.7692308;
    r15i.w = bitcast<i32>(t552);
    // 903: mul r14.w, r14.w, l(7.69230783e-01)
    let t553 = bitcast<f32>(r14i.w) * 0.7692308;
    r14i.w = bitcast<i32>(t553);
    // 904: max r18.xyz, r3.yzwy, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t554 = max(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)), vec3<f32>(0.01, 0.01, 0.01));
    r18i.x = bitcast<i32>(t554.x);
    r18i.y = bitcast<i32>(t554.y);
    r18i.z = bitcast<i32>(t554.z);
    // 905: min r18.xyz, r18.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t555 = min(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r18i.x = bitcast<i32>(t555.x);
    r18i.y = bitcast<i32>(t555.y);
    r18i.z = bitcast<i32>(t555.z);
    // 906: dp3 r16.w, r18.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t556 = dot(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.w = bitcast<i32>(t556);
    // 907: ge r18.w, r18.y, r18.z
    r18i.w = select(i32(0i), i32(-1i), bitcast<f32>(r18i.y) >= bitcast<f32>(r18i.z));
    // 908: and r18.w, r18.w, l(1065353216)
    r18i.w = r18i.w & 1065353216i;
    // 909: add r19.xy, -r18.zyzz, r18.yzyy
    let t557 = (-vec2<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y))) + vec2<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r19i.x = bitcast<i32>(t557.x);
    r19i.y = bitcast<i32>(t557.y);
    // 910: mad r19.xy, r18.w, r19.xyxx, r18.zyzz
    let t558 = vec2<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w)) * vec2<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y)) + vec2<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y));
    r19i.x = bitcast<i32>(t558.x);
    r19i.y = bitcast<i32>(t558.y);
    // 911: ge r18.w, r18.x, r19.x
    r18i.w = select(i32(0i), i32(-1i), bitcast<f32>(r18i.x) >= bitcast<f32>(r19i.x));
    // 912: and r18.w, r18.w, l(1065353216)
    r18i.w = r18i.w & 1065353216i;
    // 913: mov r19.z, r18.x
    r19i.z = r18i.x;
    // 914: add r21.xyz, -r19.xyzx, r19.zyxz
    let t559 = (-vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z))) + vec3<f32>(bitcast<f32>(r19i.z), bitcast<f32>(r19i.y), bitcast<f32>(r19i.x));
    r21.x = t559.x;
    r21.y = t559.y;
    r21.z = t559.z;
    // 915: mad r19.xyz, r18.w, r21.xyzx, r19.xyzx
    let t560 = vec3<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w)) * r21.xyz + vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z));
    r19i.x = bitcast<i32>(t560.x);
    r19i.y = bitcast<i32>(t560.y);
    r19i.z = bitcast<i32>(t560.z);
    // 916: min r18.w, r19.y, r19.z
    let t561 = min(bitcast<f32>(r19i.y), bitcast<f32>(r19i.z));
    r18i.w = bitcast<i32>(t561);
    // 917: add r18.w, -r18.w, r19.x
    let t562 = (-bitcast<f32>(r18i.w)) + bitcast<f32>(r19i.x);
    r18i.w = bitcast<i32>(t562);
    // 918: add r19.x, r19.x, l(1.00000001e-10)
    let t563 = bitcast<f32>(r19i.x) + 1.0e-10;
    r19i.x = bitcast<i32>(t563);
    // 919: div r18.w, r18.w, r19.x
    let t564 = bitcast<f32>(r18i.w) / bitcast<f32>(r19i.x);
    r18i.w = bitcast<i32>(t564);
    // 920: mad r16.w, r16.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t565 = bitcast<f32>(r16i.w) * -0.3 + 0.3;
    r16i.w = bitcast<i32>(t565);
    // 921: max r3.x, r3.x, l(0.00000000e+00)
    let t566 = max(bitcast<f32>(r3i.x), 0.0);
    r3i.x = bitcast<i32>(t566);
    // 922: max r16.w, r3.x, r16.w
    let t567 = max(bitcast<f32>(r3i.x), bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t567);
    // 923: mul r18.xyz, r16.w, r18.xyzx
    let t568 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t568.x);
    r18i.y = bitcast<i32>(t568.y);
    r18i.z = bitcast<i32>(t568.z);
    // 924: mad r16.w, r18.w, l(2.50000000e-01), l(1.00000000e+00)
    let t569 = bitcast<f32>(r18i.w) * 0.25 + 1.0;
    r16i.w = bitcast<i32>(t569);
    // 925: mul r18.xyz, r16.w, r18.xyzx
    let t570 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t570.x);
    r18i.y = bitcast<i32>(t570.y);
    r18i.z = bitcast<i32>(t570.z);
    // 926: log r19.xyz, r18.xyzx
    let t571 = log2(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r19i.x = bitcast<i32>(t571.x);
    r19i.y = bitcast<i32>(t571.y);
    r19i.z = bitcast<i32>(t571.z);
    // 927: mul r21.xyz, r19.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t572 = vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r21.x = t572.x;
    r21.y = t572.y;
    r21.z = t572.z;
    // 928: max r21.xyz, r21.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t573 = max(r21.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r21.x = t573.x;
    r21.y = t573.y;
    r21.z = t573.z;
    // 929: min r21.xyz, r21.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t574 = min(r21.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r21.x = t574.x;
    r21.y = t574.y;
    r21.z = t574.z;
    // 930: mov_sat r18.xyzw, r18.xyzw
    let t575 = saturate(vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)));
    r18i.x = bitcast<i32>(t575.x);
    r18i.y = bitcast<i32>(t575.y);
    r18i.z = bitcast<i32>(t575.z);
    r18i.w = bitcast<i32>(t575.w);
    // 931: add r21.xyz, r21.xyzx, r18.xyzx
    let t576 = r21.xyz + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r21.x = t576.x;
    r21.y = t576.y;
    r21.z = t576.z;
    // 932: dp3 r16.w, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t577 = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r16i.w = bitcast<i32>(t577);
    // 933: mad r11.w, r11.w, l(6.99999988e-01), l(3.00000012e-01)
    let t578 = bitcast<f32>(r11i.w) * 0.7 + 0.3;
    r11i.w = bitcast<i32>(t578);
    // 934: mad r16.w, r16.w, l(8.00000012e-01), l(2.00000003e-01)
    let t579 = bitcast<f32>(r16i.w) * 0.8 + 0.2;
    r16i.w = bitcast<i32>(t579);
    // 935: mul r11.w, r11.w, r16.w
    let t580 = bitcast<f32>(r11i.w) * bitcast<f32>(r16i.w);
    r11i.w = bitcast<i32>(t580);
    // 936: min r22.xw, r11.w, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+01)
    let t581 = min(vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)), vec2<f32>(1.0, 10.0));
    r22.x = t581.x;
    r22.w = t581.y;
    // 937: sample_indexable(texture2d) r11.w, r15.w, t11.xzwy, s11
    let t582 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)), 0.0).y;
    r11i.w = bitcast<i32>(t582);
    // 938: mad_sat r11.w, r11.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t583 = saturate(bitcast<f32>(r11i.w) * 1.2 + -0.3);
    r11i.w = bitcast<i32>(t583);
    // 939: sample_indexable(texture2d) r14.w, r14.w, t11.xzwy, s11
    let t584 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)), 0.0).y;
    r14i.w = bitcast<i32>(t584);
    // 940: mov_sat r14.w, r14.w
    let t585 = saturate(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t585);
    // 941: add r15.w, -r22.x, l(1.00000000e+00)
    let t586 = (-r22.x) + 1.0;
    r15i.w = bitcast<i32>(t586);
    // 942: max r15.w, r12.w, r15.w
    let t587 = max(bitcast<f32>(r12i.w), bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t587);
    // 943: add r14.w, -r11.w, r14.w
    let t588 = (-bitcast<f32>(r11i.w)) + bitcast<f32>(r14i.w);
    r14i.w = bitcast<i32>(t588);
    // 944: mad r11.w, r15.w, r14.w, r11.w
    let t589 = bitcast<f32>(r15i.w) * bitcast<f32>(r14i.w) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t589);
    // 945: mul r12.xyz, r12.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t590 = r12.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r12.x = t590.x;
    r12.y = t590.y;
    r12.z = t590.z;
    // 946: dp3 r12.x, r12.xyzx, r1.xyzx
    r12.x = dot(r12.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 947: add r12.yz, r7.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t591 = r7.ww + vec2<f32>(0.5, 1.0);
    r12.y = t591.x;
    r12.z = t591.y;
    // 948: add_sat r12.y, r12.y, r12.y
    r12.y = saturate(r12.y + r12.y);
    // 949: mad_sat r4.w, -r4.w, r9.w, l(1.00000000e+00)
    r4.w = saturate((-r4.w) * r9.w + 1.0);
    // 950: min r5.w, r4.w, r5.w
    let t592 = min(r4.w, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t592);
    // 951: mad r1.w, r23.y, r1.w, l(1.00000000e+00)
    let t593 = r23.y * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t593);
    // 952: mul_sat r1.w, r1.w, l(5.00000000e-01)
    let t594 = saturate(bitcast<f32>(r1i.w) * 0.5);
    r1i.w = bitcast<i32>(t594);
    // 953: add r9.w, -r12.w, l(1.00000000e+00)
    r9.w = (-bitcast<f32>(r12i.w)) + 1.0;
    // 954: max r1.w, r1.w, r9.w
    let t595 = max(bitcast<f32>(r1i.w), r9.w);
    r1i.w = bitcast<i32>(t595);
    // 955: mul r1.w, r11.w, r1.w
    let t596 = bitcast<f32>(r11i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t596);
    // 956: add r9.w, r12.x, l(6.00000024e-01)
    r9.w = r12.x + 0.6;
    // 957: mad_sat r9.w, r9.w, l(-4.16666651e+00), l(5.00000000e+00)
    r9.w = saturate(r9.w * -4.1666665 + 5.0);
    // 958: mul r1.w, r1.w, r9.w
    let t597 = bitcast<f32>(r1i.w) * r9.w;
    r1i.w = bitcast<i32>(t597);
    // 959: mul r1.w, r12.y, r1.w
    let t598 = r12.y * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t598);
    // 960: mul r5.w, r5.w, r1.w
    let t599 = bitcast<f32>(r5i.w) * bitcast<f32>(r1i.w);
    r5i.w = bitcast<i32>(t599);
    // 961: mul r0.w, r0.w, r5.w
    let t600 = bitcast<f32>(r0i.w) * bitcast<f32>(r5i.w);
    r0i.w = bitcast<i32>(t600);
    // 962: mul r0.w, r1.w, r0.w
    let t601 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t601);
    // 963: mad r23.xyzw, r22.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r23 = r22.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 964: add r1.w, r22.w, l(-1.00000000e+00)
    let t602 = r22.w + -1.0;
    r1i.w = bitcast<i32>(t602);
    // 965: mul r1.w, r1.w, l(1.11111112e-01)
    let t603 = bitcast<f32>(r1i.w) * 0.11111111;
    r1i.w = bitcast<i32>(t603);
    // 966: max r1.w, r1.w, l(0.00000000e+00)
    let t604 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t604);
    // 967: add r24.xyz, -r23.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t605 = (-r23.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r24.x = t605.x;
    r24.y = t605.y;
    r24.z = t605.z;
    // 968: mad r23.xyz, r1.w, r24.xyzx, r23.xyzx
    let t606 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r24.xyz + r23.xyz;
    r23.x = t606.x;
    r23.y = t606.y;
    r23.z = t606.z;
    // 969: add r23.xyz, r22.y, r23.xyzx
    let t607 = r22.yyy + r23.xyz;
    r23.x = t607.x;
    r23.y = t607.y;
    r23.z = t607.z;
    // 970: mad r8.xyz, v11.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r8.xyzx
    let t608 = v11.xyz * vec3<f32>(0.25, 0.25, 0.25) + r8.xyz;
    r8.x = t608.x;
    r8.y = t608.y;
    r8.z = t608.z;
    // 971: dp3 r1.w, r8.xyzx, r8.xyzx
    let t609 = dot(r8.xyz, r8.xyz);
    r1i.w = bitcast<i32>(t609);
    // 972: max r1.w, r1.w, l(1.17549435e-38)
    let t610 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t610);
    // 973: rsq r1.w, r1.w
    let t611 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t611);
    // 974: mul r8.xyz, r1.w, r8.xyzx
    let t612 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r8.xyz;
    r8.x = t612.x;
    r8.y = t612.y;
    r8.z = t612.z;
    // 975: dp3 r1.w, r2.xyzx, r8.xyzx
    let t613 = dot(r2.xyz, r8.xyz);
    r1i.w = bitcast<i32>(t613);
    // 976: add r1.w, r1.w, l(3.00000000e+00)
    let t614 = bitcast<f32>(r1i.w) + 3.0;
    r1i.w = bitcast<i32>(t614);
    // 977: mul_sat r1.w, r1.w, l(2.50000000e-01)
    let t615 = saturate(bitcast<f32>(r1i.w) * 0.25);
    r1i.w = bitcast<i32>(t615);
    // 978: mad r8.xyz, r21.xyzx, r1.w, -r23.xyzx
    let t616 = r21.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-r23.xyz);
    r8.x = t616.x;
    r8.y = t616.y;
    r8.z = t616.z;
    // 979: mad r8.xyz, r22.x, r8.xyzx, r23.xyzx
    let t617 = r22.xxx * r8.xyz + r23.xyz;
    r8.x = t617.x;
    r8.y = t617.y;
    r8.z = t617.z;
    // 980: mad r1.w, r7.w, l(8.00000012e-01), r4.y
    let t618 = r7.w * 0.8 + r4.y;
    r1i.w = bitcast<i32>(t618);
    // 981: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    let t619 = saturate(bitcast<f32>(r1i.w) * 0.5 + 0.3);
    r1i.w = bitcast<i32>(t619);
    // 982: mul r1.w, r1.w, l(4.00000000e+00)
    let t620 = bitcast<f32>(r1i.w) * 4.0;
    r1i.w = bitcast<i32>(t620);
    // 983: min r1.w, r1.w, l(1.00000000e+00)
    let t621 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t621);
    // 984: mul_sat r5.w, r9.z, cb4[26].x
    let t622 = saturate(r9.z * m.color3.x);
    r5i.w = bitcast<i32>(t622);
    // 985: mul r8.w, r8.w, cb4[16].x
    let t623 = bitcast<f32>(r8i.w) * m.ext[16].x;
    r8i.w = bitcast<i32>(t623);
    // 986: sample_indexable(texture2d) r1.w, r1.w, t11.xywz, s11
    let t624 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), 0.0).z;
    r1i.w = bitcast<i32>(t624);
    // 987: mul r1.w, r1.w, cb4[16].y
    let t625 = bitcast<f32>(r1i.w) * m.ext[16].y;
    r1i.w = bitcast<i32>(t625);
    // 988: max r1.w, r1.w, r8.w
    let t626 = max(bitcast<f32>(r1i.w), bitcast<f32>(r8i.w));
    r1i.w = bitcast<i32>(t626);
    // 989: max r8.w, r10.x, r9.z
    let t627 = max(r10.x, r9.z);
    r8i.w = bitcast<i32>(t627);
    // 990: mul_sat r8.w, r8.w, cb4[16].w
    let t628 = saturate(bitcast<f32>(r8i.w) * m.ext[16].w);
    r8i.w = bitcast<i32>(t628);
    // 991: max r1.w, r1.w, r8.w
    let t629 = max(bitcast<f32>(r1i.w), bitcast<f32>(r8i.w));
    r1i.w = bitcast<i32>(t629);
    // 992: max r1.w, r5.w, r1.w
    let t630 = max(bitcast<f32>(r5i.w), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t630);
    // 993: add r8.w, r1.w, r13.x
    let t631 = bitcast<f32>(r1i.w) + bitcast<f32>(r13i.x);
    r8i.w = bitcast<i32>(t631);
    // 994: min r8.w, r8.w, l(1.00000000e+00)
    let t632 = min(bitcast<f32>(r8i.w), 1.0);
    r8i.w = bitcast<i32>(t632);
    // 995: max r2.w, r2.w, r5.y
    let t633 = max(bitcast<f32>(r2i.w), bitcast<f32>(r5i.y));
    r2i.w = bitcast<i32>(t633);
    // 996: dp3 r5.y, r20.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t634 = dot(vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w), vec3<f32>(0.299, 0.587, 0.114));
    r5i.y = bitcast<i32>(t634);
    // 997: add r9.w, -r8.w, l(1.00000000e+00)
    r9.w = (-bitcast<f32>(r8i.w)) + 1.0;
    // 998: min r10.x, r2.w, r9.w
    r10.x = min(bitcast<f32>(r2i.w), r9.w);
    // 999: add r5.y, r5.y, l(-2.50000000e-01)
    let t635 = bitcast<f32>(r5i.y) + -0.25;
    r5i.y = bitcast<i32>(t635);
    // 1000: add_sat r5.y, r5.y, r5.y
    let t636 = saturate(bitcast<f32>(r5i.y) + bitcast<f32>(r5i.y));
    r5i.y = bitcast<i32>(t636);
    // 1001: mul r5.y, r5.y, r10.x
    let t637 = bitcast<f32>(r5i.y) * r10.x;
    r5i.y = bitcast<i32>(t637);
    // 1002: mul r5.y, r10.z, r5.y
    let t638 = r10.z * bitcast<f32>(r5i.y);
    r5i.y = bitcast<i32>(t638);
    // 1003: mad r5.y, r5.y, l(5.00000000e-01), l(1.00000000e+00)
    let t639 = bitcast<f32>(r5i.y) * 0.5 + 1.0;
    r5i.y = bitcast<i32>(t639);
    // 1004: mul_sat r24.xyz, r5.y, r8.xyzx
    let t640 = saturate(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * r8.xyz);
    r24.x = t640.x;
    r24.y = t640.y;
    r24.z = t640.z;
    // 1005: mad r25.xyz, r24.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t641 = r24.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r25.x = t641.x;
    r25.y = t641.y;
    r25.z = t641.z;
    // 1006: dp3 r5.y, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t642 = dot(r25.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r5i.y = bitcast<i32>(t642);
    // 1007: add r26.xyz, -r25.xyzx, r5.y
    let t643 = (-r25.xyz) + vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y));
    r26.x = t643.x;
    r26.y = t643.y;
    r26.z = t643.z;
    // 1008: mad r25.xyz, r26.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r25.xyzx
    let t644 = r26.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r25.xyz;
    r25.x = t644.x;
    r25.y = t644.y;
    r25.z = t644.z;
    // 1009: mad r26.xyz, r24.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t645 = r24.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r26.x = t645.x;
    r26.y = t645.y;
    r26.z = t645.z;
    // 1010: dp3 r5.y, r26.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t646 = dot(r26.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r5i.y = bitcast<i32>(t646);
    // 1011: add r27.xyz, -r26.xyzx, r5.y
    let t647 = (-r26.xyz) + vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y));
    r27.x = t647.x;
    r27.y = t647.y;
    r27.z = t647.z;
    // 1012: mad r26.xyz, r27.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r26.xyzx
    let t648 = r27.xyz * vec3<f32>(0.3, 0.3, 0.3) + r26.xyz;
    r26.x = t648.x;
    r26.y = t648.y;
    r26.z = t648.z;
    // 1013: add r26.xyz, -r25.xyzx, r26.xyzx
    let t649 = (-r25.xyz) + r26.xyz;
    r26.x = t649.x;
    r26.y = t649.y;
    r26.z = t649.z;
    // 1014: mad r12.xyw, r12.w, r26.xyxz, r25.xyxz
    let t650 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * r26.xyz + r25.xyz;
    r12.x = t650.x;
    r12.y = t650.y;
    r12i.w = bitcast<i32>(t650.z);
    // 1015: mad r25.xyz, r9.z, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t651 = r9.zzz * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r25.x = t651.x;
    r25.y = t651.y;
    r25.z = t651.z;
    // 1016: mov_sat r25.x, r25.x
    r25.x = saturate(r25.x);
    // 1017: mad r5.y, r25.x, l(2.50000000e-01), l(7.50000000e-01)
    let t652 = r25.x * 0.25 + 0.75;
    r5i.y = bitcast<i32>(t652);
    // 1018: mul r26.xyz, r5.y, r11.xyzx
    let t653 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r26.x = t653.x;
    r26.y = t653.y;
    r26.z = t653.z;
    // 1019: mul_sat r10.x, cb4[28].x, l(8.99999976e-01)
    r10.x = saturate(m.over1.x * 0.9);
    // 1020: add r11.w, r10.x, l(5.00000000e-01)
    let t654 = r10.x + 0.5;
    r11i.w = bitcast<i32>(t654);
    // 1021: min r11.w, r11.w, l(1.00000000e+00)
    let t655 = min(bitcast<f32>(r11i.w), 1.0);
    r11i.w = bitcast<i32>(t655);
    // 1022: add r14.w, r3.x, l(-1.00000000e+00)
    let t656 = bitcast<f32>(r3i.x) + -1.0;
    r14i.w = bitcast<i32>(t656);
    // 1023: add_sat r15.w, -r14.w, l(1.00000000e+00)
    let t657 = saturate((-bitcast<f32>(r14i.w)) + 1.0);
    r15i.w = bitcast<i32>(t657);
    // 1024: and r16.w, v12.x, l(1065353216)
    r16i.w = select(0i, -1i, front) & 1065353216i;
    // 1025: mul r0.w, r0.w, r16.w
    let t658 = bitcast<f32>(r0i.w) * bitcast<f32>(r16i.w);
    r0i.w = bitcast<i32>(t658);
    // 1026: mad r11.xyz, r11.xyzx, r5.y, r12.xywx
    let t659 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) + vec3<f32>(r12.x, r12.y, bitcast<f32>(r12i.w));
    r11i.x = bitcast<i32>(t659.x);
    r11i.y = bitcast<i32>(t659.y);
    r11i.z = bitcast<i32>(t659.z);
    // 1027: mul r11.xyz, r0.w, r11.xyzx
    let t660 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t660.x);
    r11i.y = bitcast<i32>(t660.y);
    r11i.z = bitcast<i32>(t660.z);
    // 1028: mul r11.xyz, r11.w, r11.xyzx
    let t661 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t661.x);
    r11i.y = bitcast<i32>(t661.y);
    r11i.z = bitcast<i32>(t661.z);
    // 1029: add r12.xyw, -cb0[20].xyxz, cb2[3].xyxz
    let t662 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r12.x = t662.x;
    r12.y = t662.y;
    r12i.w = bitcast<i32>(t662.z);
    // 1030: dp3 r0.w, r12.xywx, r12.xywx
    let t663 = dot(vec3<f32>(r12.x, r12.y, bitcast<f32>(r12i.w)), vec3<f32>(r12.x, r12.y, bitcast<f32>(r12i.w)));
    r0i.w = bitcast<i32>(t663);
    // 1031: sqrt r0.w, r0.w
    let t664 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t664);
    // 1032: mad r0.w, r0.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t665 = bitcast<f32>(r0i.w) * -0.06666667 + 1.0;
    r0i.w = bitcast<i32>(t665);
    // 1033: max r0.w, r0.w, l(0.00000000e+00)
    let t666 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t666);
    // 1034: mul r11.xyz, r0.w, r11.xyzx
    let t667 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t667.x);
    r11i.y = bitcast<i32>(t667.y);
    r11i.z = bitcast<i32>(t667.z);
    // 1035: max r0.w, r13.y, r15.w
    let t668 = max(bitcast<f32>(r13i.y), bitcast<f32>(r15i.w));
    r0i.w = bitcast<i32>(t668);
    // 1036: mul r11.xyz, r0.w, r11.xyzx
    let t669 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t669.x);
    r11i.y = bitcast<i32>(t669.y);
    r11i.z = bitcast<i32>(t669.z);
    // 1037: mul_sat r11.xyz, r11.xyzx, cb0[7].xyzx
    let t670 = saturate(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * ac_light_color().xyz);
    r11i.x = bitcast<i32>(t670.x);
    r11i.y = bitcast<i32>(t670.y);
    r11i.z = bitcast<i32>(t670.z);
    // 1038: mul r5.y, r10.x, l(8.00000012e-01)
    let t671 = r10.x * 0.8;
    r5i.y = bitcast<i32>(t671);
    // 1039: mad r12.xy, r10.x, l(6.70000017e-01, -6.00000024e-01, 0.00000000e+00, 0.00000000e+00), l(3.30000013e-01, 3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t672 = r10.xx * vec2<f32>(0.67, -0.6) + vec2<f32>(0.33, 0.3);
    r12.x = t672.x;
    r12.y = t672.y;
    // 1040: dp3 r11.w, r14.xyzx, r1.xyzx
    let t673 = dot(r14.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r11i.w = bitcast<i32>(t673);
    // 1041: add r11.w, -r11.w, l(1.00000000e+00)
    let t674 = (-bitcast<f32>(r11i.w)) + 1.0;
    r11i.w = bitcast<i32>(t674);
    // 1042: max r11.w, r11.w, l(9.99999975e-05)
    let t675 = max(bitcast<f32>(r11i.w), 0.0001);
    r11i.w = bitcast<i32>(t675);
    // 1043: mul r12.w, r11.w, r11.w
    let t676 = bitcast<f32>(r11i.w) * bitcast<f32>(r11i.w);
    r12i.w = bitcast<i32>(t676);
    // 1044: mul r11.w, r11.w, r12.w
    let t677 = bitcast<f32>(r11i.w) * bitcast<f32>(r12i.w);
    r11i.w = bitcast<i32>(t677);
    // 1045: mul r11.w, r11.w, l(2.50000000e-01)
    let t678 = bitcast<f32>(r11i.w) * 0.25;
    r11i.w = bitcast<i32>(t678);
    // 1046: min r9.x, r11.w, l(1.00000000e+00)
    r9.x = min(bitcast<f32>(r11i.w), 1.0);
    // 1047: movc r11.w, v12.x, l(1.00000000e+00), l(2.50000000e-01)
    r11i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 1048: mul r9.xy, r9.xyxx, r11.w
    let t679 = r9.xy * vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
    r9.x = t679.x;
    r9.y = t679.y;
    // 1049: mul r14.xy, r9.xyxx, r12.x
    let t680 = r9.xy * r12.xx;
    r14.x = t680.x;
    r14.y = t680.y;
    // 1050: dp3 r11.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t681 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t681);
    // 1051: add r27.xyz, -r16.xyzx, r11.w
    let t682 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
    r27.x = t682.x;
    r27.y = t682.y;
    r27.z = t682.z;
    // 1052: mad r27.xyz, r27.xyzx, l(-5.00000000e+00, -5.00000000e+00, -5.00000000e+00, 0.00000000e+00), r16.xyzx
    let t683 = r27.xyz * vec3<f32>(-5.0, -5.0, -5.0) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r27.x = t683.x;
    r27.y = t683.y;
    r27.z = t683.z;
    // 1053: mad r11.w, r11.w, l(-7.50000000e-01), l(7.50000000e-01)
    let t684 = bitcast<f32>(r11i.w) * -0.75 + 0.75;
    r11i.w = bitcast<i32>(t684);
    // 1054: add_sat r27.xyz, r11.w, r27.xyzx
    let t685 = saturate(vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + r27.xyz);
    r27.x = t685.x;
    r27.y = t685.y;
    r27.z = t685.z;
    // 1055: mad r22.yw, r22.x, l(0.00000000e+00, 2.00000003e-01, 0.00000000e+00, -8.99999976e-01), l(0.00000000e+00, 4.00000006e-01, 0.00000000e+00, 1.00000000e+00)
    let t686 = r22.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.y = t686.x;
    r22.w = t686.y;
    // 1056: add r7.w, r7.w, r23.w
    r7.w = r7.w + r23.w;
    // 1057: add r11.w, -r22.y, l(1.00000000e+00)
    let t687 = (-r22.y) + 1.0;
    r11i.w = bitcast<i32>(t687);
    // 1058: mul r7.w, r7.w, r11.w
    r7.w = r7.w * bitcast<f32>(r11i.w);
    // 1059: add r11.w, r23.w, r23.w
    let t688 = r23.w + r23.w;
    r11i.w = bitcast<i32>(t688);
    // 1060: div r7.w, r7.w, r11.w
    r7.w = r7.w / bitcast<f32>(r11i.w);
    // 1061: add_sat r7.w, r7.w, r22.y
    r7.w = saturate(r7.w + r22.y);
    // 1062: min r7.w, r22.x, r7.w
    r7.w = min(r22.x, r7.w);
    // 1063: add r27.xyz, -r23.xyzx, r27.xyzx
    let t689 = (-r23.xyz) + r27.xyz;
    r27.x = t689.x;
    r27.y = t689.y;
    r27.z = t689.z;
    // 1064: mad r27.xyz, r7.w, r27.xyzx, r23.xyzx
    let t690 = r7.www * r27.xyz + r23.xyz;
    r27.x = t690.x;
    r27.y = t690.y;
    r27.z = t690.z;
    // 1065: dp2 r7.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r3.ywyy
    r7.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)));
    // 1066: dp3 r11.w, r27.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t691 = dot(r27.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r11i.w = bitcast<i32>(t691);
    // 1067: mad r12.y, r9.z, l(-5.00000000e-01), r12.y
    r12.y = r9.z * -0.5 + r12.y;
    // 1068: add r7.w, r7.w, r12.y
    r7.w = r7.w + r12.y;
    // 1069: add r28.xyz, -r27.xyzx, r11.w
    let t692 = (-r27.xyz) + vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w));
    r28.x = t692.x;
    r28.y = t692.y;
    r28.z = t692.z;
    // 1070: mad r27.xyz, r7.w, r28.xyzx, r27.xyzx
    let t693 = r7.www * r28.xyz + r27.xyz;
    r27.x = t693.x;
    r27.y = t693.y;
    r27.z = t693.z;
    // 1071: mad r7.xyz, r7.xyzx, r0.z, -r4.xyzx
    let t694 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + (-r4.xyz);
    r7.x = t694.x;
    r7i.y = bitcast<i32>(t694.y);
    r7i.z = bitcast<i32>(t694.z);
    // 1072: mad r7.xyz, r5.z, r7.xyzx, r4.xyzx
    let t695 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + r4.xyz;
    r7.x = t695.x;
    r7i.y = bitcast<i32>(t695.y);
    r7i.z = bitcast<i32>(t695.z);
    // 1073: mov r7.w, l(1.00000000e+00)
    r7.w = 1.0;
    // 1074: dp4 r28.x, cb2[25].xyzw, r7.xyzw
    r28.x = dot(ac_sh(0).xyzw, vec4<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w));
    // 1075: dp4 r28.y, cb2[26].xyzw, r7.xyzw
    r28.y = dot(ac_sh(1).xyzw, vec4<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w));
    // 1076: dp4 r28.z, cb2[27].xyzw, r7.xyzw
    r28.z = dot(ac_sh(2).xyzw, vec4<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), r7.w));
    // 1077: mul r29.xyzw, r7.yzzx, r7.xyzz
    r29 = vec4<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.z), r7.x) * vec4<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z), bitcast<f32>(r7i.z));
    // 1078: dp4 r30.x, cb2[28].xyzw, r29.xyzw
    r30.x = dot(ac_sh(3).xyzw, r29.xyzw);
    // 1079: dp4 r30.y, cb2[29].xyzw, r29.xyzw
    r30.y = dot(ac_sh(4).xyzw, r29.xyzw);
    // 1080: dp4 r30.z, cb2[30].xyzw, r29.xyzw
    r30.z = dot(ac_sh(5).xyzw, r29.xyzw);
    // 1081: mul r0.z, r7.y, r7.y
    let t696 = bitcast<f32>(r7i.y) * bitcast<f32>(r7i.y);
    r0i.z = bitcast<i32>(t696);
    // 1082: mad r0.z, r7.x, r7.x, -r0.z
    let t697 = r7.x * r7.x + (-bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t697);
    // 1083: mad r7.xyz, cb2[31].xyzx, r0.z, r30.xyzx
    let t698 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r30.xyz;
    r7.x = t698.x;
    r7i.y = bitcast<i32>(t698.y);
    r7i.z = bitcast<i32>(t698.z);
    // 1084: add r7.xyz, r7.xyzx, r28.xyzx
    let t699 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + r28.xyz;
    r7.x = t699.x;
    r7i.y = bitcast<i32>(t699.y);
    r7i.z = bitcast<i32>(t699.z);
    // 1085: max r7.xyz, r7.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t700 = max(vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r7.x = t700.x;
    r7i.y = bitcast<i32>(t700.y);
    r7i.z = bitcast<i32>(t700.z);
    // 1086: mul r28.xyz, r7.xyzx, l(1.29999995e+00, 9.49999988e-01, 7.50000000e-01, 0.00000000e+00)
    let t701 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(1.3, 0.95, 0.75);
    r28.x = t701.x;
    r28.y = t701.y;
    r28.z = t701.z;
    // 1087: dp3 r0.z, r28.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t702 = dot(r28.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t702);
    // 1088: mad r7.xyz, -r7.xyzx, l(1.29999995e+00, 9.49999988e-01, 7.50000000e-01, 0.00000000e+00), r0.z
    let t703 = (-vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) * vec3<f32>(1.3, 0.95, 0.75) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r7.x = t703.x;
    r7i.y = bitcast<i32>(t703.y);
    r7i.z = bitcast<i32>(t703.z);
    // 1089: mad_sat r7.xyz, r7.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r28.xyzx
    let t704 = saturate(vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(-0.25, -0.25, -0.25) + r28.xyz);
    r7.x = t704.x;
    r7i.y = bitcast<i32>(t704.y);
    r7i.z = bitcast<i32>(t704.z);
    // 1090: mad r0.z, -r9.z, cb4[16].z, l(1.00000000e+00)
    let t705 = (-r9.z) * m.ext[16].z + 1.0;
    r0i.z = bitcast<i32>(t705);
    // 1091: max r0.z, r0.z, l(7.50000000e-01)
    let t706 = max(bitcast<f32>(r0i.z), 0.75);
    r0i.z = bitcast<i32>(t706);
    // 1092: min r0.z, r0.z, l(1.00000000e+00)
    let t707 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t707);
    // 1093: max r19.xyz, r19.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t708 = max(vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r19i.x = bitcast<i32>(t708.x);
    r19i.y = bitcast<i32>(t708.y);
    r19i.z = bitcast<i32>(t708.z);
    // 1094: min r19.xyz, r19.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t709 = min(vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r19i.x = bitcast<i32>(t709.x);
    r19i.y = bitcast<i32>(t709.y);
    r19i.z = bitcast<i32>(t709.z);
    // 1095: add r18.xyz, r18.xyzx, r19.xyzx
    let t710 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z));
    r18i.x = bitcast<i32>(t710.x);
    r18i.y = bitcast<i32>(t710.y);
    r18i.z = bitcast<i32>(t710.z);
    // 1096: max r5.z, r18.y, r18.x
    let t711 = max(bitcast<f32>(r18i.y), bitcast<f32>(r18i.x));
    r5i.z = bitcast<i32>(t711);
    // 1097: max r5.z, r18.z, r5.z
    let t712 = max(bitcast<f32>(r18i.z), bitcast<f32>(r5i.z));
    r5i.z = bitcast<i32>(t712);
    // 1098: min r5.z, r5.z, l(2.09999990e+00)
    let t713 = min(bitcast<f32>(r5i.z), 2.1);
    r5i.z = bitcast<i32>(t713);
    // 1099: add r5.z, r5.z, l(-1.00000000e+00)
    let t714 = bitcast<f32>(r5i.z) + -1.0;
    r5i.z = bitcast<i32>(t714);
    // 1100: mad r5.z, r5.z, l(4.54545438e-01), l(5.00000000e-01)
    let t715 = bitcast<f32>(r5i.z) * 0.45454544 + 0.5;
    r5i.z = bitcast<i32>(t715);
    // 1101: max r5.z, r5.z, l(5.00000000e-01)
    let t716 = max(bitcast<f32>(r5i.z), 0.5);
    r5i.z = bitcast<i32>(t716);
    // 1102: mad r7.xyz, r7.xyzx, r0.z, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t717 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r7.x = t717.x;
    r7i.y = bitcast<i32>(t717.y);
    r7i.z = bitcast<i32>(t717.z);
    // 1103: mad r7.xyz, r5.z, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t718 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t718.x;
    r7i.y = bitcast<i32>(t718.y);
    r7i.z = bitcast<i32>(t718.z);
    // 1104: add r0.z, -r25.y, r25.z
    let t719 = (-r25.y) + r25.z;
    r0i.z = bitcast<i32>(t719);
    // 1105: mad r18.xyz, r7.xyzx, r0.z, r25.y
    let t720 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r25.yyy;
    r18i.x = bitcast<i32>(t720.x);
    r18i.y = bitcast<i32>(t720.y);
    r18i.z = bitcast<i32>(t720.z);
    // 1106: mul r19.xyz, r3.x, r3.yzwy
    let t721 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r19i.x = bitcast<i32>(t721.x);
    r19i.y = bitcast<i32>(t721.y);
    r19i.z = bitcast<i32>(t721.z);
    // 1107: max r0.z, r19.y, r19.x
    let t722 = max(bitcast<f32>(r19i.y), bitcast<f32>(r19i.x));
    r0i.z = bitcast<i32>(t722);
    // 1108: max r0.z, r19.z, r0.z
    let t723 = max(bitcast<f32>(r19i.z), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t723);
    // 1109: mul r0.z, r0.z, r3.x
    let t724 = bitcast<f32>(r0i.z) * bitcast<f32>(r3i.x);
    r0i.z = bitcast<i32>(t724);
    // 1110: max r0.z, r0.z, l(0.00000000e+00)
    let t725 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t725);
    // 1111: min r0.z, r0.z, l(2.00000000e+00)
    let t726 = min(bitcast<f32>(r0i.z), 2.0);
    r0i.z = bitcast<i32>(t726);
    // 1112: mad r19.xyz, r27.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t727 = r27.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r19i.x = bitcast<i32>(t727.x);
    r19i.y = bitcast<i32>(t727.y);
    r19i.z = bitcast<i32>(t727.z);
    // 1113: add r0.z, r0.z, l(-1.00000000e+00)
    let t728 = bitcast<f32>(r0i.z) + -1.0;
    r0i.z = bitcast<i32>(t728);
    // 1114: mad r0.z, r0.z, l(2.50000000e-01), l(5.00000000e-01)
    let t729 = bitcast<f32>(r0i.z) * 0.25 + 0.5;
    r0i.z = bitcast<i32>(t729);
    // 1115: add r25.xyz, r18.xyzx, -r19.xyzx
    let t730 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + (-vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)));
    r25.x = t730.x;
    r25.y = t730.y;
    r25.z = t730.z;
    // 1116: mad r19.xyz, r0.z, r25.xyzx, r19.xyzx
    let t731 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r25.xyz + vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z));
    r19i.x = bitcast<i32>(t731.x);
    r19i.y = bitcast<i32>(t731.y);
    r19i.z = bitcast<i32>(t731.z);
    // 1117: mad r9.xy, -r12.x, r9.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t732 = (-r12.xx) * r9.xy + vec2<f32>(1.0, 1.0);
    r9.x = t732.x;
    r9.y = t732.y;
    // 1118: mad r12.xy, r9.z, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t733 = r9.zz * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r12.x = t733.x;
    r12.y = t733.y;
    // 1119: add r0.z, -r12.x, l(1.00000000e+00)
    let t734 = (-r12.x) + 1.0;
    r0i.z = bitcast<i32>(t734);
    // 1120: mad r7.xyz, r7.xyzx, r0.z, r12.x
    let t735 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r12.xxx;
    r7.x = t735.x;
    r7i.y = bitcast<i32>(t735.y);
    r7i.z = bitcast<i32>(t735.z);
    // 1121: dp3 r0.z, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t736 = dot(vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t736);
    // 1122: add r25.xyz, -r7.xyzx, r0.z
    let t737 = (-vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r25.x = t737.x;
    r25.y = t737.y;
    r25.z = t737.z;
    // 1123: mad_sat r7.xyz, r12.y, r25.xyzx, r7.xyzx
    let t738 = saturate(r12.yyy * r25.xyz + vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r7.x = t738.x;
    r7i.y = bitcast<i32>(t738.y);
    r7i.z = bitcast<i32>(t738.z);
    // 1124: mul r0.z, r22.x, r8.w
    let t739 = r22.x * bitcast<f32>(r8i.w);
    r0i.z = bitcast<i32>(t739);
    // 1125: mul r0.z, r10.x, r0.z
    let t740 = r10.x * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t740);
    // 1126: mul r5.z, r0.z, l(7.50000000e-01)
    let t741 = bitcast<f32>(r0i.z) * 0.75;
    r5i.z = bitcast<i32>(t741);
    // 1127: mad r0.z, -r0.z, l(7.50000000e-01), l(1.00000000e+00)
    let t742 = (-bitcast<f32>(r0i.z)) * 0.75 + 1.0;
    r0i.z = bitcast<i32>(t742);
    // 1128: add r7.w, r10.w, r9.w
    r7.w = bitcast<f32>(r10i.w) + r9.w;
    // 1129: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 1130: add r7.w, r7.w, l(-1.00000000e+00)
    r7.w = r7.w + -1.0;
    // 1131: mad r5.y, r5.y, r7.w, l(1.00000000e+00)
    let t743 = bitcast<f32>(r5i.y) * r7.w + 1.0;
    r5i.y = bitcast<i32>(t743);
    // 1132: mad r5.w, r5.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t744 = bitcast<f32>(r5i.w) * -0.7 + 1.0;
    r5i.w = bitcast<i32>(t744);
    // 1133: min r5.y, r5.w, r5.y
    let t745 = min(bitcast<f32>(r5i.w), bitcast<f32>(r5i.y));
    r5i.y = bitcast<i32>(t745);
    // 1134: mul r5.y, r22.x, r5.y
    let t746 = r22.x * bitcast<f32>(r5i.y);
    r5i.y = bitcast<i32>(t746);
    // 1135: add r12.xyw, -r19.xyxz, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t747 = (-vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t747.x;
    r12.y = t747.y;
    r12i.w = bitcast<i32>(t747.z);
    // 1136: mad r12.xyw, r5.y, r12.xyxw, r19.xyxz
    let t748 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * vec3<f32>(r12.x, r12.y, bitcast<f32>(r12i.w)) + vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z));
    r12.x = t748.x;
    r12.y = t748.y;
    r12i.w = bitcast<i32>(t748.z);
    // 1137: mov_sat r18.xyz, r18.xyzx
    let t749 = saturate(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r18i.x = bitcast<i32>(t749.x);
    r18i.y = bitcast<i32>(t749.y);
    r18i.z = bitcast<i32>(t749.z);
    // 1138: mov_sat r25.xyz, r8.xyzx
    let t750 = saturate(r8.xyz);
    r25.x = t750.x;
    r25.y = t750.y;
    r25.z = t750.z;
    // 1139: add r8.xyz, r8.xyzx, -r25.xyzx
    let t751 = r8.xyz + (-r25.xyz);
    r8.x = t751.x;
    r8.y = t751.y;
    r8.z = t751.z;
    // 1140: mad r8.xyz, r13.y, r8.xyzx, r25.xyzx
    let t752 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) * r8.xyz + r25.xyz;
    r8.x = t752.x;
    r8.y = t752.y;
    r8.z = t752.z;
    // 1141: max r5.y, r21.y, r21.x
    let t753 = max(r21.y, r21.x);
    r5i.y = bitcast<i32>(t753);
    // 1142: max r5.y, r21.z, r5.y
    let t754 = max(r21.z, bitcast<f32>(r5i.y));
    r5i.y = bitcast<i32>(t754);
    // 1143: min r5.yw, r5.y, l(0.00000000e+00, 1.00000000e+01, 0.00000000e+00, 7.00000000e+00)
    let t755 = min(vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)), vec2<f32>(10.0, 7.0));
    r5i.y = bitcast<i32>(t755.x);
    r5i.w = bitcast<i32>(t755.y);
    // 1144: mad r8.xyz, r18.xyzx, r22.w, r8.xyzx
    let t756 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * r22.www + r8.xyz;
    r8.x = t756.x;
    r8.y = t756.y;
    r8.z = t756.z;
    // 1145: dp3 r7.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r8.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 1146: add r5.y, r5.y, l(-1.00000000e+00)
    let t757 = bitcast<f32>(r5i.y) + -1.0;
    r5i.y = bitcast<i32>(t757);
    // 1147: add r21.xyz, -r8.xyzx, r7.w
    let t758 = (-r8.xyz) + r7.www;
    r21.x = t758.x;
    r21.y = t758.y;
    r21.z = t758.z;
    // 1148: mad r21.xyz, -r5.y, r21.xyzx, r8.xyzx
    let t759 = (-vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y))) * r21.xyz + r8.xyz;
    r21.x = t759.x;
    r21.y = t759.y;
    r21.z = t759.z;
    // 1149: add r25.xyz, -r24.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t760 = (-r24.xyz) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r25.x = t760.x;
    r25.y = t760.y;
    r25.z = t760.z;
    // 1150: mad_sat r25.xyz, r5.x, r25.xyzx, r24.xyzx
    let t761 = saturate(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * r25.xyz + r24.xyz);
    r25.x = t761.x;
    r25.y = t761.y;
    r25.z = t761.z;
    // 1151: min r3.x, r3.x, l(1.00000000e+00)
    let t762 = min(bitcast<f32>(r3i.x), 1.0);
    r3i.x = bitcast<i32>(t762);
    // 1152: dp3 r5.x, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t763 = dot(r25.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r5i.x = bitcast<i32>(t763);
    // 1153: add r27.xyz, -r25.xyzx, r5.x
    let t764 = (-r25.xyz) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x));
    r27.x = t764.x;
    r27.y = t764.y;
    r27.z = t764.z;
    // 1154: mad r25.xyz, r3.x, r27.xyzx, r25.xyzx
    let t765 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * r27.xyz + r25.xyz;
    r25.x = t765.x;
    r25.y = t765.y;
    r25.z = t765.z;
    // 1155: dp2 r3.x, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r3.ywyy
    let t766 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.w)));
    r3i.x = bitcast<i32>(t766);
    // 1156: add r5.x, r18.w, r5.w
    let t767 = bitcast<f32>(r18i.w) + bitcast<f32>(r5i.w);
    r5i.x = bitcast<i32>(t767);
    // 1157: add r3.x, r3.x, r5.x
    let t768 = bitcast<f32>(r3i.x) + bitcast<f32>(r5i.x);
    r3i.x = bitcast<i32>(t768);
    // 1158: add r3.x, r3.x, l(-8.00000012e-01)
    let t769 = bitcast<f32>(r3i.x) + -0.8;
    r3i.x = bitcast<i32>(t769);
    // 1159: mad r3.x, r3.x, l(-1.61290333e-01), l(1.00000000e+00)
    let t770 = bitcast<f32>(r3i.x) * -0.16129033 + 1.0;
    r3i.x = bitcast<i32>(t770);
    // 1160: max r3.x, r3.x, l(3.30000013e-01)
    let t771 = max(bitcast<f32>(r3i.x), 0.33);
    r3i.x = bitcast<i32>(t771);
    // 1161: min r3.x, r3.x, l(1.00000000e+00)
    let t772 = min(bitcast<f32>(r3i.x), 1.0);
    r3i.x = bitcast<i32>(t772);
    // 1162: dp3 r3.y, r3.yzwy, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t773 = dot(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)), vec3<f32>(0.8, 1.0, 0.6));
    r3i.y = bitcast<i32>(t773);
    // 1163: add r5.xyw, r18.xyxz, r25.xyxz
    let t774 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r25.xyz;
    r5i.x = bitcast<i32>(t774.x);
    r5i.y = bitcast<i32>(t774.y);
    r5i.w = bitcast<i32>(t774.z);
    // 1164: mul_sat r3.xzw, r3.x, r5.xxyw
    let t775 = saturate(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w)));
    r3i.x = bitcast<i32>(t775.x);
    r3i.z = bitcast<i32>(t775.y);
    r3i.w = bitcast<i32>(t775.z);
    // 1165: mul r5.x, r18.w, r22.x
    let t776 = bitcast<f32>(r18i.w) * r22.x;
    r5i.x = bitcast<i32>(t776);
    // 1166: mul_sat r3.y, r3.y, r5.x
    let t777 = saturate(bitcast<f32>(r3i.y) * bitcast<f32>(r5i.x));
    r3i.y = bitcast<i32>(t777);
    // 1167: add r5.xyw, -r3.xzxw, r23.xyxz
    let t778 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w))) + r23.xyz;
    r5i.x = bitcast<i32>(t778.x);
    r5i.y = bitcast<i32>(t778.y);
    r5i.w = bitcast<i32>(t778.z);
    // 1168: mad r3.xyw, r3.y, r5.ywyx, r3.zwzx
    let t779 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.w), bitcast<f32>(r5i.x)) + vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.w), bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t779.x);
    r3i.y = bitcast<i32>(t779.y);
    r3i.w = bitcast<i32>(t779.z);
    // 1169: ge r5.x, r3.x, r3.y
    r5i.x = select(i32(0i), i32(-1i), bitcast<f32>(r3i.x) >= bitcast<f32>(r3i.y));
    // 1170: and r5.x, r5.x, l(1065353216)
    r5i.x = r5i.x & 1065353216i;
    // 1171: mov r18.xy, r3.yxyy
    let t780 = r3i.yx;
    r18i.x = t780.x;
    r18i.y = t780.y;
    // 1172: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t781 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r18i.z = t781.x;
    r18i.w = t781.y;
    // 1173: add r25.xy, r3.xyxx, -r18.xyxx
    let t782 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + (-vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r25.x = t782.x;
    r25.y = t782.y;
    // 1174: mov r25.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t783 = vec2<f32>(1.0, -1.0);
    r25.z = t783.x;
    r25.w = t783.y;
    // 1175: mad r18.xyzw, r5.x, r25.xyzw, r18.xyzw
    let t784 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * r25.xyzw + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t784.x);
    r18i.y = bitcast<i32>(t784.y);
    r18i.z = bitcast<i32>(t784.z);
    r18i.w = bitcast<i32>(t784.w);
    // 1176: ge r5.x, r3.w, r18.x
    r5i.x = select(i32(0i), i32(-1i), bitcast<f32>(r3i.w) >= bitcast<f32>(r18i.x));
    // 1177: and r5.x, r5.x, l(1065353216)
    r5i.x = r5i.x & 1065353216i;
    // 1178: mov r3.xyz, r18.xywx
    let t785 = r18i.xyw;
    r3i.x = t785.x;
    r3i.y = t785.y;
    r3i.z = t785.z;
    // 1179: mov r18.xyw, r3.wywx
    let t786 = r3i.wyx;
    r18i.x = t786.x;
    r18i.y = t786.y;
    r18i.w = t786.z;
    // 1180: add r18.xyzw, -r3.xyzw, r18.xyzw
    let t787 = (-vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w))) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t787.x);
    r18i.y = bitcast<i32>(t787.y);
    r18i.z = bitcast<i32>(t787.z);
    r18i.w = bitcast<i32>(t787.w);
    // 1181: mad r3.xyzw, r5.x, r18.xyzw, r3.xyzw
    let t788 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w));
    r3i.x = bitcast<i32>(t788.x);
    r3i.y = bitcast<i32>(t788.y);
    r3i.z = bitcast<i32>(t788.z);
    r3i.w = bitcast<i32>(t788.w);
    // 1182: min r5.x, r3.y, r3.w
    let t789 = min(bitcast<f32>(r3i.y), bitcast<f32>(r3i.w));
    r5i.x = bitcast<i32>(t789);
    // 1183: add r5.x, r3.x, -r5.x
    let t790 = bitcast<f32>(r3i.x) + (-bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t790);
    // 1184: add r3.y, -r3.y, r3.w
    let t791 = (-bitcast<f32>(r3i.y)) + bitcast<f32>(r3i.w);
    r3i.y = bitcast<i32>(t791);
    // 1185: mad r3.w, r5.x, l(6.00000000e+00), l(1.00000001e-10)
    let t792 = bitcast<f32>(r5i.x) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t792);
    // 1186: div r3.y, r3.y, r3.w
    let t793 = bitcast<f32>(r3i.y) / bitcast<f32>(r3i.w);
    r3i.y = bitcast<i32>(t793);
    // 1187: add r3.y, r3.y, r3.z
    let t794 = bitcast<f32>(r3i.y) + bitcast<f32>(r3i.z);
    r3i.y = bitcast<i32>(t794);
    // 1188: add r3.z, r3.x, l(1.00000001e-10)
    let t795 = bitcast<f32>(r3i.x) + 1.0e-10;
    r3i.z = bitcast<i32>(t795);
    // 1189: div r3.z, r5.x, r3.z
    let t796 = bitcast<f32>(r5i.x) / bitcast<f32>(r3i.z);
    r3i.z = bitcast<i32>(t796);
    // 1190: ge r3.w, r8.y, r8.z
    r3i.w = select(i32(0i), i32(-1i), r8.y >= r8.z);
    // 1191: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 1192: add r5.x, -r8.z, r8.y
    let t797 = (-r8.z) + r8.y;
    r5i.x = bitcast<i32>(t797);
    // 1193: mad r3.w, r3.w, r5.x, r8.z
    let t798 = bitcast<f32>(r3i.w) * bitcast<f32>(r5i.x) + r8.z;
    r3i.w = bitcast<i32>(t798);
    // 1194: ge r5.x, r8.x, r3.w
    r5i.x = select(i32(0i), i32(-1i), r8.x >= bitcast<f32>(r3i.w));
    // 1195: and r5.x, r5.x, l(1065353216)
    r5i.x = r5i.x & 1065353216i;
    // 1196: add r5.y, -r3.w, r8.x
    let t799 = (-bitcast<f32>(r3i.w)) + r8.x;
    r5i.y = bitcast<i32>(t799);
    // 1197: mad r3.w, r5.x, r5.y, r3.w
    let t800 = bitcast<f32>(r5i.x) * bitcast<f32>(r5i.y) + bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t800);
    // 1198: min r3.x, r3.x, r3.w
    let t801 = min(bitcast<f32>(r3i.x), bitcast<f32>(r3i.w));
    r3i.x = bitcast<i32>(t801);
    // 1199: add r5.xyw, |r3.y|, l(1.00000000e+00, 6.66666687e-01, 0.00000000e+00, 3.33333343e-01)
    let t802 = abs(vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r5i.x = bitcast<i32>(t802.x);
    r5i.y = bitcast<i32>(t802.y);
    r5i.w = bitcast<i32>(t802.z);
    // 1200: frc r5.xyw, r5.xyxw
    let t803 = fract(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w)));
    r5i.x = bitcast<i32>(t803.x);
    r5i.y = bitcast<i32>(t803.y);
    r5i.w = bitcast<i32>(t803.z);
    // 1201: mad r5.xyw, r5.xyxw, l(6.00000000e+00, 6.00000000e+00, 0.00000000e+00, 6.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, 0.00000000e+00, -3.00000000e+00)
    let t804 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r5i.x = bitcast<i32>(t804.x);
    r5i.y = bitcast<i32>(t804.y);
    r5i.w = bitcast<i32>(t804.z);
    // 1202: add_sat r5.xyw, |r5.xyxw|, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, -1.00000000e+00)
    let t805 = saturate(abs(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r5i.x = bitcast<i32>(t805.x);
    r5i.y = bitcast<i32>(t805.y);
    r5i.w = bitcast<i32>(t805.z);
    // 1203: add r5.xyw, r5.xyxw, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, -1.00000000e+00)
    let t806 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.x = bitcast<i32>(t806.x);
    r5i.y = bitcast<i32>(t806.y);
    r5i.w = bitcast<i32>(t806.z);
    // 1204: mad r3.yzw, r3.z, r5.xxyw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t807 = vec3<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r3i.y = bitcast<i32>(t807.x);
    r3i.z = bitcast<i32>(t807.y);
    r3i.w = bitcast<i32>(t807.z);
    // 1205: min r1.w, r1.w, l(1.00000000e+00)
    let t808 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t808);
    // 1206: mul r5.x, r14.w, l(5.00000000e-01)
    let t809 = bitcast<f32>(r14i.w) * 0.5;
    r5i.x = bitcast<i32>(t809);
    // 1207: max r5.x, r5.x, l(0.00000000e+00)
    let t810 = max(bitcast<f32>(r5i.x), 0.0);
    r5i.x = bitcast<i32>(t810);
    // 1208: min r5.x, r5.x, l(5.00000000e-01)
    let t811 = min(bitcast<f32>(r5i.x), 0.5);
    r5i.x = bitcast<i32>(t811);
    // 1209: mad_sat r5.y, r12.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t812 = saturate(r12.z * -0.5 + 1.0);
    r5i.y = bitcast<i32>(t812);
    // 1210: add r1.w, r1.w, -r5.y
    let t813 = bitcast<f32>(r1i.w) + (-bitcast<f32>(r5i.y));
    r1i.w = bitcast<i32>(t813);
    // 1211: mad_sat r1.w, r5.x, r1.w, r5.y
    let t814 = saturate(bitcast<f32>(r5i.x) * bitcast<f32>(r1i.w) + bitcast<f32>(r5i.y));
    r1i.w = bitcast<i32>(t814);
    // 1212: mov_sat r14.w, r14.w
    let t815 = saturate(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t815);
    // 1213: mul r5.x, r13.x, r14.w
    let t816 = bitcast<f32>(r13i.x) * bitcast<f32>(r14i.w);
    r5i.x = bitcast<i32>(t816);
    // 1214: max r1.w, r1.w, r5.x
    let t817 = max(bitcast<f32>(r1i.w), bitcast<f32>(r5i.x));
    r1i.w = bitcast<i32>(t817);
    // 1215: mad r3.xyz, r3.x, r3.yzwy, -r21.xyzx
    let t818 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), bitcast<f32>(r3i.w)) + (-r21.xyz);
    r3i.x = bitcast<i32>(t818.x);
    r3i.y = bitcast<i32>(t818.y);
    r3i.z = bitcast<i32>(t818.z);
    // 1216: mad r3.xyz, r1.w, r3.xyzx, r21.xyzx
    let t819 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r21.xyz;
    r3i.x = bitcast<i32>(t819.x);
    r3i.y = bitcast<i32>(t819.y);
    r3i.z = bitcast<i32>(t819.z);
    // 1217: mad r1.w, r13.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t820 = bitcast<f32>(r13i.w) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t820);
    // 1218: add_sat r3.w, r13.z, l(2.00000003e-01)
    let t821 = saturate(bitcast<f32>(r13i.z) + 0.2);
    r3i.w = bitcast<i32>(t821);
    // 1219: add r3.w, r1.w, r3.w
    let t822 = bitcast<f32>(r1i.w) + bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t822);
    // 1220: mul r3.w, r3.w, l(-4.00000006e-01)
    let t823 = bitcast<f32>(r3i.w) * -0.4;
    r3i.w = bitcast<i32>(t823);
    // 1221: add r1.w, r1.w, r1.w
    let t824 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t824);
    // 1222: div r1.w, r3.w, r1.w
    let t825 = bitcast<f32>(r3i.w) / bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t825);
    // 1223: add_sat r1.w, r1.w, l(4.00000006e-01)
    let t826 = saturate(bitcast<f32>(r1i.w) + 0.4);
    r1i.w = bitcast<i32>(t826);
    // 1224: mul r1.w, r22.z, r1.w
    let t827 = r22.z * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t827);
    // 1225: mul r1.w, r16.w, r1.w
    let t828 = bitcast<f32>(r16i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t828);
    // 1226: mul r1.w, r10.x, r1.w
    let t829 = r10.x * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t829);
    // 1227: mul r1.w, r4.w, r1.w
    let t830 = r4.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t830);
    // 1228: mul r3.w, r0.w, r1.w
    let t831 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r3i.w = bitcast<i32>(t831);
    // 1229: mad r5.xyw, r23.xyxz, r14.x, r9.x
    let t832 = r23.xyz * r14.xxx + r9.xxx;
    r5i.x = bitcast<i32>(t832.x);
    r5i.y = bitcast<i32>(t832.y);
    r5i.w = bitcast<i32>(t832.z);
    // 1230: mad r8.xyz, r19.xyzx, r14.y, r9.y
    let t833 = vec3<f32>(bitcast<f32>(r19i.x), bitcast<f32>(r19i.y), bitcast<f32>(r19i.z)) * r14.yyy + r9.yyy;
    r8.x = t833.x;
    r8.y = t833.y;
    r8.z = t833.z;
    // 1231: mul r5.xyw, r5.xyxw, r8.xyxz
    let t834 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w)) * r8.xyz;
    r5i.x = bitcast<i32>(t834.x);
    r5i.y = bitcast<i32>(t834.y);
    r5i.w = bitcast<i32>(t834.z);
    // 1232: mad r7.xyz, r7.xyzx, r5.z, r0.z
    let t835 = vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r7.x = t835.x;
    r7i.y = bitcast<i32>(t835.y);
    r7i.z = bitcast<i32>(t835.z);
    // 1233: mul r5.xyz, r5.xywx, r7.xyzx
    let t836 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w)) * vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r5i.x = bitcast<i32>(t836.x);
    r5i.y = bitcast<i32>(t836.y);
    r5i.z = bitcast<i32>(t836.z);
    // 1234: mul r5.xyz, r12.xywx, r5.xyzx
    let t837 = vec3<f32>(r12.x, r12.y, bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t837.x);
    r5i.y = bitcast<i32>(t837.y);
    r5i.z = bitcast<i32>(t837.z);
    // 1235: mad r3.xyz, r5.xyzx, r3.xyzx, r26.xyzx
    let t838 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r26.xyz;
    r3i.x = bitcast<i32>(t838.x);
    r3i.y = bitcast<i32>(t838.y);
    r3i.z = bitcast<i32>(t838.z);
    // 1236: lt r0.z, l(5.00000000e-01), r3.w
    r0i.z = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r3i.w));
    // 1237: mad r0.w, r1.w, r0.w, l(-5.00000000e-01)
    let t839 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w) + -0.5;
    r0i.w = bitcast<i32>(t839);
    // 1238: mad r0.w, -r0.w, l(2.00000000e+00), l(1.00000000e+00)
    let t840 = (-bitcast<f32>(r0i.w)) * 2.0 + 1.0;
    r0i.w = bitcast<i32>(t840);
    // 1239: add r5.xyz, -r24.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t841 = (-r24.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t841.x);
    r5i.y = bitcast<i32>(t841.y);
    r5i.z = bitcast<i32>(t841.z);
    // 1240: mad r5.xyz, -r0.w, r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t842 = (-vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t842.x);
    r5i.y = bitcast<i32>(t842.y);
    r5i.z = bitcast<i32>(t842.z);
    // 1241: add r0.w, r3.w, r3.w
    let t843 = bitcast<f32>(r3i.w) + bitcast<f32>(r3i.w);
    r0i.w = bitcast<i32>(t843);
    // 1242: mul r7.xyz, r24.xyzx, r0.w
    let t844 = r24.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r7.x = t844.x;
    r7i.y = bitcast<i32>(t844.y);
    r7i.z = bitcast<i32>(t844.z);
    // 1243: movc_sat r5.xyz, r0.z, r5.xyzx, r7.xyzx
    let t845 = saturate(select(vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), (r0i.zzz != vec3<i32>(0i))));
    r5i.x = bitcast<i32>(t845.x);
    r5i.y = bitcast<i32>(t845.y);
    r5i.z = bitcast<i32>(t845.z);
    // 1244: mad r3.xyz, r20.xzwx, r3.xyzx, r5.xyzx
    let t846 = vec3<f32>(bitcast<f32>(r20i.x), bitcast<f32>(r20i.z), r20.w) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r3i.x = bitcast<i32>(t846.x);
    r3i.y = bitcast<i32>(t846.y);
    r3i.z = bitcast<i32>(t846.z);
    // 1245: add r3.xyz, r3.xyzx, r11.xyzx
    let t847 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r3i.x = bitcast<i32>(t847.x);
    r3i.y = bitcast<i32>(t847.y);
    r3i.z = bitcast<i32>(t847.z);
    // 1246: mad r0.z, r2.w, l(1.50000036e-01), l(9.49999988e-01)
    let t848 = bitcast<f32>(r2i.w) * 0.15000004 + 0.95;
    r0i.z = bitcast<i32>(t848);
    // 1247: min r0.w, r10.w, l(1.00000000e+00)
    let t849 = min(bitcast<f32>(r10i.w), 1.0);
    r0i.w = bitcast<i32>(t849);
    // 1248: max r0.z, r0.w, r0.z
    let t850 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t850);
    // 1249: max r3.xyz, r3.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t851 = max(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r3i.x = bitcast<i32>(t851.x);
    r3i.y = bitcast<i32>(t851.y);
    r3i.z = bitcast<i32>(t851.z);
    // 1250: min r3.xyz, r0.z, r3.xyzx
    let t852 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r3i.x = bitcast<i32>(t852.x);
    r3i.y = bitcast<i32>(t852.y);
    r3i.z = bitcast<i32>(t852.z);
    // 1251: mad r2.xyz, r4.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r2.xyzx
    let t853 = r4.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r2.xyz;
    r2.x = t853.x;
    r2.y = t853.y;
    r2.z = t853.z;
    // 1252: dp3 r0.z, r2.xyzx, r2.xyzx
    let t854 = dot(r2.xyz, r2.xyz);
    r0i.z = bitcast<i32>(t854);
    // 1253: max r0.z, r0.z, l(1.17549435e-38)
    let t855 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t855);
    // 1254: rsq r0.z, r0.z
    let t856 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t856);
    // 1255: mul r2.xyz, r0.z, r2.xyzx
    let t857 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r2.xyz;
    r2.x = t857.x;
    r2.y = t857.y;
    r2.z = t857.z;
    // 1256: dp3 r0.z, -r2.xyzx, r1.xyzx
    let t858 = dot((-r2.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t858);
    // 1257: max r0.w, r6.y, l(9.99999978e-03)
    let t859 = max(r6.y, 0.01);
    r0i.w = bitcast<i32>(t859);
    // 1258: min r0.w, r0.w, l(1.00000000e+00)
    let t860 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t860);
    // 1259: dp3 r1.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t861 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t861);
    // 1260: add r2.xyz, r1.w, -cb0[7].xyzx
    let t862 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-ac_light_color().xyz);
    r2.x = t862.x;
    r2.y = t862.y;
    r2.z = t862.z;
    // 1261: mad_sat r2.xyz, r2.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t863 = saturate(r2.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r2.x = t863.x;
    r2.y = t863.y;
    r2.z = t863.z;
    // 1262: mad r5.xyz, r6.xzwx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t864 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r5i.x = bitcast<i32>(t864.x);
    r5i.y = bitcast<i32>(t864.y);
    r5i.z = bitcast<i32>(t864.z);
    // 1263: dp3 r1.w, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t865 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t865);
    // 1264: add r6.xzw, -r5.xxyz, r1.w
    let t866 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r6i.x = bitcast<i32>(t866.x);
    r6i.z = bitcast<i32>(t866.y);
    r6i.w = bitcast<i32>(t866.z);
    // 1265: mad_sat r5.xyz, r6.xzwx, l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00), r5.xyzx
    let t867 = saturate(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec3<f32>(-3.0, -3.0, -3.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = bitcast<i32>(t867.x);
    r5i.y = bitcast<i32>(t867.y);
    r5i.z = bitcast<i32>(t867.z);
    // 1266: dp3 r1.w, v11.xyzx, r1.xyzx
    let t868 = dot(v11.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t868);
    // 1267: dp3 r1.x, r4.xyzx, r1.xyzx
    let t869 = dot(r4.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t869);
    // 1268: mul r4.x, cb4[25].z, l(1.00001001e+00)
    r4.x = m.color2.z * 1.00001;
    // 1269: mad r1.y, cb4[25].w, l(8.00000012e-01), l(2.00000003e-01)
    let t870 = m.color2.w * 0.8 + 0.2;
    r1i.y = bitcast<i32>(t870);
    // 1270: mad r4.yzw, -r15.xxyz, r16.xxyz, cb4[21].xxyz
    let t871 = (-r15.xyz) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + m.ext[21].xyz;
    r4.y = t871.x;
    r4.z = t871.y;
    r4.w = t871.z;
    // 1271: mad r4.yzw, r1.y, r4.yyzw, r17.xxyw
    let t872 = vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y)) * r4.yzw + r17.xyw;
    r4.y = t872.x;
    r4.z = t872.y;
    r4.w = t872.z;
    // 1272: max r4.yzw, r4.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t873 = max(r4.yzw, vec3<f32>(0.0, 0.0, 0.0));
    r4.y = t873.x;
    r4.z = t873.y;
    r4.w = t873.z;
    // 1273: min r4.yzw, r4.yyzw, l(0.00000000e+00, 9.49999988e-01, 9.49999988e-01, 9.49999988e-01)
    let t874 = min(r4.yzw, vec3<f32>(0.95, 0.95, 0.95));
    r4.y = t874.x;
    r4.z = t874.y;
    r4.w = t874.z;
    // 1274: mad r0.z, r0.w, l(5.00000000e-01), r0.z
    let t875 = bitcast<f32>(r0i.w) * 0.5 + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t875);
    // 1275: mul r0.z, r6.y, r0.z
    let t876 = r6.y * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t876);
    // 1276: div_sat r0.z, r0.z, r0.w
    let t877 = saturate(bitcast<f32>(r0i.z) / bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t877);
    // 1277: mul r2.xyz, r2.xyzx, r0.z
    let t878 = r2.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r2.x = t878.x;
    r2.y = t878.y;
    r2.z = t878.z;
    // 1278: mul r2.xyz, r5.xyzx, r2.xyzx
    let t879 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * r2.xyz;
    r2.x = t879.x;
    r2.y = t879.y;
    r2.z = t879.z;
    // 1279: max r0.z, r1.x, r1.w
    let t880 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t880);
    // 1280: add r0.z, r0.w, r0.z
    let t881 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t881);
    // 1281: add r0.w, r0.w, r0.w
    let t882 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t882);
    // 1282: div r0.z, -r0.z, r0.w
    let t883 = (-bitcast<f32>(r0i.z)) / bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t883);
    // 1283: add_sat r0.z, r0.z, l(1.00000000e+00)
    let t884 = saturate(bitcast<f32>(r0i.z) + 1.0);
    r0i.z = bitcast<i32>(t884);
    // 1284: mul r0.z, r0.z, r10.z
    let t885 = bitcast<f32>(r0i.z) * r10.z;
    r0i.z = bitcast<i32>(t885);
    // 1285: mad r1.xyz, r2.xyzx, r0.z, r3.xyzx
    let t886 = r2.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t886.x);
    r1i.y = bitcast<i32>(t886.y);
    r1i.z = bitcast<i32>(t886.z);
    // 1286: max r0.z, r17.z, r10.y
    let t887 = max(r17.z, r10.y);
    r0i.z = bitcast<i32>(t887);
    // 1287: add r2.xyz, -r1.xyzx, r4.yzwy
    let t888 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r4.yzw;
    r2.x = t888.x;
    r2.y = t888.y;
    r2.z = t888.z;
    // 1288: mad o0.xyz, r0.z, r2.xyzx, r1.xyzx
    let t889 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r2.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t889.x;
    o0.y = t889.y;
    o0.z = t889.z;
    // 1289: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t890 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t890.x);
    r0i.z = bitcast<i32>(t890.y);
    // 1290: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1291: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t891 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t891);
    // 1292: movc r0.y, r0.w, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r0i.w != i32(0i)));
    // 1293: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t892 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t892.x);
    r0i.y = bitcast<i32>(t892.y);
    // 1294: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1295: frc r0.x, |r0.x|
    let t893 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t893);
    // 1296: movc r0.x, r0.z, r0.x, -r0.x
    let t894 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t894);
    // 1297: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1298: frc r0.y, |r0.y|
    let t895 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t895);
    // 1299: movc r0.y, r0.z, r0.y, -r0.y
    let t896 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t896);
    // 1300: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t897 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t897.x);
    r0i.y = bitcast<i32>(t897.y);
    // 1301: ftoi r0.xy, r0.xyxx
    let t898 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t898.x;
    r0i.y = t898.y;
    // 1302: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1303: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1304: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t899 = 0.0625 * ac_skin_head_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t899);
    // 1305: mov_sat r4.x, r4.x
    r4.x = saturate(r4.x);
    // 1306: ge r0.x, r4.x, r0.x
    r0i.x = select(i32(0i), i32(-1i), r4.x >= bitcast<f32>(r0i.x));
    // 1307: and o0.w, r0.x, l(1065353216)
    let t900 = bitcast<f32>(r0i.x & 1065353216i);
    o0.w = t900;
    // 1308: discard_z r0.x
    if (r0i.x == 0i) { discard; }
    // 1309: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_skin_head(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sd = m.ext[19];
    let k = ac_sample_level(color_mask_tex, 1u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0), 0.0).r;
    var w = min(saturate(k * -1.2000001 + 1.0), (1.0 - k) * (m.color1.x * 0.006));
    w = min(max(w, 0.0), 0.006);
    return v.pos + v.normal * w * reach;
}

// AC/skin_head, the line pass, pixel program.
const ac_skin_head_line_icb = array<vec4<f32>, 16>(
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
fn ac_skin_head_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.world, 1.0);
    let v4 = vec4<f32>(i.uv0, i.uv1);
    let v5 = vec4<f32>(i.tangent, ac_view_depth(i));
    let v6 = vec4<f32>(i.normal, 0.0);
    let v7 = vec4<f32>(i.bitangent, 0.0);
    let v8 = vec4<f32>(i.uv3, i.uv2);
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
    // 48: mov r0.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t1 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r0i.z = t1.x;
    r0i.w = t1.y;
    // 49: mov r1.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t2 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r1i.z = t2.x;
    r1i.w = t2.y;
    // 50: mad r2.xy, v4.xyxx, cb1[12].xyxx, cb1[12].zwzz
    let t3 = v4.xy * m.ext[12].xy + m.ext[12].zw;
    r2.x = t3.x;
    r2.y = t3.y;
    // 51: sample_indexable(texture2d) r2.xyzw, r2.xyxx, t2.xyzw, s2
    let t4 = ac_sample(main_tex, 0u, r2.xy, vec4<f32>(0.0)).xyzw;
    r2.x = t4.x;
    r2.y = t4.y;
    r2.z = t4.z;
    r2i.w = bitcast<i32>(t4.w);
    // 52: add r2.xyz, r2.xyzx, -cb1[13].xyzx
    let t5 = r2.xyz + (-m.ext[13].xyz);
    r2.x = t5.x;
    r2.y = t5.y;
    r2.z = t5.z;
    // 53: mad r2.xyz, r2.w, r2.xyzx, cb1[13].xyzx
    let t6 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r2.xyz + m.ext[13].xyz;
    r2.x = t6.x;
    r2.y = t6.y;
    r2.z = t6.z;
    // 54: ge r2.w, r2.y, r2.z
    r2i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 55: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 56: mov r0.xy, r2.zyzz
    let t7 = vec2<i32>(bitcast<i32>(r2.z), bitcast<i32>(r2.y));
    r0i.x = t7.x;
    r0i.y = t7.y;
    // 57: add r1.xy, -r0.xyxx, r2.yzyy
    let t8 = (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y))) + r2.yz;
    r1i.x = bitcast<i32>(t8.x);
    r1i.y = bitcast<i32>(t8.y);
    // 58: mad r0.xyzw, r2.w, r1.xywz, r0.xywz
    let t9 = vec4<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.w), bitcast<f32>(r1i.z)) + vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t9.x);
    r0i.y = bitcast<i32>(t9.y);
    r0i.z = bitcast<i32>(t9.z);
    r0i.w = bitcast<i32>(t9.w);
    // 59: mov r1.z, r0.w
    r1i.z = r0i.w;
    // 60: ge r2.w, r2.x, r0.x
    r2i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r0i.x));
    // 61: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 62: mov r0.w, r2.x
    r0i.w = bitcast<i32>(r2.x);
    // 63: mov r1.xyw, r0.wywx
    let t10 = r0i.wyx;
    r1i.x = t10.x;
    r1i.y = t10.y;
    r1i.w = t10.z;
    // 64: add r1.xyzw, -r0.xyzw, r1.xyzw
    let t11 = (-vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) + vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t11.x);
    r1i.y = bitcast<i32>(t11.y);
    r1i.z = bitcast<i32>(t11.z);
    r1i.w = bitcast<i32>(t11.w);
    // 65: mad r0.xyzw, r2.w, r1.xyzw, r0.xyzw
    let t12 = vec4<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec4<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t12.x);
    r0i.y = bitcast<i32>(t12.y);
    r0i.z = bitcast<i32>(t12.z);
    r0i.w = bitcast<i32>(t12.w);
    // 66: min r1.x, r0.y, r0.w
    let t13 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r1i.x = bitcast<i32>(t13);
    // 67: add r1.x, r0.x, -r1.x
    let t14 = bitcast<f32>(r0i.x) + (-bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t14);
    // 68: mad r1.y, r1.x, l(6.00000000e+00), l(1.00000001e-10)
    let t15 = bitcast<f32>(r1i.x) * 6.0 + 1.0e-10;
    r1i.y = bitcast<i32>(t15);
    // 69: add r0.y, -r0.y, r0.w
    let t16 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.w);
    r0i.y = bitcast<i32>(t16);
    // 70: div r0.y, r0.y, r1.y
    let t17 = bitcast<f32>(r0i.y) / bitcast<f32>(r1i.y);
    r0i.y = bitcast<i32>(t17);
    // 71: add r0.y, r0.y, r0.z
    let t18 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.z);
    r0i.y = bitcast<i32>(t18);
    // 72: add_sat r0.y, |r0.y|, l(-2.99999993e-02)
    let t19 = saturate(abs(bitcast<f32>(r0i.y)) + -0.03);
    r0i.y = bitcast<i32>(t19);
    // 73: add r0.yzw, r0.y, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t20 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r0i.y = bitcast<i32>(t20.x);
    r0i.z = bitcast<i32>(t20.y);
    r0i.w = bitcast<i32>(t20.z);
    // 74: frc r0.yzw, r0.yyzw
    let t21 = fract(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.y = bitcast<i32>(t21.x);
    r0i.z = bitcast<i32>(t21.y);
    r0i.w = bitcast<i32>(t21.z);
    // 75: mad r0.yzw, r0.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t22 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r0i.y = bitcast<i32>(t22.x);
    r0i.z = bitcast<i32>(t22.y);
    r0i.w = bitcast<i32>(t22.z);
    // 76: add_sat r0.yzw, |r0.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t23 = saturate(abs(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r0i.y = bitcast<i32>(t23.x);
    r0i.z = bitcast<i32>(t23.y);
    r0i.w = bitcast<i32>(t23.z);
    // 77: add r0.yzw, r0.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t24 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r0i.y = bitcast<i32>(t24.x);
    r0i.z = bitcast<i32>(t24.y);
    r0i.w = bitcast<i32>(t24.z);
    // 78: add r1.y, r0.x, l(1.00000001e-10)
    let t25 = bitcast<f32>(r0i.x) + 1.0e-10;
    r1i.y = bitcast<i32>(t25);
    // 79: sqrt r0.x, r0.x
    let t26 = sqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t26);
    // 80: mad r0.x, r0.x, l(5.00000000e-01), l(5.00000000e-01)
    let t27 = bitcast<f32>(r0i.x) * 0.5 + 0.5;
    r0i.x = bitcast<i32>(t27);
    // 81: div r1.x, r1.x, r1.y
    let t28 = bitcast<f32>(r1i.x) / bitcast<f32>(r1i.y);
    r1i.x = bitcast<i32>(t28);
    // 82: sqrt r1.x, r1.x
    let t29 = sqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t29);
    // 83: mad r0.yzw, r1.x, r0.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t30 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t30.x);
    r0i.z = bitcast<i32>(t30.y);
    r0i.w = bitcast<i32>(t30.z);
    // 84: mad r0.xyz, r0.x, r0.yzwy, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t31 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r0i.x = bitcast<i32>(t31.x);
    r0i.y = bitcast<i32>(t31.y);
    r0i.z = bitcast<i32>(t31.z);
    // 85: sample_indexable(texture2d) r1.xyz, v8.zwzz, t7.xzwy, s7
    let t32 = ac_sample(over4_tex, 8u, v8.zw, vec4<f32>(0.0)).xzw;
    r1i.x = bitcast<i32>(t32.x);
    r1i.y = bitcast<i32>(t32.y);
    r1i.z = bitcast<i32>(t32.z);
    // 86: add r0.w, r1.z, l(-4.49999988e-01)
    let t33 = bitcast<f32>(r1i.z) + -0.45;
    r0i.w = bitcast<i32>(t33);
    // 87: round_pi r0.w, r0.w
    let t34 = ceil(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t34);
    // 88: mul r1.xy, r1.xyxx, r0.w
    let t35 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r1i.x = bitcast<i32>(t35.x);
    r1i.y = bitcast<i32>(t35.y);
    // 89: mul r0.w, r1.x, cb1[20].w
    let t36 = bitcast<f32>(r1i.x) * m.ext[20].w;
    r0i.w = bitcast<i32>(t36);
    // 90: mul r1.x, r1.y, cb1[3].w
    let t37 = bitcast<f32>(r1i.y) * m.ext[3].w;
    r1i.x = bitcast<i32>(t37);
    // 91: mad r0.xyz, r0.w, r0.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t38 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r0i.x = bitcast<i32>(t38.x);
    r0i.y = bitcast<i32>(t38.y);
    r0i.z = bitcast<i32>(t38.z);
    // 92: add r1.yzw, -r2.xxyz, cb1[11].xxyz
    let t39 = (-r2.xyz) + m.ext[11].xyz;
    r1i.y = bitcast<i32>(t39.x);
    r1i.z = bitcast<i32>(t39.y);
    r1i.w = bitcast<i32>(t39.z);
    // 93: mad r3.xy, v4.xyxx, cb1[9].xyxx, cb1[9].zwzz
    let t40 = v4.xy * m.ext[9].xy + m.ext[9].zw;
    r3.x = t40.x;
    r3.y = t40.y;
    // 94: sample_indexable(texture2d) r0.w, r3.xyxx, t3.yzwx, s3
    let t41 = ac_sample(alpha_mask_tex, 4u, r3.xy, vec4<f32>(0.0)).x;
    r0i.w = bitcast<i32>(t41);
    // 95: mul r0.w, r0.w, cb1[27].y
    let t42 = bitcast<f32>(r0i.w) * m.shadow.y;
    r0i.w = bitcast<i32>(t42);
    // 96: mad r1.yzw, r0.w, r1.yyzw, r2.xxyz
    let t43 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + r2.xyz;
    r1i.y = bitcast<i32>(t43.x);
    r1i.z = bitcast<i32>(t43.y);
    r1i.w = bitcast<i32>(t43.z);
    // 97: dp3 r0.w, r1.yzwy, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t44 = dot(vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r0i.w = bitcast<i32>(t44);
    // 98: sqrt r0.w, r0.w
    let t45 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t45);
    // 99: max r0.w, r0.w, l(1.00000001e-01)
    let t46 = max(bitcast<f32>(r0i.w), 0.1);
    r0i.w = bitcast<i32>(t46);
    // 100: min r0.w, r0.w, l(1.00000000e+00)
    let t47 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t47);
    // 101: mad r2.xyz, cb1[10].xyzx, r0.w, -r1.yzwy
    let t48 = m.ext[10].xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r2.x = t48.x;
    r2.y = t48.y;
    r2.z = t48.z;
    // 102: mad r3.xy, v4.xyxx, cb1[7].xyxx, cb1[7].zwzz
    let t49 = v4.xy * m.ext[7].xy + m.ext[7].zw;
    r3.x = t49.x;
    r3.y = t49.y;
    // 103: sample_indexable(texture2d) r0.w, r3.xyxx, t4.yzwx, s4
    let t50 = ac_sample(over1_tex, 5u, r3.xy, vec4<f32>(0.0)).x;
    r0i.w = bitcast<i32>(t50);
    // 104: mul r0.w, r0.w, cb1[27].x
    let t51 = bitcast<f32>(r0i.w) * m.shadow.x;
    r0i.w = bitcast<i32>(t51);
    // 105: mul r0.w, r0.w, cb1[10].w
    let t52 = bitcast<f32>(r0i.w) * m.ext[10].w;
    r0i.w = bitcast<i32>(t52);
    // 106: mad r1.yzw, r0.w, r2.xxyz, r1.yyzw
    let t53 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t53.x);
    r1i.z = bitcast<i32>(t53.y);
    r1i.w = bitcast<i32>(t53.z);
    // 107: add r2.xyz, -r1.yzwy, cb1[5].xyzx
    let t54 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w))) + m.ext[5].xyz;
    r2.x = t54.x;
    r2.y = t54.y;
    r2.z = t54.z;
    // 108: mad r3.xyz, cb1[26].wzyw, l(2.00000003e-01, 2.39999995e-01, -2.00000003e-01, 0.00000000e+00), cb1[4].wxyw
    let t55 = m.color3.wzy * vec3<f32>(0.2, 0.24, -0.2) + m.ext[4].wxy;
    r3.x = t55.x;
    r3.y = t55.y;
    r3.z = t55.z;
    // 109: add r3.xyz, r3.xyzx, l(-1.00000001e-01, -1.19999997e-01, 1.00000001e-01, 0.00000000e+00)
    let t56 = r3.xyz + vec3<f32>(-0.1, -0.12, 0.1);
    r3.x = t56.x;
    r3.y = t56.y;
    r3.z = t56.z;
    // 110: add r3.yz, r3.yyzy, v4.zzwz
    let t57 = r3.yz + v4.zw;
    r3.y = t57.x;
    r3.z = t57.y;
    // 111: mad r0.w, r3.x, l(-2.00000000e+00), l(2.00000000e+00)
    let t58 = r3.x * -2.0 + 2.0;
    r0i.w = bitcast<i32>(t58);
    // 112: add r2.w, r0.w, r0.w
    let t59 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r2i.w = bitcast<i32>(t59);
    // 113: add r0.w, -r0.w, l(5.00000000e-01)
    let t60 = (-bitcast<f32>(r0i.w)) + 0.5;
    r0i.w = bitcast<i32>(t60);
    // 114: mad r3.xy, r2.w, r3.yzyy, r0.w
    let t61 = vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r3.yz + vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r3.x = t61.x;
    r3.y = t61.y;
    // 115: add r3.xy, r3.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t62 = r3.xy + vec2<f32>(-0.5, -0.5);
    r3.x = t62.x;
    r3.y = t62.y;
    // 116: add r0.w, -cb1[25].y, l(5.00000000e-01)
    let t63 = (-m.color2.y) + 0.5;
    r0i.w = bitcast<i32>(t63);
    // 117: add r0.w, r0.w, cb1[4].z
    let t64 = bitcast<f32>(r0i.w) + m.ext[4].z;
    r0i.w = bitcast<i32>(t64);
    // 118: mul r0.w, r0.w, l(6.28318548e+00)
    let t65 = bitcast<f32>(r0i.w) * 6.2831855;
    r0i.w = bitcast<i32>(t65);
    // 119: sincos r4.x, r5.x, r0.w
    let sc119_sin = sin(bitcast<f32>(r0i.w));
    let sc119_cos = cos(bitcast<f32>(r0i.w));
    r4.x = sc119_sin;
    r5.x = sc119_cos;
    // 120: mov r6.z, r4.x
    r6.z = r4.x;
    // 121: mov r6.y, r5.x
    r6.y = r5.x;
    // 122: mov r6.x, -r4.x
    r6.x = (-r4.x);
    // 123: dp2 r4.y, r3.xyxx, r6.xyxx
    r4.y = dot(r3.xy, r6.xy);
    // 124: dp2 r4.x, r3.xyxx, r6.yzyy
    r4.x = dot(r3.xy, r6.yz);
    // 125: add r3.xy, r4.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t66 = r4.xy + vec2<f32>(0.5, 0.5);
    r3.x = t66.x;
    r3.y = t66.y;
    // 126: sample_indexable(texture2d) r3.xy, r3.xyxx, t5.xzyw, s5
    let t67 = ac_sample(over2_tex, 6u, r3.xy, vec4<f32>(0.0)).xz;
    r3.x = t67.x;
    r3.y = t67.y;
    // 127: mul r0.w, r3.x, cb1[5].w
    let t68 = r3.x * m.ext[5].w;
    r0i.w = bitcast<i32>(t68);
    // 128: mul r2.w, r3.y, cb1[14].w
    let t69 = r3.y * m.ext[14].w;
    r2i.w = bitcast<i32>(t69);
    // 129: mad r1.yzw, r0.w, r2.xxyz, r1.yyzw
    let t70 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t70.x);
    r1i.z = bitcast<i32>(t70.y);
    r1i.w = bitcast<i32>(t70.z);
    // 130: add r2.xyz, -r1.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t71 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w))) + vec3<f32>(1.0, 1.0, 1.0);
    r2.x = t71.x;
    r2.y = t71.y;
    r2.z = t71.z;
    // 131: add r3.xyz, -cb1[14].xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t72 = (-m.ext[14].xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r3.x = t72.x;
    r3.y = t72.y;
    r3.z = t72.z;
    // 132: mad r2.xyz, -r3.xyzx, r2.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t73 = (-r3.xyz) * r2.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r2.x = t73.x;
    r2.y = t73.y;
    r2.z = t73.z;
    // 133: add r2.xyz, -r1.yzwy, r2.xyzx
    let t74 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w))) + r2.xyz;
    r2.x = t74.x;
    r2.y = t74.y;
    r2.z = t74.z;
    // 134: mad_sat r1.yzw, r2.w, r2.xxyz, r1.yyzw
    let t75 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.y = bitcast<i32>(t75.x);
    r1i.z = bitcast<i32>(t75.y);
    r1i.w = bitcast<i32>(t75.z);
    // 135: add r2.xyz, -r1.yzwy, cb1[2].xyzx
    let t76 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w))) + m.ext[2].xyz;
    r2.x = t76.x;
    r2.y = t76.y;
    r2.z = t76.z;
    // 136: mad r3.xy, v8.xyxx, cb1[1].xyxx, cb1[1].zwzz
    let t77 = v8.xy * m.ext[1].xy + m.ext[1].zw;
    r3.x = t77.x;
    r3.y = t77.y;
    // 137: sample_indexable(texture2d) r3.xy, r3.xyxx, t6.xzyw, s6
    let t78 = ac_sample(over3_tex, 7u, r3.xy, vec4<f32>(0.0)).xz;
    r3.x = t78.x;
    r3.y = t78.y;
    // 138: mul r0.w, r3.x, cb1[2].w
    let t79 = r3.x * m.ext[2].w;
    r0i.w = bitcast<i32>(t79);
    // 139: mul r2.w, r3.y, cb1[8].w
    let t80 = r3.y * m.ext[8].w;
    r2i.w = bitcast<i32>(t80);
    // 140: mad r1.yzw, r0.w, r2.xxyz, r1.yyzw
    let t81 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t81.x);
    r1i.z = bitcast<i32>(t81.y);
    r1i.w = bitcast<i32>(t81.z);
    // 141: mad r1.yzw, cb1[8].xxyz, r2.w, r1.yyzw
    let t82 = m.ext[8].xyz * vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t82.x);
    r1i.z = bitcast<i32>(t82.y);
    r1i.w = bitcast<i32>(t82.z);
    // 142: mul r2.xyz, r0.xyzx, r1.yzwy
    let t83 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r2.x = t83.x;
    r2.y = t83.y;
    r2.z = t83.z;
    // 143: mad r0.xyz, -r1.yzwy, r0.xyzx, cb1[3].xyzx
    let t84 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w))) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + m.ext[3].xyz;
    r0i.x = bitcast<i32>(t84.x);
    r0i.y = bitcast<i32>(t84.y);
    r0i.z = bitcast<i32>(t84.z);
    // 144: mad r0.xyz, r1.x, r0.xyzx, r2.xyzx
    let t85 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r2.xyz;
    r0i.x = bitcast<i32>(t85.x);
    r0i.y = bitcast<i32>(t85.y);
    r0i.z = bitcast<i32>(t85.z);
    // 145: dp3 r0.w, r0.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t86 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t86);
    // 146: add r1.xyz, -r0.xyzx, r0.w
    let t87 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r1i.x = bitcast<i32>(t87.x);
    r1i.y = bitcast<i32>(t87.y);
    r1i.z = bitcast<i32>(t87.z);
    // 147: mad r0.xyz, r1.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00), r0.xyzx
    let t88 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(0.15, 0.15, 0.15) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t88.x);
    r0i.y = bitcast<i32>(t88.y);
    r0i.z = bitcast<i32>(t88.z);
    // 148: mad r1.xy, v4.xyxx, cb1[17].xyxx, cb1[17].zwzz
    let t89 = v4.xy * m.ext[17].xy + m.ext[17].zw;
    r1i.x = bitcast<i32>(t89.x);
    r1i.y = bitcast<i32>(t89.y);
    // 149: sample_indexable(texture2d) r1.xyz, r1.xyxx, t0.xywz, s0
    let t90 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r1i.x = bitcast<i32>(t90.x);
    r1i.y = bitcast<i32>(t90.y);
    r1i.z = bitcast<i32>(t90.z);
    // 150: mul r1.x, r1.x, r1.z
    let t91 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.z);
    r1i.x = bitcast<i32>(t91);
    // 151: mad r1.xy, r1.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t92 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r1i.x = bitcast<i32>(t92.x);
    r1i.y = bitcast<i32>(t92.y);
    // 152: dp2 r0.w, r1.xyxx, r1.xyxx
    let t93 = dot(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r0i.w = bitcast<i32>(t93);
    // 153: mul r1.xy, r1.xyxx, cb1[27].z
    let t94 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * m.shadow.zz;
    r1i.x = bitcast<i32>(t94.x);
    r1i.y = bitcast<i32>(t94.y);
    // 154: min r0.w, r0.w, l(1.00000000e+00)
    let t95 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t95);
    // 155: add r0.w, -r0.w, l(1.00000000e+00)
    let t96 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t96);
    // 156: sqrt r0.w, r0.w
    let t97 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t97);
    // 157: max r0.w, r0.w, l(1.00000002e-16)
    let t98 = max(bitcast<f32>(r0i.w), 1.0e-16);
    r0i.w = bitcast<i32>(t98);
    // 158: add r0.w, r0.w, l(-1.00000000e+00)
    let t99 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t99);
    // 159: mov_sat r1.w, cb1[27].z
    let t100 = saturate(m.shadow.z);
    r1i.w = bitcast<i32>(t100);
    // 160: mad r1.z, r1.w, r0.w, l(1.00000000e+00)
    let t101 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w) + 1.0;
    r1i.z = bitcast<i32>(t101);
    // 161: mov r2.x, v5.x
    r2.x = v5.x;
    // 162: mov r2.y, v7.x
    r2.y = v7.x;
    // 163: mov r2.z, v6.x
    r2.z = v6.x;
    // 164: dp3 r2.x, r2.xyzx, r1.xyzx
    r2.x = dot(r2.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 165: mov r3.x, v5.y
    r3.x = v5.y;
    // 166: mov r3.y, v7.y
    r3.y = v7.y;
    // 167: mov r3.z, v6.y
    r3.z = v6.y;
    // 168: dp3 r2.y, r3.xyzx, r1.xyzx
    r2.y = dot(r3.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 169: mov r3.x, v5.z
    r3.x = v5.z;
    // 170: mov r3.y, v7.z
    r3.y = v7.z;
    // 171: mov r3.z, v6.z
    r3.z = v6.z;
    // 172: dp3 r2.z, r3.xyzx, r1.xyzx
    r2.z = dot(r3.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 173: dp3 r0.w, r2.xyzx, r2.xyzx
    let t102 = dot(r2.xyz, r2.xyz);
    r0i.w = bitcast<i32>(t102);
    // 174: rsq r0.w, r0.w
    let t103 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t103);
    // 175: mul r1.xyz, r0.w, r2.xyzx
    let t104 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz;
    r1i.x = bitcast<i32>(t104.x);
    r1i.y = bitcast<i32>(t104.y);
    r1i.z = bitcast<i32>(t104.z);
    // 176: add r2.xyz, -v2.xyzx, cb0[20].xyzx
    let t105 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r2.x = t105.x;
    r2.y = t105.y;
    r2.z = t105.z;
    // 177: dp3 r0.w, r2.xyzx, r2.xyzx
    let t106 = dot(r2.xyz, r2.xyz);
    r0i.w = bitcast<i32>(t106);
    // 178: rsq r0.w, r0.w
    let t107 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t107);
    // 179: mul r2.xyz, r0.w, r2.xyzx
    let t108 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz;
    r2.x = t108.x;
    r2.y = t108.y;
    r2.z = t108.z;
    // 180: eq r0.w, cb0[24].w, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 181: movc r3.x, r0.w, r2.x, cb0[64].z
    r3.x = select(ac_view_col(0).z, r2.x, (r0i.w != i32(0i)));
    // 182: movc r3.y, r0.w, r2.y, cb0[65].z
    r3.y = select(ac_view_col(1).z, r2.y, (r0i.w != i32(0i)));
    // 183: movc r3.z, r0.w, r2.z, cb0[66].z
    r3.z = select(ac_view_col(2).z, r2.z, (r0i.w != i32(0i)));
    // 184: add r2.xyz, r3.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t109 = r3.xyz + vec3<f32>(0.0, 0.36, -0.03);
    r2.x = t109.x;
    r2.y = t109.y;
    r2.z = t109.z;
    // 185: dp3 r0.w, r2.xyzx, r2.xyzx
    let t110 = dot(r2.xyz, r2.xyz);
    r0i.w = bitcast<i32>(t110);
    // 186: rsq r0.w, r0.w
    let t111 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t111);
    // 187: mul r2.xyz, r0.w, r2.xyzx
    let t112 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz;
    r2.x = t112.x;
    r2.y = t112.y;
    r2.z = t112.z;
    // 188: dp3 r0.w, r2.xyzx, r1.xyzx
    let t113 = dot(r2.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t113);
    // 189: add r0.w, r0.w, l(1.00000000e+00)
    let t114 = bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t114);
    // 190: mad_sat r0.w, r0.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t115 = saturate(bitcast<f32>(r0i.w) * -0.5 + 1.0);
    r0i.w = bitcast<i32>(t115);
    // 191: mul r0.w, r0.w, cb1[18].w
    let t116 = bitcast<f32>(r0i.w) * m.ext[18].w;
    r0i.w = bitcast<i32>(t116);
    // 192: mad r1.xy, v4.xyxx, cb1[15].xyxx, cb1[15].zwzz
    let t117 = v4.xy * m.ext[15].xy + m.ext[15].zw;
    r1i.x = bitcast<i32>(t117.x);
    r1i.y = bitcast<i32>(t117.y);
    // 193: sample_indexable(texture2d) r1.x, r1.xyxx, t1.zxyw, s1
    let t118 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).z;
    r1i.x = bitcast<i32>(t118);
    // 194: add r1.x, -r1.x, l(1.00000000e+00)
    let t119 = (-bitcast<f32>(r1i.x)) + 1.0;
    r1i.x = bitcast<i32>(t119);
    // 195: mul r0.w, r0.w, r1.x
    let t120 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t120);
    // 196: add r1.xyz, cb1[18].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t121 = m.ext[18].xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r1i.x = bitcast<i32>(t121.x);
    r1i.y = bitcast<i32>(t121.y);
    r1i.z = bitcast<i32>(t121.z);
    // 197: mad r1.xyz, r0.w, r1.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t122 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t122.x);
    r1i.y = bitcast<i32>(t122.y);
    r1i.z = bitcast<i32>(t122.z);
    // 198: mul r2.xyz, r0.xyzx, r1.xyzx
    let t123 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r2.x = t123.x;
    r2.y = t123.y;
    r2.z = t123.z;
    // 199: mad r0.xyz, -r1.xyzx, r0.xyzx, cb1[21].xyzx
    let t124 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + m.ext[21].xyz;
    r0i.x = bitcast<i32>(t124.x);
    r0i.y = bitcast<i32>(t124.y);
    r0i.z = bitcast<i32>(t124.z);
    // 200: mad r0.w, cb1[25].w, l(8.00000012e-01), l(2.00000003e-01)
    let t125 = m.color2.w * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t125);
    // 201: mad r0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t126 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r2.xyz;
    r0i.x = bitcast<i32>(t126.x);
    r0i.y = bitcast<i32>(t126.y);
    r0i.z = bitcast<i32>(t126.z);
    // 202: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t127 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t127.x);
    r0i.y = bitcast<i32>(t127.y);
    r0i.z = bitcast<i32>(t127.z);
    // 203: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t128 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0i.x = bitcast<i32>(t128.x);
    r0i.y = bitcast<i32>(t128.y);
    r0i.z = bitcast<i32>(t128.z);
    // 204: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t129 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1i.x = bitcast<i32>(t129.x);
    r1i.y = bitcast<i32>(t129.y);
    r1i.z = bitcast<i32>(t129.z);
    // 205: mul r2.xyz, r0.xyzx, r1.xyzx
    let t130 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r2.x = t130.x;
    r2.y = t130.y;
    r2.z = t130.z;
    // 206: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t131 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec4<f32>(0.0).xyz;
    r0i.x = bitcast<i32>(t131.x);
    r0i.y = bitcast<i32>(t131.y);
    r0i.z = bitcast<i32>(t131.z);
    // 207: mov_sat r0.w, cb0[58].x
    let t132 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t132);
    // 208: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t133 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r2.xyz;
    o0.x = t133.x;
    o0.y = t133.y;
    o0.z = t133.z;
    // 209: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t134 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t134.x;
    r0i.z = t134.y;
    // 210: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 211: mul r0.xyz, r0.xyzx, v1.xywx
    let t135 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t135.x);
    r0i.y = bitcast<i32>(t135.y);
    r0i.z = bitcast<i32>(t135.z);
    // 212: mul r0.w, r0.y, l(5.00000000e-01)
    let t136 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t136);
    // 213: add r0.xy, r0.z, r0.xwxx
    let t137 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t137.x);
    r0i.y = bitcast<i32>(t137.y);
    // 214: div r0.xy, r0.xyxx, v1.w
    let t138 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t138.x);
    r0i.y = bitcast<i32>(t138.y);
    // 215: mad r0.z, -r0.y, cb0[22].y, cb0[22].y
    let t139 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.z = bitcast<i32>(t139);
    // 216: mul r0.xy, r0.xyxx, cb0[22].xyxx
    let t140 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t140.x);
    r0i.y = bitcast<i32>(t140.y);
    // 217: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 218: movc r0.y, r0.w, r0.z, r0.y
    r0i.y = select(r0i.y, r0i.z, (r0i.w != i32(0i)));
    // 219: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t141 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t141.x);
    r0i.y = bitcast<i32>(t141.y);
    // 220: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 221: frc r0.y, |r0.y|
    let t142 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t142);
    // 222: movc r0.y, r0.z, r0.y, -r0.y
    let t143 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t143);
    // 223: mul r0.y, r0.y, l(4.00000000e+00)
    let t144 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t144);
    // 224: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 225: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 226: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 227: frc r0.x, |r0.x|
    let t145 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t145);
    // 228: movc r0.x, r0.z, r0.x, -r0.x
    let t146 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t146);
    // 229: mul r0.x, r0.x, l(4.00000000e+00)
    let t147 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t147);
    // 230: ftoi r0.x, r0.x
    r0i.x = i32(bitcast<f32>(r0i.x));
    // 231: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 232: mul r0.x, l(6.25000000e-02), icb[r0.x + 0].x
    let t148 = 0.0625 * ac_skin_head_line_icb[r0i.x + 0].x;
    r0i.x = bitcast<i32>(t148);
    // 233: mul r1.x, cb1[25].z, l(1.00001001e+00)
    let t149 = m.color2.z * 1.00001;
    r1i.x = bitcast<i32>(t149);
    // 234: mov_sat r1.x, r1.x
    let t150 = saturate(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t150);
    // 235: ge r0.x, r1.x, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r0i.x));
    // 236: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 237: add r0.y, v5.w, -cb0[21].y
    let t151 = v5.w + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r0i.y = bitcast<i32>(t151);
    // 238: add r0.y, r0.y, l(-5.00000000e+00)
    let t152 = bitcast<f32>(r0i.y) + -5.0;
    r0i.y = bitcast<i32>(t152);
    // 239: mul_sat r0.y, r0.y, l(1.00000001e-01)
    let t153 = saturate(bitcast<f32>(r0i.y) * 0.1);
    r0i.y = bitcast<i32>(t153);
    // 240: add r0.y, -r0.y, l(1.00000000e+00)
    let t154 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t154);
    // 241: min o0.w, r0.y, r0.x
    let t155 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    o0.w = t155;
    // 242: ret
    return o0;
}

// Its caster cuts nothing.
fn ac_cut(i: VsOut) {
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_skin_head_line(i, false, ac_main_shadow(i));
}
