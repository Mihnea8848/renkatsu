// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What holds what in an animation for several characters: for each state
//! of a part, which spot each hand and foot is brought to, on whose body,
//! and what the sliders of that body change about it. Both games keep a
//! table of it per part (`MotionIKData`), named like the part's
//! controller, and name the same spots, which the bodies of both have.

use crate::dan_look::{Halves, Part};
use crate::scene::{Scene, Trs};
use anyhow::{bail, Context, Result};
use glam::{EulerRot, Mat4, Quat, Vec3};
use rk_unityfs::animation::{Reader, Writer};
use rk_vfs::Game;
use std::collections::{HashMap, HashSet};
use std::sync::Arc;

/// The limbs, in the order of the tables.
pub const LIMBS: usize = 4;

/// The bones a table's numbers from 8 on stand for in Koikatsu
/// (`FrameCorrect.FrameNames`).
const KOIKATSU_BONES: [&str; 24] = [
    "cf_j_hips",
    "cf_j_spine01",
    "cf_j_spine02",
    "cf_j_spine03",
    "cf_j_neck",
    "cf_j_head",
    "cf_j_waist01",
    "cf_j_waist02",
    "cf_j_thumb01_L",
    "cf_j_index01_L",
    "cf_j_middle01_L",
    "cf_j_ring01_L",
    "cf_j_little01_L",
    "cf_j_thumb01_R",
    "cf_j_index01_R",
    "cf_j_middle01_R",
    "cf_j_ring01_R",
    "cf_j_little01_R",
    "cf_j_bust01_L",
    "cf_j_bust02_L",
    "cf_j_bust03_L",
    "cf_j_bust01_R",
    "cf_j_bust02_R",
    "cf_j_bust03_R",
];

/// Where a hand or a foot goes.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Hold {
    /// Whose body the spot is on: 0 the character's own, from 1 on the
    /// others in the order the game lists them ([`others`]).
    pub who: usize,
    /// The bone it is brought to; none leaves it to the animation.
    pub spot: String,
    /// How much of the way, in place and in turn.
    pub place: f32,
    pub turn: f32,
    /// The own bone the elbow or knee points to, and how much.
    pub toward: String,
    pub bend: f32,
}

/// What a number of a table stands for.
#[derive(Debug, Clone, PartialEq)]
pub enum Moves {
    /// A limb's spot.
    Spot(usize),
    /// What a limb's elbow or knee points to.
    Toward(usize),
    /// An own bone.
    Bone(String),
}

/// A shift and a turn, in degrees as Unity's angles.
pub type Shift = [Vec3; 2];

/// What a body slider changes.
#[derive(Debug, Clone, PartialEq)]
pub struct Change {
    pub moves: Moves,
    /// Whose slider, as in [`Hold::who`], and which.
    pub who: usize,
    pub slider: usize,
    /// With the slider at 0, in the middle and at 1.
    pub at: [Shift; 3],
}

/// What a part of an animation holds in one state.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Ties {
    pub holds: [Hold; LIMBS],
    pub changes: Vec<Change>,
}

impl Ties {
    /// The shift and turn of what is moved, for the bodies' sliders:
    /// `slider` gives one of somebody's, or nothing for a body the table
    /// was not made for, which counts as a middling one.
    pub fn shift(&self, moves: &Moves, slider: &dyn Fn(usize, usize) -> Option<f32>) -> (Vec3, Quat) {
        let (mut place, mut turn) = (Vec3::ZERO, Vec3::ZERO);
        for c in self.changes.iter().filter(|c| c.moves == *moves) {
            let value = slider(c.who, c.slider).unwrap_or(0.5);
            let (from, to, t) = match value >= 0.5 {
                true => (c.at[1], c.at[2], (value - 0.5) * 2.0),
                false => (c.at[0], c.at[1], value * 2.0),
            };
            let t = t.clamp(0.0, 1.0);
            place += from[0].lerp(to[0], t);
            turn += angles(from[1], to[1], t);
        }
        (place, euler(turn))
    }

    /// The own bones that sliders move.
    pub fn bones(&self) -> Vec<&str> {
        let mut out = Vec::new();
        for c in &self.changes {
            if let Moves::Bone(name) = &c.moves {
                if !out.contains(&name.as_str()) {
                    out.push(name);
                }
            }
        }
        out
    }

    /// The same with the others, counted as in `from`, counted as in `to`.
    /// Whoever is not there is not held.
    fn counted_as(mut self, from: &[Part], to: &[Part]) -> Ties {
        let who = |who: usize| {
            let Some(at) = who.checked_sub(1) else {
                return Some(0);
            };
            let name = &from.get(at)?.controller;
            Some(1 + to.iter().position(|p| p.controller.eq_ignore_ascii_case(name))?)
        };
        for hold in &mut self.holds {
            match who(hold.who) {
                Some(n) => hold.who = n,
                None => *hold = Hold::default(),
            }
        }
        self.changes.retain_mut(|c| {
            let n = who(c.who);
            c.who = n.unwrap_or(0);
            n.is_some()
        });
        self
    }

    /// Writes it into an animation file.
    pub(crate) fn write(&self, w: &mut Writer) {
        let shift = |w: &mut Writer, shift: &Shift| {
            for v in shift.iter().flat_map(|v| v.to_array()) {
                w.f32(v);
            }
        };
        for h in &self.holds {
            w.u32(h.who as u32);
            w.text(&h.spot);
            w.f32(h.place);
            w.f32(h.turn);
            w.text(&h.toward);
            w.f32(h.bend);
        }
        w.u32(self.changes.len() as u32);
        for c in &self.changes {
            let (number, bone) = match &c.moves {
                Moves::Spot(limb) => (*limb * 2, ""),
                Moves::Toward(limb) => (*limb * 2 + 1, ""),
                Moves::Bone(name) => (2 * LIMBS, name.as_str()),
            };
            w.u32(number as u32);
            w.text(bone);
            w.u32(c.who as u32);
            w.u32(c.slider as u32);
            c.at.iter().for_each(|s| shift(w, s));
        }
    }

    /// Reads what [`Ties::write`] wrote.
    pub(crate) fn read_stored(r: &mut Reader) -> Result<Ties> {
        let mut out = Ties::default();
        for h in &mut out.holds {
            *h = Hold {
                who: r.u32()? as usize,
                spot: r.text()?,
                place: r.f32()?,
                turn: r.f32()?,
                toward: r.text()?,
                bend: r.f32()?,
            };
        }
        for _ in 0..r.count(88)? {
            let (number, bone) = (r.u32()? as usize, r.text()?);
            let moves = match number {
                n if n >= 2 * LIMBS => Moves::Bone(bone),
                n if n % 2 == 0 => Moves::Spot(n / 2),
                n => Moves::Toward(n / 2),
            };
            let (who, slider) = (r.u32()? as usize, r.u32()? as usize);
            let mut at = [Shift::default(); 3];
            for v in at.iter_mut().flatten() {
                *v = Vec3::new(r.f32()?, r.f32()?, r.f32()?);
            }
            out.changes.push(Change { moves, who, slider, at });
        }
        Ok(out)
    }

    /// Whether anything is held on another body or on the own one.
    pub fn holds_any(&self) -> bool {
        self.holds.iter().any(|h| !h.spot.is_empty())
    }
}

/// A spot in the world: where it is and how it is turned.
pub type Spot = (Vec3, Quat);

/// What a character holds this frame.
#[derive(Debug, Clone, Default)]
pub struct Held {
    pub ties: Arc<Ties>,
    /// Where each limb's spot on somebody else is; none leaves that limb to
    /// the animation. Spots on the own body are found as it is posed.
    pub spots: [Option<Spot>; LIMBS],
    /// The others' body sliders, as [`Character::sliders`], in the order of
    /// [`Hold::who`] without the character itself.
    ///
    /// [`Character::sliders`]: crate::build::Character::sliders
    pub sliders: Vec<Vec<f32>>,
    /// How much of it all: less while an animation blends in.
    pub weight: f32,
    /// Somebody here has a body the animation was not made for.
    pub mixed: bool,
    /// Only what the sliders change, and no limb: for a look at where the
    /// spots of this body are.
    pub still: bool,
}

impl Held {
    /// Whether two would have the body hold about the same.
    pub fn near(&self, other: &Held) -> bool {
        let close = |a: &Option<Spot>, b: &Option<Spot>| match (a, b) {
            (Some(a), Some(b)) => a.0.distance(b.0) < 2e-4 && a.1.dot(b.1).abs() > 1.0 - 1e-6,
            (None, None) => true,
            _ => false,
        };
        let spots = self.spots.iter().zip(&other.spots).all(|(a, b)| close(a, b));
        spots && self.mixed == other.mixed && self.sliders == other.sliders && self.ties == other.ties
    }

    fn slider(&self, own: &[f32], who: usize, slider: usize) -> Option<f32> {
        let body = match who {
            0 => own,
            n => self.sliders.get(n - 1)?,
        };
        body.get(slider).copied()
    }

    /// Moves the own bones the sliders do, and gives how they were.
    pub(crate) fn shift_bones(&self, scene: &mut Scene, top: usize, own: &[f32]) -> Vec<(usize, Trs)> {
        let mut was = Vec::new();
        for name in self.ties.bones() {
            let Some(node) = scene.find(top, name) else { continue };
            let moves = Moves::Bone(name.to_owned());
            let (place, turn) = self.ties.shift(&moves, &|who, slider| self.slider(own, who, slider));
            let local = &mut scene.nodes[node].local;
            was.push((node, *local));
            local.pos += place * self.weight;
            local.rot *= Quat::IDENTITY.slerp(turn, self.weight);
        }
        was
    }

    /// The own spots it goes by.
    pub(crate) fn own_spots(&self) -> impl Iterator<Item = &str> {
        let holds = self.ties.holds.iter().filter(|_| !self.still);
        holds.flat_map(|h| {
            let spot = (h.who == 0).then_some(h.spot.as_str());
            let toward = (h.bend > 0.0).then_some(h.toward.as_str());
            spot.into_iter().chain(toward).filter(|s| !s.is_empty())
        })
    }

    /// Where the limbs go. `body` is the object the body hangs on, whose
    /// directions the shifts are along (`BaseProcess.LateUpdate`), and
    /// `carried` says that the pose comes from another body.
    pub(crate) fn pulls(&self, scene: &Scene, top: usize, body: usize, own: &[f32], carried: bool) -> crate::ik::Pulls {
        let mut out = crate::ik::Pulls {
            planted: self.mixed,
            ..Default::default()
        };
        if self.still {
            return out;
        }
        let spot = |name: &str| -> Option<Spot> {
            // The own pivots are where the clip has the hands of the body it
            // was made for, which another body's hands already follow.
            if carried && name.starts_with("cf_pv_") {
                return None;
            }
            let node = scene.find(top, name)?;
            Some(placed(scene.world_of(node)))
        };
        let along = placed(scene.world_of(body)).1;
        for (i, hold) in self.ties.holds.iter().enumerate() {
            let at = match hold.who {
                _ if hold.spot.is_empty() => None,
                0 => spot(&hold.spot),
                _ => self.spots[i],
            };
            let slider = |who, slider| self.slider(own, who, slider);
            out.limbs[i] = at.map(|(at, turn)| {
                let (place, by) = self.ties.shift(&Moves::Spot(i), &slider);
                crate::ik::Pull {
                    at: at + along * place,
                    turn: (turn * by).normalize(),
                    place: hold.place * self.weight,
                    turned: hold.turn * self.weight,
                }
            });
            let toward = (hold.bend > 0.0).then(|| spot(&hold.toward)).flatten();
            out.toward[i] = toward.map(|(at, _)| {
                let (place, _) = self.ties.shift(&Moves::Toward(i), &slider);
                (at + along * place, hold.bend * self.weight)
            });
        }
        out
    }
}

/// Where a bone is and how it is turned.
pub fn placed(world: Mat4) -> Spot {
    let (_, turn, at) = world.to_scale_rotation_translation();
    (at, turn)
}

/// What a part holds, by the state's name.
pub type Table = Vec<(String, Ties)>;

/// The tables of both games' parts, by controller (lowercase).
#[derive(Debug, Clone, Default)]
pub struct Tables {
    parts: HashMap<String, Table>,
}

impl Tables {
    /// From the content that is installed.
    pub fn read(game: &Game, casts: &Halves) -> Tables {
        let mut out = Self::koikatsu(game, casts);
        for (name, table) in crate::aicomi::ties::tables(game, crate::aicomi::shared().ok().as_deref()) {
            out.parts.entry(name).or_insert(table);
        }
        out
    }

    /// Koikatsu's alone, which are quicker to open.
    pub fn koikatsu(game: &Game, casts: &Halves) -> Tables {
        let known: HashSet<&str> = casts.parts().collect();
        let mut parts = HashMap::new();
        for (name, bytes) in crate::aicomi::animations::texts(game, "h/list/") {
            let name = name.to_ascii_lowercase();
            if known.contains(name.as_str()) {
                if let Ok(table) = read_koikatsu(&bytes) {
                    // A later bundle's takes the place of an earlier one's.
                    parts.insert(name, table);
                }
            }
        }
        Tables { parts }
    }

    /// What a part holds in a state, with the others counted as its
    /// [`Pairing::others`](crate::dan_look::Pairing::others) are.
    pub fn of(&self, casts: &Halves, controller: &str, state: &str) -> Option<Ties> {
        let table = self.parts.get(&controller.to_ascii_lowercase())?;
        let mut ties = table.iter().find(|(name, _)| name == state)?.1.clone();
        let counted = casts.counted(controller).unwrap_or(vec![0]);
        for hold in &mut ties.holds {
            match counted.get(hold.who) {
                Some(&who) => hold.who = who,
                None => *hold = Hold::default(),
            }
        }
        ties.changes.retain_mut(|c| {
            let who = counted.get(c.who).copied();
            c.who = who.unwrap_or(0);
            who.is_some()
        });
        Some(ties)
    }

    /// How many parts there are.
    pub fn len(&self) -> usize {
        self.parts.len()
    }

    pub fn is_empty(&self) -> bool {
        self.parts.is_empty()
    }
}

/// The games' tables with who is in each position, read when they are first
/// asked for: Koikatsu's alone, and both games'.
#[derive(Default)]
pub struct Lookup {
    sets: [Option<(Halves, Tables)>; 2],
}

impl Lookup {
    /// What an animation's part holds in a state, with the others counted
    /// as `others` has them, or with none there as its position lists them.
    /// `bundle` is where the animation is from.
    pub fn of(&mut self, game: &Game, bundle: &str, controller: &str, state: &str, others: &[Part]) -> Option<Ties> {
        let both = bundle.starts_with(crate::aicomi::animations::PREFIX);
        let (casts, tables) = self.sets[usize::from(both)].get_or_insert_with(|| match both {
            true => {
                let casts = Halves::read_all(game);
                let tables = Tables::read(game, &casts);
                (casts, tables)
            }
            false => {
                let casts = Halves::read(game);
                let tables = Tables::koikatsu(game, &casts);
                (casts, tables)
            }
        });
        let ties = tables.of(casts, controller, state)?;
        if others.is_empty() {
            return Some(ties);
        }
        let listed = casts.pairing(controller).map_or_else(Vec::new, |p| p.others);
        Some(ties.counted_as(&listed, others))
    }
}

/// `Mathf.LerpAngle` on each axis: the short way round.
fn angles(from: Vec3, to: Vec3, t: f32) -> Vec3 {
    let way = (to - from).map(|d| (d + 180.0).rem_euclid(360.0) - 180.0);
    from + way * t
}

/// `Quaternion.Euler`.
fn euler(degrees: Vec3) -> Quat {
    let r = degrees.map(f32::to_radians);
    Quat::from_euler(EulerRot::YXZ, r.y, r.x, r.z)
}

/// Reads a part's table of Koikatsu (`MotionIKData.Read`): what it holds,
/// by the state's name.
pub fn read_koikatsu(bytes: &[u8]) -> Result<Table> {
    let mut r = Bytes(bytes);
    let states = r.count(1000)?;
    let mut out = Vec::with_capacity(states);
    for _ in 0..states {
        let name = r.text()?;
        let mut ties = Ties::default();
        for hold in &mut ties.holds {
            *hold = Hold {
                who: r.i32()?.max(0) as usize,
                spot: r.text()?,
                place: r.f32()?,
                turn: r.f32()?,
                toward: r.text()?,
                bend: r.f32()?,
            };
        }
        for _ in 0..r.count(1000)? {
            let (number, who) = (r.i32()?, r.i32()?);
            for _ in 0..r.count(1000)? {
                let slider = r.i32()?;
                let mut at = [Shift::default(); 3];
                for shift in [0, 2] {
                    at[shift] = [r.vec3()?, r.vec3()?];
                }
                ties.add(number, who, slider, at, &KOIKATSU_BONES)?;
            }
        }
        out.push((name, ties));
    }
    if !r.0.is_empty() {
        bail!("{} bytes are left after the states", r.0.len());
    }
    Ok(out)
}

impl Ties {
    /// Notes a change as the tables number it; one that changes nothing is
    /// left out.
    pub(crate) fn add(&mut self, number: i32, who: i32, slider: i32, at: [Shift; 3], bones: &[&str]) -> Result<()> {
        if at.iter().flatten().all(|v| v.abs().max_element() < 1e-6) {
            return Ok(());
        }
        let number = usize::try_from(number).context("a negative number")?;
        let moves = match number {
            n if n < 2 * LIMBS && n % 2 == 0 => Moves::Spot(n / 2),
            n if n < 2 * LIMBS => Moves::Toward(n / 2),
            n => Moves::Bone((*bones.get(n - 2 * LIMBS).context("no such bone")?).to_owned()),
        };
        self.changes.push(Change {
            moves,
            who: who.max(0) as usize,
            slider: slider.max(0) as usize,
            at,
        });
        Ok(())
    }
}

/// What `BinaryReader` reads.
struct Bytes<'a>(&'a [u8]);

impl<'a> Bytes<'a> {
    fn take(&mut self, n: usize) -> Result<&'a [u8]> {
        let (out, rest) = self.0.split_at_checked(n).context("the table is cut short")?;
        self.0 = rest;
        Ok(out)
    }
    fn i32(&mut self) -> Result<i32> {
        Ok(i32::from_le_bytes(self.take(4)?.try_into()?))
    }
    fn f32(&mut self) -> Result<f32> {
        Ok(f32::from_le_bytes(self.take(4)?.try_into()?))
    }
    fn vec3(&mut self) -> Result<Vec3> {
        Ok(Vec3::new(self.f32()?, self.f32()?, self.f32()?))
    }
    fn count(&mut self, most: i32) -> Result<usize> {
        match self.i32()? {
            n if (0..=most).contains(&n) => Ok(n as usize),
            n => bail!("{n} is no count"),
        }
    }
    fn text(&mut self) -> Result<String> {
        let (mut n, mut shift) = (0usize, 0);
        loop {
            let byte = self.take(1)?[0];
            n |= usize::from(byte & 0x7f) << shift;
            shift += 7;
            if byte < 0x80 {
                break;
            }
            if shift > 21 {
                bail!("a text without an end");
            }
        }
        Ok(std::str::from_utf8(self.take(n)?)?.to_owned())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_slider_moves_a_spot_between_its_three_places() {
        let mut ties = Ties::default();
        let at = |x: f32, turn: f32| [Vec3::new(x, 0.0, 0.0), Vec3::new(0.0, turn, 0.0)];
        ties.add(
            0,
            1,
            24,
            [at(-1.0, 350.0), at(0.0, 0.0), at(2.0, 20.0)],
            &KOIKATSU_BONES,
        )
        .unwrap();
        ties.add(8, 0, 3, [at(1.0, 0.0); 3], &KOIKATSU_BONES).unwrap();
        ties.add(1, 0, 3, [at(0.0, 0.0); 3], &KOIKATSU_BONES).unwrap();
        assert_eq!(ties.changes.len(), 2, "one that changes nothing is left out");
        assert_eq!(ties.bones(), ["cf_j_hips"]);
        let shift = |value: Option<f32>| {
            ties.shift(&Moves::Spot(0), &|who, slider| {
                (who == 1 && slider == 24).then_some(value).flatten()
            })
        };
        assert_eq!(shift(Some(0.25)).0.x, -0.5);
        assert_eq!(shift(Some(1.0)).0.x, 2.0);
        assert_eq!(shift(None).0.x, 0.0, "a body without the slider is middling");
        let turned = shift(Some(0.0)).1 * Vec3::Z;
        assert!(
            turned.angle_between(Quat::from_rotation_y(-10f32.to_radians()) * Vec3::Z) < 1e-3,
            "350 degrees is 10 back"
        );
    }

    #[test]
    fn the_games_tables_name_parts_and_spots_that_are_there() {
        let Ok(game) = Game::open_user(&[]) else { return };
        let start = std::time::Instant::now();
        let casts = Halves::read_all(&game);
        let read = start.elapsed();
        let tables = Tables::read(&game, &casts);
        eprintln!(
            "{} tables; positions {read:?}, tables {:?}",
            tables.len(),
            start.elapsed() - read
        );
        let mut alone = Vec::new();
        for (name, table) in &tables.parts {
            if casts.counted(name).is_none() {
                alone.push(name);
                continue;
            }
            for (state, _) in table {
                let ties = tables.of(&casts, name, state).unwrap();
                for (was, now) in table
                    .iter()
                    .find(|(s, _)| s == state)
                    .unwrap()
                    .1
                    .holds
                    .iter()
                    .zip(&ties.holds)
                {
                    assert_eq!(was.spot, now.spot, "{name} {state} holds somebody who is not there");
                }
            }
        }
        eprintln!("without others: {alone:?}");
        assert!(alone.len() * 5 < tables.len(), "most are parts of positions");
        for part in ["5p_mf4_m_00", "3p_m2f_m1_00"] {
            if let Some(cast) = casts.cast(part) {
                eprintln!("{part}: {:?} {:?}", cast.counted, casts.counted(part));
            }
        }
    }
}
