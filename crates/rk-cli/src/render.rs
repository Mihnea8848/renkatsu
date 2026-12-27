// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

use anyhow::{Context, Result};
use rk_card::Card;
use rk_chara::{BuildOptions, DrawMesh};
use rk_render::shadow::ShadowSettings;
use rk_render::{bounds, save_png, Camera, Environment, Pipeline, Renderer, StudioEffects};
use rk_vfs::Game;
use std::path::{Path, PathBuf};
use std::time::Instant;

pub struct Args<'a> {
    pub card: &'a Path,
    pub out: &'a Path,
    pub outfit: usize,
    pub outfits_from: Option<&'a Path>,
    pub outfit_file: Option<&'a Path>,
    pub width: u32,
    pub height: u32,
    pub yaw: f32,
    /// Camera position as `x,y,z`.
    pub eye: Option<&'a str>,
    /// The point the camera looks at, as `x,y,z`.
    pub look_at: Option<&'a str>,
    pub no_clothes: bool,
    pub no_accessories: bool,
    pub outdoor_shoes: bool,
    pub son: bool,
    pub censor: bool,
    pub no_physics: bool,
    pub colliders: Option<&'a str>,
    pub game_skirts: bool,
    /// Move the skirts' cloth with the GPU solver.
    pub gpu_skirts: bool,
    /// The kind of cloth the GPU solver makes the skirts of; none for
    /// the guess.
    pub skirt_kind: Option<rk_chara::physics::drape::Kind>,
    /// Where the cloth is written after every frame played.
    pub skirt_dump: Option<&'a Path>,
    /// Measure a frame of the GPU solver with this many substeps.
    pub skirt_time: Option<u32>,
    /// Measure what drawing a frame costs, over this many frames.
    pub frame_time: Option<u32>,
    /// How many of the character stand side by side meanwhile.
    pub crowd: u32,
    pub at: Option<&'a str>,
    pub turn: f32,
    pub list: bool,
    /// Draw the light's real-time shadows.
    pub shadows: bool,
    /// The states of the clothes, as `rk clothes` reads them.
    pub clothes: Option<&'a str>,
    /// The liquid levels, as five digits from 0 to 2.
    pub liquid: Option<&'a str>,
    /// Sweat on the skin and water on everything, 0 to 1.
    pub sweat: f32,
    pub wetness: f32,
    /// Keep the clothes dry, which the game never does.
    pub dry_clothes: bool,
    /// An animation as `group/category/number`.
    pub pose: Option<&'a str>,
    /// Where in the animation, in passes.
    pub time: f32,
    /// Bones turned by hand on top of it, as `name=x,y,z` in degrees.
    pub bend: &'a [String],
    /// Frames of 1/60 s the animation plays on for before the picture,
    /// and how often a picture is saved on the way (0 for never).
    pub play: u32,
    pub every: u32,
    /// The animation that plays instead of `pose`, as a switch to it.
    pub then: Option<&'a str>,
    /// Draw with the look of Renkatsu Studio's viewport.
    pub studio_look: bool,
    /// Smooth cut-out edges with alpha to coverage.
    pub alpha_to_coverage: bool,
    /// The colour behind the character, as `r,g,b` from 0 to 1.
    pub background: Option<&'a str>,
    /// A map to stand the character in, by number or name.
    pub map: Option<&'a str>,
    /// The map's time of day.
    pub map_time: &'a str,
    /// A face as `rk_chara::face::Face` reads it.
    pub face: Option<&'a str>,
    /// KK_SkinEffects' levels, one digit an effect in its order.
    pub skin_effects: Option<&'a str>,
    /// Where the light comes from, as `x,y,z`; `None` from the camera.
    pub light: Option<&'a str>,
    /// The strength of the character's own light.
    pub light_intensity: Option<f32>,
    /// The time AiComi's moving materials are at, in seconds.
    pub clock: f32,
    /// The rendering pipeline by its short name; `None` is the one of the
    /// card's own game.
    pub pipeline: Option<&'a str>,
    /// Lamps as `lamp` reads them.
    pub lamps: &'a [String],
    /// A file of other lights to draw the same moment under.
    pub lights: Option<&'a Path>,
}

impl Args<'_> {
    /// Lays the liquid asked for on the character.
    pub(crate) fn wet(&self, chara: &mut rk_chara::Character) -> Result<()> {
        if self.sweat + self.wetness > 0.0 {
            chara.set_wet(self.sweat, self.wetness, 0);
        }
        let Some(spec) = self.liquid else { return Ok(()) };
        let levels = parse_liquid(spec)?;
        chara.set_siru(&levels, !self.dry_clothes);
        println!("liquid levels {levels:?}");
        if !chara.liquid_mask() {
            println!("this body carries no liquid mask, so none of it shows");
        }
        Ok(())
    }

    /// Lays the skin effects asked for on the character.
    pub(crate) fn paint(&self, chara: &mut rk_chara::Character) -> Result<()> {
        let Some(spec) = self.skin_effects else { return Ok(()) };
        let mut levels = rk_chara::skin_effects::Levels::default();
        for (level, digit) in levels.iter_mut().zip(spec.chars()) {
            *level = digit.to_digit(10).context("skin effect levels are digits")? as u8;
        }
        chara.show_skin_effects(&levels);
        Ok(())
    }

    /// The character's light and the lamps as asked for.
    pub(crate) fn lit(&self) -> Result<Environment> {
        let defaults = Environment::default();
        Ok(Environment {
            pipeline: match self.pipeline {
                Some("arp") => Pipeline::Arp,
                Some("krp") => Pipeline::Krp,
                Some(other) => anyhow::bail!("pipeline `{other}`: expected krp or arp"),
                None if crate::aicomi::is_card(self.card) => Pipeline::Arp,
                None => Pipeline::Krp,
            },
            light_dir: self.light.map(point).transpose()?,
            light_intensity: self.light_intensity.unwrap_or(defaults.light_intensity),
            clock: self.clock,
            lamps: (0..)
                .zip(self.lamps)
                .map(|(slot, text)| lamp(text, slot))
                .collect::<Result<_>>()?,
            ..defaults
        })
    }

    /// `env` under each of the lights of `lights`, with the file its
    /// picture goes to.
    pub(crate) fn other_lights(&self, env: &Environment) -> Result<Vec<(Environment, PathBuf)>> {
        let Some(path) = self.lights else {
            return Ok(Vec::new());
        };
        let text = std::fs::read_to_string(path)?;
        let stem = self.out.file_stem().and_then(|s| s.to_str()).unwrap_or("out");
        let mut out = Vec::new();
        for line in text.lines().map(str::trim).filter(|l| !l.is_empty()) {
            let mut words = line.split_whitespace();
            let name = words.next().unwrap_or_default();
            let mut lit = Environment {
                light_dir: None,
                light_intensity: Environment::default().light_intensity,
                lamps: Vec::new(),
                ..env.clone()
            };
            for word in words {
                match word.split_once('=') {
                    Some(("light", v)) => lit.light_dir = Some(point(v)?),
                    Some(("intensity", v)) => lit.light_intensity = v.parse()?,
                    Some(("lamp", v)) => lit.lamps.push(lamp(v, lit.lamps.len() as u8)?),
                    _ => anyhow::bail!("`{word}` in `{line}`: expected light=, intensity= or lamp="),
                }
            }
            out.push((lit, self.out.with_file_name(format!("{stem}-{name}.png"))));
        }
        Ok(out)
    }
}

/// A point lamp written as `x,y,z,range,intensity[,r,g,b]`; with a range of
/// 0 a directional one that shines from there.
fn lamp(text: &str, slot: u8) -> Result<rk_render::Lamp> {
    let n: Vec<f32> = text
        .split(',')
        .map(|p| p.trim().parse())
        .collect::<Result<_, _>>()
        .map_err(|_| anyhow::anyhow!("lamp `{text}`: expected numbers"))?;
    let color = match n[..] {
        [_, _, _, _, _] => [1.0; 3],
        [_, _, _, _, _, r, g, b] => [r, g, b],
        _ => anyhow::bail!("lamp `{text}`: expected x,y,z,range,intensity and maybe r,g,b"),
    };
    let place = [n[0], n[1], n[2]];
    let point = n[3] > 0.0;
    Ok(rk_render::Lamp {
        at: point.then_some(place),
        dir: if point {
            [0.0, -1.0, 0.0]
        } else {
            glam::Vec3::from(place).normalize_or(glam::Vec3::Y).to_array()
        },
        color,
        intensity: n[4],
        range: n[3],
        spot_angle: None,
        falloff: rk_render::Falloff::Range,
        shadow: Some(slot),
    })
}

/// The colour behind the character when none is asked for.
pub(crate) const BACKGROUND: [f64; 4] = [0.93, 0.93, 0.95, 1.0];

/// The liquid levels written as five digits, one per part of the body in
/// the game's order.
fn parse_liquid(text: &str) -> Result<rk_chara::siru::Levels> {
    use rk_chara::siru::{Levels, MAX, PARTS};
    let digits: Vec<u8> = text
        .trim()
        .chars()
        .filter(|c| !c.is_whitespace() && *c != ',')
        .map(|c| c.to_digit(10).map(|d| d as u8))
        .collect::<Option<_>>()
        .ok_or_else(|| anyhow::anyhow!("{text}: expected {PARTS} digits"))?;
    let levels: Levels = digits
        .try_into()
        .map_err(|_| anyhow::anyhow!("{text}: expected {PARTS} digits"))?;
    if let Some(level) = levels.iter().find(|&&l| l > MAX) {
        anyhow::bail!("liquid level {level}: the most a part takes is {MAX}");
    }
    Ok(levels)
}

/// A colour written as `r,g,b`, each from 0 to 1.
/// `floor,skirt` and the like as the Colliders plugin's switches.
fn collider_switches(text: &str) -> Result<rk_chara::colliders::Settings> {
    let mut s = rk_chara::colliders::Settings::default();
    for part in text.split(',').map(str::trim).filter(|p| !p.is_empty() && *p != "none") {
        match part {
            "floor" => s.floor = true,
            "skirt" => s.skirt = true,
            "breast" => s.breast = true,
            _ => anyhow::bail!("`{part}`: the switches are floor, skirt and breast"),
        }
    }
    Ok(s)
}

pub(crate) fn colour(text: &str) -> Result<[f64; 4]> {
    let [r, g, b] = point(text)?;
    anyhow::ensure!(
        [r, g, b].iter().all(|c| (0.0..=1.0).contains(c)),
        "`{text}` is not a colour; each of r,g,b goes from 0 to 1"
    );
    Ok([r.into(), g.into(), b.into(), 1.0])
}

/// Reads an animation of CharaStudio's list, given as
/// `group/category/number`, and binds it to the character.
pub(crate) fn listed(
    game: &Game,
    spec: &str,
    chara: &rk_chara::Character,
) -> Result<(
    rk_chara::animations::Entry,
    rk_chara::motion::Motion,
    rk_chara::motion::Bound,
)> {
    use anyhow::Context;
    let numbers: Vec<i32> = spec.split('/').filter_map(|n| n.parse().ok()).collect();
    let [group, category, number] = numbers[..] else {
        anyhow::bail!("{spec}: expected group/category/number");
    };
    let library = rk_chara::animations::Library::read(game);
    let pose = library
        .find(group, category, number)
        .with_context(|| format!("CharaStudio's list has no animation {spec}"))?
        .clone();
    let motion = rk_chara::motion::load(
        game,
        &pose.bundle,
        &pose.controller,
        &pose.state,
        pose.over(),
        &chara.parameters,
    )?;
    let bound = motion.bind(&rk_chara::motion::Skeleton::of_any(&chara.scene, chara.animator));
    println!(
        "{} ({}/{}): {} clips, {:.2} s, {} bone properties, {} curves without a bone",
        pose.name,
        pose.controller,
        pose.state,
        motion.clips.len(),
        motion.duration(),
        bound.tracks(),
        bound.unbound
    );
    Ok((pose, motion, bound))
}

/// The look of Renkatsu Studio's viewport: what a new CharaStudio scene has
/// on, with its first colour filter when the game has it, around a plain
/// `background` the effects leave alone.
pub(crate) fn studio_look(game: &Game, background: [f64; 4]) -> StudioEffects {
    let mut effects = StudioEffects::studio(rk_chara::build::color_filter(game, 0));
    effects.backdrop = Some(background);
    effects
}

/// The same for an ARP picture: the finish of AiComi's character maker,
/// or of its maps in one, with their colour table when AiComi's content is
/// here.
pub(crate) fn arp_look(background: [f64; 4], in_map: bool) -> StudioEffects {
    use rk_render::beautify::Beautify;
    StudioEffects {
        beautify: Some(if in_map {
            let install = rk_chara::aicomi::shared().ok();
            Beautify::classroom(install.and_then(|i| i.color_table()))
        } else {
            Beautify::maker()
        }),
        backdrop: Some(background),
        ..Default::default()
    }
}

/// A point written as `x,y,z`.
pub(crate) fn point(text: &str) -> Result<[f32; 3]> {
    let parts: Vec<f32> = text
        .split(',')
        .map(|p| p.trim().parse::<f32>())
        .collect::<std::result::Result<_, _>>()
        .map_err(|_| anyhow::anyhow!("`{text}` is not a point; write it as x,y,z"))?;
    <[f32; 3]>::try_from(parts).map_err(|_| anyhow::anyhow!("`{text}` is not a point; write it as x,y,z"))
}

/// The character of the card asked for, of whatever game, and its name.
fn character(game: &Game, a: &Args) -> Result<(rk_chara::Character, String)> {
    let own = a
        .card
        .extension()
        .is_some_and(|e| e == rk_chara::import::renkatsu::EXTENSION);
    if own || a.outfits_from.is_some() || a.outfit_file.is_some() {
        return dressed(game, a);
    }
    if crate::aicomi::is_card(a.card) {
        let install = crate::aicomi::open()?;
        let card = install.card(&a.card.to_string_lossy())?;
        let options = rk_chara::aicomi::Options {
            outfit: Some(a.outfit),
            outdoor_shoes: a.outdoor_shoes,
            clothes: !a.no_clothes,
            accessories: !a.no_accessories,
            advanced_skirts: !a.game_skirts,
            ..Default::default()
        };
        let mut chara = rk_chara::aicomi::build(&install, &card, &options)?;
        let male = card.sex() == 0;
        if a.pose.is_none() {
            crate::aicomi::stand(&install, male, &mut chara)?;
        }
        if a.skin_effects.is_some() {
            chara.fit_skin_effects(game, male);
        }
        return Ok((chara, card.full_name()));
    }
    let card = Card::load(a.card)?;
    let options = BuildOptions {
        outfit: a.outfit,
        clothes: !a.no_clothes,
        accessories: !a.no_accessories,
        outdoor_shoes: a.outdoor_shoes,
        visible_son: a.son.then_some(true),
        censor: a.censor,
        physics: !a.no_physics,
        collider_switches: a.colliders.map(collider_switches).transpose()?,
        advanced_skirts: !a.game_skirts,
        ..Default::default()
    };
    Ok((rk_chara::build(game, &card, &options)?, card.full_name()))
}

/// A bone turned by hand, from `name=x,y,z`.
fn bend(spec: &str, chara: &rk_chara::Character) -> Result<(usize, rk_chara::pose::BoneEdit)> {
    let (name, turn) = spec.split_once('=').context("--bend takes name=x,y,z")?;
    let [x, y, z] = point(turn)?.map(f32::to_radians);
    let node = chara.scene.find(chara.animator, name);
    let edit = rk_chara::pose::BoneEdit {
        rot: glam::Quat::from_euler(glam::EulerRot::YXZ, y, x, z),
        ..Default::default()
    };
    Ok((node.with_context(|| format!("no bone {name}"))?, edit))
}

/// The same as the studio makes one: in the outfits of another card or
/// file, or from a character file.
fn dressed(game: &Game, a: &Args) -> Result<(rk_chara::Character, String)> {
    use rk_chara::import::{self, Origin};
    let mut card = import::Card::load(a.card)?;
    let file = a.outfit_file.map(|file| import::Wear {
        file: file.to_owned(),
        outfit: a.outfit,
        parts: Default::default(),
    });
    card.wear(game, a.outfits_from, file.as_slice())?;
    let options = import::Options {
        outfit: Some(a.outfit),
        outdoor_shoes: a.outdoor_shoes,
        ..Default::default()
    };
    let mut chara = card.build(game, &options)?;
    if a.pose.is_none() && Origin::of(a.card)? == Origin::Aicomi {
        crate::aicomi::stand(&crate::aicomi::open()?, card.male(), &mut chara)?;
    }
    Ok((chara, card.name()))
}

pub fn render(a: Args) -> Result<()> {
    let t = Instant::now();
    let game = Game::open_user(&[])?;
    let (mut chara, name) = character(&game, &a)?;
    if let (Some(spec), Some(rig)) = (a.face, &chara.face) {
        let face: rk_chara::face::Face = spec.parse()?;
        rig.show(&mut chara.scene, Some(&face));
    }
    a.paint(&mut chara)?;
    if a.gpu_skirts {
        chara.physics.solve_skirts_on_gpu(true);
    }
    chara.physics.set_skirt_kind(a.skirt_kind);
    let t_build = t.elapsed();
    // Where she stands, with her hair and skirts carried along.
    if a.at.is_some() || a.turn != 0.0 {
        let top = chara.top;
        let was = chara.scene.nodes[top].local.matrix();
        let at = a.at.map(point).transpose()?.unwrap_or_default();
        let local = &mut chara.scene.nodes[top].local;
        local.pos = glam::Vec3::from(at);
        local.rot = glam::Quat::from_rotation_y(a.turn.to_radians()) * local.rot;
        let now = chara.scene.nodes[top].local.matrix();
        chara.carry_physics(now * was.inverse());
    }
    // The map first, so that skirts rest on its floors and furniture.
    let mut renderer = Renderer::new()?;
    let map = match a.map {
        Some(which) => Some(crate::map::scene(&game, which, a.map_time, renderer.supports_bc())?),
        None => None,
    };
    if let Some(scene) = &map {
        chara
            .physics
            .set_obstacles(Some(std::sync::Arc::new(crate::map::obstacles(scene))));
    }
    let mut states = [rk_chara::clothes_state::ON; rk_chara::clothes_state::KINDS];
    if let Some(spec) = a.clothes {
        states = crate::pose::parse_states(spec, &chara.clothes.worn)?;
        chara.set_clothes(&states);
        println!("clothes states {states:?}");
    }
    a.wet(&mut chara)?;
    let read = |spec: &str, chara: &rk_chara::Character| listed(&game, spec, chara);
    let bends = a
        .bend
        .iter()
        .map(|spec| bend(spec, &chara))
        .collect::<Result<Vec<_>>>()?;
    // What plays on after the picture's first pose, and from where.
    let mut playing = None;
    let posed = match a.pose {
        Some(spec) => {
            let (pose, motion, bound) = read(spec, &chara)?;
            if let Some(heels) = &mut chara.heels {
                heels.animation(Some(&pose.controller), Some(&pose.state));
            }
            Some((motion, bound))
        }
        None if !crate::aicomi::is_card(a.card) => {
            anyhow::ensure!(bends.is_empty(), "--bend needs an animation, from --pose");
            None
        }
        None => {
            let install = crate::aicomi::open()?;
            let male = install.card(&a.card.to_string_lossy())?.sex() == 0;
            let motion = crate::aicomi::standing(&install, male, &chara)?;
            let bound = motion.bind(&rk_chara::motion::Skeleton::of_any(&chara.scene, chara.animator));
            Some((motion, bound))
        }
    };
    if let Some((motion, bound)) = posed {
        let phase = motion.phase(a.time, false);
        // The frame as the game shows it: the animation, then the physics.
        chara.release_strands();
        if !a.no_physics {
            let settle = rk_chara::physics::SETTLE_FRAMES;
            chara.settle_pose(settle, rk_chara::physics::FRAME_TIME, |c| {
                c.pose_frame(Some((&bound, phase)), &bends, None, &states)
            });
        } else {
            chara.pose_frame(Some((&bound, phase)), &bends, None, &states);
        }
        chara.settle_strands(&states);
        playing = Some((motion, bound, a.time));
    }
    if let Some(spec) = a.then {
        let (pose, motion, bound) = read(spec, &chara)?;
        if let Some(heels) = &mut chara.heels {
            heels.animation(Some(&pose.controller), Some(&pose.state));
        }
        playing = Some((motion, bound, 0.0));
    }
    print_skirts(&chara);
    let draws = chara.scene.pose();
    if a.list {
        for d in &draws {
            let r = d.renderer;
            println!(
                "{:?} {} ({} verts, casts {:?}, receives {})",
                r.part,
                r.name,
                d.base_positions.len(),
                r.cast_shadows,
                r.receive_shadows
            );
            for m in &r.materials {
                let mut tex: Vec<_> = m
                    .textures
                    .iter()
                    .map(|(k, v)| format!("{k}={}", v.image.name))
                    .collect();
                tex.sort();
                if m.absent {
                    println!("    (no material, not drawn)");
                    continue;
                }
                println!("    {} [{}] {}", m.name, m.shader, tex.join(" "));
            }
        }
    }
    let (min, max) = bounds(&draws);
    let mut camera = Camera::frame(min, max, a.width as f32 / a.height as f32, a.yaw);
    if let Some(p) = a.look_at {
        camera.target = point(p)?.into();
    }
    if let Some(p) = a.eye {
        camera.eye = point(p)?.into();
    }
    let background = a.background.map(colour).transpose()?.unwrap_or(BACKGROUND);
    if let Some(scene) = &map {
        renderer.set_map(Some(scene));
    }
    let lit = a.lit()?;
    let mut env = Environment {
        ramp: chara.ramp.clone(),
        effects: a.studio_look.then(|| match lit.pipeline {
            Pipeline::Arp => arp_look(background, a.map.is_some()),
            Pipeline::Krp => studio_look(&game, background),
        }),
        own_colors: rk_render::effects::OwnColors::of(
            chara.finish,
            &draws,
            lit.pipeline,
            studio_look(&game, background).color.as_ref(),
        ),
        shadows: ShadowSettings {
            enabled: a.shadows,
            ..Default::default()
        },
        alpha_to_coverage: a.alpha_to_coverage,
        ..lit
    };
    let meshes = draws.len();
    drop(draws);
    // The animation plays on, the physics moving with it frame by frame
    // as it does in the studio.
    // Without an animation the physics moves on with the body still.
    if a.play > 0 {
        let dt = rk_chara::physics::FRAME_TIME;
        let mut playing = playing;
        for frame in 1..=a.play {
            env.clock = a.clock + frame as f32 / 60.0;
            if !a.no_physics {
                chara.begin_physics();
            }
            if let Some((motion, bound, time)) = &mut playing {
                *time += dt / motion.duration().max(1e-6);
                let phase = motion.phase(*time, false);
                chara.pose_frame(Some((bound, phase)), &bends, None, &states);
            }
            if !a.no_physics {
                chara.end_physics(&states, dt);
            }
            // The cloth on the GPU moves on with each frame, drawn or
            // not.
            let cloth = match &chara.scene.drape {
                Some(live) if a.skirt_dump.is_some() => Some(renderer.drape_state(live)?),
                Some(live) => {
                    renderer.run_drape(live);
                    None
                }
                None => None,
            };
            if let Some(dir) = a.skirt_dump {
                let cloth = cloth.as_ref().map(|(places, speeds)| (&places[..], &speeds[..]));
                for (k, text) in chara.physics.skirt_dump(&chara.scene, cloth).iter().enumerate() {
                    // The first net in the folder itself, as the score
                    // reads it; the others each in a folder of its own.
                    let dir = if k == 0 {
                        dir.to_path_buf()
                    } else {
                        dir.join(format!("net{k}"))
                    };
                    std::fs::create_dir_all(&dir)?;
                    std::fs::write(dir.join(format!("{frame:04}.txt")), text)?;
                }
            }
            if a.every > 0 && frame % a.every == 0 && frame != a.play {
                let stem = a.out.file_stem().and_then(|s| s.to_str()).unwrap_or("out");
                let path = a.out.with_file_name(format!("{stem}-{frame:03}.png"));
                let pixels = renderer.render(&chara.scene.pose(), &camera, &env, a.width, a.height, background)?;
                save_png(&path, a.width, a.height, &pixels)?;
            }
        }
    }
    let draws = chara.scene.pose();
    let pixels = renderer.render(&draws, &camera, &env, a.width, a.height, background)?;
    save_png(a.out, a.width, a.height, &pixels)?;
    for (env, path) in a.other_lights(&env)? {
        let pixels = renderer.render(&draws, &camera, &env, a.width, a.height, background)?;
        save_png(&path, a.width, a.height, &pixels)?;
    }
    println!(
        "{}: {} meshes, {} nodes, built in {:.2}s, total {:.2}s -> {}",
        name,
        meshes,
        chara.scene.nodes.len(),
        t_build.as_secs_f32(),
        t.elapsed().as_secs_f32(),
        a.out.display()
    );
    time_cloth(&mut renderer, &chara, a.skirt_time)?;
    if let Some(times) = a.frame_time {
        // The others stand in their first pose, 70 cm apart, each with
        // meshes and cloth of its own.
        let mut others = Vec::new();
        for k in 1..a.crowd {
            let (mut other, _) = character(&game, &a)?;
            other.physics.solve_skirts_on_gpu(a.gpu_skirts);
            other.physics.set_skirt_kind(a.skirt_kind);
            let top = other.top;
            let was = other.scene.nodes[top].local.matrix();
            let side = if k % 2 == 1 { 0.7 } else { -0.7 };
            other.scene.nodes[top].local.pos.x += side * k.div_ceil(2) as f32;
            let now = other.scene.nodes[top].local.matrix();
            other.carry_physics(now * was.inverse());
            for _ in 0..10 {
                other.begin_physics();
                other.end_physics(&states, rk_chara::physics::FRAME_TIME);
                if let Some(live) = &other.scene.drape {
                    renderer.run_drape(live);
                }
            }
            others.push(other);
        }
        let mut draws = chara.scene.pose();
        for other in &others {
            draws.extend(other.scene.pose());
        }
        time_frames(&a, &mut renderer, &draws, &camera, &env, background, times)?;
    }
    let e = chara.material_edits;
    if e != Default::default() {
        println!(
            "  material overrides: {} floats, {} colours, {} textures, {} shaders, {} renderers",
            e.floats, e.colors, e.textures, e.shaders, e.renderers
        );
    }
    for w in &chara.warnings {
        println!("  warning: {w}");
    }
    Ok(())
}

/// The skirts that have cloth and what it is taken to be.
pub fn print_skirts(chara: &rk_chara::Character) {
    for line in chara.physics.skirts(&chara.scene) {
        println!("skirt: {line}");
    }
    for g in chara.physics.garments(&chara.scene) {
        let names: Vec<_> = g.meshes.iter().map(|(n, _)| n.as_str()).collect();
        println!("skirt kind: {} [{}]", g.line(), names.join(" "));
    }
}

/// The size of the cloth on the GPU and, with `substeps`, what a frame of
/// it costs.
pub fn time_cloth(renderer: &mut Renderer, chara: &rk_chara::Character, substeps: Option<u32>) -> Result<()> {
    let Some(live) = &chara.scene.drape else {
        return Ok(());
    };
    println!(
        "cloth on the GPU: {} points in {} nets, fastest limb {:.1} cm a frame",
        live.setup.points.len(),
        live.setup.nets.len(),
        chara.physics.fastest_limb() * 100.0
    );
    if let Some(substeps) = substeps {
        let (ms, substeps, triangles) = renderer.time_drape(live, substeps, 300)?;
        println!("  a frame of {substeps} substeps among {triangles} map triangles: {ms:.3} ms");
    }
    Ok(())
}

/// Prints what drawing a frame of `draws` costs, over `times` frames.
pub fn time_frames(
    a: &Args,
    renderer: &mut Renderer,
    draws: &[DrawMesh],
    camera: &Camera,
    env: &Environment,
    background: [f64; 4],
    times: u32,
) -> Result<()> {
    let t = renderer.time_frame(draws, camera, env, a.width, a.height, background, times)?;
    let t = t.ok_or_else(|| anyhow::anyhow!("this graphics card has no clocks to measure with"))?;
    println!(
        "drawing a frame of {} x {} with {}: {:.3} ms on the GPU (posing {:.3}, shadows {:.3}, picture {:.3}, effects {:.3}), {:.3} ms on the CPU",
        a.width, a.height, a.crowd, t.gpu, t.pose, t.shadows, t.picture, t.effects, t.cpu
    );
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::{colour, parse_liquid, point};

    #[test]
    fn liquid_levels_are_five_digits_up_to_two() {
        assert_eq!(parse_liquid("01220").unwrap(), [0, 1, 2, 2, 0]);
        assert_eq!(parse_liquid("0,1,2,2,0").unwrap(), [0, 1, 2, 2, 0]);
        assert!(parse_liquid("0122").is_err());
        assert!(parse_liquid("012203").is_err());
        assert!(parse_liquid("01223").is_err());
        assert!(parse_liquid("0122x").is_err());
    }

    #[test]
    fn colours_are_three_numbers_from_0_to_1() {
        assert_eq!(colour("0.25, 0.5,1").unwrap(), [0.25, 0.5, 1.0, 1.0]);
        assert!(colour("0.2,0.2").is_err());
        assert!(colour("0.2,0.2,1.5").is_err());
        assert!(colour("-0.1,0,0").is_err());
    }

    #[test]
    fn points_are_three_numbers() {
        assert_eq!(point("0, -0.5,1.25").unwrap(), [0.0, -0.5, 1.25]);
        assert!(point("1,2").is_err());
        assert!(point("1,2,x").is_err());
        assert!(point("1,2,3,4").is_err());
    }
}
