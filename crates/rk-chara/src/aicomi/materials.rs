// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the game writes into a character's materials from its card: the
//! colours, sizes and list textures, and the textures it makes
//! (`create`). The game's own code for this is native, so each pairing of
//! a card field with a material property was read off a capture's material
//! dump, where the value the game set equals the card's
//! (`rk aicomi materials` compares the two). Properties whose value the
//! game computes from the card (eye and highlight placement) are not set
//! yet.

use super::create::{self, Area, Paint, Tex};
use super::lists::{category, key, Row};
use super::Install;
use crate::loader::Loader;
use crate::scene::{Image, Instance, MaterialInst, Part, RendererInst, Scene, TexSlot};
use rk_card::aicomi::{field_floats, parts_of, AicomiCard, AicomiCoordinate};
use rk_card::{map_get, Value};
use std::collections::{HashMap, HashSet};
use std::sync::Arc;

/// `ChaListDefine.KeyType` of the texture each list names.
mod tex_key {
    pub const CHEEK: i32 = 2;
    pub const EYE_GRADATION_AB: i32 = 5;
    pub const EYE_GRADATION: i32 = 6;
    pub const EYEBROW: i32 = 11;
    pub const EYE_HI_UP: i32 = 14;
    pub const EYELINE_DOWN: i32 = 15;
    pub const EYELINE_UP: i32 = 17;
    pub const EYEPIPIL: i32 = 18;
    pub const EYELID: i32 = 19;
    pub const EYESHADOW: i32 = 21;
    pub const EYE: i32 = 23;
    pub const EYE_WHITE: i32 = 24;
    pub const DETAIL: i32 = 28;
    pub const LIPLINE: i32 = 29;
    pub const LIP: i32 = 30;
    pub const MOLE: i32 = 41;
    pub const NIP: i32 = 43;
    pub const DETAIL_NORMAL: i32 = 45;
    pub const NOSE: i32 = 46;
    pub const ID: i32 = 26;
    pub const OVER_TOP_MASK: i32 = 48;
    pub const OVER_TOP_MASK_AB: i32 = 49;
    pub const OVER_BOTTOM_MASK: i32 = 50;
    pub const OVER_BOTTOM_MASK_AB: i32 = 51;
    pub const DENT_AB: i32 = 113;
    pub const DENT: i32 = 114;
    /// Whether the row's socks press into the leg.
    pub const SOCKS_DENT: i32 = 135;
    pub const SUNBURN: i32 = 63;
    pub const UNDERHAIR: i32 = 64;
    /// A layout's middle and travel: x, y and size.
    pub const LAYOUT_CENTER: [i32; 3] = [73, 75, 77];
    pub const LAYOUT_MOVE: [i32; 3] = [74, 76, 78];
    pub const PAINT: i32 = 56;
    pub const PAINT_MASK_AB: i32 = 106;
    pub const PAINT_MASK: i32 = 107;
}

/// `ChaListDefine.CategoryNo` of the texture lists.
mod cat {
    pub const BODY_PAINT_LAYOUT: i32 = 3;
    pub const FACE_PAINT_LAYOUT: i32 = 7;
    pub const MOLE_LAYOUT: i32 = 8;
    pub const FACE_DETAIL: i32 = 400;
    pub const EYESHADOW: i32 = 401;
    pub const CHEEK: i32 = 402;
    pub const LIP: i32 = 403;
    pub const LIPLINE: i32 = 404;
    pub const FACE_PAINT: i32 = 405;
    pub const NOSE: i32 = 414;
    pub const MOLE: i32 = 415;
    pub const BODY_DETAIL: i32 = 420;
    /// The body's paints and the clothes' emblems.
    pub const BODY_PAINT: i32 = 421;
    pub const SUNBURN: i32 = 422;
    pub const NIP: i32 = 423;
    pub const UNDERHAIR: i32 = 424;
    pub const PATTERN: i32 = 430;
    pub const HAIRGLOSS: i32 = 433;
}

/// The create materials: their stored values are the inputs the card does
/// not change.
const BODY_CREATE: (&str, &str) = ("chara/body/mat/create/000.unity3d", "cf_m_body_create_00");
const HEAD_CREATE: (&str, &str) = ("chara/head/mat/create/000.unity3d", "cf_m_head_create_00");
/// Sizes of the game's render textures (read from a capture's dump).
const BODY_SIZE: u32 = 2048;
const HEAD_SIZE: u32 = 1024;

fn col(v: &Value, name: &str) -> Option<[f32; 4]> {
    let f = field_floats(v, name);
    (f.len() == 4).then(|| [f[0], f[1], f[2], f[3]])
}

fn num(v: &Value, name: &str) -> Option<f32> {
    map_get(v, name)?.as_f64().map(|x| x as f32)
}

fn int(v: &Value, name: &str) -> Option<i32> {
    map_get(v, name)?.as_i64().map(|x| x as i32)
}

fn flag(v: &Value, name: &str) -> Option<f32> {
    map_get(v, name)?.as_bool().map(|b| if b { 1.0 } else { 0.0 })
}

fn item<'a>(v: &'a Value, name: &str, i: usize) -> Option<&'a Value> {
    map_get(v, name)?.as_array()?.get(i)
}

fn item_col(v: &Value, name: &str, i: usize) -> Option<[f32; 4]> {
    let f: Vec<f32> = item(v, name, i)?
        .as_array()?
        .iter()
        .filter_map(|x| x.as_f64().map(|x| x as f32))
        .collect();
    (f.len() == 4).then(|| [f[0], f[1], f[2], f[3]])
}

/// Whether a material holds a property: values are only written where the
/// material's shader has a place for them.
fn has(m: &MaterialInst, prop: &str) -> bool {
    m.floats.contains_key(prop)
        || m.colors.contains_key(prop)
        || m.tex_st.contains_key(prop)
        || m.textures.contains_key(prop)
}

fn set_color(m: &mut MaterialInst, prop: &str, c: Option<[f32; 4]>) {
    if let Some(c) = c.filter(|_| has(m, prop)) {
        m.colors.insert(prop.into(), c);
    }
}

fn set_float(m: &mut MaterialInst, prop: &str, x: Option<f32>) {
    if let Some(x) = x.filter(|_| has(m, prop)) {
        m.floats.insert(prop.into(), x);
    }
}

/// Binds a texture, keeping the property's scale and offset; `None` clears
/// the property, as the game does for a list row with no texture.
fn set_texture(m: &mut MaterialInst, prop: &str, image: Option<Arc<Image>>) {
    if !has(m, prop) {
        return;
    }
    match image {
        Some(image) => {
            let st = m.tex_st.get(prop).copied().unwrap_or([1.0, 1.0, 0.0, 0.0]);
            m.textures.insert(
                prop.into(),
                TexSlot {
                    image,
                    scale: [st[0], st[1]],
                    offset: [st[2], st[3]],
                },
            );
        }
        None => {
            m.textures.remove(prop);
        }
    }
}

/// The ranges an eye's `EyeLookMaterialControll` stores in the head prefab:
/// each maps a card value from 0 to 1 onto a material value, x and y apart.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct EyeRanges {
    /// `_eyeLR`: the right eye mirrors its x position.
    pub right: bool,
    pub size: [[f32; 2]; 2],
    pub pupil: [[f32; 2]; 2],
    pub highlight: [[f32; 2]; 2],
    pub look: [[f32; 2]; 2],
}

impl EyeRanges {
    /// Reads the script's fields; `None` for any other script.
    pub fn read(o: &rk_unityfs::UObject) -> Option<Self> {
        let range = |name: &str| -> Option<[[f32; 2]; 2]> {
            let r = o.get(name)?;
            let pair = |axis: &str| -> Option<[f32; 2]> {
                let v = r.get(axis)?;
                Some([v.get("x")?.as_f32()?, v.get("y")?.as_f32()?])
            };
            Some([pair("x")?, pair("y")?])
        };
        Some(EyeRanges {
            right: o.get("_eyeLR")?.as_i64()? == 1,
            size: range("_eyeSizeRange")?,
            pupil: range("_eyePupilSizeRange")?,
            highlight: range("_eyeHLSizeRange")?,
            look: range("_eyeLookRange")?,
        })
    }

    /// `_Eye_position`: width and height from the size range, then the
    /// place from the look range, y turned over and x too on the right eye
    /// (`SetEyeWidth`, `SetEyeHeight`, `SetPositionX`, `SetPositionY`).
    pub fn eye(&self, x: f32, y: f32, width: f32, height: f32) -> [f32; 4] {
        let x = if self.right { 1.0 - clamp01(x) } else { x };
        [
            along(self.size[0], width),
            along(self.size[1], height),
            along(self.look[0], x),
            along(self.look[1], 1.0 - clamp01(y)),
        ]
    }

    /// `_Eye_position_add` for the look's rates, the left eye's first
    /// (`EyeLookMaterialControll.Update`).
    pub fn gaze(&self, (h, v): ([f32; 2], f32)) -> [f32; 4] {
        let half = |rate: f32| (rate + 1.0) * 0.5;
        [
            1.0,
            1.0,
            along(self.look[0], half(h[usize::from(self.right)])),
            along(self.look[1], half(-v)),
        ]
    }

    /// The first two of `_Pipil_size` (`SetEyePupilWidth`, `SetEyePupilHeight`).
    pub fn pupil(&self, width: f32, height: f32) -> [f32; 2] {
        [along(self.pupil[0], width), along(self.pupil[1], height)]
    }

    /// `_Highlight_0n_position`: the size from the highlight range, the
    /// place as the card's value less a half, y turned over; no mirroring
    /// (`SetHLWidth`, `SetHLHeight`, `SetPositionX`, `SetPositionY`).
    pub fn highlight(&self, x: f32, y: f32, width: f32, height: f32) -> [f32; 4] {
        [
            along(self.highlight[0], width),
            along(self.highlight[1], height),
            clamp01(x) - 0.5,
            clamp01(1.0 - clamp01(y)) - 0.5,
        ]
    }
}

fn clamp01(x: f32) -> f32 {
    x.clamp(0.0, 1.0)
}

/// From a range's first value to its second.
fn along(range: [f32; 2], t: f32) -> f32 {
    range[0] + (range[1] - range[0]) * clamp01(t)
}

/// The scene renderers that a script's field lists.
fn listed(
    o: &rk_unityfs::UObject,
    script: &rk_vfs::ObjRef,
    assets: &rk_vfs::Assets,
    inst: &Instance,
    field: &str,
) -> Vec<usize> {
    o.get(field)
        .and_then(|v| v.as_array())
        .into_iter()
        .flatten()
        .filter_map(|p| assets.deref(&script.file, p.as_pptr()?))
        .filter_map(|r| inst.renderer_keys.get(&r.key()).copied())
        .collect()
}

/// What an accessory's prefab says about its colours
/// (`ChaAccessoryComponent`).
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct AccessoryParts {
    pub slot: u16,
    /// `useColor01` to `useColor03`.
    used: [bool; 3],
    /// Which of the three takes a pattern (`HasPattern`).
    patterns: [bool; 3],
    /// `rendNormal`: the card's first three colours and the patterns.
    normal: Vec<usize>,
    /// `rendAlpha`: the fourth colour, hidden at alpha 0.
    alpha: Vec<usize>,
    /// `rendHair`: the colour of the back hair.
    hair: Vec<usize>,
}

impl AccessoryParts {
    /// Reads the prefab's script; `None` without one.
    pub fn read(slot: u16, assets: &rk_vfs::Assets, inst: &Instance) -> Option<Self> {
        inst.scripts.iter().find_map(|(_, script)| {
            let o = script.read().ok()?;
            let used = |name: &str| o.get(name).and_then(|v| v.as_i64()).map(|v| v != 0);
            let pattern = |name: &str| o.get(name).and_then(|p| p.get("_id")).and_then(|v| v.as_i64()) >= Some(0);
            let list = |name: &str| listed(&o, script, assets, inst, name);
            Some(AccessoryParts {
                slot,
                used: [used("useColor01")?, used("useColor02")?, used("useColor03")?],
                patterns: ["pattern01", "pattern02", "pattern03"].map(pattern),
                normal: list("rendNormal"),
                alpha: list("rendAlpha"),
                hair: list("rendHair"),
            })
        })
    }

    /// `HumanAccessory.ChangeAccessoryColor` and the `ChangeAccessoryPattern`
    /// family. `hair` is the colour of the back hair.
    fn apply(&self, cx: &mut Ctx, scene: &mut Scene, part: &Value, hair: Option<[f32; 4]>) {
        let patterns: [Option<Arc<Image>>; 3] = std::array::from_fn(|n| {
            let id = item(part, "colorInfo", n).and_then(|i| int(i, "pattern"));
            cx.main_texture(cat::PATTERN, id.filter(|_| self.patterns[n]))
        });
        for &r in &self.normal {
            for m in own_materials(&mut scene.renderers[r]) {
                accessory_values(m, part, self.used);
                for (n, image) in patterns.iter().enumerate() {
                    set_texture(m, &format!("_PatternMask_0{}", n + 1), image.clone());
                }
            }
        }
        for &r in &self.alpha {
            let r = &mut scene.renderers[r];
            let color = item_col(part, "color", 3);
            for m in own_materials(r) {
                set_color(m, "_Main_color_04", color);
            }
            r.enabled &= color.is_none_or(|c| c[3] != 0.0);
        }
        for &r in &self.hair {
            for m in own_materials(&mut scene.renderers[r]) {
                for n in 1..=3 {
                    set_color(m, &format!("_Main_color_0{n}"), hair);
                }
            }
        }
    }
}

/// The materials that the game's setters reach: `Renderer.material`, the
/// first one, on a skinned renderer; a property block, so all of them, on
/// any other.
fn own_materials(r: &mut RendererInst) -> &mut [MaterialInst] {
    let n = if r.skinned {
        r.materials.len().min(1)
    } else {
        r.materials.len()
    };
    &mut r.materials[..n]
}

/// The coloured parts of a hair prefab (`ChaCustomHairComponent`).
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct HairParts {
    slot: u8,
    /// `rendAccessory`: ribbons and pins.
    trims: Vec<usize>,
    /// How many of the card's `acsColor` they take.
    colours: usize,
    /// `rendLines`.
    lines: Vec<usize>,
}

impl HairParts {
    pub fn read(slot: u8, assets: &rk_vfs::Assets, inst: &Instance) -> Option<Self> {
        inst.scripts.iter().find_map(|(_, script)| {
            let o = script.read().ok()?;
            let colours = o.get("acsDefColor")?.as_array().map_or(0, |c| c.len());
            Some(HairParts {
                slot,
                trims: listed(&o, script, assets, inst, "rendAccessory"),
                colours,
                lines: listed(&o, script, assets, inst, "rendLines"),
            })
        })
    }

    /// `HumanHair.ChangeSettingHairAcsColor`, whose colours are never see
    /// through, and `ChangeSettingHairOutlineColor`.
    fn apply(&self, scene: &mut Scene, part: &Value) {
        for &r in &self.trims {
            let Some(m) = scene.renderers[r].materials.first_mut() else {
                continue;
            };
            for n in 0..self.colours.min(3) {
                let color = item_col(part, "acsColor", n).map(|c| [c[0], c[1], c[2], 1.0]);
                set_color(m, &format!("_Main_color_0{}", n + 1), color);
            }
        }
        for &r in &self.lines {
            if let Some(m) = scene.renderers[r].materials.first_mut() {
                set_color(m, "_Line_color", col(part, "outlineColor"));
            }
        }
    }
}

/// An accessory's colours and pattern placement on one of its materials:
/// `color[n]` where the prefab uses it, and each `colorInfo[n]` whole.
fn accessory_values(m: &mut MaterialInst, part: &Value, used: [bool; 3]) {
    for (n, used) in used.into_iter().enumerate() {
        let k = n + 1;
        if used {
            set_color(m, &format!("_Main_color_0{k}"), item_col(part, "color", n));
        }
        let Some(info) = item(part, "colorInfo", n) else {
            continue;
        };
        set_color(m, &format!("_Sub_color_0{k}"), col(info, "patternColor"));
        let pair = |name: &str| {
            let f = field_floats(info, name);
            (f.len() == 2).then(|| (f[0], f[1]))
        };
        if let Some((u, v)) = pair("tiling") {
            set_float(m, &format!("_PatternScale_0{k}u"), Some(u));
            set_float(m, &format!("_PatternScale_0{k}v"), Some(v));
        }
        if let Some((u, v)) = pair("offset") {
            set_float(m, &format!("_PatternOffset_0{k}u"), Some(u));
            set_float(m, &format!("_PatternOffset_0{k}v"), Some(v));
        }
        set_float(m, &format!("_PatternRotator_0{k}"), num(info, "rotate"));
    }
}

/// One entry of a `SetRenderQueue_Custom` that the head's
/// `ChaForegroundComponent` lists: the queue of one material of the
/// renderer on `node`, with the card's foreground switch on and off.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ForegroundQueue {
    pub node: usize,
    /// Listed under `_eyebrows`; `_eyes` otherwise.
    pub eyebrow: bool,
    pub material: usize,
    pub on: i32,
    pub off: i32,
}

impl ForegroundQueue {
    /// The queue for a card's `foregroundEyes` or `foregroundEyebrow`: only
    /// the value 1 is on (`SetForegroundEyesAndEyebrow`,
    /// `ChangeRendererQueue`).
    pub fn queue(&self, flag: Option<i32>) -> i32 {
        if flag == Some(1) {
            self.on
        } else {
            self.off
        }
    }
}

/// The foreground queues of a prefab's scripts, each with the node it sits on.
pub fn foreground_queues(assets: &rk_vfs::Assets, scripts: &[(usize, rk_vfs::ObjRef)]) -> Vec<ForegroundQueue> {
    let read: Vec<_> = scripts
        .iter()
        .filter_map(|(n, s)| Some((*n, s, s.read().ok()?)))
        .collect();
    let mut out = Vec::new();
    for (_, owner, o) in &read {
        for (list, eyebrow) in [("_eyebrows", true), ("_eyes", false)] {
            let Some(entries) = o.get(list).and_then(|v| v.as_array()) else {
                continue;
            };
            for target in entries.iter().filter_map(|e| assets.deref(&owner.file, e.as_pptr()?)) {
                let Some((node, _, script)) = read.iter().find(|(_, s, _)| s.key() == target.key()) else {
                    continue;
                };
                let datas = script.get("m_queueDatas").and_then(|v| v.as_array()).unwrap_or(&[]);
                for d in datas {
                    let int = |name: &str| d.get(name).and_then(|v| v.as_i64());
                    if let (Some(id), Some(on), Some(off)) = (int("id"), int("m_queues"), int("m_queuesBackup")) {
                        out.push(ForegroundQueue {
                            node: *node,
                            eyebrow,
                            material: id.max(0) as usize,
                            on: on as i32,
                            off: off as i32,
                        });
                    }
                }
            }
        }
    }
    out
}

/// The face slider the eyes' `_rotation` takes (`ChangeSettingEyeTilt`).
const EYE_TILT_SLIDER: usize = 33;

// Clothing slots of a card.
const BRA: u8 = 2;
const SHORTS: u8 = 3;
const PANTYHOSE: u8 = 5;
const SOCKS: u8 = 6;
/// The bodysuit over the legs that `UpdateDentTexture` names by its number.
const DENTED_BODYSUIT: i32 = 58;

/// The items the builder loaded, for the values that belong to one item.
#[derive(Default)]
pub struct Items {
    /// The eyes' ranges, from the head prefab.
    pub eyes: Vec<EyeRanges>,
    /// The head prefab's foreground queues.
    pub queues: Vec<ForegroundQueue>,
    pub accessories: Vec<AccessoryParts>,
    pub hair: Vec<HairParts>,
    pub clothes: Vec<Garment>,
    /// Root node of the hand nails.
    pub hand_nails: Option<usize>,
}

/// Where a paint layer can go: the middle of its travel and how far it
/// goes from there, each x, y and size.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct PaintRange {
    pub center: [f32; 3],
    pub travel: [f32; 3],
}

impl PaintRange {
    /// A layout row of the lists.
    fn of_row(row: &Row) -> Self {
        let read = |keys: [i32; 3]| keys.map(|k| row.raw(k).and_then(|v| v.parse().ok()).unwrap_or(0.0));
        PaintRange {
            center: read(tex_key::LAYOUT_CENTER),
            travel: read(tex_key::LAYOUT_MOVE),
        }
    }

    /// `_Paint_position_0n` for a card's `layout`, whose values run from 0
    /// to 1 (`ChaClothesComponent.Paint.GetPosition`; the body's, the face's
    /// and the mole's rows go by the same rule).
    fn place(&self, [x, y, turn, size]: [f32; 4]) -> [f32; 4] {
        let ([cx, cy, cs], [mx, my, ms]) = (self.center, self.travel);
        [
            along([cx + mx, cx - mx], x),
            along([cy + my, cy - my], y),
            clamp01(turn) - 0.5,
            along([cs - ms, cs + ms], size),
        ]
    }
}

/// A paint layer of the card, placed.
#[derive(Default)]
struct Painted {
    image: Option<Arc<Image>>,
    color: [f32; 4],
    position: [f32; 4],
}

impl Painted {
    fn layer(&self) -> Paint<'_> {
        match &self.image {
            Some(image) => Paint {
                tex: Tex::new(Some(image), create::BLACK),
                color: self.color,
                position: self.position,
            },
            None => Paint::none(),
        }
    }
}

/// A garment worn.
pub struct Garment {
    pub slot: u8,
    pub row: Row,
    /// Where each paint layer can go; `None` where the garment takes none.
    pub paints: [Option<PaintRange>; 3],
    /// The renderers each of its three made textures goes to.
    pub made: [Vec<usize>; 3],
    /// Its `rendNormal01`.
    pub normal: Vec<usize>,
}

impl Garment {
    /// Reads the prefab's `ChaClothesComponent`: `CreateClothesMainTexture`
    /// puts the first texture on `rendNormal01` and `rendAccessory`, the
    /// second on `rendNormal02` and the third on `rendNormal03`.
    pub fn read(slot: u8, row: Row, assets: &rk_vfs::Assets, inst: &Instance) -> Self {
        let mut made: [Vec<usize>; 3] = Default::default();
        let mut normal = Vec::new();
        let mut paints = [None; 3];
        for (_, script) in &inst.scripts {
            let Ok(o) = script.read() else { continue };
            for (n, name) in ["paint01", "paint02", "paint03"].into_iter().enumerate() {
                // `HasPaint`: a number below zero is no paint.
                let paint = o.get(name).filter(|p| p.get("_id").and_then(|v| v.as_i64()) >= Some(0));
                let range = |name: &str| paint?.get(name)?.floats::<3>();
                if let (Some(center), Some(travel)) = (range("_center"), range("_move")) {
                    paints[n] = Some(PaintRange { center, travel });
                }
            }
            for (n, list) in [
                (0, "rendNormal01"),
                (0, "rendAccessory"),
                (1, "rendNormal02"),
                (2, "rendNormal03"),
            ] {
                let found = listed(&o, script, assets, inst, list);
                if list == "rendNormal01" {
                    normal.extend(found.iter().copied());
                }
                made[n].extend(found);
            }
        }
        Self {
            slot,
            row,
            paints,
            made,
            normal,
        }
    }
}

struct Ctx<'a, 'g> {
    loader: &'a mut Loader<'g>,
    install: &'a Install,
}

impl Ctx<'_, '_> {
    /// The texture a list row names under `tex`, from the bundle under `ab`.
    fn row_texture(&mut self, row: Option<&Row>, tex: i32, ab: i32) -> Option<Arc<Image>> {
        let row = row?;
        let (name, bundle) = (row.get(tex)?, row.get(ab)?);
        let image = self.loader.image_by_name(bundle, name, None);
        // A list can name a picture its bundle never had, as the game's own
        // does for a man's hoodie: that shows without it in the game too.
        if image.is_none() && !self.loader.has_bundle(bundle) {
            self.loader.warn(format!("texture {name} is not in {bundle}"));
        }
        image
    }

    fn list_texture(&mut self, category: i32, id: Option<i32>, tex: i32) -> Option<Arc<Image>> {
        let install = self.install;
        self.row_texture(install.lists.get(category, id?), tex, key::MAIN_AB)
    }

    /// A paint layer of the card (`paintInfos`, `moleInfo`): its texture by
    /// its list, its colour and its place within `range`.
    fn painted(&mut self, info: Option<&Value>, category: i32, tex: i32, range: Option<PaintRange>) -> Painted {
        let (Some(info), Some(range)) = (info, range) else {
            return Painted::default();
        };
        let layout = field_floats(info, "layout");
        let [x, y, turn, size] = layout[..] else {
            return Painted::default();
        };
        Painted {
            image: self.list_texture(category, int(info, "ID"), tex),
            color: col(info, "color").unwrap_or([1.0; 4]),
            position: range.place([x, y, turn, size]),
        }
    }

    /// The same for the body and the face, where a list of layouts by the
    /// card's `layoutID` says where a layer can go.
    fn painted_by_layout(&mut self, info: Option<&Value>, layouts: i32, category: i32, tex: i32) -> Painted {
        let install = self.install;
        let range = info
            .and_then(|i| install.lists.get(layouts, int(i, "layoutID")?))
            .map(PaintRange::of_row);
        self.painted(info, category, tex, range)
    }

    /// A pattern, hair gloss or other list whose texture sits under MainTex.
    fn main_texture(&mut self, category: i32, id: Option<i32>) -> Option<Arc<Image>> {
        let install = self.install;
        self.row_texture(install.lists.get(category, id?), key::MAIN_TEX, key::MAIN_TEX_AB)
    }
}

/// Writes the card's values into the built character's materials. Returns
/// the face's skins, where the eyes shown pick between two.
pub fn apply(
    loader: &mut Loader,
    scene: &mut Scene,
    install: &Install,
    card: &AicomiCard,
    coord: Option<&AicomiCoordinate>,
    items: &Items,
) -> Option<crate::face::FaceSkins> {
    let mut cx = Ctx { loader, install };
    let nil = Value::Nil;
    let (face, body) = (&card.face, &card.body);
    let makeup = coord.map_or(&nil, |c| &c.face_makeup);
    let body_makeup = coord.map_or(&nil, |c| &c.body_makeup);
    let hair = coord.map_or(&nil, |c| &c.hair);
    let accessory = coord.map_or(&nil, |c| &c.accessory);
    let clothes = coord.map_or(&nil, |c| &c.clothes);
    let skin = col(body, "skinMainColor");

    // The ramp, the shadow depth and the line width are one setting for
    // the whole character (`HumanDataGraphic`).
    let ramp = card
        .ramp_id()
        .and_then(|id| install.lists.get(category::MT_RAMP, id as i32))
        .and_then(|row| Some((row.get(key::MAIN_AB)?, row.get(key::LAMP_TEX)?)))
        .and_then(|(ab, name)| cx.loader.image_by_name(ab, name, None));

    // List textures.
    let nip = cx.list_texture(cat::NIP, int(body, "nipId"), tex_key::NIP);
    let underhair = cx.list_texture(cat::UNDERHAIR, int(body, "underhairId"), tex_key::UNDERHAIR);
    let [body_detail, body_normal] = [tex_key::DETAIL, tex_key::DETAIL_NORMAL]
        .map(|tex| cx.list_texture(cat::BODY_DETAIL, int(body, "detailId"), tex));
    let face_detail = cx.list_texture(cat::FACE_DETAIL, int(face, "detailId"), tex_key::DETAIL);
    let cheek = cx.list_texture(cat::CHEEK, int(makeup, "cheekId"), tex_key::CHEEK);
    let lip = cx.list_texture(cat::LIP, int(makeup, "lipId"), tex_key::LIP);
    let lipline = cx.list_texture(cat::LIPLINE, int(face, "lipLineId"), tex_key::LIPLINE);
    let nose = cx.list_texture(cat::NOSE, int(face, "noseId"), tex_key::NOSE);
    let eyebrow = cx.list_texture(category::MT_EYEBROW, int(face, "eyebrowId"), tex_key::EYEBROW);
    let lash_up = cx.list_texture(category::MT_EYELINE_UP, int(face, "eyelineUpId"), tex_key::EYELINE_UP);
    let lash_down = cx.list_texture(
        category::MT_EYELINE_DOWN,
        int(face, "eyelineDownId"),
        tex_key::EYELINE_DOWN,
    );
    let eyelid = cx.list_texture(category::MT_EYELID, int(face, "eyelidId"), tex_key::EYELID);
    let eye_white = cx.list_texture(category::MT_EYE_WHITE, int(face, "whiteId"), tex_key::EYE_WHITE);
    let gloss = cx.main_texture(cat::HAIRGLOSS, int(hair, "glossId"));
    // The masks the top and the bottom lay over the body and what is worn
    // under them (`SetAlphaMaskTextures`).
    let [top_mask, bottom_mask] = [
        (0, tex_key::OVER_TOP_MASK, tex_key::OVER_TOP_MASK_AB),
        (1, tex_key::OVER_BOTTOM_MASK, tex_key::OVER_BOTTOM_MASK_AB),
    ]
    .map(|(slot, tex, ab)| {
        let garment = items.clothes.iter().find(|g| g.slot == slot);
        garment.and_then(|g| cx.row_texture(Some(&g.row), tex, ab))
    });

    // Where the socks press into the leg (`UpdateDentTexture`), and how much
    // (`UpdateDentPower`): the body, the tights and the socks give way, and
    // so does the one bodysuit the game names.
    let socks = items.clothes.iter().find(|g| g.slot == SOCKS).map(|g| &g.row);
    let dent = socks.and_then(|row| cx.row_texture(Some(row), tex_key::DENT, tex_key::DENT_AB));
    let dent_power = socks
        .filter(|row| row.int(tex_key::SOCKS_DENT).is_some_and(|on| on != 0))
        .and_then(|_| num(clothes, "dentPower"))
        .unwrap_or(0.0);
    let dented: HashSet<usize> = items
        .clothes
        .iter()
        .filter(|g| {
            matches!(g.slot, PANTYHOSE | SOCKS) || (g.slot == BRA && g.row.int(tex_key::ID) == Some(DENTED_BODYSUIT))
        })
        .flat_map(|g| g.normal.iter().copied())
        .collect();

    let body_skin = body_texture(&mut cx, body, body_makeup);
    let (head_skin, head_bare) = head_texture(&mut cx, card, makeup).unzip();
    let skins = head_skin
        .clone()
        .zip(head_bare.flatten())
        .map(|(painted, no_eyeshadow)| crate::face::FaceSkins { painted, no_eyeshadow });
    let mut cloth: HashMap<usize, Arc<Image>> = HashMap::new();
    for g in &items.clothes {
        let part = parts_of(clothes).get(g.slot as usize).unwrap_or(&nil);
        for (made, renderers) in cloth_textures(&mut cx, g, part).iter().zip(&g.made) {
            if let Some(made) = made {
                cloth.extend(renderers.iter().map(|&r| (r, made.clone())));
            }
        }
    }

    let hand_nails: HashSet<usize> = items
        .hand_nails
        .map(|root| scene.subtree(root).into_iter().collect())
        .unwrap_or_default();
    let shape = card.body_shape();
    let face_shape = card.face_shape();
    for (index, r) in scene.renderers.iter_mut().enumerate() {
        let hand = hand_nails.contains(&r.node);
        let left = !r.name.ends_with("_R");
        for q in items.queues.iter().filter(|q| q.node == r.node) {
            let field = if q.eyebrow {
                "foregroundEyebrow"
            } else {
                "foregroundEyes"
            };
            if let Some(m) = r.materials.get_mut(q.material) {
                m.render_queue = q.queue(int(face, field));
            }
        }
        for (place, m) in r.materials.iter_mut().enumerate() {
            if !m.shader.starts_with("AC/") && !m.shader.starts_with("LIF/") {
                continue;
            }
            // Not the eyebrows, nor the teeth and tongue (AC/acs outside an
            // accessory): the dump shows theirs untouched.
            let fixed = m.shader == "AC/eyebrow" || (m.shader == "AC/acs" && matches!(r.part, Part::Head | Part::Body));
            if !fixed {
                set_float(m, "_Shadow_power", card.shadow_depth());
                set_float(m, "_Line_width", card.line_width());
            }
            if let Some(ramp) = &ramp {
                set_texture(m, "_Lamp", Some(ramp.clone()));
            }
            match m.shader.as_str() {
                "AC/skin_body" => {
                    set_color(m, "_Shadow_color", col(body, "skinShadowColor"));
                    set_color(m, "_Highlight_color", col(body, "skinHighlightColor"));
                    set_color(m, "_Detail_color_02", item_col(body, "skinDetailColors", 1));
                    set_color(m, "_Nip_color_01", col(body, "nipColor"));
                    set_float(m, "_Nip_size", num(body, "areolaSize"));
                    set_color(m, "_Under_hair_color", col(body, "underhairColor"));
                    // Slider 3 is the bust size.
                    set_float(m, "_Bust_size", shape.get(3).copied());
                    set_float(m, "_SkinIntensity", num(body, "detailPower"));
                    set_float(m, "_Bust_shadowonoff", flag(body, "drawBustShadow"));
                    set_texture(m, "_Detail_mask_02", body_detail.clone());
                    set_texture(m, "_Normal_map", body_normal.clone());
                    set_texture(m, "_Nip", nip.clone());
                    set_texture(m, "_Under_hair_texture", underhair.clone());
                    set_texture(m, "_Cloth_alpha", top_mask.clone());
                    set_texture(m, "_Cloth_alpha_bot", bottom_mask.clone());
                    set_texture(m, "_Create_main_texture", body_skin.clone());
                    set_texture(m, "_Create_dent_texture", dent.clone());
                    set_float(m, "_Dent_power", Some(dent_power));
                }
                "AC/skin_head" => {
                    set_color(m, "_Shadow_color", col(body, "skinShadowColor"));
                    set_color(m, "_spcolor", col(face, "detailColor"));
                    set_float(m, "_sppower", num(face, "detailPower"));
                    set_texture(m, "_spmap", face_detail.clone());
                    set_color(m, "_Cheek_color", col(makeup, "cheekColor"));
                    set_color(m, "_Cheek_highlight_color", col(makeup, "cheekHighlightColor"));
                    let pos = field_floats(makeup, "cheekPos");
                    set_float(m, "_Cheek_position_x", pos.first().copied());
                    set_float(m, "_Cheek_position_y", pos.get(1).copied());
                    set_float(m, "_Cheek_rotation", num(makeup, "cheekRotation"));
                    set_float(m, "_Cheek_size", num(makeup, "cheekSize"));
                    set_color(m, "_Lip_color", col(makeup, "lipColor"));
                    set_color(m, "_Lip_highlight_color", col(makeup, "lipHighlightColor"));
                    set_texture(m, "_Cheek_texture", cheek.clone());
                    set_texture(m, "_Lip_texture", lip.clone());
                    set_texture(m, "_Lip_line_texture", lipline.clone());
                    set_texture(m, "_Nose_texture", nose.clone());
                    set_texture(m, "_Create_jm_main_skin_head", head_skin.clone());
                }
                "AC/hair" | "AC/hair_outline" => {
                    let Part::Hair(slot) = r.part else { continue };
                    let Some(part) = parts_of(hair).get(slot as usize) else {
                        continue;
                    };
                    if m.shader == "AC/hair" {
                        set_color(m, "_Main_color", col(part, "baseColor"));
                        set_color(m, "_Sub_color_01", col(part, "startColor"));
                        set_color(m, "_Sub_color_02", col(part, "endColor"));
                        set_color(m, "_Highlight_color", col(part, "glossColor"));
                        set_float(m, "_LightLength", num(hair, "glossSize"));
                        set_color(m, "_Shadow_color", col(part, "shadowColor"));
                        set_color(m, "_Ex_hair_color", col(part, "meshColor"));
                        set_float(m, "_Ex_hair_color_onoff", flag(part, "useMesh"));
                        set_color(m, "_Ex_hair_color2", col(part, "innerColor"));
                        set_float(m, "_Ex_hair_color2_onoff", flag(part, "useInner"));
                        set_color(m, "_Add_skin_color", skin);
                        set_texture(m, "_Highlight_texture", gloss.clone());
                    }
                }
                "AC/eyebrow" => {
                    set_color(m, "_eyebrow_color01", col(face, "eyebrowColor"));
                    set_color(m, "_eyebrow_color02", col(face, "eyebrowColor2"));
                    set_float(m, "_BrowLength", num(face, "eyebrowWidth"));
                    set_float(m, "_BrowWidth", num(face, "eyebrowHeight"));
                    if let Some(t) = &eyebrow {
                        set_texture(m, "_eyebrow_texture", Some(t.clone()));
                    }
                }
                "AC/eyelash_up" => {
                    set_color(m, "_Eyelash_color01", col(face, "eyelineColor"));
                    set_color(m, "_Eyelash_color02", col(face, "eyelineColor2"));
                    set_color(m, "_Eyelash_color03", col(face, "eyelineColor3"));
                    set_texture(m, "_Eyelash_up_texture", lash_up.clone());
                    set_texture(m, "_Eyelash_dw_texture", lash_down.clone());
                }
                "AC/eyelid" => {
                    let pos = field_floats(face, "eyelidPos");
                    set_float(m, "_Eyelid_position_x", pos.first().copied());
                    set_float(m, "_Eyelid_position_y", pos.get(1).copied());
                    set_float(m, "_Eyelid_rotation", num(face, "eyelidRotation"));
                    set_float(m, "_Eyelid_size", num(face, "eyelidSize"));
                    set_texture(m, "_Eyelid_texture", eyelid.clone());
                }
                "AC/eye" => {
                    // The card's first pupil is taken as the left eye's.
                    let Some(p) = item(face, "pupil", usize::from(!left)) else {
                        continue;
                    };
                    for (prop, field) in [
                        ("_Eye_color_01", "eye01Color"),
                        ("_Eye_color_02", "eye02Color"),
                        ("_Eye_color_03", "eye03Color"),
                        ("_Piple_color_01", "pupil01Color"),
                        ("_Piple_color_02", "pupil02Color"),
                        ("_Piple_color_03", "pupil03Color"),
                        ("_Grade_color", "eyeGradColor"),
                    ] {
                        set_color(m, prop, col(p, field));
                    }
                    set_float(m, "_Grade_position", num(p, "eyeGradPosition"));
                    set_float(m, "_Grade_size", num(p, "eyeGradSize"));
                    let grade =
                        int(p, "gradMaskId").and_then(|id| cx.install.lists.get(category::MT_EYE_GRADATION, id));
                    let grade = cx.row_texture(grade, tex_key::EYE_GRADATION, tex_key::EYE_GRADATION_AB);
                    set_texture(m, "_Grade_texture", grade);
                    set_color(m, "_Eye_white_color_01", col(face, "whiteBaseColor"));
                    set_color(m, "_Eye_white_color_02", col(face, "whiteSubColor"));
                    set_texture(m, "_Shadow_mask", eye_white.clone());
                    let eye = cx.list_texture(category::MT_EYE, int(p, "id"), tex_key::EYE);
                    set_texture(m, "_Eye_mask", eye);
                    let pipil = cx.list_texture(category::MT_EYEPIPIL, int(p, "overId"), tex_key::EYEPIPIL);
                    set_texture(m, "_Pipil_texture", pipil);
                    set_float(m, "_rotation", face_shape.get(EYE_TILT_SLIDER).copied());
                    let ranges = items.eyes.iter().find(|e| e.right != left);
                    if let (Some(e), Some(x), Some(y), Some(w), Some(h)) = (
                        ranges,
                        num(face, "eyeX"),
                        num(face, "eyeY"),
                        num(face, "eyeWidth"),
                        num(face, "eyeHeight"),
                    ) {
                        set_color(m, "_Eye_position", Some(e.eye(x, y, w, h)));
                    }
                    if let (Some(e), Some(w), Some(h)) = (ranges, num(face, "pupilWidth"), num(face, "pupilHeight")) {
                        let old = m.colors.get("_Pipil_size").copied().unwrap_or_default();
                        let [px, py] = e.pupil(w, h);
                        set_color(m, "_Pipil_size", Some([px, py, old[2], old[3]]));
                    }
                    for n in 0..3 {
                        let Some(h) = item(p, "highlightInfos", n) else {
                            continue;
                        };
                        if let (Some(e), Some(x), Some(y), Some(w), Some(hh)) =
                            (ranges, num(h, "x"), num(h, "y"), num(h, "width"), num(h, "height"))
                        {
                            let prop = format!("_Highlight_0{}_position", n + 1);
                            set_color(m, &prop, Some(e.highlight(x, y, w, hh)));
                        }
                        set_color(m, &format!("_Highlight_color_0{}", n + 1), col(h, "color"));
                        set_float(m, &format!("_Highlight_0{}_rotation", n + 1), num(h, "rotation"));
                        let t = cx.list_texture(category::MT_EYE_HI_UP, int(h, "id"), tex_key::EYE_HI_UP);
                        set_texture(m, &format!("_Highlight_texture_0{}", n + 1), t);
                    }
                }
                "AC/nail" => {
                    let field = if hand { "nailInfo" } else { "nailLegInfo" };
                    let Some(nail) = map_get(body_makeup, field) else {
                        continue;
                    };
                    for n in 0..3 {
                        set_color(m, &format!("_Nail_main_color_0{}", n + 1), item_col(nail, "colors", n));
                        let paint = item(nail, "paintInfos", n).and_then(|p| col(p, "color"));
                        set_color(m, &format!("_Paint_color_0{}", n + 1), paint);
                    }
                    set_float(m, "_Nail_gloss_power", num(nail, "glossPower"));
                }
                "AC/cloth" | "AC/cloth_alpha" | "LIF/lif_main_cloth" | "LIF/lif_main_cloth_socks" => {
                    let Part::Clothes(slot) = r.part else { continue };
                    // `Mask_BraDef`, `Mask_BraNuge`, `Mask_InnerTB`,
                    // `Mask_InnerB` and `Mask_Panst`, by the names they are
                    // found by.
                    let masked = match slot {
                        BRA => matches!(r.name.as_str(), "o_bra_a" | "o_bra_b" | "o_shorts_a"),
                        SHORTS => r.name == "o_shorts_a",
                        PANTYHOSE => r.name == "o_panst_a",
                        _ => false,
                    };
                    if masked && place == 0 {
                        set_texture(m, "_Cloth_alpha", top_mask.clone());
                        set_texture(m, "_Cloth_alpha_bot", bottom_mask.clone());
                    }
                    // `Renderer.material`: only the first one.
                    if let (0, Some(image)) = (place, cloth.get(&index)) {
                        set_texture(m, "_Create_main_texture", Some(image.clone()));
                    }
                    if place == 0 && dented.contains(&index) {
                        set_texture(m, "_Create_dent_texture", dent.clone());
                        set_float(m, "_Dent_power", Some(dent_power));
                    }
                }
                _ => {}
            }
        }
    }
    for a in &items.accessories {
        if let Some(part) = parts_of(accessory).get(a.slot as usize) {
            let back = parts_of(hair).first().and_then(|h| col(h, "baseColor"));
            a.apply(&mut cx, scene, part, back);
        }
    }
    for h in &items.hair {
        if let Some(part) = parts_of(hair).get(h.slot as usize) {
            h.apply(scene, part);
        }
    }
    skins
}

/// Puts a mod's material on AiComi's own shader where it has the version
/// of an earlier game, whose properties are the same but for one name.
pub fn renew(m: &mut MaterialInst) {
    let own = match m.shader.trim_start_matches("LIF/") {
        "lif_main_acs" => "AC/acs",
        "lif_main_acs_alpha" => "AC/acs_alpha",
        "lif_main_cloth" => "LIF/lif_main_cloth",
        "lif_main_cloth_alpha" => "AC/cloth_alpha",
        "lif_main_hair" => "AC/hair",
        "lif_main_hair_outline" => "AC/hair_outline",
        _ => return,
    };
    m.shader = own.to_owned();
    // The earlier versions let no light through.
    m.floats.entry("_sss_Intensity".to_owned()).or_insert(0.0);
    if own == "AC/cloth_alpha" {
        if let Some(mask) = m.textures.remove("_Main_color_mask") {
            m.textures.insert("_ColorMask".to_owned(), mask);
        }
    }
}

/// A stored colour of a create material.
fn stored_color(m: Option<&MaterialInst>, prop: &str, or: [f32; 4]) -> [f32; 4] {
    m.and_then(|m| m.colors.get(prop).copied()).unwrap_or(or)
}

fn stored_image<'a>(m: Option<&'a MaterialInst>, prop: &str) -> Option<&'a Image> {
    m.and_then(|m| m.textures.get(prop)).map(|t| &*t.image)
}

/// The body's skin texture (`CreateBodyTexture`): the skin colour, the
/// sunburn and the paints. The game also hands the shader the body row's own
/// texture, which it does not read.
fn body_texture(cx: &mut Ctx, body: &Value, makeup: &Value) -> Option<Arc<Image>> {
    let mat = cx.loader.material_by_name(BODY_CREATE.0, BODY_CREATE.1, None);
    let mat = mat.as_ref();
    let sunburn = cx.list_texture(cat::SUNBURN, int(body, "sunburnId"), tex_key::SUNBURN);
    let paints = [0, 1, 2].map(|n| {
        let info = item(makeup, "paintInfos", n);
        cx.painted_by_layout(info, cat::BODY_PAINT_LAYOUT, cat::BODY_PAINT, tex_key::PAINT)
    });
    let made = create::Body {
        main_color: col(body, "skinMainColor")?,
        sunburn: Tex::new(sunburn.as_deref(), create::BLACK),
        sunburn_color: col(body, "sunburnColor").unwrap_or(stored_color(mat, "_Sunburn_color", [1.0, 0.0, 0.0, 1.0])),
        paint_mask: Tex::new(stored_image(mat, "_Paint_mask"), create::WHITE),
        paints: paints.each_ref().map(Painted::layer),
    }
    .render(BODY_SIZE);
    Some(Arc::new(made))
}

/// The head's skin texture (`CreateFaceTexture`): the skin colour over the
/// head's own texture, the mouth colour inside its mask, and the eyeshadow.
/// `CreateFaceTexture` takes the main texture and the mouth mask
/// (`sSkinMaskID`) from the head's list row, by keys 34 and 6; the mouth
/// colour and the paint mask are the create material's own, which the face's
/// code never sets.
/// The head's skin, and the one without eyeshadow where it has any.
fn head_texture(cx: &mut Ctx, card: &AicomiCard, makeup: &Value) -> Option<(Arc<Image>, Option<Arc<Image>>)> {
    let mat = cx.loader.material_by_name(HEAD_CREATE.0, HEAD_CREATE.1, None);
    let mat = mat.as_ref();
    let install = cx.install;
    let row = install
        .lists
        .get(category::BO_HEAD, card.face_int("headId").unwrap_or(0) as i32);
    let facetype = cx.row_texture(row, key::MAIN_TEX, key::MAIN_TEX_AB);
    let skin_mask = cx.row_texture(row, key::COLOR_MASK_TEX, key::COLOR_MASK_AB);
    let eyeshadow = cx.list_texture(cat::EYESHADOW, int(makeup, "eyeshadowId"), tex_key::EYESHADOW);
    let paints = [0, 1, 2].map(|n| {
        let info = item(makeup, "paintInfos", n);
        cx.painted_by_layout(info, cat::FACE_PAINT_LAYOUT, cat::FACE_PAINT, tex_key::PAINT)
    });
    let mole = map_get(&card.face, "moleInfo");
    let mole = cx.painted_by_layout(mole, cat::MOLE_LAYOUT, cat::MOLE, tex_key::MOLE);
    let mut head = create::Head {
        main_color: col(&card.body, "skinMainColor")?,
        mouth_color: stored_color(mat, "_Mouth_color", [1.0, 0.5501, 0.533, 1.0]),
        skin_mask: Tex::new(skin_mask.as_deref(), create::BLACK),
        facetype: Tex::new(facetype.as_deref(), create::WHITE),
        paints: paints.each_ref().map(Painted::layer),
        paint_mask: Tex::new(stored_image(mat, "_Paint_mask"), create::BLACK),
        mole: mole.layer(),
        eyeshadow: Tex::new(eyeshadow.as_deref(), create::BLACK),
        eyeshadow_color: col(makeup, "eyeshadowColor").unwrap_or([0.0, 0.0, 1.0, 1.0]),
    };
    let made = Arc::new(head.render(HEAD_SIZE));
    let bare = (eyeshadow.is_some() && head.eyeshadow_color[3] > 0.0).then(|| {
        head.eyeshadow_color[3] = 0.0;
        Arc::new(head.render(HEAD_SIZE))
    });
    Some((made, bare))
}

/// The three textures of a garment (`CreateClothesTexture`). The list row
/// names up to three sources, each with its colour mask, by the keys
/// `InitBaseCustomTextureClothes` asks for; the card gives the four colours
/// and patterns.
fn cloth_textures(cx: &mut Ctx, garment: &Garment, part: &Value) -> [Option<Arc<Image>>; 3] {
    let row = &garment.row;
    let sets = [
        (key::MAIN_TEX, key::MAIN_TEX_AB, key::COLOR_MASK_TEX, key::COLOR_MASK_AB),
        (key::MAIN_TEX02, key::MAIN_TEX02_AB, 4, 3),
        (101, 100, 99, 98),
    ];
    let mut areas = [Area::plain([1.0; 4]); 4];
    let mut patterns: [Option<Arc<Image>>; 4] = Default::default();
    for (n, area) in areas.iter_mut().enumerate() {
        let Some(info) = item(part, "colorInfo", n) else {
            continue;
        };
        if let Some(c) = col(info, "baseColor") {
            area.color = c;
        }
        let Some(p) = map_get(info, "patternInfo") else {
            continue;
        };
        patterns[n] = cx.main_texture(cat::PATTERN, int(p, "pattern"));
        if let Some(c) = col(p, "patternColor") {
            area.pattern_color = c;
        }
        let (tiling, offset) = (field_floats(p, "tiling"), field_floats(p, "offset"));
        if let [u, v] = tiling[..] {
            area.scale = [u, v];
        }
        if let [u, v] = offset[..] {
            area.offset = [u, v];
        }
        if let Some(r) = num(p, "rotate") {
            area.rotation = r;
        }
    }
    for (area, pattern) in areas.iter_mut().zip(&patterns) {
        area.pattern = Tex::new(pattern.as_deref(), create::BLACK);
    }
    let paints = [0, 1, 2].map(|n| {
        cx.painted(
            item(part, "paintInfos", n),
            cat::BODY_PAINT,
            tex_key::PAINT,
            garment.paints[n],
        )
    });
    let paint_mask = cx.row_texture(Some(row), tex_key::PAINT_MASK, tex_key::PAINT_MASK_AB);
    sets.map(|(tex, tex_ab, mask, mask_ab)| {
        let main = cx.row_texture(Some(row), tex, tex_ab)?;
        let color_mask = cx.row_texture(Some(row), mask, mask_ab);
        let made = create::Cloth {
            main: Tex::new(Some(&main), create::WHITE),
            color_mask: Tex::new(color_mask.as_deref(), create::RED),
            areas,
            paint_mask: Tex::new(paint_mask.as_deref(), create::WHITE),
            paints: paints.each_ref().map(Painted::layer),
        }
        .render();
        Some(Arc::new(made))
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn material() -> MaterialInst {
        let mut m = MaterialInst::default();
        m.floats.insert("_Shadow_power".into(), 1.0);
        m.colors.insert("_Main_color".into(), [1.0; 4]);
        m.tex_st.insert("_Nip".into(), [2.0, 2.0, 0.5, 0.5]);
        m
    }

    /// The school crest on the default character's collar, with the limits
    /// of its garment.
    #[test]
    fn a_paint_goes_where_its_garment_lets_it() {
        let collar = PaintRange {
            center: [0.333, -0.2, -5.0],
            travel: [0.1, 0.05, 2.0],
        };
        let near =
            |a: [f32; 4], b: [f32; 4]| assert!(a.iter().zip(b).all(|(a, b)| (a - b).abs() < 1e-6), "{a:?} {b:?}");
        near(collar.place([0.5, 0.0, 0.5, 0.5]), [0.333, -0.15, 0.0, -5.0]);
        // Sliders run against x and y and with the size; past the ends they
        // stay there.
        near(collar.place([1.0, 1.0, 1.0, 1.0]), [0.233, -0.25, 0.5, -3.0]);
        near(collar.place([-1.0, 2.0, 0.0, 0.0]), [0.433, -0.25, -0.5, -7.0]);
        let mut row = Row::default();
        for (key, value) in [
            (73, "-0.14"),
            (74, "0.06"),
            (75, "0.16"),
            (76, "0.07"),
            (77, "-2.5"),
            (78, "3"),
        ] {
            row.values.insert(key, value.into());
        }
        near(PaintRange::of_row(&row).place([0.5; 4]), [-0.14, 0.16, 0.0, -2.5]);
    }

    #[test]
    fn accessories_take_the_colours_their_prefab_uses() {
        let key = |k: &str| Value::from(k);
        let floats = |f: &[f64]| Value::Array(f.iter().map(|x| Value::from(*x)).collect());
        let info = |tiling: [f64; 2], rotate: f64| {
            Value::Map(vec![
                (key("pattern"), Value::from(0)),
                (key("tiling"), floats(&tiling)),
                (key("patternColor"), floats(&[1.0, 1.0, 1.0, 1.0])),
                (key("offset"), floats(&[0.5, 0.25])),
                (key("rotate"), Value::from(rotate)),
            ])
        };
        let part = Value::Map(vec![
            (
                key("color"),
                Value::Array(vec![floats(&[0.2, 0.6, 0.2, 1.0]), floats(&[0.9, 0.9, 0.9, 1.0])]),
            ),
            (
                key("colorInfo"),
                Value::Array(vec![info([0.5, 0.5], 0.75), info([0.0, 0.0], 0.5)]),
            ),
        ]);
        let mut m = MaterialInst::default();
        for c in ["_Main_color_01", "_Main_color_02", "_Sub_color_01", "_Sub_color_02"] {
            m.colors.insert(c.into(), [0.5; 4]);
        }
        for f in [
            "_PatternScale_01u",
            "_PatternScale_02v",
            "_PatternOffset_01v",
            "_PatternRotator_01",
        ] {
            m.floats.insert(f.into(), 1.0);
        }
        accessory_values(&mut m, &part, [true, false, false]);
        assert_eq!(m.colors["_Main_color_01"], [0.2, 0.6, 0.2, 1.0]);
        // The second colour is not one the prefab uses: it keeps its own.
        assert_eq!(m.colors["_Main_color_02"], [0.5; 4]);
        assert_eq!(m.colors["_Sub_color_02"], [1.0; 4]);
        assert_eq!(
            (m.floats["_PatternScale_01u"], m.floats["_PatternScale_02v"]),
            (0.5, 0.0)
        );
        assert_eq!(
            (m.floats["_PatternOffset_01v"], m.floats["_PatternRotator_01"]),
            (0.25, 0.75)
        );
        // A property the material does not have is not added.
        assert!(!m.floats.contains_key("_PatternScale_01v"));
    }

    #[test]
    fn foreground_queues_are_on_only_at_one() {
        let q = ForegroundQueue {
            node: 0,
            eyebrow: true,
            material: 0,
            on: 2800,
            off: 2900,
        };
        assert_eq!(q.queue(Some(1)), 2800);
        assert_eq!((q.queue(Some(0)), q.queue(Some(2)), q.queue(None)), (2900, 2900, 2900));
    }

    #[test]
    fn eye_values_follow_the_prefabs_ranges() {
        // The ranges of head 0's left eye and the default card's values;
        // the results are the ones a capture's dump shows.
        let left = EyeRanges {
            right: false,
            size: [[5.0, 0.8], [5.0, 1.2]],
            pupil: [[2.0, 0.2], [2.0, 0.4]],
            highlight: [[3.0, 0.5], [3.0, 0.5]],
            look: [[-0.18, 0.05], [-0.07, 0.2]],
        };
        let near = |a: &[f32], b: &[f32]| a.iter().zip(b).all(|(x, y)| (x - y).abs() < 2e-4);
        let eye = left.eye(0.827_619_14, 0.617_343_8, 0.898_466_94, 0.925_590_63);
        assert!(
            near(&eye, &[1.226_439, 1.482_755_7, 0.010_352_403, 0.033_317_186]),
            "{eye:?}"
        );
        let right = EyeRanges {
            right: true,
            look: [[-0.05, 0.18], [-0.07, 0.2]],
            ..left
        };
        let eye = right.eye(0.827_619_14, 0.617_343_8, 0.898_466_94, 0.925_590_63);
        assert!(near(&eye[2..], &[-0.010_352_403, 0.033_317_186]), "{eye:?}");
        assert!(near(&left.pupil(0.462_208_33, 0.388_663_53), &[1.168_025, 1.378_138_3]));
        let h = left.highlight(0.524_562_9, 0.815_101_15, 0.822_404_9, 0.696_815);
        assert!(
            near(&h, &[0.943_987_6, 1.257_962_5, 0.024_562_895, -0.315_101_15]),
            "{h:?}"
        );
    }

    #[test]
    fn a_card_keeps_its_brows_shine_and_skin_detail() {
        let card = super::super::default_dir().join("DefaultData/0/chara/female/AC_F_013.png");
        let Ok(install) = super::super::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let card = install.card(card.to_str().unwrap()).unwrap();
        let chara = super::super::build(&install, &card, &Default::default()).unwrap();
        let value = |shader: &str, prop: &str| {
            let mut all = chara.scene.renderers.iter().flat_map(|r| &r.materials);
            all.find(|m| m.shader == shader).expect(shader).floats[prop]
        };
        assert_eq!(
            value("AC/eyebrow", "_BrowLength"),
            num(&card.face, "eyebrowWidth").unwrap()
        );
        assert_eq!(
            value("AC/eyebrow", "_BrowWidth"),
            num(&card.face, "eyebrowHeight").unwrap()
        );
        assert_eq!(
            value("AC/skin_body", "_SkinIntensity"),
            num(&card.body, "detailPower").unwrap()
        );
        assert_eq!(
            value("AC/hair", "_LightLength"),
            num(&card.coordinates[card.worn_outfit()].hair, "glossSize").unwrap()
        );
    }

    #[test]
    fn values_go_only_where_the_material_has_the_property() {
        let mut m = material();
        set_float(&mut m, "_Shadow_power", Some(0.5));
        set_float(&mut m, "_Line_width", Some(0.3));
        set_color(&mut m, "_Main_color", Some([0.1, 0.2, 0.3, 1.0]));
        set_color(&mut m, "_Other", Some([0.0; 4]));
        assert_eq!(m.floats["_Shadow_power"], 0.5);
        assert!(!m.floats.contains_key("_Line_width"));
        assert_eq!(m.colors["_Main_color"], [0.1, 0.2, 0.3, 1.0]);
        assert!(!m.colors.contains_key("_Other"));
    }

    #[test]
    fn a_texture_keeps_the_propertys_placement_and_none_clears_it() {
        let mut m = material();
        let image = Arc::new(Image::unity_black());
        set_texture(&mut m, "_Nip", Some(image.clone()));
        assert_eq!(m.textures["_Nip"].scale, [2.0, 2.0]);
        assert_eq!(m.textures["_Nip"].offset, [0.5, 0.5]);
        set_texture(&mut m, "_Nip", None);
        assert!(!m.textures.contains_key("_Nip"));
        set_texture(&mut m, "_Absent", Some(image));
        assert!(!m.textures.contains_key("_Absent"));
    }

    #[test]
    fn card_fields_read_as_colours_numbers_and_flags() {
        let v = Value::Map(vec![
            (
                Value::from("c"),
                Value::Array(vec![
                    Value::F32(1.0),
                    Value::F32(0.5),
                    Value::F32(0.25),
                    Value::F32(1.0),
                ]),
            ),
            (Value::from("n"), Value::F32(0.5)),
            (Value::from("b"), Value::Boolean(true)),
            (
                Value::from("list"),
                Value::Array(vec![Value::Array(vec![
                    Value::F32(0.0),
                    Value::F32(0.0),
                    Value::F32(0.0),
                    Value::F32(1.0),
                ])]),
            ),
        ]);
        assert_eq!(col(&v, "c"), Some([1.0, 0.5, 0.25, 1.0]));
        assert_eq!(num(&v, "n"), Some(0.5));
        assert_eq!(flag(&v, "b"), Some(1.0));
        assert_eq!(item_col(&v, "list", 0), Some([0.0, 0.0, 0.0, 1.0]));
        assert_eq!(col(&v, "n"), None);
    }
}
