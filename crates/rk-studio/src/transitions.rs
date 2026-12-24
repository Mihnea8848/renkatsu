// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Draws the transitions of a game: how what the player saw last becomes
//! what the game shows now ([`rk_script::transition::Change`]).
//!
//! The old picture is a copy of the last one drawn. The new one is the game
//! as it goes on. While nothing changes nothing here runs, and egui draws
//! the screens over the scene as it always does.

use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

use eframe::egui_wgpu::{self, wgpu};
use egui::epaint::ClippedShape;
use egui::{Rect, Vec2};
use rk_script::transition::{Change, Changes, Layer, Mask, Part, Pattern};
use wgpu::util::DeviceExt;

const FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::Rgba8Unorm;

/// The screens as they were drawn last, and where.
#[derive(Clone)]
pub struct Drawn {
    pub rect: Rect,
    /// The shapes of each screen, and whether it goes with the interaction.
    pub screens: Vec<(bool, Vec<ClippedShape>)>,
    /// A menu showed, and the game behind it.
    pub menu: bool,
}

/// What a frame is made of.
pub struct Frame<'a> {
    pub ctx: &'a egui::Context,
    pub gpu: &'a egui_wgpu::RenderState,
    /// The scene's picture, if there is one yet.
    pub picture: Option<wgpu::TextureView>,
}

struct Running {
    change: Change,
    seconds: f64,
    /// It was not drawn yet.
    fresh: bool,
    /// None only without a graphics card, as in tests.
    old: Option<Picture>,
}

/// A texture to draw into and to read.
#[derive(Clone)]
struct Picture {
    id: u64,
    size: [u32; 2],
    format: wgpu::TextureFormat,
    /// To draw into, and to read as it is stored.
    target: wgpu::TextureView,
    view: wgpu::TextureView,
}

/// The transitions of a game that run now.
pub struct Transitions {
    root: PathBuf,
    running: BTreeMap<Layer, Running>,
    /// Seconds the old picture waited for a scene to be built.
    waited: f64,
    gpu: Option<Gpu>,
    pub warnings: Vec<String>,
}

impl Transitions {
    pub fn new(root: PathBuf) -> Transitions {
        Transitions {
            root,
            running: BTreeMap::new(),
            waited: 0.0,
            gpu: None,
            warnings: Vec::new(),
        }
    }

    pub fn active(&self) -> bool {
        !self.running.is_empty()
    }

    /// Whether one of `layer` runs.
    pub fn runs(&self, layer: Layer) -> bool {
        self.running.contains_key(&layer)
    }

    /// Whether the old picture is there to look at while a scene is built.
    pub fn holds(&self) -> bool {
        self.runs(Layer::All) || self.runs(Layer::Picture)
    }

    pub fn waited(&self) -> f64 {
        self.waited
    }

    /// The game shows at once from here on.
    pub fn clear(&mut self) {
        self.running.clear();
        self.waited = 0.0;
        if let Some(gpu) = self.gpu.as_mut() {
            gpu.forget();
        }
    }

    /// Ends the one of `layer`.
    pub fn end(&mut self, layer: Layer) {
        self.running.remove(&layer);
        if self.running.is_empty() {
            self.clear();
        }
    }

    /// The interaction they came with is over: that of the whole screen
    /// ends with it.
    pub fn next(&mut self) {
        self.end(Layer::All);
    }

    /// Time passes. While the scene is built they go on only as far as they
    /// do without it.
    pub fn tick(&mut self, dt: f64, building: bool) {
        let mut held = false;
        for running in self.running.values_mut().filter(|r| !r.fresh) {
            let next = running.seconds + dt;
            if building && running.change.needs_new(next) {
                held = true;
            } else {
                running.seconds = next;
            }
        }
        self.waited = if held { self.waited + dt } else { 0.0 };
        self.running.retain(|_, r| r.seconds < r.change.seconds());
        if self.running.is_empty() {
            self.clear();
        }
    }

    /// Begins the transitions an interaction came with, from what was drawn
    /// last; from nothing if the game has not shown yet. `goes_on`: it is
    /// the same interaction, whose own screens showed.
    pub fn start(&mut self, changes: Changes, frame: &Frame, drawn: Option<&Drawn>, goes_on: bool) {
        if changes.is_empty() {
            return;
        }
        let mut gpu = self.gpu.take().unwrap_or_else(|| Gpu::new(frame.gpu));
        for (layer, change) in changes {
            let place = Place::new(frame.ctx, drawn.map_or(Rect::ZERO, |d| d.rect));
            let screens = drawn.filter(|_| layer != Layer::Picture).map(|drawn| {
                let keep = |passing: bool| goes_on || drawn.menu || !passing;
                let kept = drawn.screens.iter().filter(|(passing, _)| keep(*passing));
                kept.flat_map(|(_, shapes)| shapes.iter().cloned()).collect()
            });
            let screens = screens.map(|shapes| gpu.screens(frame, shapes, &place));
            let mut making = Making {
                encoder: gpu.encoder(),
                gpu: &mut gpu,
                size: place.size,
                unit: 1.0,
                root: &self.root,
                warnings: &mut self.warnings,
            };
            let old = match (layer, screens) {
                (Layer::Picture, _) if drawn.is_some() => making.scene(frame),
                (Layer::Screens, Some(screens)) => screens,
                (Layer::All, Some(screens)) => {
                    let scene = making.scene(frame);
                    making.whole(&scene, &screens)
                }
                _ => {
                    let alpha = if layer == Layer::Screens { 0.0 } else { 1.0 };
                    making.gpu.color(&mut making.encoder, [0.0, 0.0, 0.0, alpha])
                }
            };
            let encoder = making.encoder;
            gpu.queue().submit([encoder.finish()]);
            gpu.keep(&old);
            self.run(layer, change, Some(old));
        }
        self.gpu = Some(gpu);
        self.waited = 0.0;
    }

    fn run(&mut self, layer: Layer, change: Change, old: Option<Picture>) {
        let running = Running {
            change,
            seconds: 0.0,
            fresh: true,
            old,
        };
        self.running.insert(layer, running);
    }

    /// What shows now, as pictures for egui: that of the scene, and that of
    /// the screens or of everything. `shapes` are the screens' own; without
    /// them the scene is still being built.
    pub fn draw(
        &mut self,
        frame: &Frame,
        rect: Rect,
        unit: f32,
        shapes: Option<Vec<ClippedShape>>,
    ) -> Vec<(egui::TextureId, Rect)> {
        let Some(gpu) = self.gpu.as_mut() else {
            return Vec::new();
        };
        let place = Place::new(frame.ctx, rect);
        gpu.again();
        let mut making = Making {
            encoder: gpu.encoder(),
            gpu,
            size: place.size,
            unit,
            root: &self.root,
            warnings: &mut self.warnings,
        };
        let running = &self.running;
        let picture = running.get(&Layer::Picture).map(|running| {
            let new = shapes.is_some().then(|| making.scene(frame));
            making.shows(running, new.as_ref())
        });
        let all = running.get(&Layer::All);
        let one = running.get(&Layer::Screens);
        let over = match shapes {
            None => all.map(|running| making.shows(running, None)),
            Some(shapes) if all.is_some() || one.is_some() => {
                let mut screens = making.gpu.screens(frame, shapes, &place);
                if let Some(running) = one {
                    screens = making.shows(running, Some(&screens));
                }
                Some(match all {
                    None => screens,
                    Some(running) => {
                        let scene = picture.clone().unwrap_or_else(|| making.scene(frame));
                        let new = making.whole(&scene, &screens);
                        making.shows(running, Some(&new))
                    }
                })
            }
            Some(_) => None,
        };
        let Making { encoder, gpu, .. } = making;
        gpu.queue().submit([encoder.finish()]);
        self.running.values_mut().for_each(|r| r.fresh = false);
        let shown = [(0, picture), (1, over)];
        let shown = shown.into_iter().filter_map(|(slot, p)| Some((slot, p?)));
        shown.map(|(slot, p)| (gpu.show(slot, &p), place.rect)).collect()
    }
}

/// Where the game shows, on whole pixels.
struct Place {
    rect: Rect,
    size: [u32; 2],
    ppp: f32,
}

impl Place {
    fn new(ctx: &egui::Context, rect: Rect) -> Place {
        let ppp = ctx.pixels_per_point();
        let min = (rect.min.to_vec2() * ppp).round();
        let size = (rect.size() * ppp).round().max(Vec2::splat(1.0));
        Place {
            rect: Rect::from_min_size((min / ppp).to_pos2(), size / ppp),
            size: [size.x as u32, size.y as u32],
            ppp,
        }
    }
}

/// The values of `Step` in the shader.
#[derive(Clone, Copy, Default)]
struct Step {
    does: f32,
    part: f32,
    unit: f32,
    ramp: f32,
    tile: [f32; 2],
    solid: bool,
    reverse: bool,
    pattern: f32,
    block: f32,
    crop_a: [f32; 4],
    crop_b: [f32; 4],
    at: [f32; 4],
}

const OVER: f32 = 0.0;
const MIX: f32 = 1.0;
const SHAPE: f32 = 2.0;
const BLOCKS: f32 = 3.0;
const MOVE: f32 = 4.0;
const SHIFT: f32 = 5.0;

const WHOLE: [f32; 4] = [0.0, 0.0, 1.0, 1.0];

impl Step {
    fn bytes(&self, size: [u32; 2]) -> Vec<u8> {
        let flag = |on: bool| if on { 1.0 } else { 0.0 };
        let mut values = vec![self.does, self.part, self.unit, self.ramp];
        values.extend([size[0] as f32, size[1] as f32, self.tile[0], self.tile[1]]);
        values.extend([flag(self.solid), flag(self.reverse), self.pattern, self.block]);
        [self.crop_a, self.crop_b, self.at]
            .iter()
            .for_each(|v| values.extend(v));
        values.iter().flat_map(|v: &f32| v.to_le_bytes()).collect()
    }
}

/// The making of one frame.
struct Making<'a> {
    gpu: &'a mut Gpu,
    encoder: wgpu::CommandEncoder,
    size: [u32; 2],
    unit: f32,
    root: &'a Path,
    warnings: &'a mut Vec<String>,
}

impl Making<'_> {
    fn step(&mut self, step: Step, a: &wgpu::TextureView, b: Option<&Picture>, mask: Option<&Picture>) -> Picture {
        let target = self.gpu.target(self.size, FORMAT);
        let [b, mask] = [b, mask].map(|p| p.map_or(self.gpu.blank.clone(), |p| p.view.clone()));
        self.gpu.pass(&mut self.encoder, &target, step, [a, &b, &mask]);
        target
    }

    /// The scene's picture as it is now.
    fn scene(&mut self, frame: &Frame) -> Picture {
        let blank = self.gpu.blank.clone();
        let step = Step {
            does: OVER,
            solid: true,
            crop_a: WHOLE,
            crop_b: WHOLE,
            ..Step::default()
        };
        self.step(step, frame.picture.as_ref().unwrap_or(&blank), None, None)
    }

    /// The screens over the scene.
    fn whole(&mut self, scene: &Picture, screens: &Picture) -> Picture {
        let step = Step {
            does: OVER,
            crop_a: WHOLE,
            crop_b: WHOLE,
            ..Step::default()
        };
        self.step(step, &scene.view, Some(screens), None)
    }

    /// What shows of one that runs. What is new to egui this frame, such as
    /// a letter, can only be drawn from the next one on.
    fn shows(&mut self, running: &Running, new: Option<&Picture>) -> Picture {
        let old = running.old.as_ref().expect("made with one");
        if running.fresh || new.is_none() && running.change.needs_new(running.seconds) {
            return old.clone();
        }
        let pictures = [old, new.unwrap_or(old)];
        self.make(&running.change, running.seconds, pictures)
    }

    /// Makes what `change` shows after `t` seconds.
    fn make(&mut self, change: &Change, t: f64, pictures: [&Picture; 2]) -> Picture {
        let along = |seconds: f64| if seconds > 0.0 { t / seconds } else { 1.0 };
        match change {
            Change::Old => pictures[0].clone(),
            Change::New => pictures[1].clone(),
            Change::Color { color } => {
                let [r, g, b, a] = color.map(|c| c as f64);
                self.gpu.color(&mut self.encoder, [r * a, g * a, b * a, a])
            }
            Change::Picture { file, tile } => match self.gpu.image(self.root, file, self.warnings) {
                Some(image) => {
                    let crop = match tile {
                        // A picture is read again past its end.
                        true => {
                            let of = |side: usize| self.size[side] as f32 / (image.size[side] as f32 * self.unit);
                            [0.0, 0.0, of(0), of(1)]
                        }
                        false => cover(image.size, self.size),
                    };
                    let step = Step {
                        does: OVER,
                        crop_a: crop,
                        crop_b: WHOLE,
                        ..Step::default()
                    };
                    self.step(step, &image.view, None, None)
                }
                None => self.gpu.color(&mut self.encoder, [0.0, 0.0, 0.0, 1.0]),
            },
            Change::Rest { of, .. } => self.make(of, t, pictures),
            Change::Dissolve {
                seconds,
                from,
                to,
                pace,
            } => {
                let new = self.make(to, t, pictures);
                if t >= *seconds {
                    return new;
                }
                let old = self.make(from, t, pictures);
                let step = Step {
                    does: MIX,
                    part: pace.at(along(*seconds)).clamp(0.0, 1.0),
                    ..Step::default()
                };
                self.step(step, &old.view, Some(&new), None)
            }
            Change::Shape {
                seconds,
                from,
                to,
                by,
                ramp,
                reverse,
                pace,
            } => {
                let new = self.make(to, t, pictures);
                if t >= *seconds {
                    return new;
                }
                let old = self.make(from, t, pictures);
                let mut step = Step {
                    does: SHAPE,
                    part: pace.at(along(*seconds)).clamp(0.0, 1.0),
                    unit: self.unit,
                    ramp: ramp.max(1.0) / 256.0,
                    reverse: *reverse,
                    ..Step::default()
                };
                let mut mask = None;
                match by {
                    Mask::Pattern { pattern } => {
                        step.pattern = match pattern {
                            Pattern::Blinds => 1.0,
                            Pattern::Squares => 2.0,
                        }
                    }
                    Mask::File { file, tile } => match self.gpu.image(self.root, file, self.warnings) {
                        Some(image) => {
                            if *tile {
                                step.tile = image.size.map(|s| s as f32);
                            }
                            step.at = cover(image.size, self.size);
                            mask = Some(image);
                        }
                        None => step.does = MIX,
                    },
                }
                self.step(step, &old.view, Some(&new), mask.as_ref())
            }
            Change::Pixellate {
                seconds,
                steps,
                from,
                to,
            } => {
                if t >= *seconds {
                    return self.make(to, t, pictures);
                }
                let (size, new) = blocks(along(*seconds), *steps);
                let picture = self.make(if new { to } else { from }, t, pictures);
                let step = Step {
                    does: BLOCKS,
                    block: (size as f32 * self.unit).max(1.0),
                    ..Step::default()
                };
                self.step(step, &picture.view, None, None)
            }
            Change::Move { seconds, under, over } => {
                let part = along(*seconds).min(1.0) as f32;
                let a = self.make(&under.of, t, pictures);
                let b = self.make(&over.of, t, pictures);
                let (crop_a, at_a) = moved(under, part, self.size);
                let (crop_b, at_b) = moved(over, part, self.size);
                let step = Step {
                    does: MOVE,
                    crop_a,
                    crop_b,
                    at: [at_a[0], at_a[1], at_b[0], at_b[1]],
                    ..Step::default()
                };
                self.step(step, &a.view, Some(&b), None)
            }
            Change::Shake {
                of,
                start,
                end,
                parts,
                period,
                bounce,
                repeat,
                pace,
                ..
            } => {
                let picture = self.make(of, t, pictures);
                let part = pace.at(swing(t, *period, *repeat));
                let part = match bounce {
                    true if part * 2.0 > 1.0 => 2.0 - part * 2.0,
                    true => part * 2.0,
                    false => part,
                };
                let at = [0, 1].map(|side| {
                    let size = self.size[side] as f32;
                    // Where it is, in pixels.
                    let of = |value: f32, is_part: bool| value * if is_part { size } else { self.unit };
                    let (from, to) = (of(start[side], parts[side]), of(end[side], parts[side + 2]));
                    (from + (to - from) * part).round() / size
                });
                let step = Step {
                    does: SHIFT,
                    at: [at[0], at[1], 0.0, 0.0],
                    ..Step::default()
                };
                self.step(step, &picture.view, None, None)
            }
            Change::Series { parts } => match Change::part(parts, t) {
                Some((part, t)) => self.make(part, t, pictures),
                None => pictures[1].clone(),
            },
        }
    }
}

/// The part of a picture of `size` that covers `over` without bending it.
fn cover(size: [u32; 2], over: [u32; 2]) -> [f32; 4] {
    let by = [0, 1].map(|side| over[side] as f32 / size[side].max(1) as f32);
    let most = by[0].max(by[1]);
    let [w, h] = by.map(|b| b / most);
    [(1.0 - w) / 2.0, (1.0 - h) / 2.0, w, h]
}

/// The side of the squares of a pixellate, in the game's pixels, and
/// whether they are of the new picture yet.
fn blocks(part: f64, steps: u32) -> (u32, bool) {
    let steps = steps.clamp(1, 16);
    let step = ((part.max(0.0) * 2.0 * steps as f64) as u32 + 1).min(steps * 2);
    match step > steps {
        true => (1 << (steps * 2 - step + 1), true),
        false => (1 << step, false),
    }
}

/// How far along its way a move is after `t` seconds.
fn swing(t: f64, period: f64, repeat: bool) -> f64 {
    if period <= 0.0 {
        return 1.0;
    }
    match repeat {
        true => t % period / period,
        false => (t / period).min(1.0),
    }
}

/// Which part of a picture shows and where, on whole pixels.
fn moved(of: &Part, part: f32, size: [u32; 2]) -> ([f32; 4], [f32; 2]) {
    let between = |a: f32, b: f32, side: usize| {
        let size = size[side] as f32;
        ((a + (b - a) * part) * size).round() / size
    };
    let [a, b] = of.crop;
    let crop = std::array::from_fn(|i| between(a[i], b[i], i % 2));
    let [a, b] = of.at;
    (crop, std::array::from_fn(|i| between(a[i], b[i], i)))
}

/// Pictures files gave that are kept for the next transition.
const KEPT: usize = 8;

struct Gpu {
    state: egui_wgpu::RenderState,
    pipeline: wgpu::RenderPipeline,
    layout: wgpu::BindGroupLayout,
    sampler: wgpu::Sampler,
    /// Nothing: a pixel no one drew.
    blank: wgpu::TextureView,
    count: u64,
    /// The textures of this frame, and those the next may take.
    used: Vec<Picture>,
    free: Vec<Picture>,
    images: Vec<(String, Option<Picture>)>,
    /// What egui knows the finished pictures by.
    shown: [Option<egui::TextureId>; 2],
}

impl Gpu {
    fn new(state: &egui_wgpu::RenderState) -> Gpu {
        let device = &state.device;
        let shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("transitions"),
            source: wgpu::ShaderSource::Wgsl(include_str!("transitions.wgsl").into()),
        });
        let entry = |binding, ty| wgpu::BindGroupLayoutEntry {
            binding,
            visibility: wgpu::ShaderStages::FRAGMENT,
            ty,
            count: None,
        };
        let texture = wgpu::BindingType::Texture {
            sample_type: wgpu::TextureSampleType::Float { filterable: true },
            view_dimension: wgpu::TextureViewDimension::D2,
            multisampled: false,
        };
        let uniform = wgpu::BindingType::Buffer {
            ty: wgpu::BufferBindingType::Uniform,
            has_dynamic_offset: false,
            min_binding_size: None,
        };
        let layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("transitions"),
            entries: &[
                entry(0, uniform),
                entry(1, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
                entry(2, texture),
                entry(3, texture),
                entry(4, texture),
            ],
        });
        let pipeline_layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: Some("transitions"),
            bind_group_layouts: &[Some(&layout)],
            immediate_size: 0,
        });
        let pipeline = device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some("transitions"),
            layout: Some(&pipeline_layout),
            vertex: wgpu::VertexState {
                module: &shader,
                entry_point: Some("vs"),
                buffers: &[],
                compilation_options: Default::default(),
            },
            fragment: Some(wgpu::FragmentState {
                module: &shader,
                entry_point: Some("fs"),
                targets: &[Some(FORMAT.into())],
                compilation_options: Default::default(),
            }),
            primitive: wgpu::PrimitiveState::default(),
            depth_stencil: None,
            multisample: wgpu::MultisampleState::default(),
            multiview_mask: None,
            cache: None,
        });
        let blank = device.create_texture_with_data(
            &state.queue,
            &texture_of([1, 1], FORMAT, wgpu::TextureUsages::TEXTURE_BINDING),
            wgpu::util::TextureDataOrder::LayerMajor,
            &[0; 4],
        );
        Gpu {
            pipeline,
            layout,
            sampler: device.create_sampler(&wgpu::SamplerDescriptor {
                label: Some("transitions"),
                mag_filter: wgpu::FilterMode::Linear,
                min_filter: wgpu::FilterMode::Linear,
                ..Default::default()
            }),
            blank: blank.create_view(&Default::default()),
            state: state.clone(),
            count: 0,
            used: Vec::new(),
            free: Vec::new(),
            images: Vec::new(),
            shown: [None, None],
        }
    }

    fn queue(&self) -> &wgpu::Queue {
        &self.state.queue
    }

    fn encoder(&self) -> wgpu::CommandEncoder {
        self.state.device.create_command_encoder(&Default::default())
    }

    /// A new frame: the textures of the last one can be drawn into again.
    fn again(&mut self) {
        // Those it had no use for go, as after the window changed its size.
        self.free = std::mem::take(&mut self.used);
    }

    /// A texture to draw into, for this frame.
    fn target(&mut self, size: [u32; 2], format: wgpu::TextureFormat) -> Picture {
        let known = self.free.iter().position(|p| p.size == size && p.format == format);
        let picture = match known {
            Some(at) => self.free.swap_remove(at),
            None => {
                self.count += 1;
                let usage = wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING;
                let plain = [format.remove_srgb_suffix()];
                let texture = self.state.device.create_texture(&wgpu::TextureDescriptor {
                    view_formats: &plain,
                    ..texture_of(size, format, usage)
                });
                Picture {
                    id: self.count,
                    size,
                    format,
                    target: texture.create_view(&Default::default()),
                    view: texture.create_view(&wgpu::TextureViewDescriptor {
                        format: Some(plain[0]),
                        ..Default::default()
                    }),
                }
            }
        };
        self.used.push(picture.clone());
        picture
    }

    /// Keeps a texture past its frame.
    fn keep(&mut self, picture: &Picture) {
        self.used.retain(|p| p.id != picture.id);
    }

    /// Gives back what transitions were drawn into, but not the pictures
    /// of files.
    fn forget(&mut self) {
        self.used.clear();
        self.free.clear();
        let mut renderer = self.state.renderer.write();
        for id in self.shown.iter_mut().filter_map(Option::take) {
            renderer.free_texture(&id);
        }
    }

    /// One colour, times its opacity already.
    fn color(&mut self, encoder: &mut wgpu::CommandEncoder, [r, g, b, a]: [f64; 4]) -> Picture {
        let target = self.target([1, 1], FORMAT);
        begin(encoder, &target, wgpu::Color { r, g, b, a });
        target
    }

    fn pass(
        &self,
        encoder: &mut wgpu::CommandEncoder,
        target: &Picture,
        step: Step,
        [a, b, mask]: [&wgpu::TextureView; 3],
    ) {
        let device = &self.state.device;
        let values = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: Some("transitions"),
            contents: &step.bytes(target.size),
            usage: wgpu::BufferUsages::UNIFORM,
        });
        let entry = |binding, resource| wgpu::BindGroupEntry { binding, resource };
        let group = device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: Some("transitions"),
            layout: &self.layout,
            entries: &[
                entry(0, values.as_entire_binding()),
                entry(1, wgpu::BindingResource::Sampler(&self.sampler)),
                entry(2, wgpu::BindingResource::TextureView(a)),
                entry(3, wgpu::BindingResource::TextureView(b)),
                entry(4, wgpu::BindingResource::TextureView(mask)),
            ],
        });
        let mut pass = begin(encoder, target, wgpu::Color::TRANSPARENT);
        pass.set_pipeline(&self.pipeline);
        pass.set_bind_group(0, &group, &[]);
        pass.draw(0..3, 0..1);
    }

    /// The screens alone, drawn by egui as it does in the window.
    fn screens(&mut self, frame: &Frame, shapes: Vec<ClippedShape>, place: &Place) -> Picture {
        let target = self.target(place.size, self.state.target_format);
        let shapes = shapes.into_iter().map(|mut clipped| {
            let by = -place.rect.min.to_vec2();
            clipped.shape.translate(by);
            clipped.clip_rect = clipped.clip_rect.translate(by);
            clipped
        });
        let jobs = frame.ctx.tessellate(shapes.collect(), place.ppp);
        let screen = egui_wgpu::ScreenDescriptor {
            size_in_pixels: place.size,
            pixels_per_point: place.ppp,
        };
        let (device, queue) = (&self.state.device, &self.state.queue);
        let mut encoder = self.encoder();
        let mut renderer = self.state.renderer.write();
        let mut buffers = renderer.update_buffers(device, queue, &mut encoder, &jobs, &screen);
        let mut pass = begin(&mut encoder, &target, wgpu::Color::TRANSPARENT).forget_lifetime();
        renderer.render(&mut pass, &jobs, &screen);
        drop(pass);
        // By itself: egui has one buffer for the shapes of a submission.
        buffers.push(encoder.finish());
        queue.submit(buffers);
        target
    }

    /// A picture file of the project; None, told once, if it can not be
    /// read.
    fn image(&mut self, root: &Path, file: &str, warnings: &mut Vec<String>) -> Option<Picture> {
        if let Some((_, known)) = self.images.iter().find(|(f, _)| f == file) {
            return known.clone();
        }
        let read = || -> anyhow::Result<image::RgbaImage> {
            let bytes = std::fs::read(root.join(file))?;
            Ok(image::load_from_memory(&bytes)?.into_rgba8())
        };
        let made = match read() {
            Ok(image) => Some(self.upload(image)),
            Err(e) => {
                warnings.push(format!("A transition could not read the picture {file}: {e}"));
                None
            }
        };
        if self.images.len() >= KEPT {
            self.images.remove(0);
        }
        self.images.push((file.to_owned(), made.clone()));
        made
    }

    fn upload(&mut self, mut image: image::RgbaImage) -> Picture {
        let most = self.state.device.limits().max_texture_dimension_2d;
        if image.width().max(image.height()) > most {
            let by = most as f32 / image.width().max(image.height()) as f32;
            let side = |s: u32| ((s as f32 * by) as u32).clamp(1, most);
            let (w, h) = (side(image.width()), side(image.height()));
            image = image::imageops::resize(&image, w, h, image::imageops::FilterType::Triangle);
        }
        for pixel in image.pixels_mut() {
            let [r, g, b, a] = pixel.0;
            let times = |c: u8| ((c as u32 * a as u32 + 127) / 255) as u8;
            pixel.0 = [times(r), times(g), times(b), a];
        }
        let size = [image.width(), image.height()];
        let texture = self.state.device.create_texture_with_data(
            &self.state.queue,
            &texture_of(size, FORMAT, wgpu::TextureUsages::TEXTURE_BINDING),
            wgpu::util::TextureDataOrder::LayerMajor,
            &image,
        );
        let view = texture.create_view(&Default::default());
        self.count += 1;
        Picture {
            id: self.count,
            size,
            format: FORMAT,
            target: view.clone(),
            view,
        }
    }

    /// Hands a finished picture to egui.
    fn show(&mut self, slot: usize, picture: &Picture) -> egui::TextureId {
        let (device, filter) = (&self.state.device, wgpu::FilterMode::Linear);
        let mut renderer = self.state.renderer.write();
        match self.shown[slot] {
            Some(id) => {
                renderer.update_egui_texture_from_wgpu_texture(device, &picture.view, filter, id);
                id
            }
            None => {
                let id = renderer.register_native_texture(device, &picture.view, filter);
                self.shown[slot] = Some(id);
                id
            }
        }
    }
}

impl Drop for Gpu {
    fn drop(&mut self) {
        self.forget();
    }
}

fn texture_of(
    size: [u32; 2],
    format: wgpu::TextureFormat,
    usage: wgpu::TextureUsages,
) -> wgpu::TextureDescriptor<'static> {
    wgpu::TextureDescriptor {
        label: Some("transitions"),
        size: wgpu::Extent3d {
            width: size[0],
            height: size[1],
            depth_or_array_layers: 1,
        },
        mip_level_count: 1,
        sample_count: 1,
        dimension: wgpu::TextureDimension::D2,
        format,
        usage,
        view_formats: &[],
    }
}

fn begin<'a>(encoder: &'a mut wgpu::CommandEncoder, target: &Picture, clear: wgpu::Color) -> wgpu::RenderPass<'a> {
    encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
        label: Some("transitions"),
        color_attachments: &[Some(wgpu::RenderPassColorAttachment {
            view: &target.target,
            resolve_target: None,
            depth_slice: None,
            ops: wgpu::Operations {
                load: wgpu::LoadOp::Clear(clear),
                store: wgpu::StoreOp::Store,
            },
        })],
        ..Default::default()
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_picture_covers_the_screen_in_its_own_shape() {
        assert_eq!(cover([1920, 1080], [960, 540]), WHOLE);
        // Of a square the middle shows on a wide screen.
        assert_eq!(cover([100, 100], [200, 100]), [0.0, 0.25, 1.0, 0.5]);
        assert_eq!(cover([100, 100], [100, 200]), [0.25, 0.0, 0.5, 1.0]);
    }

    #[test]
    fn a_pixellate_grows_over_the_old_and_shrinks_over_the_new() {
        let sizes: Vec<_> = (0..6).map(|i| blocks((i as f64 + 0.5) / 6.0, 3)).collect();
        let expected = [(2, false), (4, false), (8, false), (8, true), (4, true), (2, true)];
        assert_eq!(sizes, expected);
        assert_eq!(blocks(1.0, 3), (2, true));
    }

    #[test]
    fn a_part_moves_on_whole_pixels() {
        let part = Part {
            of: Box::new(Change::New),
            crop: [[1.0, 0.0, 0.0, 1.0], WHOLE],
            at: [[0.0, 0.0], [0.0, 0.0]],
        };
        let (crop, at) = moved(&part, 0.333, [100, 50]);
        assert_eq!((crop, at), ([0.67, 0.0, 0.33, 1.0], [0.0, 0.0]));
        assert_eq!(swing(0.25, 0.1, true) as f32, 0.5);
        assert_eq!(swing(0.25, 0.1, false), 1.0);
    }

    #[test]
    fn a_fade_goes_to_black_while_the_scene_builds() {
        let black = Change::Color {
            color: [0.0, 0.0, 0.0, 1.0],
        };
        let half = |from, to| Change::Dissolve {
            seconds: 0.5,
            from: Box::new(from),
            to: Box::new(to),
            pace: Default::default(),
        };
        let change = Change::Series {
            parts: vec![half(Change::Old, black.clone()), half(black, Change::New)],
        };
        let mut all = Transitions::new(PathBuf::new());
        all.run(Layer::All, change, None);
        // The first frame shows the old picture.
        all.tick(0.1, true);
        assert_eq!(all.running[&Layer::All].seconds, 0.0);
        all.running.get_mut(&Layer::All).unwrap().fresh = false;
        (0..10).for_each(|_| all.tick(0.1, true));
        assert!(all.runs(Layer::All) && all.waited() > 0.4);
        assert!(all.running[&Layer::All].seconds < 0.5);
        (0..7).for_each(|_| all.tick(0.1, false));
        assert!(!all.active() && all.waited() == 0.0);
    }

    #[test]
    fn that_of_the_whole_screen_ends_with_its_interaction() {
        let mut all = Transitions::new(PathBuf::new());
        let rest = || Change::Rest {
            seconds: 1.0,
            of: Box::new(Change::New),
        };
        all.run(Layer::All, rest(), None);
        all.run(Layer::Picture, rest(), None);
        all.next();
        assert!(!all.runs(Layer::All) && all.runs(Layer::Picture) && all.holds());
    }
}
