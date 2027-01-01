// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Draws the 2D pictures of a game with the 3D view among them, as one
//! picture ([`rk_script::pictures::Pictures`]). While a game has none,
//! nothing here runs.

mod layout;

use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::sync::mpsc::{channel, Receiver};

use eframe::egui_wgpu::{self, wgpu};
use egui::epaint::ClippedShape;
use egui::Rect;
use glam::{Affine2, Mat4, Vec2, Vec4};
use layout::{Measure, Piece, Sheet, Source};
use rk_script::pictures::Pictures;
use rk_script::ui::Node;
use wgpu::util::DeviceExt;

const FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::Rgba8Unorm;

/// Memory the pictures of files may take before those not used go.
const ROOM: u64 = 512 << 20;

/// Lays out something a screen can show: the shapes egui draws, in points
/// from the corner, and its size in pixels of the game's screen.
pub type Lay<'a> = dyn FnMut(&Node, egui::Vec2) -> (Vec<ClippedShape>, egui::Vec2) + 'a;

/// What a frame is made from.
pub struct Frame<'a> {
    pub ctx: &'a egui::Context,
    /// The 3D view, if there is one yet.
    pub scene: Option<wgpu::TextureView>,
    pub lay: &'a mut Lay<'a>,
}

/// The pictures of a game.
pub struct Board {
    root: PathBuf,
    gpu: Option<Gpu>,
    files: Files,
    /// What was drawn last, and what egui knows it by.
    last: Option<wgpu::TextureView>,
    id: Option<egui::TextureId>,
    laid: Option<Laid>,
    /// Outlines around the pictures shown under tags.
    pub outlines: Vec<Outline>,
    pub warnings: Vec<String>,
}

/// The pictures drawn last, where they are.
struct Laid {
    sheet: Sheet,
    /// The game's own screen: its corner and its size in pixels, and
    /// pixels to one of its own.
    from: Vec2,
    extent: Vec2,
    unit: f32,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Outline {
    pub tag: String,
    /// As the screen shows it, times its opacity.
    pub color: [f32; 4],
    /// That of a second line around the first.
    pub edge: [f32; 4],
    /// What is laid over them, in the same way.
    pub fill: [f32; 4],
    /// In pixels of the game's own screen.
    pub width: f32,
    pub edge_width: f32,
}

/// Where a tag's pictures are, in pixels.
pub struct Found {
    pub min: Vec2,
    pub max: Vec2,
    /// How many pictures lie over the one under the pointer.
    pub under: Option<usize>,
}

/// Where the game's own screen is in what shows: all of it, or, once
/// `scene` closed the 3D scene, the middle in the game's own shape.
/// Gives its corner and size in pixels, and pixels to one of the game's.
fn view(size: [u32; 2], own: [f32; 2], flat: bool) -> (Vec2, Vec2, f32) {
    let full = Vec2::new(size[0] as f32, size[1] as f32);
    let own = Vec2::from(own).max(Vec2::ONE);
    let unit = (full.min_element() / own.min_element()).min(full.max_element() / own.max_element());
    if !flat {
        return (Vec2::ZERO, full, unit);
    }
    let unit = (full / own).min_element();
    ((full - own * unit) / 2.0, own * unit, unit)
}

impl Board {
    pub fn new(root: PathBuf) -> Board {
        Board {
            files: Files::default(),
            root,
            gpu: None,
            last: None,
            id: None,
            laid: None,
            outlines: Vec::new(),
            warnings: Vec::new(),
        }
    }

    /// The game's own screen in the picture: its corner in pixels, its size
    /// in its own pixels, and how many pixels one of those is.
    pub fn own_screen(&self) -> Option<(Vec2, Vec2, f32)> {
        self.laid.as_ref().map(|l| (l.from, l.extent / l.unit, l.unit))
    }

    /// From a place in the 3D view, 0 to 1, to its pixel. None where the
    /// view is part of an effect.
    pub fn scene_at(&self) -> Option<Affine2> {
        let laid = self.laid.as_ref()?;
        let view = laid.sheet.pieces.iter().find(|p| p.of == Source::Scene)?;
        let out = Affine2::from_scale_angle_translation(Vec2::splat(laid.unit), 0.0, laid.from);
        Some(out * view.affine()?)
    }

    /// Where the pictures of a tag are, if any shows. What is clear in a
    /// picture is not under the pointer.
    pub fn find(&self, tag: &str, pointer: Option<Vec2>) -> Option<Found> {
        let laid = self.laid.as_ref()?;
        let pointer = pointer.map(|p| (p - laid.from) / laid.unit);
        let mut found: Option<Found> = None;
        for (over, piece) in laid.sheet.pieces.iter().rev().enumerate() {
            if piece.tag.as_deref() != Some(tag) {
                continue;
            }
            let all = found.get_or_insert(Found {
                min: Vec2::INFINITY,
                max: Vec2::NEG_INFINITY,
                under: None,
            });
            for (at, _) in &piece.corners {
                let at = laid.from + *at * laid.unit;
                (all.min, all.max) = (all.min.min(at), all.max.max(at));
            }
            if all.under.is_none() && pointer.is_some_and(|p| self.covers(piece, p)) {
                all.under = Some(over);
            }
        }
        found
    }

    fn covers(&self, piece: &Piece, at: Vec2) -> bool {
        let Some(to) = piece.affine().filter(|m| m.matrix2.determinant().abs() > 1e-9) else {
            return false;
        };
        let on = to.inverse().transform_point2(at);
        let sides = piece.corners.iter().zip(piece.corners.iter().cycle().skip(1));
        let mut turns = sides.map(|(a, b)| (b.0 - a.0).perp_dot(at - a.0));
        let first = turns.next().unwrap_or_default();
        turns.all(|t| t * first >= 0.0)
            && match &piece.of {
                Source::File(file) => self.files.solid(file, on),
                _ => true,
            }
    }

    /// What was drawn last.
    pub fn shown(&self) -> Option<wgpu::TextureView> {
        self.last.clone()
    }

    /// Hands a finished picture to egui.
    pub fn show(&mut self, state: &egui_wgpu::RenderState, view: &wgpu::TextureView) -> egui::TextureId {
        let filter = wgpu::FilterMode::Linear;
        let mut renderer = state.renderer.write();
        if let Some(id) = self.id {
            renderer.update_egui_texture_from_wgpu_texture(&state.device, view, filter, id);
            return id;
        }
        let id = renderer.register_native_texture(&state.device, view, filter);
        self.id = Some(id);
        id
    }

    /// The game has no pictures now. Files stay for a while, as they may
    /// come again.
    pub fn forget(&mut self) {
        self.last = None;
        self.laid = None;
        if let Some(gpu) = self.gpu.as_mut() {
            gpu.used.clear();
            gpu.free.clear();
            gpu.smooth = None;
            if let Some(id) = self.id.take() {
                gpu.state.renderer.write().free_texture(&id);
            }
        }
    }

    /// Reads files ahead that may show soon.
    pub fn soon(&mut self, files: &[String]) {
        self.files.ahead(&self.root, files);
    }

    /// Draws everything into one picture of `size` pixels, to be read as it
    /// is stored.
    pub fn draw(
        &mut self,
        state: &egui_wgpu::RenderState,
        pictures: &Pictures,
        frame: Frame,
        size: [u32; 2],
    ) -> wgpu::TextureView {
        let view = self.draw_into(state, pictures, frame, size).view;
        self.last = Some(view.clone());
        view
    }

    /// The same as RGBA bytes, for the picture of a save.
    pub fn bytes(
        &mut self,
        state: &egui_wgpu::RenderState,
        pictures: &Pictures,
        frame: Frame,
        size: [u32; 2],
    ) -> Vec<u8> {
        let target = self.draw_into(state, pictures, frame, size);
        read(state, &target.texture, size)
    }

    fn draw_into(
        &mut self,
        state: &egui_wgpu::RenderState,
        pictures: &Pictures,
        frame: Frame,
        size: [u32; 2],
    ) -> Texture {
        let gpu = self.gpu.get_or_insert_with(|| Gpu::new(state));
        gpu.again();
        self.files.frame += 1;
        let (from, extent, unit) = view(size, pictures.size, pictures.flat);
        let full = Vec2::new(size[0] as f32, size[1] as f32);
        let mut making = Making {
            encoder: state.device.create_command_encoder(&Default::default()),
            gpu,
            files: &mut self.files,
            root: &self.root,
            warnings: &mut self.warnings,
            unit,
            scene_at: (-from / unit, full / unit),
            flat: pictures.flat,
            frame,
        };
        let mut sheet = layout::lay(&pictures.look, extent / unit, &mut making);
        for outline in &self.outlines {
            outline.put(&mut sheet);
        }
        let target = making.gpu.target(size);
        let clip = [from, extent].map(|v| v.round().max(Vec2::ZERO).as_uvec2());
        making.sheet(&sheet, &target, from, unit, wgpu::Color::BLACK, Some(clip));
        let Making { encoder, files, .. } = making;
        state.queue.submit([encoder.finish()]);
        files.tidy();
        self.laid = Some(Laid {
            sheet,
            from,
            extent,
            unit,
        });
        target
    }
}

impl Outline {
    /// Adds copies of the tag's pictures in one colour, moved a little each
    /// way, under them, and one over them.
    fn put(&self, sheet: &mut Sheet) {
        // Another kind would be made anew for each copy.
        let own = |p: &Piece| p.tag.as_deref() == Some(&self.tag) && matches!(p.of, Source::File(_));
        let (Some(under), Some(top)) = (sheet.pieces.iter().position(own), sheet.pieces.iter().rposition(own)) else {
            return;
        };
        const WAYS: usize = 16;
        let one = |color| Mat4::from_cols(Vec4::ZERO, Vec4::ZERO, Vec4::ZERO, Vec4::from(color));
        let copy = |piece: &Piece, by: Vec2, color| Piece {
            corners: piece.corners.iter().map(|(at, uv)| (*at + by, *uv)).collect(),
            color: one(color),
            tag: None,
            ..piece.clone()
        };
        let pieces = || sheet.pieces.iter().filter(|p| own(p));
        let over: Vec<_> = pieces().map(|p| copy(p, Vec2::ZERO, self.fill)).collect();
        let mut copies = Vec::new();
        let reach = self.width + self.edge_width;
        for (color, width) in [(self.edge, reach), (self.color, self.width)] {
            if color[3] == 0.0 {
                continue;
            }
            for piece in pieces() {
                for way in 0..WAYS {
                    let by = Vec2::from_angle(way as f32 / WAYS as f32 * std::f32::consts::TAU) * width;
                    copies.push(copy(piece, by, color));
                }
            }
        }
        sheet.pieces.splice(top + 1..top + 1, over);
        sheet.pieces.splice(under..under, copies);
    }
}

impl Drop for Board {
    fn drop(&mut self) {
        self.forget();
    }
}

/// A texture to draw into and to read.
#[derive(Clone)]
struct Texture {
    texture: wgpu::Texture,
    view: wgpu::TextureView,
}

impl Texture {
    fn size(&self) -> [u32; 2] {
        [self.texture.width(), self.texture.height()]
    }
}

/// The making of one frame.
struct Making<'a, 'f> {
    encoder: wgpu::CommandEncoder,
    gpu: &'a mut Gpu,
    files: &'a mut Files,
    root: &'a Path,
    warnings: &'a mut Vec<String>,
    /// Pixels to a pixel of the game's own screen.
    unit: f32,
    scene_at: (Vec2, Vec2),
    flat: bool,
    frame: Frame<'f>,
}

impl Measure for Making<'_, '_> {
    fn file(&mut self, file: &str) -> Option<Vec2> {
        let picture = self
            .files
            .get(self.gpu, &mut self.encoder, self.root, file, self.warnings)?;
        Some(Vec2::new(picture.width() as f32, picture.height() as f32))
    }

    fn node(&mut self, node: &Node, space: Vec2) -> Vec2 {
        let (shapes, size) = (self.frame.lay)(node, egui::vec2(space.x, space.y));
        let size = Vec2::new(size.x, size.y);
        self.gpu.nodes.push((node.clone(), shapes, size));
        size
    }

    fn scene(&self) -> (Vec2, Vec2) {
        self.scene_at
    }
}

/// How wide a blur of so many pixels is, as its shader takes it. Ren'Py
/// reads a smaller copy of the picture, which is about as soft as this.
const SOFT: f32 = 0.645;

/// The widest blur made at full size. A wider one is made of a smaller
/// copy, which looks the same.
const WIDE: f32 = 6.0;

impl Making<'_, '_> {
    /// Draws a sheet into a texture, `from` its corner.
    fn sheet(
        &mut self,
        sheet: &Sheet,
        target: &Texture,
        from: Vec2,
        unit: f32,
        clear: wgpu::Color,
        clip: Option<[glam::UVec2; 2]>,
    ) {
        let size = target.size();
        let full = Vec2::new(size[0] as f32, size[1] as f32);
        let mut corners: Vec<f32> = Vec::new();
        let mut runs: Vec<(wgpu::TextureView, u32)> = Vec::new();
        let mut slanted = false;
        for piece in &sheet.pieces {
            let Some((view, does)) = self.source(piece) else {
                continue;
            };
            let at = |(p, uv): (Vec2, Vec2)| {
                let p = (from + p * unit) / full * 2.0 - 1.0;
                (Vec2::new(p.x, -p.y), uv)
            };
            let count = push(&mut corners, piece.corners.iter().copied().map(at), does, piece.color);
            runs.push((view, count));
            slanted |= piece
                .corners
                .iter()
                .zip(piece.corners.iter().cycle().skip(1))
                .any(|(a, b)| {
                    let along = (b.0 - a.0).abs() * unit;
                    along.x > 0.02 && along.y > 0.02
                });
        }
        let gpu = &mut *self.gpu;
        let smooth = slanted.then(|| gpu.smooth(size));
        gpu.pass(
            &mut self.encoder,
            (target, smooth.as_ref()),
            clear,
            &corners,
            &runs,
            false,
            clip,
        );
    }

    /// The texture of a piece, and what the shader does with it.
    fn source(&mut self, piece: &Piece) -> Option<(wgpu::TextureView, f32)> {
        let nearest = piece.nearest as u32 as f32;
        let view = match &piece.of {
            Source::White => self.gpu.white.clone(),
            Source::Scene => {
                let scene = self.frame.scene.clone()?;
                return Some((scene, if self.flat { 3.0 } else { 2.0 }));
            }
            Source::File(file) => {
                let picture = self
                    .files
                    .get(self.gpu, &mut self.encoder, self.root, file, self.warnings);
                picture?.create_view(&Default::default())
            }
            Source::Node(node) => self.node_picture(node)?,
            Source::Soft(sheet, blur) => self.soft(sheet, *blur),
            Source::Mix(both, part) => self.mix(both, *part),
        };
        Some((view, nearest))
    }

    /// A sheet as a texture of its own, `scale` pixels to one of the game's.
    fn flatten(&mut self, sheet: &Sheet, size: Vec2, scale: f32) -> Texture {
        let most = self.gpu.most as f32;
        let pixels = (size * scale).ceil().clamp(Vec2::ONE, Vec2::splat(most));
        let target = self.gpu.target([pixels.x as u32, pixels.y as u32]);
        let unit = (pixels / size.max(Vec2::splat(1e-3))).min_element();
        self.sheet(sheet, &target, Vec2::ZERO, unit, wgpu::Color::TRANSPARENT, None);
        target
    }

    fn soft(&mut self, sheet: &Sheet, blur: f32) -> wgpu::TextureView {
        let wide = blur * SOFT * self.unit;
        let less = (WIDE / wide).min(1.0);
        let mut picture = self.flatten(sheet, sheet.size, self.unit * less);
        let wide = wide * less;
        if wide < 0.05 {
            return picture.view;
        }
        let size = picture.size();
        for step in [
            Vec2::new(1.0 / size[0] as f32, 0.0),
            Vec2::new(0.0, 1.0 / size[1] as f32),
        ] {
            let target = self.gpu.target(size);
            let mut corners = Vec::new();
            let how = glam::Mat4::from_cols(
                step.extend(wide).extend(0.0),
                glam::Vec4::ZERO,
                glam::Vec4::ZERO,
                glam::Vec4::ZERO,
            );
            let count = push(&mut corners, whole(), 4.0, how.transpose());
            let clear = wgpu::Color::TRANSPARENT;
            self.gpu.pass(
                &mut self.encoder,
                (&target, None),
                clear,
                &corners,
                &[(picture.view, count)],
                false,
                None,
            );
            picture = target;
        }
        picture.view
    }

    fn mix(&mut self, both: &[Sheet; 2], part: f32) -> wgpu::TextureView {
        let size = both[0].size.max(both[1].size);
        let mut corners = Vec::new();
        let mut runs = Vec::new();
        for (sheet, share) in both.iter().zip([1.0 - part, part]) {
            let picture = self.flatten(sheet, size, self.unit);
            let count = push(&mut corners, whole(), 0.0, glam::Mat4::IDENTITY * share);
            runs.push((picture.view, count));
        }
        let of = (size * self.unit)
            .ceil()
            .clamp(Vec2::ONE, Vec2::splat(self.gpu.most as f32));
        let target = self.gpu.target([of.x as u32, of.y as u32]);
        let clear = wgpu::Color::TRANSPARENT;
        self.gpu
            .pass(&mut self.encoder, (&target, None), clear, &corners, &runs, true, None);
        target.view
    }

    /// A text or another part of a screen, drawn by egui.
    fn node_picture(&mut self, node: &Node) -> Option<wgpu::TextureView> {
        let (_, shapes, size) = self.gpu.nodes.iter().find(|(n, ..)| n == node)?.clone();
        let ppp = self.frame.ctx.pixels_per_point();
        let pixels = (size * self.unit)
            .ceil()
            .clamp(Vec2::ONE, Vec2::splat(self.gpu.most as f32));
        let pixels = [pixels.x as u32, pixels.y as u32];
        let jobs = self.frame.ctx.tessellate(shapes, ppp);
        Some(self.gpu.shapes(&jobs, pixels, ppp))
    }
}

/// The corners of a whole target, and of a whole picture.
fn whole() -> impl ExactSizeIterator<Item = (Vec2, Vec2)> {
    [Vec2::ZERO, Vec2::X, Vec2::ONE, Vec2::Y]
        .into_iter()
        .map(|uv| (Vec2::new(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0), uv))
}

/// Numbers to a corner in the shader.
const CORNER: usize = 21;

/// Adds a shape as triangles, and gives how many corners they have.
fn push(out: &mut Vec<f32>, corners: impl ExactSizeIterator<Item = (Vec2, Vec2)>, does: f32, color: glam::Mat4) -> u32 {
    let corners: Vec<_> = corners.collect();
    let rows = color.transpose().to_cols_array();
    let mut count = 0;
    for i in 1..corners.len().saturating_sub(1) {
        for (at, uv) in [corners[0], corners[i], corners[i + 1]] {
            out.extend([at.x, at.y, uv.x, uv.y, does]);
            out.extend(rows);
            count += 1;
        }
    }
    count
}

/// The picture files of the project that show, or may soon.
#[derive(Default)]
struct Files {
    known: HashMap<String, File>,
    frame: u64,
}

struct File {
    state: State,
    used: u64,
}

enum State {
    /// It is being read.
    Coming(Receiver<Result<Read, String>>),
    There(wgpu::Texture, Solid),
    Gone,
}

/// A file as it was read.
struct Read {
    image: image::RgbaImage,
    solid: Solid,
}

/// Where a picture can be pointed at, as a small grid of its opacity.
struct Solid {
    size: [u32; 2],
    alpha: Vec<u8>,
}

impl Solid {
    /// The most cells across and down.
    const CELLS: u32 = 192;
    /// What is fainter than this is not there.
    const FAINT: u8 = 40;

    fn of(image: &image::RgbaImage) -> Solid {
        let size = [image.width(), image.height()].map(|n| n.clamp(1, Self::CELLS));
        let mut alpha = vec![0; (size[0] * size[1]) as usize];
        for (x, y, pixel) in image.enumerate_pixels() {
            let cell = |at: u32, of: u32, cells: u32| (at as u64 * cells as u64 / of as u64) as u32;
            let (x, y) = (cell(x, image.width(), size[0]), cell(y, image.height(), size[1]));
            let most = &mut alpha[(y * size[0] + x) as usize];
            *most = pixel.0[3].max(*most);
        }
        Solid { size, alpha }
    }

    fn at(&self, on: Vec2) -> bool {
        let [w, h] = self.size;
        let cell = |v: f32, n: u32| ((v * n as f32).max(0.0) as u32).min(n - 1);
        self.alpha[(cell(on.y, h) * w + cell(on.x, w)) as usize] >= Self::FAINT
    }
}

fn open(root: &Path, file: &str) -> Result<Read, String> {
    let bytes = std::fs::read(root.join(file)).map_err(|e| e.to_string())?;
    let mut image = image::load_from_memory(&bytes).map_err(|e| e.to_string())?.into_rgba8();
    for pixel in image.pixels_mut() {
        let [r, g, b, a] = pixel.0;
        let times = |c: u8| ((c as u32 * a as u32 + 127) / 255) as u8;
        pixel.0 = [times(r), times(g), times(b), a];
    }
    let solid = Solid::of(&image);
    Ok(Read { image, solid })
}

impl Files {
    fn ahead(&mut self, root: &Path, files: &[String]) {
        let mut wanted = Vec::new();
        for file in files
            .iter()
            .filter(|f| !self.known.contains_key(*f))
            .collect::<Vec<_>>()
        {
            let (sender, receiver) = channel();
            let state = State::Coming(receiver);
            let used = self.frame;
            if self.known.insert(file.clone(), File { state, used }).is_none() {
                wanted.push((root.to_owned(), file.clone(), sender));
            }
        }
        if !wanted.is_empty() {
            let reads = move || {
                for (root, file, sender) in wanted {
                    let _ = sender.send(open(&root, &file));
                }
            };
            // Without a thread they are read when they show.
            let _ = std::thread::Builder::new().name("game pictures".into()).spawn(reads);
        }
    }

    /// A file's picture; None, told once, if it can not be read.
    fn get(
        &mut self,
        gpu: &Gpu,
        encoder: &mut wgpu::CommandEncoder,
        root: &Path,
        file: &str,
        warnings: &mut Vec<String>,
    ) -> Option<wgpu::Texture> {
        let read = match self.known.get_mut(file) {
            Some(known) => {
                known.used = self.frame;
                match &known.state {
                    State::There(texture, _) => return Some(texture.clone()),
                    State::Gone => return None,
                    State::Coming(coming) => coming.recv().unwrap_or_else(|_| open(root, file)),
                }
            }
            None => open(root, file),
        };
        let state = match read {
            Ok(read) => State::There(gpu.upload(encoder, read.image), read.solid),
            Err(e) => {
                warnings.push(format!("The picture {file} could not be read: {e}"));
                State::Gone
            }
        };
        let texture = match &state {
            State::There(texture, _) => Some(texture.clone()),
            _ => None,
        };
        let used = self.frame;
        self.known.insert(file.to_owned(), File { state, used });
        texture
    }

    /// Whether a file's picture has something at a place on it, 0 to 1.
    fn solid(&self, file: &str, on: Vec2) -> bool {
        match self.known.get(file).map(|f| &f.state) {
            Some(State::There(_, solid)) => solid.at(on),
            _ => false,
        }
    }

    /// Drops those used longest ago while they take more than their room.
    fn tidy(&mut self) {
        let bytes = |f: &File| match &f.state {
            State::There(t, _) => t.width() as u64 * t.height() as u64 * 16 / 3,
            _ => 0,
        };
        let mut all: u64 = self.known.values().map(bytes).sum();
        while all > ROOM {
            let frame = self.frame;
            let idle = self.known.iter().filter(|(_, f)| f.used < frame && bytes(f) > 0);
            let Some(oldest) = idle.min_by_key(|(_, f)| f.used).map(|(name, _)| name.clone()) else {
                return;
            };
            all -= self.known.remove(&oldest).map_or(0, |f| bytes(&f));
        }
    }
}

struct Gpu {
    state: egui_wgpu::RenderState,
    layout: wgpu::BindGroupLayout,
    sampler: wgpu::Sampler,
    over: wgpu::RenderPipeline,
    /// With smooth slanted edges.
    over_smooth: wgpu::RenderPipeline,
    add: wgpu::RenderPipeline,
    white: wgpu::TextureView,
    most: u32,
    /// Textures of this frame, and those the next may take.
    used: Vec<Texture>,
    free: Vec<Texture>,
    smooth: Option<Texture>,
    /// The parts of screens in this frame: their shapes and their size.
    nodes: Vec<(Node, Vec<ClippedShape>, Vec2)>,
}

/// How many samples smooth edges take.
const SAMPLES: u32 = 4;

impl Gpu {
    fn new(state: &egui_wgpu::RenderState) -> Gpu {
        let device = &state.device;
        let shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("pictures"),
            source: wgpu::ShaderSource::Wgsl(include_str!("pictures.wgsl").into()),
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
        let layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("pictures"),
            entries: &[
                entry(0, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
                entry(1, texture),
            ],
        });
        let pipeline_layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: Some("pictures"),
            bind_group_layouts: &[Some(&layout)],
            immediate_size: 0,
        });
        let attributes = wgpu::vertex_attr_array![0 => Float32x2, 1 => Float32x2, 2 => Float32,
            3 => Float32x4, 4 => Float32x4, 5 => Float32x4, 6 => Float32x4];
        let pipeline = |dst_factor, samples| {
            let part = wgpu::BlendComponent {
                src_factor: wgpu::BlendFactor::One,
                dst_factor,
                operation: wgpu::BlendOperation::Add,
            };
            device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
                label: Some("pictures"),
                layout: Some(&pipeline_layout),
                vertex: wgpu::VertexState {
                    module: &shader,
                    entry_point: Some("vs"),
                    buffers: &[Some(wgpu::VertexBufferLayout {
                        array_stride: CORNER as u64 * 4,
                        step_mode: wgpu::VertexStepMode::Vertex,
                        attributes: &attributes,
                    })],
                    compilation_options: Default::default(),
                },
                fragment: Some(wgpu::FragmentState {
                    module: &shader,
                    entry_point: Some("fs"),
                    targets: &[Some(wgpu::ColorTargetState {
                        format: FORMAT,
                        blend: Some(wgpu::BlendState {
                            color: part,
                            alpha: part,
                        }),
                        write_mask: wgpu::ColorWrites::ALL,
                    })],
                    compilation_options: Default::default(),
                }),
                primitive: wgpu::PrimitiveState::default(),
                depth_stencil: None,
                multisample: wgpu::MultisampleState {
                    count: samples,
                    ..Default::default()
                },
                multiview_mask: None,
                cache: None,
            })
        };
        let white = device.create_texture_with_data(
            &state.queue,
            &describe([1, 1], 1, 1, wgpu::TextureUsages::TEXTURE_BINDING),
            wgpu::util::TextureDataOrder::LayerMajor,
            &[255; 4],
        );
        Gpu {
            over: pipeline(wgpu::BlendFactor::OneMinusSrcAlpha, 1),
            over_smooth: pipeline(wgpu::BlendFactor::OneMinusSrcAlpha, SAMPLES),
            add: pipeline(wgpu::BlendFactor::One, 1),
            layout,
            sampler: device.create_sampler(&wgpu::SamplerDescriptor {
                label: Some("pictures"),
                mag_filter: wgpu::FilterMode::Linear,
                min_filter: wgpu::FilterMode::Linear,
                mipmap_filter: wgpu::MipmapFilterMode::Linear,
                ..Default::default()
            }),
            white: white.create_view(&Default::default()),
            most: device.limits().max_texture_dimension_2d,
            state: state.clone(),
            used: Vec::new(),
            free: Vec::new(),
            smooth: None,
            nodes: Vec::new(),
        }
    }

    fn again(&mut self) {
        self.nodes.clear();
        self.free = std::mem::take(&mut self.used);
    }

    /// A texture to draw into, for this frame.
    fn target(&mut self, size: [u32; 2]) -> Texture {
        let known = self.free.iter().position(|t| t.size() == size);
        let texture = known.map(|at| self.free.swap_remove(at)).unwrap_or_else(|| {
            let usage = wgpu::TextureUsages::RENDER_ATTACHMENT
                | wgpu::TextureUsages::TEXTURE_BINDING
                | wgpu::TextureUsages::COPY_SRC;
            self.make(&describe(size, 1, 1, usage))
        });
        self.used.push(texture.clone());
        texture
    }

    fn make(&self, of: &wgpu::TextureDescriptor) -> Texture {
        let texture = self.state.device.create_texture(of);
        let view = texture.create_view(&Default::default());
        Texture { texture, view }
    }

    /// What smooth edges are drawn into first.
    fn smooth(&mut self, size: [u32; 2]) -> wgpu::TextureView {
        if self.smooth.as_ref().is_none_or(|t| t.size() != size) {
            let made = self.make(&describe(size, 1, SAMPLES, wgpu::TextureUsages::RENDER_ATTACHMENT));
            self.smooth = Some(made);
        }
        self.smooth.as_ref().expect("made above").view.clone()
    }

    #[allow(clippy::too_many_arguments)]
    fn pass(
        &self,
        encoder: &mut wgpu::CommandEncoder,
        (target, smooth): (&Texture, Option<&wgpu::TextureView>),
        clear: wgpu::Color,
        corners: &[f32],
        runs: &[(wgpu::TextureView, u32)],
        add: bool,
        clip: Option<[glam::UVec2; 2]>,
    ) {
        let device = &self.state.device;
        let bytes: Vec<u8> = corners.iter().flat_map(|v| v.to_le_bytes()).collect();
        let buffer = (!bytes.is_empty()).then(|| {
            device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: Some("pictures"),
                contents: &bytes,
                usage: wgpu::BufferUsages::VERTEX,
            })
        });
        let mut pass = encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
            label: Some("pictures"),
            color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                view: smooth.unwrap_or(&target.view),
                resolve_target: smooth.map(|_| &target.view),
                depth_slice: None,
                ops: wgpu::Operations {
                    load: wgpu::LoadOp::Clear(clear),
                    store: wgpu::StoreOp::Store,
                },
            })],
            ..Default::default()
        });
        let Some(buffer) = &buffer else { return };
        pass.set_pipeline(match (add, smooth) {
            (true, _) => &self.add,
            (false, Some(_)) => &self.over_smooth,
            (false, None) => &self.over,
        });
        if let Some([from, size]) = clip {
            let all = target.size();
            let from = from.min(glam::UVec2::new(all[0] - 1, all[1] - 1));
            let size = size.min(glam::UVec2::from(all) - from);
            pass.set_scissor_rect(from.x, from.y, size.x.max(1), size.y.max(1));
        }
        pass.set_vertex_buffer(0, buffer.slice(..));
        let mut at = 0;
        for (view, count) in runs {
            let group = device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: Some("pictures"),
                layout: &self.layout,
                entries: &[
                    wgpu::BindGroupEntry {
                        binding: 0,
                        resource: wgpu::BindingResource::Sampler(&self.sampler),
                    },
                    wgpu::BindGroupEntry {
                        binding: 1,
                        resource: wgpu::BindingResource::TextureView(view),
                    },
                ],
            });
            pass.set_bind_group(0, &group, &[]);
            pass.draw(at..at + count, 0..1);
            at += count;
        }
    }

    /// Shapes of egui as a texture. It goes to the graphics card at once,
    /// by itself: egui has one buffer for the shapes of a submission.
    fn shapes(&self, jobs: &[egui::ClippedPrimitive], size: [u32; 2], ppp: f32) -> wgpu::TextureView {
        let (device, queue) = (&self.state.device, &self.state.queue);
        let format = self.state.target_format;
        let plain = [format.remove_srgb_suffix()];
        let usage = wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING;
        let texture = device.create_texture(&wgpu::TextureDescriptor {
            format,
            view_formats: &plain,
            ..describe(size, 1, 1, usage)
        });
        let screen = egui_wgpu::ScreenDescriptor {
            size_in_pixels: size,
            pixels_per_point: ppp,
        };
        let mut encoder = device.create_command_encoder(&Default::default());
        let mut renderer = self.state.renderer.write();
        let mut buffers = renderer.update_buffers(device, queue, &mut encoder, jobs, &screen);
        let target = texture.create_view(&Default::default());
        let mut pass = encoder
            .begin_render_pass(&wgpu::RenderPassDescriptor {
                label: Some("pictures"),
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &target,
                    resolve_target: None,
                    depth_slice: None,
                    ops: wgpu::Operations {
                        load: wgpu::LoadOp::Clear(wgpu::Color::TRANSPARENT),
                        store: wgpu::StoreOp::Store,
                    },
                })],
                ..Default::default()
            })
            .forget_lifetime();
        renderer.render(&mut pass, jobs, &screen);
        drop(pass);
        buffers.push(encoder.finish());
        queue.submit(buffers);
        texture.create_view(&wgpu::TextureViewDescriptor {
            format: Some(plain[0]),
            ..Default::default()
        })
    }

    /// A picture with smaller copies of it, so that it stays clean where it
    /// shows small.
    fn upload(&self, encoder: &mut wgpu::CommandEncoder, mut image: image::RgbaImage) -> wgpu::Texture {
        let longest = image.width().max(image.height());
        if longest > self.most {
            let side = |s: u32| ((s as u64 * self.most as u64 / longest as u64) as u32).max(1);
            let (w, h) = (side(image.width()), side(image.height()));
            image = image::imageops::resize(&image, w, h, image::imageops::FilterType::Triangle);
        }
        let size = [image.width().max(1), image.height().max(1)];
        let levels = size[0].max(size[1]).ilog2() + 1;
        let usage = wgpu::TextureUsages::TEXTURE_BINDING
            | wgpu::TextureUsages::RENDER_ATTACHMENT
            | wgpu::TextureUsages::COPY_DST;
        let texture = self.state.device.create_texture(&describe(size, levels, 1, usage));
        self.state.queue.write_texture(
            texture.as_image_copy(),
            &image,
            wgpu::TexelCopyBufferLayout {
                offset: 0,
                bytes_per_row: Some(size[0] * 4),
                rows_per_image: None,
            },
            wgpu::Extent3d {
                width: size[0],
                height: size[1],
                depth_or_array_layers: 1,
            },
        );
        let level = |n: u32| {
            texture.create_view(&wgpu::TextureViewDescriptor {
                base_mip_level: n,
                mip_level_count: Some(1),
                ..Default::default()
            })
        };
        for n in 1..levels {
            let target = Texture {
                texture: texture.clone(),
                view: level(n),
            };
            let mut corners = Vec::new();
            let count = push(&mut corners, whole(), 0.0, glam::Mat4::IDENTITY);
            let clear = wgpu::Color::TRANSPARENT;
            self.pass(
                encoder,
                (&target, None),
                clear,
                &corners,
                &[(level(n - 1), count)],
                false,
                None,
            );
        }
        texture
    }
}

fn describe(size: [u32; 2], levels: u32, samples: u32, usage: wgpu::TextureUsages) -> wgpu::TextureDescriptor<'static> {
    wgpu::TextureDescriptor {
        label: Some("pictures"),
        size: wgpu::Extent3d {
            width: size[0],
            height: size[1],
            depth_or_array_layers: 1,
        },
        mip_level_count: levels,
        sample_count: samples,
        dimension: wgpu::TextureDimension::D2,
        format: FORMAT,
        usage,
        view_formats: &[],
    }
}

/// The bytes of a texture, once the graphics card is done with it.
fn read(state: &egui_wgpu::RenderState, texture: &wgpu::Texture, [width, height]: [u32; 2]) -> Vec<u8> {
    let row = (width * 4).next_multiple_of(wgpu::COPY_BYTES_PER_ROW_ALIGNMENT);
    let buffer = state.device.create_buffer(&wgpu::BufferDescriptor {
        label: Some("pictures"),
        size: row as u64 * height as u64,
        usage: wgpu::BufferUsages::COPY_DST | wgpu::BufferUsages::MAP_READ,
        mapped_at_creation: false,
    });
    let mut encoder = state.device.create_command_encoder(&Default::default());
    encoder.copy_texture_to_buffer(
        texture.as_image_copy(),
        wgpu::TexelCopyBufferInfo {
            buffer: &buffer,
            layout: wgpu::TexelCopyBufferLayout {
                offset: 0,
                bytes_per_row: Some(row),
                rows_per_image: None,
            },
        },
        wgpu::Extent3d {
            width,
            height,
            depth_or_array_layers: 1,
        },
    );
    state.queue.submit([encoder.finish()]);
    buffer.slice(..).map_async(wgpu::MapMode::Read, |_| ());
    let _ = state.device.poll(wgpu::PollType::wait_indefinitely());
    let Ok(bytes) = buffer.slice(..).get_mapped_range() else {
        return vec![0; (width * height * 4) as usize];
    };
    bytes
        .chunks(row as usize)
        .flat_map(|r| &r[..width as usize * 4])
        .copied()
        .collect()
}

/// Pixels as bytes, as a texture for [`Frame::scene`].
pub fn uploaded(state: &egui_wgpu::RenderState, bytes: &[u8], size: [u32; 2]) -> wgpu::TextureView {
    let texture = state.device.create_texture_with_data(
        &state.queue,
        &describe(size, 1, 1, wgpu::TextureUsages::TEXTURE_BINDING),
        wgpu::util::TextureDataOrder::LayerMajor,
        bytes,
    );
    texture.create_view(&Default::default())
}

/// Pixels to one of the game's own screen.
pub fn unit(size: [u32; 2], pictures: &Pictures) -> f32 {
    view(size, pictures.size, pictures.flat).2
}

/// Where a game shows on whole pixels: its place in points, and its size in
/// pixels.
pub fn whole_pixels(ctx: &egui::Context, rect: Rect) -> (Rect, [u32; 2]) {
    let ppp = ctx.pixels_per_point();
    let min = (rect.min.to_vec2() * ppp).round();
    let size = (rect.size() * ppp).round().max(egui::Vec2::splat(1.0));
    (
        Rect::from_min_size((min / ppp).to_pos2(), size / ppp),
        [size.x as u32, size.y as u32],
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_closed_scene_keeps_the_games_own_shape() {
        let own = [1920.0, 1080.0];
        assert_eq!(view([960, 540], own, true), (Vec2::ZERO, Vec2::new(960.0, 540.0), 0.5));
        let (from, size, unit) = view([2560, 1080], own, true);
        assert_eq!(
            (from, size, unit),
            (Vec2::new(320.0, 0.0), Vec2::new(1920.0, 1080.0), 1.0)
        );
        // With the 3D scene there is more to see at the sides.
        assert_eq!(
            view([2560, 1080], own, false),
            (Vec2::ZERO, Vec2::new(2560.0, 1080.0), 1.0)
        );
    }
}
