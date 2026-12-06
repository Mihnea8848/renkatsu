// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The breathing a female plays through her voice in the game's H scenes
//! (`HVoiceCtrl.BreathProc`), by the animator state she is in.
//!
//! Two kinds of list under `h/list/` say what she breathes. A pattern
//! list per H mode, `breath_<mode>_00`, has one row per animator state:
//! groups of the positions they hold for, an experience rule, the
//! conditions that must hold and the breath ids to pick from, and a link
//! to a follow-up group (`LoadBreathPtn`). A list per personality and
//! mode, `personality_breath_c<NN>_<mode>_00`, gives each breath id its
//! clip, once for each of the four experience levels (`LoadBreathBase`);
//! modes 6 and 7 use the files of 1 and 2.
//!
//! Every frame the game takes the row of her state, keeps the groups for
//! the position whose conditions hold, picks at random among their
//! breaths not played yet (all again once every one was), and plays it
//! through her voice unless something still plays there that it must not
//! cut. A breath plays once; the next one is picked when the mouth goes
//! silent, which is what makes it loop. A spoken line takes the mouth and
//! the breath waits for it.

use crate::dan_look::{list_text, rows};
use crate::sound_cues::ClipRef;
use rk_vfs::Game;
use serde::{Deserialize, Serialize};
use std::collections::{BTreeMap, HashSet};

/// One breath of a personality at one experience level
/// (`BreathVoiceInfo`).
#[derive(Debug, Clone, PartialEq)]
pub struct Breath {
    pub id: i32,
    /// Breaths of one group do not cut each other.
    pub group: i32,
    pub bundle: String,
    pub clip: String,
    pub text: String,
    /// Plays over whatever her voice says (`absoluteOverWrite`).
    pub absolute: bool,
    /// The faces it sets, as the game's face list numbers; not used yet.
    pub faces: Vec<i32>,
}

impl Breath {
    pub fn clip_ref(&self) -> ClipRef {
        ClipRef {
            bundle: self.bundle.clone(),
            name: self.clip.clone(),
        }
    }
}

/// A personality's breaths in one mode, by experience level and id.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct PersonalityBreaths {
    levels: [BTreeMap<i32, Breath>; 4],
    /// Whether the file was found: the game breathes nothing without it.
    loaded: bool,
}

impl PersonalityBreaths {
    /// Reads the list as `LoadBreathBase` does: an id and a group, then a
    /// block of nine cells per level (bundle, clip, text, overwrite, weak
    /// point, weak face, three faces). A block whose bundle is empty has
    /// no breath at that level; a later row of the same id replaces an
    /// earlier one, level by level.
    pub fn parse(text: &str) -> PersonalityBreaths {
        let mut out = PersonalityBreaths::default();
        for row in rows(text) {
            out.loaded = true;
            let cell = |i: usize| row.get(i).copied().unwrap_or_default();
            let (Ok(id), Ok(group)) = (cell(0).trim().parse::<i32>(), cell(1).trim().parse::<i32>()) else {
                continue;
            };
            for (level, breaths) in out.levels.iter_mut().enumerate() {
                let at = 2 + level * 9;
                let c = |i: usize| cell(at + i);
                if c(0).is_empty() {
                    breaths.remove(&id);
                    continue;
                }
                let faces: Option<Vec<i32>> = (6..9).map(|i| c(i).trim().parse().ok()).collect();
                let Some(faces) = faces else {
                    breaths.remove(&id);
                    continue;
                };
                breaths.insert(
                    id,
                    Breath {
                        id,
                        group,
                        bundle: c(0).to_owned(),
                        clip: c(1).to_owned(),
                        text: c(2).to_owned(),
                        absolute: c(3) == "1",
                        faces: faces.into_iter().filter(|f| *f != -1).collect(),
                    },
                );
            }
        }
        out
    }

    /// The list of a personality (`c00`, `c-1`, ...) for an H mode.
    pub fn read(game: &Game, personality: &str, mode: i32) -> PersonalityBreaths {
        let file_mode = if (6..=7).contains(&mode) { mode - 5 } else { mode };
        let name = format!("personality_breath_{personality}_{file_mode:02}_00");
        Self::parse(&list_text(game, "h/list/", &name))
    }

    pub fn get(&self, level: usize, id: i32) -> Option<&Breath> {
        self.levels.get(level)?.get(&id)
    }

    pub fn is_loaded(&self) -> bool {
        self.loaded
    }

    pub fn len(&self, level: usize) -> usize {
        self.levels.get(level).map_or(0, |l| l.len())
    }
}

/// The game's folder name of a personality's voice (`Heroine.ChaName`):
/// two digits, a negative number as it is.
pub fn personality_name(personality: i64) -> String {
    if personality < 0 {
        format!("c{personality}")
    } else {
        format!("c{personality:02}")
    }
}

/// A follow-up a breath group asks for (`LinkInfo`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Link {
    pub on: bool,
    /// The condition number of the group to follow with.
    pub to: i32,
    /// When: -1 once the breath ended, 0 after `etc` seconds, 1 once her
    /// gauge is under 50, 2 once it ended and the after line played.
    pub when: i32,
    pub etc: i32,
}

impl Default for Link {
    fn default() -> Self {
        Link {
            on: false,
            to: 0,
            when: -1,
            etc: -1,
        }
    }
}

/// One group of a pattern row (`VoicePtnInfo`).
#[derive(Debug, Clone, PartialEq)]
pub struct Group {
    /// The positions it holds for; empty or -1 for any.
    pub positions: Vec<i32>,
    /// Which experience column (`GetStateSelect`).
    pub rule: i32,
    pub conditions: Vec<i32>,
    pub breaths: Vec<i32>,
    pub link: Link,
}

impl Group {
    /// `IsBreathAnimationList`.
    fn holds_for(&self, position: i32) -> bool {
        self.positions.is_empty() || self.positions.contains(&-1) || self.positions.contains(&position)
    }
}

/// The breathing of one animator state (`BreathPtn`).
#[derive(Debug, Clone, PartialEq)]
pub struct StateRow {
    pub id: i32,
    pub state: String,
    /// How often the face changes, in seconds; not used yet.
    pub face_every: (f32, f32),
    pub groups: Vec<Group>,
}

/// A mode's pattern list, by state.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Patterns {
    rows: Vec<StateRow>,
}

impl Patterns {
    /// Reads the list as `LoadBreathPtn` does: an id, the state's name,
    /// the face times, then groups of seven cells (positions, rule,
    /// conditions, breaths, link on, link to, `when/etc`) until one starts
    /// empty or lacks a cell. A later row of the same state replaces the
    /// earlier one.
    pub fn parse(text: &str) -> Patterns {
        let mut out = Patterns::default();
        for row in rows(text) {
            let cell = |i: usize| row.get(i).copied().unwrap_or_default();
            let Ok(id) = cell(0).trim().parse::<i32>() else {
                continue;
            };
            let state = cell(1).to_owned();
            let min = cell(2).trim().parse().unwrap_or(15.0);
            let max = cell(3).trim().parse().unwrap_or(30.0);
            let mut groups = Vec::new();
            let mut at = 4;
            while at < row.len() {
                let Some(g) = Self::group(&row, at) else { break };
                groups.push(g);
                at += 7;
            }
            let parsed = StateRow {
                id,
                state,
                face_every: (min, max),
                groups,
            };
            match out.rows.iter_mut().find(|r| r.state == parsed.state) {
                Some(old) => *old = parsed,
                None => out.rows.push(parsed),
            }
        }
        out
    }

    fn group(row: &[&str], at: usize) -> Option<Group> {
        let cell = |i: usize| row.get(at + i).copied().unwrap_or_default();
        let list = |s: &str| -> Option<Vec<i32>> {
            if s.is_empty() {
                return None;
            }
            s.split(',').map(|n| n.trim().parse().ok()).collect()
        };
        let positions = list(cell(0))?;
        let rule = cell(1).trim().parse().ok()?;
        let conditions = list(cell(2))?;
        let breaths = list(cell(3))?;
        let on = cell(4) == "1";
        let to = cell(5).trim().parse().ok()?;
        let when = cell(6);
        if when.is_empty() {
            return None;
        }
        let mut link = Link {
            on,
            to,
            ..Link::default()
        };
        if let [w, e] = when.split('/').collect::<Vec<_>>()[..] {
            link.when = w.trim().parse().ok()?;
            link.etc = e.trim().parse().ok()?;
        }
        Some(Group {
            positions,
            rule,
            conditions,
            breaths,
            link,
        })
    }

    /// The list of an H mode.
    pub fn read(game: &Game, mode: i32) -> Patterns {
        Self::parse(&list_text(game, "h/list/", &format!("breath_{mode:02}_00")))
    }

    /// The row of an animator state.
    pub fn of_state(&self, state: &str) -> Option<&StateRow> {
        self.rows.iter().find(|r| r.state == state)
    }

    pub fn len(&self) -> usize {
        self.rows.len()
    }

    pub fn is_empty(&self) -> bool {
        self.rows.is_empty()
    }
}

/// How experienced she is in H (`Heroine.HExperienceKind`): the column of
/// the personality lists her breaths come from.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Experience {
    FirstTime,
    Inexperienced,
    #[default]
    Experienced,
    Very,
}

impl Experience {
    pub const ALL: [Experience; 4] = [
        Experience::FirstTime,
        Experience::Inexperienced,
        Experience::Experienced,
        Experience::Very,
    ];

    pub fn label(self) -> &'static str {
        match self {
            Experience::FirstTime => "First time",
            Experience::Inexperienced => "Inexperienced",
            Experience::Experienced => "Experienced",
            Experience::Very => "Very experienced",
        }
    }

    pub fn level(self) -> usize {
        self as usize
    }
}

/// What the game reads of her save data to choose a column.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Heroine {
    pub experience: Experience,
    pub kissed: bool,
    /// Experience of each touch area, 0 to 100 (`hAreaExps`).
    pub areas: [f32; 6],
    pub massage: [f32; 2],
    pub vaginal: f32,
    pub anal: f32,
}

impl Heroine {
    /// The save data a level implies with no game behind it. The game
    /// raises her past "first time" with her first H, and to
    /// "experienced" once every area and count reached 100
    /// (`Heroine.HExperience`): from "inexperienced" on, she has kissed
    /// and every area was touched; a first time has neither.
    pub fn of(experience: Experience) -> Heroine {
        let done = if experience == Experience::FirstTime {
            0.0
        } else {
            100.0
        };
        Heroine {
            experience,
            kissed: experience != Experience::FirstTime,
            areas: [done; 6],
            massage: [done; 2],
            vaginal: done,
            anal: done,
        }
    }

    /// The column a group's rule picks (`GetStateSelect`).
    pub fn column(&self, rule: i32) -> usize {
        let level = self.experience.level();
        if self.experience == Experience::Very {
            return 3;
        }
        let touched = |v: f32| if v < 0.05 { 0 } else { level };
        match rule {
            0 => level,
            1 if !self.kissed => 0,
            1 => level.max(1),
            2..=6 => touched(self.areas[(rule - 1) as usize]),
            7 => touched(self.massage[0]),
            8 => touched(self.vaginal),
            9 => touched(self.anal),
            10 => touched(self.massage[1]),
            _ => 0,
        }
    }
}

/// What the breath conditions read of the scene (`IsBreathPtnConditions`).
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Conditions {
    /// Her gauge, 0 to 100.
    pub gauge: f32,
    /// The player's hand acts on her.
    pub hand: bool,
    /// Fast motion (`voice.speedMotion`).
    pub fast: bool,
    /// A fast item (`voice.speedItem`).
    pub fast_item: bool,
    pub kissing: bool,
    /// The motion's speed is at least 0.01.
    pub moving: bool,
    pub item_touch: bool,
    /// Which female she is, 0 or 1.
    pub main: usize,
    /// The position's voice kinds of its first and second female.
    pub voices: (i32, i32),
    /// The after line played (`voice.isAfterVoicePlay`), for links.
    pub after_line: bool,
}

impl Conditions {
    /// What a scene without the game's H logic has: her gauge at the
    /// start of a scene, no hand, kiss or item, slow, moving.
    pub fn scene(voices: (i32, i32)) -> Conditions {
        Conditions {
            gauge: 0.0,
            hand: false,
            fast: false,
            fast_item: false,
            kissing: false,
            moving: true,
            item_touch: false,
            main: 0,
            voices,
            after_line: false,
        }
    }

    /// Whether every condition of a group holds; `gentle` is her own
    /// flag, which links set.
    pub fn hold(&self, list: &[i32], gentle: bool) -> bool {
        list.iter().all(|&c| self.holds(c, gentle))
    }

    fn holds(&self, c: i32, gentle: bool) -> bool {
        let voice = |kind: i32| {
            let (main, sub) = self.voices;
            main == -1 || (self.main == 0 && main == kind) || (self.main == 1 && sub == kind)
        };
        match c {
            0 => self.gauge >= 50.0,
            1 => self.gauge < 50.0,
            2 => self.hand,
            3 => !self.hand,
            4 => !self.fast,
            5 => self.fast,
            6 => !self.fast_item,
            7 => self.fast_item,
            8 => self.kissing,
            9 => !self.kissing,
            10 => !gentle,
            11 => gentle,
            12 => self.moving,
            13 => !self.moving,
            14 => self.item_touch,
            15 => !self.item_touch,
            16 => self.main == 0,
            17 => self.main == 1,
            18 => voice(0),
            19 => voice(1),
            c if c >= 90 => false,
            // The game passes a number it does not know.
            _ => true,
        }
    }
}

/// What took her mouth last (`nowVoices[i].state` and its breath).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Last {
    /// A breath, of a group; none before the first.
    Breath(Option<i32>),
    /// A line someone asked for.
    Line,
}

/// A small random source (xorshift), so that a seed repeats a run.
#[derive(Debug, Clone)]
pub struct Rng(u64);

impl Rng {
    pub fn new(seed: u64) -> Rng {
        Rng(seed.max(1))
    }

    /// A number below `n` (`n` > 0).
    pub fn below(&mut self, n: usize) -> usize {
        let mut x = self.0;
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        self.0 = x;
        (x % n.max(1) as u64) as usize
    }
}

impl Default for Rng {
    fn default() -> Self {
        let seed = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map_or(1, |d| d.as_nanos() as u64);
        Rng::new(seed)
    }
}

/// What one frame of her breathing sees.
pub struct Frame<'a> {
    pub patterns: &'a Patterns,
    pub breaths: &'a PersonalityBreaths,
    /// Her animator state's name.
    pub state: &'a str,
    /// The position's id as the lists know it.
    pub position: i32,
    pub conditions: Conditions,
    pub heroine: Heroine,
    /// Something plays on her mouth (`Voice.IsVoiceCheck`).
    pub speaking: bool,
    /// Seconds since the last frame.
    pub dt: f32,
}

/// A breath to play now, with the column it came from.
#[derive(Debug, Clone, PartialEq)]
pub struct Pick {
    pub column: usize,
    pub breath: Breath,
    /// Whether a link chose it.
    pub linked: bool,
}

/// One female's breathing between frames: what took her mouth last, the
/// breaths played since the pool was last refilled, a link waiting, and
/// her gentle flag.
#[derive(Debug, Clone)]
pub struct Breather {
    last: Last,
    played: HashSet<(usize, i32)>,
    /// A link and the row it was made in, with the seconds it waited.
    link: Option<(Link, StateRow, f32)>,
    gentle: bool,
}

impl Default for Breather {
    fn default() -> Self {
        Breather {
            last: Last::Breath(None),
            played: HashSet::new(),
            link: None,
            gentle: false,
        }
    }
}

impl Breather {
    /// A line someone asked for took her mouth (`VoiceProc` played it):
    /// the breath waits until it ends, and a link waiting is dropped.
    pub fn line(&mut self) {
        self.last = Last::Line;
        self.link = None;
    }

    /// Whether a breath took her mouth last (it may have ended since).
    pub fn breathing(&self) -> bool {
        matches!(self.last, Last::Breath(Some(_)))
    }

    /// Starts afresh, as a new H scene does.
    pub fn reset(&mut self) {
        *self = Breather::default();
    }

    /// One frame of `BreathProc`: gives the breath to play now, if any.
    /// The caller plays it through her voice, which stops what played.
    ///
    /// One change from the game: a breath that may cut anything
    /// (`absoluteOverWrite`) waits for a line someone asked for, where the
    /// game would cut the H line it asked for itself.
    pub fn tick(&mut self, f: &Frame, rng: &mut Rng) -> Option<Pick> {
        if !f.breaths.is_loaded() {
            return None;
        }
        if let Some(pick) = self.follow_link(f, rng) {
            return Some(pick);
        }
        let row = f.patterns.of_state(f.state)?;
        let groups: Vec<&Group> = row
            .groups
            .iter()
            .filter(|g| g.holds_for(f.position) && f.conditions.hold(&g.conditions, self.gentle))
            .collect();
        let candidates = |played: &HashSet<(usize, i32)>| -> Vec<(usize, i32, &Group)> {
            let mut out = Vec::new();
            for g in &groups {
                let column = f.heroine.column(g.rule);
                for &id in &g.breaths {
                    if f.breaths.get(column, id).is_some() && !played.contains(&(column, id)) {
                        out.push((column, id, *g));
                    }
                }
            }
            out
        };
        let mut found = candidates(&self.played);
        if found.is_empty() {
            for g in &groups {
                let column = f.heroine.column(g.rule);
                for &id in &g.breaths {
                    self.played.remove(&(column, id));
                }
            }
            found = candidates(&self.played);
        }
        if found.is_empty() {
            return None;
        }
        let (column, id, group) = found[rng.below(found.len())];
        let breath = f.breaths.get(column, id)?;
        let same_group = self.last == Last::Breath(Some(breath.group));
        let wait = if self.last == Last::Line {
            f.speaking
        } else if !breath.absolute {
            (!matches!(self.last, Last::Breath(_)) || same_group) && f.speaking
        } else {
            same_group && f.speaking
        };
        if wait {
            return None;
        }
        self.last = Last::Breath(Some(breath.group));
        self.played.insert((column, id));
        self.link = group.link.on.then(|| (group.link, row.clone(), 0.0));
        Some(Pick {
            column,
            breath: breath.clone(),
            linked: false,
        })
    }

    /// `BreathLinkProc`: plays the follow-up once its time came.
    fn follow_link(&mut self, f: &Frame, rng: &mut Rng) -> Option<Pick> {
        let (link, _, waited) = self.link.as_mut()?;
        let ready = match link.when {
            -1 => {
                if f.speaking {
                    false
                } else {
                    if link.etc == 1 {
                        self.gentle = true;
                    }
                    true
                }
            }
            0 => {
                *waited += f.dt;
                *waited >= link.etc as f32
            }
            1 => f.conditions.gauge < 50.0,
            2 => {
                if f.speaking || !f.conditions.after_line {
                    false
                } else {
                    self.gentle = true;
                    true
                }
            }
            _ => true,
        };
        if !ready {
            return None;
        }
        let (link, row, _) = self.link.take()?;
        let group = row
            .groups
            .iter()
            .find(|g| g.conditions.contains(&link.to) && g.holds_for(f.position))?;
        let column = f.heroine.column(group.rule);
        let there: Vec<i32> = group
            .breaths
            .iter()
            .copied()
            .filter(|id| f.breaths.get(column, *id).is_some())
            .collect();
        if there.is_empty() {
            return None;
        }
        let breath = f.breaths.get(column, there[rng.below(there.len())])?.clone();
        self.last = Last::Breath(Some(breath.group));
        Some(Pick {
            column,
            breath,
            linked: true,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Rows 0 to 3 of `personality_breath_c00_02_00` (abdata
    /// `h/list/00_00.unity3d`), the text cut short, and a row with no
    /// breath at the first two levels.
    fn personal() -> PersonalityBreaths {
        let b = "sound/data/pcm/c00/h/00_00.unity3d";
        let block = |clip: &str, faces: &str| format!("{b}\t{clip}\tすぅ\t0\t0\t{faces}");
        let row = |id: i32, group: i32, n: &str| {
            [
                format!("{id}\t{group}"),
                block(&format!("h_ko_00_00_{n}"), "0\t0\t0\t0"),
                block(&format!("h_ko_00_00_{n}"), "0\t0\t0\t0"),
                block(&format!("h_ko_00_00_{n}"), "0\t100\t100\t100"),
                block(&format!("h_ko_00_03_{n}"), "0\t200\t200\t200"),
            ]
            .join("\t")
        };
        let text = [
            row(0, 0, "001"),
            row(1, 0, "002"),
            row(2, 1, "003"),
            row(3, 1, "004"),
            format!(
                "9\t5{}{}\t{}",
                "\t".repeat(19),
                block("h_ko_02_02_009", "0\t-1\t-1\t-1"),
                block("h_ko_02_03_009", "0\t-1\t-1\t-1")
            ),
        ]
        .join("\r\n");
        PersonalityBreaths::parse(&text)
    }

    /// The `Idle` and `WLoop` rows of `breath_02_00` (abdata
    /// `h/list/00_00.unity3d`), the position lists cut to 0..3.
    const PATTERNS: &str = "0\tIdle\t15\t30\t0,1,2,3\t0\t1,3\t0,1\t0\t0\t-1/0\t0,1,2,3\t0\t0,3\t2,3\t1\t90\t1/0\t0,1,2,3\t0\t90\t4\t0\t0\t-1/0\t0,1,2,3\t0\t2,9\t5,6\t0\t0\t-1/0\r\n\
        2\tWLoop\t15\t30\t0,1,2,3\t8\t3,4,9\t18,19\t0\t0\t-1/0\t0,1,2,3\t8\t3,5,9\t20,21\t0\t0\t-1/0\t0,1,2,3\t8\t4,8\t22,23\t0\t0\t-1/0\t28\t8\t4,9\t63,64\t0\t0\t-1/0\r\n";

    #[test]
    fn personality_rows_read_by_level() {
        let p = personal();
        assert!(p.is_loaded());
        let b = p.get(0, 2).unwrap();
        assert_eq!((b.group, b.clip.as_str(), b.absolute), (1, "h_ko_00_00_003", false));
        assert_eq!(
            p.get(3, 2).unwrap().clip,
            "h_ko_00_03_003",
            "the most experienced has its own"
        );
        assert_eq!(p.get(2, 0).unwrap().faces, [100, 100, 100]);
        // A level without a bundle has no breath of that id.
        assert!(p.get(0, 9).is_none() && p.get(1, 9).is_none());
        assert_eq!(p.get(2, 9).unwrap().faces, Vec::<i32>::new(), "-1 is no face");
        assert!(!PersonalityBreaths::parse("").is_loaded());
        assert_eq!(personality_name(0), "c00");
        assert_eq!(personality_name(30), "c30");
        assert_eq!(personality_name(-1), "c-1");
    }

    #[test]
    fn pattern_rows_read_by_state() {
        let p = Patterns::parse(PATTERNS);
        assert_eq!(p.len(), 2);
        let idle = p.of_state("Idle").unwrap();
        assert_eq!(idle.groups.len(), 4);
        assert_eq!(idle.groups[0].conditions, [1, 3]);
        assert_eq!(
            idle.groups[1].link,
            Link {
                on: true,
                to: 90,
                when: 1,
                etc: 0
            }
        );
        assert_eq!(
            idle.groups[0].link,
            Link {
                on: false,
                to: 0,
                when: -1,
                etc: 0
            }
        );
        let w = p.of_state("WLoop").unwrap();
        assert_eq!((w.groups[0].rule, &w.groups[0].breaths[..]), (8, &[18, 19][..]));
        assert_eq!(w.groups[3].positions, [28]);
        // A later row of a state replaces it.
        let twice = Patterns::parse(&format!("{PATTERNS}9\tIdle\t1\t2\t-1\t0\t3\t7\t0\t0\t-1/0\n"));
        assert_eq!(twice.len(), 2);
        assert_eq!(twice.of_state("Idle").unwrap().groups[0].breaths, [7]);
        // A group missing a cell ends the row.
        let cut = Patterns::parse("0\tIdle\t15\t30\t0\t0\t3\t1\t0\t0\t\t0\t0\t3\t2\t0\t0\t-1/0");
        assert!(cut.of_state("Idle").unwrap().groups.is_empty());
    }

    #[test]
    fn experience_picks_the_column_as_the_game_does() {
        let h = Heroine::of(Experience::Experienced);
        assert_eq!((h.column(0), h.column(8), h.column(1)), (2, 2, 2));
        let first = Heroine::of(Experience::FirstTime);
        assert_eq!((first.column(0), first.column(8), first.column(1)), (0, 0, 0));
        // Rule 1 raises a first time who has kissed.
        let kissed = Heroine { kissed: true, ..first };
        assert_eq!(kissed.column(1), 1);
        // An area not touched yet is a first time even when experienced.
        let fresh = Heroine { anal: 0.0, ..h };
        assert_eq!((fresh.column(9), fresh.column(8)), (0, 2));
        // The most experienced always take the last column.
        let very = Heroine {
            vaginal: 0.0,
            ..Heroine::of(Experience::Very)
        };
        assert_eq!((very.column(8), very.column(0)), (3, 3));
    }

    #[test]
    fn conditions_read_as_the_game_does() {
        let c = Conditions::scene((-1, -1));
        // Her gauge starts under 50, no hand, slow, not kissing.
        assert!(c.hold(&[1, 3, 4, 9], false));
        assert!(!c.hold(&[0], false) && !c.hold(&[5], false) && !c.hold(&[2], false));
        assert!(c.hold(&[10], false) && !c.hold(&[10], true));
        assert!(!c.hold(&[90], false), "link targets never match");
        // The position's voice kind, when it has one.
        assert!(c.hold(&[18, 19], false));
        let kind = Conditions::scene((1, 0));
        assert!(!kind.hold(&[18], false) && kind.hold(&[19], false));
        let second = Conditions { main: 1, ..kind };
        assert!(second.hold(&[18, 17], false));
    }

    fn frame<'a>(p: &'a Patterns, b: &'a PersonalityBreaths, state: &'a str, speaking: bool) -> Frame<'a> {
        Frame {
            patterns: p,
            breaths: b,
            state,
            position: 1,
            conditions: Conditions::scene((-1, -1)),
            heroine: Heroine::of(Experience::Experienced),
            speaking,
            dt: 1.0 / 60.0,
        }
    }

    #[test]
    fn breath_follows_the_state_and_picks_again_when_silent() {
        let p = Patterns::parse(PATTERNS);
        let b = personal();
        let mut rng = Rng::new(7);
        let mut her = Breather::default();
        // Idle, gauge under 50, no hand: breaths 0 or 1.
        let first = her.tick(&frame(&p, &b, "Idle", false), &mut rng).unwrap();
        assert!([0, 1].contains(&first.breath.id));
        assert_eq!(first.column, 2);
        // While it plays, the next waits.
        for _ in 0..10 {
            assert!(her.tick(&frame(&p, &b, "Idle", true), &mut rng).is_none());
        }
        // Silent: the other one, as each is played once before a repeat.
        let second = her.tick(&frame(&p, &b, "Idle", false), &mut rng).unwrap();
        assert_ne!(second.breath.id, first.breath.id);
        let third = her.tick(&frame(&p, &b, "Idle", false), &mut rng).unwrap();
        assert!([0, 1].contains(&third.breath.id), "the pool fills again");
        // A state with no breaths for these ids, or none at all: nothing.
        assert!(her.tick(&frame(&p, &b, "WLoop", false), &mut rng).is_none());
        assert!(her.tick(&frame(&p, &b, "Orgasm", false), &mut rng).is_none());
        // Without her personality's list she does not breathe.
        let none = PersonalityBreaths::default();
        assert!(Breather::default()
            .tick(&frame(&p, &none, "Idle", false), &mut rng)
            .is_none());
    }

    #[test]
    fn a_breath_of_another_group_cuts_the_one_playing() {
        let p = Patterns::parse(PATTERNS);
        let b = personal();
        let mut rng = Rng::new(3);
        let mut her = Breather::default();
        assert_eq!(
            her.tick(&frame(&p, &b, "Idle", false), &mut rng).unwrap().breath.group,
            0
        );
        // The hand acts: breaths 5 and 6 are not in the list, so nothing.
        let mut f = frame(&p, &b, "Idle", true);
        f.conditions.hand = true;
        assert!(her.tick(&f, &mut rng).is_none());
        // Breaths 2 and 3 (group 1) for a gauge of 50 or more cut the
        // group 0 breath that plays.
        let mut f = frame(&p, &b, "Idle", true);
        f.conditions.gauge = 60.0;
        let cut = her.tick(&f, &mut rng).unwrap();
        assert!([2, 3].contains(&cut.breath.id));
        // It asked for a link once the gauge drops under 50: breath 4,
        // which this personality lacks, so the link is dropped and the
        // usual pick goes on.
        f.speaking = false;
        f.conditions.gauge = 10.0;
        let next = her.tick(&f, &mut rng).unwrap();
        assert!([0, 1].contains(&next.breath.id) && !next.linked);
    }

    /// Three states as cards would bring them one after the other: the
    /// first and the last breathe breaths 0 and 1 (group 0), the middle
    /// one 2 and 3 (group 1).
    const CARDS: &str = "0\tFirst\t15\t30\t0,1,2,3\t0\t1,3\t0,1\t0\t0\t-1/0\r\n\
        1\tMiddle\t15\t30\t0,1,2,3\t0\t1,3\t2,3\t0\t0\t-1/0\r\n\
        2\tLast\t15\t30\t0,1,2,3\t0\t1,3\t0,1\t0\t0\t-1/0\r\n";

    #[test]
    fn a_state_that_changes_picks_from_its_own_row() {
        let p = Patterns::parse(CARDS);
        let b = personal();
        // The breaths picked over a run of frames, each lasting 30 frames,
        // through First, Middle and First again.
        let run = |seed: u64| -> Vec<(usize, i32)> {
            let mut rng = Rng::new(seed);
            let mut her = Breather::default();
            let mut picks = Vec::new();
            let mut until = 0;
            for i in 0..300usize {
                let state = ["First", "Middle", "First"][i / 100];
                if let Some(pick) = her.tick(&frame(&p, &b, state, i < until), &mut rng) {
                    picks.push((i, pick.breath.id));
                    until = i + 30;
                }
            }
            picks
        };
        let picks = run(11);
        // A breath of another group cuts in on the frame the state
        // changes, though the one before still plays.
        assert!(
            picks.iter().any(|(i, id)| *i == 100 && [2, 3].contains(id)),
            "{picks:?}"
        );
        assert!(
            picks.iter().any(|(i, id)| *i == 200 && [0, 1].contains(id)),
            "{picks:?}"
        );
        for (i, id) in &picks {
            let own: &[i32] = if (100..200).contains(i) { &[2, 3] } else { &[0, 1] };
            assert!(own.contains(id), "{picks:?}");
        }
        // The same seed over the same frames picks the same.
        assert_eq!(run(11), picks);
        assert_ne!(run(12), picks);
        // A state of the same group waits for the breath that plays.
        let mut rng = Rng::new(5);
        let mut her = Breather::default();
        assert!(her.tick(&frame(&p, &b, "First", false), &mut rng).is_some());
        for _ in 0..20 {
            assert!(her.tick(&frame(&p, &b, "Last", true), &mut rng).is_none());
        }
        assert!(her.tick(&frame(&p, &b, "Last", false), &mut rng).is_some());
        // A state without a row picks nothing; the breath that plays is
        // left to end.
        assert!(her.tick(&frame(&p, &b, "Elsewhere", true), &mut rng).is_none());
        assert!(her.breathing());
    }

    #[test]
    fn a_line_asked_for_takes_the_mouth_and_breath_waits() {
        let p = Patterns::parse(PATTERNS);
        let mut b = personal();
        let mut rng = Rng::new(11);
        let mut her = Breather::default();
        assert!(her.tick(&frame(&p, &b, "Idle", false), &mut rng).is_some());
        her.line();
        for _ in 0..5 {
            assert!(her.tick(&frame(&p, &b, "Idle", true), &mut rng).is_none());
        }
        // Even a breath that cuts anything waits for the line.
        for level in b.levels.iter_mut() {
            for breath in level.values_mut() {
                breath.absolute = true;
            }
        }
        assert!(her.tick(&frame(&p, &b, "Idle", true), &mut rng).is_none());
        // The line ended: breathing goes on.
        assert!(her.tick(&frame(&p, &b, "Idle", false), &mut rng).is_some());
        // An overwriting breath cuts a breath of another group, not its own.
        let mut f = frame(&p, &b, "Idle", true);
        assert!(her.tick(&f, &mut rng).is_none(), "same group");
        f.conditions.gauge = 60.0;
        assert!(her.tick(&f, &mut rng).is_some(), "another group");
    }

    #[test]
    fn a_link_follows_once_its_time_came() {
        let text = "0\tIdle\t15\t30\t-1\t0\t3\t0\t1\t91\t0/2\t-1\t0\t91\t2\t0\t0\t-1/0\n";
        let p = Patterns::parse(text);
        let b = personal();
        let mut rng = Rng::new(5);
        let mut her = Breather::default();
        assert_eq!(her.tick(&frame(&p, &b, "Idle", false), &mut rng).unwrap().breath.id, 0);
        // Two seconds later, playing or not, breath 2 follows.
        let mut f = frame(&p, &b, "Idle", true);
        f.dt = 0.5;
        for _ in 0..3 {
            assert!(her.tick(&f, &mut rng).is_none());
        }
        let linked = her.tick(&f, &mut rng).unwrap();
        assert_eq!((linked.breath.id, linked.linked), (2, true));
    }

    #[test]
    fn the_games_lists_read() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let p = Patterns::read(&game, 2);
        if p.is_empty() {
            eprintln!("skipped: no breath lists");
            return;
        }
        let w = p.of_state("WLoop").expect("insertion's weak loop breathes");
        assert_eq!(w.groups[0].conditions, [3, 4, 9]);
        assert_eq!(w.groups[0].breaths, [18, 19]);
        let b = PersonalityBreaths::read(&game, "c00", 2);
        assert_eq!(b.get(0, 0).unwrap().clip, "h_ko_00_00_001");
        assert_eq!(b.get(3, 0).unwrap().clip, "h_ko_00_03_001");
        // Mode 7 reads the personality file of mode 2.
        assert_eq!(PersonalityBreaths::read(&game, "c00", 7), b);
        let mut rng = Rng::new(1);
        let pick = Breather::default()
            .tick(
                &Frame {
                    patterns: &p,
                    breaths: &b,
                    state: "WLoop",
                    position: 0,
                    conditions: Conditions::scene((-1, -1)),
                    heroine: Heroine::of(Experience::Experienced),
                    speaking: false,
                    dt: 0.0,
                },
                &mut rng,
            )
            .unwrap();
        assert!([18, 19].contains(&pick.breath.id), "{pick:?}");
    }
}
