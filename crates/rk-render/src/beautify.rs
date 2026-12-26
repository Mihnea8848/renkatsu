// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's screen effects: edge smoothing, sharpening, bloom, a tone curve,
//! a colour table and a vignette. The game runs Kronnect's Beautify; the
//! passes, their sizes and how a setting becomes a shader value follow
//! `BeautifyRenderPass` in the game's own code.

use crate::effects::{Frame, HDR_FORMAT};
use crate::material::linear;
use bytemuck::{Pod, Zeroable};
use rk_chara::Image;
use std::collections::HashMap;
use std::sync::Arc;
use wgpu::util::DeviceExt;

/// `PYRAMID_COUNT_BLOOM`: how often the bloom's picture is halved.
const BLOOM_LEVELS: usize = 5;

/// The far plane of the game's camera, which the effects' depths count in.
pub const GAME_FAR: f32 = 1000.0;

/// The curve that brings bright light into the screen's range.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Tone {
    /// `ACESFitted`, the character maker's.
    Aces,
    /// `AGX` with its gamma, every map's.
    Agx(f32),
}

const WGSL: &str = concat!(include_str!("look.wgsl"), include_str!("beautify.wgsl"));

/// `Beautify.Universal.Beautify`, by the names of its settings.
#[derive(Debug, Clone)]
pub struct Beautify {
    pub sharpen_intensity: f32,
    pub sharpen_depth_threshold: f32,
    /// The depths between which it sharpens, over the far plane.
    pub sharpen_depths: [f32; 2],
    pub sharpen_relaxation: f32,
    pub sharpen_clamp: f32,
    pub antialias_strength: f32,
    pub antialias_depth_threshold: f32,
    pub antialias_spread: f32,
    pub antialias_depth_attenuation: f32,
    pub tone: Tone,
    pub exposure: f32,
    pub tone_brightness: f32,
    pub max_input: f32,
    pub saturate: f32,
    pub brightness: f32,
    pub contrast: f32,
    pub daltonize: f32,
    pub sepia: f32,
    /// The colour table and how much of it.
    pub lut: Option<Arc<Image>>,
    pub lut_intensity: f32,
    /// 0 switches the bloom off.
    pub bloom_intensity: f32,
    pub bloom_threshold: f32,
    pub bloom_conservative: bool,
    pub bloom_spread: f32,
    pub bloom_max: f32,
    pub bloom_depth_atten: f32,
    pub bloom_near_atten: f32,
    /// 1 to 10: how close to the frame's size the bloom works.
    pub bloom_resolution: f32,
    /// The rings and fade; both rings at 0 switch the vignette off.
    pub vignette_outer: f32,
    pub vignette_inner: f32,
    pub vignette_fade: f32,
    /// sRGB, with how much of it.
    pub vignette_color: [f32; 4],
}

impl Default for Beautify {
    fn default() -> Self {
        Self::maker()
    }
}

impl Beautify {
    /// `VP_CustomScene`, the character maker's.
    pub fn maker() -> Self {
        Self {
            sharpen_intensity: 4.0,
            sharpen_depth_threshold: 0.035,
            sharpen_depths: [0.0, 0.145],
            sharpen_relaxation: 0.01,
            sharpen_clamp: 0.15,
            antialias_strength: 20.0,
            antialias_depth_threshold: 1e-6,
            antialias_spread: 3.0,
            antialias_depth_attenuation: 40.0,
            tone: Tone::Aces,
            exposure: 1.0,
            tone_brightness: 1.6,
            max_input: 1000.0,
            saturate: 1.3,
            brightness: 1.0,
            contrast: 1.0,
            daltonize: 0.2,
            sepia: 0.0,
            lut: None,
            lut_intensity: 1.0,
            bloom_intensity: 1.1,
            bloom_threshold: 0.98,
            bloom_conservative: false,
            bloom_spread: 0.5,
            bloom_max: 2.9,
            bloom_depth_atten: 0.05,
            bloom_near_atten: 0.1,
            bloom_resolution: 1.0,
            vignette_outer: 0.0,
            vignette_inner: 0.0,
            vignette_fade: 0.0,
            vignette_color: [0.0, 0.0, 0.0, 1.0],
        }
    }

    /// `VP_map02_classroom_time1`, the classroom's. Every map of the game
    /// has the same effects with its own amounts.
    pub fn classroom(lut: Option<Arc<Image>>) -> Self {
        Self {
            sharpen_depths: [0.0, 1.1],
            tone: Tone::Agx(3.5),
            exposure: 1.75,
            tone_brightness: 1.75,
            max_input: 5.0,
            saturate: 1.0,
            daltonize: 0.5,
            lut,
            bloom_intensity: 2.0,
            bloom_threshold: 1.1,
            bloom_conservative: true,
            bloom_spread: 0.7,
            bloom_max: 2.0,
            bloom_depth_atten: 0.25,
            bloom_near_atten: 1.0,
            bloom_resolution: 10.0,
            vignette_outer: 0.3,
            vignette_inner: 1.0,
            ..Self::maker()
        }
    }

    /// A part of the way, 0 to 1, from this to `to`. `None` with another tone
    /// curve or colour table. What else differs is the scene's: its bloom
    /// and its vignette.
    pub fn toward(&self, to: &Self, part: f32) -> Option<Self> {
        let same_table = match (&self.lut, &to.lut) {
            (Some(a), Some(b)) => Arc::ptr_eq(a, b),
            (a, b) => a.is_none() && b.is_none(),
        };
        if self.tone != to.tone || !same_table {
            return None;
        }
        let mix = |a: f32, b: f32| a + (b - a) * part;
        // Rings at 0 darken the corners still. One side without a vignette
        // has the other's, without its colour.
        let vignette = |own: &Self, other: &Self| {
            let (b, alpha) = if own.vignetted() {
                (own, own.vignette_color[3])
            } else {
                (other, 0.0)
            };
            let [red, green, blue, _] = b.vignette_color;
            let rings = [b.vignette_outer, b.vignette_inner, b.vignette_fade];
            (rings, [red, green, blue, alpha])
        };
        let ((from, from_color), (rings, color)) = (vignette(self, to), vignette(to, self));
        Some(Self {
            bloom_intensity: mix(self.bloom_intensity, to.bloom_intensity),
            bloom_threshold: mix(self.bloom_threshold, to.bloom_threshold),
            bloom_spread: mix(self.bloom_spread, to.bloom_spread),
            vignette_outer: mix(from[0], rings[0]),
            vignette_inner: mix(from[1], rings[1]),
            vignette_fade: mix(from[2], rings[2]),
            vignette_color: std::array::from_fn(|i| mix(from_color[i], color[i])),
            ..to.clone()
        })
    }

    fn vignetted(&self) -> bool {
        self.vignette_outer > 0.0 || self.vignette_inner > 0.0 || self.vignette_fade > 0.0
    }
}

/// The sizes of the bloom's pictures, the largest first
/// (`DoBloomAndFlares`).
pub fn bloom_sizes(b: &Beautify, width: u32, height: u32) -> [[u32; 2]; BLOOM_LEVELS + 1] {
    let t = (b.bloom_resolution / 10.0).clamp(0.0, 1.0);
    let mut size = ((512.0 + (width as f32 - 512.0) * t) * 0.25) as u32 * 4;
    let aspect = height as f32 / width as f32;
    std::array::from_fn(|_| {
        let level = [size.max(1), ((size as f32 * aspect) as u32).max(1)];
        size /= 2;
        level
    })
}

/// `Fx` in `beautify.wgsl`.
#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
pub(crate) struct Uniform {
    src: [f32; 4],
    depth: [f32; 4],
    sharpen: [f32; 4],
    pub params: [f32; 4],
    antialias: [f32; 4],
    bloom: [f32; 4],
    bloom2: [f32; 4],
    pub tone: [f32; 4],
    pub boost: [f32; 4],
    vignette: [f32; 4],
    vignette2: [f32; 4],
    vignette_color: [f32; 4],
    own: [f32; 4],
}

/// `UpdateMaterialProperties`, `UpdateMaterialBloomIntensityAndThreshold`
/// and `DoVignette`, in a project with linear colours.
pub(crate) fn uniform(b: &Beautify, near: f32, far: f32, lut: bool) -> Uniform {
    let [from, to] = b.sharpen_depths;
    Uniform {
        src: [0.0; 4],
        depth: [near, far, GAME_FAR, 0.0],
        sharpen: [
            b.sharpen_intensity,
            b.sharpen_depth_threshold + 1e-6,
            b.sharpen_clamp,
            b.sharpen_relaxation,
        ],
        params: [b.sepia, b.daltonize, (from + to) * 0.5, (to - from).abs() * 0.5],
        antialias: [
            b.antialias_strength,
            b.antialias_depth_threshold,
            b.antialias_depth_attenuation * 10.0,
            b.antialias_spread,
        ],
        bloom: [
            if b.bloom_intensity > 0.0 {
                b.bloom_intensity + 1e-4
            } else {
                0.0
            },
            b.bloom_max,
            if b.bloom_conservative { 1.0 } else { 0.0 },
            b.bloom_threshold * b.bloom_threshold,
        ],
        bloom2: [
            b.bloom_depth_atten,
            b.bloom_near_atten / GAME_FAR + 1e-5,
            0.05 + (0.95 - 0.05) * b.bloom_spread.clamp(0.0, 1.0),
            0.0,
        ],
        tone: [
            b.exposure,
            b.tone_brightness,
            b.max_input,
            if lut { b.lut_intensity } else { 0.0 },
        ],
        boost: [
            b.brightness,
            1.0 + (b.contrast - 1.0) / 2.2,
            b.saturate,
            match b.tone {
                Tone::Aces => 0.0,
                Tone::Agx(gamma) => gamma,
            },
        ],
        vignette: [0.5, 0.5, 1.0, 1.0 - b.vignette_outer],
        vignette2: [
            1.0 - b.vignette_inner,
            b.vignette_fade,
            1.0,
            if b.vignetted() { 1.0 } else { 0.0 },
        ],
        vignette_color: linear(b.vignette_color),
        own: [0.0; 4],
    }
}

/// The numbers of the picture for the characters of `own`: `b`'s in all but
/// the colours.
fn own_uniform(b: &Beautify, f: &Frame, own: &crate::effects::Own) -> Uniform {
    use crate::effects::Colors;
    let base = uniform(b, f.near, f.far, false);
    match own.colors {
        Colors::Filter(c) => Uniform {
            params: [0.0, 0.0, base.params[2], base.params[3]],
            own: [1.0, c.exposure, c.blend.clamp(0.0, 1.0), 0.0],
            ..base
        },
        Colors::ToneCurve(c) => {
            let theirs = uniform(c, f.near, f.far, own.lut.is_some());
            Uniform {
                params: [theirs.params[0], theirs.params[1], base.params[2], base.params[3]],
                tone: theirs.tone,
                boost: theirs.boost,
                ..base
            }
        }
    }
}

struct Targets {
    sizes: [[u32; 2]; BLOOM_LEVELS + 1],
    down: [wgpu::TextureView; BLOOM_LEVELS + 1],
    up: [wgpu::TextureView; BLOOM_LEVELS],
    /// Between the two directions of each level's blur.
    blur: [wgpu::TextureView; BLOOM_LEVELS],
}

/// The effects' GPU side, made the first time a frame asks for them.
pub(crate) struct Gpu {
    layout: wgpu::BindGroupLayout,
    sampler: wgpu::Sampler,
    pipelines: HashMap<(&'static str, wgpu::TextureFormat), wgpu::RenderPipeline>,
    targets: Option<Targets>,
}

impl Gpu {
    pub fn new(device: &wgpu::Device, ldr_format: wgpu::TextureFormat) -> Self {
        let shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("beautify"),
            source: wgpu::ShaderSource::Wgsl(WGSL.into()),
        });
        let entry = |binding, ty| wgpu::BindGroupLayoutEntry {
            binding,
            visibility: wgpu::ShaderStages::FRAGMENT,
            ty,
            count: None,
        };
        let texture = |sample_type| wgpu::BindingType::Texture {
            sample_type,
            view_dimension: wgpu::TextureViewDimension::D2,
            multisampled: false,
        };
        let float = wgpu::TextureSampleType::Float { filterable: true };
        let layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("beautify"),
            entries: &[
                entry(
                    0,
                    wgpu::BindingType::Buffer {
                        ty: wgpu::BufferBindingType::Uniform,
                        has_dynamic_offset: false,
                        min_binding_size: None,
                    },
                ),
                entry(1, texture(float)),
                entry(2, texture(float)),
                entry(3, texture(wgpu::TextureSampleType::Depth)),
                entry(4, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
                entry(5, texture(float)),
                entry(6, texture(float)),
            ],
        });
        let pipeline_layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: Some("beautify"),
            bind_group_layouts: &[Some(&layout)],
            immediate_size: 0,
        });
        let make = |entry: &'static str, format: wgpu::TextureFormat| {
            let blend = (entry == "fs_own").then_some(crate::effects::OWN_BLEND);
            device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
                label: Some(entry),
                layout: Some(&pipeline_layout),
                vertex: wgpu::VertexState {
                    module: &shader,
                    entry_point: Some("vs_fx"),
                    buffers: &[],
                    compilation_options: Default::default(),
                },
                fragment: Some(wgpu::FragmentState {
                    module: &shader,
                    entry_point: Some(entry),
                    targets: &[Some(wgpu::ColorTargetState { blend, ..format.into() })],
                    compilation_options: Default::default(),
                }),
                primitive: Default::default(),
                depth_stencil: None,
                multisample: Default::default(),
                multiview_mask: None,
                cache: None,
            })
        };
        let pipelines = [
            ("fs_bright", HDR_FORMAT),
            ("fs_down", HDR_FORMAT),
            ("fs_blur", HDR_FORMAT),
            ("fs_combine", HDR_FORMAT),
            // The finished picture, or what a colour filter still reads.
            ("fs_main", ldr_format),
            ("fs_main", HDR_FORMAT),
            // Over it, the characters with colours of their own.
            ("fs_own", ldr_format),
            ("fs_own", HDR_FORMAT),
        ]
        .into_iter()
        .map(|(entry, format)| ((entry, format), make(entry, format)))
        .collect();
        let sampler = device.create_sampler(&wgpu::SamplerDescriptor {
            label: Some("beautify"),
            mag_filter: wgpu::FilterMode::Linear,
            min_filter: wgpu::FilterMode::Linear,
            ..Default::default()
        });
        Self {
            layout,
            sampler,
            pipelines,
            targets: None,
        }
    }

    /// Makes the bloom's pictures when the frame's size changed.
    pub fn prepare(&mut self, device: &wgpu::Device, b: &Beautify, width: u32, height: u32) {
        let sizes = bloom_sizes(b, width, height);
        if self.targets.as_ref().is_some_and(|t| t.sizes == sizes) {
            return;
        }
        let make = |[width, height]: [u32; 2]| {
            device
                .create_texture(&wgpu::TextureDescriptor {
                    label: Some("beautify"),
                    size: wgpu::Extent3d {
                        width,
                        height,
                        depth_or_array_layers: 1,
                    },
                    mip_level_count: 1,
                    sample_count: 1,
                    dimension: wgpu::TextureDimension::D2,
                    format: HDR_FORMAT,
                    usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING,
                    view_formats: &[],
                })
                .create_view(&Default::default())
        };
        self.targets = Some(Targets {
            sizes,
            down: sizes.map(make),
            up: std::array::from_fn(|i| make(sizes[i])),
            blur: std::array::from_fn(|i| make(sizes[i + 1])),
        });
    }

    /// Runs the effects on the resolved picture `hdr` and writes `target`.
    #[allow(clippy::too_many_arguments)]
    pub fn run(
        &self,
        device: &wgpu::Device,
        encoder: &mut wgpu::CommandEncoder,
        b: &Beautify,
        f: &Frame,
        hdr: &wgpu::TextureView,
        format: wgpu::TextureFormat,
        target: &wgpu::TextureView,
    ) {
        let base = uniform(b, f.near, f.far, f.tone_lut.is_some());
        let mut pass = |entry: &'static str,
                        format: wgpu::TextureFormat,
                        to: &wgpu::TextureView,
                        [w, h]: [u32; 2],
                        way: [f32; 2],
                        main: &wgpu::TextureView,
                        other: &wgpu::TextureView,
                        own: Option<&crate::effects::Own>| {
            let (values, lut) = match own {
                None => (base, f.tone_lut),
                Some(own) => (own_uniform(b, f, own), own.lut),
            };
            let buffer = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: Some("beautify"),
                contents: bytemuck::bytes_of(&Uniform {
                    src: [1.0 / w as f32, 1.0 / h as f32, way[0], way[1]],
                    ..values
                }),
                usage: wgpu::BufferUsages::UNIFORM,
            });
            let bind = |binding, resource| wgpu::BindGroupEntry { binding, resource };
            let view = wgpu::BindingResource::TextureView;
            let group = device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: Some("beautify"),
                layout: &self.layout,
                entries: &[
                    bind(0, buffer.as_entire_binding()),
                    bind(1, view(main)),
                    bind(2, view(other)),
                    bind(3, view(f.depth)),
                    bind(4, wgpu::BindingResource::Sampler(&self.sampler)),
                    bind(5, view(lut.unwrap_or(f.white))),
                    bind(6, view(own.map_or(f.white, |o| o.mask))),
                ],
            });
            let mut pass = encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                label: Some(entry),
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: to,
                    depth_slice: None,
                    resolve_target: None,
                    ops: wgpu::Operations {
                        load: match own {
                            Some(_) => wgpu::LoadOp::Load,
                            None => wgpu::LoadOp::Clear(wgpu::Color::TRANSPARENT),
                        },
                        store: wgpu::StoreOp::Store,
                    },
                })],
                depth_stencil_attachment: None,
                timestamp_writes: None,
                occlusion_query_set: None,
                multiview_mask: None,
            });
            pass.set_pipeline(&self.pipelines[&(entry, format)]);
            pass.set_bind_group(0, &group, &[]);
            pass.draw(0..3, 0..1);
        };
        let full = [f.width, f.height];
        let still = [0.0; 2];
        let mut bloom = f.white;
        if let (Some(t), true) = (&self.targets, b.bloom_intensity > 0.0) {
            pass("fs_bright", HDR_FORMAT, &t.down[0], full, still, hdr, f.white, None);
            for k in 0..BLOOM_LEVELS {
                let (small, size) = (&t.down[k + 1], t.sizes[k + 1]);
                pass(
                    "fs_down", HDR_FORMAT, small, t.sizes[k], still, &t.down[k], f.white, None,
                );
                pass(
                    "fs_blur",
                    HDR_FORMAT,
                    &t.blur[k],
                    size,
                    [1.0, 0.0],
                    small,
                    f.white,
                    None,
                );
                pass(
                    "fs_blur",
                    HDR_FORMAT,
                    small,
                    size,
                    [0.0, 1.0],
                    &t.blur[k],
                    f.white,
                    None,
                );
            }
            bloom = &t.down[BLOOM_LEVELS];
            for k in (0..BLOOM_LEVELS).rev() {
                pass(
                    "fs_combine",
                    HDR_FORMAT,
                    &t.up[k],
                    t.sizes[k + 1],
                    still,
                    bloom,
                    &t.down[k],
                    None,
                );
                bloom = &t.up[k];
            }
        }
        pass("fs_main", format, target, full, still, hdr, bloom, None);
        for own in &f.own {
            pass("fs_own", format, target, full, still, hdr, bloom, Some(own));
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_shader_is_valid_wgsl_and_takes_the_uniform() {
        let module = wgpu::naga::front::wgsl::parse_str(WGSL).expect("parses");
        wgpu::naga::valid::Validator::new(
            wgpu::naga::valid::ValidationFlags::all(),
            wgpu::naga::valid::Capabilities::empty(),
        )
        .validate(&module)
        .expect("validates");
        let fields = include_str!("beautify.wgsl")
            .split_once("struct Fx {")
            .and_then(|(_, rest)| rest.split_once('}'))
            .expect("the struct")
            .0
            .matches(": vec4f")
            .count();
        assert_eq!(std::mem::size_of::<Uniform>(), fields * 16);
    }

    #[test]
    fn bloom_pictures_have_the_games_sizes() {
        // Lerp(512, 900, 0.1) down to a multiple of four, then halves.
        let sizes = bloom_sizes(&Beautify::maker(), 900, 1400);
        assert_eq!(sizes[0], [548, 852]);
        assert_eq!(sizes[1], [274, 426]);
        assert_eq!(sizes[5], [17, 26]);
        let room = Beautify {
            bloom_resolution: 10.0,
            ..Beautify::maker()
        };
        assert_eq!(bloom_sizes(&room, 1920, 1080)[0], [1920, 1080]);
        assert!(bloom_sizes(&room, 3, 2).iter().all(|s| s[0] > 0 && s[1] > 0));
    }

    /// The values the game's material held in the room of the first map.
    #[test]
    fn settings_become_the_games_shader_values() {
        let room = Beautify {
            sharpen_depths: [0.0, 1.1],
            contrast: 1.03,
            bloom_threshold: 1.25,
            vignette_outer: 0.4,
            vignette_inner: 0.8,
            ..Beautify::maker()
        };
        let u = uniform(&room, 0.01, 1000.0, false);
        let near = |a: f32, b: f32| assert!((a - b).abs() < 1e-5, "{a} is not {b}");
        near(u.params[2], 0.55);
        near(u.params[3], 0.55);
        near(u.boost[1], 1.013_636_4);
        near(u.bloom[3], 1.5625);
        near(u.sharpen[1], 0.035_001);
        near(u.antialias[2], 400.0);
        near(u.vignette2[0], 0.2);
        near(u.bloom2[2], 0.5);
        assert_eq!(u.tone[3], 0.0);
        assert_eq!(uniform(&Beautify::maker(), 0.01, 1000.0, false).vignette2[3], 0.0);
    }

    #[test]
    fn the_finish_passes_into_another() {
        let plain = Beautify::maker();
        let dark = Beautify {
            bloom_intensity: 2.1,
            vignette_outer: 0.4,
            vignette_inner: 1.0,
            ..Beautify::maker()
        };
        let half = plain.toward(&dark, 0.5).unwrap();
        assert!((half.bloom_intensity - 1.6).abs() < 1e-6);
        // The vignette comes by its colour, with its rings where they stay.
        assert_eq!((half.vignette_outer, half.vignette_inner), (0.4, 1.0));
        assert_eq!(half.vignette_color[3], 0.5);
        assert_eq!(dark.toward(&plain, 1.0).unwrap().vignette_color[3], 0.0);
        assert!(plain.toward(&Beautify::classroom(None), 0.5).is_none());
    }
}
