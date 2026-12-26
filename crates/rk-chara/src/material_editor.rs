// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: GPL-3.0-or-later

//! Material overrides saved by the MaterialEditor plugin: floats, colours,
//! textures, shader swaps and renderer switches, addressed by the object
//! they belong to and a material or renderer name.

use crate::scene::{DrawState, Image, MaterialInst, Scene, ShadowCasting, TexSlot};
use rk_card::{map_get, ExtData, Value};
use std::collections::HashMap;
use std::sync::Arc;

pub const KEY: &str = "com.deathweasel.bepinex.materialeditor";

/// What an override is attached to. Clothing and accessories also carry an
/// outfit index; hair and the character itself do not.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Owner {
    Clothing(i64),
    Accessory(i64),
    Hair(i64),
    Character,
}

/// Scene renderers per owner, filled in while the character is built.
pub type Targets = HashMap<Owner, Vec<usize>>;

fn owner(entry: &Value, outfit: i64) -> Option<Owner> {
    let slot = map_get(entry, "Slot").and_then(Value::as_i64).unwrap_or(0);
    let coordinate = map_get(entry, "CoordinateIndex").and_then(Value::as_i64).unwrap_or(0);
    match map_get(entry, "ObjectType").and_then(Value::as_i64)? {
        1 => (coordinate == outfit).then_some(Owner::Clothing(slot)),
        2 => (coordinate == outfit).then_some(Owner::Accessory(slot)),
        3 => Some(Owner::Hair(slot)),
        4 => Some(Owner::Character),
        _ => None,
    }
}

fn text<'a>(entry: &'a Value, key: &str) -> Option<&'a str> {
    map_get(entry, key).and_then(Value::as_str)
}

fn floats(v: &Value) -> Vec<f32> {
    v.as_array()
        .map(|a| a.iter().filter_map(|x| x.as_f64().map(|f| f as f32)).collect())
        .unwrap_or_default()
}

/// Decodes an embedded PNG or JPEG to a bottom-up RGBA image.
pub(crate) fn decode(bytes: &[u8], name: String) -> Option<Image> {
    let img = image::load_from_memory(bytes).ok()?.flipv().into_rgba8();
    Some(Image {
        name,
        width: img.width(),
        height: img.height(),
        rgba: img.into_raw(),
        srgb: true,
        repeat: true,
        one_level: false,
        blocks: None,
    })
}

/// A shader MaterialEditor can switch to: its draw state, the queue its
/// XML entry forces, if any, and the values the entry sets on a switch.
#[derive(Debug, Clone, PartialEq)]
pub struct Shader {
    pub draw: DrawState,
    pub queue: Option<i32>,
    pub defaults: Vec<(String, ShaderDefault)>,
    /// The properties the shader declares, with its own default values.
    pub props: Vec<rk_unityfs::objects::ShaderProp>,
}

/// A `DefaultValue` from a shader's XML entry. Texture and keyword defaults
/// are not applied yet.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum ShaderDefault {
    Float(f32),
    Color([f32; 4]),
}

impl ShaderDefault {
    /// Reads a value as MaterialEditor does: a float, or a colour written as
    /// comma-separated components.
    pub fn parse(kind: &str, value: &str) -> Option<ShaderDefault> {
        match kind {
            "Float" => value.trim().parse().ok().map(ShaderDefault::Float),
            "Color" => {
                let v: Vec<f32> = value.split(',').map(|x| x.trim().parse().ok()).collect::<Option<_>>()?;
                match v[..] {
                    [r, g, b] => Some(ShaderDefault::Color([r, g, b, 1.0])),
                    [r, g, b, a, ..] => Some(ShaderDefault::Color([r, g, b, a])),
                    _ => None,
                }
            }
            _ => None,
        }
    }
}

/// Face materials whose queue survives a shader switch.
const EYE_MATERIALS: [&str; 6] = [
    "cf_m_eyeline_00_up",
    "cf_m_eyeline_kage",
    "cf_m_eyeline_down",
    "cf_m_sirome_00",
    "cf_m_hitomi_00",
    "cf_m_mayuge_00",
];

/// Switches a material to another shader as MaterialEditor does. A shader it
/// cannot load leaves the material alone. Otherwise the material takes the
/// new shader's queue, unless the XML entry sets one or the material is one
/// of the eye materials, which keep theirs. A queue saved with the entry
/// wins over all of them. Values the game set on properties the material
/// does not store are lost with the old shader. The entry's default values
/// are set last, as MaterialAPI.SetShader does; the card's own values come
/// after.
fn switch_shader(m: &mut MaterialInst, name: Option<&str>, shader: Option<&Shader>, queue: Option<i32>) {
    if let (Some(name), Some(sh)) = (name, shader) {
        m.shader = name.to_string();
        m.draw = Some(sh.draw);
        m.adopt_shader(&sh.props);
        for (prop, value) in &sh.defaults {
            let key = format!("_{prop}");
            match *value {
                ShaderDefault::Float(f) => {
                    m.floats.insert(key, f);
                }
                ShaderDefault::Color(c) => {
                    m.colors.insert(key, c);
                }
            }
        }
        if let Some(q) = sh.queue {
            m.render_queue = q;
        } else if !EYE_MATERIALS.contains(&m.name.as_str()) {
            // Assigning a shader drops the material's own queue.
            m.render_queue = -1;
        }
    }
    if let Some(q) = queue {
        m.render_queue = q;
    }
}

/// Adds a copy of the material `name` to a renderer, as MaterialEditor's
/// `CopyMaterial` does: the copy goes at the end, named `copy`, or
/// `<name>.MECopy<n+1>` after the highest copy already there. A renderer
/// that already has a material named `copy` is left alone. Returns whether
/// the renderer has the material.
fn copy_material(materials: &mut Vec<MaterialInst>, name: &str, copy: &str) -> bool {
    let Some(original) = materials.iter().find(|m| m.name == name).cloned() else {
        return false;
    };
    let prefix = format!("{name}.MECopy");
    if !copy.is_empty() && materials.iter().any(|m| m.name == copy) {
        return true;
    }
    let mut n = 0;
    for m in materials.iter().filter(|m| m.name.starts_with(&prefix)) {
        n = m.name[prefix.len()..].parse().unwrap_or(n + 1);
    }
    let mut clone = original;
    clone.name = if copy.is_empty() {
        format!("{prefix}{}", n + 1)
    } else {
        copy.to_string()
    };
    materials.push(clone);
    true
}

/// Number of overrides applied, for reporting.
#[derive(Debug, Default, Clone, Copy, PartialEq, Eq)]
pub struct Applied {
    pub floats: usize,
    pub colors: usize,
    pub textures: usize,
    pub shaders: usize,
    pub renderers: usize,
    pub copies: usize,
}

pub fn apply(
    scene: &mut Scene,
    ext: &ExtData,
    outfit: usize,
    targets: &Targets,
    shaders: &dyn Fn(&str) -> Option<Shader>,
) -> Applied {
    let mut applied = Applied::default();
    let Some(plugin) = ext.get(KEY) else { return applied };
    let list = |key: &str| -> Vec<Value> {
        match plugin.nested(key) {
            Some(Value::Array(a)) => a,
            _ => Vec::new(),
        }
    };
    let outfit = outfit as i64;
    let all: Vec<usize> = (0..scene.renderers.len()).collect();
    let renderers_of = |o: Owner| -> &[usize] {
        match o {
            Owner::Character => &all,
            o => targets.get(&o).map(Vec::as_slice).unwrap_or(&[]),
        }
    };

    // Embedded textures, decoded on first use.
    let blobs: HashMap<i64, &[u8]> = match plugin.data.get("TextureDictionary") {
        Some(Value::Binary(b)) => match rmpv::decode::read_value_ref(&mut &b[..]) {
            Ok(rmpv::ValueRef::Map(m)) => m
                .into_iter()
                .filter_map(|(k, v)| match (k, v) {
                    (rmpv::ValueRef::Integer(i), rmpv::ValueRef::Binary(bytes)) => Some((i.as_i64()?, bytes)),
                    _ => None,
                })
                .collect(),
            _ => HashMap::new(),
        },
        _ => HashMap::new(),
    };
    let mut decoded: HashMap<i64, Option<Arc<Image>>> = HashMap::new();

    // Runs `f` on every material with the given name under an owner.
    let on_materials = |scene: &mut Scene, entry: &Value, f: &mut dyn FnMut(&mut crate::scene::MaterialInst)| -> bool {
        let (Some(o), Some(name)) = (owner(entry, outfit), text(entry, "MaterialName")) else {
            return false;
        };
        let mut hit = false;
        for &ri in renderers_of(o) {
            for m in scene.renderers[ri].materials.iter_mut().filter(|m| m.name == name) {
                f(m);
                hit = true;
            }
        }
        hit
    };

    // Copies come first, so the entries below can address them by name.
    for e in list("MaterialCopyList") {
        let (Some(o), Some(name)) = (owner(&e, outfit), text(&e, "MaterialName")) else {
            continue;
        };
        let copy = text(&e, "MaterialCopyName").unwrap_or("");
        for &ri in renderers_of(o) {
            if copy_material(&mut scene.renderers[ri].materials, name, copy) {
                applied.copies += 1;
            }
        }
    }
    for e in list("MaterialShaderList") {
        let name = text(&e, "ShaderName");
        let shader = name.and_then(shaders);
        let queue = map_get(&e, "RenderQueue").and_then(Value::as_i64).map(|q| q as i32);
        applied.shaders += on_materials(scene, &e, &mut |m| switch_shader(m, name, shader.as_ref(), queue)) as usize;
    }
    for e in list("MaterialFloatPropertyList") {
        // Values are stored as text.
        let (Some(prop), Some(value)) = (
            text(&e, "Property"),
            text(&e, "Value").and_then(|v| v.trim().parse::<f32>().ok()),
        ) else {
            continue;
        };
        let key = format!("_{prop}");
        applied.floats += on_materials(scene, &e, &mut |m| {
            m.floats.insert(key.clone(), value);
        }) as usize;
    }
    for e in list("MaterialColorPropertyList") {
        let (Some(prop), Some(v)) = (text(&e, "Property"), map_get(&e, "Value").map(floats)) else {
            continue;
        };
        if v.len() < 4 {
            continue;
        }
        let key = format!("_{prop}");
        applied.colors += on_materials(scene, &e, &mut |m| {
            m.colors.insert(key.clone(), [v[0], v[1], v[2], v[3]]);
        }) as usize;
    }
    for e in list("MaterialTexturePropertyList") {
        let Some(prop) = text(&e, "Property") else { continue };
        let key = format!("_{prop}");
        let image = map_get(&e, "TexID").and_then(Value::as_i64).and_then(|id| {
            decoded
                .entry(id)
                .or_insert_with(|| {
                    blobs
                        .get(&id)
                        .and_then(|b| decode(b, format!("material_editor_{id}")))
                        .map(Arc::new)
                })
                .clone()
        });
        let pair = |k: &str| {
            map_get(&e, k)
                .map(floats)
                .filter(|v| v.len() >= 2)
                .map(|v| [v[0], v[1]])
        };
        let (scale, offset) = (pair("Scale"), pair("Offset"));
        applied.textures += on_materials(scene, &e, &mut |m| {
            if let Some(image) = &image {
                let old = m.textures.get(&key);
                let slot = TexSlot {
                    image: image.clone(),
                    scale: old.map(|s| s.scale).unwrap_or([1.0, 1.0]),
                    offset: old.map(|s| s.offset).unwrap_or([0.0, 0.0]),
                };
                m.textures.insert(key.clone(), slot);
            }
            if let Some(slot) = m.textures.get_mut(&key) {
                slot.scale = scale.unwrap_or(slot.scale);
                slot.offset = offset.unwrap_or(slot.offset);
            }
        }) as usize;
    }
    for e in list("RendererPropertyList") {
        // MaterialAPI.RendererProperties: 0 enabled, 1 shadow casting mode,
        // 2 receive shadows. The others concern normals and culling bounds.
        let Some(prop) = map_get(&e, "Property").and_then(Value::as_i64) else {
            continue;
        };
        let (Some(o), Some(name), Some(value)) = (owner(&e, outfit), text(&e, "RendererName"), text(&e, "Value"))
        else {
            continue;
        };
        // MaterialAPI.SetRendererProperty parses the value as a whole number.
        let Ok(value) = value.trim().parse::<i32>() else {
            continue;
        };
        if !(0..=2).contains(&prop) {
            continue;
        }
        for &ri in renderers_of(o) {
            let r = &mut scene.renderers[ri];
            if r.name != name {
                continue;
            }
            match prop {
                0 => r.enabled = value == 1,
                1 => r.cast_shadows = ShadowCasting::from_unity(value),
                _ => r.receive_shadows = value == 1,
            }
            applied.renderers += 1;
        }
    }
    applied
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::{ShadowPass, Stencil};

    fn state(queue: i32) -> DrawState {
        DrawState {
            queue,
            blend: crate::scene::Blend::Alpha,
            zwrite: true,
            outline: true,
            stencil: Stencil::None,
            stencil_ref: 0,
            shadow: ShadowPass::TwoSided,
        }
    }

    fn material(name: &str, queue: i32) -> MaterialInst {
        MaterialInst {
            name: name.into(),
            shader: "Shader Forge/main_item".into(),
            draw: Some(state(2450)),
            render_queue: queue,
            ..Default::default()
        }
    }

    #[test]
    fn copies_are_added_at_the_end() {
        let mut mats = vec![material("hair", 3040), material("acc", 2450)];
        assert!(copy_material(&mut mats, "hair", "hair.MECopy1"));
        assert_eq!(mats.len(), 3);
        assert_eq!(mats[2].name, "hair.MECopy1");
        assert_eq!(mats[2].render_queue, 3040);
        // The same copy again changes nothing.
        assert!(copy_material(&mut mats, "hair", "hair.MECopy1"));
        assert_eq!(mats.len(), 3);
        // Without a name the next number is used.
        assert!(copy_material(&mut mats, "hair", ""));
        assert_eq!(mats[3].name, "hair.MECopy2");
        // A renderer without the material is not touched.
        assert!(!copy_material(&mut mats, "missing", "missing.MECopy1"));
        assert_eq!(mats.len(), 4);
    }

    #[test]
    fn a_switch_takes_the_new_shaders_queue() {
        let mut m = material("hair", 3040);
        let sh = Shader {
            draw: state(2475),
            queue: None,
            defaults: vec![],
            props: vec![],
        };
        switch_shader(&mut m, Some("xukmi/HairFrontPlus"), Some(&sh), None);
        assert_eq!(m.shader, "xukmi/HairFrontPlus");
        assert_eq!(m.draw.map(|d| d.queue), Some(2475));
        assert_eq!(m.render_queue, -1);
    }

    #[test]
    fn eye_materials_keep_their_queue() {
        let mut m = material("cf_m_hitomi_00", 2474);
        let sh = Shader {
            draw: state(3000),
            queue: None,
            defaults: vec![],
            props: vec![],
        };
        switch_shader(&mut m, Some("xukmi/EyePlus"), Some(&sh), None);
        assert_eq!(m.render_queue, 2474);
    }

    #[test]
    fn xml_and_saved_queues_win() {
        let sh = Shader {
            draw: state(2000),
            queue: Some(2600),
            defaults: vec![],
            props: vec![],
        };
        let mut m = material("a", 3040);
        switch_shader(&mut m, Some("s"), Some(&sh), None);
        assert_eq!(m.render_queue, 2600);
        switch_shader(&mut m, Some("s"), Some(&sh), Some(3000));
        assert_eq!(m.render_queue, 3000);
    }

    #[test]
    fn a_switch_sets_the_xml_defaults() {
        let sh = Shader {
            draw: state(2450),
            queue: None,
            defaults: vec![
                ("Cutoff".into(), ShaderDefault::parse("Float", "0.1").unwrap()),
                (
                    "LineColor".into(),
                    ShaderDefault::parse("Color", "0.5, 0.5, 0.5").unwrap(),
                ),
            ],
            props: vec![],
        };
        let mut m = material("cf_m_bra_01", 2450);
        m.floats.insert("_Cutoff".into(), 0.5);
        switch_shader(&mut m, Some("xukmi/MainAlphaPlus"), Some(&sh), None);
        assert_eq!(m.floats["_Cutoff"], 0.1);
        assert_eq!(m.colors["_LineColor"], [0.5, 0.5, 0.5, 1.0]);
        assert_eq!(ShaderDefault::parse("Texture", "x"), None);
        assert_eq!(ShaderDefault::parse("Color", "1,2"), None);
    }

    #[test]
    fn a_switch_drops_what_the_material_did_not_store() {
        use rk_unityfs::objects::{ShaderProp, ShaderPropKind};
        let prop = |name: &str, kind, default| ShaderProp {
            name: name.into(),
            kind,
            default,
        };
        // An accessory on a shader with no colour slots: the asset stores a
        // shadow colour and a main texture only.
        let mut m = material("Hair1", -1);
        m.colors.insert("_ShadowColor".into(), [0.8, 0.9, 1.0, 1.0]);
        m.stored = Some(["_ShadowColor", "_MainTex"].into_iter().map(String::from).collect());
        // ChaControl.ChangeAccessoryColor sets the card's colours anyway.
        m.set_color("_Color", [1.0, 0.588, 0.588, 1.0]);
        m.set_color("_ShadowColor", [0.5, 0.5, 0.5, 1.0]);
        assert_eq!(m.colors["_Color"], [1.0, 0.588, 0.588, 1.0]);
        // The copy is made before the switch and carries the same state.
        let mut mats = vec![m];
        copy_material(&mut mats, "Hair1", "Hair1.MECopy1");
        let sh = Shader {
            draw: state(2450),
            queue: None,
            defaults: vec![("rimV".into(), ShaderDefault::Float(0.25))],
            props: vec![
                prop("_Color", ShaderPropKind::Vector, [1.0; 4]),
                prop("_Color2", ShaderPropKind::Vector, [0.784, 0.784, 0.784, 1.0]),
                prop("_ShadowColor", ShaderPropKind::Vector, [0.0; 4]),
                prop("_rimV", ShaderPropKind::Float, [0.5, 0.0, 0.0, 0.0]),
                prop("_Cutoff", ShaderPropKind::Float, [0.5, 0.0, 0.0, 0.0]),
                prop("_HairGloss", ShaderPropKind::Texture, [0.0; 4]),
            ],
        };
        for m in &mut mats {
            switch_shader(m, Some("Shader Forge/main_hair_front"), Some(&sh), None);
            // The unsaved colour is gone and the shader's default shows.
            assert_eq!(m.colors["_Color"], [1.0; 4]);
            assert_eq!(m.colors["_Color2"], [0.784, 0.784, 0.784, 1.0]);
            // A stored value survives, and the XML default wins over the shader's.
            assert_eq!(m.colors["_ShadowColor"], [0.5, 0.5, 0.5, 1.0]);
            assert_eq!(m.floats["_rimV"], 0.25);
            assert_eq!(m.floats["_Cutoff"], 0.5);
            // The new shader's properties are stored from here on.
            assert!(m.stores("_HairGloss") && m.unsaved.is_empty());
            assert_eq!(m.tex_st["_HairGloss"], [1.0, 1.0, 0.0, 0.0]);
            m.set_color("_Color", [0.1, 0.2, 0.3, 1.0]);
            switch_shader(m, Some("Shader Forge/main_hair_front"), Some(&sh), None);
            assert_eq!(m.colors["_Color"], [0.1, 0.2, 0.3, 1.0]);
        }
    }

    #[test]
    fn a_texture_needs_a_stored_property() {
        let slot = || crate::scene::TexSlot {
            image: Arc::new(Image {
                name: "gloss".into(),
                width: 1,
                height: 1,
                rgba: vec![0; 4],
                srgb: false,
                repeat: true,
                one_level: false,
                blocks: None,
            }),
            scale: [1.0, 1.0],
            offset: [0.0, 0.0],
        };
        // A hair mesh on an item shader has no gloss slot.
        let mut m = material("mf_mat1", -1);
        m.stored = Some(["_MainTex".to_string()].into_iter().collect());
        m.set_texture("_HairGloss", slot());
        assert!(!m.textures.contains_key("_HairGloss"));
        m.set_texture("_MainTex", slot());
        assert!(m.textures.contains_key("_MainTex"));
        // A material whose shader could not be read takes everything.
        let mut m = material("unknown", -1);
        m.set_texture("_HairGloss", slot());
        m.set_color("_Color", [1.0; 4]);
        assert!(m.textures.contains_key("_HairGloss") && m.unsaved.is_empty());
    }

    #[test]
    fn an_unknown_shader_changes_nothing() {
        let mut m = material("a", 3040);
        switch_shader(&mut m, Some("missing"), None, None);
        assert_eq!(m.shader, "Shader Forge/main_item");
        assert_eq!(m.render_queue, 3040);
        // A saved queue still applies, as MaterialEditor sets it separately.
        switch_shader(&mut m, Some("missing"), None, Some(2500));
        assert_eq!(m.render_queue, 2500);
    }
}

/// The lists MaterialEditor saves, each entry with an object type, an
/// outfit and a slot.
const LISTS: [&str; 8] = [
    "RendererPropertyList",
    "MaterialNamePropertyList",
    "MaterialFloatPropertyList",
    "MaterialKeywordPropertyList",
    "MaterialColorPropertyList",
    "MaterialTexturePropertyList",
    "MaterialShaderList",
    "MaterialCopyList",
];

fn texture_dictionary(ext: &ExtData) -> Vec<(i64, Vec<u8>)> {
    let Some(Value::Binary(b)) = ext.get(KEY).and_then(|p| p.data.get("TextureDictionary")) else {
        return Vec::new();
    };
    match rmpv::decode::read_value(&mut &b[..]) {
        Ok(Value::Map(m)) => m
            .into_iter()
            .filter_map(|(k, v)| match (k.as_i64(), v) {
                (Some(id), Value::Binary(bytes)) => Some((id, bytes)),
                _ => None,
            })
            .collect(),
        _ => Vec::new(),
    }
}

/// An outfit file's entries into outfit `m.outfit`, as
/// `LoadCoordinateExtSaveData` does: the card's clothing and accessory
/// entries of that outfit go, the file's come in with their textures
/// numbered after the card's (`SetAndGetTextureID` shares equal ones). A
/// partial load moves only the entries of the garments and slots taken,
/// accessories renumbered to where they went (CoordinateLoadOption's
/// `MaterialEditor_CCCFCSupport`, which does this for five of the lists;
/// here every list goes with its part).
pub fn set_outfit(card: &mut ExtData, file: &ExtData, m: &crate::coordinate_file::Merge) {
    use crate::coordinate_file::{put_nested, set_key, version_of};
    let n = m.outfit as i64;
    let int = |e: &Value, k: &str| map_get(e, k).and_then(Value::as_i64);
    // Whether an entry of the card's outfit gives way to the file's.
    let replaced = |e: &Value| match int(e, "ObjectType") {
        Some(1) => m.takes_clothing(int(e, "Slot").unwrap_or(0) as usize),
        Some(2) => m.replaces(int(e, "Slot").unwrap_or(0) as usize),
        _ => false,
    };
    // The card's slot for a file entry, if it is taken.
    let target = |e: &Value| -> Option<i64> {
        let slot = int(e, "Slot").unwrap_or(0);
        match int(e, "ObjectType") {
            Some(1) => m.takes_clothing(slot as usize).then_some(slot),
            Some(2) => m.target(slot as usize).map(|t| t as i64),
            _ => None,
        }
    };

    let mut dictionary = texture_dictionary(card);
    let mut ids: HashMap<i64, i64> = HashMap::new();
    for (id, bytes) in texture_dictionary(file) {
        let new = match dictionary.iter().find(|(_, b)| *b == bytes) {
            Some((there, _)) => *there,
            None => {
                let next = dictionary.iter().map(|(i, _)| i + 1).max().unwrap_or(0);
                dictionary.push((next, bytes));
                next
            }
        };
        ids.insert(id, new);
    }
    let version = version_of(file, KEY, 0);
    let list_of = |ext: &ExtData, key: &str| match ext.get(KEY).and_then(|p| p.nested(key)) {
        Some(Value::Array(a)) => Some(a),
        _ => None,
    };
    for key in LISTS {
        let (ours, theirs) = (list_of(card, key), list_of(file, key));
        if ours.is_none() && theirs.is_none() {
            continue;
        }
        let mut list: Vec<Value> = ours
            .unwrap_or_default()
            .into_iter()
            .filter(|e| int(e, "CoordinateIndex").unwrap_or(0) != n || !replaced(e))
            .collect();
        for mut e in theirs.unwrap_or_default() {
            let Some(slot) = target(&e) else { continue };
            set_key(&mut e, "CoordinateIndex", n.into());
            set_key(&mut e, "Slot", slot.into());
            if let Some(id) = int(&e, "TexID") {
                if let Some(new) = ids.get(&id) {
                    set_key(&mut e, "TexID", (*new).into());
                }
            }
            list.push(e);
        }
        put_nested(card, KEY, version, key, Some(Value::Array(list)));
    }
    if !dictionary.is_empty() {
        let map = Value::Map(
            dictionary
                .into_iter()
                .map(|(id, b)| (Value::from(id), Value::Binary(b)))
                .collect(),
        );
        put_nested(card, KEY, version, "TextureDictionary", Some(map));
    }
}

#[cfg(test)]
mod outfit_tests {
    use super::*;
    use crate::coordinate_file::{encode, Merge};
    use rk_card::PluginData;

    fn entry(kind: i64, outfit: i64, slot: i64, tex: Option<i64>) -> Value {
        let mut pairs: Vec<(Value, Value)> = vec![
            ("ObjectType".into(), kind.into()),
            ("CoordinateIndex".into(), outfit.into()),
            ("Slot".into(), slot.into()),
            ("MaterialName".into(), "m".into()),
            ("Property".into(), "MainTex".into()),
        ];
        if let Some(t) = tex {
            pairs.push(("TexID".into(), t.into()));
        }
        Value::Map(pairs)
    }

    fn ext(list: Vec<Value>, textures: Vec<(i64, Vec<u8>)>) -> ExtData {
        let mut p = PluginData::default();
        p.data
            .insert("MaterialTexturePropertyList".into(), encode(&Value::Array(list)));
        let dict = Value::Map(
            textures
                .into_iter()
                .map(|(i, b)| (Value::from(i), Value::Binary(b)))
                .collect(),
        );
        p.data.insert("TextureDictionary".into(), encode(&dict));
        let mut ext = ExtData::new();
        ext.insert(KEY.into(), p);
        ext
    }

    fn entries(ext: &ExtData) -> Vec<(i64, i64, i64, Option<i64>)> {
        let Some(Value::Array(list)) = ext[KEY].nested("MaterialTexturePropertyList") else {
            return Vec::new();
        };
        let int = |e: &Value, k: &str| map_get(e, k).and_then(Value::as_i64);
        list.iter()
            .map(|e| {
                (
                    int(e, "ObjectType").unwrap(),
                    int(e, "CoordinateIndex").unwrap(),
                    int(e, "Slot").unwrap(),
                    int(e, "TexID"),
                )
            })
            .collect()
    }

    fn card() -> ExtData {
        ext(
            vec![
                entry(1, 0, 0, Some(0)),
                entry(1, 1, 0, Some(0)),
                entry(1, 1, 1, None),
                entry(2, 1, 3, None),
                entry(3, 0, 0, None),
            ],
            vec![(0, vec![1, 2])],
        )
    }

    fn file() -> ExtData {
        ext(
            vec![entry(1, 0, 0, Some(0)), entry(2, 0, 0, Some(1)), entry(2, 0, 5, None)],
            vec![(0, vec![1, 2]), (1, vec![9])],
        )
    }

    #[test]
    fn a_whole_load_swaps_the_outfits_clothing_and_accessories() {
        let mut card = card();
        let m = Merge {
            outfit: 1,
            outfits: 2,
            whole: true,
            clothes: [true; 9],
            moves: vec![],
        };
        set_outfit(&mut card, &file(), &m);
        assert_eq!(
            entries(&card),
            vec![
                (1, 0, 0, Some(0)),
                (3, 0, 0, None),
                // The same picture is shared, a new one numbered after.
                (1, 1, 0, Some(0)),
                (2, 1, 0, Some(1)),
                (2, 1, 5, None),
            ]
        );
        assert_eq!(texture_dictionary(&card), vec![(0, vec![1, 2]), (1, vec![9])]);
    }

    #[test]
    fn a_partial_load_moves_its_parts_only() {
        let mut card = card();
        let mut clothes = [false; 9];
        clothes[1] = true;
        let m = Merge {
            outfit: 1,
            outfits: 2,
            whole: false,
            clothes,
            moves: vec![(0, 3)],
        };
        set_outfit(&mut card, &file(), &m);
        // The bottom's entry goes (the file has none for it), the top
        // stays; the file's slot 0 lands on slot 3 and slot 5 is not taken.
        assert_eq!(
            entries(&card),
            vec![
                (1, 0, 0, Some(0)),
                (1, 1, 0, Some(0)),
                (3, 0, 0, None),
                (2, 1, 3, Some(1))
            ]
        );
    }
}
