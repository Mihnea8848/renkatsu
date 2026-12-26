// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: GPL-3.0-or-later

//! The accessories a character wears, and which of them show.
//!
//! The game keeps one flag per slot (`ChaFileStatus.showAccessory`) and
//! switches the slot's object on or off with it (`ChaControl.UpdateVisible`
//! through `YS_Assist.SetActiveControl`): a hidden accessory is the same
//! object made inactive, its renderers and dynamic bones off with it.
//! CharaStudio's accessory buttons (`OCIChar.ShowAccessory`), the
//! Accessory States plugin and ClothingStateMenu all write that flag.

use crate::accessory_states::{self as states, Coordinate};
use crate::clothes_state::States;

/// One accessory slot that has an object.
#[derive(Debug, Clone, PartialEq)]
pub struct Accessory {
    pub slot: usize,
    /// The item list's name for it, as StudioAccessoryNames shows it.
    pub name: String,
    /// The slot's object.
    pub root: usize,
}

/// A custom group of the Accessory States plugin.
#[derive(Debug, Clone, PartialEq)]
pub struct Group {
    pub kind: i64,
    pub name: String,
    /// What each of its states is called, from 0 to one past its highest:
    /// the plugin's Studio button cycles through that many.
    pub states: Vec<String>,
}

/// The accessories of the outfit a character was built in.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Accessories {
    pub list: Vec<Accessory>,
    pub groups: Vec<Group>,
    bound: Coordinate,
    shoes: u8,
    parts: usize,
}

impl Accessories {
    /// `bound` is the plugin's data for the outfit, `shoes` the shoe type
    /// worn (0 indoor, 1 outdoor), `parts` the number of slots.
    pub fn new(list: Vec<Accessory>, bound: Coordinate, shoes: u8, parts: usize) -> Accessories {
        let groups = bound
            .names
            .iter()
            .map(|&kind| {
                let label = bound.labels.iter().find(|(k, _)| *k == kind).map(|(_, l)| l);
                let name = label
                    .map(|l| l.name.trim().to_string())
                    .filter(|n| !n.is_empty())
                    .unwrap_or_else(|| format!("Group {}", kind - 8));
                let states = (0..=states::max_state(&bound, kind) + 1)
                    .map(|s| {
                        label
                            .and_then(|l| l.states.iter().find(|(n, _)| *n == s))
                            .map(|(_, n)| n.trim().to_string())
                            .filter(|n| !n.is_empty())
                            .unwrap_or_else(|| s.to_string())
                    })
                    .collect();
                Group { kind, name, states }
            })
            // A group no slot of the outfit is bound to switches nothing.
            .filter(|g| bound.slots.iter().any(|(_, d)| d.binding == g.kind))
            .collect();
        Accessories {
            list,
            groups,
            bound,
            shoes,
            parts,
        }
    }

    /// The same on the nodes of another scene.
    pub(crate) fn carried(&self, node: &mut dyn FnMut(usize) -> usize) -> Accessories {
        let mut out = self.clone();
        for a in &mut out.list {
            a.root = node(a.root);
        }
        out
    }

    /// Takes in the accessories of another outfit, in the slots after its
    /// own.
    pub(crate) fn join(&mut self, mut other: Accessories) {
        if self.list.is_empty() {
            *self = other;
            return;
        }
        for a in &mut other.list {
            a.slot += self.parts;
        }
        for (slot, _) in &mut other.bound.slots {
            *slot += self.parts;
        }
        self.parts += other.parts;
        self.list.append(&mut other.list);
        self.bound.slots.append(&mut other.bound.slots);
        self.groups.append(&mut other.groups);
    }

    /// Whether each accessory of `list` shows when nothing was switched by
    /// hand: the plugin's states for the clothes as they are and every
    /// custom group in state 0, as a character added in Studio has them.
    pub fn defaults(&self, clothes: &States) -> Vec<bool> {
        let set = states::evaluate(&self.bound, self.shoes, self.parts, |binding| {
            usize::try_from(binding)
                .ok()
                .and_then(|kind| clothes.get(kind))
                .map_or(0, |&s| i64::from(s))
        });
        self.list
            .iter()
            .map(|a| {
                set.iter()
                    .find(|(slot, _)| *slot == a.slot)
                    .is_none_or(|(_, show)| *show)
            })
            .collect()
    }

    /// What `Custom_Groups(kind, state)` sets each slot of the group to.
    pub fn group_at(&self, kind: i64, state: i64) -> Vec<(usize, bool)> {
        states::evaluate(&self.bound, self.shoes, self.parts, |_| state)
            .into_iter()
            .filter(|(slot, _)| self.binding(*slot) == Some(kind))
            .filter(|(slot, _)| self.list.iter().any(|a| a.slot == *slot))
            .collect()
    }

    /// The slots bound to a piece of clothing, which the plugin sets again
    /// whenever that piece changes state (`ChangedOutfit`).
    pub fn bound_to(&self, kind: usize) -> Vec<usize> {
        self.bound
            .slots
            .iter()
            .filter(|(_, d)| d.binding == kind as i64)
            .map(|(slot, _)| *slot)
            .collect()
    }

    fn binding(&self, slot: usize) -> Option<i64> {
        self.bound
            .slots
            .iter()
            .find(|(s, _)| *s == slot)
            .map(|(_, d)| d.binding)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::accessory_states::{Label, Slot};

    fn slot(binding: i64, states: &[[i64; 2]]) -> Slot {
        Slot {
            binding,
            states: states.to_vec(),
            shoe_type: 2,
            parented: false,
        }
    }

    fn accessory(slot: usize) -> Accessory {
        Accessory {
            slot,
            name: String::new(),
            root: slot,
        }
    }

    #[test]
    fn groups_and_clothes_decide_what_shows() {
        let bound = Coordinate {
            slots: vec![
                (1, slot(0, &[[0, 1]])),
                (2, slot(9, &[[1, 2]])),
                (3, slot(9, &[[0, 0]])),
            ],
            names: vec![9, 10],
            labels: vec![(
                9,
                Label {
                    name: "Ribbons".into(),
                    states: vec![(1, "Up".into())],
                },
            )],
        };
        let a = Accessories::new((0..4).map(accessory).collect(), bound, 0, 20);
        // Group 10 has no slot in this outfit.
        assert_eq!(
            a.groups,
            vec![Group {
                kind: 9,
                name: "Ribbons".into(),
                states: vec!["0".into(), "Up".into(), "2".into(), "3".into()],
            }]
        );
        assert_eq!(a.defaults(&[0; 9]), vec![true, true, false, true]);
        let mut top_off = [0; 9];
        top_off[0] = 3;
        assert_eq!(a.defaults(&top_off), vec![true, false, false, true]);
        assert_eq!(a.group_at(9, 1), vec![(2, true), (3, false)]);
        assert_eq!(a.bound_to(0), vec![1]);
    }
}
