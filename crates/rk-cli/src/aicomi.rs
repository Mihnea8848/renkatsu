// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `rk aicomi`: AiComi cards, read from the user's AiComi install.

use anyhow::{Context, Result};
use clap::Subcommand;
use glam::{Quat, Vec3};
use rk_chara::aicomi::{self, Install};
use std::path::PathBuf;

#[derive(Subcommand)]
pub enum AicomiCmd {
    /// What a card holds and which items of the install it names. A card is
    /// a file or a preset character of the game by name
    /// (`ill_Default_Female` is the character maker's).
    Card {
        card: String,
        /// Print every block of the card as text.
        #[arg(long)]
        dump: bool,
    },
    /// Build a card's character and compare each material's values with the
    /// ones the game set, from a capture's `.dump.json` (`renderers`).
    Materials { card: String, dump: PathBuf },
    /// Print the rows of an item list, by category number
    /// (`ChaListDefine.CategoryNo`), each value under its key number.
    List { category: i32 },
    /// Load every head, hair, garment, nail and accessory of the item lists
    /// and print what is not read or has no shader here, with how many items
    /// it touches and the first of them.
    Items {
        /// Print every item instead of only the first few.
        #[arg(long)]
        all: bool,
        /// Only these categories, by number. May be given several times.
        #[arg(long)]
        category: Vec<i32>,
        /// Only these items, by id. May be given several times.
        #[arg(long)]
        id: Vec<i32>,
        /// A folder to draw each item into by itself, as
        /// `<category>-<id>.png`.
        #[arg(long)]
        draw: Option<PathBuf>,
        /// The time in seconds the materials that move are at.
        #[arg(long, default_value_t = 0.0)]
        clock: f32,
    },
    /// Draw a card's face close up, once for each face named, as
    /// `<number>.png` in a folder. Without a face, every eye pattern.
    Faces {
        card: String,
        /// Faces as `rk render --face` reads them.
        #[arg(allow_hyphen_values = true)]
        faces: Vec<String>,
        #[arg(short, long, default_value = "faces")]
        out: PathBuf,
        /// How far the camera stands to the side, in degrees.
        #[arg(long, default_value_t = 0.0, allow_negative_numbers = true)]
        yaw: f32,
        /// How much of the face is seen, in degrees up and down.
        #[arg(long, default_value_t = 12.0)]
        fov: f32,
        /// The time in seconds the comic eyes that move are at.
        #[arg(long, default_value_t = 0.0)]
        clock: f32,
    },
    /// Build a card's character and compare its bones with the capture
    /// plugin's dump of the game's (`<name>.shapes.json`, `card_bones`).
    Bones { card: String, dump: PathBuf },
    /// Render a card with the camera of each view of an AiComi capture
    /// (tools/aicomi-capture) and write the game's picture, ours and their
    /// difference side by side, with the match per view.
    Reference {
        card: String,
        /// The capture's .json file.
        capture: PathBuf,
        #[arg(short, long, default_value = "aicomi-reference.png")]
        out: PathBuf,
        /// Compare with the game's finished pictures (`.game.png`) instead
        /// of the ones without post-processing (`.nopost.png`).
        #[arg(long)]
        post: bool,
        /// How far the capture's eyes are turned, as degrees sideways and
        /// down: the game adds small random movements to the look, and a
        /// capture holds the last one. Its dump's `_Eye_position_add` tells.
        #[arg(long, num_args = 2, value_names = ["SIDEWAYS", "DOWN"], allow_negative_numbers = true)]
        eyes: Option<Vec<f32>>,
    },
    /// The skeleton's bones as the prefabs place them, before any slider,
    /// as JSON (name: position, euler angles, scale), for
    /// tools/gen_aicomi_shape_rules.py.
    Rest { card: String },
    /// Write a TextAsset of the install to a file, by bundle path relative
    /// to lib and asset name.
    Text { bundle: String, name: String, out: PathBuf },
}

pub fn open() -> Result<Install> {
    Install::find()
}

pub fn run(cmd: AicomiCmd) -> Result<()> {
    let install = open()?;
    match cmd {
        AicomiCmd::Materials { card, dump } => materials(&install, &card, &dump)?,
        AicomiCmd::Items {
            all,
            category,
            id,
            draw,
            clock,
        } => items(&install, all, &category, &id, draw.as_deref(), clock)?,
        AicomiCmd::Faces {
            card,
            faces,
            out,
            yaw,
            fov,
            clock,
        } => draw_faces(&install, &card, &faces, &out, yaw, fov, clock)?,
        AicomiCmd::List { category } => {
            let rows = install.lists.categories.get(&category).context("no such category")?;
            let mut ids: Vec<_> = rows.keys().copied().collect();
            ids.sort();
            for id in ids {
                let mut values: Vec<_> = rows[&id].values.iter().collect();
                values.sort();
                let line: Vec<String> = values.iter().map(|(k, v)| format!("{k}={v}")).collect();
                println!("{}", line.join(" "));
            }
        }
        AicomiCmd::Card { card, dump } => {
            let c = install.card(&card)?;
            if dump {
                println!("face: {}", c.face);
                println!("body: {}", c.body);
                for (i, o) in c.coordinates.iter().enumerate() {
                    println!("outfit {i} clothes: {}", o.clothes);
                    println!("outfit {i} accessory: {}", o.accessory);
                    println!("outfit {i} face makeup: {}", o.face_makeup);
                    println!("outfit {i} hair: {}", o.hair);
                    println!("outfit {i} body makeup: {}", o.body_makeup);
                }
                println!("parameter: {}", c.parameter);
                println!("status: {}", c.status);
                println!("graphic: {}", c.graphic);
                return Ok(());
            }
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
                    .map(|m| format!("{} [{}] {}", m.name, m.shader, m.keywords))
                    .collect();
                println!("  {} ({:?}): {}", r.name, r.part, mats.join(", "));
            }
            for w in &built.warnings {
                println!("warning: {w}");
            }
        }
        AicomiCmd::Reference {
            card,
            capture,
            out,
            post,
            eyes,
        } => reference(&install, &card, &capture, &out, post, eyes)?,
        AicomiCmd::Text { bundle, name, out } => std::fs::write(out, install.text(&bundle, &name)?)?,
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

/// Compares the materials of the built character with a capture's dump,
/// property by property, and prints what differs. Colours and vectors
/// within 0.002, floats within 0.001; a texture by its name.
fn materials(install: &Install, card: &str, dump: &std::path::Path) -> Result<()> {
    let c = install.card(card)?;
    let built = aicomi::build(install, &c, &Default::default())?;
    let d: serde_json::Value = serde_json::from_slice(&std::fs::read(dump)?)?;
    let (mut same, mut differ) = (0, 0);
    for r in d["renderers"].as_array().context("renderers")? {
        let path = r["path"].as_str().unwrap_or("");
        let name = path.rsplit('/').next().unwrap_or(path);
        let Some(ours) = built.scene.renderers.iter().find(|x| x.name == name) else {
            if r["enabled"].as_bool() == Some(true) && r["active"].as_bool() == Some(true) {
                println!("{name}: not built");
            }
            continue;
        };
        if !ours.enabled {
            continue;
        }
        for (i, gm) in r["materials"].as_array().into_iter().flatten().enumerate() {
            let Some(m) = ours.materials.get(i) else { continue };
            let shader = gm["shader"].as_str().unwrap_or("");
            if m.shader != shader {
                println!("{name}: shader {} for {shader}", m.shader);
            }
            let queue = gm["queue"].as_i64().unwrap_or(0) as i32;
            if m.render_queue != queue {
                println!("{name}: queue {} for {queue}", m.render_queue);
                differ += 1;
            }
            for (key, v) in gm["props"].as_object().into_iter().flatten() {
                let line = match v {
                    serde_json::Value::Number(n) => {
                        let want = n.as_f64().unwrap_or(0.0) as f32;
                        match m.floats.get(key) {
                            Some(have) if (have - want).abs() <= 1e-3 => None,
                            Some(have) => Some(format!("{have} for {want}")),
                            None => Some(format!("unset for {want}")),
                        }
                    }
                    serde_json::Value::Array(a) => {
                        let want: Vec<f32> = a.iter().map(|x| x.as_f64().unwrap_or(0.0) as f32).collect();
                        match m.colors.get(key) {
                            Some(have) if have.iter().zip(&want).all(|(a, b)| (a - b).abs() <= 2e-3) => None,
                            Some(have) => Some(format!("{have:?} for {want:?}")),
                            None => Some(format!("unset for {want:?}")),
                        }
                    }
                    serde_json::Value::String(t) => {
                        // "name WxH" or "name WxH st a,b,c,d"; a texture the
                        // game made has no name.
                        let want = t.split(' ').next().unwrap_or("");
                        match m.textures.get(key) {
                            Some(have) if have.image.name == want || want.is_empty() => None,
                            Some(have) => Some(format!("texture {} for {want}", have.image.name)),
                            None => Some(format!("no texture for {t}")),
                        }
                    }
                    serde_json::Value::Null => m
                        .textures
                        .get(key)
                        .map(|have| format!("texture {} for none", have.image.name)),
                    _ => None,
                };
                match line {
                    Some(l) => {
                        differ += 1;
                        println!("{name} [{}] {key}: {l}", m.name);
                    }
                    None => same += 1,
                }
            }
        }
    }
    println!("{same} values equal, {differ} differ");
    Ok(())
}

const GAP: u32 = 6;

/// A card's character built from the install, in the maker's pose 0
/// (`cus_pose_f` row 0, state f_pose_00_01 of custom_pose_f) at its first
/// frame, as the captures hold it.
fn posed(install: &Install, card: &str, outfit: Option<usize>) -> Result<rk_chara::Character> {
    let chara = dressed(install, &install.card(card)?, outfit)?;
    for w in &chara.warnings {
        println!("warning: {w}");
    }
    Ok(chara)
}

/// The same in one of the card's outfits, or the one it wears.
pub fn dressed(
    install: &Install,
    card: &rk_card::aicomi::AicomiCard,
    outfit: Option<usize>,
) -> Result<rk_chara::Character> {
    // As the game has it: these are compared with its pictures.
    let options = aicomi::Options {
        outfit,
        advanced_skirts: false,
        ..Default::default()
    };
    let mut chara = aicomi::build(install, card, &options)?;
    let sex = if card.sex() == 0 { "m" } else { "f" };
    let motion = rk_chara::motion::load(
        &install.game,
        &format!("custom/animation/{sex}/000.unity3d"),
        &format!("custom_pose_{sex}"),
        if card.sex() == 0 {
            "mannequin_pose"
        } else {
            "f_pose_00_01"
        },
        None,
        &chara.parameters,
    )?;
    let bound = motion.bind(&rk_chara::motion::Skeleton::of_any(&chara.scene, chara.animator));
    chara.release_strands();
    if let Some(heels) = chara.heels.take() {
        heels.reset(&mut chara.scene);
    }
    bound.apply(&mut chara.scene, 0.0);
    // The captures hold neck pattern 0, front, once its blend is over: the
    // neck and head follow the spine, not the animation.
    if let Some(neck) = chara.neck.as_mut() {
        neck.posed(&chara.scene);
        neck.update(&mut chara.scene, glam::Vec3::new(0.0, 1.4, 10.0), 0, 1.0);
    }
    // The captures stop the physics by switching the DynamicBones off.
    chara.physics.unposed(&mut chara.scene);
    chara.settle_strands(&[rk_chara::clothes_state::ON; rk_chara::clothes_state::KINDS]);
    Ok(chara)
}

/// The face's shadow mesh, which only casts: its caster pass leaves every
/// pixel at the dither the game keeps it at, so it needs no program.
const CASTER: &str = "AC/sub/shadowcast";

/// The shaders of a scene's materials that have no program here.
pub fn unported(scene: &rk_chara::scene::Scene) -> Vec<String> {
    scene
        .renderers
        .iter()
        .flat_map(|r| &r.materials)
        .filter(|m| !m.absent && m.shader != CASTER)
        .filter(|m| rk_render::aicomi::shader(&m.shader, &m.keywords).is_none())
        .map(|m| format!("shader {} [{}] on {}", m.shader, m.keywords, m.name))
        .collect()
}

/// Whether `rk render` should take `card` as an AiComi card: a file with
/// AiComi's mark, or `aicomi:<preset>`.
pub fn is_card(card: &std::path::Path) -> bool {
    card.to_str().is_some_and(|s| s.starts_with("aicomi:"))
        || std::fs::read(card).is_ok_and(|b| rk_card::aicomi::is_aicomi(&b))
}

/// `rk render` for an AiComi card: the character in the maker's pose,
/// framed as for a Koikatsu card. Materials are not ported yet.
pub fn render(a: &crate::render::Args) -> Result<()> {
    use rk_chara::physics::FRAME_TIME;
    use rk_render::{bounds, save_png, Camera, Renderer};
    let install = open()?;
    let mut states = [rk_chara::clothes_state::ON; rk_chara::clothes_state::KINDS];
    let mut playing = None;
    let mut chara = match a.pose {
        Some(pose) => {
            let options = aicomi::Options {
                outfit: Some(a.outfit),
                advanced_skirts: !a.game_skirts,
                skirts_on_gpu: a.gpu_skirts,
                ..Default::default()
            };
            let mut chara = aicomi::build(&install, &install.card(&a.card.to_string_lossy())?, &options)?;
            if let Some(spec) = a.clothes {
                states = crate::pose::parse_states(spec, &chara.clothes.worn)?;
                chara.set_clothes(&states);
            }
            let (_, motion, bound) = crate::render::listed(&rk_vfs::Game::open_user(&[])?, pose, &chara)?;
            chara.physics.set_skirt_kind(a.skirt_kind);
            chara.release_strands();
            let phase = motion.phase(a.time, false);
            if chara.physics.has_nets() || !chara.physics.bones.is_empty() {
                let settle = rk_chara::physics::SETTLE_FRAMES;
                chara.settle_pose(settle, FRAME_TIME, |c| c.animate(&bound, phase, &states));
            } else {
                chara.animate(&bound, phase, &states);
            }
            chara.settle_strands(&states);
            crate::render::print_skirts(&chara);
            playing = Some((motion, bound));
            chara
        }
        None => posed(&install, &a.card.to_string_lossy(), Some(a.outfit))?,
    };
    if let (Some(spec), Some(rig)) = (a.face, &chara.face) {
        rig.show(&mut chara.scene, Some(&spec.parse()?));
    }
    a.wet(&mut chara)?;
    if a.skin_effects.is_some() {
        let male = rk_card::aicomi::AicomiCard::load(a.card).is_ok_and(|c| c.sex() == 0);
        chara.fit_skin_effects(&rk_vfs::Game::open_user(&[])?, male);
        a.paint(&mut chara)?;
    }
    let draws = chara.scene.pose();
    let (min, max) = bounds(&draws);
    let mut camera = Camera::frame(min, max, a.width as f32 / a.height as f32, a.yaw);
    if let Some(p) = a.look_at {
        camera.target = crate::render::point(p)?.into();
    }
    if let Some(p) = a.eye {
        camera.eye = crate::render::point(p)?.into();
    }
    let background = a
        .background
        .map(crate::render::colour)
        .transpose()?
        .unwrap_or(crate::render::BACKGROUND);
    let mut env = a.lit()?;
    if a.studio_look {
        env.effects = Some(match env.pipeline {
            rk_render::Pipeline::Arp => crate::render::arp_look(background, false),
            rk_render::Pipeline::Krp => crate::render::studio_look(&rk_vfs::Game::open_user(&[])?, background),
        });
        env.own_colors = crate::render::own_colors(chara.finish, env.pipeline, None, draws.len());
    }
    let mut renderer = Renderer::new()?;
    drop(draws);
    for frame in 1..=a.play {
        chara.begin_physics();
        if let Some((motion, bound)) = &playing {
            let time = a.time + frame as f32 * FRAME_TIME / motion.duration().max(1e-6);
            chara.animate(bound, motion.phase(time, false), &states);
        }
        chara.end_physics(&states, FRAME_TIME);
        if let Some(live) = &chara.scene.drape {
            renderer.run_drape(live);
        }
        if a.every > 0 && frame % a.every == 0 && frame != a.play {
            let stem = a.out.file_stem().and_then(|s| s.to_str()).unwrap_or("out");
            let path = a.out.with_file_name(format!("{stem}-{frame:03}.png"));
            let pixels = renderer.render(&chara.scene.pose(), &camera, &env, a.width, a.height, background)?;
            save_png(&path, a.width, a.height, &pixels)?;
        }
    }
    let draws = chara.scene.pose();
    let pixels = renderer.render(&draws, &camera, &env, a.width, a.height, background)?;
    save_png(a.out, a.width, a.height, &pixels)?;
    for (env, path) in a.other_lights(&env)? {
        let pixels = renderer.render(&draws, &camera, &env, a.width, a.height, background)?;
        save_png(&path, a.width, a.height, &pixels)?;
    }
    println!("{}: {} meshes -> {}", a.card.display(), draws.len(), a.out.display());
    if let Some(times) = a.frame_time {
        crate::render::time_frames(a, &mut renderer, &draws, &camera, &env, background, times)?;
    }
    drop(draws);
    crate::render::time_cloth(&mut renderer, &chara, a.skirt_time)?;
    Ok(())
}

/// A list of `N` numbers.
fn floats<const N: usize>(v: &serde_json::Value) -> Option<[f32; N]> {
    let list: Vec<f32> = v.as_array()?.iter().filter_map(|n| Some(n.as_f64()? as f32)).collect();
    list.try_into().ok()
}

/// Draws a card's face with each of `faces`, or every eye pattern.
fn draw_faces(
    install: &Install,
    card: &str,
    faces: &[String],
    out: &std::path::Path,
    yaw: f32,
    fov: f32,
    clock: f32,
) -> Result<()> {
    use rk_chara::face::Face;
    std::fs::create_dir_all(out)?;
    let mut chara = posed(install, card, None)?;
    for w in &chara.warnings {
        println!("warning: {w}");
    }
    let rig = chara.face.clone().context("the head has no face controllers")?;
    let faces: Vec<Face> = if faces.is_empty() {
        let eyes = |eyes| Face {
            eyes,
            ..Default::default()
        };
        rig.choices(rk_chara::face_words::Kind::Eyes)
            .into_iter()
            .map(eyes)
            .collect()
    } else {
        faces.iter().map(|f| f.parse()).collect::<Result<_>>()?
    };
    let world = chara.scene.world().0;
    let eye = |name: &str| {
        let n = chara.scene.find(chara.top, name).context("no eye bone")?;
        Ok::<_, anyhow::Error>(world[n].w_axis.truncate())
    };
    let middle = (eye("cf_J_Eye_tx_L")? + eye("cf_J_Eye_tx_R")?) * 0.5 - Vec3::Y * 0.02;
    let away = Quat::from_rotation_y(yaw.to_radians()) * Vec3::Z;
    let mut camera = rk_render::Camera::frame(middle, middle, 1.25, 0.0);
    (camera.target, camera.eye, camera.fov_y_deg) = (middle, middle + away, fov);
    let env = rk_render::Environment {
        pipeline: rk_render::Pipeline::Arp,
        clock,
        ..Default::default()
    };
    let mut renderer = rk_render::Renderer::new()?;
    for (i, face) in faces.iter().enumerate() {
        rig.show(&mut chara.scene, Some(face));
        let draws = chara.scene.pose();
        let (w, h) = (500, 400);
        let pixels = renderer.render(&draws, &camera, &env, w, h, crate::render::BACKGROUND)?;
        rk_render::save_png(&out.join(format!("{i:02}.png")), w, h, &pixels)?;
    }
    println!("{} faces -> {}", faces.len(), out.display());
    Ok(())
}

/// Loads every item of the lists and prints what is missing for them.
fn items(
    install: &Install,
    all: bool,
    only: &[i32],
    only_ids: &[i32],
    draw: Option<&std::path::Path>,
    clock: f32,
) -> Result<()> {
    let mut renderer = match draw {
        Some(dir) => {
            std::fs::create_dir_all(dir)?;
            Some(rk_render::Renderer::new()?)
        }
        None => None,
    };
    use rk_chara::aicomi::lists::key;
    use rk_chara::scene::{Part, Scene};
    use std::collections::BTreeMap;
    let mut found: BTreeMap<String, Vec<String>> = BTreeMap::new();
    let mut drawn: BTreeMap<String, usize> = BTreeMap::new();
    let mut count = 0;
    let mut categories: Vec<i32> = (100..=130).filter(|c| *c != 120).chain([425]).collect();
    categories.retain(|c| install.lists.categories.contains_key(c) && (only.is_empty() || only.contains(c)));
    for category in categories {
        let rows = &install.lists.categories[&category];
        let mut ids: Vec<_> = rows.keys().copied().collect();
        ids.retain(|id| only_ids.is_empty() || only_ids.contains(id));
        ids.sort();
        for id in ids {
            let row = &rows[&id];
            let (Some(bundle), Some(name)) = (row.get(key::MAIN_AB), row.get(key::MAIN_DATA)) else {
                continue;
            };
            count += 1;
            let mut loader = rk_chara::loader::Loader::new(&install.game);
            let mut scene = Scene::default();
            let mut notes = std::collections::BTreeSet::new();
            if let Err(e) = loader.load_prefab(&mut scene, bundle, name, None, None, Part::Clothes(0)) {
                notes.insert(format!("not loaded: {}", e.root_cause()));
            }
            notes.extend(loader.warnings.iter().map(|w| match w.split_once(": ") {
                Some((what, why)) if what.starts_with("mesh of") => format!("mesh: {why}"),
                _ => w.clone(),
            }));
            for r in &scene.renderers {
                for m in &r.materials {
                    if m.absent || m.shader == CASTER {
                        continue;
                    }
                    let what = format!("{} [{}]", m.shader, m.keywords);
                    match rk_render::aicomi::shader(&m.shader, &m.keywords) {
                        Some(_) => *drawn.entry(what).or_insert(0) += 1,
                        None => {
                            notes.insert(format!("shader {what}"));
                        }
                    }
                }
            }
            for note in notes {
                found.entry(note).or_default().push(format!("{category}/{id} {name}"));
            }
            if let (Some(dir), Some(renderer)) = (draw, renderer.as_mut()) {
                let draws = scene.pose();
                let (min, max) = rk_render::bounds(&draws);
                if min.x > max.x {
                    continue;
                }
                let size = 600u32;
                let env = rk_render::Environment {
                    pipeline: rk_render::Pipeline::Arp,
                    clock,
                    ..Default::default()
                };
                let camera = rk_render::Camera::frame(min, max, 1.0, 20.0);
                let pixels = renderer.render(&draws, &camera, &env, size, size, crate::render::BACKGROUND)?;
                rk_render::save_png(&dir.join(format!("{category}-{id}.png")), size, size, &pixels)?;
            }
        }
    }
    println!("{count} items; materials by shader and keywords:");
    for (what, n) in drawn {
        println!("{n:4}  {what}");
    }
    println!("missing:");
    for (note, items) in found {
        let shown = if all { items.len() } else { 3 };
        let names: Vec<_> = items.iter().take(shown).map(String::as_str).collect();
        println!("{:4}  {note}: {}", items.len(), names.join(", "));
    }
    Ok(())
}

/// The screen effects a capture was drawn with, as the game's volumes
/// blended them.
fn capture_effects(install: &Install, v: &serde_json::Value) -> Result<rk_render::beautify::Beautify> {
    use rk_render::beautify::{Beautify, Tone};
    let params = v["volume_stack"]
        .as_array()
        .and_then(|l| l.iter().find(|c| c["type"] == "Beautify"))
        .map(|c| &c["params"])
        .context("the capture holds no Beautify settings")?;
    let number = |key: &str| {
        params[key]["value"]
            .as_f64()
            .map(|n| n as f32)
            .with_context(|| format!("the capture's Beautify has no {key}"))
    };
    let on = |key: &str| params[key]["value"].as_bool().unwrap_or(false);
    let depths = floats::<2>(&params["sharpenMinMaxDepth"]["value"]).context("sharpenMinMaxDepth")?;
    Ok(Beautify {
        sharpen_intensity: number("sharpenIntensity")?,
        sharpen_depth_threshold: number("sharpenDepthThreshold")?,
        sharpen_depths: depths,
        sharpen_relaxation: number("sharpenRelaxation")?,
        sharpen_clamp: number("sharpenClamp")?,
        antialias_strength: number("antialiasStrength")?,
        antialias_depth_threshold: number("antialiasDepthThreshold")?,
        antialias_spread: number("antialiasSpread")?,
        antialias_depth_attenuation: number("antialiasDepthAttenuation")?,
        tone: match params["tonemap"]["value"].as_str() {
            Some("ACESFitted") => Tone::Aces,
            Some("AGX") => Tone::Agx(number("tonemapAGXGamma")?),
            other => anyhow::bail!("no such tone curve yet: {other:?}"),
        },
        exposure: number("tonemapExposurePre")?,
        tone_brightness: number("tonemapBrightnessPost")?,
        max_input: number("tonemapMaxInputBrightness")?,
        saturate: number("saturate")?,
        brightness: number("brightness")?,
        contrast: number("contrast")?,
        daltonize: number("daltonize")?,
        sepia: number("sepia")?,
        lut: if on("lut") { install.color_table() } else { None },
        lut_intensity: number("lutIntensity")?,
        bloom_intensity: number("bloomIntensity")?,
        bloom_threshold: number("bloomThreshold")?,
        bloom_conservative: on("bloomConservativeThreshold"),
        bloom_spread: number("bloomSpread")?,
        bloom_max: number("bloomMaxBrightness")?,
        bloom_depth_atten: number("bloomDepthAtten")?,
        bloom_near_atten: number("bloomNearAtten")?,
        bloom_resolution: number("bloomResolution")?,
        vignette_outer: number("vignettingOuterRing")?,
        vignette_inner: number("vignettingInnerRing")?,
        vignette_fade: number("vignettingFade")?,
        vignette_color: floats::<4>(&params["vignettingColor"]["value"]).unwrap_or([0.0, 0.0, 0.0, 1.0]),
    })
}

/// Where a capture has the character, and what lights it there.
struct Place {
    position: Vec3,
    rotation: Quat,
    /// The colour of the first directional light, the character's own.
    light_color: [f32; 3],
    /// The character stands in a map, not before a plain backdrop.
    in_map: bool,
}

impl Place {
    fn read(v: &serde_json::Value) -> Place {
        let chara = &v["characters"][0];
        let light = v["lights"]
            .as_array()
            .and_then(|l| l.iter().find(|l| l["type"] == "Directional"))
            .and_then(|l| floats::<4>(&l["color"]))
            .unwrap_or([1.0; 4]);
        Place {
            position: floats(&chara["position"]).map_or(Vec3::ZERO, Vec3::from),
            rotation: floats(&chara["rotation"]).map_or(Quat::IDENTITY, Quat::from_array),
            light_color: [light[0], light[1], light[2]],
            in_map: v["conditions"]["backdrop"] == "map",
        }
    }

    /// The map's lamps that light the character: those on its rendering
    /// layer and near enough. The capture says where each stands and how it
    /// shines, the map's file its layers and inner cone.
    fn lamps(&self, install: &Install, v: &serde_json::Value) -> Result<Vec<rk_render::Lamp>> {
        use aicomi::lights::{map_lights, CHARACTER_LAYER};
        let Some(scene) = v["map"]["scene"]["bundle"].as_str() else {
            return Ok(Vec::new());
        };
        let known = map_lights(install, scene)?;
        let back = self.rotation.inverse();
        let mut lamps = Vec::new();
        for l in v["lights"].as_array().map(Vec::as_slice).unwrap_or_default() {
            let number = |key: &str| l[key].as_f64().unwrap_or(0.0) as f32;
            let (Some(at), Some(way), Some(color)) = (
                floats::<3>(&l["position"]),
                floats::<3>(&l["direction"]),
                floats::<4>(&l["color"]),
            ) else {
                continue;
            };
            let kind = match l["type"].as_str() {
                Some("Spot") => 0,
                Some("Directional") => 1,
                _ => 2,
            };
            let near = |a: f32, b: f32| (a - b).abs() < 0.01;
            // The character's own light is not one of the map's.
            let Some(light) = known.iter().find(|k| {
                l["name"] == k.name.as_str()
                    && k.kind == kind
                    && near(k.range, number("range"))
                    && near(k.intensity, number("intensity"))
            }) else {
                continue;
            };
            let at = back * (Vec3::from(at) - self.position);
            let way = back * Vec3::from(way);
            // The character stands upright, some 1.6 m tall.
            let nearest = Vec3::new(0.0, at.y.clamp(0.0, 1.6), 0.0);
            if light.layers & CHARACTER_LAYER == 0 || (kind != 1 && at.distance(nearest) > light.range) {
                continue;
            }
            println!(
                "lamp {}: {} at {:.2} m",
                light.name,
                number("intensity"),
                at.distance(nearest)
            );
            lamps.push(rk_render::Lamp {
                at: (kind != 1).then_some(at.to_array()),
                dir: if kind == 1 { -way } else { way }.to_array(),
                color: [color[0], color[1], color[2]],
                intensity: number("intensity"),
                range: light.range,
                spot_angle: (kind == 0).then_some(light.spot_angle),
                falloff: rk_render::Falloff::Square {
                    inner: light.inner_angle,
                    near: light.shadow_near,
                    bias: light.shadow_bias,
                },
                // The pipeline's extra lights cast shadows unless they are
                // directional.
                shadow: (kind != 1 && l["shadows"] != "None").then_some(lamps.len() as u8),
            });
        }
        Ok(lamps)
    }

    /// Moves a capture's cameras and lights so that the character stands at
    /// the origin, as ours does.
    fn bring_home(&self, cap: &mut crate::reference::Capture) {
        let back = self.rotation.inverse();
        for (_, camera) in &mut cap.views {
            camera.eye = back * (camera.eye - self.position);
            camera.target = back * (camera.target - self.position);
        }
        for dir in cap.view_lights.iter_mut().chain([&mut cap.light_dir]).flatten() {
            *dir = (back * Vec3::from(*dir)).to_array();
        }
    }
}

fn reference(
    install: &Install,
    card: &str,
    capture: &std::path::Path,
    out: &std::path::Path,
    post: bool,
    eyes: Option<Vec<f32>>,
) -> Result<()> {
    use rk_render::{load_png, save_png, Environment, Renderer};
    let mut chara = posed(install, card, None)?;
    if let (Some(turn), Some(gaze), Some(face)) = (eyes, &chara.gaze, &chara.face) {
        let rates = gaze.turned(0, turn[0], turn[1]);
        face.show_gazing(&mut chara.scene, None, 0.0, 1.0, Some(rates));
    }
    let text = std::fs::read_to_string(capture)?;
    let mut cap = crate::reference::Capture::parse(&text)?;
    let json: serde_json::Value = serde_json::from_str(&text)?;
    if let Some([sweat, wet]) = floats(&json["conditions"]["wet"]) {
        chara.set_wet(sweat, wet, 0);
    }
    let place = Place::read(&json);
    let lamps = place.lamps(install, &json)?;
    // The other lamps of the room have tiles in the same shadow map.
    let tiles = |spot: bool| if spot { 1 } else { 6 };
    let all: u32 = (json["lights"].as_array().into_iter().flatten())
        .filter(|l| l["shadows"] != "None" && l["type"] != "Directional")
        .map(|l| tiles(l["type"] == "Spot"))
        .sum();
    let hers: u32 = (lamps.iter().filter(|l| l.shadow.is_some()))
        .map(|l| tiles(l.spot_angle.is_some()))
        .sum();
    place.bring_home(&mut cap);
    let (w, h) = (cap.width, cap.height);
    let draws = chara.scene.pose();
    let mut renderer = Renderer::new()?;
    // The maker's light, shadows and ambient as the capture recorded them.
    let defaults = Environment::default();
    let effects = if post {
        Some(rk_render::StudioEffects {
            beautify: Some(capture_effects(install, &json)?),
            ..Default::default()
        })
    } else {
        None
    };
    let env = Environment {
        effects,
        clock: json["conditions"]["time"].as_f64().unwrap_or(0.0) as f32,
        light_dir: cap.light_dir,
        light_intensity: cap.light_intensity,
        light_color: place.light_color,
        lamps,
        ambient_light: cap.ambient_light.unwrap_or(defaults.ambient_light),
        ambient_probe: cap
            .ambient_probe
            .map_or(defaults.ambient_probe, |p| rk_render::modshader::sh_constants(&p)),
        shadows: rk_render::shadow::ShadowSettings {
            enabled: cap.light_shadows.unwrap_or(true),
            strength: cap.shadow_strength.unwrap_or(defaults.shadows.strength),
            soft: cap.light_soft.unwrap_or(defaults.shadows.soft),
            aicomi: rk_render::aicomi_shadow::Settings {
                other_lamp_tiles: all.saturating_sub(hers),
                ..defaults.shadows.aicomi
            },
            ..defaults.shadows
        },
        ..defaults
    };
    let back = cap.background.map(f64::from);
    let back8 = [0, 1, 2].map(|c| (cap.background[c] * 255.0 + 0.5) as u8);
    let kind = if post { "game" } else { "nopost" };
    let mut total = (0.0, 0usize);
    for (view, (name, camera)) in cap.views.iter().enumerate() {
        let env = match cap.view_lights.get(view).copied().flatten() {
            Some(dir) => Environment {
                light_dir: Some(dir),
                ..env.clone()
            },
            None => env.clone(),
        };
        let picture = capture.with_extension(format!("{name}.{kind}.png"));
        let (gw, gh, game) = load_png(&std::fs::read(&picture).with_context(|| picture.display().to_string())?)?;
        if (gw, gh) != (w, h) {
            anyhow::bail!("{} is {gw}x{gh}, the capture says {w}x{h}", picture.display());
        }
        let ours = renderer.render(&draws, camera, &env, w, h, back)?;
        let mut diff = crate::reference::difference(&game, &ours, back8);
        if place.in_map {
            // Only the pixels the character fills: they look the same on
            // black and on white.
            let bare = Environment {
                effects: None,
                ..env.clone()
            };
            let mut on = |shade: f64| renderer.render(&draws, camera, &bare, w, h, [shade, shade, shade, 1.0]);
            let (black, white) = (on(0.0)?, on(1.0)?);
            let filled = |i: usize| (0..3).all(|c| black[i * 4 + c].abs_diff(white[i * 4 + c]) <= 1);
            diff.mean = crate::reference::mean_over(&game, &ours, filled);
            for (i, d) in diff.map.iter_mut().enumerate() {
                if !filled(i) {
                    *d = 0;
                }
            }
        }
        let sheet_w = 3 * w + 4 * GAP;
        let sheet_h = h + 2 * GAP;
        let mut sheet = [40u8, 40, 46, 255].repeat((sheet_w * sheet_h) as usize);
        for y in 0..h {
            for x in 0..w {
                let i = (y * w + x) as usize;
                let d = (diff.map[i] as u32 * 4).min(255) as u8;
                let panels = [
                    [game[i * 4], game[i * 4 + 1], game[i * 4 + 2], 255],
                    [ours[i * 4], ours[i * 4 + 1], ours[i * 4 + 2], 255],
                    [255, 255 - d, 255 - d, 255],
                ];
                for (n, px) in panels.iter().enumerate() {
                    let o = (((GAP + y) * sheet_w + GAP + n as u32 * (w + GAP) + x) * 4) as usize;
                    sheet[o..o + 4].copy_from_slice(px);
                }
            }
        }
        // A map behind the character hides where its edge is.
        let outline = if place.in_map {
            String::new()
        } else {
            format!(", outline mismatch {:.1}%", 100.0 * diff.outline_mismatch)
        };
        let stem = out.file_stem().unwrap_or_default().to_string_lossy();
        let file = out.with_file_name(format!("{stem}-{name}.png"));
        save_png(&file, sheet_w, sheet_h, &sheet)?;
        println!(
            "{name}: match {:.1}% (mean {:.1} of 255){outline} -> {}",
            crate::ui::match_percent(diff.mean),
            diff.mean,
            file.display()
        );
        total.0 += diff.mean;
        total.1 += 1;
    }
    let mean = total.0 / total.1.max(1) as f32;
    println!(
        "all views: match {:.1}% (mean {mean:.1} of 255)",
        crate::ui::match_percent(mean)
    );
    Ok(())
}
