// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's character shaders (`AC/skin_body` and the rest): the draw
//! settings of their forward passes and the uniform `aicomi.wgsl` reads.
//! The pixel programs themselves are in `aicomi_gen.wgsl`, written from the
//! game's compiled shaders by `tools/gen_aicomi_shaders.py`, which also
//! writes the property layouts of `aicomi_gen.rs`.

use crate::aicomi_gen::{Layout, AC_CLOTH_MUL, LAYOUTS, SOURCES};
use crate::material::{linear, Kind, MaterialDesc, MaterialUniform, EXT, SLOTS};
use rk_chara::{Blend, Image, MaterialInst, ShadowPass, Stencil};
use std::sync::Arc;

/// The first shader number (`info.z`) of an AiComi shader.
pub const FIRST: u32 = 96;

/// Which faces a forward pass draws (the pass's `Cull`).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum Cull {
    #[default]
    Off,
    Back,
    Front,
}

/// The forward pass of a shader, from the pass states in the game's shader
/// objects: culling, depth write, blend, shadow caster pass, stencil and
/// the queue of the shader's tag.
struct Pass {
    cull: Cull,
    zwrite: bool,
    blend: Blend,
    shadow: ShadowPass,
    kind: Kind,
    stencil: Stencil,
    stencil_ref: u8,
    queue: i32,
}

fn pass(id: u32) -> Pass {
    let p = |cull, zwrite, shadow, kind| Pass {
        cull,
        zwrite,
        blend: Blend::Off,
        shadow,
        kind,
        stencil: Stencil::None,
        stencil_ref: 0,
        queue: 2000,
    };
    // Stencil Ref 2, Comp Always, Pass Replace: the brows and eyes mark
    // their pixels.
    let marks = |p: Pass, queue| Pass {
        stencil: Stencil::Write,
        stencil_ref: 2,
        queue,
        ..p
    };
    // Stencil Ref 1, Comp Greater: hair leaves marked pixels alone.
    let hair = |p: Pass, queue| Pass {
        stencil: Stencil::Below,
        stencil_ref: 1,
        queue,
        ..p
    };
    match id {
        // AC/skin_body, AC/skin_head: Cull Back.
        96 | 97 => p(Cull::Back, true, ShadowPass::CullBack, Kind::Skin),
        // AC/cloth: Cull Off.
        98 => p(Cull::Off, true, ShadowPass::TwoSided, Kind::Item),
        // AC/hair: Cull Back, queue AlphaTest.
        99 | 123..=125 => hair(p(Cull::Back, true, ShadowPass::CullBack, Kind::Hair), 2450),
        // AC/hair_outline: Cull Front, no shadow caster pass, AlphaTest+400.
        100 => hair(p(Cull::Front, true, ShadowPass::None, Kind::Hair), 2850),
        // AC/eye (AlphaTest+351), AC/eyebrow (AlphaTest+350): Cull Back,
        // ZWrite Off.
        101 => marks(p(Cull::Back, false, ShadowPass::CullBack, Kind::Eye), 2801),
        102 => marks(p(Cull::Back, false, ShadowPass::CullBack, Kind::Overlay), 2800),
        // AC/eyelash_up: Cull Off, ZWrite Off, AlphaTest+355.
        103 => Pass {
            queue: 2805,
            ..p(Cull::Off, false, ShadowPass::TwoSided, Kind::Overlay)
        },
        // AC/eyelid: Blend DstColor Zero, ZWrite Off, no shadow caster
        // pass, Transparent. The reference value is its line pass's.
        104 => Pass {
            queue: 3000,
            blend: Blend::Multiply,
            stencil_ref: 2,
            ..p(Cull::Back, false, ShadowPass::None, Kind::Overlay)
        },
        // AC/cloth_alpha: Cull Off, ZWrite Off, Blend SrcAlpha
        // OneMinusSrcAlpha, Transparent.
        113 | 114 => Pass {
            queue: 3000,
            blend: Blend::Alpha,
            ..p(Cull::Off, false, ShadowPass::TwoSided, Kind::Item)
        },
        // AC/acs_alpha: the same, Transparent+8.
        118..=122 => Pass {
            queue: 3008,
            blend: Blend::Alpha,
            ..p(Cull::Off, false, ShadowPass::TwoSided, Kind::Item)
        },
        // AC/sub/namida: Cull Back, ZWrite Off, Blend SrcAlpha
        // OneMinusSrcAlpha, no shadow caster pass, Transparent+100.
        128 => Pass {
            queue: 3100,
            blend: Blend::Alpha,
            ..p(Cull::Back, false, ShadowPass::None, Kind::Overlay)
        },
        // AC/sub/texture_animation: Cull Back, no shadow caster pass,
        // AlphaTest+200. Its blend is the material's (`gag_blend`).
        129 => marks(p(Cull::Back, true, ShadowPass::None, Kind::Overlay), 2650),
        // AC/nail: Cull Back.
        105 => p(Cull::Back, true, ShadowPass::CullBack, Kind::Item),
        // AC/acs and AC/cloth's other variants: Cull Off.
        _ => p(Cull::Off, true, ShadowPass::TwoSided, Kind::Item),
    }
}

/// The layout of an AiComi shader, by its exact Unity name and the
/// material's keywords, which pick among the variants of a shader.
pub fn shader(name: &str, keywords: &str) -> Option<&'static Layout> {
    let has = |k: &str| keywords.split_whitespace().any(|own| own == k);
    LAYOUTS
        .iter()
        .copied()
        .filter(|l| l.shader == name && l.keyword.split_whitespace().all(has))
        .max_by_key(|l| l.keyword.split_whitespace().count())
}

/// The faces the forward pass of a shader number draws; `Off` for every
/// shader that is not AiComi's.
pub fn cull(id: u32) -> Cull {
    if id >= FIRST {
        pass(id).cull
    } else {
        Cull::Off
    }
}

/// The faces a shader's line pass draws: the back ones (`Cull Front`),
/// but the front ones for AC/eyelid, whose line lies on the face.
pub fn line_cull(id: u32) -> Cull {
    if id == 104 {
        Cull::Back
    } else {
        Cull::Front
    }
}

/// The stencil use of a shader's line pass: AC/eyelid's marks its pixels
/// (Ref 2, Pass Replace), the others leave the buffer alone.
pub fn line_stencil(id: u32) -> Stencil {
    if id == 104 {
        Stencil::Write
    } else {
        Stencil::None
    }
}

/// How a shader's line pass blends, which for the see-through ones is as
/// their surface does; those lines write no depth either.
pub fn line_blend(id: u32) -> Blend {
    match id {
        113 | 114 | 118..=122 => Blend::Alpha,
        _ => Blend::Off,
    }
}

/// Whether a shader's shadow caster pass cuts pixels out of its shadow, with
/// a program of its own (`fs_cut`).
pub fn cuts(id: u32) -> bool {
    LAYOUTS.iter().any(|l| l.id == id && l.cuts)
}

/// The depth offset of a shader's forward or line pass (Unity's `Offset
/// factor, units`), as (units, factor); more is further away.
pub fn depth_offset(id: u32, line: bool) -> (i32, f32) {
    match (id, line) {
        (96, true) => (5, 5.0),
        (96, false) => (0, 1.0),
        // AC/cloth and AC/cloth_alpha.
        (98 | 108..=114, true) => (1, 1.0),
        (104, true) => (-1, 0.0),
        _ => (0, 0.0),
    }
}

/// The ambient light of AiComi's character maker (Trilight at 1.3, sky
/// (0.251, 0.360, 0.502), equator 0.49, ground (0.502, 0.347, 0.251)), as the
/// running game hands it to shaders: its probe from a capture, through
/// `modshader::sh_constants`.
pub const MAKER_AMBIENT: [[f32; 4]; 7] = [
    [0.0, -0.04479601, 0.0, 0.17740741],
    [0.0, 0.002058128, 0.0, 0.16547192],
    [0.0, 0.04479601, 0.0, 0.17740743],
    [0.0, 0.0, 0.011146367, 0.0],
    [0.0, 0.0, 0.015985083, 0.0],
    [0.0, 0.0, 0.011146367, 0.0],
    [0.011146376, 0.015985094, 0.011146376, 1.0],
];

/// What the renderer's own module has in place of AiComi's programs, which
/// are long: each is compiled in a module of its own when a material needs
/// it (`source`).
pub const STUB_WGSL: &str = "
const AC_FIRST: u32 = 96u;
const ARP: bool = false;
fn arp_lit(i: VsOut, front: bool, surface: vec4<f32>) -> vec4<f32> {
    return surface;
}
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return vec4<f32>(0.0);
}
fn ac_outline(i: VsOut) -> vec4<f32> {
    return vec4<f32>(0.0);
}
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}
";

/// The pixel program of a shader number and the `ac_forward` that runs it.
pub fn source(id: u32) -> Option<&'static str> {
    SOURCES.iter().find(|(n, _)| *n == id).map(|(_, s)| *s)
}

/// The AiComi program that lights a Koikatsu material under ARP, by the kind
/// of surface; `None` for what keeps its own shader. Those are the lenses of
/// glasses, the censor and the plain colour, which take no character
/// lighting, and mod shaders with a lighting model of their own.
pub fn lights(mat: Option<&MaterialInst>, uniform: &MaterialUniform) -> Option<u32> {
    let [kind, _, item, _] = uniform.info;
    // AiComi's own materials that no program is ported for, as its tears.
    let own = ["AC/", "LIF/", "Custom/"];
    let aicomi = mat.is_some_and(|m| own.iter().any(|p| m.shader.starts_with(p)));
    if aicomi || item >= crate::modshader::ModShader::IblAlpha as u32 {
        return None;
    }
    let is = |k: Kind| kind == k as u32;
    if is(Kind::Skin) {
        let face = mat.is_some_and(|m| m.name.to_lowercase().contains("_face"));
        Some(if face { 97 } else { 96 })
    } else if is(Kind::Hair) {
        Some(99)
    } else if is(Kind::Eye) {
        Some(101)
    } else if is(Kind::Overlay) {
        // The whites share their shader with the brows and lashes.
        let white = mat.is_some_and(|m| m.name.to_lowercase().contains("sirome"));
        Some(if white { 101 } else { 102 })
    } else {
        use crate::material::ItemShader::{Color, Glasses, Mosaic};
        let own = [Glasses, Mosaic, Color].iter().any(|&s| item == s as u32);
        (!own).then_some(98)
    }
}

/// The sweat and water on a material, for `MaterialUniform::wet`: how much
/// of each, and the surface as wet.wgsl numbers them plus the seed of the drops.
/// Eyes, brows and lashes stay dry.
pub fn wet(mat: &MaterialInst, uniform: &MaterialUniform) -> [f32; 4] {
    let level = |name: &str| mat.floats.get(name).copied().unwrap_or(0.0);
    let (sweat, water) = (level("_AseIntensity"), level("_NureIntensity"));
    if sweat + water <= 0.0 {
        return [0.0; 4];
    }
    let own = LAYOUTS.iter().find(|l| l.id == uniform.info[2]);
    let kind = match own.map(|l| l.shader) {
        // Multiplies what is under it, which is wet already.
        _ if uniform.info[2] == AC_CLOTH_MUL.id => return [0.0; 4],
        Some("AC/skin_body") => 1.0,
        Some("AC/skin_head") => 2.0,
        Some("AC/acs") => 3.0,
        Some(name) if name.starts_with("AC/cloth") || name.starts_with("LIF/") => 3.0,
        Some("AC/hair_outline") => 5.0,
        Some(name) if name.starts_with("AC/hair") => 4.0,
        Some(_) => return [0.0; 4],
        None => match lights(Some(mat), uniform) {
            Some(id @ 96..=99) => (id - 95) as f32,
            _ => return [0.0; 4],
        },
    };
    [sweat, water, kind + level("_WetSeed"), 0.0]
}

/// Whether what a program draws casts no shadow. AiComi turns casting off on
/// the renderers of its eyes, brows and lashes; Koikatsu's stand in front of
/// the face with it on, and would shade the cheeks.
pub fn casts_none(id: u32) -> bool {
    matches!(id, 101 | 102)
}

/// What a Koikatsu material hands an AiComi program for its own: values of
/// properties and what textures read as, in WGSL. Everything else has the
/// default of AiComi's shader. The settings no code of the game sets are the
/// ones most of the default character's materials carry.
struct Glue {
    values: &'static [(&'static str, &'static str)],
    /// The arms of a switch over texture slots.
    textures: &'static str,
}

/// AiComi's shadow depth as its preset characters have it; Koikatsu cards
/// save none.
const SHADOW_POWER: (&str, &str) = ("_Shadow_power", "0.538979053");
const SHADOW_SETTING: (&str, &str) = ("_ShadowSetting", "vec4<f32>(1.0, 0.5, 0.6, 0.2)");

fn glue(id: u32) -> Glue {
    match id {
        96 => Glue {
            values: &[
                SHADOW_POWER,
                ("_ShadowSetting", "vec4<f32>(1.0, 0.5, 0.5, 0.75)"),
                ("_shadowextend", "0.5"),
                // The edge tint of the body material itself: most presets
                // carry a stronger red, too red on Koikatsu's skin.
                ("_Shadow_color", "vec4<f32>(1.0, 0.184475, 0.184475, 0.596078455)"),
                ("_Dent_shadow", "0.0"),
                ("_Dent_power", "0.0"),
                // Koikatsu's highlight comes with the colour.
                ("_High_light_power", "0.0"),
            ],
            textures: "case 0u: { return vec4<f32>(arp_color, 1.0); }
        case 1u: { return vec4<f32>(arp.painted, 0.0, 0.0, 0.0); }
        case 4u: { return vec4<f32>(0.5, 0.5, 1.0, 1.0); }",
        },
        // The body's values, as AiComi has them the same on both. The evened
        // out normal (`_multiply`, `_multiply2`) is `arp_even`.
        97 => Glue {
            values: &[
                SHADOW_POWER,
                ("_ShadowSetting", "vec4<f32>(1.0, 0.5, 0.5, 0.75)"),
                ("_shadowextend", "0.5"),
                ("_Shadow_color", "vec4<f32>(1.0, 0.184475, 0.184475, 0.596078455)"),
                ("_ViewDir", "0.66"),
                ("_NormalMapScale", "0.0"),
            ],
            textures: "case 0u: { return vec4<f32>(arp_color, 1.0); }
        case 1u: { return vec4<f32>(0.0, arp.painted, 0.0, 0.0); }
        case 2u: { return vec4<f32>(0.0, 0.0, arp_front, 0.0); }
        case 3u: { return vec4<f32>(0.5, 0.5, 1.0, 1.0); }",
        },
        98 => Glue {
            values: &[
                // The rim's strength, which Koikatsu's materials set too.
                ("_Shadow_power", "mix(0.538979053, arp.rim.x, arp.rim.y)"),
                SHADOW_SETTING,
                ("_shadowextend", "0.0"),
                ("_sss_Intensity", "1.0"),
                ("_Matcaponoff", "0.0"),
                ("_AlphaLine", "0.0"),
                ("_AlphaClip", "0.0"),
                ("_LineWidthS", "0.0"),
                ("_Color_Cuvature", "vec4<f32>(1.0, 1.0, 1.0, 0.0)"),
            ],
            textures: "case 0u: { return vec4<f32>(arp_color, 1.0); }
        case 2u: { return vec4<f32>(0.0, arp.painted, 0.0, 0.0); }
        case 4u: { return vec4<f32>(0.5, 0.5, 1.0, 1.0); }",
        },
        99 => Glue {
            values: &[
                SHADOW_POWER,
                SHADOW_SETTING,
                ("_shadowextend", "0.0"),
                ("_Main_color", "vec4<f32>(arp_color, 1.0)"),
                ("_Shadow_color", "vec4<f32>(arp_shade_tint(arp_color), 1.0)"),
                // Koikatsu adds its gloss to the hair's colour.
                ("_Highlight_color", "vec4<f32>(arp_color + 1.0, 1.0)"),
                ("_Intensity1", "3.25"),
                ("_Intensity2", "1.3"),
            ],
            textures: "case 0u: { return vec4<f32>(0.0, arp.painted, 0.0, 0.0); }
        case 1u, 2u: { return vec4<f32>(0.0); }
        case 3u: { return vec4<f32>(arp.gloss); }",
        },
        101 => Glue {
            values: &[
                SHADOW_POWER,
                // The colour with every mask empty.
                ("_Eye_white_color_01", "vec4<f32>(arp_color, 1.0)"),
                ("_multiply", "vec3<f32>(0.0)"),
                ("_multiply2", "vec3<f32>(1.0)"),
                ("_ViewDir", "0.5"),
            ],
            textures: "case 99u: { return vec4<f32>(0.0); }",
        },
        _ => Glue {
            values: &[SHADOW_POWER, ("_eyebrow_color01", "vec4<f32>(arp_color, 1.0)")],
            textures: "case 0u: { return vec4<f32>(0.0, 0.0, 0.0, 1.0); }",
        },
    }
}

/// Where AC/skin_head evens out the face's normal, along the axes of the
/// world (instructions 660 and 661). A Koikatsu face does it along its own,
/// so that it looks the same wherever the character is turned.
const FACE_NORMAL: &str = "vec3<f32>(r7.x, bitcast<f32>(r7i.y), bitcast<f32>(r7i.z))";

/// An AiComi program as the lighting of Koikatsu materials, with the part of
/// aicomi_kk.wgsl that belongs to it. The program's reads of its material
/// become the variables `arp_mN`, one for each vector of UnityPerMaterial.
pub fn kk_source(id: u32) -> Option<String> {
    const EXTRA: [&str; 7] = ["color1", "color2", "color3", "shadow", "over1", "over2", "over3"];
    let layout = LAYOUTS.iter().find(|l| l.id == id)?;
    let glue = glue(id);
    let mut program = source(id)?.to_owned();
    let mut vars = String::new();
    let mut sets = String::new();
    for k in 0..EXT + EXTRA.len() {
        let read = match k.checked_sub(EXT) {
            None => format!("m.ext[{k}]"),
            Some(x) => format!("m.{}", EXTRA[x]),
        };
        if !program.contains(&read) {
            continue;
        }
        program = program.replace(&read, &format!("arp_m{k}"));
        let mut start = [0.0f32; 4];
        for &(name, at, c, width, colour, default) in layout.props.iter().filter(|p| p.1 as usize == k) {
            // The table has a few numbers as whole vectors.
            let c = c as usize;
            let width = if c + width as usize > 4 { 1 } else { width as usize };
            if let Some((_, set)) = glue.values.iter().find(|(n, _)| *n == name) {
                let width = if set.starts_with("vec") { width } else { 1 };
                let part = &"xyzw"[c..c + width];
                sets += &if width == 4 {
                    format!("    arp_m{at} = {set};\n")
                } else if width == 1 {
                    format!("    arp_m{at}.{part} = {set};\n")
                } else {
                    // WGSL sets no part of a vector but one number.
                    (0..width)
                        .map(|n| {
                            let (to, from) = (&part[n..=n], &"xyzw"[n..=n]);
                            format!("    arp_m{at}.{to} = ({set}).{from};\n")
                        })
                        .collect()
                };
                continue;
            }
            let v = if name.ends_with("_ST") {
                [1.0, 1.0, 0.0, 0.0]
            } else if colour {
                linear(default)
            } else {
                default
            };
            start[c..c + width].copy_from_slice(&v[..width]);
        }
        let [x, y, z, w] = start;
        vars += &format!("var<private> arp_m{k}: vec4<f32> = vec4<f32>({x:?}, {y:?}, {z:?}, {w:?});\n");
    }
    if id == 97 {
        let world = format!("{FACE_NORMAL} * arp_m22.xyz");
        let rest = format!("{FACE_NORMAL} * arp_m23.xyz + r8.xyz");
        program = program.replacen(&world, &format!("arp_even({FACE_NORMAL})"), 1);
        program = program.replacen(&rest, "r8.xyz", 1);
    }
    let own = format!(
        "
{vars}
fn arp_material() {{
{sets}}}

fn arp_texture(slot: u32, unbound: vec4<f32>) -> vec4<f32> {{
    switch slot {{
        {}
        default: {{ return unbound; }}
    }}
}}
",
        glue.textures
    );
    Some(format!("{}{own}{program}", include_str!("aicomi_kk.wgsl")))
}

/// Sets vector `k` of UnityPerMaterial in the uniform: the first 24 are in
/// `ext`, the next in the named fields (see aicomi.wgsl).
fn vector(u: &mut MaterialUniform, k: usize) -> &mut [f32; 4] {
    match k {
        0..EXT => &mut u.ext[k],
        24 => &mut u.color1,
        25 => &mut u.color2,
        26 => &mut u.color3,
        27 => &mut u.shadow,
        28 => &mut u.over1,
        29 => &mut u.over2,
        _ => &mut u.over3,
    }
}

/// A property's value as the shader reads it: the material's, else the
/// default of the shader's property table. Colours arrive linearised;
/// a texture's `_ST` is its scale and offset.
fn value(mat: &MaterialInst, name: &str, colour: bool, default: [f32; 4]) -> [f32; 4] {
    if let Some(tex) = name.strip_suffix("_ST") {
        if let Some(t) = mat.textures.get(tex) {
            return [t.scale[0], t.scale[1], t.offset[0], t.offset[1]];
        }
        return mat.tex_st.get(tex).copied().unwrap_or([1.0, 1.0, 0.0, 0.0]);
    }
    if let Some(c) = mat.colors.get(name) {
        return if colour { linear(*c) } else { *c };
    }
    if let Some(f) = mat.floats.get(name) {
        return [*f, 0.0, 0.0, 0.0];
    }
    if colour {
        linear(default)
    } else {
        default
    }
}

/// How a gag eye's material blends (`_BlendRGBSrc`, `_BlendRGBDst`). With
/// AlphaToMask On the alpha covers as many samples as it says, so the
/// resolved pixel is a blend by it.
fn gag_blend(mat: &MaterialInst) -> Blend {
    let number = |name: &str, or: f32| mat.floats.get(name).copied().unwrap_or(or) as i32;
    match (number("_BlendRGBSrc", 1.0), number("_BlendRGBDst", 0.0)) {
        _ if number("_AlphaToCoverage", 1.0) != 0 => Blend::Alpha,
        (5, 7) => Blend::AddAlpha,
        (src, dst) => Blend::from_unity(src, dst),
    }
}

/// The textures behind the slots: what the vertex programs read where the
/// socks press into the leg, and how the liquid spreads.
const BEHIND: [&str; 2] = ["_Create_dent_texture", "_Texture2"];

/// How much of it lies on each part. The second texture shows nothing, and
/// is left out, while all of them are zero.
const LIQUID: [&str; 5] = [
    "_liquidface",
    "_liquidftop",
    "_liquidfbot",
    "_liquidbtop",
    "_liquidbbot",
];

/// Render settings and uniform of an AiComi material.
pub fn desc(mat: &MaterialInst, layout: &Layout) -> MaterialDesc {
    let pass = pass(layout.id);
    let mut uniform = MaterialUniform {
        color1: [0.0; 4],
        color2: [0.0; 4],
        color3: [0.0; 4],
        shadow: [0.0; 4],
        over1: [0.0; 4],
        over2: [0.0; 4],
        over3: [0.0; 4],
        st_main: [1.0, 1.0, 0.0, 0.0],
        st_alpha: [1.0, 1.0, 0.0, 0.0],
        p0: [0.0; 4],
        p1: [0.0; 4],
        p2: [0.0; 4],
        p3: [0.0; 4],
        line: [0.0; 4],
        ext: [[0.0; 4]; EXT],
        info: [pass.kind as u32, 0, layout.id, 0],
        object: [[1.0, 0.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0], [0.0, 0.0, 1.0, 0.0]],
        wet: [0.0; 4],
    };
    // Sweat and water are wet.wgsl's.
    let laid = |name: &str| ["_AseIntensity", "_NureIntensity"].contains(&name);
    for &(name, k, c, width, colour, default) in layout.props {
        if laid(name) {
            continue;
        }
        let v = value(mat, name, colour, default);
        let at = vector(&mut uniform, k as usize);
        for (slot, x) in at.iter_mut().skip(c as usize).zip(v).take(width as usize) {
            *slot = x;
        }
    }
    let mut textures: [Option<Arc<Image>>; SLOTS.len()] = Default::default();
    let (mut bound, mut tiled, mut flat) = (0u32, 0u32, 0u32);
    for (i, name) in layout.textures.iter().enumerate() {
        if let Some(t) = mat.textures.get(*name) {
            bound |= 1 << i;
            if t.image.repeat {
                tiled |= 1 << i;
            }
            if t.image.one_level {
                flat |= 1 << i;
            }
            textures[i] = Some(t.image.clone());
        }
    }
    // Their bits follow those of the slots.
    let mut behind = [None, None];
    let wet = LIQUID.iter().any(|l| mat.floats.get(*l).is_some_and(|v| *v > 0.0));
    let shown = |(i, name): &(usize, &&str)| (*i == 0 || wet) && !layout.textures.contains(name);
    for (i, name) in BEHIND.iter().enumerate().filter(shown) {
        if let Some(t) = mat.textures.get(*name) {
            bound |= 1 << (SLOTS.len() + i);
            if t.image.repeat {
                tiled |= 1 << (SLOTS.len() + i);
            }
            if t.image.one_level {
                flat |= 1 << (SLOTS.len() + i);
            }
            behind[i] = Some(t.image.clone());
        }
    }
    uniform.p0 = [bound as f32, tiled as f32, flat as f32, 0.0];
    MaterialDesc {
        kind: pass.kind,
        queue: if mat.render_queue > 0 {
            mat.render_queue
        } else {
            pass.queue
        },
        blended: false,
        blend: if layout.id == 129 { gag_blend(mat) } else { pass.blend },
        outline: layout.line,
        zwrite: pass.zwrite,
        prepass: false,
        stencil: pass.stencil,
        stencil_ref: pass.stencil_ref,
        shadow: pass.shadow,
        uniform,
        textures,
        behind,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn koikatsu_faces_are_evened_out_along_their_own_axes() {
        let face = kk_source(97).unwrap();
        assert!(face.contains(&format!("= arp_even({FACE_NORMAL});")));
        assert!(!face.contains("* arp_m22.xyz") && !face.contains("* arp_m23.xyz"));
    }

    #[test]
    fn wet_surfaces_hand_over_their_normal() {
        let mut kinds = std::collections::BTreeSet::new();
        for layout in LAYOUTS {
            let mut mat = MaterialInst {
                shader: layout.shader.into(),
                keywords: layout.keyword.into(),
                ..Default::default()
            };
            assert_eq!(MaterialDesc::new(Some(&mat)).uniform.wet, [0.0; 4], "{}", layout.shader);
            mat.floats.insert("_NureIntensity".into(), 0.5);
            let kind = MaterialDesc::new(Some(&mat)).uniform.wet[2];
            kinds.insert(kind as u32);
            let mapped = ["AC/skin", "AC/hair", "AC/cloth"]
                .iter()
                .any(|p| layout.shader.starts_with(p));
            if (1.0..5.0).contains(&kind) && mapped {
                assert!(source(layout.id).unwrap().contains("arp.n = "), "{}", layout.shader);
            }
        }
        assert_eq!(kinds.into_iter().collect::<Vec<_>>(), [0, 1, 2, 3, 4, 5]);
    }

    #[test]
    fn names_match_whole() {
        assert_eq!(shader("AC/skin_body", "").map(|l| l.id), Some(96));
        assert!(shader("AC/skin_body_x", "").is_none());
        assert!(shader("Shader Forge/main_skin", "").is_none());
    }

    #[test]
    fn properties_land_where_the_game_keeps_them() {
        let layout = shader("AC/skin_body", "").unwrap();
        let mut mat = MaterialInst {
            shader: "AC/skin_body".into(),
            ..Default::default()
        };
        mat.floats.insert("_Shadow_power".into(), 0.25);
        mat.colors.insert("_MainColor".into(), [1.0, 0.5, 0.5, 1.0]);
        mat.colors.insert("_ShadowSetting".into(), [1.0, 0.5, 0.5, 0.75]);
        let d = desc(&mat, layout);
        // _Shadow_power is cb[21].y, _MainColor cb[10], _ShadowSetting cb[2].
        assert_eq!(d.uniform.ext[21][1], 0.25);
        let half = crate::material::srgb_to_linear(0.5);
        assert_eq!(d.uniform.ext[10], [1.0, half, half, 1.0]);
        // A vector is not linearised.
        assert_eq!(d.uniform.ext[2], [1.0, 0.5, 0.5, 0.75]);
        // An unassigned texture keeps scale one.
        assert_eq!(d.uniform.ext[9], [1.0, 1.0, 0.0, 0.0]);
        assert_eq!(d.uniform.info[2], 96);
        assert_eq!(cull(d.uniform.info[2]), Cull::Back);
    }

    #[test]
    fn the_socks_dent_reaches_the_cloth_and_the_body() {
        let mut mat = MaterialInst::default();
        mat.textures.insert(
            BEHIND[0].into(),
            rk_chara::TexSlot {
                image: Arc::new(Image {
                    name: "dent".into(),
                    width: 1,
                    height: 1,
                    rgba: vec![255; 4],
                    srgb: false,
                    repeat: true,
                    one_level: false,
                    blocks: None,
                }),
                scale: [1.0; 2],
                offset: [0.0; 2],
            },
        );
        // The cloth has no slot left for it: it takes the place behind them.
        let cloth = desc(&mat, shader("AC/cloth", "").unwrap());
        let behind = (1u32 << SLOTS.len()) as f32;
        assert_eq!(cloth.uniform.p0[..2], [behind, behind]);
        assert!(cloth.behind[0].is_some() && cloth.textures.iter().all(Option::is_none));
        // The body has one, which its pixel program reads as well.
        let body = desc(&mat, shader("AC/skin_body", "").unwrap());
        assert!(body.behind[0].is_none());
        assert_eq!(body.textures.iter().flatten().count(), 1);
    }

    #[test]
    fn the_liquids_texture_is_bound_only_where_some_lies() {
        let mut mat = MaterialInst::default();
        let slot = rk_chara::TexSlot {
            image: Arc::new(Image {
                name: "t_liquid_md".into(),
                width: 1,
                height: 1,
                rgba: vec![255; 4],
                srgb: false,
                repeat: true,
                one_level: false,
                blocks: None,
            }),
            scale: [1.0; 2],
            offset: [0.0; 2],
        };
        mat.textures.insert("_Texture2".into(), slot);
        for name in ["AC/skin_body", "AC/skin_head", "AC/cloth"] {
            let layout = shader(name, "").unwrap();
            mat.floats.insert("_liquidface".into(), 0.0);
            assert!(desc(&mat, layout).behind[1].is_none(), "{name}");
            mat.floats.insert("_liquidface".into(), 1.0);
            let wet = desc(&mat, layout);
            assert!(wet.behind[1].is_some(), "{name}");
            assert_eq!(wet.uniform.p0[0], (1u32 << (SLOTS.len() + 1)) as f32);
        }
    }

    #[test]
    fn brows_and_eyes_mark_pixels_that_hair_leaves_alone() {
        let state = |name: &str, queue: i32| {
            let mat = MaterialInst {
                shader: name.into(),
                render_queue: queue,
                ..Default::default()
            };
            let d = desc(&mat, shader(name, "").unwrap());
            (d.queue, d.stencil, d.stencil_ref, d.zwrite)
        };
        assert_eq!(state("AC/eyebrow", -1), (2800, Stencil::Write, 2, false));
        assert_eq!(state("AC/eye", 2801), (2801, Stencil::Write, 2, false));
        assert_eq!(state("AC/sub/texture_animation", 2803), (2803, Stencil::Write, 2, true));
        assert_eq!(state("AC/sub/namida", 3000), (3000, Stencil::None, 0, false));
        assert_eq!(state("AC/hair", 2850), (2850, Stencil::Below, 1, true));
        assert_eq!(state("AC/hair_outline", -1), (2850, Stencil::Below, 1, true));
        assert_eq!(state("AC/eyelash_up", -1), (2805, Stencil::None, 0, false));
        assert_eq!(state("AC/skin_head", -1), (2000, Stencil::None, 0, true));
        // The eyelid's line marks, its shade does not.
        assert_eq!(state("AC/eyelid", 2802), (2802, Stencil::None, 2, false));
        assert_eq!((line_stencil(104), line_cull(104)), (Stencil::Write, Cull::Back));
        assert_eq!((line_stencil(96), line_cull(96)), (Stencil::None, Cull::Front));
    }

    #[test]
    fn keywords_pick_the_variant() {
        assert_eq!(
            shader("AC/acs", "_ALPHATEST_ON _EMISSIONTYPE_NONE").map(|l| l.id),
            Some(106)
        );
        let own = "_BACKFACEBLEND_NONE _SHADOWSETTINGSELECT_TYPE1_RECOMMENDED";
        assert_eq!(shader("AC/acs", own).map(|l| l.id), Some(107));
        // A keyword is matched whole.
        assert_eq!(
            shader("AC/acs", "X_SHADOWSETTINGSELECT_TYPE1_RECOMMENDED").map(|l| l.id),
            Some(106)
        );
        assert_eq!(shader("AC/eye", own).map(|l| l.id), Some(101));
        // The variant with the most of the material's keywords, all its own.
        let glow = "_EMISSIONTYPE_COLORBASE _SHADOWSETTINGSELECT_TYPE1_RECOMMENDED";
        assert_eq!(shader("AC/cloth", glow).map(|l| l.id), Some(110));
        assert_eq!(shader("AC/cloth", "_EMISSIONTYPE_COLORBASE").map(|l| l.id), Some(109));
        assert_eq!(shader("AC/cloth", own).map(|l| l.id), Some(108));
        assert_eq!(shader("AC/cloth", "_EMISSIONTYPE_NONE").map(|l| l.id), Some(98));
    }

    #[test]
    fn see_through_shaders_blend_with_their_lines() {
        for name in ["AC/cloth_alpha", "AC/acs_alpha"] {
            let mat = MaterialInst {
                shader: name.into(),
                ..Default::default()
            };
            let d = desc(&mat, shader(name, "").unwrap());
            let id = d.uniform.info[2];
            assert_eq!((d.blend, d.zwrite, line_blend(id)), (Blend::Alpha, false, Blend::Alpha));
            assert!(d.queue >= 3000 && cuts(id));
        }
        // Solid ones do not, and hair casts whole.
        assert_eq!(line_blend(98), Blend::Off);
        assert!(cuts(96) && cuts(98) && !cuts(99) && !cuts(0));
    }

    #[test]
    fn other_shaders_cull_nothing() {
        let d = MaterialDesc::new(None);
        assert_eq!(cull(d.uniform.info[2]), Cull::Off);
        assert!(source(d.uniform.info[2]).is_none());
        assert!(source(96).is_some());
    }
}
