// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The outline drawn around what an editor has selected or a game lets the
//! player click: those meshes are drawn into a depth texture of their own with their shaders'
//! caster pass, so cut-out hair and lace keep their shape, and the pixels
//! just outside that silhouette are painted over the finished picture.

use std::sync::Arc;

use wgpu::util::DeviceExt;

/// What to outline, and how.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Highlight {
    /// The places of the outlined meshes in the draw list.
    pub draws: Vec<usize>,
    /// The outlined objects of the map, by their place in
    /// `MapScene::objects`, and copies of them, by their place in the list
    /// `Renderer::set_map_copies` was given.
    pub map_objects: Vec<usize>,
    pub map_copies: Vec<usize>,
    /// Triangles in the world that are outlined as well, three points each.
    /// The renderer keeps them while the same ones come again.
    pub shapes: Vec<Arc<Vec<[f32; 3]>>>,
    /// The outline's colour, straight (not premultiplied) and linear.
    pub color: [f32; 4],
    /// The colour over what is outlined, straight and linear.
    pub fill: [f32; 4],
    /// The outline's width in pixels.
    pub width: f32,
    /// Only what shows is outlined, not what stands behind something. Needs
    /// `Environment::camera_depth`.
    pub shown_only: bool,
    /// The colours are as the screen shows them instead of linear, and mix
    /// with the picture that way, which keeps dark things dark. The target
    /// has to allow a view of its format without sRGB.
    pub as_shown: bool,
}

impl Highlight {
    pub(crate) fn is_empty(&self) -> bool {
        self.draws.is_empty() && self.map_objects.is_empty() && self.map_copies.is_empty() && self.shapes.is_empty()
    }
}

/// The pipelines that draw loose shapes into the silhouette and paint the
/// outline.
pub(crate) struct Pass {
    pipeline: wgpu::RenderPipeline,
    /// That of `Highlight::as_shown`.
    shown_pipeline: wgpu::RenderPipeline,
    layout: wgpu::BindGroupLayout,
    /// Nearest texel, clamped at the edges.
    sampler: wgpu::Sampler,
    shape_pipeline: wgpu::RenderPipeline,
    shape_layout: wgpu::BindGroupLayout,
    shapes: Vec<Shape>,
}

struct Shape {
    points: Arc<Vec<[f32; 3]>>,
    buffer: wgpu::Buffer,
    /// Drawn since the last `forget_unused`.
    used: bool,
}

#[repr(C)]
#[derive(Clone, Copy, bytemuck::Pod, bytemuck::Zeroable)]
struct Params {
    color: [f32; 4],
    fill: [f32; 4],
    width: [f32; 4],
}

impl Pass {
    pub(crate) fn new(device: &wgpu::Device, format: wgpu::TextureFormat) -> Pass {
        let shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("highlight"),
            source: wgpu::ShaderSource::Wgsl(include_str!("highlight.wgsl").into()),
        });
        let depth = |binding| wgpu::BindGroupLayoutEntry {
            binding,
            visibility: wgpu::ShaderStages::FRAGMENT,
            ty: wgpu::BindingType::Texture {
                sample_type: wgpu::TextureSampleType::Depth,
                view_dimension: wgpu::TextureViewDimension::D2,
                multisampled: false,
            },
            count: None,
        };
        let uniform = |binding, visibility| wgpu::BindGroupLayoutEntry {
            binding,
            visibility,
            ty: wgpu::BindingType::Buffer {
                ty: wgpu::BufferBindingType::Uniform,
                has_dynamic_offset: false,
                min_binding_size: None,
            },
            count: None,
        };
        let layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("highlight"),
            entries: &[
                depth(0),
                uniform(1, wgpu::ShaderStages::FRAGMENT),
                depth(2),
                wgpu::BindGroupLayoutEntry {
                    binding: 3,
                    visibility: wgpu::ShaderStages::FRAGMENT,
                    ty: wgpu::BindingType::Sampler(wgpu::SamplerBindingType::NonFiltering),
                    count: None,
                },
            ],
        });
        let pipeline_layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: Some("highlight"),
            bind_group_layouts: &[Some(&layout)],
            immediate_size: 0,
        });
        let paint = |format| {
            device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
                label: Some("highlight"),
                layout: Some(&pipeline_layout),
                vertex: wgpu::VertexState {
                    module: &shader,
                    entry_point: Some("vs_main"),
                    compilation_options: Default::default(),
                    buffers: &[],
                },
                fragment: Some(wgpu::FragmentState {
                    module: &shader,
                    entry_point: Some("fs_main"),
                    compilation_options: Default::default(),
                    targets: &[Some(wgpu::ColorTargetState {
                        format,
                        blend: Some(wgpu::BlendState::ALPHA_BLENDING),
                        write_mask: wgpu::ColorWrites::ALL,
                    })],
                }),
                primitive: wgpu::PrimitiveState::default(),
                depth_stencil: None,
                multisample: wgpu::MultisampleState::default(),
                multiview_mask: None,
                cache: None,
            })
        };
        let shape_layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("highlight shapes"),
            entries: &[uniform(0, wgpu::ShaderStages::VERTEX)],
        });
        let pipeline_layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: Some("highlight shapes"),
            bind_group_layouts: &[Some(&shape_layout)],
            immediate_size: 0,
        });
        let shape_pipeline = device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some("highlight shapes"),
            layout: Some(&pipeline_layout),
            vertex: wgpu::VertexState {
                module: &shader,
                entry_point: Some("vs_shape"),
                compilation_options: Default::default(),
                buffers: &[Some(wgpu::VertexBufferLayout {
                    array_stride: std::mem::size_of::<[f32; 3]>() as u64,
                    step_mode: wgpu::VertexStepMode::Vertex,
                    attributes: &wgpu::vertex_attr_array![0 => Float32x3],
                })],
            },
            fragment: None,
            primitive: wgpu::PrimitiveState::default(),
            depth_stencil: Some(wgpu::DepthStencilState {
                format: crate::DEPTH_TEXTURE_FORMAT,
                depth_write_enabled: Some(true),
                depth_compare: Some(wgpu::CompareFunction::Less),
                stencil: Default::default(),
                bias: Default::default(),
            }),
            multisample: wgpu::MultisampleState::default(),
            multiview_mask: None,
            cache: None,
        });
        Pass {
            pipeline: paint(format),
            shown_pipeline: paint(format.remove_srgb_suffix()),
            layout,
            sampler: device.create_sampler(&Default::default()),
            shape_pipeline,
            shape_layout,
            shapes: Vec::new(),
        }
    }

    /// Draws `shapes` into the silhouette, as a camera of `view_proj` sees
    /// them.
    pub(crate) fn draw_shapes(
        &mut self,
        device: &wgpu::Device,
        pass: &mut crate::pass::Pass<'_>,
        view_proj: glam::Mat4,
        shapes: &[Arc<Vec<[f32; 3]>>],
    ) {
        let shapes: Vec<_> = shapes.iter().filter(|s| !s.is_empty()).collect();
        if shapes.is_empty() {
            return;
        }
        let buffer = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: Some("highlight shapes"),
            contents: bytemuck::bytes_of(&view_proj.to_cols_array()),
            usage: wgpu::BufferUsages::UNIFORM,
        });
        let group = device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: Some("highlight shapes"),
            layout: &self.shape_layout,
            entries: &[wgpu::BindGroupEntry {
                binding: 0,
                resource: buffer.as_entire_binding(),
            }],
        });
        pass.set_pipeline(&self.shape_pipeline);
        pass.set_bind_group(0, &group, &[]);
        for points in shapes {
            let at = match self.shapes.iter().position(|s| Arc::ptr_eq(&s.points, points)) {
                Some(at) => at,
                None => {
                    self.shapes.push(Shape {
                        points: points.clone(),
                        buffer: device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                            label: Some("highlight shape"),
                            contents: bytemuck::cast_slice(points),
                            usage: wgpu::BufferUsages::VERTEX,
                        }),
                        used: true,
                    });
                    self.shapes.len() - 1
                }
            };
            let shape = &mut self.shapes[at];
            shape.used = true;
            pass.set_vertex_buffer(0, shape.buffer.slice(..));
            pass.draw(0..points.len() as u32, 0..1);
        }
    }

    /// Lets go of the shapes the last frame did not draw.
    pub(crate) fn forget_unused(&mut self) {
        self.shapes.retain_mut(|s| std::mem::take(&mut s.used));
    }

    /// Paints the outline of the silhouette in `mask` onto `target`.
    pub(crate) fn paint(
        &self,
        device: &wgpu::Device,
        encoder: &mut wgpu::CommandEncoder,
        mask: &wgpu::TextureView,
        scene: &wgpu::TextureView,
        target: &wgpu::TextureView,
        highlight: &Highlight,
    ) {
        let params = Params {
            color: highlight.color,
            fill: highlight.fill,
            width: [
                highlight.width.max(0.5),
                f32::from(u8::from(highlight.shown_only)),
                0.0,
                0.0,
            ],
        };
        let buffer = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: Some("highlight"),
            contents: bytemuck::bytes_of(&params),
            usage: wgpu::BufferUsages::UNIFORM,
        });
        let group = device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: Some("highlight"),
            layout: &self.layout,
            entries: &[
                wgpu::BindGroupEntry {
                    binding: 0,
                    resource: wgpu::BindingResource::TextureView(mask),
                },
                wgpu::BindGroupEntry {
                    binding: 1,
                    resource: buffer.as_entire_binding(),
                },
                wgpu::BindGroupEntry {
                    binding: 2,
                    resource: wgpu::BindingResource::TextureView(scene),
                },
                wgpu::BindGroupEntry {
                    binding: 3,
                    resource: wgpu::BindingResource::Sampler(&self.sampler),
                },
            ],
        });
        let plain = highlight.as_shown.then(|| {
            target.texture().create_view(&wgpu::TextureViewDescriptor {
                format: Some(target.texture().format().remove_srgb_suffix()),
                ..Default::default()
            })
        });
        let pipeline = match plain {
            Some(_) => &self.shown_pipeline,
            None => &self.pipeline,
        };
        let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
            label: Some("highlight"),
            color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                view: plain.as_ref().unwrap_or(target),
                depth_slice: None,
                resolve_target: None,
                ops: wgpu::Operations {
                    load: wgpu::LoadOp::Load,
                    store: wgpu::StoreOp::Store,
                },
            })],
            depth_stencil_attachment: None,
            timestamp_writes: None,
            occlusion_query_set: None,
            multiview_mask: None,
        }));
        pass.set_pipeline(pipeline);
        pass.set_bind_group(0, &group, &[]);
        pass.draw(0..3, 0..1);
    }
}
