// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What each time of day, weather and event has for every value of a scene,
//! and where that comes from.

use toml::{Table, Value};

use crate::daytimes::{
    effect_type, entry, field_of, fields_of, find, group_of, rows_of, same, value_of, Category, Changes, Time, MAP,
    NONE, ON, SHOWN,
};
use crate::scene::{Content, Document, Effect, MapTime, Object, ObjectId, Scene};

/// Where a value that a time of day changes is changed.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum Set {
    Everywhere,
    Here,
}

/// Where a value can be set: at a time, or in a weather or an event for all
/// day or only at one of the times.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Slot<'a> {
    pub category: Category,
    pub name: &'a str,
    pub at: Option<&'a str>,
}

impl<'a> From<&'a str> for Slot<'a> {
    fn from(name: &'a str) -> Slot<'a> {
        Slot {
            category: Category::Time,
            name,
            at: None,
        }
    }
}

impl<'a> Slot<'a> {
    /// The times themselves, or all day and then each time of a weather or
    /// an event.
    pub fn over(category: Category, name: &'a str, times: &'a [Time]) -> Vec<Slot<'a>> {
        let each = times.iter().map(|t| t.name.as_str());
        if category == Category::Time {
            return each.map(Slot::from).collect();
        }
        let slot = |at| Slot { category, name, at };
        std::iter::once(None).chain(each.map(Some)).map(slot).collect()
    }
}

/// What a value is of.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Part {
    Object(ObjectId),
    /// The map or an effect, whichever object a scene has for it.
    Group(&'static str),
    /// The background sound.
    Sound,
}

/// All that times of day can change in every scene.
pub fn project_parts() -> Vec<Part> {
    let groups = crate::daytimes::groups().map(|g| Part::Group(g.0));
    groups.chain([Part::Sound]).collect()
}

impl From<ObjectId> for Part {
    fn from(id: ObjectId) -> Part {
        Part::Object(id)
    }
}

pub const BACKGROUND: &str = "Background";
pub const VOLUME: &str = "Volume";

/// A value in one slot.
#[derive(Debug, Clone, PartialEq)]
pub struct At {
    /// As all scenes have it that do not change it themselves.
    pub all: Value,
    pub here: Value,
    /// Whether the slot changes it in all scenes, and in the open one.
    pub set: [bool; 2],
}

/// Where a value comes from that a weather or an event has at a time.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Source {
    /// Set for just this time.
    Own,
    AllDay,
    /// From what is below: the time, or the scene.
    Below,
}

impl At {
    pub fn value(&self, place: Set) -> &Value {
        match place {
            Set::Everywhere => &self.all,
            Set::Here => &self.here,
        }
    }

    /// Whether the slot changes what counts for `place`.
    pub fn changed(&self, place: Set) -> bool {
        self.set[0] || (place == Set::Here && self.set[1])
    }

    /// `all_day` is the value of the same weather or event for all day.
    pub fn source(&self, all_day: Option<&At>, place: Set) -> Source {
        for place in [Set::Here, Set::Everywhere].into_iter().filter(|p| *p <= place) {
            if self.set[place as usize] {
                return Source::Own;
            }
            if all_day.is_some_and(|a| a.set[place as usize]) {
                return Source::AllDay;
            }
        }
        Source::Below
    }
}

/// Changes that count where a value is looked up.
struct Layer<'a> {
    changes: &'a Changes,
    place: Set,
    /// Whether they are those of the slot itself, not from below it.
    own: bool,
}

/// A value in a slot, which is `made` in the scene.
fn at(layers: &[Layer], made: &Value, get: &dyn Fn(&Changes) -> Option<Value>) -> At {
    let mut at = At {
        all: made.clone(),
        here: made.clone(),
        set: [false; 2],
    };
    for layer in layers {
        let Some(value) = get(layer.changes) else {
            continue;
        };
        if layer.place == Set::Everywhere {
            at.all = value.clone();
        }
        at.here = value;
        at.set[layer.place as usize] |= layer.own;
    }
    at
}

fn sound_value(changes: &Changes, row: &str) -> Option<Value> {
    match row {
        BACKGROUND => changes.sound.background.clone().map(Value::from),
        _ => changes
            .sound
            .volume
            .map(|v| crate::daytimes::short(f64::from(v).into())),
    }
}

/// The rows of a part, with their value in each slot.
pub type Rows = Vec<(&'static str, Vec<At>)>;

impl Document {
    /// The value a row of Properties shows of an object, at any time.
    #[cfg(test)]
    pub fn value_at<'a>(&self, slot: impl Into<Slot<'a>>, id: ObjectId, row: &str) -> Option<At> {
        self.values_over(&[slot.into()], id, row)?.pop()
    }

    /// The value a row of Properties shows of an object, in each slot.
    pub fn values_over(&self, slots: &[Slot], id: ObjectId, row: &str) -> Option<Vec<At>> {
        let object = self.scene().get(id)?;
        field_of(object, row)?;
        let rows = self.rows_over(slots, id.into());
        rows.into_iter().find(|(name, _)| *name == row).map(|r| r.1)
    }

    /// All that times of day can change in the scene, in the order it is
    /// shown. Effects of the same type have the same values, so only the
    /// first is there.
    pub fn parts(&self) -> Vec<Part> {
        let objects = self.scene().objects();
        let of = |group: &str| objects.iter().find(|o| group_of(&o.content) == Some(group));
        let map = of(MAP).map(|o| Part::Object(o.id));
        let effects = crate::daytimes::groups().filter(|g| g.0 != MAP);
        let effects = effects.map(|(group, _)| of(group).map_or(Part::Group(group), |o| Part::Object(o.id)));
        let lights = objects.iter().filter(|o| matches!(o.content, Content::Light { .. }));
        let mut parts: Vec<Part> = map.into_iter().chain(effects).collect();
        parts.extend(lights.map(|o| Part::Object(o.id)));
        parts.push(Part::Sound);
        parts
    }

    /// The object a part is, or for one that the scene lacks what it would
    /// be, switched off.
    pub fn part_object(&self, part: Part) -> Option<Object> {
        match part {
            Part::Object(id) => self.scene().get(id).cloned(),
            Part::Group(group) => {
                let mut objects = self.scene().objects().iter();
                if let Some(object) = objects.find(|o| group_of(&o.content) == Some(group)) {
                    return Some(object.clone());
                }
                let content = match Effect::all().into_iter().find(|e| effect_type(e) == group) {
                    Some(effect) => Content::Effect { effect },
                    None => Content::map(Default::default(), MapTime::Day),
                };
                let mut scene = Scene::new();
                let id = scene.add(content.label(), content, None);
                scene.get_mut(id)?.visible = false;
                scene.get(id).cloned()
            }
            Part::Sound => None,
        }
    }

    /// Every value of a part in each slot, by the row that shows it.
    pub fn part_over(&self, slots: &[Slot], part: Part) -> Rows {
        let mut rows = self.rows_over(slots, part);
        // The mist has rows of its own only when there is any, and names the
        // height, which is one value for both.
        let none = Value::from(NONE);
        let mist = |(row, values): &(&str, Vec<At>)| *row == "Ground mist" && values.iter().any(|v| v.here != none);
        let mist = rows.iter().any(mist);
        rows.retain(|(row, _)| match *row {
            "Height" => !mist,
            "Mist height" | "Mist visibility" => mist,
            _ => true,
        });
        rows
    }

    fn rows_over(&self, slots: &[Slot], part: Part) -> Rows {
        let layers: Vec<_> = slots.iter().map(|s| self.layers(*s)).collect();
        if part == Part::Sound {
            let made = [(BACKGROUND, Value::from("")), (VOLUME, Value::from(1.0))];
            let over = |row, made| {
                let each = layers.iter().map(|l| at(l, &made, &|c| sound_value(c, row)));
                (row, each.collect())
            };
            return made.into_iter().map(|(row, made)| over(row, made)).collect();
        }
        let Some(object) = self.part_object(part) else {
            return Rows::new();
        };
        let (Some(fields), Ok(table)) = (fields_of(&object), Table::try_from(&object.content)) else {
            return Rows::new();
        };
        let mut rows = Rows::new();
        for field in fields {
            let made = value_of(&object, &table, field.0);
            let get = |c: &Changes| c.values(&object)?.get(field.0).cloned();
            let values: Vec<At> = layers.iter().map(|l| at(l, &made, &get)).collect();
            rows.extend(rows_of(field).iter().map(|row| (*row, values.clone())));
        }
        let own = |group| {
            self.scene()
                .objects()
                .iter()
                .any(|o| group_of(&o.content) == Some(group))
        };
        let lacks = matches!(part, Part::Group(group) if !own(group));
        if let (true, Some((_, shown))) = (lacks, rows.iter_mut().find(|r| r.0 == SHOWN)) {
            // Any value brings it into the scene, unless one switches it off.
            let shows = |layers: &mut dyn Iterator<Item = &Layer>| {
                let shows = layers.fold(None, |shows, layer| match layer.changes.values(&object) {
                    Some(values) => values.get(ON).and_then(Value::as_bool).or(shows).or(Some(true)),
                    None => shows,
                });
                Value::from(shows.unwrap_or(false))
            };
            for (at, layers) in shown.iter_mut().zip(&layers) {
                at.here = shows(&mut layers.iter());
                at.all = shows(&mut layers.iter().filter(|l| l.place == Set::Everywhere));
            }
        }
        rows
    }

    /// The parts that a time, a weather or an event changes for `place`, at
    /// any time of the day.
    pub fn changed_parts(&self, name: &str, parts: &[Part], place: Set) -> Vec<Part> {
        let (project, here) = (find(&self.times.project, name), find(&self.scene().daytimes, name));
        let has = |changes: Option<&Changes>, part: Part| {
            let object = match part {
                Part::Object(id) => self.scene().get(id),
                _ => None,
            };
            let mut layers = changes
                .into_iter()
                .flat_map(|c| std::iter::once(c).chain(c.at.values()));
            layers.any(|c| match (part, object) {
                (Part::Sound, _) => c.sound != Default::default(),
                (Part::Group(group), _) => c.groups.contains_key(group),
                (_, Some(object)) => c.values(object).is_some(),
                _ => false,
            })
        };
        // A light is one scene's, wherever edits go.
        let light = |part: Part| matches!(part, Part::Object(id) if self.scene().get(id).is_some_and(|o| matches!(o.content, Content::Light { .. })));
        let changed = |part: &Part| has(project, *part) || ((place == Set::Here || light(*part)) && has(here, *part));
        parts.iter().copied().filter(changed).collect()
    }

    /// The times that a weather or an event has values of its own for.
    pub fn times_with_values<'a>(&self, name: &str, times: &'a [Time], place: Set) -> Vec<&'a Time> {
        let here = Some(&self.scene().daytimes).filter(|_| place == Set::Here);
        let places = std::iter::once(&self.times.project).chain(here);
        let names: Vec<&String> = places.filter_map(|p| find(p, name)).flat_map(|c| c.at.keys()).collect();
        let has = |time: &&Time| names.iter().any(|n| same(n, &time.name));
        times.iter().filter(has).collect()
    }

    /// What counts in a slot, the weakest first.
    fn layers<'a>(&'a self, slot: Slot) -> Vec<Layer<'a>> {
        let places = [
            (Set::Everywhere, &self.times.project),
            (Set::Here, &self.scene().daytimes),
        ];
        let mut layers = Vec::new();
        let mut add = |changes: Option<&'a Changes>, place, own| {
            layers.extend(changes.map(|changes| Layer { changes, place, own }));
        };
        let time = match slot.category {
            Category::Time => Some(slot.name),
            _ => slot.at.or(self.times.chosen.as_deref()),
        };
        if let Some(time) = time {
            add(find(&self.times.lights, time), Set::Everywhere, false);
            for (place, of) in places {
                add(find(of, time), place, slot.category == Category::Time);
            }
        }
        for category in [Category::Weather, Category::Event] {
            let own = category == slot.category;
            let name = if own {
                Some(slot.name)
            } else {
                self.times.picked(category)
            };
            let Some(name) = name.filter(|_| category <= slot.category) else {
                continue;
            };
            for (place, of) in places {
                let changes = find(of, name);
                add(changes, place, own && slot.at.is_none());
                if !own || slot.at.is_some() {
                    add(changes.and_then(|c| find(&c.at, time?)), place, own);
                }
            }
        }
        layers
    }

    /// The slot that edits are for.
    #[cfg(test)]
    pub fn edited_slot(&self) -> Option<Slot<'_>> {
        let category = self.edited_category()?;
        let only = self.times.only_now && category != Category::Time;
        Some(Slot {
            category,
            name: self.times.picked(category)?,
            at: self.daytime().filter(|_| only),
        })
    }

    /// Gives a slot a value, or takes it out of the slot with None.
    pub fn set_at<'a>(
        &mut self,
        slot: impl Into<Slot<'a>>,
        part: impl Into<Part>,
        row: &str,
        place: Set,
        value: Option<Value>,
        held: bool,
    ) {
        let (slot, part) = (slot.into(), part.into());
        let object = self.part_object(part);
        let field = object.as_ref().and_then(|o| field_of(o, row));
        if field.is_none() && part != Part::Sound {
            return;
        }
        self.one_step(held, |doc| {
            let times = match place {
                Set::Everywhere => &mut doc.times.project,
                Set::Here => doc.daytimes_mut(),
            };
            let changes = entry(times, slot.name);
            let part = changes.part_mut(slot.at);
            if let (Some(object), Some(field)) = (&object, field) {
                if let Some(values) = part.values_mut(object) {
                    match value {
                        Some(value) => values.insert(field.to_owned(), value),
                        None => values.remove(field),
                    };
                }
            } else if row == BACKGROUND {
                part.sound.background = value.and_then(|v| Some(v.as_str()?.to_owned()));
            } else {
                part.sound.volume = value.and_then(|v| Some(v.as_float()? as f32));
            }
            changes.tidy();
            doc.daytimes_mut().retain(|_, changes| *changes != Changes::default());
        });
    }
}
