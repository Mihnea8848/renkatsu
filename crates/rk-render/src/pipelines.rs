// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The pipelines characters are drawn with, made side by side on threads of
//! their own. The graphics driver takes seconds for one of AiComi's programs
//! the first time it sees it.

use super::*;
use std::collections::HashSet;
use std::panic::{catch_unwind, resume_unwind, AssertUnwindSafe};
use std::sync::mpsc::{channel, Receiver, Sender};
use std::sync::{LazyLock, Mutex, OnceLock};

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Key {
    Draw(PipelineKey),
    Caster(CasterKey),
}

type Made = (Key, std::thread::Result<wgpu::RenderPipeline>);

pub struct Pipelines {
    maker: Arc<Maker>,
    made: HashMap<Key, wgpu::RenderPipeline>,
    under_way: HashSet<Key>,
    sender: Sender<Made>,
    /// Behind a lock only because a renderer is shared between threads.
    receiver: Mutex<Receiver<Made>>,
}

/// Shared by every renderer. Without threads, a pipeline is made where it is
/// asked for.
static THREADS: LazyLock<Option<rayon::ThreadPool>> = LazyLock::new(|| {
    let cores = std::thread::available_parallelism().map_or(1, |n| n.get());
    let threads = rayon::ThreadPoolBuilder::new().num_threads((cores / 2).clamp(1, 8));
    threads.thread_name(|n| format!("pipelines {n}")).build().ok()
});

impl std::ops::Index<&Key> for Pipelines {
    type Output = wgpu::RenderPipeline;

    fn index(&self, key: &Key) -> &wgpu::RenderPipeline {
        &self.made[key]
    }
}

impl Pipelines {
    pub fn new(device: &wgpu::Device, layout: wgpu::PipelineLayout, shader: wgpu::ShaderModule) -> Self {
        let (sender, receiver) = channel();
        Self {
            maker: Arc::new(Maker {
                device: device.clone(),
                layout,
                shader,
                modules: Default::default(),
            }),
            made: HashMap::new(),
            under_way: HashSet::new(),
            sender,
            receiver: Mutex::new(receiver),
        }
    }

    /// Starts on the pipelines that are not there yet, and returns how many
    /// of them are still to come.
    pub fn start(&mut self, keys: impl IntoIterator<Item = Key>) -> usize {
        while let Ok(made) = self.receiver.get_mut().unwrap_or_else(|e| e.into_inner()).try_recv() {
            self.take(made);
        }
        let mut left = HashSet::new();
        for key in keys {
            if self.made.contains_key(&key) || !left.insert(key) || !self.under_way.insert(key) {
                continue;
            }
            let (maker, sender) = (self.maker.clone(), self.sender.clone());
            let make = move || {
                let made = catch_unwind(AssertUnwindSafe(|| maker.make(key)));
                // The renderer may be gone by now.
                let _ = sender.send((key, made));
            };
            match &*THREADS {
                Some(threads) => threads.spawn(make),
                None => make(),
            }
        }
        left.len()
    }

    /// Has the pipelines ready, waiting for those that are not.
    pub fn need(&mut self, keys: Vec<Key>) {
        self.start(keys.iter().copied());
        while keys.iter().any(|k| !self.made.contains_key(k)) {
            let made = self.receiver.get_mut().unwrap_or_else(|e| e.into_inner()).recv();
            self.take(made.expect("a sender is kept here"));
        }
    }

    fn take(&mut self, (key, made): Made) {
        self.under_way.remove(&key);
        match made {
            Ok(pipeline) => self.made.insert(key, pipeline),
            Err(panic) => resume_unwind(panic),
        };
    }
}

struct Maker {
    device: wgpu::Device,
    layout: wgpu::PipelineLayout,
    shader: wgpu::ShaderModule,
    /// The modules of AiComi's programs, each made by the first pipeline
    /// that needs it while others wait.
    modules: Mutex<HashMap<(u32, u32), Module>>,
}

type Module = Arc<OnceLock<Option<wgpu::ShaderModule>>>;

impl Maker {
    fn make(&self, key: Key) -> wgpu::RenderPipeline {
        match key {
            Key::Draw(key) => self.draw(key),
            Key::Caster(key) => self.caster(key),
        }
    }

    /// The module of an AiComi program, by [`module_source`]; `None` for the
    /// shared one.
    fn module(&self, own: (u32, u32)) -> Option<wgpu::ShaderModule> {
        if own == (0, 0) {
            return None;
        }
        let mut modules = self.modules.lock().unwrap_or_else(|e| e.into_inner());
        let module = modules.entry(own).or_default().clone();
        drop(modules);
        let make = || {
            Some(self.device.create_shader_module(wgpu::ShaderModuleDescriptor {
                label: Some("aicomi"),
                source: wgpu::ShaderSource::Wgsl(module_source(own)?.into()),
            }))
        };
        module.get_or_init(make).clone()
    }

    fn draw(&self, key: PipelineKey) -> wgpu::RenderPipeline {
        let (vs, mut fs, constants) = key.entry_points();
        if key.mark == Shown::Solid {
            fs = "fs_mark";
        }
        let own = self.module((key.ac, key.arp));
        let module = own.as_ref().unwrap_or(&self.shader);
        let face = match key.stencil {
            // The stencil is gone by then, and only its marks with it.
            _ if key.mark != Shown::No => wgpu::StencilFaceState::IGNORE,
            Stencil::None => wgpu::StencilFaceState::IGNORE,
            Stencil::Write => wgpu::StencilFaceState {
                compare: wgpu::CompareFunction::Always,
                fail_op: wgpu::StencilOperation::Keep,
                depth_fail_op: wgpu::StencilOperation::Keep,
                pass_op: wgpu::StencilOperation::Replace,
            },
            Stencil::SkipEqual => wgpu::StencilFaceState {
                compare: wgpu::CompareFunction::NotEqual,
                fail_op: wgpu::StencilOperation::Keep,
                depth_fail_op: wgpu::StencilOperation::Keep,
                pass_op: wgpu::StencilOperation::Keep,
            },
            Stencil::Below => wgpu::StencilFaceState {
                compare: wgpu::CompareFunction::Greater,
                fail_op: wgpu::StencilOperation::Keep,
                depth_fail_op: wgpu::StencilOperation::Keep,
                pass_op: wgpu::StencilOperation::Keep,
            },
        };
        self.device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some(fs),
            layout: Some(&self.layout),
            vertex: wgpu::VertexState {
                module,
                entry_point: Some(vs),
                buffers: &[Some(wgpu::VertexBufferLayout {
                    array_stride: std::mem::size_of::<Vertex>() as u64,
                    step_mode: wgpu::VertexStepMode::Vertex,
                    attributes: &wgpu::vertex_attr_array![0 => Float32x3, 1 => Float32x3, 2 => Float32x2, 3 => Float32x2, 4 => Float32x2, 5 => Float32x2, 6 => Float32x4, 7 => Float32x4],
                })],
                compilation_options: Default::default(),
            },
            fragment: Some(wgpu::FragmentState {
                module,
                entry_point: Some(fs),
                targets: &[Some(wgpu::ColorTargetState {
                    format: if key.mark != Shown::No {
                        OWN_FORMAT
                    } else if key.hdr {
                        effects::HDR_FORMAT
                    } else {
                        COLOR_FORMAT
                    },
                    blend: match key.mark {
                        Shown::No => blend_state(key.blend),
                        Shown::Solid => None,
                        Shown::Through => Some(wgpu::BlendState::ALPHA_BLENDING),
                        Shown::Cover => Some(wgpu::BlendState {
                            color: wgpu::BlendComponent::REPLACE,
                            alpha: wgpu::BlendComponent {
                                src_factor: wgpu::BlendFactor::Zero,
                                dst_factor: wgpu::BlendFactor::OneMinusSrcAlpha,
                                operation: wgpu::BlendOperation::Add,
                            },
                        }),
                    },
                    write_mask: if key.depth_only && key.mark == Shown::No {
                        wgpu::ColorWrites::empty()
                    } else {
                        wgpu::ColorWrites::ALL
                    },
                })],
                compilation_options: wgpu::PipelineCompilationOptions {
                    constants: &constants,
                    ..Default::default()
                },
            }),
            primitive: wgpu::PrimitiveState {
                topology: wgpu::PrimitiveTopology::TriangleList,
                front_face: front_face(key.mirrored),
                // The outline is the mesh's back faces, pushed outward.
                cull_mode: if key.outline {
                    match aicomi::line_cull(key.ac) {
                        aicomi::Cull::Back => Some(wgpu::Face::Back),
                        _ => Some(wgpu::Face::Front),
                    }
                } else if key.depth_only {
                    Some(wgpu::Face::Back)
                } else {
                    match aicomi::cull(key.ac) {
                        aicomi::Cull::Off => None,
                        aicomi::Cull::Back => Some(wgpu::Face::Back),
                        aicomi::Cull::Front => Some(wgpu::Face::Front),
                    }
                },
                ..Default::default()
            },
            depth_stencil: Some(wgpu::DepthStencilState {
                format: DEPTH_FORMAT,
                depth_write_enabled: Some(key.zwrite && key.mark == Shown::No),
                depth_compare: Some(if key.mark == Shown::Solid {
                    wgpu::CompareFunction::Equal
                } else {
                    wgpu::CompareFunction::LessEqual
                }),
                stencil: wgpu::StencilState {
                    front: face,
                    back: face,
                    read_mask: 0xff,
                    write_mask: if key.mark == Shown::No { 0xff } else { 0 },
                },
                // Layers that do not write depth lie on the surface they
                // decorate and must win against it.
                bias: if key.nearer {
                    wgpu::DepthBiasState {
                        constant: -8,
                        slope_scale: -1.0,
                        clamp: 0.0,
                    }
                } else {
                    let (constant, slope_scale) = aicomi::depth_offset(key.ac, key.outline);
                    wgpu::DepthBiasState {
                        constant,
                        slope_scale,
                        clamp: 0.0,
                    }
                },
            }),
            multisample: wgpu::MultisampleState {
                count: SAMPLES,
                mask: !0,
                alpha_to_coverage_enabled: false,
            },
            multiview_mask: None,
            cache: None,
        })
    }

    /// Pipeline of the shaders' shadow caster pass: depth only.
    fn caster(&self, key: CasterKey) -> wgpu::RenderPipeline {
        let own = self.module((key.cut, 0));
        let (module, vs, fs) = match &own {
            Some(own) => (own, if key.aicomi { "vs_cut_ac" } else { "vs_cut" }, "fs_cut"),
            None => (
                &self.shader,
                if key.aicomi { "vs_caster_ac" } else { "vs_caster" },
                "fs_caster",
            ),
        };
        self.device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some("shadow caster"),
            layout: Some(&self.layout),
            vertex: wgpu::VertexState {
                module,
                entry_point: Some(vs),
                buffers: &[Some(wgpu::VertexBufferLayout {
                    array_stride: std::mem::size_of::<Vertex>() as u64,
                    step_mode: wgpu::VertexStepMode::Vertex,
                    attributes: &wgpu::vertex_attr_array![0 => Float32x3, 1 => Float32x3, 2 => Float32x2, 3 => Float32x2, 4 => Float32x2, 5 => Float32x2, 6 => Float32x4, 7 => Float32x4],
                })],
                compilation_options: Default::default(),
            },
            fragment: Some(wgpu::FragmentState {
                module,
                entry_point: Some(fs),
                targets: &[],
                compilation_options: Default::default(),
            }),
            primitive: wgpu::PrimitiveState {
                topology: wgpu::PrimitiveTopology::TriangleList,
                front_face: front_face(key.mirrored),
                cull_mode: key.cull_back.then_some(wgpu::Face::Back),
                ..Default::default()
            },
            depth_stencil: Some(wgpu::DepthStencilState {
                format: if key.depth_texture {
                    DEPTH_TEXTURE_FORMAT
                } else {
                    SHADOW_MAP_FORMAT
                },
                depth_write_enabled: Some(true),
                depth_compare: Some(wgpu::CompareFunction::LessEqual),
                stencil: Default::default(),
                // The passes state `Offset 1, 1`. URP sets the bias for its
                // whole shadow map instead (`ShadowUtils.RenderShadowSlice`).
                bias: wgpu::DepthBiasState {
                    constant: 1,
                    slope_scale: if key.aicomi { 2.5 } else { 1.0 },
                    clamp: 0.0,
                },
            }),
            multisample: Default::default(),
            multiview_mask: None,
            cache: None,
        })
    }
}
