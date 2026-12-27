// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The cloth solver for skirts and dresses that runs on the GPU
//! (`rk_render::drape`). Renkatsu's own, not the game's.
//!
//! This file holds what the GPU solver is given (`Setup` once, a `Frame`
//! per physics frame), the driver that makes the frames from the posed
//! body (`Drape`), and a slow twin of the solver on the CPU (`run`). The
//! twin is the reference the shader is tested against and nothing else:
//! the app never runs it.
//!
//! The solver, per substep and all points at once:
//! - `predict`: gravity and damping move each point on; the rows fixed to
//!   the body go where the waist carries them. A garment made to hang
//!   in a shape plain cloth would not fall into is propped up by what
//!   gravity pulls across that shape (`props`), so it comes back to it
//!   without being stiff.
//! - `solve`, from the predicted places of the neighbours:
//!   1. the lengths along the net and its diagonals (XPBD, Macklin et al.
//!      2016), each point taking the mean of what its stretched links ask
//!      (Jacobi with averaging, Macklin et al. 2014 "Unified Particle
//!      Physics"), and a link pushed together pushing back with its
//!      buckling load;
//!   2. bending, as hinges of three points in a row or a column, each
//!      kept at the fold it has in the garment as it was made, with its
//!      side (`Hinge`);
//!   3. the tether to the fixed top of its column (Kim et al. 2012, "Long
//!      Range Attachments");
//!   4. contact, last (NvCloth, Houdini Vellum): one plane per body shell
//!      it is near, the floor and the map's triangles found at the start
//!      of the frame. A shell's plane is taken from where the point was
//!      on the limb when the substep began and carried with the limb to
//!      the substep's end (Lewin 2018, "Cloth Self Collision with
//!      Predictive Contacts"), so the point ends on the side it began on
//!      however fast the limb goes. The point is kept out of the cloth's
//!      own cells that were near it when the frame began too, on the
//!      side of each it began the substep on. Planes that pull different
//!      ways are averaged (NvCloth), each by how deep the point is
//!      behind it: cloth between two thighs sits between them, and
//!      where that would draw it out it is let go (`LET_GO`). What
//!      cannot give way, the floor and the map, has the last word. The
//!      middles of links were held as well (NvCloth's virtual
//!      particles) while points were 4 cm apart; at 2 cm a limb is less
//!      than a millimetre nearer to them, and they kept cloth shaking.
//!      A plane through where the point is on a limb only puts it out
//!      the nearest way, and cloth that a limb came through stayed on
//!      it: a net point may rest up to 2.4 cm under the skin where the
//!      garment stands off its net, which leaves a thigh thinner than
//!      a cell is wide near the knee, and a link drawn across it was
//!      pushed on through. So a point that has the limb between it and
//!      the point above it in its column (`ACROSS`) leaves the limb
//!      towards that one, and whatever began a substep inside a limb
//!      comes out slowly (`LEAVE`).
//!   5. friction on the positions, with a static and a kinetic
//!      coefficient, against each thing's own motion and no more than its
//!      push (Macklin et al. 2014).
//!
//! The speed is what the point moved by over the substep (PBD, Mueller
//! et al. 2007), but being pushed gives it no speed of its own: the way
//! the contacts moved it, it ends no faster than what pushed it goes, or
//! than it went that way before (Mueller et al. 2020, "Detailed Rigid
//! Body Simulation with Extended Position Based Dynamics", the speed at
//! a contact after the solve, without bounce; from memory). A point put
//! out of something it was in does not fly off, and one that two things
//! press on which cannot both have their way lies still.
//!
//! Before that a point that began a substep inside something was moved
//! out first and its speed counted from there (Macklin et al. 2014,
//! pre-stabilisation). A point that its tether or links held back then
//! had the speed of that pull in every substep without moving: cloth
//! between a thigh and the floor shook, and a dress under a hand on a
//! lap went up the thighs.
//!
//! One round of this per substep and many substeps (Macklin et al. 2019,
//! "Small Steps in Physics Simulation"). Jacobi rather than colours: two
//! passes per substep whatever the net, the result does not depend on an
//! order, contacts and lengths meet in one place per point, and the twin
//! does the same sums in the same order.
//!
//! What a garment is made of is its `Material`, by its `Kind`; the kind
//! is guessed from the clothing (`kind::guess`) unless one is chosen.

use super::cloth::{Nearby, Obstacles};
use super::lid::Lid;
use super::net::{between, turn, Binding, Net, Passage};
use super::shell::{Shell, Skin, ANGLES};
use super::world;
use crate::scene::Scene;
use glam::{Mat4, Quat, Vec3};
use std::sync::{Arc, Mutex};

/// The kinds of skirt, each with its `Material`.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum Kind {
    /// Close on the hips and legs, as a pencil skirt.
    Tight,
    /// Holds the shape it was made in and comes back to it: pleats, a
    /// flared or fluffy skirt.
    #[default]
    Pleated,
    /// Soft cloth that hangs as gravity has it.
    Flowing,
    /// A shape that stands by itself, as a tutu.
    Fixed,
}

impl Kind {
    pub const ALL: [Kind; 4] = [Kind::Tight, Kind::Pleated, Kind::Flowing, Kind::Fixed];

    pub fn name(self) -> &'static str {
        match self {
            Kind::Tight => "tight",
            Kind::Pleated => "pleated",
            Kind::Flowing => "flowing",
            Kind::Fixed => "fixed",
        }
    }

    pub fn named(name: &str) -> Option<Kind> {
        Kind::ALL.into_iter().find(|k| k.name() == name)
    }
}

/// The way a link or a hinge runs on the net.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Way {
    /// Round the skirt, along a row.
    Round,
    /// Down the skirt, along a column.
    Down,
    Diagonal,
}

/// What a piece of cloth is made of.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Material {
    /// Peirce's bending length of the cloth in metres: bending stiffness
    /// per width over weight per area is g times its cube (Peirce 1930,
    /// "The handle of cloth as a measurable quantity"). A strip twice
    /// this long held out level by one end hangs 41.5 degrees down.
    pub bending_length: f32,
    /// The bending length down the skirt of the garment as it was made,
    /// where its make stiffens it that way: pressed pleats, gathers and
    /// layers under it. The same as `bending_length` for plain cloth.
    pub fold: f32,
    /// Shear stiffness in newtons per metre and radian. Kawabata's
    /// 1 gf/(cm deg) is 56.2 N/m per radian.
    pub shear: f32,
    /// Weight per area, kg/m2.
    pub weight: f32,
    /// How far the innermost layer keeps off the skin, the floor and
    /// the map: half a centimetre covers a 4.3 cm link's sag over a
    /// thigh of 7 cm radius (0.043^2 / (8 x 0.07) = 3.3 mm).
    pub thickness: f32,
    /// Static and kinetic friction of cloth on skin. Dry skin is
    /// typically about 0.5 against other materials (Derler and Gerhardt
    /// 2012, "Tribology of skin", a review; no split into static and
    /// kinetic was found, the kinetic one here is a guess). The same on
    /// the floor and the map for now.
    pub friction: [f32; 2],
    /// How fast speed dies away, per second (`drag`).
    pub damping: f32,
    /// How fast a point goes back to where it rests on the waist, per
    /// second: what a shape that stands by itself is held by. Nothing
    /// for cloth that only hangs.
    pub memory: f32,
    /// How much of the shape the garment was made in its make carries
    /// against gravity while its wearer stands (`props`): 1 hangs it at
    /// rest as it was made, 0 as plain cloth falls.
    pub lift: f32,
    /// How fast the speeds of points next to each other even out, per
    /// second: the cloth's own friction as it bends and shears, which
    /// takes the motion of one point against its neighbours and leaves
    /// the cloth's swing as a whole.
    pub calm: f32,
}

/// The damping of cloth of `weight` kg/m2 from the air's drag: a plate
/// moving flat on has a drag coefficient of 1.28 (NASA Glenn, "Shape
/// Effects on Drag"), so it slows by air density x 1.28 x speed^2 /
/// (2 x weight), taken at the 1 m/s a hem moves at when walking. A rate
/// that does not grow with the speed is an approximation.
fn drag(weight: f32) -> f32 {
    1.225 * 1.28 * 1.0 / (2.0 * weight)
}

/// Kawabata's shear stiffness in gf/(cm deg) as N/m per radian.
fn shear(gf_cm_deg: f32) -> f32 {
    gf_cm_deg * 9.80665e-3 / 0.01 * 180.0 / std::f32::consts::PI
}

impl Material {
    /// The cloth of a kind of skirt. The cloths are samples measured on
    /// Kawabata's instruments in Luible 2008, "Study of mechanical
    /// properties in the simulation of 3D garments" (thesis, Geneva,
    /// annexes B and C): weight, shear stiffness G, and the bending
    /// length as the cube root of bending rigidity B over weight, the
    /// mean of warp and weft. Cantilever tests of dress cloth agree:
    /// 0.85 to 1.53 cm (Guerarda and Ceven 2017, "Influence of women's
    /// dress woven fabric structure on bending and drapability
    /// properties", table 2). The cloth before this had 2.5 to 14 cm
    /// from memory, which is what made skirts stiff.
    ///
    /// Not measured anywhere found, and so approximations: how much
    /// pleats stiffen cloth along them (`fold` of the pleated kind),
    /// `memory`, and `lift`.
    pub fn of(kind: Kind) -> Self {
        let cloth = |bending_length: f32, g: f32, weight: f32| Material {
            bending_length,
            fold: bending_length,
            shear: shear(g),
            weight,
            thickness: 0.006,
            friction: [0.5, 0.4],
            damping: drag(weight),
            memory: 0.0,
            lift: 1.0,
            calm: CALM,
        };
        match kind {
            // Suiting of 60 % wool and 38 % polyester (sample 33): 195
            // g/m2, B 0.054, G 0.74. Down the skirt its pressed pleats
            // stiffen it: the 4 cm the first cloth net had down the
            // skirt, with which a pleated skirt keeps its panels when a
            // leg lifts it.
            Kind::Pleated => Material {
                fold: 0.04,
                ..cloth(0.014, 0.74, 0.195)
            },
            // Polyester and cotton twill (sample 19) for weight and
            // shear: 180 g/m2, G 2.0. Its measured bending length is 2
            // cm, but the game's tight garment with a net is the lined
            // qipao of three sewn layers, and with 2 cm its front panel
            // fell between the thighs on a chair: it keeps the 5 cm it
            // had before, which is not measured. No pull back to its
            // cut: with one it stayed in its standing shape on a chair
            // and the legs came out of it. Nor a prop: it hangs onto
            // the body. The qipao's net is a cone from the waist, and
            // propped as made its panels stood 30 degrees off the legs.
            Kind::Tight => Material {
                lift: 0.0,
                ..cloth(0.05, 2.0, 0.18)
            },
            // Polyester crepe (sample 23): 85 g/m2, B 0.016 and 0.007,
            // G 0.2.
            // G 0.2. Half propped: with all of it the game's long dress
            // stood wider than the game has it, with none it hung as a
            // tube. A judgement by eye.
            Kind::Flowing => Material {
                lift: 0.5,
                ..cloth(0.0105, 0.2, 0.085)
            },
            // Nylon tulle (sample 30) along its stiff way: B 0.276 at 10
            // g/m2 a layer, G 2.24 and 5.42; ten layers' weight. A tutu
            // is sewn to stand out: back in its shape in a few frames.
            Kind::Fixed => Material {
                memory: 40.0,
                ..cloth(0.065, 3.8, 0.1)
            },
        }
    }

    /// The bending length along `way`.
    fn along(&self, way: Way) -> f32 {
        match way {
            Way::Down => self.fold,
            _ => self.bending_length,
        }
    }
}

impl Default for Material {
    fn default() -> Self {
        Material::of(Kind::default())
    }
}

/// How far above the ground the opening under the hips is where it starts
/// to be closed (`under`) and where it is closed fully. Nearer the ground
/// cloth has nowhere to go below it: it was squeezed between the two.
const ROOM: [f32; 2] = [0.15, 0.35];
/// How much of the way between the two it goes in a second at most.
const ROOM_RATE: f32 = 4.0;
/// How far in from its rim the opening is closed. Cloth in the crease over
/// a raised leg lies at the rim, and would be pressed into the leg.
const RIM: f32 = 0.01;

const GRAVITY: f32 = 9.81;
/// The time one substep stands for. The fastest a leg goes in the walk
/// and run animations is 8 cm in a frame of 1/60 s (measured for the
/// research notes), and a limb is to move less than the cloth's
/// thickness per substep (Mueller, Ten Minute Physics 15): 8 cm over
/// 6 mm is 14, so 16 substeps per 1/60 s.
pub const SUBSTEP_TIME: f32 = 1.0 / 960.0;
/// The most substeps a frame is cut into: a frame of 1/30 s.
pub const MOST_SUBSTEPS: u32 = 32;
/// The fastest a point goes, m/s: the particle speed limit of the user's
/// Unity demos.
pub const FASTEST: f32 = 4.0;
/// Links and hinges per point, map planes kept per point and the most
/// planes a point is held by at once.
pub const LINKS: usize = 8;
pub const HINGES: usize = 6;
pub const MAP_PLANES: usize = 4;
/// Cells of its own cloth kept per point.
pub const OWN: usize = 4;
/// How near a cell of its own cloth a point is kept off it: what two
/// points at their fastest close in on each other in a substep,
/// 2 x 4 m/s / 960, rounded up.
pub const OWN_NEAR: f32 = 0.01;
/// A cell with a corner within this many links of a point is the same
/// piece of cloth as the point, which its lengths and bends keep: as far
/// as the net before this had it, two links of twice the length.
pub const OWN_PIECE: u32 = 4;
/// A cell whose first corner is further than this past a point's reach
/// is not looked at: more than a cell of twice the net's spacing spans.
pub const OWN_SPAN: f32 = 0.15;
pub const BODY_PLANES: usize = 16;
/// A push shorter than this has no way to speak of. Not higher: a
/// resting point is pushed by 1e-5 m a substep (g h^2) and less where
/// several things share it, and with 1e-6 here kneeling and lying
/// cloth did not come to rest (0.02 to 0.07 m/s against 0.004 to 0.02).
pub const PUSH_LEAST: f32 = 1e-9;
/// No point.
pub const NONE: u32 = u32::MAX;
/// The least share of its weight a link that leans is taken to pull
/// along itself by (`props`): cloth made to stand out level or upwards
/// still hangs from its top.
pub const HANG_LEAST: f32 = 0.1;
/// How near a shell's skin a point is given its plane: twice what the
/// fastest point and the fastest limb close in on each other in a
/// substep, 2 x (4 + 4.8) m/s / 960.
pub const NEAR: f32 = 0.02;
/// How fast the speeds of points next to each other even out, per
/// second: within three frames of 1/60 s. An approximation: cloth's
/// inner friction is measured as hysteresis (Kawabata's 2HB and 2HG),
/// which is not a rate. Without it cloth pushed together where a
/// character sits or kneels never lay still: its links and hinges kept
/// points moving 1 to 3 mm a frame (72 of a kneeling dress's 416, none
/// with it). It costs some swing, about a tenth of a running dress's;
/// with 60 a sixth, for no more rest.
///
/// A speed evens out over points and not over a length, so the rate goes
/// by the square of how close the points are: 20 for a net of 4.3 cm,
/// four times that for one of half (`net::SPACING_GPU`).
pub const CALM: f32 = 80.0;
/// How fast two layers of a net's own cloth that are nearer than its
/// thickness part, and how fast a point that a limb was put on leaves it,
/// against the limb, m/s. As fast as a point goes, each such push was
/// handed on through the links, and cloth gathered under a lying
/// character never came to rest.
pub const PART_OWN: f32 = 0.1;
pub const LEAVE: f32 = 0.3;
/// How much further off a limb the net is held than its layers need. The
/// shells are the body as it stands; bent, the skin comes up to 1.5 cm
/// past them in the lap and at the top of a raised thigh. So it is none
/// for a point within the first of `BENT`, m, of where it hangs as the
/// wearer stands, and all of it from the second: standing, a skirt held
/// further out came through the jacket over it. It is given at `EASE`,
/// m/s, and gives way where a point is held from the other side too: put
/// there as a limb's own skin is, a fold between two thighs fluttered.
pub const STAND_OFF: f32 = 0.008;
pub const BENT: [f32; 2] = [0.005, 0.015];
pub const EASE: f32 = 0.01;
/// How far a point's links are drawn out when the body begins to let go
/// of it, and when it has. Between two limbs that overlap, or under a
/// hand pressed into a lap, there is no room for cloth: held out of both,
/// a point stayed at three times its links' length and shook.
pub const LET_GO: [f32; 2] = [1.15, 1.35];
/// Two of the body's planes press on a point from opposite sides when
/// their normals' product is below this.
pub const PINCHED: f32 = -0.2;
/// How fast cloth held from more than one side goes against what holds
/// it, m/s, for it to keep all of that speed: slower it loses some of it
/// in a substep, and all of it near nothing. By friction alone, which
/// goes by how far a contact pushed, gathered cloth kept shaking. What
/// lies on one thing slides off it as friction lets it. Two planes are
/// two sides when their normals' product is below `SIDES`.
pub const REST: f32 = 0.2;
pub const SIDES: f32 = 0.9;
/// Two planes of the map whose normals are within 30 degrees of each
/// other face the same way: the cosine.
pub const LIKE: f32 = 0.866;
/// A point and the one above it in its column are never more than a
/// quarter turn apart round a limb: two points on a limb's skin that far
/// apart are the square root of two of its thickness from each other,
/// further than a link is long on anything but a limb thinner than the
/// net is wide. Nearer than this to the place across the limb's line
/// from the one above, the limb is between them.
pub const ACROSS: f32 = std::f32::consts::SQRT_2;
/// The least a hinge's compliance is, in units of a point's lightness
/// over the substep squared. A point's hinges add up while its lengths
/// are averaged, and with stiffer hinges than this the two swing each
/// other up: a strip of points 1 cm apart never comes to rest at 7.5
/// and does at 15 (the strip test below); twice that. A net of 4.3 cm
/// in cloth of 4 cm bending length is at 1250 and far from it; only a
/// very fine net or very stiff cloth is made softer by this.
pub const HINGE_LEAST: f32 = 30.0;
/// The sines of the angle between the two lines of a hinge under which
/// it holds nothing and from which it holds fully: 12 and 30 degrees.
pub const HINGE_SKEW: (f32, f32) = (0.2, 0.5);
/// How much of being pressed is left 1/60 s after the cloth came off, as
/// the net before this (`net.rs`).
pub const PRESSED_FADE: f32 = 0.7;
/// Cloth further outside the lid than this, m, is left where it is: what
/// lies on a lap or spreads round a wearer who sits was never under it.
pub const LID_REACH: f32 = 0.12;
/// How far a vertex on the net is kept off the skin.
pub const VERTEX_GAP: f32 = 0.003;
/// Frames the body is moved into its pose over when the cloth starts,
/// and the time each stands for: as the net before this.
const WARM_UP: u32 = 40;
const WARM_UP_STEP: f32 = 1.0 / 60.0;
/// A part of the body that moves further than this in a frame, as seen
/// from the waist, starts the cloth again: as the net before this.
const JUMP: f32 = 0.25;
/// A part of the body that goes faster than this, m/s, did not move but
/// was put there, as when an animation starts from another pose: the
/// fastest leg of the run goes 4.8. The cloth goes along with the waist
/// and the limbs then take it with them at `TAKEN`, over more frames.
const PUT: f32 = 8.0;
const TAKEN: f32 = 1.5;
/// How fast the body's thickness follows the skin where it grows and
/// where it shrinks, m/s. In a fold, as of a lap, a direction meets now
/// the outer skin and now the inner with every breath: the outer stays.
const THICKER: f32 = 1.0;
/// How fast the lid over the cloth follows the garment it is measured
/// from, either way, m/s.
const LID: f32 = 1.0;
const THINNER: f32 = 0.05;
/// How fast the cloth feels the character's own place in the scene speed
/// up or slow down, m/s2, and its turning, 1/s2. A character dragged
/// with the mouse goes at ten times gravity and more: that threw a skirt
/// off the legs it lay on and it came down somewhere else. What is
/// faster than this carries the cloth along. What an animation does
/// within the character is felt whole.
pub const PULL: f32 = 5.0;
pub const PULL_TURN: f32 = 60.0;
/// How much further than the cloth reaches the map is gathered.
const MAP_MARGIN: f32 = 0.1;

/// A point of cloth.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Point {
    /// Where it rests, in the space of its net's waist.
    pub rest: Vec3,
    pub net: u32,
    /// Fixed to the body, or no cloth there: it goes where the waist
    /// carries it.
    pub fixed: bool,
    /// How far off the skin it keeps, of the body and of an arm or hand.
    pub gap: f32,
    pub gap_out: f32,
    /// How deep in the body it rests as the garment was made: it may be
    /// that deep in it.
    pub allow: f32,
    /// How far it rests outside the lid shrunk by `gap_out`: it may be
    /// that far outside it.
    pub over: f32,
    /// The fixed point at the top of its column and the most it gets
    /// away from it.
    pub anchor: u32,
    pub tether: f32,
    /// How far out of the net its innermost layer rests.
    pub inner: f32,
    /// How far out of the net its outermost layer rests.
    pub outer: f32,
    /// The points that give the directions round the skirt and down it
    /// here (`round = (p[1] - p[0]) * turn`, `down = p[3] - p[2]`).
    pub around: [u32; 4],
    pub turn: f32,
    /// Its net's first point, columns and rows.
    pub grid: [u32; 3],
    /// The points next to it, as `around`, one cell to each side: what the
    /// drawn cloth is eased by (`net::eased`).
    pub near: [u32; 4],
    /// Whether the cell that has this point as its first corner (with
    /// the next round the skirt and the two below) has cloth.
    pub cell: bool,
    /// What the garment's make props this point up by, in the waist's
    /// space, m/s2 (`props`).
    pub prop: Vec3,
}

/// A length kept between a point and one next to it.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Link {
    pub to: u32,
    pub rest: f32,
    /// Compliance when pulled apart, as seconds squared for a point of
    /// lightness one; zero down and round the skirt.
    pub soft: f32,
    /// What it pushes its ends apart by when pushed together, m/s2.
    pub buckle: f32,
}

/// A bend kept at a point: the middle of three in a row or a column is
/// `rest` off the middle of the other two (Kelager et al. 2010, "A
/// Triangle Bending Constraint Model for Position-Based Dynamics", with
/// the midpoint for the centroid). In the first two slots of a point
/// the point is the middle and `a`, `b` the ends; in the others it is
/// an end, `a` the middle and `b` the other end.
///
/// With an `axis` the offset is to lie along the cloth's normal there,
/// the cross of the line through the two points of `axis` (the other
/// way of the grid) and the line from one end to the other, and `rest`
/// has a sign: a fold stays on the side it was made on and is held as
/// firmly past a right angle. What the offset has along the cloth is
/// taken off as well, as it was when only its length was kept: that
/// keeps a column's points apart where the cloth is pushed together,
/// and without it a dress gathers in the lap of a sitting character
/// (chair: hem to waist 0.69 of its length against 0.90). `side` is -1
/// where the point is the second end, whose line to the other end runs
/// backwards. Without an axis the offset's length is kept, whichever
/// side.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Hinge {
    pub a: u32,
    pub b: u32,
    pub rest: f32,
    pub soft: f32,
    pub axis: [u32; 2],
    pub side: f32,
}

impl Hinge {
    pub const NONE: Hinge = Hinge {
        a: NONE,
        b: NONE,
        rest: 0.0,
        soft: 0.0,
        axis: [NONE; 2],
        side: 1.0,
    };
}

/// The cloth's normal at a hinge whose ends are at `a` and `b`, and how
/// much it is to be trusted, 0 to 1: where the cloth is crumpled so that
/// the two lines run nearly the same way (within `HINGE_SKEW`) the
/// normal is anything, and the hinge lets go.
fn hinge_normal(axis: [Vec3; 2], a: Vec3, b: Vec3) -> (Vec3, f32) {
    let (u, v) = (axis[1] - axis[0], b - a);
    let n = u.cross(v);
    let sine = n.length() / (u.length() * v.length()).max(1e-12);
    let trust = ((sine - HINGE_SKEW.0) / (HINGE_SKEW.1 - HINGE_SKEW.0)).clamp(0.0, 1.0);
    (n.normalize_or_zero(), trust)
}

/// The three corners of one of the two triangles of a cell: `id` is
/// twice the cell's first point, plus one for the second triangle.
pub fn corners(points: &[Point], id: u32) -> [u32; 3] {
    let j = id / 2;
    let [first, cols, _] = points[j as usize].grid;
    let (c, r) = ((j - first) % cols, (j - first) / cols);
    let right = first + r * cols + (c + 1) % cols;
    if id & 1 == 0 {
        [j, right, j + cols]
    } else {
        [right, right + cols, j + cols]
    }
}

/// The point above `i` in its column, where that is cloth that moves:
/// what `i` hangs from.
fn above(points: &[Point], i: u32) -> u32 {
    let [first, cols, _] = points[i as usize].grid;
    if i >= first + cols && !points[(i - cols) as usize].fixed {
        i - cols
    } else {
        NONE
    }
}

/// Whether the cell at point `j` is of one piece with point `i` of the
/// same net: a corner of it within `OWN_PIECE` links.
fn own_piece(points: &[Point], i: u32, j: u32) -> bool {
    let [first, cols, _] = points[i as usize].grid;
    let (ci, ri) = ((i - first) % cols, (i - first) / cols);
    let (cj, rj) = ((j - first) % cols, (j - first) / cols);
    let round = |a: u32, b: u32| {
        let d = (a + cols - b % cols) % cols;
        d.min(cols - d)
    };
    let dc = round(ci, cj).min(round(ci, cj + 1));
    let dr = ri.abs_diff(rj).min(ri.abs_diff(rj + 1));
    dc.max(dr) <= OWN_PIECE
}

/// The cells of its own cloth a point at `p` may meet within a frame:
/// the `OWN` nearest within `reach` that are not of one piece with it, by
/// their nearer triangle, `NONE` for the rest.
fn own_near(points: &[Point], pos: &[Vec3], i: usize, reach: f32, out: &mut [u32; OWN]) {
    *out = [NONE; OWN];
    let mut far = [f32::MAX; OWN];
    let [first, cols, rows] = points[i].grid;
    let p = pos[i];
    for j in first..first + cols * rows.saturating_sub(1) {
        if !points[j as usize].cell || own_piece(points, i as u32, j) {
            continue;
        }
        if (pos[j as usize] - p).length() > reach + OWN_SPAN {
            continue;
        }
        // The nearer half of each cell: with both, four kept were two
        // cells, too little cloth to lie on.
        let [(d1, one), (d2, two)] = [j * 2, j * 2 + 1].map(|id| {
            let [a, b, c] = corners(points, id).map(|k| pos[k as usize]);
            ((p - closest(p, a, b, c)).length(), id)
        });
        let (dist, id) = if d2 < d1 { (d2, two) } else { (d1, one) };
        if dist > reach {
            continue;
        }
        let mut k = OWN;
        while k > 0 && dist < far[k - 1] {
            k -= 1;
        }
        if k < OWN {
            for m in (k + 1..OWN).rev() {
                far[m] = far[m - 1];
                out[m] = out[m - 1];
            }
            far[k] = dist;
            out[k] = id;
        }
    }
}

/// One net's part of the points.
#[derive(Debug, Clone, PartialEq)]
pub struct Part {
    pub first: usize,
    pub cols: usize,
    pub rows: usize,
    /// Rows from the waist down that are fixed.
    pub fixed: usize,
    /// Per point: where the garment has no cloth, as `Net::open`.
    pub open: Vec<u8>,
}

/// Everything about a character's cloth that does not change from frame
/// to frame.
#[derive(Debug, Clone)]
pub struct Setup {
    pub material: Material,
    pub points: Vec<Point>,
    /// `LINKS` per point.
    pub links: Vec<Link>,
    /// `HINGES` per point.
    pub hinges: Vec<Hinge>,
    /// The body, each shell in the space of its node.
    pub shells: Vec<Shell>,
    /// What is worn over the cloth and holds it in (`lid.rs`): a table
    /// as a shell's, and the shell it moves with.
    pub lid: Option<(Shell, usize)>,
    /// How far each vertex of each of `bindings` rests outside the lid;
    /// empty without one.
    pub over: Arc<Vec<Vec<f32>>>,
    pub nets: Vec<Part>,
    /// The garments' vertices on the nets; corners count from their
    /// net's first point.
    pub bindings: Arc<Vec<Binding>>,
}

impl Setup {
    /// Poses per boundary between substeps: the shells' nodes, then the
    /// nets' waists.
    pub fn slots(&self) -> usize {
        self.shells.len() + self.nets.len()
    }

    /// The shells as thick as they are in `frame`.
    fn shells_in(&self, frame: &Frame) -> Vec<Shell> {
        let mut shells = self.shells.clone();
        if let Some(radii) = &frame.radii {
            let mut first = 0;
            for s in &mut shells {
                let n = s.radii.len();
                s.radii = radii[first..first + n].into();
                first += n;
            }
        }
        shells
    }

    /// The lid as it is in `frame`, where it is there.
    fn lid_in(&self, frame: &Frame) -> Option<(Shell, usize)> {
        let (mut lid, slot) = self.lid.clone().filter(|_| frame.lid)?;
        if let Some(radii) = &frame.radii {
            lid.radii = radii[radii.len() - lid.radii.len()..].into();
        }
        Some((lid, slot))
    }
}

/// How a frame begins.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Begin {
    /// From where the last one ended.
    Keep,
    /// Every point where it rests on its waist, without speed.
    Reset,
    /// The cloth moved with the character by this.
    Carry(Mat4),
}

/// One physics frame of the solver.
#[derive(Debug, Clone)]
pub struct Frame {
    pub dt: f32,
    /// None only moves the cloth as `begin` says, for a character put
    /// somewhere else while nothing runs.
    pub substeps: u32,
    /// Where each slot is in the world at each boundary between
    /// substeps: `(substeps + 1) * slots`, the frame's start first.
    pub poses: Vec<Mat4>,
    /// The shells' thicknesses, one shell after another, with the skin
    /// as it lies in this pose, then the lid's; none for as they were
    /// fitted.
    pub radii: Option<Arc<[f32]>>,
    /// Whether anything is worn over the cloth.
    pub lid: bool,
    pub begin: Begin,
    /// Whether arms and hands are there.
    pub arms: bool,
    /// The floor where there is no map: a point of it and the way up.
    pub floor: Option<(Vec3, Vec3)>,
    /// The map's triangles near the cloth, fronts by their winding.
    pub map: Option<Arc<Vec<[Vec3; 3]>>>,
    /// How much of each point's `prop` is there: the material's `lift`
    /// by how upright the waist is.
    pub lift: f32,
    /// How fast the character is moved through the scene, as far as the
    /// cloth feels it, m/s: cloth that lies on the floor or the map goes
    /// along. Held back by it, a skirt crept up its wearer with every
    /// drag of a character who lay down.
    pub along: Vec3,
    /// How much of the opening under the hips is closed, by the room below.
    pub room: f32,
}

/// The cloth read back from the GPU: each point's place with how much
/// it is pressed, and its speed.
pub type Readback<'a> = (&'a [[f32; 4]], &'a [[f32; 4]]);

/// What the solver moves.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct State {
    pub pos: Vec<Vec3>,
    pub vel: Vec<Vec3>,
    pub pressed: Vec<f32>,
    /// `MAP_PLANES` per point: a plane of the map it may meet this
    /// frame, as its normal and how far along it the plane is; a zero
    /// normal for none.
    pub planes: Vec<[f32; 4]>,
    /// Per point: the triangles of its own cloth it may meet this frame
    /// (`corners`), `NONE` for none.
    pub own: Vec<[u32; OWN]>,
}

impl State {
    pub fn new(points: usize) -> Self {
        State {
            pos: vec![Vec3::ZERO; points],
            vel: vec![Vec3::ZERO; points],
            pressed: vec![0.0; points],
            planes: vec![[0.0; 4]; points * MAP_PLANES],
            own: vec![[NONE; OWN]; points],
        }
    }
}

/// A shell's thickness `t` of the way along its line in the direction at
/// `angle` round it, in its own space. As `WorldShell::radius`.
pub fn radius(radii: &[f32], stations: usize, t: f32, angle: f32) -> f32 {
    let s = t.clamp(0.0, 1.0) * (stations - 1) as f32;
    let s0 = (s as usize).min(stations - 1);
    let s1 = (s0 + 1).min(stations - 1);
    let fs = s - s0 as f32;
    let tau = std::f32::consts::TAU;
    let turn = (angle - (angle / tau).floor() * tau) / tau * ANGLES as f32;
    let a0 = (turn as usize) % ANGLES;
    let a1 = (a0 + 1) % ANGLES;
    let fa = turn - turn.floor();
    let at = |s: usize, a: usize| radii[s * ANGLES + a];
    let near = at(s0, a0) + (at(s0, a1) - at(s0, a0)) * fa;
    let far = at(s1, a0) + (at(s1, a1) - at(s1, a0)) * fa;
    near + (far - near) * fs
}

/// Where `l`, a point in a shell's own space, is on the shell: the
/// point of its line it is measured from, the way from there to it, how
/// far that is and how thick the shell is that way. None past an open
/// end or on the line itself.
fn on_shell(s: &Shell, ends: [f32; 2], l: Vec3) -> Option<(Vec3, Vec3, f32, f32)> {
    let axis = s.b - s.a;
    let len2 = axis.length_squared().max(1e-12);
    let t = (l - s.a).dot(axis) / len2;
    if (t < 0.0 && !s.caps[0]) || (t > 1.0 && !s.caps[1]) {
        return None;
    }
    let beyond = !(0.0..=1.0).contains(&t);
    let t = t.clamp(0.0, 1.0);
    let on = s.a + axis * t;
    let off = l - on;
    let dist = off.length();
    if dist < 1e-6 {
        return None;
    }
    let r = if beyond {
        ends[usize::from(t > 0.5)]
    } else {
        radius(&s.radii, s.stations, t, off.dot(s.e2).atan2(off.dot(s.e1)))
    };
    Some((on, off / dist, dist, r))
}

/// A point beside the opening under the hips.
struct Beside {
    /// How far it is along the hips from the opening, below 0 outside.
    along: f32,
    /// The hips' length.
    len: f32,
    /// The way out to the rim.
    out: Vec3,
    /// How far inside the skin it is.
    inside: f32,
}

/// Where `l` is by the opening under the hips, if `s` are the hips.
fn beside(s: &Shell, l: Vec3) -> Option<Beside> {
    if s.outside || s.caps[0] {
        return None;
    }
    let axis = s.b - s.a;
    let len = axis.length().max(1e-6);
    let t = (l - s.a).dot(axis) / (len * len);
    let off = l - s.a - axis * t;
    let skin = radius(&s.radii, s.stations, t, off.dot(s.e2).atan2(off.dot(s.e1)));
    Some(Beside {
        along: t * len,
        len,
        out: off.normalize_or_zero(),
        inside: skin - off.length(),
    })
}

impl Beside {
    /// How far the point is under the plane that closes the opening, if it
    /// is within `reach` of it and nearer the opening than the skin: cloth
    /// between raised legs went in there and the sides held it inside. The
    /// plane is at the opening with all the `room` and at the hips' other
    /// end with none.
    fn under(&self, deep: f32, reach: f32, room: f32) -> Option<f32> {
        let low = (1.0 - room) * self.len - self.along;
        ((0.0..reach).contains(&low) && self.inside > self.along.max(0.0) + deep).then_some(low)
    }

    /// Whether the point is just past the rim. Cloth pulled over it caught
    /// there and then went in by centimetres at once.
    fn past(&self, reach: f32) -> bool {
        (-reach..0.0).contains(&self.along) && self.inside > -reach
    }
}

/// A plane a point is kept in front of during a substep.
#[derive(Debug, Clone, Copy, Default)]
struct Plane {
    n: Vec3,
    d: f32,
    /// How the thing moved at the point over the substep.
    moved: Vec3,
    /// What it pushed the point by.
    pushed: f32,
}

/// The closest point of the triangle to `p` (Ericson, Real-Time Collision
/// Detection 5.1.5).
fn closest(p: Vec3, a: Vec3, b: Vec3, c: Vec3) -> Vec3 {
    let (ab, ac, ap) = (b - a, c - a, p - a);
    let (d1, d2) = (ab.dot(ap), ac.dot(ap));
    if d1 <= 0.0 && d2 <= 0.0 {
        return a;
    }
    let bp = p - b;
    let (d3, d4) = (ab.dot(bp), ac.dot(bp));
    if d3 >= 0.0 && d4 <= d3 {
        return b;
    }
    let vc = d1 * d4 - d3 * d2;
    if vc <= 0.0 && d1 >= 0.0 && d3 <= 0.0 {
        return a + ab * (d1 / (d1 - d3));
    }
    let cp = p - c;
    let (d5, d6) = (ab.dot(cp), ac.dot(cp));
    if d6 >= 0.0 && d5 <= d6 {
        return c;
    }
    let vb = d5 * d2 - d1 * d6;
    if vb <= 0.0 && d2 >= 0.0 && d6 <= 0.0 {
        return a + ac * (d2 / (d2 - d6));
    }
    let va = d3 * d6 - d5 * d4;
    if va <= 0.0 && (d4 - d3) >= 0.0 && (d5 - d6) >= 0.0 {
        return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)));
    }
    let denom = 1.0 / (va + vb + vc);
    a + ab * (vb * denom) + ac * (vc * denom)
}

/// The planes of the map a point at `p` may meet within a frame: of
/// each triangle it is in front of and within `reach` of, the plane
/// through the nearest point of the triangle, facing the point (the
/// triangle's own where that point is inside it). `MAP_PLANES` are
/// kept: the nearest, but where there are more, one that faces as a
/// nearer one does (`LIKE`) gives its place to one that faces another
/// way. Among a desk's edge, the bar under it and a chair's back the
/// four nearest were all of the edge, and the cloth went through the
/// chair's back and was put out of it again every third frame.
fn map_planes(p: Vec3, triangles: &[[Vec3; 3]], reach: f32, behind: f32, out: &mut [[f32; 4]]) {
    let mut far = [f32::MAX; MAP_PLANES];
    for plane in out.iter_mut() {
        *plane = [0.0; 4];
    }
    for &[a, b, c] in triangles {
        let front = (b - a).cross(c - a);
        let area = front.length();
        if area < 1e-12 {
            continue;
        }
        let front = front / area;
        let height = (p - a).dot(front);
        if height < -behind || height > reach {
            continue;
        }
        let q = closest(p, a, b, c);
        let off = p - q;
        let dist = off.length();
        if dist > reach {
            continue;
        }
        // Over the triangle itself its own plane; past its edge the
        // plane that faces the point, which rounds the edge.
        let along = (off - front * height).length();
        let n = if along < 1e-5 || dist < 1e-6 { front } else { off / dist };
        if n.dot(front) < 0.0 {
            continue;
        }
        let dist = (p - q).dot(n);
        if far[MAP_PLANES - 1] < f32::MAX {
            let like = |a: &[f32; 4], b: Vec3| Vec3::new(a[0], a[1], a[2]).dot(b) > LIKE;
            let face = |a: &[f32; 4]| Vec3::new(a[0], a[1], a[2]);
            if (0..MAP_PLANES).any(|j| far[j] <= dist && like(&out[j], n)) {
                continue;
            }
            // The farthest that faces as a nearer one does goes.
            let spare = (1..MAP_PLANES)
                .rev()
                .find(|&j| (0..j).any(|i| like(&out[j], face(&out[i]))) || (dist < far[j] && like(&out[j], n)));
            if let Some(j) = spare {
                for m in j..MAP_PLANES - 1 {
                    far[m] = far[m + 1];
                    out[m] = out[m + 1];
                }
                far[MAP_PLANES - 1] = f32::MAX;
                out[MAP_PLANES - 1] = [0.0; 4];
            }
        }
        let mut k = MAP_PLANES;
        while k > 0 && dist < far[k - 1] {
            k -= 1;
        }
        if k < MAP_PLANES {
            for j in (k + 1..MAP_PLANES).rev() {
                far[j] = far[j - 1];
                out[j] = out[j - 1];
            }
            far[k] = dist;
            out[k] = [n.x, n.y, n.z, q.dot(n)];
        }
    }
}

/// Runs one frame of the solver on the CPU, as `drape.wgsl` does on the
/// GPU. A test reference: slow on purpose, one point after another.
pub fn run(setup: &Setup, state: &mut State, frame: &Frame) {
    let n = setup.points.len();
    let slots = setup.slots();
    let material = &setup.material;
    let subs = frame.substeps.max(1) as usize;
    let h = frame.dt / subs as f32;
    let waist = |boundary: usize, net: u32| frame.poses[boundary * slots + setup.shells.len() + net as usize];
    match frame.begin {
        Begin::Keep => {}
        Begin::Reset => {
            for (i, p) in setup.points.iter().enumerate() {
                state.pos[i] = waist(0, p.net).transform_point3(p.rest);
                state.vel[i] = Vec3::ZERO;
                state.pressed[i] = 0.0;
            }
        }
        Begin::Carry(m) => {
            for i in 0..n {
                state.pos[i] = m.transform_point3(state.pos[i]);
                state.vel[i] = m.transform_vector3(state.vel[i]);
            }
        }
    }
    if frame.substeps == 0 {
        return;
    }
    // The map's planes, from where the points are as the frame begins.
    let reach = FASTEST * frame.dt + material.thickness;
    for i in 0..n {
        let out = &mut state.planes[i * MAP_PLANES..(i + 1) * MAP_PLANES];
        match &frame.map {
            Some(map) if !setup.points[i].fixed => map_planes(state.pos[i], map, reach, material.thickness, out),
            _ => out.fill([0.0; 4]),
        }
    }
    // Its own cloth near each point, the same way.
    let own_reach = 2.0 * FASTEST * frame.dt + material.thickness;
    for i in 0..n {
        if setup.points[i].fixed {
            state.own[i] = [NONE; OWN];
        } else {
            let mut out = [NONE; OWN];
            own_near(&setup.points, &state.pos, i, own_reach, &mut out);
            state.own[i] = out;
        }
    }
    let shells = setup.shells_in(frame);
    let over = setup.lid_in(frame);
    let ends: Vec<[f32; 2]> = setup.shells.iter().map(Shell::ends).collect();
    let damp = (-material.damping * h).exp();
    let calm = 1.0 - (-material.calm * h).exp();
    let keep = (-material.memory * h).exp();
    let mut was = vec![Vec3::ZERO; n];
    let fade = PRESSED_FADE.powf(h * 60.0);
    let mut next = vec![Vec3::ZERO; n];
    for sub in 0..subs {
        let pose = |boundary: usize, k: usize| frame.poses[(sub + boundary) * slots + k];
        // Predict.
        was.clone_from(&state.pos);
        for (i, p) in setup.points.iter().enumerate() {
            next[i] = if p.fixed {
                waist(sub + 1, p.net).transform_point3(p.rest)
            } else {
                // Gravity, and as much of what the garment's make props
                // the point up by as the frame says.
                let fall = Vec3::new(0.0, -GRAVITY, 0.0);
                let prop = waist(sub + 1, p.net).transform_vector3(p.prop);
                // Its speed goes some of the way to that of the points
                // it is linked to.
                let (mut around, mut count) = (Vec3::ZERO, 0.0f32);
                for link in &setup.links[i * LINKS..(i + 1) * LINKS] {
                    if link.to != NONE {
                        around += state.vel[link.to as usize];
                        count += 1.0;
                    }
                }
                let mut own = state.vel[i];
                if count > 0.0 {
                    own += (around / count - own) * calm;
                }
                let v = (own + (fall + prop * frame.lift) * h) * damp;
                state.pos[i] + v * h
            };
        }
        // Solve.
        for (i, p) in setup.points.iter().enumerate() {
            if p.fixed {
                state.vel[i] = (next[i] - state.pos[i]) / h;
                state.pos[i] = next[i];
                continue;
            }
            let x0 = state.pos[i];
            let y = next[i];
            let light = |j: u32| if setup.points[j as usize].fixed { 0.0 } else { 1.0 };
            // 1. Lengths.
            let (mut sum, mut count) = (Vec3::ZERO, 0.0f32);
            let mut drawn = 1.0f32;
            for link in &setup.links[i * LINKS..(i + 1) * LINKS] {
                if link.to == NONE {
                    continue;
                }
                let d = y - next[link.to as usize];
                let len = d.length();
                if len < 1e-9 {
                    continue;
                }
                let c = len - link.rest;
                let w = light(link.to);
                drawn = drawn.max(len / link.rest);
                if c > 0.0 {
                    sum -= d * (c / (len * (1.0 + w + link.soft / (h * h))));
                } else {
                    // Pushed together it pushes back with its buckling
                    // load, and no further than to its length.
                    sum += d * ((link.buckle * h * h).min(-c / (1.0 + w)) / len);
                }
                count += 1.0;
            }
            let mut x = y;
            if count > 0.0 {
                x += sum / count;
            }
            // 2. Bends.
            let mut bend = Vec3::ZERO;
            for (slot, hinge) in setup.hinges[i * HINGES..(i + 1) * HINGES].iter().enumerate() {
                if hinge.a == NONE {
                    continue;
                }
                let (ya, yb) = (next[hinge.a as usize], next[hinge.b as usize]);
                let middle = slot < 2;
                let d = if middle {
                    y - (ya + yb) * 0.5
                } else {
                    ya - (y + yb) * 0.5
                };
                let len = d.length();
                if len < 1e-9 && hinge.axis[0] == NONE {
                    continue;
                }
                // Where the offset is to be: along the cloth's normal on
                // the side the fold was made on, or, as far as the normal
                // is not to be trusted and without an axis, where it is
                // now at the length it had.
                let mut aim = if len < 1e-9 {
                    Vec3::ZERO
                } else {
                    d * (hinge.rest.abs() / len)
                };
                if hinge.axis[0] != NONE {
                    let axis = hinge.axis.map(|k| next[k as usize]);
                    let (nrm, trust) = if middle {
                        hinge_normal(axis, ya, yb)
                    } else {
                        hinge_normal(axis, y, yb)
                    };
                    let nrm = if middle { nrm } else { nrm * hinge.side };
                    aim = aim * (1.0 - trust) + nrm * (hinge.rest * trust);
                }
                // What is left of it is taken off, whichever way it
                // points: along the cloth too, which keeps a column's
                // points apart where its links are pushed together.
                let d = d - aim;
                let len = d.length();
                if len < 1e-9 {
                    continue;
                }
                // Lightness times the gradient squared, summed: the
                // middle counts whole and each end a quarter.
                let weights = if middle {
                    1.0 + (light(hinge.a) + light(hinge.b)) * 0.25
                } else {
                    light(hinge.a) + (1.0 + light(hinge.b)) * 0.25
                };
                let soft = (hinge.soft / (h * h)).max(HINGE_LEAST);
                bend -= d * (if middle { 1.0 } else { -0.5 } / (weights + soft));
            }
            x += bend;
            // 3. The tether.
            if p.anchor != NONE {
                let top = next[p.anchor as usize];
                let d = x - top;
                let len = d.length();
                if len > p.tether {
                    x = top + d * (p.tether / len);
                }
            }
            // What stands by itself goes back to where it rests.
            if material.memory > 0.0 {
                let home = waist(sub + 1, p.net).transform_point3(p.rest);
                x = home + (x - home) * keep;
            }
            // 4. Contact: the lid, which gives way to all else.
            let mut lid = Plane::default();
            if let Some((s, k)) = &over {
                let (from, to) = (pose(0, *k), pose(1, *k));
                let scale = to.x_axis.truncate().length();
                let l = from.inverse().transform_point3(x0);
                if let Some((on, dir, dist, r)) = on_shell(s, [0.0; 2], l) {
                    let most = (r * scale - p.gap_out + p.over).max(0.0);
                    let began = dist * scale - most;
                    if (-NEAR..LID_REACH).contains(&began) {
                        // Under it slowly, as out of a limb.
                        lid.n = -to.transform_vector3(dir).normalize_or_zero();
                        lid.d = to.transform_point3(on).dot(lid.n) - most - (began - LEAVE * h).max(0.0);
                        lid.moved = to.transform_point3(l) - x0;
                    }
                }
            }
            // The planes of the body near the point.
            let up = above(&setup.points, i as u32);
            let hung = waist(sub, p.net).transform_point3(p.rest);
            let off = STAND_OFF * (((x0 - hung).length() - BENT[0]) / (BENT[1] - BENT[0])).clamp(0.0, 1.0);
            let mut body = [Plane::default(); BODY_PLANES];
            let mut bodies = 0;
            for (k, s) in shells.iter().enumerate() {
                if bodies == BODY_PLANES || (s.outside && !frame.arms) {
                    continue;
                }
                let (from, to) = (pose(0, k), pose(1, k));
                let scale = to.x_axis.truncate().length();
                let l = from.inverse().transform_point3(x0);
                let reach = (p.gap + NEAR) / scale;
                if let Some(b) = beside(s, l).filter(|_| frame.room > 0.0) {
                    let at = to.transform_point3(l);
                    if let Some(low) = b.under((p.allow + RIM) / scale, reach, frame.room) {
                        let n = to.transform_vector3(s.a - s.b).normalize_or_zero();
                        body[bodies] = Plane {
                            n,
                            d: to.transform_point3(s.b.lerp(s.a, frame.room)).dot(n) + p.gap
                                - (p.gap - low * scale - LEAVE * h).max(0.0),
                            moved: at - x0,
                            pushed: 0.0,
                        };
                        bodies += 1;
                        if bodies == BODY_PLANES {
                            continue;
                        }
                    }
                    if b.past(reach) {
                        // In no faster than the sides push it out.
                        let n = to.transform_vector3(b.out).normalize_or_zero();
                        body[bodies] = Plane {
                            n,
                            d: at.dot(n) + b.inside.min(0.0) * scale - LEAVE * h,
                            moved: at - x0,
                            pushed: 0.0,
                        };
                        bodies += 1;
                        continue;
                    }
                }
                let Some((on, dir, dist, r)) = on_shell(s, ends[k], l) else {
                    continue;
                };
                let gap = if s.outside { p.gap_out } else { p.gap - p.allow };
                let mut skin = r * scale + gap;
                if !s.outside {
                    skin += (dist * scale - skin + EASE * h).clamp(0.0, off);
                }
                let began = skin - dist * scale;
                if began < -NEAR {
                    continue;
                }
                let moved = to.transform_point3(l) - x0;
                let mut plane = Plane {
                    n: to.transform_vector3(dir).normalize_or_zero(),
                    d: 0.0,
                    moved,
                    pushed: 0.0,
                };
                plane.d = to.transform_point3(on).dot(plane.n) + skin;
                if !s.outside {
                    // What began the substep inside a limb comes out
                    // slowly: a point deep in it is not put on its skin
                    // at once.
                    plane.d -= (began - LEAVE * h).max(0.0);
                    // A limb that came between the point and the one it
                    // hangs from is left towards that one, whichever
                    // side the point is nearer: back the way it came.
                    if up != NONE {
                        let lu = from.inverse().transform_point3(was[up as usize]);
                        if let Some((_, way, far, _)) = on_shell(s, ends[k], lu) {
                            if ((l - on) + way * far).length() < ACROSS * r {
                                plane.n = to.transform_vector3(way).normalize_or_zero();
                                plane.d = (to.transform_point3(on).dot(plane.n) + skin)
                                    .min(to.transform_point3(l).dot(plane.n) + LEAVE * h);
                            }
                        }
                    }
                }
                if s.outside && began > 0.0 {
                    // Inside an arm or a hand the cloth leaves it
                    // towards the body: it is under a hand on a lap. No
                    // further than there is room to the skin.
                    let mut best = (f32::MAX, Vec3::ZERO);
                    for (j, t) in shells.iter().enumerate() {
                        if t.outside {
                            continue;
                        }
                        let at = pose(0, j);
                        let lt = at.inverse().transform_point3(x0);
                        let axis = t.b - t.a;
                        let along = ((lt - t.a).dot(axis) / axis.length_squared().max(1e-12)).clamp(0.0, 1.0);
                        let off = lt - (t.a + axis * along);
                        let far = off.length();
                        if far < 1e-6 {
                            continue;
                        }
                        let thick = radius(&t.radii, t.stations, along, off.dot(t.e2).atan2(off.dot(t.e1)));
                        let clear = (far - thick) * at.x_axis.truncate().length();
                        if clear < best.0 {
                            best = (clear, at.transform_vector3(-off).normalize_or_zero());
                        }
                    }
                    if best.0 < f32::MAX {
                        let way = best.1;
                        let off = from.transform_vector3(l - on);
                        let along = off.dot(way);
                        let out = -along + (along * along + skin * skin - off.length_squared()).max(0.0).sqrt();
                        let out = out.min((best.0 - p.gap).max(0.0));
                        plane.n = way;
                        plane.d = (x0 + way * out + moved).dot(way);
                    }
                }
                body[bodies] = plane;
                bodies += 1;
            }
            // Its own cloth: each cell found near it when the frame
            // began, where the cell is as the substep begins and on the
            // side of it the point is on then. Where the cell will be is
            // not known before its own corners are solved, and a guess
            // that leaves out what holds them up lets cloth sink into
            // cloth that lies on something. Both give way, so the point
            // goes half of it: back to where it was, and slowly out.
            for &id in &state.own[i] {
                if id == NONE || bodies == BODY_PLANES {
                    continue;
                }
                let [a0, b0, c0] = corners(&setup.points, id).map(|k| was[k as usize]);
                let n0 = (b0 - a0).cross(c0 - a0).normalize_or_zero();
                let height = (x0 - a0).dot(n0);
                // Over the cell itself, not past its edge.
                let off = x0 - closest(x0, a0, b0, c0);
                if n0 == Vec3::ZERO
                    || height == 0.0
                    || height.abs() > material.thickness + OWN_NEAR
                    || (off - n0 * height).length() > material.thickness
                {
                    continue;
                }
                let nrm = n0 * height.signum();
                let deep = material.thickness - (x - a0).dot(nrm);
                if deep > 0.0 {
                    body[bodies] = Plane {
                        n: nrm,
                        d: x.dot(nrm) + (deep * 0.5).min((height.abs() - (x - a0).dot(nrm)).max(0.0) + PART_OWN * h),
                        moved: Vec3::ZERO,
                        pushed: 0.0,
                    };
                    bodies += 1;
                }
            }
            // What cannot give way: the floor and the map.
            let mut ground = [Plane::default(); MAP_PLANES + 1];
            let mut grounds = 0;
            let along = |n: Vec3| (frame.along - n * frame.along.dot(n)) * h;
            if let Some((at, up)) = frame.floor {
                let d = at.dot(up) + p.gap;
                ground[grounds] = Plane {
                    n: up,
                    d,
                    moved: along(up),
                    ..Default::default()
                };
                grounds += 1;
            }
            for plane in &state.planes[i * MAP_PLANES..(i + 1) * MAP_PLANES] {
                let nrm = Vec3::new(plane[0], plane[1], plane[2]);
                if nrm == Vec3::ZERO {
                    continue;
                }
                let d = plane[3] + p.gap;
                ground[grounds] = Plane {
                    n: nrm,
                    d,
                    moved: along(nrm),
                    ..Default::default()
                };
                grounds += 1;
            }
            // Two rounds: the body's planes averaged, then the ground's.
            // Each plane counts by how deep the point is behind it, so
            // that one it barely touches does not halve the others.
            // Pinched between two of the body's, the point is let go as
            // its links are drawn out.
            let mut hold = 1.0;
            if drawn > LET_GO[0] {
                let over = |plane: &Plane| x.dot(plane.n) - plane.d;
                let near = body[..bodies].iter().filter(|p| over(p) < material.thickness);
                let deepest = near.clone().min_by(|a, b| over(a).total_cmp(&over(b)));
                if deepest.is_some_and(|d| near.clone().any(|p| p.n.dot(d.n) < PINCHED)) {
                    hold = ((LET_GO[1] - drawn) / (LET_GO[1] - LET_GO[0])).clamp(0.0, 1.0);
                }
            }
            let free = x;
            for _ in 0..2 {
                let c = x.dot(lid.n) - lid.d;
                if c < 0.0 {
                    x -= lid.n * c;
                    lid.pushed -= c;
                }
                for (set, hold) in [(&mut body[..bodies], hold), (&mut ground[..grounds], 1.0)] {
                    let (mut sum, mut count) = (Vec3::ZERO, 0.0f32);
                    for plane in set.iter() {
                        let c = x.dot(plane.n) - plane.d;
                        if c < 0.0 {
                            sum += plane.n * (c * c);
                            count -= c;
                        }
                    }
                    if count > 0.0 {
                        for plane in set.iter_mut() {
                            let c = x.dot(plane.n) - plane.d;
                            if c < 0.0 {
                                plane.pushed += c * c / count;
                            }
                        }
                        x += sum / count * hold;
                    }
                }
            }
            let push = x - free;
            // 5. Friction, against each thing that pushed.
            let (mut rub, mut rubs, mut carried) = (Vec3::ZERO, 0.0f32, Vec3::ZERO);
            let (mut first, mut sides) = (None, false);
            for plane in body[..bodies].iter().chain(&ground[..grounds]).chain([&lid]) {
                if plane.pushed <= 0.0 {
                    continue;
                }
                sides |= first.get_or_insert(plane.n).dot(plane.n) < SIDES;
                rubs += plane.pushed;
                carried += plane.moved * plane.pushed;
                let slid = x - x0 - plane.moved;
                let across = slid - plane.n * slid.dot(plane.n);
                let far = across.length();
                if far < 1e-9 {
                    continue;
                }
                // Each by its share of the pushing.
                if far < material.friction[0] * plane.pushed {
                    rub -= across * plane.pushed;
                } else {
                    rub -= across * ((material.friction[1] * plane.pushed / far).min(1.0) * plane.pushed);
                }
            }
            if rubs > 0.0 {
                x += rub / rubs;
            }
            // The speed is what the point moved by (PBD), but being
            // pushed gives it no speed of its own: the way the contacts
            // moved it, it ends no faster than what pushed it goes, or
            // than it went that way before (Mueller et al. 2020,
            // "Detailed Rigid Body Simulation with Extended Position
            // Based Dynamics", the contact's speed after the solve with
            // no bounce). So a point put out of what it was in does not
            // fly off, and one held where two things press on it that
            // cannot both have their way lies still.
            let mut v = (x - x0) / h;
            let far = push.length();
            if rubs > 0.0 && far > PUSH_LEAST {
                let way = push / far;
                let base = carried / (rubs * h);
                let away = (v - base).dot(way);
                if away > 0.0 {
                    let before = ((y - x0) / h - base).dot(way);
                    v -= way * (away - before.clamp(0.0, away));
                }
            }
            // What is held from more than one side keeps to it.
            if sides {
                let base = carried / (rubs * h);
                let slip = v - base;
                let part = (slip.length() / REST).min(1.0);
                v = base + slip * (part * part * (3.0 - 2.0 * part));
            }
            let speed = v.length();
            if speed > FASTEST {
                v *= FASTEST / speed;
            }
            state.vel[i] = v;
            state.pos[i] = x;
            state.pressed[i] = if rubs > 0.0 { 1.0 } else { state.pressed[i] * fade };
        }
    }
}

/// A character's cloth for the renderer: what it is and the frames the
/// physics made that the GPU has not run yet.
#[derive(Debug)]
pub struct Live {
    pub setup: Setup,
    pub pending: Mutex<Vec<Frame>>,
}

impl Live {
    /// Takes the frames that wait.
    pub fn take(&self) -> Vec<Frame> {
        std::mem::take(&mut *self.pending.lock().unwrap_or_else(std::sync::PoisonError::into_inner))
    }

    fn push(&self, frame: Frame) {
        self.pending
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner)
            .push(frame);
    }
}

/// A mesh's place on a character's cloth, for the renderer to put its
/// bound vertices on the nets after skinning.
#[derive(Debug, Clone)]
pub struct Dress {
    pub live: Arc<Live>,
    /// Which of `Setup::bindings`.
    pub binding: usize,
}

/// The poses of a frame of `substeps` in which every slot goes from
/// `from` to `to`.
fn poses(from: &[Mat4], to: &[Mat4], substeps: u32) -> Vec<Mat4> {
    let ways: Vec<Passage> = from.iter().zip(to).map(|(a, b)| Passage::new(a, b)).collect();
    let mut out = Vec::with_capacity((substeps as usize + 1) * to.len());
    for k in 0..substeps {
        let f = k as f32 / substeps as f32;
        out.extend(ways.iter().map(|w| w.at(f)));
    }
    out.extend(from.iter().zip(to).map(|(_, b)| *b));
    out
}

/// How many whole substeps of `SUBSTEP_TIME` the time owed and `dt`
/// more make, and what is left is owed on. Every substep stands for the
/// same time whatever the frame's: how stiff a link or a hinge is after
/// one round depends on the substep's length, so with frames cut into
/// substeps of their own length cloth at rest took a new shape with
/// every frame of another length and never lay still in an app whose
/// frames are uneven. A frame too long for `MOST_SUBSTEPS` loses the
/// rest of its time.
pub fn whole_substeps(owed: &mut f32, dt: f32) -> u32 {
    *owed += dt.max(0.0);
    let whole = (*owed / SUBSTEP_TIME + 1e-3).floor() as u32;
    if whole > MOST_SUBSTEPS {
        *owed = 0.0;
        return MOST_SUBSTEPS;
    }
    *owed = (*owed - whole as f32 * SUBSTEP_TIME).max(0.0);
    whole
}

/// How many substeps a frame of `dt` seconds is cut into.
pub fn substeps(dt: f32) -> u32 {
    ((dt / SUBSTEP_TIME).ceil() as u32).clamp(1, MOST_SUBSTEPS)
}

/// How a character is moved through the scene, and how much of that its
/// cloth feels.
#[derive(Debug, Clone, Copy, Default)]
struct Moved {
    /// Where it was at the frame before.
    was: Option<(Vec3, Quat)>,
    /// The speed and the turning that the cloth feels.
    speed: Vec3,
    turn: Vec3,
}

impl Moved {
    /// The character is at `now` after `dt` seconds. What carries the
    /// cloth and the body around it before the frame, so that from there
    /// to `now` is the way that is felt. None where all of it is.
    fn go(&mut self, now: Mat4, dt: f32) -> Option<Mat4> {
        let (rot, pos) = (turn(&now), now.w_axis.truncate());
        let (from, turned) = self.was.replace((pos, rot))?;
        let speed = (pos - from) / dt;
        let mut way = rot * turned.inverse();
        if way.w < 0.0 {
            way = -way;
        }
        let turn = way.to_scaled_axis() / dt;
        self.speed += (speed - self.speed).clamp_length_max(PULL * dt);
        self.turn += (turn - self.turn).clamp_length_max(PULL_TURN * dt);
        if (speed - self.speed).length() < 1e-3 && (turn - self.turn).length() < 1e-3 {
            return None;
        }
        let start =
            Mat4::from_rotation_translation(Quat::from_scaled_axis(-self.turn * dt) * rot, pos - self.speed * dt);
        Some(start * Mat4::from_rotation_translation(turned, from).inverse())
    }
}

/// Makes the solver's frames from the character as the game poses it.
#[derive(Debug)]
pub struct Drape {
    pub live: Arc<Live>,
    /// The node each slot follows.
    nodes: Vec<usize>,
    /// Where each slot was fitted, in the space of the first waist.
    rest: Vec<Mat4>,
    /// Where each slot was at the frame before, in the world.
    was: Vec<Mat4>,
    /// The character's top node, and how it is moved.
    top: usize,
    moved: Moved,
    /// The shells' middles at the frame before, in the first waist's
    /// space.
    middles: Vec<Vec3>,
    /// How far the cloth reaches from its waists.
    reach: f32,
    ready: bool,
    nearby: Nearby,
    map: Option<(usize, Arc<Vec<[Vec3; 3]>>)>,
    /// The fastest a shell's middle went in a frame so far, in metres.
    pub fastest: f32,
    /// Per link whether it is a diagonal, and per hinge how long its two
    /// links are at rest (their mean) and which way they run: what
    /// `set_material` needs.
    ways: Vec<Way>,
    spans: Vec<(f32, Way)>,
    /// The way gravity pulls where the cloth was made, in the first
    /// waist's space.
    down: Vec3,
    /// Time that passed and no substep stood for yet.
    owed: f32,
    /// The skin the shells follow, and their thicknesses as they were
    /// fitted and at the frame before.
    skin: Option<Skin>,
    /// What is worn over the cloth.
    lid: Option<Lid>,
    fitted: Arc<[f32]>,
    radii: Arc<[f32]>,
    /// As `Frame::room`.
    room: f32,
}

/// How many rows of a net of `cols` by `rows` points resting at `rest`
/// are above the point `at` of the body, `up` being the way up there.
fn held_rows(rest: &[Vec3], cols: usize, rows: usize, at: Vec3, up: Vec3) -> usize {
    (0..rows)
        .take_while(|&r| rest[r * cols..(r + 1) * cols].iter().all(|p| (*p - at).dot(up) >= 0.0))
        .count()
        .clamp(1, rows.saturating_sub(2).max(1))
}

/// What the garment's make props each point of a column up by, the
/// column hanging from a fixed point through `rest` (the fixed one
/// first) and `down` being the way gravity pulls where the garment was
/// made. A skirt in the game's files is not the shape its cloth would
/// fall into: it flares and puffs as its pleats, gathers and underskirts
/// would hold it, which are not in the files. They are taken to carry
/// the part of each point's weight that is across the cloth where the
/// point hangs and to leave the part along it: with its prop a point is
/// pulled along the link it hangs by, by g x cos of the link's lean. A
/// straight column so swings about the way it was made to hang as a
/// pendulum does about straight down, and cloth made to hang straight
/// down is propped by nothing. A column with a bend hangs a little
/// straighter than made: each link goes the way of the pulls below it.
/// (Holding the bends too takes the pull of a string under the weight
/// below, many times g at the hips: a panel that a pose slackened was
/// thrown out by it.) The prop turns with the waist while gravity does
/// not. An approximation, Renkatsu's own.
fn props(rest: &[Vec3], down: Vec3) -> Vec<Vec3> {
    (0..rest.len())
        .map(|k| {
            if k == 0 {
                return Vec3::ZERO;
            }
            let along = (rest[k] - rest[k - 1]).normalize_or_zero();
            (along * along.dot(down).max(HANG_LEAST) - down) * GRAVITY
        })
        .collect()
}

/// A link's compliance and buckling load in `material`.
fn link_of(material: &Material, rest: f32, way: Way) -> (f32, f32) {
    // A diagonal stands for the shear of half a cell.
    let soft = if way == Way::Diagonal {
        material.weight * rest * rest * 0.5 / material.shear
    } else {
        0.0
    };
    // Euler's load of a strip as long as the link, per its weight.
    let buckle = std::f32::consts::PI.powi(2) * GRAVITY * material.along(way).powi(3) / rest.max(1e-4).powi(3);
    (soft, buckle)
}

/// A hinge's compliance in `material`: for links of length L in cloth of
/// bending length c, stiffness 4 B / L^3 per width on the middle's
/// offset h (h = L x angle / 2, energy B angle^2 / 2L), B = weight x g x
/// c^3, over a point's mass weight x L per width.
fn hinge_soft(material: &Material, span: f32, way: Way) -> f32 {
    span.powi(4) / (4.0 * GRAVITY * material.along(way).powi(3))
}

impl Clone for Drape {
    /// A copy is another character's cloth: it has its own frames and
    /// starts again.
    fn clone(&self) -> Self {
        Drape {
            live: Arc::new(Live {
                setup: self.live.setup.clone(),
                pending: Mutex::default(),
            }),
            nodes: self.nodes.clone(),
            rest: self.rest.clone(),
            was: Vec::new(),
            top: self.top,
            moved: Moved::default(),
            middles: Vec::new(),
            reach: self.reach,
            ready: false,
            nearby: Nearby::default(),
            map: None,
            fastest: 0.0,
            ways: self.ways.clone(),
            down: self.down,
            owed: 0.0,
            spans: self.spans.clone(),
            skin: self.skin.clone(),
            lid: self.lid.clone(),
            fitted: self.fitted.clone(),
            radii: self.fitted.clone(),
            room: 0.0,
        }
    }
}

impl Drape {
    /// Makes the cloth of `material` and starts it again.
    pub(super) fn set_material(&mut self, material: Material) {
        let mut setup = self.live.setup.clone();
        setup.material = material;
        for (link, &way) in setup.links.iter_mut().zip(&self.ways) {
            if link.to != NONE {
                (link.soft, link.buckle) = link_of(&material, link.rest, way);
            }
        }
        for (hinge, &(span, way)) in setup.hinges.iter_mut().zip(&self.spans) {
            hinge.soft = hinge_soft(&material, span, way);
        }
        self.live = Arc::new(Live {
            setup,
            pending: Mutex::default(),
        });
        self.ready = false;
    }

    /// The cloth of `nets` among `shells`, with the body as it was
    /// fitted: call in the pose both were made in. None without nets.
    pub(super) fn build(
        scene: &Scene,
        nets: &[Net],
        shells: &[Shell],
        bindings: &Arc<Vec<Binding>>,
        skin: Option<Skin>,
        material: Material,
    ) -> Option<Drape> {
        if nets.is_empty() {
            return None;
        }
        let fitted: Vec<_> = shells.iter().map(|s| s.in_world(&world(scene, s.node))).collect();
        // How high a thigh reaches when it is raised level: the hip
        // joint and the thigh's thickness there above it, up being the
        // way the pelvis stands. The pelvis is the shell that is open at
        // both ends, a thigh one that starts `HIP` of its length below
        // its own node.
        let hips = shells
            .iter()
            .find(|s| !s.outside && s.caps == [false, false])
            .and_then(|pelvis| {
                let up = world(scene, pelvis.node)
                    .transform_vector3(pelvis.b - pelvis.a)
                    .normalize_or_zero();
                shells
                    .iter()
                    .filter(|s| !s.outside && s.caps == [true, true] && s.a.length() > 1e-4)
                    .map(|s| {
                        let m = world(scene, s.node);
                        m.w_axis.truncate() + up * (s.ends()[0] * m.x_axis.truncate().length())
                    })
                    .max_by(|a, b| a.dot(up).total_cmp(&b.dot(up)))
                    .map(|top| (top, up))
            });
        let (mut points, mut links, mut hinges, mut parts) = (Vec::new(), Vec::new(), Vec::new(), Vec::new());
        let (mut link_ways, mut spans) = (Vec::new(), Vec::new());
        for (k, net) in nets.iter().enumerate() {
            let part = net.part();
            let first = points.len();
            let (cols, rows) = (part.cols, part.rows);
            let count = cols * rows;
            let at = |c: usize, r: usize| r * cols + (c % cols);
            let none = |i: usize| part.open.get(i).is_some_and(|o| o & super::net::OPEN_POINT != 0);
            let joined = |i: usize| part.open.get(i).is_none_or(|o| o & super::net::OPEN_ROUND == 0);
            // The rows fixed to the body: those a raised thigh does not
            // reach. There a skirt lies on the body, and only what is
            // below hangs (the user's Unity demos fix theirs down to the
            // widest part of the hips, which is lower: a thigh that comes
            // up goes through rows fixed there). The waist's own row
            // always, and never the two lowest.
            let held = hips.map_or(part.fixed, |(at, up)| held_rows(part.rest, cols, rows, at, up));
            let fixed = |i: usize| i < held * cols || none(i);
            let cell = |i: usize| {
                let (c, r) = (i % cols, i / cols);
                r + 1 < rows
                    && joined(i)
                    && joined(i + cols)
                    && ![i, at(c + 1, r), i + cols, at(c + 1, r + 1)].into_iter().any(none)
            };
            // How far down its column each point is from the fixed top.
            let mut tether = vec![0.0f32; count];
            for i in held * cols..count {
                tether[i] = tether[i - cols] + (part.rest[i] - part.rest[i - cols]).length();
            }
            for (i, &tether) in tether.iter().enumerate() {
                let c = i % cols;
                let (round, down, turn) = super::net::beside(i, cols, rows, part.open, part.span);
                let rest_world = part.rest[i];
                let allow = fitted
                    .iter()
                    .filter(|s| !s.outside)
                    .map(|s| s.depth(rest_world, part.gap[i]))
                    .fold(0.0, f32::max);
                points.push(Point {
                    rest: part.rest_on_waist[i],
                    net: k as u32,
                    fixed: fixed(i),
                    gap: part.gap[i],
                    gap_out: part.gap_out[i],
                    allow,
                    over: 0.0,
                    anchor: if fixed(i) {
                        NONE
                    } else {
                        (first + at(c, held - 1)) as u32
                    },
                    tether,
                    inner: (material.thickness - part.gap[i]) * part.outward,
                    outer: (part.gap_out[i] - material.thickness) * part.outward,
                    around: [round[0], round[1], down[0], down[1]].map(|j| (first + j) as u32),
                    turn,
                    grid: [first as u32, cols as u32, rows as u32],
                    near: super::net::next_to(i, cols, rows, part.open).map(|j| (first + j) as u32),
                    cell: cell(i),
                    prop: Vec3::ZERO,
                });
            }
            // How each column was made to hang, the wearer standing as
            // the body was fitted.
            let down = world(scene, part.waist)
                .inverse()
                .transform_vector3(Vec3::NEG_Y)
                .normalize_or_zero();
            for c in 0..cols {
                let column: Vec<Vec3> = (held - 1..rows).map(|r| part.rest_on_waist[at(c, r)]).collect();
                for (r, prop) in (held - 1..rows).zip(props(&column, down)) {
                    if !fixed(at(c, r)) {
                        points[first + at(c, r)].prop = prop;
                    }
                }
            }
            // The links of each point.
            let mut mine = vec![
                Link {
                    to: NONE,
                    rest: 0.0,
                    soft: 0.0,
                    buckle: 0.0
                };
                count * LINKS
            ];
            let mut ways = vec![Way::Round; count * LINKS];
            for &(a, b, kind) in part.links {
                let (a, b) = (a as usize, b as usize);
                if fixed(a) && fixed(b) {
                    continue;
                }
                let rest = (part.rest[a] - part.rest[b]).length();
                let way = match kind {
                    super::net::DIAGONAL => Way::Diagonal,
                    _ if a % cols == b % cols => Way::Down,
                    _ => Way::Round,
                };
                let (soft, buckle) = link_of(&material, rest, way);
                for (from, to) in [(a, b), (b, a)] {
                    let slots = &mut mine[from * LINKS..(from + 1) * LINKS];
                    if let Some(k) = slots.iter().position(|l| l.to == NONE) {
                        slots[k] = Link {
                            to: (first + to) as u32,
                            rest,
                            soft,
                            buckle,
                        };
                        ways[from * LINKS + k] = way;
                    }
                }
            }
            link_ways.extend(ways);
            links.extend(mine);
            // The hinges: each bend of the net at its middle point and at
            // its two ends.
            let mut mine = vec![Hinge::NONE; count * HINGES];
            let mut span = vec![(0.0f32, Way::Round); count * HINGES];
            for bend in part.bends {
                let [a, b] = bend.ends.map(|e| e as usize);
                let m = bend.at as usize;
                if fixed(a) && fixed(b) && fixed(m) {
                    continue;
                }
                let (pa, pm, pb) = (part.rest[a], part.rest[m], part.rest[b]);
                // The fold the garment was made with here, with its side.
                let (nrm, trust) = hinge_normal(bend.axis.map(|k| part.rest[k as usize]), pa, pb);
                let (rest, axis) = if nrm == Vec3::ZERO || trust < 1.0 {
                    ((pm - (pa + pb) * 0.5).length(), [NONE; 2])
                } else {
                    ((pm - (pa + pb) * 0.5).dot(nrm), bend.axis.map(|k| first as u32 + k))
                };
                let len = ((pm - pa).length() + (pm - pb).length()) * 0.5;
                let way = if bend.round { Way::Round } else { Way::Down };
                let soft = hinge_soft(&material, len, way);
                let hinge = |a: usize, b: usize, side: f32| Hinge {
                    a: (first + a) as u32,
                    b: (first + b) as u32,
                    rest,
                    soft,
                    axis,
                    side,
                };
                let mut put = |at: usize, range: std::ops::Range<usize>, hinge: Hinge| {
                    if let Some(k) = range.clone().find(|&k| mine[at * HINGES + k].a == NONE) {
                        mine[at * HINGES + k] = hinge;
                        span[at * HINGES + k] = (len, way);
                    }
                };
                put(m, 0..2, hinge(a, b, 1.0));
                put(a, 2..HINGES, hinge(m, b, 1.0));
                put(b, 2..HINGES, hinge(m, a, -1.0));
            }
            hinges.extend(mine);
            spans.extend(span);
            parts.push(Part {
                first,
                cols,
                rows,
                fixed: held,
                open: part.open.to_vec(),
            });
        }
        let nodes: Vec<usize> = shells
            .iter()
            .map(|s| s.node)
            .chain(nets.iter().map(|n| n.part().waist))
            .collect();
        let back = world(scene, nodes[shells.len()]).inverse();
        let rest: Vec<Mat4> = nodes.iter().map(|&n| back * world(scene, n)).collect();
        let reach = points.iter().map(|p: &Point| p.rest.length()).fold(0.0, f32::max);
        let mut top = nodes[shells.len()];
        while let Some(over) = scene.nodes[top].parent {
            top = over;
        }
        // What is worn over the skirts, and how far their cloth rests
        // outside it.
        let cloth: Vec<[Vec3; 3]> = nets.iter().flat_map(Net::resting_cloth).collect();
        let lid = Lid::find(scene, shells, &cloth, &|r| bindings.iter().any(|b| b.renderer == r));
        let mut over = Vec::new();
        if let Some(lid) = &lid {
            let places = nets.iter().flat_map(|n| n.part().rest.iter().copied());
            let gaps: Vec<f32> = points.iter().map(|p| p.gap_out).collect();
            for (p, over) in points.iter_mut().zip(lid.outside(scene, places.zip(gaps))) {
                p.over = over;
            }
            over = bindings
                .iter()
                .map(|b| lid.outside(scene, super::net::resting(nets, b).into_iter().map(|p| (p, VERTEX_GAP))))
                .collect();
        }
        let fitted: Arc<[f32]> = shells
            .iter()
            .chain(lid.as_ref().map(|l| &l.shell))
            .flat_map(|s| s.radii.iter().copied())
            .collect();
        Some(Drape {
            skin,
            radii: fitted.clone(),
            fitted,
            live: Arc::new(Live {
                setup: Setup {
                    material,
                    points,
                    links,
                    hinges,
                    shells: shells.to_vec(),
                    lid: lid.as_ref().map(|l| (l.shell.clone(), l.slot)),
                    over: Arc::new(over),
                    nets: parts,
                    bindings: bindings.clone(),
                },
                pending: Mutex::default(),
            }),
            lid,
            was: Vec::new(),
            top,
            moved: Moved::default(),
            middles: Vec::new(),
            nodes,
            rest,
            reach,
            ready: false,
            nearby: Nearby::default(),
            map: None,
            fastest: 0.0,
            ways: link_ways,
            spans,
            down: back.transform_vector3(Vec3::Y).normalize_or_zero() * -1.0,
            owed: 0.0,
            room: 0.0,
        })
    }

    /// The middle of the opening under the hips, with the slots at `now`.
    fn opening(&self, now: &[Mat4]) -> Option<Vec3> {
        let mut shells = self.live.setup.shells.iter().zip(now);
        let (s, m) = shells.find(|(s, _)| !s.outside && !s.caps[0])?;
        Some(m.transform_point3(s.a))
    }

    /// The box the map matters in with the waists at `waists`: around the
    /// cloth, and as far down from `opening` as `ROOM` looks.
    fn around<'a>(&self, waists: impl Iterator<Item = &'a Mat4>, opening: Option<Vec3>) -> (Vec3, Vec3) {
        let reach = Vec3::splat(self.reach + MAP_MARGIN);
        let (mut lo, mut hi) = (Vec3::splat(f32::MAX), Vec3::splat(f32::MIN));
        for m in waists {
            lo = lo.min(m.w_axis.truncate() - reach);
            hi = hi.max(m.w_axis.truncate() + reach);
        }
        if let Some(at) = opening {
            lo = lo.min(at - Vec3::Y * ROOM[1]);
            hi = hi.max(at);
        }
        (lo, hi)
    }

    /// How much of `opening` is to be closed, by how far below it the
    /// ground is.
    fn room_below(&self, opening: Vec3, floor: Option<(Vec3, Vec3)>) -> f32 {
        let floor = floor.map(|(at, up)| (opening - at).dot(up));
        let map = self.nearby.surfaces.below(opening, ROOM[1]);
        let below = floor.into_iter().chain(map).fold(ROOM[1], f32::min);
        let t = ((below - ROOM[0]) / (ROOM[1] - ROOM[0])).clamp(0.0, 1.0);
        t * t * (3.0 - 2.0 * t)
    }

    /// Whether it has made a frame since it last started.
    pub(super) fn ready(&self) -> bool {
        self.ready
    }

    /// Starts the cloth again in the pose the body is in at the next
    /// frame.
    pub(super) fn reset(&mut self) {
        self.ready = false;
    }

    /// Moves the cloth with the character.
    pub(super) fn carry(&mut self, moved: Mat4) {
        if !self.ready {
            return;
        }
        for m in &mut self.was {
            *m = moved * *m;
        }
        self.moved = Moved::default();
        // At once, not with the next frame: the character may be drawn
        // in its new place before anything runs again.
        self.live.push(Frame {
            dt: 0.0,
            substeps: 0,
            poses: poses(&self.was, &self.was, 0),
            radii: Some(self.radii.clone()),
            begin: Begin::Carry(moved),
            arms: false,
            lid: self.lid.is_some(),
            floor: None,
            map: None,
            lift: 0.0,
            along: Vec3::ZERO,
            room: 0.0,
        });
    }

    /// One frame of `dt` seconds, after the game posed the body.
    /// `active` false leaves the skirts as the game's chains put them.
    pub(super) fn step(
        &mut self,
        scene: &Scene,
        active: bool,
        floor: Option<(Vec3, Vec3)>,
        obstacles: Option<&Arc<Obstacles>>,
        dt: f32,
    ) {
        if !active {
            self.ready = false;
            return;
        }
        let live = self.live.clone();
        let shells = live.setup.shells.len();
        let now: Vec<Mat4> = self.nodes.iter().map(|&n| world(scene, n)).collect();
        let waist = now[shells];
        // The body's thicknesses, then the lid's.
        let thickest = self.fitted.len() - self.lid.as_ref().map_or(0, |l| l.shell.radii.len());
        let mut radii = match &mut self.skin {
            Some(skin) => skin.measure(scene),
            None => self.fitted[..thickest].into(),
        };
        let mut covered = false;
        if let Some(lid) = &mut self.lid {
            let mut first = 0;
            let body: Vec<_> = live
                .setup
                .shells
                .iter()
                .zip(&now)
                .map(|(s, m)| {
                    let radii = radii[first..first + s.radii.len()].into();
                    first += s.radii.len();
                    Shell { radii, ..s.clone() }.in_world(m)
                })
                .collect();
            // Taken off, it stays as it was for when it is put on again.
            let table = lid.measure(scene, &body);
            covered = table.is_some();
            let table = table.unwrap_or_else(|| self.radii[thickest..].to_vec());
            radii = radii.iter().copied().chain(table).collect();
        }
        // The garment's make holds its shape for a wearer who is
        // upright, and less the more she leans: lying, cloth falls as
        // cloth.
        let upright = waist.transform_vector3(self.down).normalize_or_zero().dot(Vec3::NEG_Y);
        let lift = live.setup.material.lift * upright.clamp(0.0, 1.0);
        // A limb that jumped, as when a pose is put on at once, would go
        // through the cloth: it starts again.
        let back = waist.inverse();
        let middles: Vec<Vec3> = live
            .setup
            .shells
            .iter()
            .zip(&now)
            .map(|(s, m)| back.transform_point3(m.transform_point3((s.a + s.b) * 0.5)))
            .collect();
        let far = middles
            .iter()
            .zip(&self.middles)
            .map(|(p, b)| (*p - *b).length())
            .fold(0.0, f32::max);
        let jumped = middles.len() == self.middles.len() && far > JUMP;
        if self.ready && !jumped {
            self.fastest = self.fastest.max(far);
        }
        self.middles = middles;
        let opening = self.opening(&now);
        let (lo, hi) = self.around(now[shells..].iter(), opening);
        self.nearby.refresh(obstacles, lo, hi);
        let room = opening.map_or(0.0, |at| self.room_below(at, floor));
        let most = if self.ready && !jumped { ROOM_RATE * dt } else { 1.0 };
        self.room += (room - self.room).clamp(-most, most);
        if !self.ready || jumped {
            // The cloth begins as it rests on the waist with the body as
            // it was fitted around it, and the body is moved into its
            // pose over the warm-up: the legs take the cloth with them,
            // so that it ends on the right side of them whatever the
            // pose. In the air and without arms, each of which goes a
            // straight way here and would sweep the cloth along.
            // What waited to run is of no use any more.
            drop(live.take());
            let start: Vec<Mat4> = self.rest.iter().map(|m| waist * *m).collect();
            let subs = substeps(WARM_UP_STEP);
            let mut from = start.clone();
            for k in 1..=WARM_UP {
                let f = k as f32 / WARM_UP as f32;
                let to: Vec<Mat4> = start.iter().zip(&now).map(|(a, b)| between(a, b, f)).collect();
                live.push(Frame {
                    dt: WARM_UP_STEP,
                    substeps: subs,
                    poses: poses(&from, &to, subs),
                    radii: Some(thick(&self.fitted, &radii, f)),
                    begin: if k == 1 { Begin::Reset } else { Begin::Keep },
                    arms: false,
                    lid: covered,
                    floor: None,
                    map: None,
                    lift,
                    along: Vec3::ZERO,
                    room: self.room,
                });
                from = to;
            }
            self.was.clone_from(&now);
            self.radii = radii.clone();
            self.moved = Moved::default();
            self.ready = true;
            self.owed = 0.0;
        }
        if dt > 0.0 {
            // Until a whole substep is owed the body's way waits too.
            let subs = whole_substeps(&mut self.owed, dt);
            if subs == 0 {
                return;
            }
            // A long frame loses some of its time, not of the body's way.
            let real = dt;
            let dt = subs as f32 * SUBSTEP_TIME;
            let mut along = self.moved.go(world(scene, self.top), dt);
            if let Some(along) = along {
                self.was.iter_mut().for_each(|m| *m = along * *m);
            }
            // How far the fastest part of the body goes.
            let far = |was: &[Mat4]| -> f32 {
                let waists = was[shells..]
                    .iter()
                    .zip(&now[shells..])
                    .map(|(a, b)| (a.w_axis - b.w_axis).length());
                let ends = live
                    .setup
                    .shells
                    .iter()
                    .zip(was.iter().zip(&now))
                    .flat_map(|(s, (a, b))| {
                        [s.a, s.b].map(|p| (a.transform_point3(p) - b.transform_point3(p)).length())
                    });
                waists.chain(ends).fold(0.0, f32::max)
            };
            let mut taken = 0;
            if far(&self.was) > PUT * dt.max(real) {
                let stands = |m: &Mat4| Mat4::from_rotation_translation(turn(m), m.w_axis.truncate());
                let with = stands(&waist) * stands(&self.was[shells]).inverse();
                self.was.iter_mut().for_each(|m| *m = with * *m);
                along = Some(with * along.unwrap_or(Mat4::IDENTITY));
                taken = ((far(&self.was) / (TAKEN * WARM_UP_STEP)).ceil() as u32).min(WARM_UP);
            }
            let mut begin = along.map_or(Begin::Keep, Begin::Carry);
            let (lo, hi) = self.around(now[shells..].iter().chain(&self.was[shells..]), opening);
            self.nearby.refresh(obstacles, lo, hi);
            let from = Arc::as_ptr(&self.nearby.surfaces) as usize;
            if self.map.as_ref().is_none_or(|(of, _)| *of != from) {
                self.map = Some((from, Arc::new(self.nearby.surfaces.corners())));
            }
            let map = self.map.as_ref().map(|(_, m)| m.clone()).filter(|m| !m.is_empty());
            // Without arms, as in the warm-up, but where the cloth lies.
            for k in 1..=taken {
                let part = |k: u32| -> Vec<Mat4> {
                    let f = k as f32 / taken as f32;
                    self.was.iter().zip(&now).map(|(a, b)| between(a, b, f)).collect()
                };
                let subs = substeps(WARM_UP_STEP);
                live.push(Frame {
                    dt: WARM_UP_STEP,
                    substeps: subs,
                    poses: poses(&part(k - 1), &part(k), subs),
                    radii: Some(thick(&self.radii, &radii, k as f32 / taken as f32)),
                    begin: std::mem::replace(&mut begin, Begin::Keep),
                    arms: false,
                    lid: covered,
                    floor,
                    map: map.clone(),
                    lift,
                    along: Vec3::ZERO,
                    room: self.room,
                });
            }
            if taken > 0 {
                self.was.clone_from(&now);
                self.radii = radii.clone();
            }
            self.radii = eased(&self.radii, &radii, thickest, dt);
            live.push(Frame {
                dt,
                substeps: subs,
                poses: poses(&self.was, &now, subs),
                radii: Some(self.radii.clone()),
                begin,
                arms: true,
                lid: covered,
                floor,
                map,
                lift,
                along: self.moved.speed,
                room: self.room,
            });
        }
        self.was = now;
    }
}

/// The thicknesses of a body measured `now`, `dt` seconds after `was`:
/// see `THICKER`. From the `lid`th on they are the lid's.
fn eased(was: &[f32], now: &[f32], lid: usize, dt: f32) -> Arc<[f32]> {
    was.iter()
        .zip(now)
        .enumerate()
        .map(|(i, (&was, &now))| {
            let (thinner, thicker) = if i < lid { (THINNER, THICKER) } else { (LID, LID) };
            now.clamp(was - thinner * dt, was + thicker * dt)
        })
        .collect()
}

/// The thicknesses `f` of the way from `a` to `b`.
fn thick(a: &[f32], b: &[f32], f: f32) -> Arc<[f32]> {
    a.iter().zip(b).map(|(a, b)| a + (b - a) * f).collect()
}

/// Small nets made in memory, for the tests of the solver here and of the
/// same on the GPU.
pub mod sample {
    use super::*;

    /// A frame of 1/60 s in which nothing but the cloth moves.
    pub fn still(setup: &Setup, begin: Begin, floor: Option<(Vec3, Vec3)>) -> Frame {
        let subs = substeps(1.0 / 60.0);
        Frame {
            dt: 1.0 / 60.0,
            substeps: subs,
            poses: vec![Mat4::IDENTITY; (subs as usize + 1) * setup.slots()],
            radii: None,
            begin,
            arms: true,
            lid: true,
            floor,
            map: None,
            lift: 0.0,
            along: Vec3::ZERO,
            room: 0.0,
        }
    }

    /// Something round the tube worn over it, `far` off its line from the
    /// first shell's start down to `down` of its length and nothing below.
    pub fn cover(setup: &mut Setup, far: f32, down: f32) {
        let mut lid = setup.shells[0].clone();
        lid.stations = 16;
        lid.caps = [false, false];
        lid.radii = (0..16 * ANGLES)
            .map(|i| if (i / ANGLES) as f32 / 15.0 <= down { far } else { 0.6 })
            .collect();
        setup.lid = Some((lid, 0));
    }

    /// A tube of cloth round the y axis that hangs from a fixed top row,
    /// with a body shell of `thick` round the line from `a` to `b`: a
    /// small net with everything the solver has.
    pub fn tube(cols: usize, rows: usize, radius: f32, thick: f32, a: Vec3, b: Vec3) -> Setup {
        // Firm apparel cloth, whatever the kinds are set to.
        let material = Material {
            bending_length: 0.04,
            ..Material::default()
        };
        let spacing = std::f32::consts::TAU * radius / cols as f32;
        let at = |c: usize, r: usize| r * cols + (c % cols);
        let place = |i: usize| {
            let angle = (i % cols) as f32 / cols as f32 * std::f32::consts::TAU;
            Vec3::new(
                angle.cos() * radius,
                -((i / cols) as f32) * spacing,
                angle.sin() * radius,
            )
        };
        let count = cols * rows;
        let none_link = Link {
            to: NONE,
            rest: 0.0,
            soft: 0.0,
            buckle: 0.0,
        };
        let mut links = vec![none_link; count * LINKS];
        let mut hinges = vec![Hinge::NONE; count * HINGES];
        let mut points = Vec::new();
        for i in 0..count {
            let (c, r) = (i % cols, i / cols);
            points.push(Point {
                rest: place(i),
                net: 0,
                fixed: r == 0,
                gap: material.thickness,
                gap_out: material.thickness,
                allow: 0.0,
                over: 0.0,
                anchor: if r == 0 { NONE } else { c as u32 },
                tether: r as f32 * spacing,
                inner: 0.0,
                outer: 0.0,
                around: [
                    at(c + cols - 1, r),
                    at(c + 1, r),
                    at(c, r.saturating_sub(1)),
                    at(c, (r + 1).min(rows - 1)),
                ]
                .map(|j| j as u32),
                turn: 1.0,
                grid: [0, cols as u32, rows as u32],
                near: super::super::net::next_to(i, cols, rows, &[]).map(|j| j as u32),
                cell: r + 1 < rows,
                prop: Vec3::ZERO,
            });
            let mut near = vec![(at(c + 1, r), false), (at(c + cols - 1, r), false)];
            if r > 0 {
                near.extend([
                    (at(c, r - 1), false),
                    (at(c + 1, r - 1), true),
                    (at(c + cols - 1, r - 1), true),
                ]);
            }
            if r + 1 < rows {
                near.extend([
                    (at(c, r + 1), false),
                    (at(c + 1, r + 1), true),
                    (at(c + cols - 1, r + 1), true),
                ]);
            }
            for (slot, (to, diagonal)) in near.into_iter().enumerate() {
                let rest = (place(i) - place(to)).length();
                links[i * LINKS + slot] = Link {
                    to: to as u32,
                    rest,
                    soft: if diagonal {
                        material.weight * rest * rest * 0.5 / material.shear
                    } else {
                        0.0
                    },
                    buckle: std::f32::consts::PI.powi(2) * GRAVITY * material.bending_length.powi(3) / rest.powi(3),
                };
            }
            let soft = spacing.powi(4) / (4.0 * GRAVITY * material.bending_length.powi(3));
            // A hinge with `m` in the middle of `e` and `f`, measured
            // round the line through `axis`, as this point holds it.
            let hinge = |m: usize, e: usize, f: usize, axis: [usize; 2]| {
                let nrm = hinge_normal(axis.map(place), place(e), place(f)).0;
                let rest = (place(m) - (place(e) + place(f)) * 0.5).dot(nrm);
                let (a, b, side) = if m == i {
                    (e, f, 1.0)
                } else if e == i {
                    (m, f, 1.0)
                } else {
                    (m, e, -1.0)
                };
                Hinge {
                    a: a as u32,
                    b: b as u32,
                    rest,
                    soft,
                    axis: axis.map(|k| k as u32),
                    side,
                }
            };
            // Round the skirt, measured round the line down it at the
            // middle point, and down it, round the line round it.
            let down = |c: usize, r: usize| [at(c, r.saturating_sub(1)), at(c, (r + 1).min(rows - 1))];
            let round = |c: usize, r: usize| [at(c + cols - 1, r), at(c + 1, r)];
            let (next, last) = (at(c + 1, r), at(c + cols - 1, r));
            hinges[i * HINGES] = hinge(i, last, next, down(c, r));
            hinges[i * HINGES + 2] = hinge(next, i, at(c + 2, r), down(c + 1, r));
            hinges[i * HINGES + 3] = hinge(last, at(c + cols - 2, r), i, down(c + cols - 1, r));
            if r > 0 && r + 1 < rows {
                hinges[i * HINGES + 1] = hinge(i, at(c, r - 1), at(c, r + 1), round(c, r));
            }
            if r + 2 < rows {
                hinges[i * HINGES + 4] = hinge(at(c, r + 1), i, at(c, r + 2), round(c, r + 1));
            }
            if r >= 2 {
                hinges[i * HINGES + 5] = hinge(at(c, r - 1), at(c, r - 2), i, round(c, r - 1));
            }
        }
        let stations = 3;
        let axis = (b - a).normalize();
        let e1 = axis.any_orthonormal_vector();
        Setup {
            material,
            points,
            links,
            hinges,
            shells: vec![Shell {
                node: 0,
                a,
                b,
                e1,
                e2: axis.cross(e1),
                stations,
                radii: vec![thick; stations * ANGLES].into(),
                caps: [true, true],
                outside: false,
            }],
            nets: vec![Part {
                first: 0,
                cols,
                rows,
                fixed: 1,
                open: Vec::new(),
            }],
            lid: None,
            over: Arc::default(),
            bindings: Arc::default(),
        }
    }

    /// Frames in which the tube's shell goes from `from` to `to` at an
    /// even pace and the waist stays.
    pub fn sweep(setup: &Setup, from: Mat4, to: Mat4, frames: u32, floor: Option<(Vec3, Vec3)>) -> Vec<Frame> {
        let subs = substeps(1.0 / 60.0);
        (0..frames)
            .map(|k| {
                let at = |f: f32| vec![between(&from, &to, f), Mat4::IDENTITY];
                Frame {
                    dt: 1.0 / 60.0,
                    substeps: subs,
                    poses: poses(&at(k as f32 / frames as f32), &at((k + 1) as f32 / frames as f32), subs),
                    radii: None,
                    lid: true,
                    begin: if k == 0 { Begin::Reset } else { Begin::Keep },
                    arms: true,
                    floor,
                    map: None,
                    lift: 0.0,
                    along: Vec3::ZERO,
                    room: 0.0,
                }
            })
            .collect::<Vec<_>>()
            .into_iter()
            .inspect(|f| assert_eq!(f.poses.len(), (subs as usize + 1) * setup.slots()))
            .collect()
    }
}

#[cfg(test)]
mod tests {
    use super::sample::{still, sweep, tube};
    use super::*;

    /// A flat strip of `count` points `spacing` apart along x from the
    /// origin, the first two fixed, with the hinges and links of one
    /// column.
    fn strip(count: usize, spacing: f32, material: Material) -> Setup {
        let mut points = Vec::new();
        let none_link = Link {
            to: NONE,
            rest: 0.0,
            soft: 0.0,
            buckle: 0.0,
        };
        let mut links = vec![none_link; count * LINKS];
        let mut hinges = vec![Hinge::NONE; count * HINGES];
        let link = |to: usize| Link {
            to: to as u32,
            rest: spacing,
            soft: 0.0,
            buckle: std::f32::consts::PI.powi(2) * GRAVITY * material.bending_length.powi(3) / spacing.powi(3),
        };
        let soft = spacing.powi(4) / (4.0 * GRAVITY * material.bending_length.powi(3));
        for i in 0..count {
            points.push(Point {
                rest: Vec3::new(i as f32 * spacing, 0.0, 0.0),
                net: 0,
                fixed: i < 2,
                gap: material.thickness,
                gap_out: material.thickness,
                allow: 0.0,
                over: 0.0,
                anchor: if i < 2 { NONE } else { 1 },
                tether: (i as f32 - 1.0) * spacing,
                inner: 0.0,
                outer: 0.0,
                around: [0; 4],
                turn: 1.0,
                grid: [0, 1, count as u32],
                near: [0; 4],
                cell: false,
                prop: Vec3::ZERO,
            });
            if i > 0 {
                links[i * LINKS] = link(i - 1);
            }
            if i + 1 < count {
                links[i * LINKS + 1] = link(i + 1);
            }
            let hinge = |a: usize, b: usize| Hinge {
                a: a as u32,
                b: b as u32,
                rest: 0.0,
                soft,
                ..Hinge::NONE
            };
            if i > 0 && i + 1 < count {
                hinges[i * HINGES] = hinge(i - 1, i + 1);
            }
            if i + 2 < count {
                hinges[i * HINGES + 2] = hinge(i + 1, i + 2);
            }
            if i >= 2 {
                hinges[i * HINGES + 3] = hinge(i - 1, i - 2);
            }
        }
        Setup {
            material,
            points,
            links,
            hinges,
            shells: Vec::new(),
            nets: vec![Part {
                first: 0,
                cols: 1,
                rows: count,
                fixed: 2,
                open: Vec::new(),
            }],
            lid: None,
            over: Arc::default(),
            bindings: Arc::default(),
        }
    }

    #[test]
    fn a_strip_held_out_bends_as_its_bending_length_says() {
        // A strip held out level by one end comes to rest where, at each
        // of its points, the hinge there holds up the cloth beyond it:
        // a hinge turned by an angle gives the moment B sin(angle) / L,
        // B = weight x g x c^3 (Peirce), against weight x L x g per
        // point times its distance out. So c^3 sin(angle) / L^2 is the
        // sum of the distances.
        let material = Material {
            bending_length: 0.04,
            ..Material::default()
        };
        for spacing in [0.02, 0.03] {
            let free = (2.0 * material.bending_length / spacing).round() as usize;
            let setup = strip(free + 2, spacing, material);
            let mut state = State::new(setup.points.len());
            run(&setup, &mut state, &still(&setup, Begin::Reset, None));
            for _ in 0..600 {
                run(&setup, &mut state, &still(&setup, Begin::Keep, None));
            }
            let speed = state.vel.iter().map(|v| v.length()).fold(0.0, f32::max);
            assert!(speed < 0.001, "the strip came to rest: {speed}");
            let p = &state.pos;
            for j in 1..=free {
                let (before, after) = ((p[j] - p[j - 1]).normalize(), (p[j + 1] - p[j]).normalize());
                let held = material.bending_length.powi(3) * before.cross(after).length() / (spacing * spacing);
                let load: f32 = (j + 1..free + 2).map(|i| p[i].x - p[j].x).sum();
                // Within an eighth: the links that carry most are left
                // up to 3 % long by the averaging, which counts twice.
                assert!(
                    (held - load).abs() < 0.12 * load.abs().max(0.01),
                    "hinge {j}: {held} against {load}"
                );
            }
            // It hangs down, and keeps its length.
            assert!(p[free + 1].y < -spacing);
            for w in p.windows(2) {
                assert!(((w[1] - w[0]).length() / spacing - 1.0).abs() < 0.03);
            }
        }
    }

    #[test]
    fn a_strip_of_many_points_comes_to_rest() {
        // Finer than the substep carries the cloth's own stiffness: the
        // hinges are softened (`HINGE_LEAST`) and nothing swings up.
        let material = Material::default();
        for spacing in [0.01, 0.005] {
            let setup = strip(18, spacing, material);
            let mut state = State::new(setup.points.len());
            run(&setup, &mut state, &still(&setup, Begin::Reset, None));
            for _ in 0..600 {
                run(&setup, &mut state, &still(&setup, Begin::Keep, None));
            }
            let speed = state.vel.iter().map(|v| v.length()).fold(0.0, f32::max);
            assert!(speed < 0.001, "{spacing}: {speed}");
        }
    }

    #[test]
    fn hanging_cloth_keeps_its_length_and_comes_to_rest() {
        let setup = tube(12, 8, 0.1, 0.03, Vec3::new(0.0, -0.1, 0.0), Vec3::new(0.0, -0.3, 0.0));
        let mut state = State::new(setup.points.len());
        run(&setup, &mut state, &still(&setup, Begin::Reset, None));
        for _ in 0..120 {
            run(&setup, &mut state, &still(&setup, Begin::Keep, None));
        }
        let cols = 12;
        for c in 0..cols {
            let down = (state.pos[7 * cols + c] - state.pos[c]).length();
            let rest = setup.points[7 * cols + c].tether;
            assert!(down <= rest * 1.001 && down > rest * 0.97, "{down} of {rest}");
        }
        let speed = state.vel.iter().map(|v| v.length()).fold(0.0, f32::max);
        assert!(speed < 0.01, "{speed}");
    }

    #[test]
    fn cloth_lies_on_the_floor_and_stays() {
        // The floor 10 cm under the top of a tube 30 cm long, of soft
        // cloth: stiffer cloth has no room to lie in there.
        let mut setup = tube(12, 8, 0.1, 0.03, Vec3::new(0.0, 1.0, 0.0), Vec3::new(0.0, 1.2, 0.0));
        soften(&mut setup, 0.04);
        // Without its own collisions: 30 cm of tube in 10 cm of room is
        // a heap that has to cross itself, and one that may not never
        // comes to rest.
        setup.points.iter_mut().for_each(|p| p.cell = false);
        let floor = Some((Vec3::new(0.0, -0.1, 0.0), Vec3::Y));
        let mut state = State::new(setup.points.len());
        run(&setup, &mut state, &still(&setup, Begin::Reset, None));
        for _ in 0..240 {
            run(&setup, &mut state, &still(&setup, Begin::Keep, floor));
        }
        let low = state.pos.iter().map(|p| p.y).fold(f32::MAX, f32::min);
        assert!(low >= -0.1 + setup.material.thickness - 1e-4, "{low}");
        let speed = state.vel.iter().map(|v| v.length()).sum::<f32>() / state.vel.len() as f32;
        assert!(speed < 0.01, "{speed}");
    }

    #[test]
    fn cloth_on_the_floor_goes_along_with_a_character_who_is_moved() {
        let mut setup = tube(12, 8, 0.1, 0.03, Vec3::new(0.0, 1.0, 0.0), Vec3::new(0.0, 1.2, 0.0));
        soften(&mut setup, 0.04);
        setup.points.iter_mut().for_each(|p| {
            p.cell = false;
            p.fixed = false;
            p.anchor = NONE;
        });
        let floor = Some((Vec3::new(0.0, -0.3, 0.0), Vec3::Y));
        let mut state = State::new(setup.points.len());
        run(&setup, &mut state, &still(&setup, Begin::Reset, None));
        for _ in 0..120 {
            run(&setup, &mut state, &still(&setup, Begin::Keep, floor));
        }
        let middle = |s: &State| s.pos.iter().map(|p| p.x).sum::<f32>() / s.pos.len() as f32;
        let from = middle(&state);
        for _ in 0..60 {
            let mut frame = still(&setup, Begin::Keep, floor);
            frame.along = Vec3::new(0.5, 0.0, 0.0);
            run(&setup, &mut state, &frame);
        }
        // Half a metre in the second, less what it takes to get going.
        let went = middle(&state) - from;
        assert!((0.4..0.5).contains(&went), "{went}");
    }

    #[test]
    fn a_body_put_into_another_pose_takes_the_cloth_with_it() {
        let node = |parent: Option<usize>, pos: Vec3| crate::scene::Node {
            name: String::new(),
            parent,
            children: Vec::new(),
            local: crate::scene::Trs {
                pos,
                rot: Quat::IDENTITY,
                scale: Vec3::ONE,
            },
            active: true,
        };
        // The character, her waist and a leg on it.
        let mut scene = Scene::default();
        scene.nodes.push(node(None, Vec3::ZERO));
        scene.nodes.push(node(Some(0), Vec3::Y));
        scene.nodes.push(node(Some(1), Vec3::ZERO));
        let setup = tube(12, 8, 0.1, 0.03, Vec3::new(0.0, -0.05, 0.0), Vec3::new(0.0, -0.3, 0.0));
        let mut drape = Drape {
            live: Arc::new(Live {
                setup,
                pending: Mutex::default(),
            }),
            nodes: vec![2, 1],
            rest: vec![Mat4::IDENTITY; 2],
            was: Vec::new(),
            top: 0,
            moved: Moved::default(),
            middles: Vec::new(),
            reach: 0.4,
            ready: false,
            nearby: Nearby::default(),
            map: None,
            fastest: 0.0,
            ways: Vec::new(),
            spans: Vec::new(),
            down: Vec3::NEG_Y,
            owed: 0.0,
            room: 0.0,
            lid: None,
            skin: None,
            fitted: vec![0.03; 2 * ANGLES].into(),
            radii: vec![0.03; 2 * ANGLES].into(),
        };
        let mut frames = |scene: &Scene| {
            drape.step(scene, true, None, None, 1.0 / 60.0);
            drape.live.take()
        };
        assert_eq!(frames(&scene).len(), WARM_UP as usize + 1);
        // As far as a running leg goes in a frame: it moved.
        scene.nodes[2].local.pos.x = 0.08;
        let moved = frames(&scene);
        assert_eq!((moved.len(), moved[0].begin), (1, Begin::Keep));
        // The waist half a metre down and the leg 15 cm to the side at
        // once: the cloth goes down with the waist, and the leg takes it
        // along no faster than `TAKEN`.
        scene.nodes[1].local.pos.y = 0.5;
        scene.nodes[2].local.pos.x = 0.23;
        let put = frames(&scene);
        assert_eq!(put.len(), 7);
        let Begin::Carry(with) = put[0].begin else {
            panic!("{:?}", put[0].begin);
        };
        assert!((with.transform_point3(Vec3::Y) - Vec3::Y * 0.5).length() < 1e-5);
        for f in &put {
            let (from, to) = (f.poses[0].w_axis, f.poses[f.substeps as usize * 2].w_axis);
            assert!((to - from).length() <= TAKEN * f.dt + 1e-5);
        }
        assert!(put[1..].iter().all(|f| f.begin == Begin::Keep));
        // Then nothing moves.
        assert_eq!(frames(&scene).len(), 1);
    }

    #[test]
    fn a_character_moved_gently_is_felt_whole() {
        let (dt, mut moved) = (1.0 / 60.0, Moved::default());
        // Up to 1 m/s within half a second, and turning.
        for k in 0..60 {
            let t = k as f32 * dt;
            let x = if t < 0.5 { t * t } else { t - 0.25 };
            let at = Mat4::from_rotation_translation(Quat::from_rotation_y(x), Vec3::new(x, 0.0, 0.0));
            assert_eq!(moved.go(at, dt), None, "frame {k}");
        }
    }

    #[test]
    fn a_character_dragged_fast_takes_the_cloth_along() {
        // A metre to the side and half a turn in an eighth of a second,
        // then still.
        let (dt, mut moved) = (1.0 / 60.0, Moved::default());
        let at = |k: usize| {
            let f = (k as f32 / 8.0).min(1.0);
            Mat4::from_rotation_translation(Quat::from_rotation_y(f * 3.0), Vec3::new(f, 0.0, 0.0))
        };
        assert_eq!(moved.go(at(0), dt), None);
        let mut before = Vec3::ZERO;
        for k in 1..60 {
            let along = moved.go(at(k), dt).unwrap_or(Mat4::IDENTITY);
            // From where it is carried to, the rest of the way is what
            // is felt, and its speed changes no faster than `PULL`.
            let start = along.transform_point3(at(k - 1).w_axis.truncate());
            let felt = (at(k).w_axis.truncate() - start) / dt;
            assert!(
                (felt - before).length() <= PULL * dt + 1e-3,
                "frame {k}: {felt} after {before}"
            );
            before = felt;
        }
        assert!(before.length() < 1e-3 && moved.turn.length() < 1e-3);
    }

    #[test]
    fn what_is_worn_over_the_cloth_holds_it_in() {
        let (a, b) = (Vec3::new(0.0, -0.02, 0.0), Vec3::new(0.0, -0.3, 0.0));
        let widest = |covered: bool| {
            let mut setup = tube(24, 10, 0.1, 0.04, a, b);
            // Blown out from the line on all sides.
            for p in setup.points.iter_mut().filter(|p| !p.fixed) {
                p.prop = Vec3::new(p.rest.x, 0.0, p.rest.z).normalize() * 60.0;
            }
            sample::cover(&mut setup, 0.105, 0.5);
            let mut state = State::new(setup.points.len());
            for k in 0..30 {
                let begin = if k == 0 { Begin::Reset } else { Begin::Keep };
                let mut frame = still(&setup, begin, None);
                frame.lift = 1.0;
                frame.lid = covered;
                run(&setup, &mut state, &frame);
            }
            let off = |p: &Vec3| Vec3::new(p.x, 0.0, p.z).length();
            let at = |low: f32, high: f32| {
                let there = state.pos.iter().filter(|p| (low..high).contains(&p.y));
                there.map(off).fold(0.0, f32::max)
            };
            [at(-0.15, -0.03), at(-0.3, -0.2)]
        };
        let (free, held) = (widest(false), widest(true));
        let gap = tube(24, 10, 0.1, 0.04, a, b).points[0].gap_out;
        assert!(free[0] > 0.108, "{free:?}");
        assert!(held[0] < 0.105 - gap + 1e-3, "{held:?}");
        // What hangs out below is not held.
        assert!(held[1] > 0.108, "{held:?}");
    }

    #[test]
    fn a_fast_limb_takes_the_cloth_with_it_and_does_not_come_through() {
        // A limb down the middle of the tube swings out sideways through
        // its wall at 4.5 m/s, as a running leg does: 7.5 cm a frame
        // against cloth 2.6 cm apart.
        let (a, b) = (Vec3::new(0.0, -0.05, 0.0), Vec3::new(0.0, -0.3, 0.0));
        let setup = tube(24, 10, 0.1, 0.04, a, b);
        let mut state = State::new(setup.points.len());
        let frames = sweep(
            &setup,
            Mat4::IDENTITY,
            Mat4::from_translation(Vec3::new(0.15, 0.0, 0.0)),
            2,
            None,
        );
        for frame in &frames {
            run(&setup, &mut state, frame);
        }
        // Every point within the limb's length is still on the side of
        // the limb it began on: none is inside it, and the ones it met
        // are ahead of it.
        let shell = setup.shells[0].in_world(&Mat4::from_translation(Vec3::new(0.15, 0.0, 0.0)));
        let mut ahead = 0;
        for (p, point) in state.pos.iter().zip(&setup.points) {
            if point.fixed {
                continue;
            }
            assert!(shell.depth(*p, 0.0) <= 1e-4, "{p} is in the limb");
            if point.rest.x > 0.05 && p.y < -0.08 && p.y > -0.28 && p.z.abs() < 0.02 {
                assert!(p.x > 0.15 + 0.04, "{p} was left behind the limb");
                ahead += 1;
            }
        }
        assert!(ahead > 0);
    }

    #[test]
    fn cloth_between_two_things_sits_between_them() {
        // A point between the floor and a limb pressed 2 cm into it: the
        // floor has the last word.
        // One free point under the limb's middle, held by nothing.
        let setup = one_point_by_a_limb();
        let floor = Some((Vec3::new(0.0, -0.03, 0.0), Vec3::Y));
        let mut state = State::new(setup.points.len());
        let mut frame = still(&setup, Begin::Reset, None);
        run(&setup, &mut state, &frame);
        frame.begin = Begin::Keep;
        frame.floor = floor;
        for i in 8..16 {
            state.pos[i] = Vec3::new(0.0, -0.04, 0.0);
            state.vel[i] = Vec3::ZERO;
        }
        for _ in 0..30 {
            run(&setup, &mut state, &frame);
        }
        let p = state.pos[8];
        assert!((p.y - (-0.03 + setup.material.thickness)).abs() < 1e-4, "{p}");
        assert!(state.vel[8].length() < 1e-3, "{}", state.vel[8]);
    }

    #[test]
    fn the_poses_of_a_frame_are_those_of_each_substep_alone() {
        let mut seed = 7u32;
        let mut any = |most: f32| {
            seed = seed.wrapping_mul(1664525).wrapping_add(1013904223);
            ((seed >> 8) as f32 / (1 << 24) as f32 * 2.0 - 1.0) * most
        };
        // Any numbers at all: skewed, mirrored, flattened and nearly equal.
        let mut from: Vec<Mat4> = (0..500)
            .map(|k| {
                let most = [1.0, 1e-6, 1e4][k % 3];
                Mat4::from_cols_array(&std::array::from_fn(|_| any(most)))
            })
            .collect();
        from.push(Mat4::ZERO);
        from.push(Mat4::IDENTITY);
        let mut to: Vec<Mat4> = from.iter().map(|m| *m * (1.0 + any(1e-3))).collect();
        to[..250].reverse();
        for substeps in [0, 1, 7, 16, MOST_SUBSTEPS] {
            let all = poses(&from, &to, substeps);
            assert_eq!(all.len(), (substeps as usize + 1) * to.len());
            for (i, m) in all.iter().enumerate() {
                let (k, slot) = ((i / to.len()) as u32, i % to.len());
                let alone = match k == substeps {
                    true => to[slot],
                    false => between(&from[slot], &to[slot], k as f32 / substeps as f32),
                };
                assert_eq!(
                    m.to_cols_array().map(f32::to_bits),
                    alone.to_cols_array().map(f32::to_bits)
                );
            }
        }
    }

    #[test]
    fn cloth_stays_out_of_the_opening_under_the_hips() {
        let mut setup = one_point_by_a_limb();
        setup.shells[0].caps = [false, false];
        // Thrown at the open end, 2 cm before it.
        let end = |room: f32| {
            let mut state = State::new(setup.points.len());
            let mut frame = still(&setup, Begin::Reset, None);
            frame.room = room;
            run(&setup, &mut state, &frame);
            frame.begin = Begin::Keep;
            for i in 8..16 {
                state.pos[i] = Vec3::new(-0.32, 0.01, 0.0);
                state.vel[i] = Vec3::X;
            }
            for _ in 0..3 {
                run(&setup, &mut state, &frame);
            }
            state.pos[8].x
        };
        assert!(end(1.0) < -0.3, "{}", end(1.0));
        // Without the rule the sides catch it just inside and hold it there.
        assert!(end(0.0) > -0.3, "{}", end(0.0));
    }

    #[test]
    fn cloth_pulled_over_the_rim_of_the_hips_goes_in_slowly() {
        let mut setup = one_point_by_a_limb();
        setup.shells[0].caps = [false, false];
        // Just past the open end and at its side, thrown inward at 2 m/s.
        let mut state = State::new(setup.points.len());
        let mut frame = still(&setup, Begin::Reset, None);
        run(&setup, &mut state, &frame);
        frame.begin = Begin::Keep;
        let rim = |state: &State| Vec3::new(0.0, state.pos[8].y, state.pos[8].z).length();
        let mut went = |room: f32| {
            frame.room = room;
            for i in 8..16 {
                state.pos[i] = Vec3::new(-0.301, 0.05, 0.0);
                state.vel[i] = Vec3::new(0.0, -2.0, 0.0);
            }
            let before = rim(&state);
            run(&setup, &mut state, &frame);
            before - rim(&state)
        };
        // As far as the sides push out in a frame.
        let most = LEAVE / 60.0 + 1e-3;
        assert!(went(1.0) < most, "{}", went(1.0));
        assert!(went(0.0) > 2.0 * most, "{}", went(0.0));
    }

    /// A limb along x through the origin, 5 cm thick, and the points of
    /// a tube's second row free of each other and of the first: point 8
    /// is the one the tests place. Without cells, which would be between
    /// points put in one place.
    fn one_point_by_a_limb() -> Setup {
        let (a, b) = (Vec3::new(-0.3, 0.0, 0.0), Vec3::new(0.3, 0.0, 0.0));
        let mut setup = tube(8, 2, 0.05, 0.05, a, b);
        setup.links.iter_mut().for_each(|l| l.to = NONE);
        setup.hinges.iter_mut().for_each(|h| h.a = NONE);
        setup.points.iter_mut().for_each(|p| p.anchor = NONE);
        setup.points.iter_mut().for_each(|p| p.cell = false);
        setup
    }

    #[test]
    fn cloth_held_under_a_limb_on_the_floor_rests() {
        // A limb pressed 2 cm into the floor, and under its side a point
        // that the limb puts out sideways and its tether, to a point
        // fixed on the limb's line, pulls back under it: the two cannot
        // both have their way. The point is to lie still on the floor,
        // without speed: pushed out with no speed and pulled back with
        // speed, it had the speed of the pull in every substep.
        let mut setup = one_point_by_a_limb();
        let floor = -0.03;
        let at = Vec3::new(0.05, floor + setup.material.thickness, 0.03);
        setup.points[8].anchor = 0;
        setup.points[8].tether = (at - setup.points[0].rest).length();
        let mut state = State::new(setup.points.len());
        let mut frame = still(&setup, Begin::Reset, None);
        run(&setup, &mut state, &frame);
        frame.begin = Begin::Keep;
        frame.floor = Some((Vec3::new(0.0, floor, 0.0), Vec3::Y));
        for i in 8..16 {
            state.pos[i] = at;
            state.vel[i] = Vec3::ZERO;
        }
        for _ in 0..90 {
            run(&setup, &mut state, &frame);
        }
        let before = state.pos[8];
        run(&setup, &mut state, &frame);
        let p = state.pos[8];
        assert!((p.y - at.y).abs() < 2e-4, "{p}");
        assert!((p - before).length() < 5e-5, "{before} to {p}");
        assert!(state.vel[8].length() < 1e-3, "{}", state.vel[8]);
        // The two do pull against each other there: contact comes last,
        // and the point is further from its anchor than its tether.
        let reach = (p - setup.points[0].rest).length();
        assert!(reach > setup.points[8].tether + 0.005, "{reach}");
    }

    #[test]
    fn a_point_put_out_of_a_limb_is_given_no_speed() {
        // A point inside the top of a limb is on its skin after four
        // frames, goes the rest of `STAND_OFF` at `EASE` and stays there:
        // being put out gave it no speed.
        let setup = one_point_by_a_limb();
        let skin = 0.05 + setup.material.thickness + STAND_OFF;
        let mut state = State::new(setup.points.len());
        let mut frame = still(&setup, Begin::Reset, None);
        run(&setup, &mut state, &frame);
        frame.begin = Begin::Keep;
        for i in 8..16 {
            state.pos[i] = Vec3::new(0.0, skin - 0.02, 0.0);
            state.vel[i] = Vec3::ZERO;
        }
        for _ in 0..5 {
            run(&setup, &mut state, &frame);
        }
        assert!(state.pos[8].y > skin - STAND_OFF - 1e-4, "{}", state.pos[8]);
        assert!(state.vel[8].length() < EASE + 1e-3, "{}", state.vel[8]);
        for _ in 0..60 {
            run(&setup, &mut state, &frame);
        }
        assert!((state.pos[8].y - skin).abs() < 1e-4, "{}", state.pos[8]);
        assert!(state.vel[8].length() < 1e-3, "{}", state.vel[8]);
        // A limb that comes up under it takes it along at its own speed
        // and no faster: 1 cm in a frame.
        let slots = setup.slots();
        let subs = frame.substeps as usize;
        for k in 0..=subs {
            frame.poses[k * slots] = Mat4::from_translation(Vec3::Y * (0.01 * k as f32 / subs as f32));
        }
        run(&setup, &mut state, &frame);
        assert!((state.pos[8].y - skin - 0.01).abs() < 1e-4, "{}", state.pos[8]);
        assert!((state.vel[8].y - 0.6).abs() < 0.02, "{}", state.vel[8]);
    }

    #[test]
    fn cloth_stays_on_a_slope_below_the_angle_of_friction() {
        // A free point on a floor tilted by less than atan(0.5) stays,
        // on a steeper one it slides.
        let mut setup = tube(8, 2, 0.05, 0.01, Vec3::new(0.0, 5.0, 0.0), Vec3::new(0.0, 6.0, 0.0));
        setup.links.iter_mut().for_each(|l| l.to = NONE);
        setup.hinges.iter_mut().for_each(|h| h.a = NONE);
        setup.points.iter_mut().for_each(|p| p.anchor = NONE);
        let slid = |degrees: f32| {
            let up = Vec3::new(degrees.to_radians().sin(), degrees.to_radians().cos(), 0.0);
            let mut state = State::new(setup.points.len());
            let mut frame = still(&setup, Begin::Reset, None);
            run(&setup, &mut state, &frame);
            frame.begin = Begin::Keep;
            frame.floor = Some((Vec3::ZERO, up));
            state.pos[8] = up * setup.material.thickness;
            state.vel[8] = Vec3::ZERO;
            for _ in 0..30 {
                run(&setup, &mut state, &frame);
            }
            (state.pos[8] - up * setup.material.thickness).length()
        };
        assert!(slid(20.0) < 1e-4, "{}", slid(20.0));
        assert!(slid(35.0) > 0.01, "{}", slid(35.0));
    }

    #[test]
    fn the_map_holds_cloth_from_its_front_only_and_rounds_its_edges() {
        let tri = [
            [
                Vec3::new(-1.0, 0.0, -1.0),
                Vec3::new(-1.0, 0.0, 1.0),
                Vec3::new(1.0, 0.0, -1.0),
            ],
            [
                Vec3::new(1.0, 0.0, -1.0),
                Vec3::new(-1.0, 0.0, 1.0),
                Vec3::new(1.0, 0.0, 1.0),
            ],
        ];
        let mut out = [[0.0f32; 4]; MAP_PLANES];
        // Above it: its own plane, twice (one triangle's face, the
        // other's edge).
        map_planes(Vec3::new(-0.5, 0.02, -0.5), &tri, 0.07, 0.006, &mut out);
        assert_eq!(out[0], [0.0, 1.0, 0.0, 0.0]);
        // Under it: nothing.
        map_planes(Vec3::new(-0.5, -0.02, -0.5), &tri, 0.07, 0.006, &mut out);
        assert_eq!(out[0], [0.0; 4]);
        // Past its edge and a little above: a plane that leans out.
        map_planes(Vec3::new(1.03, 0.03, 0.0), &tri, 0.07, 0.006, &mut out);
        assert!(out[0][0] > 0.5 && out[0][1] > 0.5, "{:?}", out[0]);
    }

    #[test]
    fn planes_of_the_map_that_face_another_way_are_kept_before_more_of_the_same() {
        // Five pieces of a floor a centimetre under the point and a wall
        // three centimetres beside it: the wall is among the four kept,
        // wherever in the list it is.
        let floor = |y: f32| {
            [
                Vec3::new(-1.0, y, -1.0),
                Vec3::new(-1.0, y, 1.0),
                Vec3::new(1.0, y, -1.0),
            ]
        };
        let wall = [
            Vec3::new(0.03, -1.0, -1.0),
            Vec3::new(0.03, -1.0, 1.0),
            Vec3::new(0.03, 1.0, -1.0),
        ];
        let p = Vec3::new(0.0, 0.0, -0.5);
        let floors = [-0.01, -0.01, -0.012, -0.014, -0.016].map(floor);
        for at in [0, 3, 5] {
            let mut map = floors.to_vec();
            map.insert(at, wall);
            let mut out = [[0.0f32; 4]; MAP_PLANES];
            map_planes(p, &map, 0.07, 0.006, &mut out);
            assert!(out.iter().any(|o| o[0] < -0.99), "wall at {at}: {out:?}");
            assert_eq!(out[0], [0.0, 1.0, 0.0, -0.01], "wall at {at}");
        }
    }

    #[test]
    fn a_point_deep_in_a_limb_comes_out_slowly() {
        // 4.5 cm under the skin of the top of a limb, over a frame of four
        // substeps: slowly up, by `LEAVE`,
        // and without speed.
        let setup = one_point_by_a_limb();
        let skin = 0.05 + setup.material.thickness + STAND_OFF;
        let mut state = State::new(setup.points.len());
        let mut frame = still(&setup, Begin::Reset, None);
        run(&setup, &mut state, &frame);
        frame.begin = Begin::Keep;
        frame.dt = 4.0 * SUBSTEP_TIME;
        frame.substeps = 4;
        frame.poses.truncate(5 * setup.slots());
        let start = skin - 0.045;
        for i in 8..16 {
            state.pos[i] = Vec3::new(0.0, start, 0.0);
            state.vel[i] = Vec3::ZERO;
        }
        run(&setup, &mut state, &frame);
        let rose = state.pos[8].y - start;
        assert!((rose - LEAVE * frame.dt).abs() < 1e-4, "{rose}");
        assert!(state.vel[8].length() < 1e-3, "{}", state.vel[8]);
    }

    #[test]
    fn a_limb_between_a_point_and_the_one_it_hangs_from_is_left_towards_that_one() {
        // A point on top of a limb and the one below it in its column
        // under the limb, as after the limb came through the cloth
        // between them. The lower one goes through the limb to the top,
        // slowly, and rests there.
        let (a, b) = (Vec3::new(-0.3, 0.0, 0.0), Vec3::new(0.3, 0.0, 0.0));
        let mut setup = tube(8, 3, 0.05, 0.05, a, b);
        setup.links.iter_mut().for_each(|l| l.to = NONE);
        setup.hinges.iter_mut().for_each(|h| h.a = NONE);
        setup.points.iter_mut().for_each(|p| p.anchor = NONE);
        setup.points.iter_mut().for_each(|p| p.cell = false);
        assert!(!setup.points[8].fixed && !setup.points[16].fixed);
        let skin = 0.05 + setup.material.thickness + STAND_OFF;
        let mut state = State::new(setup.points.len());
        let mut frame = still(&setup, Begin::Reset, None);
        run(&setup, &mut state, &frame);
        frame.begin = Begin::Keep;
        for i in 8..16 {
            state.pos[i] = Vec3::new(0.0, skin, 0.0);
            state.vel[i] = Vec3::ZERO;
            state.pos[i + 8] = Vec3::new(0.005, -skin, 0.0);
            state.vel[i + 8] = Vec3::ZERO;
        }
        let mut was = state.pos[16];
        for _ in 0..90 {
            run(&setup, &mut state, &frame);
            let moved = (state.pos[16] - was).length();
            assert!(moved <= LEAVE * frame.dt + 1e-3, "{moved}");
            was = state.pos[16];
        }
        assert!((state.pos[16].y - skin).abs() < 2e-3, "{}", state.pos[16]);
        assert!(state.vel[16].length() < 0.05, "{}", state.vel[16]);
        // Without the one above it stays under the limb, as before.
        let mut alone = setup.clone();
        alone.points[8].fixed = true;
        let mut state = State::new(alone.points.len());
        frame.begin = Begin::Reset;
        run(&alone, &mut state, &frame);
        frame.begin = Begin::Keep;
        state.pos[16] = Vec3::new(0.005, -skin, 0.0);
        state.vel[16] = Vec3::ZERO;
        run(&alone, &mut state, &frame);
        assert!(state.pos[16].y < -skin + 1e-3, "{}", state.pos[16]);
    }

    /// Makes the cloth of `setup` of bending length `c`.
    fn soften(setup: &mut Setup, c: f32) {
        setup.material.bending_length = c;
        let material = setup.material;
        for link in setup.links.iter_mut().filter(|l| l.to != NONE) {
            link.buckle = link_of(&material, link.rest, Way::Round).1;
        }
        let spacing = setup.links[0].rest;
        for hinge in &mut setup.hinges {
            hinge.soft = hinge_soft(&material, spacing, Way::Round);
        }
    }

    /// A tube with its limb out of the way.
    fn free_tube(cols: usize, rows: usize) -> Setup {
        tube(
            cols,
            rows,
            0.1,
            0.01,
            Vec3::new(0.0, 5.0, 0.0),
            Vec3::new(0.0, 6.0, 0.0),
        )
    }

    fn settle(setup: &Setup, state: &mut State, frames: u32) {
        for _ in 0..frames {
            run(setup, state, &still(setup, Begin::Keep, None));
        }
    }

    #[test]
    fn a_fold_turned_inside_out_comes_back_to_its_side() {
        // One column of a tube put on the inside of the line through its
        // neighbours: its lengths are as they were, the folds round the
        // tube are on the wrong side.
        let (cols, rows) = (12, 5);
        let setup = free_tube(cols, rows);
        let mut state = State::new(setup.points.len());
        run(&setup, &mut state, &still(&setup, Begin::Reset, None));
        settle(&setup, &mut state, 60);
        let hung = state.pos.clone();
        for r in 1..rows {
            let (i, a, b) = (r * cols + 3, r * cols + 2, r * cols + 4);
            let middle = (state.pos[a] + state.pos[b]) * 0.5;
            state.pos[i] = middle - (state.pos[i] - middle);
            state.vel[i] = Vec3::ZERO;
        }
        settle(&setup, &mut state, 120);
        for r in 1..rows {
            let i = r * cols + 3;
            assert!(
                (state.pos[i] - hung[i]).length() < 0.003,
                "row {r}: {} for {}",
                state.pos[i],
                hung[i]
            );
        }
    }

    #[test]
    fn cloth_does_not_go_through_itself() {
        // A point cut loose inside a tube and thrown at its far wall.
        let (cols, rows) = (12, 6);
        let mut setup = free_tube(cols, rows);
        let i = 3 * cols;
        for k in 0..setup.points.len() {
            for slot in 0..LINKS {
                let link = &mut setup.links[k * LINKS + slot];
                if k == i || link.to == i as u32 {
                    link.to = NONE;
                }
            }
            for slot in 0..HINGES {
                let hinge = &mut setup.hinges[k * HINGES + slot];
                if k == i || hinge.a == i as u32 || hinge.b == i as u32 || hinge.axis.contains(&(i as u32)) {
                    *hinge = Hinge::NONE;
                }
            }
        }
        setup.points[i].anchor = NONE;
        let mut state = State::new(setup.points.len());
        run(&setup, &mut state, &still(&setup, Begin::Reset, None));
        // The far wall is at x = -0.1 round column 6.
        state.pos[i] = Vec3::new(-0.07, state.pos[i].y, 0.0);
        state.vel[i] = Vec3::new(-3.0, 0.0, 0.0);
        for _ in 0..3 {
            run(&setup, &mut state, &still(&setup, Begin::Keep, None));
            let wall = (state.pos[3 * cols + 6].x + state.pos[2 * cols + 6].x) * 0.5;
            assert!(state.pos[i].x > wall, "{} is past the wall at {wall}", state.pos[i]);
        }
        assert!(state.own[i].iter().any(|&id| id != NONE));
    }

    #[test]
    fn the_cells_next_to_a_point_are_its_own_piece() {
        let setup = free_tube(12, 6);
        let p = &setup.points;
        // Point (0, 3): the cells from two columns back to two on, by
        // their first corner three back to two on, and rows 0 to 5.
        assert!(own_piece(p, 36, 36 + 2) && own_piece(p, 36, 36 + 9) && own_piece(p, 36, 12 + 11));
        assert!(!own_piece(p, 36, 36 + 5) && !own_piece(p, 36, 36 + 6));
        assert!(own_piece(p, 36, 2) && own_piece(p, 36, 60));
        assert_eq!(corners(p, 2 * 11), [11, 0, 23]);
        assert_eq!(corners(p, 2 * 11 + 1), [0, 12, 23]);
    }

    #[test]
    fn cloth_over_a_thin_limb_rests_on_it() {
        // A limb thinner than the net is wide comes out of the tube
        // level and stays, its end 5 cm past the wall: the cloth hangs
        // over it, held by the middles of its links where no point
        // touches, and comes to rest.
        let (a, b) = (Vec3::new(-0.05, -0.12, 0.0), Vec3::new(0.07, -0.12, 0.0));
        let setup = tube(24, 10, 0.1, 0.01, a, b);
        let mut state = State::new(setup.points.len());
        let out = Mat4::from_translation(Vec3::new(0.08, 0.0, 0.0));
        for frame in sweep(&setup, Mat4::IDENTITY, out, 30, None) {
            run(&setup, &mut state, &frame);
        }
        for mut frame in sweep(&setup, out, out, 180, None) {
            frame.begin = Begin::Keep;
            run(&setup, &mut state, &frame);
        }
        let speed = state.vel.iter().map(|v| v.length()).sum::<f32>() / state.vel.len() as f32;
        assert!(speed < 0.005, "{speed}");
        let shell = setup.shells[0].in_world(&out);
        for (i, point) in setup.points.iter().enumerate() {
            for link in &setup.links[i * LINKS..(i + 1) * LINKS] {
                if point.fixed || link.to == NONE || setup.points[link.to as usize].fixed {
                    continue;
                }
                let middle = (state.pos[i] + state.pos[link.to as usize]) * 0.5;
                assert!(
                    shell.depth(middle, 0.0) < 0.002,
                    "a link's middle is in the limb at {middle}"
                );
            }
        }
    }

    #[test]
    fn a_straight_column_is_propped_to_hang_along_itself() {
        // Three points 30 degrees off straight down: with its prop each
        // is pulled along the column by g x cos 30, the fixed top is
        // propped by nothing.
        let lean = Vec3::new(0.5, -(0.75f32.sqrt()), 0.0);
        let rest: Vec<Vec3> = (0..4).map(|k| lean * (k as f32 * 0.04)).collect();
        let fall = Vec3::NEG_Y * GRAVITY;
        let prop = props(&rest, Vec3::NEG_Y);
        assert_eq!(prop[0], Vec3::ZERO);
        for prop in &prop[1..] {
            assert!(
                (*prop + fall - lean * (GRAVITY * 0.75f32.sqrt())).length() < 1e-4,
                "{prop}"
            );
        }
        // One made to hang straight down is propped by nothing.
        let straight: Vec<Vec3> = (0..3).map(|k| Vec3::NEG_Y * (k as f32 * 0.04)).collect();
        assert!(props(&straight, Vec3::NEG_Y)[2].length() < 1e-4);
        // One made to stand out level still hangs from its top.
        let level: Vec<Vec3> = (0..3).map(|k| Vec3::X * (k as f32 * 0.04)).collect();
        assert!((props(&level, Vec3::NEG_Y)[2] + fall - Vec3::X * (GRAVITY * HANG_LEAST)).length() < 1e-4);
    }

    #[test]
    fn cloth_made_to_lean_hangs_as_it_was_made_and_plain_cloth_falls() {
        // A strip of soft cloth made 30 degrees off straight down.
        let mut setup = strip(8, 0.03, Material::of(Kind::Flowing));
        let lean = Vec3::new(0.5, -(0.75f32.sqrt()), 0.0);
        for (k, p) in setup.points.iter_mut().enumerate() {
            p.rest = lean * (k as f32 * 0.03);
        }
        let column: Vec<Vec3> = setup.points[1..].iter().map(|p| p.rest).collect();
        for (p, prop) in setup.points[1..].iter_mut().zip(props(&column, Vec3::NEG_Y)) {
            p.prop = prop;
        }
        let end = |lift: f32| {
            let mut state = State::new(setup.points.len());
            let frame = |begin| Frame {
                lift,
                ..still(&setup, begin, None)
            };
            run(&setup, &mut state, &frame(Begin::Reset));
            for _ in 0..300 {
                run(&setup, &mut state, &frame(Begin::Keep));
            }
            (state.pos[7], state.vel[7].length())
        };
        let (made, speed) = end(1.0);
        assert!((made - setup.points[7].rest).length() < 0.002, "{made}");
        assert!(speed < 0.01, "{speed}");
        let (fallen, _) = end(0.0);
        assert!(fallen.x < setup.points[7].rest.x - 0.03, "{fallen}");
    }

    #[test]
    fn stiffer_kinds_of_cloth_hold_a_strip_out_further() {
        // Three centimetres of cloth held out level: about twice the
        // bending length of the softest kind.
        let low = |kind: Kind| {
            let setup = strip(5, 0.01, Material::of(kind));
            let mut state = State::new(setup.points.len());
            run(&setup, &mut state, &still(&setup, Begin::Reset, None));
            settle(&setup, &mut state, 300);
            state.pos[4].y
        };
        let (flowing, pleated, fixed) = (low(Kind::Flowing), low(Kind::Pleated), low(Kind::Fixed));
        assert!(
            flowing < pleated - 0.001 && pleated < fixed - 0.001,
            "{flowing} {pleated} {fixed}"
        );
        // What stands by itself stays within a few millimetres.
        assert!(fixed > -0.005, "{fixed}");
        for kind in Kind::ALL {
            assert_eq!(Kind::named(kind.name()), Some(kind));
        }
    }

    #[test]
    fn the_rows_above_the_hips_are_held() {
        // Four columns, six rows 5 cm apart from y = 1 down.
        let rest: Vec<Vec3> = (0..24)
            .map(|i| Vec3::new((i % 4) as f32, 1.0 - (i / 4) as f32 * 0.05, 0.0))
            .collect();
        assert_eq!(held_rows(&rest, 4, 6, Vec3::new(0.0, 0.88, 0.0), Vec3::Y), 3);
        // The waist's own row always, and never the two lowest.
        assert_eq!(held_rows(&rest, 4, 6, Vec3::new(0.0, 2.0, 0.0), Vec3::Y), 1);
        assert_eq!(held_rows(&rest, 4, 6, Vec3::new(0.0, 0.0, 0.0), Vec3::Y), 4);
    }

    #[test]
    fn the_speeds_of_points_next_to_each_other_even_out() {
        // One point of a hanging strip given a speed across it: after a
        // substep it has less of it against the point above with the
        // cloth's inner friction than without.
        let against = |calm: f32| {
            let material = Material {
                calm,
                ..Material::default()
            };
            let setup = strip(6, 0.04, material);
            let mut state = State::new(setup.points.len());
            let mut frame = still(&setup, Begin::Reset, None);
            run(&setup, &mut state, &frame);
            frame.begin = Begin::Keep;
            frame.dt = SUBSTEP_TIME;
            frame.substeps = 1;
            frame.poses.truncate(2 * setup.slots());
            let before = state.vel[4] - state.vel[3];
            state.vel[4] += Vec3::Z * 0.5;
            run(&setup, &mut state, &frame);
            (state.vel[4] - state.vel[3] - before).z
        };
        let (with, without) = (against(CALM), against(0.0));
        assert!(with < without - 0.004 && with > 0.0, "{with} {without}");
    }

    #[test]
    fn uneven_frames_are_cut_into_substeps_of_one_length() {
        // 1/60 s is 16 substeps, every time.
        let mut owed = 0.0;
        for _ in 0..100 {
            assert_eq!(whole_substeps(&mut owed, 1.0 / 60.0), 16);
        }
        // 1/144 s is six or seven, 960 in a second, and nothing is lost.
        let (mut owed, mut all) = (0.0, 0);
        for _ in 0..144 {
            let n = whole_substeps(&mut owed, 1.0 / 144.0);
            assert!(n == 6 || n == 7, "{n}");
            all += n;
        }
        assert!((959..=960).contains(&all), "{all}");
        // Less than a substep waits; a hitch is cut short.
        let mut owed = 0.0;
        assert_eq!(whole_substeps(&mut owed, 0.0004), 0);
        assert_eq!(whole_substeps(&mut owed, 0.0007), 1);
        assert_eq!(whole_substeps(&mut owed, 1.0), MOST_SUBSTEPS);
        assert_eq!(owed, 0.0);
    }

    #[test]
    fn a_frame_is_cut_into_substeps_of_the_same_time() {
        assert_eq!(substeps(1.0 / 60.0), 16);
        assert_eq!(substeps(1.0 / 120.0), 8);
        assert_eq!(substeps(1.0), MOST_SUBSTEPS);
        assert_eq!(substeps(0.0), 1);
    }
}
