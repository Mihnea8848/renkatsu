#!/usr/bin/env python3
# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
"""Turns the disassembled pixel programs of AiComi's character shaders into
WGSL, one instruction at a time, and writes the tables that say where each
material property sits in the uniform.

Input: a folder with, per program, `<name>.dxbc.asm` (the listing) and
`<name>.params.txt` (constant buffer members, texture slots and bindings of
that variant, from the shader object in the game's bundles), plus
`<shader>.props.txt` (the shader's property table).

    gen_aicomi_shaders.py <folder> <out folder for .wgsl> <out.rs>

Registers stay registers: `rN` holds floats and `rNi` the same register read
as integers (compare results, loop counters). Each component is followed
through the listing to know which of the two holds its value.
"""
import re
import struct
import sys

# Material textures a program reads, by the slot of the bind group they take
# (toon.wgsl's twelve). Textures not listed read as their Unity default.
SLOT_VARS = [
    "main_tex", "color_mask_tex", "detail_tex", "line_tex", "alpha_mask_tex", "over1_tex",
    "over2_tex", "over3_tex", "over4_tex", "over5_tex", "over6_tex", "over7_tex",
]

# The one texture that vertex programs alone read, which has a place of its
# own behind the slots where a program's slots are all taken.
VERTEX_TEX = "_Create_dent_texture"

# How the liquid spreads, the one texture of the skin and the clothes that no
# slot is left for: its place comes behind the vertex programs' one.
LIQUID_TEX = "_Texture2"

# Program, the function it becomes, its shader, and its textures by slot.
PROGRAMS = [
    {
        "file": "AC_skin_body.1.Forward.ps", "fn": "ac_skin_body", "shader": "AC/skin_body", "id": 96,
        "vertex": "dent_body",
        "caster": "AC_skin_body.Caster.ps",
        "slots": ["_Create_main_texture", "_Detail_mask_01", "_Detail_mask_02", "_Detail_mask_03", "_Normal_map",
                  "_Under_hair_texture", "_Nip", "_expressionmap", "_Create_dent_texture", "_Cloth_alpha",
                  "_Cloth_alpha_bot", "_liquidmask"],
        # o1 clip position, o2 world, o4 shadow coordinate, o5 uv0 and uv1,
        # o6 tangent, o7 normal, o8 bitangent, o9 colour, o10 object position.
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent",
                   9: "color", 10: "object", 11: "front"},
        "line": {"file": "AC_skin_body.0.ExtraPrePass.ps", "vertex": "line_body",
                 "inputs": {1: "clip", 2: "world", 3: "shadow", 5: "uv01", 6: "tangent_depth", 7: "normal",
                            8: "bitangent", 9: "color", 10: "object", 12: "front"}},
    },
    {
        "file": "AC_skin_head.1.Forward.ps", "fn": "ac_skin_head", "shader": "AC/skin_head", "id": 97,
        "slots": ["_Create_jm_main_skin_head", "_Detail_mask_01", "_Detail_mask_02", "_Normal_map", "_spmap",
                  "_expressionmap", "_Cheek_texture", "_Lip_texture", "_Nose_texture", "_Lip_line_texture"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent",
                   9: "uv32", 10: "light_object", 11: "object", 12: "front"},
        "line": {"file": "AC_skin_head.0.ExtraPrePass.ps", "vertex": "line_head",
                 "inputs": {1: "clip", 2: "world", 4: "uv01", 5: "tangent_depth", 6: "normal", 7: "bitangent",
                            8: "uv32"}},
    },
    {
        "file": "AC_cloth.1.Forward.ps", "fn": "ac_cloth", "shader": "AC/cloth", "id": 98,
        "vertex": "dent_cloth",
        "caster": "AC_cloth.Caster.ps",
        "slots": ["_Create_main_texture", "_ColorMask", "_Detail_mask_01", "_Detail_mask_02", "_Normal_map",
                  "_Mat_cap_01", "_Mat_cap_02", "_Mat_cap_03", "_Matcap_mask", "_Cloth_alpha", "_Cloth_alpha_bot",
                  "_liquidmask"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent", 9: "object", 10: "front"},
        "line": {"file": "AC_cloth.0.Outline.ps", "vertex": "line_cloth",
                 "inputs": {1: "clip", 2: "world", 3: "shadow", 5: "uv0_depth", 6: "tangent", 7: "normal",
                            8: "bitangent", 9: "object", 11: "uv1", 12: "front"}},
    },
    {
        "file": "AC_hair.0.Forward.ps", "fn": "ac_hair", "shader": "AC/hair", "id": 99,
        "slots": ["_md_01", "_Hair_color_mask", "_md_02", "_Highlight_texture"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "tangent", 6: "normal", 7: "bitangent", 8: "uv01",
                   9: "normal_unit", 10: "object", 11: "front"},
    },
    {
        "file": "AC_hair_outline.0.Forward.ps", "fn": "ac_hair_outline", "shader": "AC/hair_outline", "id": 100,
        "slots": ["_md_01", "_Hair_color_mask"],
        # v4 is the world normal: the program only takes its direction.
        "inputs": {1: "clip", 3: "shadow", 4: "normal", 5: "uv01"},
        "vertex": "line_hair",
    },
    {
        "file": "AC_eye.0.Forward.ps", "fn": "ac_eye", "shader": "AC/eye", "id": 101,
        "slots": ["_Shadow_mask", "_Grade_texture", "_Eye_mask", "_Pipil_texture", "_Highlight_texture_01",
                  "_Highlight_texture_02", "_Highlight_texture_03"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent", 9: "object", 10: "front"},
    },
    {
        "file": "AC_eyebrow.0.Forward.ps", "fn": "ac_eyebrow", "shader": "AC/eyebrow", "id": 102,
        "slots": ["_eyebrow_texture"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent", 9: "object", 10: "front"},
    },
    {
        "file": "AC_eyelash_up.0.Forward.ps", "fn": "ac_eyelash_up", "shader": "AC/eyelash_up", "id": 103,
        "slots": ["_Eyelash_up_texture", "_Eyelash_dw_texture"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent", 9: "object", 10: "front"},
    },
    {
        "file": "AC_eyelid.1.Forward.ps", "fn": "ac_eyelid", "shader": "AC/eyelid", "id": 104,
        "slots": ["_Eyelid_texture"],
        "inputs": {1: "clip", 4: "uv1_depth"},
        "covered": "multiply",
        "line": {"file": "AC_eyelid.0.ExtraPrePass.ps", "vertex": "line_none", "covered": True,
                 "inputs": {1: "clip", 4: "uv1"}},
    },
    {
        "file": "AC_nail.1.Forward.ps", "fn": "ac_nail", "shader": "AC/nail", "id": 105,
        "slots": ["_Main_texture", "_Main_color_mask", "_Normal", "_Paint_texture_01", "_Paint_texture_02",
                  "_Paint_texture_03", "_Mat_cap", "_Line_mask", "_Detail_mask"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent", 9: "object", 10: "front"},
        "line": {"file": "AC_nail.0.ExtraPrePass.ps", "vertex": "line_nail",
                 "inputs": {1: "clip", 2: "world", 3: "shadow", 5: "uv0_depth", 6: "tangent", 7: "normal",
                            8: "bitangent", 9: "object", 11: "front"}},
    },
    {
        "file": "AC_acs.1.Forward.ps", "fn": "ac_acs", "shader": "AC/acs", "id": 106,
        "caster": "AC_acs.Caster.ps",
        "slots": ["_Main_texture", "_Main_color_mask", "_Detail_mask_01", "_Detail_mask_02", "_Normal", "_Mat_cap_01",
                  "_Mat_cap_02", "_Mat_cap_03", "_Matcap_mask", "_PatternMask_01", "_PatternMask_02",
                  "_PatternMask_03"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent", 9: "object", 10: "front"},
        "line": {"file": "AC_acs.0.ExtraPrePass.ps", "vertex": "line_acs",
                 "inputs": {1: "clip", 4: "uv0_depth", 5: "tangent", 6: "normal", 7: "bitangent"}},
    },
    {
        # The variant of the accessories' own bundles (chara/ao_*), for the
        # materials that carry its keyword.
        "file": "AC_acs_t1.1.Forward.ps", "fn": "ac_acs_t1", "shader": "AC/acs", "id": 107,
        "caster": "AC_acs.Caster.ps",
        "keyword": "_SHADOWSETTINGSELECT_TYPE1_RECOMMENDED",
        "slots": ["_Main_texture", "_Main_color_mask", "_Detail_mask_01", "_Detail_mask_02", "_Normal", "_Mat_cap_01",
                  "_Mat_cap_02", "_Mat_cap_03", "_Matcap_mask", "_PatternMask_01", "_PatternMask_02",
                  "_PatternMask_03"],
        "inputs": {1: "clip", 2: "world", 4: "shadow", 5: "uv01", 6: "tangent", 7: "normal", 8: "bitangent", 9: "object", 10: "front"},
        "line": {"file": "AC_acs_t1.0.ExtraPrePass.ps", "vertex": "line_acs",
                 "inputs": {1: "clip", 4: "uv0_depth", 5: "tangent", 6: "normal", 7: "bitangent"}},
    },
]

# The other keyword variants the game's own items use, each a program of its
# own that differs from a listed one in its pixel program only: name, the
# entry it is like, its shader, number and keywords.
TYPE1 = "_SHADOWSETTINGSELECT_TYPE1_RECOMMENDED"
NUMERICAL = "_SHADOWSETTINGSELECT_NUMERICAL_SETTINGS"
GLOW, EMIT = "_EMISSIONTYPE_COLORBASE", "_EMISSIONTYPE_EMISSIONCOLOR"
WORLD = "_SWITCHI1_WORLD"
VARIANTS = [
    ("cloth_t", "ac_cloth", "AC/cloth", 108, TYPE1),
    ("cloth_glow", "ac_cloth", "AC/cloth", 109, GLOW),
    ("cloth_glow_t", "ac_cloth", "AC/cloth", 110, f"{GLOW} {TYPE1}"),
    ("cloth_mix", "ac_cloth", "AC/cloth", 111, "_BACKFACEBLEND_MIX"),
    ("cloth_mul", "ac_cloth", "AC/cloth", 112, "_BACKFACEBLEND_MULTIPLY"),
    ("cloth_alpha", "ac_cloth", "AC/cloth_alpha", 113, ""),
    ("cloth_alpha_t", "ac_cloth", "AC/cloth_alpha", 114, TYPE1),
    ("acs_glow", "ac_acs", "AC/acs", 115, GLOW),
    ("acs_glow_t", "ac_acs", "AC/acs", 116, f"{GLOW} {TYPE1}"),
    ("acs_emit_t", "ac_acs", "AC/acs", 117, f"{EMIT} {TYPE1}"),
    ("acs_alpha", "ac_acs", "AC/acs_alpha", 118, ""),
    ("acs_alpha_t", "ac_acs", "AC/acs_alpha", 119, TYPE1),
    ("acs_alpha_glow", "ac_acs", "AC/acs_alpha", 120, GLOW),
    ("acs_alpha_glow_t", "ac_acs", "AC/acs_alpha", 121, f"{GLOW} {TYPE1}"),
    ("acs_alpha_emit_t", "ac_acs", "AC/acs_alpha", 122, f"{EMIT} {TYPE1}"),
    ("hair_world", "ac_hair", "AC/hair", 123, WORLD),
    ("hair_n", "ac_hair", "AC/hair", 124, NUMERICAL),
    ("hair_world_n", "ac_hair", "AC/hair", 125, f"{WORLD} {NUMERICAL}"),
]


def variant(name, like, shader, number, keywords):
    base = next(p for p in PROGRAMS if p["fn"] == like)
    prog = dict(base, file=base["file"].replace(like.replace("ac_", "AC_"), f"AC_{name}"), fn=f"ac_{name}",
                shader=shader, id=number, keyword=keywords)
    if "line" in base:
        line = f"AC_{name}.0.{'Outline' if shader == 'AC/cloth' else 'ExtraPrePass'}.ps"
        prog["line"] = dict(base["line"], file=line)
    if "caster" in base:
        prog["caster"] = f"{shader.replace('/', '_')}.Caster.ps"
    if GLOW in keywords or EMIT in keywords:
        # A glowing accessory reads one texture more than there are slots.
        # None of the game's has a third pattern, which only shows once
        # someone picks one.
        prog["slots"] = ["_AnimationMask" if s == "_PatternMask_03" else s for s in prog["slots"]]
    return prog


PROGRAMS += [variant(*v) for v in VARIANTS]

# The cloth shaders of the developer's older games, which item mods bring
# along in their bundles.
LIF_INPUTS = {1: "world", 2: "shadow", 3: "uv01", 4: "tangent", 5: "normal", 6: "bitangent", 8: "screen", 9: "front"}
PROGRAMS += [
    {
        "file": "LIF_lif_main_cloth.1.Forward.ps", "fn": "lif_cloth", "shader": "LIF/lif_main_cloth", "id": 126,
        "caster": "LIF_lif_main_cloth.2.ShadowCaster.ps",
        "caster_inputs": {1: "world", 2: "screen", 3: "uv01", 4: "tangent", 5: "normal", 6: "bitangent"},
        "slots": ["_Create_main_texture", "_Main_color_mask", "_Detail_mask_01", "_Detail_mask_02", "_Normal_map",
                  "_Cloth_alpha", "_Cloth_alpha_bot", "_liquidmask"],
        "inputs": LIF_INPUTS,
        "line": {"file": "LIF_lif_main_cloth.0.ExtraPrePass.ps", "vertex": "line_lif",
                 "inputs": {1: "world", 2: "uv01", 3: "tangent", 4: "normal", 5: "bitangent", 6: "screen"}},
    },
    {
        "file": "LIF_lif_main_cloth_socks.1.Forward.ps", "fn": "lif_socks", "shader": "LIF/lif_main_cloth_socks",
        "id": 127, "vertex": "dent_cloth",
        "caster": "LIF_lif_main_cloth_socks.2.ShadowCaster.ps",
        "caster_inputs": {1: "screen", 2: "uv01"},
        "slots": ["_Create_main_texture", "_Main_color_mask", "_Detail_mask_01", "_Detail_mask_02", "_Normal_map",
                  "_Mat_cap_01", "_Mat_cap_02", "_Mat_cap_03", "_Matcap_mask", "_Cloth_alpha", "_Cloth_alpha_bot",
                  "_Create_dent_texture"],
        "inputs": LIF_INPUTS,
        "line": {"file": "LIF_lif_main_cloth_socks.0.ExtraPrePass.ps", "vertex": "line_lif_socks",
                 "inputs": LIF_INPUTS},
    },
]

# The tears and the gag eyes of the head.
PROGRAMS += [
    {
        "file": "AC_sub_namida.0.Forward.ps", "fn": "ac_tears", "shader": "AC/sub/namida", "id": 128,
        "slots": ["_Mat_cap_01"],
        "inputs": {2: "world", 3: "shadow", 5: "normal", 7: "object_normal", 8: "front"},
    },
    {
        "file": "AC_sub_texture_animation.0.Forward.ps", "fn": "ac_gag_eye", "shader": "AC/sub/texture_animation",
        "id": 129,
        "slots": ["_MainTex", "_Texture2"],
        "inputs": {2: "world", 3: "tangent", 4: "normal", 5: "bitangent", 6: "uv01", 7: "color"},
    },
]

# What the shadow caster programs get from their vertex programs.
CASTER_INPUTS = {1: "clip", 2: "uv01", 3: "tangent", 4: "normal", 5: "bitangent"}

# The forward vertex programs all hand over the same values; which output
# each is differs. Found by reading each vertex program's outputs.
STANDARD_INPUT_EXPR = {
    "clip": "ac_clip(i)",
    "world": "vec4<f32>(i.world, 1.0)",
    "shadow": "AC_SHADOW_COORD",
    "uv01": "vec4<f32>(i.uv0, i.uv1)",
    "uv32": "vec4<f32>(i.uv3, i.uv2)",
    "light_object": "vec4<f32>(ac_light_object(), 0.0)",
    "normal_unit": "vec4<f32>(normalize(i.normal), 0.0)",
    "tangent": "vec4<f32>(i.tangent, 0.0)",
    "normal": "vec4<f32>(i.normal, 0.0)",
    # The mesh's own normal: the tears light it as if it were the world's.
    "object_normal": "vec4<f32>(object_normal(i.normal), 0.0)",
    "bitangent": "vec4<f32>(i.bitangent, 0.0)",
    "color": "i.color",
    "object": "vec4<f32>(object_position(i.world), 1.0)",
    # ComputeScreenPos: the place in the picture, 0 to 1.
    "screen": "vec4<f32>(i.clip.xy / g.screen.xy, 0.0, 1.0)",
    # The line passes carry the view depth beside the tangent or the uv.
    "tangent_depth": "vec4<f32>(i.tangent, ac_view_depth(i))",
    "uv0_depth": "vec4<f32>(i.uv0, ac_view_depth(i), 0.0)",
    "uv1": "vec4<f32>(i.uv1, 0.0, 0.0)",
    "uv1_depth": "vec4<f32>(i.uv1, ac_view_depth(i), 0.0)",
}

# The vertex programs of the line passes (and of AC/hair_outline's forward
# pass), ported by hand from their listings: each pushes the vertex along
# its normal. `reach` is the clip w, at most 0.35, so lines stop growing
# with distance past 35 cm. P gives a material property, T a texture sample.
def line_body(P, T):
    return f"""    let st = {P('_expressionmap_ST')};
    var w = ({T('_expressionmap', 'v.uv0 * st.xy + st.zw')}.a - 0.5) * 1.4 + 0.30000001;
    let sd = {P('_Detail_mask_01_ST')};
    w = w * ((1.0 - {T('_Detail_mask_01', 'v.uv0 * sd.xy + sd.zw')}.r) * {P('_Line_width')}) * 0.0080000004 * reach;
    let d = {T('_Create_dent_texture', 'v.uv0')}.r * {P('_Dent_power')};
    w = d * (d * -0.006 - w) + w;
    return v.pos + v.normal * w;"""


def line_head(P, T):
    return f"""    let sd = {P('_Detail_mask_01_ST')};
    let k = {T('_Detail_mask_01', 'v.uv0 * sd.xy + sd.zw')}.r;
    var w = min(saturate(k * -1.2000001 + 1.0), (1.0 - k) * ({P('_Line_width')} * 0.006));
    w = min(max(w, 0.0), 0.006);
    return v.pos + v.normal * w * reach;"""


def line_nail(P, T):
    return f"""    let sd = {P('_Detail_mask_ST')};
    let w = (1.0 - {T('_Detail_mask', 'v.uv0 * sd.xy + sd.zw')}.b) * {P('_Line_width')} * 0.014;
    return v.pos + v.normal * w * reach;"""


def line_acs(P, T):
    # The program divides the normal by the object's scale, so the width
    # is the same whatever the accessory's size.
    return f"""    let sd = {P('_Detail_mask_02_ST')};
    let lw = {P('_LineWidthS')} * {P('_Line_width')} * {P('_LineWidthSS')};
    let w = (1.0 - {T('_Detail_mask_02', 'v.uv0 * sd.xy + sd.zw')}.b) * lw * 0.006;
    return v.pos + v.normal * w * reach;"""


def line_cloth(P, T):
    return f"""    let sn = {P('_Create_dent_texture_ST')};
    let x = {T('_Create_dent_texture', 'v.uv1 * sn.xy + sn.zw')}.r * {P('_Dent_power')} * -0.006;
    var y = min(max(x, -1.0), 0.0);
    let lw = {P('_LineWidthS')} * {P('_Line_width')};
    let sm = {P('_Create_main_texture_ST')};
    let z = (1.0 - {T('_Detail_mask_02', 'v.uv0 * sm.xy + sm.zw')}.b) * lw * 0.003 + 0.5;
    let k = (lw * -3.0 + 4.0) * -y;
    y = k * (y * 0.5 - z) + z;
    y = min(max(y * 2.0 - 1.0, -1.0), 1.0);
    return v.pos + v.normal * (y * reach + x);"""


def line_lif(P, T):
    # The width is read where the parallax puts the surface.
    return f"""    let sd = {P('_Detail_mask_01_ST')};
    let h = saturate((1.0 - {T('_Detail_mask_01', 'v.uv0 * sd.xy + sd.zw')}.g) * 3.0 - 2.5);
    let hight = {P('_Hight')};
    let to_eye = normalize(g.eye.xyz - v.pos);
    let bitangent = cross(v.normal, v.tangent.xyz) * v.tangent.w;
    let view = normalize(vec3<f32>(dot(v.tangent.xyz, to_eye), dot(bitangent, to_eye), dot(v.normal, to_eye)));
    let uv = v.uv0 + view.xy / (view.z + 0.42) * (h * hight - hight * 0.5);
    let w = (1.0 - {T('_Detail_mask_02', 'uv')}.b) * {P('_Line_width')} * 0.007;
    return v.pos + v.normal * w * reach;"""


def dent_cloth(P, T):
    # Where the hem of the socks presses in.
    return f"""    let sn = {P('_Create_dent_texture_ST')};
    let x = {T('_Create_dent_texture', 'v.uv1 * sn.xy + sn.zw')}.r * {P('_Dent_power')} * -0.006;
    return v.pos + v.normal * min(max(x, -1.0), 0.0);"""


def dent_body(P, T):
    return f"""    let x = {T('_Create_dent_texture', 'v.uv0')}.r * {P('_Dent_power')} * -0.006;
    return v.pos + v.normal * min(max(x, -1.0), 0.0);"""


def line_lif_socks(P, T):
    return f"""    let sd = {P('_Detail_mask_02_ST')};
    let sn = {P('_Create_dent_texture_ST')};
    let lw = {P('_Line_width')};
    let z = (1.0 - {T('_Detail_mask_02', 'v.uv0 * sd.xy + sd.zw')}.b) * lw * 0.0035 + 0.5;
    let d = {T('_Create_dent_texture', 'v.uv1 * sn.xy + sn.zw')}.r * {P('_Dent_power')};
    let x = d * -0.006;
    var y = min(max(x, -1.0), 0.0);
    let k = -y * (lw * -3.0 + 4.0);
    y = k * (y * 0.5 - z) + z;
    y = min(max(y * 2.0 - 1.0, -1.0), 1.0);
    return v.pos + v.normal * (y * reach + x * d);"""


def line_none(P, T):
    return "    return v.pos;"


def line_hair(P, T):
    return f"""    let sd = {P('_md_01_ST')};
    var lw = {P('_Line_width')};
    if (lw == 0.0) {{ lw = 1.0; }}
    let w = (1.0 - {T('_md_01', 'v.uv0 * sd.xy + sd.zw')}.b) * lw * 0.0049999999;
    return v.pos + v.normal * w * reach;"""

# Where the uniform keeps UnityPerMaterial's vectors: the first 24 in
# `ext`, the next ones in the named fields.
EXTRA_FIELDS = ["color1", "color2", "color3", "shadow", "over1", "over2", "over3"]

# Engine values by name. Unknown names read as zero and are reported.
GLOBALS = {
    "_MainLightPosition": "vec4<f32>(g.light_dir.xyz, 0.0)",
    "_MainLightColor": "ac_light_color()",
    "_WorldSpaceCameraPos": "vec4<f32>(g.eye.xyz, 0.0)",
    # The sweat drops and the glowing materials that move read the clock.
    "_TimeParameters": "vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0)",
    "_Time": "(g.screen.z * vec4<f32>(0.05, 1.0, 2.0, 3.0))",
    "_ScreenParams": "vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y)",
    "_ScaledScreenParams": "vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y)",
    "_ProjectionParams": "vec4<f32>(1.0, 0.01, 1000.0, 0.001)",
    # A perspective camera.
    "unity_OrthoParams": "vec4<f32>(0.0)",
    "_AdditionalLightsCount": "vec4<f32>(8.0, 0.0, 0.0, 0.0)",
    "unity_LightData": "vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0)",
    "unity_LightIndices": "vec4<f32>(0.0)",
    "unity_RenderingLayer": "vec4<f32>(1.0)",
    "unity_WorldTransformParams": "vec4<f32>(0.0, 0.0, 0.0, 1.0)",
    "_MainLightShadowParams": "vec4<f32>(1.0, 0.0, 0.0, 0.0)",
    "_GlossyEnvironmentColor": "vec4<f32>(0.0)",
}
# UnityPerDraw by vector index (the same in every program).
PER_DRAW = {
    4: "ac_world_to_object(0)", 5: "ac_world_to_object(1)", 6: "ac_world_to_object(2)", 7: "ac_world_to_object(3)",
    0: "ac_object_to_world(0)", 1: "ac_object_to_world(1)", 2: "ac_object_to_world(2)", 3: "ac_object_to_world(3)",
    9: "vec4<f32>(0.0, 0.0, 0.0, 1.0)",
    10: "vec4<f32>(1.0)",
    11: "vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0)",
    25: "ac_sh(0)", 26: "ac_sh(1)", 27: "ac_sh(2)", 28: "ac_sh(3)", 29: "ac_sh(4)", 30: "ac_sh(5)", 31: "ac_sh(6)",
}
MATRIX_ROWS = {"unity_MatrixV": "ac_view_col", "unity_MatrixVP": "ac_view_proj_col"}

# What an unbound texture reads as, from the engine's code that fills these
# textures (UnityPlayer.dll, the function that names "UnityNormalMap" and the
# rest). Black and red have no alpha: an accessory with no pattern mask shows
# none of its pattern. The normal map is 7F 7F FF FF; its alpha matters, as
# the shaders multiply x by it. Grey is 7F in sRGB, linear grey the same byte
# read as it is.
_MID = "0.49803922"
_GREY = f"vec4<f32>(0.21223076, 0.21223076, 0.21223076, {_MID})"
DEFAULT_TEX = {"white": "vec4<f32>(1.0)", "black": "vec4<f32>(0.0)", "gray": _GREY, "grey": _GREY,
               "bump": f"vec4<f32>({_MID}, {_MID}, 1.0, 1.0)", "": "vec4<f32>(1.0)",
               "linearGrey": f"vec4<f32>({_MID})", "linearGray": f"vec4<f32>({_MID})",
               "red": "vec4<f32>(1.0, 0.0, 0.0, 0.0)"}

COMP = "xyzw"


def f32_lit(text):
    v = float(text)
    if v != v or v in (float("inf"), float("-inf")):
        bits = struct.unpack("<I", struct.pack("<f", v))[0]
        return f"bitcast<f32>(0x{bits:08x}u)"
    s = repr(struct.unpack("<f", struct.pack("<f", v))[0])
    v32 = struct.unpack("<f", struct.pack("<f", v))[0]
    # Shortest text that reads back as the same 32 bit float.
    for digits in range(1, 10):
        s = f"{v32:.{digits}g}"
        if struct.unpack("<f", struct.pack("<f", float(s)))[0] == v32:
            break
    if "e" in s or "." not in s:
        s = repr(float(s))
        if "e" in s:
            mant, exp = s.split("e")
            if "." not in mant:
                mant += ".0"
            s = f"{mant}e{int(exp)}"
    return s


def int_lit(text):
    v = int(text, 16) if text.startswith("0x") else int(text)
    v &= 0xFFFFFFFF
    if v >= 0x80000000:
        v -= 1 << 32
    if v == -(1 << 31):
        return "(-2147483647i - 1i)"
    return f"{v}i"


def split_args(rest):
    """Operands of an instruction, split at the commas outside brackets."""
    args, depth, cur = [], 0, ""
    for ch in rest:
        if ch == "(":
            depth += 1
        if ch == ")":
            depth -= 1
        if ch == "," and depth == 0:
            args.append(cur)
            cur = ""
        else:
            cur += ch
    if cur.strip():
        args.append(cur)
    return args


class Operand:
    def __init__(self, text):
        t = text.strip()
        self.neg = False
        self.abs = False
        if t.startswith("-"):
            self.neg = True
            t = t[1:]
        if t.startswith("|") and t.endswith("|"):
            self.abs = True
            t = t[1:-1]
        self.text = t
        self.kind = None
        self.swz = None
        if t.startswith("l("):
            self.kind = "lit"
            self.vals = [x.strip() for x in t[2:-1].split(",")]
            return
        m = re.fullmatch(r"([a-zA-Z]+)(\d*)(?:\[(.+?)\])?(?:\.([xyzw]+))?", t)
        if not m:
            raise ValueError(f"operand {text!r}")
        self.kind, num, index, swz = m.groups()
        self.num = int(num) if num else None
        self.index = index
        self.swz = swz


class Gen:
    def __init__(self, prog, folder):
        self.p = prog
        self.fn = prog["fn"]
        base = f"{folder}/{prog['file']}"
        self.lines = [l.rstrip("\n") for l in open(base + ".dxbc.asm")]
        self.cb_names = {}
        self.cb_members = {}
        self.tex = {}
        self.warn = set()
        cur = None
        for l in open(base + ".params.txt"):
            w = l.split()
            if not w:
                continue
            if w[0] == "CB":
                cur = w[1]
                self.cb_members.setdefault(cur, {})
            elif l.startswith("  ["):
                m = re.match(r"\s+\[(\d+)\]\.([xyzw]) (\S+) dim(\S+) arr(\S+)", l)
                self.cb_members[cur].setdefault(int(m.group(1)), []).append((COMP.index(m.group(2)), m.group(3), m.group(4)))
            elif w[0] in ("cbbind", "bcb"):
                self.cb_names[int(w[2])] = w[1]
            elif w[0] == "tex":
                self.tex[int(w[2][1:])] = w[1]
            elif w[0] == "btex":
                self.tex[int(w[2])] = w[1]
            elif w[0] == "bvec":
                off = int(w[3])
                self.cb_members.setdefault(w[1], {}).setdefault(off // 16, []).append((off % 16 // 4, w[2], "?"))
            elif w[0] == "global" and w[1] == "m_MatrixParams":
                pass
        self.props = {}
        for l in open(f"{folder}/{prog['shader'].replace('/', '_')}.props.txt"):
            if not l.startswith("PROP "):
                continue
            name, _desc, rest = [x.strip() for x in l[5:].split("|", 2)]
            m = re.match(r"(\d+) \[(.*?)\] (\S*) ", rest + " ")
            self.props[name] = (int(m.group(1)), [float(x) for x in m.group(2).split(",")], m.group(3))
        self.types = {}
        self.out = []
        self.tmp = 0
        self.indent = 1
        self.maxreg = 0
        self.icb = []
        self.loops = 0
        self.ints = set()

    # --- typing -------------------------------------------------------
    # A register component that ever holds an integer (a compare result, a
    # counter) is kept in `rNi` for the whole program, floats in it as their
    # bits; every other one is a float in `rN`.
    def ty(self, reg, c):
        return "i" if (reg, c) in self.ints else "f"

    INT_OPS = {"lt", "ge", "eq", "ne", "ilt", "ige", "ieq", "ine", "ult", "uge", "and", "or", "xor", "not", "iadd",
               "imul", "imad", "ishl", "ushr", "umin", "ftoi", "ftou", "ubfe", "ibfe", "firstbit_lo"}

    def prescan(self, code):
        self.ints = set()
        parsed = []
        for _n, line in code:
            m = re.match(r"(\S+)\s*(.*)", line)
            op = m.group(1).split("_indexable")[0]
            if op.endswith("_sat"):
                op = op[:-4]
            args = split_args(m.group(2))
            if not args or not re.match(r"r\d+", args[0].strip()):
                continue
            dst = Operand(args[0])
            if dst.kind != "r":
                continue
            parsed.append((op, dst, [Operand(a) for a in args[1:] if a.strip() != "null"]))
        changed = True
        while changed:
            changed = False
            for op, dst, srcs in parsed:
                comps = dst.swz or "xyzw"
                pos = [COMP.index(c) for c in comps]
                for j, c in enumerate(comps):
                    if (dst.num, c) in self.ints:
                        continue
                    is_int = op in self.INT_OPS
                    if op in ("mov", "movc"):
                        for src in (srcs[-1:] if op == "mov" else srcs[-2:]):
                            if src.kind == "lit":
                                vals = src.vals if len(src.vals) > 1 else src.vals * 4
                                v = vals[pos[j]]
                                if not (("e" in v and not v.startswith("0x")) or "." in v) and int(v, 0) != 0:
                                    is_int = True
                            elif src.kind == "r":
                                sw = src.swz if len(src.swz) > 1 else src.swz * 4
                                if (src.num, sw[pos[j]]) in self.ints:
                                    is_int = True
                    if is_int:
                        self.ints.add((dst.num, c))
                        changed = True

    # --- constant buffers ---------------------------------------------
    def material_vec(self, k):
        if k < 24:
            return f"m.ext[{k}]"
        return "m." + EXTRA_FIELDS[k - 24]

    def cb_expr(self, op):
        name = self.cb_names.get(op.num, "?")
        if not op.index.isdigit():
            m = re.fullmatch(r"r(\d+)\.([xyzw]) \+ (\d+)", op.index)
            reg, c, base = int(m.group(1)), m.group(2), int(m.group(3))
            idx = self.read_int_comp(reg, c)
            if name == "UnityPerDraw":
                return f"ac_per_draw({idx} + {base})"
            if name == "AdditionalLights":
                return f"ac_add_light(i, {idx}, {base})"
            if name == "LightShadows":
                return f"ac_add_shadow({idx}, {base})"
            return "vec4<f32>(0.0)"
        k = int(op.index)
        if name == "UnityPerMaterial":
            return self.material_vec(k)
        if name == "UnityPerDraw" and k in PER_DRAW:
            members = self.cb_members.get(name, {}).get(k)
            return PER_DRAW[k]
        members = self.cb_members.get(name, {})
        if k in members:
            mname = members[k][0][1]
            if mname in GLOBALS:
                return GLOBALS[mname]
        # A row of a matrix.
        for base in sorted(members, reverse=True):
            mname = members[base][0][1]
            if base <= k < base + 4 and mname in MATRIX_ROWS:
                return f"{MATRIX_ROWS[mname]}({k - base})"
        if name in ("AdditionalLights", "LightShadows"):
            return "vec4<f32>(0.0)" if name == "AdditionalLights" else "AC_LIGHT_SHADOWS"
        self.warn.add(f"{self.fn}: unknown {name}[{k}] {members.get(k)}")
        return "vec4<f32>(0.0)"

    # --- reading ------------------------------------------------------
    def read_int_comp(self, reg, c):
        if self.ty(reg, c) == "i":
            return f"r{reg}i.{c}"
        return f"bitcast<i32>(r{reg}.{c})"

    def read_float_comp(self, reg, c):
        if self.ty(reg, c) == "f":
            return f"r{reg}.{c}"
        return f"bitcast<f32>(r{reg}i.{c})"

    def pick(self, op, positions, n_src=4):
        """Swizzle letters of `op` at the destination's positions."""
        s = op.swz
        if s is None:
            return None
        if len(s) == 1:
            return s * len(positions)
        return "".join(s[p] for p in positions)

    def src(self, op, positions, as_int=False):
        """The operand as a vector (or scalar) of the wanted components."""
        n = len(positions)
        vec = (f"vec{n}<i32>" if as_int else f"vec{n}<f32>") if n > 1 else ""
        if op.kind == "lit":
            vals = op.vals if len(op.vals) > 1 else op.vals * 4
            picked = [vals[p] for p in positions]
            parts = []
            for v in picked:
                is_float = "e" in v and not v.startswith("0x") or "." in v
                if as_int:
                    parts.append(int_lit(v) if not is_float else f"bitcast<i32>({f32_lit(v)})")
                else:
                    if is_float:
                        parts.append(f32_lit(v))
                    else:
                        iv = int(v, 16) if v.startswith("0x") else int(v)
                        fv = struct.unpack("<f", struct.pack("<I", iv & 0xFFFFFFFF))[0]
                        if iv == 0:
                            parts.append("0.0")
                        elif fv == fv and abs(fv) > 1e-30 and abs(fv) < 1e30:
                            parts.append(f32_lit(repr(fv)))
                        else:
                            parts.append(f"bitcast<f32>({int_lit(v)})")
            e = parts[0] if n == 1 else f"{vec}({', '.join(parts)})"
            return self.modify(op, e, as_int)
        swz = self.pick(op, positions)
        if op.kind == "r":
            want = "i" if as_int else "f"
            kinds = [self.ty(op.num, c) for c in swz]
            if all(k == want for k in kinds):
                e = f"r{op.num}{'i' if as_int else ''}.{swz}"
            else:
                read = self.read_int_comp if as_int else self.read_float_comp
                parts = [read(op.num, c) for c in swz]
                e = parts[0] if n == 1 else f"{vec}({', '.join(parts)})"
            return self.modify(op, e, as_int)
        if op.kind == "v" and self.p["inputs"].get(op.num) == "front":
            e = "select(0i, -1i, front)"
            if n > 1:
                e = f"vec{n}<i32>({e})"
            if not as_int:
                e = f"bitcast<{vec or 'f32'}>({e})"
            return e
        if op.kind == "v":
            e = f"v{op.num}.{swz}"
        elif op.kind == "cb":
            e = f"{self.cb_expr(op)}.{swz}"
        elif op.kind == "icb":
            m = re.fullmatch(r"r(\d+)\.([xyzw]) \+ (\d+)", op.index)
            idx = self.read_int_comp(int(m.group(1)), m.group(2))
            e = f"{self.fn}_icb[{idx} + {m.group(3)}].{swz}"
            if as_int:
                e = f"bitcast<{vec or 'i32'}>({e})"
            return self.modify(op, e, as_int)
        else:
            raise ValueError(op.text)
        if as_int:
            e = f"bitcast<{vec or 'i32'}>({e})"
        return self.modify(op, e, as_int)

    def modify(self, op, e, as_int):
        if op.abs:
            e = f"abs({e})"
        if op.neg:
            e = f"(-{e})"
        return e

    # --- writing ------------------------------------------------------
    def emit(self, text):
        self.out.append("    " * self.indent + text)

    def store(self, dst, expr, t="f"):
        """Writes `expr` (a vector of as many values as the mask) to dst."""
        if dst.kind == "o":
            comps = dst.swz or "xyzw"
            if t == "i":
                expr = f"bitcast<{'vec%d<f32>' % len(comps) if len(comps) > 1 else 'f32'}>({expr})"
            if len(comps) == 4:
                self.emit(f"o{dst.num} = {expr};")
            else:
                self.tmp += 1
                self.emit(f"let t{self.tmp} = {expr};")
                for j, c in enumerate(comps):
                    self.emit(f"o{dst.num}.{c} = t{self.tmp}{'.' + COMP[j] if len(comps) > 1 else ''};")
            return
        reg = dst.num
        self.maxreg = max(self.maxreg, reg)
        comps = dst.swz or "xyzw"
        kinds = [self.ty(reg, c) for c in comps]
        scalar = len(comps) == 1
        if all(k == t for k in kinds):
            var = f"r{reg}{'i' if t == 'i' else ''}"
            if comps == "xyzw":
                self.emit(f"{var} = {expr};")
            elif scalar:
                self.emit(f"{var}.{comps} = {expr};")
            else:
                self.tmp += 1
                self.emit(f"let t{self.tmp} = {expr};")
                for j, c in enumerate(comps):
                    self.emit(f"{var}.{c} = t{self.tmp}.{COMP[j]};")
            return
        self.tmp += 1
        self.emit(f"let t{self.tmp} = {expr};")
        for j, c in enumerate(comps):
            e = f"t{self.tmp}" if scalar else f"t{self.tmp}.{COMP[j]}"
            if kinds[j] == "i":
                self.emit(f"r{reg}i.{c} = {e if t == 'i' else f'bitcast<i32>({e})'};")
            else:
                self.emit(f"r{reg}.{c} = {e if t == 'f' else f'bitcast<f32>({e})'};")

    def dst_int(self, dst):
        """Whether any component the instruction writes is kept as bits."""
        return dst.kind == "r" and any(self.ty(dst.num, c) == "i" for c in (dst.swz or "xyzw"))

    def positions(self, dst):
        return [COMP.index(c) for c in (dst.swz or "xyzw")]

    def sat(self, e, sat):
        return f"saturate({e})" if sat else e

    def tex_sample(self, ops, kind):
        dst, uv, tex, _samp = ops[:4]
        pos = self.positions(dst)
        name = self.tex.get(tex.num, "?")
        tswz = tex.swz * len(pos) if len(tex.swz) == 1 else "".join(tex.swz[p] for p in pos)
        uv_e = self.src(uv, [0, 1])
        if kind == "c":
            if name == "_MainLightShadowmapTexture":
                e = "ac_shadow"
            else:
                e = "1.0"
            self.store(dst, e if len(pos) == 1 else f"vec{len(pos)}<f32>({e})")
            return
        if name == "_Lamp":
            if kind == "plain":
                call = f"textureSampleLevel(lamp_tex, ramp_samp, {uv_e}, 0.0)"
            else:
                call = f"textureSampleLevel(lamp_tex, ramp_samp, {uv_e}, 0.0)"
        elif name in self.p["slots"] or name == LIQUID_TEX:
            slot = self.p["slots"].index(name) if name in self.p["slots"] else len(SLOT_VARS) + 1
            var = (SLOT_VARS + ["vertex_tex", "liquid_tex"])[slot]
            default = DEFAULT_TEX.get(self.props.get(name, (0, [0, 0, 0, 0], "white"))[2], "vec4<f32>(1.0)")
            head = f"{var}, {slot}u, {uv_e}, {default}"
            if kind == "plain":
                call = f"ac_sample({head})"
            elif kind == "bias":
                call = f"ac_sample_bias({head}, {self.src(ops[4], [0])})"
            else:
                call = f"ac_sample_level({head}, {self.src(ops[4], [0])})"
        else:
            default = self.props.get(name, (0, [0, 0, 0, 0], "white"))[2]
            call = DEFAULT_TEX.get(default, "vec4<f32>(1.0)")
            self.warn.add(f"{self.fn}: texture {name} reads as its default ({default})")
        self.store(dst, f"{call}.{tswz}")

    def run(self):
        in_icb = False
        n = 0
        code = []
        for raw in self.lines:
            line = raw.strip()
            if not line or line.startswith("//"):
                continue
            n += 1
            if line.startswith("dcl_immediateConstantBuffer"):
                in_icb = True
                continue
            if in_icb:
                if line.startswith("}"):
                    in_icb = False
                else:
                    self.icb.append(re.findall(r"0x[0-9a-f]+", line))
                continue
            if line.startswith(("dcl_", "ps_", "vs_")):
                continue
            code.append((n, line))
        self.prescan(code)
        normal_at = self.shine_normal(code)
        for n, line in code:
            self.instr(line, n)
            if n == normal_at:
                normal = Operand(split_args(line.split(None, 1)[1])[2])
                self.emit(f"arp.n = {self.src(normal, [0, 1, 2])};")
        return self.finish()

    def shine_normal(self, code):
        """The instruction whose third operand is the surface's normal: the
        dot product under the wet highlight, `(n.h - 0.95) * 3`. wet.wgsl
        reads that normal."""
        if self.fn.endswith(("_line", "_cut")) or not self.fn.startswith(("ac_cloth", "ac_hair", "ac_skin")):
            return None
        for at, (_, line) in enumerate(code):
            m = re.match(r"add r\d+\.\w, (r\d+\.\w), l\(-9.49999988e-01\)", line)
            if m:
                return next(n for n, l in reversed(code[:at]) if l.startswith(f"dp3 {m[1]},"))
        return None

    def instr(self, line, n):
        m = re.match(r"(\S+)\s*(.*)", line)
        op, rest = m.group(1), m.group(2)
        args = split_args(rest)
        self.emit(f"// {n}: {line}")
        op = op.replace("_indexable(texture2d)(float,float,float,float)", "").replace("_indexable(texture2d)", "")
        if op == "loop":
            # No loop of these programs runs this often (three steps a side
            # for the drops, one per light); the count only keeps a mistake
            # from holding the graphics card.
            self.loops += 1
            self.emit(f"var guard{self.loops} = 0i;")
            self.emit("loop {")
            self.indent += 1
            self.emit(f"guard{self.loops} += 1i;")
            self.emit(f"if (guard{self.loops} > 16i) {{ break; }}")
            return
        if op == "endloop":
            self.indent -= 1
            self.emit("}")
            return
        if op in ("else",):
            self.indent -= 1
            self.emit("} else {")
            self.indent += 1
            return
        if op == "endif":
            self.indent -= 1
            self.emit("}")
            return
        if op == "ret":
            self.emit("return o0;")
            return
        if op == "break":
            self.emit("break;")
            return
        if args and args[0].strip() == "oDepth":
            # The depth the rasteriser already has (`mov oDepth, v0.z`).
            if op != "mov" or args[1].strip() != "v0.z":
                self.warn.add(f"{self.fn}: depth output {line.strip()}")
            return
        ops = [Operand(a) for a in args if a.strip() != "null"]
        raw_ops = [a.strip() for a in args]
        if op in ("if_nz", "if_z", "breakp_nz", "breakp_z", "breakc_nz", "breakc_z", "discard_nz", "discard_z"):
            cond = self.src(ops[0], [0], as_int=True)
            test = "!=" if op.endswith("_nz") else "=="
            if op.startswith("if"):
                self.emit(f"if ({cond} {test} 0i) {{")
                self.indent += 1
            elif op.startswith("break"):
                self.emit(f"if ({cond} {test} 0i) {{ break; }}")
            else:
                self.emit(f"if ({cond} {test} 0i) {{ discard; }}")
            return
        sat = op.endswith("_sat")
        if sat:
            op = op[:-4]
        if op.startswith("sample"):
            kind = {"sample": "plain", "sample_l": "level", "sample_b": "bias", "sample_c_lz": "c", "sample_c": "c"}[op]
            self.tex_sample(ops, kind)
            return
        if op == "sincos":
            # sincos sin_dst, cos_dst, src; either may be null.
            a = raw_ops
            source = Operand(a[2])
            # Both read the source before either is written: the sine often
            # goes to the register the angle came from.
            writes = []
            for which, fnname in ((0, "sin"), (1, "cos")):
                if a[which] == "null":
                    continue
                dst = Operand(a[which])
                pos = self.positions(dst)
                name = f"sc{n}_{fnname}"
                self.emit(f"let {name} = {fnname}({self.src(source, pos)});")
                writes.append((dst, name))
            for dst, name in writes:
                self.store(dst, name)
            return
        dst = ops[0]
        pos = self.positions(dst)
        nv = len(pos)
        vf = f"vec{nv}<f32>" if nv > 1 else "f32"
        vi = f"vec{nv}<i32>" if nv > 1 else "i32"
        vu = f"vec{nv}<u32>" if nv > 1 else "u32"
        S = lambda k: self.src(ops[k], pos)
        I = lambda k: self.src(ops[k], pos, as_int=True)
        U = lambda k: f"bitcast<{vu}>({self.src(ops[k], pos, as_int=True)})"
        mask = lambda cond: f"select({vi}(0i), {vi}(-1i), {cond})"
        # A negated or absolute operand of a move is a float.
        plain = lambda *ks: not any(ops[k].neg or ops[k].abs for k in ks)
        if op == "mov":
            if self.dst_int(dst) and not sat and plain(1):
                self.store(dst, I(1), "i")
            else:
                self.store(dst, self.sat(S(1), sat))
        elif op == "movc":
            cond = f"({I(1)} != {vi}(0i))"
            if self.dst_int(dst) and not sat and plain(2, 3):
                self.store(dst, f"select({I(3)}, {I(2)}, {cond})", "i")
            else:
                self.store(dst, self.sat(f"select({S(3)}, {S(2)}, {cond})", sat))
        elif op in ("add", "mul", "div"):
            sym = {"add": "+", "mul": "*", "div": "/"}[op]
            self.store(dst, self.sat(f"{S(1)} {sym} {S(2)}", sat))
        elif op == "mad":
            self.store(dst, self.sat(f"{S(1)} * {S(2)} + {S(3)}", sat))
        elif op in ("max", "min"):
            # D3D returns the other operand when one is NaN; no NaN is
            # expected here.
            self.store(dst, self.sat(f"{op}({S(1)}, {S(2)})", sat))
        elif op in ("dp2", "dp3", "dp4"):
            k = int(op[2])
            a = self.src(ops[1], list(range(k)))
            b = self.src(ops[2], list(range(k)))
            e = self.sat(f"dot({a}, {b})", sat)
            self.store(dst, e if nv == 1 else f"{vf}({e})")
        elif op in ("rsq", "sqrt", "frc", "exp", "log", "round_ni", "round_pi", "round_z", "round_ne", "rcp",
                    "deriv_rtx", "deriv_rty", "deriv_rtx_coarse", "deriv_rty_coarse", "deriv_rtx_fine",
                    "deriv_rty_fine"):
            fnname = {"rsq": "inverseSqrt", "sqrt": "sqrt", "frc": "fract", "exp": "exp2", "log": "log2",
                      "round_ni": "floor", "round_pi": "ceil", "round_z": "trunc", "round_ne": "round",
                      "deriv_rtx": "dpdx", "deriv_rty": "dpdy", "deriv_rtx_coarse": "dpdxCoarse",
                      "deriv_rty_coarse": "dpdyCoarse", "deriv_rtx_fine": "dpdxFine", "deriv_rty_fine": "dpdyFine"}.get(op)
            if op == "rcp":
                self.store(dst, self.sat(f"1.0 / {S(1)}", sat))
            else:
                self.store(dst, self.sat(f"{fnname}({S(1)})", sat))
        elif op in ("lt", "ge", "eq", "ne"):
            sym = {"lt": "<", "ge": ">=", "eq": "==", "ne": "!="}[op]
            self.store(dst, mask(f"{S(1)} {sym} {S(2)}"), "i")
        elif op in ("ilt", "ige", "ieq", "ine"):
            sym = {"ilt": "<", "ige": ">=", "ieq": "==", "ine": "!="}[op]
            self.store(dst, mask(f"{I(1)} {sym} {I(2)}"), "i")
        elif op in ("ult", "uge"):
            sym = {"ult": "<", "uge": ">="}[op]
            self.store(dst, mask(f"{U(1)} {sym} {U(2)}"), "i")
        elif op in ("and", "or", "xor"):
            sym = {"and": "&", "or": "|", "xor": "^"}[op]
            self.store(dst, f"{I(1)} {sym} {I(2)}", "i")
        elif op == "not":
            self.store(dst, f"~{I(1)}", "i")
        elif op == "iadd":
            self.store(dst, f"{I(1)} + {I(2)}", "i")
        elif op == "imul":
            # imul hi, lo, a, b with hi null.
            self.store(dst, f"{I(1)} * {I(2)}", "i")
        elif op == "imad":
            self.store(dst, f"{I(1)} * {I(2)} + {I(3)}", "i")
        elif op == "ishl":
            self.store(dst, f"{I(1)} << ({U(2)} & {vu}(31u))", "i")
        elif op == "ushr":
            self.store(dst, f"bitcast<{vi}>({U(1)} >> ({U(2)} & {vu}(31u)))", "i")
        elif op == "umin":
            self.store(dst, f"bitcast<{vi}>(min({U(1)}, {U(2)}))", "i")
        elif op == "itof":
            self.store(dst, f"{vf}({I(1)})")
        elif op == "utof":
            self.store(dst, f"{vf}({U(1)})")
        elif op == "ftoi":
            self.store(dst, f"{vi}({S(1)})", "i")
        elif op == "ftou":
            self.store(dst, f"bitcast<{vi}>({vu}({S(1)}))", "i")
        elif op in ("ubfe", "ibfe"):
            # width, offset, value
            w, o, v = U(1), U(2), (U(3) if op == "ubfe" else I(3))
            self.store(dst, f"bitcast<{vi}>(extractBits({v}, {o}.x & 31u, {w}.x & 31u))" if nv > 1 else
                       f"bitcast<i32>(extractBits({v}, {o} & 31u, {w} & 31u))", "i")
        elif op == "firstbit_lo":
            self.store(dst, f"bitcast<{vi}>(firstTrailingBit({U(1)}))", "i")
        else:
            raise ValueError(f"{self.fn}: opcode {op} at {n}: {line}")

    def finish(self):
        head = []
        if self.icb:
            head.append(f"const {self.fn}_icb = array<vec4<f32>, {len(self.icb)}>(")
            for vals in self.icb:
                parts = []
                for v in vals:
                    iv = int(v, 16)
                    parts.append(f32_lit(repr(struct.unpack('<f', struct.pack('<I', iv))[0])) if iv else "0.0")
                head.append(f"    vec4<f32>({', '.join(parts)}),")
            head.append(");")
        head.append(f"fn {self.fn}(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {{")
        for v, role in sorted(self.p["inputs"].items()):
            if role != "front":
                head.append(f"    let v{v} = {STANDARD_INPUT_EXPR[role]};")
        head.append("    var o0 = vec4<f32>(0.0);")
        for r in range(self.maxreg + 1):
            head.append(f"    var r{r} = vec4<f32>(0.0);")
            head.append(f"    var r{r}i = vec4<i32>(0i);")
        return "\n".join(head + self.out + ["}"])


def tail(prog, g, folder, warns):
    """The vertex side of a module and its line pass."""
    def P(name):
        for k, members in g.cb_members.get("UnityPerMaterial", {}).items():
            for c, n, dim in members:
                if n == name:
                    return g.material_vec(k) if dim == "4" else f"{g.material_vec(k)}.{COMP[c]}"
        raise SystemExit(f"{prog['fn']}: no property {name}")

    def T(name, uv):
        default = DEFAULT_TEX.get(g.props.get(name, (0, [0, 0, 0, 0], "white"))[2], "vec4<f32>(1.0)")
        if name == VERTEX_TEX and name not in prog["slots"]:
            return f"ac_sample_level(vertex_tex, {len(SLOT_VARS)}u, {uv}, {default}, 0.0)"
        if name not in prog["slots"]:
            # No slot left for it: it reads as its Unity default.
            warns.add(f"{prog['fn']}: line texture {name} reads as its default")
            return default
        slot = prog["slots"].index(name)
        return f"ac_sample_level({SLOT_VARS[slot]}, {slot}u, {uv}, {default}, 0.0)"

    out = ["// Where the forward pass puts a vertex.", "fn ac_vertex(v: VsIn) -> vec3<f32> {"]
    if "vertex" in prog:
        out += ["    let reach = ac_reach(v.pos);", globals()[prog["vertex"]](P, T)]
    else:
        out += ["    return v.pos;"]
    out += ["}", ""]
    line = prog.get("line")
    out += ["// Where the line pass puts a vertex.", "fn ac_line_vertex(v: VsIn) -> vec3<f32> {"]
    if line:
        out += ["    let reach = ac_reach(v.pos);", globals()[line["vertex"]](P, T)]
    else:
        out += ["    return v.pos;"]
    out += ["}", ""]
    if line:
        lp = dict(prog, file=line["file"], fn=prog["fn"] + "_line", inputs=line["inputs"])
        lg = Gen(lp, folder)
        out += [f"// {prog['shader']}, the line pass, pixel program.", lg.run(), ""]
        warns |= lg.warn
        body = f"    return {lp['fn']}(i, false, ac_main_shadow(i));"
        if line.get("covered"):
            # AlphaToMask On: without it, the pixel is kept from half up.
            body = (f"    let c = {lp['fn']}(i, false, ac_main_shadow(i));\n"
                    "    if (c.a < 0.5) { discard; }\n"
                    "    return c;")
    else:
        body = "    return vec4<f32>(0.0);"
    if "caster" in prog:
        cg = Gen(dict(prog, file=prog["caster"], fn=prog["fn"] + "_cut", inputs=prog.get("caster_inputs", CASTER_INPUTS)), folder)
        out += [f"// {prog['shader']}, pass ShadowCaster, pixel program.", cg.run(), "",
                "// What casts no shadow.", "fn ac_cut(i: VsOut) {", f"    _ = {prog['fn']}_cut(i, true, 1.0);", "}", ""]
        warns |= cg.warn
    else:
        out += ["// Its caster cuts nothing.", "fn ac_cut(i: VsOut) {", "}", ""]
    # The pass draws back faces only.
    out += ["// The line pass of the material.", "fn ac_outline(i: VsOut) -> vec4<f32> {", body, "}", ""]
    return out


HEADER = ["// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)",
          "// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0",
          ""]


def main():
    folder, out_dir, out_rs = sys.argv[1:4]
    only = sys.argv[4:] or None
    rs = HEADER + [
          "//! Written by tools/gen_aicomi_shaders.py: where each property of AiComi's",
          "//! character shaders sits in `UnityPerMaterial`, its default from the shader's",
          "//! property table, the textures by slot, and the pixel programs. Do not edit:",
          "//! change the tool.",
          "",
          "/// A property: name, vector index, first component, width, whether it is a",
          "/// colour (linearised on its way to the shader), default.",
          "pub type Prop = (&'static str, u8, u8, u8, bool, [f32; 4]);",
          "",
          "pub struct Layout {",
          "    pub shader: &'static str,",
          "    pub id: u32,",
          "    pub props: &'static [Prop],",
          "    /// Texture property of each slot.",
          "    pub textures: &'static [&'static str],",
          "    /// Whether the shader has a line pass.",
          "    pub line: bool,",
          "    /// The material keywords that pick this variant of the shader, all of",
          "    /// them; empty for the one every other material takes.",
          "    pub keyword: &'static str,",
          "    /// Whether its shadow caster pass cuts pixels out.",
          "    pub cuts: bool,",
          "}",
          ""]
    names = []
    done = []
    warns = set()
    for prog in PROGRAMS:
        if only and prog["fn"] not in only:
            continue
        if prog["inputs"] is None:
            continue
        g = Gen(prog, folder)
        # A pass's table only names the properties that pass reads: the
        # layout is the union over the shader's passes.
        others = [prog["file"][:-3] + ".vs"]
        if "line" in prog:
            others += [prog["line"]["file"], prog["line"]["file"][:-3] + ".vs"]
        if "caster" in prog:
            others.append(prog["caster"])
        for other in others:
            og = Gen(dict(prog, file=other), folder)
            mine = g.cb_members.setdefault("UnityPerMaterial", {})
            for k, members in og.cb_members.get("UnityPerMaterial", {}).items():
                for member in members:
                    if member not in mine.setdefault(k, []):
                        mine[k].append(member)
        wgsl = HEADER + [
            f"// {prog['shader']}, pass Forward, pixel program. Written by",
            "// tools/gen_aicomi_shaders.py from the game's compiled shader, one",
            "// instruction at a time; each line names the instruction it comes from.",
            "// Do not edit: change the tool.",
            "",
            g.run(),
            "",
            "// The forward pass of the material.",
            "fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {"]
        if prog.get("covered") == "multiply":
            # Blend DstColor Zero with AlphaToMask On: the samples the alpha
            # covers are multiplied, so the resolved pixel is multiplied by
            # the colour faded to white by one minus alpha.
            wgsl += [f"    let c = {prog['fn']}(i, front, ac_main_shadow(i));",
                     "    return vec4<f32>(mix(vec3<f32>(1.0), c.rgb, c.a), c.a);"]
        else:
            wgsl += [f"    return {prog['fn']}(i, front, ac_main_shadow(i));"]
        wgsl += ["}", ""]
        wgsl += tail(prog, g, folder, warns)
        open(f"{out_dir}/{prog['fn']}.wgsl", "w").write("\n".join(wgsl))
        warns |= g.warn
        up = prog["fn"].upper()
        rows = []
        for k, members in sorted(g.cb_members.get("UnityPerMaterial", {}).items()):
            for c, name, dim in sorted(members):
                width = int(dim) if dim.isdigit() else 4
                ptype, default, _tex = g.props.get(name, (2, [0.0, 0.0, 0.0, 0.0], ""))
                # Property types: 0 colour, 1 vector, 2 float, 3 range, 4 texture, 5 int.
                colour = ptype == 0
                d = ", ".join(repr(float(x)) for x in default)
                rows.append(f'    ("{name}", {k}, {c}, {width}, {str(colour).lower()}, [{d}]),')
        rs.append(f"pub const {up}_PROPS: &[Prop] = &[")
        rs.extend(rows)
        rs.append("];")
        tex = ", ".join(f'"{t}"' for t in prog["slots"])
        rs.append(f"pub const {up}: Layout = Layout {{")
        rs.append(f'    shader: "{prog["shader"]}",')
        rs.append(f"    id: {prog['id']},")
        rs.append(f"    props: {up}_PROPS,")
        rs.append(f"    textures: &[{tex}],")
        rs.append(f"    line: {str('line' in prog).lower()},")
        rs.append(f'    keyword: "{prog.get("keyword", "")}",')
        rs.append(f"    cuts: {str('caster' in prog).lower()},")
        rs.append("};")
        rs.append("")
        names.append(up)
        done.append(prog)
    rs.append(f"pub const LAYOUTS: &[&Layout] = &[{', '.join('&' + n for n in names)}];")
    rs.append("")
    rs.append("/// The pixel program of each shader number.")
    rs.append("pub const SOURCES: &[(u32, &str)] = &[")
    for prog in done:
        rs.append(f'    ({prog["id"]}, include_str!("aicomi_gen/{prog["fn"]}.wgsl")),')
    rs.append("];")
    open(out_rs, "w").write("\n".join(rs) + "\n")
    for w in sorted(warns):
        print("warning:", w)


if __name__ == "__main__":
    main()
