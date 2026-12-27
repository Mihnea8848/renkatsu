// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

use anyhow::Result;
use clap::{Parser, Subcommand};
use std::path::PathBuf;

mod aicomi;
mod aicomi_content;
mod audit;
mod bench;
mod bp_check;
mod builtin_aicomi;
mod bundle;
mod capture_check;
mod card;
mod compare;
mod custom_package;
mod map;
mod outfit;
mod package;
mod pose;
mod reference;
mod render;
mod sound;
mod state;
mod sweep;
mod ui;
mod vfs;

#[derive(Parser)]
#[command(
    name = "rk",
    version,
    about = "Renkatsu command-line tools: read Koikatsu cards, build and render characters, and compare them with the game"
)]
struct Cli {
    #[command(subcommand)]
    cmd: Cmd,
}

/// The kinds of cloth `rk render --skirt-kind` takes.
#[derive(Clone, Copy, clap::ValueEnum)]
enum SkirtKind {
    Tight,
    Pleated,
    Flowing,
    Fixed,
}

impl SkirtKind {
    fn kind(self) -> rk_chara::physics::drape::Kind {
        use rk_chara::physics::drape::Kind;
        match self {
            SkirtKind::Tight => Kind::Tight,
            SkirtKind::Pleated => Kind::Pleated,
            SkirtKind::Flowing => Kind::Flowing,
            SkirtKind::Fixed => Kind::Fixed,
        }
    }
}

// Parsed once at start, so the size of its largest variant costs nothing.
#[allow(clippy::large_enum_variant)]
#[derive(Subcommand)]
enum Cmd {
    /// Inspect character cards.
    Card {
        #[command(subcommand)]
        cmd: CardCmd,
    },
    /// Put an outfit file on a card's outfit and print what the outfit
    /// holds before and after.
    Outfit {
        card: PathBuf,
        file: PathBuf,
        /// The card's outfit that takes the file.
        #[arg(long, default_value_t = 0)]
        outfit: usize,
        /// Only these garments, in the game's order from 0 (top).
        #[arg(long, value_delimiter = ',')]
        clothes: Option<Vec<usize>>,
        /// Only these accessory slots of the file, from 0.
        #[arg(long, value_delimiter = ',')]
        slots: Option<Vec<usize>>,
        /// No accessories.
        #[arg(long)]
        no_accessories: bool,
        /// Accessories go to free slots instead of replacing.
        #[arg(long)]
        add: bool,
        /// Hair accessories stay in their slots (opens the game).
        #[arg(long)]
        keep_hair: bool,
    },
    /// Start the story scripts' Python and print its version and folder.
    Python {
        /// Fail unless it is the python folder beside this program, as a
        /// release ships it.
        #[arg(long)]
        bundled: bool,
    },
    /// Scan the game folder and all zipmods, and print a summary.
    Index,
    /// Show which game or mod item each part of a card refers to.
    Resolve {
        path: PathBuf,
        /// List every outfit instead of only the first.
        #[arg(long)]
        all: bool,
    },
    /// Render a card to a PNG image.
    Render {
        card: PathBuf,
        #[arg(short, long, default_value = "out.png")]
        out: PathBuf,
        /// Outfit number to dress the character in.
        #[arg(long, default_value_t = 0)]
        outfit: usize,
        /// Dress the character in the outfits of this card, of any game.
        #[arg(long)]
        outfits_from: Option<PathBuf>,
        /// Put this outfit file on, of any game.
        #[arg(long)]
        outfit_file: Option<PathBuf>,
        #[arg(long, default_value_t = 900)]
        width: u32,
        #[arg(long, default_value_t = 1400)]
        height: u32,
        /// Camera angle around the character, in degrees.
        #[arg(long, default_value_t = 0.0, allow_hyphen_values = true)]
        yaw: f32,
        /// Where the camera stands, as `x,y,z` in metres (the character
        /// stands at the origin, facing +z, y up). Replaces the framing of
        /// the whole character; give `--look-at` with it.
        #[arg(long, allow_hyphen_values = true)]
        eye: Option<String>,
        /// The point the camera looks at, as `x,y,z` in metres. Without
        /// `--eye` the camera keeps its direction and turns to this point.
        #[arg(long, allow_hyphen_values = true)]
        look_at: Option<String>,
        #[arg(long)]
        no_clothes: bool,
        #[arg(long)]
        no_accessories: bool,
        /// Wear the outdoor shoes; the game starts with the indoor ones.
        #[arg(long)]
        outdoor_shoes: bool,
        /// CharaStudio's Son switch for a male character; the clothes
        /// states then say when the part shows. Without it the card's own
        /// setting counts.
        #[arg(long)]
        son: bool,
        /// Draw the game's censor over the parts it covers. An uncensor
        /// mod replaces those parts, and then there is no censor to draw.
        #[arg(long)]
        censor: bool,
        /// Keep hair, skirts and the bust in their rest pose.
        #[arg(long)]
        no_physics: bool,
        /// The Colliders plugin's switches as Studio's character panel sets
        /// them: the ones to switch on, such as `floor,skirt`, or `none`.
        /// Without it the card's own setting counts.
        #[arg(long)]
        colliders: Option<String>,
        /// Move skirts exactly as the game does, without Advanced Skirt
        /// Physics.
        #[arg(long)]
        game_skirts: bool,
        /// Move the skirts' cloth with the solver that runs on the GPU,
        /// in place of Advanced Skirt Physics' net on the CPU.
        #[arg(long, conflicts_with = "game_skirts")]
        gpu_skirts: bool,
        /// The kind of cloth the GPU solver makes the skirts of: tight,
        /// pleated, flowing or fixed. Without this it is guessed from
        /// the clothing.
        #[arg(long, requires = "gpu_skirts")]
        skirt_kind: Option<SkirtKind>,
        /// A folder to write the skirts' cloth to after every frame
        /// played, one text per frame, for the walking score.
        #[arg(long)]
        skirt_dump: Option<PathBuf>,
        /// Measure what a frame of the GPU solver costs, with this many
        /// substeps (0 for as many as it takes itself).
        #[arg(long)]
        skirt_time: Option<u32>,
        /// Measure what drawing a frame costs, over this many frames.
        #[arg(long)]
        frame_time: Option<u32>,
        /// How many of the character stand side by side while `--frame-time`
        /// measures.
        #[arg(long, default_value_t = 1, requires = "frame_time")]
        crowd: u32,
        /// Where the character stands in the map, as `x,y,z` in metres.
        #[arg(long, allow_hyphen_values = true)]
        at: Option<String>,
        /// How far the character is turned round, in degrees.
        #[arg(long, default_value_t = 0.0, allow_hyphen_values = true)]
        turn: f32,
        /// Print every mesh and material that gets drawn.
        #[arg(long)]
        list: bool,
        /// Leave out the light's real-time shadows.
        #[arg(long)]
        no_shadows: bool,
        /// The states of the clothes: nine digits in the game's order, or
        /// changes such as `top=1,bottom=3` or `all=3` made in turn.
        #[arg(long)]
        clothes: Option<String>,
        /// How much liquid lies on the skin: five digits from 0 to 2 in
        /// the game's order, the face then the body's front top, front
        /// bottom, back top and back bottom.
        #[arg(long)]
        liquid: Option<String>,
        /// Sweat on the skin, 0 to 1.
        #[arg(long, default_value_t = 0.0)]
        sweat: f32,
        /// Water on the whole character, 0 to 1.
        #[arg(long, default_value_t = 0.0)]
        wetness: f32,
        /// Leave the clothes dry. The game always wets them with the
        /// body.
        #[arg(long)]
        dry_clothes: bool,
        /// An animation of CharaStudio's list as `group/category/number`.
        #[arg(long)]
        pose: Option<String>,
        /// Where in the animation, in passes: 0 the start, 0.5 half way.
        #[arg(long, default_value_t = 0.0)]
        time: f32,
        /// Turn a bone by hand on top of the animation, in degrees:
        /// `cf_j_leg01_L=90,0,0`. May be given again for more bones.
        #[arg(long, allow_hyphen_values = true)]
        bend: Vec<String>,
        /// Play the animation on for this many frames of 1/60 s from
        /// there, the physics moving with it, before the picture. Without
        /// an animation only the physics moves on.
        #[arg(long, default_value_t = 0)]
        play: u32,
        /// While playing, also save a picture every this many frames,
        /// numbered after the output's name.
        #[arg(long, default_value_t = 0)]
        every: u32,
        /// Play this animation instead of `--pose`, which the character
        /// starts settled in: a switch from one to the other.
        #[arg(long)]
        then: Option<String>,
        /// Draw as Renkatsu Studio's viewport does: CharaStudio's screen
        /// effects (occlusion, bloom, vignette) and its first colour filter.
        #[arg(long)]
        studio_look: bool,
        /// The colour behind the character, as `r,g,b` from 0 to 1.
        #[arg(long)]
        background: Option<String>,
        /// Smooth the edges of cut-out surfaces (hair strands, lashes, lace)
        /// with alpha to coverage; the game cuts them hard.
        #[arg(long)]
        alpha_to_coverage: bool,
        /// A map to stand the character in, by its number or name, as `rk
        /// map list` shows them. The character stands at its origin.
        #[arg(long)]
        map: Option<String>,
        /// The map's time of day: day, evening or night. `--time` is taken
        /// by the animation.
        #[arg(long, default_value = "day")]
        map_time: String,
        /// The face as Studio's face panel sets it:
        /// `EYEBROWS,EYES,MOUTH[,EYES_OPEN[,BLINK[,MOUTH_OPEN]]]`.
        #[arg(long)]
        face: Option<String>,
        /// KK_SkinEffects' levels: a digit for each effect in the plugin's
        /// order (virgin blood, pussy juice, pussy and anal bukkake, wet
        /// body and face, blush body and face, butt blush, tears, drool,
        /// saliva, cum in nose).
        #[arg(long)]
        skin_effects: Option<String>,
        /// Where the light comes from, as an `x,y,z` direction (the
        /// character faces +z). By default it comes from the camera, a
        /// little above and to the left.
        #[arg(long, allow_hyphen_values = true)]
        light: Option<String>,
        /// A lamp that casts shadows, as `x,y,z,range,intensity` with its
        /// place in metres and, if wanted, its colour as `,r,g,b`, each up
        /// to one. A range of 0 makes it shine from that way, as the sun.
        /// May be given several times.
        #[arg(long, allow_hyphen_values = true)]
        lamp: Vec<String>,
        /// The strength of the character's own light.
        #[arg(long)]
        light_intensity: Option<f32>,
        /// The time in seconds AiComi's materials that move by themselves
        /// are at.
        #[arg(long, default_value_t = 0.0)]
        clock: f32,
        /// The rendering pipeline: krp (Koikatsu's look) or arp (AiComi's).
        /// Without it, the one of the card's own game.
        #[arg(long)]
        pipeline: Option<String>,
        /// More pictures of the same moment under other lights, from a text
        /// file: a name a line, then `light=x,y,z`, `intensity=n` and
        /// `lamp=...` as the options take them. Each is saved beside the
        /// output with the name after its own.
        #[arg(long)]
        lights: Option<PathBuf>,
    },
    /// CharaStudio's animations: list them, check them on a character, or
    /// write one as a Renkatsu animation file.
    #[command(alias = "pose")]
    Animation {
        #[command(subcommand)]
        cmd: AnimationCmd,
    },
    /// The bones CharaStudio poses by hand (FK), as found on a card's
    /// character, by part.
    Bones { card: PathBuf },
    /// AiComi cards, read from the AiComi install (`RENKATSU_AICOMI_DIR`,
    /// else ~/Games/Aicomi).
    Aicomi {
        #[command(subcommand)]
        cmd: aicomi::AicomiCmd,
    },
    /// Render cards of either game in every outfit they hold, front and
    /// back, one picture per card (`<out>/<card>.png`), and print what each
    /// outfit misses.
    Sweep(sweep::Sweep),
    /// The body's inverse kinematics (FinalIK's FullBodyBipedIK).
    Ik {
        #[command(subcommand)]
        cmd: IkCmd,
    },
    /// Print which states a card's clothes have, and what a row of state
    /// changes such as `top=1 bottom=3 all=0` shows.
    Clothes {
        card: PathBuf,
        #[arg(long, default_value_t = 0)]
        outfit: usize,
        steps: Vec<String>,
    },
    /// Write a contact sheet: each card's own image beside our render.
    Compare {
        /// Cards to compare. Without any, a sample of the game folder is used.
        cards: Vec<PathBuf>,
        /// Sample size when no cards are given.
        #[arg(long, default_value_t = 20)]
        count: usize,
        /// Frame the head only.
        #[arg(long)]
        face: bool,
        #[arg(short, long, default_value = "compare.png")]
        out: PathBuf,
    },
    /// Render a card with the camera and light of a capture made in the game,
    /// and write the game picture, our render and their difference side by side.
    Reference {
        card: PathBuf,
        /// The .json file written by the capture plugin.
        capture: PathBuf,
        #[arg(short, long, default_value = "reference.png")]
        out: PathBuf,
        /// Keep hair, skirts and the bust in their rest pose.
        #[arg(long)]
        no_physics: bool,
        /// Frames of physics to run; the capture waits 90.
        #[arg(long)]
        settle_frames: Option<u32>,
        /// Also list the bones whose name contains one of these texts.
        #[arg(long)]
        bones: Vec<String>,
        /// Leave out the light's real-time shadows.
        #[arg(long)]
        no_shadows: bool,
        /// Compare with the picture taken with Studio's screen effects on
        /// (`<name>.<view>.studio.png`), with the scene's effects on ours.
        #[arg(long)]
        studio: bool,
        /// Smooth the edges of cut-out surfaces with alpha to coverage.
        #[arg(long)]
        alpha_to_coverage: bool,
    },
    /// Build many cards and report failures, warnings and unsupported data.
    Audit {
        /// How many cards to sample from the game folder; a number above the
        /// total takes every card.
        #[arg(long, default_value_t = 150)]
        count: usize,
        #[arg(long, default_value_t = 4)]
        threads: usize,
    },
    /// Compare every card in a list with its capture: one line per card,
    /// then the data differences grouped across all cards.
    Bench {
        /// Card paths relative to UserData/chara/female, one per line.
        list: PathBuf,
        /// Folder with the captures (<card file stem>.json and pictures).
        #[arg(long, default_value = "renders/reference")]
        captures: PathBuf,
        /// Where the comparison pictures go.
        #[arg(long, default_value = "renders/scratch/bench")]
        out: PathBuf,
        /// Also print each card's differences of this kind or about this
        /// property or texture, such as `_MainTex` or `skinning bones`.
        #[arg(long)]
        show: Vec<String>,
        /// Compare with the pictures taken with Studio's screen effects on.
        #[arg(long)]
        studio: bool,
        /// Move skirts exactly as the game does, without Advanced Skirt
        /// Physics, to compare the rest with the game.
        #[arg(long)]
        game_skirts: bool,
        /// Move the skirts' cloth with the solver that runs on the GPU.
        #[arg(long, conflicts_with = "game_skirts")]
        gpu_skirts: bool,
    },
    /// Compare every case of a capture batch (the plugin's `out/batch`
    /// folder) with our render of it: one line per case, with the camera,
    /// light, outfit, clothing states and pose the capture recorded. Cases
    /// taken in a map are listed with what they recorded.
    /// BetterPenetration against CharaStudio captures with a partner: both
    /// characters posed from the capture, then our targets, shaft aim,
    /// colliders and mouth measured against the plugin's, in millimetres
    BpCheck {
        /// Folder with the cases' .json and .partner.json files.
        dir: PathBuf,
        /// Only the cases whose file name contains one of these texts.
        #[arg(long)]
        only: Vec<String>,
        /// List the shaft's and her vagina's bones one by one.
        #[arg(long)]
        bones: bool,
    },
    CaptureCheck {
        /// Folder with the batch's .json files and pictures.
        dir: PathBuf,
        /// Where the comparison pictures go.
        #[arg(long, default_value = "renders/scratch/capture-check")]
        out: PathBuf,
        /// Only the cases whose file name contains one of these texts.
        #[arg(long)]
        only: Vec<String>,
        /// Compare with the pictures taken with Studio's screen effects on.
        #[arg(long)]
        studio: bool,
        /// Smooth the edges of cut-out surfaces with alpha to coverage.
        #[arg(long)]
        alpha_to_coverage: bool,
        /// Move skirts exactly as the game does, without Advanced Skirt
        /// Physics.
        #[arg(long)]
        game_skirts: bool,
    },
    /// The maps CharaStudio lists and what their scenes hold.
    Map {
        #[command(subcommand)]
        cmd: MapCmd,
    },
    /// Inspect Unity asset bundle files.
    Bundle {
        #[command(subcommand)]
        cmd: BundleCmd,
    },
    /// Decode the game's sounds.
    Sound {
        #[command(subcommand)]
        cmd: SoundCmd,
    },
    /// Build, install and check packages such as Starter Content.
    Package {
        #[command(subcommand)]
        cmd: PackageCmd,
    },
}

#[derive(Subcommand)]
enum SoundCmd {
    /// Write one audio clip of a bundle as a 16-bit WAV file, to listen
    /// to it.
    Decode {
        /// The bundle's path below `abdata`, such as
        /// `sound/data/se/h/00/00_00.unity3d`.
        bundle: String,
        /// The clip's name, such as `khse_04`.
        clip: String,
        out: PathBuf,
        /// Stretch it to this speed at its own pitch, as a card's sound
        /// effects are: 0.5 lasts twice as long.
        #[arg(long, default_value_t = 1.0)]
        tempo: f32,
    },
    /// Play an H animation of CharaStudio's list on a silent engine and
    /// list the sound effects its position's list fires, with their times;
    /// with `-o`, also write what sounds as a WAV file.
    Cues {
        /// The animation, as GROUP/CATEGORY/NUMBER of `rk animation list`.
        animation: String,
        /// How many seconds to play.
        #[arg(long, default_value_t = 10.0)]
        seconds: f32,
        #[arg(short, long)]
        out: Option<PathBuf>,
    },
    /// List CharaStudio's voice library, or play a play list of its lines
    /// as its voice player does, on a silent engine, with the mouth's open
    /// rate; with `-o`, also write what sounds as a WAV file.
    Voices {
        /// The lines, each as GROUP/CATEGORY/NUMBER; none lists the
        /// groups and categories.
        lines: Vec<String>,
        /// The card's voice pitch slider, 0 to 1.
        #[arg(long, default_value_t = 0.5)]
        voice_rate: f32,
        /// What the list does after a line: none, all or one.
        #[arg(long, default_value = "none")]
        repeat: String,
        /// How many seconds to play; by default until the list ends.
        #[arg(long)]
        seconds: Option<f32>,
        #[arg(short, long)]
        out: Option<PathBuf>,
    },
    /// Play the female half of H animations of CharaStudio's list on a
    /// silent engine, one after the other, and list the breaths her voice
    /// picks by state, with the position's sound effects; with `-o`, also
    /// write what sounds as a WAV file.
    Breath {
        /// The animations, each as GROUP/CATEGORY/NUMBER or
        /// GROUP/CATEGORY/NUMBER@SPEED, played one after the other as
        /// cards, each for an equal share of the time.
        animations: Vec<String>,
        /// Play the sound effects of a card at another speed as recorded,
        /// as the game does, instead of stretched to the speed at their
        /// own pitch.
        #[arg(long)]
        no_follow: bool,
        /// The voice, as a scene saves it: `tomboy`, `tomboy_2`; or a number.
        #[arg(long, default_value = "sexy", allow_hyphen_values = true)]
        personality: String,
        /// Which of the position's females she is, from 0.
        #[arg(long, default_value_t = 0)]
        which: usize,
        /// first-time, inexperienced, experienced or very.
        #[arg(long, default_value = "experienced")]
        experience: String,
        /// The card's voice pitch slider, 0 to 1.
        #[arg(long, default_value_t = 0.5)]
        voice_rate: f32,
        #[arg(long, default_value_t = 10.0)]
        seconds: f32,
        /// Repeats a run's random picks.
        #[arg(long, default_value_t = 1)]
        seed: u64,
        #[arg(short, long)]
        out: Option<PathBuf>,
    },
}

#[derive(Subcommand)]
enum AnimationCmd {
    /// List the categories, or with `--all` every animation with whether
    /// it holds one pose or moves.
    List {
        #[arg(long)]
        all: bool,
    },
    /// Read every animation and bind it to a card's skeleton.
    Check { card: PathBuf },
    /// List the installed mods that bring animation lists, with their size.
    Mods,
    /// Write animations of the list as Renkatsu animation files
    /// (`.rkanim`), the files a project and a package's `animations`
    /// folder hold. Without `--number`, the whole category.
    Export {
        /// The group's number, as `rk animation list` prints it.
        group: i32,
        /// The category's number.
        category: i32,
        #[arg(long)]
        number: Option<i32>,
        /// The folder the files go into, under `<Group>/<Category>/`.
        #[arg(short, long, default_value = ".")]
        out: PathBuf,
    },
}

#[derive(Subcommand)]
enum PackageCmd {
    /// Build Starter Content: Characters & Clothing from the Koikatsu install: the
    /// game's own character parts and default characters, without mods.
    StarterCharacters {
        /// The folder the package is written to.
        #[arg(long)]
        out: PathBuf,
        /// Only say what the package would hold.
        #[arg(long)]
        list: bool,
        /// Cut the package into parts of at most this many megabytes.
        #[arg(long)]
        part_size: Option<u64>,
        /// How many files are packed at once; each takes about 700 MB.
        #[arg(long, default_value_t = 4)]
        jobs: usize,
    },
    /// Build the Koikatsu content built into Renkatsu from the Koikatsu
    /// install: the game's own character parts, without mods or cards.
    Builtin {
        /// The folder the archive is written to.
        #[arg(long)]
        out: PathBuf,
        /// Only say what it would hold.
        #[arg(long)]
        list: bool,
        /// Cut the archive into parts of at most this many megabytes.
        #[arg(long)]
        part_size: Option<u64>,
        /// How many files are packed at once; each takes about 700 MB.
        #[arg(long, default_value_t = 4)]
        jobs: usize,
    },
    /// Build the AiComi content built into Renkatsu from an AiComi install:
    /// the base game's character parts and the maker's lists, without
    /// add-on sets or mods.
    BuiltinAicomi {
        /// The AiComi folder; RENKATSU_AICOMI_DIR when left out.
        #[arg(long)]
        game: Option<PathBuf>,
        /// The folder the archive is written to.
        #[arg(long)]
        out: PathBuf,
        /// Only say what it would hold.
        #[arg(long)]
        list: bool,
        /// Cut the archive into parts of at most this many megabytes.
        #[arg(long)]
        part_size: Option<u64>,
        /// How many files are packed at once; each takes about 700 MB.
        #[arg(long, default_value_t = 4)]
        jobs: usize,
    },
    /// Build Starter Content from an AiComi install: its characters, its
    /// everyday animations or its H scenes' animations, without add-on sets
    /// or mods.
    StarterAicomi {
        /// Which package.
        package: aicomi_content::Starter,
        /// The AiComi folder; RENKATSU_AICOMI_DIR when left out.
        #[arg(long)]
        game: Option<PathBuf>,
        /// The folder the package file is written to.
        #[arg(long)]
        out: PathBuf,
        /// Only say what the package would hold.
        #[arg(long)]
        list: bool,
        /// Cut the package into parts of at most this many megabytes.
        #[arg(long)]
        part_size: Option<u64>,
        /// How many files are packed at once; each takes about 700 MB.
        #[arg(long, default_value_t = 4)]
        jobs: usize,
    },
    /// Put the content built into Renkatsu into a folder, as the release
    /// workflow does for the `content` folder beside the programs.
    FetchBuiltin {
        /// The folder to put it in.
        dir: PathBuf,
        /// Install it from this archive instead of downloading it.
        #[arg(long)]
        archive: Option<PathBuf>,
        /// Only download the archives, to be unpacked where the app is
        /// installed.
        #[arg(long)]
        download_only: bool,
    },
    /// Unpack the archives of built-in content waiting in a folder, the
    /// `content` folder beside the programs, as the installers do.
    InstallBuiltin {
        /// The folder the archives are in.
        dir: PathBuf,
    },
    /// Start a package of your own: a folder with its package.toml and the
    /// folders content goes in.
    New {
        /// The folder to make; it must be new or empty.
        dir: PathBuf,
        /// The package's id: lower case letters, digits and dashes.
        #[arg(long)]
        id: String,
        /// The name people read; the id with spaces when left out.
        #[arg(long)]
        name: Option<String>,
    },
    /// Build a package folder made with `rk package new` into a .rkpkg.
    Build {
        /// The package folder, with its package.toml.
        dir: PathBuf,
        /// The folder the .rkpkg is written to.
        #[arg(long, default_value = ".")]
        out: PathBuf,
    },
    /// Build Starter Content: Animations & Poses from the Koikatsu install:
    /// CharaStudio's poses and animations and the H scenes', without mods.
    StarterPoses {
        /// The folder the package file is written to.
        #[arg(long)]
        out: PathBuf,
        /// Only say what the package would hold.
        #[arg(long)]
        list: bool,
        /// Cut the package into parts of at most this many megabytes.
        #[arg(long)]
        part_size: Option<u64>,
        /// How many files are packed at once; each takes about 700 MB.
        #[arg(long, default_value_t = 4)]
        jobs: usize,
    },
    /// Build Starter Content: Maps from the Koikatsu install: CharaStudio's
    /// maps with their pictures, without mods.
    StarterMaps {
        /// The folder the package file is written to.
        #[arg(long)]
        out: PathBuf,
        /// Only say what the package would hold.
        #[arg(long)]
        list: bool,
        /// Cut the package into parts of at most this many megabytes.
        #[arg(long)]
        part_size: Option<u64>,
        /// How many files are packed at once; each takes about 700 MB.
        #[arg(long, default_value_t = 4)]
        jobs: usize,
    },
    /// Install a package from its file.
    Install { file: PathBuf },
    /// Download a package Renkatsu knows about and install it.
    Download { id: String },
    /// List the installed packages and the ones that can be downloaded.
    List,
    /// Check an installed package against its checksums.
    Verify { id: String },
    /// Remove an installed package.
    Remove { id: String },
}

#[derive(Subcommand)]
enum MapCmd {
    /// List the maps.
    Ls {
        /// Also list maps whose bundle is not installed.
        #[arg(long)]
        missing: bool,
        /// Open every map and show what it holds.
        #[arg(long)]
        scan: bool,
    },
    /// Show what one map holds, by its number or level name.
    Info { map: String },
    /// Write a map's file: the map at each of its times of day, ready to
    /// open without the game.
    Convert {
        /// The map's number, level or name.
        map: String,
        /// Only these times of day: day, evening, night.
        #[arg(long, value_delimiter = ',')]
        time: Vec<String>,
        #[arg(short, long)]
        out: PathBuf,
        /// Read each time of day back and compare it with a fresh build.
        #[arg(long)]
        check: bool,
    },
    /// Draw a map to a PNG, plainly lit.
    Render {
        /// The map's number or level, or the path of a map file (.rkmap).
        map: String,
        #[arg(short, long)]
        out: PathBuf,
        /// day, evening or night.
        #[arg(long, default_value = "day")]
        time: String,
        /// inside (eye height, looking across) or above (cut away).
        #[arg(long, default_value = "inside")]
        view: String,
        #[arg(long, default_value_t = 1280)]
        width: u32,
        #[arg(long, default_value_t = 720)]
        height: u32,
        /// Draw the map's own fog, which CharaStudio leaves off.
        #[arg(long)]
        fog: bool,
        /// Draw the scene's Unity skybox, which CharaStudio's camera leaves
        /// out; the map's own sky dome is drawn either way.
        #[arg(long)]
        sky: bool,
        /// A CharaStudio capture's JSON: its view named by --view is the
        /// camera, at the capture's size.
        #[arg(long)]
        capture: Option<PathBuf>,
        /// Pose what the map's Animators move, this many seconds after
        /// the map loaded. Without it, everything is drawn as baked.
        #[arg(long)]
        motion: Option<f32>,
        /// Where the camera stands, in place of the view's: x,y,z.
        #[arg(long, value_delimiter = ',', allow_hyphen_values = true)]
        eye: Vec<f32>,
        /// What the camera looks at, with --eye: x,y,z.
        #[arg(long, value_delimiter = ',', allow_hyphen_values = true)]
        target: Vec<f32>,
        /// The sun turned by hand, in place of the map's: heading round
        /// the up axis from +Z toward +X and elevation, in degrees.
        #[arg(long, value_delimiter = ',', allow_hyphen_values = true)]
        sun: Vec<f32>,
    },
    /// Show a map's Animators and the objects they move.
    Motion {
        /// The map's number, level or name.
        map: String,
        /// day, evening or night.
        #[arg(long, default_value = "day")]
        time: String,
        /// Also print where the moved objects stand at these seconds.
        #[arg(long, value_delimiter = ',')]
        at: Vec<f32>,
    },
}

#[derive(Subcommand)]
enum BundleCmd {
    /// List the objects in a bundle.
    Ls {
        path: PathBuf,
        /// Only show objects of this Unity class id.
        #[arg(long)]
        class: Option<i32>,
    },
    /// Print one object as JSON, selected by path id or name.
    Dump {
        path: PathBuf,
        #[arg(long, allow_hyphen_values = true)]
        id: Option<i64>,
        #[arg(long)]
        name: Option<String>,
        /// Print the type layout instead of the values.
        #[arg(long)]
        tree: bool,
        #[arg(long, default_value_t = 8)]
        max_items: usize,
    },
}

#[derive(Subcommand)]
enum IkCmd {
    /// Print the FullBodyBipedIK settings the game's body stores, with a
    /// card's character for the bones.
    Settings {
        card: PathBuf,
        /// A `.ik.json` of the capture plugin: say where CharaStudio's
        /// solver had other settings.
        #[arg(long)]
        capture: Option<PathBuf>,
    },
}

#[derive(Subcommand)]
enum CardCmd {
    /// Print a card's contents as JSON.
    Dump {
        path: PathBuf,
        /// Include plugin data in full instead of a summary.
        #[arg(long)]
        ext: bool,
    },
}

fn main() -> Result<()> {
    match Cli::parse().cmd {
        Cmd::Card {
            cmd: CardCmd::Dump { path, ext },
        } => card::dump(&path, ext),
        Cmd::Outfit {
            card,
            file,
            outfit,
            clothes,
            slots,
            no_accessories,
            add,
            keep_hair,
        } => outfit::run(&card, &file, outfit, clothes, slots, no_accessories, add, keep_hair),
        Cmd::Index => vfs::index(),
        Cmd::Sound {
            cmd:
                SoundCmd::Decode {
                    bundle,
                    clip,
                    out,
                    tempo,
                },
        } => sound::decode(&bundle, &clip, &out, tempo),
        Cmd::Sound {
            cmd: SoundCmd::Cues {
                animation,
                seconds,
                out,
            },
        } => sound::cues(&animation, seconds, out.as_deref()),
        Cmd::Sound {
            cmd:
                SoundCmd::Voices {
                    lines,
                    voice_rate,
                    repeat,
                    seconds,
                    out,
                },
        } => sound::voices(&lines, voice_rate, &repeat, seconds, out.as_deref()),
        Cmd::Sound {
            cmd:
                SoundCmd::Breath {
                    animations,
                    no_follow,
                    personality,
                    which,
                    experience,
                    voice_rate,
                    seconds,
                    seed,
                    out,
                },
        } => sound::breath(
            &animations,
            !no_follow,
            &personality,
            which,
            &experience,
            voice_rate,
            seconds,
            seed,
            out.as_deref(),
        ),
        Cmd::Package { cmd } => match cmd {
            PackageCmd::StarterCharacters {
                out,
                list,
                part_size,
                jobs,
            } => package::starter_characters(&out, list, part_size.map(|mb| mb * 1024 * 1024), jobs),
            PackageCmd::Builtin {
                out,
                list,
                part_size,
                jobs,
            } => package::builtin(&out, list, part_size.map(|mb| mb * 1024 * 1024), jobs),
            PackageCmd::StarterAicomi {
                package,
                game,
                out,
                list,
                part_size,
                jobs,
            } => aicomi_content::build(
                package,
                game.as_deref(),
                &out,
                list,
                part_size.map(|mb| mb * 1024 * 1024),
                jobs,
            ),
            PackageCmd::BuiltinAicomi {
                game,
                out,
                list,
                part_size,
                jobs,
            } => builtin_aicomi::build(game.as_deref(), &out, list, part_size.map(|mb| mb * 1024 * 1024), jobs),
            PackageCmd::FetchBuiltin {
                dir,
                archive,
                download_only,
            } => package::fetch_builtin(&dir, archive.as_deref(), download_only),
            PackageCmd::InstallBuiltin { dir } => package::install_builtin(&dir),
            PackageCmd::New { dir, id, name } => custom_package::new(&dir, &id, name.as_deref()),
            PackageCmd::Build { dir, out } => custom_package::build(&dir, &out),
            PackageCmd::StarterPoses {
                out,
                list,
                part_size,
                jobs,
            } => package::starter_poses(&out, list, part_size.map(|mb| mb * 1024 * 1024), jobs),
            PackageCmd::StarterMaps {
                out,
                list,
                part_size,
                jobs,
            } => package::starter_maps(&out, list, part_size.map(|mb| mb * 1024 * 1024), jobs),
            PackageCmd::Install { file } => package::install(&file),
            PackageCmd::Download { id } => package::download(&id),
            PackageCmd::List => package::list(),
            PackageCmd::Verify { id } => package::verify(&id),
            PackageCmd::Remove { id } => package::remove(&id),
        },
        Cmd::Reference {
            card,
            capture,
            out,
            no_physics,
            settle_frames,
            bones,
            no_shadows,
            studio,
            alpha_to_coverage,
        } => {
            // Captures are made in Studio, which is also the default.
            let mut opts = rk_chara::BuildOptions {
                physics: !no_physics,
                ..Default::default()
            };
            if let Some(frames) = settle_frames {
                opts.settle_frames = frames;
            }
            reference::reference(
                &card,
                &capture,
                &out,
                &opts,
                &bones,
                !no_shadows,
                studio,
                alpha_to_coverage,
            )
        }
        Cmd::Audit { count, threads } => audit::audit(count, threads),
        Cmd::Python { bundled } => python(bundled),
        Cmd::Bench {
            list,
            captures,
            out,
            show,
            studio,
            game_skirts,
            gpu_skirts,
        } => bench::bench(&list, &captures, &out, &show, studio, game_skirts, gpu_skirts),
        Cmd::BpCheck { dir, only, bones } => bp_check::check(&dir, &only, bones),
        Cmd::CaptureCheck {
            dir,
            out,
            only,
            studio,
            alpha_to_coverage,
            game_skirts,
        } => capture_check::check(&dir, &out, &only, studio, alpha_to_coverage, game_skirts),
        Cmd::Compare {
            cards,
            count,
            face,
            out,
        } => compare::compare(cards, count, face, &out),
        Cmd::Render {
            card,
            out,
            outfit,
            outfits_from,
            outfit_file,
            width,
            height,
            yaw,
            eye,
            look_at,
            no_clothes,
            no_accessories,
            outdoor_shoes,
            son,
            censor,
            no_physics,
            colliders,
            game_skirts,
            gpu_skirts,
            skirt_kind,
            skirt_dump,
            skirt_time,
            frame_time,
            crowd,
            at,
            turn,
            list,
            no_shadows,
            clothes,
            liquid,
            sweat,
            wetness,
            dry_clothes,
            pose,
            time,
            bend,
            play,
            every,
            then,
            studio_look,
            background,
            alpha_to_coverage,
            map,
            map_time,
            face,
            skin_effects,
            light,
            lamp,
            light_intensity,
            clock,
            pipeline,
            lights,
        } => render::render(render::Args {
            card: &card,
            out: &out,
            outfit,
            outfits_from: outfits_from.as_deref(),
            outfit_file: outfit_file.as_deref(),
            width,
            height,
            yaw,
            eye: eye.as_deref(),
            look_at: look_at.as_deref(),
            no_clothes,
            no_accessories,
            outdoor_shoes,
            son,
            censor,
            no_physics,
            colliders: colliders.as_deref(),
            game_skirts,
            gpu_skirts,
            skirt_kind: skirt_kind.map(SkirtKind::kind),
            skirt_dump: skirt_dump.as_deref(),
            skirt_time,
            frame_time,
            crowd,
            at: at.as_deref(),
            turn,
            list,
            shadows: !no_shadows,
            clothes: clothes.as_deref(),
            liquid: liquid.as_deref(),
            sweat,
            wetness,
            dry_clothes,
            pose: pose.as_deref(),
            time,
            bend: &bend,
            play,
            every,
            then: then.as_deref(),
            studio_look,
            background: background.as_deref(),
            alpha_to_coverage,
            map: map.as_deref(),
            map_time: &map_time,
            face: face.as_deref(),
            skin_effects: skin_effects.as_deref(),
            light: light.as_deref(),
            pipeline: pipeline.as_deref(),
            lamps: &lamp,
            lights: lights.as_deref(),
            light_intensity,
            clock,
        }),
        Cmd::Bones { card } => pose::bones(&card),
        Cmd::Aicomi { cmd } => aicomi::run(cmd),
        Cmd::Sweep(a) => sweep::run(a),
        Cmd::Ik {
            cmd: IkCmd::Settings { card, capture },
        } => pose::ik_settings(&card, capture.as_deref()),
        Cmd::Animation {
            cmd: AnimationCmd::List { all },
        } => pose::list(all),
        Cmd::Animation {
            cmd: AnimationCmd::Check { card },
        } => pose::check(&card),
        Cmd::Animation {
            cmd: AnimationCmd::Mods,
        } => pose::mods(),
        Cmd::Animation {
            cmd:
                AnimationCmd::Export {
                    group,
                    category,
                    number,
                    out,
                },
        } => pose::export(group, category, number, &out),
        Cmd::Clothes { card, outfit, steps } => pose::clothes(&card, outfit, &steps),
        Cmd::Resolve { path, all } => vfs::resolve(&path, all),
        Cmd::Map {
            cmd: MapCmd::Ls { missing, scan },
        } => map::ls(missing, scan),
        Cmd::Map {
            cmd: MapCmd::Info { map },
        } => map::info(&map),
        Cmd::Map {
            cmd: MapCmd::Convert { map, time, out, check },
        } => map::convert(&map, &time, &out, check),
        Cmd::Map {
            cmd:
                MapCmd::Render {
                    map,
                    out,
                    time,
                    view,
                    width,
                    height,
                    fog,
                    sky,
                    capture,
                    motion,
                    eye,
                    target,
                    sun,
                },
        } => map::render(
            &map,
            &time,
            &view,
            &out,
            (width, height),
            map::RenderOptions {
                fog,
                sky,
                capture: capture.as_deref(),
                motion,
                look: match (eye.as_slice(), target.as_slice()) {
                    ([a, b, c], [x, y, z]) => Some(([*a, *b, *c], [*x, *y, *z])),
                    _ => None,
                },
                sun: match sun.as_slice() {
                    [heading, elevation] => Some([*heading, *elevation]),
                    _ => None,
                },
            },
        ),
        Cmd::Map {
            cmd: MapCmd::Motion { map, time, at },
        } => map::motion(&map, &time, &at),
        Cmd::Bundle {
            cmd: BundleCmd::Ls { path, class },
        } => bundle::ls(&path, class),
        Cmd::Bundle {
            cmd:
                BundleCmd::Dump {
                    path,
                    id,
                    name,
                    tree,
                    max_items,
                },
        } => bundle::dump(&path, id, name.as_deref(), tree, max_items),
    }
}

/// `rk python`: starts the embedded Python, as a story would.
fn python(bundled: bool) -> anyhow::Result<()> {
    let (home, version) = rk_script::py::info().map_err(anyhow::Error::msg)?;
    println!(
        "Python {} from {}",
        version.lines().next().unwrap_or_default(),
        home.display()
    );
    if bundled {
        let exe = std::env::current_exe()?;
        let beside = exe.parent().map(|d| d.join("python"));
        anyhow::ensure!(
            beside.as_deref() == Some(home.as_path()),
            "this is not the python folder beside {}",
            exe.display()
        );
    }
    Ok(())
}
