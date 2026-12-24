// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Typed views of the Unity object classes Koikatsu content is made of,
//! built from the dynamic values the type-tree decoder produces.
//!
//! Conventions are kept as stored: left-handed, Y up, clockwise front faces,
//! row-major matrices, textures with row 0 at the bottom.

use crate::value::{PPtr, UObject, UValue};
use crate::{Error, Result};
use rayon::prelude::*;

fn missing(what: &str) -> Error {
    Error::Format(format!("missing or malformed field {what}"))
}

fn pptrs(o: &UObject, name: &str) -> Vec<PPtr> {
    o.array(name)
        .map(|a| a.iter().filter_map(UValue::as_pptr).collect())
        .unwrap_or_default()
}

// ---------------------------------------------------------------- hierarchy

#[derive(Debug, Clone)]
pub struct GameObject {
    pub name: String,
    pub active: bool,
    pub layer: i32,
    pub components: Vec<PPtr>,
}

impl GameObject {
    pub fn read(o: &UObject) -> Result<Self> {
        let components = o
            .array("m_Component")
            .ok_or_else(|| missing("m_Component"))?
            .iter()
            .filter_map(|c| c.get("component").or_else(|| c.get("second")).and_then(UValue::as_pptr))
            .collect();
        Ok(Self {
            name: o.str("m_Name").unwrap_or_default().to_string(),
            active: o.bool("m_IsActive").unwrap_or(true),
            layer: o.i64("m_Layer").unwrap_or(0) as i32,
            components,
        })
    }
}

#[derive(Debug, Clone)]
pub struct Transform {
    pub game_object: PPtr,
    pub rotation: [f32; 4],
    pub position: [f32; 3],
    pub scale: [f32; 3],
    pub children: Vec<PPtr>,
    pub father: PPtr,
}

impl Transform {
    pub fn read(o: &UObject) -> Result<Self> {
        Ok(Self {
            game_object: o.pptr("m_GameObject").ok_or_else(|| missing("m_GameObject"))?,
            rotation: o
                .get("m_LocalRotation")
                .and_then(UValue::floats)
                .ok_or_else(|| missing("m_LocalRotation"))?,
            position: o
                .get("m_LocalPosition")
                .and_then(UValue::floats)
                .ok_or_else(|| missing("m_LocalPosition"))?,
            scale: o
                .get("m_LocalScale")
                .and_then(UValue::floats)
                .ok_or_else(|| missing("m_LocalScale"))?,
            children: pptrs(o, "m_Children"),
            father: o.pptr("m_Father").unwrap_or_default(),
        })
    }
}

#[derive(Debug, Clone)]
pub struct Renderer {
    pub game_object: PPtr,
    pub enabled: bool,
    /// 0 off, 1 on, 2 two-sided, 3 shadows only (the mesh itself is not drawn).
    pub cast_shadows: i32,
    pub receive_shadows: bool,
    pub materials: Vec<PPtr>,
    /// Skinned renderers only.
    pub mesh: PPtr,
    pub bones: Vec<PPtr>,
    pub root_bone: PPtr,
    /// Skinned renderers only: centre and half size of the culling box
    /// (`m_AABB`), in the space of the root bone.
    pub aabb: Option<([f32; 3], [f32; 3])>,
    pub blend_shape_weights: Vec<f32>,
    /// The baked lightmap the renderer reads, 65535 (or more) for none, and
    /// where its part of that lightmap lies: scale x, y and offset x, y.
    pub lightmap_index: u32,
    pub lightmap_scale_offset: [f32; 4],
    /// False when the renderer's use of reflection probes is switched off
    /// (`m_ReflectionProbeUsage` 0): it reflects the scene's default.
    pub reflection_probes: bool,
}

impl Renderer {
    /// Reads a MeshRenderer or SkinnedMeshRenderer.
    pub fn read(o: &UObject) -> Result<Self> {
        Ok(Self {
            game_object: o.pptr("m_GameObject").ok_or_else(|| missing("m_GameObject"))?,
            enabled: o.bool("m_Enabled").unwrap_or(true),
            cast_shadows: o.i64("m_CastShadows").unwrap_or(1) as i32,
            receive_shadows: o.bool("m_ReceiveShadows").unwrap_or(true),
            materials: pptrs(o, "m_Materials"),
            mesh: o.pptr("m_Mesh").unwrap_or_default(),
            bones: pptrs(o, "m_Bones"),
            root_bone: o.pptr("m_RootBone").unwrap_or_default(),
            aabb: aabb(o, "m_AABB"),
            blend_shape_weights: o
                .array("m_BlendShapeWeights")
                .map(|a| a.iter().filter_map(UValue::as_f32).collect())
                .unwrap_or_default(),
            reflection_probes: o.i64("m_ReflectionProbeUsage").unwrap_or(1) != 0,
            lightmap_index: o.i64("m_LightmapIndex").unwrap_or(0xFFFF) as u32,
            lightmap_scale_offset: o
                .get("m_LightmapTilingOffset")
                .and_then(|v| {
                    Some([
                        v.get("x")?.as_f32()?,
                        v.get("y")?.as_f32()?,
                        v.get("z")?.as_f32()?,
                        v.get("w")?.as_f32()?,
                    ])
                })
                .unwrap_or([1.0, 1.0, 0.0, 0.0]),
        })
    }
}

/// Reads an `AABB` field: centre and half size.
fn aabb(o: &UObject, name: &str) -> Option<([f32; 3], [f32; 3])> {
    let b = o.get(name)?;
    Some((b.get("m_Center")?.floats::<3>()?, b.get("m_Extent")?.floats::<3>()?))
}

#[derive(Debug, Clone)]
pub struct MeshFilter {
    pub game_object: PPtr,
    pub mesh: PPtr,
}

impl MeshFilter {
    pub fn read(o: &UObject) -> Result<Self> {
        Ok(Self {
            game_object: o.pptr("m_GameObject").ok_or_else(|| missing("m_GameObject"))?,
            mesh: o.pptr("m_Mesh").unwrap_or_default(),
        })
    }
}

// --------------------------------------------------------------------- mesh

#[derive(Debug, Clone, Copy)]
pub struct SubMesh {
    pub first_index: u32,
    pub index_count: u32,
    /// 0 = triangles.
    pub topology: u32,
}

#[derive(Debug, Clone, Copy, Default)]
pub struct BoneWeight {
    pub weights: [f32; 4],
    pub bones: [u32; 4],
}

#[derive(Debug, Clone, Copy)]
pub struct BlendShapeVertex {
    pub index: u32,
    pub position: [f32; 3],
    pub normal: [f32; 3],
}

#[derive(Debug, Clone)]
pub struct BlendShape {
    pub name: String,
    /// Deltas of the final frame (Koikatsu shapes have one frame each).
    pub vertices: Vec<BlendShapeVertex>,
    pub full_weight: f32,
}

#[derive(Debug, Clone, Default)]
pub struct Mesh {
    pub name: String,
    pub positions: Vec<[f32; 3]>,
    pub normals: Vec<[f32; 3]>,
    pub tangents: Vec<[f32; 4]>,
    pub colors: Vec<[f32; 4]>,
    pub uv: [Vec<[f32; 2]>; 4],
    pub indices: Vec<u32>,
    pub submeshes: Vec<SubMesh>,
    pub skin: Vec<BoneWeight>,
    /// Row-major 4x4 matrices, one per bone.
    pub bind_poses: Vec<[f32; 16]>,
    pub blend_shapes: Vec<BlendShape>,
    /// Centre and half size of the mesh's box (`m_LocalAABB`).
    pub local_aabb: Option<([f32; 3], [f32; 3])>,
}

fn half_to_f32(h: u16) -> f32 {
    let sign = if h & 0x8000 != 0 { -1.0 } else { 1.0 };
    let exp = (h >> 10) & 0x1f;
    let frac = (h & 0x3ff) as f32;
    sign * match exp {
        0 => frac * 2f32.powi(-24),
        31 => {
            if frac == 0.0 {
                f32::INFINITY
            } else {
                f32::NAN
            }
        }
        e => (1.0 + frac / 1024.0) * 2f32.powi(e as i32 - 15),
    }
}

impl Mesh {
    /// Where the vertices lie when they are not in the object itself: in a
    /// file beside it, as a big mesh's can be since Unity 2018.
    pub fn stream(o: &UObject) -> Option<StreamRef> {
        StreamRef::read(o)
    }

    /// Reads a mesh that holds its own vertices.
    pub fn read(o: &UObject) -> Result<Self> {
        Self::read_streamed(o, None)
    }

    /// Reads a mesh, its vertices from `streamed` where given (`stream`).
    pub fn read_streamed(o: &UObject, streamed: Option<&[u8]>) -> Result<Self> {
        let mut m = Mesh {
            name: o.str("m_Name").unwrap_or_default().to_string(),
            ..Default::default()
        };
        m.local_aabb = aabb(o, "m_LocalAABB");
        if o.i64("m_MeshCompression").unwrap_or(0) != 0 {
            return Err(Error::Format(format!(
                "mesh {} uses packed compression, not supported yet",
                m.name
            )));
        }

        // Indices.
        let ib = o.bytes("m_IndexBuffer").ok_or_else(|| missing("m_IndexBuffer"))?;
        let wide = o.i64("m_IndexFormat").unwrap_or(0) == 1;
        m.indices = if wide {
            ib.chunks_exact(4)
                .map(|c| u32::from_le_bytes(c.try_into().unwrap()))
                .collect()
        } else {
            ib.chunks_exact(2)
                .map(|c| u16::from_le_bytes(c.try_into().unwrap()) as u32)
                .collect()
        };
        let index_size = if wide { 4 } else { 2 };
        for s in o.array("m_SubMeshes").unwrap_or_default() {
            let s = s.as_object().ok_or_else(|| missing("m_SubMeshes"))?;
            let base = s.i64("baseVertex").unwrap_or(0) as u32;
            let first_index = s.i64("firstByte").unwrap_or(0) as u32 / index_size;
            let index_count = s.i64("indexCount").unwrap_or(0) as u32;
            if base != 0 {
                for i in m
                    .indices
                    .iter_mut()
                    .skip(first_index as usize)
                    .take(index_count as usize)
                {
                    *i += base;
                }
            }
            m.submeshes.push(SubMesh {
                first_index,
                index_count,
                topology: s.i64("topology").unwrap_or(0) as u32,
            });
        }

        // Vertex streams.
        let vd = o
            .get("m_VertexData")
            .and_then(UValue::as_object)
            .ok_or_else(|| missing("m_VertexData"))?;
        let count = vd.i64("m_VertexCount").unwrap_or(0) as usize;
        let data = match streamed {
            Some(data) => data,
            None => vd.bytes("m_DataSize").ok_or_else(|| missing("m_DataSize"))?,
        };
        struct Chan {
            stream: usize,
            offset: usize,
            format: u8,
            dim: usize,
        }
        let chans: Vec<Chan> = vd
            .array("m_Channels")
            .unwrap_or_default()
            .iter()
            .filter_map(UValue::as_object)
            .map(|c| Chan {
                stream: c.i64("stream").unwrap_or(0) as usize,
                offset: c.i64("offset").unwrap_or(0) as usize,
                format: c.i64("format").unwrap_or(0) as u8,
                dim: (c.i64("dimension").unwrap_or(0) & 0xf) as usize,
            })
            .collect();
        // Unity 2019 and later have 14 channels (position, normal, tangent,
        // colour, uv0..uv7, blend weights, blend indices) and the
        // `VertexFormat` enum: Float, Float16, UNorm8, SNorm8, UNorm16,
        // SNorm16, UInt8, SInt8, UInt16, SInt16, UInt32, SInt32. Before 2017
        // there were 8 channels (position, normal, colour, uv0..uv3,
        // tangent) and the formats float, half, colour byte, byte, u32.
        let modern = chans.len() >= 14;
        let fmt_size = |f: u8| match (modern, f) {
            (false, 0 | 4) => 4,
            (false, 1) => 2,
            (false, _) => 1,
            (true, 0 | 10 | 11) => 4,
            (true, 1 | 4 | 5 | 8 | 9) => 2,
            (true, _) => 1,
        };
        let stream_count = chans
            .iter()
            .filter(|c| c.dim > 0)
            .map(|c| c.stream + 1)
            .max()
            .unwrap_or(0);
        let mut strides = vec![0usize; stream_count];
        for c in chans.iter().filter(|c| c.dim > 0) {
            strides[c.stream] = strides[c.stream].max(c.offset + c.dim * fmt_size(c.format));
        }
        let mut stream_off = vec![0usize; stream_count];
        let mut off = 0usize;
        for s in 0..stream_count {
            stream_off[s] = off;
            off += strides[s] * count;
            off = (off + 15) & !15;
        }
        let read = |c: &Chan, want: usize, default_w: f32| -> Result<Vec<[f32; 4]>> {
            let mut out = Vec::with_capacity(count);
            let stride = strides[c.stream];
            let size = fmt_size(c.format);
            for v in 0..count {
                let base = stream_off[c.stream] + v * stride + c.offset;
                let raw = data.get(base..base + c.dim * size).ok_or(Error::Eof)?;
                let mut val = [0.0, 0.0, 0.0, default_w];
                for (k, slot) in val.iter_mut().enumerate().take(c.dim.min(want)) {
                    let b = &raw[k * size..(k + 1) * size];
                    *slot = match (modern, c.format) {
                        (false, 0) => f32::from_le_bytes(b.try_into().unwrap()),
                        (false, 1) => half_to_f32(u16::from_le_bytes(b.try_into().unwrap())),
                        (false, 2) => b[0] as f32 / 255.0,
                        (false, 3) => b[0] as f32,
                        (false, _) => u32::from_le_bytes(b.try_into().unwrap()) as f32,
                        (true, 0) => f32::from_le_bytes(b.try_into().unwrap()),
                        (true, 1) => half_to_f32(u16::from_le_bytes(b.try_into().unwrap())),
                        (true, 2) => b[0] as f32 / 255.0,
                        (true, 3) => (b[0] as i8 as f32 / 127.0).max(-1.0),
                        (true, 4) => u16::from_le_bytes(b.try_into().unwrap()) as f32 / 65535.0,
                        (true, 5) => (i16::from_le_bytes(b.try_into().unwrap()) as f32 / 32767.0).max(-1.0),
                        (true, 6) => b[0] as f32,
                        (true, 7) => b[0] as i8 as f32,
                        (true, 8) => u16::from_le_bytes(b.try_into().unwrap()) as f32,
                        (true, 9) => i16::from_le_bytes(b.try_into().unwrap()) as f32,
                        (true, 10) => u32::from_le_bytes(b.try_into().unwrap()) as f32,
                        (true, _) => i32::from_le_bytes(b.try_into().unwrap()) as f32,
                    };
                }
                out.push(val);
            }
            Ok(out)
        };
        let v3 = |v: Vec<[f32; 4]>| v.into_iter().map(|a| [a[0], a[1], a[2]]).collect::<Vec<_>>();
        let v2 = |v: Vec<[f32; 4]>| v.into_iter().map(|a| [a[0], a[1]]).collect::<Vec<_>>();
        let mut weights = None;
        let mut indices = None;
        for (i, c) in chans.iter().enumerate() {
            if c.dim == 0 {
                continue;
            }
            match (modern, i) {
                (_, 0) => m.positions = v3(read(c, 3, 0.0)?),
                (_, 1) => m.normals = v3(read(c, 3, 0.0)?),
                (false, 2) | (true, 3) => m.colors = read(c, 4, 1.0)?,
                (false, 3..=6) => m.uv[i - 3] = v2(read(c, 2, 0.0)?),
                (true, 4..=7) => m.uv[i - 4] = v2(read(c, 2, 0.0)?),
                (false, 7) | (true, 2) => m.tangents = read(c, 4, 1.0)?,
                (true, 12) => weights = Some((c.dim, read(c, 4, 0.0)?)),
                (true, 13) => indices = Some(read(c, 4, 0.0)?),
                _ => {}
            }
        }
        // Skin weights in the vertex data (Unity 2019 and later). With
        // fewer weights than indices, the last weight is what the others
        // leave of 1; one bone and no weights means a weight of 1.
        if let Some(indices) = indices {
            let (dim, weights) = weights.unwrap_or((0, vec![[0.0; 4]; indices.len()]));
            for (b, w) in indices.iter().zip(&weights) {
                let mut bw = BoneWeight::default();
                let mut left: f32 = 1.0;
                for k in 0..4 {
                    bw.bones[k] = b[k] as u32;
                    bw.weights[k] = if k < dim {
                        w[k]
                    } else if k == dim {
                        left.max(0.0)
                    } else {
                        0.0
                    };
                    left -= bw.weights[k];
                }
                m.skin.push(bw);
            }
        }

        // Skinning.
        for s in o.array("m_Skin").unwrap_or_default() {
            let s = s.as_object().ok_or_else(|| missing("m_Skin"))?;
            let mut bw = BoneWeight::default();
            for (name, v) in &s.fields {
                let Some(idx) = name
                    .as_bytes()
                    .get(name.len().wrapping_sub(2))
                    .map(|b| (b - b'0') as usize)
                else {
                    continue;
                };
                if idx > 3 {
                    continue;
                }
                if name.starts_with("weight") {
                    bw.weights[idx] = v.as_f32().unwrap_or(0.0);
                } else if name.starts_with("boneIndex") {
                    bw.bones[idx] = v.as_i64().unwrap_or(0) as u32;
                }
            }
            m.skin.push(bw);
        }
        for b in o.array("m_BindPose").unwrap_or_default() {
            m.bind_poses
                .push(b.floats::<16>().ok_or_else(|| missing("m_BindPose"))?);
        }

        // Blend shapes.
        if let Some(shapes) = o.get("m_Shapes").and_then(UValue::as_object) {
            let verts = shapes.array("vertices").unwrap_or_default();
            let frames = shapes.array("shapes").unwrap_or_default();
            let weights = shapes.array("fullWeights").unwrap_or_default();
            for ch in shapes.array("channels").unwrap_or_default() {
                let ch = ch.as_object().ok_or_else(|| missing("channels"))?;
                let frame_count = ch.i64("frameCount").unwrap_or(0) as usize;
                if frame_count == 0 {
                    continue;
                }
                let last = ch.i64("frameIndex").unwrap_or(0) as usize + frame_count - 1;
                let Some(frame) = frames.get(last).and_then(UValue::as_object) else {
                    continue;
                };
                let first = frame.i64("firstVertex").unwrap_or(0) as usize;
                let n = frame.i64("vertexCount").unwrap_or(0) as usize;
                let mut vertices = Vec::with_capacity(n);
                for v in verts.iter().skip(first).take(n) {
                    let v = v.as_object().ok_or_else(|| missing("vertices"))?;
                    vertices.push(BlendShapeVertex {
                        index: v.i64("index").unwrap_or(0) as u32,
                        position: v.get("vertex").and_then(UValue::floats).unwrap_or_default(),
                        normal: v.get("normal").and_then(UValue::floats).unwrap_or_default(),
                    });
                }
                m.blend_shapes.push(BlendShape {
                    name: ch.str("name").unwrap_or_default().to_string(),
                    vertices,
                    full_weight: weights.get(last).and_then(UValue::as_f32).unwrap_or(100.0),
                });
            }
        }
        Ok(m)
    }
}

// ----------------------------------------------------------------- material

#[derive(Debug, Clone)]
pub struct TexEnv {
    pub texture: PPtr,
    pub scale: [f32; 2],
    pub offset: [f32; 2],
}

#[derive(Debug, Clone, Default)]
pub struct Material {
    pub name: String,
    pub shader: PPtr,
    pub keywords: String,
    pub render_queue: i32,
    pub textures: Vec<(String, TexEnv)>,
    pub floats: Vec<(String, f32)>,
    pub colors: Vec<(String, [f32; 4])>,
}

/// A material's keywords, separated by spaces: `m_ShaderKeywords` as it is,
/// or the names of `m_ValidKeywords`, which newer Unity stores in its place.
fn keywords(o: &UObject) -> String {
    if let Some(s) = o.str("m_ShaderKeywords") {
        return s.to_string();
    }
    let names: Vec<&str> = o
        .array("m_ValidKeywords")
        .unwrap_or_default()
        .iter()
        .filter_map(|v| v.as_str())
        .collect();
    names.join(" ")
}

impl Material {
    pub fn read(o: &UObject) -> Result<Self> {
        let mut m = Material {
            name: o.str("m_Name").unwrap_or_default().to_string(),
            shader: o.pptr("m_Shader").unwrap_or_default(),
            keywords: keywords(o),
            render_queue: o.i64("m_CustomRenderQueue").unwrap_or(-1) as i32,
            ..Default::default()
        };
        let props = o
            .get("m_SavedProperties")
            .and_then(UValue::as_object)
            .ok_or_else(|| missing("m_SavedProperties"))?;
        // Keys are plain strings, or `{name}` structs in older files.
        let key = |v: &UValue| -> Option<String> {
            let k = v.get("first")?;
            k.as_str()
                .or_else(|| k.get("name").and_then(UValue::as_str))
                .map(str::to_string)
        };
        for e in props.array("m_TexEnvs").unwrap_or_default() {
            let (Some(k), Some(v)) = (key(e), e.get("second").and_then(UValue::as_object)) else {
                continue;
            };
            m.textures.push((
                k,
                TexEnv {
                    texture: v.pptr("m_Texture").unwrap_or_default(),
                    scale: v.get("m_Scale").and_then(UValue::floats).unwrap_or([1.0, 1.0]),
                    offset: v.get("m_Offset").and_then(UValue::floats).unwrap_or([0.0, 0.0]),
                },
            ));
        }
        for e in props.array("m_Floats").unwrap_or_default() {
            if let (Some(k), Some(v)) = (key(e), e.get("second").and_then(UValue::as_f32)) {
                m.floats.push((k, v));
            }
        }
        for e in props.array("m_Colors").unwrap_or_default() {
            if let (Some(k), Some(v)) = (key(e), e.get("second").and_then(UValue::floats)) {
                m.colors.push((k, v));
            }
        }
        Ok(m)
    }

    pub fn texture(&self, name: &str) -> Option<&TexEnv> {
        self.textures.iter().find(|(k, _)| k == name).map(|(_, v)| v)
    }
    pub fn float(&self, name: &str) -> Option<f32> {
        self.floats.iter().find(|(k, _)| k == name).map(|(_, v)| *v)
    }
    pub fn color(&self, name: &str) -> Option<[f32; 4]> {
        self.colors.iter().find(|(k, _)| k == name).map(|(_, v)| *v)
    }
}

/// Name of a Shader object (`Shader Forge/main_skin`, ...).
pub fn shader_name(o: &UObject) -> Option<String> {
    o.path("m_ParsedForm.m_Name")
        .and_then(UValue::as_str)
        .filter(|s| !s.is_empty())
        .or_else(|| o.str("m_Name"))
        .map(str::to_string)
}

/// The compiled Direct3D 11 programs of a Shader object, decompressed: the
/// DXBC programs one after the other, each followed by its bindings. A
/// bundle carries its own copy of every shader it uses, compiled with the
/// settings of the project that built it.
pub fn shader_d3d11_programs(o: &UObject) -> Option<Vec<u8>> {
    /// Unity's `ShaderCompilerPlatform` number of Direct3D 11.
    const D3D11: i64 = 4;
    let ints = |name: &str| -> Vec<i64> {
        o.array(name)
            .unwrap_or_default()
            .iter()
            .filter_map(UValue::as_i64)
            .collect()
    };
    let at = ints("platforms").iter().position(|p| *p == D3D11)?;
    let offset = *ints("offsets").get(at)? as usize;
    let packed = *ints("compressedLengths").get(at)? as usize;
    let size = *ints("decompressedLengths").get(at)? as usize;
    let blob = o.bytes("compressedBlob")?.get(offset..offset.checked_add(packed)?)?;
    lz4_flex::block::decompress(blob, size).ok()
}

/// Render state of one shader pass, as far as Renkatsu uses it. Values are
/// Unity's enum numbers.
#[derive(Debug, Clone, PartialEq, Default)]
pub struct ShaderPass {
    pub name: String,
    /// The `LIGHTMODE` tag, upper case, e.g. `FORWARDBASE`.
    pub light_mode: String,
    /// Render queue from the `QUEUE` tag of the pass or its subshader.
    pub queue: Option<i32>,
    /// Faces left out: 0 none, 1 front, 2 back.
    pub cull: i32,
    pub zwrite: bool,
    pub src_blend: i32,
    pub dst_blend: i32,
    pub stencil_ref: i32,
    /// Compare function: 6 is not equal, 8 is always.
    pub stencil_comp: i32,
    /// Operation when the pixel is drawn: 0 keeps, 2 replaces with the reference.
    pub stencil_pass: i32,
    /// Not a pass of the shader itself: the shadow caster pass that its
    /// fallback shader brings.
    pub from_fallback: bool,
}

/// Whether a `Fallback` name leads to a shader with a shadow caster pass.
/// `Diffuse` falls back to `VertexLit`, which has one; `Unlit/Texture` has
/// none.
pub fn fallback_casts_shadows(fallback: &str) -> bool {
    matches!(fallback.rsplit('/').next().unwrap_or(fallback), "Diffuse" | "VertexLit")
}

/// Render queue number for a `QUEUE` tag such as `Transparent+40`.
pub fn parse_queue(tag: &str) -> Option<i32> {
    let tag = tag.trim();
    let split = tag.find(['+', '-']).unwrap_or(tag.len());
    let base = match tag[..split].trim().to_ascii_lowercase().as_str() {
        "background" => 1000,
        "geometry" => 2000,
        "alphatest" => 2450,
        "geometrylast" => 2500,
        "transparent" => 3000,
        "overlay" => 4000,
        _ => return None,
    };
    let offset = match tag[split..].trim() {
        "" => 0,
        rest => rest.replace(' ', "").parse::<i32>().ok()?,
    };
    Some(base + offset)
}

/// Passes of the first subshader of a Shader object, and the shadow caster
/// pass of its fallback when it has none of its own.
pub fn shader_passes(o: &UObject) -> Vec<ShaderPass> {
    fn tag(tags: Option<&UValue>, key: &str) -> Option<String> {
        tags?
            .get("tags")?
            .as_array()?
            .iter()
            .filter_map(UValue::as_object)
            .find(|t| t.str("first").is_some_and(|k| k.eq_ignore_ascii_case(key)))
            .and_then(|t| t.str("second"))
            .map(str::to_string)
    }
    let Some(sub) = o
        .path("m_ParsedForm.m_SubShaders")
        .and_then(UValue::as_array)
        .and_then(|s| s.first())
        .and_then(UValue::as_object)
    else {
        return Vec::new();
    };
    let sub_queue = tag(sub.get("m_Tags"), "QUEUE");
    let mut out = Vec::new();
    for pass in sub.array("m_Passes").unwrap_or_default() {
        let Some(state) = pass.get("m_State").and_then(UValue::as_object) else {
            continue;
        };
        // Each state value is a number with the name of a material property
        // that can replace it. The game's own shaders use plain numbers.
        let num = |path: &str| {
            state
                .path(path)
                .and_then(|v| v.get("val"))
                .and_then(UValue::as_f32)
                .unwrap_or(0.0) as i32
        };
        let tags = state.get("m_Tags");
        out.push(ShaderPass {
            name: state.str("m_Name").unwrap_or_default().to_string(),
            light_mode: tag(tags, "LIGHTMODE").unwrap_or_default().to_ascii_uppercase(),
            queue: tag(tags, "QUEUE")
                .or_else(|| sub_queue.clone())
                .and_then(|q| parse_queue(&q)),
            cull: num("culling"),
            zwrite: num("zWrite") != 0,
            src_blend: num("rtBlend0.srcBlend"),
            dst_blend: num("rtBlend0.destBlend"),
            stencil_ref: num("stencilRef"),
            stencil_comp: num("stencilOp.comp"),
            stencil_pass: num("stencilOp.pass"),
            from_fallback: false,
        });
    }
    // Unity takes a pass the shader lacks from its fallback. The only one
    // that matters here is the shadow caster of Legacy Shaders/VertexLit:
    // back faces left out, nothing cut out.
    let has_caster = out.iter().any(|p| p.light_mode == "SHADOWCASTER");
    let fallback = o.path("m_ParsedForm.m_FallbackName").and_then(UValue::as_str);
    if !has_caster && !out.is_empty() && fallback.is_some_and(fallback_casts_shadows) {
        out.push(ShaderPass {
            name: "SHADOWCASTER".to_string(),
            light_mode: "SHADOWCASTER".to_string(),
            queue: sub_queue.as_deref().and_then(parse_queue),
            cull: 2,
            zwrite: true,
            src_blend: 1,
            from_fallback: true,
            ..Default::default()
        });
    }
    out
}

/// What a shader property holds, from `m_Type` of its entry.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ShaderPropKind {
    /// A colour or a vector: four numbers.
    Vector,
    /// A float or a range.
    Float,
    Texture,
}

/// A property a shader declares, with the value a material that stores
/// none of its own starts from.
#[derive(Debug, Clone, PartialEq)]
pub struct ShaderProp {
    pub name: String,
    pub kind: ShaderPropKind,
    /// `m_DefValue`; a float uses the first number.
    pub default: [f32; 4],
}

/// The properties a Shader object declares (`m_ParsedForm.m_PropInfo`).
pub fn shader_props(o: &UObject) -> Vec<ShaderProp> {
    let Some(props) = o.path("m_ParsedForm.m_PropInfo.m_Props").and_then(UValue::as_array) else {
        return Vec::new();
    };
    props
        .iter()
        .filter_map(UValue::as_object)
        .filter_map(|p| {
            // SerializedProperty types: 0 colour, 1 vector, 2 float,
            // 3 range, 4 texture.
            let kind = match p.i64("m_Type")? {
                0 | 1 => ShaderPropKind::Vector,
                2 | 3 => ShaderPropKind::Float,
                4 => ShaderPropKind::Texture,
                _ => return None,
            };
            let value = |i: usize| p.f32(&format!("m_DefValue[{i}]")).unwrap_or(0.0);
            Some(ShaderProp {
                name: p.str("m_Name")?.to_string(),
                kind,
                default: [value(0), value(1), value(2), value(3)],
            })
        })
        .collect()
}

// -------------------------------------------------------------------- audio

/// An AudioClip's header (Unity 5). The samples are not in the object:
/// `resource` says where they are, an FSB5 bank as FMOD wrote it.
#[derive(Debug, Clone, PartialEq)]
pub struct AudioClip {
    pub name: String,
    pub frequency: u32,
    pub channels: u32,
    pub bits_per_sample: u32,
    /// Seconds.
    pub length: f32,
    /// 0 PCM, 1 Vorbis, 2 ADPCM, 3 MP3 as Unity names them; the bank's own
    /// mode is what decoding goes by.
    pub compression_format: i32,
    /// 0 decompress on load, 1 compressed in memory, 2 streaming.
    pub load_type: i32,
    pub resource: Option<StreamRef>,
}

impl AudioClip {
    pub fn read(o: &UObject) -> Result<Self> {
        let resource = o.get("m_Resource").and_then(UValue::as_object).and_then(|r| {
            let size = r.i64("m_Size")? as u64;
            let path = r.str("m_Source")?;
            (size > 0 && !path.is_empty()).then(|| StreamRef {
                path: path.to_string(),
                offset: r.i64("m_Offset").unwrap_or(0) as u64,
                size,
            })
        });
        Ok(Self {
            name: o.str("m_Name").unwrap_or_default().to_string(),
            frequency: o.i64("m_Frequency").ok_or_else(|| missing("m_Frequency"))? as u32,
            channels: o.i64("m_Channels").ok_or_else(|| missing("m_Channels"))? as u32,
            bits_per_sample: o.i64("m_BitsPerSample").unwrap_or(16) as u32,
            length: o.f32("m_Length").unwrap_or(0.0),
            compression_format: o.i64("m_CompressionFormat").unwrap_or(-1) as i32,
            load_type: o.i64("m_LoadType").unwrap_or(0) as i32,
            resource,
        })
    }
}

// ------------------------------------------------------------------ texture

#[derive(Debug, Clone)]
pub struct Texture2D {
    pub name: String,
    pub width: u32,
    pub height: u32,
    pub format: i32,
    pub mip_count: u32,
    /// 0 repeat, 1 clamp.
    pub wrap_mode: i32,
    /// 0 point, 1 bilinear, 2 trilinear.
    pub filter_mode: i32,
    /// 1 for colour (sRGB) textures, 0 for data textures.
    pub color_space: i32,
    /// Unity's usage of the texture (`m_LightmapFormat`): 0 for a plain
    /// one, otherwise an encoding such as RGBM.
    pub lightmap_format: i32,
    /// Pixel data when embedded in the object.
    pub data: Vec<u8>,
    /// Location of the pixel data when it lives in a `.resS` node.
    pub stream: Option<StreamRef>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct StreamRef {
    pub path: String,
    pub offset: u64,
    pub size: u64,
}

/// Compressed 4 by 4 pixel blocks that graphics cards draw from as they are.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BlockFormat {
    Bc1,
    Bc3,
    Bc7,
}

/// A texture as stored, one entry a mip level.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Blocks {
    pub format: BlockFormat,
    pub levels: Vec<Vec<u8>>,
}

impl StreamRef {
    fn read(o: &UObject) -> Option<Self> {
        let s = o.get("m_StreamData").and_then(UValue::as_object)?;
        let size = s.i64("size")? as u64;
        let path = s.str("path")?;
        (size > 0 && !path.is_empty()).then(|| StreamRef {
            path: path.to_string(),
            offset: s.i64("offset").unwrap_or(0) as u64,
            size,
        })
    }

    pub fn file_name(&self) -> &str {
        self.path.rsplit('/').next().unwrap_or(&self.path)
    }
}

impl Texture2D {
    pub fn read(o: &UObject) -> Result<Self> {
        let settings = o.get("m_TextureSettings").and_then(UValue::as_object);
        let stream = StreamRef::read(o);
        Ok(Self {
            name: o.str("m_Name").unwrap_or_default().to_string(),
            width: o.i64("m_Width").ok_or_else(|| missing("m_Width"))? as u32,
            height: o.i64("m_Height").ok_or_else(|| missing("m_Height"))? as u32,
            format: o.i64("m_TextureFormat").ok_or_else(|| missing("m_TextureFormat"))? as i32,
            mip_count: o.i64("m_MipCount").unwrap_or(1) as u32,
            wrap_mode: settings
                .and_then(|s| s.i64("m_WrapMode").or_else(|| s.i64("m_WrapU")))
                .unwrap_or(0) as i32,
            filter_mode: settings.and_then(|s| s.i64("m_FilterMode")).unwrap_or(1) as i32,
            color_space: o.i64("m_ColorSpace").unwrap_or(0) as i32,
            lightmap_format: o.i64("m_LightmapFormat").unwrap_or(0) as i32,
            data: o.bytes("image data").unwrap_or_default().to_vec(),
            stream,
        })
    }

    /// The blocks in the pixel data `raw`; `None` for a texture stored
    /// another way or of a size cards do not take.
    pub fn blocks(&self, raw: &[u8]) -> Option<Blocks> {
        let (format, bytes) = match self.format {
            10 => (BlockFormat::Bc1, 8),
            12 => (BlockFormat::Bc3, 16),
            25 => (BlockFormat::Bc7, 16),
            _ => return None,
        };
        let mut levels = Vec::new();
        let mut rest = raw;
        for level in 0..self.mip_count.max(1) {
            let side = |full: u32| (full >> level).max(1).div_ceil(4) as usize;
            let Some((data, after)) = rest.split_at_checked(side(self.width) * side(self.height) * bytes) else {
                break;
            };
            levels.push(data.to_vec());
            rest = after;
        }
        let fits = self.width.is_multiple_of(4) && self.height.is_multiple_of(4);
        (fits && !levels.is_empty()).then_some(Blocks { format, levels })
    }

    /// Decodes the top mip level to RGBA8, rows bottom-up as stored.
    /// `data` is the embedded or streamed pixel data.
    pub fn decode_rgba8(&self, data: &[u8]) -> Result<Vec<u8>> {
        let (w, h) = (self.width as usize, self.height as usize);
        let px = w * h;
        let need = |n: usize| data.get(..n).ok_or(Error::Eof);
        let mut out = vec![0u8; px * 4];
        type Decoder = fn(&[u8], usize, usize, &mut [u32]) -> std::result::Result<(), &'static str>;
        // Decodes a band of so many rows, from its own stored bytes.
        let band = |f: Decoder, data: &[u8], out: &mut [u8]| -> Result<()> {
            let mut buf = vec![0u32; out.len() / 4];
            f(data, w, out.len() / 4 / w, &mut buf).map_err(|e| Error::Format(format!("texture decode: {e}")))?;
            for (o, p) in out.chunks_exact_mut(4).zip(&buf) {
                // Decoder output is 0xAARRGGBB.
                o.copy_from_slice(&[(p >> 16) as u8, (p >> 8) as u8, *p as u8, (p >> 24) as u8]);
            }
            Ok(())
        };
        // Blocks of 4 by 4 pixels, `size` bytes each, stand on their own.
        let bc = |f: Decoder, size: usize, out: &mut [u8]| -> Result<()> {
            const ROWS: usize = 64;
            if px == 0 {
                return Ok(());
            }
            let stored = w.div_ceil(4) * size * (ROWS / 4);
            let bands = out.par_chunks_mut(w * 4 * ROWS).enumerate();
            bands.try_for_each(|(i, out)| band(f, data.get(i * stored..).ok_or(Error::Eof)?, out))
        };
        match self.format {
            1 => {
                for (o, a) in out.chunks_exact_mut(4).zip(need(px)?) {
                    o.copy_from_slice(&[255, 255, 255, *a]);
                }
            }
            63 => {
                for (o, r) in out.chunks_exact_mut(4).zip(need(px)?) {
                    o.copy_from_slice(&[*r, 0, 0, 255]);
                }
            }
            3 => {
                for (o, c) in out.chunks_exact_mut(4).zip(need(px * 3)?.chunks_exact(3)) {
                    o.copy_from_slice(&[c[0], c[1], c[2], 255]);
                }
            }
            4 => out.copy_from_slice(need(px * 4)?),
            5 => {
                for (o, c) in out.chunks_exact_mut(4).zip(need(px * 4)?.chunks_exact(4)) {
                    o.copy_from_slice(&[c[1], c[2], c[3], c[0]]);
                }
            }
            14 => {
                for (o, c) in out.chunks_exact_mut(4).zip(need(px * 4)?.chunks_exact(4)) {
                    o.copy_from_slice(&[c[2], c[1], c[0], c[3]]);
                }
            }
            2 | 13 => {
                for (o, c) in out.chunks_exact_mut(4).zip(need(px * 2)?.chunks_exact(2)) {
                    let v = u16::from_le_bytes([c[0], c[1]]);
                    let n = |s: u16| (((v >> s) & 0xf) * 17) as u8;
                    // ARGB4444 keeps alpha in the top nibble, RGBA4444 in the bottom.
                    *<&mut [u8; 4]>::try_from(o).unwrap() = if self.format == 2 {
                        [n(8), n(4), n(0), n(12)]
                    } else {
                        [n(12), n(8), n(4), n(0)]
                    };
                }
            }
            7 => {
                for (o, c) in out.chunks_exact_mut(4).zip(need(px * 2)?.chunks_exact(2)) {
                    let v = u16::from_le_bytes([c[0], c[1]]);
                    let r = ((v >> 11) & 0x1f) as u32;
                    let g = ((v >> 5) & 0x3f) as u32;
                    let b = (v & 0x1f) as u32;
                    o.copy_from_slice(&[(r * 255 / 31) as u8, (g * 255 / 63) as u8, (b * 255 / 31) as u8, 255]);
                }
            }
            17 => {
                for (o, c) in out.chunks_exact_mut(4).zip(need(px * 8)?.chunks_exact(8)) {
                    for k in 0..4 {
                        let f = half_to_f32(u16::from_le_bytes([c[k * 2], c[k * 2 + 1]]));
                        o[k] = (f.clamp(0.0, 1.0) * 255.0 + 0.5) as u8;
                    }
                }
            }
            20 => {
                for (o, c) in out.chunks_exact_mut(4).zip(need(px * 16)?.chunks_exact(16)) {
                    for k in 0..4 {
                        let f = f32::from_le_bytes(c[k * 4..k * 4 + 4].try_into().unwrap());
                        o[k] = (f.clamp(0.0, 1.0) * 255.0 + 0.5) as u8;
                    }
                }
            }
            10 => bc(texture2ddecoder::decode_bc1, 8, &mut out)?,
            12 => bc(texture2ddecoder::decode_bc3, 16, &mut out)?,
            // BC6H holds a high range; what is above white is cut off here.
            24 => bc(texture2ddecoder::decode_bc6_unsigned, 16, &mut out)?,
            25 => bc(texture2ddecoder::decode_bc7, 16, &mut out)?,
            26 => bc(texture2ddecoder::decode_bc4, 8, &mut out)?,
            27 => bc(texture2ddecoder::decode_bc5, 16, &mut out)?,
            28 | 29 if px == 0 => {}
            28 | 29 => band(texture2ddecoder::decode_unity_crunch, data, &mut out)?,
            f => {
                return Err(Error::Format(format!(
                    "texture format {f} is not supported yet ({})",
                    self.name
                )))
            }
        }
        Ok(out)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::Arc;

    fn obj(fields: Vec<(&str, UValue)>) -> UObject {
        UObject {
            ty: Arc::from("AudioClip"),
            fields: fields.into_iter().map(|(n, v)| (Arc::from(n), v)).collect(),
        }
    }

    #[test]
    fn keywords_come_from_either_field() {
        let old = obj(vec![("m_ShaderKeywords", UValue::Str("A B".into()))]);
        assert_eq!(keywords(&old), "A B");
        let names = vec![UValue::Str("_ALPHATEST_ON".into()), UValue::Str("_X".into())];
        let new = obj(vec![("m_ValidKeywords", UValue::Array(names))]);
        assert_eq!(keywords(&new), "_ALPHATEST_ON _X");
        assert_eq!(keywords(&obj(vec![])), "");
    }

    fn texture(width: u32, height: u32, format: i32, mip_count: u32) -> Texture2D {
        Texture2D {
            name: String::new(),
            width,
            height,
            format,
            mip_count,
            color_space: 0,
            wrap_mode: 0,
            filter_mode: 0,
            lightmap_format: 0,
            data: Vec::new(),
            stream: None,
        }
    }

    #[test]
    fn blocks_are_kept_level_by_level() {
        let raw: Vec<u8> = (0..=255).collect();
        // 8 by 4, 4 by 2, 2 by 1 and 1 by 1 pixels: 2, 1, 1 and 1 blocks.
        let blocks = texture(8, 4, 25, 4).blocks(&raw).unwrap();
        assert_eq!(blocks.format, BlockFormat::Bc7);
        let sizes: Vec<usize> = blocks.levels.iter().map(Vec::len).collect();
        assert_eq!(sizes, [32, 16, 16, 16]);
        assert_eq!(blocks.levels.concat(), raw[..80]);
        // A file cut short keeps the levels it has.
        assert_eq!(texture(8, 4, 10, 4).blocks(&raw[..24]).unwrap().levels.len(), 2);
        assert_eq!(texture(8, 4, 10, 4).blocks(&raw[..8]), None);
        assert_eq!(texture(6, 4, 10, 1).blocks(&raw), None);
        assert_eq!(texture(8, 4, 4, 1).blocks(&raw), None);
    }

    #[test]
    fn bands_decode_as_the_whole_picture() {
        let (w, h) = (130, 150);
        let mut seed = 7u32;
        let mut next = || {
            seed = seed.wrapping_mul(1_664_525).wrapping_add(1_013_904_223);
            (seed >> 24) as u8
        };
        let data: Vec<u8> = (0..33 * 38 * 16).map(|_| next()).collect();
        type Decoder = fn(&[u8], usize, usize, &mut [u32]) -> std::result::Result<(), &'static str>;
        let formats: [(i32, Decoder); 6] = [
            (10, texture2ddecoder::decode_bc1),
            (12, texture2ddecoder::decode_bc3),
            (24, texture2ddecoder::decode_bc6_unsigned),
            (25, texture2ddecoder::decode_bc7),
            (26, texture2ddecoder::decode_bc4),
            (27, texture2ddecoder::decode_bc5),
        ];
        for (format, whole) in formats {
            let tex = texture(w as u32, h as u32, format, 1);
            let mut want = vec![0u32; w * h];
            whole(&data, w, h, &mut want).unwrap();
            let want: Vec<u8> = want
                .iter()
                .flat_map(|p| [(p >> 16) as u8, (p >> 8) as u8, *p as u8, (p >> 24) as u8])
                .collect();
            assert!(tex.decode_rgba8(&data).unwrap() == want, "format {format}");
            assert!(tex.decode_rgba8(&data[..data.len() / 3]).is_err(), "format {format}");
        }
    }

    #[test]
    fn audio_clip_reads_its_resource() {
        let resource = obj(vec![
            (
                "m_Source",
                UValue::Str("../abdata/sound/data/se/h/00/00_00.resource".into()),
            ),
            ("m_Offset", UValue::Int(322_912)),
            ("m_Size", UValue::Int(26_432)),
        ]);
        let o = obj(vec![
            ("m_Name", UValue::Str("khse_04".into())),
            ("m_LoadType", UValue::Int(0)),
            ("m_Channels", UValue::Int(2)),
            ("m_Frequency", UValue::Int(44_100)),
            ("m_BitsPerSample", UValue::Int(16)),
            ("m_Length", UValue::Float(0.531_632_661_819_458)),
            ("m_Resource", UValue::Object(Box::new(resource))),
            ("m_CompressionFormat", UValue::Int(1)),
        ]);
        let clip = AudioClip::read(&o).unwrap();
        assert_eq!(
            (clip.name.as_str(), clip.frequency, clip.channels),
            ("khse_04", 44_100, 2)
        );
        assert!((clip.length - 0.5316).abs() < 1e-4);
        let r = clip.resource.unwrap();
        assert_eq!((r.offset, r.size, r.file_name()), (322_912, 26_432, "00_00.resource"));
        // No samples stored: no resource.
        let empty = obj(vec![
            ("m_Channels", UValue::Int(1)),
            ("m_Frequency", UValue::Int(22_050)),
        ]);
        assert!(AudioClip::read(&empty).unwrap().resource.is_none());
    }
}
