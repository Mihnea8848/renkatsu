// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Saving a character of the scene as a file of its own (`.rkchara`), with
//! what it wears, who it is and how it is set up, and putting such a file
//! into a scene.

use crate::card_picture::{self, FRAMES, GIRLS};
use crate::mugshot::Figure;
use crate::scene::{Content, ObjectId};
use crate::state::{Look, State};
use anyhow::{Context, Result};
use eframe::egui::{self, RichText, Sense, TextureHandle, Ui, Vec2};
use rk_chara::import::{renkatsu, Card, Wear};
use std::path::{Path, PathBuf};
use std::sync::{Arc, Mutex, PoisonError};

/// What a character keeps from the scene it is saved from.
const KEPT: [&str; 9] = [
    "outfit",
    "outdoor_shoes",
    "accessories",
    "liquid_clothes",
    "game_skirts",
    "skirt_kinds",
    "better_penetration",
    "simulate",
    "voice",
];

/// The window's fields.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Form {
    object: ObjectId,
    pub title: String,
    name: String,
    made_by: String,
    notes: String,
    frame: usize,
    problem: Option<String>,
}

impl Form {
    pub fn ready(&self) -> bool {
        !self.name.trim().is_empty()
    }
}

/// The pictures of the character in each frame, once they are drawn, or why
/// they are not.
pub type Drawn = Arc<Mutex<Option<Result<Vec<image::RgbaImage>, String>>>>;

/// The pictures being drawn for the open window.
#[derive(Default)]
pub struct Pictures {
    drawn: Drawn,
    shown: Vec<TextureHandle>,
}

impl Pictures {
    pub fn ready(&self) -> bool {
        !self.shown.is_empty()
    }
}

/// The files a character is made of: its card, the card it is dressed from
/// and the outfit files on it.
fn files(st: &State, content: &Content) -> Option<(PathBuf, Option<PathBuf>, Vec<Wear>)> {
    let Content::Character {
        card,
        outfits_from,
        outfit_files,
        ..
    } = content
    else {
        return None;
    };
    let on_disk = |f: &PathBuf| st.project.resolve(f);
    let worn = outfit_files.iter().map(|f| Wear {
        file: on_disk(&f.file),
        outfit: f.outfit,
        parts: f.parts(),
    });
    Some((on_disk(card), outfits_from.as_ref().map(on_disk), worn.collect()))
}

/// The window for a character, whose pictures are asked for.
pub fn open(st: &mut State, id: ObjectId) -> Option<Form> {
    let object = st.doc.scene().get(id)?.clone();
    let (card, outfits_from, worn) = files(st, &object.content)?;
    let Content::Character {
        outfit, outdoor_shoes, ..
    } = object.content
    else {
        return None;
    };
    let read = Card::load(&card).ok()?;
    let sheet = read.sheet();
    let form = Form {
        object: id,
        title: object.name.clone(),
        name: object.name,
        made_by: sheet.map(|s| s.made_by.clone()).unwrap_or_default(),
        notes: sheet.map(|s| s.notes.clone()).unwrap_or_default(),
        frame: if read.male() { GIRLS } else { 0 },
        problem: None,
    };
    let game = st.content()?;
    st.pictures = Pictures::default();
    if let Some(mugshots) = &st.library.mugshots {
        mugshots.draw(Figure {
            card,
            outfits_from,
            worn,
            options: rk_chara::import::Options {
                outfit: Some(outfit),
                outdoor_shoes,
                skirts_on_gpu: false,
            },
            game,
            done: st.pictures.drawn.clone(),
        });
    }
    Some(form)
}

/// The settings of `content` a character file keeps.
fn settings(content: &Content) -> Result<toml::Table> {
    let mut kept = toml::Table::try_from(content)?;
    kept.retain(|name, _| KEPT.contains(&name));
    if let Some(voice) = kept.get_mut("voice").and_then(|v| v.as_table_mut()) {
        // The lines belong to the scene.
        voice.remove("line");
    }
    Ok(kept)
}

/// The character of `card` as its file has it set up; `file` is where the
/// card lies.
pub fn content(card: PathBuf, file: &Path) -> Content {
    let plain = Content::character(card);
    let own = file
        .extension()
        .is_some_and(|e| e.eq_ignore_ascii_case(renkatsu::EXTENSION));
    let kept = own
        .then(|| Card::load(file).ok()?.sheet().map(|s| s.studio.clone()))
        .flatten();
    let with = |kept: toml::Table| {
        let mut all = toml::Table::try_from(&plain).ok()?;
        all.extend(kept.into_iter().filter(|(name, _)| KEPT.contains(&&**name)));
        all.try_into().ok()
    };
    kept.and_then(with).unwrap_or(plain)
}

/// Writes the file into the project's characters.
pub fn save(st: &mut State, form: &Form) -> Result<()> {
    let object = st.doc.scene().get(form.object).context("the character is gone")?;
    let (card, outfits_from, worn) = files(st, &object.content).context("no character")?;
    let Content::Character { profile, .. } = &object.content else {
        unreachable!("it has a card");
    };
    let read = Card::load(&card)?;
    let who = match profile {
        Some(changed) => (**changed).clone().of(&read.profile()),
        None => read.profile(),
    };
    let mut sheet = renkatsu::Sheet::new(who);
    if let Some(was) = read.sheet() {
        sheet.id = was.id.clone();
    }
    sheet.made_by = form.made_by.trim().to_owned();
    sheet.notes = form.notes.trim().to_owned();
    sheet.studio = settings(&object.content)?;
    let picture = {
        let drawn = st.pictures.drawn.lock().unwrap_or_else(PoisonError::into_inner);
        match &*drawn {
            Some(Ok(cards)) => card_picture::png(cards.get(form.frame).context("no such frame")?)?,
            Some(Err(why)) => anyhow::bail!("the picture could not be drawn: {why}"),
            None => anyhow::bail!("the picture is not drawn yet"),
        }
    };
    let outfits = outfits_from.map(std::fs::read).transpose()?;
    let file = renkatsu::write(&picture, sheet, &std::fs::read(&card)?, outfits.as_deref(), &worn)?;
    let rel = st.project.add_character(&file, form.name.trim())?;
    st.project.save()?;
    st.library.refresh(&st.project);
    st.log.info(format!("Saved {rel}"));
    Ok(())
}

/// The window's fields and pictures.
pub fn show(ui: &mut Ui, k: &Look, form: &mut Form, pictures: &mut Pictures) {
    let t = &k.t;
    let failed = {
        let drawn = pictures.drawn.lock().unwrap_or_else(PoisonError::into_inner);
        if let (Some(Ok(cards)), true) = (&*drawn, pictures.shown.is_empty()) {
            let texture = |card: &image::RgbaImage| {
                let size = [card.width() as usize, card.height() as usize];
                let pixels = egui::ColorImage::from_rgba_unmultiplied(size, card);
                let options = egui::TextureOptions::LINEAR.with_mipmap_mode(Some(egui::TextureFilter::Linear));
                ui.ctx().load_texture("character card", pixels, options)
            };
            pictures.shown = cards.iter().map(texture).collect();
        }
        matches!(&*drawn, Some(Err(_)))
    };
    let card = |ui: &mut Ui, frame: usize, size: Vec2, sense: Sense| {
        let (rect, resp) = ui.allocate_exact_size(size, sense);
        match pictures.shown.get(frame) {
            Some(texture) => egui::Image::new(texture).corner_radius(k.radius()).paint_at(ui, rect),
            None => {
                ui.painter().rect_filled(rect, k.radius(), t.input);
            }
        }
        (rect, resp)
    };
    ui.horizontal_top(|ui| {
        let (rect, _) = card(ui, form.frame, Vec2::new(189.0, 264.0), Sense::hover());
        if pictures.shown.is_empty() && !failed {
            ui.put(rect, egui::Spinner::new());
        }
        ui.add_space(8.0);
        ui.vertical(|ui| {
            let wide = ui.available_width();
            for (label, text) in [
                ("Name", &mut form.name),
                ("Made by", &mut form.made_by),
                ("Notes", &mut form.notes),
            ] {
                ui.horizontal(|ui| {
                    ui.allocate_ui_with_layout(
                        Vec2::new(56.0, 22.0),
                        egui::Layout::left_to_right(egui::Align::Center),
                        |ui| {
                            ui.set_min_width(56.0);
                            ui.label(label);
                        },
                    );
                    ui.add(egui::TextEdit::singleline(text).desired_width(wide - 78.0));
                });
            }
            ui.add_space(8.0);
            // Any frame goes with any character.
            for row in [0..GIRLS, GIRLS..FRAMES.len()] {
                ui.horizontal(|ui| {
                    ui.spacing_mut().item_spacing.x = 6.0;
                    for frame in row {
                        let (rect, resp) = card(ui, frame, Vec2::new(36.0, 50.0), Sense::click());
                        let resp = resp.on_hover_text(FRAMES[frame].name);
                        if frame == form.frame || resp.hovered() {
                            let color = if frame == form.frame { t.select } else { t.hover };
                            let stroke = egui::Stroke::new(2.0, color);
                            ui.painter()
                                .rect_stroke(rect, k.radius(), stroke, egui::StrokeKind::Outside);
                        }
                        if resp.clicked() {
                            form.frame = frame;
                        }
                    }
                });
                ui.add_space(4.0);
            }
        });
    });
    if let Some(problem) = &form.problem {
        ui.add_space(4.0);
        ui.label(RichText::new(problem).color(t.accent));
    }
}

/// The form again, with why saving it failed.
pub fn failed(mut form: Form, why: anyhow::Error) -> Form {
    form.problem = Some(format!("{why:#}"));
    form
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_character_keeps_its_setup_and_leaves_the_scenes_own_behind() {
        let mut her = Content::character("Characters/a.png".into());
        if let Content::Character {
            outfit, sweat, clothes, ..
        } = &mut her
        {
            (*outfit, *sweat, clothes[0]) = (2, 0.5, 3);
        }
        let kept = settings(&her).unwrap();
        assert_eq!(kept.get("outfit").and_then(|v| v.as_integer()), Some(2));
        assert!(["card", "sweat", "clothes"]
            .iter()
            .all(|name| !kept.contains_key(*name)));
    }
}
