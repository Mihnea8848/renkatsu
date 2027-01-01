// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The things AiComi's everyday animations are played with: the bottle one
//! drinks from, the book one reads. Its table `props` names them, `prop_f`
//! and `prop_m` say which animation holds which, on what bone and when.

use super::animations::{place, table, texts_named, PREFIX};
use crate::loader::Loader;
use crate::motion::{self, Bound, Parameters, Skeleton};
use crate::scene::{Part, Scene, Trs};
use anyhow::Result;
use glam::{EulerRot, Quat, Vec3};
use rk_unityfs::class;
use rk_unityfs::objects::GameObject;
use rk_vfs::assets::ObjRef;
use std::collections::HashMap;

/// What one animation holds in one place.
#[derive(Debug, Clone, PartialEq)]
pub struct Prop {
    bundle: String,
    name: String,
    bone: String,
    place: Trs,
    /// The parts of a pass it shows in; always when empty.
    times: Vec<[f32; 2]>,
}

/// The props by the state that holds them.
pub type Props = HashMap<String, Vec<Prop>>;

/// `(0~0.52)(0.7~1.1)`, `(0,0.66,0.3)(0,0,0)(1,1,1)`.
fn groups(cell: &str, between: char) -> Vec<Vec<f32>> {
    let inner = cell.trim_matches(['(', ')']).split(")(").filter(|g| !g.is_empty());
    inner
        .map(|g| g.split(between).filter_map(|n| n.trim().parse().ok()).collect())
        .collect()
}

/// The props AiComi's tables name, which lie under `prefix` in `game`.
fn read(game: &rk_vfs::Game, prefix: &str) -> Props {
    let rows = |start: &str| {
        let tables = texts_named(game, &format!("{prefix}ao/scr/"), |n| n.starts_with(start));
        let rows = tables
            .into_iter()
            .flat_map(|(_, bytes)| table(&bytes).unwrap_or_default());
        rows.collect::<Vec<_>>()
    };
    let things: HashMap<String, [String; 2]> = rows("props[")
        .into_iter()
        .filter_map(|r| {
            Some((
                r.first()?.clone(),
                [format!("{PREFIX}{}", r.get(2)?), r.get(3)?.clone()],
            ))
        })
        .collect();
    let mut out = Props::new();
    for row in rows("prop_f[").into_iter().chain(rows("prop_m[")) {
        let Some((state, held)) = row.get(3..).and_then(|r| r.split_first()) else {
            continue;
        };
        // Thing, bone, one cell that is always empty, times, place, another.
        let held = held.chunks(6).filter_map(|cells| {
            let [thing, bone, _, times, place, ..] = cells else {
                return None;
            };
            let [bundle, name] = things.get(thing)?.clone();
            // The fireworks of a story's picture, which nobody holds.
            if bundle[PREFIX.len()..].starts_with("adv/") {
                return None;
            }
            let place = groups(place, ',');
            let at = |i: usize| {
                place
                    .get(i)
                    .and_then(|v| Some(Vec3::from_array(v.as_slice().try_into().ok()?)))
            };
            let turn = at(1).unwrap_or_default() * std::f32::consts::PI / 180.0;
            Some(Prop {
                bundle,
                name,
                bone: bone.clone(),
                place: Trs {
                    pos: at(0).unwrap_or_default(),
                    rot: Quat::from_euler(EulerRot::YXZ, turn.y, turn.x, turn.z),
                    scale: at(2).unwrap_or(Vec3::ONE),
                },
                times: groups(times, '~')
                    .iter()
                    .filter_map(|v| v.as_slice().try_into().ok())
                    .collect(),
            })
        });
        // Of a state with several rows the first counts: the same firework
        // is listed burning and then burnt out.
        out.entry(state.clone()).or_insert_with(|| held.collect());
    }
    out
}

/// A prop in the scene.
struct Taken {
    prop: Prop,
    root: usize,
    renderers: Vec<usize>,
    /// How it moves by itself in the states it has a clip for: a swing
    /// swings, a rubbish bag is swung.
    moves: HashMap<String, Bound>,
}

/// The props a character has taken up so far.
#[derive(Default)]
pub struct InHand {
    /// Read when the first of AiComi's animations plays.
    props: Option<Props>,
    taken: Vec<Taken>,
}

impl InHand {
    /// Loads what the animation `state` holds and was not held before, from
    /// a package in `game` or from AiComi. The new nodes come after all
    /// others of the scene.
    pub fn take_up(
        &mut self,
        game: &rk_vfs::Game,
        scene: &mut Scene,
        top: usize,
        state: &str,
        body: &Parameters,
    ) -> Result<()> {
        let props = self.props.get_or_insert_with(|| {
            let mut props = read(game, PREFIX);
            for (state, held) in super::shared().map(|i| read(&i.game, "")).unwrap_or_default() {
                props.entry(state).or_insert(held);
            }
            props
        });
        for prop in props.get(state).into_iter().flatten() {
            let place = place(game, &prop.bundle)?;
            let (game, bundle) = (place.game(), place.bundle());
            if !self.taken.iter().any(|t| t.prop == *prop) {
                // A spoon's load lies on a bone of the spoon, taken up before it.
                let Some(bone) = scene.find(top, &prop.bone) else {
                    continue;
                };
                let first = scene.renderers.len();
                let mut loader = Loader::new(game);
                let loaded = loader.load_prefab(scene, bundle, &prop.name, None, Some(bone), Part::Held)?;
                scene.nodes[loaded.root].local = prop.place;
                self.taken.push(Taken {
                    prop: prop.clone(),
                    root: loaded.root,
                    renderers: (first..scene.renderers.len()).collect(),
                    moves: HashMap::new(),
                });
            }
            let taken = self.taken.iter_mut().find(|t| t.prop == *prop);
            let Some(taken) = taken.filter(|t| !t.moves.contains_key(state)) else {
                continue;
            };
            if let Some(controller) = controller(game, bundle, &prop.name) {
                let motion = motion::of_controller(game, &controller, state, &Default::default(), body)?;
                let bound = motion.bind(&Skeleton::of(scene, taken.root));
                taken.moves.insert(state.to_owned(), bound);
            }
        }
        Ok(())
    }

    /// The bones the things that show hang on.
    pub fn bones<'a>(&'a self, scene: &'a Scene) -> impl Iterator<Item = &'a str> {
        let shown = |t: &&Taken| t.renderers.iter().any(|&r| scene.renderers[r].enabled);
        self.taken.iter().filter(shown).map(|t| t.prop.bone.as_str())
    }

    /// Shows what `state` holds at `phase` of its pass, and nothing else.
    pub fn show(&self, scene: &mut Scene, state: Option<&str>, phase: f32) {
        if self.taken.is_empty() {
            return;
        }
        let now = state.and_then(|s| self.props.as_ref()?.get(s));
        for Taken {
            prop, renderers, moves, ..
        } in &self.taken
        {
            let on = now.is_some_and(|now| now.contains(prop))
                && (prop.times.is_empty() || prop.times.iter().any(|[from, to]| (*from..=*to).contains(&phase)));
            for &r in renderers {
                scene.renderers[r].enabled = on;
            }
            if let Some(moves) = state.filter(|_| on).and_then(|s| moves.get(s)) {
                moves.apply(scene, phase);
            }
        }
    }
}

/// The controller of a prefab's own Animator.
fn controller(game: &rk_vfs::Game, bundle: &str, name: &str) -> Option<ObjRef> {
    let assets = &game.assets;
    let object = assets.find(bundle, name, Some(class::GAME_OBJECT), None)?;
    let parts = GameObject::read(&object.read().ok()?).ok()?.components;
    let mut parts = parts.into_iter().filter_map(|p| assets.deref(&object.file, p));
    let animator = parts.find(|c| c.class_id() == class::ANIMATOR)?;
    assets.deref(&animator.file, animator.read().ok()?.pptr("m_Controller")?)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn cells_hold_numbers_in_groups() {
        assert_eq!(groups("(0~0.33)(1.01~1.2)", '~'), [[0.0, 0.33], [1.01, 1.2]]);
        assert_eq!(groups("(0,0.66,0.3)(0,180,0)", ',')[1], [0.0, 180.0, 0.0]);
        assert!(groups("", '~').is_empty());
    }

    #[test]
    fn every_prop_can_be_taken_up_and_shows_in_its_time() {
        let Ok(install) = crate::aicomi::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let props = read(&install.game, "");
        if props.is_empty() {
            eprintln!("skipped: no props");
            return;
        }
        let card = install.card("ill_Default_Female").unwrap();
        let mut c = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
        for (state, of) in &props {
            c.props
                .take_up(&install.game, &mut c.scene, c.top, state, &c.parameters)
                .unwrap();
            for prop in of {
                let mine = c.props.taken.iter().find(|t| t.prop == *prop);
                // The fireworks of a story scene are sparks alone.
                let drawn = prop.name != "FireworksEVCG";
                assert!(
                    mine.is_some_and(|t| t.renderers.is_empty() != drawn),
                    "{state}: {}",
                    prop.name
                );
            }
        }
        let shown = |c: &mut crate::Character, state, phase| {
            c.props.show(&mut c.scene, state, phase);
            let on = |t: &&Taken| t.renderers.iter().any(|&r| c.scene.renderers[r].enabled);
            let mut names: Vec<_> = c.props.taken.iter().filter(on).map(|t| t.prop.name.clone()).collect();
            names.sort();
            names
        };
        assert_eq!(shown(&mut c, Some("ac_f_00_06_loop"), 0.5), ["item_milk"]);
        assert_eq!(shown(&mut c, Some("ac_f_00_67_in"), 0.1), ["item_mushimegane"]);
        assert_eq!(shown(&mut c, Some("ac_f_00_67_in"), 0.9), ["item_binder", "item_pen"]);
        assert!(shown(&mut c, None, 0.5).is_empty());
        // The swing goes back and forth with whoever sits on it.
        let mut seat = |phase| {
            shown(&mut c, Some("ac_f_05_01"), phase);
            let swing = c
                .props
                .taken
                .iter()
                .find(|t| t.moves.contains_key("ac_f_05_01"))
                .unwrap();
            let r = *swing.renderers.last().unwrap();
            let m = c.scene.world_of(c.scene.renderers[r].node);
            m.to_scale_rotation_translation().1
        };
        assert!(seat(0.0).angle_between(seat(0.25)) > 0.1);
    }
}
