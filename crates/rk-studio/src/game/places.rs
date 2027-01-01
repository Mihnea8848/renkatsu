// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Moving the places of a map while the game shows it: each is dragged to
//! where it belongs on the picture, and its position goes into its line of
//! the script.

use std::collections::BTreeMap;

use egui::{Align2, Color32, CursorIcon, Key, Modifiers, PointerButton, Pos2, Rect, Shape, Stroke, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_script::{Position, Reply};

use super::Game;
use crate::keymap::Action;
use crate::screens::Screens;
use crate::state::State;
use crate::widgets::icon_button;
use crate::Look;

type Positions = BTreeMap<String, Option<Position>>;

#[derive(Default)]
pub struct MovePlaces {
    pub on: bool,
    /// Where the places are.
    at: Positions,
    /// What the story knows of that, and whether it has them moved.
    told: Positions,
    moving: bool,
    held: Option<Held>,
    /// The moves made, and how many of them are not taken back.
    moves: Vec<Move>,
    done: usize,
    /// It was said that nothing can be moved here.
    said: bool,
}

/// The place under the pointer's button.
struct Held {
    name: String,
    /// Its position, and where the pointer was, as it was picked up.
    from: Vec2,
    pointer: Pos2,
}

/// Positions as the script has them; None for a place without one.
struct Move {
    name: String,
    before: Option<String>,
    after: Option<String>,
}

impl MovePlaces {
    /// Another story runs, with the scripts as they are saved by now.
    pub fn anew(&mut self) {
        self.told.clear();
        self.moving = false;
        self.held = None;
    }

    /// The story shows its screens again, with the places where they are.
    pub fn shows(&self, screens: &mut Screens) {
        if self.held.is_none() {
            screens.carried = None;
        }
    }

    /// Writes a position into the script. Returns the one that was there.
    fn write(&mut self, ctx: &egui::Context, st: &mut State, name: &str, at: Option<&str>) -> Option<Option<String>> {
        match st.story.place_at(ctx, &st.project, name, at) {
            Ok(had) => {
                self.at.insert(name.to_owned(), at.and_then(rk_script::position));
                Some(had)
            }
            Err(e) => {
                st.log.error(format!("{name} could not be moved: {e:#}"));
                st.say_wrong(format!("{name} could not be moved"));
                None
            }
        }
    }

    fn step(&mut self, ctx: &egui::Context, st: &mut State, back: bool) {
        let next = if back {
            self.done.checked_sub(1)
        } else {
            Some(self.done)
        };
        let Some((i, step)) = next.and_then(|i| Some((i, self.moves.get(i)?))) else {
            return;
        };
        let at = if back { &step.before } else { &step.after };
        let (name, at) = (step.name.clone(), at.clone());
        if self.write(ctx, st, &name, at.as_deref()).is_some() {
            self.done = if back { i } else { i + 1 };
        }
    }
}

/// The button in the game's bar, while a map shows.
pub(super) fn button(ui: &mut Ui, k: &Look, game: &mut Game) {
    if !game.waiting.as_ref().is_some_and(|w| w.ui.map) {
        return;
    }
    let places = &mut game.places;
    if icon_button(ui, k, icon::ARROWS_OUT_CARDINAL, places.on)
        .on_hover_text("Move places")
        .clicked()
    {
        places.on = !places.on;
        places.said = false;
    }
}

/// The keys while the places can be moved. Returns whether one was pressed.
pub(super) fn keys(ctx: &egui::Context, st: &mut State) -> bool {
    let map = |g: &Game| g.places.on && g.waiting.as_ref().is_some_and(|w| w.ui.map);
    if !st.game.as_ref().is_some_and(map) {
        return false;
    }
    let undo = super::pressed(ctx, st, Action::Undo);
    let redo = !undo && super::pressed(ctx, st, Action::Redo);
    let off = ctx.input_mut(|i| i.consume_key(Modifiers::NONE, Key::Escape));
    let Some(mut game) = st.game.take() else { return false };
    if undo || redo {
        game.places.step(ctx, st, undo);
    }
    game.places.on &= !off;
    st.game = Some(game);
    undo || redo || off
}

/// Follows the pointer and the script, over the map that was just drawn.
pub(super) fn show(ui: &Ui, k: &Look, st: &mut State, game: &mut Game, area: &egui::Response) {
    let Some(size) = game.waiting.as_ref().map(|w| Vec2::from(w.ui.size)) else {
        return;
    };
    if game.places.on {
        follow(ui, k, st, game, area, size);
    } else {
        game.places.held = None;
    }
    tell(st, game);
}

/// Tells the story what it does not know yet.
fn tell(st: &mut State, game: &mut Game) {
    let places = &mut game.places;
    let on = places.on;
    if places.at.is_empty() {
        places.at = st.story.playing.positions.clone();
        places.told = places.at.clone();
    }
    if places.held.is_none() {
        for (name, at) in st.story.positions().into_iter().flatten() {
            if let Some(known) = places.at.get_mut(name) {
                *known = *at;
            }
        }
    }
    if game.waiting.as_ref().is_none_or(|w| w.answered) {
        return;
    }
    let new = places
        .at
        .iter()
        .filter(|(name, at)| places.told.get(*name) != Some(*at));
    let new: Positions = new.map(|(name, at)| (name.clone(), *at)).collect();
    if new.is_empty() && places.moving == on {
        if on && game.screens.pins.is_empty() && !std::mem::replace(&mut places.said, true) {
            st.say_wrong("The project's own map screen does not use the positions of the places");
        }
        return;
    }
    places.told.extend(new.clone());
    places.moving = on;
    game.answer(Reply::Places { at: new, moving: on });
}

fn follow(ui: &Ui, k: &Look, st: &mut State, game: &mut Game, area: &egui::Response, size: Vec2) {
    let screen = ui.max_rect();
    let (places, screens) = (&mut game.places, &mut game.screens);
    let Some(pointer) = ui.input(|i| i.pointer.latest_pos()) else {
        return;
    };
    let under = |pos: Pos2| screens.pins.iter().rev().find(|p| p.rect.contains(pos));
    if area.drag_started_by(PointerButton::Primary) {
        let origin = ui.input(|i| i.pointer.press_origin()).unwrap_or(pointer);
        match under(origin) {
            Some(pin) if places.at.contains_key(&pin.name) => {
                places.held = Some(Held {
                    name: pin.name.clone(),
                    from: pin.at,
                    pointer: origin,
                });
            }
            Some(pin) => st.say_wrong(format!("The script calculates the position of {}", pin.name)),
            None => {}
        }
    }
    if let Some(held) = &places.held {
        let by = (pointer - held.pointer) / screens.painted.unit * ui.ctx().pixels_per_point();
        let to = (held.from + by).round().clamp(Vec2::ZERO, size);
        screens.carried = Some((held.name.clone(), to - held.from));
        if area.dragged_by(PointerButton::Primary) {
            ui.ctx().set_cursor_icon(CursorIcon::Grabbing);
            if let Some(pin) = screens.pins.iter().find(|p| p.name == held.name) {
                guides(ui, screen, pin.rect.center());
                label(ui, k, screen, pin.rect, to);
            }
            return;
        }
        let name = held.name.clone();
        places.held = None;
        let after = format!("({}, {})", to.x, to.y);
        match places.write(ui.ctx(), st, &name, Some(&after)) {
            Some(before) => {
                places.moves.truncate(places.done);
                places.moves.push(Move {
                    name,
                    before,
                    after: Some(after),
                });
                places.done += 1;
            }
            None => screens.carried = None,
        }
    } else if let Some(pin) = under(pointer).filter(|_| area.contains_pointer()) {
        ui.ctx().set_cursor_icon(CursorIcon::Grab);
        label(ui, k, screen, pin.rect, pin.at.round());
    }
}

/// Lines across the screen through a point.
fn guides(ui: &Ui, screen: Rect, at: Pos2) {
    let p = ui.painter();
    let lines = [
        [Pos2::new(screen.left(), at.y), Pos2::new(screen.right(), at.y)],
        [Pos2::new(at.x, screen.top()), Pos2::new(at.x, screen.bottom())],
    ];
    for line in lines {
        p.line_segment(line, Stroke::new(1.0, Color32::from_black_alpha(130)));
        let dashes = Stroke::new(1.0, Color32::from_white_alpha(220));
        p.extend(Shape::dashed_line(&line, dashes, 5.0, 4.0));
    }
}

/// A position over its place, or under it at the top of the screen.
fn label(ui: &Ui, k: &Look, screen: Rect, pin: Rect, at: Vec2) {
    let p = ui.painter();
    let text = p.layout_no_wrap(format!("{}, {}", at.x, at.y), k.font(), Color32::WHITE);
    let size = text.size() + Vec2::new(16.0, 8.0);
    let mut around = Align2::CENTER_BOTTOM.anchor_size(pin.center_top() - Vec2::new(0.0, 6.0), size);
    if around.top() < screen.top() {
        around = Align2::CENTER_TOP.anchor_size(pin.center_bottom() + Vec2::new(0.0, 6.0), size);
    }
    p.rect_filled(around, k.radius(), Color32::from_black_alpha(210));
    p.galley(around.min + Vec2::new(8.0, 4.0), text, Color32::WHITE);
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::project::Project;
    use crate::scene::Scene;

    #[test]
    fn a_move_goes_into_the_script_and_back() {
        let root = std::env::temp_dir().join(format!("rk-move-places-{}", std::process::id()));
        std::fs::remove_dir_all(&root).ok();
        let project = Project::create(&root, "Lake").unwrap();
        let file = root.join("Story/script.rks");
        let line = "map \"town\"\nplace \"Lake\" map \"town\" jump start\nlabel start:\n    return\n";
        std::fs::create_dir_all(root.join("Story")).unwrap();
        std::fs::write(&file, line).unwrap();
        let mut st = State::new(project, Scene::new());
        let ctx = egui::Context::default();
        let mut places = MovePlaces::default();

        let had = places.write(&ctx, &mut st, "Lake", Some("(9, 8)"));
        assert_eq!(had, Some(None));
        places.moves.push(Move {
            name: "Lake".into(),
            before: None,
            after: Some("(9, 8)".into()),
        });
        places.done = 1;
        let moved = line.replace("\"town\" jump", "\"town\" at (9, 8) jump");
        let text = |st: &mut State| {
            st.story.save(&st.project, true).unwrap();
            std::fs::read_to_string(&file).unwrap()
        };
        assert_eq!(text(&mut st), moved);
        // A step more than there are does nothing.
        for _ in 0..2 {
            places.step(&ctx, &mut st, true);
            assert_eq!((text(&mut st).as_str(), places.at["Lake"]), (line, None));
        }
        for _ in 0..2 {
            places.step(&ctx, &mut st, false);
            assert_eq!(text(&mut st), moved);
            assert_eq!(places.at["Lake"], rk_script::position("(9, 8)"));
        }
        std::fs::remove_dir_all(&root).unwrap();
    }
}
