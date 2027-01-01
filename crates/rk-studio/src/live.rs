// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The live viewport: the scene's characters built from their cards and
//! drawn by Renkatsu's renderer on the window's own GPU device into a
//! texture that egui shows, every frame, through the camera of
//! `camera.rs`. The scene model says what exists; this follows it, building
//! a character when one appears, dropping it when it leaves, moving its
//! root to the object's transform and stepping its physics while it plays.
//! It also says where the bones are that objects are attached to, and
//! what of the characters lies under a point, for dropping things on them.
//!
//! A character is built in two halves. Reading its bundles, meshes and
//! textures is work for another thread, a job; what the job made is taken
//! in here, in the order the builds were asked for, so the scene draws as
//! if they had been built one after the other. Its textures then go to
//! the GPU a few a frame, and the character shows once they are all there.
//!
//! The scene's map is built the same way, from the project's own copy of
//! it, by a job, and set on the renderer once whole. Its object moves and
//! turns it, which costs nothing: the renderer takes the map's root each
//! frame.

use crate::camera::{Focus, Orbit, ViewCamera};
use crate::gizmo_pass::{GizmoPass, Mesh as GizmoMesh};
use crate::glide::{Glide, Lit};
use crate::grid_pass::{Grid, GridPass};
use crate::jobs::{Handle, Jobs, Show};
use crate::mods::Games;
use crate::parts::{Found, Mesh, Space};
use crate::project::Project;
use crate::scene::{Content, MapTime, ObjectId, Poses, Scene};
use crate::state::{Log, Playback};
use anyhow::{Context, Result};
use eframe::egui_wgpu::{self, wgpu};
use glam::{Mat4, Quat, Vec3};
use rk_chara::bone_info::Part;
use rk_chara::build::Finish;
use rk_chara::clothes_state::{self as cs, States};
use rk_chara::face_words::Kind;
use rk_chara::motion::{self, Bound, Motion};
use rk_chara::pose::BoneEdit;
use rk_chara::scene::{ShadowCasting, Trs};
use rk_chara::Image;
use rk_render::{bounds, Camera, DrawLight, Environment, Renderer, StudioEffects};
use std::path::{Path, PathBuf};
use std::sync::Arc;

struct Target {
    texture: wgpu::Texture,
    id: egui::TextureId,
    size: [u32; 2],
}

/// What a character is built from: a change to any of it builds it again.
#[derive(Debug, Clone, PartialEq, Eq)]
struct Recipe {
    /// The card on disk.
    card: PathBuf,
    /// The card the clothes and accessories come from, when not the
    /// card's own.
    outfits_from: Option<PathBuf>,
    /// Outfit files put on, their paths on disk.
    outfit_files: Vec<crate::scene::OutfitFile>,
    outfit: usize,
    outdoor_shoes: bool,
}

/// A character of the scene, built.
struct Actor {
    id: ObjectId,
    /// Small pictures of the character's patterns, by set, once asked
    /// for; and the sets asked for and not made yet.
    pictures: std::collections::HashMap<Pictures, Vec<(i32, Arc<egui::ColorImage>)>>,
    pictures_wanted: Vec<Pictures>,
    /// When the eyes' highlights began to shake, which they do on the real
    /// clock, and how long they had when they last did.
    shake_since: std::time::Instant,
    shaken: f32,
    /// The eyes' blinking, on the real clock from when the character was
    /// built, and the open rate the face was last shown with. In Studio
    /// they blink whether the scene plays or not; here as the user has
    /// it (`Clock::eyes`).
    blink: rk_chara::face::Blink,
    blink_rate: f32,
    awake: std::time::Instant,
    /// Where the eyes look this frame (`rk_chara::gaze`), as each eye's
    /// sideways rate and the upward rate; the gaze the face was last shown
    /// with; whether the eyes are still turning; and when they last moved.
    gaze_next: Option<([f32; 2], f32)>,
    gaze_shown: Option<([f32; 2], f32)>,
    /// How far the voice opens the mouth this frame, while a line plays
    /// with lip sync on (`crate::voices`), and what the face was last
    /// shown with.
    voice_next: Option<f32>,
    voice_shown: Option<f32>,
    gazing: bool,
    gaze_clock: std::time::Instant,
    /// Where the head looks (`rk_chara::neck`): the view's camera, and
    /// whether this frame's pose turned it already.
    look_at: Vec3,
    neck_done: bool,
    /// Frames the hair still swings after the head turned over a pose that
    /// stands.
    hair_owed: u32,
    /// Which way the shaft points as the animation holds it, from root
    /// to tip.
    shaft_line: Option<Vec3>,
    /// The share of its built length the shaft has now.
    shaft_length: f32,
    /// Where the shaft's end was after its last aim, and the way it
    /// pointed, for the plugin's movement limit.
    last_end: Option<(Vec3, Vec3)>,
    /// How far her mouth reaches along a shaft for its depth, in the
    /// world, this frame and as last posed.
    reach_next: Option<Vec3>,
    reach_at: Option<Vec3>,
    /// How deep her mouth is on a shaft through his animation's loop,
    /// without her lean: whose shaft and which animation, and the depth at
    /// each of the loop's slots (NaN where it was not yet seen).
    strokes: Option<(ObjectId, u64, [f32; STROKE_SLOTS])>,
    /// Where her mouth was last posed, before her lean.
    bare_mouth: Option<Vec3>,
    /// Where her vagina and anus entries were last posed, before her hips
    /// moved for a shaft's depth.
    bare_holes: [Option<Vec3>; 2],
    /// How far her hips move along a shaft for its depth, this frame and
    /// as last posed.
    hips_next: Option<Vec3>,
    hips_at: Option<Vec3>,
    /// Her shoes are off this frame, as AnimationLoader takes them off
    /// for a footjob position: over the scene's clothes states, never
    /// saved in them.
    shoes_off: bool,
    /// The tongue's bones, once looked for, and whether it is out.
    tongue_chain: Option<Option<[usize; 5]>>,
    tongue_out: bool,
    /// Where a shaft in her mouth lies, for a tongue put out under it.
    tongue_guide: Option<(Vec3, Vec3, Vec3)>,
    /// BetterPenetration's aim of the shaft for this frame, and the one the
    /// character was last posed with.
    aim_job: Option<AimJob>,
    aim_posed: Option<AimJob>,
    /// Other characters' colliders this character's dynamic bones meet
    /// from its next update: a partner's shaft, the partner's body for the
    /// balls (`rk_chara::physics::Physics::set_guests`).
    guests_next: Option<rk_chara::physics::Guests>,
    /// The ones a partner's shaft gave last frame.
    received: rk_chara::physics::Guests,
    /// The vaginal or anal pull this character's shaft has on a partner,
    /// with the partner and the place; the end the shaft was last aimed
    /// at; and a pull on this character from a partner's shaft, the new
    /// one from the last frame first.
    hole_pull: Option<(
        ObjectId,
        rk_chara::better_penetration::Mode,
        rk_chara::better_penetration::MouthPull,
    )>,
    aimed_end: Option<Vec3>,
    hole_next: Option<rk_chara::better_penetration::HolePull>,
    hole_at: Option<rk_chara::better_penetration::HolePull>,
    /// The body has the pull bones or the inner bones a stroke moves.
    hole_bones: bool,
    /// The card is a male's.
    male: bool,
    /// A partner's shaft is in this character's mouth, which then holds
    /// it; as of this frame and the last one.
    mouth_held: bool,
    mouth_held_next: bool,
    /// Her half of a licking position is in a lick state, where the game's
    /// H faces put her tongue out with the mouth open; as shown, and as
    /// the cues last said.
    licking: bool,
    licking_next: bool,
    /// The finger bones whose colliders push vaginas, and this character's
    /// vagina dynamic bones they push.
    fingers: Vec<usize>,
    vagina: Vec<usize>,
    /// The H position this character plays, as its male controller and
    /// state, when it plays one the game lists.
    h_position: Option<(String, String)>,
    /// The pull this character's shaft has on a partner's mouth, with the
    /// partner it is for.
    mouth_pull: Option<(ObjectId, rk_chara::better_penetration::MouthPull)>,
    /// Where a partner's shaft has pulled this character's mouth bone, in
    /// the bone's parent's space; and a new place from the last frame.
    mouth_at: Option<Vec3>,
    /// The new place, with the rate the mouth returns at once no shaft
    /// pulls it, from the partner's settings.
    mouth_next: Option<(Vec3, f32)>,
    mouth_return: f32,
    /// The size a partner's shaft gives this character's belly bulge from
    /// its next update, 1 for none.
    bulge_next: Option<f32>,
    recipe: Recipe,
    chara: rk_chara::Character,
    /// Every node's local transform as loaded, which a stop goes back to.
    rest: Vec<Trs>,
    /// The middle of the character as loaded and the distance that fits it.
    center: Vec3,
    distance: f32,
    /// Where the object is in the scene, as last given to the root.
    applied: Option<Mat4>,
    /// Where it was when the physics last saw it: hair and skirts are
    /// carried along from there when it is moved while nothing runs.
    physics_at: Option<Mat4>,
    /// What its hands and feet hold on to in the coming frame.
    held_next: Option<rk_chara::ties::Held>,
    /// How many outfits the card has.
    outfits: usize,
    two_pairs: bool,
    /// The names More Outfits gives the card's outfits, by outfit number.
    outfit_names: std::collections::BTreeMap<usize, String>,
    /// The clothes states the character was last brought to.
    clothes: States,
    /// Whether each of its accessories shows, as last set.
    accessories: Vec<bool>,
    /// The liquid levels the skin was last laid with, and whether the
    /// clothes were laid with them too.
    liquid: (rk_chara::siru::Levels, bool),
    /// Sweat and wetness as last laid.
    wet: (f32, f32),
    /// The clip the actor last looked for: the one of the card that shows.
    pose: Option<ClipKey>,
    /// The clips of her other cards, read and bound, so that a card that
    /// comes up plays at once.
    stash: Vec<Stashed>,
    /// The heights her animation goes by besides her own.
    heights: Heights,
    /// That animation, when it could be read.
    playing: Option<Playing>,
    /// Why it could not be read.
    animation_problem: Option<String>,
    /// Hand patterns, by hand and number, that could not be read.
    hand_problems: Vec<(usize, i32)>,
    /// The point of the animation the bones were last posed at.
    phase: Option<f32>,
    /// What the card that shows blends in from this frame, while it does.
    blending: Option<Blending>,
    /// What it blended from when the bones were last posed.
    blended: Option<Blending>,
    /// Frames the cloth nets still have to settle for while the scene
    /// stands, which they do a few at a time as it is drawn.
    cloth_owed: u32,
    /// Frames all of the physics still runs for on a new pose while only
    /// some of it goes on in a scene that stands.
    pose_owed: u32,
    /// What the character is among changed since it last settled.
    among_changed: bool,
    /// The edits made by hand the bones were last posed with, and their
    /// bones' nodes.
    layer: Option<rk_chara::pose::Layer>,
    /// The baked clip's edits at the frame shown, while it poses her.
    baked: Option<std::collections::BTreeMap<String, rk_chara::pose::BoneEdit>>,
    edits: Vec<(usize, rk_chara::pose::BoneEdit)>,
    /// The bones CharaStudio poses by hand (FK), as found on it.
    fk: Vec<rk_chara::bone_info::FkBone>,
    /// Its textures are on the GPU: it can be drawn without a wait.
    warm: bool,
    /// Seconds the build took.
    took: f32,
}

/// What a map is built from: a change to any of it builds it again.
#[derive(Debug, Clone, PartialEq, Eq)]
struct MapRecipe {
    /// The map's sidecar on disk.
    sidecar: PathBuf,
    time: MapTime,
}

/// The name of the colour table each time of day of a map takes.
type TimeFilters = Vec<TimeLook>;

/// What the lookup job reads from a map's bundle: each time of day's look,
/// and the mirrors.
type MapExtras = (
    TimeFilters,
    Vec<rk_render::mirror::MapMirror>,
    rk_map::motion::MapMotion,
);

/// What a map's time of day sets beside its light, read from its bundle:
/// the colour filter by its table's name, and the sun shafts' colour and
/// sun in the map's space.
#[derive(Debug, Clone, PartialEq)]
struct TimeLook {
    time: MapTime,
    filter: Option<String>,
    shaft_color: [f32; 3],
    caster: Option<[f32; 3]>,
}

/// What the shown map's time of day hands the screen effects.
#[derive(Debug, Clone, Copy, Default)]
struct MapLook {
    /// A map is shown.
    shown: bool,
    /// The colour filter's number among Studio's.
    filter: Option<i32>,
    /// The sun shafts' colour, and their sun in the scene.
    shafts: Option<([f32; 3], Option<Vec3>)>,
}

/// A map a job is building.
struct PendingMap {
    id: ObjectId,
    recipe: MapRecipe,
    name: String,
    started: std::time::Instant,
    handle: Handle<rk_render::map::MapScene>,
}

/// The scene's map, as far as the renderer has it.
#[derive(Default)]
struct MapState {
    /// The map set on the renderer: its object and what it was built from.
    set: Option<(ObjectId, MapRecipe)>,
    pending: Option<PendingMap>,
    /// A map that could not be built, so that it is not tried again every
    /// frame.
    failed: Option<(ObjectId, MapRecipe, String)>,
    /// Seconds the build of the map that is set took.
    took: f32,
    /// The map is set and its object shows.
    shown: bool,
    /// What of the set map can be stood on, and where it is while it
    /// shows.
    ground: Option<MapGround>,
    /// The colour filter of each of the set map's times of day, by the
    /// name of its table, read from the map's bundle; and the job reading
    /// it.
    filters: Option<(PathBuf, TimeFilters)>,
    reading_filters: Option<(PathBuf, Handle<MapExtras>)>,
    /// The set map's mirrors, read from its bundle beside its filters.
    mirrors: Option<(PathBuf, Vec<rk_render::mirror::MapMirror>)>,
    /// Where the set map's objects are, for its Animators to find them,
    /// and the Animators, bound to them; the time they were last posed at.
    places: Option<(PathBuf, Vec<rk_map::motion::Place>)>,
    motion: Option<(PathBuf, rk_map::motion::MapMotion)>,
    posed_at: Option<f32>,
    placed: Option<rk_render::map::MapPlacement>,
    /// The set map's movable pieces, and the matrices last given to the
    /// renderer for them.
    pieces: Vec<crate::map_pieces::Piece>,
    piece_matrices: Vec<(usize, glam::Mat4)>,
    /// Where the map's Animators last posed their objects.
    posed: Vec<(usize, glam::Mat4)>,
    /// The pieces drawn once more for a duplicate: the map's object, the
    /// matrix and the scene's object.
    copies: Vec<(usize, glam::Mat4, ObjectId)>,
    /// What each door was last sent to: open or not, and when its move
    /// began on the clock, by its Animator's path.
    doors_sent: std::collections::HashMap<String, (bool, Option<f32>)>,
}

/// The meshes of a map the camera sees, in the map's own space, kept
/// after the upload for Snap to floor.
struct MapGround {
    pieces: Vec<MapPiece>,
}

/// What `Live::obstacles` was made from.
#[derive(PartialEq)]
struct ObstaclesKey {
    ground: usize,
    root: glam::Mat4,
    moved: Vec<(usize, glam::Mat4)>,
    copies: Vec<(usize, glam::Mat4)>,
}

struct MapPiece {
    /// Its place in the map's list of objects.
    object: usize,
    /// Shared with the characters' skirts, which rest on the map.
    positions: std::sync::Arc<Vec<[f32; 3]>>,
    indices: std::sync::Arc<Vec<u32>>,
    bounds: ([f32; 3], [f32; 3]),
}

impl MapGround {
    /// Takes the seen meshes' positions and indices out of `map`, which
    /// the renderer no longer needs once it has uploaded them.
    fn take(map: &mut rk_render::map::MapScene) -> Self {
        let mut pieces = Vec::new();
        for i in 0..map.objects.len() {
            if !map.seen(&map.objects[i]) {
                continue;
            }
            let mesh = &mut map.objects[i].mesh;
            if mesh.indices.is_empty() {
                continue;
            }
            pieces.push(MapPiece {
                object: i,
                positions: std::sync::Arc::new(std::mem::take(&mut mesh.positions)),
                indices: std::sync::Arc::new(std::mem::take(&mut mesh.indices)),
                bounds: mesh.bounds,
            });
        }
        Self { pieces }
    }

    /// How far a ray in an object's baked space goes before it meets that
    /// object.
    fn hit_object(&self, object: usize, origin: Vec3, dir: Vec3) -> Option<f32> {
        let piece = self.pieces.iter().find(|p| p.object == object)?;
        let (lo, hi) = piece.bounds;
        if !ray_meets_box(origin, dir, [lo, hi], f32::MAX) {
            return None;
        }
        piece
            .indices
            .chunks_exact(3)
            .filter_map(|triangle| {
                let corner = |i: usize| piece.positions.get(triangle[i] as usize).copied().map(Vec3::from);
                ray_meets_triangle(origin, dir, corner(0)?, corner(1)?, corner(2)?)
            })
            .min_by(f32::total_cmp)
    }

    /// The object a ray in the map's own space meets first, and how far
    /// along. Objects in `moved` are where their matrix puts them (none
    /// at all when it has no size, as a hidden piece); those in `skip`
    /// are passed through.
    fn hit(&self, origin: Vec3, dir: Vec3, moved: &[(usize, glam::Mat4)], skip: &[usize]) -> Option<(usize, f32)> {
        let mut best: Option<(usize, f32)> = None;
        for piece in &self.pieces {
            if skip.contains(&piece.object) {
                continue;
            }
            // Into the piece's baked place: along the ray, distances stay.
            let (origin, dir) = match moved.iter().find(|(o, _)| *o == piece.object) {
                Some((_, m)) if m.determinant().abs() < 1e-9 => continue,
                Some((_, m)) => {
                    let back = m.inverse();
                    (back.transform_point3(origin), back.transform_vector3(dir))
                }
                None => (origin, dir),
            };
            let reach = best.map_or(f32::MAX, |(_, t)| t);
            let (lo, hi) = piece.bounds;
            if !ray_meets_box(origin, dir, [lo, hi], reach) {
                continue;
            }
            for triangle in piece.indices.chunks_exact(3) {
                let corner = |i: usize| piece.positions.get(triangle[i] as usize).copied().map(Vec3::from);
                let (Some(a), Some(b), Some(c)) = (corner(0), corner(1), corner(2)) else {
                    continue;
                };
                if let Some(t) = ray_meets_triangle(origin, dir, a, b, c) {
                    if best.is_none_or(|(_, nearest)| t < nearest) {
                        best = Some((piece.object, t));
                    }
                }
            }
        }
        best
    }
}

/// A character a job is building.
struct Pending {
    id: ObjectId,
    recipe: Recipe,
    name: String,
    handle: Handle<Prepared>,
}

/// What a build job hands back.
struct Prepared {
    actor: Actor,
}

/// Studio's colour filters by their number (`SceneInfo.aceNo`).
type Filters = std::collections::BTreeMap<i32, Arc<Image>>;

/// How far a character of the scene is.
#[derive(Debug, Clone, PartialEq)]
pub enum Progress {
    /// Nothing was started for it yet.
    Waiting,
    Building,
    /// Built; its textures are going to the GPU.
    Uploading,
    /// Ready to draw, after a build of this many seconds.
    Ready(f32),
    Failed,
}

/// The time a frame may spend on sending a new character's textures to
/// the GPU.
const UPLOAD_BUDGET: std::time::Duration = std::time::Duration::from_millis(6);

/// What tells one read clip from another for an actor: its file in the
/// project, bundle, controller, state and override controller, the H
/// options, which pick the clips to blend, and the height it plays at.
type ClipKey = [String; 8];

/// What a card blends in from at a frame (`sequence::Before`): the clip
/// that showed before and its point, or with none the character at rest,
/// and the share of the card's own pose.
#[derive(Debug, Clone, PartialEq)]
struct Blending {
    from: Option<(ClipKey, f32)>,
    weight: f32,
}

/// The baked keys that pose a character at a time, by bone: the track's,
/// on the scene's clock, while on; else the shown card's, on its clip's
/// clock, the point of its pass that shows (`point`, a share of the pass)
/// times one pass of `pass` seconds. Where the clip is not read, a pass
/// lasts as long as the keys and wraps.
fn baked_at(
    track: Option<&crate::sequence::Track>,
    shown: Option<crate::sequence::Shown>,
    time: f32,
    point: Option<(f32, f32)>,
) -> Option<std::collections::BTreeMap<String, BoneEdit>> {
    if let Some(keys) = track.and_then(|t| t.baked_on()) {
        return Some(rk_chara::keys::pose_at(keys, time));
    }
    let shown = shown?;
    let keys = shown.card.baked_on()?;
    let seconds = match point {
        Some((phase, pass)) => phase * pass,
        None => {
            let pass = rk_chara::keys::times(keys).last().copied().unwrap_or(0.0);
            if pass <= 0.0 {
                0.0
            } else {
                let clip = shown.card.clip_in * pass + shown.seconds * shown.card.speed;
                clip.rem_euclid(pass)
            }
        }
    };
    Some(rk_chara::keys::pose_at(keys, seconds))
}

/// The keys of one pass of a clip, from the bones as loaded: at each of
/// `times` (seconds into the pass), the edit that takes each of `nodes`
/// from `rest` to where `pose` puts it, thinned to the keys the motion
/// needs. The bones are left as they were.
fn sample_keys(
    scene: &mut rk_chara::scene::Scene,
    rest: &[Trs],
    nodes: &[usize],
    times: &[f32],
    mut pose: impl FnMut(&mut rk_chara::scene::Scene, f32),
) -> rk_chara::keys::Keys {
    use rk_chara::keys::{Ease, Key};
    let saved: Vec<Trs> = scene.nodes.iter().map(|n| n.local).collect();
    let mut keys = rk_chara::keys::Keys::new();
    for &time in times {
        for &node in nodes {
            scene.nodes[node].local = rest[node];
        }
        pose(scene, time);
        for &node in nodes {
            let bone = &scene.nodes[node];
            keys.entry(bone.name.clone()).or_default().push(Key {
                time,
                edit: BoneEdit::baked(rest[node], bone.local),
                ease: Ease::Linear,
                handles: None,
            });
        }
    }
    for (node, local) in scene.nodes.iter_mut().zip(saved) {
        node.local = local;
    }
    keys.values_mut().for_each(rk_chara::keys::thin);
    keys
}

/// The times of one pass of `pass` seconds a frame of `fps` apart, its
/// end the last.
fn pass_times(pass: f32, fps: f32) -> Vec<f32> {
    let fps = fps.max(1.0);
    let frames = (pass * fps - 1e-3).ceil().max(0.0) as usize;
    (0..=frames).map(|f| (f as f32 / fps).min(pass.max(0.0))).collect()
}

fn clip_key(clip: &crate::scene::ClipRef, heights: Heights) -> ClipKey {
    [
        clip.file.clone().unwrap_or_default(),
        clip.bundle.clone(),
        clip.controller.clone(),
        clip.state.clone(),
        clip.override_bundle.clone(),
        clip.override_controller.clone(),
        clip.options.map(|[a, b]| format!("{a} {b}")).unwrap_or_default(),
        [heights.own, heights.other]
            .map(|h| h.map(|h| h.to_string()).unwrap_or_default())
            .join(" "),
    ]
}

/// The body heights an animation plays at for the sake of the others in
/// its position, as the games' H scenes set them.
#[derive(Debug, Clone, Copy, Default, PartialEq)]
struct Heights {
    /// In place of the character's own: a male goes by the female's.
    own: Option<f32>,
    /// The other female's, for two of them together.
    other: Option<f32>,
}

/// Who plays the part `wanted` with character `i`: of those `may` lets
/// through one snapped to them, else the first.
fn who_plays(
    parts: &[Option<Arc<rk_chara::dan_look::Pairing>>],
    i: usize,
    wanted: &rk_chara::dan_look::Part,
    bound: impl Fn(usize) -> bool,
    may: impl Fn(usize) -> bool,
) -> Option<usize> {
    let part = parts[i].as_ref()?;
    let playing = |j: &usize| {
        let other = parts[*j].as_ref().filter(|_| *j != i && may(*j));
        other.is_some_and(|o| o.position.eq_ignore_ascii_case(&wanted.controller) && part.pairs_with(o))
    };
    let mut all = (0..parts.len()).filter(playing);
    let first = all.clone().next();
    all.find(|&j| bound(j)).or(first)
}

/// The heights each of several characters plays at, from the part each has,
/// how tall each is and who is snapped together: where several couples do
/// the same, each goes by their own.
fn heights_together(
    parts: &[Option<std::sync::Arc<rk_chara::dan_look::Pairing>>],
    tall: &[f32],
    bound: impl Fn(usize, usize) -> bool,
) -> Vec<Heights> {
    let of = |i: usize| {
        let Some(part) = &parts[i] else {
            return Heights::default();
        };
        let plays = |wanted: &rk_chara::dan_look::Part| who_plays(parts, i, wanted, |j| bound(i, j), |_| true);
        let height = part.heights().find_map(plays).map(|j| tall[j]);
        match part.female {
            true => Heights {
                own: None,
                other: height,
            },
            false => Heights {
                own: height,
                other: None,
            },
        }
    };
    (0..parts.len()).map(of).collect()
}

/// Whether two characters are in one place, where the games put everyone of
/// a position. Snapped ones may be moved a little (metres).
fn together(a: Mat4, b: Mat4, bound: bool) -> bool {
    let apart = a.w_axis.truncate().distance(b.w_axis.truncate());
    apart < if bound { 0.5 } else { 0.02 }
}

/// A clip kept for a card that does not show now: read and bound, or why
/// it could not be read.
struct Stashed {
    key: ClipKey,
    playing: Option<Playing>,
    problem: Option<String>,
}

/// An animation bound to an actor's bones.
struct Playing {
    motion: Motion,
    bound: Bound,
}

impl Playing {
    /// Whether the animation holds one pose: it does not loop and is as
    /// short as the game's fixed poses.
    fn is_static(&self) -> bool {
        !self.motion.loops() && self.motion.duration() <= rk_chara::animations::STATIC_SECONDS
    }

    /// How long one pass takes at the animation's own speed: the clips'
    /// length over the speed the state plays at.
    fn pass(&self) -> f32 {
        let speed = self.motion.speed;
        if speed > 0.0 {
            self.motion.duration() / speed
        } else {
            self.motion.duration()
        }
    }

    /// The point of the animation that shows `seconds` into a card. A
    /// static pose shows its last frame, which is where the game leaves
    /// it.
    fn phase(&self, card: &crate::sequence::Card, seconds: f32) -> f32 {
        if self.is_static() {
            return 1.0;
        }
        crate::sequence::Shown { card, seconds }.phase(&self.motion)
    }
}

/// The layer the onion skin's ghosts are drawn into, as egui shows it.
struct GhostLayer {
    size: [u32; 2],
    view: wgpu::TextureView,
    id: egui::TextureId,
}

/// The scene's time for one frame: the transport before and now, the
/// seconds since the last frame and the seconds played since the stop.
#[derive(Debug, Clone, Copy)]
pub struct Clock {
    pub was: Playback,
    pub now: Playback,
    pub dt: f32,
    pub time: f32,
    /// A character whose keys play on a time of their own, as the
    /// Animator's solo play does, while the scene stands.
    pub solo: Option<(ObjectId, f32)>,
    /// The kinds of physics that go on while the scene stands, by
    /// `Belongs::ALL`, and whether the map's objects do.
    pub physics: [bool; 4],
    pub map: bool,
    /// Whether the eyes blink and their highlights shake in this frame.
    pub eyes: bool,
}

impl Clock {
    /// A scene that stands still.
    pub fn stopped() -> Clock {
        Clock {
            was: Playback::Stopped,
            now: Playback::Stopped,
            dt: 0.0,
            time: 0.0,
            solo: None,
            physics: [false; 4],
            map: false,
            eyes: false,
        }
    }
}

/// Frames the cloth nets of one character settle for in each frame that
/// is drawn while the scene stands.
const CLOTH_FRAMES: u32 = 3;

impl Actor {
    /// The character as something to focus on, where its transform put it.
    fn subject(&self) -> Focus {
        let world = self.applied.unwrap_or_default();
        let (scale, ..) = world.to_scale_rotation_translation();
        Focus {
            object: self.id,
            center: world.transform_point3(self.center),
            distance: self.distance * scale.abs().max_element().max(1e-3),
        }
    }

    /// Puts the character's root where the object is in the scene. The
    /// physics is put back on the bones unless it is running, when the
    /// move is something for it to react to.
    fn place(&mut self, world: Mat4, running: bool) -> bool {
        if self.applied == Some(world) {
            return false;
        }
        let top = self.chara.top;
        let (scale, rot, pos) = (world * self.rest[top].matrix()).to_scale_rotation_translation();
        self.chara.scene.nodes[top].local = Trs { pos, rot, scale };
        // Hair and skirts move with the character and keep the shape they
        // settled in; CharaStudio does not put them back on their rest
        // shape, which in a sitting or lying pose is inside the legs. They
        // settled at the middle of the scene, where a character is built,
        // so the first time they go with it even while the scene runs.
        let from = match self.physics_at {
            Some(was) if running => {
                self.chara.physics.carry_frozen(world * was.inverse());
                None
            }
            was => Some(was.unwrap_or_default()),
        };
        if let Some(from) = from {
            self.chara.carry_physics(world * from.inverse());
        }
        self.physics_at = Some(world);
        self.applied = Some(world);
        true
    }

    /// Where a bone is, by its name, in the space of the character's
    /// object.
    fn bone(&self, name: &str) -> Option<Mat4> {
        let node = self.chara.scene.find(self.chara.top, name)?;
        Some(self.applied.unwrap_or_default().inverse() * self.chara.scene.world_of(node))
    }

    /// Where bones will be in the frame a card shows, by name, and whether
    /// its animation was made for another body; none while it is not read.
    fn spots(
        &mut self,
        names: &[&str],
        world: Mat4,
        shown: &crate::sequence::Shown,
    ) -> Option<(Vec<Option<rk_chara::ties::Spot>>, bool)> {
        let key = clip_key(&shown.card.clip, self.heights);
        let playing = match self.pose.as_ref() == Some(&key) {
            true => self.playing.as_ref(),
            false => self.stash.iter().find(|s| s.key == key)?.playing.as_ref(),
        }?;
        let motion = (&playing.bound, playing.phase(shown.card, shown.seconds));
        let top = self.rest[self.chara.top].matrix();
        let (scale, rot, pos) = (world * top).to_scale_rotation_translation();
        let (rest, placed) = (&self.rest, Trs { pos, rot, scale });
        let layer = self.layer.as_ref();
        let spots = self
            .chara
            .spots(names, rest, placed, motion, &self.edits, layer, &self.clothes);
        Some((spots, playing.bound.needs_helpers()))
    }

    /// Poses one frame: the animation at `phase` when there is one, and
    /// the edits made by hand on top. The edited bones start from how they
    /// were loaded, so that a bone the animation does not move takes its
    /// edit once, not once more every frame.
    fn pose_frame(&mut self, phase: Option<f32>, states: &States, dt: f32) {
        for &(node, _) in &self.edits {
            if let (Some(n), Some(rest)) = (self.chara.scene.nodes.get_mut(node), self.rest.get(node)) {
                n.local = *rest;
            }
        }
        let motion = self.playing.as_ref().zip(phase).map(|(p, phase)| (&p.bound, phase));
        let motion_on = motion.is_some();
        // While a card blends in, from the clip that showed before.
        let (shows, stash) = (self.pose.as_ref(), &self.stash);
        let playing = self.playing.as_ref();
        let from = self.blending.as_ref().filter(|_| motion_on).map(|b| {
            let clip = b.from.as_ref().and_then(|(key, at)| {
                let p = if shows == Some(key) {
                    playing
                } else {
                    stash.iter().find(|s| s.key == *key)?.playing.as_ref()
                };
                Some((&p?.bound, *at))
            });
            rk_chara::motion::BlendFrom {
                motion: clip,
                weight: b.weight,
            }
        });
        if let Some(held) = self.chara.held.as_mut() {
            held.weight = from.map_or(1.0, |f| f.weight);
        }
        self.chara
            .pose_frame_from(motion, from, &self.edits, self.layer.as_ref(), states);
        // The head turns after the animation, FK and IK, as the neck's
        // script does in LateUpdate, and before the shaft is aimed at it.
        self.turn_neck(dt, true);
        self.neck_done = true;
        // The line the shaft lies along as the animation holds it, before
        // it is aimed: where a partner moves for more or less depth.
        if let Some(shaft) = self.chara.shaft.as_ref() {
            if let (Some(&root), Some(&tip)) = (shaft.points.first(), shaft.points.last()) {
                let scene = &self.chara.scene;
                let along = scene.world_of(tip).w_axis.truncate() - scene.world_of(root).w_axis.truncate();
                self.shaft_line = along.try_normalize();
            }
        }
        // Where her mouth is as posed, before any lean, to measure the
        // stroke by.
        let of = |mode: rk_chara::better_penetration::Mode| mode.entry(|n| self.chara.scene.find(self.chara.top, n));
        self.bare_mouth =
            of(rk_chara::better_penetration::Mode::Oral).map(|n| self.chara.scene.world_of(n).w_axis.truncate());
        for (slot, mode) in [
            rk_chara::better_penetration::Mode::Vaginal,
            rk_chara::better_penetration::Mode::Anal,
        ]
        .into_iter()
        .enumerate()
        {
            self.bare_holes[slot] = of(mode).map(|n| self.chara.scene.world_of(n).w_axis.truncate());
        }
        if let Some(by) = self.reach_at {
            self.reach_mouth(by, motion_on);
        }
        if let Some(by) = self.hips_at {
            self.reach_hips(by, motion_on);
        }
        self.pose_tongue(motion_on);
        // BetterPenetration aims the shaft over the animation, FK and IK,
        // before the dynamic bones move.
        if let (Some(job), Some(shaft)) = (self.aim_job, self.chara.shaft.as_ref()) {
            let mut end = match (&job.body, shaft.points.first()) {
                (Some(body), Some(&root)) => {
                    let start = self.chara.scene.world_of(root).w_axis.truncate();
                    body.end(&job, start, shaft.base_length)
                }
                _ => job.end,
            };
            // The plugin's movement limit: the end goes no further from
            // where it was than the limit allows in this frame's time,
            // measured along the line it pointed in.
            let limit = job.settings.limit.unwrap_or(0.0);
            if let (Some((was, along)), true) = (self.last_end, limit > 0.0 && dt > 0.0) {
                let cast = end + along * (was - end).dot(along) / along.length().max(1e-6);
                let most = limit * dt;
                if cast.distance(was) > most {
                    end = was + (cast - was).normalize_or_zero() * most;
                }
            }
            self.aimed_end = Some(end);
            shaft.aim(&mut self.chara.scene, job.entry, end, &job.settings, job.vaginal);
            self.last_end = shaft.end.map(|n| {
                let m = self.chara.scene.world_of(n);
                (m.w_axis.truncate(), m.z_axis.truncate().normalize_or_zero())
            });
        } else {
            self.last_end = None;
        }
        // A partner's shaft holds the mouth where it last pulled it.
        if let (Some(at), Some(node)) = (self.mouth_at, self.mouth_node()) {
            self.chara.scene.nodes[node].local.pos = self.rest[node].pos + at;
        }
        // And her vagina or anus where its stroke pulls them.
        if let Some(pull) = self.hole_at {
            use rk_chara::better_penetration as bp;
            let top = self.chara.top;
            if bp::has_own_pull_bones(&self.chara.scene, top, pull.mode) {
                bp::apply_hole_pull(&mut self.chara.scene, top, &pull);
            } else if let Some(node) = bp::ring_bone(pull.mode).and_then(|n| self.chara.scene.find(top, n)) {
                let at = bp::ring_pull(&self.chara.scene, node, self.rest[node].pos, &pull);
                self.chara.scene.nodes[node].local.pos = at;
            }
        }
    }

    /// The face to show: the layer's, or with none the character's own, its
    /// mouth holding a partner's shaft while one is in it (or its tongue
    /// out on it, when that is the mouth chosen). None leaves the
    /// face as it was loaded.
    fn face_shown(&self) -> Option<rk_chara::face::Face> {
        let own = self.layer.as_ref().and_then(|l| l.face);
        if !self.mouth_held && !self.licking {
            return own;
        }
        let mut face = own.or_else(|| self.chara.face.as_ref().map(|r| r.start))?;
        // A lick puts the tongue out, as the game's licking faces do; a
        // tongue put out stays out, licking the shaft; any other mouth
        // holds it.
        let rig = self.chara.face.as_ref()?;
        if self.licking {
            face.mouth = rig.tongue_mouth();
        } else if face.mouth != rig.tongue_mouth() {
            face.mouth = rig.holding_mouth();
        }
        face.mouth_open = 1.0;
        Some(face)
    }

    /// Puts the tongue out as far as the face shown asks, over the
    /// animation's tongue, or the loaded one when no animation writes it.
    fn pose_tongue(&mut self, animated: bool) {
        let amount = self.face_shown().map_or(0.0, |f| f.tongue);
        if amount <= 0.0 && !self.tongue_out {
            return;
        }
        let top = self.chara.top;
        let chain = *self
            .tongue_chain
            .get_or_insert_with(|| rk_chara::tongue::find(&self.chara.scene, top));
        let Some(chain) = chain else { return };
        let from = chain.map(|n| {
            if animated {
                self.chara.scene.nodes[n].local
            } else {
                self.rest[n]
            }
        });
        match self.tongue_guide.filter(|_| self.mouth_held) {
            Some((entry, along, down)) => {
                rk_chara::tongue::lay_under(&mut self.chara.scene, &chain, &from, amount, entry, along, down)
            }
            None => rk_chara::tongue::put_out(&mut self.chara.scene, &chain, &from, amount),
        }
        self.tongue_out = amount > 0.0;
    }

    /// Bends her upper body so her mouth goes `by` further, as a person
    /// leans in: the lower and upper spine, the neck and the head each take
    /// a share of the turn, the spine the most, so the head stays nearly
    /// as it was held and her hips, knees and hands stay where they are.
    /// Bones no animation writes start from how they were loaded, so the
    /// reach is not added again each frame.
    fn reach_mouth(&mut self, by: Vec3, animated: bool) {
        const CHAIN: [(&str, f32); 4] = [
            ("cf_j_head", 0.15),
            ("cf_j_neck", 0.25),
            ("cf_j_spine03", 0.3),
            ("cf_j_spine02", 0.3),
        ];
        let Some(mouth) = self.mouth_node() else { return };
        let top = self.chara.top;
        let chain: Vec<(usize, f32)> = CHAIN
            .iter()
            .filter_map(|&(name, share)| Some((self.chara.scene.find(top, name)?, share)))
            .collect();
        if chain.len() != CHAIN.len() {
            return;
        }
        let scene = &mut self.chara.scene;
        if !animated {
            for &(node, _) in &chain {
                if !self.edits.iter().any(|(n, _)| *n == node) {
                    scene.nodes[node].local.rot = self.rest[node].rot;
                }
            }
        }
        // Each arm's bones, and where its hand and elbow are before the lean,
        // so the hands stay where the animation put them.
        let arms: Vec<([usize; 3], Mat4, Vec3)> = ["L", "R"]
            .iter()
            .filter_map(|side| {
                let bone = |name: &str| scene.find(top, &format!("{name}_{side}"));
                let nodes = [bone("cf_j_arm00")?, bone("cf_j_forearm01")?, bone("cf_j_hand")?];
                Some((
                    nodes,
                    scene.world_of(nodes[2]),
                    scene.world_of(nodes[1]).w_axis.truncate(),
                ))
            })
            .collect();
        let goal = scene.world_of(mouth).w_axis.truncate() + by;
        // A few passes, each bone turning its share of what is left.
        for _ in 0..10 {
            for &(node, share) in &chain {
                let world = scene.world_of(node);
                let pivot = world.w_axis.truncate();
                let mouth_at = scene.world_of(mouth).w_axis.truncate();
                let (Some(from), Some(to)) = ((mouth_at - pivot).try_normalize(), (goal - pivot).try_normalize())
                else {
                    continue;
                };
                let turn = Quat::IDENTITY.slerp(Quat::from_rotation_arc(from, to), share);
                let rot = world.to_scale_rotation_translation().1;
                let parent = scene.nodes[node]
                    .parent
                    .map_or(Quat::IDENTITY, |p| scene.world_of(p).to_scale_rotation_translation().1);
                scene.nodes[node].local.rot = (parent.inverse() * turn * rot).normalize();
            }
        }
        // A hand that holds the shaft slides back along it as far as the
        // mouth comes forward, so the two do not meet; any other hand stays.
        let shaft = self
            .tongue_guide
            .map(|(entry, along, _)| (entry, along.normalize_or_zero()));
        for (nodes, hand, elbow) in arms {
            let mut goal = hand;
            if let Some((entry, along)) = shaft {
                let at = hand.w_axis.truncate() - entry;
                let ahead = at.dot(along);
                if ahead > 0.0 && (at - along * ahead).length() < GRIP {
                    goal.w_axis += by.extend(0.0);
                }
            }
            keep_hand(scene, nodes, &goal, elbow);
        }
    }

    /// Moves her hips `by` along a shaft for its depth, as she pushes back
    /// onto it, while her feet and hands stay where the animation put them:
    /// each leg and arm turns at the hip or shoulder and the knee or elbow
    /// to reach its foot or hand again.
    fn reach_hips(&mut self, by: Vec3, animated: bool) {
        let top = self.chara.top;
        let Some(hips) = self.chara.scene.find(top, "cf_j_hips") else {
            return;
        };
        let scene = &mut self.chara.scene;
        if !animated {
            scene.nodes[hips].local.pos = self.rest[hips].pos;
        }
        let limbs: Vec<([usize; 3], Mat4, Vec3)> = [
            ("cf_j_thigh00", "cf_j_leg01", "cf_j_leg03"),
            ("cf_j_arm00", "cf_j_forearm01", "cf_j_hand"),
        ]
        .iter()
        .flat_map(|names| ["L", "R"].map(|side| (names, side)))
        .filter_map(|((a, b, c), side)| {
            let bone = |name: &str| scene.find(top, &format!("{name}_{side}"));
            let nodes = [bone(a)?, bone(b)?, bone(c)?];
            Some((
                nodes,
                scene.world_of(nodes[2]),
                scene.world_of(nodes[1]).w_axis.truncate(),
            ))
        })
        .collect();
        let parent = scene.nodes[hips].parent.map_or(Mat4::IDENTITY, |p| scene.world_of(p));
        scene.nodes[hips].local.pos += parent.inverse().transform_vector3(by);
        for (nodes, end, bend) in limbs {
            keep_hand(scene, nodes, &end, bend);
        }
    }

    /// Puts the face's mouth sliders on the game's defaults while the
    /// mouth shown has the tongue out or holds something, as the main game
    /// does (Studio does not, and those mouths pull out of shape), and back
    /// otherwise. The bones the sliders move are kept as loaded that way.
    fn mask_mouth(&mut self, shown: Option<&rk_chara::face::Face>) {
        let mouth = shown
            .map(|f| f.mouth)
            .or_else(|| self.chara.face.as_ref().map(|r| r.start.mouth));
        let Some(mask) = self.chara.mouth_mask.as_mut() else {
            return;
        };
        let scene = &mut self.chara.scene;
        let before: Vec<Trs> = scene.nodes.iter().map(|n| n.local).collect();
        if !mask.mask(scene, mouth.is_some_and(rk_chara::shape::masks_mouth)) {
            return;
        }
        for ((node, was), rest) in scene.nodes.iter().zip(&before).zip(self.rest.iter_mut()) {
            let now = node.local;
            if now.pos != was.pos || now.rot != was.rot || now.scale != was.scale {
                *rest = now;
            }
        }
    }

    /// The bone of the mouth a shaft pulls.
    fn mouth_node(&self) -> Option<usize> {
        self.chara
            .scene
            .find(self.chara.top, rk_chara::better_penetration::MOUTH_BONE)
    }

    /// Puts the bones back as they were loaded.
    fn back_to_rest(&mut self) {
        for (node, rest) in self.chara.scene.nodes.iter_mut().zip(&self.rest) {
            node.local = *rest;
        }
        self.applied = None;
        if let Some(neck) = self.chara.neck.as_mut() {
            neck.forget_pose();
        }
    }

    /// The neck pattern of the character's pose, or else of its card.
    fn neck_pattern(&self) -> usize {
        self.layer
            .as_ref()
            .and_then(|l| l.neck_look)
            .unwrap_or(self.chara.look_patterns[1])
            .max(0) as usize
    }

    /// Turns the head toward the camera by its pattern, `dt` seconds after
    /// the last turn: from the pose just made when `posed`, or else from
    /// the one the last pose left. Bones posed by hand are left as they
    /// are, as Studio holds the neck still under its FK. Gives whether a
    /// bone moved.
    fn turn_neck(&mut self, dt: f32, posed: bool) -> bool {
        let pattern = self.neck_pattern();
        let Some(neck) = self.chara.neck.as_mut() else {
            return false;
        };
        let bones: Vec<usize> = neck.bones().collect();
        if bones.iter().any(|b| self.edits.iter().any(|(n, _)| n == b)) {
            return false;
        }
        let scene = &mut self.chara.scene;
        let before: Vec<Quat> = bones.iter().map(|&b| scene.nodes[b].local.rot).collect();
        if posed {
            neck.posed(scene);
        } else {
            neck.back_to_pose(scene);
        }
        neck.update(scene, self.look_at, pattern, dt);
        bones
            .iter()
            .zip(&before)
            .any(|(&b, was)| scene.nodes[b].local.rot.angle_between(*was) > 1e-4)
    }

    /// Moves the hair and the accessories on by `dt` seconds under the head
    /// as it is now, over the edits by hand. The rest stays as it hangs.
    fn swing_hair(&mut self, dt: f32) {
        use rk_chara::physics::Belongs;
        let scene = &self.chara.scene;
        let hair = scene
            .find(self.chara.top, "cf_J_FaceUp_ty")
            .map(|h| scene.subtree(h))
            .unwrap_or_default();
        let edits: Vec<_> = self.edits.iter().filter(|(n, _)| hair.contains(n)).copied().collect();
        self.chara.physics.freeze(scene, &[Belongs::Clothes, Belongs::Body]);
        self.chara.physics.hold_cloth(true);
        for &(n, _) in &edits {
            self.chara.scene.nodes[n].local = self.rest[n];
        }
        self.chara.begin_physics();
        rk_chara::pose::apply(&mut self.chara.scene, &edits);
        self.chara.end_physics(&self.clothes, dt);
        self.chara.physics.hold_cloth(false);
        self.chara.physics.freeze(&self.chara.scene, &[]);
    }

    /// Brings the character in line with its object for one frame: the
    /// clothes states, the pose or animation, the place, and the physics.
    /// `game` reads what is not loaded yet. Returns whether the character moved as a whole.
    ///
    /// While the scene stands, a change settles the hair and the chains
    /// at once. The cloth nets of Advanced Skirt Physics cost far more:
    /// they settle over the next frames that are drawn (`cloth_owed`),
    /// unless `patient`, when they settle at once too.
    #[allow(clippy::too_many_arguments)]
    fn update(
        &mut self,
        object: &crate::scene::Object,
        world: Mat4,
        game: &mut Reader,
        clock: &Clock,
        track: Option<&crate::sequence::Track>,
        on_card: Option<crate::sequence::Shown>,
        patient: bool,
        log: &mut Log,
    ) -> bool {
        let Content::Character {
            simulate,
            clothes,
            accessories,
            liquid,
            liquid_clothes,
            sweat,
            wetness,
            game_skirts,
            skirt_kinds,
            pose_layer,
            better_penetration,
            ..
        } = &object.content
        else {
            return false;
        };
        // A shaft of another length: its bones along the chain and the
        // length it is aimed by, both from how it was built.
        let length = better_penetration
            .as_deref()
            .map_or(self.chara.better_penetration.length, |s| s.length)
            .clamp(0.25, 2.0);
        let mut resized = false;
        if (length - self.shaft_length).abs() > 1e-4 {
            if let Some(shaft) = self.chara.shaft.as_mut() {
                let by = length / self.shaft_length;
                shaft.base_length *= by;
                for &node in shaft.points.iter().skip(1).chain(&shaft.virtual_points) {
                    self.rest[node].pos *= by;
                    self.chara.scene.nodes[node].local.pos *= by;
                }
                resized = true;
            }
            self.shaft_length = length;
        }
        // What has to be posed again from the start.
        let mut again = resized || (clock.was != Playback::Stopped && clock.now == Playback::Stopped);
        // A stop lets the mouth go back too.
        if again {
            self.mouth_pull = None;
            self.mouth_at = None;
            self.mouth_next = None;
        }
        let held = self.held_next.take();
        let same = match (&held, &self.chara.held) {
            (Some(a), Some(b)) => a.near(b),
            (None, None) => true,
            _ => false,
        };
        if !same {
            again |= clock.now != Playback::Playing;
            self.chara.held = held;
        }
        // A new aim, or none where there was one, poses the shaft again.
        if !AimJob::near(self.aim_job.as_ref(), self.aim_posed.as_ref()) {
            self.aim_posed = self.aim_job;
            again = true;
        }
        // Another character's colliders, new or gone, settle the dynamic
        // bones again.
        if let Some(guests) = self.guests_next.take() {
            let guests = rk_chara::physics::merged(guests);
            if !rk_chara::physics::guests_near(&guests, self.chara.physics.guests(), STILL) {
                self.chara.physics.set_guests(guests);
                again = true;
            }
        }
        // A belly bulge of another size settles the belly again.
        if let Some(scale) = self.bulge_next.take() {
            if rk_chara::better_penetration::bulge(&mut self.chara.physics, &self.chara.scene, scale) {
                again = true;
            }
        }
        // A partner's stroke that pulls her vagina or anus poses her again;
        // with none, the bones go back to how they were loaded.
        match self.hole_next.take() {
            Some(pull) => {
                if self.hole_at != Some(pull) {
                    self.hole_at = Some(pull);
                    again |= clock.now != Playback::Playing;
                }
            }
            None => {
                if let Some(pull) = self.hole_at.take() {
                    let names = rk_chara::better_penetration::bones_by_name(&self.chara.scene, self.chara.top);
                    let inner = rk_chara::better_penetration::inner_bone(pull.mode);
                    let bones = rk_chara::better_penetration::pull_bones(pull.mode)
                        .iter()
                        .map(|(n, _)| *n);
                    let ring = rk_chara::better_penetration::ring_bone(pull.mode);
                    for name in bones.chain(inner).chain(ring) {
                        if let Some(&node) = names.get(name) {
                            self.chara.scene.nodes[node].local = self.rest[node];
                        }
                    }
                    again = true;
                }
            }
        }
        // A shaft's depth that moves her hips further, or no longer.
        let hips = self.hips_next.take();
        let hips_moved = match (hips, self.hips_at) {
            (Some(a), Some(b)) => a.distance(b) > STILL,
            (a, b) => a.is_some() != b.is_some(),
        };
        if hips_moved {
            self.hips_at = hips;
            again |= clock.now != Playback::Playing;
        }
        // A shaft's depth that reaches her mouth further, or no longer.
        let reach = self.reach_next.take();
        let reach_moved = match (reach, self.reach_at) {
            (Some(a), Some(b)) => a.distance(b) > STILL,
            (a, b) => a.is_some() != b.is_some(),
        };
        if reach_moved {
            self.reach_at = reach;
            again |= clock.now != Playback::Playing;
        }
        // A partner's shaft that moved the mouth poses the face again.
        // With none pulling it, the mouth returns while the scene plays,
        // at the rate of the shaft that pulled it last.
        let playing = clock.now == Playback::Playing;
        if let Some((at, rate)) = self.mouth_next.take() {
            self.mouth_return = rate;
            if self.mouth_at.is_none_or(|was| was.distance(at) > STILL * 0.1) {
                self.mouth_at = Some(at);
                again |= !playing;
            }
        } else if let (Some(at), true) = (self.mouth_at, playing) {
            let left = at.length() - self.mouth_return * rk_chara::better_penetration::PULL_STEP;
            if left > 1e-6 && self.mouth_return > 0.0 {
                self.mouth_at = Some(at * (left / at.length()));
            } else if self.mouth_return > 0.0 {
                self.mouth_at = None;
                if let Some(node) = self.mouth_node() {
                    self.chara.scene.nodes[node].local.pos = self.rest[node].pos;
                }
            }
        }

        // The states the scene asks for, as far as the outfit has them,
        // with the shoes off while a footjob position plays.
        let mut states = cs::fitted(clothes, &self.chara.clothes.worn);
        if self.shoes_off {
            states = cs::with_shoes_off(&states, &self.chara.clothes.worn);
        }
        if states != self.clothes {
            self.chara.set_clothes(&states);
            for (node, local) in self.chara.pushup.iter().flat_map(|p| p.placed()) {
                self.rest[node] = local;
            }
            self.clothes = states;
            again = true;
        }
        // The accessories shown by hand, the rest as Accessory States
        // shows them for these clothes.
        let outfit = self.recipe.outfit.min(self.outfits.saturating_sub(1));
        let shown = accessories_shown(&self.chara.accessories, &states, accessories, outfit);
        if shown != self.accessories {
            self.chara.set_accessories(&shown);
            self.accessories = shown;
            again = true;
        }

        // Advanced Skirt Physics goes by the outfit; a switch settles the
        // skirts again.
        let advanced = !game_skirts.contains(&self.recipe.outfit);
        if self.chara.set_advanced_skirts(advanced) {
            again = true;
        }
        // The kind of cloth too, guessed unless the scene chose one.
        let kind = crate::scene::skirt_kind(skirt_kinds, self.recipe.outfit).map(crate::scene::SkirtKind::kind);
        if self.chara.physics.set_skirt_kind(kind) {
            again = true;
        }

        // The liquid on the skin is material values only: the bones and
        // the pose are untouched by it.
        if (*liquid, *liquid_clothes) != self.liquid {
            self.chara.set_siru(liquid, *liquid_clothes);
            self.liquid = (*liquid, *liquid_clothes);
        }
        if (*sweat, *wetness) != self.wet {
            self.chara.set_wet(*sweat, *wetness, self.id.0);
            self.wet = (*sweat, *wetness);
        }

        // The card that shows says what plays. The H animation options
        // pick the clips to blend, so a change to them reads the motion
        // again like a change of animation.
        // A card of keys alone has no clip: her bones as loaded, posed
        // by its keys.
        let pose = on_card.map(|s| &s.card.clip).filter(|c| !c.is_keyed());
        let key = pose.map(|p| clip_key(p, self.heights));
        // The clips her cards play; the ones no card plays any more go.
        let cards = track.map_or(&[][..], |t| &t.cards);
        let wanted: Vec<(ClipKey, &crate::scene::ClipRef)> = cards
            .iter()
            .filter(|c| !c.off && !c.is_keyed())
            .map(|c| (clip_key(&c.clip, self.heights), &c.clip))
            .collect();
        self.stash.retain(|s| wanted.iter().any(|(k, _)| *k == s.key));
        if key != self.pose {
            // The clip that showed is kept for when its card comes again.
            if let Some(key) = self.pose.take() {
                if wanted.iter().any(|(k, _)| *k == key) {
                    self.stash.push(Stashed {
                        key,
                        playing: self.playing.take(),
                        problem: self.animation_problem.take(),
                    });
                }
            }
            self.pose = key.clone();
            self.playing = None;
            self.animation_problem = None;
            if let (Some(key), Some(pose)) = (key, pose) {
                let kept = match self.stash.iter().position(|s| s.key == key) {
                    Some(at) => self.stash.swap_remove(at),
                    None => self.read_clip(key, pose, game, &object.name, log),
                };
                self.playing = kept.playing;
                self.animation_problem = kept.problem;
                self.take_up_props(pose, game, &object.name, log);
            }
            // Stiletto's flags go by the animation.
            let named = pose.as_ref().filter(|_| self.playing.is_some());
            if let Some(heels) = &mut self.chara.heels {
                heels.animation(named.map(|p| p.controller.as_str()), named.map(|p| p.state.as_str()));
            }
            // The bones the last animation wrote go back to where they
            // were loaded.
            self.back_to_rest();
            self.chara.refresh_heels(&states);
            again = true;
        } else {
            // One clip of another card is read each frame, ahead of the
            // cut to it.
            let known = |k: &ClipKey| self.pose.as_ref() == Some(k) || self.stash.iter().any(|s| s.key == *k);
            if let Some((key, clip)) = wanted.into_iter().find(|(k, _)| !known(k)) {
                let read = self.read_clip(key, clip, game, &object.name, log);
                self.stash.push(read);
                self.take_up_props(clip, game, &object.name, log);
            }
        }

        // Edits made by hand: a change poses the character again from
        // the bones as loaded, so a bone no longer edited goes back.
        // The keys of the scene's sequence at the clock's time, over the
        // pose by hand: the bones' while FK is on, the IK targets' while IK
        // is, and the hands', the face's and the skin effects' always.
        let start = self.chara.face.as_ref().map(|f| f.start).unwrap_or_default();
        let time = match clock.solo {
            Some((solo, time)) if solo == self.id => time,
            _ => clock.time,
        };
        // The clip baked to keys poses her in the clip's place while it
        // is on, whatever FK is: each bone's edit over the bone as loaded.
        let point = on_card.and_then(|at| {
            let p = self.playing.as_ref()?;
            Some((p.phase(at.card, at.seconds), p.pass()))
        });
        let state = pose.map(|p| p.state.as_str());
        let phase = point.map_or(0.0, |(phase, _)| phase);
        self.chara.props.show(&mut self.chara.scene, state, phase);
        let baked = baked_at(track, on_card, time, point);
        // The keys of the card that shows, on its own clock, under the
        // scene's.
        let pass = on_card.and_then(|at| {
            let clip = self
                .playing
                .as_ref()
                .map(|p| (p.is_static(), p.motion.loops(), p.pass()));
            at.card.pass(clip)
        });
        let keys = track
            .map(|t| crate::sequence::keys_shown(t, on_card, time, pass))
            .unwrap_or_default();
        let keyed = Some(keys).filter(|k| !k.is_empty()).map(|mut at| {
            let mut l = pose_layer.as_deref().cloned().unwrap_or_default();
            let (fk, ik) = (l.fk_on, l.ik_on);
            at.retain(|name, _| {
                !crate::scene_keys::is_scene_key(name)
                    && (rk_chara::channels::Channel::of_key(name).is_some()
                        || if rk_chara::pose::ik_key_target(name).is_some() {
                            ik
                        } else {
                            fk
                        })
            });
            l.with_keys_from(at, &start);
            l
        });
        let layer = keyed.as_ref().or(pose_layer.as_deref()).filter(|l| !l.is_empty());
        // A new animation, other clothes or a stop put the body somewhere
        // else at once, and the cloth nets start again there. An edit by
        // hand moves it a little, and they follow.
        let fresh = again;
        if layer != self.layer.as_ref() || baked != self.baked {
            self.layer = layer.cloned();
            self.baked = baked;
            // A bone of CharaStudio's FK table takes its edit while one of
            // its parts is on.
            let fk = &self.fk;
            let parts_of = |name: &str| fk.iter().find(|b| b.info.bone == name).map(|b| b.info.parts());
            self.edits = layer.map_or_else(Vec::new, |l| {
                l.resolve_parts(&self.chara.scene, self.chara.top, parts_of)
            });
            // The edits by hand go over the baked clip's as over the clip.
            if let Some(baked) = &self.baked {
                let (scene, top) = (&self.chara.scene, self.chara.top);
                let mut under: std::collections::BTreeMap<usize, rk_chara::pose::BoneEdit> = baked
                    .iter()
                    .filter_map(|(name, edit)| Some((scene.find(top, name)?, *edit)))
                    .collect();
                for &(node, edit) in &self.edits {
                    let below = under.entry(node).or_default();
                    *below = below.then(edit);
                }
                self.edits = under.into_iter().collect();
            }
            self.back_to_rest();
            // The face is blend shapes, set once for the layer.
            let shown = self.face_shown();
            if let Some(face) = &self.chara.face {
                face.show(&mut self.chara.scene, shown.as_ref());
            }
            self.mask_mouth(shown.as_ref());
            // Shown open and looking ahead: the blink and the gaze go on again.
            self.blink_rate = 1.0;
            self.gaze_shown = None;
            self.voice_shown = None;
            let skin = self.layer.as_ref().map(|l| l.skin).unwrap_or_default();
            self.chara.show_skin_effects(&skin);
            again = true;
        }
        // A shaft come into the mouth or gone from it shows the face again.
        let held = std::mem::take(&mut self.mouth_held_next);
        if held != self.mouth_held || self.licking_next != self.licking {
            self.mouth_held = held;
            self.licking = self.licking_next;
            let shown = self.face_shown();
            if let Some(face) = &self.chara.face {
                face.show(&mut self.chara.scene, shown.as_ref());
            }
            self.mask_mouth(shown.as_ref());
            // Shown open and looking ahead: the blink and the gaze go on again.
            self.blink_rate = 1.0;
            self.gaze_shown = None;
            self.voice_shown = None;
            again |= clock.now != Playback::Playing;
        }
        // The eyes blink and shaking highlights take a new size on the real
        // clock. While they stand still the eyes are open.
        let blinks = clock.eyes;
        if blinks {
            self.shaken = self.shake_since.elapsed().as_secs_f32();
        }
        let shown = self.face_shown();
        if let Some(start_blinks) = self.chara.face.as_ref().map(|r| r.start.blink) {
            let rate = if blinks && shown.map_or(start_blinks, |f| f.blink) {
                self.blink.rate(self.awake.elapsed().as_secs_f32())
            } else {
                1.0
            };
            let shaking = blinks && shown.is_some_and(|f| f.shaking);
            let gaze = self.gaze_next;
            let voice = self.voice_next;
            if shaking || rate != self.blink_rate || gaze != self.gaze_shown || voice != self.voice_shown {
                self.blink_rate = rate;
                self.gaze_shown = gaze;
                self.voice_shown = voice;
                if let Some(rig) = &self.chara.face {
                    rig.show_speaking(&mut self.chara.scene, shown.as_ref(), self.shaken, rate, gaze, voice);
                }
            }
        }
        // A hand pattern not loaded yet is read once.
        let hands = self.layer.as_ref().map_or([0, 0], |l| l.hands);
        for (side, pattern) in hands.into_iter().enumerate() {
            let loaded = self.chara.hands[side].as_ref().map(|c| c.pattern);
            if pattern == 0 || loaded == Some(pattern) || self.hand_problems.contains(&(side, pattern)) {
                continue;
            }
            let chara = &self.chara;
            let clip = game.hand(side, pattern).and_then(|motion| {
                rk_chara::hand_pattern::HandClip::bind(pattern, &motion, &chara.scene, chara.top, side)
            });
            match clip {
                Ok(clip) => {
                    self.chara.hands[side] = Some(clip);
                    again = true;
                }
                Err(e) => {
                    log.error(format!(
                        "{}: the hand pattern {pattern} could not be read: {e:#}",
                        object.name
                    ));
                    self.hand_problems.push((side, pattern));
                }
            }
        }

        let phase = match (&self.playing, on_card) {
            (Some(playing), Some(at)) if self.baked.is_none() => Some(playing.phase(at.card, at.seconds)),
            _ => None,
        };
        // A card that blends in mixes in what showed before it: a clip
        // not read yet, or a baked card, cuts.
        let cards = track.map_or(&[][..], |t| &t.cards);
        self.blending = on_card
            .filter(|_| phase.is_some())
            .and_then(|at| crate::sequence::before(cards, at, 1e-3))
            .and_then(|b| {
                let from = match b.shown {
                    Some(s) if s.card.baked_on().is_some() => return None,
                    Some(s) => {
                        let p = self.playing_of(s.card)?;
                        Some((clip_key(&s.card.clip, self.heights), p.phase(s.card, s.seconds)))
                    }
                    None => None,
                };
                Some(Blending { from, weight: b.weight })
            });
        let blend_moved = self.blending != self.blended;
        self.blended = self.blending.clone();
        // While the scene stands and some of its physics goes on, a
        // character moves as in a playing one, once she has settled where
        // she was put.
        let idle = clock.now != Playback::Playing
            && clock.physics.contains(&true)
            && *simulate
            && self.physics_at.is_some()
            && self.cloth_owed == 0;
        if idle && (again || phase != self.phase || blend_moved) {
            self.back_to_rest();
            self.chara.refresh_heels(&states);
            self.pose_owed = rk_chara::physics::SETTLE_FRAMES;
        }
        // The kinds that stand still settle on a new pose with the others
        // first, and then stay as they hang.
        let frozen: Vec<_> = rk_chara::physics::Belongs::ALL
            .into_iter()
            .zip(clock.physics)
            .filter(|(_, on)| idle && self.pose_owed == 0 && !on)
            .map(|(belongs, _)| belongs)
            .collect();
        self.chara.physics.freeze(&self.chara.scene, &frozen);
        self.pose_owed = if idle { self.pose_owed.saturating_sub(1) } else { 0 };
        let running = clock.now == Playback::Playing || idle;
        if running {
            // A frame as the game runs it: the physics puts its bones
            // back, the animation writes, the physics simulates.
            let moved = self.place(world, true);
            if *simulate {
                self.chara.begin_physics();
            }
            self.pose_frame(phase, &states, clock.dt);
            if *simulate {
                self.chara.end_physics(&states, clock.dt);
            }
            self.phase = phase;
            self.cloth_owed = 0;
            self.among_changed = false;
            return moved;
        }
        let lazy = !patient && *simulate && self.chara.physics.has_nets();
        let among = std::mem::take(&mut self.among_changed);
        if !again && phase == self.phase && !blend_moved {
            let moved = self.place(world, false);
            // Moved onto a chair or a bed, or with a map that came or
            // changed around it, the skirts settle on it.
            let physics = &self.chara.physics;
            if (moved || among) && *simulate && physics.advanced() && physics.has_obstacles() {
                self.chara.physics.hold_cloth(lazy);
                for _ in 0..rk_chara::physics::SETTLE_FRAMES {
                    self.chara.physics.begin_frame(&mut self.chara.scene);
                    self.chara
                        .physics
                        .end_frame(&mut self.chara.scene, rk_chara::physics::FRAME_TIME);
                }
                self.chara.physics.hold_cloth(false);
                if lazy {
                    self.cloth_owed = rk_chara::physics::SETTLE_FRAMES;
                }
            }
            if !*simulate {
                self.cloth_owed = 0;
            }
            self.settle_cloth(CLOTH_FRAMES);
            return moved;
        }
        // Nothing plays: the character is posed once and holds still.
        // Advanced Skirt Physics moves into the new pose from this one.
        let mut from: Vec<Trs> = self.chara.scene.nodes.iter().map(|n| n.local).collect();
        self.back_to_rest();
        if *simulate {
            self.chara.release_strands();
        }
        self.place(world, false);
        let top = self.chara.top;
        from[top] = self.chara.scene.nodes[top].local;
        self.chara.refresh_heels(&states);
        let motion = self.playing.is_some() && phase.is_some();
        let hands = self.layer.as_ref().is_some_and(|l| l.hands != [0, 0]);
        if motion || hands || !self.edits.is_empty() {
            // Hair and skirts settle from where they were, as CharaStudio
            // never puts them back on their rest shape for a new pose.
            self.pose_frame(phase, &states, 0.0);
            if *simulate {
                // Hair and skirts settle on the pose, as they settled on
                // the character when it was built.
                self.chara.physics.hold_cloth(lazy);
                for frame in 0..rk_chara::physics::SETTLE_FRAMES {
                    self.chara.physics.begin_frame(&mut self.chara.scene);
                    self.pose_frame(phase, &states, rk_chara::physics::FRAME_TIME);
                    let amount = (frame + 1) as f32 / (rk_chara::physics::EASE_FRAMES + 1) as f32;
                    self.chara.physics.ease(&mut self.chara.scene, &from, amount);
                    // The cloth nets start again once a new pose is
                    // reached, as in `Character::settle_pose`.
                    if fresh && frame == rk_chara::physics::EASE_FRAMES {
                        self.chara.physics.restart_cloth();
                    }
                    self.chara
                        .physics
                        .end_frame(&mut self.chara.scene, rk_chara::physics::FRAME_TIME);
                }
                self.chara.physics.hold_cloth(false);
            }
        } else if *simulate {
            // Back in the pose it was loaded in: nothing settles but the
            // nets, which start again there.
            self.chara.physics.restart_cloth();
            if !lazy {
                self.chara.physics.settle_cloth(
                    &mut self.chara.scene,
                    rk_chara::physics::SETTLE_FRAMES,
                    rk_chara::physics::FRAME_TIME,
                );
            }
        }
        if *simulate {
            self.chara.settle_strands(&states);
        }
        self.cloth_owed = if lazy { rk_chara::physics::SETTLE_FRAMES } else { 0 };
        self.settle_cloth(CLOTH_FRAMES);
        self.phase = phase;
        true
    }

    /// Reads a clip and binds it to the actor's bones.
    fn read_clip(
        &self,
        key: ClipKey,
        clip: &crate::scene::ClipRef,
        game: &mut Reader,
        name: &str,
        log: &mut Log,
    ) -> Stashed {
        match game.animation(clip) {
            Ok(motion) => {
                let bound = motion.bind(&motion::Skeleton::of_any(&self.chara.scene, self.chara.animator));
                Stashed {
                    key,
                    playing: Some(Playing { motion, bound }),
                    problem: None,
                }
            }
            Err(e) => {
                let why = format!("{e:#}");
                log.error(format!("{name}: the animation {} could not be read: {why}", clip.name));
                Stashed {
                    key,
                    playing: None,
                    problem: Some(why),
                }
            }
        }
    }

    /// Loads what an animation of AiComi's has the character hold.
    fn take_up_props(&mut self, clip: &crate::scene::ClipRef, game: &mut Reader, name: &str, log: &mut Log) {
        if !clip.bundle.starts_with(rk_chara::aicomi::animations::PREFIX) {
            return;
        }
        let chara = &mut self.chara;
        let taken = game.game().and_then(|game| {
            chara
                .props
                .take_up(game, &mut chara.scene, chara.top, &clip.state, &chara.parameters)
        });
        if let Err(e) = taken {
            log.warn(format!("{name}: {e:#}"));
        }
        let new = &chara.scene.nodes[self.rest.len()..];
        self.rest.extend(new.iter().map(|n| n.local));
    }

    /// The clip read for a card, when it is: the one that shows or one
    /// kept for another card.
    fn playing_of(&self, card: &crate::sequence::Card) -> Option<&Playing> {
        let key = clip_key(&card.clip, self.heights);
        if self.pose.as_ref() == Some(&key) {
            return self.playing.as_ref();
        }
        self.stash.iter().find(|s| s.key == key)?.playing.as_ref()
    }

    /// Settles the cloth nets for up to `frames` of the frames they are
    /// still owed.
    fn settle_cloth(&mut self, frames: u32) {
        let frames = self.cloth_owed.min(frames);
        if frames > 0 {
            self.chara
                .physics
                .settle_cloth(&mut self.chara.scene, frames, rk_chara::physics::FRAME_TIME);
            self.cloth_owed -= frames;
        }
    }
}

/// CharaStudio's table of FK bones, read from the game once.
impl Live {
    /// A character's face controllers.
    pub fn face_rig(&self, id: ObjectId) -> Option<&rk_chara::face::Rig> {
        self.actors.iter().find(|a| a.id == id)?.chara.face.as_ref()
    }

    /// The eye look pattern a character has until its pose picks one, and
    /// whether its eyes can look at all.
    pub fn card_eyes_look(&self, id: ObjectId) -> Option<i32> {
        let chara = &self.actors.iter().find(|a| a.id == id)?.chara;
        chara.gaze.as_ref().map(|_| EYES_AHEAD)
    }

    /// The main game BetterPenetration's settings, from its config.
    pub fn body_options(&self) -> rk_chara::body_collision::BodyOptions {
        self.body_options
    }

    /// How far inside her skin her body keeps a shaft, as the game's
    /// BetterPenetration config sets it.
    pub fn clipping_depth(&self) -> f32 {
        self.body_options.clipping_depth
    }

    /// The neck look pattern a character's card gives, and whether its
    /// head can turn at all.
    pub fn card_neck_look(&self, id: ObjectId) -> Option<i32> {
        let chara = &self.actors.iter().find(|a| a.id == id)?.chara;
        chara.neck.as_ref().map(|_| chara.look_patterns[1])
    }
}

/// How far a place may move, in metres, and still count as where it was:
/// re-posing one character moves the others' bones by rounding dust, and
/// reading that dust as a change would settle them again every frame.
const STILL: f32 = 1e-4;

/// Puts a hand back where it was (`hand`, its world matrix before), by
/// turning the upper arm and the forearm, the elbow bending toward where
/// it was (`elbow`): a two-bone IK.
fn keep_hand(scene: &mut rk_chara::scene::Scene, [upper, lower, hand]: [usize; 3], was: &Mat4, elbow: Vec3) {
    let rot_of = |scene: &rk_chara::scene::Scene, n: usize| scene.world_of(n).to_scale_rotation_translation().1;
    let set_world_rot = |scene: &mut rk_chara::scene::Scene, n: usize, rot: Quat| {
        let parent = scene.nodes[n].parent.map_or(Quat::IDENTITY, |p| rot_of(scene, p));
        scene.nodes[n].local.rot = (parent.inverse() * rot).normalize();
    };
    let at = |scene: &rk_chara::scene::Scene, n: usize| scene.world_of(n).w_axis.truncate();
    let (a, b, c) = (at(scene, upper), at(scene, lower), at(scene, hand));
    let goal = was.w_axis.truncate();
    let (l1, l2) = (a.distance(b), b.distance(c));
    let Some(toward) = (goal - a).try_normalize() else {
        return;
    };
    let reach = a.distance(goal).clamp((l1 - l2).abs() + 1e-4, l1 + l2 - 1e-4);
    // Where the elbow goes: on the side it was, at the angle the two
    // lengths make (law of cosines).
    let cos = ((l1 * l1 + reach * reach - l2 * l2) / (2.0 * l1 * reach)).clamp(-1.0, 1.0);
    let side = elbow - a;
    let Some(bend) = (side - toward * side.dot(toward)).try_normalize() else {
        return;
    };
    let new_elbow = a + toward * (l1 * cos) + bend * (l1 * (1.0 - cos * cos).sqrt());
    if let (Some(from), Some(to)) = ((b - a).try_normalize(), (new_elbow - a).try_normalize()) {
        let turned = Quat::from_rotation_arc(from, to) * rot_of(scene, upper);
        set_world_rot(scene, upper, turned);
    }
    let (b, c) = (at(scene, lower), at(scene, hand));
    if let (Some(from), Some(to)) = ((c - b).try_normalize(), (goal - b).try_normalize()) {
        let turned = Quat::from_rotation_arc(from, to) * rot_of(scene, lower);
        set_world_rot(scene, lower, turned);
    }
    set_world_rot(scene, hand, was.to_scale_rotation_translation().1);
}

/// How many places of an animation's loop a mouth's depth is kept for.
const STROKE_SLOTS: usize = 32;

/// How near a shaft's line a hand is when it holds the shaft, in metres.
const GRIP: f32 = 0.06;

/// The furthest a mouth leans past the animation's stroke, in metres.
const MAX_REACH: f32 = 0.2;

/// The eye look pattern of a pose that picks none: ahead. Cards often
/// save the maker's "this way", but eyes that follow the camera unasked
/// stare out of every shot.
const EYES_AHEAD: i32 = 0;

/// The eye look pattern that follows an object of the scene rather than the
/// camera: the head's "control" pattern, made for a target set from
/// outside. (Studio's own guide-object button picks pattern 4, which is
/// the H front pattern and looks ahead whatever the guide does.)
pub const EYES_ON_OBJECT: i32 = 2;

/// What BetterPenetration aims a shaft with in a frame.
#[derive(Debug, Clone, Copy, PartialEq)]
struct AimJob {
    entry: Vec3,
    end: Vec3,
    settings: rk_chara::better_penetration::Settings,
    vaginal: bool,
    /// Her body, when the shaft's end follows it rather than her waist.
    body: Option<BodyAim>,
}

impl AimJob {
    /// Whether two aims are the same but for rounding dust.
    fn near(a: Option<&AimJob>, b: Option<&AimJob>) -> bool {
        match (a, b) {
            (None, None) => true,
            (Some(a), Some(b)) => {
                a.settings == b.settings
                    && a.vaginal == b.vaginal
                    && a.entry.distance(b.entry) <= STILL
                    && a.end.distance(b.end) <= STILL
                    && a.body.is_some() == b.body.is_some()
            }
            _ => false,
        }
    }
}

/// What of her body the main game's constraint reads: her front and back
/// rows of collision points, the place's up, and her inner target.
#[derive(Debug, Clone, Copy, PartialEq)]
struct BodyAim {
    front: [rk_chara::body_collision::CollisionPoint; 3],
    back: [rk_chara::body_collision::CollisionPoint; 3],
    up: Vec3,
    inner: Vec3,
    options: rk_chara::body_collision::BodyOptions,
}

impl BodyAim {
    fn of(
        mode: rk_chara::better_penetration::Mode,
        world: &[Mat4],
        names: &std::collections::HashMap<String, usize>,
        options: rk_chara::body_collision::BodyOptions,
    ) -> Option<BodyAim> {
        use rk_chara::body_collision as bc;
        let points = bc::CollisionPoints::find(world, |n| names.get(n).copied(), &options)?;
        Some(BodyAim {
            options,
            front: points.front.try_into().ok()?,
            back: points.back.try_into().ok()?,
            up: world[mode.entry(|n| names.get(n).copied())?]
                .y_axis
                .truncate()
                .normalize_or_zero(),
            inner: world[*names.get(bc::INNER_TARGET)?].w_axis.truncate(),
        })
    }

    /// The shaft's end as the main game constrains it to her body, its
    /// root where it is posed now.
    fn end(&self, job: &AimJob, start: Vec3, base_length: f32) -> Vec3 {
        use rk_chara::better_penetration::Mode;
        use rk_chara::body_collision as bc;
        let points = bc::CollisionPoints {
            front: self.front.to_vec(),
            back: self.back.to_vec(),
        };
        let dan = bc::Dan {
            start,
            base_length,
            // A link is made only while the shaft is in her.
            penetration: true,
            bp_points: true,
            last_end: Vec3::ZERO,
            last_end_vector: Vec3::ZERO,
        };
        let partner = bc::Partner {
            reference_position: job.entry,
            reference_up: self.up,
            inner_position: self.inner,
            points: &points,
        };
        let mode = if job.vaginal { Mode::Vaginal } else { Mode::Anal };
        let options = &self.options;
        bc::adjust_dan_to_target(
            mode,
            &dan,
            &partner,
            &job.settings,
            options,
            rk_chara::better_penetration::PULL_STEP,
        )
        .end
    }
}

/// Where a character's shaft is aimed this frame: the partner, the place
/// on her, and BetterPenetration's two targets in the world.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Aim {
    pub partner: ObjectId,
    pub mode: rk_chara::better_penetration::Mode,
    pub entry: Vec3,
    pub end: Vec3,
}

impl Live {
    /// The aim of the shaft of the actor at `at`, from the others as they
    /// are posed now: the partner and place chosen in the scene, or the
    /// nearest the settings' auto-target finds, then the two targets on her
    /// bones. The actors with a shaft are updated after the others, so a
    /// partner is posed for this frame.
    /// BetterPenetration's settings of the actor at `at`: the scene's, or
    /// its card's.
    fn settings_of(&self, at: usize, scene: &Scene) -> Option<rk_chara::better_penetration::Settings> {
        let actor = &self.actors[at];
        actor.chara.shaft.as_ref()?;
        match scene.get(actor.id).map(|o| &o.content) {
            Some(Content::Character { better_penetration, .. }) => Some(
                better_penetration
                    .as_deref()
                    .copied()
                    .unwrap_or(actor.chara.better_penetration),
            ),
            _ => None,
        }
    }

    fn aim_of(&self, at: usize, scene: &Scene, held: Option<Aim>) -> Option<(Aim, AimJob)> {
        use rk_chara::better_penetration as bp;
        let actor = &self.actors[at];
        let shaft = actor.chara.shaft.as_ref()?;
        let Some(Content::Character {
            better_penetration,
            penetration_target,
            ..
        }) = scene.get(actor.id).map(|o| &o.content)
        else {
            return None;
        };
        let settings = better_penetration
            .as_deref()
            .copied()
            .unwrap_or(actor.chara.better_penetration);
        if !settings.enabled {
            return None;
        }
        // The partner chosen by hand, the plugin's auto-target, or
        // Renkatsu's own link.
        let (partner, mode) = match (penetration_target, bp::Mode::of_auto(settings.auto_target)) {
            (Some(t), _) => (Some(t.partner), t.mode),
            (None, Some(mode)) => (None, mode),
            (None, None) if settings.auto_link => {
                let (partner, mode) = self.auto_link(at, scene, shaft, held)?;
                (Some(partner), mode)
            }
            (None, None) => return None,
        };
        let posed = |a: &Actor| (a.chara.scene.world().0, bp::bones_by_name(&a.chara.scene, a.chara.top));
        let partner = match partner {
            Some(p) => p,
            None => {
                let tip = shaft.tip_in(&actor.chara.scene);
                let candidates = self
                    .actors
                    .iter()
                    .enumerate()
                    .filter(|(i, _)| *i != at)
                    .filter_map(|(_, a)| {
                        let names = bp::bones_by_name(&a.chara.scene, a.chara.top);
                        let bone = mode.entry(|n| names.get(n).copied())?;
                        Some((a.id, a.chara.scene.world_of(bone).w_axis.truncate()))
                    });
                bp::nearest(tip, shaft.base_length, candidates)?
            }
        };
        let her = self.actors.iter().find(|a| a.id == partner && a.id != actor.id)?;
        let (world, names) = posed(her);
        let (entry, end) = bp::targets(mode, &world, |n| names.get(n).copied())?;
        Some((
            Aim {
                partner,
                mode,
                entry,
                end,
            },
            AimJob {
                entry,
                end,
                settings: {
                    // What the character leaves to the plugin's config.
                    let o = &self.body_options;
                    let mut s = settings;
                    s.balls_follow = Some(s.balls_follow.unwrap_or(o.rotate_balls));
                    s.limit = Some(
                        s.limit
                            .unwrap_or(if o.limit_correction { o.max_correction } else { 0.0 }),
                    );
                    if mode == bp::Mode::Oral && !s.squish_in_mouth.unwrap_or(o.squish_oral_girth) {
                        s.girth_squish = 0.0;
                    }
                    s
                },
                vaginal: mode == bp::Mode::Vaginal,
                body: (settings.body_collision && mode != bp::Mode::Oral)
                    .then(|| {
                        let mut options = self.body_options;
                        if let Some(depth) = settings.clipping_depth {
                            options.clipping_depth = depth;
                        }
                        BodyAim::of(mode, &world, &names, options)
                    })
                    .flatten(),
            },
        ))
    }

    /// Renkatsu's own link for the shaft of the actor at `at`: where the
    /// game's H position he plays aims it in its present state, on the
    /// nearest character in reach; none when that state has him out of
    /// her; and for an animation the game does not know, the nearest of
    /// the three places in reach. The link of the last frame holds while
    /// its place stays in reach. Only a male's shown shaft links on its own.
    fn auto_link(
        &self,
        at: usize,
        scene: &Scene,
        shaft: &rk_chara::better_penetration::Shaft,
        held: Option<Aim>,
    ) -> Option<(ObjectId, rk_chara::better_penetration::Mode)> {
        use rk_chara::better_penetration as bp;
        let actor = &self.actors[at];
        // Only a male's shown shaft links on its own: a body may carry the
        // bones with CharaStudio's Son switch off, and a female's card says
        // on where Studio starts her off. A female's links by hand.
        if !actor.male || !actor.chara.clothes.son.switched_on {
            return None;
        }
        let wanted = actor
            .h_position
            .as_ref()
            .and_then(|(controller, state)| self.dan_aims.as_ref()?.aim(controller, state));
        // Without an H position he plays, only a partner snapped with him
        // is linked, and only while he plays an animation: a shaft at rest
        // reaches for no one.
        let modes: Vec<bp::Mode> = match wanted {
            Some(None) => return None,
            Some(Some(mode)) => vec![mode],
            None if actor.playing.is_some() => bp::Mode::ALL.to_vec(),
            None => return None,
        };
        let mut places = Vec::new();
        for (i, other) in self.actors.iter().enumerate() {
            if i == at || (wanted.is_none() && !scene.bound(actor.id, other.id)) {
                continue;
            }
            let names = bp::bones_by_name(&other.chara.scene, other.chara.top);
            for &mode in &modes {
                if let Some(bone) = mode.entry(|n| names.get(n).copied()) {
                    places.push((other.id, mode, other.chara.scene.world_of(bone).w_axis.truncate()));
                }
            }
        }
        let tip = shaft.tip_in(&actor.chara.scene);
        bp::nearest_place(tip, shaft.base_length, held.map(|h| (h.partner, h.mode)), &places)
    }

    /// The H position an animation is of, as the controller that names
    /// its half and the state the H scenes' lists name: named in the scene
    /// for one played from the game, or found in CharaStudio's list by the
    /// group, category and state its file was taken from. A clip of a
    /// position AnimationLoader adds is under its donor's state, as the H
    /// scenes play it.
    fn h_position_of(&mut self, project: &Project, a: &crate::scene::ClipRef) -> Option<(String, String)> {
        // A position AnimationLoader adds, played as the H scenes do: its
        // half is the top layer of the override, under the base's state.
        if let Some((bundle, controller)) = rk_chara::motion::added_layer(&a.override_bundle, &a.override_controller) {
            return Some((rk_chara::dan_look::added_key(bundle, controller), a.state.clone()));
        }
        if !a.override_controller.is_empty() {
            return Some((a.override_controller.clone(), a.state.clone()));
        }
        // The state the H scenes' lists name, for a clip of a position
        // AnimationLoader adds.
        let h_state = |library: Option<&rk_chara::animations::Library>, controller: &str, state: &str| {
            library.map_or(state, |l| l.h_state(controller, state)).to_owned()
        };
        let Some(file) = own_file(project, a) else {
            // One played from the game: AnimationLoader's halves are named
            // by their own bundle and controller.
            let library = self.h_library.as_deref()?;
            let key = rk_chara::dan_look::added_key(&a.bundle, &a.controller);
            return library.is_added_position(&key).then(|| {
                let state = h_state(Some(library), &key, &a.state);
                (key, state)
            });
        };
        if let Some(known) = self.h_positions.get(&file) {
            return known.clone();
        }
        let found = (|| {
            let meta = rk_chara::animation_file::read_meta(&file).ok()?;
            if !meta.h {
                return None;
            }
            let library = self.h_library.as_deref();
            // A file that names its half says it itself.
            if !meta.position.is_empty() {
                let state = h_state(library, &meta.position, &meta.state);
                return Some((meta.position.clone(), state));
            }
            let library = library?;
            library
                .entries
                .iter()
                .find(|e| {
                    e.h && e.state == meta.state
                        && e.controller == meta.controller
                        && library.group_name(e.group) == meta.group
                        && {
                            // The list names a category after its group.
                            let category = library.category_name(e.group, e.category);
                            category == meta.category || category == format!("{}: {}", meta.group, meta.category)
                        }
                })
                .map(|e| {
                    let controller = e.position_controller().into_owned();
                    let state = h_state(Some(library), &controller, &e.state);
                    (controller, state)
                })
        })();
        // Not cached before the list is read, so that it is tried again.
        if self.h_library.is_some() {
            self.h_positions.insert(file, found.clone());
        }
        found
    }

    /// Where each character's eyes look this frame: toward the view's
    /// camera, as Studio gives the eye look its camera for a target, by
    /// the pattern of the character's pose, or else ahead.
    fn look(&mut self, scene: &Scene) {
        let camera = self.cam.orbit.camera().eye;
        // Where each character's head is, for eyes that look at one.
        let heads: Vec<(ObjectId, Vec3)> = self
            .actors
            .iter()
            .filter_map(|a| {
                let head = a.chara.scene.find(a.chara.top, "cf_j_head")?;
                Some((a.id, a.chara.scene.world_of(head).w_axis.truncate()))
            })
            .collect();
        for actor in &mut self.actors {
            let now = std::time::Instant::now();
            // The game skips a frame without time; a long pause counts as
            // a tenth of a second, as a frame cannot jump the eyes further.
            let dt = (now - actor.gaze_clock).as_secs_f32().min(0.1);
            actor.gaze_clock = now;
            actor.look_at = camera;
            // A frame that did not pose the character turns the head here,
            // from the pose it holds; the eyes then look from the head.
            let posed = std::mem::take(&mut actor.neck_done);
            let necking = !posed && actor.turn_neck(dt, false);
            let simulates = scene
                .get(actor.id)
                .is_some_and(|o| matches!(o.content, Content::Character { simulate: true, .. }));
            if necking && simulates {
                actor.hair_owed = rk_chara::physics::SETTLE_FRAMES;
            } else if posed || !simulates {
                actor.hair_owed = 0;
            }
            let swings = actor.hair_owed > 0;
            if swings {
                actor.hair_owed -= 1;
                actor.swing_hair(dt);
            }
            let pattern = actor
                .layer
                .as_ref()
                .and_then(|l| l.eyes_look)
                .unwrap_or(EYES_AHEAD)
                .max(0) as usize;
            // The object the eyes follow in Studio's object pattern: a
            // character's head, or any other object where it stands. With
            // none, or itself, the camera, as Studio's guide starts there.
            let target = actor
                .layer
                .as_ref()
                .and_then(|l| l.eyes_target)
                .map(ObjectId)
                .filter(|&id| pattern == EYES_ON_OBJECT as usize && id != actor.id);
            let eyes_at = target
                .and_then(|id| {
                    let head = heads.iter().find(|(h, _)| *h == id).map(|(_, p)| *p);
                    head.or_else(|| scene.get(id).map(|_| scene.world(id).w_axis.truncate()))
                })
                .unwrap_or(camera);
            let chara = &mut actor.chara;
            let Some(gaze) = chara.gaze.as_mut() else { continue };
            // The few bones the eyes read, not the whole skeleton's.
            let scene = &chara.scene;
            let parents = |n: usize| scene.nodes[n].parent;
            let rates = gaze.update(&|n| scene.world_of(n), &parents, eyes_at, pattern, dt);
            let moved = actor.gaze_next.is_none_or(|(h, v)| {
                (h[0] - rates.0[0]).abs() + (h[1] - rates.0[1]).abs() + (v - rates.1).abs() > 1e-4
            });
            actor.gazing = moved || necking || swings;
            if moved {
                actor.gaze_next = Some(rates);
            }
        }
    }

    /// Whose shoes are off this frame: a character's whose card under the
    /// clock plays her half of a position on AnimationLoader's footjob
    /// list, while the scene plays or is paused. The list and, for it,
    /// CharaStudio's list are read the first time a card plays.
    fn shoes_off(&mut self, scene: &Scene, clock: &Clock, project: &Project, games: &mut Games, mods: &Path) {
        let stopped = clock.now == Playback::Stopped;
        let under = |a: &Actor| scene.sequence.card_at(a.id, clock.time).is_some();
        if !stopped && self.foot_jobs.is_none() && self.actors.iter().any(under) {
            let read = games.get(mods).ok().and_then(|game| {
                let config = rk_core::Config::load().ok()?;
                Some(rk_chara::foot_job::FootJobs::read(game, &config.game_dir))
            });
            let feet = read.unwrap_or_default();
            if !feet.is_empty() && self.h_library.is_none() {
                if let Ok(game) = games.get(mods) {
                    self.h_library = Some(std::sync::Arc::new(rk_chara::animations::Library::of_koikatsu(game)));
                }
            }
            self.foot_jobs = Some(std::sync::Arc::new(feet));
        }
        let feet = self.foot_jobs.clone().filter(|f| !f.is_empty());
        for i in 0..self.actors.len() {
            let off = feet.as_ref().is_some_and(|feet| {
                let id = self.actors[i].id;
                scene.sequence.shoes_off(id, clock.time, stopped, |clip| {
                    self.h_position_of(project, clip)
                        .is_some_and(|(controller, _)| feet.takes_shoes_off(&controller))
                })
            });
            self.actors[i].shoes_off = off;
        }
    }

    /// The heights those in an H position play at, however many they are:
    /// a male at the height of the female his part goes by, as
    /// `HActionBase` sets it and AiComi's lists say which, and two females
    /// together each with the other's height as well. CharaStudio leaves
    /// each at its own, so those of different heights miss each other.
    fn pair_heights(
        &mut self,
        scene: &Scene,
        time: f32,
        project: &Project,
        games: &mut Games,
        mods: &Path,
    ) -> Vec<Option<Arc<rk_chara::dan_look::Pairing>>> {
        let parts: Vec<_> = (0..self.actors.len())
            .map(|i| {
                let shown = scene.sequence.shown_at(self.actors[i].id, time)?;
                self.h_part_of(project, &shown.card.clip, games, mods)
            })
            .collect();
        let tall: Vec<f32> = self.actors.iter().map(|a| a.chara.parameters.height).collect();
        let bound = |a: usize, b: usize| scene.bound(self.actors[a].id, self.actors[b].id);
        let heights = heights_together(&parts, &tall, bound);
        for (actor, heights) in self.actors.iter_mut().zip(heights) {
            actor.heights = heights;
        }
        parts
    }

    /// What everyone's hands and feet hold on to in the coming frame: spots
    /// on themselves, and on whoever is in the same position at the same
    /// place, wherever that body has them.
    fn hold_on(
        &mut self,
        scene: &Scene,
        time: f32,
        parts: &[Option<Arc<rk_chara::dan_look::Pairing>>],
        project: &Project,
        games: &mut Games,
        mods: &Path,
    ) {
        let worlds: Vec<Mat4> = self.actors.iter().map(|a| scene.world_by(a.id, &self.poses)).collect();
        for i in 0..self.actors.len() {
            let id = self.actors[i].id;
            let Some(shown) = scene.sequence.shown_at(id, time) else {
                continue;
            };
            let Some(ties) = self.ties_of(project, &shown.card.clip, parts[i].as_deref(), games, mods) else {
                continue;
            };
            let bound = |j: usize| scene.bound(id, self.actors[j].id);
            let others: Vec<Option<usize>> = parts[i].as_ref().map_or_else(Vec::new, |part| {
                let here = |j: usize| together(worlds[i], worlds[j], bound(j));
                part.others
                    .iter()
                    .map(|wanted| who_plays(parts, i, wanted, bound, here))
                    .collect()
            });
            let mut held = rk_chara::ties::Held {
                sliders: others
                    .iter()
                    .map(|o| o.map_or_else(Vec::new, |j| self.actors[j].chara.sliders.clone()))
                    .collect(),
                weight: 1.0,
                ..Default::default()
            };
            for (n, other) in others.iter().enumerate() {
                let limbs: Vec<usize> = (0..rk_chara::ties::LIMBS)
                    .filter(|&l| ties.holds[l].who == n + 1 && !ties.holds[l].spot.is_empty())
                    .collect();
                let Some(j) = other.filter(|_| !limbs.is_empty()) else {
                    continue;
                };
                let Some(at) = scene.sequence.shown_at(self.actors[j].id, time) else {
                    continue;
                };
                let names: Vec<&str> = limbs.iter().map(|&l| ties.holds[l].spot.as_str()).collect();
                if let Some((spots, foreign)) = self.actors[j].spots(&names, worlds[j], &at) {
                    held.mixed |= foreign;
                    for (l, spot) in limbs.into_iter().zip(spots) {
                        held.spots[l] = spot;
                    }
                }
            }
            held.ties = ties;
            let own = self.actors[i].playing_of(shown.card);
            held.mixed |= own.is_some_and(|p| p.bound.needs_helpers());
            self.actors[i].held_next = Some(held);
        }
    }

    /// What a part of a position holds on to: from its file, or from the
    /// games' tables for one played from what is installed and for a file
    /// that does not say.
    fn ties_of(
        &mut self,
        project: &Project,
        a: &crate::scene::ClipRef,
        part: Option<&rk_chara::dan_look::Pairing>,
        games: &mut Games,
        mods: &Path,
    ) -> Option<Arc<rk_chara::ties::Ties>> {
        let file = own_file(project, a);
        if file.is_none() && a.override_controller.is_empty() {
            return None;
        }
        let key = file.clone().unwrap_or_else(|| {
            Path::new(&a.bundle)
                .join(&a.controller)
                .join(&a.override_controller)
                .join(&a.state)
        });
        if let Some(known) = self.h_ties.get(&key) {
            return known.clone();
        }
        let stored = file
            .as_ref()
            .and_then(|f| rk_chara::animation_file::Stored::read(f).ok());
        let said = stored.as_ref().and_then(|s| s.ties.clone());
        let found = if said.is_some() || (file.is_some() && stored.as_ref().is_none_or(|s| !s.meta.h)) {
            said
        } else {
            let position = self.h_position_of(project, a);
            let bundle = stored.map_or_else(|| a.bundle.clone(), |s| s.meta.bundle);
            position.and_then(|(controller, state)| {
                let game = games.get(mods).ok()?;
                let others = part.map_or(&[][..], |p| &p.others);
                let found = self.h_tables.of(game, &bundle, &controller, &state, others);
                found.map(Arc::new)
            })
        };
        self.h_ties.insert(key, found.clone());
        found
    }

    /// The part of an H position an animation is and who else is in it:
    /// from its file, or from the games' lists for one played from what is
    /// installed and for a file that does not say.
    fn h_part_of(
        &mut self,
        project: &Project,
        a: &crate::scene::ClipRef,
        games: &mut Games,
        mods: &Path,
    ) -> Option<std::sync::Arc<rk_chara::dan_look::Pairing>> {
        let file = own_file(project, a);
        if file.is_none() && a.override_controller.is_empty() {
            return None;
        }
        let key = file
            .clone()
            .unwrap_or_else(|| Path::new(&a.bundle).join(&a.controller).join(&a.override_controller));
        if let Some(known) = self.h_parts.get(&key) {
            return known.clone();
        }
        let meta = file.as_ref().and_then(|f| rk_chara::animation_file::read_meta(f).ok());
        let said = meta.as_ref().and_then(|m| m.pairing());
        let found = if said.is_some() || meta.as_ref().is_some_and(|m| !m.h) || (file.is_some() && meta.is_none()) {
            said
        } else {
            let game = games.get(mods).ok()?;
            if self.h_library.is_none() {
                self.h_library = Some(std::sync::Arc::new(rk_chara::animations::Library::of_koikatsu(game)));
            }
            let casts = self
                .casts
                .get_or_insert_with(|| std::sync::Arc::new(rk_chara::dan_look::Halves::read_all(game)))
                .clone();
            self.h_position_of(project, a)
                .and_then(|(controller, _)| casts.pairing(&controller))
        };
        let found = found.map(std::sync::Arc::new);
        self.h_parts.insert(key, found.clone());
        found
    }

    /// Where a character's shaft is aimed this frame, if anywhere.
    /// The character whose shaft is linked to `her` this frame.
    pub fn shaft_on(&self, her: ObjectId) -> Option<ObjectId> {
        self.aims.iter().find(|(_, a)| a.partner == her).map(|(him, _)| *him)
    }

    pub fn aim(&self, id: ObjectId) -> Option<Aim> {
        self.aims.iter().find(|(who, _)| *who == id).map(|(_, aim)| *aim)
    }
}

/// A set of pattern pictures of a character.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Pictures {
    Eyebrows,
    Eyes,
    Mouth,
}

impl Pictures {
    /// The picture's size in pixels.
    pub fn size(self) -> [u32; 2] {
        let _ = self;
        [192, 96]
    }
}

/// The background of the pattern pictures.
const PICTURE_BACKGROUND: [f64; 4] = [0.16, 0.16, 0.17, 1.0];

impl Live {
    /// A character's pictures of a set, made on a coming frame when they
    /// are not yet.
    pub fn pictures(&mut self, id: ObjectId, set: Pictures) -> Option<&[(i32, Arc<egui::ColorImage>)]> {
        let actor = self.actors.iter_mut().find(|a| a.id == id)?;
        if !actor.pictures.contains_key(&set) && !actor.pictures_wanted.contains(&set) {
            actor.pictures_wanted.push(set);
        }
        actor.pictures.get(&set).map(Vec::as_slice)
    }

    /// Makes the pictures asked for: the character with each pattern in
    /// turn, seen up close, then as she was.
    fn make_pictures(&mut self) {
        for at in 0..self.actors.len() {
            let Some(set) = self.actors[at].pictures_wanted.pop() else {
                continue;
            };
            let size = set.size();
            let actor = &mut self.actors[at];
            let mut made = Vec::new();
            let face_set = set;
            // The pictures show the face as loaded, whatever the scene's
            // pose: the bones go back to their loaded places for them.
            let posed: Vec<Trs> = actor.chara.scene.nodes.iter().map(|n| n.local).collect();
            for (node, rest) in actor.chara.scene.nodes.iter_mut().zip(&actor.rest) {
                node.local = *rest;
            }
            let (Some(rig), Some(camera)) = (actor.chara.face.clone(), face_camera(&actor.chara, face_set)) else {
                for (node, local) in actor.chara.scene.nodes.iter_mut().zip(&posed) {
                    node.local = *local;
                }
                actor.pictures.insert(set, Vec::new());
                continue;
            };
            let env = picture_light(&actor.chara, &camera);
            // Without hair and accessories, which hide the brows and eyes
            // in many cards; the face alone, as on a mannequin.
            let shown: Vec<bool> = actor.chara.scene.renderers.iter().map(|r| r.enabled).collect();
            for r in &mut actor.chara.scene.renderers {
                if matches!(
                    r.part,
                    rk_chara::scene::Part::Hair(_) | rk_chara::scene::Part::Accessory(_)
                ) {
                    r.enabled = false;
                }
            }
            let now = actor.layer.as_ref().and_then(|l| l.face);
            let base = now.unwrap_or(rig.start);
            let kind = match face_set {
                Pictures::Eyebrows => Kind::Eyebrows,
                Pictures::Eyes => Kind::Eyes,
                _ => Kind::Mouth,
            };
            for pattern in rig.choices(kind) {
                let mut face = base;
                match face_set {
                    Pictures::Eyebrows => face.eyebrows = pattern,
                    Pictures::Eyes => {
                        face.eyes = pattern;
                        face.blink = true;
                    }
                    _ => {
                        face.mouth = pattern;
                        // Open enough for the pattern's shape to show.
                        face.mouth_open = face.mouth_open.max(0.5);
                    }
                }
                rig.show(&mut actor.chara.scene, Some(&face));
                let draws = actor.chara.scene.pose();
                if let Ok(rgba) = self
                    .renderer
                    .render(&draws, &camera, &env, size[0], size[1], PICTURE_BACKGROUND)
                {
                    made.push((pattern, picture(size, &rgba)));
                }
            }
            rig.show(&mut actor.chara.scene, now.as_ref());
            for (node, local) in actor.chara.scene.nodes.iter_mut().zip(&posed) {
                node.local = *local;
            }
            for (r, on) in actor.chara.scene.renderers.iter_mut().zip(shown) {
                r.enabled = on;
            }
            actor.pictures.insert(set, made);
        }
    }
}

/// The light the pattern pictures are taken in, the same for every scene:
/// the character's own shading, one light from in front of the face and a
/// little above, no shadows and none of the scene's effects.
fn picture_light(chara: &rk_chara::Character, camera: &Camera) -> Environment {
    let toward = (camera.eye - camera.target).normalize_or_zero();
    let light = (toward + camera.up.normalize_or_zero() * 0.4).normalize_or_zero();
    let mut env = Environment {
        ramp: chara.ramp.clone(),
        light_dir: Some(light.to_array()),
        effects: None,
        ..Environment::default()
    };
    env.shadows.enabled = false;
    env
}

/// RGBA bytes as an image for the interface.
fn picture(size: [u32; 2], rgba: &[u8]) -> Arc<egui::ColorImage> {
    Arc::new(egui::ColorImage::from_rgba_unmultiplied(
        [size[0] as usize, size[1] as usize],
        rgba,
    ))
}

/// A camera close in front of the face: on the eyes, a little above them
/// for the eyebrows, below them for the mouth.
fn face_camera(chara: &rk_chara::Character, set: Pictures) -> Option<Camera> {
    let (world, _) = chara.scene.world();
    let eye = |name: &str| Some(world[chara.scene.find(chara.top, name)?].w_axis.truncate());
    let eyes = (eye("cf_J_Eye_tx_L")? + eye("cf_J_Eye_tx_R")?) * 0.5;
    let face = world[chara.scene.find(chara.top, "cf_J_FaceBase")?];
    let forward = face.z_axis.truncate().normalize_or_zero();
    let up = face.y_axis.truncate().normalize_or_zero();
    let target = match set {
        Pictures::Eyebrows => eyes + up * 0.03,
        Pictures::Mouth => eye("cf_J_MouthMove")?,
        _ => eyes,
    };
    // Both eyes, or both eyebrows, filling the width; the mouth with a
    // little of the cheeks and chin around it.
    let fov_y_deg = match set {
        Pictures::Mouth => 7.0,
        _ => 12.5,
    };
    // Straight at the face, in its own space.
    Some(Camera {
        eye: target + forward * 0.3,
        target,
        fov_y_deg,
        up,
    })
}

/// Reads for an actor what it has not loaded yet.
struct Reader<'a> {
    games: &'a mut Games,
    mods: &'a Path,
    project: &'a Project,
    body: motion::Parameters,
    heights: Heights,
}

impl Reader<'_> {
    fn game(&mut self) -> Result<&rk_vfs::Game> {
        self.games.get(self.mods)
    }

    /// A clip one of its cards plays.
    fn animation(&mut self, clip: &crate::scene::ClipRef) -> Result<Motion> {
        let mut parameters = self.body.with_options(clip.options);
        parameters.height = self.heights.own.unwrap_or(parameters.height);
        parameters.other = self.heights.other;
        // The project's own file first; what is installed plays an
        // animation the project never copied.
        if let Some(file) = own_file(self.project, clip) {
            return rk_chara::animation_file::Stored::read(&file)?.motion(&parameters);
        }
        if clip.state.is_empty() {
            anyhow::bail!(
                "{} is gone from the project",
                clip.file.as_deref().unwrap_or("its file")
            );
        }
        motion::load(
            self.game()?,
            &clip.bundle,
            &clip.controller,
            &clip.state,
            clip.over(),
            &parameters,
        )
    }

    /// A hand's pattern, by hand (0 left, 1 right) and number.
    fn hand(&mut self, side: usize, pattern: i32) -> Result<Motion> {
        let game = self.game()?;
        let anime = hand_lists(game)[side]
            .get(&pattern)
            .with_context(|| format!("the game has no hand pattern {pattern}"))?;
        motion::load(
            game,
            &anime.bundle,
            &anime.controller,
            &anime.clip,
            None,
            &Default::default(),
        )
    }
}

/// CharaStudio's hand patterns of the game and its mods, read once.
pub fn hand_lists(game: &rk_vfs::Game) -> &'static rk_chara::hand_pattern::Lists {
    HAND_LISTS.get_or_init(|| rk_chara::hand_pattern::read(game))
}

/// The hand patterns, once something has read them.
pub fn hand_lists_read() -> Option<&'static rk_chara::hand_pattern::Lists> {
    HAND_LISTS.get()
}

static HAND_LISTS: std::sync::OnceLock<rk_chara::hand_pattern::Lists> = std::sync::OnceLock::new();

fn fk_table(game: &rk_vfs::Game) -> &'static std::collections::BTreeMap<i32, rk_chara::bone_info::BoneInfo> {
    static TABLE: std::sync::OnceLock<std::collections::BTreeMap<i32, rk_chara::bone_info::BoneInfo>> =
        std::sync::OnceLock::new();
    TABLE.get_or_init(|| rk_chara::bone_info::read(game))
}

/// The animation file of the project that a scene's animation names,
/// when it names one that is there. A link of Renkatsu 0.1.4 is no such
/// file: it plays from what is installed.
pub fn own_file(project: &Project, animation: &crate::scene::ClipRef) -> Option<PathBuf> {
    let file = animation.file.as_deref()?;
    let path = project.resolve(Path::new(file));
    let ours = path
        .extension()
        .is_some_and(|x| x.eq_ignore_ascii_case(rk_chara::animation_file::EXTENSION));
    (ours && path.is_file()).then_some(path)
}

/// Whether each accessory of a built character shows: as switched by hand
/// in the scene, or else as Accessory States shows it at `states`.
pub fn accessories_shown(
    built: &rk_chara::accessories::Accessories,
    states: &States,
    by_hand: &[crate::scene::AccessoryShown],
    outfit: usize,
) -> Vec<bool> {
    built
        .list
        .iter()
        .zip(built.defaults(states))
        .map(|(a, default)| crate::scene::accessory_shown(by_hand, outfit, a.slot).unwrap_or(default))
        .collect()
}

/// What the Properties panel shows about a built character.
#[derive(Debug, Clone)]
pub struct Built {
    /// The outfit it was built in, and its accessories.
    pub outfit: usize,
    pub accessories: rk_chara::accessories::Accessories,
    pub outfits: usize,
    /// The names More Outfits gives the outfits, by outfit number.
    pub outfit_names: std::collections::BTreeMap<usize, String>,
    /// Each outfit has shoes for indoors and others for outdoors.
    pub two_pairs: bool,
    /// It wears a skirt Advanced Skirt Physics can move.
    pub skirt: bool,
    pub warnings: usize,
    /// What the worn clothes say about their states.
    pub worn: cs::Worn,
    /// The animation the character is in: whether it holds one pose,
    /// whether it loops and how long one pass is.
    pub animation: Option<(bool, bool, f32)>,
    /// Why the character's animation could not be read.
    pub animation_problem: Option<String>,
    /// The body blend the character's own card gives its animations.
    pub parameters: rk_chara::motion::Parameters,
    /// The body carries the mask liquid levels are read against. The
    /// game's male body does not, so nothing of them shows on it.
    pub liquid_mask: bool,
    /// The skin effects' pictures can be laid on the skin.
    pub skin_effects: bool,
    /// BetterPenetration's settings from the card, when the body has a
    /// shaft.
    pub better_penetration: Option<rk_chara::better_penetration::Settings>,
    /// The body has belly bones a BetterPenetration bulge pushes.
    pub belly: bool,
    /// The body has the bones a vaginal or anal pull moves.
    pub pull_bones: bool,
}

/// How long an answer of `Live::meets` is good for.
const MET_FOR: std::time::Duration = std::time::Duration::from_millis(100);

struct Met {
    id: ObjectId,
    ray: (Vec3, Vec3),
    far: Option<f32>,
    at: std::time::Instant,
}

pub struct Live {
    /// Cut-out edges are smoothed, from the settings.
    pub smooth_edges: bool,
    renderer: Renderer,
    render_state: egui_wgpu::RenderState,
    actors: Vec<Actor>,
    /// Each shaft's aim this frame, by character.
    aims: Vec<(ObjectId, Aim)>,
    /// Where the game's H positions aim a shaft, once read, and
    /// CharaStudio's list, which tells the position an animation file was
    /// taken from; the position of each file, once found.
    dan_aims: Option<std::sync::Arc<rk_chara::dan_look::Aims>>,
    /// `dan_aims` has AiComi's as well.
    aicomi_aims: bool,
    /// The main game BetterPenetration's settings for her body, from its
    /// config in the game folder, read with the H positions.
    body_options: rk_chara::body_collision::BodyOptions,
    h_library: Option<std::sync::Arc<rk_chara::animations::Library>>,
    whole_library: Option<std::sync::Arc<rk_chara::animations::Library>>,
    /// The halves of the positions AnimationLoader takes her shoes off
    /// for, read once a card plays.
    foot_jobs: Option<std::sync::Arc<rk_chara::foot_job::FootJobs>>,
    h_positions: std::collections::HashMap<std::path::PathBuf, Option<(String, String)>>,
    /// The part of an H position each animation that played is, once found.
    h_parts: std::collections::HashMap<std::path::PathBuf, Option<std::sync::Arc<rk_chara::dan_look::Pairing>>>,
    /// Who takes part in each position the games' lists have, read for the
    /// first animation that does not say it itself.
    casts: Option<std::sync::Arc<rk_chara::dan_look::Halves>>,
    /// What each animation asked for holds on to, by its file or by where
    /// it is installed.
    h_ties: std::collections::HashMap<std::path::PathBuf, Option<Arc<rk_chara::ties::Ties>>>,
    /// The games' tables of it.
    h_tables: rk_chara::ties::Lookup,
    /// The map as the characters' skirts rest on it, and what it was made
    /// from, so that it is made again only when the map moves.
    obstacles: Option<(ObstaclesKey, std::sync::Arc<rk_chara::physics::cloth::Obstacles>)>,
    /// Characters that could not be built, with what was tried and why, so
    /// that they are not tried again every frame.
    failed: Vec<(ObjectId, Recipe, String)>,
    /// The characters being built, in the order they were asked for.
    pending: Vec<Pending>,
    /// Wait for every build where it is asked for, as scripted pictures
    /// and the previews do, and upload as the draw needs it.
    pub patient: bool,
    /// Something was still to come at the last `follow`.
    loading: bool,
    /// How the builds show while they run.
    pub show_builds: Show,
    /// Textures of new characters that still wait for the GPU.
    uploads_left: usize,
    /// The look the characters are drawn in.
    look: crate::scene::Look,
    /// The scene has another look, whose shaders are not there yet.
    relighting: bool,
    target: Option<Target>,
    pub cam: ViewCamera,
    /// An object is being dragged in the viewport: the camera stays where
    /// it is instead of going with what it is focused on.
    pub hold_camera: bool,
    /// The characters outlined as selected, set by the viewport each frame.
    pub outlines: Vec<Outline>,
    /// What the outlined hotspots are on.
    on_flags: Vec<Found>,
    met: std::cell::RefCell<Vec<Met>>,
    /// The light goes to that of the scene bit by bit.
    glide: Option<Glide>,
    /// The layer the transform gizmo is drawn into.
    gizmo: GizmoPass,
    /// The layer the grid on the ground is drawn into.
    grid: GridPass,
    /// The onion skin's layer, while it is on.
    ghost_layer: Option<GhostLayer>,
    /// The scene's picture keeps its depth, which the grid is drawn
    /// behind.
    pub keep_depth: bool,
    /// The seconds played since the stop, as last followed: what AiComi's
    /// materials that move by themselves are at.
    clock: f32,
    /// The map's moving objects play (the Play menu's Map objects).
    pub map_motion: bool,
    /// How long the map's objects moved since the scene last played.
    map_idle: f32,
    /// Whether the eyes blinked in the last frame (`Clock::eyes`).
    blinks: bool,
    /// The camera was framed on a character once.
    framed: bool,
    /// The first framing was looked at against the map's walls and
    /// furniture: it is turned to see past them once.
    pub view_checked: bool,
    /// The way the camera faces before anything is framed.
    first_orbit: Orbit,
    /// The colour tables of Studio's colour filters, once they were looked
    /// for in the game; empty when the game has none.
    filters: Option<Filters>,
    /// The job reading `filters`, apart from any character: a scene of a
    /// map alone takes its colour filter too.
    reading_luts: Option<Handle<Filters>>,
    /// The colour table of AiComi's maps, once an ARP scene looked for it;
    /// `None` inside when AiComi's content is not here.
    ac_table: Option<Option<Arc<Image>>>,
    reading_ac_table: Option<Handle<Option<Arc<Image>>>>,
    /// Where the bones are that objects are attached to, as of the last
    /// frame followed.
    poses: Poses,
    /// The scene's map.
    map: MapState,
}

/// How the viewport outlines what is selected, and a game what can be
/// clicked.
pub struct Outline {
    pub objects: Vec<ObjectId>,
    /// Straight RGBA, linear in an editor and as shown in a game.
    pub color: [f32; 4],
    /// That of a second line around the first.
    pub edge: [f32; 4],
    /// The same, laid over them.
    pub fill: [f32; 4],
    /// In pixels of the picture.
    pub width: f32,
    pub edge_width: f32,
    /// How much shows where something else stands in front, from 0 to 1.
    pub behind: f32,
    /// The outline of a game, which is around furniture too.
    pub in_game: bool,
}

/// Edits by bone name and the FK parts they need, from `Live::baked_edits`.
pub type Baked = (Vec<(String, BoneEdit)>, Vec<Part>);

impl Live {
    /// A renderer on the window's device, with nothing to draw yet.
    /// Gives back the picture egui was shown, when this renderer goes
    /// away before the window does.
    pub fn release(&mut self) {
        if let Some(target) = self.target.take() {
            self.render_state.renderer.write().free_texture(&target.id);
        }
        self.gizmo.release(&self.render_state);
        self.grid.release(&self.render_state);
        self.release_ghosts();
    }

    /// Whether a character or the map is still being built.
    pub fn building(&self) -> bool {
        !self.pending.is_empty() || self.map.pending.is_some()
    }

    /// Whether something is still to come before the picture shows all of
    /// the scene: it builds, or goes to the graphics card.
    pub fn arriving(&self) -> bool {
        self.building() || self.actors.iter().any(|a| !a.warm)
    }

    /// Whether the map is still being built, or its light is.
    pub fn map_arrives(&self) -> bool {
        self.map.pending.is_some()
    }

    /// How `scene` is drawn now, part of the way through a glide too.
    pub fn lit(&self, scene: &Scene) -> Lit {
        let to = self.lit_at_last(scene);
        let Some(glide) = &self.glide else { return to };
        let (scene, effects) = glide.at(scene, &to);
        Lit::of(&scene, effects, self.renderer.map_sun())
    }

    fn lit_at_last(&self, scene: &Scene) -> Lit {
        let effects = scene_effects(scene, self.filters.as_ref(), self.map_look(scene));
        Lit::of(scene, effects, self.renderer.map_sun())
    }

    /// Lights the scene as it was lit in `from`, and from there as it is,
    /// over `seconds`. Gives false where the light can only be faded over,
    /// and leaves it at once then.
    pub fn glide(&mut self, scene: &Scene, from: Lit, seconds: f32) -> bool {
        self.glide = None;
        let rebuilt = self.map.set.as_ref().is_some_and(|(id, recipe)| {
            let time = match scene.get(*id).map(|o| &o.content) {
                Some(Content::Map { time, .. }) => *time,
                _ => return false,
            };
            time != recipe.time && scene.shown(*id)
        });
        let glides = !rebuilt && from.glides_to(&self.lit_at_last(scene));
        if glides {
            self.glide = Some(Glide::new(from, seconds));
        }
        glides
    }

    /// The light is that of the scene from here on.
    pub fn end_glide(&mut self) {
        self.glide = None;
    }

    pub fn pass(&mut self, seconds: f32) {
        if let Some(glide) = self.glide.as_mut() {
            glide.pass(seconds);
            if glide.over() {
                self.glide = None;
            }
        }
    }

    /// Another renderer on the same device with a scene of its own, for a
    /// preview beside the viewport. It waits for its builds.
    pub fn sibling(&self) -> Result<Live> {
        let mut live = Live::new(&self.render_state)?;
        live.patient = true;
        Ok(live)
    }

    pub fn new(render_state: &egui_wgpu::RenderState) -> Result<Live> {
        let renderer = Renderer::with_device(render_state.device.clone(), render_state.queue.clone())?;
        // Until a character arrives, the view of a standing person.
        let empty = Camera::frame(Vec3::new(-0.4, 0.0, -0.2), Vec3::new(0.4, 1.5, 0.2), 16.0 / 9.0, 0.0);
        Ok(Live {
            aims: Vec::new(),
            dan_aims: None,
            aicomi_aims: false,
            body_options: Default::default(),
            h_library: None,
            whole_library: None,
            foot_jobs: None,
            h_positions: Default::default(),
            h_parts: Default::default(),
            h_ties: Default::default(),
            h_tables: Default::default(),
            casts: None,
            smooth_edges: true,
            renderer,
            render_state: render_state.clone(),
            actors: Vec::new(),
            obstacles: None,
            failed: Vec::new(),
            pending: Vec::new(),
            patient: false,
            loading: false,
            show_builds: Show::Notice,
            uploads_left: 0,
            look: Default::default(),
            relighting: false,
            target: None,
            cam: ViewCamera::new(Orbit::from_camera(&empty), None),
            first_orbit: Orbit::from_camera(&empty),
            hold_camera: false,
            outlines: Vec::new(),
            on_flags: Vec::new(),
            met: Default::default(),
            glide: None,
            gizmo: GizmoPass::new(&render_state.device),
            grid: GridPass::new(&render_state.device),
            ghost_layer: None,
            keep_depth: false,
            clock: 0.0,
            map_motion: true,
            map_idle: 0.0,
            blinks: false,
            framed: false,
            view_checked: true,
            filters: None,
            reading_luts: None,
            ac_table: None,
            reading_ac_table: None,
            poses: Poses::default(),
            map: MapState::default(),
        })
    }

    /// Drops everything built, for another project: its scene's objects
    /// may carry the ids of the last one's, and its mods are its own.
    pub fn reset(&mut self) {
        if !self.actors.is_empty() {
            self.renderer.clear_textures();
        }
        self.actors.clear();
        self.failed.clear();
        for pending in self.pending.drain(..) {
            pending.handle.progress.cancel();
        }
        self.uploads_left = 0;
        for focus in [self.cam.focus, self.cam.home_focus()].into_iter().flatten() {
            self.cam.forget(focus.object);
        }
        self.framed = false;
        self.view_checked = false;
        self.glide = None;
        self.filters = None;
        if let Some(reading) = self.reading_luts.take() {
            reading.progress.cancel();
        }
        if let Some(pending) = self.map.pending.take() {
            pending.handle.progress.cancel();
        }
        if self.map.set.is_some() {
            self.renderer.set_map(None);
        }
        self.map = MapState::default();
    }

    /// Whether everything a scene shows has been built, also what was
    /// only just added to it.
    pub fn complete(&self, scene: &Scene) -> bool {
        let there = |o: &crate::scene::Object| match o.content {
            Content::Character { .. } => self.actors.iter().any(|a| a.id == o.id),
            Content::Map { .. } => self.map.shown,
            _ => true,
        };
        !self.arriving() && scene.objects().iter().filter(|o| scene.shown(o.id)).all(there)
    }

    /// Whether any character is built.
    pub fn has_characters(&self) -> bool {
        !self.actors.is_empty()
    }

    /// How far a character of the scene is, as it was last followed.
    pub fn progress(&self, id: ObjectId) -> Progress {
        if self.map.pending.as_ref().is_some_and(|p| p.id == id) {
            return Progress::Building;
        }
        if self.map.failed.as_ref().is_some_and(|f| f.0 == id) {
            return Progress::Failed;
        }
        if self.map.set.as_ref().is_some_and(|m| m.0 == id) {
            return Progress::Ready(self.map.took);
        }
        if self.pending.iter().any(|p| p.id == id) {
            return Progress::Building;
        }
        if self.failed.iter().any(|f| f.0 == id) {
            return Progress::Failed;
        }
        match self.actors.iter().find(|a| a.id == id) {
            Some(actor) if actor.warm => Progress::Ready(actor.took),
            Some(_) => Progress::Uploading,
            None => Progress::Waiting,
        }
    }

    /// How many textures of new characters still wait for the GPU.
    pub fn uploads_left(&self) -> usize {
        self.uploads_left
    }

    /// Gives the characters that could not be built another try, after
    /// the content they are built from changed.
    pub fn retry(&mut self) {
        self.failed.clear();
        self.map.failed = None;
    }

    /// What the camera can focus on for an object: a built character.
    pub fn subject(&self, id: ObjectId) -> Option<Focus> {
        self.actors.iter().find(|a| a.id == id).map(Actor::subject)
    }

    /// Where a built character's FK bones of the parts shown are in the
    /// world, by name: the handles the Pose tool shows.
    /// Each comes with the place of the nearest bone above it that shows
    /// too, for the line between them.
    pub fn fk_handles(&self, id: ObjectId) -> Option<Vec<(String, Vec3, Option<Vec3>)>> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        // Only while the character's FK is on, as CharaStudio shows them.
        let layer = actor.layer.as_ref().filter(|l| l.fk_on)?;
        let scene = &actor.chara.scene;
        let (world, active) = scene.world();
        let shown: Vec<&rk_chara::bone_info::FkBone> = actor
            .fk
            .iter()
            .filter(|b| active.get(b.node).copied().unwrap_or(false))
            // The bones of the parts switched on.
            .filter(|b| layer.part_on(&b.info.parts()))
            .collect();
        let at = |node: usize| world[node].w_axis.truncate();
        Some(
            shown
                .iter()
                .map(|b| {
                    let mut up = scene.nodes[b.node].parent;
                    while let Some(n) = up.filter(|n| !shown.iter().any(|s| s.node == *n)) {
                        up = scene.nodes[n].parent;
                    }
                    (b.info.bone.clone(), at(b.node), up.map(at))
                })
                .collect(),
        )
    }

    /// The edits that mirror a character's pose by hand: with `bone` the
    /// bone and the FK bones below it onto their twins on the other side,
    /// without it every FK bone of the parts that are on onto its twin (a
    /// bone in the middle onto itself). By bone name.
    pub fn mirror_edits(&self, id: ObjectId, bone: Option<&str>) -> Option<Vec<(String, Quat)>> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let layer = actor.layer.as_ref()?;
        let scene = &actor.chara.scene;
        let top = actor.chara.top;
        let below = |node: usize, of: usize| {
            let mut at = Some(node);
            while let Some(n) = at {
                if n == of {
                    return true;
                }
                at = scene.nodes[n].parent;
            }
            false
        };
        let from = match bone {
            Some(name) => Some(scene.find(top, name)?),
            None => None,
        };
        let pairs: Vec<(usize, usize)> = actor
            .fk
            .iter()
            .filter(|b| layer.part_on(&b.info.parts()))
            .filter(|b| from.is_none_or(|f| below(b.node, f)))
            .filter_map(|b| {
                let twin = scene.find(top, &rk_chara::pose::twin_name(&b.info.bone))?;
                // A copy goes to the other side only.
                (from.is_none() || twin != b.node).then_some((b.node, twin))
            })
            .collect();
        let found = rk_chara::pose::mirrored(scene, &actor.rest, top, &actor.edits, &pairs);
        Some(
            found
                .into_iter()
                .map(|(n, rot)| (scene.nodes[n].name.clone(), rot))
                .collect(),
        )
    }

    /// Where a built character's animation was last posed, in passes.
    pub fn phase(&self, id: ObjectId) -> Option<f32> {
        self.actors.iter().find(|a| a.id == id)?.phase
    }

    /// A built character's own space, which her IK targets are in: the
    /// world of her top node.
    pub fn ik_space(&self, id: ObjectId) -> Option<Mat4> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        Some(actor.chara.scene.world_of(actor.chara.top))
    }

    /// A built character's IK targets in the world while IK is on: those of
    /// the groups that are on, each with its place and turn.
    pub fn ik_handles(&self, id: ObjectId) -> Option<Vec<(usize, Vec3, Quat)>> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let layer = actor
            .layer
            .as_ref()
            .filter(|l| l.ik_on && l.ik.len() == rk_chara::pose::IK_TARGETS)?;
        let own = actor.chara.scene.world_of(actor.chara.top);
        let (_, turn, _) = own.to_scale_rotation_translation();
        Some(
            layer
                .ik
                .iter()
                .enumerate()
                .filter(|(i, _)| layer.ik_group_on(*i))
                .map(|(i, t)| (i, own.transform_point3(t.pos), (turn * t.rot).normalize()))
                .collect(),
        )
    }

    /// A built character's IK targets `which` mirrored onto their twins, as
    /// her pose shows them now, by the twin's place.
    pub fn ik_mirror(&self, id: ObjectId, which: &[usize]) -> Option<Vec<(usize, rk_chara::pose::IkTarget)>> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let layer = actor
            .layer
            .as_ref()
            .filter(|l| l.ik_on && l.ik.len() == rk_chara::pose::IK_TARGETS)?;
        Some(actor.chara.ik_rig.as_ref()?.mirrored(&layer.ik, which))
    }

    /// A built character's IK targets on her bones as they stand, as
    /// Studio's copy puts them.
    pub fn ik_targets_on_bones(&self, id: ObjectId) -> Option<Vec<rk_chara::pose::IkTarget>> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let rig = actor.chara.ik_rig.as_ref()?;
        Some(rig.targets_on_bones(&actor.chara.scene, actor.chara.top))
    }

    /// The names of a built character's FK bones in `part`.
    pub fn part_bones(&self, id: ObjectId, part: Part) -> Vec<String> {
        self.actors
            .iter()
            .find(|a| a.id == id)
            .map(|a| {
                a.fk.iter()
                    .filter(|b| b.info.parts().contains(&part))
                    .map(|b| b.info.bone.clone())
                    .collect()
            })
            .unwrap_or_default()
    }

    /// The edits that hold a character's pose of the frame once its
    /// animation is gone: each bone the animation writes or the hand
    /// edited, from the bones as loaded, by bone name (an edit that does
    /// nothing too, to clear one); and the FK parts the bones turned lie
    /// in, to switch on. Read with the heels off, as the
    /// frame is posed before they go on; the bones are left as they were.
    pub fn baked_edits(&mut self, id: ObjectId) -> Option<Baked> {
        let actor = self.actors.iter_mut().find(|a| a.id == id)?;
        let mut nodes: Vec<usize> = actor.playing.as_ref().map(|p| p.bound.nodes()).unwrap_or_default();
        nodes.extend(actor.edits.iter().map(|&(n, _)| n));
        nodes.sort_unstable();
        nodes.dedup();
        let chara = &mut actor.chara;
        let saved: Vec<Trs> = chara.scene.nodes.iter().map(|n| n.local).collect();
        if let Some(heels) = &chara.heels {
            heels.reset(&mut chara.scene);
        }
        for &(node, _) in &actor.edits {
            chara.scene.nodes[node].local = actor.rest[node];
        }
        if let (Some(playing), Some(phase)) = (&actor.playing, actor.phase) {
            playing.bound.apply(&mut chara.scene, phase);
        }
        rk_chara::pose::apply(&mut chara.scene, &actor.edits);
        let mut parts = Vec::new();
        let mut found = Vec::new();
        for node in nodes {
            let edit = BoneEdit::baked(actor.rest[node], chara.scene.nodes[node].local);
            let name = chara.scene.nodes[node].name.clone();
            if let Some(b) = actor.fk.iter().find(|b| b.node == node).filter(|_| !edit.is_identity()) {
                parts.extend(b.info.parts());
            }
            found.push((name, edit));
        }
        for (node, local) in chara.scene.nodes.iter_mut().zip(saved) {
            node.local = local;
        }
        parts.sort_unstable();
        parts.dedup();
        Some((found, parts))
    }

    /// A character's clip as keys: at each of `times` the edit that takes
    /// each bone the clip moves from where it was loaded to where the clip
    /// has it, thinned to the keys the motion needs. The bones are left
    /// as they were. None while the clip is not read yet.
    pub fn bake_clip(
        &mut self,
        id: ObjectId,
        sequence: &crate::sequence::Sequence,
        times: &[f32],
    ) -> Option<rk_chara::keys::Keys> {
        let actor = self.actors.iter_mut().find(|a| a.id == id)?;
        // Every clip her cards play has to be read, and the bones of all
        // of them are keyed.
        let mut nodes: Vec<usize> = Vec::new();
        for card in sequence.cards(id).iter().filter(|c| !c.off && !c.is_keyed()) {
            nodes.extend(actor.playing_of(card)?.bound.nodes());
        }
        nodes.sort_unstable();
        nodes.dedup();
        if nodes.is_empty() {
            return None;
        }
        let (shows_key, heights) = (actor.pose.clone(), actor.heights);
        let (shows, stash) = (actor.playing.as_ref(), &actor.stash);
        let of = |card: &crate::sequence::Card| {
            let key = clip_key(&card.clip, heights);
            if shows_key.as_ref() == Some(&key) {
                return shows;
            }
            stash.iter().find(|s| s.key == key)?.playing.as_ref()
        };
        let chara = &mut actor.chara;
        let saved: Vec<Trs> = chara.scene.nodes.iter().map(|n| n.local).collect();
        if let Some(heels) = &chara.heels {
            heels.reset(&mut chara.scene);
        }
        let cards = sequence.cards(id);
        let near = sequence.near();
        let keys = sample_keys(&mut chara.scene, &actor.rest, &nodes, times, |scene, time| {
            let shown = sequence.shown_at(id, time);
            if let Some((shown, playing)) = shown.and_then(|s| Some((s, of(s.card)?))) {
                let motion = Some((&playing.bound, playing.phase(shown.card, shown.seconds)));
                let from = crate::sequence::before(cards, shown, near).and_then(|b| {
                    let clip = match b.shown {
                        Some(s) => {
                            let p = of(s.card)?;
                            Some((&p.bound, p.phase(s.card, s.seconds)))
                        }
                        None => None,
                    };
                    Some(rk_chara::motion::BlendFrom {
                        motion: clip,
                        weight: b.weight,
                    })
                });
                rk_chara::motion::apply_blended(scene, motion, from);
            }
        });
        for (node, local) in chara.scene.nodes.iter_mut().zip(saved) {
            node.local = local;
        }
        Some(keys)
    }

    /// One pass of a card's clip as keys of the card's own (its layer's
    /// baked clip), on the clip's clock: seconds of one pass at the clip's
    /// own speed, a key a frame of `fps` where the motion does not go
    /// straight, from the card's clip at the start of a pass. None while
    /// the clip is not read yet.
    pub fn bake_card(&mut self, id: ObjectId, card: &crate::sequence::Card, fps: f32) -> Option<rk_chara::keys::Keys> {
        let actor = self.actors.iter_mut().find(|a| a.id == id)?;
        let key = clip_key(&card.clip, actor.heights);
        let playing = if actor.pose.as_ref() == Some(&key) {
            actor.playing.as_ref()
        } else {
            actor.stash.iter().find(|s| s.key == key)?.playing.as_ref()
        }?;
        let nodes = playing.bound.nodes();
        if nodes.is_empty() {
            return None;
        }
        let pass = playing.pass();
        let one = crate::sequence::Card {
            clip_in: 0.0,
            speed: 1.0,
            ..card.clone()
        };
        let chara = &mut actor.chara;
        let saved: Vec<Trs> = chara.scene.nodes.iter().map(|n| n.local).collect();
        if let Some(heels) = &chara.heels {
            heels.reset(&mut chara.scene);
        }
        let keys = sample_keys(
            &mut chara.scene,
            &actor.rest,
            &nodes,
            &pass_times(pass, fps),
            |scene, time| playing.bound.apply(scene, playing.phase(&one, time)),
        );
        for (node, local) in chara.scene.nodes.iter_mut().zip(saved) {
            node.local = local;
        }
        Some(keys)
    }

    /// The onion skin of a built character: her meshes posed as she stands
    /// at each of `frames`' times, each a ghost of its tint, drawn into a
    /// layer of `size` pixels that egui lays over the scene's picture of
    /// that size, and the id egui shows it under. Each ghost is posed by
    /// her clip or its baked keys with the pose and the keys by hand over
    /// them; IK, the turning neck, the heels and the physics are left out
    /// (hair and skirts keep the shape they have now). Her bones are left
    /// as they were. `None` before the scene was drawn at that size.
    pub fn paint_ghosts(
        &mut self,
        size: [u32; 2],
        view_proj: Mat4,
        id: ObjectId,
        scene: &crate::scene::Scene,
        frames: &[(f32, [f32; 4])],
    ) -> Option<egui::TextureId> {
        let size = [size[0].max(1), size[1].max(1)];
        if self.target.as_ref().is_none_or(|t| t.size != size) {
            return None;
        }
        let ghosts = self.ghost_poses(id, scene, frames)?;
        if self.ghost_layer.as_ref().is_none_or(|l| l.size != size) {
            let device = &self.render_state.device;
            let view = device
                .create_texture(&wgpu::TextureDescriptor {
                    label: Some("ghost layer"),
                    size: wgpu::Extent3d {
                        width: size[0],
                        height: size[1],
                        depth_or_array_layers: 1,
                    },
                    mip_level_count: 1,
                    sample_count: 1,
                    dimension: wgpu::TextureDimension::D2,
                    format: rk_render::ghost::LAYER_FORMAT,
                    usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING,
                    view_formats: &[],
                })
                .create_view(&Default::default());
            let mut egui_renderer = self.render_state.renderer.write();
            let id = match &self.ghost_layer {
                Some(old) => {
                    egui_renderer.update_egui_texture_from_wgpu_texture(
                        device,
                        &view,
                        wgpu::FilterMode::Linear,
                        old.id,
                    );
                    old.id
                }
                None => egui_renderer.register_native_texture(device, &view, wgpu::FilterMode::Linear),
            };
            self.ghost_layer = Some(GhostLayer { size, view, id });
        }
        let layer = self.ghost_layer.as_ref().expect("made above");
        self.renderer
            .paint_ghosts(&layer.view, size, view_proj, &ghosts)
            .then_some(layer.id)
    }

    /// Lets go of the onion skin's layer and of what its ghosts kept on
    /// the GPU, once the onion skin is off.
    pub fn release_ghosts(&mut self) {
        if let Some(layer) = self.ghost_layer.take() {
            self.render_state.renderer.write().free_texture(&layer.id);
            self.renderer.forget_ghosts();
        }
    }

    /// The ghosts of `paint_ghosts`: her meshes' poses at each time.
    fn ghost_poses(
        &mut self,
        id: ObjectId,
        scene: &crate::scene::Scene,
        frames: &[(f32, [f32; 4])],
    ) -> Option<Vec<rk_render::ghost::Ghost>> {
        let times: Vec<f32> = frames.iter().map(|(time, _)| *time).collect();
        let meshes = self.posed_at(id, scene, &times, |body, _, _| rk_render::ghost::meshes(&body.pose()))?;
        Some(
            meshes
                .into_iter()
                .zip(frames)
                .map(|(meshes, (_, tint))| rk_render::ghost::Ghost { meshes, tint: *tint })
                .collect(),
        )
    }

    /// Whether a built character's clip is read, so that it poses her.
    pub fn clip_read(&self, id: ObjectId) -> bool {
        self.actors
            .iter()
            .find(|a| a.id == id)
            .is_some_and(|a| a.playing.is_some())
    }

    /// Where bones and IK targets of a built character are in the world
    /// at each of `times`: for each name, a place a time. A bone's is its
    /// joint as `posed_at` poses her; an IK target's is where its keys or
    /// the pose put the target. A name she has not gets no places.
    pub fn trail_points(
        &mut self,
        id: ObjectId,
        scene: &crate::scene::Scene,
        names: &[String],
        times: &[f32],
    ) -> Option<Vec<Vec<Vec3>>> {
        let Content::Character { pose_layer, .. } = &scene.get(id)?.content else {
            return None;
        };
        let track = scene.sequence.track(id);
        let frames = self.posed_at(id, scene, times, |body, top, time| {
            names
                .iter()
                .map(|name| match rk_chara::pose::ik_key_target(name) {
                    Some(target) => {
                        let keyed = track
                            .and_then(|t| t.keys.get(name))
                            .and_then(|list| rk_chara::keys::sample(list, time))
                            .map(|edit| edit.pos);
                        let posed = pose_layer.as_ref().and_then(|l| l.ik.get(target)).map(|t| t.pos);
                        keyed.or(posed).map(|at| body.world_of(top).transform_point3(at))
                    }
                    None => body.find(top, name).map(|node| body.world_of(node).w_axis.truncate()),
                })
                .collect::<Vec<Option<Vec3>>>()
        })?;
        Some(
            (0..names.len())
                .map(|n| frames.iter().filter_map(|frame| frame[n]).collect())
                .collect(),
        )
    }

    /// Poses a built character as she stands at each of `times` and gives
    /// what `read` makes of her bones there, with her top node and the
    /// time. She is posed by her clip or its baked keys with the pose and
    /// the keys by hand over them; IK, the turning neck, the heels and the
    /// physics are left out. Her bones are left as they were.
    fn posed_at<T>(
        &mut self,
        id: ObjectId,
        scene: &crate::scene::Scene,
        times: &[f32],
        mut read: impl FnMut(&rk_chara::scene::Scene, usize, f32) -> T,
    ) -> Option<Vec<T>> {
        let Content::Character { pose_layer, .. } = &scene.get(id)?.content else {
            return None;
        };
        let track = scene.sequence.track(id);
        let actor = self.actors.iter_mut().find(|a| a.id == id)?;
        let top = actor.chara.top;
        // The bones her clips and the edits of the frame shown wrote.
        let clips = actor
            .playing
            .iter()
            .chain(actor.stash.iter().filter_map(|s| s.playing.as_ref()));
        let mut written: Vec<usize> = clips.flat_map(|p| p.bound.nodes()).collect();
        written.extend(actor.edits.iter().map(|&(n, _)| n));
        // The clip of the card that shows at each time, where it is read.
        let (shows_key, heights) = (actor.pose.clone(), actor.heights);
        let (shows, stash) = (actor.playing.as_ref(), &actor.stash);
        let playing_of = |card: &crate::sequence::Card| {
            let key = clip_key(&card.clip, heights);
            if shows_key.as_ref() == Some(&key) {
                return shows;
            }
            stash.iter().find(|s| s.key == key)?.playing.as_ref()
        };
        let body = &mut actor.chara.scene;
        let saved: Vec<Trs> = body.nodes.iter().map(|n| n.local).collect();
        let fk_on = pose_layer.as_ref().is_some_and(|l| l.fk_on);
        let bone = |name: &str| {
            rk_chara::channels::Channel::of_key(name).is_none()
                && rk_chara::pose::ik_key_target(name).is_none()
                && !crate::scene_keys::is_scene_key(name)
        };
        let mut out = Vec::new();
        let cards = scene.sequence.cards(id);
        let near = scene.sequence.near();
        for &time in times {
            let on = scene.sequence.shown_at(id, time);
            let point = on.and_then(|s| {
                let p = playing_of(s.card)?;
                Some((p.phase(s.card, s.seconds), p.pass()))
            });
            let baked = baked_at(track, on, time, point);
            let pass = on.and_then(|s| {
                let clip = playing_of(s.card).map(|p| (p.is_static(), p.motion.loops(), p.pass()));
                s.card.pass(clip)
            });
            let mut edits: std::collections::BTreeMap<String, BoneEdit> = baked.clone().unwrap_or_default();
            if fk_on {
                let mut by_hand = pose_layer.as_ref().map(|l| l.fk.clone()).unwrap_or_default();
                if let Some(track) = track {
                    by_hand.extend(
                        crate::sequence::keys_shown(track, on, time, pass)
                            .into_iter()
                            .filter(|(name, _)| bone(name)),
                    );
                }
                for (name, edit) in by_hand {
                    let below = edits.entry(name).or_default();
                    *below = below.then(edit);
                }
            }
            let found: Vec<(usize, BoneEdit)> = edits
                .iter()
                .filter_map(|(name, edit)| Some((body.find(top, name)?, *edit)))
                .collect();
            // From the bones as loaded, where the clip or an edit writes.
            for &node in written.iter().chain(found.iter().map(|(n, _)| n)) {
                if node != top {
                    body.nodes[node].local = actor.rest[node];
                }
            }
            let shown = on.filter(|_| baked.is_none());
            if let Some((shown, playing)) = shown.and_then(|s| Some((s, playing_of(s.card)?))) {
                let motion = Some((&playing.bound, playing.phase(shown.card, shown.seconds)));
                let from = crate::sequence::before(cards, shown, near).and_then(|b| {
                    let clip = match b.shown {
                        Some(s) if s.card.baked_on().is_some() => return None,
                        Some(s) => {
                            let p = playing_of(s.card)?;
                            Some((&p.bound, p.phase(s.card, s.seconds)))
                        }
                        None => None,
                    };
                    Some(rk_chara::motion::BlendFrom {
                        motion: clip,
                        weight: b.weight,
                    })
                });
                rk_chara::motion::apply_blended(body, motion, from);
            }
            rk_chara::pose::apply(body, &found);
            out.push(read(body, top, time));
            for (node, local) in body.nodes.iter_mut().zip(&saved) {
                node.local = *local;
            }
        }
        Some(out)
    }

    /// Where a built character's bone is and how it is turned: its place
    /// and turn in the world, its parent's turn in the world and its own
    /// turn in its parent, for the Pose tool's gizmo.
    pub fn bone_turns(&self, id: ObjectId, name: &str) -> Option<(Vec3, Quat, Quat, Quat)> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let scene = &actor.chara.scene;
        let node = scene.find(actor.chara.top, name)?;
        let (world, _) = scene.world();
        let (_, turn, at) = world[node].to_scale_rotation_translation();
        let parent = scene.nodes[node]
            .parent
            .map_or(Quat::IDENTITY, |p| world[p].to_scale_rotation_translation().1);
        Some((at, turn, parent, scene.nodes[node].local.rot))
    }

    /// A built character's joints, the bones a pose edits: the nodes named
    /// `cf_j_` below `cf_j_root`, in tree order, each with its depth among
    /// them.
    pub fn joints(&self, id: ObjectId) -> Option<Vec<(usize, String)>> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let scene = &actor.chara.scene;
        let root = scene.find(actor.chara.animator, "cf_j_root")?;
        let mut out = Vec::new();
        let mut stack = vec![(root, 0usize)];
        while let Some((node, depth)) = stack.pop() {
            let n = &scene.nodes[node];
            let joint = n.name.get(..5).is_some_and(|p| p.eq_ignore_ascii_case("cf_j_"));
            if joint {
                out.push((depth, n.name.clone()));
            }
            let below = depth + usize::from(joint);
            stack.extend(n.children.iter().rev().map(|&c| (c, below)));
        }
        Some(out)
    }

    pub fn built(&self, id: ObjectId) -> Option<Built> {
        self.actors.iter().find(|a| a.id == id).map(|a| Built {
            outfit: a.recipe.outfit.min(a.outfits.saturating_sub(1)),
            accessories: a.chara.accessories.clone(),
            outfits: a.outfits,
            two_pairs: a.two_pairs,
            skirt: a.chara.physics.has_skirt(),
            outfit_names: a.outfit_names.clone(),
            warnings: a.chara.warnings.len(),
            worn: a.chara.clothes.worn.clone(),
            animation: a.playing.as_ref().map(|p| (p.is_static(), p.motion.loops(), p.pass())),
            animation_problem: a.animation_problem.clone(),
            parameters: a.chara.parameters,
            liquid_mask: a.chara.liquid_mask(),
            skin_effects: a.chara.takes_skin_effects(),
            better_penetration: a.chara.shaft.as_ref().map(|_| a.chara.better_penetration),
            belly: rk_chara::better_penetration::has_belly(&a.chara.physics, &a.chara.scene),
            pull_bones: rk_chara::better_penetration::has_pull_bones(&a.chara.scene, a.chara.top),
        })
    }

    /// What a card's clip is once read for a built character: whether it
    /// holds one pose, whether it loops and how long one pass is.
    pub fn card_clip(&self, id: ObjectId, card: &crate::sequence::Card) -> Option<(bool, bool, f32)> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let p = actor.playing_of(card)?;
        Some((p.is_static(), p.motion.loops(), p.pass()))
    }

    /// Where a card's clip is `seconds` into the card, once the clip is
    /// read: the point of a pass that shows (`Playing::phase`), and the
    /// game's normalized time, whose whole part counts the passes.
    pub fn card_point(&self, id: ObjectId, card: &crate::sequence::Card, seconds: f32) -> Option<(f32, f32)> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let p = actor.playing_of(card)?;
        Some((p.phase(card, seconds), card.normalized(&p.motion, seconds)))
    }

    /// Where a bone of a built character is in the scene, found by name;
    /// with no name, the character's root.
    pub fn bone_position(&self, id: ObjectId, bone: Option<&str>) -> Option<Vec3> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let scene = &actor.chara.scene;
        let node = match bone {
            Some(name) => scene.find(actor.chara.top, name)?,
            None => actor.chara.top,
        };
        Some(scene.world_of(node).w_axis.truncate())
    }

    /// Where a bone the games' tables of sounds name is, which call the
    /// male's by Koikatsu's names.
    pub fn sound_position(&self, id: ObjectId, bone: &str) -> Option<Vec3> {
        self.bone_position(id, Some(bone)).or_else(|| {
            let other = bone.replacen("cm_J_", "cf_j_", 1);
            self.bone_position(id, Some(&other))
        })
    }

    /// Whether a character has a pair of shorts on, not pulled down.
    pub fn wears_shorts(&self, id: ObjectId) -> bool {
        let actor = self.actors.iter().find(|a| a.id == id);
        actor.is_some_and(|a| a.chara.clothes.kinds().is_kind(cs::SHORTS) && a.clothes[cs::SHORTS] == cs::ON)
    }

    /// CharaStudio's list, which the H halves of older files are found in,
    /// read once.
    pub fn h_library(&mut self, game: &rk_vfs::Game) -> std::sync::Arc<rk_chara::animations::Library> {
        self.h_library
            .get_or_insert_with(|| std::sync::Arc::new(rk_chara::animations::Library::of_koikatsu(game)))
            .clone()
    }

    /// Everything installed, AiComi's animations too, read once.
    pub fn whole_library(&mut self, game: &rk_vfs::Game) -> std::sync::Arc<rk_chara::animations::Library> {
        self.whole_library
            .get_or_insert_with(|| std::sync::Arc::new(rk_chara::animations::Library::read(game)))
            .clone()
    }

    /// The H position half a character's animation is, as its controller
    /// and state, for one CharaStudio lists among the H scenes'.
    pub fn h_half(&mut self, project: &Project, a: &crate::scene::ClipRef) -> Option<(String, String)> {
        self.h_position_of(project, a)
    }

    /// Why a character could not be built, when it could not.
    pub fn failure(&self, id: ObjectId) -> Option<&str> {
        if let Some((_, _, why)) = self.map.failed.as_ref().filter(|f| f.0 == id) {
            return Some(why);
        }
        self.failed
            .iter()
            .find(|(failed, ..)| *failed == id)
            .map(|(.., why)| why.as_str())
    }

    /// Brings the built characters in line with the scene, and moves
    /// their animations and physics on by the clock while the scene plays.
    /// The scene names its cards relative to the project, whose mods
    /// `games` opens the game with.
    /// Holds the kinds of physics in `still` at their rest pose, on every
    /// character.
    pub fn hold_physics_still(&mut self, still: &[rk_chara::physics::Belongs]) {
        for actor in &mut self.actors {
            actor.chara.physics.hold_still(&actor.chara.scene, still);
        }
    }

    pub fn follow(
        &mut self,
        scene: &Scene,
        project: &Project,
        games: &mut Games,
        jobs: &mut Jobs,
        clock: Clock,
        log: &mut Log,
    ) {
        self.clock = clock.time;
        self.blinks = clock.eyes;
        let loading = self.arriving();
        if std::mem::replace(&mut self.loading, loading) && !loading {
            crate::memory::give_back();
        }
        let wanted: Vec<(ObjectId, Recipe)> = scene
            .objects()
            .iter()
            .filter_map(|o| match &o.content {
                Content::Character {
                    card,
                    outfits_from,
                    outfit_files,
                    outfit,
                    outdoor_shoes,
                    ..
                } => Some((
                    o.id,
                    Recipe {
                        card: project.resolve(card),
                        outfits_from: outfits_from.as_ref().map(|f| project.resolve(f)),
                        outfit_files: outfit_files
                            .iter()
                            .map(|f| crate::scene::OutfitFile {
                                file: project.resolve(&f.file),
                                ..f.clone()
                            })
                            .collect(),
                        outfit: *outfit,
                        outdoor_shoes: *outdoor_shoes,
                    },
                )),
                _ => None,
            })
            .collect();

        // Builds nobody waits for any more.
        self.pending.retain(|p| {
            let keep = wanted.iter().any(|(id, recipe)| *id == p.id && *recipe == p.recipe);
            if !keep {
                p.handle.progress.cancel();
            }
            keep
        });
        // Characters that left the scene. One whose recipe changed stays
        // as it is until the new build takes its place.
        let before = self.actors.len();
        let failed = &self.failed;
        self.actors.retain(|a| {
            wanted.iter().any(|(id, recipe)| {
                *id == a.id && (*recipe == a.recipe || !failed.iter().any(|f| f.0 == *id && f.1 == *recipe))
            })
        });
        if self.actors.len() != before {
            // The renderer keys what it uploaded by address, and a dropped
            // character's addresses can be handed out again.
            self.renderer.clear_textures();
        }
        self.failed
            .retain(|(id, recipe, _)| wanted.iter().any(|w| w.0 == *id && w.1 == *recipe));
        for focus in [self.cam.focus, self.cam.home_focus()].into_iter().flatten() {
            // Other objects than characters keep the focus while they are
            // in the scene.
            let gone = scene.get(focus.object).is_none_or(|o| {
                o.kind() == crate::kinds::Kind::Character && !wanted.iter().any(|(id, _)| *id == focus.object)
            });
            if gone {
                self.cam.forget(focus.object);
            }
        }

        let mods = project.mods_dir();
        for (id, recipe) in wanted {
            let known = |other: ObjectId, tried: &Recipe| other == id && *tried == recipe;
            if self.actors.iter().any(|a| known(a.id, &a.recipe))
                || self.failed.iter().any(|f| known(f.0, &f.1))
                || self.pending.iter().any(|p| known(p.id, &p.recipe))
            {
                continue;
            }
            let name = scene.get(id).map_or("", |o| o.name.as_str()).to_owned();
            // The content is opened by a job of its own; until it is in,
            // the character waits. A patient renderer opens it here.
            let game = if self.patient {
                match games.shared(&mods) {
                    Ok(game) => game,
                    Err(e) => {
                        let why = format!("{e:#}");
                        log.error(format!("{name} could not be built: {why}"));
                        self.failed.push((id, recipe, why));
                        continue;
                    }
                }
            } else {
                match games.ready(&mods) {
                    Some(game) => game,
                    None => continue,
                }
            };
            let theirs = recipe.clone();
            // A build that is waited for shows nowhere.
            let show = if self.patient { Show::Quiet } else { self.show_builds };
            let handle = jobs.start(&format!("Loading {name}"), show, true, move |_| {
                let started = std::time::Instant::now();
                let mut actor = Self::build(&game, id, &theirs)?;
                actor.took = started.elapsed().as_secs_f32();
                Ok(Prepared { actor })
            });
            jobs.name_when_done(&format!("Loaded {name}"));
            self.pending.push(Pending {
                id,
                recipe,
                name,
                handle,
            });
        }

        // What the jobs built, in the order it was asked for: a build that
        // is done waits for the ones asked before it.
        while let Some(first) = self.pending.first() {
            let result = if self.patient {
                first.handle.wait()
            } else {
                match first.handle.try_take() {
                    Some(result) => result,
                    None => break,
                }
            };
            let Pending { id, recipe, name, .. } = self.pending.remove(0);
            match result {
                Ok(Prepared { mut actor }) => {
                    let file = recipe.card.file_name().unwrap_or_default().to_string_lossy();
                    log.info(format!("Loaded {name} from {file} in {:.1} s", actor.took));
                    for warning in &actor.chara.warnings {
                        log.warn(format!("{name}: {warning}"));
                    }
                    if !self.framed {
                        // The first character: the camera frames it and
                        // focuses on it, and that is the view to go back to.
                        let subject = actor.subject();
                        let mut home = self.cam.orbit;
                        home.target = subject.center;
                        home.distance = subject.distance;
                        self.cam.rehome(home, Some(subject));
                        self.framed = true;
                        self.view_checked = false;
                    }
                    // The build it replaces, of another recipe, goes now.
                    let before = self.actors.len();
                    self.actors.retain(|a| a.id != id);
                    if self.actors.len() != before {
                        self.renderer.clear_textures();
                    }
                    actor.warm = self.patient;
                    self.actors.push(actor);
                }
                Err(e) => {
                    let why = format!("{e:#}");
                    log.error(format!("{name} could not be built: {why}"));
                    self.failed.push((id, recipe, why));
                }
            }
        }

        // A character comes after what it is attached to, so that one on
        // a bone is put where the bone is in this frame.
        let mut order: Vec<usize> = (0..self.actors.len()).collect();
        // A character with a shaft after the others at its depth, so that
        // a partner is posed when it is aimed at her.
        order.sort_by_key(|i| (scene.depth(self.actors[*i].id), self.actors[*i].chara.shaft.is_some()));
        self.poses.clear();
        // Where the game's H positions aim, read once a shaft is here.
        if self.dan_aims.is_none() && self.actors.iter().any(|a| a.chara.shaft.is_some()) {
            if let Ok(game) = games.get(&mods) {
                self.dan_aims = Some(std::sync::Arc::new(rk_chara::dan_look::Aims::read(game)));
                if let Ok(config) = rk_core::Config::load() {
                    self.body_options = rk_chara::body_collision::BodyOptions::of_game(&config.game_dir);
                }
                self.h_library = Some(std::sync::Arc::new(rk_chara::animations::Library::of_koikatsu(game)));
            }
        }
        let parts = self.pair_heights(scene, clock.time, project, games, &mods);
        self.hold_on(scene, clock.time, &parts, project, games, &mods);
        self.shoes_off(scene, &clock, project, games, &mods);
        self.look(scene);
        for i in 0..self.actors.len() {
            if self.actors[i].chara.shaft.is_none() {
                continue;
            }
            let position = match scene.sequence.shown_at(self.actors[i].id, clock.time) {
                Some(shown) => self.h_position_of(project, &shown.card.clip),
                None => None,
            };
            // A position of AiComi's, whose tables open with the first one.
            if let (Some((controller, _)), Some(aims)) = (&position, &mut self.dan_aims) {
                if !self.aicomi_aims && !aims.knows(controller) {
                    if let Ok(game) = games.get(&mods) {
                        std::sync::Arc::make_mut(aims).add_aicomi(game);
                    }
                    self.aicomi_aims = true;
                }
            }
            self.actors[i].h_position = position;
        }
        let held = std::mem::take(&mut self.aims);
        // A mouth's strokes stretched by the shaft's depth: how deep her
        // mouth is on the shaft, without the lean it was given, kept for each
        // place of his animation's loop as it plays or is scrubbed through,
        // measured from the loop's shallowest, and the more she leans in for
        // it. Any oral animation makes its own strokes; a paused one keeps
        // what its loop showed.
        let mut reached: Vec<(ObjectId, Vec3)> = Vec::new();
        let mut hips: Vec<(ObjectId, Vec3)> = Vec::new();
        for &(him, aim) in &held {
            use rk_chara::better_penetration::Mode;
            let (Some(at), Some(her)) = (
                self.actors.iter().position(|a| a.id == him),
                self.actors.iter().position(|a| a.id == aim.partner),
            ) else {
                continue;
            };
            let Some(depth) = self.settings_of(at, scene).map(|s| s.depth) else {
                continue;
            };
            let he = &self.actors[at];
            let (Some(line), Some(shaft)) = (he.shaft_line, he.chara.shaft.as_ref()) else {
                continue;
            };
            let Some(&root) = shaft.points.first() else {
                continue;
            };
            let root_at = he.chara.scene.world_of(root).w_axis.truncate();
            let (Some(phase), Some(playing)) = (he.phase, he.playing.as_ref()) else {
                continue;
            };
            let length = playing.motion.duration().max(1e-3);
            // The phase goes from 0 to 1 through the loop.
            let slot = (phase.rem_euclid(1.0) * STROKE_SLOTS as f32) as usize % STROKE_SLOTS;
            let which = {
                use std::hash::{Hash, Hasher};
                let mut h = std::collections::hash_map::DefaultHasher::new();
                he.h_position.hash(&mut h);
                length.to_bits().hash(&mut h);
                h.finish()
            };
            let entry = match aim.mode {
                Mode::Oral => self.actors[her].bare_mouth,
                Mode::Vaginal => self.actors[her].bare_holes[0],
                Mode::Anal => self.actors[her].bare_holes[1],
            };
            let Some(mouth) = entry else {
                continue;
            };
            let base_length = shaft.base_length;
            let deep = base_length - mouth.distance(root_at);
            let strokes = &mut self.actors[her].strokes;
            if strokes.as_ref().is_none_or(|(by, of, _)| *by != him || *of != which) {
                *strokes = Some((him, which, [f32::NAN; STROKE_SLOTS]));
            }
            let Some((_, _, slots)) = strokes.as_mut() else {
                continue;
            };
            slots[slot] = deep;
            if depth <= 0.0 {
                continue;
            }
            let seen = slots.iter().copied().filter(|d| !d.is_nan());
            let (shallowest, deepest) =
                seen.fold((f32::INFINITY, f32::NEG_INFINITY), |(lo, hi), d| (lo.min(d), hi.max(d)));
            // The bottom of the stroke goes that share of the way from where
            // the animation has it to the shaft's base; the rest of the
            // stroke stretches with it from its shallowest point.
            let bottom = deepest + (base_length - deepest).max(0.0) * depth.min(1.0);
            let stroke = deepest - shallowest;
            if stroke < 1e-3 {
                continue;
            }
            let more = ((deep - shallowest) / stroke * (bottom - deepest)).clamp(0.0, MAX_REACH);
            // Her mouth leans in; for the other two her hips push back.
            if aim.mode == Mode::Oral {
                reached.push((aim.partner, -line * more));
            } else {
                hips.push((aim.partner, -line * more));
            }
        }
        // The line a tongue put out lies along under a shaft in her mouth:
        // the mouth's entry, the way out along the shaft, and her chin's way.
        let mut guides: Vec<(ObjectId, (Vec3, Vec3, Vec3))> = Vec::new();
        for &(him, aim) in &held {
            if aim.mode != rk_chara::better_penetration::Mode::Oral {
                continue;
            }
            let (Some(line), Some(her)) = (
                self.actors.iter().find(|a| a.id == him).and_then(|a| a.shaft_line),
                self.actors.iter().find(|a| a.id == aim.partner),
            ) else {
                continue;
            };
            let Some(head) = her.chara.scene.find(her.chara.top, "cf_j_head") else {
                continue;
            };
            let up = her.chara.scene.world_of(head).y_axis.truncate();
            let along = -line;
            let down = -(up - along * up.dot(along));
            guides.push((aim.partner, (aim.entry, along, down)));
        }
        for actor in &mut self.actors {
            actor.tongue_guide = guides.iter().find(|(id, _)| *id == actor.id).map(|g| g.1);
            if !held.iter().any(|(_, a)| a.partner == actor.id) {
                actor.strokes = None;
            }
            actor.reach_next = reached.iter().find(|(id, _)| *id == actor.id).map(|r| r.1);
            actor.hips_next = hips.iter().find(|(id, _)| *id == actor.id).map(|r| r.1);
        }
        let obstacles = self.obstacles();
        for at in order {
            let id = self.actors[at].id;
            let aim = self.aim_of(at, scene, held.iter().find(|(who, _)| *who == id).map(|(_, a)| *a));
            if let Some((aim, _)) = aim {
                self.aims.push((self.actors[at].id, aim));
            }
            // The balls meet the partner's body while linked to her.
            let balls = aim
                .and_then(|(aim, _)| {
                    let shaft = self.actors[at].chara.shaft.as_ref()?;
                    let her = self.actors.iter().find(|a| a.id == aim.partner)?;
                    Some(shaft.ball_guests(&her.chara.physics, &her.chara.scene))
                })
                .unwrap_or_default();
            let settings = self.settings_of(at, scene);
            let actor = &mut self.actors[at];
            actor.aim_job = aim.map(|(_, job)| job);
            if let (Some(shaft), Some(settings)) = (actor.chara.shaft.as_ref(), settings) {
                shaft.size_colliders(&mut actor.chara.physics, &settings);
            }
            let mut guests = actor.received.clone();
            guests.extend(balls);
            actor.guests_next = Some(guests);
            // A map that came or changed has the skirts settle on it.
            actor.among_changed |= actor.chara.physics.set_obstacles(obstacles.clone());
            let Some(object) = scene.get(actor.id) else { continue };
            let (body, heights) = (actor.chara.parameters, actor.heights);
            let mut reader = Reader {
                games: &mut *games,
                mods: &mods,
                project,
                body,
                heights,
            };
            let world = scene.world_by(actor.id, &self.poses);
            let track = scene.sequence.track(actor.id);
            let shown = scene.sequence.shown_at(actor.id, clock.time);
            if actor.update(object, world, &mut reader, &clock, track, shown, self.patient, log) {
                self.cam.follow(actor.subject(), self.hold_camera);
            }
            // The bones that objects follow, now that they are posed.
            let on_bones = |o: &&crate::scene::Object| o.parent == Some(actor.id) && o.bone.is_some();
            let attached: Vec<_> = scene.objects().iter().filter(on_bones).collect();
            if !attached.is_empty() {
                let (bones, _) = actor.chara.scene.world();
                let back = world.inverse();
                for object in attached {
                    let name = object.bone.as_deref().unwrap_or_default();
                    if let Some(node) = actor.chara.scene.find(actor.chara.top, name) {
                        self.poses.set(object.id, back * bones[node]);
                    }
                }
            }
        }
        // Each aimed shaft's colliders for its partner's dynamic bones,
        // which she meets from her next update.
        let mut given: Vec<(ObjectId, rk_chara::physics::Guests)> = Vec::new();
        for &(him, aim) in &self.aims {
            let Some(he) = self.actors.iter().find(|a| a.id == him) else {
                continue;
            };
            let Some(her) = self.actors.iter().find(|a| a.id == aim.partner) else {
                continue;
            };
            let (Some(shaft), Some(job)) = (he.chara.shaft.as_ref(), he.aim_job) else {
                continue;
            };
            let guests = shaft.partner_guests(
                &he.chara.physics,
                &he.chara.scene,
                &her.chara.physics,
                &her.chara.scene,
                aim.mode,
                &job.settings,
            );
            given.push((aim.partner, guests));
        }
        // Each shaft in a mouth pulls it with its strokes, measured from the
        // shaft's root as it is aimed now.
        let mut strokes = Vec::new();
        for &(him, aim) in &self.aims {
            let Some(he) = self.actors.iter().find(|a| a.id == him) else {
                continue;
            };
            let (Some(shaft), Some(job)) = (he.chara.shaft.as_ref(), he.aim_job) else {
                continue;
            };
            let Some(&root) = shaft.points.first() else {
                continue;
            };
            let start = he.chara.scene.world_of(root).w_axis.truncate();
            let oral = aim.mode == rk_chara::better_penetration::Mode::Oral;
            strokes.push((
                him,
                aim.partner,
                start,
                aim.entry,
                shaft.base_length,
                oral,
                job.settings,
            ));
        }
        // The belly bulge's size each partner takes, while a shaft with it
        // on is in her vagina.
        let bulges: Vec<(ObjectId, f32)> = self
            .aims
            .iter()
            .filter(|(_, aim)| aim.mode == rk_chara::better_penetration::Mode::Vaginal)
            .filter_map(|&(him, aim)| {
                let job = self.actors.iter().find(|a| a.id == him)?.aim_job?;
                job.settings
                    .belly_bulge
                    .then_some((aim.partner, job.settings.belly_bulge_scale))
            })
            .collect();
        for actor in &mut self.actors {
            actor.bulge_next = Some(bulges.iter().find(|(id, _)| *id == actor.id).map_or(1.0, |b| b.1));
        }
        let playing = clock.now == Playback::Playing;
        let mut pulled: Vec<(ObjectId, Vec3, f32)> = Vec::new();
        let mut holding: Vec<ObjectId> = Vec::new();
        for actor in &mut self.actors {
            let Some(&(_, partner, start, entry, base_length, oral, settings)) =
                strokes.iter().find(|s| s.0 == actor.id)
            else {
                actor.mouth_pull = None;
                continue;
            };
            let pull = match &mut actor.mouth_pull {
                Some((p, pull)) if *p == partner => pull,
                slot => {
                    &mut slot
                        .insert((partner, rk_chara::better_penetration::MouthPull::new(base_length)))
                        .1
                }
            };
            // A stroke pulls whenever the shaft moves; a return takes time,
            // so it runs while the scene plays.
            let stroking = oral && start.distance(entry) < base_length;
            if stroking && settings.oral_mouth {
                holding.push(partner);
            }
            if !stroking && !playing {
                pull.last_distance = base_length;
                continue;
            }
            if let Some(world) = pull.step(start, entry, base_length, oral, &settings) {
                pulled.push((partner, world, settings.return_rate));
            }
        }
        for actor in &mut self.actors {
            actor.mouth_held_next = holding.contains(&actor.id);
        }
        // The vaginal and anal pulls, by the same rule as the mouth's; with
        // them off, a vaginal stroke still turns her inner bone back each
        // frame, as Studio's `ReturnKokanBones` does.
        let mut holes: Vec<(ObjectId, rk_chara::better_penetration::HolePull)> = Vec::new();
        for &(him, aim) in &self.aims {
            use rk_chara::better_penetration as bp;
            let pulled_body = self.actors.iter().any(|a| a.id == aim.partner && a.hole_bones);
            if aim.mode == bp::Mode::Oral || !pulled_body {
                continue;
            }
            let Some(he) = self.actors.iter_mut().find(|a| a.id == him) else {
                continue;
            };
            let (Some(shaft), Some(job)) = (he.chara.shaft.as_ref(), he.aim_job) else {
                continue;
            };
            let Some(&root) = shaft.points.first() else {
                continue;
            };
            let start = he.chara.scene.world_of(root).w_axis.truncate();
            let base_length = shaft.base_length;
            let end = he.aimed_end.unwrap_or(job.end);
            let (direction, inside) = bp::hole_directions(start, aim.entry, end);
            let settings = job.settings;
            if !settings.pull_holes {
                he.hole_pull = None;
                holes.push((
                    aim.partner,
                    bp::HolePull {
                        mode: aim.mode,
                        amount: 0.0,
                        direction,
                        inside,
                        returning: true,
                    },
                ));
                continue;
            }
            let pull = match &mut he.hole_pull {
                Some((p, m, pull)) if *p == aim.partner && *m == aim.mode => pull,
                slot => &mut slot.insert((aim.partner, aim.mode, bp::MouthPull::new(base_length))).2,
            };
            let stroking = start.distance(aim.entry) < base_length;
            if stroking {
                pull.step(start, aim.entry, base_length, true, &settings);
            } else if playing {
                pull.last_distance = base_length;
                pull.release(&settings, bp::PULL_STEP);
            } else {
                pull.last_distance = base_length;
            }
            holes.push((
                aim.partner,
                bp::HolePull {
                    mode: aim.mode,
                    amount: pull.amount,
                    direction,
                    inside,
                    returning: !stroking,
                },
            ));
        }
        for actor in &mut self.actors {
            actor.hole_next = holes.iter().find(|(id, _)| *id == actor.id).map(|h| h.1);
        }
        for (partner, world, rate) in pulled {
            let Some(her) = self.actors.iter_mut().find(|a| a.id == partner) else {
                continue;
            };
            let Some(node) = her.mouth_node() else {
                continue;
            };
            let bone = her.chara.scene.world_of(node);
            her.mouth_next = Some((rk_chara::better_penetration::mouth_local(&bone, world), rate));
        }
        // Every character's fingers for every vagina, as posed this frame.
        let any_vagina = self.actors.iter().any(|a| !a.vagina.is_empty());
        let fingers: Vec<rk_chara::physics::Shape> = self
            .actors
            .iter()
            .filter(|a| any_vagina && !a.fingers.is_empty())
            .flat_map(|a| rk_chara::better_penetration::finger_shapes(&a.chara.scene, &a.fingers))
            .collect();
        for actor in &mut self.actors {
            actor.received = given
                .iter()
                .filter(|(id, _)| *id == actor.id)
                .flat_map(|(_, g)| g.iter().cloned())
                .chain(actor.vagina.iter().map(|&b| (b, fingers.clone())))
                .collect();
        }
        self.make_pictures();
        self.follow_map(scene, project, jobs, log);
        self.follow_color_filters(project, games, jobs);
        self.follow_ac_table(scene, jobs);
        self.follow_map_filters(project, games, jobs);
        self.send_doors(scene, &clock);
        // Map objects that do not move stand at their first frame.
        // While the scene stands they go on from there on a time of their
        // own, if they are to.
        self.map_idle = match clock.now {
            Playback::Playing => 0.0,
            _ if clock.map => self.map_idle + clock.dt,
            _ => self.map_idle,
        };
        let time = if self.map_motion { clock.time } else { 0.0 };
        self.pose_map(time + self.map_idle);
        self.place_pieces(scene);
    }

    /// Reads the colour tables of Studio's colour filters from the game,
    /// once per project, whether or not the scene has a character.
    fn follow_color_filters(&mut self, project: &Project, games: &mut Games, jobs: &mut Jobs) {
        if self.filters.is_some() {
            return;
        }
        if self.reading_luts.is_none() {
            let Some(game) = games.ready(&project.mods_dir()) else {
                return;
            };
            let handle = jobs.start("Reading the colour filters", Show::Quiet, false, move |_| {
                Ok(rk_chara::build::color_filters(&game))
            });
            self.reading_luts = Some(handle);
        }
        let done = self
            .reading_luts
            .as_ref()
            .and_then(|h| if self.patient { Some(h.wait()) } else { h.try_take() });
        if let Some(result) = done {
            self.reading_luts = None;
            self.filters = Some(result.unwrap_or_default());
        }
    }

    /// Reads the colour table of AiComi's maps the first time a map is
    /// shown with a tone curve on it or on somebody there.
    fn follow_ac_table(&mut self, scene: &Scene, jobs: &mut Jobs) {
        let curve = |a: &Actor| {
            let clothes = a.chara.scene.renderers.iter().filter_map(|r| r.finish);
            clothes.chain([a.chara.finish]).any(|f| f == Finish::ToneCurve)
        };
        let wanted = scene.look.pipeline().finish() == Finish::ToneCurve || self.actors.iter().any(curve);
        if self.ac_table.is_some() || !wanted || !self.map.shown {
            return;
        }
        let handle = self.reading_ac_table.get_or_insert_with(|| {
            jobs.start("Reading AiComi's colours", Show::Quiet, false, |_| {
                Ok(rk_chara::aicomi::shared()
                    .ok()
                    .and_then(|install| install.color_table()))
            })
        });
        let done = if self.patient {
            Some(handle.wait())
        } else {
            handle.try_take()
        };
        if let Some(result) = done {
            self.reading_ac_table = None;
            self.ac_table = Some(result.unwrap_or_default());
        }
    }

    /// Reads which colour filter each time of day of the set map takes,
    /// from its bundle in the game or a package, once per map.
    fn follow_map_filters(&mut self, project: &Project, games: &mut Games, jobs: &mut Jobs) {
        let state = &mut self.map;
        let Some((_, recipe)) = state.set.as_ref() else { return };
        let sidecar = recipe.sidecar.clone();
        let known = state.filters.as_ref().is_some_and(|f| f.0 == sidecar)
            || state.reading_filters.as_ref().is_some_and(|r| r.0 == sidecar);
        if !known {
            let Some(game) = games.ready(&project.mods_dir()) else {
                return;
            };
            let path = sidecar.clone();
            let handle = jobs.start("Reading the map's filters", Show::Quiet, false, move |_| {
                let file = crate::maps::MapFile::read(&path)?;
                let bundle = file.bundles.first().map(|b| b.path.clone()).unwrap_or_default();
                let read = rk_map::scene::time_filters(&game, &bundle)?;
                let shafts = rk_map::scene::time_sun_shafts(&game, &bundle)?;
                let mirrors = rk_map::mirror::mirrors(&game, &bundle).unwrap_or_default();
                let motion = rk_map::motion::read(&game, &bundle).unwrap_or_default();
                let times = MapTime::ALL
                    .into_iter()
                    .map(|t| {
                        let name = read.iter().find(|(time, _)| *time == t.time_of_day());
                        let shaft = shafts.iter().find(|(time, ..)| *time == t.time_of_day());
                        TimeLook {
                            time: t,
                            filter: name.and_then(|(_, n)| n.clone()),
                            shaft_color: shaft.map_or([0.0; 3], |s| s.1),
                            caster: shaft.and_then(|s| s.2),
                        }
                    })
                    .collect();
                Ok((times, mirrors, motion))
            });
            state.reading_filters = Some((sidecar, handle));
        }
        let done = state
            .reading_filters
            .as_ref()
            .and_then(|(_, h)| if self.patient { Some(h.wait()) } else { h.try_take() });
        if let Some(result) = done {
            let (path, _) = state.reading_filters.take().expect("looked at above");
            let (result, mirrors, mut motion) = match result {
                Ok((times, mirrors, motion)) => (Ok(times), mirrors, motion),
                Err(e) => (Err(e), Vec::new(), rk_map::motion::MapMotion::default()),
            };
            if let Some((_, places)) = state.places.as_ref().filter(|(p, _)| *p == path) {
                motion.bind(places);
            }
            state.motion = Some((path.clone(), motion));
            state.posed_at = None;
            if state.set.as_ref().is_some_and(|(_, r)| r.sidecar == path) {
                self.renderer.set_map_mirrors(&mirrors);
            }
            state.mirrors = Some((path.clone(), mirrors));
            // A map whose bundle is not there keeps the first filter.
            state.filters = Some((path, result.unwrap_or_default()));
        }
    }

    /// Poses the set map's moving objects at the scene's time: they play
    /// while it plays, hold while it pauses, and stand at their first
    /// frame while it is stopped, as the game shows them from the start.
    /// The set map's doors, by their Animators' paths, and whether the
    /// game starts each open; once its bundle is read.
    pub fn map_doors(&self) -> Option<Vec<(String, bool)>> {
        let (_, recipe) = self.map.set.as_ref()?;
        let (_, motion) = self.map.motion.as_ref().filter(|(p, _)| *p == recipe.sidecar)?;
        Some(
            motion
                .openings()
                .into_iter()
                .map(|o| (o.object, o.starts_open))
                .collect(),
        )
    }

    /// Sends the map's doors where the scene has them: with their move
    /// while the scene plays and map objects move, at once otherwise, and
    /// back to where they rest when the clock goes back past a move.
    fn send_doors(&mut self, scene: &Scene, clock: &Clock) {
        let Some((map, recipe)) = self.map.set.as_ref() else {
            return;
        };
        let map = *map;
        let sidecar = recipe.sidecar.clone();
        let Some((_, motion)) = self.map.motion.as_mut().filter(|(p, _)| *p == sidecar) else {
            return;
        };
        let openings = motion.openings();
        let moving = self.map_motion && clock.now == crate::state::Playback::Playing;
        let mut changed = false;
        for id in scene.subtree(map) {
            let Some(Content::MapDoor { door, open }) = scene.get(id).map(|o| &o.content) else {
                continue;
            };
            let Some(opening) = openings.iter().find(|o| o.object == *door) else {
                continue;
            };
            let was = self.map.doors_sent.get(door).copied();
            let rewound = was.is_some_and(|(_, at)| at.is_some_and(|at| clock.time < at));
            if was.map(|(o, _)| o) == Some(*open) && !rewound {
                continue;
            }
            // A first sending, or a rewind, puts it where it rests.
            let at = (moving && was.is_some() && !rewound).then_some(clock.time);
            motion.set_open(opening, *open, at);
            self.map.doors_sent.insert(door.clone(), (*open, at));
            changed = true;
        }
        if changed {
            self.map.posed_at = None;
        }
    }

    /// The set map and its movable pieces, once it is built.
    pub fn map_pieces(&self) -> Option<(ObjectId, &[crate::map_pieces::Piece])> {
        let (id, _) = self.map.set.as_ref()?;
        Some((*id, &self.map.pieces))
    }

    /// Draws the map's pieces where the scene has them: moved, turned,
    /// sized, or hidden (drawn at no size, so that they cast nothing
    /// either); a piece taken out of the scene, hidden too. A piece the
    /// scene holds more than once (a duplicate) is drawn once more for
    /// each further one. The renderer takes matrices in the map's space
    /// from where the piece was baked.
    fn place_pieces(&mut self, scene: &Scene) {
        let Some((map, _)) = self.map.set.as_ref() else { return };
        let map = *map;
        let listed = matches!(
            scene.get(map).map(|o| &o.content),
            Some(Content::Map {
                pieces_listed: true,
                ..
            })
        );
        let back = scene.world(map).inverse();
        let mut matrices: Vec<(usize, glam::Mat4)> = Vec::new();
        let mut copies: Vec<(usize, glam::Mat4, ObjectId)> = Vec::new();
        let mut drawn: Vec<usize> = Vec::new();
        for id in scene.subtree(map) {
            let Some(object) = scene.get(id) else { continue };
            let Content::MapPiece { piece, nth, rest } = &object.content else {
                continue;
            };
            let Some(p) = self.map.pieces.iter().find(|p| p.name == *piece && p.nth == *nth) else {
                continue;
            };
            let shown = scene.shown(id);
            let matrix = if shown {
                let m = back * scene.world(id) * glam::Mat4::from_translation(-Vec3::from(*rest));
                // Where the map has it, exactly as baked.
                if m.abs_diff_eq(glam::Mat4::IDENTITY, 1e-5) {
                    glam::Mat4::IDENTITY
                } else {
                    m
                }
            } else {
                glam::Mat4::from_scale(Vec3::ZERO)
            };
            if drawn.contains(&p.index) {
                if shown {
                    copies.push((p.index, matrix, id));
                }
            } else {
                drawn.push(p.index);
                matrices.push((p.index, matrix));
            }
        }
        if listed {
            for p in &self.map.pieces {
                if !drawn.contains(&p.index) {
                    matrices.push((p.index, glam::Mat4::from_scale(Vec3::ZERO)));
                }
            }
        }
        if matrices != self.map.piece_matrices {
            self.renderer.set_map_object_matrices(&matrices);
            self.map.piece_matrices = matrices;
        }
        let same = copies.len() == self.map.copies.len()
            && copies
                .iter()
                .zip(&self.map.copies)
                .all(|(a, b)| a.0 == b.0 && a.1 == b.1);
        if !same {
            let list: Vec<(usize, glam::Mat4)> = copies.iter().map(|c| (c.0, c.1)).collect();
            self.renderer.set_map_copies(&list);
        }
        self.map.copies = copies;
    }

    fn pose_map(&mut self, seconds: f32) {
        let state = &mut self.map;
        let Some((_, recipe)) = state.set.as_ref() else { return };
        let Some((_, motion)) = state.motion.as_ref().filter(|(p, _)| *p == recipe.sidecar) else {
            return;
        };
        if motion.is_empty() || state.posed_at == Some(seconds) {
            return;
        }
        state.posed = motion.pose(seconds);
        self.renderer.set_map_object_matrices(&state.posed);
        state.posed_at = Some(seconds);
    }

    /// What the set map's time of day sets: its colour filter's number
    /// among Studio's, and its sun shafts, their sun put where the map's
    /// object places the map.
    fn map_look(&self, scene: &Scene) -> MapLook {
        let Some((id, recipe)) = self.map.set.as_ref() else {
            return MapLook::default();
        };
        let Some(look) = self
            .map
            .filters
            .as_ref()
            .filter(|(path, _)| *path == recipe.sidecar)
            .and_then(|(_, times)| times.iter().find(|t| t.time == recipe.time))
        else {
            return MapLook::default();
        };
        let filter = look.filter.as_ref().and_then(|name| {
            let filters = self.filters.as_ref()?;
            filters.iter().find(|(_, table)| table.name == *name).map(|(id, _)| *id)
        });
        let place = scene.world(*id);
        let caster = look.caster.map(|c| place.transform_point3(Vec3::from(c)));
        MapLook {
            filter,
            shafts: Some((look.shaft_color, caster)),
            ..Default::default()
        }
    }

    /// Brings the renderer's map in line with the scene's: builds the map
    /// the scene names when it is not the one set, takes it away when the
    /// scene has none, and puts it where its object stands. The map that
    /// is set stays until the one replacing it is built.
    fn follow_map(&mut self, scene: &Scene, project: &Project, jobs: &mut Jobs, log: &mut Log) {
        let wanted = scene.objects().iter().find_map(|o| match &o.content {
            Content::Map {
                map, time, hide_walls, ..
            } if !map.as_os_str().is_empty() => Some((
                o,
                MapRecipe {
                    sidecar: project.resolve(map),
                    time: *time,
                },
                *hide_walls,
            )),
            _ => None,
        });
        let want = wanted.as_ref().map(|(o, recipe, _)| (o.id, recipe.clone()));
        let state = &mut self.map;
        if state
            .pending
            .as_ref()
            .is_some_and(|p| want.as_ref() != Some(&(p.id, p.recipe.clone())))
        {
            if let Some(p) = state.pending.take() {
                p.handle.progress.cancel();
            }
        }
        if state
            .failed
            .as_ref()
            .is_some_and(|f| want.as_ref() != Some(&(f.0, f.1.clone())))
        {
            state.failed = None;
        }
        if want.is_none() && state.set.is_some() {
            self.renderer.set_map(None);
            state.set = None;
            state.ground = None;
        }
        if let Some((id, recipe)) = want.clone() {
            let known =
                state.set.as_ref() == Some(&(id, recipe.clone())) || state.pending.is_some() || state.failed.is_some();
            if !known {
                let name = scene.get(id).map_or("the map", |o| o.name.as_str()).to_owned();
                let compressed = self.renderer.supports_bc();
                let show = if self.patient { Show::Quiet } else { self.show_builds };
                let (sidecar, time) = (recipe.sidecar.clone(), recipe.time);
                let handle = jobs.start(&format!("Loading {name}"), show, true, move |_| {
                    crate::maps::build(&sidecar, time, compressed)
                });
                jobs.name_when_done(&format!("Loaded {name}"));
                state.pending = Some(PendingMap {
                    id,
                    recipe,
                    name,
                    started: std::time::Instant::now(),
                    handle,
                });
            }
        }
        if let Some(pending) = state.pending.as_ref() {
            let result = if self.patient {
                Some(pending.handle.wait())
            } else {
                pending.handle.try_take()
            };
            if let Some(result) = result {
                let PendingMap {
                    id,
                    recipe,
                    name,
                    started,
                    ..
                } = state.pending.take().expect("looked at above");
                match result {
                    Ok(mut map) => {
                        self.renderer.set_map(Some(&map));
                        // The Animators find their objects again in this
                        // build of the map, and pose them anew.
                        let places = rk_map::motion::places(&map);
                        if let Some((_, motion)) = state.motion.as_mut().filter(|(p, _)| *p == recipe.sidecar) {
                            motion.bind(&places);
                        }
                        state.places = Some((recipe.sidecar.clone(), places));
                        state.posed_at = None;
                        // The map file has no mirrors; its bundle's are kept.
                        if let Some((_, mirrors)) = state.mirrors.as_ref().filter(|(p, _)| *p == recipe.sidecar) {
                            self.renderer.set_map_mirrors(mirrors);
                        }
                        state.pieces = crate::map_pieces::movable(&map);
                        state.piece_matrices.clear();
                        state.copies.clear();
                        state.doors_sent.clear();
                        state.ground = Some(MapGround::take(&mut map));
                        state.took = started.elapsed().as_secs_f32();
                        log.info(format!("Loaded {name} in {:.1} s", state.took));
                        state.set = Some((id, recipe));
                    }
                    Err(e) => {
                        let why = format!("{e:#}");
                        log.error(format!("{name} could not be built: {why}"));
                        state.failed = Some((id, recipe, why));
                    }
                }
            }
        }
        // Where the map stands, every frame: moving it uploads nothing.
        let placed = state.set.as_ref().and_then(|(id, _)| {
            let (object, _, hide_walls) = wanted.as_ref().filter(|w| w.0.id == *id)?;
            Some(rk_render::map::MapPlacement {
                root: scene.world_by(object.id, &self.poses),
                hide_walls: *hide_walls,
                shown: scene.shown(object.id),
            })
        });
        // A map being replaced by another object's keeps its own place.
        let placed = placed.or_else(|| {
            let (id, _) = state.set.as_ref()?;
            let object = scene.get(*id)?;
            Some(rk_render::map::MapPlacement {
                root: scene.world_by(object.id, &self.poses),
                hide_walls: true,
                shown: scene.shown(object.id),
            })
        });
        state.shown = placed.is_some_and(|p| p.shown);
        state.placed = placed.filter(|p| p.shown);
        if let Some(placement) = placed {
            self.renderer.place_map(placement);
        }
        self.renderer.set_map_sun(scene.map_sun());
    }

    /// The map's own sun of its time of day, as the unit vector towards it
    /// in the world; none until a map is drawn.
    pub fn map_sun(&self) -> Option<[f32; 3]> {
        self.renderer.map_sun()
    }

    /// Puts the camera at a view and makes it the one to go back to, at
    /// once, focused on nothing.
    pub fn place_camera(&mut self, camera: &Camera) {
        let glide = std::mem::replace(&mut self.cam.glide_time, 0.0);
        self.cam.rehome(Orbit::from_camera(camera), None);
        self.cam.release();
        self.cam.glide_time = glide;
        self.framed = true;
        self.view_checked = true;
    }

    /// Frames the scene's first character as a scene that is just opened
    /// does, at once, or as soon as one is built.
    pub fn frame_first(&mut self, scene: &Scene) {
        let actor = |id| self.actors.iter().find(|a| a.id == id);
        let subject = scene.objects().iter().find_map(|o| actor(o.id)).map(|a| a.subject());
        let mut home = self.first_orbit;
        if let Some(subject) = subject {
            home.target = subject.center;
            home.distance = subject.distance;
        }
        let glide = std::mem::replace(&mut self.cam.glide_time, 0.0);
        self.cam.rehome(home, subject);
        self.cam.glide_time = glide;
        self.framed = subject.is_some();
        self.view_checked = false;
    }

    /// Gives the view back a camera it had, with its focus and its way
    /// home.
    pub fn restore_camera(&mut self, camera: crate::camera::ViewCamera) {
        self.cam = camera;
        self.framed = true;
        self.view_checked = true;
    }

    /// Puts the camera at CharaStudio's starting view, which a new map is
    /// first seen from, and makes it the view to go back to. A character
    /// built after leaves it there.
    pub fn studio_camera(&mut self) {
        self.view_from(&Self::studio_view());
    }

    /// Makes a camera's view the one a scene starts with.
    pub fn view_from(&mut self, camera: &Camera) {
        self.cam.rehome(Orbit::from_camera(camera), None);
        self.framed = true;
    }

    /// The camera CharaStudio starts a scene with, which a map is first
    /// seen from: at (0, 2.09, 4.21), turned to face the scene's front and
    /// looking down a little, with a 23 degree lens
    /// (`Studio.CameraControl`, as its captures record it).
    pub fn studio_view() -> Camera {
        let eye = Vec3::new(0.0, 2.09, 4.21);
        let turn = glam::Quat::from_xyzw(-1.618_124_7e-8, 0.995_055_6, -0.099_319_79, -1.621_151_3e-7);
        let forward = turn * Vec3::Z;
        // The point it looks at is where its view crosses the scene's
        // middle plane, the one through the origin facing the camera.
        let reach = if forward.z.abs() > 1e-4 {
            -eye.z / forward.z
        } else {
            4.0
        };
        Camera {
            eye,
            target: eye + forward * reach.max(0.5),
            fov_y_deg: 23.0,
            up: glam::Vec3::Y,
        }
    }

    /// Where the bones are that objects are attached to, for the scene.
    pub fn poses(&self) -> &Poses {
        &self.poses
    }

    /// Where a bone of a built character is, in the space of the
    /// character's object.
    pub fn bone(&self, id: ObjectId, name: &str) -> Option<Mat4> {
        self.actors.iter().find(|a| a.id == id)?.bone(name)
    }

    /// The names of a built character's bones and of the points the game
    /// hangs accessories on, in the order of its skeleton.
    pub fn bone_names(&self, id: ObjectId) -> Vec<String> {
        let Some(actor) = self.actors.iter().find(|a| a.id == id) else {
            return Vec::new();
        };
        let scene = &actor.chara.scene;
        let mut names: Vec<String> = Vec::new();
        for node in scene.subtree(actor.chara.top) {
            let name = &scene.nodes[node].name;
            let bone = ["cf_j_", "cm_j_", "a_n_"].iter().any(|start| name.starts_with(start));
            if bone && !names.contains(name) {
                names.push(name.clone());
            }
        }
        names
    }

    /// The lowest point of a built character as it is posed: the middle
    /// of its bounds, at their bottom.
    pub fn lowest(&self, id: ObjectId) -> Option<Vec3> {
        let actor = self.actors.iter().find(|a| a.id == id)?;
        let (min, max) = bounds(&actor.chara.scene.pose());
        Some(Vec3::new((min.x + max.x) * 0.5, min.y, (min.z + max.z) * 0.5))
    }

    /// The map to stand on, while it shows and is not one of `except`.
    fn map_ground(&self, except: &[ObjectId]) -> Option<(&MapGround, rk_render::map::MapPlacement)> {
        let (id, _) = self.map.set.as_ref()?;
        if except.contains(id) {
            return None;
        }
        self.map.ground.as_ref().zip(self.map.placed)
    }

    /// The map as Advanced Skirt Physics sees it: every mesh the camera
    /// sees, where it is in the world now, duplicates included. It is
    /// made again only when the map, its place or its pieces changed.
    fn obstacles(&mut self) -> Option<std::sync::Arc<rk_chara::physics::cloth::Obstacles>> {
        let Some((ground, placed)) = self.map_ground(&[]) else {
            self.obstacles = None;
            return None;
        };
        let key = ObstaclesKey {
            // The map's own meshes: a map read again has new ones.
            ground: ground
                .pieces
                .first()
                .map_or(0, |p| std::sync::Arc::as_ptr(&p.positions) as usize),
            root: placed.rigid(),
            moved: self.map_moved(),
            copies: self.map.copies.iter().map(|(o, m, _)| (*o, *m)).collect(),
        };
        if let Some((was, made)) = &self.obstacles {
            if *was == key {
                return Some(made.clone());
            }
        }
        let made = self.make_obstacles()?;
        self.obstacles = Some((key, made.clone()));
        Some(made)
    }

    fn make_obstacles(&self) -> Option<std::sync::Arc<rk_chara::physics::cloth::Obstacles>> {
        use rk_chara::physics::cloth::{Obstacle, Obstacles};
        let (ground, placed) = self.map_ground(&[])?;
        let root = placed.rigid();
        let moved = self.map_moved();
        let mut pieces = Vec::with_capacity(ground.pieces.len() + self.map.copies.len());
        let obstacle = |piece: &MapPiece, m: glam::Mat4| Obstacle {
            positions: piece.positions.clone(),
            indices: piece.indices.clone(),
            bounds: piece.bounds,
            world: root * m,
        };
        for piece in &ground.pieces {
            let m = moved
                .iter()
                .find(|(o, _)| *o == piece.object)
                .map_or(glam::Mat4::IDENTITY, |(_, m)| *m);
            pieces.push(obstacle(piece, m));
        }
        for (object, m, _) in &self.map.copies {
            if let Some(piece) = ground.pieces.iter().find(|p| p.object == *object) {
                pieces.push(obstacle(piece, *m));
            }
        }
        Some(std::sync::Arc::new(Obstacles { pieces }))
    }

    /// Where the map's objects stand now: posed by their Animators, then
    /// moved as pieces of the scene.
    fn map_moved(&self) -> Vec<(usize, glam::Mat4)> {
        let mut all = self.map.posed.clone();
        for (object, m) in &self.map.piece_matrices {
            all.retain(|(o, _)| o != object);
            all.push((*object, *m));
        }
        all
    }

    /// The map's objects that scene objects in `ids` are: pieces and the
    /// parts of doors.
    fn map_objects_of(&self, scene: &Scene, ids: &[ObjectId]) -> Vec<usize> {
        let mut out = Vec::new();
        for id in ids {
            match scene.get(*id).map(|o| &o.content) {
                Some(Content::MapPiece { piece, nth, .. }) => {
                    if let Some(p) = self.map.pieces.iter().find(|p| p.name == *piece && p.nth == *nth) {
                        out.push(p.index);
                    }
                }
                Some(Content::MapDoor { door, .. }) => out.extend(self.door_objects(door)),
                _ => {}
            }
        }
        out
    }

    /// The furniture that the hotspots of each outline are on. An editor's
    /// outline has none.
    fn under_flags(&mut self, scene: &Scene) -> Vec<Vec<Arc<Vec<[f32; 3]>>>> {
        self.on_flags.retain(|f| scene.get(f.flag).is_some());
        let mut all = vec![Vec::new(); self.outlines.len()];
        if !self.map.shown || !self.outlines.iter().any(|o| o.in_game) {
            return all;
        }
        let Some(obstacles) = self.obstacles() else {
            return all;
        };
        for (o, shapes) in self.outlines.iter().zip(&mut all).filter(|(o, _)| o.in_game) {
            for id in &o.objects {
                let Some(Content::Flag { shape, size, .. }) = scene.get(*id).map(|o| &o.content) else {
                    continue;
                };
                let space = Space {
                    shape: *shape,
                    size: Vec3::from(*size),
                    world: scene.world(*id),
                };
                let meshes: Vec<Mesh> = obstacles
                    .pieces
                    .iter()
                    .map(|p| Mesh {
                        positions: &p.positions,
                        indices: &p.indices,
                        bounds: p.bounds,
                        world: p.world,
                    })
                    .filter(|m| space.near(m))
                    .collect();
                let known = self.on_flags.iter().position(|f| f.flag == *id);
                if let Some(at) = known.filter(|at| !self.on_flags[*at].still(&space, &meshes)) {
                    self.on_flags.swap_remove(at);
                }
                let at = self.on_flags.iter().position(|f| f.flag == *id).unwrap_or_else(|| {
                    self.on_flags.push(Found::new(*id, space, &meshes));
                    self.on_flags.len() - 1
                });
                shapes.push(self.on_flags[at].triangles.clone());
            }
        }
        all
    }

    /// The map's objects and the copies of them that the scene objects in
    /// `ids` are drawn as: a piece's first scene object is its object, the
    /// others its copies; a door is the objects its Animator moves.
    fn outlined_map(&self, scene: &Scene, ids: &[ObjectId]) -> (Vec<usize>, Vec<usize>) {
        let mut objects = Vec::new();
        let mut copies = Vec::new();
        for id in ids {
            if let Some(c) = self.map.copies.iter().position(|(_, _, owner)| owner == id) {
                copies.push(c);
                continue;
            }
            objects.extend(self.map_objects_of(scene, &[*id]));
        }
        (objects, copies)
    }

    /// The map's objects a door's Animator moves.
    fn door_objects(&self, door: &str) -> Vec<usize> {
        let Some((_, motion)) = self.map.motion.as_ref() else {
            return Vec::new();
        };
        let Some(opening) = motion.openings().into_iter().find(|o| o.object == door) else {
            return Vec::new();
        };
        opening
            .parts
            .iter()
            .filter_map(|p| motion.parts.get(*p)?.object)
            .collect()
    }

    /// The map's object a ray meets first, if the map is nearer than
    /// `nearer`, and the scene's object it is: a piece, a door, or none
    /// for the map itself (a wall, the floor).
    pub fn pick_map(&self, scene: &Scene, origin: Vec3, dir: Vec3) -> Option<(Option<ObjectId>, f32)> {
        let (map, _) = self.map.set.as_ref()?;
        let (ground, placed) = self.map_ground(&[])?;
        let back = placed.rigid().inverse();
        let moved = self.map_moved();
        let (origin, dir) = (back.transform_point3(origin), back.transform_vector3(dir));
        let hit = ground.hit(origin, dir, &moved, &[]);
        // A duplicate is its piece's mesh where its own matrix puts it.
        let copy = self
            .map
            .copies
            .iter()
            .filter_map(|(object, m, id)| {
                let to = m.inverse();
                let t = ground.hit_object(*object, to.transform_point3(origin), to.transform_vector3(dir))?;
                Some((*id, t))
            })
            .min_by(|a, b| a.1.total_cmp(&b.1));
        if let Some((id, t)) = copy {
            if hit.is_none_or(|(_, far)| t < far) {
                return Some((Some(id), t));
            }
        }
        let (object, t) = hit?;
        let owner = scene
            .subtree(*map)
            .into_iter()
            .find(|id| match scene.get(*id).map(|o| &o.content) {
                Some(Content::MapPiece { piece, nth, .. }) => self
                    .map
                    .pieces
                    .iter()
                    .any(|p| p.index == object && p.name == *piece && p.nth == *nth),
                Some(Content::MapDoor { door, .. }) => self.door_objects(door).contains(&object),
                _ => false,
            });
        Some((owner, t))
    }

    /// Whether a character's cloth still settles while the scene stands,
    /// or her eyes' highlights shake, or one is still on its way to the
    /// GPU, so that frames keep being drawn.
    pub fn settling(&self) -> bool {
        let moving = |a: &Actor| {
            let shaking = || a.layer.as_ref().and_then(|l| l.face).is_some_and(|f| f.shaking);
            !a.warm || a.cloth_owed > 0 || a.gazing || self.blinks && (a.blink.busy() || shaking())
        };
        self.relighting || self.actors.iter().any(moving)
    }

    /// How far a character's voice opens her mouth this frame: none
    /// leaves the mouth as its face sets it.
    /// Whether each character licks now (`Half::licks_in`), for her face.
    pub fn set_licking(&mut self, licking: impl Fn(ObjectId) -> bool) {
        for actor in &mut self.actors {
            actor.licking_next = licking(actor.id);
        }
    }

    pub fn set_voice(&mut self, id: ObjectId, open: Option<f32>) {
        if let Some(actor) = self.actors.iter_mut().find(|a| a.id == id) {
            actor.voice_next = open;
        }
    }

    /// Seconds until the next blink starts, for the view to wake then
    /// when nothing else draws it.
    pub fn next_blink(&self) -> Option<f32> {
        if !self.blinks {
            return None;
        }
        self.actors
            .iter()
            .filter(|a| a.chara.face.is_some())
            .map(|a| a.blink.until_next(a.awake.elapsed().as_secs_f32()))
            .min_by(f32::total_cmp)
    }

    /// Whether a map is shown that things can be dropped on, so that the
    /// ground at height 0 is not.
    /// Whether the camera has framed a character since the scene opened.
    pub fn framed(&self) -> bool {
        self.framed
    }

    pub fn on_map(&self) -> bool {
        self.map_ground(&[]).is_some()
    }

    /// The characters and the map as a surface to drop things on,
    /// without `except`.
    pub fn surface<'a>(&'a self, scene: &'a Scene, except: Vec<ObjectId>) -> impl crate::surface::Surface + 'a {
        Meshes {
            live: self,
            scene,
            except,
        }
    }

    /// The half of a build that needs no GPU: the card, its bundles,
    /// meshes and textures. It runs on a job's thread.
    fn build(game: &rk_vfs::Game, id: ObjectId, recipe: &Recipe) -> Result<Actor> {
        let mut card =
            rk_chara::import::Card::load(&recipe.card).with_context(|| format!("loading {}", recipe.card.display()))?;
        let files: Vec<rk_chara::import::Wear> = recipe
            .outfit_files
            .iter()
            .map(|f| rk_chara::import::Wear {
                file: f.file.clone(),
                outfit: f.outfit,
                parts: f.parts(),
            })
            .collect();
        card.wear(game, recipe.outfits_from.as_deref(), &files)?;
        let mut chara = card.build(
            game,
            &rk_chara::import::Options {
                outfit: Some(recipe.outfit),
                outdoor_shoes: recipe.outdoor_shoes,
                // The cloth solver on the GPU moves the skirts: the CPU's
                // nets shake and throw points about while a scene plays.
                skirts_on_gpu: true,
            },
        )?;
        let (male, outfits, outfit_names) = (card.male(), card.outfits(), card.outfit_names());
        let fk = rk_chara::bone_info::on_character(fk_table(game), &chara.scene, chara.animator, chara.top, !male);
        hand_lists(game);
        chara.release_strands();
        chara.settle_strands(&[rk_chara::clothes_state::ON; rk_chara::clothes_state::KINDS]);
        let rest = chara.scene.nodes.iter().map(|n| n.local).collect();
        let (min, max) = bounds(&chara.scene.pose());
        let home = Camera::frame(min, max, 16.0 / 9.0, 0.0);
        // Fingers push vaginas, this character's own and others'.
        let fingers = rk_chara::better_penetration::finger_nodes(&chara.scene, chara.top);
        let hole_bones = rk_chara::better_penetration::has_pull_bones(&chara.scene, chara.top)
            || ["cf_J_Vagina_Inner", "cf_J_Ana_Root"]
                .iter()
                .any(|n| chara.scene.find(chara.top, n).is_some());
        let vagina = rk_chara::better_penetration::vagina_bones(&chara.physics, &chara.scene);
        if let Some(gaze) = &mut chara.gaze {
            gaze.seed(id.0 as u32);
        }
        Ok(Actor {
            male,
            mouth_held: false,
            mouth_held_next: false,
            licking: false,
            licking_next: false,
            hole_bones,
            fingers,
            vagina,
            hole_pull: None,
            aimed_end: None,
            hole_next: None,
            hole_at: None,
            id,
            recipe: recipe.clone(),
            chara,
            rest,
            center: home.target,
            distance: (home.eye - home.target).length(),
            applied: None,
            physics_at: None,
            held_next: None,
            cloth_owed: 0,
            pose_owed: 0,
            among_changed: false,
            outfits,
            two_pairs: card.two_pairs(),
            outfit_names,
            clothes: [cs::ON; cs::KINDS],
            accessories: Vec::new(),
            liquid: ([0; rk_chara::siru::PARTS], true),
            wet: (0.0, 0.0),
            pose: None,
            stash: Vec::new(),
            heights: Heights::default(),
            layer: None,
            baked: None,
            edits: Vec::new(),
            playing: None,
            animation_problem: None,
            hand_problems: Vec::new(),
            pictures: Default::default(),
            pictures_wanted: Vec::new(),
            shake_since: std::time::Instant::now(),
            shaken: 0.0,
            blink: rk_chara::face::Blink::new(id.0 as u32),
            blink_rate: 1.0,
            awake: std::time::Instant::now(),
            gaze_next: None,
            gaze_shown: None,
            voice_next: None,
            voice_shown: None,
            gazing: false,
            gaze_clock: std::time::Instant::now(),
            look_at: Vec3::ZERO,
            neck_done: false,
            hair_owed: 0,
            shaft_line: None,
            shaft_length: 1.0,
            last_end: None,
            reach_next: None,
            reach_at: None,
            strokes: None,
            bare_mouth: None,
            bare_holes: [None, None],
            hips_next: None,
            hips_at: None,
            tongue_chain: None,
            tongue_out: false,
            tongue_guide: None,
            aim_job: None,
            aim_posed: None,
            guests_next: None,
            received: Vec::new(),
            h_position: None,
            mouth_pull: None,
            mouth_at: None,
            mouth_next: None,
            mouth_return: 0.0,
            bulge_next: None,
            shoes_off: false,
            phase: None,
            blending: None,
            blended: None,
            fk,
            warm: false,
            took: 0.0,
        })
    }

    /// The light and the look of the scene for the renderer: the key light
    /// of the scene, or no light at all when the scene has none that shows.
    /// The Koikatsu pipeline draws with the screen effects a new CharaStudio
    /// scene has on. Without a map the effects stay on what is drawn, and
    /// the empty parts keep the plain `background`; a map takes the whole
    /// picture, as in CharaStudio.
    fn environment(&self, scene: &Scene, background: [f64; 4]) -> Environment {
        let map = self.map.shown;
        let look = MapLook {
            shown: map,
            ..self.map_look(scene)
        };
        let mut effects = scene_effects(scene, self.filters.as_ref(), look);
        if let Some(b) = effects.beautify.as_mut().filter(|_| map) {
            b.lut = self.ac_table.clone().flatten();
        }
        effects.backdrop = (!map).then_some(background);
        let mut env = Environment {
            pipeline: scene.look.pipeline(),
            ramp: self.actors.first().and_then(|a| a.chara.ramp.clone()),
            effects: Some(effects),
            camera_depth: self.keep_depth || self.outlines.iter().any(|o| o.behind < 1.0),
            clock: self.clock,
            alpha_to_coverage: self.smooth_edges,
            ..Default::default()
        };
        env.map_light_intensity = scene.map_light();
        match scene.key_light() {
            Some(light) => {
                if let Content::Light {
                    from_camera,
                    angles,
                    intensity,
                    shadows,
                    color,
                    ..
                } = light.content
                {
                    env.light_intensity = intensity;
                    env.light_dim = scene.chara_light_dim(light.id);
                    env.light_color = color;
                    env.shadows.enabled = shadows;
                    // CharaStudio's rig, fixed in the scene or kept to
                    // the view.
                    let camera = self.cam.orbit.camera();
                    let follow = from_camera.then_some((camera.eye, camera.target));
                    env.light_dir = Some(crate::scene::chara_light_direction(angles, follow).to_array());
                }
            }
            None => {
                env.light_intensity = 0.0;
                env.shadows.enabled = false;
            }
        }
        env
    }

    pub fn gpu(&self) -> &egui_wgpu::RenderState {
        &self.render_state
    }

    /// The picture `paint` drew last, as egui reads it.
    pub fn shown(&self) -> Option<wgpu::TextureView> {
        let target = self.target.as_ref()?;
        Some(target.texture.create_view(&wgpu::TextureViewDescriptor {
            format: Some(wgpu::TextureFormat::Rgba8Unorm),
            ..Default::default()
        }))
    }

    /// Sends new characters to the GPU, their textures a few a frame and
    /// their shaders on other threads. One is drawn from the frame all of it
    /// is there. Changing the look takes other shaders: until they are
    /// there, this gives the scene in the look it had before.
    fn prepare(&mut self, scene: &Scene, background: [f64; 4]) -> Option<Scene> {
        self.uploads_left = 0;
        self.relighting = false;
        let relit = scene.look != self.look;
        if self.patient || !(relit || self.actors.iter().any(|a| !a.warm)) {
            self.look = scene.look;
            return None;
        }
        let env = self.environment(scene, background);
        let mut budget = UPLOAD_BUDGET;
        let mut here = Vec::new();
        for (i, actor) in self.actors.iter().enumerate().filter(|(_, a)| relit || !a.warm) {
            let draws = actor.chara.scene.pose();
            let shaders = self.renderer.prepare(&draws, &env);
            if actor.warm {
                self.relighting |= shaders > 0;
                continue;
            }
            let textures = self.renderer.warm(&draws, std::mem::take(&mut budget));
            self.uploads_left += textures;
            here.extend((textures + shaders == 0).then_some(i));
        }
        if self.relighting {
            let mut held = scene.clone();
            held.look = self.look;
            return Some(held);
        }
        self.look = scene.look;
        for i in here {
            self.actors[i].warm = true;
        }
        None
    }

    /// Draws the scene's characters that show into a texture of `size`
    /// pixels and returns the id egui shows it under. The texture is made
    /// again only when the size changes.
    pub fn paint(&mut self, scene: &Scene, size: [u32; 2], background: [f64; 4]) -> Result<egui::TextureId> {
        let size = [size[0].max(1), size[1].max(1)];
        if self.target.as_ref().is_none_or(|t| t.size != size) {
            let device = &self.render_state.device;
            let texture = device.create_texture(&wgpu::TextureDescriptor {
                label: Some("viewport"),
                size: wgpu::Extent3d {
                    width: size[0],
                    height: size[1],
                    depth_or_array_layers: 1,
                },
                mip_level_count: 1,
                sample_count: 1,
                dimension: wgpu::TextureDimension::D2,
                format: Renderer::TARGET_FORMAT,
                usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::TEXTURE_BINDING,
                view_formats: &[wgpu::TextureFormat::Rgba8Unorm],
            });
            // egui takes what it samples as display-ready colour, so it gets
            // the stored sRGB bytes as they are, through a plain view; the
            // renderer still writes through the sRGB format.
            let view = texture.create_view(&wgpu::TextureViewDescriptor {
                format: Some(wgpu::TextureFormat::Rgba8Unorm),
                ..Default::default()
            });
            let mut egui_renderer = self.render_state.renderer.write();
            let id = match &self.target {
                Some(old) => {
                    egui_renderer.update_egui_texture_from_wgpu_texture(
                        device,
                        &view,
                        wgpu::FilterMode::Linear,
                        old.id,
                    );
                    old.id
                }
                None => egui_renderer.register_native_texture(device, &view, wgpu::FilterMode::Linear),
            };
            self.target = Some(Target { texture, id, size });
        }
        let held = self.prepare(scene, background);
        let scene = held.as_ref().unwrap_or(scene);
        let glided = self.glide.as_ref().map(|g| g.at(scene, &self.lit_at_last(scene)));
        let scene = glided.as_ref().map_or(scene, |(scene, _)| scene);
        let mut env = self.environment(scene, background);
        if let Some((scene, effects)) = &glided {
            let backdrop = env.effects.as_ref().and_then(|e| e.backdrop);
            env.effects = Some(StudioEffects {
                backdrop,
                ..effects.clone()
            });
            self.renderer.set_map_sun(scene.map_sun());
        }
        let furniture = self.under_flags(scene);
        let target = self.target.as_ref().expect("made above");
        let mut draws = Vec::new();
        let mut outlined = vec![Vec::new(); self.outlines.len()];
        let look = MapLook {
            shown: self.map.shown,
            ..self.map_look(scene)
        };
        let colors = own_colors(scene, self.filters.as_ref(), look, self.ac_table.clone().flatten());
        let mut finishes: Vec<(Finish, Vec<usize>)> = Vec::new();
        // The character lights besides the main one, as handed over.
        let mut others: Vec<ObjectId> = Vec::new();
        // The lamps: the lights that are not character lights and light
        // the characters too.
        let lamps = scene.lamps(false);
        env.lamps = lamps.iter().map(|(_, lamp)| *lamp).collect();
        env.map_lamps = scene.lamps(true).into_iter().map(|(_, lamp)| lamp).collect();
        for actor in self.actors.iter().filter(|a| a.warm && scene.shown(a.id)) {
            let from = draws.len();
            draws.extend(actor.chara.scene.pose());
            for (o, theirs) in self.outlines.iter().zip(&mut outlined) {
                if o.objects.contains(&actor.id) {
                    theirs.extend(from..draws.len());
                }
            }
            for (i, draw) in draws.iter().enumerate().skip(from) {
                let painted = draw.renderer.finish.unwrap_or(actor.chara.finish);
                match finishes.iter_mut().find(|(finish, _)| *finish == painted) {
                    Some((_, theirs)) => theirs.push(i),
                    None => finishes.push((painted, vec![i])),
                }
            }
            // The character light of the character's light group; none
            // leaves it to the ambient light.
            let main = scene.key_light().map(|l| l.id);
            let light = match scene.chara_light_of(actor.id) {
                Some(id) if Some(id) == main => DrawLight::Main,
                Some(id) => {
                    let at = match others.iter().position(|o| *o == id) {
                        Some(at) => at,
                        None => {
                            others.push(id);
                            env.other_lights.push(self.other_light(scene, id));
                            others.len() - 1
                        }
                    };
                    DrawLight::Other(at)
                }
                None => DrawLight::Dark,
            };
            env.draw_lights.resize(from, DrawLight::Main);
            env.draw_lights.resize(draws.len(), light);
            let mask = lamps
                .iter()
                .enumerate()
                .filter(|(_, (id, _))| scene.light_reaches(*id, actor.id))
                .fold(0u32, |m, (i, _)| if i < 32 { m | 1 << i } else { m });
            env.draw_lamps.resize(from, u32::MAX);
            env.draw_lamps.resize(draws.len(), mask);
        }
        env.own_colors = finishes
            .into_iter()
            .filter_map(|(finish, draws)| colors(finish).map(|colors| rk_render::effects::OwnColors { draws, colors }))
            .collect();
        // Map pieces and doors are outlined too, as the map's objects and
        // the copies drawn for duplicates, and what a game's hotspots are on.
        for ((o, draws), shapes) in self.outlines.iter().zip(outlined).zip(furniture) {
            let (map_objects, map_copies) = self.outlined_map(scene, &o.objects);
            env.highlights.push(rk_render::highlight::Highlight {
                draws,
                map_objects,
                map_copies,
                shapes,
                color: o.color,
                edge: o.edge,
                fill: o.fill,
                width: o.width,
                edge_width: o.edge_width,
                behind: o.behind,
                as_shown: o.in_game,
            });
        }
        self.renderer
            .render_to(&target.texture, &draws, &self.cam.orbit.camera(), &env, background)?;
        Ok(target.id)
    }

    /// A character light besides the main one, as the renderer takes it.
    fn other_light(&self, scene: &Scene, id: ObjectId) -> rk_render::OtherLight {
        let (angles, follows, color, intensity) = match scene.get(id).map(|o| &o.content) {
            Some(Content::Light {
                angles,
                from_camera,
                color,
                intensity,
                ..
            }) => (*angles, *from_camera, *color, *intensity),
            _ => ([0.0; 2], false, [1.0; 3], 0.0),
        };
        let camera = self.cam.orbit.camera();
        let follow = follows.then_some((camera.eye, camera.target));
        rk_render::OtherLight {
            dir: crate::scene::chara_light_direction(angles, follow).to_array(),
            color,
            intensity,
            dim: scene.chara_light_dim(id),
        }
    }

    /// Draws a transform gizmo into its layer of `size` pixels, as the
    /// viewport's camera sees it, and returns the id egui shows it under.
    pub fn paint_gizmo(&mut self, size: [u32; 2], view_proj: Mat4, mesh: &GizmoMesh) -> egui::TextureId {
        let size = [size[0].max(1), size[1].max(1)];
        let eye = self.cam.orbit.camera().eye;
        self.gizmo.paint(&self.render_state, size, view_proj, eye, mesh)
    }

    /// Draws the grid on the ground into its layer of `size` pixels, under
    /// what the scene's picture of that size shows, and returns the id
    /// egui shows it under. `None` before the scene was drawn at that
    /// size.
    pub fn paint_grid(&mut self, size: [u32; 2], view_proj: Mat4, grid: &Grid) -> Option<egui::TextureId> {
        let size = [size[0].max(1), size[1].max(1)];
        if self.target.as_ref().is_none_or(|t| t.size != size) {
            return None;
        }
        let depth = self.renderer.camera_depth()?.clone();
        let eye = self.cam.orbit.camera().eye;
        Some(self.grid.paint(&self.render_state, size, view_proj, eye, &depth, grid))
    }

    /// The character a ray from `origin` along `dir` meets first, by the
    /// triangles of its meshes as they are posed, and how far along the
    /// ray. Worked out on the CPU, which a click can afford.
    pub fn pick(&self, scene: &Scene, origin: Vec3, dir: Vec3) -> Option<(ObjectId, f32)> {
        self.cast(scene, origin, dir, &[])
    }

    /// `pick` among the characters that are not in `except`.
    fn cast(&self, scene: &Scene, origin: Vec3, dir: Vec3, except: &[ObjectId]) -> Option<(ObjectId, f32)> {
        self.actors
            .iter()
            .filter(|a| scene.shown(a.id) && !except.contains(&a.id))
            .filter_map(|a| Some((a.id, self.meets(scene, a.id, origin, dir)?)))
            .min_by(|a, b| a.1.total_cmp(&b.1))
    }

    /// Points around a character, or a piece or a door of the map, that tell
    /// how large it is on the screen. A character's are its joints and the
    /// top of its head.
    pub fn around(&self, scene: &Scene, id: ObjectId) -> Vec<Vec3> {
        if let Some(actor) = self.actors.iter().find(|a| a.id == id) {
            /// The top of the hair over the joint of the head, in metres.
            const TOP: f32 = 0.25;
            /// How thick a limb is around its joints.
            const LIMB: f32 = 0.05;
            const JOINTS: [&str; 5] = ["cf_j_head", "cf_j_neck", "cf_j_spine03", "cf_j_hips", "cf_j_waist01"];
            const PAIRS: [&str; 6] = [
                "cf_j_arm00",
                "cf_j_forearm01",
                "cf_j_hand",
                "cf_j_leg01",
                "cf_j_leg03",
                "cf_j_toes",
            ];
            let chara = &actor.chara;
            let joint = |name: &str| Some(chara.scene.world_of(chara.scene.find(chara.top, name)?));
            let sides = PAIRS.iter().flat_map(|n| [format!("{n}_L"), format!("{n}_R")]);
            let mut out = Vec::new();
            for m in JOINTS
                .iter()
                .filter_map(|n| joint(n))
                .chain(sides.filter_map(|n| joint(&n)))
            {
                let at = m.w_axis.truncate();
                out.extend([Vec3::X, Vec3::NEG_X, Vec3::Z, Vec3::NEG_Z].map(|side| at + side * LIMB));
            }
            out.extend(joint("cf_j_head").map(|m| m.transform_point3(Vec3::Y * TOP)));
            return out;
        }
        let corners = self.map_parts(scene, id).into_iter().flat_map(|(piece, m)| {
            let (lo, hi) = (Vec3::from(piece.bounds.0), Vec3::from(piece.bounds.1));
            (0..8).map(move |i| {
                let side = |bit: usize, a: f32, b: f32| if i & bit == 0 { a } else { b };
                m.transform_point3(Vec3::new(side(1, lo.x, hi.x), side(2, lo.y, hi.y), side(4, lo.z, hi.z)))
            })
        });
        let out: Vec<Vec3> = corners.collect();
        match out.is_empty() {
            true => vec![scene.world(id).w_axis.truncate()],
            false => out,
        }
    }

    /// The map's meshes a scene object is, and where they are in the world.
    fn map_parts(&self, scene: &Scene, id: ObjectId) -> Vec<(&MapPiece, glam::Mat4)> {
        let Some((ground, placed)) = self.map_ground(&[]) else {
            return Vec::new();
        };
        let moved = self.map_moved();
        let copy = self.map.copies.iter().find(|(_, _, owner)| *owner == id);
        let parts: Vec<(usize, glam::Mat4)> = match copy {
            Some((object, m, _)) => vec![(*object, *m)],
            None => {
                let place = |o: usize| moved.iter().find(|m| m.0 == o).map_or(glam::Mat4::IDENTITY, |m| m.1);
                let objects = self.map_objects_of(scene, &[id]).into_iter();
                objects.map(|o| (o, place(o))).collect()
            }
        };
        let root = placed.rigid();
        let shown = parts.into_iter().map(|(o, m)| (o, root * m));
        shown
            // One with no size is hidden.
            .filter(|(_, m)| m.determinant().abs() > 1e-9)
            .flat_map(|(o, m)| ground.pieces.iter().filter(move |p| p.object == o).map(move |p| (p, m)))
            .collect()
    }

    /// How far along a ray a character, or a piece or a door of the map, is
    /// met: by its triangles, on the CPU. For a character that is a few
    /// milliseconds, so the same ray gets the same answer for a moment.
    pub fn meets(&self, scene: &Scene, id: ObjectId, origin: Vec3, dir: Vec3) -> Option<f32> {
        let Some(actor) = self.actors.iter().find(|a| a.id == id) else {
            let far = |(piece, m): (&MapPiece, glam::Mat4)| {
                let back = m.inverse();
                let ground = self.map.ground.as_ref()?;
                ground.hit_object(piece.object, back.transform_point3(origin), back.transform_vector3(dir))
            };
            return self
                .map_parts(scene, id)
                .into_iter()
                .filter_map(far)
                .min_by(f32::total_cmp);
        };
        let mut met = self.met.borrow_mut();
        met.retain(|m| m.at.elapsed() < MET_FOR);
        if let Some(known) = met.iter().find(|m| m.id == id && m.ray == (origin, dir)) {
            return known.far;
        }
        let far = Self::character_met(actor, origin, dir);
        met.push(Met {
            id,
            ray: (origin, dir),
            far,
            at: std::time::Instant::now(),
        });
        far
    }

    fn character_met(actor: &Actor, origin: Vec3, dir: Vec3) -> Option<f32> {
        let mut nearest: Option<f32> = None;
        for draw in actor.chara.scene.pose() {
            if draw.renderer.cast_shadows == ShadowCasting::ShadowsOnly {
                continue;
            }
            let reach = nearest.unwrap_or(f32::MAX);
            if draw.bounds.is_some_and(|b| !ray_meets_box(origin, dir, b, reach)) {
                continue;
            }
            let positions = draw.positions();
            let mesh = draw.mesh;
            for sub in mesh.submeshes.iter().filter(|s| s.topology == 0) {
                let first = sub.first_index as usize;
                let indices = mesh.indices.get(first..first + sub.index_count as usize);
                for triangle in indices.unwrap_or_default().chunks_exact(3) {
                    let corner = |i: usize| positions.get(triangle[i] as usize).copied().map(Vec3::from);
                    let (Some(a), Some(b), Some(c)) = (corner(0), corner(1), corner(2)) else {
                        continue;
                    };
                    let t = ray_meets_triangle(origin, dir, a, b, c);
                    nearest = t.into_iter().chain(nearest).min_by(f32::total_cmp);
                }
            }
        }
        nearest
    }

    /// The shown characters and where their bones are in the world, for
    /// telling which of them a box on the screen touches.
    pub fn bones(&self, scene: &Scene) -> Vec<(ObjectId, Vec<Vec3>)> {
        self.actors
            .iter()
            .filter(|a| scene.shown(a.id))
            .map(|a| {
                let (world, active) = a.chara.scene.world();
                let points = world
                    .iter()
                    .zip(&active)
                    .filter(|(_, active)| **active)
                    .map(|(m, _)| m.w_axis.truncate())
                    .collect();
                (a.id, points)
            })
            .collect()
    }

    /// A small picture of the scene as the viewport's camera will see it
    /// once it is at rest, as RGBA bytes of `size` pixels, for the project
    /// selector. A scene with nothing to see shows its ground.
    pub fn snapshot(&mut self, scene: &Scene, size: [u32; 2], background: [f64; 4]) -> Result<Vec<u8>> {
        let camera = self.cam.destination().camera();
        if !self.map.shown && !self.actors.iter().any(|a| scene.shown(a.id)) {
            return Ok(crate::grid_pass::ground_picture(&camera, size, background));
        }
        self.shot(scene, &camera, size, background)
    }

    /// A picture of the scene as the viewport shows it now, as RGBA bytes
    /// of `size` pixels.
    pub fn picture(&mut self, scene: &Scene, size: [u32; 2], background: [f64; 4]) -> Result<Vec<u8>> {
        let camera = self.cam.orbit.camera();
        self.shot(scene, &camera, size, background)
    }

    fn shot(&mut self, scene: &Scene, camera: &Camera, size: [u32; 2], background: [f64; 4]) -> Result<Vec<u8>> {
        let draws: Vec<_> = self
            .actors
            .iter()
            .filter(|a| scene.shown(a.id))
            .flat_map(|a| a.chara.scene.pose())
            .collect();
        let env = self.environment(scene, background);
        self.renderer.render(&draws, camera, &env, size[0], size[1], background)
    }
}

/// The posed meshes of the scene's characters as a surface.
struct Meshes<'a> {
    live: &'a Live,
    scene: &'a Scene,
    except: Vec<ObjectId>,
}

impl crate::surface::Surface for Meshes<'_> {
    fn meet(&self, origin: Vec3, dir: Vec3) -> Option<f32> {
        let characters = self
            .live
            .cast(self.scene, origin, dir, &self.except)
            .map(|(_, far)| far);
        // The map is drawn turned and moved by its root; the ray goes
        // into the map's space the same way, which keeps its lengths.
        let skip = self.live.map_objects_of(self.scene, &self.except);
        let map = self.live.map_ground(&self.except).and_then(|(ground, placed)| {
            let back = placed.rigid().inverse();
            let moved = self.live.map_moved();
            ground
                .hit(
                    back.transform_point3(origin),
                    back.transform_vector3(dir),
                    &moved,
                    &skip,
                )
                .map(|(_, t)| t)
        });
        characters.into_iter().chain(map).min_by(f32::total_cmp)
    }
}

/// Whether a ray passes through a box before it has gone `reach` far.
fn ray_meets_box(origin: Vec3, dir: Vec3, bounds: [[f32; 3]; 2], reach: f32) -> bool {
    let (lo, hi) = (Vec3::from(bounds[0]), Vec3::from(bounds[1]));
    let inv = dir.recip();
    let (a, b) = ((lo - origin) * inv, (hi - origin) * inv);
    let near = a.min(b).max_element();
    let far = a.max(b).min_element();
    far >= near.max(0.0) && near <= reach
}

/// How far along a ray it meets a triangle, from either side.
fn ray_meets_triangle(origin: Vec3, dir: Vec3, a: Vec3, b: Vec3, c: Vec3) -> Option<f32> {
    let (ab, ac) = (b - a, c - a);
    let p = dir.cross(ac);
    let det = ab.dot(p);
    if det.abs() < 1e-12 {
        return None;
    }
    let s = origin - a;
    let u = s.dot(p) / det;
    let q = s.cross(ab);
    let v = dir.dot(q) / det;
    if u < 0.0 || v < 0.0 || u + v > 1.0 {
        return None;
    }
    let t = ac.dot(q) / det;
    (t > 0.0).then_some(t)
}

/// The effects the scene's objects ask for: the first of each that shows.
/// An effect no object asks for is off.
/// Renkatsu's own fog on GlobalFog's maths: exponential squared distance
/// fog, which keeps what is near clear and closes in towards
/// `visibility` metres, where it hides 95%; and under `height` a ground
/// mist in which one sees `mist` metres at the floor. GlobalFog's height
/// fog thickens with the depth under its top, by its height density per
/// metre.
fn own_fog(
    color: Option<[f32; 3]>,
    height: f32,
    visibility: Option<f32>,
    mist: Option<f32>,
) -> rk_render::effects::Fog {
    // exp(-(density * way)^2) is 5% left where density * way is the root
    // of 3.
    let lost = 3.0f32.sqrt();
    let first = rk_render::effects::Fog::default();
    let top = height.max(0.05);
    let see = visibility.map(|v| v.max(0.1));
    let mist = mist.map(|m| m.max(0.1));
    // At the floor a metre of the way counts 1 for the distance fog and
    // height density times the top for the mist.
    let (density, height_density) = match (see, mist) {
        (Some(v), Some(m)) if m < v => (lost / v, (v / m - 1.0) / top),
        (Some(v), _) => (lost / v, 0.0),
        (None, Some(m)) => (lost / m, 1.0 / top),
        (None, None) => (0.0, 0.0),
    };
    rk_render::effects::Fog {
        color: color.unwrap_or(first.color),
        color_from_map: color.is_none(),
        height: top,
        start_distance: 0.0,
        height_density,
        height_fog: height_density > 0.0,
        distance_fog: see.is_some(),
        radial: true,
        mode: rk_render::effects::FogMode::ExponentialSquared { density },
        own: true,
        ..first
    }
}

/// A scene's colour filter: `filter`, or the map's own.
fn color_filter(
    scene: &Scene,
    filters: Option<&Filters>,
    map_filter: Option<i32>,
    filter: Option<usize>,
    blend: f32,
) -> Option<rk_render::effects::ColorFilter> {
    let number = filter.map_or(map_filter.unwrap_or(0), |f| f as i32);
    let lut = filters?.get(&number)?.clone();
    // The filters were made for a lit room: in a dark one their contrast
    // turns colours deep, so the filter fades as the map's light goes, as far
    // as the map's Filter decay says.
    let blend = blend.max(scene.filter_fade());
    Some(rk_render::effects::ColorFilter {
        lut,
        exposure: 1.0,
        blend,
    })
}

/// The filter a scene has by itself, when it shows: the colours Koikatsu's
/// characters are made to be seen in. One picked by hand is for the whole
/// picture, and no character has colours of its own under it: `Err`.
fn own_filter(
    scene: &Scene,
    filters: Option<&Filters>,
    map_filter: Option<i32>,
) -> Result<Option<rk_render::effects::ColorFilter>, ()> {
    use crate::scene::Effect;
    let shown = scene
        .objects()
        .iter()
        .filter(|o| scene.shown(o.id))
        .find_map(|o| match o.content {
            Content::Effect {
                effect: Effect::ColorFilter { filter, blend },
            } => Some((filter, blend)),
            _ => None,
        });
    match shown {
        Some((Some(_), _)) => Err(()),
        Some((None, blend)) => Ok(color_filter(scene, filters, map_filter, None, blend)),
        None => Ok(None),
    }
}

/// The colours characters painted for a finish keep in the scene's picture.
fn own_colors(
    scene: &Scene,
    filters: Option<&Filters>,
    map: MapLook,
    ac_table: Option<Arc<Image>>,
) -> impl Fn(Finish) -> Option<rk_render::effects::Colors> + use<> {
    use rk_render::beautify::Beautify;
    let filter = own_filter(scene, filters, map.filter);
    let curve = if map.shown {
        Beautify::classroom(ac_table)
    } else {
        Beautify::maker()
    };
    let pipeline = scene.look.pipeline();
    move |finish| {
        let filter = filter.as_ref().ok()?;
        rk_render::effects::Colors::kept(finish, pipeline, filter.as_ref(), &curve)
    }
}

fn scene_effects(scene: &Scene, filters: Option<&Filters>, map: MapLook) -> StudioEffects {
    let map_filter = map.filter;
    use crate::scene::Effect;
    use rk_render::effects::{AmbientOcclusion, Bloom, Vignette};
    let mut fx = StudioEffects::default();
    // Of two shown effects of a kind, the first in the scene draws.
    let objects: Vec<_> = scene.objects().iter().filter(|o| scene.shown(o.id)).collect();
    for object in objects {
        let Content::Effect { effect } = &object.content else {
            continue;
        };
        match *effect {
            // The filter a scene has by itself is for Koikatsu's characters
            // alone here (`own_filter`). One picked by hand is for the
            // whole picture.
            Effect::ColorFilter { filter: None, .. } if scene.look == crate::scene::Look::Arp => {}
            Effect::ColorFilter { filter, blend } if fx.color.is_none() => {
                fx.color = color_filter(scene, filters, map_filter, filter, blend);
            }
            Effect::Bloom {
                intensity,
                threshold,
                spread,
            } if fx.bloom.is_none() => {
                fx.bloom = Some(Bloom {
                    intensity,
                    threshold,
                    blur_spread: spread,
                    ..Bloom::default()
                });
            }
            Effect::AmbientOcclusion { intensity, radius } if fx.ao.is_none() => {
                fx.ao = Some(AmbientOcclusion {
                    intensity,
                    radius,
                    ..AmbientOcclusion::default()
                });
            }
            Effect::Vignette { intensity, blur } if fx.vignette.is_none() => {
                fx.vignette = Some(Vignette {
                    intensity,
                    blur,
                    ..Vignette::default()
                });
            }
            Effect::DepthOfField { focal_size, aperture } if fx.dof.is_none() => {
                // It focuses where the camera turns around, as the
                // Studio's CameraTarget does.
                fx.dof = Some(rk_render::effects::DepthOfField {
                    focal_size,
                    aperture,
                    ..rk_render::effects::DepthOfField::default()
                });
            }
            Effect::SunShafts { threshold, color } if fx.shafts.is_none() => {
                // A map's own colour and sun for its time of day; without a
                // map, the scene's colour from the middle of the picture.
                let first = rk_render::effects::SunShafts::default();
                let (own, caster) = match (color, map.shafts) {
                    (None, Some((c, caster))) => (c, caster),
                    (Some(c), Some((_, caster))) => (c, caster),
                    (c, None) => (c.unwrap_or(first.color), None),
                };
                fx.shafts = Some(rk_render::effects::SunShafts {
                    threshold,
                    color: own,
                    caster,
                    ..first
                });
            }
            Effect::Fog {
                color,
                height,
                start_distance,
                visibility,
                mist,
            } if fx.fog.is_none() => {
                let first = rk_render::effects::Fog::default();
                fx.fog = Some(if visibility.is_none() && mist.is_none() {
                    // Without a map, the Studio scene's own fog mode; with a
                    // map that has fog, the renderer takes the map's.
                    rk_render::effects::Fog {
                        color: color.unwrap_or(first.color),
                        color_from_map: color.is_none(),
                        height,
                        start_distance,
                        ..first
                    }
                } else {
                    own_fog(color, height, visibility, mist)
                });
            }
            _ => {}
        }
    }
    if scene.look == crate::scene::Look::Arp {
        finish_as_aicomi(&mut fx, map.shown);
    }
    fx
}

/// Trades CharaStudio's bloom, vignette and occlusion for AiComi's own
/// finish: the character maker's, or a map's in one. The scene's sliders
/// turn AiComi's amounts up and down from where a new scene has them. The
/// maker has no vignette and AiComi no such occlusion: those come only when
/// asked for.
fn finish_as_aicomi(fx: &mut StudioEffects, in_map: bool) {
    use rk_render::beautify::Beautify;
    use rk_render::effects::{AmbientOcclusion, Bloom, Vignette};
    let mut own = if in_map {
        Beautify::classroom(None)
    } else {
        Beautify::maker()
    };
    let first = Bloom::default();
    match fx.bloom.take() {
        Some(b) => {
            own.bloom_intensity *= b.intensity / first.intensity;
            own.bloom_threshold *= b.threshold / first.threshold;
            own.bloom_spread = (own.bloom_spread * b.blur_spread / first.blur_spread).clamp(0.0, 1.0);
        }
        None => own.bloom_intensity = 0.0,
    }
    match fx.vignette.take() {
        Some(v) => {
            let more = v.intensity / Vignette::default().intensity - 1.0;
            own.vignette_outer = (own.vignette_outer + 0.3 * more).clamp(0.0, 0.95);
            if own.vignette_outer > 0.0 {
                own.vignette_inner = 1.0;
            }
        }
        None => own.vignette_outer = 0.0,
    }
    if own.vignette_outer == 0.0 {
        own.vignette_inner = 0.0;
    }
    fx.ao = fx.ao.take().filter(|ao| {
        let first = AmbientOcclusion::default();
        ao.intensity != first.intensity || ao.radius != first.radius
    });
    fx.beautify = Some(own);
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Everyone of a position in one scene, a few frames into it.
    fn playing(
        home: &Path,
        cards: &[(String, Vec<u8>)],
        picks: &[crate::animations::Pick],
    ) -> Option<(crate::state::State, Live)> {
        let mut config = egui_wgpu::WgpuConfiguration::default();
        crate::set_up_graphics(&mut config, &Default::default());
        let instance = wgpu::Instance::new(wgpu::InstanceDescriptor::new_without_display_handle());
        let render_state = egui_wgpu::RenderState::create(&config, &instance, None, Default::default());
        let Ok(render_state) = pollster::block_on(render_state) else {
            eprintln!("no graphics here; skipped");
            return None;
        };
        let _ = std::fs::remove_dir_all(home);
        std::fs::create_dir_all(home).unwrap();
        let mut st = crate::state::State::new(Project::none(), Scene::new());
        st.scripted = true;
        st.new_project(&home.join("P"), "P", 2).unwrap();
        let mut own = Vec::new();
        for (name, bytes) in cards {
            let file = home.join(format!("{name}.png"));
            std::fs::write(&file, bytes).unwrap();
            own.push(st.project.import_card(&file, name).unwrap());
        }
        st.project.save().unwrap();
        st.refresh_content();
        for card in &own {
            st.run(crate::state::Command::AddCard(card.into()));
        }
        let id = |st: &crate::state::State, name: &str| {
            let all = st.doc.scene().objects().iter();
            all.clone().find(|o| o.name == name).map(|o| o.id)
        };
        let ids: Vec<ObjectId> = cards.iter().filter_map(|(name, _)| id(&st, name)).collect();
        assert_eq!(ids.len(), cards.len());
        st.import_animations(picks, false);
        for (n, (&who, pick)) in ids.iter().zip(picks).enumerate() {
            let rel = format!("Animations/{}.rkanim", crate::project::file_name(&pick.name));
            let (place, at) = (crate::pair_drop::Place::Playhead(0.0), egui::Pos2::ZERO);
            crate::pair_drop::dropped(&mut st, who, &rel, place, at, true, false).expect("its card");
            if n > 0 {
                st.snap(who, ids[0]);
            }
        }
        let mut live = Live::new(&render_state).unwrap();
        live.patient = true;
        let mut frame = |live: &mut Live, was| {
            let clock = Clock {
                was,
                now: Playback::Playing,
                dt: 1.0 / 60.0,
                time: 0.3,
                ..Clock::stopped()
            };
            live.follow(
                st.doc.scene(),
                &st.project,
                &mut st.games,
                &mut st.jobs,
                clock,
                &mut st.log,
            );
        };
        frame(&mut live, Playback::Stopped);
        for _ in 0..2 {
            frame(&mut live, Playback::Playing);
        }
        assert_eq!(live.actors.len(), ids.len(), "{:?}", live.failed);
        Some((st, live))
    }

    /// How far each hand and foot is from what it holds, without the hold
    /// and with it.
    fn reached(st: &crate::state::State, live: &mut Live) -> Vec<[f32; 2]> {
        let far = |live: &Live| {
            let mut out = Vec::new();
            for who in 0..live.actors.len() {
                let Some(held) = live.actors[who].chara.held.clone() else {
                    continue;
                };
                let limbs = ["cf_j_hand_L", "cf_j_hand_R", "cf_j_leg03_L", "cf_j_leg03_R"];
                for (l, limb) in limbs.into_iter().enumerate() {
                    let Some(spot) = held.spots[l].filter(|_| held.ties.holds[l].place > 0.99) else {
                        continue;
                    };
                    let me = &live.actors[who].chara;
                    let at = me.scene.world_of(me.scene.find(me.top, limb).unwrap());
                    out.push(at.w_axis.truncate().distance(spot.0));
                }
            }
            out
        };
        let after = far(live);
        for actor in &mut live.actors {
            let mut held = actor.chara.held.take();
            if let Some(held) = &mut held {
                held.weight = 0.0;
            }
            actor.chara.held = held;
        }
        let states = [rk_chara::clothes_state::ON; rk_chara::clothes_state::KINDS];
        for actor in &mut live.actors {
            let Some(p) = &actor.playing else { continue };
            let shown = st.doc.scene().sequence.shown_at(actor.id, 0.3).unwrap();
            let phase = p.phase(shown.card, shown.seconds);
            actor.chara.pose_frame(Some((&p.bound, phase)), &[], None, &states);
        }
        let before = far(live);
        before.into_iter().zip(after).map(|(b, a)| [b, a]).collect()
    }

    /// By how much each male's line passes the place on his partner it is
    /// for, as his animation has it and as it is aimed.
    fn missed(live: &Live) -> Vec<[f32; 2]> {
        let aimed = live.actors.iter().filter_map(|a| {
            let (job, shaft) = (a.aim_job?, a.chara.shaft.as_ref()?);
            let at = |n: usize| a.chara.scene.world_of(n).w_axis.truncate();
            let root = at(shaft.points[0]);
            let to = job.entry - root;
            let past = |line: Vec3| (to - line * to.dot(line)).length();
            let now = shaft.points[1..]
                .iter()
                .map(|&p| past((at(p) - root).normalize_or_zero()))
                .fold(f32::INFINITY, f32::min);
            Some([past(a.shaft_line?), now])
        });
        aimed.collect()
    }

    fn pick(
        name: &str,
        e: &rk_chara::animations::Entry,
        halves: &rk_chara::dan_look::Halves,
    ) -> crate::animations::Pick {
        crate::animations::Pick {
            name: name.to_owned(),
            group: String::new(),
            category: String::new(),
            source: String::new(),
            h: Some(true),
            from: crate::animations::From::Installed {
                bundle: e.bundle.clone(),
                controller: e.controller.clone(),
                state: e.state.clone(),
                over: [e.override_bundle.clone(), e.override_controller.clone()],
            },
            half: halves.pairing(&e.position_controller()),
        }
    }

    /// Hands reach a partner whose body the animation was not made for;
    /// skipped without the games' content.
    #[test]
    fn hands_hold_on_to_a_partner_with_another_body() {
        use rk_chara::ties::Lookup;
        let (Ok(install), Ok(game)) = (rk_chara::aicomi::shared(), rk_vfs::Game::open_user(&[])) else {
            eprintln!("no content here; skipped");
            return;
        };
        let library = rk_chara::animations::Library::of_koikatsu(&game);
        let halves = rk_chara::dan_look::Halves::read(&game);
        let mut ties = Lookup::default();
        // The first position for two in which he holds her with both hands.
        let found = library.entries.iter().find_map(|e| {
            if !e.h || e.state != "WLoop" {
                return None;
            }
            let part = halves.pairing(&e.position_controller())?;
            if part.female || part.others.len() != 1 {
                return None;
            }
            let ties = ties.of(&game, &e.bundle, &e.position_controller(), &e.state, &part.others)?;
            let both = ties.holds[..2].iter().all(|h| h.who == 1 && h.place > 0.99);
            let hers = library.entries.iter().find(|o| {
                o.h && o.state == e.state && o.position_controller().eq_ignore_ascii_case(&part.others[0].controller)
            })?;
            both.then(|| [e.clone(), hers.clone()])
        });
        let Some(found) = found else {
            eprintln!("no Koikatsu here; skipped");
            return;
        };
        let picks: Vec<_> = ["his", "hers"]
            .iter()
            .zip(&found)
            .map(|(name, e)| pick(name, e, &halves))
            .collect();
        let card = |bundle: &str, name: &str| (name.to_owned(), install.text(bundle, name).unwrap().to_vec());
        let cards = [
            card("custom/presets_m_00.unity3d", "ill_Default_Male"),
            card("custom/presets_f_00.unity3d", "ill_Default_Female"),
        ];
        let home = std::env::temp_dir().join(format!("rk-hold-{}", std::process::id()));
        let Some((st, mut live)) = playing(&home, &cards, &picks) else {
            return;
        };
        let missed = missed(&live);
        let far = reached(&st, &mut live);
        live.release();
        let _ = std::fs::remove_dir_all(&home);
        eprintln!("{far:.3?} {missed:.3?}");
        assert!(missed.iter().all(|[_, aimed]| *aimed < 0.003), "{missed:.3?}");
        assert!(far.len() >= 2);
        assert!(far.iter().all(|[_, after]| *after < 0.01), "{far:.3?}");
        assert!(far.iter().any(|[before, _]| *before > 0.02), "{far:.3?}");
    }

    /// Three in one of AiComi's positions: he meets the first of them, and
    /// its sounds play once for all; skipped without the games' content.
    #[test]
    fn a_group_meets_and_sounds_as_one() {
        let (Ok(install), Ok(game)) = (rk_chara::aicomi::shared(), rk_vfs::Game::open_user(&[])) else {
            eprintln!("no content here; skipped");
            return;
        };
        let library = rk_chara::animations::Library::read(&game);
        let halves = rk_chara::dan_look::Halves::read_all(&game);
        let of = |part: &str| {
            let mut all = library.entries.iter();
            all.find(|e| e.h && e.state == "WLoop" && e.position_controller().eq_ignore_ascii_case(part))
        };
        let parts = ["3p_mf2_m_00", "3p_mf2_f1_00", "3p_mf2_f2_00"];
        let picks: Vec<_> = parts
            .iter()
            .map(|part| pick(part, of(part).expect("listed"), &halves))
            .collect();
        let cards: Vec<_> = parts
            .iter()
            .map(|part| {
                let (bundle, name) = match part.contains("_m_") {
                    true => ("custom/presets_m_00.unity3d", "ill_Default_Male"),
                    false => ("custom/presets_f_00.unity3d", "ill_Default_Female"),
                };
                ((*part).to_owned(), install.text(bundle, name).unwrap().to_vec())
            })
            .collect();
        let home = std::env::temp_dir().join(format!("rk-group-{}", std::process::id()));
        let Some((mut st, live)) = playing(&home, &cards, &picks) else {
            return;
        };
        let missed = missed(&live);
        assert!(missed.len() == 1 && missed[0][1] < 0.003, "{missed:.3?}");
        st.audio = rk_audio::Engine::null();
        st.live = Some(live);
        st.playback = Playback::Playing;
        let mut starts = Vec::new();
        for frame in 0..90 {
            st.clock = frame as f32 / 60.0;
            let before = st.audio.active();
            crate::cues::tick(&mut st);
            starts.push(st.audio.active() - before);
        }
        assert!(starts.contains(&1), "{starts:?}");
        assert!(starts.iter().all(|&n| n < 2), "{starts:?}");
        if let Some(mut live) = st.live.take() {
            live.release();
        }
        let _ = std::fs::remove_dir_all(&home);
    }

    /// Hair and chest swing when a playing scene pushes the character, and
    /// the Play menu's switches hold them still.
    #[test]
    fn a_pushed_character_swings_unless_held() {
        use rk_chara::physics::Belongs;
        let Ok(install) = rk_chara::aicomi::shared() else {
            eprintln!("no AiComi here; skipped");
            return;
        };
        let card = install
            .text("custom/presets_f_00.unity3d", "ill_Default_Female")
            .unwrap();
        let home = std::env::temp_dir().join(format!("rk-push-{}", std::process::id()));
        let Some((mut st, mut live)) = playing(&home, &[("Her".to_owned(), card.to_vec())], &[]) else {
            return;
        };
        let id = live.actors[0].id;
        let around = |live: &Live, middle: &str, name: &str| {
            let chara = &live.actors[0].chara;
            let middle = chara.scene.find(chara.top, middle).unwrap();
            let back = chara.scene.world_of(middle).inverse();
            let nodes = chara.scene.subtree(chara.top).into_iter();
            nodes
                .filter(|&n| chara.scene.nodes[n].name.starts_with(name))
                .map(|n| back.transform_point3(chara.scene.world_of(n).w_axis.truncate()))
                .collect::<Vec<_>>()
        };
        let parts = [("cf_j_head", "cf_J_hair"), ("cf_j_spine03", "cf_j_bust01")];
        let mut swing = |live: &mut Live, still: &[Belongs], settled: &[Vec<glam::Vec3>; 2]| {
            live.hold_physics_still(still);
            let mut most = [0.0f32; 2];
            for frame in 0..60 {
                let push = 0.05 * (frame as f32 * 0.15).sin();
                st.doc.move_now(id, [push, 0.0, 0.0]);
                let clock = Clock {
                    was: Playback::Playing,
                    now: Playback::Playing,
                    dt: 1.0 / 60.0,
                    time: 0.3,
                    ..Clock::stopped()
                };
                live.follow(
                    st.doc.scene(),
                    &st.project,
                    &mut st.games,
                    &mut st.jobs,
                    clock,
                    &mut st.log,
                );
                for (most, ((middle, name), start)) in most.iter_mut().zip(parts.iter().zip(settled)) {
                    let now = around(live, middle, name);
                    *most = now.iter().zip(start).map(|(a, b)| a.distance(*b)).fold(*most, f32::max);
                }
            }
            most
        };
        // Two frames of the scene ran before, with nothing to move her.
        let settled = parts.map(|(middle, name)| around(&live, middle, name));
        let [hair, chest] = swing(&mut live, &[], &settled);
        assert!(hair > 0.005 && hair < 0.3, "{hair}");
        assert!(chest > 0.001 && chest < 0.05, "{chest}");
        let [hair, chest] = swing(&mut live, &[Belongs::Hair], &settled);
        assert!(hair < 2e-3 && chest > 0.001, "{hair} {chest}");
        let [_, chest] = swing(&mut live, &[Belongs::Body], &settled);
        assert!(chest < 1e-3, "{chest}");

        // The scene stands and the head turns: the hair swings on and rests.
        live.hold_physics_still(&[]);
        let around_head = |live: &Live| around(live, "cf_j_head", "cf_J_hair");
        let apart = |a: &[glam::Vec3], b: &[glam::Vec3]| {
            let far = a.iter().zip(b).map(|(a, b)| a.distance(*b));
            far.fold(0.0f32, f32::max)
        };
        live.actors[0].chara.look_patterns[1] = 1;
        let mut shapes = vec![around_head(&live)];
        for _ in 0..240 {
            std::thread::sleep(std::time::Duration::from_millis(10));
            live.actors[0].neck_done = false;
            live.look(st.doc.scene());
            shapes.push(around_head(&live));
        }
        assert_eq!(live.actors[0].hair_owed, 0);
        assert!(apart(&shapes[0], &shapes[240]) > 1e-3);
        assert!(apart(&shapes[239], &shapes[240]) < 1e-5);
        live.release();
        let _ = std::fs::remove_dir_all(&home);
    }

    /// Males go by the height of the female their part names first, or of
    /// the next when nobody plays her; two females by each other's too;
    /// and couples who do the same each by their own.
    #[test]
    fn everyone_together_goes_by_the_right_height() {
        use rk_chara::dan_look::{Pairing, Part};
        let part = |own: &str, others: &[&str]| {
            // The females' names start with an f.
            let part = |c: &&str| Part {
                controller: (*c).into(),
                female: c.starts_with('f'),
            };
            Some(std::sync::Arc::new(Pairing {
                position: own.into(),
                female: own.starts_with('f'),
                others: others.iter().map(part).collect(),
            }))
        };
        let own = |h: &[Heights]| h.iter().map(|h| h.own).collect::<Vec<_>>();
        let three = [
            part("m", &["f2", "f1"]),
            part("f1", &["f2", "m"]),
            part("f2", &["f1", "m"]),
            None,
        ];
        let tall = [0.6, 0.1, 0.9, 0.4];
        let heights = heights_together(&three, &tall, |_, _| true);
        assert_eq!(own(&heights), [Some(0.9), None, None, None]);
        assert_eq!((heights[1].other, heights[2].other), (Some(0.9), Some(0.1)));
        let heights = heights_together(&three[..2], &tall[..2], |_, _| true);
        assert_eq!(own(&heights), [Some(0.1), None]);
        // Two couples: 0 with 3, 1 with 2.
        let couples = [
            part("m", &["f"]),
            part("m", &["f"]),
            part("f", &["m"]),
            part("f", &["m"]),
        ];
        let heights = heights_together(&couples, &tall, |a, b| a + b == 3);
        assert_eq!(own(&heights), [Some(0.4), Some(0.9), None, None]);
        let heights = heights_together(&couples, &tall, |_, _| false);
        assert_eq!(own(&heights), [Some(0.9), Some(0.9), None, None]);
    }

    /// An AiComi card goes through the same build as a Koikatsu one, from
    /// AiComi's install or the built-in AiComi content; skipped when
    /// neither is here.
    #[test]
    fn an_aicomi_card_builds_as_a_character() {
        let Ok(install) = rk_chara::aicomi::shared() else {
            eprintln!("no AiComi content here; skipped");
            return;
        };
        let bytes = install
            .text("custom/presets_f_00.unity3d", "ill_Default_Female")
            .unwrap();
        let dir = std::env::temp_dir().join(format!("rk-aicomi-studio-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let card = dir.join("default.png");
        std::fs::write(&card, bytes).unwrap();
        let recipe = Recipe {
            card: card.clone(),
            outfits_from: None,
            outfit_files: Vec::new(),
            outfit: 0,
            outdoor_shoes: false,
        };
        let game = rk_vfs::Game::of_bundles(&[]);
        let actor = Live::build(&game, ObjectId(1), &recipe);
        std::fs::remove_dir_all(&dir).ok();
        let mut actor = actor.unwrap();
        assert!(!actor.male);
        assert_eq!(actor.outfits, 4);
        let drawn = actor.chara.scene.pose().len();
        assert!(drawn > 15, "only {drawn} meshes drawn");
        // Hair and chest rest where they settled, not as the prefabs have them.
        let settled: Vec<Trs> = actor.chara.scene.nodes.iter().map(|n| n.local).collect();
        actor.back_to_rest();
        assert!(actor.chara.scene.nodes.iter().map(|n| n.local).eq(settled));
        let c = &mut actor.chara;
        let rig = c.ik_rig.as_ref().expect("a rig for IK");
        let mut layer = rk_chara::pose::Layer {
            ik_on: true,
            ik: rig.targets_on_bones(&c.scene, c.top),
            ..Default::default()
        };
        const LEFT_HAND: usize = 3;
        // Nearer the body, for the arm is stretched as loaded.
        layer.ik[LEFT_HAND].pos *= Vec3::new(0.7, 0.9, 1.0);
        let states = [rk_chara::clothes_state::ON; rk_chara::clothes_state::KINDS];
        c.pose_frame(None, &[], Some(&layer), &states);
        let hand = c.scene.world_of(c.scene.find(c.top, "cf_j_hand_L").unwrap());
        let own = c.scene.world_of(c.top).inverse() * hand;
        let left = own.w_axis.truncate().distance(layer.ik[LEFT_HAND].pos);
        assert!(left < 0.005, "{left} m from its target");
    }

    #[test]
    fn a_look_shows_once_its_shaders_are_there() {
        use crate::scene::Look;
        let Ok(install) = rk_chara::aicomi::shared() else {
            eprintln!("no AiComi content here; skipped");
            return;
        };
        let card = install.text("custom/presets_f_00.unity3d", "ill_Default_Female");
        let home = std::env::temp_dir().join(format!("rk-look-{}", std::process::id()));
        let made = playing(&home, &[("A".to_owned(), card.unwrap())], &[]);
        std::fs::remove_dir_all(&home).ok();
        let Some((st, mut live)) = made else { return };
        live.patient = false;
        live.actors[0].warm = false;
        let mut scene = st.doc.scene().clone();
        let until = |live: &mut Live, scene: &Scene, there: fn(&Live) -> bool| {
            for _ in 0..6000 {
                live.paint(scene, [64, 64], [0.2, 0.2, 0.2, 1.0]).unwrap();
                if there(live) {
                    return;
                }
                assert!(live.settling(), "nothing would draw the next frame");
                std::thread::sleep(std::time::Duration::from_millis(10));
            }
            panic!("the shaders never came");
        };
        until(&mut live, &scene, |l| l.actors[0].warm);
        assert_eq!(live.look, scene.look);
        for look in [Look::Arp, Look::Krp] {
            scene.look = look;
            until(&mut live, &scene, |l| !l.relighting);
            assert_eq!(live.look, look);
            assert!(live.actors[0].warm, "the character stays in the picture");
        }
    }

    #[test]
    fn a_card_baked_to_keys_poses_as_its_clip() {
        use crate::sequence::{BakedClip, Card, CardLayer, Shown};
        use rk_chara::motion::Skeleton;
        use rk_chara::scene::{Scene, Trs};
        use rk_unityfs::animation::{crc32, AnimationClip, Binding, Target};
        let mut scene = Scene::default();
        let root = scene.add_node("anim", None, Trs::default());
        let stand = Trs {
            pos: Vec3::new(0.0, 0.9, 0.0),
            ..Default::default()
        };
        let hips = scene.add_node("hips", Some(root), stand);
        let rest: Vec<Trs> = scene.nodes.iter().map(|n| n.local).collect();
        // The hips sway over three seconds and come back where they began.
        let rows = vec![
            vec![0.0, 0.9, 0.0],
            vec![0.3, 1.0, 0.0],
            vec![-0.1, 0.8, 0.05],
            vec![0.0, 0.9, 0.0],
        ];
        let binding = Binding {
            path: crc32(b"hips"),
            target: Target::Position,
        };
        let clip = AnimationClip::from_parts(vec![binding], vec![], (1.0, rows), vec![], 3.0, true);
        let motion = Motion::single(clip);
        let bound = motion.bind(&Skeleton::of(&scene, root));
        let playing = Playing { motion, bound };
        let mut card = Card::new(1, 2.0, 5.0, crate::scene::Animation::maker_pose());
        card.clip_in = 0.25;
        card.speed = 1.5;
        let one = Card {
            clip_in: 0.0,
            speed: 1.0,
            ..card.clone()
        };
        let pass = playing.pass();
        let times = pass_times(pass, 30.0);
        assert_eq!((times.len(), times.last().copied()), (91, Some(3.0)));
        let keys = sample_keys(&mut scene, &rest, &[hips], &times, |scene, t| {
            playing.bound.apply(scene, playing.phase(&one, t))
        });
        assert!(keys["hips"].len() < times.len(), "thinned");
        assert_eq!(
            scene.nodes[hips].local.pos, stand.pos,
            "the bones are left as they were"
        );
        card.layer = Some(CardLayer {
            length: 0.0,
            keys: Default::default(),
            baked: Some(BakedClip { on: true, keys }),
        });
        for frame in 0..150 {
            let seconds = frame as f32 / 30.0;
            let phase = playing.phase(&card, seconds);
            playing.bound.apply(&mut scene, phase);
            let clip = scene.nodes[hips].local.pos;
            let shown = Shown { card: &card, seconds };
            for point in [Some((phase, pass)), None] {
                let edits = baked_at(None, Some(shown), 0.0, point).unwrap();
                let baked = edits["hips"].on(rest[hips]).pos;
                // Within a hundredth of a millimetre.
                assert!((clip - baked).length() < 1e-5, "frame {frame}: {clip} {baked}");
            }
        }
    }

    #[test]
    fn a_limb_reaches_its_foot_again_after_its_hip_moves() {
        use rk_chara::scene::{Scene, Trs};
        let at = |x: f32, y: f32, z: f32| Trs {
            pos: Vec3::new(x, y, z),
            ..Default::default()
        };
        let mut scene = Scene::default();
        let hips = scene.add_node("cf_j_hips", None, at(0.0, 1.0, 0.0));
        let thigh = scene.add_node("cf_j_thigh00_L", Some(hips), at(0.1, 0.0, 0.0));
        let leg = scene.add_node("cf_j_leg01_L", Some(thigh), at(0.0, -0.45, 0.05));
        let foot = scene.add_node("cf_j_leg03_L", Some(leg), at(0.0, -0.45, -0.05));
        let foot_was = scene.world_of(foot);
        let knee_was = scene.world_of(leg).w_axis.truncate();
        // The hips move forward and a little down, as for a deeper stroke.
        scene.nodes[hips].local.pos += Vec3::new(0.0, -0.03, 0.06);
        keep_hand(&mut scene, [thigh, leg, foot], &foot_was, knee_was);
        let now = scene.world_of(foot).w_axis.truncate();
        assert!(now.distance(foot_was.w_axis.truncate()) < 1e-3, "foot at {now}");
        // The knee still bends forward.
        assert!(scene.world_of(leg).w_axis.z > now.z, "knee forward");
    }

    #[test]
    fn a_fog_that_shows_turns_the_studios_fog_on() {
        let mut scene = Scene::empty();
        assert!(scene_effects(&scene, None, MapLook::default()).fog.is_none());
        let fog = scene.add(
            "Fog",
            Content::Effect {
                effect: Effect::Fog {
                    color: None,
                    height: 5.0,
                    start_distance: 2.0,
                    visibility: None,
                    mist: None,
                },
            },
            None,
        );
        let fx = scene_effects(&scene, None, MapLook::default()).fog.expect("on");
        assert!(fx.color_from_map);
        assert_eq!((fx.height, fx.start_distance), (5.0, 2.0));
        // Hidden, it is off, as a map's own starts.
        scene.get_mut(fog).unwrap().visible = false;
        assert!(scene_effects(&scene, None, MapLook::default()).fog.is_none());
    }
    use crate::scene::Effect;

    fn table(name: &str) -> Arc<Image> {
        Arc::new(Image {
            name: name.to_owned(),
            width: 1,
            height: 1,
            rgba: vec![0; 4],
            srgb: false,
            repeat: false,
            one_level: false,
            blocks: None,
        })
    }

    #[test]
    fn own_fog_hides_95_percent_at_its_visibility() {
        use rk_render::effects::fog_factor;
        let kept = |fog: &rk_render::effects::Fog, eye_y: f32, way: [f32; 3]| fog_factor(fog, eye_y, way, way[2]);
        let fog = own_fog(None, 1.0, Some(12.0), None);
        assert!((kept(&fog, 1.5, [0.0, 0.0, 12.0]) - 0.05).abs() < 0.01);
        // Clearer than plain exponential fog half way.
        assert!(kept(&fog, 1.5, [0.0, 0.0, 6.0]) > 0.4);
        // In ground mist, one sees its own distance at the floor.
        let mist = own_fog(None, 1.0, Some(200.0), Some(30.0));
        let at_floor = kept(&mist, 0.0, [0.0, 0.0, 30.0]);
        assert!((at_floor - 0.05).abs() < 0.02, "{at_floor}");
        // Above the mist, far clearer.
        assert!(kept(&mist, 3.0, [0.0, 0.0, 30.0]) > 0.9);
    }

    #[test]
    fn an_arp_scene_has_aicomis_finish_and_its_sliders_work() {
        use rk_render::beautify::{Beautify, Tone};
        let mut scene = Scene::new();
        assert!(scene_effects(&scene, None, MapLook::default()).beautify.is_none());
        scene.look = crate::scene::Look::Arp;
        let fx = |scene: &Scene, shown: bool| {
            scene_effects(
                scene,
                None,
                MapLook {
                    shown,
                    ..Default::default()
                },
            )
        };
        // A new scene has the game's own amounts, and nothing of
        // CharaStudio's under them.
        let new = fx(&scene, false);
        assert!(new.bloom.is_none() && new.vignette.is_none() && new.ao.is_none());
        let own = new.beautify.expect("on");
        let maker = Beautify::maker();
        assert_eq!(own.tone, Tone::Aces);
        assert_eq!(
            (
                own.bloom_intensity,
                own.bloom_threshold,
                own.bloom_spread,
                own.vignette_outer
            ),
            (maker.bloom_intensity, maker.bloom_threshold, maker.bloom_spread, 0.0)
        );
        let room = fx(&scene, true).beautify.expect("on");
        assert_eq!((room.tone, room.vignette_outer), (Tone::Agx(3.5), 0.3));
        // Twice the bloom, no vignette.
        let bloom = rk_render::effects::Bloom::default();
        let find = |scene: &Scene, wanted: fn(&Effect) -> bool| {
            let mut all = scene.objects().iter();
            all.find(|o| matches!(&o.content, Content::Effect { effect } if wanted(effect)))
                .expect("a new scene has it")
                .id
        };
        let id = find(&scene, |e| matches!(e, Effect::Bloom { .. }));
        scene.get_mut(id).expect("there").content = Content::Effect {
            effect: Effect::Bloom {
                intensity: bloom.intensity * 2.0,
                threshold: bloom.threshold,
                spread: bloom.blur_spread,
            },
        };
        let id = find(&scene, |e| matches!(e, Effect::Vignette { .. }));
        scene.get_mut(id).expect("there").visible = false;
        let changed = fx(&scene, true).beautify.expect("on");
        assert_eq!((changed.bloom_intensity, changed.vignette_outer), (4.0, 0.0));
    }

    #[test]
    fn characters_keep_the_finish_they_are_painted_for() {
        use crate::scene::{Effect, Look};
        use rk_render::effects::Colors;
        let filters: Filters = [(0, table("Lut_Amount")), (1, table("Lut_TimeSunset1"))].into();
        let mut scene = Scene::new();
        let of = |scene: &Scene, finish| own_colors(scene, Some(&filters), MapLook::default(), None)(finish);
        // Each pipeline's own characters take the picture's colours.
        assert!(of(&scene, Finish::Filter).is_none());
        assert!(matches!(of(&scene, Finish::ToneCurve), Some(Colors::ToneCurve(_))));
        scene.look = Look::Arp;
        assert!(of(&scene, Finish::ToneCurve).is_none());
        match of(&scene, Finish::Filter) {
            Some(Colors::Filter(c)) => assert_eq!(c.lut.name, "Lut_Amount"),
            other => panic!("{other:?}"),
        }
        // A filter picked by hand is for everyone.
        let filter = |o: &&crate::scene::Object| {
            matches!(
                o.content,
                Content::Effect {
                    effect: Effect::ColorFilter { .. }
                }
            )
        };
        let id = scene.objects().iter().find(filter).expect("there").id;
        let pick = |scene: &mut Scene, filter| {
            scene.get_mut(id).expect("there").content = Content::Effect {
                effect: Effect::ColorFilter { filter, blend: 0.0 },
            };
        };
        pick(&mut scene, Some(1));
        assert!(of(&scene, Finish::Filter).is_none());
        scene.look = Look::Krp;
        assert!(of(&scene, Finish::ToneCurve).is_none());
        // Without a filter they have the picture's colours.
        pick(&mut scene, None);
        scene.look = Look::Arp;
        scene.get_mut(id).expect("there").visible = false;
        assert!(of(&scene, Finish::Filter).is_none());
    }

    #[test]
    fn the_scenes_filter_is_the_maps_own_and_follows_its_time() {
        let filters: Filters = [(0, table("Lut_Amount")), (1, table("Lut_TimeSunset1"))].into();
        let mut scene = Scene::new();
        let lut = |scene: &Scene, map: Option<i32>| {
            scene_effects(
                scene,
                Some(&filters),
                MapLook {
                    filter: map,
                    ..Default::default()
                },
            )
            .color
            .map(|c| c.lut.name.clone())
        };
        // A new scene's filter is the map's own: Studio's first without a
        // map, the time's with one.
        assert_eq!(lut(&scene, None).as_deref(), Some("Lut_Amount"));
        assert_eq!(lut(&scene, Some(1)).as_deref(), Some("Lut_TimeSunset1"));
        // Of two shown filters, the first in the scene draws.
        let own = scene.add(
            "Colour filter 2",
            Content::Effect {
                effect: Effect::ColorFilter {
                    filter: Some(0),
                    blend: 0.0,
                },
            },
            None,
        );
        assert_eq!(lut(&scene, Some(1)).as_deref(), Some("Lut_TimeSunset1"));
        // With the first hidden, the second.
        let first = scene
            .objects()
            .iter()
            .find(|o| {
                o.id != own
                    && matches!(
                        o.content,
                        Content::Effect {
                            effect: Effect::ColorFilter { .. }
                        }
                    )
            })
            .unwrap()
            .id;
        // ARP leaves out the scene's own filter, with a map or without, and
        // keeps one picked by hand.
        scene.look = crate::scene::Look::Arp;
        assert_eq!(lut(&scene, Some(1)).as_deref(), Some("Lut_Amount"));
        scene.get_mut(own).unwrap().visible = false;
        assert_eq!(lut(&scene, None), None);
        assert_eq!(lut(&scene, Some(1)), None);
        scene.look = crate::scene::Look::Krp;
        assert_eq!(lut(&scene, Some(1)).as_deref(), Some("Lut_TimeSunset1"));
        scene.get_mut(own).unwrap().visible = true;
        scene.get_mut(first).unwrap().visible = false;
        assert_eq!(lut(&scene, Some(1)).as_deref(), Some("Lut_Amount"));
    }
}
