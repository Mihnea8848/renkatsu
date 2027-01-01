// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Making, naming and moving times of day. A time's name is in the story's
//! scripts, in its own file and in the scenes with changes of their own for
//! it, and its hour is the script's: what changes one of them here is
//! written to the disk at once, as when a file is renamed in Content.

use anyhow::{Context, Result};
use rk_script::{replaced, Key, Names, Registry, Script};

use crate::daytime_page::Page;
use crate::daytimes::{self, same, Category, Changes};
use crate::editor::Texts;
use crate::state::State;
use crate::widgets;

/// Colours for times of day to start from.
pub const COLOURS: widgets::Presets = [
    ("Rose", [0xe0, 0x8f, 0xa8]),
    ("Blue", [0x5f, 0xa8, 0xe0]),
    ("Gold", [0xe3, 0xb9, 0x55]),
    ("Orange", [0xe8, 0x8a, 0x5c]),
    ("Purple", [0x9b, 0x74, 0xcc]),
    ("Indigo", [0x5a, 0x66, 0xb4]),
    ("Grey", [0x86, 0x93, 0xa1]),
];

/// The most times, weathers or events the studio makes: a story shows a few
/// of each, and more are hard to tell apart in a menu. Scripts and files can
/// have more.
const MOST: usize = 24;

fn script(texts: &Texts) -> Script {
    let stories = texts.iter().filter(|(rel, _)| !rk_script::is_python(rel));
    Script::load(stories.map(|(rel, t)| (rel.clone(), t)), &Registry::renkatsu())
}

/// The scripts that change when a time gets another name.
fn renamed(texts: &Texts, registry: &Registry, old: &str, new: &str) -> Texts {
    let names = Names::read(texts.iter().map(|(rel, t)| (rel.as_str(), t.as_str())), registry);
    let key = Key::time(old);
    let mut out = Texts::new();
    for (rel, text) in texts {
        let places = names.places(&key, rel, text);
        if !places.is_empty() {
            out.insert(rel.clone(), replaced(text, &places, new));
        }
    }
    let mut all = texts.clone();
    all.extend(out.clone());
    let script = script(&all);
    let written = names.given(&key).is_some();
    let edit = match written {
        true => script.time_light(new, old),
        false => script.name_part(old, new),
    };
    if let Some(edit) = edit {
        out.insert(edit.file.to_string(), edit.apply(&all[&*edit.file]));
    }
    out
}

fn counted(n: usize, one: &str) -> Option<String> {
    match n {
        0 => None,
        1 => Some(format!("1 {one}")),
        n => Some(format!("{n} {one}s")),
    }
}

impl State {
    /// Why a time of day can not have a name, if so. `own` is the one it
    /// has.
    pub fn wrong_daytime_name(&self, own: Option<&str>, name: &str) -> Option<String> {
        let name = name.trim();
        let times = self.daytimes.times(&self.doc);
        let mut others = times.iter().filter(|t| !own.is_some_and(|own| same(own, &t.name)));
        rk_script::wrong_time_name(name).or_else(|| {
            let other = others.find(|t| same(&t.name, name))?;
            let one = if other.category == Category::Event { "an" } else { "a" };
            Some(format!("There is already {one} {} '{name}'", other.category.word()))
        })
    }

    /// Gives a time of day another name everywhere.
    pub fn rename_daytime(&mut self, ctx: &egui::Context, old: &str, new: &str) {
        let new = new.trim();
        if new == old {
            return;
        }
        if let Some(why) = self.wrong_daytime_name(Some(old), new) {
            return self.say_wrong(why);
        }
        match self.daytime_renamed(ctx, old, new) {
            Ok(places) if places.is_empty() => {}
            Ok(places) => self.say(format!("Renamed in {}", places.join(" and "))),
            Err(e) => {
                self.log.error(format!("{old} could not be renamed: {e:#}"));
                self.say_wrong(format!("{old} could not be renamed"));
            }
        }
        self.read_daytimes();
    }

    /// Gives the places that changed, for the user.
    fn daytime_renamed(&mut self, ctx: &egui::Context, old: &str, new: &str) -> Result<Vec<String>> {
        let file = self
            .doc
            .times
            .file(old)
            .map(|file| (file.to_owned(), daytimes::moved(file, new)));
        let file = file.filter(|(from, to)| from != to);
        if let Some((_, to)) = &file {
            let taken = self.project.root.join(to).exists() && !same(old, new);
            anyhow::ensure!(!taken, "there is already a file {to}");
        }
        let registry = self.story.registry.clone();
        let scripts = std::cell::Cell::new(0);
        self.story.rewrite(ctx, &self.project, &|texts| {
            let changed = renamed(texts, &registry, old, new);
            scripts.set(changed.len());
            changed
        })?;
        if let Some((from, to)) = file {
            let root = &self.project.root;
            std::fs::rename(root.join(&from), root.join(&to)).with_context(|| format!("renaming {from}"))?;
        }
        daytimes::rename_inside(&self.project, old, new)?;
        let scenes = self
            .project
            .change_scenes(&mut |scene| daytimes::rename(&mut scene.daytimes, old, new))?;
        self.doc.rename_daytime(old, new);
        daytimes::rename(&mut self.saved.daytimes, old, new);
        if let Some(game) = &mut self.game {
            game.rename_daytime(old, new);
        }
        let page = &mut self.daytime_page;
        for name in [&mut page.name, &mut page.at].into_iter().flatten() {
            if same(name, old) {
                *name = new.to_owned();
            }
        }
        Ok([counted(scripts.get(), "script"), counted(scenes, "scene")]
            .into_iter()
            .flatten()
            .collect())
    }

    /// Why there can not be one more of a category, if so.
    pub fn daytimes_full(&self, category: Category) -> Option<String> {
        let times = self.daytimes.times(&self.doc);
        let full = times.iter().filter(|t| t.category == category).count() >= MOST;
        let many = match category {
            Category::Time => "times of day",
            Category::Weather => "weathers",
            Category::Event => "events",
        };
        full.then(|| format!("A project has at most {MOST} {many}"))
    }

    /// Makes a time, a weather or an event. A time is one that only the
    /// story switches to, until it gets an hour.
    pub fn new_daytime(&mut self, category: Category, name: &str) {
        let name = name.trim();
        if let Some(why) = self.wrong_daytime_name(None, name) {
            return self.say_wrong(why);
        }
        let times = self.daytimes.times(&self.doc);
        let used = |rgb: [u8; 3]| {
            times.iter().any(|t| {
                let [r, g, b, _] = crate::daytime_menu::tint(self, t).to_array();
                [r, g, b] == rgb
            })
        };
        let color = COLOURS.iter().find(|c| !used(c.1)).unwrap_or(&COLOURS[0]).1;
        self.doc.edit_daytime(name, false, |changes: &mut Changes| {
            changes.color = Some(widgets::color_hex(color.map(|c| f32::from(c) / 255.0)));
            changes.category = Some(category);
        });
        self.doc.times.pick(category, Some(name.to_owned()));
        self.daytime_page = Page {
            category,
            name: Some(name.to_owned()),
            at: None,
        };
    }

    /// Makes a time without an hour, a weather or an event one of another
    /// category.
    pub fn move_daytime(&mut self, name: &str, to: Category) {
        if let Some(why) = self.daytimes_full(to) {
            return self.say_wrong(why);
        }
        self.doc.end_gesture();
        self.doc
            .edit_daytime(name, false, |changes| changes.category = Some(to));
        let times = self.daytimes.times(&self.doc);
        self.doc.times.settle(&times);
    }

    /// A name none has yet.
    pub fn free_daytime_name(&self, category: Category) -> String {
        let new = format!("New {}", category.word());
        let names = std::iter::once(new.clone()).chain((2..).map(|n| format!("{new} {n}")));
        let mut free = names.filter(|n| self.wrong_daytime_name(None, n).is_none());
        free.next().unwrap_or_default()
    }

    /// The minutes at which a time can start: after the one before it and
    /// before the next. None for a clock without hours.
    pub fn daytime_span(&self, name: &str) -> Option<(u32, u32)> {
        let clock = &self.daytimes.clock;
        if clock.length.is_none() && !clock.times.is_empty() {
            return None;
        }
        let end = clock.length.unwrap_or(24 * 60) - 1;
        let Some(at) = clock.times.iter().position(|t| t.name == name) else {
            return Some((0, end));
        };
        let start = |i: usize| clock.times.get(i).and_then(|t| t.start);
        let after = at.checked_sub(1).and_then(start).map_or(0, |m| m + 1);
        Some((after, start(at + 1).map_or(end, |m| m - 1)))
    }

    /// Lets a time of day start at a minute of the day, in the script. A
    /// time without hours becomes one of the clock's.
    pub fn start_daytime(&mut self, ctx: &egui::Context, name: &str, minute: u32) {
        let Some((from, to)) = self.daytime_span(name) else {
            return;
        };
        let known = self.daytimes.clock.times.iter().any(|t| t.name == name);
        let mut others = self.daytimes.clock.times.iter().filter(|t| t.name != name);
        if minute < from || minute > to || !known && others.any(|t| t.start == Some(minute)) {
            let hour = crate::day_bar::clock_text;
            return self.say_wrong(match known {
                true => format!("{name} can start from {} to {}", hour(from), hour(to)),
                false => format!("Another time starts at {}", hour(minute)),
            });
        }
        let wrote = std::cell::Cell::new(false);
        let written = self.story.rewrite(ctx, &self.project, &|texts| {
            let edit = script(texts).time_starts(name, minute);
            wrote.set(edit.is_some());
            edit.map(|e| (e.file.to_string(), e.apply(&texts[&*e.file])))
                .into_iter()
                .collect()
        });
        match written {
            Ok(()) if wrote.get() => {}
            Ok(()) => self.say_wrong("The project has no script to keep the hour in"),
            Err(e) => {
                self.log.error(format!("The hour could not be written: {e:#}"));
                self.say_wrong("The hour could not be written");
            }
        }
        self.read_daytimes();
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::daytimes::find;
    use crate::project::Project;
    use crate::scene::{Document, Scene};

    const STORY: &str = "clock slots \"Dawn\" from 5:00 \"Dusk\" from 18:00\nlabel start:\n    clock set \"Dusk\"\n";
    const SCRIPT: &str = "Story/script.rks";

    /// A project with a clock, whose open scene and one more have changes
    /// of their own for Dusk, and a file for it.
    fn state(name: &str) -> State {
        let root = std::env::temp_dir().join(format!("rk-daytime-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&root);
        let mut project = Project::create(&root, name).unwrap();
        std::fs::write(root.join(SCRIPT), STORY.replace('\n', "\r\n")).unwrap();
        let own: Changes = toml::from_str("[map]\nlight_intensity = 0.5").unwrap();
        let mut scene = Scene::new();
        scene.daytimes.insert("Dusk".to_owned(), own.clone());
        project.save_scene(&scene).unwrap();
        let first = root.join(&project.file.scene);
        std::fs::copy(&first, first.with_file_name("Other.rkscene")).unwrap();
        daytimes::write_all(&root, &[("Times of Day/Evenings/Dusk.rkdaytime".to_owned(), Some(own))]);
        let mut st = State::new(project, scene);
        st.scripted = true;
        st
    }

    fn read(st: &State, rel: &str) -> String {
        std::fs::read_to_string(st.project.root.join(rel)).unwrap()
    }

    fn done(st: State) {
        std::fs::remove_dir_all(&st.project.root).unwrap();
    }

    #[test]
    fn undo_leaves_files_that_changed_outside() {
        let mut st = state("undo-files");
        let file = |st: &State, name: &str| st.project.root.join(format!("Times of Day/{name}.rkdaytime"));
        let bright: Changes = toml::from_str("[map]\nlight_intensity = 0.9").unwrap();
        daytimes::write(&file(&st, "Evenings/Noon"), &bright).unwrap();
        st.read_daytimes();

        st.doc.add("Box", crate::scene::Content::Item);
        daytimes::write(&file(&st, "Night"), &bright).unwrap();
        daytimes::write(&file(&st, "Evenings/Dusk"), &bright).unwrap();
        std::fs::remove_file(file(&st, "Evenings/Noon")).unwrap();
        st.read_daytimes();
        let now = st.doc.times.project.clone();
        assert_eq!(now.keys().collect::<Vec<_>>(), ["Dusk", "Night"]);
        for step in [Document::undo, Document::redo] {
            assert!(step(&mut st.doc));
            assert_eq!(st.doc.times.project, now);
            assert_eq!(st.doc.times.unsaved(), []);
        }

        // What was edited here is still undone, saved or not.
        let red = Some("#ff0000".to_owned());
        st.doc.edit_daytime("Dusk", false, |c| c.color = red.clone());
        st.doc.delete_daytime("Night");
        assert!(st.save());
        assert!(!file(&st, "Night").exists());
        assert!(st.doc.undo());
        assert_eq!(st.doc.times.project["Night"], bright);
        assert_eq!(st.doc.times.project["Dusk"].color, red);
        assert!(st.doc.undo());
        assert_eq!(st.doc.times.project, now);
        done(st);
    }

    #[test]
    fn a_file_of_a_newer_renkatsu_stays_and_the_scene_is_saved() {
        let mut st = state("newer");
        let file = |st: &State, name: &str| st.project.root.join(format!("Times of Day/{name}.rkdaytime"));
        for name in ["Dusk", "Night"] {
            st.doc
                .edit_daytime(name, false, |c| c.color = Some("#ff0000".to_owned()));
        }
        std::fs::write(file(&st, "Evenings/Dusk"), "format = 99\n").unwrap();
        st.doc.add("Box", crate::scene::Content::Item);
        assert!(!st.save());
        assert!(st.log.lines.iter().any(|l| l.2.contains("Evenings/Dusk.rkdaytime")));
        assert!(read(&st, &st.project.file.scene).contains("\"Box\""));
        assert_eq!(read(&st, "Times of Day/Evenings/Dusk.rkdaytime"), "format = 99\n");
        assert!(file(&st, "Night").is_file());
        assert!(st.dirty(), "what was edited is still there");
        done(st);
    }

    #[test]
    fn a_new_weather_that_is_undone_does_not_show() {
        let mut st = state("undone");
        st.doc.times.pick(Category::Time, Some("Dusk".to_owned()));
        st.new_daytime(Category::Weather, "Drizzle");
        assert_eq!(st.doc.times.picked(Category::Weather), Some("Drizzle"));
        st.doc.undo();
        assert_eq!(st.doc.times.picked(Category::Weather), None);
        assert_eq!(st.doc.times.picked(Category::Time), Some("Dusk"));
        done(st);
    }

    #[test]
    fn a_rename_reaches_what_a_game_put_aside() {
        let mut st = state("rename-play");
        st.doc
            .edit_daytime("Dusk", false, |c| c.color = Some("#ff0000".to_owned()));
        crate::game::tests::game(&mut st);
        st.rename_daytime(&egui::Context::default(), "Dusk", "Sunset");
        crate::game::stop(&mut st, true);
        for _ in 0..2 {
            assert_eq!(st.doc.times.project.keys().collect::<Vec<_>>(), ["Sunset"]);
            assert_eq!(st.doc.scene().daytimes.keys().collect::<Vec<_>>(), ["Sunset"]);
            assert_eq!(st.saved.daytimes.keys().collect::<Vec<_>>(), ["Sunset"]);
            st.doc.undo();
        }
        done(st);
    }

    #[test]
    fn a_time_without_hours_is_renamed_in_scripts() {
        let ctx = egui::Context::default();
        let mut st = state("rename-over");
        let root = st.project.root.clone();
        let story = |name: &str| format!("label start:\n    daytime \"{name}\" over 2.0\n    \"Storm\"\n");
        std::fs::write(root.join("Story/b.rks"), story("Storm")).unwrap();
        daytimes::write_all(
            &root,
            &[("Times of Day/Storm.rkdaytime".to_owned(), Some(Changes::default()))],
        );
        st.read_daytimes();
        st.rename_daytime(&ctx, "Storm", "Thunder");
        assert_eq!(read(&st, "Story/b.rks"), story("Thunder"));
        assert!(root.join("Times of Day/Thunder.rkdaytime").is_file());
        done(st);
    }

    #[test]
    fn a_file_with_a_near_miss_of_a_name_is_told() {
        let mut st = state("near");
        let root = st.project.root.clone();
        let files =
            ["Dwan", "Storm", "Duks"].map(|n| (format!("Times of Day/{n}.rkdaytime"), Some(Changes::default())));
        daytimes::write_all(&root, &files);
        // Dusk has its own file already.
        assert_eq!(
            st.daytimes.refresh(&st.project, &mut st.doc),
            ["Times of Day/Dwan.rkdaytime is for a time the clock does not have. Did you mean 'Dawn'?"]
        );
        done(st);
    }

    #[test]
    fn a_time_is_renamed_in_scripts_scenes_and_its_file() {
        let ctx = egui::Context::default();
        let mut st = state("rename");
        st.doc.times.chosen = Some("Dusk".to_owned());
        st.doc.times.here = false;
        // Something that is not saved in the script, and in the scene.
        st.story.open(&st.project, SCRIPT).unwrap();
        st.story.type_at_end(SCRIPT, "    clock set \"Dusk\"\n");
        st.doc
            .edit_daytime("Dusk", false, |c| c.color = Some("#102030".to_owned()));

        st.rename_daytime(&ctx, "Dusk", " Sunset ");
        assert_eq!(st.said.as_ref().unwrap().text, "Renamed in 1 script and 2 scenes");
        let script = STORY.replace("Dusk", "Sunset");
        assert_eq!(read(&st, SCRIPT), script.replace('\n', "\r\n"), "saved");
        let edits = st.story.edits();
        assert_eq!(
            edits[0].1,
            format!("{script}    clock set \"Sunset\"\n"),
            "still not saved"
        );
        assert!(st.project.root.join("Times of Day/Evenings/Sunset.rkdaytime").is_file());
        assert!(!st.project.root.join("Times of Day/Evenings/Dusk.rkdaytime").exists());
        let other = st.project.scenes().into_iter().find(|s| s.contains("Other")).unwrap();
        assert!(read(&st, &other).contains("[daytimes.Sunset.map]"));
        assert_eq!(st.doc.times.chosen.as_deref(), Some("Sunset"));
        assert!(st.doc.scene().daytimes.contains_key("Sunset"));
        let listed: Vec<_> = st.daytimes.times(&st.doc).into_iter().map(|t| t.name).collect();
        assert_eq!(listed, ["Dawn", "Sunset"]);

        // The colour is still to be saved, and undoing it brings no old name.
        assert_eq!(st.doc.times.unsaved().len(), 1);
        st.doc.undo();
        assert!(st.doc.times.unsaved().is_empty());
        assert_eq!(st.doc.scene().daytimes.keys().collect::<Vec<_>>(), ["Sunset"]);

        st.rename_daytime(&ctx, "Sunset", "dawn");
        assert_eq!(st.said.as_ref().unwrap().text, "There is already a time 'dawn'");
        assert_eq!(read(&st, SCRIPT), script.replace('\n', "\r\n"));
        done(st);
    }

    #[test]
    fn a_weather_follows_a_rename_in_files_and_scripts() {
        let ctx = egui::Context::default();
        let mut st = state("weather");
        let rel = "Times of Day/Rain.rkdaytime";
        let rain = "format = 1\ncategory = \"weather\"\n[at.Dusk.map]\nlight_intensity = 0.2\n";
        std::fs::create_dir_all(st.project.root.join("Times of Day")).unwrap();
        std::fs::write(st.project.root.join(rel), rain).unwrap();
        let script = read(&st, SCRIPT) + "    weather \"Rain\" over 2.0\r\n    $ renkatsu.weather(\"Rain\")\r\n";
        std::fs::write(st.project.root.join(SCRIPT), script).unwrap();
        st.read_daytimes();

        st.rename_daytime(&ctx, "Dusk", "Sunset");
        assert!(read(&st, rel).contains("[at.Sunset.map]"));
        assert!(st.doc.times.project["Rain"].at.contains_key("Sunset"));
        assert!(st.doc.times.unsaved().is_empty());

        st.rename_daytime(&ctx, "Rain", "Shower");
        assert!(read(&st, "Times of Day/Shower.rkdaytime").contains("[at.Sunset.map]"));
        let script = read(&st, SCRIPT);
        assert!(script.contains("weather \"Shower\" over 2.0") && script.contains("renkatsu.weather(\"Shower\")"));
        done(st);
    }

    #[test]
    fn a_new_time_is_saved_and_deleted_again() {
        let mut st = state("new");
        let name = st.free_daytime_name(Category::Time);
        assert_eq!(name, "New time");
        st.new_daytime(Category::Time, &name);
        assert_eq!(st.free_daytime_name(Category::Time), "New time 2");
        st.new_daytime(Category::Weather, "Storm");
        let colour = |st: &State, name: &str| st.doc.times.colour(name).unwrap();
        assert_ne!(colour(&st, "New time"), colour(&st, "Storm"));
        assert!(st.dirty());
        assert!(st.save());
        let file = st.project.root.join("Times of Day/Storm.rkdaytime");
        assert!(file.is_file());

        st.doc.delete_daytime("Storm");
        assert_eq!(st.doc.times.weather, None);
        // Reading the folder again does not bring it back.
        st.read_daytimes();
        assert!(find(&st.doc.times.project, "Storm").is_none());
        st.doc.undo();
        assert!(find(&st.doc.times.project, "Storm").is_some() && !st.dirty());
        st.doc.redo();
        assert!(st.save());
        assert!(!file.exists());
        assert!(!st.dirty());
        done(st);
    }

    #[test]
    fn a_storm_moves_from_the_weathers_to_the_events() {
        let mut st = state("move");
        st.read_daytimes();
        assert_eq!(st.free_daytime_name(Category::Weather), "New weather");
        st.new_daytime(Category::Weather, "Storm");
        assert_eq!(st.doc.edited(), Some("Storm"));
        st.move_daytime("Storm", Category::Event);
        let picked = |st: &State| Category::ALL.map(|c| st.doc.times.picked(c).map(str::to_owned));
        assert_eq!(picked(&st), [None, None, Some("Storm".to_owned())]);
        assert_eq!(st.doc.edited_category(), Some(Category::Event));
        st.new_daytime(Category::Weather, "storm");
        assert_eq!(st.said.as_ref().unwrap().text, "There is already an event 'storm'");

        // Taken back, it is a weather again and shows as one.
        st.doc.undo();
        let times = st.daytimes.times(&st.doc);
        st.doc.times.settle(&times);
        assert_eq!(picked(&st), [None, Some("Storm".to_owned()), None]);
        done(st);
    }

    #[test]
    fn a_category_has_room_for_so_many() {
        let mut st = state("full");
        st.read_daytimes();
        for i in 0..MOST {
            assert_eq!(st.daytimes_full(Category::Event), None);
            st.new_daytime(Category::Event, &format!("Event {i}"));
        }
        let why = "A project has at most 24 events";
        assert_eq!(st.daytimes_full(Category::Event).as_deref(), Some(why));
        st.new_daytime(Category::Weather, "Rain");
        st.move_daytime("Rain", Category::Event);
        assert_eq!(st.said.as_ref().unwrap().text, why);
        assert_eq!(st.doc.times.weather.as_deref(), Some("Rain"));
        done(st);
    }

    #[test]
    fn each_button_opens_its_own_menu() {
        fn show(ctx: &egui::Context, k: &crate::state::Look, st: &mut State) {
            let area = egui::Area::new(egui::Id::new("bar")).fixed_pos(egui::Pos2::ZERO);
            area.show(ctx, |ui| {
                ui.spacing_mut().item_spacing.x = 0.0;
                ui.horizontal(|ui| crate::daytime_menu::buttons(ui, k, st, false));
            });
        }
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let mut st = state("buttons");
        st.read_daytimes();
        for (category, name) in [(Category::Weather, "Rain"), (Category::Event, "Blackout")] {
            st.new_daytime(category, name);
            st.doc.times.pick(category, None);
        }
        let click = |st: &mut State, x, y| {
            let at = egui::pos2(x, y);
            let button = |pressed| egui::Event::PointerButton {
                pos: at,
                button: egui::PointerButton::Primary,
                pressed,
                modifiers: egui::Modifiers::NONE,
            };
            for event in [egui::Event::PointerMoved(at), button(true), button(false)] {
                frame(&ctx, st, vec![event], show);
            }
        };
        frame(&ctx, &mut st, vec![], show);
        frame(&ctx, &mut st, vec![], show);
        // The signs of the weather and the event end the row.
        let right = ctx.memory(|m| m.area_rect(egui::Id::new("bar"))).unwrap().right();
        let row = |i: f32| 24.0 + 5.0 + crate::daytime_menu::ROW * (i + 0.5);
        click(&mut st, right - 36.0, 12.0);
        click(&mut st, right - 36.0 + 60.0, row(1.0));
        // The wait for a second click ends when another menu is opened.
        click(&mut st, right - 12.0, 12.0);
        frame(&ctx, &mut st, vec![], show);
        assert_eq!(
            (st.doc.times.weather.as_deref(), &st.doc.times.event),
            (Some("Rain"), &None)
        );
        done(st);
    }

    #[test]
    fn a_time_gets_an_hour_between_its_neighbours() {
        let ctx = egui::Context::default();
        let mut st = state("hours");
        let starts = |st: &State| -> Vec<_> { st.daytimes.clock.times.iter().filter_map(|t| t.start).collect() };
        st.start_daytime(&ctx, "Dusk", 19 * 60);
        assert_eq!(starts(&st), [300, 1140]);
        st.start_daytime(&ctx, "Dusk", 60);
        assert_eq!(st.said.as_ref().unwrap().text, "Dusk can start from 5:01 to 23:59");
        st.new_daytime(Category::Time, "Noon");
        st.start_daytime(&ctx, "Noon", 300);
        assert_eq!(st.said.as_ref().unwrap().text, "Another time starts at 5:00");
        st.start_daytime(&ctx, "Noon", 720);
        assert_eq!(starts(&st), [300, 720, 1140]);
        let line = "clock slots \"Dawn\" from 5:00 \"Noon\" from 12:00 \"Dusk\" from 19:00\r\n";
        assert!(read(&st, SCRIPT).starts_with(line));
        done(st);
    }

    /// Clicks into a field of the settings page of times and types there.
    fn typed_on_the_page(ctx: &egui::Context, st: &mut State, at: egui::Pos2, text: &str) {
        let button = |pressed| egui::Event::PointerButton {
            pos: at,
            button: egui::PointerButton::Primary,
            pressed,
            modifiers: egui::Modifiers::NONE,
        };
        let key = |key, modifiers| egui::Event::Key {
            key,
            physical_key: None,
            pressed: true,
            repeat: false,
            modifiers,
        };
        let frames = [
            vec![],
            vec![],
            vec![egui::Event::PointerMoved(at)],
            vec![button(true)],
            vec![button(false)],
            vec![],
            vec![
                key(egui::Key::A, egui::Modifiers::COMMAND),
                egui::Event::Text(text.to_owned()),
            ],
            vec![],
            vec![key(egui::Key::Enter, egui::Modifiers::NONE)],
            vec![],
        ];
        for events in frames {
            frame(ctx, st, events, crate::project_settings::show);
        }
    }

    type Window = fn(&egui::Context, &crate::state::Look, &mut State);

    fn frame(ctx: &egui::Context, st: &mut State, events: Vec<egui::Event>, show: Window) {
        let k = crate::state::Look {
            t: crate::theme::THEME,
            d: crate::design::Design::D.spec(),
        };
        let held = events.iter().find_map(|event| match event {
            egui::Event::PointerButton { modifiers, .. } => Some(egui::Event::ModifiersChanged(*modifiers)),
            _ => None,
        });
        let input = egui::RawInput {
            screen_rect: Some(egui::Rect::from_min_size(egui::Pos2::ZERO, egui::vec2(1920.0, 1080.0))),
            events: held.into_iter().chain(events).collect(),
            ..Default::default()
        };
        let mut out = ctx.run_ui(input, |ui| show(ui.ctx(), &k, st));
        out.textures_delta.clear();
    }

    #[test]
    fn a_value_is_taken_out_in_the_window_of_a_mark() {
        use crate::daytime_list::{show, toggle};
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let mut st = state("graph");
        let map = st.doc.add(
            "Map",
            crate::scene::Content::map(Default::default(), Default::default()),
        );
        st.doc.selected = Some(map);
        st.doc.times.chosen = Some("Dusk".to_owned());
        st.read_daytimes();
        let panel = egui::Rect::from_min_size(egui::pos2(458.0, 0.0), egui::vec2(400.0, 900.0));
        let row = "Light intensity";
        toggle(&mut st, map, Category::Time, row, panel, 114.0);
        for _ in 0..3 {
            frame(&ctx, &mut st, vec![], show);
        }
        let set = |st: &State| st.doc.value_at("Dusk", map, row).unwrap().set;
        assert_eq!(set(&st), [true, true]);
        // In the second of its rows, at the right.
        let at = egui::pos2(100.0 + 350.0 - 16.0, 100.0 + 28.0 + 36.0 + 28.0 + 14.0);
        let button = |pressed| egui::Event::PointerButton {
            pos: at,
            button: egui::PointerButton::Primary,
            pressed,
            modifiers: egui::Modifiers::NONE,
        };
        for events in [
            vec![egui::Event::PointerMoved(at)],
            vec![button(true)],
            vec![button(false)],
        ] {
            frame(&ctx, &mut st, events, show);
        }
        assert_eq!(set(&st), [true, false]);
        assert!(st.daytime_list.is_some());
        toggle(&mut st, map, Category::Time, row, panel, 114.0);
        assert!(st.daytime_list.is_none(), "the mark shuts it again");
        toggle(&mut st, map, Category::Time, row, panel, 114.0);
        let left = egui::Event::Key {
            key: egui::Key::Escape,
            physical_key: None,
            pressed: true,
            repeat: false,
            modifiers: egui::Modifiers::NONE,
        };
        frame(&ctx, &mut st, vec![left], show);
        assert!(st.daytime_list.is_none());
        done(st);
    }

    #[test]
    fn the_panel_shows_what_is_chosen_and_changes_it() {
        fn show(ctx: &egui::Context, k: &crate::state::Look, st: &mut State) {
            let area = egui::Area::new(egui::Id::new("panel")).fixed_pos(egui::Pos2::ZERO);
            area.show(ctx, |ui| {
                let rect = egui::Rect::from_min_size(egui::Pos2::ZERO, egui::vec2(1400.0, 400.0));
                let mut ui = ui.new_child(egui::UiBuilder::new().max_rect(rect));
                crate::daytime_tab::show(&mut ui, k, st);
            });
        }
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let mut st = state("panel");
        let map = crate::scene::Content::map(Default::default(), Default::default());
        let map = st.doc.add("Map", map);
        let rain = "category = \"weather\"\n[map]\nlight_intensity = 0.5\n[at.Dawn.map]\nlight_intensity = 0.2";
        st.doc
            .edit_daytime("Rain", false, |c| *c = toml::from_str(rain).unwrap());
        st.read_daytimes();
        let click = |st: &mut State, x, y, modifiers| {
            let pos = egui::pos2(x, y);
            let button = |pressed| egui::Event::PointerButton {
                pos,
                button: egui::PointerButton::Primary,
                pressed,
                modifiers,
            };
            for event in [egui::Event::PointerMoved(pos), button(true), button(false)] {
                frame(&ctx, st, vec![event], show);
            }
        };
        let none = egui::Modifiers::NONE;
        // The middle of a line of the tree.
        let line = |i: usize| 3.0 + 24.0 * i as f32 + 12.0;
        let bar = 24.0 + 14.0;
        frame(&ctx, &mut st, vec![], show);
        let times: Vec<String> = st.daytimes.times(&st.doc).into_iter().map(|t| t.name).collect();
        assert_eq!(times, ["Dawn", "Dusk", "Rain"]);
        let picked = |st: &State| {
            (
                st.doc.edited().map(str::to_owned),
                st.doc.edited_slot().unwrap().at.map(str::to_owned),
            )
        };

        // A time from the tree, and the next one with the arrow at its side.
        click(&mut st, 100.0, line(1), none);
        assert_eq!(picked(&st), (Some("Dawn".into()), None));
        let end = {
            let known = st.daytimes.times(&st.doc);
            let known = crate::daytime_menu::of(&known, Category::Time);
            let bar = crate::day_bar::DayBar::new(&st, &known, 1.0);
            let area = egui::Rect::from_x_y_ranges(237.0..=1400.0, 0.0..=10.0);
            bar.place(area, &bar.spans[0]).right()
        };
        click(&mut st, end + 10.0, bar, none);
        assert_eq!(picked(&st), (Some("Dusk".into()), None));

        // With Ctrl the other one is edited together with it, as one step.
        click(&mut st, 260.0, bar, egui::Modifiers::COMMAND);
        assert_eq!(st.doc.daytime(), Some("Dusk"));
        crate::daytime_tab::open(&mut st, Category::Time, Some((map, "Light intensity")));
        assert!(std::mem::take(&mut st.daytime_tab.asked));
        frame(&ctx, &mut st, vec![], show);
        let value = |st: &State, time: &str| st.doc.value_at(time, map, "Light intensity").unwrap();
        let before = ["Dawn", "Dusk"].map(|t| value(&st, t));
        // The first box: under its title Map light, Light intensity.
        let row = 24.0 + 28.0 + 1.0 + 32.0 + 28.0 + 1.5 * 25.0;
        click(&mut st, 247.0 + 11.0 + 106.0 + 40.0, row, none);
        let after = ["Dawn", "Dusk"].map(|t| value(&st, t));
        assert_eq!(after[0].here, after[1].here);
        assert!(after.iter().all(|at| at.set[1]) && after != before);
        st.doc.undo();
        assert_eq!(["Dawn", "Dusk"].map(|t| value(&st, t)), before);

        // A weather is for all day, and by a click on an hour for that time.
        frame(&ctx, &mut st, vec![], show);
        st.doc.times.pick(Category::Weather, Some("Rain".to_owned()));
        frame(&ctx, &mut st, vec![], show);
        assert_eq!(picked(&st), (Some("Rain".into()), None));
        click(&mut st, 260.0, bar, none);
        assert_eq!(picked(&st), (Some("Rain".into()), Some("Dawn".into())));
        click(&mut st, 260.0, bar, none);
        assert_eq!(picked(&st), (Some("Rain".into()), None));
        done(st);
    }

    #[test]
    fn many_times_stay_on_the_screen() {
        use crate::daytime_list::{show, toggle};
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let mut st = state("many");
        let files: Vec<_> = (0..60)
            .map(|i| (format!("Times of Day/Time {i}.rkdaytime"), Some(Changes::default())))
            .collect();
        daytimes::write_all(&st.project.root, &files);
        let map = st.doc.add(
            "Map",
            crate::scene::Content::map(Default::default(), Default::default()),
        );
        st.doc.selected = Some(map);
        st.doc.times.chosen = Some("Time 40".to_owned());
        st.read_daytimes();
        let panel = egui::Rect::from_min_size(egui::pos2(800.0, 0.0), egui::vec2(400.0, 700.0));
        for row in ["Map light", "Light intensity"] {
            toggle(&mut st, map, Category::Time, row, panel, 114.0);
            for _ in 0..4 {
                frame(&ctx, &mut st, vec![], show);
            }
            let window = ctx.memory(|m| m.area_rect(egui::Id::new("daytime list"))).unwrap();
            assert!(window.height() < 460.0, "{row}: {window}");
        }
        done(st);
    }

    #[test]
    fn the_page_goes_with_what_is_moved_and_renamed() {
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let mut st = state("page-groups");
        st.project_settings_open = true;
        st.project_settings_page = crate::project_settings::TIMES_OF_DAY;
        st.read_daytimes();
        let show = |st: &mut State| {
            frame(&ctx, st, vec![], crate::project_settings::show);
            (st.daytime_page.category, st.daytime_page.name.clone())
        };
        assert_eq!(show(&mut st), (Category::Time, Some("Dawn".to_owned())));
        st.daytime_page = Page {
            category: Category::Event,
            ..Page::default()
        };
        assert_eq!(show(&mut st), (Category::Event, None));
        st.new_daytime(Category::Weather, "Rain");
        assert_eq!(show(&mut st), (Category::Weather, Some("Rain".to_owned())));
        st.daytime_page.at = Some("Dusk".to_owned());
        st.rename_daytime(&ctx, "Dusk", "Sunset");
        assert_eq!(st.daytime_page.at.as_deref(), Some("Sunset"));
        st.move_daytime("Rain", Category::Event);
        assert_eq!(show(&mut st), (Category::Event, Some("Rain".to_owned())));
        done(st);
    }

    #[test]
    fn the_page_shows_and_finds_what_the_chosen_one_has() {
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let mut st = state("page-values");
        st.read_daytimes();
        st.new_daytime(Category::Weather, "Rain");
        let show = |st: &mut State, name: &str, query: &str| -> Vec<String> {
            st.daytime_page.name = Some(name.to_owned());
            let mut texts = Vec::new();
            for _ in 0..2 {
                texts = crate::hint::tests::frame(&ctx, vec![], 0.0, |ui, k| {
                    crate::properties::searching(ui, query, "Times of Day", |ui| crate::daytime_page::show(ui, k, st));
                });
            }
            texts.into_iter().map(|t| t.0).collect()
        };
        let has = |texts: &[String], words: &str| texts.iter().any(|t| t == words);
        let dusk = show(&mut st, "Dusk", "");
        assert!(
            ["Light intensity", "18:00", "Fade"].iter().all(|w| has(&dusk, w)),
            "{dusk:?}"
        );
        assert!(!has(&dusk, "Sun heading"));
        let rain = show(&mut st, "Rain", "");
        assert!(
            !has(&rain, "Light intensity") && !has(&rain, "Set by the story"),
            "{rain:?}"
        );
        let found = show(&mut st, "Dusk", "intensity");
        assert!(has(&found, "Light intensity") && !has(&found, "Fade"), "{found:?}");
        assert!(has(&show(&mut st, "Dusk", "starts"), "Starts at"));
        assert!(!has(&show(&mut st, "Rain", "starts"), "Starts at"));
        done(st);
    }

    #[test]
    fn an_hour_and_a_name_are_typed_on_the_page() {
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let mut st = state("page");
        st.project_settings_open = true;
        st.project_settings_page = crate::project_settings::TIMES_OF_DAY;
        st.daytime_page.name = Some("Dusk".to_owned());
        st.read_daytimes();
        typed_on_the_page(&ctx, &mut st, egui::pos2(1220.0, 376.0), "19:15");
        assert!(read(&st, SCRIPT).contains("\"Dusk\" from 19:15"));
        typed_on_the_page(&ctx, &mut st, egui::pos2(1080.0, 376.0), "Sunset");
        assert!(read(&st, SCRIPT).contains("\"Sunset\" from 19:15"));
        assert_eq!(st.daytime_page.name.as_deref(), Some("Sunset"));
        done(st);
    }
}
