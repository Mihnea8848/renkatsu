// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The heel of a shoe that comes without one, from the shape of its sole:
//! how far the foot tips and the body rises for the shoe to stand on the
//! ground instead of in it.

use crate::scene::Scene;
use crate::stiletto::Heel;
use glam::{Mat4, Vec2};

/// Soles less deep in the ground than this are left alone. Shoes made for a
/// flat foot reach up to 8 mm under it.
const DEEP: f32 = 0.01;

/// The heel of the shoe drawn by `renderers`, for the body that wears it.
pub fn heel(scene: &Scene, renderers: &[usize]) -> Option<Heel> {
    let mut points = Vec::new();
    let mut ankle = None;
    for r in renderers.iter().filter_map(|&r| scene.renderers.get(r)) {
        points.extend(r.mesh.positions.iter().map(|p| Vec2::new(p[2], p[1])));
        let mut bones = r.bones.iter().zip(&r.mesh.bind_poses);
        let foot = bones.find_map(|(bone, bind)| {
            let bone = (*bone)?;
            scene.nodes[bone].name.starts_with("cf_j_foot_").then_some((bone, bind))
        });
        ankle = ankle.or(foot);
    }
    let (foot, bind) = ankle?;
    // Stored by rows; glam reads columns.
    let joint = Mat4::from_cols_array(bind).transpose().inverse().w_axis;
    let mut heel = stand(points, Vec2::new(joint.z, joint.y))?;
    heel.height *= scene.world().0[foot].y_axis.length();
    Some(heel)
}

/// Stands a shoe on the ground. Points are forward and up, the shoe as it
/// is on a flat foot; the foot tips around the ankle.
fn stand(mut points: Vec<Vec2>, ankle: Vec2) -> Option<Heel> {
    let deepest = points.iter().map(|p| p.y).fold(f32::MAX, f32::min);
    if deepest > -DEEP {
        return None;
    }
    // The lower hull: what the shoe can rest on.
    points.sort_by(|a, b| a.x.total_cmp(&b.x));
    let mut hull: Vec<Vec2> = Vec::new();
    for p in points {
        while let [.., a, b] = hull[..] {
            if (b - a).perp_dot(p - a) > 0.0 {
                break;
            }
            hull.pop();
        }
        hull.push(p);
    }
    let middle = (hull.first()?.x + hull.last()?.x) / 2.0;
    let rest = hull.windows(2).find(|edge| edge[1].x >= middle)?;
    let along = rest[1] - rest[0];
    let tip = along.y.atan2(along.x);
    let ground = Vec2::from_angle(-tip).rotate(rest[0] - ankle).y + ankle.y;
    Some(Heel {
        ankle: tip.to_degrees(),
        height: -ground,
        ..Default::default()
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use glam::Vec3;

    const ANKLE: Vec2 = Vec2::new(-0.03, 0.08);

    fn shoe(heel: f32, ball: f32) -> Option<Heel> {
        let sole = [
            (-0.1, heel),
            (-0.06, heel),
            (0.0, 0.02),
            (0.07, ball),
            (0.12, ball + 0.03),
        ];
        stand(sole.map(Vec2::from).into(), ANKLE)
    }

    #[test]
    fn a_shoe_for_a_flat_foot_needs_no_heel() {
        assert_eq!(shoe(0.0, 0.0), None);
        assert_eq!(shoe(-0.008, -0.004), None);
    }

    #[test]
    fn a_thick_sole_lifts_without_tipping_the_foot() {
        let heel = shoe(-0.04, -0.04).unwrap();
        assert!(heel.ankle.abs() < 1e-3 && (heel.height - 0.04).abs() < 1e-6);
    }

    #[test]
    fn a_high_heel_tips_the_foot_until_heel_and_ball_touch_the_ground() {
        let heel = shoe(-0.05, 0.0).unwrap();
        assert!((15.0..25.0).contains(&heel.ankle));
        // As `stiletto::pose` turns the foot and lifts the body.
        let turn = glam::Quat::from_rotation_x(heel.ankle.to_radians());
        for (z, y) in [(-0.06, -0.05), (0.07, 0.0)] {
            let from_ankle = Vec3::new(0.0, y - ANKLE.y, z - ANKLE.x);
            assert!(((turn * from_ankle).y + ANKLE.y + heel.height).abs() < 1e-5);
        }
    }

    /// AiComi's skates, 4 cm deep in the ground on a flat foot, stand on
    /// it, and come off without leaving the body in the air.
    #[test]
    fn skates_stand_on_the_ground() {
        use crate::clothes_state::{KINDS, OFF, ON, SHOES_INDOOR};
        use rk_card::Value;
        let Ok(install) = crate::aicomi::shared() else { return };
        let card = crate::aicomi::default_dir().join("DefaultData/0/chara/female/AC_F_009.png");
        let Ok(file) = std::fs::read(card) else { return };
        let mut card = rk_card::aicomi::AicomiCard::parse(&file).unwrap();
        let mut build = |id: i32| {
            for outfit in &mut card.coordinates {
                let Value::Map(clothes) = &mut outfit.clothes else {
                    panic!()
                };
                let parts = clothes.iter_mut().find(|(k, _)| k.as_str() == Some("parts"));
                let Some((_, Value::Array(parts))) = parts else {
                    panic!()
                };
                let Value::Map(shoes) = &mut parts[SHOES_INDOOR] else {
                    panic!()
                };
                let shoe = shoes.iter_mut().find(|(k, _)| k.as_str() == Some("id"));
                shoe.unwrap().1 = id.into();
            }
            crate::aicomi::build(&install, &card, &Default::default()).unwrap()
        };
        let lowest = |c: &crate::Character| {
            let shoes = c.scene.pose().into_iter();
            let shoes = shoes.filter(|d| d.renderer.part == crate::scene::Part::Clothes(SHOES_INDOOR as u8));
            shoes.flat_map(|d| d.positions()).map(|p| p[1]).fold(f32::MAX, f32::min)
        };
        let loafers = build(2);
        assert!(loafers.heels.is_none());
        let mut skates = build(59);
        assert!(lowest(&skates).abs() < 0.001, "{}", lowest(&skates));
        let hips = |c: &crate::Character| c.scene.world().0[c.bones["cf_j_hips"]].w_axis.y;
        assert!(hips(&skates) > hips(&loafers) + 0.03);
        let mut states = [ON; KINDS];
        states[SHOES_INDOOR] = OFF;
        skates.set_clothes(&states);
        assert!((hips(&skates) - hips(&loafers)).abs() < 1e-6);
    }
}
