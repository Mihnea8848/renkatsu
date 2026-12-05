// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Animator panel: the selected character's skeleton, to choose a
//! bone as a click on its ball does. A figure of her body holds the main
//! bones and IK targets; beside it are the rows of her track in the
//! Timeline, by the parts of her body, without their keys: each bone, IK
//! target and value with its key at the playhead.

use crate::panels::toolbar;
use crate::scene::Content;
use crate::state::{Look, State};
use crate::timeline::{self, time, Cells, Kind};
use crate::widgets::{self, glyph};
use egui::{Align2, Pos2, Sense, Ui, Vec2};

/// Draws the panel.
pub fn show(ui: &mut Ui, k: &Look, st: &mut State) {
    let t = &k.t;
    let character = st
        .doc
        .selection()
        .filter(|o| matches!(o.content, Content::Character { .. }))
        .map(|o| (o.id, o.name.clone()));
    toolbar(ui, k, |ui| {
        if let Some((_, name)) = &character {
            let w = widgets::text_width(ui, name, k.font()) + 30.0;
            let (rect, _) = ui.allocate_exact_size(Vec2::new(w, k.field()), Sense::hover());
            let kind = crate::kinds::Kind::Character;
            glyph(
                ui.painter(),
                k,
                Pos2::new(rect.left() + 8.0, rect.center().y),
                kind.glyph(),
                14.0,
                kind.color(),
            );
            widgets::label(
                ui.painter(),
                k,
                Pos2::new(rect.left() + 22.0, rect.center().y),
                name,
                t.text_bright,
            );
            time::gap(ui, k);
        }
        let room = (ui.available_width() - 2.0 * k.field() - 8.0).max(60.0);
        time::filter(ui, k, st, room);
        timeline::more_menu(ui, k, st);
    });
    let area = ui.available_rect_before_wrap();
    let Some((id, _)) = character else {
        ui.painter().text(
            area.center(),
            Align2::CENTER_CENTER,
            "Select a character",
            k.font(),
            t.text_dim,
        );
        return;
    };
    // Her rows, without the head of her track.
    let rows: Vec<_> = timeline::rows(st)
        .into_iter()
        .filter(|r| r.object == id && r.kind != Kind::Object)
        .collect();
    let cells = Cells { row: k.d.row };
    // A figure to choose the main bones and IK targets on, beside the list.
    let side = (area.height() * 0.62 + 44.0).clamp(150.0, 260.0);
    let figure = egui::Rect::from_min_max(area.min, Pos2::new(area.left() + side, area.bottom()));
    ui.painter().rect_filled(figure, 0.0, t.well);
    widgets::hair_v(ui.painter(), figure.right(), figure.top(), figure.bottom(), t.line);
    body(ui, k, st, id, figure);
    let rest = egui::Rect::from_min_max(Pos2::new(figure.right() + 1.0, area.top()), area.max);
    let mut list = ui.new_child(egui::UiBuilder::new().max_rect(rest));
    list.set_clip_rect(rest.intersect(ui.clip_rect()));
    egui::ScrollArea::vertical()
        .id_salt("animator rows")
        .auto_shrink(false)
        .show(&mut list, |ui| {
            for row in &rows {
                let size = Vec2::new(ui.available_width(), cells.height(row));
                let (rect, _) = ui.allocate_exact_size(size, Sense::hover());
                if ui.is_rect_visible(rect) {
                    timeline::name_cell(ui, k, st, row, rect);
                }
            }
        });
    ui.allocate_rect(area, Sense::hover());
}

/// The joints of the figure: the bone, where it sits (across from the
/// middle and down from the top, in heights of the figure), the joint it
/// hangs from and its IK target.
const JOINTS: [(&str, f32, f32, usize, Option<usize>); 25] = [
    ("cf_j_hips", 0.0, 0.50, 0, Some(0)),
    ("cf_j_waist01", 0.0, 0.44, 0, None),
    ("cf_j_spine01", 0.0, 0.37, 1, None),
    ("cf_j_spine02", 0.0, 0.30, 2, None),
    ("cf_j_spine03", 0.0, 0.23, 3, None),
    ("cf_j_neck", 0.0, 0.155, 4, None),
    ("cf_j_head", 0.0, 0.075, 5, None),
    ("cf_j_shoulder_L", 0.075, 0.195, 4, Some(1)),
    ("cf_j_arm00_L", 0.15, 0.21, 7, None),
    ("cf_j_forearm01_L", 0.215, 0.35, 8, Some(2)),
    ("cf_j_hand_L", 0.265, 0.49, 9, Some(3)),
    ("cf_j_shoulder_R", -0.075, 0.195, 4, Some(4)),
    ("cf_j_arm00_R", -0.15, 0.21, 11, None),
    ("cf_j_forearm01_R", -0.215, 0.35, 12, Some(5)),
    ("cf_j_hand_R", -0.265, 0.49, 13, Some(6)),
    ("cf_j_thigh00_L", 0.07, 0.545, 0, Some(7)),
    ("cf_j_leg01_L", 0.08, 0.72, 15, Some(8)),
    ("cf_j_leg03_L", 0.085, 0.89, 16, Some(9)),
    ("cf_j_foot_L", 0.09, 0.945, 17, None),
    ("cf_j_toes_L", 0.12, 0.975, 18, None),
    ("cf_j_thigh00_R", -0.07, 0.545, 0, Some(10)),
    ("cf_j_leg01_R", -0.08, 0.72, 20, Some(11)),
    ("cf_j_leg03_R", -0.085, 0.89, 21, Some(12)),
    ("cf_j_foot_R", -0.09, 0.945, 22, None),
    ("cf_j_toes_R", -0.12, 0.975, 23, None),
];

/// The figure: the body as thick lines, a ball on each main bone and,
/// while IK is on, a square on each IK target. A click chooses what it is
/// on, as a click on its row does.
fn body(ui: &mut Ui, k: &Look, st: &mut State, id: crate::scene::ObjectId, rect: egui::Rect) {
    let t = &k.t;
    let height = rect.height() - 20.0;
    let top = Pos2::new(rect.center().x, rect.top() + 10.0);
    let at = |i: usize| top + Vec2::new(JOINTS[i].1, JOINTS[i].2) * height;
    let p = ui.painter().with_clip_rect(rect);
    let limb = (height * 0.075).clamp(8.0, 18.0);
    let flesh = t.control;
    for (i, joint) in JOINTS.iter().enumerate() {
        let wide = if joint.1 == 0.0 { limb * 1.9 } else { limb };
        p.line_segment([at(joint.3), at(i)], egui::Stroke::new(wide, flesh));
        p.circle_filled(at(i), wide / 2.0, flesh);
    }
    p.circle_filled(at(6), height * 0.062, flesh);
    let ik_on = match st.doc.scene().get(id).map(|o| &o.content) {
        Some(Content::Character { pose_layer, .. }) => pose_layer.as_ref().is_some_and(|l| l.ik_on),
        _ => false,
    };
    let chosen = timeline::chosen(st).filter(|_| st.doc.selected == Some(id));
    let ball = (height * 0.021).clamp(3.0, 5.5);
    let mut pick = None;
    for (i, (bone, _, _, _, target)) in JOINTS.iter().enumerate() {
        if matches!(*bone, "cf_j_foot_L" | "cf_j_foot_R" | "cf_j_spine02") && height < 240.0 {
            continue;
        }
        // An IK target takes its joint's place while IK is on.
        let key = match target.filter(|_| ik_on) {
            Some(target) => rk_chara::pose::ik_key(target),
            None => (*bone).to_owned(),
        };
        let square = ik_on && target.is_some();
        let centre = at(i);
        let hit = egui::Rect::from_center_size(centre, Vec2::splat((ball * 2.0 + 5.0).max(12.0)));
        let label = match target.filter(|_| ik_on) {
            Some(target) => rk_chara::pose::ik_label(target).to_owned(),
            None => crate::bones::pose_label(bone),
        };
        let resp = ui
            .interact(hit, ui.id().with(("figure", i)), Sense::click())
            .on_hover_text(label);
        let on = chosen.as_deref() == Some(key.as_str());
        let keyed = crate::keying::keyed(st, id, &key);
        let (fill, line) = match (on, keyed, resp.hovered()) {
            (true, _, _) => (t.select, egui::Color32::WHITE),
            (_, true, _) => (t.accent, t.accent),
            (_, _, true) => (t.text_bright, t.text_bright),
            _ => (t.input, t.text_dim),
        };
        if square {
            let mark = egui::Rect::from_center_size(centre, Vec2::splat(ball * 2.0));
            widgets::boxed(&p, mark, 1.0, fill, line);
        } else {
            p.circle(centre, ball, fill, egui::Stroke::new(1.0, line));
        }
        if resp.clicked() {
            pick = Some(key);
        }
    }
    if let Some(key) = pick {
        timeline::choose(st, id, &key);
    }
}
