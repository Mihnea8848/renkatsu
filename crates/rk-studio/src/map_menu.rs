// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Map mode's palette: the map's own controls, at hand without
//! selecting the map: its time of day, its light, the effects that follow
//! it (fog, sun shafts, colour filter) and its walls.

use crate::hint::{self, Hint};
use crate::kinds::Kind;
use crate::scene::{Content, Effect, MapTime, ObjectId, FOG_PRESETS};
use crate::state::{Look, State};
use crate::widgets::{self, flat_button};
use egui::{Pos2, Rect, Ui, Vec2};
use egui_phosphor::regular as icon;
use std::path::Path;

/// The scene's map, if it has one.
fn map_of(st: &State) -> Option<ObjectId> {
    st.doc
        .scene()
        .objects()
        .iter()
        .find(|o| matches!(o.content, Content::Map { .. }))
        .map(|o| o.id)
}

/// The first effect of a kind in the scene.
fn effect_of(st: &State, same: fn(&Effect) -> bool) -> Option<ObjectId> {
    st.doc
        .scene()
        .objects()
        .iter()
        .find(|o| matches!(&o.content, Content::Effect { effect } if same(effect)))
        .map(|o| o.id)
}

fn is_fog(e: &Effect) -> bool {
    matches!(e, Effect::Fog { .. })
}

fn is_shafts(e: &Effect) -> bool {
    matches!(e, Effect::SunShafts { .. })
}

fn is_filter(e: &Effect) -> bool {
    matches!(e, Effect::ColorFilter { .. })
}

/// Edits an object's content in one step of the history; a drag that is
/// still held stays one step.
fn edit(ui: &Ui, st: &mut State, id: ObjectId, change: impl FnOnce(&mut Content)) {
    let Some(mut object) = st.doc.shown(id) else {
        return;
    };
    let before = object.clone();
    change(&mut object.content);
    if object != before {
        let held = ui.input(|i| i.pointer.any_down());
        st.doc.edit_shown(&before, object, held);
    }
}

/// The heading and elevation of the map's own sun of its time of day, as
/// the fields show it before it is turned by hand.
pub(crate) fn own_sun(st: &State) -> [f32; 2] {
    st.live
        .as_ref()
        .and_then(|l| l.map_sun())
        .map_or([0.0, 45.0], |dir| crate::scene::sun_angles(glam::Vec3::from(dir)))
}

/// How the map in `file` looks by day, in the evening and at night, where
/// it has that light.
pub(crate) fn light_pictures(ctx: &egui::Context, st: &mut State, file: &Path) -> [Option<egui::TextureHandle>; 3] {
    let sidecar = st.project.resolve(file);
    let Some(map) = st.map_pictures.sidecar(&sidecar) else {
        return Default::default();
    };
    let game = st.games.ready(&st.project.mods_dir());
    let own = map
        .thumbnail
        .as_ref()
        .and_then(|picture| Some((map.first_time(), sidecar.parent()?.join(picture))));
    MapTime::ALL.map(|t| {
        if !map.times.contains(&t) {
            return None;
        }
        let own = own.as_ref().filter(|(first, _)| *first == t).map(|(_, p)| p.as_path());
        st.map_pictures
            .get(ctx, game.as_deref(), map.scene_bundle(), t, own, st.scripted)
    })
}

/// The sun's heading in degrees in `rect`, with a button at `reset`, while
/// the sun is turned by hand, that gives the map its own back; whether that
/// button was clicked.
pub(crate) fn sun_heading(
    ui: &mut Ui,
    k: &Look,
    rect: Rect,
    id: egui::Id,
    angles: &mut [f32; 2],
    reset: Option<Pos2>,
) -> bool {
    widgets::slider(ui, k, rect, id, &mut angles[0], (0.0, 359.0), 0.5, 0);
    angles[0] = angles[0].rem_euclid(360.0);
    let Some(center) = reset else {
        return false;
    };
    let button = Rect::from_center_size(center, Vec2::splat(18.0));
    let resp = ui
        .interact(button, id.with("own"), egui::Sense::click())
        .on_hover_text("The map's own sun");
    if resp.hovered() {
        ui.painter().rect_filled(button, k.radius(), k.t.control);
    }
    let color = if resp.hovered() { k.t.text_bright } else { k.t.text_dim };
    widgets::glyph(ui.painter(), k, center, icon::ARROW_COUNTER_CLOCKWISE, 13.0, color);
    resp.clicked()
}

/// The sun's elevation over the horizon in degrees in `rect`.
pub(crate) fn sun_elevation(ui: &mut Ui, k: &Look, rect: Rect, id: egui::Id, angles: &mut [f32; 2]) {
    widgets::slider(ui, k, rect, id, &mut angles[1], (-90.0, 90.0), 0.5, 0);
}

/// Which of the fog's presets its settings are, if any.
fn fog_preset(st: &State, id: ObjectId) -> Option<usize> {
    let Some(Content::Effect {
        effect:
            Effect::Fog {
                color,
                height,
                visibility,
                mist,
                ..
            },
    }) = st.doc.shown(id).map(|o| o.content)
    else {
        return None;
    };
    let near = |a: f32, b: f32| (a - b).abs() < 1e-3;
    let same = |x: Option<f32>, y: Option<f32>| match (x, y) {
        (Some(x), Some(y)) => near(x, y),
        (x, y) => x.is_none() && y.is_none(),
    };
    FOG_PRESETS.iter().position(|p| {
        same(visibility, p.visibility)
            && same(mist, p.mist)
            && (p.visibility.is_none() || (color == p.color && near(height, p.height)))
    })
}

fn set_fog_preset(ui: &Ui, st: &mut State, id: ObjectId, preset: usize) {
    let Some(p) = FOG_PRESETS.get(preset) else {
        return;
    };
    edit(ui, st, id, |content| {
        if let Content::Effect {
            effect:
                Effect::Fog {
                    color,
                    height,
                    start_distance,
                    visibility,
                    mist,
                },
        } = content
        {
            *color = p.color;
            *height = p.height;
            *visibility = p.visibility;
            *mist = p.mist;
            *start_distance = 0.0;
        }
    });
}

/// The palette's width for the Map mode: a name and a control a row.
pub const WIDTH: f32 = 300.0;
/// Where a row's control starts, from the palette's left.
const NAME: f32 = 112.0;
/// The rows the palette shows at most, for its height.
const ROWS: f32 = 10.0;

/// The height of the palette's body, under its header.
pub fn height(k: &Look) -> f32 {
    ROWS * (k.field() + 8.0) + 12.0
}

/// A row's control rectangle at `y`, its name painted.
/// What the values of a map do.
pub(crate) fn about(name: &str) -> Option<Hint> {
    let hint = |sign, text| Hint::new(sign, name, text);
    Some(match name {
        "Map" => hint(
            Kind::Map.glyph(),
            "The place the scene stands in. The menu lists the maps of the project.",
        ),
        "Map light" => hint(
            icon::SUN,
            "The light the map was made with, by day, in the evening or at night. Some maps have only one or two of them.",
        ),
        "Sun heading" => hint(
            icon::COMPASS,
            "Where the sun stands around the map, seen from above. Once it is changed, a button before the field gives the map its own sun back.",
        )
        .fact("Default", "The map's own")
        .fact("Range", "0° to 359°"),
        "Sun elevation" => hint(
            icon::SUN_HORIZON,
            "How high the sun stands over the horizon. At 90° it is straight above, below 0° it has set.",
        )
        .fact("Default", "The map's own")
        .fact("Range", "-90° to 90°"),
        "Light intensity" => hint(
            icon::SUN_DIM,
            "How much of the map's own light is left. Lower values make the place darker. Lights of the scene keep their strength.",
        )
        .fact("Default", "1.00")
        .fact("Range", "0.00 to 1.00"),
        "Filter decay" => hint(
            icon::DROP_HALF_BOTTOM,
            "How far the colour filter fades when Light intensity goes down. At 50%, half of the filter is left once the map has no light.",
        )
        .fact("Default", "50%")
        .fact("Range", "0% to 100%"),
        "Hide walls" => hint(
            icon::WALL,
            "Hides the walls between the camera and the scene while the camera is outside of them.",
        )
        .fact("Default", "On"),
        "Fog" => hint(
            icon::CLOUD_FOG,
            "The fog of the scene: none, or one of the list to start from. The fog in the Outliner has all of its values.",
        ),
        "Sun shafts" => hint(
            icon::SUN_HORIZON,
            "The rays of a sun that shines past the edges of things. They show when the camera looks towards it.",
        ),
        "Colour filter" => hint(
            icon::SWATCHES,
            "Shows the scene through a colour filter. Without a choice of its own, the scene has the filter of the map.",
        ),
        _ => return None,
    })
}

fn row(ui: &Ui, k: &Look, area: Rect, y: &mut f32, name: &str) -> Rect {
    let h = k.field() + 8.0;
    let line = Rect::from_min_size(Pos2::new(area.left(), *y), Vec2::new(area.width(), h));
    *y += h;
    widgets::label(
        ui.painter(),
        k,
        Pos2::new(line.left() + 12.0, line.center().y),
        name,
        k.t.text,
    );
    let at = Rect::from_min_max(
        line.left_top() + Vec2::new(12.0, 0.0),
        Pos2::new(line.left() + NAME - 6.0, line.bottom()),
    );
    let explained = hint::rows(ui, Some(about));
    hint::row(ui, k, at, name, false);
    hint::rows(ui, explained);
    Rect::from_min_max(
        Pos2::new(line.left() + NAME, line.top() + 4.0),
        Pos2::new(line.right() - 10.0, line.bottom() - 4.0),
    )
}

/// The Map mode's palette body, in `area` under the palette's header.
pub fn panel(ui: &mut Ui, k: &Look, st: &mut State, area: Rect) {
    let mut y = area.top() + 6.0;
    let Some(map) = map_of(st) else {
        // No map yet: one to add.
        let place = Rect::from_min_size(
            Pos2::new(area.left() + 10.0, y),
            Vec2::new(area.width() - 20.0, k.field()),
        );
        let mut child = ui.new_child(egui::UiBuilder::new().max_rect(place));
        if flat_button(&mut child, k, Some(icon::PLUS), "Add map", false, false).clicked() {
            st.open_map_library();
        }
        return;
    };
    let Some(Content::Map {
        map: file,
        time,
        hide_walls,
        light_intensity,
        filter_decay,
        sun,
        ..
    }) = st.doc.shown(map).map(|o| o.content)
    else {
        return;
    };
    let name = st.doc.scene().get(map).map(|o| o.name.clone()).unwrap_or_default();
    let times = st
        .map_pictures
        .sidecar(&st.project.resolve(&file))
        .map_or_else(Vec::new, |f| f.times.clone());

    // The map's name, and another map.
    let rect = row(ui, k, area, &mut y, "");
    let line = Rect::from_min_max(
        Pos2::new(area.left(), rect.top() - 4.0),
        Pos2::new(area.right(), rect.bottom() + 4.0),
    );
    widgets::glyph(
        ui.painter(),
        k,
        Pos2::new(line.left() + 18.0, line.center().y),
        icon::MAP_TRIFOLD,
        14.0,
        k.t.text_bright,
    );
    widgets::label(
        ui.painter(),
        k,
        Pos2::new(line.left() + 32.0, line.center().y),
        &name,
        k.t.text_bright,
    );
    let change = Rect::from_min_max(
        Pos2::new(line.right() - 118.0, rect.top()),
        Pos2::new(line.right() - 10.0, rect.bottom()),
    );
    let mut child = ui.new_child(
        egui::UiBuilder::new()
            .max_rect(change)
            .layout(egui::Layout::right_to_left(egui::Align::Center)),
    );
    if flat_button(&mut child, k, Some(icon::SWAP), "Change map", false, false).clicked() {
        st.open_map_library();
    }

    let rect = row(ui, k, area, &mut y, "Map light");
    let options: Vec<&str> = MapTime::ALL.iter().map(|t| t.label()).collect();
    let mut chosen = MapTime::ALL.iter().position(|t| *t == time).unwrap_or(0);
    widgets::segmented(ui, k, rect, ui.id().with("map time"), &mut chosen, &options);
    let picked = MapTime::ALL[chosen];
    if picked != time && times.contains(&picked) {
        edit(ui, st, map, |c| {
            if let Content::Map { time, .. } = c {
                *time = picked;
            }
        });
    }

    let mut angles = sun.unwrap_or_else(|| own_sun(st));
    let before = angles;
    let rect = row(ui, k, area, &mut y, "Sun heading");
    let reset = sun.map(|_| Pos2::new(rect.left() - 14.0, rect.center().y));
    let reset = sun_heading(ui, k, rect, ui.id().with("sun heading"), &mut angles, reset);
    let rect = row(ui, k, area, &mut y, "Sun elevation");
    sun_elevation(ui, k, rect, ui.id().with("sun elevation"), &mut angles);
    if reset || angles != before {
        let turned = (!reset).then_some(angles);
        edit(ui, st, map, |c| {
            if let Content::Map { sun, .. } = c {
                *sun = turned;
            }
        });
    }

    let rect = row(ui, k, area, &mut y, "Light intensity");
    let mut value = light_intensity;
    widgets::number(
        ui,
        k,
        rect,
        ui.id().with("map light"),
        &mut value,
        widgets::Marker::None,
        true,
        0.005,
    );
    let value = value.clamp(0.0, 1.0);
    edit(ui, st, map, |c| {
        if let Content::Map { light_intensity, .. } = c {
            *light_intensity = value;
        }
    });

    let rect = row(ui, k, area, &mut y, "Filter decay");
    const STEPS: [f32; 5] = [0.0, 0.25, 0.5, 0.75, 1.0];
    let names = ["None", "25%", "50%", "75%", "100%"];
    let mut chosen = STEPS
        .iter()
        .enumerate()
        .min_by(|a, b| (a.1 - filter_decay).abs().total_cmp(&(b.1 - filter_decay).abs()))
        .map_or(2, |(i, _)| i);
    let was = chosen;
    widgets::combo(ui, k, rect, ui.id().with("map decay"), &mut chosen, &names);
    if chosen != was {
        edit(ui, st, map, |c| {
            if let Content::Map { filter_decay, .. } = c {
                *filter_decay = STEPS[chosen];
            }
        });
    }

    if let Some(fog) = effect_of(st, is_fog) {
        let rect = row(ui, k, area, &mut y, "Fog");
        let mut names = vec!["Off"];
        names.extend(FOG_PRESETS.iter().map(|p| p.name));
        names.push("Custom");
        let on = st.doc.visible(fog);
        let mut chosen = if on {
            fog_preset(st, fog).map_or(names.len() - 1, |p| p + 1)
        } else {
            0
        };
        let was = chosen;
        widgets::combo(ui, k, rect, ui.id().with("map fog"), &mut chosen, &names);
        if chosen != was {
            if chosen == 0 {
                st.doc.switch(&[fog], false);
            } else if chosen <= FOG_PRESETS.len() {
                set_fog_preset(ui, st, fog, chosen - 1);
                st.doc.switch(&[fog], true);
            }
        }
    }
    for (name, which) in [
        ("Sun shafts", effect_of(st, is_shafts)),
        ("Colour filter", effect_of(st, is_filter)),
    ] {
        if let Some(id) = which {
            let rect = row(ui, k, area, &mut y, name);
            let mut on = st.doc.visible(id);
            widgets::checkbox(ui, k, rect, ui.id().with(name), &mut on, "");
            st.doc.switch(&[id], on);
        }
    }
    let rect = row(ui, k, area, &mut y, "Hide walls");
    let mut on = hide_walls;
    widgets::checkbox(ui, k, rect, ui.id().with("map walls"), &mut on, "");
    if on != hide_walls {
        edit(ui, st, map, |c| {
            if let Content::Map { hide_walls, .. } = c {
                *hide_walls = on;
            }
        });
    }
}
