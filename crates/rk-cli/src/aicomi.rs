// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `rk aicomi`: AiComi cards, read from the user's AiComi install.

use anyhow::{Context, Result};
use clap::Subcommand;
use rk_chara::aicomi::{self, Install};
use std::path::PathBuf;

#[derive(Subcommand)]
pub enum AicomiCmd {
    /// What a card holds and which items of the install it names. A card is
    /// a file or a preset character of the game by name
    /// (`ill_Default_Female` is the character maker's).
    Card { card: String },
    /// Build a card's character and compare its bones with the capture
    /// plugin's dump of the game's (`<name>.shapes.json`, `card_bones`).
    Bones { card: String, dump: PathBuf },
    /// The skeleton's bones as the prefabs place them, before any slider,
    /// as JSON (name: position, euler angles, scale), for
    /// tools/gen_aicomi_shape_rules.py.
    Rest { card: String },
}

pub fn open() -> Result<Install> {
    let dir = aicomi::default_dir();
    Install::open(&dir).with_context(|| format!("opening AiComi at {}", dir.display()))
}

pub fn run(cmd: AicomiCmd) -> Result<()> {
    let install = open()?;
    match cmd {
        AicomiCmd::Card { card } => {
            let c = install.card(&card)?;
            println!(
                "blocks: {}",
                c.blocks.iter().map(|b| b.name.as_str()).collect::<Vec<_>>().join(", ")
            );
            println!(
                "head {:?}, {} body sliders, {} face sliders, outfit {} of {}",
                c.face_int("headId"),
                c.body_shape().len(),
                c.face_shape().len(),
                c.worn_outfit(),
                c.coordinates.len()
            );
            println!(
                "graphic: ramp {:?}, shadow depth {:?}, line width {:?}",
                c.ramp_id(),
                c.shadow_depth(),
                c.line_width()
            );
            let built = aicomi::build(&install, &c, &Default::default())?;
            for r in &built.scene.renderers {
                let mats: Vec<String> = r
                    .materials
                    .iter()
                    .map(|m| format!("{} [{}]", m.name, m.shader))
                    .collect();
                println!("  {} ({:?}): {}", r.name, r.part, mats.join(", "));
            }
            for w in &built.warnings {
                println!("warning: {w}");
            }
        }
        AicomiCmd::Rest { card } => {
            let c = install.card(&card)?;
            let opts = aicomi::Options {
                sliders: false,
                clothes: false,
                ..Default::default()
            };
            let built = aicomi::build(&install, &c, &opts)?;
            let mut out = serde_json::Map::new();
            let mut names: Vec<_> = built.bones.iter().collect();
            names.sort();
            for (name, &n) in names {
                let l = &built.scene.nodes[n].local;
                let (ry, rx, rz) = l.rot.to_euler(glam::EulerRot::YXZ);
                let e = [rx.to_degrees(), ry.to_degrees(), rz.to_degrees()];
                let v: Vec<f32> = l
                    .pos
                    .to_array()
                    .into_iter()
                    .chain(e)
                    .chain(l.scale.to_array())
                    .collect();
                out.insert(name.clone(), serde_json::json!(v));
            }
            println!("{}", serde_json::Value::Object(out));
        }
        AicomiCmd::Bones { card, dump } => {
            let c = install.card(&card)?;
            let built = aicomi::build(&install, &c, &Default::default())?;
            let d: serde_json::Value = serde_json::from_slice(&std::fs::read(dump)?)?;
            let names = &built.bones;
            let (body_rules, head_rules) = (aicomi::shape::body_rules(), aicomi::shape::head_rules());
            let written: std::collections::HashSet<&str> =
                body_rules.bone_names().chain(head_rules.bone_names()).collect();
            let (mut checked, mut off, mut missing) = (0, 0, 0);
            let mut worst: Vec<(f32, String)> = Vec::new();
            for b in d["card_bones"].as_array().context("card_bones")? {
                let name = b["n"].as_str().unwrap_or("");
                if !written.contains(name) {
                    continue;
                }
                let Some(&n) = names.get(name) else {
                    missing += 1;
                    continue;
                };
                let v = |k: &str| -> Vec<f32> {
                    b[k].as_array()
                        .map(|a| a.iter().map(|x| x.as_f64().unwrap_or(0.0) as f32).collect())
                        .unwrap_or_default()
                };
                let (lp, lq, ls) = (v("lp"), v("lq"), v("ls"));
                let local = &built.scene.nodes[n].local;
                let q = glam::Quat::from_xyzw(lq[0], lq[1], lq[2], lq[3]);
                let dp = (local.pos - glam::Vec3::new(lp[0], lp[1], lp[2])).length();
                let dq = local.rot.angle_between(q).to_degrees();
                let ds = (local.scale - glam::Vec3::new(ls[0], ls[1], ls[2])).abs().max_element();
                checked += 1;
                let bad = dp.max(ds) * 1000.0 + dq * 10.0;
                if dp > 1e-4 || dq > 0.05 || ds > 1e-3 {
                    off += 1;
                    worst.push((
                        bad,
                        format!("{name}: position {dp:.5}, rotation {dq:.3} deg, scale {ds:.4}"),
                    ));
                }
            }
            worst.sort_by(|a, b| b.0.total_cmp(&a.0));
            println!("{checked} bones compared, {off} differ, {missing} not built");
            for (_, line) in worst.iter().take(25) {
                println!("  {line}");
            }
        }
    }
    Ok(())
}
