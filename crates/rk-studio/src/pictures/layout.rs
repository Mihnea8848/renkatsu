// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Where each 2D picture of a game goes: its corners on the screen, after
//! every transform around it. The order of the steps is Ren'Py's
//! (renpy/display/accelerator.pyx, MIT).

use glam::{Affine2, Mat2, Mat4, Vec2, Vec3};
use rk_script::pictures::{Fit, Length, Look, Placed, Spot, Turned};
use rk_script::ui::Node;

/// Pictures laid out in a box, the lowest first. Sizes are pixels of the
/// game's own screen.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Sheet {
    pub size: Vec2,
    pub pieces: Vec<Piece>,
    /// How the middle point of its place is found, where that turns with
    /// it: the size before the transform, and the transform.
    turns: Option<(Vec2, Mat4)>,
}

/// One picture: a shape with straight sides, and what is on it.
#[derive(Clone, Debug, PartialEq)]
pub struct Piece {
    /// Each corner, and the part of the picture that is there.
    pub corners: Vec<(Vec2, Vec2)>,
    pub of: Source,
    /// Changes red, green, blue and alpha, times their opacity.
    pub color: Mat4,
    pub nearest: bool,
    /// The image tag it is shown under.
    pub tag: Option<String>,
}

impl Piece {
    /// From a place on the picture to its place in the box.
    pub fn affine(&self) -> Option<Affine2> {
        let [a, b, c] = [0, 1, 2].map(|i| self.corners.get(i));
        let (a, b, c) = (a?, b?, c?);
        let to = Mat2::from_cols(b.0 - a.0, c.0 - a.0);
        let from = Mat2::from_cols(b.1 - a.1, c.1 - a.1);
        let turn = to * (from.determinant().abs() > 1e-9).then(|| from.inverse())?;
        Some(Affine2::from_mat2_translation(turn, a.0 - turn * a.1))
    }
}

#[derive(Clone, Debug, PartialEq)]
pub enum Source {
    White,
    Scene,
    File(String),
    Node(Box<Node>),
    /// Others as one picture, made softer.
    Soft(Box<Sheet>, f32),
    /// From one picture to another.
    Mix(Box<[Sheet; 2]>, f32),
}

/// Tells how big things are.
pub trait Measure {
    fn file(&mut self, file: &str) -> Option<Vec2>;
    /// Something a screen can show, in the space there is.
    fn node(&mut self, node: &Node, space: Vec2) -> Vec2;
    /// Where the 3D view is, on the game's screen: its corner and its size.
    fn scene(&self) -> (Vec2, Vec2);
}

/// How often a picture repeats at most, across and down.
const TILES: u32 = 64;

fn long([pixels, part]: Length, space: f32) -> f32 {
    pixels + part * space
}

fn at(x: Length, y: Length, space: Vec2) -> Vec2 {
    Vec2::new(long(x, space.x), long(y, space.y))
}

fn rect(at: Vec2, size: Vec2) -> Vec<(Vec2, Vec2)> {
    [Vec2::ZERO, Vec2::X, Vec2::ONE, Vec2::Y]
        .map(|c| (at + c * size, c))
        .into()
}

impl Sheet {
    fn one(size: Vec2, of: Source) -> Sheet {
        Sheet {
            size,
            pieces: vec![Piece {
                corners: rect(Vec2::ZERO, size),
                of,
                color: Mat4::IDENTITY,
                nearest: false,
                tag: None,
            }],
            turns: None,
        }
    }

    fn shift(&mut self, by: Vec2) {
        self.each(|at| at + by);
    }

    fn each(&mut self, f: impl Fn(Vec2) -> Vec2) {
        for (at, _) in self.pieces.iter_mut().flat_map(|p| &mut p.corners) {
            *at = f(*at);
        }
    }

    /// Keeps what is inside a box.
    fn clip(&mut self, from: Vec2, to: Vec2) {
        for piece in &mut self.pieces {
            for (normal, far) in [
                (Vec2::X, from.x),
                (Vec2::Y, from.y),
                (Vec2::NEG_X, -to.x),
                (Vec2::NEG_Y, -to.y),
            ] {
                piece.corners = cut(&piece.corners, normal, far);
            }
        }
        self.pieces.retain(|p| p.corners.len() > 2);
    }

    /// Where it goes in `space`.
    fn place(&self, spot: &Spot, space: Vec2) -> Vec2 {
        let [xpos, ypos, xanchor, yanchor] = spot.at;
        let anchor = match self.turns {
            Some((size, m)) => m.transform_point3(at(xanchor, yanchor, size).extend(0.0)).truncate(),
            None => at(xanchor, yanchor, self.size),
        };
        at(xpos, ypos, space) - anchor + Vec2::from(spot.offset)
    }
}

/// The part of a shape on one side of a line.
fn cut(corners: &[(Vec2, Vec2)], normal: Vec2, far: f32) -> Vec<(Vec2, Vec2)> {
    let mut out = Vec::with_capacity(corners.len() + 1);
    for (i, &(p, uv)) in corners.iter().enumerate() {
        let (q, to) = corners[(i + 1) % corners.len()];
        let (here, there) = (p.dot(normal) - far, q.dot(normal) - far);
        if here >= 0.0 {
            out.push((p, uv));
        }
        if (here > 0.0 && there < 0.0) || (here < 0.0 && there > 0.0) {
            let t = here / (here - there);
            out.push((p.lerp(q, t), uv.lerp(to, t)));
        }
    }
    out
}

/// Lays out what a look shows in the space there is.
pub fn lay(look: &Look, space: Vec2, m: &mut dyn Measure) -> Sheet {
    match look {
        Look::Nothing { size } => Sheet {
            size: Vec2::from(*size),
            ..Sheet::default()
        },
        Look::Scene => {
            let (from, size) = m.scene();
            let mut sheet = Sheet::one(size, Source::Scene);
            sheet.shift(from);
            sheet.size = space;
            sheet
        }
        Look::Image { file } => match m.file(file) {
            Some(size) => Sheet::one(size, Source::File(file.clone())),
            None => Sheet::default(),
        },
        Look::Color { color: [r, g, b, a] } => {
            let mut sheet = Sheet::one(space, Source::White);
            sheet.pieces[0].color = Mat4::from_diagonal(glam::Vec4::new(r * a, g * a, b * a, *a));
            sheet
        }
        Look::Screen { node } => Sheet::one(m.node(node, space), Source::Node(node.clone())),
        Look::Fixed { of, size } => {
            let size = size.map_or(space, Vec2::from);
            let mut sheet = Sheet {
                size,
                ..Sheet::default()
            };
            for one in of {
                sheet.pieces.extend(put(one, size, m).pieces);
            }
            sheet
        }
        Look::Mix { old, new, part } => {
            let both = [lay(old, space, m), lay(new, space, m)];
            let size = both[0].size.max(both[1].size);
            Sheet::one(size, Source::Mix(Box::new(both), *part))
        }
        Look::Transform(turned) => transform(turned, space, m),
    }
}

/// Something at its place in `space`.
fn put(placed: &Placed, space: Vec2, m: &mut dyn Measure) -> Sheet {
    let mut sheet = lay(&placed.of, space, m);
    let spot = Spot {
        at: placed.at,
        offset: placed.offset,
    };
    let mut to = sheet.place(&spot, space);
    if let Some(from) = &placed.from {
        to = sheet.place(from, space).lerp(to, placed.part);
    }
    sheet.shift(to);
    if placed.tag.is_some() {
        sheet.pieces.iter_mut().for_each(|p| p.tag = placed.tag.clone());
    }
    sheet
}

fn transform(t: &Turned, space: Vec2, m: &mut dyn Measure) -> Sheet {
    // The space of the child.
    let given = [(t.xsize, space.x), (t.ysize, space.y)].map(|(size, space)| size.map(|s| long(s, space)));
    let space = Vec2::new(given[0].unwrap_or(space.x), given[1].unwrap_or(space.y));
    let mut sheet = lay(&t.of, space, m);

    // Repeating, and turning around as a panorama.
    let one = sheet.size;
    if let Some(tile) = t.tile {
        let [across, down] = tile.map(|n| n.clamp(1, TILES));
        repeat(&mut sheet, across, down, one);
        sheet.size = one * Vec2::new(across as f32, down as f32);
    }
    if let Some(pan) = t.pan {
        let part = |v: Option<f32>| v.map(|d| d.rem_euclid(360.0) / 360.0);
        let [x, y] = pan.map(part);
        repeat(&mut sheet, 1 + x.is_some() as u32, 1 + y.is_some() as u32, one);
        sheet.shift(-one * Vec2::new(x.unwrap_or(0.0), y.unwrap_or(0.0)));
        sheet.size = Vec2::new(
            if x.is_some() { one.x } else { sheet.size.x },
            if y.is_some() { one.y } else { sheet.size.y },
        );
        sheet.clip(Vec2::ZERO, sheet.size);
    }

    let crop = match (t.crop, t.corners) {
        (Some([x, y, w, h]), _) => Some((at(x, y, sheet.size), at(w, h, sheet.size))),
        (None, Some([x1, y1, x2, y2])) => {
            let (a, b) = (at(x1, y1, sheet.size), at(x2, y2, sheet.size));
            Some((a.min(b), a.max(b) - a.min(b)))
        }
        _ => None,
    };
    if let Some((from, size)) = crop {
        let size = size.max(Vec2::ZERO);
        sheet.clip(from, from + size);
        sheet.shift(-from);
        sheet.size = size;
    }

    // Everything else is one matrix.
    let cropped = sheet.size;
    let mut size = cropped;
    let mut matrix = Mat4::IDENTITY;
    if let Some(to) = fitted(t, given, space, size) {
        matrix = Mat4::from_scale((to / size).extend(1.0));
        size = to;
    }
    let zoom = Vec2::from(t.zoom);
    if zoom != Vec2::ONE {
        size *= zoom.abs();
        // One that is mirrored stays in its place.
        let back = Vec2::new(
            if zoom.x < 0.0 { size.x } else { 0.0 },
            if zoom.y < 0.0 { size.y } else { 0.0 },
        );
        matrix = Mat4::from_translation(back.extend(0.0)) * Mat4::from_scale(zoom.extend(1.0)) * matrix;
    }
    if let Some(degrees) = t.rotate {
        let turn = Mat4::from_rotation_z(degrees.to_radians());
        let (sin, cos) = degrees.to_radians().sin_cos();
        let (sin, cos) = (sin.abs(), cos.abs());
        let new = match t.tight {
            true => Vec2::new(size.x * cos + size.y * sin, size.x * sin + size.y * cos),
            false => Vec2::splat(size.length()),
        };
        matrix = about(size / 2.0, new / 2.0, turn) * matrix;
        size = new;
    }
    let middle = t.matrix_at.map_or(size / 2.0, |[x, y]| at(x, y, size));
    for rows in [t.turn, t.matrix].into_iter().flatten() {
        matrix = about(middle, middle, Mat4::from_cols_array(&rows).transpose()) * matrix;
    }
    if matrix != Mat4::IDENTITY {
        sheet.each(|at| matrix.transform_point3(at.extend(0.0)).truncate());
    }
    sheet.size = size;
    sheet.turns = t.anchored.then_some((cropped, matrix));

    if t.blur > 0.0 {
        let turns = sheet.turns;
        sheet = Sheet::one(size, Source::Soft(Box::new(sheet), t.blur));
        sheet.turns = turns;
    }
    let mut color = t
        .color
        .map_or(Mat4::IDENTITY, |c| Mat4::from_cols_array(&c).transpose());
    let alpha = t.alpha.clamp(0.0, 1.0);
    if alpha != 1.0 || t.additive != 0.0 {
        let over = alpha * (1.0 - t.additive.clamp(0.0, 1.0));
        color = Mat4::from_diagonal(glam::Vec4::new(alpha, alpha, alpha, over)) * color;
    }
    for piece in &mut sheet.pieces {
        piece.color = color * piece.color;
        piece.nearest |= t.nearest;
    }
    sheet
}

/// Copies of what is on a sheet, side by side.
fn repeat(sheet: &mut Sheet, across: u32, down: u32, one: Vec2) {
    let pieces = std::mem::take(&mut sheet.pieces);
    for x in 0..across {
        for y in 0..down {
            let by = one * Vec2::new(x as f32, y as f32);
            sheet.pieces.extend(pieces.iter().cloned().map(|mut p| {
                p.corners.iter_mut().for_each(|(at, _)| *at += by);
                p
            }));
        }
    }
}

/// Does `m` about one point, which goes to another.
fn about(from: Vec2, to: Vec2, m: Mat4) -> Mat4 {
    let shift = |by: Vec2| Mat4::from_translation(Vec3::new(by.x, by.y, 0.0));
    shift(to) * m * shift(-from)
}

/// The size `xsize`, `ysize`, `fit` and `maxsize` give; None for its own.
fn fitted(t: &Turned, given: [Option<f32>; 2], space: Vec2, size: Vec2) -> Option<Vec2> {
    if size.x <= 0.0 || size.y <= 0.0 {
        return None;
    }
    let mut times = t.maxsize.map(|[w, h]| (w / size.x).min(h / size.y));
    let [w, h] = given;
    let mut by: Vec<f32> = w.map(|w| w / size.x).into_iter().chain(h.map(|h| h / size.y)).collect();
    if t.fit.is_some() && by.is_empty() {
        by = (space / size).to_array().into();
    }
    if by.is_empty() {
        return times.map(|t| size * t);
    }
    let (least, most) = by.iter().fold((f32::MAX, f32::MIN), |(a, b), v| (a.min(*v), b.max(*v)));
    match t.fit.unwrap_or(Fit::Fill) {
        Fit::ScaleUp => times = Some(most.max(1.0)),
        Fit::ScaleDown => times = Some(least.min(1.0)),
        Fit::Contain => times = Some(least),
        Fit::Cover => times = Some(most),
        Fit::Fill => {}
    }
    match times {
        Some(times) => Some(size * times),
        // One side alone leaves the other as it is.
        None => Some(Vec2::new(
            w.unwrap_or(if h.is_none() { space.x } else { size.x }),
            h.unwrap_or(if w.is_none() { space.y } else { size.y }),
        )),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const SPACE: Vec2 = Vec2::new(1000.0, 100.0);

    /// Every file is 40 by 20.
    struct Known;

    impl Measure for Known {
        fn file(&mut self, file: &str) -> Option<Vec2> {
            (file != "gone").then_some(Vec2::new(40.0, 20.0))
        }

        fn node(&mut self, _: &Node, _: Vec2) -> Vec2 {
            Vec2::new(10.0, 10.0)
        }

        fn scene(&self) -> (Vec2, Vec2) {
            (Vec2::new(-5.0, 0.0), Vec2::new(1010.0, 100.0))
        }
    }

    /// A transform of a picture, as the story sends it.
    fn turned(fields: &str) -> Look {
        look(&format!(
            r#"{{"is": "transform", "of": {{"is": "image", "file": "a"}}, {fields}}}"#
        ))
    }

    fn look(json: &str) -> Look {
        serde_json::from_str(json).unwrap()
    }

    /// The box around what shows, and the size it takes.
    fn bounds(look: &Look) -> [f32; 6] {
        let sheet = lay(look, SPACE, &mut Known);
        let points = || sheet.pieces.iter().flat_map(|p| p.corners.iter().map(|c| c.0));
        let from = points().fold(Vec2::INFINITY, Vec2::min);
        let to = points().fold(Vec2::NEG_INFINITY, Vec2::max);
        [from.x, from.y, to.x, to.y, sheet.size.x, sheet.size.y].map(|v| (v * 100.0).round() / 100.0)
    }

    #[test]
    fn sizes_follow_the_rules_of_fit() {
        let size = |fields: &str| {
            let [.., w, h] = bounds(&turned(fields));
            [w, h]
        };
        assert_eq!(size(r#""xsize": [80, 0]"#), [80.0, 20.0]);
        assert_eq!(size(r#""xsize": [0, 0.5], "ysize": [0, 1]"#), [500.0, 100.0]);
        assert_eq!(size(r#""xsize": [80, 0], "fit": "contain""#), [80.0, 40.0]);
        assert_eq!(
            size(r#""xsize": [80, 0], "ysize": [80, 0], "fit": "contain""#),
            [80.0, 40.0]
        );
        assert_eq!(
            size(r#""xsize": [80, 0], "ysize": [80, 0], "fit": "cover""#),
            [160.0, 80.0]
        );
        assert_eq!(
            size(r#""xsize": [20, 0], "ysize": [80, 0], "fit": "scale-up""#),
            [160.0, 80.0]
        );
        assert_eq!(
            size(r#""xsize": [20, 0], "ysize": [80, 0], "fit": "scale-down""#),
            [20.0, 10.0]
        );
        // Of all the space, without a size.
        assert_eq!(size(r#""fit": "contain""#), [200.0, 100.0]);
        assert_eq!(size(r#""maxsize": [20, 20]"#), [20.0, 10.0]);
    }

    #[test]
    fn a_picture_turns_about_its_middle() {
        assert_eq!(bounds(&turned(r#""zoom": [2, 1]"#)), [0.0, 0.0, 80.0, 20.0, 80.0, 20.0]);
        assert_eq!(
            bounds(&turned(r#""zoom": [-1, 1]"#)),
            [0.0, 0.0, 40.0, 20.0, 40.0, 20.0]
        );
        assert_eq!(
            bounds(&turned(r#""rotate": 90, "tight": true"#)),
            [0.0, 0.0, 20.0, 40.0, 20.0, 40.0]
        );
        // Its box takes any angle, so it does not jump while it turns.
        let whole = (40.0f32 * 40.0 + 20.0 * 20.0).sqrt();
        let [x, y, .., w, h] = bounds(&turned(r#""rotate": 0"#));
        assert!((x - (whole - 40.0) / 2.0).abs() < 0.01 && (y - (whole - 20.0) / 2.0).abs() < 0.01);
        assert!((w - whole).abs() < 0.01 && (h - whole).abs() < 0.01);
        // Clockwise: the first corner goes from the top left to the top right.
        let sheet = lay(&turned(r#""rotate": 90, "tight": true"#), SPACE, &mut Known);
        assert!(sheet.pieces[0].corners[0].0.distance(Vec2::new(20.0, 0.0)) < 0.01);
        // A mirrored one shows its right side first.
        let sheet = lay(&turned(r#""zoom": [-1, 1]"#), SPACE, &mut Known);
        assert_eq!(sheet.pieces[0].corners[0], (Vec2::new(40.0, 0.0), Vec2::ZERO));
    }

    #[test]
    fn a_crop_keeps_that_part_of_the_picture() {
        let cropped = turned(r#""crop": [[10, 0], [0, 0.5], [0, 0.5], [5, 0]]"#);
        assert_eq!(bounds(&cropped), [0.0, 0.0, 20.0, 5.0, 20.0, 5.0]);
        let sheet = lay(&cropped, SPACE, &mut Known);
        let on = |at: Vec2| sheet.pieces[0].corners.iter().find(|c| c.0 == at).unwrap().1;
        assert_eq!(on(Vec2::ZERO), Vec2::new(0.25, 0.5));
        assert_eq!(on(Vec2::new(20.0, 5.0)), Vec2::new(0.75, 0.75));
        let corners = turned(r#""corners": [[30, 0], [20, 0], [10, 0], [0, 0]]"#);
        assert_eq!(bounds(&corners), [0.0, 0.0, 20.0, 20.0, 20.0, 20.0]);
        // Past the picture there is nothing.
        let past = turned(r#""crop": [[-10, 0], [0, 0], [100, 0], [20, 0]]"#);
        assert_eq!(bounds(&past), [10.0, 0.0, 50.0, 20.0, 100.0, 20.0]);
    }

    #[test]
    fn a_picture_repeats_and_goes_round() {
        assert_eq!(
            bounds(&turned(r#""tile": [3, 2]"#)),
            [0.0, 0.0, 120.0, 40.0, 120.0, 40.0]
        );
        let round = turned(r#""pan": [90, null]"#);
        assert_eq!(bounds(&round), [0.0, 0.0, 40.0, 20.0, 40.0, 20.0]);
        let sheet = lay(&round, SPACE, &mut Known);
        assert_eq!(sheet.pieces.len(), 2);
        assert_eq!(sheet.pieces[0].corners[0].1.x, 0.25);
    }

    #[test]
    fn places_and_moves_on_the_way() {
        let at = |fields: &str| {
            let json = format!(r#"{{"is": "fixed", "of": [{{"of": {{"is": "image", "file": "a"}}, {fields}}}]}}"#);
            let [x, y, ..] = bounds(&look(&json));
            [x, y]
        };
        assert_eq!(at(r#""at": [[0, 0.5], [0, 1], [0, 0.5], [0, 1]]"#), [480.0, 80.0]);
        assert_eq!(
            at(r#""at": [[0, 0.5], [0, 1], [0, 0.5], [0, 1]], "offset": [3, -2]"#),
            [483.0, 78.0]
        );
        let moves = r#""at": [[100, 0], [0, 0], [0, 0], [0, 0]], "part": 0.25,
            "from": {"at": [[0, 0], [40, 0], [0, 0], [0, 0]]}"#;
        assert_eq!(at(moves), [25.0, 30.0]);
        // The anchor of one that turns with it is on the picture itself.
        let json = r#"{"is": "fixed", "of": [{"at": [[100, 0], [50, 0], [0, 0], [0, 0]], "of": {"is": "transform",
            "of": {"is": "image", "file": "a"}, "rotate": 90, "anchored": true}}]}"#;
        assert_eq!(bounds(&look(json))[..4], [80.0, 50.0, 100.0, 90.0]);
    }

    #[test]
    fn opacity_and_light_reach_every_picture_inside() {
        let both = r#"{"is": "transform", "alpha": 0.5, "additive": 1, "of": {"is": "fixed", "of": [
            {"at": [[0, 0], [0, 0], [0, 0], [0, 0]], "of": {"is": "image", "file": "a"}},
            {"at": [[0, 0], [0, 0], [0, 0], [0, 0]], "of": {"is": "color", "color": [1, 0.5, 0, 0.5]}}]}}"#;
        let sheet = lay(&look(both), SPACE, &mut Known);
        assert_eq!(sheet.pieces[0].color, Mat4::from_diagonal([0.5, 0.5, 0.5, 0.0].into()));
        assert_eq!(
            sheet.pieces[1].color,
            Mat4::from_diagonal([0.25, 0.125, 0.0, 0.0].into())
        );
        assert_eq!(
            lay(&look(r#"{"is": "image", "file": "gone"}"#), SPACE, &mut Known),
            Sheet::default()
        );
    }

    #[test]
    fn a_tagged_picture_tells_where_a_point_of_it_is() {
        let shown = r#"{"is": "fixed", "of": [{"at": [[100, 0], [50, 0], [0, 0], [0, 0]], "tag": "mia",
            "of": {"is": "transform", "zoom": [-2, 1], "of": {"is": "image", "file": "mia.png"}}}]}"#;
        let sheet = lay(&look(shown), Vec2::new(1920.0, 1080.0), &mut Known);
        let piece = &sheet.pieces[0];
        assert_eq!(piece.tag.as_deref(), Some("mia"));
        let size = Known.file("mia.png").unwrap();
        // Mirrored: its left edge is on the right.
        let at = piece.affine().unwrap().transform_point2(Vec2::new(0.0, 0.5));
        assert!(
            at.distance(Vec2::new(100.0 + 2.0 * size.x, 50.0 + size.y / 2.0)) < 0.01,
            "{at}"
        );
    }
}
