// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's character shaders (`AC/skin_body` and the rest): the draw
//! settings of their forward passes and the uniform `aicomi.wgsl` reads.
//! The pixel programs themselves are in `aicomi_gen.wgsl`, written from the
//! game's compiled shaders by `tools/gen_aicomi_shaders.py`, which also
//! writes the property layouts of `aicomi_gen.rs`.

use crate::aicomi_gen::{Layout, LAYOUTS, SOURCES};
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
/// objects: culling, depth write, blend, shadow caster pass.
struct Pass {
    cull: Cull,
    zwrite: bool,
    blend: Blend,
    shadow: ShadowPass,
    kind: Kind,
}

fn pass(id: u32) -> Pass {
    let p = |cull, zwrite, shadow, kind| Pass {
        cull,
        zwrite,
        blend: Blend::Off,
        shadow,
        kind,
    };
    match id {
        // AC/skin_body, AC/skin_head: Cull Back.
        96 | 97 => p(Cull::Back, true, ShadowPass::CullBack, Kind::Skin),
        // AC/cloth: Cull Off.
        98 => p(Cull::Off, true, ShadowPass::TwoSided, Kind::Item),
        // AC/hair: Cull Back.
        99 => p(Cull::Back, true, ShadowPass::CullBack, Kind::Hair),
        // AC/hair_outline: Cull Front, no shadow caster pass.
        100 => p(Cull::Front, true, ShadowPass::None, Kind::Hair),
        // AC/eye, AC/eyebrow: Cull Back, ZWrite Off.
        101 => p(Cull::Back, false, ShadowPass::CullBack, Kind::Eye),
        102 => p(Cull::Back, false, ShadowPass::CullBack, Kind::Overlay),
        // AC/eyelash_up: Cull Off, ZWrite Off.
        103 => p(Cull::Off, false, ShadowPass::TwoSided, Kind::Overlay),
        // AC/eyelid: ZWrite Off, no shadow caster pass.
        104 => p(Cull::Back, false, ShadowPass::None, Kind::Overlay),
        // AC/nail: Cull Back.
        105 => p(Cull::Back, true, ShadowPass::CullBack, Kind::Item),
        // AC/acs: Cull Off.
        _ => p(Cull::Off, true, ShadowPass::TwoSided, Kind::Item),
    }
}

/// The layout of an AiComi shader, by its exact Unity name.
pub fn shader(name: &str) -> Option<&'static Layout> {
    LAYOUTS.iter().copied().find(|l| l.shader == name)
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

/// What the renderer's own module has in place of AiComi's programs, which
/// are long: each is compiled in a module of its own when a material needs
/// it (`source`).
pub const STUB_WGSL: &str = "
const AC_FIRST: u32 = 96u;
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
    };
    for &(name, k, c, width, colour, default) in layout.props {
        let v = value(mat, name, colour, default);
        let at = vector(&mut uniform, k as usize);
        for (slot, x) in at.iter_mut().skip(c as usize).zip(v).take(width as usize) {
            *slot = x;
        }
    }
    let mut textures: [Option<Arc<Image>>; SLOTS.len()] = Default::default();
    let (mut bound, mut tiled) = (0u32, 0u32);
    for (i, name) in layout.textures.iter().enumerate() {
        if let Some(t) = mat.textures.get(*name) {
            bound |= 1 << i;
            if t.image.repeat {
                tiled |= 1 << i;
            }
            textures[i] = Some(t.image.clone());
        }
    }
    uniform.p0 = [bound as f32, tiled as f32, 0.0, 0.0];
    MaterialDesc {
        kind: pass.kind,
        queue: if mat.render_queue > 0 { mat.render_queue } else { 2000 },
        blended: false,
        blend: pass.blend,
        outline: layout.line,
        zwrite: pass.zwrite,
        prepass: false,
        stencil: Stencil::None,
        stencil_ref: 0,
        shadow: pass.shadow,
        uniform,
        textures,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn names_match_whole() {
        assert_eq!(shader("AC/skin_body").map(|l| l.id), Some(96));
        assert!(shader("AC/skin_body_x").is_none());
        assert!(shader("Shader Forge/main_skin").is_none());
    }

    #[test]
    fn properties_land_where_the_game_keeps_them() {
        let layout = shader("AC/skin_body").unwrap();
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
    fn other_shaders_cull_nothing() {
        let d = MaterialDesc::new(None);
        assert_eq!(cull(d.uniform.info[2]), Cull::Off);
        assert!(source(d.uniform.info[2]).is_none());
        assert!(source(96).is_some());
    }
}
