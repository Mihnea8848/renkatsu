// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The lights of AiComi's maps, as a map's scene file stores them.
//!
//! In AiComi a lamp lights a mesh when it reaches it and the two share a
//! rendering layer; a light's culling mask plays no part, as the game's
//! character shaders loop over every light near a pixel and test the layers
//! alone (`_FORWARD_PLUS`, `_LIGHT_LAYERS`). Characters are on the first
//! layer. The layers of a light are in the Universal pipeline's own script
//! beside it (`UniversalAdditionalLightData`).

use super::Install;
use anyhow::Result;
use rk_unityfs::class;
use std::collections::HashMap;

/// The rendering layer characters are on.
pub const CHARACTER_LAYER: u32 = 1;

const LIGHT: i32 = 108;

/// A light of a map.
#[derive(Debug, Clone, PartialEq)]
pub struct MapLight {
    pub name: String,
    /// Unity's `LightType`: 0 a spot, 1 directional, 2 a point.
    pub kind: i64,
    pub intensity: f32,
    pub range: f32,
    /// A spot's full and inner cone in degrees.
    pub spot_angle: f32,
    pub inner_angle: f32,
    /// The near plane of its shadows' views.
    pub shadow_near: f32,
    /// Its shadows' own depth and normal bias; none when it takes the
    /// pipeline's.
    pub shadow_bias: Option<[f32; 2]>,
    /// The rendering layers it lights, a bit each.
    pub layers: u32,
}

/// Every light of a map's scene bundle, switched on or not: a map holds
/// the lights of all its times of day.
pub fn map_lights(install: &Install, scene: &str) -> Result<Vec<MapLight>> {
    let assets = &install.game.assets;
    let mut out = Vec::new();
    for bundle in assets.bundles(scene) {
        for file in &bundle.files {
            // The pipeline's script on each light's object.
            let mut extra: HashMap<i64, (u32, bool)> = HashMap::new();
            for info in file.sf.objects_of(class::MONO_BEHAVIOUR) {
                let Ok(o) = file.sf.read(info) else { continue };
                if let (Some(object), Some(bits)) = (o.pptr("m_GameObject"), o.i64("m_RenderingLayers")) {
                    let own = o.i64("m_UsePipelineSettings") == Some(0);
                    extra.insert(object.path_id, (bits as u32, own));
                }
            }
            for info in file.sf.objects_of(LIGHT) {
                let o = file.sf.read(info)?;
                let Some(object) = o.pptr("m_GameObject") else { continue };
                let number = |key: &str| o.f32(key).unwrap_or(0.0);
                let shadow = |key: &str| o.path(key).and_then(|v| v.as_f32()).unwrap_or(0.0);
                let (layers, own) = extra.get(&object.path_id).copied().unwrap_or((CHARACTER_LAYER, false));
                out.push(MapLight {
                    name: assets.deref(file, object).map(|g| g.name()).unwrap_or_default(),
                    kind: o.i64("m_Type").unwrap_or(2),
                    intensity: number("m_Intensity"),
                    range: number("m_Range"),
                    spot_angle: number("m_SpotAngle"),
                    inner_angle: number("m_InnerSpotAngle"),
                    shadow_near: shadow("m_Shadows.m_NearPlane"),
                    shadow_bias: own.then(|| [shadow("m_Shadows.m_Bias"), shadow("m_Shadows.m_NormalBias")]),
                    layers,
                });
            }
        }
    }
    Ok(out)
}
