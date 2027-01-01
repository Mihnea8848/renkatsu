// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The outline drawn around what an editor has selected or a game lets the
//! player click: those meshes are drawn into a depth texture of their own with their shaders'
//! caster pass, so cut-out hair and lace keep their shape, and the pixels
//! just outside that silhouette are painted over the finished picture.

use std::sync::Arc;

use glam::{Mat4, Vec2, Vec3};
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
    /// A second line around the first, and its width. Straight and linear.
    pub edge: [f32; 4],
    pub edge_width: f32,
    /// How much shows where something else stands in front, from 0 to 1.
    /// Anything less than 1 needs `Environment::camera_depth`.
    pub behind: f32,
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

/// The depth of the silhouette, that of the picture, and the picture.
pub(crate) struct Views<'a> {
    pub mask: &'a wgpu::TextureView,
    pub scene: &'a wgpu::TextureView,
    pub target: &'a wgpu::TextureView,
}

struct Shape {
    points: Arc<Vec<[f32; 3]>>,
    around: Box3,
    buffer: wgpu::Buffer,
    /// Drawn since the last `forget_unused`.
    used: bool,
}

/// How far in front of an outlined thing another may stand, in metres, and not
/// hide its line.
const TOUCHING: f32 = 0.25;

/// A box in the world, by its lowest and its highest corner.
#[derive(Clone, Copy)]
pub(crate) struct Box3(pub Vec3, pub Vec3);

impl Box3 {
    fn of(points: &[[f32; 3]]) -> Box3 {
        let none = Box3(Vec3::INFINITY, Vec3::NEG_INFINITY);
        let points = points.iter().map(|p| Vec3::from(*p));
        points.fold(none, |b, p| Box3(b.0.min(p), b.1.max(p)))
    }
}

/// The part of a picture of `size` that boxes take, `margin` pixels wider: its
/// corner and its size. All of it when one reaches behind the camera.
fn part_of(view_proj: Mat4, boxes: &[Box3], margin: f32, size: [u32; 2]) -> [u32; 4] {
    let whole = Vec2::new(size[0] as f32, size[1] as f32);
    let (mut low, mut high) = (Vec2::INFINITY, Vec2::NEG_INFINITY);
    for Box3(a, b) in boxes.iter().filter(|b| b.0.cmple(b.1).all()) {
        for i in 0..8 {
            let pick = |bit: usize, axis: usize| if i & bit == 0 { a[axis] } else { b[axis] };
            let at = view_proj * Vec3::new(pick(1, 0), pick(2, 1), pick(4, 2)).extend(1.0);
            if at.w < 1e-3 {
                return [0, 0, size[0], size[1]];
            }
            let at = Vec2::new(at.x / at.w * 0.5 + 0.5, 0.5 - at.y / at.w * 0.5) * whole;
            (low, high) = (low.min(at), high.max(at));
        }
    }
    let low = (low - margin).clamp(Vec2::ZERO, whole).floor();
    let high = (high + margin).clamp(low, whole).ceil();
    [low.x, low.y, high.x - low.x, high.y - low.y].map(|v| v as u32)
}

#[repr(C)]
#[derive(Clone, Copy, bytemuck::Pod, bytemuck::Zeroable)]
struct Params {
    color: [f32; 4],
    edge: [f32; 4],
    fill: [f32; 4],
    sizes: [f32; 4],
    camera: [f32; 4],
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
                        around: Box3::of(points),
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

    /// Paints the outline of the silhouette. `others` are boxes around what is
    /// in it besides the shapes, if they are known, and `camera` its matrix, its
    /// near and its far plane.
    pub(crate) fn paint(
        &self,
        device: &wgpu::Device,
        encoder: &mut wgpu::CommandEncoder,
        views: Views<'_>,
        highlight: &Highlight,
        camera: (Mat4, f32, f32),
        others: Option<Vec<Box3>>,
    ) {
        let Views { mask, scene, target } = views;
        let (view_proj, near, far) = camera;
        let size = [target.texture().width(), target.texture().height()];
        let part = others.map_or([0, 0, size[0], size[1]], |mut boxes| {
            let shape = |s: &&Shape| highlight.shapes.iter().any(|p| Arc::ptr_eq(p, &s.points));
            boxes.extend(self.shapes.iter().filter(shape).map(|s| s.around));
            part_of(view_proj, &boxes, highlight.width + highlight.edge_width + 2.0, size)
        });
        if part[2] == 0 || part[3] == 0 {
            return;
        }
        let params = Params {
            color: highlight.color,
            edge: highlight.edge,
            fill: highlight.fill,
            sizes: [highlight.width.max(0.5), highlight.edge_width, highlight.behind, 0.0],
            camera: [near, far, TOUCHING, 0.0],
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
        let mut pass = encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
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
        });
        let [x, y, w, h] = part;
        pass.set_scissor_rect(x, y, w, h);
        pass.set_pipeline(pipeline);
        pass.set_bind_group(0, &group, &[]);
        pass.draw(0..3, 0..1);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_the_part_of_the_picture_around_a_box_is_painted() {
        let view = Mat4::perspective_rh(1.0, 1.0, 0.1, 100.0) * Mat4::from_translation(Vec3::new(0.0, 0.0, -10.0));
        let cube = |x: f32, half: f32| Box3(Vec3::new(x, 0.0, 0.0) - half, Vec3::new(x, 0.0, 0.0) + half);
        let [x, y, w, h] = part_of(view, &[cube(0.0, 1.0)], 4.0, [1000, 1000]);
        assert_eq!((x, y), (1000 - x - w, 1000 - y - h));
        // Its near side is 9 away: a ninth over the tangent of half a radian.
        assert!((w as f32 - (1000.0 / 9.0 / 0.5f32.tan() + 8.0)).abs() <= 2.0, "{w}");
        assert_eq!(part_of(view, &[cube(0.0, 20.0)], 4.0, [1000, 800]), [0, 0, 1000, 800]);
        assert_eq!(part_of(view, &[], 4.0, [1000, 800])[2..], [0, 0]);
        assert_eq!(part_of(view, &[cube(500.0, 1.0)], 4.0, [1000, 800])[2], 0);
    }
}
