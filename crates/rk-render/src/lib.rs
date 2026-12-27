// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! wgpu renderer for assembled characters. Scene data stays in the stored
//! conventions: left-handed, Y up, clockwise front faces.

pub mod aicomi;
mod aicomi_gen;
pub mod aicomi_shadow;
pub mod beautify;
pub mod drape;
pub mod effects;
pub mod ghost;
pub mod highlight;
pub mod lamp_shadow;
pub mod map;
pub mod material;
pub mod mirror;
pub mod modshader;
mod pass;
mod pipelines;
pub mod shadow;
pub mod sky;
mod timer;
mod upload;
pub mod xukmi;
mod xukmi_defaults;

use anyhow::{anyhow, Result};
use bytemuck::{Pod, Zeroable};
pub use effects::StudioEffects;
use glam::{Mat4, Vec3};
use material::{MaterialDesc, MaterialUniform};
use pipelines::Pipelines;
use rk_chara::build::Finish;
use rk_chara::{Blend, DrawMesh, Image, ShadowCasting, Skinning, Stencil};
use shadow::{ShadowSettings, CASCADES};
use std::borrow::Cow;
use std::collections::HashMap;
use std::sync::Arc;
pub use timer::FrameTime;
use timer::Mark;
use upload::Uploader;
use wgpu::util::DeviceExt;

/// The surface shader: the game shader ports with the KKShadersPlus ports
/// appended.
/// AiComi's skin ramp jm_lamp_05 (ILLGAMES, `chara/mt_ramp_000_00.unity3d`):
/// green then blue of each of its 1024 texels. Shipped with the owner's
/// leave.
const AICOMI_LAMP: &[u8; 2048] = include_bytes!("aicomi_lamp_05.gb");

const TOON_WGSL: &str = concat!(
    include_str!("toon.wgsl"),
    include_str!("xukmi.wgsl"),
    include_str!("modshader.wgsl"),
    include_str!("wet.wgsl")
);

/// The module of a pass that runs an AiComi program: on AiComi's own material
/// (`ac`), or lighting a Koikatsu one (`arp`). `None` for the shared module.
fn module_source((ac, arp): (u32, u32)) -> Option<String> {
    let engine = include_str!("aicomi.wgsl");
    if arp != 0 {
        return Some(format!("{TOON_WGSL}{engine}{}", aicomi::kk_source(arp)?));
    }
    let own = include_str!("aicomi_own.wgsl");
    Some(format!("{TOON_WGSL}{engine}{own}{}", aicomi::source(ac)?))
}

/// The game renders in linear colour space: shaders write linear values,
/// blending happens on them, and the target stores them as sRGB.
const COLOR_FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::Rgba8UnormSrgb;

/// Submesh and material index pairs a renderer draws: one per submesh, and
/// each extra material on the last submesh. `absent` tells which material
/// slots are null references; those are left out.
///
/// The game does draw such a slot: MaterialEditor reads `renderer.materials`
/// (`MaterialAPI.GetMaterials`), which makes Unity fill it with a material
/// of the Standard shader at queue 2000. That is before every character
/// shader, so the slot's own submesh drawn again by a real material covers
/// it. We have no Standard shader and draw nothing instead.
fn submesh_materials(submeshes: usize, materials: usize, absent: impl Fn(usize) -> bool) -> Vec<(usize, usize)> {
    if submeshes == 0 {
        return Vec::new();
    }
    (0..submeshes.max(materials))
        .filter(|&i| !absent(i))
        .map(|i| (i.min(submeshes - 1), i))
        .collect()
}

/// sRGB to linear for one channel, 0 to 1.
fn srgb_to_linear(x: f64) -> f64 {
    if x <= 0.04045 {
        x / 12.92
    } else {
        ((x + 0.055) / 1.055).powf(2.4)
    }
}
const DEPTH_FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::Depth24PlusStencil8;
const SAMPLES: u32 = 4;
/// Unity 5.6 keeps shadow maps in 16 bits.
const SHADOW_MAP_FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::Depth16Unorm;
/// The camera's depth texture, which the shadow mask is built from.
const DEPTH_TEXTURE_FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::Depth32Float;
const MASK_FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::R8Unorm;
/// Where characters with colours of their own show, in alpha.
const OWN_FORMAT: wgpu::TextureFormat = wgpu::TextureFormat::Rgba8Unorm;

#[derive(Debug, Clone, Copy)]
pub struct Camera {
    pub eye: Vec3,
    pub target: Vec3,
    pub fov_y_deg: f32,
    /// Which way is up in the picture; the world's up for a view of the
    /// scene.
    pub up: Vec3,
}

impl Camera {
    /// Frames a bounding box from the front (the character faces +Z).
    /// `yaw_deg` orbits around the vertical axis.
    pub fn frame(min: Vec3, max: Vec3, aspect: f32, yaw_deg: f32) -> Self {
        let fov_y_deg = 23.0f32;
        let center = (min + max) * 0.5;
        let half = (max - min) * 0.5;
        let tan = (fov_y_deg.to_radians() * 0.5).tan();
        let dist_h = half.y / tan;
        let dist_w = half.x.max(half.z) / (tan * aspect);
        let dist = dist_h.max(dist_w) * 1.08 + half.z;
        let yaw = yaw_deg.to_radians();
        let dir = Vec3::new(yaw.sin(), 0.0, yaw.cos());
        Self {
            eye: center + dir * dist,
            target: center,
            fov_y_deg,
            up: glam::Vec3::Y,
        }
    }

    /// Unit vector the camera looks along.
    fn forward(&self) -> Vec3 {
        (self.target - self.eye).try_normalize().unwrap_or(Vec3::Z)
    }

    /// Near and far clip distances.
    fn clip_planes(&self) -> (f32, f32) {
        let dist = (self.eye - self.target).length();
        ((dist * 0.05).max(0.01), dist * 4.0 + 10.0)
    }

    #[cfg(test)]
    fn view_proj(&self, aspect: f32) -> Mat4 {
        let (near, far) = self.clip_planes();
        self.view_proj_within(aspect, near, far)
    }

    fn view_proj_within(&self, aspect: f32, near: f32, far: f32) -> Mat4 {
        let proj = Mat4::perspective_lh(self.fov_y_deg.to_radians(), aspect, near, far);
        proj * Mat4::look_at_lh(self.eye, self.target, self.up)
    }
}

#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct Vertex {
    pos: [f32; 3],
    normal: [f32; 3],
    uv0: [f32; 2],
    uv1: [f32; 2],
    uv2: [f32; 2],
    uv3: [f32; 2],
    color: [f32; 4],
    tangent: [f32; 4],
}

#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct Globals {
    view_proj: [f32; 16],
    light_dir: [f32; 4],
    eye: [f32; 4],
    ambient_shadow: [f32; 4],
    line_color: [f32; 4],
    params: [f32; 4],
    shadow: [f32; 4],
    ambient_light: [f32; 4],
    /// `unity_SHAr` to `unity_SHC`.
    sh: [[f32; 4]; 7],
    reflection: [f32; 4],
    /// `_ScreenParams`: xy the picture's width and height in pixels.
    screen: [f32; 4],
    /// `_LightColor0`: the light's linear colour times its intensity.
    light_color: [f32; 4],
    /// Up to `MAX_LAMPS` lamps, three rows each (see toon.wgsl).
    lamps: [[f32; 4]; 24],
    /// x: how many lamps.
    lamp_info: [f32; 4],
    /// Renkatsu's own fog for what is drawn after GlobalFog: its linear
    /// colour, and its numbers, w 0 for none (toon.wgsl `fog_kept`).
    fog_color: [f32; 4],
    fog_own: [f32; 4],
    /// `unity_MatrixV`: the world in the camera's space, which looks down -z.
    view: [f32; 16],
    /// `sh` for AiComi's shaders.
    aicomi_sh: [[f32; 4]; 7],
}

/// Unity's view matrix of a camera in its left-handed world.
fn unity_view(camera: &Camera) -> Mat4 {
    let forward = (camera.target - camera.eye).normalize_or(Vec3::Z);
    let right = camera.up.cross(forward).normalize_or(Vec3::X);
    let up = forward.cross(right);
    Mat4::from_cols(
        glam::Vec4::new(right.x, up.x, -forward.x, 0.0),
        glam::Vec4::new(right.y, up.y, -forward.y, 0.0),
        glam::Vec4::new(right.z, up.z, -forward.z, 0.0),
        glam::Vec4::new(
            -right.dot(camera.eye),
            -up.dot(camera.eye),
            forward.dot(camera.eye),
            1.0,
        ),
    )
}

/// The most lamps one mesh takes.
pub const MAX_LAMPS: usize = 8;
// The uniform's rows, written out: rustc trips over the product there.
const _: () = assert!(3 * MAX_LAMPS == 24);

/// How a point or spot lamp fades with distance and towards its cone's edge.
#[derive(Debug, Clone, Copy, PartialEq, Default)]
pub enum Falloff {
    /// Unity's own pipeline: a curve fitted to the range.
    #[default]
    Range,
    /// The Universal pipeline, AiComi's: one over the square of the
    /// distance, faded out at the range; a spot is full up to `inner`, its
    /// inner cone in degrees.
    Square {
        inner: f32,
        /// Of its shadows on AiComi's materials: nearer than this to the
        /// lamp nothing casts, and the light's own depth and normal bias in
        /// texels when it does not take the pipeline's.
        near: f32,
        bias: Option<[f32; 2]>,
    },
}

/// A light that lights characters on top of their own light: a lamp,
/// Renkatsu's own, as the game's character shaders take one light.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Lamp {
    /// Where it is; none for a directional lamp.
    pub at: Option<[f32; 3]>,
    /// For a directional lamp, the unit vector towards it; for a spot,
    /// the way it shines.
    pub dir: [f32; 3],
    /// Its colour as picked, 0 to 1 per channel.
    pub color: [f32; 3],
    pub intensity: f32,
    /// How far it reaches, in metres.
    pub range: f32,
    /// A spot's full cone in degrees; none for a point or directional lamp.
    pub spot_angle: Option<f32>,
    pub falloff: Falloff,
    /// Its place among the lamps that cast shadows; none when it casts
    /// none. Those past `lamp_shadow::SLOTS` cast on AiComi's materials
    /// alone.
    pub shadow: Option<u8>,
}

/// The lamps' rows as the shaders take them, those of `mask` alone, with
/// `slots` places for shadows.
pub(crate) fn lamp_rows(lamps: &[Lamp], mask: u32, slots: usize) -> ([[f32; 4]; 24], [f32; 4]) {
    let mut rows = [[0.0; 4]; 24];
    let mut n = 0;
    for (i, l) in lamps.iter().enumerate().take(32) {
        if mask & (1 << i) == 0 || n == MAX_LAMPS {
            continue;
        }
        let [r, g, b, _] = material::linear([l.color[0], l.color[1], l.color[2], 1.0]);
        // A lamp that casts shadows says its slot in the place's last
        // number: for a point or spot 1 casts none, 3 the first slot, 5
        // the next; for a directional lamp 0 casts none, -1 the first
        // slot, -2 the next.
        let slot = l
            .shadow
            .filter(|s| usize::from(*s) < slots)
            .map_or(0.0, |s| f32::from(s) + 1.0);
        let place = match l.at {
            Some([x, y, z]) => [x, y, z, 1.0 + 2.0 * slot],
            None => [l.dir[0], l.dir[1], l.dir[2], -slot],
        };
        let cone = l.spot_angle.map_or(-1.0, |a| (a.to_radians() / 2.0).cos());
        rows[n * 3] = place;
        rows[n * 3 + 1] = [r * l.intensity, g * l.intensity, b * l.intensity, l.range];
        // The way's length says how the lamp fades: 1 over its range, else
        // 3 and the cosine of half the inner cone.
        let way = match l.falloff {
            Falloff::Range => Vec3::from(l.dir),
            Falloff::Square { inner, .. } => {
                Vec3::from(l.dir).normalize_or(Vec3::NEG_Y) * (3.0 + (inner.to_radians() / 2.0).cos())
            }
        };
        rows[n * 3 + 2] = way.extend(cone).to_array();
        n += 1;
    }
    (rows, [n as f32, 0.0, 0.0, 0.0])
}

/// One more light of the main light's kind.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct OtherLight {
    /// Unit vector from the scene towards the light.
    pub dir: [f32; 3],
    /// Its colour as picked, 0 to 1 per channel.
    pub color: [f32; 3],
    pub intensity: f32,
    /// How much of its characters' own shading shows, as `light_dim`.
    pub dim: f32,
}

/// The light a mesh takes.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum DrawLight {
    #[default]
    Main,
    /// One of `Environment::other_lights`.
    Other(usize),
    /// None: the scene's ambient light alone.
    Dark,
}

/// `_LightColor0` as Unity hands it to shaders: the light's colour,
/// linearised, times its intensity.
fn light_color_global(env: &Environment) -> [f32; 4] {
    let [r, g, b, _] = material::linear([env.light_color[0], env.light_color[1], env.light_color[2], 1.0]);
    // w: 1 for the meshes the light reaches.
    let i = env.light_intensity;
    [r * i, g * i, b * i, 1.0]
}

/// `_ambientshadowG` as the shaders read it: the scene's shadow colour with
/// one minus the shadow depth in alpha.
///
/// The game sets it with `Shader.SetGlobalColor`, and in Unity 5.6 a global
/// colour reaches the shaders as stored, without the sRGB decoding that a
/// material's Color property gets. Measured on captures: skin of (255, 236,
/// 230) under a hair shadow is (252, 231, 224) in the game, which main_skin
/// gives for the stored 0.502 and not for its linear value (250, 227, 220).
fn scene_shadow_global(env: &Environment) -> [f32; 4] {
    let [r, g, b] = env.shadow_color;
    [r, g, b, 1.0 - env.shadow_depth]
}

/// `_LineColorG` as the shaders read it, set the same way as the shadow
/// colour. The game keeps its colour at one half and stores one minus the
/// line depth in alpha.
fn line_color_global(env: &Environment) -> [f32; 4] {
    [0.5, 0.5, 0.5, 1.0 - env.line_depth]
}

/// What the shadow mask pass reads; `Shadow` in `shadow.wgsl`.
#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct ShadowUniform {
    inv_view_proj: [f32; 16],
    world_to_shadow: [[f32; 16]; CASCADES],
    splits_near: [f32; 4],
    splits_far: [f32; 4],
    eye: [f32; 4],
    forward: [f32; 4],
    params: [f32; 4],
}

/// A rendering pipeline: how all characters of a scene are lit, whichever
/// game they come from.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum Pipeline {
    /// KRP: Koikatsu's picture. AiComi's characters keep their own shaders.
    #[default]
    Krp,
    /// ARP: AiComi's lighting, on Koikatsu's characters too.
    Arp,
}

impl Pipeline {
    /// How its pictures are finished.
    pub fn finish(self) -> Finish {
        match self {
            Pipeline::Krp => Finish::Filter,
            Pipeline::Arp => Finish::ToneCurve,
        }
    }
}

/// Scene-wide shading settings. The defaults are the game's own.
#[derive(Debug, Clone)]
pub struct Environment {
    /// How every character of the scene is lit.
    pub pipeline: Pipeline,
    /// Light amount to brightness. `None` gives a hard light/shadow edge.
    pub ramp: Option<Arc<Image>>,
    /// Colour of shadows across the scene.
    pub shadow_color: [f32; 3],
    /// How dark shadows get, 0 to 1.
    pub shadow_depth: f32,
    /// How dark outlines and drawn lines get, 0 to 1.
    pub line_depth: f32,
    pub line_width: f32,
    pub light_intensity: f32,
    /// The light's colour as it is picked, 0 to 1 per channel; white
    /// leaves `light_intensity` alone.
    pub light_color: [f32; 3],
    pub ambient: f32,
    /// Unity's ambient light (`RenderSettings.ambientLight`), as stored.
    /// Only the lens of glasses reads the scene's ambient light.
    pub ambient_light: [f32; 3],
    /// Unity's ambient probe as its shaders read it (`unity_SHAr`, `SHAg`,
    /// `SHAb`, `SHBr`, `SHBg`, `SHBb`, `SHC`); `modshader::sh_constants`
    /// packs one. Shaders with Unity's own lighting read it.
    pub ambient_probe: [[f32; 4]; 7],
    /// What the scene's reflection probe shows in every direction, after
    /// its HDR decoding.
    pub reflection: [f32; 3],
    /// Unit vector pointing from the scene to the light. `None` puts the
    /// light at the camera's upper left.
    pub light_dir: Option<[f32; 3]>,
    /// Real-time shadows of the light. Switch `enabled` off for none.
    pub shadows: ShadowSettings,
    /// CharaStudio's screen effects. `None` draws the plain picture.
    pub effects: Option<StudioEffects>,
    /// Characters whose colours those effects finish as another game does.
    pub own_colors: Vec<effects::OwnColors>,
    /// Draw the camera's depth texture also when nothing of the picture
    /// reads it, for whoever asks `Renderer::camera_depth` afterwards.
    pub camera_depth: bool,
    /// Smooth the edges of cut-out surfaces (hair strands, lashes, lace)
    /// over the samples of each pixel instead of cutting whole pixels. Not
    /// the game's look, which cuts them hard.
    pub alpha_to_coverage: bool,
    /// An outline around some of the meshes, for an editor's selection.
    pub highlight: Option<highlight::Highlight>,
    /// More lights of the main light's kind, each lighting the meshes
    /// `draw_lights` gives it instead of the main light. They cast no
    /// shadows.
    pub other_lights: Vec<OtherLight>,
    /// The light each mesh takes, by its place in the draws; empty, or
    /// short, leaves the rest with the main light.
    pub draw_lights: Vec<DrawLight>,
    /// Lamps that light characters on top of their light.
    pub lamps: Vec<Lamp>,
    /// Lamps that light the map, with its sun.
    pub map_lamps: Vec<Lamp>,
    /// How much of the map's baked and ambient light and reflections is
    /// kept, 0 to 1: a room made darker for lamps to light.
    pub map_light_intensity: f32,
    /// How much of the main light's characters' own shading shows, lamps
    /// aside: the map's Light intensity where their light goes with the
    /// map, 1 otherwise. Characters no light reaches take the map's.
    pub light_dim: f32,
    /// The lamps each mesh takes, a bit each by their place in `lamps`,
    /// by its place in the draws; a mesh not listed takes them all.
    pub draw_lamps: Vec<u32>,
    /// The time in seconds that AiComi's materials that move by themselves
    /// are at (Unity's `_TimeParameters`).
    pub clock: f32,
}

impl Environment {
    /// The AiComi program that lights a material of another game.
    fn lights(&self, material: Option<&rk_chara::MaterialInst>, desc: &MaterialDesc) -> Option<u32> {
        (self.pipeline == Pipeline::Arp)
            .then(|| aicomi::lights(material, &desc.uniform))
            .flatten()
    }
}

impl Default for Environment {
    fn default() -> Self {
        Self {
            pipeline: Pipeline::default(),
            ramp: None,
            shadow_color: [0.5, 0.5, 0.5],
            shadow_depth: 0.26,
            line_depth: 1.0,
            line_width: 0.307,
            light_intensity: 1.0,
            light_color: [1.0; 3],
            // The game's shaders compute light * 0.6 + 0.4.
            ambient: 0.4,
            // Unity's default ambient colour for a new scene.
            ambient_light: [0.212, 0.227, 0.259],
            // CharaStudio's scene stores an ambient probe of zero, has no
            // skybox and no reflection cubemap, and the game sets none.
            ambient_probe: [[0.0; 4]; 7],
            reflection: [0.0; 3],
            light_dir: None,
            shadows: ShadowSettings::default(),
            effects: None,
            own_colors: Vec::new(),
            camera_depth: false,
            alpha_to_coverage: false,
            highlight: None,
            other_lights: Vec::new(),
            draw_lights: Vec::new(),
            lamps: Vec::new(),
            map_lamps: Vec::new(),
            map_light_intensity: 1.0,
            light_dim: 1.0,
            draw_lamps: Vec::new(),
            clock: 0.0,
        }
    }
}

pub struct Renderer {
    device: wgpu::Device,
    queue: wgpu::Queue,
    pipelines: Pipelines,
    mask_pipeline: wgpu::RenderPipeline,
    mask_layout: wgpu::BindGroupLayout,
    sampler_shadow: wgpu::Sampler,
    /// The lamps' shadow atlas, `lamp_shadow::ATLAS` texels.
    pub(crate) lamp_atlas: wgpu::TextureView,
    /// The lamps' shadow tiles' matrices in the world.
    lamp_buf: wgpu::Buffer,
    /// The key of what the map's sun shadow atlas holds, while it holds it.
    sun_drawn: std::cell::Cell<Option<u64>>,
    /// A depth texel in the atlas's place while the atlas is drawn.
    lamp_stand_in: wgpu::TextureView,
    globals_layout: wgpu::BindGroupLayout,
    material_layout: wgpu::BindGroupLayout,
    sampler_repeat: wgpu::Sampler,
    sampler_clamp: wgpu::Sampler,
    white: wgpu::TextureView,
    hard_ramp: wgpu::TextureView,
    aicomi_lamp: wgpu::TextureView,
    uploader: Uploader,
    /// By the image's address, and whether it is as the game stores it.
    textures: HashMap<(usize, bool), wgpu::TextureView>,
    /// The skinning compute pass of `skin.wgsl`.
    skin_pipeline: wgpu::ComputePipeline,
    skin_layout: wgpu::BindGroupLayout,
    /// GPU buffers of the meshes drawn last frame, kept so that a new frame
    /// only uploads the moved vertices.
    meshes: HashMap<(usize, u32), MeshBuffers>,
    /// Material bind groups of the last frame, by their textures.
    materials: HashMap<MaterialTextures, Vec<MaterialGroup>>,
    /// The frame's render targets, made again only when the size changes.
    targets: Option<Targets>,
    /// The light's shadow map and its side.
    shadow_map: Option<(u32, wgpu::TextureView)>,
    /// The same for the mirrors' reflected views, which have a size of
    /// their own, and their targets by that size.
    mirror_shadow_map: Option<(u32, wgpu::TextureView)>,
    /// The light's shadow map for AiComi's materials and its side.
    ac_shadow_map: Option<([u32; 2], wgpu::TextureView)>,
    mirror_targets: HashMap<u32, Targets>,
    /// Counts frames, to drop what a frame no longer used.
    frame: u64,
    /// The screen effects' pipelines and targets, once a frame used them.
    effects: Option<effects::Gpu>,
    /// The selection outline's pipeline, once a frame asked for one.
    highlight: Option<highlight::Pass>,
    /// What `own_colors` are marked in: the multisampled target, and what
    /// each entry resolves to.
    own_targets: Option<OwnTargets>,
    /// The frame whose selection the highlight's depth holds.
    highlight_frame: u64,
    /// The ghosts' pipelines and buffers, while an editor draws ghosts.
    ghosts: Option<ghost::Pass>,
    /// The map pass's pipelines, once a map was set.
    map: Option<map::Pipelines>,
    /// The map drawn with the characters, uploaded by `set_map`.
    map_scene: Option<map::MapGpu>,
    /// The cloth solver's passes, once a character's cloth came, and
    /// each character's cloth by the address of what it is.
    drape_passes: Option<drape::Pipelines>,
    drapes: HashMap<usize, Draped>,
    /// The clocks of a frame, while `time_frame` measures.
    timer: Option<timer::Timer>,
}

/// A character's cloth on the GPU.
struct Draped {
    /// Holds it so that its address, the key, is not reused.
    live: Arc<rk_chara::physics::drape::Live>,
    gpu: drape::Gpu,
}

struct MeshBuffers {
    /// Holds the mesh so that its address, the key, is not reused.
    _mesh: Arc<dyn std::any::Any + Send + Sync>,
    vb: wgpu::Buffer,
    ib: wgpu::Buffer,
    /// Positions, normals and tangents before skinning, three per vertex.
    base: wgpu::Buffer,
    /// The skinning matrices of the frame, after a header.
    pose: wgpu::Buffer,
    /// Bone indices and weights of each vertex.
    skin: wgpu::Buffer,
    skin_group: wgpu::BindGroup,
    /// What `pose` holds.
    posed: Vec<u8>,
    /// What `base` holds.
    shape: Shape,
    /// Whether `vb` holds the vertices as `pose` and `base` place them, with
    /// no cloth over them.
    skinned: bool,
    /// How far one turn of the texture reaches on each submesh.
    texture_reach: Vec<f32>,
    used: u64,
    /// The pass that puts its vertices on a character's cloth, and how
    /// many it puts: by the cloth's address and the binding.
    dress: Option<((usize, usize), wgpu::BindGroup, u32)>,
}

/// What a mesh's vertices are before skinning.
#[derive(Clone, PartialEq)]
enum Shape {
    /// The mesh's own.
    Own,
    /// Under blend shapes, by their weights.
    Blended(Vec<f32>),
    /// Placed by a cloth on the CPU, new each frame.
    Cloth,
}

impl Shape {
    fn of(d: &DrawMesh) -> Shape {
        match (&d.base_positions, &d.base_tangents) {
            (_, Some(_)) => Shape::Cloth,
            (Cow::Owned(_), None) => Shape::Blended(d.renderer.shape_weights.clone()),
            (Cow::Borrowed(_), None) => Shape::Own,
        }
    }
}

/// The header of a skinning pass's pose buffer, as `skin.wgsl` reads it.
#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct SkinHeader {
    mode: u32,
    count: u32,
    has_normals: u32,
    has_tangents: u32,
    node: [f32; 16],
    normal: [f32; 16],
    /// Advanced Skirt Physics' push-out (`PushDraw`): how many capsules,
    /// and whether there is a floor.
    push: [u32; 4],
    floor: [f32; 4],
    origin: [f32; 4],
    /// Each capsule's ends, with the radius in the fourth float.
    capsules: [[f32; 8]; rk_chara::scene::PUSH_CAPSULES],
}

/// One bone of a skinning pass's pose buffer.
#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct SkinBone {
    matrix: [f32; 16],
    valid: [u32; 4],
}

/// Bone indices and weights of a vertex, as `skin.wgsl` reads them.
#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct SkinVertex {
    bones: [u32; 4],
    weights: [f32; 4],
}

/// The skinning pass's pose buffer for a posed mesh.
fn skin_pose(d: &DrawMesh) -> Vec<u8> {
    let mesh = d.mesh;
    let (mode, node, normal, bones) = match &d.skinning {
        Skinning::Rigid { matrix, normal } => (1, *matrix, *normal, Vec::new()),
        Skinning::Bones { matrices, node } => (
            0,
            *node,
            Mat4::IDENTITY,
            matrices
                .iter()
                .enumerate()
                .map(|(i, m)| SkinBone {
                    matrix: m.unwrap_or(Mat4::ZERO).to_cols_array(),
                    valid: [
                        m.is_some() as u32,
                        d.push
                            .as_ref()
                            .is_some_and(|p| p.skirt_slots.get(i).copied().unwrap_or(false))
                            as u32,
                        0,
                        0,
                    ],
                })
                .collect(),
        ),
    };
    let mut capsules = [[0.0; 8]; rk_chara::scene::PUSH_CAPSULES];
    let mut push = [0u32; 4];
    let mut floor = [0.0; 4];
    if let Some(p) = &d.push {
        for (out, [a, b]) in capsules.iter_mut().zip(&p.capsules) {
            out[..4].copy_from_slice(&a.to_array());
            out[4..].copy_from_slice(&b.to_array());
        }
        push[0] = p.capsules.len().min(rk_chara::scene::PUSH_CAPSULES) as u32;
        if let Some(f) = p.floor {
            push[1] = 1;
            floor = f.to_array();
        }
    }
    let header = SkinHeader {
        mode,
        count: d.base_positions.len() as u32,
        has_normals: (mesh.normals.len() == mesh.positions.len()) as u32,
        has_tangents: (mesh.tangents.len() == mesh.positions.len()) as u32,
        node: node.to_cols_array(),
        normal: normal.to_cols_array(),
        push,
        floor,
        origin: d.object.w_axis.to_array(),
        capsules,
    };
    let mut out = bytemuck::bytes_of(&header).to_vec();
    // A storage array needs at least one element; an empty one is invalid.
    if bones.is_empty() {
        out.extend_from_slice(bytemuck::bytes_of(&SkinBone::zeroed()));
    }
    out.extend_from_slice(bytemuck::cast_slice(&bones));
    out
}

/// Positions, normals and tangents before skinning, three per vertex.
fn skin_base(d: &DrawMesh) -> Vec<[f32; 4]> {
    let mesh = d.mesh;
    (0..d.base_positions.len())
        .flat_map(|i| {
            let p = d.base_positions[i];
            let n = d.base_normals.get(i).copied().unwrap_or([0.0, 0.0, 1.0]);
            let t = match &d.base_tangents {
                Some(tangents) => tangents[i],
                None => mesh.tangents.get(i).copied().unwrap_or([1.0, 0.0, 0.0, 1.0]),
            };
            [[p[0], p[1], p[2], 1.0], [n[0], n[1], n[2], 0.0], t]
        })
        .collect()
}

/// The textures of a material, by address, and whether they are kept as
/// AiComi has them.
type MaterialTextures = (bool, [usize; material::SLOTS.len() + 2]);

struct MaterialGroup {
    /// Holds the textures so that their addresses, part of the key, are not
    /// reused.
    _textures: Vec<Arc<Image>>,
    uniform: MaterialUniform,
    buffer: wgpu::Buffer,
    group: wgpu::BindGroup,
    used: u64,
}

#[derive(Clone)]
struct Targets {
    size: [u32; 2],
    msaa: wgpu::TextureView,
    depth: wgpu::TextureView,
    /// The depth aspect of `depth`, which the backdrop pass reads.
    depth_only: wgpu::TextureView,
    depth_texture: wgpu::TextureView,
    mask: wgpu::TextureView,
    /// The depth of the highlighted meshes alone.
    highlight: wgpu::TextureView,
}

struct OwnTargets {
    size: [u32; 2],
    msaa: wgpu::TextureView,
    marks: Vec<wgpu::TextureView>,
}

fn texture_entry(binding: u32, visibility: wgpu::ShaderStages) -> wgpu::BindGroupLayoutEntry {
    wgpu::BindGroupLayoutEntry {
        binding,
        visibility,
        ty: wgpu::BindingType::Texture {
            sample_type: wgpu::TextureSampleType::Float { filterable: true },
            view_dimension: wgpu::TextureViewDimension::D2,
            multisampled: false,
        },
        count: None,
    }
}

fn uniform_entry(binding: u32) -> wgpu::BindGroupLayoutEntry {
    wgpu::BindGroupLayoutEntry {
        binding,
        visibility: wgpu::ShaderStages::VERTEX_FRAGMENT,
        ty: wgpu::BindingType::Buffer {
            ty: wgpu::BufferBindingType::Uniform,
            has_dynamic_offset: false,
            min_binding_size: None,
        },
        count: None,
    }
}

fn sampler_entry(binding: u32) -> wgpu::BindGroupLayoutEntry {
    wgpu::BindGroupLayoutEntry {
        binding,
        visibility: wgpu::ShaderStages::VERTEX_FRAGMENT,
        ty: wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering),
        count: None,
    }
}

/// The draw settings a pipeline is built for.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
struct PipelineKey {
    /// The outline pass: back faces pushed outward.
    outline: bool,
    blend: Blend,
    zwrite: bool,
    stencil: Stencil,
    /// Drawn into the half-float target the screen effects read.
    hdr: bool,
    /// A pass that writes the depth of front faces and no colour.
    depth_only: bool,
    /// Drawn a little nearer than it is, so a layer that writes no depth
    /// wins against the surface it lies on.
    nearer: bool,
    /// Alpha tests keep the samples their edge covers (alpha to coverage).
    covered: bool,
    /// The AiComi shader the pass runs, by its number; 0 for every other.
    ac: u32,
    /// The AiComi shader that lights a Koikatsu material under ARP; 0 for
    /// none.
    arp: u32,
    /// See `DrawMesh::mirrored`.
    mirrored: bool,
    /// The pass that marks where a mesh shows, instead of drawing it.
    mark: Shown,
    /// The outline of cloth that the solver in `drape` moves.
    solved: bool,
    /// A Koikatsu material with sweat or water on it.
    wet: bool,
}

/// How a pass tells where a mesh shows in the finished picture.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug, Default)]
enum Shown {
    /// It does not: the pass draws the mesh.
    #[default]
    No,
    /// A solid mesh shows where the picture's depth is its own.
    Solid,
    /// A see-through one adds itself by its alpha.
    Through,
    /// A see-through mesh of another character covers what is marked.
    Cover,
}

impl PipelineKey {
    /// The surface and the outline of a mesh in a material, lit by `arp`.
    fn passes(d: &DrawMesh, desc: &MaterialDesc, arp: Option<u32>, env: &Environment) -> [Self; 2] {
        let (hdr, covered) = (env.effects.is_some(), env.alpha_to_coverage);
        [
            Self::surface(desc, hdr, covered),
            Self::outline(desc, hdr, covered, d.drape.is_some()),
        ]
        .map(|key| key.lit_by(arp).mirrored(d.mirrored()))
    }

    /// The pass that marks where this one drew, for a mesh with the marked
    /// colours (`own`) or any other. `None` where it marks nothing.
    fn marking(self, own: bool) -> Option<Self> {
        let mark = match (own, self.blend) {
            _ if self.zwrite => own.then_some(Shown::Solid)?,
            (true, Blend::Alpha | Blend::Premultiplied) => Shown::Through,
            (false, Blend::Alpha | Blend::Premultiplied) => Shown::Cover,
            // Light added to or taken from what is there.
            _ => return None,
        };
        Some(Self { mark, ..self })
    }

    /// The same pass for a mirrored object.
    fn mirrored(self, mirrored: bool) -> Self {
        Self { mirrored, ..self }
    }

    /// The same pass lit by an AiComi program under ARP.
    fn lit_by(self, arp: Option<u32>) -> Self {
        Self {
            arp: arp.unwrap_or(0),
            ..self
        }
    }

    fn surface(desc: &MaterialDesc, hdr: bool, covered: bool) -> Self {
        Self {
            hdr,
            covered,
            solved: false,
            outline: false,
            blend: desc.blend,
            zwrite: desc.zwrite,
            stencil: desc.stencil,
            depth_only: false,
            // A surface whose depth pass ran first lies exactly on that
            // depth, and pulled nearer it would show through what covers
            // it, such as socks over pantyhose.
            // AiComi's passes have their own states, and none has an offset.
            nearer: desc.blend != Blend::Off && !desc.zwrite && !desc.prepass && desc.uniform.info[2] < aicomi::FIRST,
            ac: if desc.uniform.info[2] >= aicomi::FIRST {
                desc.uniform.info[2]
            } else {
                0
            },
            arp: 0,
            mirrored: false,
            mark: Shown::No,
            wet: desc.uniform.wet != [0.0; 4],
        }
    }

    /// The depth pass some shaders run ahead of their lit one.
    fn prepass(hdr: bool, covered: bool) -> Self {
        Self {
            hdr,
            covered,
            solved: false,
            outline: false,
            blend: Blend::Off,
            zwrite: true,
            stencil: Stencil::None,
            depth_only: true,
            nearer: false,
            ac: 0,
            arp: 0,
            mirrored: false,
            mark: Shown::No,
            wet: false,
        }
    }

    /// Outlines are solid and write depth, but for those of AiComi's
    /// see-through materials. They respect marked pixels the
    /// way their surface does, and never mark any themselves.
    fn outline(desc: &MaterialDesc, hdr: bool, covered: bool, solved: bool) -> Self {
        Self {
            hdr,
            covered,
            solved,
            outline: true,
            blend: aicomi::line_blend(desc.uniform.info[2]),
            zwrite: aicomi::line_blend(desc.uniform.info[2]) == Blend::Off,
            stencil: match desc.stencil {
                _ if desc.uniform.info[2] >= aicomi::FIRST => aicomi::line_stencil(desc.uniform.info[2]),
                Stencil::SkipEqual => Stencil::SkipEqual,
                _ => Stencil::None,
            },
            depth_only: false,
            nearer: false,
            ac: if desc.uniform.info[2] >= aicomi::FIRST {
                desc.uniform.info[2]
            } else {
                0
            },
            arp: 0,
            mirrored: false,
            mark: Shown::No,
            wet: desc.uniform.wet != [0.0; 4],
        }
    }
}

impl PipelineKey {
    /// The vertex and fragment programs of `toon.wgsl` the pipeline runs,
    /// and the values of the shader's overridable constants.
    fn entry_points(&self) -> (&'static str, &'static str, [(&'static str, f64); 3]) {
        let (vertex, fragment) = match (self.outline, self.covered) {
            (true, false) => ("vs_outline", "fs_outline"),
            (true, true) => ("vs_outline", "fs_outline_covered"),
            (false, false) => ("vs_main", "fs_main"),
            (false, true) => ("vs_main", "fs_main_covered"),
        };
        let constants = [
            ("ALPHA_TO_COVERAGE", self.covered),
            ("SOLVED_CLOTH", self.outline && self.solved),
            ("WET", self.wet),
        ];
        (vertex, fragment, constants.map(|(name, on)| (name, f64::from(on))))
    }
}

/// How far one turn of the texture reaches on a submesh, in the mesh's units:
/// the side of the square the whole texture would cover on average.
fn texture_reach(d: &DrawMesh, submesh: usize) -> f32 {
    let (mesh, sm) = (d.mesh, &d.mesh.submeshes[submesh]);
    let (mut surface, mut texture) = (0.0, 0.0);
    let first = sm.first_index as usize;
    for t in mesh.indices[first..first + sm.index_count as usize].chunks_exact(3) {
        let at = |i: usize| glam::Vec3::from(mesh.positions[t[i] as usize]);
        let uv = |i: usize| glam::Vec2::from(mesh.uv[0].get(t[i] as usize).copied().unwrap_or_default());
        surface += (at(1) - at(0)).cross(at(2) - at(0)).length();
        texture += (uv(1) - uv(0)).perp_dot(uv(2) - uv(0)).abs();
    }
    if texture > 0.0 {
        (surface / texture).sqrt()
    } else {
        1.0
    }
}

/// How much larger than its mesh a draw is.
fn draw_scale(d: &DrawMesh) -> f32 {
    let matrix = match &d.skinning {
        Skinning::Bones { matrices, node } => matrices.iter().flatten().next().unwrap_or(node),
        Skinning::Rigid { matrix, .. } => matrix,
    };
    matrix.determinant().abs().cbrt()
}

/// The colour blend of a pass. The picture's own alpha is kept as coverage:
/// one, with one minus source alpha.
fn blend_state(blend: Blend) -> Option<wgpu::BlendState> {
    match blend {
        Blend::Off => None,
        Blend::Alpha => Some(wgpu::BlendState::ALPHA_BLENDING),
        Blend::Premultiplied => Some(wgpu::BlendState::PREMULTIPLIED_ALPHA_BLENDING),
        Blend::AddAlpha => Some(wgpu::BlendState {
            color: wgpu::BlendComponent {
                src_factor: wgpu::BlendFactor::SrcAlpha,
                dst_factor: wgpu::BlendFactor::One,
                operation: wgpu::BlendOperation::Add,
            },
            alpha: wgpu::BlendComponent::OVER,
        }),
        Blend::Multiply => Some(wgpu::BlendState {
            color: wgpu::BlendComponent {
                src_factor: wgpu::BlendFactor::Dst,
                dst_factor: wgpu::BlendFactor::Zero,
                operation: wgpu::BlendOperation::Add,
            },
            alpha: wgpu::BlendComponent {
                src_factor: wgpu::BlendFactor::Zero,
                dst_factor: wgpu::BlendFactor::One,
                operation: wgpu::BlendOperation::Add,
            },
        }),
    }
}

/// The settings a shadow caster pipeline is built for.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
struct CasterKey {
    /// The camera's depth texture instead of the shadow map.
    depth_texture: bool,
    cull_back: bool,
    /// Into the shadow map AiComi's materials read.
    aicomi: bool,
    /// The AiComi shader whose own caster program cuts pixels out, or zero.
    cut: u32,
    /// See `DrawMesh::mirrored`.
    mirrored: bool,
}

impl CasterKey {
    /// Every pass that meshes cast in, by the program that cuts their
    /// pixels out and whether they are mirrored; `aicomi` with the shadow
    /// map of AiComi's materials.
    fn all(meshes: impl Iterator<Item = (u32, bool)>, aicomi: bool) -> impl Iterator<Item = Self> {
        let mut cuts: Vec<(u32, bool)> = meshes
            .flat_map(|(cut, mirrored)| [(cut, mirrored), (0, mirrored)])
            .collect();
        cuts.sort_unstable();
        cuts.dedup();
        let targets = [(false, false), (true, false), (false, true)];
        cuts.into_iter().flat_map(move |(cut, mirrored)| {
            let targets = targets.into_iter().filter(move |(_, theirs)| aicomi || !theirs);
            targets.flat_map(move |(depth_texture, aicomi)| {
                [false, true].map(|cull_back| Self {
                    depth_texture,
                    cull_back,
                    aicomi,
                    cut,
                    mirrored,
                })
            })
        })
    }
}

/// The winding of a mesh's front faces. Unity's is clockwise.
fn front_face(mirrored: bool) -> wgpu::FrontFace {
    if mirrored {
        wgpu::FrontFace::Ccw
    } else {
        wgpu::FrontFace::Cw
    }
}

/// One thing to draw, in order.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
struct Step {
    item: usize,
    pass: Pass,
}

/// Which of a material's passes a step draws.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Pass {
    Surface,
    Outline,
    /// Depth of the front faces, ahead of the surface.
    Depth,
}

/// Draw order after the game: surfaces up to the last solid queue, then
/// their outlines, then everything later in queue order, each with its
/// outline first. A shader's depth pass comes right before its surface, as
/// Unity draws an object's passes in turn. `items` holds (queue, has
/// outline, has depth pass) and is sorted by queue.
fn draw_order(items: &[(i32, bool, bool)]) -> Vec<Step> {
    let solid = |i: &usize| items[*i].0 <= shadow::LAST_SOLID_QUEUE;
    let mut steps = Vec::new();
    let all = 0..items.len();
    let surface = |steps: &mut Vec<Step>, item: usize| {
        if items[item].2 {
            steps.push(Step {
                item,
                pass: Pass::Depth,
            });
        }
        steps.push(Step {
            item,
            pass: Pass::Surface,
        });
    };
    for item in all.clone().filter(solid) {
        surface(&mut steps, item);
    }
    steps.extend(all.clone().filter(solid).filter(|i| items[*i].1).map(|item| Step {
        item,
        pass: Pass::Outline,
    }));
    for item in all.filter(|i| !solid(i)) {
        if items[item].1 {
            steps.push(Step {
                item,
                pass: Pass::Outline,
            });
        }
        surface(&mut steps, item);
    }
    steps
}

/// How many textures a pixel program reads at most: four of the scene's, a
/// material's twelve and the liquid's. One more than wgpu asks for by itself.
pub const SAMPLED_TEXTURES: u32 = 17;

impl Renderer {
    pub fn new() -> Result<Self> {
        pollster::block_on(Self::new_async())
    }

    async fn new_async() -> Result<Self> {
        let instance = wgpu::Instance::new(wgpu::InstanceDescriptor::new_without_display_handle());
        let adapter = instance
            .request_adapter(&wgpu::RequestAdapterOptions {
                power_preference: wgpu::PowerPreference::HighPerformance,
                compatible_surface: None,
                force_fallback_adapter: false,
                apply_limit_buckets: false,
            })
            .await
            .map_err(|e| anyhow!("no graphics adapter found: {e}"))?;
        let (device, queue) = adapter
            .request_device(&wgpu::DeviceDescriptor {
                label: Some("renkatsu"),
                // The game's block-compressed textures are drawn as they are
                // stored, where the card can.
                required_features: adapter.features() & (wgpu::Features::TEXTURE_COMPRESSION_BC | timer::FEATURES),
                required_limits: wgpu::Limits {
                    max_texture_dimension_2d: 8192,
                    max_sampled_textures_per_shader_stage: SAMPLED_TEXTURES,
                    ..Default::default()
                },
                experimental_features: wgpu::ExperimentalFeatures::disabled(),
                memory_hints: wgpu::MemoryHints::default(),
                trace: wgpu::Trace::Off,
            })
            .await?;
        Self::with_device(device, queue)
    }

    /// A renderer on a device someone else made, such as the editor's
    /// window. The device must allow 8192 pixel textures, and
    /// [`SAMPLED_TEXTURES`] at once.
    pub fn with_device(device: wgpu::Device, queue: wgpu::Queue) -> Result<Self> {
        let shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("toon"),
            source: wgpu::ShaderSource::Wgsl(format!("{TOON_WGSL}{}", aicomi::STUB_WGSL).into()),
        });
        let globals_layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("globals"),
            entries: &[
                uniform_entry(0),
                texture_entry(1, wgpu::ShaderStages::FRAGMENT),
                sampler_entry(2),
                texture_entry(3, wgpu::ShaderStages::FRAGMENT),
                // The lamps' shadows: their atlas, a comparing sampler and
                // the tiles' matrices.
                wgpu::BindGroupLayoutEntry {
                    binding: 4,
                    visibility: wgpu::ShaderStages::FRAGMENT,
                    ty: wgpu::BindingType::Texture {
                        sample_type: wgpu::TextureSampleType::Depth,
                        view_dimension: wgpu::TextureViewDimension::D2,
                        multisampled: false,
                    },
                    count: None,
                },
                wgpu::BindGroupLayoutEntry {
                    binding: 5,
                    visibility: wgpu::ShaderStages::FRAGMENT,
                    ty: wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Comparison),
                    count: None,
                },
                wgpu::BindGroupLayoutEntry {
                    binding: 6,
                    visibility: wgpu::ShaderStages::FRAGMENT,
                    ty: wgpu::BindingType::Buffer {
                        ty: wgpu::BufferBindingType::Uniform,
                        has_dynamic_offset: false,
                        min_binding_size: None,
                    },
                    count: None,
                },
                // AiComi's skin ramp.
                texture_entry(7, wgpu::ShaderStages::FRAGMENT),
            ],
        });
        // The lamps' shadow atlas and its tiles' matrices.
        let lamp_atlas = device
            .create_texture(&wgpu::TextureDescriptor {
                label: Some("lamp shadow atlas"),
                size: wgpu::Extent3d {
                    width: lamp_shadow::ATLAS[0],
                    height: lamp_shadow::ATLAS[1],
                    depth_or_array_layers: 1,
                },
                mip_level_count: 1,
                sample_count: 1,
                dimension: wgpu::TextureDimension::D2,
                format: lamp_shadow::FORMAT,
                usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING,
                view_formats: &[],
            })
            .create_view(&Default::default());
        let lamp_stand_in = device
            .create_texture(&wgpu::TextureDescriptor {
                label: Some("lamp shadow stand-in"),
                size: wgpu::Extent3d {
                    width: 1,
                    height: 1,
                    depth_or_array_layers: 1,
                },
                mip_level_count: 1,
                sample_count: 1,
                dimension: wgpu::TextureDimension::D2,
                format: lamp_shadow::FORMAT,
                usage: wgpu::TextureUsages::TEXTURE_BINDING,
                view_formats: &[],
            })
            .create_view(&Default::default());
        let lamp_buf = device.create_buffer(&wgpu::BufferDescriptor {
            label: Some("lamp shadows"),
            // The shaders share the binding with AiComi's shadows.
            size: std::mem::size_of::<aicomi_shadow::Uniform>() as u64,
            usage: wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST,
            mapped_at_creation: false,
        });
        let depth_entry = |binding| wgpu::BindGroupLayoutEntry {
            binding,
            visibility: wgpu::ShaderStages::FRAGMENT,
            ty: wgpu::BindingType::Texture {
                sample_type: wgpu::TextureSampleType::Depth,
                view_dimension: wgpu::TextureViewDimension::D2,
                multisampled: false,
            },
            count: None,
        };
        let mask_layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("shadow mask"),
            entries: &[
                uniform_entry(0),
                depth_entry(1),
                depth_entry(2),
                wgpu::BindGroupLayoutEntry {
                    binding: 3,
                    visibility: wgpu::ShaderStages::FRAGMENT,
                    ty: wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Comparison),
                    count: None,
                },
            ],
        });
        let mask_shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("shadow mask"),
            source: wgpu::ShaderSource::Wgsl(include_str!("shadow.wgsl").into()),
        });
        let mask_pipeline_layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: Some("shadow mask"),
            bind_group_layouts: &[Some(&mask_layout)],
            immediate_size: 0,
        });
        let mask_pipeline = device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some("shadow mask"),
            layout: Some(&mask_pipeline_layout),
            vertex: wgpu::VertexState {
                module: &mask_shader,
                entry_point: Some("vs_mask"),
                buffers: &[],
                compilation_options: Default::default(),
            },
            fragment: Some(wgpu::FragmentState {
                module: &mask_shader,
                entry_point: Some("fs_mask"),
                targets: &[Some(MASK_FORMAT.into())],
                compilation_options: Default::default(),
            }),
            primitive: Default::default(),
            depth_stencil: None,
            multisample: Default::default(),
            multiview_mask: None,
            cache: None,
        });
        // Hardware comparison with bilinear blending, as the game's shadow
        // map sampler does. A sample is lit when it is no deeper than the map.
        let sampler_shadow = device.create_sampler(&wgpu::SamplerDescriptor {
            label: Some("shadow"),
            mag_filter: wgpu::FilterMode::Linear,
            min_filter: wgpu::FilterMode::Linear,
            compare: Some(wgpu::CompareFunction::LessEqual),
            ..Default::default()
        });
        let storage_entry = |binding, read_only| wgpu::BindGroupLayoutEntry {
            binding,
            visibility: wgpu::ShaderStages::COMPUTE,
            ty: wgpu::BindingType::Buffer {
                ty: wgpu::BufferBindingType::Storage { read_only },
                has_dynamic_offset: false,
                min_binding_size: None,
            },
            count: None,
        };
        let skin_layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("skin"),
            entries: &[
                storage_entry(0, true),
                storage_entry(1, true),
                storage_entry(2, true),
                storage_entry(3, false),
            ],
        });
        let skin_shader = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("skin"),
            source: wgpu::ShaderSource::Wgsl(include_str!("skin.wgsl").into()),
        });
        let skin_pipeline = device.create_compute_pipeline(&wgpu::ComputePipelineDescriptor {
            label: Some("skin"),
            layout: Some(&device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
                label: Some("skin"),
                bind_group_layouts: &[Some(&skin_layout)],
                immediate_size: 0,
            })),
            module: &skin_shader,
            entry_point: Some("cs_skin"),
            compilation_options: Default::default(),
            cache: None,
        });
        let mut material_entries = vec![uniform_entry(0)];
        for i in 0..material::SLOTS.len() as u32 {
            material_entries.push(texture_entry(1 + i, wgpu::ShaderStages::VERTEX_FRAGMENT));
        }
        material_entries.push(sampler_entry(1 + material::SLOTS.len() as u32));
        // A sampler that always tiles.
        material_entries.push(sampler_entry(2 + material::SLOTS.len() as u32));
        // The two behind the slots (`MaterialDesc::behind`).
        for (i, stage) in [wgpu::ShaderStages::VERTEX, wgpu::ShaderStages::FRAGMENT]
            .into_iter()
            .enumerate()
        {
            material_entries.push(texture_entry(3 + (material::SLOTS.len() + i) as u32, stage));
        }
        let material_layout = device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: Some("material"),
            entries: &material_entries,
        });
        let layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: Some("toon"),
            bind_group_layouts: &[Some(&globals_layout), Some(&material_layout)],
            immediate_size: 0,
        });
        let sampler = |mode| {
            device.create_sampler(&wgpu::SamplerDescriptor {
                address_mode_u: mode,
                address_mode_v: mode,
                mag_filter: wgpu::FilterMode::Linear,
                min_filter: wgpu::FilterMode::Linear,
                mipmap_filter: wgpu::MipmapFilterMode::Linear,
                anisotropy_clamp: 8,
                ..Default::default()
            })
        };
        let sampler_repeat = sampler(wgpu::AddressMode::Repeat);
        let sampler_clamp = sampler(wgpu::AddressMode::ClampToEdge);
        let uploader = Uploader::new(&device, &queue);
        let white = uploader.image([1, 1], &[255; 4], false, true);
        // Fallback ramp: dark below half light, bright above.
        let hard: Vec<u8> = (0..16)
            .flat_map(|i| if i < 8 { [0u8, 0, 0, 255] } else { [255, 255, 255, 255] })
            .collect();
        let hard_ramp = uploader.image([16, 1], &hard, false, false);
        // AiComi's skin ramp jm_lamp_05 (`_Lamp`): its green and blue
        // channels, one row; the texture's four rows are the same.
        let lamp: Vec<u8> = AICOMI_LAMP
            .chunks_exact(2)
            .flat_map(|gb| [0, gb[0], gb[1], 255])
            .collect();
        let aicomi_lamp = uploader.image([1024, 1], &lamp, false, false);
        Ok(Self {
            pipelines: Pipelines::new(&device, layout, shader),
            device,
            queue,
            mask_pipeline,
            mask_layout,
            sampler_shadow,
            lamp_atlas,
            lamp_buf,
            sun_drawn: std::cell::Cell::new(None),
            lamp_stand_in,
            globals_layout,
            material_layout,
            sampler_repeat,
            sampler_clamp,
            white,
            hard_ramp,
            aicomi_lamp,
            uploader,
            textures: HashMap::new(),
            skin_pipeline,
            skin_layout,
            meshes: HashMap::new(),
            materials: HashMap::new(),
            targets: None,
            shadow_map: None,
            mirror_shadow_map: None,
            ac_shadow_map: None,
            mirror_targets: HashMap::new(),
            frame: 0,
            effects: None,
            highlight: None,
            own_targets: None,
            highlight_frame: 0,
            ghosts: None,
            map: None,
            map_scene: None,
            drape_passes: None,
            drapes: HashMap::new(),
            timer: None,
        })
    }

    /// Drops uploaded textures, and the mesh buffers and material groups
    /// kept from the last frame. Call between characters: the texture cache
    /// is keyed by image address, which can be reused once a character is
    /// dropped, and the GPU should not hold two characters at once.
    pub fn clear_textures(&mut self) {
        self.textures.clear();
        self.meshes.clear();
        self.materials.clear();
    }

    /// Uploads the textures `draws` are drawn with that the GPU does not
    /// hold yet, for about as long as `budget`, and returns how many are
    /// still to come. Drawing uploads what is missing anyway; this spreads
    /// the uploads of a new character over several frames.
    pub fn warm(&mut self, draws: &[DrawMesh], budget: std::time::Duration) -> usize {
        let started = std::time::Instant::now();
        let mut seen = std::collections::HashSet::new();
        let mut left = 0;
        for d in draws {
            for material in d.renderer.materials.iter().filter(|m| !m.absent) {
                let desc = MaterialDesc::new(Some(material));
                let as_stored = desc.uniform.info[2] >= aicomi::FIRST;
                for image in desc.textures.iter().chain(&desc.behind).flatten() {
                    let key = (Arc::as_ptr(image) as usize, as_stored);
                    if self.textures.contains_key(&key) || !seen.insert(key) {
                        continue;
                    }
                    // At least one a call, so that it always gets on.
                    if left == 0 && (seen.len() == 1 || started.elapsed() < budget) {
                        self.texture(image, as_stored);
                    } else {
                        left += 1;
                    }
                }
            }
        }
        left
    }

    /// Starts on the pipelines `draws` need in `env` that are not there yet,
    /// on other threads, and returns how many are still to come. Drawing
    /// waits for what is missing.
    pub fn prepare(&mut self, draws: &[DrawMesh], env: &Environment) -> usize {
        let mut keys = Vec::new();
        let mut cuts = Vec::new();
        let mut aicomi = false;
        for d in draws {
            for material in d.renderer.materials.iter().filter(|m| !m.absent) {
                let desc = MaterialDesc::new(Some(material));
                let arp = env.lights(Some(material), &desc);
                let id = desc.uniform.info[2];
                aicomi |= id >= aicomi::FIRST || arp.is_some();
                cuts.push((if aicomi::cuts(id) { id } else { 0 }, d.mirrored()));
                if d.renderer.cast_shadows == ShadowCasting::ShadowsOnly {
                    continue;
                }
                let [surface, outline] = PipelineKey::passes(d, &desc, arp, env);
                keys.push(surface);
                keys.extend(desc.outline.then_some(outline));
                if desc.prepass {
                    keys.push(PipelineKey::prepass(surface.hdr, surface.covered).mirrored(surface.mirrored));
                }
            }
        }
        let casters = CasterKey::all(cuts.into_iter(), aicomi).map(pipelines::Key::Caster);
        self.pipelines
            .start(keys.into_iter().map(pipelines::Key::Draw).chain(casters))
    }

    /// `as_stored` gives AiComi's materials an image as the game has it: in
    /// its blocks and with only the levels it has. Koikatsu's get smaller
    /// levels made here, which come nearer to the game's pictures.
    fn texture(&mut self, image: &Arc<Image>, as_stored: bool) -> wgpu::TextureView {
        let key = (Arc::as_ptr(image) as usize, as_stored);
        if let Some(v) = self.textures.get(&key) {
            return v.clone();
        }
        let max = self.device.limits().max_texture_dimension_2d;
        let size = [image.width, image.height];
        let blocks = image.blocks.as_ref().filter(|_| as_stored && self.supports_bc());
        let view = if size.iter().any(|s| *s == 0 || *s > max) {
            self.white.clone()
        } else if let Some(blocks) = blocks {
            self.uploader.blocks(size, blocks.format, &blocks.levels, image.srgb)
        } else {
            self.uploader
                .image(size, &image.rgba, image.srgb, as_stored && image.one_level)
        };
        self.textures.insert(key, view.clone());
        view
    }

    /// The bind group of a material, kept from an earlier frame. One that
    /// this frame has no use for so far takes the values of a material with
    /// the same textures: AiComi's change with every move of the character.
    fn material_bind_group(&mut self, desc: &MaterialDesc) -> wgpu::BindGroup {
        let textures = desc.textures.iter().chain(&desc.behind);
        let mut key = (desc.uniform.info[2] >= aicomi::FIRST, [0; material::SLOTS.len() + 2]);
        for (at, t) in key.1.iter_mut().zip(textures.clone()) {
            *at = t.as_ref().map_or(0, |i| Arc::as_ptr(i) as usize);
        }
        let values = bytemuck::bytes_of(&desc.uniform);
        let frame = self.frame;
        let kept = self.materials.entry(key).or_default();
        let same = kept.iter().position(|m| bytemuck::bytes_of(&m.uniform) == values);
        if let Some(i) = same.or_else(|| kept.iter().position(|m| m.used != frame)) {
            let m = &mut kept[i];
            if same.is_none() {
                self.queue.write_buffer(&m.buffer, 0, values);
                m.uniform = desc.uniform;
            }
            m.used = frame;
            return m.group.clone();
        }
        let (buffer, group) = self.make_material_bind_group(desc);
        self.materials.entry(key).or_default().push(MaterialGroup {
            _textures: textures.flatten().cloned().collect(),
            uniform: desc.uniform,
            buffer,
            group: group.clone(),
            used: frame,
        });
        group
    }

    fn make_material_bind_group(&mut self, desc: &MaterialDesc) -> (wgpu::Buffer, wgpu::BindGroup) {
        let as_stored = desc.uniform.info[2] >= aicomi::FIRST;
        let mut view = |t: &Option<Arc<Image>>| match t {
            Some(image) => self.texture(image, as_stored),
            None => self.white.clone(),
        };
        let views: Vec<wgpu::TextureView> = desc.textures.iter().map(&mut view).collect();
        let behind = desc.behind.each_ref().map(view);
        // AiComi's programs pick the sampler per texture: this one clamps.
        let repeat = desc.uniform.info[2] < aicomi::FIRST && desc.textures[0].as_ref().is_none_or(|i| i.repeat);
        let buffer = self.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: None,
            contents: bytemuck::bytes_of::<MaterialUniform>(&desc.uniform),
            usage: wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST,
        });
        let mut entries = vec![wgpu::BindGroupEntry {
            binding: 0,
            resource: buffer.as_entire_binding(),
        }];
        for (i, v) in views.iter().enumerate() {
            entries.push(wgpu::BindGroupEntry {
                binding: 1 + i as u32,
                resource: wgpu::BindingResource::TextureView(v),
            });
        }
        entries.push(wgpu::BindGroupEntry {
            binding: 1 + views.len() as u32,
            resource: wgpu::BindingResource::Sampler(if repeat {
                &self.sampler_repeat
            } else {
                &self.sampler_clamp
            }),
        });
        entries.push(wgpu::BindGroupEntry {
            binding: 2 + views.len() as u32,
            resource: wgpu::BindingResource::Sampler(&self.sampler_repeat),
        });
        for (i, v) in behind.iter().enumerate() {
            entries.push(wgpu::BindGroupEntry {
                binding: 3 + (views.len() + i) as u32,
                resource: wgpu::BindingResource::TextureView(v),
            });
        }
        let group = self.device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: None,
            layout: &self.material_layout,
            entries: &entries,
        });
        (buffer, group)
    }

    /// Records the passes that draw posed meshes into `target_view`, an
    /// RGBA8 sRGB texture of `width` by `height`.
    #[allow(clippy::too_many_arguments)]
    fn encode(
        &mut self,
        target_view: &wgpu::TextureView,
        draws: &[DrawMesh],
        camera: &Camera,
        env: &Environment,
        width: u32,
        height: u32,
        background: [f64; 4],
    ) -> Result<wgpu::CommandEncoder> {
        self.frame += 1;
        let frame = self.frame;
        let aspect = width as f32 / height as f32;
        let to_eye = (camera.eye - camera.target).normalize_or_zero();
        // Key light from the camera's upper left, as a viewer expects.
        let right = Vec3::Y.cross(-to_eye).normalize_or_zero();
        // The characters' own light, as CharaStudio's character light; the
        // map's sun when none is given.
        let light_dir = env.light_dir.or(self.shown_map().map(|m| m.sun_dir()));
        let light = match light_dir {
            Some(d) => Vec3::from(d).normalize_or_zero(),
            None => (to_eye + Vec3::Y * 0.35 - right * 0.4).normalize(),
        };
        let cast = env.shadows.enabled && light.length_squared() > 0.0;
        // The screen effects read a half-float picture, and occlusion reads
        // the camera's depth texture.
        let hdr = env.effects.is_some();
        let covered = env.alpha_to_coverage;
        let occlude = env.effects.as_ref().is_some_and(|fx| fx.ao.is_some());
        // GlobalFog reads it too.
        let fogged = env.effects.as_ref().is_some_and(|fx| fx.fog.is_some());
        // So do AiComi's effects.
        let finished = env.effects.as_ref().is_some_and(|fx| fx.beautify.is_some());
        let depth_wanted = occlude || fogged || finished || env.camera_depth;
        // A map is seen to its far side.
        let (near, far) = camera.clip_planes();
        let far = self.shown_map().map_or(far, |m| far.max(m.far(camera)));
        let view_proj = camera.view_proj_within(aspect, near, far);
        // AiComi's own shaders need an ambient light in every pipeline.
        let aicomi_sh = if env.ambient_probe != [[0.0; 4]; 7] {
            env.ambient_probe
        } else if let Some(map) = self.shown_map() {
            map.ambient(env.map_light_intensity)
        } else {
            aicomi::MAKER_AMBIENT
        };
        let base = Globals {
            view_proj: view_proj.to_cols_array(),
            light_dir: [light.x, light.y, light.z, 0.0],
            eye: [camera.eye.x, camera.eye.y, camera.eye.z, 1.0],
            ambient_shadow: scene_shadow_global(env),
            line_color: line_color_global(env),
            params: [env.line_width, env.light_intensity, env.ambient, 0.0],
            // A colour, which Unity hands to shaders linearised.
            ambient_light: material::linear([env.ambient_light[0], env.ambient_light[1], env.ambient_light[2], 1.0]),
            shadow: [0.0; 4],
            // The scene has one ambient light for all; ARP has AiComi's where
            // there is none, as in CharaStudio's scenes.
            sh: if env.pipeline == Pipeline::Arp {
                aicomi_sh
            } else {
                env.ambient_probe
            },
            reflection: [env.reflection[0], env.reflection[1], env.reflection[2], 0.0],
            screen: [width as f32, height as f32, env.clock, 0.0],
            light_color: light_color_global(env),
            lamps: [[0.0; 4]; 24],
            lamp_info: [0.0; 4],
            fog_color: [0.0; 4],
            fog_own: [0.0; 4],
            view: unity_view(camera).to_cols_array(),
            aicomi_sh,
        };
        let ramp = match &env.ramp {
            Some(image) => self.texture(image, false),
            None => self.hard_ramp.clone(),
        };
        let lut = env
            .effects
            .as_ref()
            .and_then(|fx| fx.color.as_ref())
            .map(|c| self.texture(&c.lut, false));
        // Only the effects finish colours.
        let own: Vec<&effects::OwnColors> = env
            .own_colors
            .iter()
            .filter(|o| env.effects.is_some() && !o.draws.is_empty())
            .collect();
        let own_luts: Vec<_> = own
            .iter()
            .map(|o| o.colors.lut().map(|l| self.texture(l, false)))
            .collect();
        self.make_own_targets(width, height, own.len());
        let tone_lut = env
            .effects
            .as_ref()
            .and_then(|fx| fx.beautify.as_ref())
            .and_then(|b| b.lut.as_ref())
            .map(|lut| self.texture(lut, false));
        // One set of globals per view the meshes are drawn from.
        // With the lamps' atlas, or for the pass that draws it, a stand-in.
        // `lamps`: the atlas and its matrices.
        type Lamps<'a> = (&'a wgpu::TextureView, &'a wgpu::Buffer);
        let group_with = |r: &Self, globals: Globals, mask: &wgpu::TextureView, lamps: Lamps| {
            let buf = r.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: Some("globals"),
                contents: bytemuck::bytes_of(&globals),
                usage: wgpu::BufferUsages::UNIFORM,
            });
            r.device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: None,
                layout: &r.globals_layout,
                entries: &[
                    wgpu::BindGroupEntry {
                        binding: 0,
                        resource: buf.as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 1,
                        resource: wgpu::BindingResource::TextureView(&ramp),
                    },
                    wgpu::BindGroupEntry {
                        binding: 2,
                        resource: wgpu::BindingResource::Sampler(&r.sampler_clamp),
                    },
                    wgpu::BindGroupEntry {
                        binding: 3,
                        resource: wgpu::BindingResource::TextureView(mask),
                    },
                    wgpu::BindGroupEntry {
                        binding: 4,
                        resource: wgpu::BindingResource::TextureView(lamps.0),
                    },
                    wgpu::BindGroupEntry {
                        binding: 5,
                        resource: wgpu::BindingResource::Sampler(&r.sampler_shadow),
                    },
                    wgpu::BindGroupEntry {
                        binding: 6,
                        resource: lamps.1.as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 7,
                        resource: wgpu::BindingResource::TextureView(&r.aicomi_lamp),
                    },
                ],
            })
        };
        let globals_group = |r: &Self, globals: Globals, mask: &wgpu::TextureView| {
            group_with(r, globals, mask, (&r.lamp_atlas, &r.lamp_buf))
        };

        struct Batch {
            vb: wgpu::Buffer,
            ib: wgpu::Buffer,
        }
        /// A submesh drawn with its shader's shadow caster pass.
        struct Caster {
            /// The mesh's place in `draws`.
            draw: usize,
            batch: usize,
            first: u32,
            count: u32,
            bind: usize,
            role: shadow::Role,
            /// See `CasterKey::cut`.
            cut: u32,
            mirrored: bool,
        }
        struct Item {
            /// The mesh's place in `draws`.
            draw: usize,
            batch: usize,
            first: u32,
            count: u32,
            queue: i32,
            outline: bool,
            prepass: bool,
            surface_key: PipelineKey,
            outline_key: PipelineKey,
            stencil_ref: u32,
            bind: usize,
            light: DrawLight,
            /// The lamps it takes, a bit each.
            lamps: u32,
            /// Drawn by one of AiComi's shaders.
            aicomi: bool,
        }
        let mut batches = Vec::new();
        let mut items = Vec::new();
        let mut casters = Vec::new();
        let mut binds = Vec::new();
        // Culling boxes of the renderers that receive shadows.
        let mut receivers = Vec::new();
        // How often each mesh came up this frame: two renderers can share one.
        let mut seen: HashMap<usize, u32> = HashMap::new();
        // The skinning pass of each mesh: its bind group and vertex count.
        let mut skins = Vec::new();
        // The same for the meshes on a character's cloth.
        let mut dresses: Vec<(wgpu::BindGroup, u32)> = Vec::new();
        // What the characters' shadows depend on, hashed: their meshes,
        // poses and shapes. A mesh uploaded this frame counts as a change.
        let mut posed = std::hash::DefaultHasher::new();
        let mut fresh = false;
        let outlined = |i: usize| env.highlight.as_ref().is_some_and(|h| h.draws.contains(&i));
        for (draw_index, d) in draws.iter().enumerate() {
            let mesh = d.mesh;
            let uv = |set: usize, i: usize| mesh.uv[set].get(i).copied().unwrap_or([0.0, 0.0]);
            let count = d.base_positions.len();
            if count == 0 || mesh.indices.is_empty() {
                continue;
            }
            let ptr = Arc::as_ptr(mesh) as usize;
            let n = seen.entry(ptr).or_default();
            let key = (ptr, *n);
            *n += 1;
            let shape = Shape::of(d);
            let pose = skin_pose(d);
            // Only a map's sun keeps its shadows from frame to frame.
            if self.shown_map().is_some() {
                use std::hash::Hasher;
                posed.write_usize(ptr);
                posed.write(&pose);
                match &shape {
                    Shape::Own => {}
                    Shape::Blended(weights) => posed.write(bytemuck::cast_slice(weights)),
                    Shape::Cloth => posed.write(bytemuck::cast_slice(&d.base_positions[..])),
                }
            }
            let kept = self.meshes.get(&key).is_some_and(|m| {
                m.vb.size() == (count * std::mem::size_of::<Vertex>()) as u64 && m.pose.size() == pose.len() as u64
            });
            if kept {
                let m = self.meshes.get_mut(&key).expect("checked above");
                if shape == Shape::Cloth || m.shape != shape {
                    self.queue.write_buffer(&m.base, 0, bytemuck::cast_slice(&skin_base(d)));
                    m.shape = shape;
                    m.skinned = false;
                }
                if m.posed != pose {
                    self.queue.write_buffer(&m.pose, 0, &pose);
                    m.posed = pose;
                    m.skinned = false;
                }
                m.used = frame;
            } else {
                fresh = true;
                // The vertices start unskinned; the skinning pass writes the
                // posed position, normal and tangent of each over them.
                let verts: Vec<Vertex> = (0..count)
                    .map(|i| Vertex {
                        pos: d.base_positions[i],
                        normal: [0.0, 0.0, 1.0],
                        uv0: uv(0, i),
                        uv1: uv(1, i),
                        uv2: uv(2, i),
                        uv3: uv(3, i),
                        color: mesh.colors.get(i).copied().unwrap_or([1.0; 4]),
                        tangent: [1.0, 0.0, 0.0, 1.0],
                    })
                    .collect();
                let buffer = |contents: &[u8], usage| {
                    self.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                        label: None,
                        contents,
                        usage,
                    })
                };
                let storage = wgpu::BufferUsages::STORAGE | wgpu::BufferUsages::COPY_DST;
                let read = if cfg!(test) {
                    wgpu::BufferUsages::COPY_SRC
                } else {
                    wgpu::BufferUsages::empty()
                };
                let vb = buffer(
                    bytemuck::cast_slice(&verts),
                    wgpu::BufferUsages::VERTEX | wgpu::BufferUsages::STORAGE | read,
                );
                let ib = buffer(bytemuck::cast_slice(&mesh.indices), wgpu::BufferUsages::INDEX);
                let base = buffer(bytemuck::cast_slice(&skin_base(d)), storage);
                let pose_buf = buffer(&pose, storage);
                let mut skin: Vec<SkinVertex> = mesh
                    .skin
                    .iter()
                    .map(|bw| SkinVertex {
                        bones: bw.bones,
                        weights: bw.weights,
                    })
                    .collect();
                if skin.is_empty() {
                    skin.push(SkinVertex::zeroed());
                }
                let skin_buf = buffer(bytemuck::cast_slice(&skin), wgpu::BufferUsages::STORAGE);
                let skin_group = self.device.create_bind_group(&wgpu::BindGroupDescriptor {
                    label: Some("skin"),
                    layout: &self.skin_layout,
                    entries: &[
                        wgpu::BindGroupEntry {
                            binding: 0,
                            resource: pose_buf.as_entire_binding(),
                        },
                        wgpu::BindGroupEntry {
                            binding: 1,
                            resource: base.as_entire_binding(),
                        },
                        wgpu::BindGroupEntry {
                            binding: 2,
                            resource: skin_buf.as_entire_binding(),
                        },
                        wgpu::BindGroupEntry {
                            binding: 3,
                            resource: vb.as_entire_binding(),
                        },
                    ],
                });
                self.meshes.insert(
                    key,
                    MeshBuffers {
                        _mesh: mesh.clone(),
                        vb,
                        ib,
                        base,
                        pose: pose_buf,
                        skin: skin_buf,
                        skin_group,
                        posed: pose,
                        shape,
                        skinned: false,
                        texture_reach: (0..mesh.submeshes.len()).map(|i| texture_reach(d, i)).collect(),
                        used: frame,
                        dress: None,
                    },
                );
            }
            // A skirt on the cloth solver: its cloth runs the frames that
            // wait, and its vertices are put on it after skinning.
            if let Some(dress) = &d.drape {
                if self.run_drape(&dress.live) > 0 {
                    fresh = true;
                }
                let from = Arc::as_ptr(&dress.live) as usize;
                let m = self.meshes.get_mut(&key).expect("made above");
                if let (Some(draped), Some(passes)) = (self.drapes.get_mut(&from), &self.drape_passes) {
                    if draped.gpu.ran {
                        let of = (from, dress.binding);
                        if m.dress.as_ref().is_none_or(|(was, ..)| *was != of) {
                            let (group, bound) =
                                draped
                                    .gpu
                                    .dress(&self.device, passes, &dress.live.setup, dress.binding, &m.vb);
                            m.dress = Some((of, group, bound));
                        }
                        if let Some((_, group, bound)) = &m.dress {
                            dresses.push((group.clone(), *bound));
                        }
                    }
                }
            }
            let m = self.meshes.get_mut(&key).expect("made above");
            let (vb, ib, reach) = (m.vb.clone(), m.ib.clone(), m.texture_reach.clone());
            if !m.skinned || d.drape.is_some() {
                skins.push((m.skin_group.clone(), count as u32));
                m.skinned = d.drape.is_none();
            }
            // Unity draws materials beyond the submesh count with the last
            // submesh again; MaterialEditor's copies rely on this.
            let materials = &d.renderer.materials;
            // An empty slot is not drawn, but Unity fills it with its default
            // material once something reads the renderer's materials (as
            // MaterialEditor does), and that material still casts: a
            // shadow-only mesh with an empty slot casts in the game.
            let shadow_only = d.renderer.cast_shadows == ShadowCasting::ShadowsOnly;
            let pairs = submesh_materials(mesh.submeshes.len(), materials.len(), |i| {
                !shadow_only && materials.get(i).is_some_and(|m| m.absent)
            });
            let mut receives = false;
            for (si, mi) in pairs {
                let sm = &mesh.submeshes[si];
                if sm.topology != 0 || sm.index_count == 0 {
                    continue;
                }
                let mut desc = MaterialDesc::new(d.renderer.materials.get(mi));
                let arp = env.lights(d.renderer.materials.get(mi), &desc);
                desc.uniform.info[3] = shadow::receives(d.renderer.receive_shadows, desc.queue) as u32;
                // The censor reads where the object itself is
                // (`unity_ObjectToWorld`), which is a draw's own, not the
                // material's.
                if desc.uniform.info[2] == material::ItemShader::Mosaic as u32 {
                    let at = match &d.skinning {
                        Skinning::Bones { node, .. } => node.w_axis,
                        Skinning::Rigid { matrix, .. } => matrix.w_axis,
                    };
                    desc.uniform.ext[1] = [at.x, at.y, at.z, 0.0];
                }
                // AiComi's programs read the pixel in the object's own space.
                let aicomi = desc.uniform.info[2] >= aicomi::FIRST || arp.is_some();
                if aicomi {
                    let rows = d.object.inverse().transpose();
                    desc.uniform.object = [rows.x_axis.to_array(), rows.y_axis.to_array(), rows.z_axis.to_array()];
                }
                // AiComi's programs read where the object is, and its
                // `unity_WorldTransformParams.w`.
                if desc.uniform.info[2] >= aicomi::FIRST {
                    let at = d.object.w_axis;
                    let side = if d.mirrored() { -1.0 } else { 1.0 };
                    desc.uniform.line = [at.x, at.y, at.z, side];
                }
                if desc.uniform.wet[2] > 0.0 {
                    desc.uniform.wet[3] = reach[si] * draw_scale(d);
                }
                receives |= desc.uniform.info[3] != 0 && d.renderer.cast_shadows != ShadowCasting::ShadowsOnly;
                // URP's see-through queues take shadows too (the renderers'
                // `m_ShadowTransparentReceive`).
                if aicomi {
                    desc.uniform.info[3] = d.renderer.receive_shadows as u32;
                }
                let bind = binds.len();
                binds.push(self.material_bind_group(&desc));
                let mut role = shadow::role(d.renderer.cast_shadows, desc.shadow, desc.queue);
                // Koikatsu's hidden stand-in for the head reaches past the face
                // at the eyes and would smudge the cheeks in AiComi's
                // shading. The face itself casts too.
                if arp.is_some_and(aicomi::casts_none) || (arp.is_some() && shadow_only) {
                    role.shadow_map = None;
                }
                if (cast && role.shadow_map.is_some())
                    || ((cast || depth_wanted) && role.depth.is_some())
                    || outlined(draw_index)
                {
                    casters.push(Caster {
                        draw: draw_index,
                        batch: batches.len(),
                        first: sm.first_index,
                        count: sm.index_count,
                        bind,
                        role,
                        cut: Some(desc.uniform.info[2])
                            .filter(|&id| aicomi::cuts(id))
                            .unwrap_or_default(),
                        mirrored: d.mirrored(),
                    });
                }
                // Only its shadow is seen.
                if d.renderer.cast_shadows == ShadowCasting::ShadowsOnly {
                    continue;
                }
                let [surface_key, outline_key] = PipelineKey::passes(d, &desc, arp, env);
                items.push(Item {
                    draw: draw_index,
                    batch: batches.len(),
                    first: sm.first_index,
                    count: sm.index_count,
                    queue: desc.queue,
                    outline: desc.outline,
                    prepass: desc.prepass,
                    surface_key,
                    outline_key,
                    stencil_ref: desc.stencil_ref as u32,
                    bind,
                    light: env.draw_lights.get(draw_index).copied().unwrap_or_default(),
                    lamps: if env.lamps.is_empty() {
                        0
                    } else {
                        env.draw_lamps.get(draw_index).copied().unwrap_or(u32::MAX)
                    },
                    aicomi,
                });
            }
            if receives {
                // Without a box in the files, the posed mesh's own.
                let own = match d.bounds {
                    Some([min, max]) => Some(shadow::Aabb {
                        min: min.into(),
                        max: max.into(),
                    }),
                    None => shadow::Aabb::of(d.positions().iter().map(|p| Vec3::from(*p))),
                };
                receivers.extend(own);
            }
            batches.push(Batch { vb, ib });
        }
        // Unity order: by render queue, ties in submission order.
        items.sort_by_key(|i| i.queue);
        let order: Vec<(i32, bool, bool)> = items.iter().map(|i| (i.queue, i.outline, i.prepass)).collect();
        let steps = draw_order(&order);
        let mut needed = Vec::new();
        for step in &steps {
            let item = &items[step.item];
            let key = match step.pass {
                Pass::Outline => item.outline_key,
                Pass::Surface => item.surface_key,
                Pass::Depth => PipelineKey::prepass(hdr, covered).mirrored(item.surface_key.mirrored),
            };
            needed.push(pipelines::Key::Draw(key));
            let marks = own.iter().filter_map(|o| key.marking(o.draws.contains(&item.draw)));
            needed.extend(marks.map(pipelines::Key::Draw));
        }

        // What the last frame no longer drew is let go.
        self.meshes.retain(|_, m| m.used == frame);
        self.materials.retain(|_, kept| {
            kept.retain(|m| m.used == frame);
            !kept.is_empty()
        });

        if self.targets.as_ref().is_none_or(|t| t.size != [width, height]) {
            self.targets = Some(self.make_targets(width, height));
        }

        let mut encoder = self.device.create_command_encoder(&Default::default());
        self.mark(&mut encoder, Mark::Start);
        {
            let mut pass = encoder.begin_compute_pass(&wgpu::ComputePassDescriptor {
                label: Some("skin"),
                timestamp_writes: None,
            });
            pass.set_pipeline(&self.skin_pipeline);
            for (group, count) in &skins {
                pass.set_bind_group(0, group, &[]);
                pass.dispatch_workgroups(count.div_ceil(64), 1, 1);
            }
        }
        if let Some(passes) = self.drape_passes.as_ref().filter(|_| !dresses.is_empty()) {
            let mut pass = encoder.begin_compute_pass(&wgpu::ComputePassDescriptor {
                label: Some("dress"),
                timestamp_writes: None,
            });
            for (group, count) in &dresses {
                drape::Gpu::dress_pass(&mut pass, passes, group, *count);
            }
        }
        self.mark(&mut encoder, Mark::Posed);
        // Cloth whose character is gone is let go.
        self.drapes.retain(|_, d| Arc::strong_count(&d.live) > 1);
        // The lamps that cast shadows, by slot.
        let lamp_slots = lamp_shadow::by_slot(env.lamps.iter().chain(&env.map_lamps));
        let lamp_shadows = lamp_slots.iter().any(Option::is_some);
        // Their views: a directional lamp's follow the camera.
        let sight = shadow::View {
            eye: camera.eye,
            forward: (camera.target - camera.eye).normalize_or(Vec3::Z),
            up: Vec3::Y,
            fov_y_deg: camera.fov_y_deg,
            aspect,
        };
        let lamp_views = lamp_slots.map(|lamp| lamp.map_or_else(Vec::new, |lamp| lamp_shadow::views(&lamp, &sight)));
        if lamp_shadows {
            self.queue.write_buffer(
                &self.lamp_buf,
                0,
                bytemuck::bytes_of(&lamp_shadow::uniform(&lamp_views, Mat4::IDENTITY)),
            );
        }
        // AiComi's materials read a shadow map of their own.
        let ac_items = items.iter().any(|i| i.aicomi);
        let ac_lamps = ac_items && env.lamps.iter().any(|l| l.shadow.is_some());
        let ac_cast = (cast && ac_items) || ac_lamps;
        if cast || occlude || lamp_shadows {
            let cuts = casters.iter().map(|c| (c.cut, c.mirrored));
            needed.extend(CasterKey::all(cuts, ac_cast).map(pipelines::Key::Caster));
        }
        self.pipelines.need(needed);
        let draw_into = |pass: &mut crate::pass::Pass, r: &Self, depth_texture: bool, aicomi: bool| {
            for c in &casters {
                let role = if depth_texture { c.role.depth } else { c.role.shadow_map };
                let Some(cull_back) = role else { continue };
                let key = CasterKey {
                    depth_texture,
                    cull_back,
                    aicomi,
                    cut: c.cut,
                    mirrored: c.mirrored,
                };
                pass.set_pipeline(&r.pipelines[&pipelines::Key::Caster(key)]);
                let b: &Batch = &batches[c.batch];
                pass.set_vertex_buffer(0, b.vb.slice(..));
                pass.set_index_buffer(b.ib.slice(..), wgpu::IndexFormat::Uint32);
                pass.set_bind_group(1, &binds[c.bind], &[]);
                pass.draw_indexed(c.first..c.first + c.count, 0, 0..1);
            }
        };
        let draw = |pass: &mut crate::pass::Pass, r: &Self, depth_texture: bool| {
            draw_into(pass, r, depth_texture, false);
        };
        // The map's frame, and its sun's shadow before the main pass.
        let map_target = map::Target {
            color: if hdr { effects::HDR_FORMAT } else { COLOR_FORMAT },
            depth: DEPTH_FORMAT,
        };
        if let Some(pipes) = self.map.as_mut() {
            pipes.prepare(&self.device, map_target);
        }
        // The Studio's fog over a map with fog data: the map's linear fog,
        // from the scene's start, as `SunLightInfo.SetFog` and the Fog panel
        // leave it; the map's colour when asked for.
        let shown_fog = self
            .map_scene
            .as_ref()
            .filter(|m| m.placement.shown)
            .and_then(|m| m.light.fog);
        let fx_resolved = env.effects.clone().map(|mut fx| {
            if let (Some(f), Some(own)) = (fx.fog.as_mut().filter(|f| !f.own), shown_fog) {
                f.mode = effects::FogMode::Linear {
                    start: f.start_distance,
                    end: own.end,
                };
                if f.color_from_map {
                    f.color = own.color.map(effects::to_gamma);
                }
            }
            fx
        });
        let scene_fog = fx_resolved.as_ref().and_then(|fx| fx.fog.clone());
        // The views of the frame: what each mirror in sight reflects, then
        // the camera's own. A reflection is drawn as the game's mirror
        // camera draws it: the main camera's lens and clear colour, the
        // mirror's layers, no screen effects.
        let main_camera = camera;
        struct ViewPlan {
            eye: mirror::Eye,
            view_proj: Mat4,
            width: u32,
            height: u32,
            /// The mirror's place in the map's list, and its layers.
            mirror: Option<(usize, u32)>,
            /// Where a reflection is drawn: many samples, and resolved.
            color: Option<(wgpu::TextureView, wgpu::TextureView)>,
            targets: Targets,
        }
        let mut plans: Vec<ViewPlan> = Vec::new();
        let reflected = self
            .shown_map()
            .map(|m| m.mirror_views(camera, view_proj, aspect, near, far))
            .unwrap_or_default();
        for v in reflected {
            let color = match (self.map.as_ref(), self.map_scene.as_mut()) {
                (Some(pipes), Some(gpu)) => gpu.mirror_target(&self.device, pipes, v.index, v.size, map_target.color),
                _ => None,
            };
            if color.is_none() {
                continue;
            }
            if !self.mirror_targets.contains_key(&v.size) {
                let made = self.make_targets(v.size, v.size);
                self.mirror_targets.insert(v.size, made);
            }
            plans.push(ViewPlan {
                eye: v.eye,
                view_proj: v.view_proj,
                width: v.size,
                height: v.size,
                mirror: Some((v.index, v.mask)),
                color,
                targets: self.mirror_targets[&v.size].clone(),
            });
        }
        // Kept while the map has mirrors, in sight or not.
        if self.shown_map().is_none_or(|m| !m.has_mirrors()) {
            self.mirror_targets.clear();
            self.mirror_shadow_map = None;
        }
        plans.push(ViewPlan {
            eye: mirror::Eye::of(camera),
            view_proj,
            width,
            height,
            mirror: None,
            color: None,
            targets: self.targets.clone().expect("made above"),
        });
        let main_base = base;
        let mut lamps_drawn = false;
        // The characters' part of the sun shadow's key, with the bias they
        // cast with.
        let casters_key = {
            use std::hash::Hasher;
            let set = &env.shadows;
            posed.write(bytemuck::cast_slice(&[set.bias, set.normal_bias]));
            posed.write_u8(u8::from(set.soft));
            posed.write_usize(casters.len());
            (!fresh).then(|| posed.finish())
        };
        for plan in &plans {
            let main = plan.mirror.is_none();
            // The characters are on the Chara layer.
            let charas = plan
                .mirror
                .is_none_or(|(_, mask)| mask & (1 << mirror::CHARA_LAYER) != 0);
            let camera = &plan.eye.camera;
            let (width, height, view_proj) = (plan.width, plan.height, plan.view_proj);
            let Targets {
                msaa,
                depth,
                depth_only,
                depth_texture,
                mask,
                ..
            } = plan.targets.clone();
            let base = Globals {
                view_proj: view_proj.to_cols_array(),
                eye: [camera.eye.x, camera.eye.y, camera.eye.z, 1.0],
                screen: [width as f32, height as f32, env.clock, 0.0],
                view: unity_view(camera).to_cols_array(),
                ..main_base
            };
            let map_frame = match (self.map.as_ref(), self.map_scene.as_ref().filter(|m| m.placement.shown)) {
                (Some(pipes), Some(gpu)) => {
                    // The scene's Fog switches the map's own fog too, in its
                    // colour and from its start, to the map's end.
                    let map_fog = scene_fog.as_ref().filter(|f| !f.own).and_then(|f| {
                        let own = gpu.light.fog?;
                        let [r, g, b, _] = material::linear([f.color[0], f.color[1], f.color[2], 1.0]);
                        Some(map::Fog {
                            color: [r, g, b],
                            start: f.start_distance,
                            end: own.end,
                        })
                    });
                    let scene = map::SceneLight {
                        lamps: &env.map_lamps,
                        fog: map_fog,
                        own_fog: scene_fog.as_ref().and_then(effects::own_fog_params),
                        baked: env.map_light_intensity,
                    };
                    let eye = map::MapEye {
                        view: plan.mirror.map_or(0, |(index, _)| index + 1),
                        eye: plan.eye,
                        view_proj,
                        aspect,
                        screen: [width as f32, height as f32],
                        mask: plan.mirror.map(|(_, mask)| mask),
                    };
                    let frame = gpu.frame(&self.queue, pipes, &eye, main_camera, scene);
                    // The atlas is kept while nothing it shows has changed:
                    // the same cascades, sun, map objects and characters.
                    let key = casters_key.map(|c| {
                        use std::hash::Hasher;
                        let mut h = std::hash::DefaultHasher::new();
                        h.write_u64(c);
                        h.write_u64(gpu.sun_key(&frame));
                        h.write_u8(u8::from(charas));
                        h.finish()
                    });
                    let kept = key.is_some() && self.sun_drawn.get() == key;
                    self.sun_drawn.set(key);
                    if !kept {
                        gpu.shadow_pass(pipes, &mut encoder, &frame);
                    }
                    if charas && !kept {
                        // The characters cast into the sun's shadow too, so
                        // they shade the map where the sun reaches it.
                        let sun = gpu.sun_dir();
                        let set = &env.shadows;
                        gpu.cast_into_sun(&mut encoder, &frame, |pass, vp| {
                            let (depth_range, texel) = shadow::ortho_scales(vp, map::SHADOW_TILE);
                            let globals = Globals {
                                view_proj: vp.to_cols_array(),
                                light_dir: [sun[0], sun[1], sun[2], 0.0],
                                shadow: [
                                    shadow::caster_bias(set.bias, depth_range),
                                    1.0,
                                    0.0,
                                    shadow::caster_normal_bias(set.normal_bias, set.soft, [texel, texel]),
                                ],
                                ..base
                            };
                            pass.set_bind_group(0, &globals_group(self, globals, &self.white), &[]);
                            for c in &casters {
                                let Some(cull_back) = c.role.shadow_map else { continue };
                                // The atlas has the camera depth's format.
                                let key = CasterKey {
                                    depth_texture: true,
                                    cull_back,
                                    aicomi: false,
                                    cut: c.cut,
                                    mirrored: c.mirrored,
                                };
                                pass.set_pipeline(&self.pipelines[&pipelines::Key::Caster(key)]);
                                let b: &Batch = &batches[c.batch];
                                pass.set_vertex_buffer(0, b.vb.slice(..));
                                pass.set_index_buffer(b.ib.slice(..), wgpu::IndexFormat::Uint32);
                                pass.set_bind_group(1, &binds[c.bind], &[]);
                                pass.draw_indexed(c.first..c.first + c.count, 0, 0..1);
                            }
                        });
                    }
                    Some((pipes, gpu, frame))
                }
                _ => None,
            };
            // The lamps' shadows, once a frame, before any view reads them:
            // the map's casters and the characters from each lamp.
            if lamp_shadows && !lamps_drawn {
                lamps_drawn = true;
                if let Some((_, gpu, _)) = &map_frame {
                    gpu.write_lamp_tiles(&self.queue, &lamp_views);
                }
                let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                    label: Some("lamp shadows"),
                    color_attachments: &[],
                    depth_stencil_attachment: Some(wgpu::RenderPassDepthStencilAttachment {
                        view: &self.lamp_atlas,
                        depth_ops: Some(wgpu::Operations {
                            load: wgpu::LoadOp::Clear(1.0),
                            store: wgpu::StoreOp::Store,
                        }),
                        stencil_ops: None,
                    }),
                    timestamp_writes: None,
                    occlusion_query_set: None,
                    multiview_mask: None,
                }));
                let side = lamp_shadow::TILE;
                for (slot, lamp) in lamp_slots.iter().enumerate() {
                    let Some(lamp) = lamp else { continue };
                    for (face, &vp) in lamp_views[slot].iter().enumerate() {
                        let tile = lamp_shadow::tile(slot, face);
                        let [x, y] = lamp_shadow::origin(tile);
                        pass.set_viewport(x as f32, y as f32, side as f32, side as f32, 0.0, 1.0);
                        pass.set_scissor_rect(x, y, side, side);
                        if let Some((pipes, gpu, frame)) = &map_frame {
                            gpu.draw_lamp_casters(pipes, &mut pass, frame, tile, vp);
                        }
                        // The characters cast whichever view draws the
                        // atlas first: a mirror that leaves them out of its
                        // picture still sees their shadows.
                        let globals = Globals {
                            view_proj: vp.to_cols_array(),
                            light_dir: [-lamp.dir[0], -lamp.dir[1], -lamp.dir[2], 0.0],
                            // No light bias: the receivers step towards the
                            // lamp instead.
                            shadow: [0.0, 0.0, 0.0, 0.0],
                            ..base
                        };
                        pass.set_bind_group(
                            0,
                            &group_with(self, globals, &self.white, (&self.lamp_stand_in, &self.lamp_buf)),
                            &[],
                        );
                        for c in &casters {
                            let Some(cull_back) = c.role.shadow_map else { continue };
                            let key = CasterKey {
                                depth_texture: true,
                                cull_back,
                                aicomi: false,
                                cut: c.cut,
                                mirrored: c.mirrored,
                            };
                            pass.set_pipeline(&self.pipelines[&pipelines::Key::Caster(key)]);
                            let b: &Batch = &batches[c.batch];
                            pass.set_vertex_buffer(0, b.vb.slice(..));
                            pass.set_index_buffer(b.ib.slice(..), wgpu::IndexFormat::Uint32);
                            pass.set_bind_group(1, &binds[c.bind], &[]);
                            pass.draw_indexed(c.first..c.first + c.count, 0, 0..1);
                        }
                    }
                }
            }
            fn depth_pass(view: &wgpu::TextureView) -> wgpu::RenderPassDescriptor<'_> {
                wgpu::RenderPassDescriptor {
                    label: Some("shadow caster"),
                    color_attachments: &[],
                    depth_stencil_attachment: Some(wgpu::RenderPassDepthStencilAttachment {
                        view,
                        depth_ops: Some(wgpu::Operations {
                            load: wgpu::LoadOp::Clear(1.0),
                            store: wgpu::StoreOp::Store,
                        }),
                        stencil_ops: None,
                    }),
                    timestamp_writes: None,
                    occlusion_query_set: None,
                    multiview_mask: None,
                }
            }
            if !cast && depth_wanted && main {
                // Without shadows the depth texture is still drawn, as the
                // game's occlusion effect asks the camera for it.
                let group = globals_group(self, base, &self.white);
                let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&depth_pass(&depth_texture)));
                pass.set_bind_group(0, &group, &[]);
                draw(&mut pass, self, true);
                if let Some((pipes, gpu, frame)) = &map_frame {
                    gpu.draw_depth(pipes, &mut pass, frame);
                }
            }
            let shadow_map = if main {
                &mut self.shadow_map
            } else {
                &mut self.mirror_shadow_map
            };
            let mask = if cast {
                let attachment = wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING;

                // The light's shadow map: four cascades side by side.
                let set = &env.shadows;
                let side = shadow::atlas_size(
                    width,
                    height,
                    set.resolution,
                    set.max_resolution.min(self.device.limits().max_texture_dimension_2d),
                );
                let half = side / 2;
                let view = shadow::View {
                    eye: camera.eye,
                    forward: camera.forward(),
                    up: plan.eye.up,
                    fov_y_deg: camera.fov_y_deg,
                    aspect,
                };
                let ranges = shadow::cascade_ranges(set.camera_near, set.distance, set.cascade_splits);
                let light_view = shadow::light_view(light);
                // Close Fit: each cascade around the part of its view slice
                // that holds shadow receivers. A slice without any is not drawn.
                let bounds = shadow::receiver_bounds(&view, set, receivers.iter().copied());
                let cascades = ranges.map(|r| {
                    let hull = shadow::focused_hull(&view.slice_corners(r.0, r.1), light, bounds.as_ref()?);
                    shadow::fit_cascade(&hull, light_view, set.near_plane_offset, [half, half], true)
                });
                if shadow_map.as_ref().is_none_or(|(s, _)| *s != side) {
                    let map = self
                        .device
                        .create_texture(&wgpu::TextureDescriptor {
                            label: Some("shadow map"),
                            size: wgpu::Extent3d {
                                width: side,
                                height: side,
                                depth_or_array_layers: 1,
                            },
                            mip_level_count: 1,
                            sample_count: 1,
                            dimension: wgpu::TextureDimension::D2,
                            format: SHADOW_MAP_FORMAT,
                            usage: attachment,
                            view_formats: &[],
                        })
                        .create_view(&Default::default());
                    *shadow_map = Some((side, map));
                }
                let map = shadow_map.as_ref().expect("made above").1.clone();
                let groups = cascades.map(|c| {
                    let c = c?;
                    let globals = Globals {
                        view_proj: c.view_proj.to_cols_array(),
                        shadow: [
                            shadow::caster_bias(set.bias, c.depth_range),
                            1.0,
                            0.0,
                            shadow::caster_normal_bias(set.normal_bias, set.soft, c.texel),
                        ],
                        ..base
                    };
                    Some(globals_group(self, globals, &self.white))
                });
                {
                    let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&depth_pass(&map)));
                    for (i, group) in groups.iter().enumerate() {
                        let Some(group) = group else { continue };
                        let [ox, oy] = shadow::atlas_origin(i);
                        let h = half as f32;
                        pass.set_viewport(ox * side as f32, oy * side as f32, h, h, 0.0, 1.0);
                        pass.set_bind_group(0, group, &[]);
                        if charas {
                            draw(&mut pass, self, false);
                        }
                    }
                }

                // The camera's depth texture: the same pass, seen from the camera
                // and without the light's bias. The map's solid surfaces are in
                // it too.
                {
                    let group = globals_group(self, base, &self.white);
                    let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&depth_pass(&depth_texture)));
                    pass.set_bind_group(0, &group, &[]);
                    if charas {
                        draw(&mut pass, self, true);
                    }
                    if let Some((pipes, gpu, frame)) = &map_frame {
                        gpu.draw_depth(pipes, &mut pass, frame);
                    }
                }

                // Collect the shadows into the screen-sized mask.
                let uniform = ShadowUniform {
                    inv_view_proj: view_proj.inverse().to_cols_array(),
                    world_to_shadow: std::array::from_fn(|i| {
                        // A cascade that was not drawn has no matrix: its pixels
                        // compare against the nearest depth and stay lit.
                        cascades[i]
                            .map_or(Mat4::ZERO, |c| shadow::world_to_shadow(c.view_proj, i))
                            .to_cols_array()
                    }),
                    splits_near: ranges.map(|r| r.0),
                    splits_far: ranges.map(|r| r.1),
                    eye: [camera.eye.x, camera.eye.y, camera.eye.z, 1.0],
                    forward: view.forward.extend(0.0).to_array(),
                    params: [shadow::shadow_floor(set.strength), side as f32, 1.0 / side as f32, 0.0],
                };
                let uniform_buf = self.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                    label: Some("shadow mask"),
                    contents: bytemuck::bytes_of(&uniform),
                    usage: wgpu::BufferUsages::UNIFORM,
                });
                let group = self.device.create_bind_group(&wgpu::BindGroupDescriptor {
                    label: None,
                    layout: &self.mask_layout,
                    entries: &[
                        wgpu::BindGroupEntry {
                            binding: 0,
                            resource: uniform_buf.as_entire_binding(),
                        },
                        wgpu::BindGroupEntry {
                            binding: 1,
                            resource: wgpu::BindingResource::TextureView(&depth_texture),
                        },
                        wgpu::BindGroupEntry {
                            binding: 2,
                            resource: wgpu::BindingResource::TextureView(&map),
                        },
                        wgpu::BindGroupEntry {
                            binding: 3,
                            resource: wgpu::BindingResource::Sampler(&self.sampler_shadow),
                        },
                    ],
                });
                {
                    let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                        label: Some("shadow mask"),
                        color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                            view: &mask,
                            depth_slice: None,
                            resolve_target: None,
                            ops: wgpu::Operations {
                                load: wgpu::LoadOp::Clear(wgpu::Color::WHITE),
                                store: wgpu::StoreOp::Store,
                            },
                        })],
                        depth_stencil_attachment: None,
                        timestamp_writes: None,
                        occlusion_query_set: None,
                        multiview_mask: None,
                    }));
                    pass.set_pipeline(&self.mask_pipeline);
                    pass.set_bind_group(0, &group, &[]);
                    pass.draw(0..3, 0..1);
                }
                Some(mask)
            } else {
                None
            };
            // The shadow map of AiComi's materials, and its matrices.
            let ac_shadow = if ac_cast && charas {
                let set = &env.shadows.aicomi;
                // The lamps' tiles may double its height.
                let side = set.resolution.min(self.device.limits().max_texture_dimension_2d / 2);
                let half = side / 2;
                let view = shadow::View {
                    eye: camera.eye,
                    forward: camera.forward(),
                    up: plan.eye.up,
                    fov_y_deg: camera.fov_y_deg,
                    aspect,
                };
                let splits = if cast {
                    aicomi_shadow::splits(&view, light, set, half)
                } else {
                    [None; shadow::CASCADES]
                };
                // The lamps' tiles are below the cascades.
                let lamps = aicomi_shadow::lamp_tiles(&env.lamps, set, side, &sight);
                let size = [side, if lamps.tiles.is_empty() { side } else { side * 2 }];
                if self.ac_shadow_map.as_ref().is_none_or(|(s, _)| *s != size) {
                    let map = self
                        .device
                        .create_texture(&wgpu::TextureDescriptor {
                            label: Some("AiComi shadow map"),
                            size: wgpu::Extent3d {
                                width: size[0],
                                height: size[1],
                                depth_or_array_layers: 1,
                            },
                            mip_level_count: 1,
                            sample_count: 1,
                            dimension: wgpu::TextureDimension::D2,
                            format: SHADOW_MAP_FORMAT,
                            usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING,
                            view_formats: &[],
                        })
                        .create_view(&Default::default());
                    self.ac_shadow_map = Some((size, map));
                }
                let map = self.ac_shadow_map.as_ref().expect("made above").1.clone();
                let lamp_groups: Vec<_> = lamps
                    .tiles
                    .iter()
                    .map(|tile| {
                        let [x, y, z] = tile.light;
                        let globals = Globals {
                            view_proj: tile.view_proj.to_cols_array(),
                            light_dir: [x, y, z, if tile.punctual { 1.0 } else { 0.0 }],
                            shadow: [tile.bias[0], 0.0, 0.0, tile.bias[1]],
                            ..base
                        };
                        globals_group(self, globals, &self.white)
                    })
                    .collect();
                let groups = splits.map(|split| {
                    let cascade = split?.cascade;
                    let [along, inwards] = aicomi_shadow::caster_bias(set, cascade.texel[0]);
                    let globals = Globals {
                        view_proj: cascade.view_proj.to_cols_array(),
                        shadow: [along, 0.0, 0.0, inwards],
                        ..base
                    };
                    Some(globals_group(self, globals, &self.white))
                });
                {
                    let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&depth_pass(&map)));
                    for (i, group) in groups.iter().enumerate() {
                        let Some(group) = group else { continue };
                        let [ox, oy] = shadow::atlas_origin(i);
                        let h = half as f32;
                        pass.set_viewport(ox * side as f32, oy * side as f32, h, h, 0.0, 1.0);
                        pass.set_bind_group(0, group, &[]);
                        draw_into(&mut pass, self, false, true);
                    }
                    for (group, tile) in lamp_groups.iter().zip(&lamps.tiles) {
                        let [x, y] = tile.origin.map(|v| v as f32);
                        let s = lamps.side as f32;
                        pass.set_viewport(x, y, s, s, 0.0, 1.0);
                        pass.set_scissor_rect(tile.origin[0], tile.origin[1], lamps.side, lamps.side);
                        pass.set_bind_group(0, group, &[]);
                        draw_into(&mut pass, self, false, true);
                    }
                }
                let uniform = aicomi_shadow::uniform(&splits, &lamps, set, env.shadows.strength, size);
                let buffer = self.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                    label: Some("AiComi shadows"),
                    contents: bytemuck::bytes_of(&uniform),
                    usage: wgpu::BufferUsages::UNIFORM,
                });
                Some((map, buffer))
            } else {
                None
            };
            let main_globals = Globals {
                shadow: [0.0, 0.0, if mask.is_some() { 1.0 } else { 0.0 }, 0.0],
                lamp_info: [0.0, env.light_dim, 0.0, 0.0],
                ..base
            };
            let dim_of = |light: DrawLight| match light {
                DrawLight::Main => env.light_dim,
                DrawLight::Other(i) => env.other_lights.get(i).map_or(1.0, |o| o.dim),
                DrawLight::Dark => env.map_light_intensity,
            };
            let globals_bg = globals_group(self, main_globals, mask.as_ref().unwrap_or(&self.white));
            // The other lights, without shadows, and none at all: a mesh no
            // light reaches has the scene's ambient light alone.
            // A lighting binding for each light and set of lamps a mesh takes:
            // the other lights without shadows, none at all (the scene's
            // ambient light alone), and the lamps a mesh's groups let in.
            let light_globals = |light: DrawLight| -> Option<Globals> {
                match light {
                    DrawLight::Main => Some(main_globals),
                    DrawLight::Other(i) => env.other_lights.get(i).map(|o| {
                        let lit = Environment {
                            light_color: o.color,
                            light_intensity: o.intensity,
                            ..Environment::default()
                        };
                        let d = Vec3::from(o.dir).normalize_or_zero();
                        Globals {
                            light_dir: [d.x, d.y, d.z, 0.0],
                            light_color: light_color_global(&lit),
                            shadow: [0.0; 4],
                            ..main_globals
                        }
                    }),
                    DrawLight::Dark => Some(Globals {
                        light_color: [0.0; 4],
                        ..main_globals
                    }),
                }
            };
            // What is drawn after GlobalFog (the see-through queues) takes
            // Renkatsu's own fog in its shader, in a binding of its own.
            let own_fog = scene_fog.as_ref().and_then(effects::own_fog_params).filter(|_| main);
            let mut light_groups: HashMap<(DrawLight, u32, bool, bool), wgpu::BindGroup> = HashMap::new();
            for item in &items {
                let after = own_fog.is_some() && item.queue > shadow::LAST_SOLID_QUEUE;
                let key = (item.light, item.lamps, after, item.aicomi);
                if key == (DrawLight::Main, 0, false, false) || light_groups.contains_key(&key) {
                    continue;
                }
                let Some(mut globals) = light_globals(item.light) else {
                    continue;
                };
                let slots = if item.aicomi { MAX_LAMPS } else { lamp_shadow::SLOTS };
                (globals.lamps, globals.lamp_info) = lamp_rows(&env.lamps, item.lamps, slots);
                globals.lamp_info[1] = dim_of(item.light);
                if let (true, Some((color, numbers))) = (after, own_fog) {
                    globals.fog_color = color;
                    globals.fog_own = numbers;
                }
                let shadowed = matches!(item.light, DrawLight::Main | DrawLight::Dark);
                let view = if shadowed {
                    mask.as_ref().unwrap_or(&self.white)
                } else {
                    &self.white
                };
                let group = match &ac_shadow {
                    Some((map, buffer)) if item.aicomi => group_with(self, globals, view, (map, buffer)),
                    _ => globals_group(self, globals, view),
                };
                light_groups.insert(key, group);
            }
            // With screen effects the picture goes to a half-float target first.
            // A reflected view has none: the game's mirror camera is a bare
            // Camera, and the effects are components of the main one.
            let mut fx_gpu = (hdr && main).then(|| {
                self.effects
                    .take()
                    .unwrap_or_else(|| effects::Gpu::new(&self.device, COLOR_FORMAT, DEPTH_FORMAT, SAMPLES))
            });
            let shaft_divisor = fx_resolved
                .as_ref()
                .and_then(|fx| fx.shafts.as_ref())
                .map_or(2, |s| s.divisor);
            let hdr_views = fx_gpu
                .as_mut()
                .map(|gpu| gpu.hdr_targets(&self.device, width, height, SAMPLES, COLOR_FORMAT, shaft_divisor));
            if let (Some(gpu), Some(fx)) = (fx_gpu.as_mut(), &fx_resolved) {
                gpu.prepare_beautify(&self.device, fx, COLOR_FORMAT, [width, height]);
            }
            let fx_frame = fx_resolved.as_ref().filter(|_| main).map(|fx| effects::Frame {
                fx,
                width,
                height,
                fov_y_deg: camera.fov_y_deg,
                near,
                far,
                eye: camera.eye,
                forward: camera.forward(),
                focus: (camera.target - camera.eye).dot(camera.forward()),
                depth: &depth_texture,
                scene_depth: &depth_only,
                white: &self.white,
                lut: lut.as_ref(),
                tone_lut: tone_lut.as_ref(),
                own: own
                    .iter()
                    .zip(&own_luts)
                    .zip(self.own_targets.iter().flat_map(|t| &t.marks))
                    .map(|((o, lut), mask)| effects::Own {
                        colors: &o.colors,
                        lut: lut.as_ref(),
                        mask,
                    })
                    .collect(),
            });
            // A backdrop keeps the effects off the empty parts of the picture,
            // which the depth of the main pass tells.
            // So does where the characters with colours of their own show.
            let keep_depth = main && (env.effects.as_ref().is_some_and(|fx| fx.backdrop.is_some()) || !own.is_empty());
            // The game's occlusion effect multiplies the picture after the
            // solid queues (CameraEvent.BeforeImageEffectsOpaque).
            let occlusion = match (&fx_gpu, &fx_frame) {
                (Some(gpu), Some(frame)) => gpu.occlusion(&self.device, &mut encoder, frame),
                _ => None,
            };
            // GlobalFog comes after it and the sky ([ImageEffectOpaque]).
            let fog = match (&fx_gpu, &fx_frame) {
                (Some(gpu), Some(frame)) => gpu.fog(&self.device, frame),
                _ => None,
            };
            let solid_steps = steps
                .iter()
                .take_while(|s| items[s.item].queue <= shadow::LAST_SOLID_QUEUE)
                .count();
            let (color_view, resolve_view) = match (&plan.color, &hdr_views) {
                (Some((msaa, resolved)), _) => (msaa, resolved),
                (None, Some((msaa, resolved))) => (msaa, resolved),
                (None, None) => (&msaa, target_view),
            };
            // Behind a map is its own background, already linear.
            let clear = match &map_frame {
                Some((_, gpu, _)) => {
                    let [r, g, b] = gpu.background().map(f64::from);
                    wgpu::Color { r, g, b, a: 1.0 }
                }
                None => wgpu::Color {
                    r: srgb_to_linear(background[0]),
                    g: srgb_to_linear(background[1]),
                    b: srgb_to_linear(background[2]),
                    a: background[3],
                },
            };
            if main {
                self.mark(&mut encoder, Mark::Shadowed);
            }
            {
                let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                    label: Some("main"),
                    color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                        view: color_view,
                        depth_slice: None,
                        resolve_target: Some(resolve_view),
                        ops: wgpu::Operations {
                            load: wgpu::LoadOp::Clear(clear),
                            store: wgpu::StoreOp::Store,
                        },
                    })],
                    depth_stencil_attachment: Some(wgpu::RenderPassDepthStencilAttachment {
                        view: &depth,
                        depth_ops: Some(wgpu::Operations {
                            load: wgpu::LoadOp::Clear(1.0),
                            store: if keep_depth {
                                wgpu::StoreOp::Store
                            } else {
                                wgpu::StoreOp::Discard
                            },
                        }),
                        stencil_ops: Some(wgpu::Operations {
                            load: wgpu::LoadOp::Clear(0),
                            store: wgpu::StoreOp::Discard,
                        }),
                    }),
                    timestamp_writes: None,
                    occlusion_query_set: None,
                    multiview_mask: None,
                }));
                // The map's solid surfaces and its sky come first, its blended
                // ones after the characters'.
                if let Some((pipes, gpu, frame)) = &map_frame {
                    gpu.draw_solid(pipes, map_target, &mut pass, frame);
                }
                pass.set_bind_group(0, &globals_bg, &[]);
                let mut current = None;
                let occlude = |pass: &mut crate::pass::Pass| {
                    for (pipeline, group) in [&occlusion, &fog].into_iter().flatten() {
                        pass.set_pipeline(pipeline);
                        pass.set_bind_group(0, group, &[]);
                        pass.draw(0..3, 0..1);
                        pass.set_bind_group(0, &globals_bg, &[]);
                    }
                };
                for (i, step) in steps.iter().enumerate().filter(|_| charas) {
                    if i == solid_steps {
                        occlude(&mut pass);
                        current = None;
                    }
                    let item = &items[step.item];
                    let key = match step.pass {
                        Pass::Outline => item.outline_key,
                        Pass::Surface => item.surface_key,
                        Pass::Depth => PipelineKey::prepass(hdr, covered).mirrored(item.surface_key.mirrored),
                    };
                    if current != Some(key) {
                        pass.set_pipeline(&self.pipelines[&pipelines::Key::Draw(key)]);
                        current = Some(key);
                    }
                    pass.set_stencil_reference(item.stencil_ref);
                    let after = own_fog.is_some() && item.queue > shadow::LAST_SOLID_QUEUE;
                    let group = light_groups.get(&(item.light, item.lamps, after, item.aicomi));
                    pass.set_bind_group(0, group.unwrap_or(&globals_bg), &[]);
                    let b = &batches[item.batch];
                    pass.set_vertex_buffer(0, b.vb.slice(..));
                    pass.set_index_buffer(b.ib.slice(..), wgpu::IndexFormat::Uint32);
                    pass.set_bind_group(1, &binds[item.bind], &[]);
                    pass.draw_indexed(item.first..item.first + item.count, 0, 0..1);
                }
                if solid_steps == steps.len() {
                    occlude(&mut pass);
                }
                if let Some((pipes, gpu, frame)) = &map_frame {
                    gpu.draw_blended(pipes, map_target, &mut pass, frame);
                }
            }
            // Where those characters show: their meshes once more over the
            // picture's depth, samples and all, so that edges blend.
            for (o, mark) in own.iter().zip(self.own_targets.iter().flat_map(|t| &t.marks)) {
                let Some(targets) = self.own_targets.as_ref().filter(|_| main && charas) else {
                    break;
                };
                let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                    label: Some("own colours' marks"),
                    color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                        view: &targets.msaa,
                        depth_slice: None,
                        resolve_target: Some(mark),
                        ops: wgpu::Operations {
                            load: wgpu::LoadOp::Clear(wgpu::Color::TRANSPARENT),
                            store: wgpu::StoreOp::Discard,
                        },
                    })],
                    depth_stencil_attachment: Some(wgpu::RenderPassDepthStencilAttachment {
                        view: &depth,
                        depth_ops: None,
                        stencil_ops: None,
                    }),
                    timestamp_writes: None,
                    occlusion_query_set: None,
                    multiview_mask: None,
                }));
                for step in &steps {
                    let item = &items[step.item];
                    let key = match step.pass {
                        Pass::Outline => item.outline_key,
                        Pass::Surface => item.surface_key,
                        Pass::Depth => PipelineKey::prepass(hdr, covered).mirrored(item.surface_key.mirrored),
                    };
                    let Some(key) = key.marking(o.draws.contains(&item.draw)) else {
                        continue;
                    };
                    pass.set_pipeline(&self.pipelines[&pipelines::Key::Draw(key)]);
                    let after = own_fog.is_some() && item.queue > shadow::LAST_SOLID_QUEUE;
                    let group = light_groups.get(&(item.light, item.lamps, after, item.aicomi));
                    pass.set_bind_group(0, group.unwrap_or(&globals_bg), &[]);
                    let b = &batches[item.batch];
                    pass.set_vertex_buffer(0, b.vb.slice(..));
                    pass.set_index_buffer(b.ib.slice(..), wgpu::IndexFormat::Uint32);
                    pass.set_bind_group(1, &binds[item.bind], &[]);
                    pass.draw_indexed(item.first..item.first + item.count, 0, 0..1);
                }
            }
            if main {
                self.mark(&mut encoder, Mark::Drawn);
            }
            if let (Some(gpu), Some(frame)) = (&fx_gpu, &fx_frame) {
                gpu.finish(&self.device, &mut encoder, frame, COLOR_FORMAT, target_view);
            }
            // The selection's outline, over the finished picture: the outlined
            // meshes' depth alone, then the pixels around it. A mesh without a
            // depth pass of its own is drawn as solid, culled at the back.
            let outlines = |h: &&highlight::Highlight| {
                !h.draws.is_empty() || !h.map_objects.is_empty() || !h.map_copies.is_empty()
            };
            if let Some(h) = env.highlight.as_ref().filter(|h| main && outlines(h)) {
                self.highlight_frame = frame;
                let targets = self.targets.as_ref().expect("made above");
                {
                    let group = globals_group(self, base, &self.white);
                    let mut pass = crate::pass::Pass::new(encoder.begin_render_pass(&depth_pass(&targets.highlight)));
                    pass.set_bind_group(0, &group, &[]);
                    for c in casters.iter().filter(|c| h.draws.contains(&c.draw)) {
                        let key = CasterKey {
                            depth_texture: true,
                            cull_back: c.role.depth.unwrap_or(true),
                            aicomi: false,
                            cut: 0,
                            mirrored: c.mirrored,
                        };
                        pass.set_pipeline(&self.pipelines[&pipelines::Key::Caster(key)]);
                        let b: &Batch = &batches[c.batch];
                        pass.set_vertex_buffer(0, b.vb.slice(..));
                        pass.set_index_buffer(b.ib.slice(..), wgpu::IndexFormat::Uint32);
                        pass.set_bind_group(1, &binds[c.bind], &[]);
                        pass.draw_indexed(c.first..c.first + c.count, 0, 0..1);
                    }
                    // The map's outlined pieces, with its own depth view.
                    if let Some((pipes, gpu, frame)) = &map_frame {
                        gpu.draw_highlight(pipes, &mut pass, frame, &h.map_objects, &h.map_copies);
                    }
                }
                let outline = self
                    .highlight
                    .get_or_insert_with(|| highlight::Pass::new(&self.device, COLOR_FORMAT));
                let targets = self.targets.as_ref().expect("made above");
                outline.paint(&self.device, &mut encoder, &targets.highlight, target_view, h);
            }
            drop(occlusion);
            drop(fog);
            if fx_gpu.is_some() {
                self.effects = fx_gpu;
            }
        }
        self.mark(&mut encoder, Mark::Done);
        Ok(encoder)
    }

    /// Makes the targets of `count` sets of marks when the frame has any
    /// and they are not there yet.
    fn make_own_targets(&mut self, width: u32, height: u32, count: usize) {
        let kept = |t: &OwnTargets| t.size == [width, height] && t.marks.len() >= count;
        if count == 0 || self.own_targets.as_ref().is_some_and(kept) {
            return;
        }
        let make = |samples, usage| {
            self.device
                .create_texture(&wgpu::TextureDescriptor {
                    label: Some("own colours"),
                    size: wgpu::Extent3d {
                        width,
                        height,
                        depth_or_array_layers: 1,
                    },
                    mip_level_count: 1,
                    sample_count: samples,
                    dimension: wgpu::TextureDimension::D2,
                    format: OWN_FORMAT,
                    usage,
                    view_formats: &[],
                })
                .create_view(&Default::default())
        };
        let attachment = wgpu::TextureUsages::RENDER_ATTACHMENT;
        self.own_targets = Some(OwnTargets {
            size: [width, height],
            msaa: make(SAMPLES, attachment),
            marks: (0..count)
                .map(|_| make(1, attachment | wgpu::TextureUsages::TEXTURE_BINDING))
                .collect(),
        });
    }

    fn mark(&self, encoder: &mut wgpu::CommandEncoder, at: Mark) {
        if let Some(timer) = &self.timer {
            timer.mark(encoder, at);
        }
    }

    /// The colour, depth, camera depth and shadow mask targets of a frame.
    fn make_targets(&self, width: u32, height: u32) -> Targets {
        let make = |format, samples, usage| {
            self.device
                .create_texture(&wgpu::TextureDescriptor {
                    label: None,
                    size: wgpu::Extent3d {
                        width,
                        height,
                        depth_or_array_layers: 1,
                    },
                    mip_level_count: 1,
                    sample_count: samples,
                    dimension: wgpu::TextureDimension::D2,
                    format,
                    usage,
                    view_formats: &[],
                })
                .create_view(&Default::default())
        };
        let attachment = wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING;
        let depth = self.device.create_texture(&wgpu::TextureDescriptor {
            label: Some("depth"),
            size: wgpu::Extent3d {
                width,
                height,
                depth_or_array_layers: 1,
            },
            mip_level_count: 1,
            sample_count: SAMPLES,
            dimension: wgpu::TextureDimension::D2,
            format: DEPTH_FORMAT,
            usage: attachment,
            view_formats: &[],
        });
        Targets {
            size: [width, height],
            msaa: make(COLOR_FORMAT, SAMPLES, wgpu::TextureUsages::RENDER_ATTACHMENT),
            depth: depth.create_view(&Default::default()),
            depth_only: depth.create_view(&wgpu::TextureViewDescriptor {
                aspect: wgpu::TextureAspect::DepthOnly,
                ..Default::default()
            }),
            depth_texture: make(DEPTH_TEXTURE_FORMAT, 1, attachment),
            mask: make(MASK_FORMAT, 1, attachment),
            highlight: make(DEPTH_TEXTURE_FORMAT, 1, attachment),
        }
    }

    /// Runs the frames that wait for a character's cloth on the GPU
    /// (`drape`), and says how many they were. Drawing does this for the
    /// cloth it draws; call it for cloth that moves on while nothing is
    /// drawn.
    pub fn run_drape(&mut self, live: &Arc<rk_chara::physics::drape::Live>) -> usize {
        let frames = live.take();
        let from = Arc::as_ptr(live) as usize;
        let passes = self
            .drape_passes
            .get_or_insert_with(|| drape::Pipelines::new(&self.device));
        let draped = self.drapes.entry(from).or_insert_with(|| Draped {
            live: live.clone(),
            gpu: drape::Gpu::new(&self.device, passes, &live.setup),
        });
        for frame in &frames {
            draped.gpu.run(&self.device, &self.queue, passes, &live.setup, frame);
        }
        frames.len()
    }

    /// A character's cloth as the GPU has it after the frames that
    /// wait: each point's place with how much it is pressed, and its
    /// speed. Waits for the GPU; for measurements, not for drawing.
    pub fn drape_state(&mut self, live: &Arc<rk_chara::physics::drape::Live>) -> Result<drape::Cloth> {
        self.run_drape(live);
        let draped = &self.drapes[&(Arc::as_ptr(live) as usize)];
        draped.gpu.read(&self.device, &self.queue)
    }

    /// What one frame of a character's cloth costs: runs its last
    /// frame again `times` times with the body still, cut into
    /// `substeps` (0 for as many as it had), and waits for the GPU.
    /// Gives the milliseconds per frame by the clock, the substeps and
    /// the map triangles the frame had. The cloth is not the same after.
    pub fn time_drape(
        &mut self,
        live: &Arc<rk_chara::physics::drape::Live>,
        substeps: u32,
        times: u32,
    ) -> Result<(f64, u32, usize)> {
        self.run_drape(live);
        self.device.poll(wgpu::PollType::wait_indefinitely())?;
        let from = Arc::as_ptr(live) as usize;
        let (Some(passes), Some(draped)) = (&self.drape_passes, self.drapes.get_mut(&from)) else {
            return Ok((0.0, 0, 0));
        };
        let Some(frame) = draped.gpu.still(&live.setup, substeps) else {
            return Ok((0.0, 0, 0));
        };
        // In ten runs, the first to warm up and the middle of the rest: a
        // card that was idle takes a while to reach its speed.
        const RUNS: u32 = 10;
        let each = times.div_ceil(RUNS).max(1);
        let mut runs = Vec::new();
        for _ in 0..RUNS {
            let start = std::time::Instant::now();
            for _ in 0..each {
                draped.gpu.run(&self.device, &self.queue, passes, &live.setup, &frame);
            }
            self.device.poll(wgpu::PollType::wait_indefinitely())?;
            runs.push(start.elapsed().as_secs_f64() * 1000.0 / f64::from(each));
        }
        Ok((
            timer::median(runs.split_off(1)),
            frame.substeps,
            frame.map.as_ref().map_or(0, |m| m.len()),
        ))
    }

    /// What drawing a frame costs: draws it over and over and takes the
    /// middle of `times` frames, after as many to warm up. The cloth on
    /// the GPU stands meanwhile, see `time_drape`. None on a card without
    /// clocks.
    #[allow(clippy::too_many_arguments)]
    pub fn time_frame(
        &mut self,
        draws: &[DrawMesh],
        camera: &Camera,
        env: &Environment,
        width: u32,
        height: u32,
        background: [f64; 4],
        times: u32,
    ) -> Result<Option<FrameTime>> {
        let target = self.device.create_texture(&wgpu::TextureDescriptor {
            label: Some("timed frame"),
            size: wgpu::Extent3d {
                width,
                height,
                depth_or_array_layers: 1,
            },
            mip_level_count: 1,
            sample_count: 1,
            dimension: wgpu::TextureDimension::D2,
            format: COLOR_FORMAT,
            usage: wgpu::TextureUsages::RENDER_ATTACHMENT,
            view_formats: &[],
        });
        let Some(timer) = timer::Timer::new(&self.device, times) else {
            return Ok(None);
        };
        let times = timer.frames();
        let mut cpu = Vec::with_capacity(times as usize);
        for _ in 0..times {
            self.render_to(&target, draws, camera, env, background)?;
        }
        self.device.poll(wgpu::PollType::wait_indefinitely())?;
        self.timer = Some(timer);
        for frame in 0..times {
            if let Some(timer) = &mut self.timer {
                timer.frame = frame;
            }
            let start = std::time::Instant::now();
            self.render_to(&target, draws, camera, env, background)?;
            cpu.push(start.elapsed().as_secs_f64() * 1000.0);
        }
        let timer = self.timer.take().expect("set above");
        timer.read(&self.device, &self.queue, cpu).map(Some)
    }

    /// Renders posed meshes to an RGBA8 image, top row first.
    pub fn render(
        &mut self,
        draws: &[DrawMesh],
        camera: &Camera,
        env: &Environment,
        width: u32,
        height: u32,
        background: [f64; 4],
    ) -> Result<Vec<u8>> {
        let size = wgpu::Extent3d {
            width,
            height,
            depth_or_array_layers: 1,
        };
        let target = self.device.create_texture(&wgpu::TextureDescriptor {
            label: Some("render target"),
            size,
            mip_level_count: 1,
            sample_count: 1,
            dimension: wgpu::TextureDimension::D2,
            format: COLOR_FORMAT,
            usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::COPY_SRC,
            view_formats: &[],
        });
        let target_view = target.create_view(&Default::default());
        let mut encoder = self.encode(&target_view, draws, camera, env, width, height, background)?;
        // Read back, honouring the row alignment wgpu requires.
        let row = width * 4;
        let padded = row.div_ceil(wgpu::COPY_BYTES_PER_ROW_ALIGNMENT) * wgpu::COPY_BYTES_PER_ROW_ALIGNMENT;
        let buffer = self.device.create_buffer(&wgpu::BufferDescriptor {
            label: Some("readback"),
            size: (padded * height) as u64,
            usage: wgpu::BufferUsages::COPY_DST | wgpu::BufferUsages::MAP_READ,
            mapped_at_creation: false,
        });
        encoder.copy_texture_to_buffer(
            wgpu::TexelCopyTextureInfo {
                texture: &target,
                mip_level: 0,
                origin: wgpu::Origin3d::ZERO,
                aspect: wgpu::TextureAspect::All,
            },
            wgpu::TexelCopyBufferInfo {
                buffer: &buffer,
                layout: wgpu::TexelCopyBufferLayout {
                    offset: 0,
                    bytes_per_row: Some(padded),
                    rows_per_image: Some(height),
                },
            },
            size,
        );
        self.queue.submit([encoder.finish()]);
        let slice = buffer.slice(..);
        let (tx, rx) = std::sync::mpsc::channel();
        slice.map_async(wgpu::MapMode::Read, move |r| drop(tx.send(r)));
        self.device.poll(wgpu::PollType::wait_indefinitely())?;
        rx.recv()??;
        let data = slice.get_mapped_range()?;
        let mut out = Vec::with_capacity((row * height) as usize);
        for y in 0..height {
            let start = (y * padded) as usize;
            out.extend_from_slice(&data[start..start + row as usize]);
        }
        Ok(out)
    }

    /// Draws posed meshes into `target`, which must be an RGBA8 sRGB
    /// texture made for rendering to, and submits the work without waiting
    /// for it: the editor's viewport draws this way every frame.
    pub fn render_to(
        &mut self,
        target: &wgpu::Texture,
        draws: &[DrawMesh],
        camera: &Camera,
        env: &Environment,
        background: [f64; 4],
    ) -> Result<()> {
        let size = target.size();
        let view = target.create_view(&Default::default());
        let encoder = self.encode(&view, draws, camera, env, size.width, size.height, background)?;
        self.queue.submit([encoder.finish()]);
        Ok(())
    }

    /// The camera's depth texture of the last frame drawn, of the frame's
    /// size and one sample a pixel: the depth of what the shaders' depth
    /// passes draw, as the game's camera has it. It holds that frame only
    /// when the frame cast shadows, had occlusion or asked for it with
    /// `Environment::camera_depth`.
    pub fn camera_depth(&self) -> Option<&wgpu::TextureView> {
        self.targets.as_ref().map(|t| &t.depth_texture)
    }

    /// Draws ghosts of the last frame's meshes into `layer`, a texture of
    /// `ghost::LAYER_FORMAT` and of that frame's size for an editor to lay
    /// over its picture: each ghost one see-through tint, the first lowest,
    /// behind what the frame's camera depth holds and left out where the
    /// frame's highlighted meshes show. The frame must have drawn its camera
    /// depth (`Environment::camera_depth`); its picture is not touched.
    /// Returns false when no frame of that size was drawn.
    pub fn paint_ghosts(
        &mut self,
        layer: &wgpu::TextureView,
        size: [u32; 2],
        view_proj: Mat4,
        ghosts: &[ghost::Ghost],
    ) -> bool {
        let Some(targets) = self.targets.as_ref().filter(|t| t.size == size) else {
            return false;
        };
        // A frame that highlighted nothing left an older frame's depth.
        if self.highlight_frame != self.frame {
            let mut encoder = self.device.create_command_encoder(&Default::default());
            encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                label: Some("ghost own depth"),
                color_attachments: &[],
                depth_stencil_attachment: Some(wgpu::RenderPassDepthStencilAttachment {
                    view: &targets.highlight,
                    depth_ops: Some(wgpu::Operations {
                        load: wgpu::LoadOp::Clear(1.0),
                        store: wgpu::StoreOp::Store,
                    }),
                    stencil_ops: None,
                }),
                timestamp_writes: None,
                occlusion_query_set: None,
                multiview_mask: None,
            });
            self.queue.submit([encoder.finish()]);
            self.highlight_frame = self.frame;
        }
        let pass = self.ghosts.get_or_insert_with(|| ghost::Pass::new(&self.device));
        pass.paint(
            &self.device,
            &self.queue,
            &self.meshes,
            layer,
            size,
            view_proj,
            &targets.depth_texture,
            &targets.highlight,
            ghosts,
        );
        true
    }

    /// Lets go of what the ghosts kept on the GPU.
    pub fn forget_ghosts(&mut self) {
        self.ghosts = None;
    }

    /// Whether the device draws block-compressed (BC1 to BC7) textures.
    pub fn supports_bc(&self) -> bool {
        self.device.features().contains(wgpu::Features::TEXTURE_COMPRESSION_BC)
    }

    /// The format `render_to` expects its target in.
    pub const TARGET_FORMAT: wgpu::TextureFormat = COLOR_FORMAT;
}

/// Bounding box of posed meshes.
pub fn bounds(draws: &[DrawMesh]) -> (Vec3, Vec3) {
    let mut min = Vec3::splat(f32::MAX);
    let mut max = Vec3::splat(f32::MIN);
    for d in draws {
        // A mesh that only casts shadows is not part of the picture.
        if d.renderer.cast_shadows == ShadowCasting::ShadowsOnly {
            continue;
        }
        for p in d.positions() {
            let p = Vec3::from(p);
            if p.is_finite() {
                min = min.min(p);
                max = max.max(p);
            }
        }
    }
    if min.x > max.x {
        return (Vec3::ZERO, Vec3::ONE);
    }
    (min, max)
}

/// Decodes a PNG to RGBA8, top row first.
pub fn load_png(bytes: &[u8]) -> Result<(u32, u32, Vec<u8>)> {
    let mut dec = png::Decoder::new(bytes);
    dec.set_transformations(png::Transformations::EXPAND | png::Transformations::STRIP_16);
    let mut reader = dec.read_info()?;
    let mut buf = vec![0; reader.output_buffer_size()];
    let info = reader.next_frame(&mut buf)?;
    buf.truncate(info.buffer_size());
    let rgba = match info.color_type {
        png::ColorType::Rgba => buf,
        png::ColorType::Rgb => buf.chunks_exact(3).flat_map(|c| [c[0], c[1], c[2], 255]).collect(),
        png::ColorType::Grayscale => buf.iter().flat_map(|g| [*g, *g, *g, 255]).collect(),
        png::ColorType::GrayscaleAlpha => buf.chunks_exact(2).flat_map(|c| [c[0], c[0], c[0], c[1]]).collect(),
        png::ColorType::Indexed => return Err(anyhow!("indexed PNG was not expanded")),
    };
    Ok((info.width, info.height, rgba))
}

pub fn save_png(path: &std::path::Path, width: u32, height: u32, rgba: &[u8]) -> Result<()> {
    let file = std::io::BufWriter::new(std::fs::File::create(path)?);
    let mut enc = png::Encoder::new(file, width, height);
    enc.set_color(png::ColorType::Rgba);
    enc.set_depth(png::BitDepth::Eight);
    enc.write_header()?.write_image_data(rgba)?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lamps_are_handed_over_as_their_masks_say() {
        let lamp = |x: f32| Lamp {
            at: Some([x, 1.0, 0.0]),
            dir: [0.0, 0.0, 1.0],
            color: [1.0, 0.5, 0.0],
            intensity: 2.0,
            range: 3.0,
            spot_angle: None,
            falloff: Falloff::Range,
            shadow: None,
        };
        let spot = Lamp {
            spot_angle: Some(60.0),
            ..lamp(2.0)
        };
        let lamps = [lamp(0.0), lamp(1.0), spot];
        // The first and the third.
        let (rows, info) = lamp_rows(&lamps, 0b101, lamp_shadow::SLOTS);
        assert_eq!(info[0], 2.0);
        assert_eq!(rows[0], [0.0, 1.0, 0.0, 1.0]);
        assert_eq!(rows[3], [2.0, 1.0, 0.0, 1.0]);
        // Colour linear times intensity, the range beside it.
        assert_eq!((rows[1][0], rows[1][2], rows[1][3]), (2.0, 0.0, 3.0));
        // A point lamp has no cone; a spot's half angle as its cosine.
        assert_eq!(rows[2][3], -1.0);
        assert!((rows[5][3] - 30f32.to_radians().cos()).abs() < 1e-6);
        // None, and never more than the shader takes.
        assert_eq!(lamp_rows(&lamps, 0, 0).1[0], 0.0);
        let many = vec![lamp(0.0); 12];
        assert_eq!(lamp_rows(&many, u32::MAX, 0).1[0], MAX_LAMPS as f32);
    }

    #[test]
    fn a_white_light_is_its_intensity_and_a_coloured_one_is_linear() {
        let env = |color: [f32; 3]| Environment {
            light_intensity: 0.85,
            light_color: color,
            ..Environment::default()
        };
        assert_eq!(light_color_global(&env([1.0; 3])), [0.85, 0.85, 0.85, 1.0]);
        let [r, g, b, _] = light_color_global(&env([1.0, 0.5, 0.0]));
        assert_eq!((r, b), (0.85, 0.0));
        // Half of sRGB is about a fifth in linear light.
        assert!((g / 0.85 - 0.214).abs() < 0.001, "{g}");
    }

    /// The module every pipeline but AiComi's is made from.
    fn shared_source() -> String {
        format!("{TOON_WGSL}{}", aicomi::STUB_WGSL)
    }

    #[test]
    fn aicomi_shaders_are_valid_wgsl() {
        let own = (aicomi::FIRST..aicomi::FIRST + 32).map(|id| (id, 0));
        let koikatsu = [96, 98, 99, 101, 102].map(|id| (0, id));
        for id in own.chain(koikatsu) {
            let Some(text) = module_source(id) else {
                assert_eq!(id.1, 0, "{id:?}");
                continue;
            };
            let module = wgpu::naga::front::wgsl::parse_str(&text).unwrap_or_else(|e| panic!("shader {id:?}: {e}"));
            wgpu::naga::valid::Validator::new(
                wgpu::naga::valid::ValidationFlags::all(),
                wgpu::naga::valid::Capabilities::empty(),
            )
            .validate(&module)
            .unwrap_or_else(|e| panic!("shader {id:?}: {e:?}"));
        }
    }

    #[test]
    fn shader_is_valid_wgsl() {
        let module = wgpu::naga::front::wgsl::parse_str(&shared_source()).expect("toon.wgsl parses");
        wgpu::naga::valid::Validator::new(
            wgpu::naga::valid::ValidationFlags::all(),
            wgpu::naga::valid::Capabilities::empty(),
        )
        .validate(&module)
        .expect("toon.wgsl validates");
    }

    #[test]
    fn alpha_to_coverage_picks_its_programs() {
        let drawn = |outline, covered| PipelineKey {
            outline,
            blend: Blend::Off,
            zwrite: true,
            stencil: Stencil::None,
            hdr: false,
            depth_only: false,
            nearer: false,
            covered,
            ac: 0,
            arp: 0,
            mirrored: false,
            mark: Shown::No,
            solved: false,
            wet: false,
        };
        for covered in [false, true] {
            for key in [
                drawn(false, covered),
                drawn(true, covered),
                PipelineKey::prepass(false, covered),
            ] {
                let (_, fs, constants) = key.entry_points();
                assert_eq!(fs.ends_with("_covered"), covered, "{key:?}");
                let on: Vec<_> = constants.iter().filter(|(_, on)| *on == 1.0).collect();
                assert_eq!(
                    on,
                    if covered {
                        vec![&("ALPHA_TO_COVERAGE", 1.0)]
                    } else {
                        vec![]
                    }
                );
            }
        }
        // Only the outline of solved cloth looks at which way its faces turn.
        for covered in [false, true] {
            for (outline, solved) in [(false, false), (true, false), (true, true)] {
                let key = PipelineKey {
                    solved,
                    ..drawn(outline, covered)
                };
                let looks = key
                    .entry_points()
                    .2
                    .iter()
                    .any(|(name, on)| *name == "SOLVED_CLOTH" && *on == 1.0);
                assert_eq!(looks, solved, "{key:?}");
            }
        }
        // The option off keeps the programs the picture was always drawn with.
        assert_eq!(drawn(false, false).entry_points().1, "fs_main");
        assert_eq!(drawn(true, false).entry_points().1, "fs_outline");
    }

    #[test]
    fn shader_is_valid_with_alpha_to_coverage() {
        let module = wgpu::naga::front::wgsl::parse_str(&shared_source()).expect("toon.wgsl parses");
        let info = wgpu::naga::valid::Validator::new(
            wgpu::naga::valid::ValidationFlags::all(),
            wgpu::naga::valid::Capabilities::empty(),
        )
        .validate(&module)
        .expect("toon.wgsl validates");
        for (fs, solved) in [
            ("fs_main_covered", false),
            ("fs_outline_covered", false),
            ("fs_outline_covered", true),
        ] {
            let key = PipelineKey {
                outline: solved,
                solved,
                ..PipelineKey::prepass(false, true)
            };
            let constants = key.entry_points().2;
            let constants = constants.iter().map(|(k, v)| (k.to_string(), *v)).collect();
            wgpu::naga::back::pipeline_constants::process_overrides(
                &module,
                &info,
                Some((wgpu::naga::ShaderStage::Fragment, fs)),
                &constants,
            )
            .unwrap_or_else(|e| panic!("{fs} with alpha to coverage: {e}"));
        }
    }

    #[test]
    fn shadow_shader_is_valid_wgsl() {
        let module = wgpu::naga::front::wgsl::parse_str(include_str!("shadow.wgsl")).expect("shadow.wgsl parses");
        wgpu::naga::valid::Validator::new(
            wgpu::naga::valid::ValidationFlags::all(),
            wgpu::naga::valid::Capabilities::empty(),
        )
        .validate(&module)
        .expect("shadow.wgsl validates");
    }

    #[test]
    fn ghost_shader_is_valid_wgsl() {
        let module = wgpu::naga::front::wgsl::parse_str(include_str!("ghost.wgsl")).expect("ghost.wgsl parses");
        wgpu::naga::valid::Validator::new(
            wgpu::naga::valid::ValidationFlags::all(),
            wgpu::naga::valid::Capabilities::empty(),
        )
        .validate(&module)
        .expect("ghost.wgsl validates");
    }

    #[test]
    fn skin_shader_is_valid_wgsl_and_matches_the_vertex_layout() {
        let module = wgpu::naga::front::wgsl::parse_str(include_str!("skin.wgsl")).expect("skin.wgsl parses");
        wgpu::naga::valid::Validator::new(
            wgpu::naga::valid::ValidationFlags::all(),
            wgpu::naga::valid::Capabilities::empty(),
        )
        .validate(&module)
        .expect("skin.wgsl validates");
        // The shader writes into the vertex buffer by float offsets.
        let floats = |bytes: usize| bytes / 4;
        assert_eq!(floats(std::mem::size_of::<Vertex>()), 22);
        assert_eq!(floats(std::mem::offset_of!(Vertex, normal)), 3);
        assert_eq!(floats(std::mem::offset_of!(Vertex, tangent)), 18);
        let header = module.types.iter().find_map(|(_, t)| match t.inner {
            wgpu::naga::TypeInner::Struct { span, .. } if t.name.as_deref() == Some("Header") => Some(span),
            _ => None,
        });
        assert_eq!(header, Some(std::mem::size_of::<SkinHeader>() as u32));
        assert_eq!(std::mem::size_of::<SkinBone>(), 80);
    }

    #[test]
    fn extra_materials_draw_the_last_submesh() {
        let all = |_: usize| false;
        assert_eq!(submesh_materials(2, 1, all), vec![(0, 0), (1, 1)]);
        assert_eq!(submesh_materials(1, 2, all), vec![(0, 0), (0, 1)]);
        assert_eq!(submesh_materials(2, 4, all), vec![(0, 0), (1, 1), (1, 2), (1, 3)]);
        assert!(submesh_materials(0, 3, all).is_empty());
    }

    #[test]
    fn null_material_slots_are_not_drawn() {
        // p_o_top_jacket04: one submesh, materials [cf_m_top_jacket04, null].
        assert_eq!(submesh_materials(1, 2, |i| i == 1), vec![(0, 0)]);
        // The slots after a null one keep their index and submesh.
        assert_eq!(submesh_materials(2, 3, |i| i == 0), vec![(1, 1), (1, 2)]);
    }

    #[test]
    fn passes_blend_with_their_factors() {
        use wgpu::BlendFactor::{One, OneMinusSrcAlpha, SrcAlpha};
        assert_eq!(blend_state(Blend::Off), None);
        let factors = |b| {
            let s = blend_state(b).unwrap();
            (
                s.color.src_factor,
                s.color.dst_factor,
                s.alpha.src_factor,
                s.alpha.dst_factor,
            )
        };
        assert_eq!(
            factors(Blend::Alpha),
            (SrcAlpha, OneMinusSrcAlpha, One, OneMinusSrcAlpha)
        );
        assert_eq!(
            factors(Blend::Premultiplied),
            (One, OneMinusSrcAlpha, One, OneMinusSrcAlpha)
        );
    }

    /// main_skin's shade factor for a surface colour, as in `toon.wgsl`
    /// (`scene_shadow` and `shadow_factor_of` on the skin's shade tint).
    fn skin_shade(surface: [f32; 3], global: [f32; 4]) -> [f32; 3] {
        let max = surface[0].max(surface[1]).max(surface[2]);
        // The tint keeps the hue at two thirds of the saturation and full
        // brightness: each channel moves towards the largest one.
        let tint = surface.map(|c| 1.0 - 0.66 * (max - c) / max.max(1e-10));
        let a = global[3];
        std::array::from_fn(|k| {
            let rgb = global[k];
            let scene = if a > 0.0 {
                1.0 - (1.0 - a) * (1.0 - rgb)
            } else {
                (a + 1.0) * rgb
            }
            .clamp(0.0, 1.0);
            let t = tint[k];
            if t > 0.555_555_6 {
                1.0 - (1.0 - 2.0 * (t * 0.9 - 0.5)) * (1.0 - scene)
            } else {
                t * scene * 1.8
            }
            .clamp(0.0, 1.0)
        })
    }

    #[test]
    fn scene_colours_reach_the_shaders_as_stored() {
        let env = Environment {
            shadow_color: [0.501_960_8, 0.25, 1.0],
            shadow_depth: 0.26,
            line_depth: 0.75,
            ..Environment::default()
        };
        assert_eq!(scene_shadow_global(&env), [0.501_960_8, 0.25, 1.0, 0.74]);
        assert_eq!(line_color_global(&env), [0.5, 0.5, 0.5, 0.25]);
    }

    /// main_skin's way of turning one tangent space normal by another, as
    /// `skin_turn` in `toon.wgsl`.
    fn skin_turn(base: [f32; 3], top: [f32; 3]) -> [f32; 3] {
        let t = [base[0], base[1], base[2] + 1.0];
        let u = [-top[0], -top[1], top[2]];
        let d = t[0] * u[0] + t[1] * u[1] + t[2] * u[2];
        std::array::from_fn(|k| t[k] * d / t[2] - u[k])
    }

    /// main_skin's liquid cover, as `skin_liquid_cover` in `toon.wgsl`.
    /// `levels`: front top, front bottom, back top, back bottom, face.
    fn skin_liquid_cover(levels: [f32; 5], texel: [f32; 2], mask: [f32; 3]) -> f32 {
        let put = |level: f32| (texel[0] * level.clamp(0.0, 1.0)).max(texel[1] * (level - 1.0).clamp(0.0, 1.0));
        let [r, g, b] = mask;
        let pure = [r - b.max(g), g - b.max(r), b - g.max(r)];
        let pair = [g.min(r) * 1.111_111 - 0.111_111_1, b.min(g) * 1.111_111 - 0.111_111_1];
        let mut cover = put(levels[0]).min(pure[0]);
        cover = cover.max(pure[1].min(put(levels[1])));
        cover = cover.max(pure[2].min(put(levels[2])));
        cover = cover.max(pair[0].min(put(levels[3])));
        cover.max(pair[1].min(put(levels[4]))).clamp(0.0, 1.0)
    }

    #[test]
    fn skin_normals_turn_as_in_the_game() {
        let close = |a: [f32; 3], b: [f32; 3]| a.iter().zip(b).all(|(x, y)| (x - y).abs() < 1e-5);
        let tilted = [0.6, 0.0, 0.8];
        // A flat map on top changes nothing, and a flat base takes the top.
        assert!(close(skin_turn(tilted, [0.0, 0.0, 1.0]), tilted));
        assert!(close(skin_turn([0.0, 0.0, 1.0], tilted), tilted));
        // Two tilts the same way add up, and the length stays one.
        let both = skin_turn(tilted, tilted);
        assert!(close(both, [0.96, 0.0, 0.28]));
    }

    #[test]
    fn liquid_lies_where_its_mask_and_level_say() {
        let texel = [0.5, 0.75];
        // At rest nothing lies anywhere, whatever the mask.
        for mask in [[1.0, 0.0, 0.0], [1.0, 1.0, 0.0], [0.0, 1.0, 1.0], [1.0, 1.0, 1.0]] {
            assert_eq!(skin_liquid_cover([0.0; 5], texel, mask), 0.0);
        }
        // Level one puts down the red channel, level two the green one too.
        let red = [1.0, 0.0, 0.0];
        assert_eq!(skin_liquid_cover([1.0, 0.0, 0.0, 0.0, 0.0], texel, red), 0.5);
        assert_eq!(skin_liquid_cover([2.0, 0.0, 0.0, 0.0, 0.0], texel, red), 0.75);
        // Each level answers to its own colour of the mask only.
        assert_eq!(skin_liquid_cover([0.0, 2.0, 2.0, 2.0, 2.0], texel, red), 0.0);
        assert_eq!(
            skin_liquid_cover([0.0, 1.0, 0.0, 0.0, 0.0], texel, [0.0, 1.0, 0.0]),
            0.5
        );
        assert_eq!(
            skin_liquid_cover([0.0, 0.0, 1.0, 0.0, 0.0], texel, [0.0, 0.0, 1.0]),
            0.5
        );
        assert_eq!(
            skin_liquid_cover([2.0, 2.0, 2.0, 0.0, 2.0], texel, [1.0, 1.0, 0.0]),
            0.0
        );
        assert_eq!(
            skin_liquid_cover([0.0, 0.0, 0.0, 1.0, 0.0], texel, [1.0, 1.0, 0.0]),
            0.5
        );
        assert_eq!(
            skin_liquid_cover([0.0, 0.0, 0.0, 0.0, 2.0], texel, [0.0, 1.0, 1.0]),
            0.75
        );
        // A weak mask caps the cover.
        assert_eq!(
            skin_liquid_cover([2.0, 0.0, 0.0, 0.0, 0.0], texel, [0.25, 0.0, 0.0]),
            0.25
        );
    }

    #[test]
    fn shaded_skin_matches_the_game_with_the_stored_shadow_colour() {
        let to_srgb = |x: f64| {
            if x <= 0.003_130_8 {
                x * 12.92
            } else {
                1.055 * x.powf(1.0 / 2.4) - 0.055
            }
        };
        let shaded = |lit: [u8; 3], global: [f32; 4]| -> [u8; 3] {
            let surface = lit.map(|c| srgb_to_linear(f64::from(c) / 255.0) as f32);
            let shade = skin_shade(surface, global);
            std::array::from_fn(|k| (to_srgb(f64::from(surface[k] * shade[k])) * 255.0).round() as u8)
        };
        // The studio's default scene: shadow colour 128 of 255, depth 0.26.
        let env = Environment {
            shadow_color: [0.501_960_8; 3],
            shadow_depth: 0.26,
            ..Environment::default()
        };
        // Lit and shaded skin of two captured cards, as the game drew them.
        let stored = scene_shadow_global(&env);
        assert_eq!(shaded([255, 236, 230], stored), [252, 231, 224]);
        assert_eq!(shaded([255, 231, 223], stored), [252, 225, 216]);
        // The linear value of the colour gives a darker shade than the game.
        let linear = material::linear(stored);
        assert_eq!(shaded([255, 236, 230], linear), [250, 227, 220]);
    }

    #[test]
    fn background_is_cleared_in_linear() {
        assert_eq!(srgb_to_linear(0.0), 0.0);
        assert!((srgb_to_linear(1.0) - 1.0).abs() < 1e-12);
        assert!((srgb_to_linear(0.5) - 0.2140411).abs() < 1e-6);
        assert!((srgb_to_linear(0.04) - 0.04 / 12.92).abs() < 1e-12);
    }

    #[test]
    fn draw_order_follows_the_queues() {
        let step = |item, outline| Step {
            item,
            pass: if outline { Pass::Outline } else { Pass::Surface },
        };
        // Skin, cloth with outline, eye layer, fringe with outline.
        let items = [
            (2350, true, false),
            (2450, true, false),
            (3000, false, false),
            (3040, true, false),
        ];
        assert_eq!(
            draw_order(&items),
            vec![
                // Solid surfaces first, then their outlines.
                step(0, false),
                step(1, false),
                step(0, true),
                step(1, true),
                // Later queues one at a time, outline before surface.
                step(2, false),
                step(3, true),
                step(3, false),
            ]
        );
        assert!(draw_order(&[]).is_empty());
    }

    #[test]
    fn a_depth_pass_comes_right_before_its_surface() {
        let step = |item, pass| Step { item, pass };
        // Skin, a solid surface with a depth pass, a sheer one with it.
        let items = [(2350, true, false), (2450, false, true), (3100, false, true)];
        assert_eq!(
            draw_order(&items),
            vec![
                step(0, Pass::Surface),
                step(1, Pass::Depth),
                step(1, Pass::Surface),
                step(0, Pass::Outline),
                step(2, Pass::Depth),
                step(2, Pass::Surface),
            ]
        );
    }

    #[test]
    fn uniform_layouts_match_the_shader() {
        // WGSL: mat4x4, forty-four vec4, the view mat4x4 and seven vec4 for globals.
        assert_eq!(std::mem::size_of::<Globals>(), 944);
        // WGSL: five mat4x4 and five vec4 for the shadow mask.
        assert_eq!(std::mem::size_of::<ShadowUniform>(), 400);
        assert_eq!(std::mem::size_of::<Vertex>(), 88);
    }

    #[test]
    fn camera_frames_the_whole_box() {
        let (min, max) = (Vec3::new(-0.4, 0.0, -0.2), Vec3::new(0.4, 1.6, 0.2));
        for aspect in [0.5f32, 1.0, 2.0] {
            let cam = Camera::frame(min, max, aspect, 30.0);
            let vp = cam.view_proj(aspect);
            for corner in 0..8 {
                let p = Vec3::new(
                    if corner & 1 == 0 { min.x } else { max.x },
                    if corner & 2 == 0 { min.y } else { max.y },
                    if corner & 4 == 0 { min.z } else { max.z },
                );
                let ndc = vp.project_point3(p);
                assert!(
                    ndc.x.abs() <= 1.0 && ndc.y.abs() <= 1.0 && (0.0..=1.0).contains(&ndc.z),
                    "{p} is outside the view at aspect {aspect}: {ndc}"
                );
            }
        }
    }

    #[test]
    fn png_round_trip() {
        let rgba: Vec<u8> = (0..3 * 2 * 4).map(|i| (i * 9) as u8).collect();
        let path = std::env::temp_dir().join(format!("renkatsu-test-{}.png", std::process::id()));
        save_png(&path, 3, 2, &rgba).unwrap();
        let loaded = load_png(&std::fs::read(&path).unwrap()).unwrap();
        std::fs::remove_file(&path).ok();
        assert_eq!(loaded, (3, 2, rgba));
        assert!(load_png(b"not a png").is_err());
    }

    #[test]
    fn a_mirrored_object_shows_its_other_winding() {
        let key = PipelineKey::prepass(false, false);
        assert_eq!(front_face(key.mirrored), wgpu::FrontFace::Cw);
        let key = key.mirrored(true);
        assert_eq!(front_face(key.mirrored), wgpu::FrontFace::Ccw);
        assert_ne!(key, key.mirrored(false));
    }

    #[test]
    fn bounds_ignore_non_finite_points() {
        assert_eq!(bounds(&[]), (Vec3::ZERO, Vec3::ONE));
    }

    #[test]
    fn a_mesh_is_marked_by_its_depth_or_its_alpha() {
        let solid = PipelineKey::prepass(true, false);
        assert_eq!(solid.marking(true).map(|k| k.mark), Some(Shown::Solid));
        assert!(solid.marking(false).is_none());
        let veil = PipelineKey {
            blend: Blend::Alpha,
            zwrite: false,
            depth_only: false,
            ..solid
        };
        assert_eq!(veil.marking(true).map(|k| k.mark), Some(Shown::Through));
        assert_eq!(veil.marking(false).map(|k| k.mark), Some(Shown::Cover));
        let glow = PipelineKey {
            blend: Blend::AddAlpha,
            ..veil
        };
        assert!(glow.marking(true).is_none() && glow.marking(false).is_none());
    }

    /// Every mesh's vertex buffer as the last frame left it.
    fn vertex_bytes(r: &Renderer) -> Vec<((usize, u32), Vec<u8>)> {
        let mut all: Vec<_> = r
            .meshes
            .iter()
            .map(|(key, m)| {
                let staging = r.device.create_buffer(&wgpu::BufferDescriptor {
                    label: None,
                    size: m.vb.size(),
                    usage: wgpu::BufferUsages::COPY_DST | wgpu::BufferUsages::MAP_READ,
                    mapped_at_creation: false,
                });
                let mut encoder = r.device.create_command_encoder(&Default::default());
                encoder.copy_buffer_to_buffer(&m.vb, 0, &staging, 0, m.vb.size());
                r.queue.submit([encoder.finish()]);
                staging.slice(..).map_async(wgpu::MapMode::Read, |r| r.unwrap());
                r.device.poll(wgpu::PollType::wait_indefinitely()).unwrap();
                let bytes = staging.slice(..).get_mapped_range().unwrap().to_vec();
                (*key, bytes)
            })
            .collect();
        all.sort_unstable_by_key(|(key, _)| *key);
        all
    }

    /// A mesh is only skinned again when something it depends on changed.
    /// Next to a renderer that forgets everything before each frame, no bit
    /// of any vertex may differ, whatever changes and in whatever order.
    #[test]
    fn meshes_left_alone_are_as_if_skinned_again() {
        use rk_chara::scene::{Node, RendererInst, Scene, Trs};
        use rk_unityfs::objects::{BlendShape, BlendShapeVertex, BoneWeight, Mesh, SubMesh};
        let (Ok(mut kept), Ok(mut anew)) = (Renderer::new(), Renderer::new()) else {
            eprintln!("skipped: no graphics card");
            return;
        };
        let mut state = 0x9e37_79b9_7f4a_7c15u64;
        let mut random = move |below: u64| {
            state ^= state << 13;
            state ^= state >> 7;
            state ^= state << 17;
            state % below
        };
        let mut number = {
            let mut state = 1u32;
            move || {
                state = state.wrapping_mul(1_664_525).wrapping_add(1_013_904_223);
                // The extremes come up as often as ordinary numbers.
                match state >> 29 {
                    0 => 0.0,
                    1 => -0.0,
                    2 => 1e-40,
                    3 => 1e30,
                    _ => (state >> 8 & 0xffff) as f32 / 32768.0 - 1.0,
                }
            }
        };
        let count = 150;
        let mesh = |skinned: bool, number: &mut dyn FnMut() -> f32| {
            let identity = Mat4::IDENTITY.to_cols_array();
            let mut three = || [number(), number(), number()];
            Arc::new(Mesh {
                positions: (0..count).map(|_| three()).collect(),
                normals: (0..count).map(|_| three()).collect(),
                tangents: (0..count).map(|_| [three()[0], three()[1], three()[2], 1.0]).collect(),
                indices: (0..count).collect(),
                submeshes: vec![SubMesh {
                    first_index: 0,
                    index_count: count,
                    topology: 0,
                }],
                skin: (0..if skinned { count } else { 0 })
                    .map(|i| BoneWeight {
                        weights: [0.5, 0.25, 0.25, 0.0],
                        bones: [i % 3, (i + 1) % 3, (i + 2) % 3, 0],
                    })
                    .collect(),
                bind_poses: vec![identity; if skinned { 3 } else { 0 }],
                blend_shapes: (0..2)
                    .map(|s| BlendShape {
                        name: String::new(),
                        vertices: (s..count)
                            .step_by(2)
                            .map(|index| BlendShapeVertex {
                                index,
                                position: three(),
                                normal: three(),
                            })
                            .collect(),
                        full_weight: 100.0,
                    })
                    .collect(),
                ..Default::default()
            })
        };
        let mut scene = Scene::default();
        for n in 0..4 {
            scene.nodes.push(Node {
                name: n.to_string(),
                parent: None,
                children: Vec::new(),
                local: Trs::default(),
                active: true,
            });
        }
        let (body, stiff) = (mesh(true, &mut number), mesh(false, &mut number));
        // Two renderers share a mesh, as pairs of shoes and copies do.
        for mesh in [&body, &body, &stiff] {
            scene.renderers.push(RendererInst {
                finish: None,
                name: String::new(),
                node: 3,
                part: rk_chara::Part::Body,
                mesh: mesh.clone(),
                materials: Vec::new(),
                skinned: !mesh.skin.is_empty(),
                bones: vec![Some(0), Some(1), None],
                enabled: true,
                cast_shadows: ShadowCasting::On,
                receive_shadows: true,
                shape_weights: vec![0.0; 2],
                bounds: None,
                root_bone: None,
            });
        }
        let camera = Camera {
            eye: Vec3::new(0.0, 0.0, 5.0),
            target: Vec3::ZERO,
            fov_y_deg: 30.0,
            up: Vec3::Y,
        };
        let env = Environment::default();
        let (mut cloth, mut skipped) = (None, 0);
        for frame in 0..600 {
            // Often nothing at all, so that meshes really are left alone.
            match random(12) {
                0 | 1 => scene.nodes[random(4) as usize].local.pos = Vec3::new(number(), number(), number()),
                2 => scene.nodes[random(4) as usize].local.scale = Vec3::splat(number()),
                3 | 4 => {
                    let weight = if random(8) == 0 { f32::NAN } else { number() };
                    scene.renderers[random(3) as usize].shape_weights[random(2) as usize] = weight;
                }
                5 => scene.renderers[random(3) as usize].enabled ^= true,
                6 => scene.renderers.swap(0, 1),
                7 => cloth = (random(2) == 0).then(|| (0..count).map(|_| [number(), number(), number()]).collect()),
                _ => {}
            }
            let mut draws = scene.pose();
            if let (Some(places), Some(d)) = (&cloth, draws.first_mut()) {
                let places: &Vec<[f32; 3]> = places;
                d.base_positions = Cow::Owned(places.clone());
                d.base_normals = Cow::Owned(places.clone());
                d.base_tangents = Some(places.iter().map(|p| [p[0], p[1], p[2], 1.0]).collect());
                d.skinning = Skinning::Rigid {
                    matrix: Mat4::IDENTITY,
                    normal: Mat4::IDENTITY,
                };
            }
            anew.clear_textures();
            let before: Vec<_> = kept
                .meshes
                .values()
                .map(|m| (m.shape.clone(), m.posed.clone()))
                .collect();
            let picture = |r: &mut Renderer| r.render(&draws, &camera, &env, 64, 64, [0.0; 4]).unwrap();
            assert!(
                picture(&mut kept) == picture(&mut anew),
                "frame {frame}: the pictures differ"
            );
            assert!(
                vertex_bytes(&kept) == vertex_bytes(&anew),
                "frame {frame}: the vertices differ"
            );
            let same =
                |m: &&MeshBuffers| m.shape != Shape::Cloth && before.contains(&(m.shape.clone(), m.posed.clone()));
            skipped += kept.meshes.values().filter(same).count();
        }
        assert!(skipped > 300, "only {skipped} meshes were left alone");
    }
}
