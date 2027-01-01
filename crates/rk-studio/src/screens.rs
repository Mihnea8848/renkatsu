// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Lays out, draws and plays the screens of a game ([`rk_script::Ui`]).
//!
//! Sizes and places follow Ren'Py's rules (renpy/display/layout.py,
//! behavior.py and render.pyx, MIT): what is shown gets the space there is
//! and says how large it is, then its style places it in the space its
//! container gives it. Whole numbers are pixels of the game's own screen
//! size, fractions a part of the space.
//!
//! The game's screen fills the picture whatever its shape: the picture's
//! short side is as long as the screen's, unless the long side would then
//! not fit.

use std::collections::{HashMap, HashSet};
use std::path::PathBuf;
use std::sync::Arc;

use egui::epaint::{ClippedShape, RectShape};
use egui::text::{LayoutJob, TextFormat};
use egui::{
    Align, Color32, CornerRadius, FontFamily, FontId, Galley, Key, Modifiers, Painter, Pos2, Rect, Stroke, StrokeKind,
    TextureHandle, Vec2,
};
use rk_script::ui::{Behind, Color, Fit, KeyAction, Kind, Length, Node, Over, Scrollbar, Style, Thing};
use rk_script::Ui;

use crate::pointing::Spots;
use crate::Look;

/// Seconds a button takes to change its look.
const FADE: f32 = 0.12;

/// What the player did with the screens in a frame.
#[derive(Clone, Debug, PartialEq)]
pub enum Answer {
    /// An action, by its number, with a bar's or an input's value.
    Act(usize, Option<String>),
    /// A click or a key that no screen took: goes on.
    GoOn,
}

/// What the screens keep from one frame to the next.
#[derive(Default)]
pub struct Screens {
    root: PathBuf,
    pictures: HashMap<String, (Option<u64>, Option<TextureHandle>)>,
    plates: crate::plate::Plates,
    fonts: HashSet<String>,
    /// What was typed, by its input.
    typed: HashMap<Place, Typed>,
    /// How far each viewport is scrolled, in pixels.
    scrolled: HashMap<Place, Vec2>,
    /// Each timer's seconds so far, and whether it is over.
    timers: HashMap<Place, (f64, bool)>,
    /// What is under the pointer, or what the arrow keys chose.
    focus: Option<Place>,
    /// Where the parts of each button end.
    ends: HashMap<Place, usize>,
    /// What the pointer holds: a bar or a viewport.
    held: Option<Place>,
    /// How far the line that appears letter by letter is.
    reading: Option<Reading>,
    /// What the story shows now was drawn, so its line is known.
    drawn: bool,
    /// The skip key is held.
    skips: bool,
    /// What could not be shown, to tell once.
    pub warnings: Vec<String>,
    /// The shapes of the last frame, for transitions.
    pub painted: Painted,
    /// What the hotspots outline.
    pub outlined: Vec<Outlined>,
    /// What the hotspots of the next `show` lie over.
    pub spots: Spots,
    /// The places on a map, the topmost last.
    pub pins: Vec<Pin>,
    /// The place the developer moves, and how far, in the game's pixels.
    pub carried: Option<(String, Vec2)>,
}

/// What a hotspot is on, with the colours of its outline and of what is laid
/// over it.
#[derive(Clone, Debug, PartialEq)]
pub struct Outlined {
    pub thing: Thing,
    pub line: Color,
    /// The colour of the thin line around that one.
    pub edge: Color,
    pub fill: Color,
    pub behind: Behind,
}

impl Outlined {
    /// `t` tells how far it is from its idle look to that under the pointer.
    fn at(over: &Over, t: f32) -> Option<Outlined> {
        let clear = |other: Option<Color>| other.map_or([255, 255, 255, 0], |[r, g, b, _]| [r, g, b, 0]);
        let mix = |from: Option<Color>, to: Option<Color>| {
            let (from, to) = (from.unwrap_or(clear(to)), to.unwrap_or(clear(from)));
            std::array::from_fn(|i| egui::lerp(f32::from(from[i])..=f32::from(to[i]), t).round() as u8)
        };
        let line: Color = mix(over.idle_highlight, over.highlight);
        let fill: Color = mix(over.idle_highlight_fill, over.highlight_fill);
        // It comes and goes with the line.
        let [r, g, b, a] = over.highlight_edge.unwrap_or_default();
        let edge = [r, g, b, (u16::from(a) * u16::from(line[3]) / 255) as u8];
        (line[3] > 0 || fill[3] > 0).then(|| Outlined {
            thing: over.thing.clone(),
            line,
            edge,
            fill,
            behind: over.highlight_behind,
        })
    }
}

/// A place on a map, as it was drawn.
pub struct Pin {
    pub name: String,
    pub rect: Rect,
    /// Its position, in the game's pixels.
    pub at: Vec2,
    place: Place,
}

/// A part of a screen: the number of the showing, and which part.
type Place = (u64, usize);

#[derive(Clone, Default)]
struct Typed {
    text: String,
    /// The caret, in characters from the start.
    caret: usize,
    /// The text the story last heard of.
    told: String,
}

/// A line that appears letter by letter.
struct Reading {
    place: Place,
    text: String,
    pace: Pace,
    /// The letters that show, and the next of the line's stops.
    letters: f64,
    stop: usize,
    /// Seconds at that stop.
    waited: f64,
}

/// How a line appears, by its text tags.
#[derive(Debug, Default, PartialEq)]
struct Pace {
    /// From which letter on how many a second appear; 0 for all at once.
    speeds: Vec<(usize, f64)>,
    /// `{w}` and `{p}`: after how many letters it waits, for a click or for
    /// some seconds.
    stops: Vec<(usize, Option<f64>)>,
    letters: usize,
    /// `{fast}`: what shows from the start.
    start: usize,
}

impl Reading {
    fn new(place: Place, text: &str, speed: f64) -> Reading {
        let pace = Pace::new(text, speed);
        let letters = pace.start;
        Reading {
            place,
            text: text.to_owned(),
            stop: pace.stops.iter().filter(|(at, _)| *at < letters).count(),
            letters: letters as f64,
            pace,
            waited: 0.0,
        }
    }

    fn whole(&self) -> bool {
        self.letters >= self.pace.letters as f64 && self.stop == self.pace.stops.len()
    }

    /// Where it stops next.
    fn end(&self) -> f64 {
        self.pace.stops.get(self.stop).map_or(self.pace.letters, |s| s.0) as f64
    }

    fn pass(&mut self, mut dt: f64) {
        while !self.whole() {
            let end = self.end();
            if self.letters < end {
                let at = self.letters as usize;
                let next = self.pace.speeds.iter().find(|s| s.0 > at);
                let to = next.map_or(end, |s| end.min(s.0 as f64));
                let speed = self.pace.speeds.iter().rev().find(|s| s.0 <= at).map_or(0.0, |s| s.1);
                let more = speed * dt;
                if speed > 0.0 && self.letters + more < to {
                    self.letters += more;
                    return;
                }
                if speed > 0.0 {
                    dt -= (to - self.letters) / speed;
                }
                self.letters = to;
                continue;
            }
            let Some((_, Some(seconds))) = self.pace.stops.get(self.stop) else {
                return;
            };
            self.waited += dt;
            if self.waited < *seconds {
                return;
            }
            dt = self.waited - seconds;
            self.waited = 0.0;
            self.stop += 1;
        }
    }

    /// A click: shows it up to where it stops, or goes on from there.
    /// Whether there was anything to do.
    fn hurry(&mut self) -> bool {
        if self.whole() {
            return false;
        }
        if self.letters < self.end() {
            self.letters = self.end();
        } else {
            self.stop += 1;
            self.waited = 0.0;
        }
        true
    }
}

impl Pace {
    fn new(text: &str, speed: f64) -> Pace {
        let mut pace = Pace {
            speeds: vec![(0, speed)],
            ..Pace::default()
        };
        let mut before = vec![speed];
        let mut hidden = false;
        for piece in pieces(text) {
            let at = pace.letters;
            let (name, value) = match piece {
                Piece::Text(text) => {
                    if !hidden {
                        pace.letters += text.chars().count();
                    }
                    continue;
                }
                Piece::Tag(name, value) => (name, value),
            };
            let now = pace.speeds.last().map_or(speed, |s| s.1);
            match name {
                "rt" => hidden = true,
                "/rt" => hidden = false,
                "w" | "p" => {
                    pace.stops.push((at, value.parse().ok()));
                    pace.letters += usize::from(name == "p");
                }
                "vspace" => pace.letters += 1,
                "fast" => {
                    pace.start = at;
                    pace.stops.clear();
                }
                "cps" => {
                    before.push(now);
                    let new = match value.strip_prefix('*') {
                        Some(by) => by.parse::<f64>().map(|by| now * by),
                        None => value.parse(),
                    };
                    pace.speeds.push((at, new.unwrap_or(now)));
                }
                "/cps" => pace.speeds.push((at, before.pop().unwrap_or(speed))),
                _ => {}
            }
        }
        pace
    }
}

/// Whether the screens take what the player does.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Hears {
    Yes,
    /// The story is busy with the last answer. What is typed is kept, and
    /// what is held stays held.
    Soon,
    /// The game is paused.
    No,
    /// Nothing the player does, as something is typed elsewhere; the game
    /// itself goes on.
    Away,
}

/// Something the pointer or the keys can act on.
struct Hit {
    place: Place,
    rect: Rect,
    does: Does,
    /// The name of its screen.
    screen: String,
    /// It is in a screen under a modal one.
    under: bool,
    over: Option<Pointed>,
}

/// How a hotspot is pointed at: by the shape of what it lies over, or by
/// what it shows itself.
struct Pointed {
    on: bool,
    parts: Vec<Rect>,
}

impl Hit {
    fn has(&self, pos: Pos2) -> bool {
        match &self.over {
            Some(over) => over.on || over.parts.iter().any(|r| r.contains(pos)),
            None => self.rect.contains(pos),
        }
    }
}

#[derive(Clone)]
enum Does {
    Press {
        action: usize,
        alternate: Option<usize>,
        hovered: Option<usize>,
        unhovered: Option<usize>,
        keys: Vec<String>,
        on_focus: Vec<KeyAction>,
    },
    Slide {
        action: usize,
        range: f64,
        value: f64,
        /// Where the value runs along, without its ends.
        along: Rect,
        vertical: bool,
        flipped: bool,
    },
    Scroll {
        /// How far it goes.
        over: Vec2,
        wheel: bool,
        draggable: bool,
    },
    /// A scrollbar of the viewport `of`.
    Scrollbar {
        of: Place,
        over: f32,
        along: Rect,
        vertical: bool,
    },
    Type {
        changed: Option<usize>,
        entered: Option<usize>,
        length: Option<usize>,
        allow: Option<String>,
        exclude: Option<String>,
    },
}

/// Something with its size, ready to draw.
struct Laid<'a> {
    style: &'a Style,
    size: Vec2,
    place: Place,
    /// For a hotspot: where it is on the screen, and whether what it lies
    /// over is under the pointer.
    over: Option<(Vec2, bool)>,
    what: What<'a>,
}

enum What<'a> {
    Nothing,
    Fill(Color),
    Text(Block),
    /// A texture, and the part of it that shows.
    Picture(egui::TextureId, Rect),
    Frame {
        texture: egui::TextureId,
        natural: Vec2,
        borders: [f32; 4],
    },
    /// Children, each with where it is from the top left.
    Group(Vec<(Vec2, Laid<'a>)>),
    Window(Box<Window<'a>>),
    Bar(Box<Bar<'a>>),
    Viewport(Box<View<'a>>),
    Input {
        block: Block,
        caret: Rect,
        does: Does,
    },
    Transform {
        alpha: f32,
        zoom: Vec2,
        child: Option<Box<Laid<'a>>>,
    },
}

struct Block {
    galley: Arc<Galley>,
    /// From the block's top left to where the galley draws from, in points.
    offset: Vec2,
    /// Letters drawn twice, for a font that has no bold of its own.
    heavy: bool,
}

struct Window<'a> {
    /// The box without its margins.
    inner: Rect,
    back: Option<(Vec2, Laid<'a>)>,
    children: Vec<(Vec2, Laid<'a>)>,
    front: Option<(Vec2, Laid<'a>)>,
    button: Option<&'a rk_script::ui::Button>,
    /// Its other look, and how far it has changed to it.
    over: Option<(f32, Laid<'a>)>,
}

struct Bar<'a> {
    parts: Vec<(Vec2, Laid<'a>)>,
    does: Option<Does>,
    along: Rect,
}

struct View<'a> {
    rect: Rect,
    scrolled: Vec2,
    over: Vec2,
    child: Option<Box<Laid<'a>>>,
    wheel: bool,
    draggable: bool,
    bars: Vec<(Vec2, Laid<'a>)>,
}

/// Lays out one frame.
struct Layout<'a, 'k> {
    ctx: egui::Context,
    k: &'k Look,
    kept: &'k mut Screens,
    serial: u64,
    /// The next part's number.
    next: usize,
    /// The viewports and inputs so far, whose numbers stay the same while
    /// what is around them changes.
    lasting: usize,
    /// Points to a pixel of the game's screen, across and down.
    scale: Vec2,
    /// Laying out the look under the pointer.
    hover: bool,
    /// The line that appears letter by letter is in it.
    slow: bool,
    spots: &'k Spots,
    /// Where the screen is.
    screen: Rect,
    marker: std::marker::PhantomData<&'a ()>,
}

/// What `show` drew.
#[derive(Default)]
pub struct Painted {
    /// The shapes of each screen, and whether it goes with the interaction.
    pub screens: Vec<(bool, Vec<ClippedShape>)>,
    /// Where they are among those of the layer.
    place: Option<(egui::LayerId, usize, usize)>,
    /// Pixels to a pixel of the game's own screen.
    pub unit: f32,
}

impl Painted {
    /// Takes them off the window, as a transition draws them.
    pub fn take_back(&self, ctx: &egui::Context) {
        let Some((layer, from, to)) = self.place else { return };
        ctx.graphics_mut(|g| {
            let list = g.entry(layer);
            (from..to).for_each(|i| list.reset_shape(egui::layers::ShapeIdx(i)));
        });
    }
}

/// Points to a pixel of the game's own screen, where it shows in `rect`.
pub fn unit(shown: &Ui, rect: Rect) -> f32 {
    let side = |v: Vec2| (v.min_elem().max(1.0), v.max_elem().max(1.0));
    let (short, long) = side(Vec2::from(shown.size));
    let (across, along) = side(rect.size());
    (across / short).min(along / long)
}

/// The numbers of viewports and inputs start here.
const LASTING: usize = 1 << 32;

impl Screens {
    pub fn new(root: PathBuf) -> Screens {
        Screens {
            root,
            ..Screens::default()
        }
    }

    /// The story shows its screens anew, not the same ones after an
    /// action: what the arrow keys chose and what was typed is over.
    pub fn begin(&mut self) {
        self.focus = None;
        self.typed.clear();
        self.drawn = false;
    }

    /// Shows the screens in `rect`, and gives what the player did.
    /// `area` is what gets the clicks on the picture; unless it
    /// `hears`, nothing answers and no time passes.
    pub fn show(
        &mut self,
        ui: &egui::Ui,
        k: &Look,
        shown: &Ui,
        rect: Rect,
        area: &egui::Response,
        hears: Hears,
    ) -> Option<Answer> {
        let spots = std::mem::take(&mut self.spots);
        let ctx = ui.ctx().clone();
        let unit = unit(shown, rect);
        let space = rect.size() / unit;
        self.outlined.clear();

        // The game menu hides the game, but its line stays as it is.
        let dt = ctx.input(|i| i.stable_dt).min(0.1) as f64;
        if let Some(reading) = self.reading.as_mut().filter(|_| !shown.menu && hears != Hears::No) {
            reading.pass(dt);
        }
        let mut hits = Vec::new();
        self.pins.clear();
        let mut slow = false;
        let layer = ui.layer_id();
        let drawn = || ctx.graphics_mut(|g| g.entry(layer).next_idx().0);
        let first = drawn();
        let mut painted = Vec::new();
        for screen in &shown.screens {
            let from = drawn();
            let mut layout = Layout {
                ctx: ctx.clone(),
                k,
                kept: self,
                serial: screen.serial,
                next: 0,
                lasting: LASTING,
                scale: Vec2::splat(unit),
                hover: false,
                slow: false,
                spots: &spots,
                screen: rect,
                marker: std::marker::PhantomData,
            };
            let laid = layout.children(&screen.children, space);
            slow |= layout.slow;
            if screen.modal {
                hits.iter_mut().for_each(|h: &mut Hit| h.under = true);
            }
            let mut draw = Draw {
                pins: &mut self.pins,
                painter: ui.painter().with_clip_rect(rect.intersect(ui.clip_rect())),
                hits: &mut hits,
                screen: &screen.name,
                corner: rect.min,
                blink: ctx.input(|i| i.time) % 1.0 < 0.6,
            };
            for (at, child) in &laid {
                draw.laid(child, rect.min + *at * unit, Vec2::splat(unit));
            }
            let shapes = ctx.graphics_mut(|g| g.entry(layer).all_entries().skip(from).cloned().collect());
            painted.push((screen.passing, shapes));
        }
        self.painted = Painted {
            screens: painted,
            place: Some((layer, first, drawn())),
            unit: unit * ctx.pixels_per_point(),
        };

        self.drawn = true;
        // What is no longer shown is forgotten, but not what the game menu
        // hides.
        if !shown.menu {
            let serials: HashSet<u64> = shown.screens.iter().map(|s| s.serial).collect();
            self.scrolled.retain(|p, _| serials.contains(&p.0));
            self.timers.retain(|p, _| serials.contains(&p.0));
            if !slow {
                self.reading = None;
            }
        }

        match hears {
            Hears::Yes => {}
            Hears::Soon => {
                self.typing(&ctx, &hits, false);
                return None;
            }
            Hears::No => {
                self.held = None;
                return None;
            }
            Hears::Away => {
                self.held = None;
                return self.timers(shown, dt);
            }
        }
        let timed = self.timers(shown, dt);
        self.pointer(&ctx, &hits, area, unit)
            .or_else(|| self.keys(&ctx, shown, &hits))
            .or_else(|| self.others(&ctx, shown, &hits, area))
            .or(timed)
            .or_else(|| self.outside(&ctx, shown, area))
    }

    /// The shapes of something a screen can show, apart from any screen,
    /// from the corner, and its size. `unit`: pixels to one of the game's.
    pub fn piece(&mut self, ui: &egui::Ui, k: &Look, node: &Node, space: Vec2, unit: f32) -> (Vec<ClippedShape>, Vec2) {
        let ctx = ui.ctx().clone();
        let scale = Vec2::splat(unit / ctx.pixels_per_point());
        let mut layout = Layout {
            ctx: ctx.clone(),
            k,
            kept: self,
            // No screen has it.
            serial: u64::MAX,
            next: 0,
            lasting: LASTING,
            scale,
            hover: false,
            slow: false,
            spots: &Spots::default(),
            screen: Rect::NOTHING,
            marker: std::marker::PhantomData,
        };
        let laid = layout.node(node, space);
        let size = laid.size;
        let layer = egui::LayerId::new(egui::Order::Background, egui::Id::new("game picture"));
        let mut draw = Draw {
            pins: &mut Vec::new(),
            painter: Painter::new(ctx.clone(), layer, Rect::EVERYTHING),
            hits: &mut Vec::new(),
            screen: "",
            corner: Pos2::ZERO,
            blink: false,
        };
        draw.laid(&laid, Pos2::ZERO, scale);
        // They are for the picture alone, not for the window.
        let shapes = ctx.graphics_mut(|g| {
            let list = g.entry(layer);
            let shapes: Vec<ClippedShape> = list.all_entries().cloned().collect();
            (0..shapes.len()).for_each(|i| list.reset_shape(egui::layers::ShapeIdx(i)));
            shapes
        });
        let drawn = |s: &ClippedShape| !matches!(s.shape, egui::Shape::Noop);
        (shapes.into_iter().filter(drawn).collect(), size)
    }

    /// Whether the line on show is there whole.
    pub fn whole(&self) -> bool {
        self.reading.as_ref().is_none_or(Reading::whole)
    }

    /// How far the line shows: which of its parts, as `{w}` and `{p}` make
    /// them, and whether all of that is there. None until it was drawn.
    pub fn shows(&self) -> Option<(usize, bool)> {
        let whole = (usize::MAX, true);
        let far = |r: &Reading| (r.stop, r.letters >= r.end());
        self.drawn.then(|| self.reading.as_ref().map_or(whole, far))
    }

    /// Whether the line changes no more until the player does something.
    pub fn still(&self) -> bool {
        self.reading
            .as_ref()
            .is_none_or(|r| r.letters >= r.end() && r.pace.stops.get(r.stop).is_none_or(|s| s.1.is_none()))
    }

    /// The player wants the rest of the line. False if it is there.
    pub fn hurry(&mut self) -> bool {
        self.reading.as_mut().is_some_and(Reading::hurry)
    }

    /// The keys that work whatever shows, such as going back with the
    /// wheel, unless a screen took them or is modal.
    fn others(&mut self, ctx: &egui::Context, shown: &Ui, hits: &[Hit], area: &egui::Response) -> Option<Answer> {
        let act = |name: &str| {
            let key = shown.keys.iter().find(|k| k.key == name)?;
            Some(Answer::Act(key.action, None))
        };
        // The key for skipping counts while it is held, and starts again
        // where skipping stopped by itself.
        let held = ctx.input(|i| i.modifiers.ctrl);
        let was = std::mem::replace(&mut self.skips, held);
        if was && !held {
            return act("stop_skipping");
        }
        if shown.screens.iter().any(|s| s.modal) {
            return None;
        }
        if held && act("stop_skipping").is_none() {
            return act("skip");
        }
        let (pressed, pos, wheel) = ctx.input(|i| {
            let pressed: Vec<(Key, Modifiers)> = i.events.iter().filter_map(press).collect();
            let wheel = i.events.iter().find_map(|e| match e {
                egui::Event::MouseWheel { delta, .. } if delta.y != 0.0 => Some(delta.y),
                _ => None,
            });
            (pressed, i.pointer.latest_pos(), wheel)
        });
        if !ctx.text_edit_focused() {
            let key = shown.keys.iter().find(|k| pressed.iter().any(|p| is_key(&k.key, *p)));
            if let Some(key) = key {
                return Some(Answer::Act(key.action, None));
            }
        }
        if area.secondary_clicked() {
            return act("game_menu");
        }
        let scrolls =
            |h: &Hit| matches!(h.does, Does::Scroll { wheel: true, .. }) && pos.is_some_and(|p| h.rect.contains(p));
        match wheel.filter(|_| area.contains_pointer() && !hits.iter().any(scrolls)) {
            Some(up) if up > 0.0 => act("rollback"),
            Some(_) => act("rollforward"),
            None => None,
        }
    }

    fn timers(&mut self, shown: &Ui, dt: f64) -> Option<Answer> {
        let mut answer = None;
        for screen in &shown.screens {
            for (i, timer) in screen.timers.iter().enumerate() {
                let (seconds, over) = self.timers.entry((screen.serial, i)).or_default();
                if *over {
                    continue;
                }
                *seconds += dt;
                if *seconds >= timer.seconds && answer.is_none() {
                    answer = Some(Answer::Act(timer.action, None));
                    if timer.repeat {
                        *seconds = 0.0;
                    } else {
                        *over = true;
                    }
                }
            }
        }
        answer
    }

    fn pointer(&mut self, ctx: &egui::Context, hits: &[Hit], area: &egui::Response, unit: f32) -> Option<Answer> {
        let (moved, down, pos, wheel) = ctx.input(|i| {
            (
                i.pointer.delta() != Vec2::ZERO,
                i.pointer.primary_down(),
                i.pointer.latest_pos(),
                i.smooth_scroll_delta(),
            )
        });
        let over = area.contains_pointer().then_some(pos).flatten();
        let at = |wanted: &dyn Fn(&Does) -> bool| {
            let pos = over?;
            hits.iter().rev().find(|h| !h.under && h.has(pos) && wanted(&h.does))
        };
        let pressing = |d: &Does| matches!(d, Does::Press { .. } | Does::Slide { .. } | Does::Scrollbar { .. });
        let on = at(&pressing);

        // The pointer and the arrow keys share one focus: the last to
        // move has it.
        let was = self.focus;
        if moved || area.clicked() {
            self.focus = on.map(|h| h.place);
        }

        // Scrolling, which the story does not hear of.
        if wheel != Vec2::ZERO {
            if let Some(hit) = at(&|d| matches!(d, Does::Scroll { wheel: true, .. })) {
                if let Does::Scroll { over, .. } = &hit.does {
                    let by = if over.y > 0.0 {
                        Vec2::new(0.0, wheel.y)
                    } else {
                        Vec2::new(wheel.x + wheel.y, 0.0)
                    };
                    let to = self.scrolled.entry(hit.place).or_default();
                    *to = (*to - by / unit).clamp(Vec2::ZERO, *over);
                }
            }
        }

        // Holding a bar, a scrollbar or a viewport.
        let start = area.is_pointer_button_down_on() && self.held.is_none();
        if start {
            let hold = on.or_else(|| at(&|d| matches!(d, Does::Scroll { draggable: true, .. })));
            self.held = hold.map(|h| h.place);
        }
        if !down {
            self.held = None;
        }
        let held = self.held.and_then(|p| hits.iter().find(|h| h.place == p));
        if let (Some(hit), Some(pos)) = (held, pos) {
            match &hit.does {
                Does::Slide {
                    action,
                    range,
                    value,
                    along,
                    vertical,
                    flipped,
                } => {
                    let part = part_of(pos, *along, *vertical);
                    let part = if *flipped { 1.0 - part } else { part };
                    let new = part as f64 * range;
                    // Small moves do not trouble the story.
                    if (new - value).abs() > range / 1000.0 && (start || moved) {
                        return Some(Answer::Act(*action, Some(new.to_string())));
                    }
                }
                Does::Scrollbar {
                    of,
                    over,
                    along,
                    vertical,
                } => {
                    let to = part_of(pos, *along, *vertical) * over;
                    let scrolled = self.scrolled.entry(*of).or_default();
                    match vertical {
                        true => scrolled.y = to,
                        false => scrolled.x = to,
                    }
                }
                Does::Scroll { over, .. } => {
                    let by = ctx.input(|i| i.pointer.delta()) / unit;
                    let to = self.scrolled.entry(hit.place).or_default();
                    *to = (*to - by).clamp(Vec2::ZERO, *over);
                }
                _ => {}
            }
        }

        if let Some(Does::Press { action, alternate, .. }) = on.map(|h| &h.does) {
            if area.clicked() {
                return Some(Answer::Act(*action, None));
            }
            if let Some(alternate) = alternate.filter(|_| area.secondary_clicked()) {
                return Some(Answer::Act(alternate, None));
            }
        }
        if self.focus != was {
            let find = |p: Option<Place>| p.and_then(|p| hits.iter().find(|h| h.place == p)).map(|h| &h.does);
            if let Some(Does::Press { hovered: Some(a), .. }) = find(self.focus) {
                return Some(Answer::Act(*a, None));
            }
            if let Some(Does::Press { unhovered: Some(a), .. }) = find(was) {
                return Some(Answer::Act(*a, None));
            }
        }
        None
    }

    fn keys(&mut self, ctx: &egui::Context, shown: &Ui, hits: &[Hit]) -> Option<Answer> {
        if ctx.text_edit_focused() {
            return None;
        }
        let answer = self.typing(ctx, hits, true);
        if answer.is_some() {
            return answer;
        }
        let open: Vec<&Hit> = hits.iter().filter(|h| !h.under).collect();
        let pressed: Vec<(Key, Modifiers)> = ctx.input(|i| i.events.iter().filter_map(press).collect());
        if pressed.is_empty() {
            return None;
        }
        // The topmost screen's keys first, down to a modal one.
        for screen in shown.screens.iter().rev() {
            for KeyAction { key, action } in &screen.keys {
                if key != "dismiss" && pressed.iter().any(|p| is_key(key, *p)) {
                    return Some(Answer::Act(*action, None));
                }
            }
            if screen.modal {
                break;
            }
        }
        let buttons: Vec<&&Hit> = open.iter().filter(|h| matches!(h.does, Does::Press { .. })).collect();
        for hit in &buttons {
            if let Does::Press { action, keys, .. } = &hit.does {
                if keys.iter().any(|k| pressed.iter().any(|p| is_key(k, *p))) {
                    return Some(Answer::Act(*action, None));
                }
            }
        }
        if let Some(Does::Press { on_focus, .. }) =
            buttons.iter().find(|h| Some(h.place) == self.focus).map(|h| &h.does)
        {
            if let Some(key) = on_focus.iter().find(|k| pressed.iter().any(|p| is_key(&k.key, *p))) {
                return Some(Answer::Act(key.action, None));
            }
        }
        for (key, modifiers) in pressed {
            if !modifiers.is_none() {
                continue;
            }
            let focused = buttons.iter().find(|h| Some(h.place) == self.focus);
            match key {
                Key::ArrowDown | Key::ArrowUp | Key::ArrowLeft | Key::ArrowRight => {
                    let rects: Vec<Rect> = buttons.iter().map(|h| h.rect).collect();
                    let from = focused.map(|h| h.rect);
                    if let Some(i) = step(&rects, from, key) {
                        self.focus = Some(buttons[i].place);
                    }
                }
                Key::Enter => {
                    if let Some(Does::Press { action, .. }) = focused.map(|h| &h.does) {
                        return Some(Answer::Act(*action, None));
                    }
                }
                _ => {
                    // The digits choose in a menu.
                    let Some(digit) = DIGITS.iter().position(|d| *d == key) else {
                        continue;
                    };
                    let choice = buttons.iter().filter(|h| h.screen == "choice").nth(digit);
                    if let Some(Does::Press { action, .. }) = choice.map(|h| &h.does) {
                        return Some(Answer::Act(*action, None));
                    }
                }
            }
        }
        None
    }

    /// The topmost input takes what is typed; only one that `tells` gives
    /// an answer.
    fn typing(&mut self, ctx: &egui::Context, hits: &[Hit], tells: bool) -> Option<Answer> {
        let input = |h: &&Hit| !h.under && matches!(h.does, Does::Type { .. });
        let hit = hits.iter().rev().find(input).filter(|_| !ctx.text_edit_focused())?;
        let Does::Type {
            changed,
            entered,
            length,
            allow,
            exclude,
        } = &hit.does
        else {
            return None;
        };
        let typed = self.typed.entry(hit.place).or_default();
        let mut chars: Vec<char> = typed.text.chars().collect();
        let mut caret = typed.caret.min(chars.len());
        let mut enter = false;
        let takes = |c: char| {
            !c.is_control()
                && allow.as_ref().is_none_or(|a| a.is_empty() || a.contains(c))
                && exclude.as_ref().is_none_or(|e| !e.contains(c))
        };
        for event in ctx.input(|i| i.events.clone()) {
            match event {
                egui::Event::Text(text) | egui::Event::Paste(text) => {
                    for c in text.chars().filter(|c| takes(*c)) {
                        if length.is_none_or(|l| chars.len() < l) {
                            chars.insert(caret, c);
                            caret += 1;
                        }
                    }
                }
                egui::Event::Key { key, pressed: true, .. } => match key {
                    Key::Backspace if caret > 0 => {
                        caret -= 1;
                        chars.remove(caret);
                    }
                    Key::Delete if caret < chars.len() => {
                        chars.remove(caret);
                    }
                    Key::ArrowLeft => caret = caret.saturating_sub(1),
                    Key::ArrowRight => caret = (caret + 1).min(chars.len()),
                    Key::Home => caret = 0,
                    Key::End => caret = chars.len(),
                    Key::Enter => enter = true,
                    _ => {}
                },
                _ => {}
            }
        }
        let text: String = chars.into_iter().collect();
        typed.text = text.clone();
        typed.caret = caret;
        if !tells {
            return None;
        }
        let new = text != typed.told;
        typed.told = text.clone();
        match (enter, entered, new, changed) {
            (true, Some(action), ..) => Some(Answer::Act(*action, Some(text))),
            (_, _, true, Some(action)) => Some(Answer::Act(*action, Some(text))),
            _ => None,
        }
    }

    /// A click or a key that nothing took.
    fn outside(&self, ctx: &egui::Context, shown: &Ui, area: &egui::Response) -> Option<Answer> {
        let key = !ctx.text_edit_focused()
            && ctx.input(|i| {
                i.events.iter().any(|e| {
                    matches!(e, egui::Event::Key { key: Key::Enter | Key::Space, pressed: true, repeat: false, modifiers, .. }
                        if modifiers.is_none())
                })
            });
        if !key && !area.clicked() {
            return None;
        }
        for screen in shown.screens.iter().rev() {
            if let Some(dismiss) = screen.keys.iter().find(|k| k.key == "dismiss") {
                return Some(Answer::Act(dismiss.action, None));
            }
            if screen.modal {
                return None;
            }
        }
        Some(Answer::GoOn)
    }

    /// `made`: when the save it is of was made. Such a picture is there a
    /// moment later than the save, and another one can take its place.
    fn picture(&mut self, ctx: &egui::Context, file: &str, made: Option<u64>) -> Option<TextureHandle> {
        if let Some((when, known)) = self.pictures.get(file) {
            if *when == made && (known.is_some() || made.is_none()) {
                return known.clone();
            }
        }
        let opened = match rk_script::gui::picture(file) {
            Some(bytes) => image::load_from_memory(bytes),
            None => image::open(self.root.join(file)),
        };
        let loaded = opened.map(|image| {
            let image = image.to_rgba8();
            let size = [image.width() as usize, image.height() as usize];
            let pixels = egui::ColorImage::from_rgba_unmultiplied(size, image.as_raw());
            ctx.load_texture(file, pixels, egui::TextureOptions::LINEAR)
        });
        let texture = match loaded {
            Ok(texture) => Some(texture),
            Err(_) if made.is_some() => None,
            Err(e) => {
                self.warnings.push(format!("{file} could not be shown: {e}"));
                None
            }
        };
        self.pictures.insert(file.to_owned(), (made, texture.clone()));
        texture
    }

    /// The family of a font file, once it is there to use: a new font is
    /// from the next frame on.
    fn font(&mut self, ctx: &egui::Context, file: &str) -> Option<FontFamily> {
        let name = format!("game {}", self.root.join(file).display());
        let family = FontFamily::Name(name.clone().into());
        if ctx.fonts(|f| f.definitions().families.contains_key(&family)) {
            return Some(family);
        }
        if self.fonts.insert(file.to_owned()) {
            match std::fs::read(self.root.join(file)) {
                Ok(bytes) => {
                    let mut fonts = ctx.fonts(|f| f.definitions().clone());
                    // Letters the font lacks come from ours.
                    let mut list = vec![name.clone()];
                    list.extend(
                        fonts
                            .families
                            .get(&FontFamily::Proportional)
                            .cloned()
                            .unwrap_or_default(),
                    );
                    fonts
                        .font_data
                        .insert(name.clone(), Arc::new(egui::FontData::from_owned(bytes)));
                    fonts.families.insert(family, list);
                    ctx.set_fonts(fonts);
                    ctx.request_repaint();
                }
                // Ren'Py's own font, which its stock screens name and its
                // games do not hold.
                Err(_) if file.ends_with("DejaVuSans.ttf") => {}
                Err(e) => self.warnings.push(format!("{file} could not be read: {e}")),
            }
        }
        None
    }
}

const DIGITS: [Key; 9] = [
    Key::Num1,
    Key::Num2,
    Key::Num3,
    Key::Num4,
    Key::Num5,
    Key::Num6,
    Key::Num7,
    Key::Num8,
    Key::Num9,
];

/// The key an event presses, once however long it is held.
fn press(event: &egui::Event) -> Option<(Key, Modifiers)> {
    match event {
        egui::Event::Key {
            key,
            pressed: true,
            repeat: false,
            modifiers,
            ..
        } => Some((*key, *modifiers)),
        _ => None,
    }
}

/// How far `pos` is along a bar, from 0 to 1.
fn part_of(pos: Pos2, along: Rect, vertical: bool) -> f32 {
    let (at, length) = match vertical {
        true => (pos.y - along.top(), along.height()),
        false => (pos.x - along.left(), along.width()),
    };
    (at / length.max(1.0)).clamp(0.0, 1.0)
}

/// The nearest of `rects` in an arrow key's direction; the first or the
/// last where nothing has the focus yet, and round again at the end.
fn step(rects: &[Rect], from: Option<Rect>, key: Key) -> Option<usize> {
    let back = matches!(key, Key::ArrowUp | Key::ArrowLeft);
    let vertical = matches!(key, Key::ArrowUp | Key::ArrowDown);
    let along = |p: Pos2| if vertical { p.y } else { p.x };
    let aside = |p: Pos2| if vertical { p.x } else { p.y };
    let sign = if back { -1.0 } else { 1.0 };
    let place = |r: &Rect| sign * along(r.center());
    let first = || (0..rects.len()).min_by(|a, b| place(&rects[*a]).total_cmp(&place(&rects[*b])));
    let Some(from) = from else { return first() };
    let near = (0..rects.len())
        .filter(|i| place(&rects[*i]) > place(&from) + 1.0)
        .min_by(|a, b| {
            let far = |i: usize| {
                let c = rects[i].center();
                (along(c) - along(from.center())).abs() + 2.0 * (aside(c) - aside(from.center())).abs()
            };
            far(*a).total_cmp(&far(*b))
        });
    near.or_else(|| if vertical { first() } else { None })
}

/// Whether a key press is what a screen names, such as `K_x`, `ctrl_K_s`
/// or one of Ren'Py's names, `game_menu`.
fn is_key(name: &str, (key, pressed): (Key, Modifiers)) -> bool {
    let mut rest = name;
    let mut wanted = Modifiers::NONE;
    loop {
        let (modifier, after) = if let Some(after) = rest.strip_prefix("ctrl_") {
            (Modifiers::COMMAND, after)
        } else if let Some(after) = rest.strip_prefix("shift_") {
            (Modifiers::SHIFT, after)
        } else if let Some(after) = rest.strip_prefix("alt_") {
            (Modifiers::ALT, after)
        } else if let Some(after) = rest.strip_prefix("any_").or(rest.strip_prefix("noshift_")) {
            (Modifiers::NONE, after)
        } else {
            break;
        };
        wanted |= modifier;
        rest = after;
    }
    let named: &[Key] = match rest {
        "K_RETURN" | "K_KP_ENTER" | "input_enter" => &[Key::Enter],
        "K_LEFT" => &[Key::ArrowLeft],
        "K_RIGHT" => &[Key::ArrowRight],
        "K_UP" => &[Key::ArrowUp],
        "K_DOWN" => &[Key::ArrowDown],
        "K_PAGEUP" | "rollback" => &[Key::PageUp],
        "K_PAGEDOWN" | "rollforward" => &[Key::PageDown],
        "K_ESCAPE" | "game_menu" => &[Key::Escape],
        "K_DELETE" | "save_delete" => &[Key::Delete],
        "K_BACKSPACE" => &[Key::Backspace],
        "K_SPACE" => &[Key::Space],
        "K_TAB" | "toggle_skip" => &[Key::Tab],
        "K_HOME" => &[Key::Home],
        "K_END" => &[Key::End],
        "K_INSERT" => &[Key::Insert],
        _ => &[],
    };
    let is = match named {
        [] => {
            let rest = rest.strip_prefix("K_KP").or(rest.strip_prefix("K_")).unwrap_or(rest);
            // Letters are small in Ren'Py.
            Key::from_name(&rest.to_uppercase()) == Some(key)
        }
        keys => keys.contains(&key),
    };
    is && pressed.matches_logically(wanted)
}

/// All of a texture.
const WHOLE: Rect = Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, 1.0));

/// The size a picture takes in `space`. One that covers it shows less of
/// `part`.
fn fitted(fit: Fit, space: Vec2, part: &mut Rect) -> Vec2 {
    let scale = space / part.size().max(Vec2::splat(1.0));
    match fit {
        Fit::Fill => space,
        Fit::Contain => part.size() * scale.min_elem(),
        Fit::Cover => {
            *part = Rect::from_center_size(part.center(), space / scale.max_elem().max(f32::EPSILON));
            space
        }
    }
}

/// Where a style places something of `size` in `space`.
fn placed(style: &Style, size: Vec2, space: Vec2) -> Vec2 {
    let axis = |pos: Option<Length>, anchor: Option<Length>, offset: Option<f32>, size: f32, space: f32| {
        pos.unwrap_or_default().of(space) - anchor.unwrap_or_default().of(size) + offset.unwrap_or_default()
    };
    Vec2::new(
        axis(style.xpos, style.xanchor, style.xoffset, size.x, space.x),
        axis(style.ypos, style.yanchor, style.yoffset, size.y, space.y),
    )
}

/// The space something has, which its largest size may cut.
fn at_most(style: &Style, space: Vec2) -> Vec2 {
    let cut = |most: Option<Length>, space: f32| most.map_or(space, |m| m.of(space).min(space).max(0.0));
    Vec2::new(cut(style.xmaximum, space.x), cut(style.ymaximum, space.y))
}

/// Its smallest size.
fn at_least(style: &Style, space: Vec2) -> Vec2 {
    let of = |least: Option<Length>, space: f32| least.map_or(0.0, |l| l.of(space));
    Vec2::new(of(style.xminimum, space.x), of(style.yminimum, space.y))
}

/// Left, top, right and bottom, in pixels.
fn sides(lengths: Option<[Length; 4]>, space: Vec2) -> [f32; 4] {
    let Some([left, top, right, bottom]) = lengths else {
        return [0.0; 4];
    };
    [left.of(space.x), top.of(space.y), right.of(space.x), bottom.of(space.y)]
}

impl<'a> Layout<'a, '_> {
    /// Nodes over each other, each placed in `space`.
    fn children(&mut self, nodes: &'a [Node], space: Vec2) -> Vec<(Vec2, Laid<'a>)> {
        nodes
            .iter()
            .map(|n| {
                let laid = self.node(n, space);
                let mut at = placed(laid.style, laid.size, space);
                if let Some(name) = &n.pin {
                    let carried = self.kept.carried.as_ref().filter(|c| c.0 == *name);
                    let by = carried.map_or(Vec2::ZERO, |c| c.1);
                    at += by;
                    let pos = |l: Option<Length>, space: f32| l.unwrap_or_default().of(space);
                    self.kept.pins.push(Pin {
                        name: name.clone(),
                        rect: Rect::NOTHING,
                        at: Vec2::new(pos(n.style.xpos, space.x), pos(n.style.ypos, space.y)) + by,
                        place: laid.place,
                    });
                }
                (at, laid)
            })
            .collect()
    }

    /// A part of a style, such as a background, in `space`. It takes no
    /// number of its own.
    fn part(&mut self, node: &'a Option<Box<Node>>, space: Vec2) -> Option<(Vec2, Laid<'a>)> {
        let next = self.next;
        let node = node.as_ref()?;
        let mut laid = self.node(node, space);
        self.next = next;
        // The picture of a save fills it, whatever size it was made in.
        if matches!(node.kind, Kind::Image { made: Some(_), .. }) {
            laid.size = space;
        }
        Some((placed(laid.style, laid.size, space), laid))
    }

    fn lasting(&mut self) -> Place {
        self.lasting += 1;
        (self.serial, self.lasting)
    }

    fn node(&mut self, node: &'a Node, space: Vec2) -> Laid<'a> {
        let clicks = node.button.as_ref().is_some_and(|b| b.action.is_some());
        let place = (self.serial, self.next);
        if !clicks || self.hover {
            let zoom = node.style.zoom.unwrap_or(1.0);
            return self.zoomed(zoom, |s| s.look(node, space));
        }
        // A button, in both its looks while it changes from one to the
        // other.
        // A button in it shows with it, and is pointed at together.
        let end = self.kept.ends.get(&place).copied().unwrap_or(place.1 + 1);
        let on = self
            .kept
            .focus
            .is_some_and(|f| f.0 == place.0 && (place.1..end).contains(&f.1));
        let id = egui::Id::new("game button").with(place);
        let t = self.ctx.animate_bool_with_time(id, on, FADE);
        let zoom = |style: Option<&Style>| style.and_then(|s| s.zoom).unwrap_or(1.0);
        let zoom = egui::lerp(zoom(Some(&node.style))..=zoom(node.hover.as_deref()), t);
        self.zoomed(zoom, |s| s.changing(node, space, place, t))
    }

    /// Lays something out larger or smaller, about its middle. It takes the
    /// room it would without.
    fn zoomed(&mut self, zoom: f32, lay: impl FnOnce(&mut Self) -> Laid<'a>) -> Laid<'a> {
        let scale = self.scale;
        self.scale = scale * zoom;
        let laid = lay(self);
        self.scale = scale;
        if zoom == 1.0 {
            return laid;
        }
        let place = laid.place;
        let (style, size) = (laid.style, laid.size);
        let grown = Laid {
            style,
            size: size * zoom,
            place,
            over: None,
            what: What::Transform {
                alpha: 1.0,
                zoom: Vec2::splat(zoom),
                child: Some(Box::new(laid)),
            },
        };
        Laid {
            style,
            size,
            place,
            over: None,
            what: What::Group(vec![(size * (1.0 - zoom) / 2.0, grown)]),
        }
    }

    /// A button on its way to how it looks under the pointer. At
    /// a `t` of 1 it is done.
    fn changing(&mut self, node: &'a Node, space: Vec2, place: Place, t: f32) -> Laid<'a> {
        let outlined = node.over.as_ref().and_then(|over| Outlined::at(over, t));
        self.kept.outlined.extend(outlined);
        let (next, lasting) = (self.next, self.lasting);
        if t >= 1.0 {
            self.hover = true;
            let laid = self.look(node, space);
            self.hover = false;
            self.kept.ends.insert(place, self.next);
            return laid;
        }
        let mut laid = self.look(node, space);
        self.kept.ends.insert(place, self.next);
        if t > 0.0 {
            (self.next, self.lasting) = (next, lasting);
            self.hover = true;
            let over = self.look(node, space);
            self.hover = false;
            if let What::Window(w) = &mut laid.what {
                w.over = Some((t, over));
            }
        }
        laid
    }

    fn look(&mut self, node: &'a Node, space: Vec2) -> Laid<'a> {
        let style: &Style = match &node.hover {
            Some(hover) if self.hover => hover,
            _ => &node.style,
        };
        let place = (self.serial, self.next);
        self.next += 1;
        if let Some(over) = &node.over {
            return self.hotspot(node, style, place, &over.thing);
        }
        let space = at_most(style, space);
        let least = at_least(style, space);
        let (size, what) = match &node.kind {
            Kind::Null => (least, What::Nothing),
            Kind::Solid { color } => (space.max(least), What::Fill(*color)),
            Kind::Plate(plate) => {
                let size = space.max(least);
                let unit = self.scale * self.ctx.pixels_per_point();
                let pixels = [size.x * unit.x, size.y * unit.y].map(|n| n.round().clamp(1.0, 4096.0) as usize);
                let texture = self.kept.plates.get(&self.ctx, plate, pixels, unit.y);
                (size, What::Picture(texture.id(), WHOLE))
            }
            Kind::Text { text, slow } => {
                let (size, mut what) = self.text(text, style, space, least);
                if let (Some(speed), What::Text(block)) = (slow, &mut what) {
                    self.slow(text, *speed, block);
                }
                (size, what)
            }
            Kind::Icon { name } => self.icon(name, style, least),
            Kind::Image { file, made, crop, fit } => match self.kept.picture(&self.ctx, file, *made) {
                Some(texture) => {
                    let whole = texture.size_vec2();
                    let mut part = crop.map_or(Rect::from_min_size(Pos2::ZERO, whole), |[x, y, w, h]| {
                        Rect::from_min_size(
                            Pos2::new(x.of(whole.x), y.of(whole.y)),
                            Vec2::new(w.of(whole.x), h.of(whole.y)),
                        )
                    });
                    let natural = fit.map_or(part.size(), |_| space);
                    let fixed = |least: Option<Length>, most: Option<Length>, natural: f32, space: f32| match least {
                        Some(l) if least == most => l.of(space),
                        _ => natural,
                    };
                    let size = Vec2::new(
                        fixed(style.xminimum, style.xmaximum, natural.x, space.x),
                        fixed(style.yminimum, style.ymaximum, natural.y, space.y),
                    );
                    let size = fit.map_or(size, |fit| fitted(fit, size, &mut part));
                    let part = Rect::from_min_max(
                        (part.min.to_vec2() / whole).to_pos2(),
                        (part.max.to_vec2() / whole).to_pos2(),
                    );
                    (size, What::Picture(texture.id(), part))
                }
                None => (least, What::Nothing),
            },
            Kind::Frame { file, borders, .. } => match self.kept.picture(&self.ctx, file, None) {
                Some(texture) => {
                    let what = What::Frame {
                        texture: texture.id(),
                        natural: texture.size_vec2(),
                        borders: *borders,
                    };
                    (space.max(least), what)
                }
                None => (space.max(least), What::Nothing),
            },
            Kind::Fixed => {
                let children = self.children(&node.children, space);
                let far = children
                    .iter()
                    .fold(Vec2::ZERO, |far, (at, child)| far.max(*at + child.size));
                let size = Vec2::new(
                    if style.xfit { far.x } else { space.x },
                    if style.yfit { far.y } else { space.y },
                );
                (size.max(least), What::Group(children))
            }
            Kind::Horizontal => self.line(node, style, space, least, 0),
            Kind::Vertical => self.line(node, style, space, least, 1),
            Kind::Grid { cols, rows, transpose } => self.grid(node, style, space, least, [*cols, *rows], *transpose),
            Kind::Window => self.window(node, style, space, least),
            Kind::Bar { value, range, action } => self.bar(style, space, least, *value, *range, *action),
            Kind::Viewport { .. } => return self.viewport(node, style, space, least),
            Kind::Input { .. } => return self.input(node, style, space, least),
            Kind::Transform { alpha, zoom } => {
                let zoom = Vec2::from(*zoom);
                let scale = self.scale;
                self.scale = scale * zoom;
                let child = node.children.first().map(|c| self.node(c, space));
                self.scale = scale;
                let size = child.as_ref().map_or(Vec2::ZERO, |c| c.size * zoom);
                let what = What::Transform {
                    alpha: *alpha,
                    zoom,
                    child: child.map(Box::new),
                };
                (size.max(least), what)
            }
        };
        let what = match node.after_text && !self.kept.whole() {
            true => What::Nothing,
            false => what,
        };
        Laid {
            style,
            size,
            place,
            over: None,
            what,
        }
    }

    /// A button as large as the thing it lies over. What is in it stays on
    /// the screen, so that the player can always reach it.
    fn hotspot(&mut self, node: &'a Node, style: &'a Style, place: Place, thing: &Thing) -> Laid<'a> {
        let all = Rect::from_min_size(Pos2::ZERO, self.screen.size() / self.scale);
        let found = self.spots.rect(thing).map(|r| {
            Rect::from_min_size(
                ((r.min - self.screen.min) / self.scale).to_pos2(),
                r.size() / self.scale,
            )
        });
        // Side by side at the foot of the screen, if they are nowhere.
        let lost = |(i, of): (usize, usize)| {
            let x = all.width() * (i as f32 + 0.5) / of as f32;
            Rect::from_center_size(Pos2::new(x, all.height() * 0.9), Vec2::ZERO)
        };
        let rect = found.or(self.spots.lost(thing).map(lost)).unwrap_or(Rect::ZERO);
        let (size, mut what) = self.window(node, style, rect.size(), rect.size());
        if let What::Window(window) = &mut what {
            for (at, child) in &mut window.children {
                let most = (all.size() - child.size).max(Vec2::ZERO);
                *at = (rect.min.to_vec2() + *at).clamp(Vec2::ZERO, most) - rect.min.to_vec2();
            }
        }
        Laid {
            style,
            size,
            place,
            over: Some((rect.min.to_vec2(), self.spots.under(thing))),
            what,
        }
    }

    /// Hides the letters of a line that did not appear yet.
    fn slow(&mut self, text: &str, speed: f64, block: &mut Block) {
        let place = self.lasting();
        self.slow = true;
        let same = |r: &&mut Reading| r.place == place && r.text == text;
        let reading = match self.kept.reading.as_mut().filter(same) {
            Some(reading) => reading,
            None => {
                let mut reading = Reading::new(place, text, speed);
                reading.pass(0.0);
                self.kept.reading.insert(reading)
            }
        };
        if !reading.whole() {
            block.galley = hide(&block.galley, reading.letters as usize);
        }
    }

    /// hbox and vbox: `axis` is the way children follow each other.
    fn line(&mut self, node: &'a Node, style: &Style, space: Vec2, least: Vec2, axis: usize) -> (Vec2, What<'a>) {
        let across = 1 - axis;
        let gap = style.spacing.unwrap_or_default();
        let first = style.first_spacing.unwrap_or(gap);
        let mut lines: Vec<Vec<(f32, Laid)>> = vec![Vec::new()];
        let mut at = 0.0;
        let mut left = space;
        let order: Vec<&Node> = match style.box_reverse {
            true => node.children.iter().rev().collect(),
            false => node.children.iter().collect(),
        };
        for (i, child) in order.into_iter().enumerate() {
            let laid = self.node(child, left.max(Vec2::ZERO));
            let length = laid.size[axis];
            let line = lines.last_mut().unwrap();
            if style.box_wrap && !line.is_empty() && at + length > space[axis] {
                at = 0.0;
                lines.push(Vec::new());
            }
            lines.last_mut().unwrap().push((at, laid));
            at += length + if i == 0 { first } else { gap };
            left[axis] = if style.box_wrap { space[axis] } else { space[axis] - at };
        }
        let fill = [style.xfill, style.yfill];
        let mut size = Vec2::ZERO;
        let mut children = Vec::new();
        let count = lines.len();
        for line in lines {
            let mut thick = line.iter().map(|(_, l)| l.size[across]).fold(0.0, f32::max);
            if count == 1 {
                thick = if fill[across] {
                    space[across]
                } else {
                    thick.max(least[across])
                };
            }
            let end = line.last().map_or(0.0, |(at, l)| at + l.size[axis]);
            // What is left over goes to the last, as in Ren'Py.
            let spare = if fill[axis] { (space[axis] - end).max(0.0) } else { 0.0 };
            let last = line.len().saturating_sub(1);
            for (i, (at, laid)) in line.into_iter().enumerate() {
                let mut slot = laid.size;
                slot[across] = thick;
                if i == last {
                    slot[axis] += spare;
                }
                let mut place = placed(laid.style, laid.size, slot);
                place[axis] += at;
                place[across] += size[across];
                children.push((place, laid));
            }
            size[axis] = size[axis].max(if fill[axis] { space[axis] } else { end });
            size[across] += thick + style.box_wrap_spacing.unwrap_or_default();
        }
        size[across] -= style.box_wrap_spacing.unwrap_or_default();
        if node.children.is_empty() {
            size = Vec2::ZERO;
        }
        (size.max(least), What::Group(children))
    }

    fn grid(
        &mut self,
        node: &'a Node,
        style: &Style,
        space: Vec2,
        least: Vec2,
        [cols, rows]: [usize; 2],
        transpose: bool,
    ) -> (Vec2, What<'a>) {
        let gap = style.spacing.unwrap_or_default();
        let gaps = Vec2::new(style.xspacing.unwrap_or(gap), style.yspacing.unwrap_or(gap));
        let counts = Vec2::new(cols as f32, rows as f32).max(Vec2::splat(1.0));
        let whole = (space - gaps * (counts - Vec2::splat(1.0))) / counts;
        let given = Vec2::new(
            if style.xfill { whole.x } else { space.x },
            if style.yfill { whole.y } else { space.y },
        );
        let laid: Vec<Laid> = node.children.iter().map(|c| self.node(c, given)).collect();
        let mut cell = laid.iter().fold(Vec2::ZERO, |cell, l| cell.max(l.size));
        if style.xfill {
            cell.x = whole.x;
        }
        if style.yfill {
            cell.y = whole.y;
        }
        let children = laid
            .into_iter()
            .enumerate()
            .map(|(i, l)| {
                let (col, row) = match transpose {
                    true => (i / rows.max(1), i % rows.max(1)),
                    false => (i % cols.max(1), i / cols.max(1)),
                };
                let corner = Vec2::new(col as f32, row as f32) * (cell + gaps);
                (corner + placed(l.style, l.size, cell), l)
            })
            .collect();
        let size = cell * counts + gaps * (counts - Vec2::splat(1.0));
        (size.max(least), What::Group(children))
    }

    fn window(&mut self, node: &'a Node, style: &'a Style, space: Vec2, least: Vec2) -> (Vec2, What<'a>) {
        let margin = sides(style.margin, space);
        let padding = sides(style.padding, space);
        let both = |s: [f32; 4]| Vec2::new(s[0] + s[2], s[1] + s[3]);
        let around = both(margin) + both(padding);
        // What a hotspot shows may be larger than what it lies over.
        let room = match node.over {
            Some(_) => self.screen.size() / self.scale,
            None => (space - around).max(Vec2::ZERO),
        };
        let mut children = Vec::new();
        let mut content = Vec2::ZERO;
        if let Some((_, child)) = self.part(&style.child, room) {
            content = child.size;
            children.push((Vec2::ZERO, child));
        }
        for child in &node.children {
            children.push((Vec2::ZERO, self.node(child, room)));
        }
        // One child sets the size; several are as in a `fixed`, which
        // takes all there is.
        if let [(_, only)] = children.as_slice() {
            content = only.size;
        } else if children.len() > 1 {
            content = room;
        }
        let mut size = space.max(least);
        if !style.xfill {
            size.x = (content.x + around.x).max(least.x);
        }
        if !style.yfill {
            size.y = (content.y + around.y).max(least.y);
        }
        let inner = Rect::from_min_size(Pos2::new(margin[0], margin[1]), (size - both(margin)).max(Vec2::ZERO));
        let room = (size - around).max(Vec2::ZERO);
        let corner = inner.min.to_vec2() + Vec2::new(padding[0], padding[1]);
        for (at, child) in &mut children {
            *at = corner + placed(child.style, child.size, room);
        }
        let window = Window {
            inner,
            back: self.part(&style.background, inner.size()),
            children,
            front: self.part(&style.foreground, inner.size()),
            button: node.button.as_ref(),
            over: None,
        };
        (size, What::Window(Box::new(window)))
    }

    fn bar(
        &mut self,
        style: &'a Style,
        space: Vec2,
        least: Vec2,
        value: f64,
        range: f64,
        action: Option<usize>,
    ) -> (Vec2, What<'a>) {
        let size = space.max(least);
        let vertical = style.bar_vertical;
        // A vertical bar fills from its foot.
        let flipped = style.bar_invert != vertical;
        let share = if range > 0.0 {
            (value / range).clamp(0.0, 1.0) as f32
        } else {
            0.0
        };
        let share = if flipped { 1.0 - share } else { share };
        let (parts, along) = self.track(style, size, share, 0.0);
        let does = action.map(|action| Does::Slide {
            action,
            range,
            value,
            along,
            vertical,
            flipped,
        });
        (size, What::Bar(Box::new(Bar { parts, does, along })))
    }

    /// The parts of a bar: before the value, after it, and the thumb, whose
    /// length is at least the `page` part of the bar. Gives also where the
    /// thumb's middle runs.
    fn track(&mut self, style: &'a Style, size: Vec2, share: f32, page: f32) -> (Vec<(Vec2, Laid<'a>)>, Rect) {
        let axis = style.bar_vertical as usize;
        let before = style.fore_gutter.unwrap_or_default();
        let after = style.aft_gutter.unwrap_or_default();
        let length = (size[axis] - before - after).max(0.0);
        // A colour or a frame with no size of its own takes all there is.
        let own = |l: &Laid| match &l.what {
            What::Fill(_) | What::Frame { .. } if l.size[axis] >= size[axis] => 0.0,
            _ => l.size[axis],
        };
        let mut thumb = self.part(&style.thumb, size);
        let long = match &thumb {
            Some((_, l)) => own(l).max(page * length),
            None => 0.0,
        };
        let fore = (length - long) * share;
        let offset = style.thumb_offset.unwrap_or_default().abs();
        let mut parts = Vec::new();
        let mut put = |layout: &mut Self, node: &'a Option<Box<Node>>, start: f32, length: f32| {
            let mut given = size;
            given[axis] = length;
            if let Some((mut at, laid)) = layout.part(node, given).filter(|_| length > 0.0) {
                at[axis] += start;
                parts.push((at, laid));
            }
        };
        put(self, &style.fore_bar, 0.0, before + fore + offset);
        put(
            self,
            &style.aft_bar,
            before + fore + long - offset,
            size[axis] - before - fore - long + offset,
        );
        if page > 0.0 || thumb.as_ref().is_some_and(|(_, l)| own(l) == 0.0) {
            thumb = None;
            put(self, &style.thumb, before + fore, long);
        }
        if let Some((mut at, laid)) = thumb {
            at[axis] += before + fore;
            parts.push((at, laid));
        }
        let mut along = Rect::from_min_size(Pos2::ZERO, size);
        along.min[axis] = before + long / 2.0;
        along.max[axis] = size[axis] - after - long / 2.0;
        (parts, along)
    }

    fn viewport(&mut self, node: &'a Node, style: &'a Style, space: Vec2, least: Vec2) -> Laid<'a> {
        let Kind::Viewport {
            x,
            y,
            wheel,
            draggable,
            across,
            down,
            gap,
            child,
        } = &node.kind
        else {
            unreachable!()
        };
        let place = self.lasting();
        let outer = space.max(least);
        // What a scrollbar takes: its size across.
        let thick = |bar: &Option<Box<Scrollbar>>, axis: usize| {
            bar.as_ref().map_or(0.0, |b| {
                let s = &b.style;
                let most = if axis == 0 { s.xmaximum } else { s.ymaximum };
                most.map_or(20.0, |m| m.of(outer[axis])) + gap
            })
        };
        let taken = Vec2::new(thick(down, 0), thick(across, 1));
        let given = (outer - taken).max(Vec2::ZERO);
        let room = Vec2::new(child[0].unwrap_or(given.x), child[1].unwrap_or(given.y));
        let laid = node.children.first().map(|c| self.node(c, room));
        let content = laid.as_ref().map_or(Vec2::ZERO, |l| l.size);
        let size = Vec2::new(
            if style.xfill { given.x } else { content.x.min(given.x) },
            if style.yfill { given.y } else { content.y.min(given.y) },
        );
        let over = (content - size).max(Vec2::ZERO);
        let start = Vec2::new(x.of(over.x), y.of(over.y));
        let scrolled = self.kept.scrolled.entry(place).or_insert(start);
        *scrolled = scrolled.clamp(Vec2::ZERO, over);
        let scrolled = *scrolled;
        let mut bars = Vec::new();
        for (bar, axis) in [(across, 0), (down, 1)] {
            let Some(bar) = bar else { continue };
            if over[axis] <= 0.0 && bar.style.unscrollable.as_deref() == Some("hide") {
                continue;
            }
            let number = (self.serial, place.1 + LASTING * (axis + 1));
            let style = match &bar.hover {
                Some(hover) if self.kept.focus == Some(number) || self.kept.held == Some(number) => hover,
                _ => &bar.style,
            };
            let mut size_of = size;
            size_of[1 - axis] = taken[1 - axis] - gap;
            let share = if over[axis] > 0.0 {
                scrolled[axis] / over[axis]
            } else {
                0.0
            };
            let page = size[axis] / content[axis].max(1.0);
            let (parts, along) = self.track(style, size_of, share, page.min(1.0));
            let does = (over[axis] > 0.0).then_some(Does::Scrollbar {
                of: place,
                over: over[axis],
                along,
                vertical: axis == 1,
            });
            let mut at = Vec2::ZERO;
            at[1 - axis] = size[1 - axis] + gap;
            let what = What::Bar(Box::new(Bar { parts, does, along }));
            bars.push((
                at,
                Laid {
                    style,
                    size: size_of,
                    place: number,
                    over: None,
                    what,
                },
            ));
        }
        Laid {
            style,
            size: size + taken,
            place,
            over: None,
            what: What::Viewport(Box::new(View {
                rect: Rect::from_min_size(Pos2::ZERO, size),
                scrolled,
                over,
                child: laid.map(Box::new),
                wheel: *wheel,
                draggable: *draggable,
                bars,
            })),
        }
    }

    fn input(&mut self, node: &'a Node, style: &'a Style, space: Vec2, least: Vec2) -> Laid<'a> {
        let Kind::Input {
            text,
            length,
            allow,
            exclude,
            prefix,
            suffix,
            mask,
            changed,
            entered,
        } = &node.kind
        else {
            unreachable!()
        };
        let place = self.lasting();
        let typed = self.kept.typed.entry(place).or_insert_with(|| Typed {
            text: text.clone(),
            caret: text.chars().count(),
            told: text.clone(),
        });
        let shown = match mask {
            Some(mask) => mask.repeat(typed.text.chars().count()),
            None => typed.text.clone(),
        };
        let caret = prefix.chars().count() + typed.caret;
        let text = format!("{prefix}{shown}{suffix}");
        let (size, what) = self.words(vec![(text, Letters::new(style))], style, space, least);
        let What::Text(block) = what else { unreachable!() };
        let cursor = block.galley.pos_from_cursor(egui::text::CCursor::new(caret));
        Laid {
            style,
            size,
            place,
            over: None,
            what: What::Input {
                caret: cursor.translate(block.offset),
                block,
                does: Does::Type {
                    changed: *changed,
                    entered: *entered,
                    length: *length,
                    allow: allow.clone(),
                    exclude: exclude.clone(),
                },
            },
        }
    }

    fn icon(&mut self, name: &str, style: &Style, least: Vec2) -> (Vec2, What<'a>) {
        let found = match (rk_script::icons::letter(name), name.strip_suffix("-fill")) {
            (Some(letter), _) => Some((letter.to_string(), crate::theme::ICONS_GAME)),
            (_, Some(name)) => symbol(name).map(|s| (s.to_owned(), crate::theme::FILLED)),
            _ => symbol(name).map(|s| (s.to_owned(), crate::theme::ICONS)),
        };
        let Some((glyph, family)) = found else {
            let warning = format!("There is no icon named {name}.");
            if self.kept.fonts.insert(warning.clone()) {
                self.kept.warnings.push(warning);
            }
            return (least, What::Nothing);
        };
        let size = style.size.unwrap_or(22.0);
        let color = shade(style.color.unwrap_or([255; 4]));
        let font = FontId::new(size * self.scale.y, FontFamily::Name(family.into()));
        let galley = self.ctx.fonts_mut(|f| f.layout_no_wrap(glyph, font, color));
        // The picture in the middle of its square.
        let square = Vec2::splat(size).max(least);
        let block = Block {
            offset: (square * self.scale - galley.size()) / 2.0,
            galley,
            heavy: false,
        };
        (square, What::Text(block))
    }

    fn text(&mut self, text: &str, style: &Style, space: Vec2, least: Vec2) -> (Vec2, What<'a>) {
        self.words(runs(text, style), style, space, least)
    }

    fn words(&mut self, runs: Vec<(String, Letters)>, style: &Style, space: Vec2, least: Vec2) -> (Vec2, What<'a>) {
        let unit = self.scale.y;
        let align = style.text_align.unwrap_or_default();
        let mut job = LayoutJob {
            halign: match align {
                a if a < 0.25 => Align::LEFT,
                a if a > 0.75 => Align::RIGHT,
                _ => Align::Center,
            },
            ..LayoutJob::default()
        };
        job.wrap.max_width = match style.nobreak {
            true => f32::INFINITY,
            false => space.x * self.scale.x,
        };
        let spacing = style.line_spacing.unwrap_or_default() * unit;
        let leading = style.line_leading.unwrap_or_default() * unit;
        let mut heavy = false;
        for (text, letters) in runs {
            let size = (letters.size * unit).max(1.0);
            let own = letters.font.as_ref().and_then(|f| self.kept.font(&self.ctx, f));
            let font = match own {
                Some(family) => {
                    heavy |= letters.bold;
                    FontId::new(size, family)
                }
                None if letters.bold => self.k.bold(size),
                None => FontId::proportional(size),
            };
            let height = self.ctx.fonts_mut(|f| f.row_height(&font));
            let line = Stroke::new((size / 16.0).max(1.0), letters.color);
            let format = TextFormat {
                extra_letter_spacing: letters.kerning * unit,
                line_height: Some(height + spacing + leading),
                color: letters.color,
                italics: letters.italic,
                underline: if letters.underline { line } else { Stroke::NONE },
                strikethrough: if letters.strike { line } else { Stroke::NONE },
                ..TextFormat::simple(font, letters.color)
            };
            job.append(&text, letters.space * unit, format);
        }
        let galley = self.ctx.fonts_mut(|f| f.layout_job(job));
        // The space between lines is above each; the first has none.
        let own = Vec2::new(galley.size().x, (galley.size().y - spacing).max(0.0));
        let mut size = (own / self.scale).max(least);
        size.x = size.x.max(style.min_width.unwrap_or_default());
        let spare = size.x * self.scale.x - own.x;
        let offset = Vec2::new(spare * align - galley.rect.left(), -spacing);
        (size, What::Text(Block { galley, offset, heavy }))
    }
}

/// Text without its letters after the first `count`, which keep their
/// places.
fn hide(galley: &Arc<Galley>, count: usize) -> Arc<Galley> {
    let mut galley = Galley::clone(galley);
    let mut before = 0;
    for placed in &mut galley.rows {
        let length = placed.row.glyphs.len();
        let shown = count.saturating_sub(before).min(length);
        before += length + usize::from(placed.ends_with_newline);
        if shown == length {
            continue;
        }
        let row = Arc::make_mut(&mut placed.row);
        let glyph = row.glyphs[shown];
        let letters = row.visuals.glyph_vertex_range.clone();
        let vertices = &mut row.visuals.mesh.vertices;
        // A letter with no size draws nothing, in whatever colour.
        for v in &mut vertices[(glyph.first_vertex as usize).min(letters.end)..letters.end] {
            v.pos = Pos2::ZERO;
        }
        // Lines under and through the letters end with them.
        for v in &mut vertices[letters.end..] {
            v.pos.x = v.pos.x.min(glyph.pos.x);
        }
    }
    Arc::new(galley)
}

/// How a run of text looks.
#[derive(Clone, Debug, PartialEq)]
struct Letters {
    font: Option<String>,
    size: f32,
    color: Color32,
    bold: bool,
    italic: bool,
    underline: bool,
    strike: bool,
    kerning: f32,
    /// Space before it.
    space: f32,
}

impl Letters {
    fn new(style: &Style) -> Letters {
        Letters {
            font: style.font.clone(),
            size: style.size.unwrap_or(22.0),
            color: shade(style.color.unwrap_or([255; 4])),
            bold: style.bold,
            italic: style.italic,
            underline: style.underline,
            strike: style.strikethrough,
            kerning: style.kerning.unwrap_or_default(),
            space: 0.0,
        }
    }
}

fn shade([r, g, b, a]: Color) -> Color32 {
    Color32::from_rgba_unmultiplied(r, g, b, a)
}

/// A part of a text: letters, or a tag with its value.
enum Piece<'t> {
    Text(&'t str),
    Tag(&'t str, &'t str),
}

/// Cuts a text at Ren'Py's text tags. `{{` is a brace.
fn pieces(text: &str) -> Vec<Piece<'_>> {
    let mut out = Vec::new();
    let mut rest = text;
    while let Some(at) = rest.find('{') {
        out.push(Piece::Text(&rest[..at]));
        let after = &rest[at + 1..];
        if let Some(more) = after.strip_prefix('{') {
            out.push(Piece::Text("{"));
            rest = more;
            continue;
        }
        let Some(end) = after.find('}') else {
            out.push(Piece::Text("{"));
            rest = after;
            break;
        };
        let tag = &after[..end];
        let (name, value) = tag.split_once('=').unwrap_or((tag, ""));
        out.push(Piece::Tag(name, value));
        rest = &after[end + 1..];
    }
    out.push(Piece::Text(rest));
    out
}

/// Text cut into runs of one look, by Ren'Py's text tags. Tags about how
/// a line appears (`{w}`, `{cps}`) leave nothing, and ones there are not
/// are left out.
fn runs(text: &str, style: &Style) -> Vec<(String, Letters)> {
    let plain = Letters::new(style);
    let mut out: Vec<(String, Letters)> = Vec::new();
    let mut open: Vec<(String, Letters)> = Vec::new();
    let mut now = plain.clone();
    let mut piece = String::new();
    // Inside `{rt}`, the small text over another.
    let mut hidden = false;
    for part in pieces(text) {
        let (name, value) = match part {
            Piece::Text(text) => {
                if !hidden {
                    piece.push_str(text);
                }
                continue;
            }
            Piece::Tag(name, value) => (name, value),
        };
        let mut cut = |piece: &mut String, now: &mut Letters| {
            if !piece.is_empty() {
                out.push((std::mem::take(piece), now.clone()));
                now.space = 0.0;
            }
        };
        if let Some(name) = name.strip_prefix('/') {
            if name == "rt" {
                hidden = false;
            }
            if let Some(i) = open.iter().rposition(|(n, _)| n == name) {
                cut(&mut piece, &mut now);
                now = open[i].1.clone();
                open.truncate(i);
            }
            continue;
        }
        match name {
            "p" | "vspace" => {
                piece.push('\n');
                continue;
            }
            "space" => {
                cut(&mut piece, &mut now);
                now.space += value.parse::<f32>().unwrap_or_default();
                continue;
            }
            "rt" => {
                hidden = true;
                continue;
            }
            "b" | "i" | "u" | "s" | "color" | "outlinecolor" | "size" | "alpha" | "k" | "font" | "plain" | "a"
            | "cps" | "rb" | "noalt" | "alt" => {}
            _ => continue,
        }
        cut(&mut piece, &mut now);
        open.push((name.to_owned(), now.clone()));
        match name {
            "b" => now.bold = true,
            "i" => now.italic = true,
            "u" | "a" => now.underline = true,
            "s" => now.strike = true,
            "color" => {
                if let Some(color) = hex(value) {
                    now.color = color;
                }
            }
            "size" => {
                let number = |s: &str| s.parse::<f32>().ok();
                now.size = match value.as_bytes().first() {
                    Some(b'*') => number(&value[1..]).map(|v| now.size * v),
                    Some(b'+' | b'-') => number(value).map(|v| now.size + v),
                    _ => number(value),
                }
                .unwrap_or(now.size);
            }
            "alpha" => {
                let share = value.trim_start_matches(['*', '+']).parse::<f32>().unwrap_or(1.0);
                now.color = now.color.gamma_multiply(share.clamp(0.0, 1.0));
            }
            "k" => now.kerning = value.parse().unwrap_or(now.kerning),
            "font" => now.font = Some(format!("Story/{value}")),
            "plain" => {
                now.bold = false;
                now.italic = false;
                now.underline = false;
                now.strike = false;
            }
            _ => {}
        }
    }
    if !piece.is_empty() || out.is_empty() {
        out.push((piece, now));
    }
    out
}

/// `#rgb`, `#rgba`, `#rrggbb` or `#rrggbbaa`.
fn hex(text: &str) -> Option<Color32> {
    let digits = text.strip_prefix('#')?;
    let digits: String = match digits.len() {
        3 | 4 => digits.chars().flat_map(|c| [c, c]).collect(),
        _ => digits.to_owned(),
    };
    let of = |i: usize| u8::from_str_radix(digits.get(i..i + 2)?, 16).ok();
    let alpha = if digits.len() == 8 { of(6)? } else { 255 };
    Some(Color32::from_rgba_unmultiplied(of(0)?, of(2)?, of(4)?, alpha))
}

/// Draws what is laid out, and notes what can be acted on.
struct Draw<'d> {
    painter: Painter,
    pins: &'d mut Vec<Pin>,
    hits: &'d mut Vec<Hit>,
    screen: &'d str,
    /// Where the screen begins.
    corner: Pos2,
    /// Whether a caret shows now.
    blink: bool,
}

/// The corners of what fills `rect`: round by half its height at most.
fn corners(style: &Style, rect: Rect, scale: Vec2) -> CornerRadius {
    let most = rect.size().min_elem() / 2.0;
    let corner = |r: f32| (r * scale.y).min(most).round().clamp(0.0, 255.0) as u8;
    style
        .rounded
        .map_or(CornerRadius::ZERO, |[nw, ne, se, sw]| CornerRadius {
            nw: corner(nw),
            ne: corner(ne),
            sw: corner(sw),
            se: corner(se),
        })
}

impl Draw<'_> {
    fn group(&mut self, children: &[(Vec2, Laid)], at: Pos2, scale: Vec2) {
        for (offset, child) in children {
            self.laid(child, at + *offset * scale, scale);
        }
    }

    fn hit(&mut self, place: Place, rect: Rect, does: Does) {
        self.hits.push(Hit {
            place,
            rect: rect.intersect(self.painter.clip_rect()),
            does,
            screen: self.screen.to_owned(),
            under: false,
            over: None,
        });
    }

    fn laid(&mut self, laid: &Laid, at: Pos2, scale: Vec2) {
        let at = laid.over.map_or(at, |(own, _)| self.corner + own * scale);
        let rect = Rect::from_min_size(at, laid.size * scale);
        // A zoomed one comes twice, the second time as large as it shows.
        if let Some(pin) = self.pins.iter_mut().find(|p| p.place == laid.place) {
            pin.rect = rect;
        }
        let within = |r: Rect| Rect::from_min_size(at + r.min.to_vec2() * scale, r.size() * scale);
        match &laid.what {
            What::Nothing => {}
            What::Fill(color) => {
                self.painter
                    .rect_filled(rect, corners(laid.style, rect, scale), shade(*color));
            }
            What::Text(block) => self.block(block, laid.style, at, scale),
            What::Picture(texture, part) => {
                self.painter.image(*texture, rect, *part, Color32::WHITE);
            }
            What::Frame {
                texture,
                natural,
                borders,
            } => self.frame(*texture, *natural, *borders, rect, scale),
            What::Group(children) => self.group(children, at, scale),
            What::Window(window) => {
                let inner = within(window.inner);
                if let Some(button) = window.button {
                    self.button(laid.place, inner, button);
                }
                let own = |h: &&mut Hit| h.place == laid.place;
                if let (Some((_, on)), Some(hit)) = (laid.over, self.hits.last_mut().filter(own)) {
                    let part = |(at, child): &(Vec2, Laid)| within(Rect::from_min_size(at.to_pos2(), child.size));
                    let parts = window.children.iter().map(part).collect();
                    hit.over = Some(Pointed { on, parts });
                }
                match &window.over {
                    Some((t, over)) => {
                        let painter = self.painter.clone();
                        self.painter.multiply_opacity(1.0 - t * t);
                        self.window(window, laid.style, at, scale);
                        // What is in it takes clicks once, not in both looks.
                        let hits = self.hits.len();
                        self.painter = painter.clone();
                        self.painter.multiply_opacity(*t);
                        if let What::Window(w) = &over.what {
                            let middle = (laid.size - over.size) / 2.0;
                            self.window(w, over.style, at + middle * scale, scale);
                        }
                        self.painter = painter;
                        self.hits.truncate(hits);
                    }
                    None => self.window(window, laid.style, at, scale),
                }
            }
            What::Bar(bar) => {
                self.group(&bar.parts, at, scale);
                if let Some(mut does) = bar.does.clone() {
                    if let Does::Slide { along, .. } | Does::Scrollbar { along, .. } = &mut does {
                        *along = within(bar.along);
                    }
                    self.hit(laid.place, rect, does);
                }
            }
            What::Viewport(view) => {
                let shown = within(view.rect);
                self.hit(
                    laid.place,
                    shown,
                    Does::Scroll {
                        over: view.over,
                        wheel: view.wheel && view.over != Vec2::ZERO,
                        draggable: view.draggable && view.over != Vec2::ZERO,
                    },
                );
                let outer = self.painter.clone();
                self.painter = outer.with_clip_rect(shown.intersect(outer.clip_rect()));
                if let Some(child) = &view.child {
                    self.laid(child, at - view.scrolled * scale, scale);
                }
                self.painter = outer;
                self.group(&view.bars, at, scale);
            }
            What::Input { block, caret, does } => {
                self.block(block, laid.style, at, scale);
                if self.blink {
                    let color = shade(laid.style.color.unwrap_or([255; 4]));
                    let line = Rect::from_min_size(
                        at + caret.min.to_vec2(),
                        Vec2::new((2.0 * scale.x).max(1.0), caret.height()),
                    );
                    self.painter.rect_filled(line, 0.0, color);
                }
                self.hit(laid.place, rect, does.clone());
            }
            What::Transform { alpha, zoom, child } => {
                if let Some(child) = child {
                    let painter = self.painter.clone();
                    self.painter.multiply_opacity(*alpha);
                    self.laid(child, at, scale * *zoom);
                    self.painter = painter;
                }
            }
        }
    }

    fn button(&mut self, place: Place, rect: Rect, button: &rk_script::ui::Button) {
        let Some(action) = button.action else { return };
        let does = Does::Press {
            action,
            alternate: button.alternate,
            hovered: button.hovered,
            unhovered: button.unhovered,
            keys: button.keys.clone(),
            on_focus: button.on_focus.clone(),
        };
        self.hit(place, rect, does);
    }

    fn window(&mut self, window: &Window, style: &Style, at: Pos2, scale: Vec2) {
        let inner = Rect::from_min_size(at + window.inner.min.to_vec2() * scale, window.inner.size() * scale);
        let corners = corners(style, inner, scale);
        if let Some((x, y, color, blur)) = style.shadow {
            let under = inner.translate(Vec2::new(x, y) * scale);
            self.painter
                .add(RectShape::filled(under, corners, shade(color)).with_blur_width(blur * scale.y));
        }
        if let Some((offset, back)) = &window.back {
            let from = inner.min + *offset * scale;
            let rect = Rect::from_min_size(from, back.size * scale);
            match &back.what {
                // A colour or a picture takes the window's corners.
                What::Fill(color) => {
                    self.painter.rect_filled(rect, corners, shade(*color));
                }
                What::Picture(texture, part) if corners != CornerRadius::ZERO => {
                    let shape = RectShape::filled(rect, corners, Color32::WHITE).with_texture(*texture, *part);
                    self.painter.add(shape);
                }
                _ => self.laid(back, from, scale),
            }
        }
        if let Some(border) = style.border.filter(|b| *b > 0.0) {
            let color = shade(style.border_color.unwrap_or([255; 4]));
            let line = Stroke::new((border * scale.y).max(1.0), color);
            self.painter.rect_stroke(inner, corners, line, StrokeKind::Inside);
        }
        self.group(&window.children, at, scale);
        if let Some((offset, front)) = &window.front {
            self.laid(front, inner.min + *offset * scale, scale);
        }
    }

    fn block(&mut self, block: &Block, style: &Style, at: Pos2, scale: Vec2) {
        let at = at + block.offset;
        for (size, color, x, y) in &style.outlines {
            let middle = at + Vec2::new(*x, *y) * scale;
            let size = size * scale.y;
            // A wide one needs more copies to have round corners.
            let copies = if size > 3.0 { 16 } else { 8 };
            let around = (0..copies).map(|i| Vec2::angled(std::f32::consts::TAU * i as f32 / copies as f32));
            for way in around.take(if size > 0.0 { copies } else { 1 }) {
                self.painter
                    .galley_with_override_text_color(middle + way * size, block.galley.clone(), shade(*color));
            }
        }
        self.painter.galley(at, block.galley.clone(), Color32::WHITE);
        if block.heavy {
            let aside = Vec2::new((scale.y * 0.8).max(0.5), 0.0);
            self.painter.galley(at + aside, block.galley.clone(), Color32::WHITE);
        }
    }

    /// A picture whose borders keep their size. Its middle stretches;
    /// tiles are not drawn as such.
    fn frame(&self, texture: egui::TextureId, natural: Vec2, borders: [f32; 4], rect: Rect, scale: Vec2) {
        let [left, top, right, bottom] = borders;
        let natural = natural.max(Vec2::splat(1.0));
        // Borders wider than the space shrink.
        let fit = |a: f32, b: f32, scale: f32, space: f32| {
            let whole = (a + b) * scale;
            let by = if whole > space && whole > 0.0 {
                scale * space / whole
            } else {
                scale
            };
            (a * by, b * by)
        };
        let (l, r) = fit(left, right, scale.x, rect.width());
        let (t, b) = fit(top, bottom, scale.y, rect.height());
        let xs = [rect.left(), rect.left() + l, rect.right() - r, rect.right()];
        let ys = [rect.top(), rect.top() + t, rect.bottom() - b, rect.bottom()];
        let us = [0.0, left / natural.x, 1.0 - right / natural.x, 1.0];
        let vs = [0.0, top / natural.y, 1.0 - bottom / natural.y, 1.0];
        for i in 0..3 {
            for j in 0..3 {
                let part = Rect::from_min_max(Pos2::new(xs[i], ys[j]), Pos2::new(xs[i + 1], ys[j + 1]));
                if part.width() > 0.0 && part.height() > 0.0 {
                    let uv = Rect::from_min_max(Pos2::new(us[i], vs[j]), Pos2::new(us[i + 1], vs[j + 1]));
                    self.painter.image(texture, part, uv, Color32::WHITE);
                }
            }
        }
    }
}

macro_rules! symbols {
    ($($name:literal $icon:ident)*) => {
        /// The symbols `icon` shows by name, from Phosphor.
        fn symbol(name: &str) -> Option<&'static str> {
            Some(match name { $($name => egui_phosphor::regular::$icon,)* _ => return None })
        }
    };
}

symbols! {
    "arrow-clockwise" ARROW_CLOCKWISE "arrow-counter-clockwise" ARROW_COUNTER_CLOCKWISE
    "arrow-down" ARROW_DOWN "arrow-left" ARROW_LEFT "arrow-right" ARROW_RIGHT "arrow-up" ARROW_UP
    "arrow-u-up-left" ARROW_U_UP_LEFT "arrows-out" ARROWS_OUT "backpack" BACKPACK "bell" BELL "book" BOOK
    "book-open" BOOK_OPEN "bookmark-simple" BOOKMARK_SIMPLE "camera" CAMERA "caret-circle-down" CARET_CIRCLE_DOWN
    "caret-double-right" CARET_DOUBLE_RIGHT "caret-down" CARET_DOWN "caret-left" CARET_LEFT
    "caret-right" CARET_RIGHT "caret-up" CARET_UP "chat-circle" CHAT_CIRCLE "check" CHECK
    "check-circle" CHECK_CIRCLE "circle" CIRCLE "clock" CLOCK "cloud" CLOUD "coins" COINS "cookie" COOKIE
    "crown" CROWN "diamond" DIAMOND "door" DOOR "drop" DROP "envelope" ENVELOPE "eye" EYE "eye-slash" EYE_SLASH
    "fast-forward" FAST_FORWARD "fire" FIRE "flag" FLAG "floppy-disk" FLOPPY_DISK "flower" FLOWER
    "folder" FOLDER "folder-open" FOLDER_OPEN "game-controller" GAME_CONTROLLER "gear" GEAR
    "gear-six" GEAR_SIX "gift" GIFT "hand" HAND "heart" HEART "heart-break" HEART_BREAK "house" HOUSE
    "image" IMAGE "image-broken" IMAGE_BROKEN "info" INFO "key" KEY "leaf" LEAF "lightning" LIGHTNING "list" LIST "lock" LOCK
    "lock-open" LOCK_OPEN "magnifying-glass" MAGNIFYING_GLASS "map-pin" MAP_PIN "map-trifold" MAP_TRIFOLD
    "minus" MINUS "moon" MOON "music-note" MUSIC_NOTE "pause" PAUSE "pencil" PENCIL "phone" PHONE "play" PLAY
    "play-circle" PLAY_CIRCLE "plus" PLUS "power" POWER "question" QUESTION "rewind" REWIND "scroll" SCROLL
    "shield" SHIELD "shopping-cart" SHOPPING_CART "sign-out" SIGN_OUT "skip-forward" SKIP_FORWARD
    "sliders" SLIDERS "smiley" SMILEY "smiley-sad" SMILEY_SAD "sparkle" SPARKLE "speaker-high" SPEAKER_HIGH
    "speaker-slash" SPEAKER_SLASH "square" SQUARE "star" STAR "stop" STOP "sun" SUN "sword" SWORD
    "trash" TRASH "tree" TREE "triangle" TRIANGLE "trophy" TROPHY "user" USER "users" USERS
    "warning" WARNING "x" X
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_script::ui::{Button, Screen, Timer};

    /// Screens on a picture of 1920 by 1080 points, a point to a pixel.
    struct Game {
        ctx: egui::Context,
        k: Look,
        screens: Screens,
        shown: Ui,
        size: Vec2,
        hears: Hears,
        spots: Spots,
    }

    impl Game {
        fn new(children: Vec<Node>) -> Game {
            let ctx = egui::Context::default();
            ctx.set_fonts(crate::fonts());
            let k = Look {
                t: crate::theme::THEME,
                d: crate::design::Design::D.spec(),
            };
            let screen = Screen {
                name: "test".to_owned(),
                serial: 1,
                children,
                ..Screen::default()
            };
            Game {
                ctx,
                k,
                screens: Screens::new(PathBuf::new()),
                shown: Ui {
                    size: [1920.0, 1080.0],
                    screens: vec![screen],
                    ..Ui::default()
                },
                size: Vec2::new(1920.0, 1080.0),
                hears: Hears::Yes,
                spots: Spots::default(),
            }
        }

        fn frame(&mut self, events: Vec<egui::Event>) -> Option<Answer> {
            let input = egui::RawInput {
                screen_rect: Some(Rect::from_min_size(Pos2::ZERO, self.size)),
                events,
                ..Default::default()
            };
            let mut answer = None;
            let mut output = self.ctx.clone().run_ui(input, |ui| {
                let rect = Rect::from_min_size(Pos2::ZERO, self.size);
                let area = ui.interact(rect, ui.id().with("area"), egui::Sense::CLICK | egui::Sense::DRAG);
                self.screens.spots = self.spots.clone();
                answer = self.screens.show(ui, &self.k, &self.shown, rect, &area, self.hears);
            });
            output.textures_delta.clear();
            answer
        }

        /// Moves there, presses and lets go, a frame each.
        fn click(&mut self, x: f32, y: f32) -> Option<Answer> {
            let pos = Pos2::new(x, y);
            let button = |pressed| egui::Event::PointerButton {
                pos,
                button: egui::PointerButton::Primary,
                pressed,
                modifiers: Modifiers::NONE,
            };
            self.frame(vec![egui::Event::PointerMoved(pos)]);
            let down = self.frame(vec![button(true)]);
            let up = self.frame(vec![button(false)]);
            down.or(up)
        }

        fn key(&mut self, key: Key) -> Option<Answer> {
            let event = |pressed| egui::Event::Key {
                key,
                physical_key: None,
                pressed,
                repeat: false,
                modifiers: Modifiers::NONE,
            };
            self.frame(vec![event(true), event(false)])
        }

        /// Where the places of a map are, and their positions.
        fn pins(&mut self) -> Vec<(Rect, Vec2)> {
            self.frame(vec![]);
            self.screens.pins.iter().map(|p| (p.rect, p.at)).collect()
        }

        /// Where each of the screen's nodes is.
        fn rects(&mut self) -> Vec<Rect> {
            fn walk(laid: &Laid, at: Vec2, out: &mut Vec<Rect>) {
                out.push(Rect::from_min_size(at.to_pos2(), laid.size));
                let children = match &laid.what {
                    What::Group(children) => children,
                    What::Window(w) => &w.children,
                    _ => return,
                };
                children.iter().for_each(|(by, c)| walk(c, at + *by, out));
            }
            self.frame(vec![]);
            let mut layout = Layout {
                ctx: self.ctx.clone(),
                k: &self.k,
                kept: &mut self.screens,
                serial: 1,
                next: 0,
                lasting: LASTING,
                scale: Vec2::splat(1.0),
                hover: false,
                slow: false,
                spots: &self.spots,
                screen: Rect::from_min_size(Pos2::ZERO, self.size),
                marker: std::marker::PhantomData,
            };
            let laid = layout.children(&self.shown.screens[0].children, self.size);
            let mut out = Vec::new();
            laid.iter().for_each(|(at, l)| walk(l, *at, &mut out));
            out
        }
    }

    fn node(kind: Kind, style: Style, children: Vec<Node>) -> Node {
        Node {
            kind,
            style: Box::new(style),
            children,
            ..Node::default()
        }
    }

    /// A block of a size, which does `action` when clicked.
    fn block(width: i64, height: i64, action: Option<usize>) -> Node {
        let style = Style {
            xminimum: Some(Length::Pixels(width)),
            yminimum: Some(Length::Pixels(height)),
            ..Style::default()
        };
        Node {
            button: action.map(|a| Button {
                action: Some(a),
                ..Button::default()
            }),
            ..node(Kind::Window, style, vec![])
        }
    }

    fn rect(x: f32, y: f32, w: f32, h: f32) -> Rect {
        Rect::from_min_size(Pos2::new(x, y), Vec2::new(w, h))
    }

    fn pixels(p: i64) -> Option<Length> {
        Some(Length::Pixels(p))
    }

    fn part(p: f64) -> Option<Length> {
        Some(Length::Part(p))
    }

    #[test]
    fn a_button_in_a_button_is_pointed_at_with_it() {
        // As a slot of the save screen with its button to delete it.
        let mut slot = block(400, 200, Some(1));
        slot.children = vec![block(50, 50, Some(2))];
        slot.button.as_mut().unwrap().on_focus = vec![KeyAction {
            key: "save_delete".into(),
            action: 3,
        }];
        let acts = |a: Option<Answer>| match a {
            Some(Answer::Act(action, None)) => Some(action),
            _ => None,
        };
        let mut game = Game::new(vec![slot]);
        // The key is the slot's only while it is pointed at.
        assert_eq!(acts(game.key(Key::Delete)), None);
        assert_eq!(acts(game.click(300.0, 100.0)), Some(1));
        assert_eq!(acts(game.key(Key::Delete)), Some(3));
        assert_eq!(acts(game.click(20.0, 20.0)), Some(2));
        let id = |n: usize| egui::Id::new("game button").with((1u64, n));
        for _ in 0..60 {
            game.frame(vec![]);
        }
        assert_eq!(game.ctx.animate_bool_with_time(id(0), true, FADE), 1.0);
    }

    #[test]
    fn a_button_grows_about_its_middle_under_the_pointer() {
        let mut button = block(200, 100, Some(1));
        button.style.xpos = pixels(100);
        button.style.ypos = pixels(100);
        let mut hover = button.style.clone();
        hover.zoom = Some(1.5);
        button.hover = Some(hover);
        let mut game = Game::new(vec![button]);
        // 10 above it: only there once it has grown.
        assert_eq!(game.click(200.0, 90.0), Some(Answer::GoOn));
        assert_eq!(game.click(200.0, 150.0), Some(Answer::Act(1, None)));
        for _ in 0..60 {
            game.frame(vec![]);
        }
        assert_eq!(game.click(200.0, 90.0), Some(Answer::Act(1, None)));
    }

    #[test]
    fn a_button_that_does_nothing_has_its_size_too() {
        let mut button = block(200, 100, None);
        button.style.zoom = Some(0.5);
        button.children = vec![block(10, 10, None)];
        let mut game = Game::new(vec![button]);
        // The room it takes, itself, and what is in it.
        let rects = game.rects();
        assert_eq!(rects[0], rect(0.0, 0.0, 200.0, 100.0));
        assert_eq!(rects[1], rect(50.0, 25.0, 100.0, 50.0));
    }

    #[test]
    fn a_place_is_found_where_it_shows_and_follows_the_pointer() {
        let mut place = block(200, 100, Some(1));
        place.pin = Some("Lake".into());
        place.style.zoom = Some(0.5);
        (place.style.xpos, place.style.ypos) = (pixels(300), part(0.5));
        (place.style.xanchor, place.style.yanchor) = (part(0.5), part(0.5));
        let mut game = Game::new(vec![place]);
        let half = game.size.y / 2.0;
        assert_eq!(
            game.pins(),
            [(rect(250.0, half - 25.0, 100.0, 50.0), Vec2::new(300.0, half))]
        );
        game.screens.carried = Some(("Lake".into(), Vec2::new(-40.0, 10.0)));
        assert_eq!(
            game.pins(),
            [(rect(210.0, half - 15.0, 100.0, 50.0), Vec2::new(260.0, half + 10.0))]
        );
    }

    #[test]
    fn every_icon_has_its_picture() {
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        ctx.begin_pass(egui::RawInput::default());
        let font = FontId::new(20.0, FontFamily::Name(crate::theme::ICONS_GAME.into()));
        for name in rk_script::icons::icons() {
            assert!(symbol(name).is_none(), "{name} is an icon of the interface too");
            let letter = rk_script::icons::letter(name).unwrap();
            assert!(ctx.fonts_mut(|f| f.has_glyph(&font, letter)), "{name}");
        }
        ctx.end_pass().textures_delta.clear();
    }

    #[test]
    fn a_picture_fits_its_space() {
        let fitted = |fit| {
            let mut part = rect(0.0, 0.0, 400.0, 200.0);
            (super::fitted(fit, Vec2::new(100.0, 100.0), &mut part), part)
        };
        let all = rect(0.0, 0.0, 400.0, 200.0);
        assert_eq!(fitted(Fit::Contain), (Vec2::new(100.0, 50.0), all));
        assert_eq!(
            fitted(Fit::Cover),
            (Vec2::new(100.0, 100.0), rect(100.0, 0.0, 200.0, 200.0))
        );
        assert_eq!(fitted(Fit::Fill), (Vec2::new(100.0, 100.0), all));
    }

    #[test]
    fn a_hotspot_lies_over_its_thing_and_is_pointed_at_by_its_shape() {
        let thing = |name: &str| Thing::Name(name.to_owned());
        let hotspot = |name: &str, action| {
            let mut mark = block(60, 60, None);
            mark.style.xpos = part(0.5);
            mark.style.xanchor = part(0.5);
            mark.style.yanchor = part(1.0);
            Node {
                over: Some(rk_script::ui::Over {
                    thing: thing(name),
                    highlight: Some([255, 0, 0, 255]),
                    idle_highlight: (name == "Desk").then_some([0, 0, 255, 255]),
                    highlight_fill: Some([255, 255, 255, 100]),
                    idle_highlight_fill: None,
                    highlight_edge: None,
                    highlight_behind: Behind::Hidden,
                }),
                children: vec![mark],
                ..block(0, 0, Some(action))
            }
        };
        let mut game = Game::new(vec![hotspot("Door", 1), hotspot("Desk", 2), hotspot("Gone", 3)]);
        let found = [
            (thing("Door"), Some(rect(400.0, 300.0, 200.0, 400.0))),
            (thing("Desk"), Some(rect(1000.0, 20.0, 100.0, 100.0))),
            (thing("Gone"), None),
        ];
        game.spots = Spots::of(found.to_vec(), None);
        // In its box, but not on it.
        assert_eq!(game.click(450.0, 600.0), Some(Answer::GoOn));
        let outlined = |thing: Thing, line, fill| Outlined {
            thing,
            line,
            edge: [0; 4],
            fill,
            behind: Behind::Hidden,
        };
        let idle = outlined(thing("Desk"), [0, 0, 255, 255], [255, 255, 255, 0]);
        assert_eq!(game.screens.outlined, std::slice::from_ref(&idle));
        // On its mark, over its top. That of the desk stays on the screen.
        assert_eq!(game.click(500.0, 260.0), Some(Answer::Act(1, None)));
        assert_eq!(game.click(1050.0, 30.0), Some(Answer::Act(2, None)));
        // One that is nowhere is at the foot of the screen.
        assert_eq!(game.click(960.0, 950.0), Some(Answer::Act(3, None)));
        game.spots = Spots::of(found.to_vec(), Some(thing("Door")));
        assert_eq!(game.click(450.0, 600.0), Some(Answer::Act(1, None)));
        for _ in 0..60 {
            game.frame(vec![]);
        }
        let door = outlined(thing("Door"), [255, 0, 0, 255], [255, 255, 255, 100]);
        assert_eq!(game.screens.outlined, [door, idle]);
    }

    #[test]
    fn the_picture_of_a_save_shows_once_it_is_there_and_again_when_it_changes() {
        let dir = std::env::temp_dir().join(format!("renkatsu-shot-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let file = dir.join("1-1.png");
        let _ = std::fs::remove_file(&file);
        let name = file.to_str().unwrap();
        let mut game = Game::new(vec![]);
        let ctx = game.ctx.clone();
        assert!(game.screens.picture(&ctx, name, Some(1)).is_none());
        assert!(game.screens.warnings.is_empty());
        rk_render::save_png(&file, 4, 2, &[200; 32]).unwrap();
        let first = game.screens.picture(&ctx, name, Some(1)).unwrap();
        assert_eq!(first.size(), [4, 2]);
        assert_eq!(game.screens.picture(&ctx, name, Some(1)).unwrap().id(), first.id());
        rk_render::save_png(&file, 2, 2, &[100; 16]).unwrap();
        assert_eq!(game.screens.picture(&ctx, name, Some(2)).unwrap().size(), [2, 2]);
        std::fs::remove_dir_all(&dir).unwrap();
        ctx.tex_manager().write().take_delta().clear();
    }

    #[test]
    fn a_window_takes_its_child_its_padding_and_its_place() {
        let style = Style {
            xpos: part(1.0),
            xanchor: part(1.0),
            ypos: part(0.5),
            yanchor: part(0.5),
            xoffset: Some(-20.0),
            margin: Some([Length::Pixels(5); 4]),
            padding: Some([Length::Pixels(10); 4]),
            ..Style::default()
        };
        let mut game = Game::new(vec![node(Kind::Window, style, vec![block(100, 50, None)])]);
        // 100 and 15 on each side; the right edge 20 from the picture's.
        assert_eq!(
            game.rects(),
            [rect(1770.0, 500.0, 130.0, 80.0), rect(1785.0, 515.0, 100.0, 50.0)]
        );
    }

    #[test]
    fn boxes_and_grids_follow_ren_py() {
        let spaced = Style {
            spacing: Some(10.0),
            ..Style::default()
        };
        let mut low = block(30, 20, None);
        low.style.ypos = part(1.0);
        low.style.yanchor = part(1.0);
        let row = node(Kind::Horizontal, spaced.clone(), vec![block(100, 50, None), low]);
        // As high as the highest, whose foot the other one stands at.
        assert_eq!(
            Game::new(vec![row]).rects(),
            [
                rect(0.0, 0.0, 140.0, 50.0),
                rect(0.0, 0.0, 100.0, 50.0),
                rect(110.0, 30.0, 30.0, 20.0)
            ]
        );

        let grid = Kind::Grid {
            cols: 2,
            rows: 2,
            transpose: false,
        };
        let cells = vec![block(10, 10, None), block(40, 20, None), block(5, 5, None)];
        // Every cell is as large as the largest.
        let rects = Game::new(vec![node(grid, spaced, cells)]).rects();
        assert_eq!(rects[0], rect(0.0, 0.0, 90.0, 50.0));
        assert_eq!(rects[2].min, Pos2::new(50.0, 0.0));
        assert_eq!(rects[3].min, Pos2::new(0.0, 30.0));

        let wrap = Style {
            box_wrap: true,
            ..Style::default()
        };
        let wide = (0..3).map(|_| block(800, 40, None)).collect();
        let rects = Game::new(vec![node(Kind::Horizontal, wrap, wide)]).rects();
        assert_eq!(rects[3].min, Pos2::new(0.0, 40.0));
    }

    #[test]
    fn a_click_does_what_is_under_it_or_goes_on() {
        let mut game = Game::new(vec![block(100, 50, Some(3))]);
        assert_eq!(game.click(20.0, 20.0), Some(Answer::Act(3, None)));
        assert_eq!(game.click(500.0, 500.0), Some(Answer::GoOn));
        assert_eq!(game.key(Key::Space), Some(Answer::GoOn));
        // Half the size, and half the way.
        game.size = Vec2::new(960.0, 540.0);
        assert_eq!(game.click(60.0, 20.0), Some(Answer::GoOn));
        assert_eq!(game.click(40.0, 20.0), Some(Answer::Act(3, None)));
    }

    #[test]
    fn a_modal_screen_keeps_the_clicks() {
        let mut game = Game::new(vec![block(100, 50, Some(3))]);
        let mut right = block(100, 50, Some(4));
        right.style.xpos = pixels(300);
        game.shown.screens.push(Screen {
            name: "over".to_owned(),
            serial: 2,
            modal: true,
            children: vec![right],
            ..Screen::default()
        });
        assert_eq!(game.click(20.0, 20.0), None);
        assert_eq!(game.click(800.0, 800.0), None);
        assert_eq!(game.key(Key::Space), None);
        assert_eq!(game.click(320.0, 20.0), Some(Answer::Act(4, None)));
    }

    #[test]
    fn the_arrow_keys_and_the_digits_choose() {
        let column = node(
            Kind::Vertical,
            Style::default(),
            (1..4).map(|i| block(100, 50, Some(i))).collect(),
        );
        let mut game = Game::new(vec![column]);
        game.key(Key::ArrowDown);
        game.key(Key::ArrowDown);
        assert_eq!(game.key(Key::Enter), Some(Answer::Act(2, None)));
        game.key(Key::ArrowDown);
        game.key(Key::ArrowDown);
        assert_eq!(game.key(Key::Enter), Some(Answer::Act(1, None)));
        assert_eq!(game.key(Key::Num3), None);
        game.shown.screens[0].name = "choice".to_owned();
        assert_eq!(game.key(Key::Num3), Some(Answer::Act(3, None)));
    }

    #[test]
    fn typing_dragging_and_waiting_give_their_answers() {
        let input = Kind::Input {
            text: "Ad".to_owned(),
            length: Some(3),
            allow: None,
            exclude: Some("{}".to_owned()),
            prefix: String::new(),
            suffix: String::new(),
            mask: None,
            changed: None,
            entered: Some(5),
        };
        let mut game = Game::new(vec![node(input, Style::default(), vec![])]);
        game.frame(vec![]);
        game.hears = Hears::Soon;
        game.frame(vec![egui::Event::Text("{ab".to_owned())]);
        game.hears = Hears::Yes;
        assert_eq!(game.key(Key::Enter), Some(Answer::Act(5, Some("Ada".to_owned()))));

        let style = Style {
            xmaximum: pixels(200),
            ymaximum: pixels(20),
            ..Style::default()
        };
        let bar = Kind::Bar {
            value: 0.0,
            range: 100.0,
            action: Some(6),
        };
        let mut game = Game::new(vec![node(bar, style, vec![])]);
        assert_eq!(game.click(50.0, 10.0), Some(Answer::Act(6, Some("25".to_owned()))));

        // The bar stays held while the story is busy, wherever the pointer
        // goes.
        let at = |x: f32, y: f32| egui::Event::PointerMoved(Pos2::new(x, y));
        let press = |pressed| egui::Event::PointerButton {
            pos: Pos2::new(50.0, 10.0),
            button: egui::PointerButton::Primary,
            pressed,
            modifiers: Modifiers::NONE,
        };
        game.frame(vec![at(50.0, 10.0)]);
        game.frame(vec![press(true)]);
        game.hears = Hears::Soon;
        assert_eq!(game.frame(vec![at(60.0, 300.0)]), None);
        game.hears = Hears::Yes;
        assert_eq!(
            game.frame(vec![at(100.0, 300.0)]),
            Some(Answer::Act(6, Some("50".to_owned())))
        );

        let mut game = Game::new(vec![]);
        game.shown.screens[0].timers.push(Timer {
            seconds: 0.05,
            action: 7,
            repeat: false,
        });
        let answers: Vec<Answer> = (0..20).filter_map(|_| game.frame(vec![])).collect();
        assert_eq!(answers, [Answer::Act(7, None)]);
    }

    #[test]
    fn a_viewport_scrolls_what_does_not_fit() {
        let style = Style {
            xmaximum: pixels(200),
            ymaximum: pixels(100),
            ..Style::default()
        };
        let view = Kind::Viewport {
            x: Length::Part(0.0),
            y: Length::Part(1.0),
            wheel: true,
            draggable: true,
            across: None,
            down: None,
            gap: 0.0,
            child: [None, None],
        };
        let list = node(
            Kind::Vertical,
            Style::default(),
            (0..5).map(|i| block(200, 50, Some(i))).collect(),
        );
        let mut game = Game::new(vec![node(view, style, vec![list])]);
        // It starts at its end.
        assert_eq!(game.click(20.0, 20.0), Some(Answer::Act(3, None)));
        game.screens.scrolled.values_mut().for_each(|s| *s = Vec2::ZERO);
        assert_eq!(game.click(20.0, 20.0), Some(Answer::Act(0, None)));
        // What is outside it is not there to click.
        assert_eq!(game.click(20.0, 120.0), Some(Answer::GoOn));
    }

    #[test]
    fn text_tags_change_the_look() {
        let cut = |text: &str| -> Vec<(String, Letters)> { runs(text, &Style::default()) };
        let words = |text: &str| cut(text).into_iter().map(|(t, _)| t).collect::<String>();
        assert_eq!(words("{b}Hello{/b}, {{you}.{w}{nw}{p}Next"), "Hello, {you}.\nNext");
        assert_eq!(words("an open { stays"), "an open { stays");
        let found = cut("a{b}b{size=+8}c{/size}{/b}{color=#f00}d");
        let looks: Vec<_> = found.iter().map(|(_, l)| (l.bold, l.size, l.color)).collect();
        assert_eq!(
            looks,
            [
                (false, 22.0, Color32::WHITE),
                (true, 22.0, Color32::WHITE),
                (true, 30.0, Color32::WHITE),
                (false, 22.0, Color32::RED),
            ]
        );
    }

    #[test]
    fn keys_go_by_ren_pys_names() {
        let press = |key| (key, Modifiers::NONE);
        assert!(is_key("K_RETURN", press(Key::Enter)));
        assert!(is_key("K_a", press(Key::A)));
        assert!(is_key("game_menu", press(Key::Escape)));
        assert!(is_key("ctrl_K_s", (Key::S, Modifiers::COMMAND)));
        assert!(!is_key("K_s", (Key::S, Modifiers::COMMAND)));
        assert!(is_key("K_1", press(Key::Num1)));
        assert!(!is_key("mouseup_1", press(Key::Num1)));
    }

    fn line(text: &str, speed: f64) -> Node {
        let kind = Kind::Text {
            text: text.to_owned(),
            slow: Some(speed),
        };
        node(kind, Style::default(), vec![])
    }

    #[test]
    fn a_line_keeps_the_pace_of_its_tags() {
        let mut r = Reading::new((1, 1), "ab{w}cd{w=0.5}{cps=*2}efgh{/cps}", 10.0);
        r.pass(0.1);
        assert_eq!(r.letters, 1.0);
        r.pass(1.0);
        // It waits there for a click.
        assert_eq!((r.letters, r.whole()), (2.0, false));
        assert!(r.hurry());
        r.pass(0.2);
        assert_eq!(r.letters, 4.0);
        r.pass(0.4);
        assert_eq!(r.letters, 4.0);
        r.pass(0.2);
        assert!((r.letters - 6.0).abs() < 1e-6, "{}", r.letters);
        assert!(r.hurry() && r.whole() && !r.hurry());

        let r = Reading::new((1, 1), "there{w} at once{fast} and the rest", 10.0);
        assert_eq!((r.letters, r.end(), r.whole()), (13.0, 26.0, false));
        // All at once, but for where it waits.
        let mut r = Reading::new((1, 1), "one{p}two", 0.0);
        r.pass(0.0);
        assert_eq!((r.letters, r.whole()), (3.0, false));
        assert!(r.hurry());
        r.pass(0.0);
        assert!(r.whole());
    }

    #[test]
    fn letters_that_did_not_appear_draw_nothing_and_move_nothing() {
        let mut game = Game::new(vec![]);
        game.frame(vec![]);
        let style = Style {
            underline: true,
            ..Style::default()
        };
        let whole = {
            let mut layout = Layout {
                ctx: game.ctx.clone(),
                k: &game.k,
                kept: &mut game.screens,
                serial: 1,
                next: 0,
                lasting: LASTING,
                scale: Vec2::splat(1.0),
                hover: false,
                slow: false,
                spots: &Spots::default(),
                screen: Rect::NOTHING,
                marker: std::marker::PhantomData,
            };
            match layout.text("one\ntwo", &style, Vec2::splat(500.0), Vec2::ZERO).1 {
                What::Text(block) => block.galley,
                _ => unreachable!(),
            }
        };
        let some = hide(&whole, 5);
        let shown = |galley: &Galley, row: usize| {
            let row = &galley.rows[row].row;
            let letters = &row.visuals.mesh.vertices[row.visuals.glyph_vertex_range.clone()];
            letters.iter().filter(|v| v.pos != Pos2::ZERO).count()
        };
        assert_eq!((shown(&some, 0), shown(&some, 1)), (shown(&whole, 0), 4));
        assert_eq!(some.rect, whole.rect);
        // The line under them ends where they do.
        let row = &some.rows[1].row;
        let line = &row.visuals.mesh.vertices[row.visuals.glyph_vertex_range.end..];
        assert!(!line.is_empty() && line.iter().all(|v| v.pos.x <= row.glyphs[1].pos.x));
    }

    #[test]
    fn what_comes_after_the_line_waits_for_it() {
        let mark = Node {
            after_text: true,
            ..block(20, 20, None)
        };
        let mut game = Game::new(vec![line("A line.", 1.0), mark]);
        game.frame(vec![]);
        assert!(!game.screens.whole() && !game.screens.still());
        assert_eq!(game.screens.shows(), Some((0, false)));
        // The game menu hides it, and it is as far as it was after.
        let shown = std::mem::take(&mut game.shown.screens[0].children);
        game.shown.menu = true;
        game.frame(vec![]);
        game.shown.screens[0].children = shown;
        game.shown.menu = false;
        game.frame(vec![]);
        assert!(!game.screens.whole());
        assert!(game.screens.hurry() && game.screens.whole());
        game.shown.screens[0].children.clear();
        game.frame(vec![]);
        assert!(game.screens.reading.is_none());
        assert_eq!(game.screens.shows(), Some((usize::MAX, true)));
        game.screens.begin();
        assert_eq!(game.screens.shows(), None);
    }

    #[test]
    fn keys_no_screen_takes_do_what_the_game_says() {
        let mut game = Game::new(vec![]);
        let keys = ["rollback", "rollforward", "toggle_skip", "skip", "game_menu"];
        let named = |(action, key): (usize, &&str)| KeyAction {
            key: (*key).to_owned(),
            action,
        };
        game.shown.keys = keys.iter().enumerate().map(named).collect();
        let act = |action| Some(Answer::Act(action, None));
        assert_eq!(game.key(Key::PageUp), act(0));
        assert_eq!(game.key(Key::Tab), act(2));
        assert_eq!(game.key(Key::Escape), act(4));
        let wheel = |y| egui::Event::MouseWheel {
            unit: egui::MouseWheelUnit::Line,
            delta: Vec2::new(0.0, y),
            phase: egui::TouchPhase::Move,
            modifiers: Modifiers::NONE,
        };
        game.frame(vec![egui::Event::PointerMoved(Pos2::new(50.0, 50.0))]);
        assert_eq!(game.frame(vec![wheel(1.0)]), act(0));
        assert_eq!(game.frame(vec![wheel(-1.0)]), act(1));

        // Held, it starts the skipping once; let go, it ends it.
        let mut held = |down| {
            let modifiers = if down { Modifiers::CTRL } else { Modifiers::NONE };
            let answer = game.frame(vec![egui::Event::ModifiersChanged(modifiers)]);
            game.shown.keys[3].key = if down { "stop_skipping" } else { "skip" }.to_owned();
            answer
        };
        assert_eq!(
            (held(true), held(true), held(false), held(false)),
            (act(3), None, act(3), None)
        );

        game.shown.screens[0].modal = true;
        assert_eq!(game.key(Key::PageUp), None);
    }
}
