// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Pictures painted for one skin's texture, carried to a skin whose
//! texture is laid out differently. The two bodies are fitted over each
//! other, and every texel takes the colour of the nearest place on the
//! other skin.

use crate::compose;
use crate::face::FaceSkins;
use crate::loader::Loader;
use crate::scene::{Image, Part, Scene};
use crate::skin_effects::{paint, Levels, EFFECTS};
use crate::Character;
use glam::{Vec2, Vec3};
use rayon::prelude::*;
use rk_unityfs::objects::Mesh;
use std::collections::HashMap;
use std::sync::{Arc, Mutex, OnceLock};

/// Places known along a side of a skin's texture.
const SIZE: usize = 512;
/// How many of them past a triangle's edge are its too, against seams.
const EDGE: f32 = 2.0;
/// The furthest apart two neighbours lie on the other texture, unless a
/// seam of it runs between them.
const SEAM: f32 = 0.02;
/// Side of a search cell, in metres.
const CELL: f32 = 0.02;
/// The furthest a place may lie from the other skin.
const REACH: f32 = 0.06;
/// What a side facing away counts as further, so that a finger or a lip
/// does not take from the one behind it.
const TURNED: f32 = 0.03;

/// A skin's surface, with two places that a fit lays on each other.
#[derive(Debug)]
pub struct Skin {
    points: Vec<Vec3>,
    uv: Vec<Vec2>,
    triangles: Vec<[usize; 3]>,
    marks: [Vec3; 2],
}

fn bounds(points: impl Iterator<Item = Vec3>) -> [Vec3; 2] {
    points.fold([Vec3::MAX, Vec3::MIN], |[low, high], p| [low.min(p), high.max(p)])
}

fn points(mesh: &Mesh) -> impl Iterator<Item = Vec3> + '_ {
    mesh.positions.iter().map(|p| Vec3::from(*p))
}

impl Skin {
    fn new(mesh: &Mesh, marks: [Vec3; 2]) -> Self {
        Self {
            points: points(mesh).collect(),
            uv: mesh.uv[0].iter().map(|uv| Vec2::from(*uv)).collect(),
            triangles: mesh
                .indices
                .chunks_exact(3)
                .map(|t| [t[0] as usize, t[1] as usize, t[2] as usize])
                .collect(),
            marks,
        }
    }

    /// The body, marked by its height alone: the arms' reach differs more
    /// than the rest.
    pub fn body(scene: &Scene) -> Option<Self> {
        let mesh = find(scene, &crate::siru::BODY)?;
        let [low, high] = bounds(points(mesh));
        let half = (high.y - low.y) / 2.0;
        let marks = [Vec3::new(-half, low.y, -half), Vec3::new(half, high.y, half)];
        Some(Self::new(mesh, marks))
    }

    /// The face, marked by the teeth and the upper lashes, which sit alike
    /// on every head.
    pub fn face(scene: &Scene) -> Option<Self> {
        let middle = |names: &[&str]| {
            let [low, high] = bounds(points(find(scene, names)?).filter(|p| p.x > 0.0));
            Some((low + high) / 2.0)
        };
        let lash = middle(&["cf_O_eyeline", "cf_O_eyelash_up"])?;
        let teeth = middle(&["cf_O_tooth"])?;
        let marks = [
            Vec3::new(-lash.x, teeth.y, teeth.z),
            Vec3::new(lash.x, lash.y, teeth.z + 1.0),
        ];
        Some(Self::new(find(scene, &[crate::siru::FACE])?, marks))
    }

    fn corners(&self, triangle: usize) -> [Vec3; 3] {
        self.triangles[triangle].map(|i| self.points[i])
    }
}

fn find<'a>(scene: &'a Scene, names: &[&str]) -> Option<&'a Mesh> {
    let named = scene.renderers.iter().find(|r| names.contains(&r.name.as_str()));
    named.map(|r| &*r.mesh)
}

fn normal([a, b, c]: [Vec3; 3]) -> Vec3 {
    (b - a).cross(c - a).normalize_or_zero()
}

/// The place on a triangle near `p`, as weights of its corners.
fn weights(p: Vec3, [a, b, c]: [Vec3; 3]) -> Vec3 {
    let (ab, ac, ap) = (b - a, c - a, p - a);
    let (d00, d01, d11) = (ab.dot(ab), ab.dot(ac), ac.dot(ac));
    let (d20, d21) = (ap.dot(ab), ap.dot(ac));
    let area = d00 * d11 - d01 * d01;
    if area <= f32::EPSILON * d00 * d11 {
        return Vec3::X;
    }
    let (v, w) = ((d11 * d20 - d01 * d21) / area, (d00 * d21 - d01 * d20) / area);
    let inside = Vec3::new(1.0 - v - w, v, w).max(Vec3::ZERO);
    inside / inside.element_sum()
}

/// Where each texel of one skin's texture lies in another's.
#[derive(Debug)]
pub struct Layout {
    own: Skin,
    painted: Arc<Skin>,
    places: OnceLock<Vec<Option<Vec2>>>,
}

impl Layout {
    /// A picture of the other skin's layout in this one's.
    pub fn carry(&self, picture: &Image) -> Image {
        let places = self.places.get_or_init(|| self.places());
        compose::render(picture.width, picture.height, &picture.name, |uv| {
            let at = Vec2::from(uv) * SIZE as f32 - 0.5;
            let (first, part) = (at.floor(), at - at.floor());
            let get = |x: f32, y: f32| {
                let k = (first + Vec2::new(x, y)).clamp(Vec2::ZERO, Vec2::splat(SIZE as f32 - 1.0));
                places[k.y as usize * SIZE + k.x as usize]
            };
            let Some(own) = get(part.x.round(), part.y.round()) else {
                return [0.0; 4];
            };
            let or_own = |p: Option<Vec2>| p.filter(|p| p.distance(own) < SEAM).unwrap_or(own);
            let row = |y| or_own(get(0.0, y)).lerp(or_own(get(1.0, y)), part.x);
            let place = row(0.0).lerp(row(1.0), part.y);
            compose::sample(picture, place.x, place.y)
        })
    }

    /// The other skin's triangles by the cells they pass through.
    fn cells(&self) -> HashMap<[i32; 3], Vec<usize>> {
        let mut cells: HashMap<[i32; 3], Vec<usize>> = HashMap::new();
        for triangle in 0..self.painted.triangles.len() {
            let [low, high] = bounds(self.painted.corners(triangle).into_iter()).map(cell);
            for x in low[0]..=high[0] {
                for y in low[1]..=high[1] {
                    for z in low[2]..=high[2] {
                        cells.entry([x, y, z]).or_default().push(triangle);
                    }
                }
            }
        }
        cells
    }

    fn places(&self) -> Vec<Option<Vec2>> {
        let cells = self.cells();
        let ([low, high], [to_low, to_high]) = (self.own.marks, self.painted.marks);
        let scale = (to_high - to_low) / (high - low);
        self.texels()
            .into_par_iter()
            .map(|texel| {
                let (triangle, on) = texel?;
                let corners = self.own.corners(triangle);
                let p = corners[0] * on.x + corners[1] * on.y + corners[2] * on.z;
                let (_, place) = self.nearest(&cells, (p - low) * scale + to_low, normal(corners))?;
                Some(place)
            })
            .collect()
    }

    /// The triangle each texel lies on, and where on it.
    fn texels(&self) -> Vec<Option<(usize, Vec3)>> {
        let mut out = vec![None; SIZE * SIZE];
        let mut past = vec![EDGE; SIZE * SIZE];
        for (i, triangle) in self.own.triangles.iter().enumerate() {
            let corners = triangle.map(|k| (self.own.uv[k] * SIZE as f32).extend(0.0));
            let [low, high] = bounds(corners.into_iter());
            let range = |low: f32, high: f32| (low - EDGE).floor() as i32..=(high + EDGE).ceil() as i32;
            for y in range(low.y, high.y) {
                for x in range(low.x, high.x) {
                    let p = Vec3::new(x as f32 + 0.5, y as f32 + 0.5, 0.0);
                    let on = weights(p, corners);
                    let far = p.distance(corners[0] * on.x + corners[1] * on.y + corners[2] * on.z);
                    let wrap = |k: i32| k.rem_euclid(SIZE as i32) as usize;
                    let texel = wrap(y) * SIZE + wrap(x);
                    if far < past[texel] {
                        past[texel] = far;
                        out[texel] = Some((i, on));
                    }
                }
            }
        }
        out
    }

    /// How far the nearest place on the other skin is, and where in its
    /// texture.
    fn nearest(&self, cells: &HashMap<[i32; 3], Vec<usize>>, p: Vec3, facing: Vec3) -> Option<(f32, Vec2)> {
        let mut best = (REACH, None);
        let [x, y, z] = cell(p);
        for ring in 0..=(REACH / CELL) as i32 {
            // A cell of this ring is at least the rings before it away.
            if best.0 < (ring - 1) as f32 * CELL {
                break;
            }
            for (dx, dy, dz) in shell(ring) {
                for &triangle in cells.get(&[x + dx, y + dy, z + dz]).into_iter().flatten() {
                    let corners = self.painted.corners(triangle);
                    let on = weights(p, corners);
                    let place = corners[0] * on.x + corners[1] * on.y + corners[2] * on.z;
                    let turned = if normal(corners).dot(facing) < 0.0 { TURNED } else { 0.0 };
                    let far = p.distance(place) + turned;
                    if far < best.0 {
                        let [a, b, c] = self.painted.triangles[triangle].map(|k| self.painted.uv[k]);
                        best = (far, Some(a * on.x + b * on.y + c * on.z));
                    }
                }
            }
        }
        Some((best.0, best.1?))
    }
}

/// The layout between two skins, made once for all who wear them.
fn shared(own: Skin, painted: Arc<Skin>) -> Arc<Layout> {
    static MADE: Mutex<Vec<Arc<Layout>>> = Mutex::new(Vec::new());
    let mut made = MADE.lock().unwrap_or_else(|e| e.into_inner());
    let same = |l: &&Arc<Layout>| Arc::ptr_eq(&l.painted, &painted) && l.own.uv == own.uv;
    if let Some(layout) = made.iter().find(same) {
        return layout.clone();
    }
    let layout = Arc::new(Layout {
        own,
        painted,
        places: OnceLock::new(),
    });
    made.push(layout.clone());
    layout
}

fn cell(p: Vec3) -> [i32; 3] {
    (p / CELL).floor().as_ivec3().to_array()
}

/// The cells `ring` away from the middle one.
fn shell(ring: i32) -> impl Iterator<Item = (i32, i32, i32)> {
    let all = move || -ring..=ring;
    all()
        .flat_map(move |x| all().flat_map(move |y| all().map(move |z| (x, y, z))))
        .filter(move |(x, y, z)| x.abs().max(y.abs()).max(z.abs()) == ring)
}

/// Koikatsu's body and face, which the skin effects are painted for.
/// `None` without its content.
pub fn koikatsu(game: &rk_vfs::Game, male: bool) -> Option<[Arc<Skin>; 2]> {
    static READ: Mutex<[Option<[Arc<Skin>; 2]>; 2]> = Mutex::new([None, None]);
    let mut read = READ.lock().unwrap_or_else(|e| e.into_inner());
    let kept = &mut read[usize::from(male)];
    if kept.is_none() {
        let mut loader = Loader::new(game);
        let mut scene = Scene::default();
        let mut load = |bundle, name| {
            loader
                .load_prefab(&mut scene, bundle, name, None, None, Part::Body)
                .ok()
        };
        load(
            "chara/oo_base.unity3d",
            if male { "p_cm_body_00" } else { "p_cf_body_00" },
        )?;
        load("chara/bo_head_00.unity3d", "p_cf_head_00")?;
        *kept = Some([Arc::new(Skin::body(&scene)?), Arc::new(Skin::face(&scene)?)]);
    }
    kept.clone()
}

/// A skin texture as built, for the skin effects to be laid over.
pub(crate) struct SkinBase {
    /// The renderers that wear it, and as which texture.
    pub worn: Vec<usize>,
    pub property: &'static str,
    pub image: Arc<Image>,
    /// The face's skin behind a gag eye (`FaceSkins::no_eyeshadow`).
    pub bare: Option<Arc<Image>>,
    /// For a skin that is not laid out as the effects' pictures are.
    pub layout: Option<Arc<Layout>>,
}

impl Character {
    /// Lets a character built with skins of its own layout take the skin
    /// effects, where `game` has the bodies their pictures are painted for.
    pub fn fit_skin_effects(&mut self, game: &rk_vfs::Game, male: bool) {
        let Some([body, face]) = koikatsu(game, male) else {
            return;
        };
        let own = [
            (Skin::body(&self.scene), body, "_Create_main_texture"),
            (Skin::face(&self.scene), face, "_Create_jm_main_skin_head"),
        ];
        let names: [&[&str]; 2] = [&crate::siru::BODY, &[crate::siru::FACE]];
        for (part, (own, painted, property)) in own.into_iter().enumerate() {
            let worn = self
                .scene
                .renderers
                .iter()
                .position(|r| names[part].contains(&r.name.as_str()));
            let slot = worn.and_then(|r| self.scene.renderers[r].materials.first()?.textures.get(property));
            let (Some(own), Some(worn), Some(slot)) = (own, worn, slot) else {
                continue;
            };
            let skins = self.face.as_ref().and_then(|f| f.skins.as_ref()).filter(|_| part == 1);
            self.skin_base[part] = Some(SkinBase {
                worn: vec![worn],
                property,
                image: skins.map_or(&slot.image, |s| &s.painted).clone(),
                bare: skins.map(|s| s.no_eyeshadow.clone()),
                layout: Some(shared(own, painted)),
            });
        }
    }

    /// Whether skin effects can be laid on this character.
    pub fn takes_skin_effects(&self) -> bool {
        self.skin_base.iter().any(Option::is_some)
    }

    /// Lays the skin effects at `levels` over the body and the face, as
    /// KK_SkinEffects does; a part whose effects did not change keeps its
    /// texture.
    pub fn show_skin_effects(&mut self, levels: &Levels) {
        for (part, face) in [(0, false), (1, true)] {
            let changed = EFFECTS
                .iter()
                .zip(levels.iter().zip(&self.skin_shown))
                .any(|(e, (a, b))| e.face == face && a != b);
            let Some(skin) = self.skin_base[part].as_ref().filter(|_| changed) else {
                continue;
            };
            let laid = |base: &Arc<Image>| {
                paint(base, levels, face, skin.layout.as_deref()).map_or_else(|| base.clone(), Arc::new)
            };
            let mut image = laid(&skin.image);
            let mut slots: Vec<_> = Vec::new();
            for (r, renderer) in self.scene.renderers.iter_mut().enumerate() {
                if skin.worn.contains(&r) {
                    let first = renderer.materials.first_mut();
                    slots.extend(first.and_then(|m| m.textures.get_mut(skin.property)));
                }
            }
            let skins = self.face.as_mut().and_then(|f| f.skins.as_mut());
            if let (Some(bare), Some(skins)) = (&skin.bare, skins) {
                let gag = slots.iter().any(|s| Arc::ptr_eq(&s.image, &skins.no_eyeshadow));
                *skins = FaceSkins {
                    painted: image,
                    no_eyeshadow: laid(bare),
                };
                image = if gag { &skins.no_eyeshadow } else { &skins.painted }.clone();
            }
            for slot in slots {
                slot.image = image.clone();
            }
        }
        self.skin_shown = *levels;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_place_finds_the_same_place_of_the_other_skin() {
        let (Ok(install), Ok(game)) = (crate::aicomi::shared(), rk_vfs::Game::open_user(&[])) else {
            return;
        };
        for (name, male) in [("ill_Default_Female", false), ("ill_Default_Male", true)] {
            let card = install.card(name).unwrap();
            let mut chara = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
            assert!(!chara.takes_skin_effects());
            chara.fit_skin_effects(&game, male);
            if !chara.takes_skin_effects() {
                return;
            }
            for (part, close) in [0.012, 0.007].into_iter().enumerate() {
                let layout = chara.skin_base[part].as_ref().unwrap().layout.clone().unwrap();
                let on = layout.texels().iter().flatten().count();
                assert!(layout.places().iter().flatten().count() * 5 > on * 4, "{name} {part}");
                let cells = layout.cells();
                let ([low, high], [to_low, to_high]) = (layout.own.marks, layout.painted.marks);
                let mut far: Vec<f32> = (0..layout.own.triangles.len())
                    .map(|i| {
                        let corners = layout.own.corners(i);
                        let p = (corners[0] + corners[1] + corners[2]) / 3.0;
                        let p = (p - low) * (to_high - to_low) / (high - low) + to_low;
                        layout.nearest(&cells, p, normal(corners)).map_or(REACH, |n| n.0)
                    })
                    .collect();
                far.sort_by(f32::total_cmp);
                assert!(far[far.len() / 2] < close, "{name} {part}: {}", far[far.len() / 2]);
            }
        }
    }

    #[test]
    fn effects_come_off_as_they_went_on() {
        let (Ok(install), Ok(game)) = (crate::aicomi::shared(), rk_vfs::Game::open_user(&[])) else {
            return;
        };
        let card = install.card("ill_Default_Female").unwrap();
        let mut chara = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
        chara.fit_skin_effects(&game, false);
        let Some(skin) = &chara.skin_base[1] else { return };
        let (worn, property, plain) = (skin.worn[0], skin.property, skin.image.clone());
        let shown = |c: &Character| c.scene.renderers[worn].materials[0].textures[property].image.clone();
        let blush = EFFECTS.iter().position(|e| e.key == "BlushFace").unwrap();
        let mut levels = Levels::default();
        levels[blush] = 3;
        chara.show_skin_effects(&levels);
        assert_ne!(shown(&chara).rgba, plain.rgba);
        chara.show_skin_effects(&Levels::default());
        assert_eq!(shown(&chara).rgba, plain.rgba);
    }
}
