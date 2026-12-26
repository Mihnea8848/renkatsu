// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The spots others hold on a body (`k_f_`), carried from one game's body to
//! the other's.
//!
//! A clip moves the spots of the body it is for, and the hands of whoever is
//! with it are brought there ([`crate::ties`]). Both games name them the
//! same and hang them on the same joints. A spot is where the wrist of the
//! hand goes, so what carries over is how far it is from the skin.

use super::reach::Reach;
use super::rig::{degrees, keyed, Game, KNEE};
use crate::scene::{Scene, Trs};
use glam::{Mat4, Quat, Vec3};

/// Spots that hang on the same bone. Paired ones are the left side's, with a
/// `*` where the side is named.
struct Hung {
    /// The spots' names without their numbers, and how many there are.
    name: &'static str,
    count: usize,
    /// Koikatsu's, then AiComi's: the joint they go with, the bones between,
    /// where the last of them is from the joint, and how wide it is on the
    /// standard body.
    on: [(&'static str, &'static str, [f32; 3], [f32; 3]); 2],
    /// The skin around it was measured.
    skin: bool,
}

const ONE: [f32; 3] = [1.0; 3];
const WIDE: [f32; 3] = [1.05, 1.0, 1.05];
const THICK: [f32; 3] = [1.0, 1.05, 1.05];
const KOKAN: [[f32; 3]; 2] = [[0.0, -0.064, 0.02], [0.0, -0.0933, 0.041]];
const SHAFT: [[f32; 3]; 2] = [[0.0, -0.0596, 0.053], [0.0, -0.0883, 0.074]];

const fn hung(
    name: &'static str,
    count: usize,
    koikatsu: (&'static str, &'static str, [f32; 3], [f32; 3]),
    aicomi: (&'static str, &'static str, [f32; 3], [f32; 3]),
) -> Hung {
    Hung {
        name,
        count,
        on: [koikatsu, aicomi],
        skin: true,
    }
}
/// On a bone whose own flesh it goes with.
const fn soft(h: Hung) -> Hung {
    Hung { skin: false, ..h }
}

#[rustfmt::skip]
const SPOTS: [Hung; 21] = [
    hung("k_f_head_", 3, ("cf_j_head", "cf_s_head", [0.0; 3], [0.98; 3]), ("cf_j_head", "cf_s_head", [0.0; 3], ONE)),
    hung("k_f_spine03_", 3, ("cf_j_spine03", "cf_s_spine03", [0.0; 3], WIDE), ("cf_j_spine03", "cf_s_spine03", [0.0; 3], ONE)),
    hung("k_f_spine02_", 2, ("cf_j_spine02", "cf_s_spine02", [0.0; 3], WIDE), ("cf_j_spine02", "cf_s_spine02", [0.0; 3], ONE)),
    hung("k_f_spine01_", 2, ("cf_j_spine01", "cf_s_spine01", [0.0; 3], WIDE), ("cf_j_spine01", "cf_s_spine01", [0.0; 3], ONE)),
    hung("k_f_kosi01_", 2, ("cf_j_waist01", "cf_s_waist01", [0.0; 3], WIDE), ("cf_j_waist01", "cf_s_waist01", [0.0; 3], ONE)),
    hung("k_f_kosi02_", 2, ("cf_j_waist02", "cf_s_waist02", [0.0; 3], WIDE), ("cf_j_waist02", "cf_s_waist02", [0.0; 3], ONE)),
    hung("k_f_shoulder*_", 1, ("cf_j_shoulder_*", "cf_d_shoulder02_*/cf_s_shoulder02_*", [-0.094, 0.0, 0.0], THICK), ("cf_j_shoulder_*", "cf_s_shoulder01_*", [0.0; 3], ONE)),
    hung("k_f_armup*_", 1, ("cf_j_arm00_*", "cf_d_arm02_*/cf_s_arm02_*", [-0.1192, 0.0, -0.0002], THICK), ("cf_j_arm00_*", "cf_d_arm00_*/cf_d_arm02_*/cf_s_arm02_*", [-0.1, 0.0, 0.002], ONE)),
    hung("k_f_armlow*_", 1, ("cf_j_forearm01_*", "cf_s_forearm01_*", [0.0, 0.0, -0.0004], THICK), ("cf_j_forearm01_*", "cf_d_forearm00_*/cf_d_forearm01_*/cf_s_forearm01_*", [0.0; 3], ONE)),
    soft(hung("k_f_hand*_", 2, ("cf_j_hand_*", "cf_s_hand_*", [0.0; 3], [1.05; 3]), ("cf_j_hand_*", "cf_s_hand_sub_*/cf_s_hand_*", [0.0; 3], [1.1; 3]))),
    hung("k_f_legup*_", 3, ("cf_j_thigh00_*", "cf_d_thigh01_*/cf_s_thigh01_*", [0.0; 3], WIDE), ("cf_j_thigh00_*", "cf_d_thigh00_*/cf_d_thigh01_*/cf_s_thigh01_*", [0.0, -0.03, 0.0], ONE)),
    hung("k_f_legknee*_", 2, ("cf_j_leg01_*", "cf_d_kneeF_*", [0.0; 3], ONE), ("cf_j_thigh00_*", "cf_s_knee_*/cf_d_kneeF_*", [0.0, -0.4176, 0.0], ONE)),
    hung("k_f_leglow*_", 1, ("cf_j_leg01_*", "cf_s_leg01_*", [0.0; 3], WIDE), ("cf_j_leg01_*", "cf_d_leg00_*/cf_d_leg01_*/cf_s_leg01_*", [0.0, -0.0163, -0.0253], ONE)),
    hung("k_f_ancle*_", 1, ("cf_j_leg01_*", "cf_d_leg03_*/cf_s_leg03_*", [0.0, -0.435, 0.0], ONE), ("cf_j_leg01_*", "cf_d_leg00_*/cf_d_leg03_*/cf_s_leg03_*", [0.0, -0.3503, -0.01], ONE)),
    soft(hung("k_f_kokan_", 2, ("cf_j_waist02", "cf_d_kokan/cf_j_kokan", KOKAN[0], ONE), ("cf_j_waist02", "cf_s_kokan/cf_j_kokan", KOKAN[1], ONE))),
    soft(hung("k_f_siri*_", 1, ("cf_j_waist02", "cf_d_siri_*/cf_d_siri01_*/cf_j_siri_*/cf_s_siri_*", [-0.07, 0.0, -0.05], ONE), ("cf_j_waist02", "cf_d_siri_*/cf_n_siri01_*/cf_j_siri_*/cf_s_siri_*", [-0.053, -0.0299, -0.0599], ONE))),
    soft(hung("k_f_mune00*_", 1, ("cf_j_spine03", "cf_d_bust00/cf_s_bust00_*", [0.0, -0.0081, 0.0], ONE), ("cf_j_spine03", "cf_d_bust00/cf_s_bust00_*", [0.0, 0.01, 0.0], ONE))),
    soft(hung("k_f_mune01*_", 1, ("cf_j_spine03", "cf_d_bust00/cf_s_bust00_*/cf_d_bust01_*/cf_j_bust01_*/cf_s_bust01_*", [-0.0576, -0.0054, 0.0455], ONE), ("cf_j_spine03", "cf_d_bust00/cf_s_bust00_*/cf_t_bust01_*/cf_j_bust01_*/cf_s_bust01_*", [-0.0485, 0.0021, 0.0356], ONE))),
    soft(hung("k_f_mune03*_", 1, ("cf_j_spine03", "cf_d_bust00/cf_s_bust00_*/cf_d_bust01_*/cf_j_bust01_*/cf_d_bust02_*/cf_j_bust02_*/cf_d_bust03_*/cf_j_bust03_*/cf_s_bust03_*", [-0.0576, -0.0054, 0.1005], ONE), ("cf_j_spine03", "cf_d_bust00/cf_s_bust00_*/cf_t_bust01_*/cf_j_bust01_*/cf_t_bust02_*/cf_j_bust02_*/cf_t_bust03_*/cf_j_bust03_*/cf_s_bust03_*", [-0.0485, 0.0021, 0.1101], ONE))),
    soft(hung("k_f_dansao00_", 4, ("cf_j_waist02", "cf_d_kokan/cm_J_dan_top/cm_J_dan100_00/cm_J_dan101_00", SHAFT[0], ONE), ("cf_j_waist02", "cf_s_kokan/cf_j_dan_top/cf_j_dan100_00/cf_j_dan101_00", SHAFT[1], ONE))),
    soft(hung("k_f_dansaki00_", 2, ("cf_j_waist02", "cf_d_kokan/cm_J_dan_top/cm_J_dan100_00/cm_J_dan101_00/cm_J_dan109_00", SHAFT[0], ONE), ("cf_j_waist02", "cf_s_kokan/cf_j_dan_top/cf_j_dan100_00/cf_j_dan101_00/cf_j_dan109_00", SHAFT[1], ONE))),
];

impl Hung {
    /// The sides it is on, as they are named.
    fn sides(&self) -> &'static [&'static str] {
        if self.name.contains('*') {
            &["L", "R"]
        } else {
            &[""]
        }
    }
}

/// Adds a game's spots to its stand-in, for its clips to move.
pub fn add(game: Game, scene: &mut Scene, top: usize) {
    for h in &SPOTS {
        for side in h.sides() {
            let (joint, between, ..) = h.on[game as usize];
            let Some(mut parent) = scene.find(top, &joint.replace('*', side)) else {
                continue;
            };
            for name in between.replace('*', side).split('/') {
                let known = scene.nodes[parent].children.iter().copied();
                let known = known.into_iter().find(|&c| scene.nodes[c].name == name);
                parent = known.unwrap_or_else(|| scene.add_node(name, Some(parent), Trs::default()));
            }
            for n in 0..h.count {
                scene.add_node(
                    &format!("{}{n:02}", h.name.replace('*', side)),
                    Some(parent),
                    Trs::default(),
                );
            }
        }
    }
}

/// The bone a spot goes with, in one game's body.
#[derive(Debug, Clone, Copy)]
struct Seat {
    spot: usize,
    joint: usize,
    /// The shin, for what is on the knee.
    shin: Option<usize>,
    at: Vec3,
    wide: Vec3,
}

impl Seat {
    fn find(h: &Hung, game: Game, side: &str, n: usize, scene: &Scene, top: usize) -> Option<Seat> {
        let (joint, _, at, wide) = h.on[game as usize];
        let out = if side == "R" { -1.0 } else { 1.0 };
        Some(Seat {
            spot: scene.find(top, &format!("{}{n:02}", h.name.replace('*', side)))?,
            joint: scene.find(top, &joint.replace('*', side))?,
            shin: match h.name.contains("knee") {
                true => Some(scene.find(top, &format!("cf_j_leg01_{side}"))?),
                false => None,
            },
            at: Vec3::from(at) * Vec3::new(out, 1.0, 1.0),
            wide: wide.into(),
        })
    }

    /// The bone the spot hangs on as the joints have it, before the bones
    /// they drive are placed.
    fn bone(&self, game: Game, scene: &Scene) -> Mat4 {
        let mut at = self.at;
        let mut turn = Quat::IDENTITY;
        if let Some(shin) = self.shin {
            let (degrees, place) = knee(game, degrees(scene.nodes[shin].local.rot, 0));
            turn = Quat::from_rotation_x(degrees.to_radians());
            at += place;
        }
        scene.world_of(self.joint) * Mat4::from_scale_rotation_translation(self.wide, turn, at)
    }
}

/// How the front of a knee turns and where it goes with the bend, in
/// degrees and metres.
fn knee(game: Game, bend: f32) -> (f32, Vec3) {
    match game {
        Game::Koikatsu => super::koikatsu_rig::knee_front(bend),
        Game::Aicomi => {
            let [.., turn, y, z] = keyed(&KNEE, bend);
            (turn, Vec3::new(0.0, y, z) * 1e-3)
        }
    }
}

/// The spots of the stand-in and of the character.
#[derive(Debug, Clone)]
pub struct Spots {
    /// The clip's game, then the character's.
    games: [Game; 2],
    all: Vec<([Seat; 2], bool)>,
}

impl Spots {
    pub fn find(game: Game, stand_in: &Scene, top: usize, scene: &Scene, root: usize) -> Spots {
        let games = [game.other(), game];
        let mut all = Vec::new();
        for h in &SPOTS {
            for side in h.sides() {
                for n in 0..h.count {
                    let from = Seat::find(h, games[0], side, n, stand_in, top);
                    let to = Seat::find(h, games[1], side, n, scene, root);
                    all.extend(from.zip(to).map(|(from, to)| ([from, to], h.skin)));
                }
            }
        }
        Spots { games, all }
    }

    /// Those of the character that `written` ones of the stand-in move.
    pub fn moved<'a>(&'a self, written: &'a [usize]) -> impl Iterator<Item = usize> + 'a {
        let written = self.all.iter().filter(|([from, _], _)| written.contains(&from.spot));
        written.map(|([_, to], _)| to.spot)
    }

    /// Puts the character's spots that somebody holds on to where the clip
    /// has the stand-in's, as far from the skin, once the joints are in
    /// place.
    pub fn carry(&self, reach: Option<&Reach>, stand_in: &Scene, written: &[usize], scene: &mut Scene) {
        if scene.wanted.is_empty() {
            return;
        }
        let skin = reach.map(|r| r.over(stand_in, scene));
        let mut placed = Vec::new();
        for ([from, to], on_skin) in &self.all {
            if !scene.wanted.contains(&to.spot) || !written.contains(&from.spot) {
                continue;
            }
            let mut local = stand_in.nodes[from.spot].local;
            let bones = [from.bone(self.games[0], stand_in), to.bone(self.games[1], scene)];
            let turns = bones.map(|b| b.to_scale_rotation_translation().1);
            if let Some(skin) = skin.as_ref().filter(|_| *on_skin) {
                let ours = bones[1].transform_point3(local.pos);
                let at = skin.beside(bones[0].transform_point3(local.pos), ours);
                local.pos = bones[1].inverse().transform_point3(at);
            }
            local.rot = (turns[1].inverse() * turns[0] * local.rot).normalize();
            placed.push((to.spot, local));
        }
        for (node, local) in placed {
            scene.nodes[node].local = local;
        }
    }
}
