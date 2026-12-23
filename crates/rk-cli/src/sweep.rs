// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `rk sweep`: cards of either game in every outfit they hold, one picture
//! per card, for checking by eye that items load and look right.

use anyhow::{Context, Result};
use clap::Args;
use rk_chara::Character;
use rk_render::{bounds, save_png, Camera, Environment, Pipeline, Renderer};
use std::path::PathBuf;

/// How many outfits are put together at a time.
const AT_ONCE: usize = 4;

#[derive(Args)]
pub struct Sweep {
    #[arg(required = true)]
    cards: Vec<String>,
    #[arg(long)]
    out: PathBuf,
    /// Width and height of each view.
    #[arg(long, num_args = 2, default_values_t = [320, 640])]
    size: Vec<u32>,
    /// The angles to look from.
    #[arg(long, value_delimiter = ',', default_value = "0,180", allow_hyphen_values = true)]
    yaw: Vec<f32>,
    /// The rendering pipelines, one row of the picture each.
    #[arg(long, value_delimiter = ',', default_value = "arp")]
    pipelines: Vec<String>,
    /// The light and picture effects of AiComi's maker in ARP's row.
    #[arg(long)]
    maker: bool,
    /// Only the head.
    #[arg(long)]
    head: bool,
    /// The card's own outfit in these animations instead, by their states.
    #[arg(long, value_delimiter = ',')]
    states: Vec<String>,
    /// How far into the animations, 0 to 1.
    #[arg(long, default_value_t = 0.0)]
    phase: f32,
}

/// The game a card comes from, opened when the first such card is met.
#[derive(Default)]
struct Games {
    koikatsu: Option<rk_vfs::Game>,
    aicomi: Option<rk_chara::aicomi::Install>,
    library: Option<rk_chara::animations::Library>,
}

/// Puts a dressed character in the first animation of the library with the
/// state `state`.
fn play(
    games: (&rk_vfs::Game, &rk_chara::animations::Library),
    mut chara: Character,
    state: &str,
    phase: f32,
) -> Result<Character> {
    let (game, library) = games;
    let entry = library.entries.iter().find(|e| e.state == state);
    let e = entry.with_context(|| format!("no animation has the state {state}"))?;
    let motion = rk_chara::motion::load(game, &e.bundle, &e.controller, &e.state, e.over(), &chara.parameters)?;
    let bound = motion.bind(&rk_chara::motion::Skeleton::of_any(&chara.scene, chara.animator));
    let clothes = [rk_chara::clothes_state::ON; rk_chara::clothes_state::KINDS];
    let options = rk_chara::BuildOptions::default();
    chara.release_strands();
    chara.settle_pose(options.settle_frames, options.frame_time, |c| {
        c.animate(&bound, phase, &clothes)
    });
    chara.animate(&bound, phase, &clothes);
    chara.settle_strands(&clothes);
    Ok(chara)
}

/// Puts a card's outfits together, a few at a time, and hands each on.
fn each_outfit(
    outfits: usize,
    build: impl Fn(usize) -> Result<Character> + Sync,
    mut take: impl FnMut(usize, Result<Character>) -> Result<()>,
) -> Result<()> {
    let all: Vec<usize> = (0..outfits).collect();
    for some in all.chunks(AT_ONCE) {
        let built: Vec<_> = std::thread::scope(|s| {
            let threads: Vec<_> = some
                .iter()
                .map(|&n| {
                    (
                        n,
                        s.spawn({
                            let build = &build;
                            move || build(n)
                        }),
                    )
                })
                .collect();
            let join = |t: std::thread::ScopedJoinHandle<_>| t.join().unwrap_or_else(|_| anyhow::bail!("panicked"));
            threads.into_iter().map(|(n, t)| (n, join(t))).collect()
        });
        for (n, chara) in built {
            take(n, chara)?;
        }
    }
    Ok(())
}

pub fn run(a: Sweep) -> Result<()> {
    std::fs::create_dir_all(&a.out)?;
    let background = crate::render::BACKGROUND;
    let mut looks = Vec::new();
    for name in &a.pipelines {
        let pipeline = match name.as_str() {
            "krp" => Pipeline::Krp,
            "arp" => Pipeline::Arp,
            _ => anyhow::bail!("{name}: expected krp or arp"),
        };
        let maker = a.maker && pipeline == Pipeline::Arp;
        looks.push(Environment {
            pipeline,
            effects: maker.then(|| crate::render::arp_look(background, false)),
            ..Default::default()
        });
    }
    let mut games = Games::default();
    let mut renderer = Renderer::new()?;
    for name in &a.cards {
        if let Err(e) = card(&a, &looks, &mut games, &mut renderer, name) {
            println!("{name}: {e:#}");
        }
    }
    Ok(())
}

fn card(a: &Sweep, looks: &[Environment], games: &mut Games, renderer: &mut Renderer, name: &str) -> Result<()> {
    let (width, height) = (a.size[0], a.size[1]);
    let row = width as usize * 4;
    let mut sheet = Vec::new();
    let mut views = 0;
    let mut outfits = 0;
    let mut take = |count: usize,
                    outfit: usize,
                    chara: Result<Character>,
                    shaders: &dyn Fn(&Character) -> Vec<String>|
     -> Result<()> {
        if sheet.is_empty() {
            outfits = count;
            views = count * a.yaw.len();
            sheet = vec![0u8; row * views * height as usize * looks.len()];
        }
        let chara = match chara {
            Ok(c) => c,
            Err(e) => {
                println!("{name} outfit {outfit}: {e:#}");
                return Ok(());
            }
        };
        let draws = chara.scene.pose();
        let mut notes = chara.warnings.clone();
        notes.extend(shaders(&chara));
        notes.extend(torn(&chara.scene, &draws));
        notes.sort();
        notes.dedup();
        for note in notes {
            println!("{name} outfit {outfit}: {note}");
        }
        let (min, max) = bounds(&draws);
        for (at, &yaw) in a.yaw.iter().enumerate() {
            let mut camera = Camera::frame(min, max, width as f32 / height as f32, yaw);
            if a.head {
                // Its size does not depend on what the character wears.
                let middle = glam::Vec3::new(0.0, max.y - 0.17, 0.0);
                let turn = yaw.to_radians();
                camera.target = middle;
                camera.eye = middle + glam::Vec3::new(turn.sin(), 0.0, turn.cos()) * 1.1;
            }
            for (line, env) in looks.iter().enumerate() {
                let pixels = renderer.render(&draws, &camera, env, width, height, crate::render::BACKGROUND)?;
                let view = outfit * a.yaw.len() + at;
                for (y, pixels) in pixels.chunks_exact(row).enumerate() {
                    let start = ((line * height as usize + y) * views + view) * row;
                    sheet[start..start + row].copy_from_slice(pixels);
                }
            }
        }
        renderer.clear_textures();
        Ok(())
    };
    let koikatsu = !crate::aicomi::is_card(name.as_ref());
    if (koikatsu || !a.states.is_empty()) && games.koikatsu.is_none() {
        games.koikatsu = Some(rk_vfs::Game::open_user(&[])?);
    }
    if !a.states.is_empty() && games.library.is_none() {
        games.library = games.koikatsu.as_ref().map(rk_chara::animations::Library::read);
    }
    let played = games.koikatsu.as_ref().zip(games.library.as_ref());
    if crate::aicomi::is_card(name.as_ref()) {
        if games.aicomi.is_none() {
            games.aicomi = Some(crate::aicomi::open()?);
        }
        let install = games.aicomi.as_ref().context("just opened")?;
        let card = install.card(name)?;
        let count = if a.states.is_empty() {
            card.coordinates.len()
        } else {
            a.states.len()
        };
        each_outfit(
            count,
            |n| match (a.states.get(n), played) {
                (Some(state), Some(played)) => {
                    play(played, crate::aicomi::dressed(install, &card, None)?, state, a.phase)
                }
                _ => crate::aicomi::dressed(install, &card, Some(n)),
            },
            |n, chara| take(count, n, chara, &|c| crate::aicomi::unported(&c.scene)),
        )?;
    } else {
        let game = games.koikatsu.as_ref().context("just opened")?;
        let card = rk_card::Card::load(name)?;
        let count = if a.states.is_empty() {
            card.coordinates.len()
        } else {
            a.states.len()
        };
        each_outfit(
            count,
            |n| match (a.states.get(n), played) {
                (Some(state), Some(played)) => play(played, standing(game, &card, 0)?, state, a.phase),
                _ => standing(game, &card, n),
            },
            |n, chara| take(count, n, chara, &unported),
        )?;
    }
    let stem = std::path::Path::new(name).file_stem().unwrap_or_default();
    let path = a.out.join(stem).with_extension("png");
    save_png(&path, width * views as u32, height * looks.len() as u32, &sheet)?;
    println!("{name}: {outfits} outfits -> {}", path.display());
    Ok(())
}

/// A Koikatsu card's character in one of its outfits, standing with the arms
/// down as in the game's maker.
fn standing(game: &rk_vfs::Game, card: &rk_card::Card, outfit: usize) -> Result<Character> {
    // The physics settle once, in the pose.
    let settle = rk_chara::BuildOptions::default().settle_frames;
    let options = rk_chara::BuildOptions {
        outfit,
        settle_frames: 0,
        ..Default::default()
    };
    let mut chara = rk_chara::build(game, card, &options)?;
    let state = if card.sex() == 0 { "Mstand_00" } else { "Fmannequin_00" };
    let motion = rk_chara::motion::load(
        game,
        "custom/custompose.unity3d",
        "custom_pose",
        state,
        None,
        &chara.parameters,
    )?;
    let bound = motion.bind(&rk_chara::motion::Skeleton::of_any(&chara.scene, chara.animator));
    let clothes = [rk_chara::clothes_state::ON; rk_chara::clothes_state::KINDS];
    chara.settle_pose(settle, options.frame_time, |c| c.animate(&bound, 0.0, &clothes));
    Ok(chara)
}

/// The shaders of a Koikatsu character that are drawn by an approximation,
/// but for the helpers they all have: comic eyes, the shadow's mesh and the
/// man's silhouette.
fn unported(chara: &Character) -> Vec<String> {
    let materials = chara
        .scene
        .renderers
        .iter()
        .filter(|r| r.enabled)
        .flat_map(|r| &r.materials);
    const HELPERS: [&str; 3] = [
        "Custom/Silhouette",
        "Shader Forge/shadowcast",
        "Shader Forge/toon_textureanimation",
    ];
    materials
        .filter(|m| !HELPERS.contains(&m.shader.as_str()))
        .filter(|m| !m.absent && !rk_render::material::PORTED.contains(&m.shader.as_str()))
        .map(|m| format!("shader {} on {}", m.shader, m.name))
        .collect()
}

/// The meshes the pose pulls apart: those with an edge over 10 cm that is at
/// least four times as long as the mesh has it.
fn torn(scene: &rk_chara::scene::Scene, draws: &[rk_chara::DrawMesh]) -> Vec<String> {
    let length = |at: &[[f32; 3]], [a, b]: [usize; 2]| glam::Vec3::from(at[a]).distance(at[b].into());
    draws
        .iter()
        .filter_map(|d| {
            let (rest, posed) = (&d.base_positions, d.positions());
            let mesh = &d.renderer.mesh;
            let mut far = std::collections::BTreeMap::new();
            for t in mesh.indices.chunks_exact(3) {
                for pair in [[t[0], t[1]], [t[1], t[2]], [t[2], t[0]]] {
                    let [a, b] = pair.map(|i| i as usize);
                    let long = length(&posed, [a, b]);
                    if long > 0.1 && long > 4.0 * length(rest, [a, b]) {
                        *far.entry(a).or_insert(0) += 1;
                        *far.entry(b).or_insert(0) += 1;
                    }
                }
            }
            // A vertex that went astray has more long edges than its neighbours.
            let (&worst, _) = far.iter().max_by_key(|(_, edges)| **edges)?;
            let held: Vec<String> = mesh.skin.get(worst).map_or_else(Vec::new, |w| {
                w.bones
                    .iter()
                    .zip(w.weights)
                    .filter(|(_, share)| *share > 0.0)
                    .map(|(&bone, share)| {
                        let node = d.renderer.bones.get(bone as usize).copied().flatten();
                        let name = node.map_or("no bone", |n| scene.nodes[n].name.as_str());
                        format!("{name} {share:.2}")
                    })
                    .collect()
            });
            Some(format!(
                "torn: {} at {} vertices, such as {worst} from {:.3?} to {:.3?}, held by {held:?}",
                d.renderer.name,
                far.len(),
                rest[worst],
                posed[worst]
            ))
        })
        .collect()
}
