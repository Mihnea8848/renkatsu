// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Clicks through the pages as a user does, without a window.

use crate::choices::{Offered, OFFERED};
use crate::setup::{Page, Setup, Starter, SIZE};
use crate::work::{Carried, Outcome};
use egui_kittest::kittest::Queryable;
use egui_kittest::Harness;

const ALL: Offered = Offered {
    projects: true,
    branding: true,
    logo: true,
    interface: true,
    adult: true,
};

type Window = Harness<'static, Option<Setup>>;

/// The setup as it is on a fresh system.
fn window(offered: Offered) -> Window {
    let folder = std::env::temp_dir().join("renkatsu/app").display().to_string();
    let show = move |ui: &mut egui::Ui, setup: &mut Option<Setup>| match setup {
        Some(setup) => setup.show(ui),
        None => {
            let mut new = Setup::with(ui.ctx(), offered, true);
            new.folder = folder.clone();
            new.starter = rk_packages::index::known()
                .into_iter()
                .map(|known| Starter {
                    wanted: known.id == "starter-characters",
                    have: false,
                    known,
                })
                .collect();
            let content = rk_packages::index::builtin();
            new.carried = Carried {
                programs: 137 << 20,
                packed: content.iter().map(|k| (k.file_name(), k.size())).collect(),
            };
            new.choices.projects = "/home/user/Documents/Renkatsu".into();
            *setup = Some(new);
        }
    };
    let mut window = Harness::builder().with_size(SIZE).build_ui_state(show, None);
    window.run_steps(3);
    window
}

fn setup(window: &mut Window) -> &mut Setup {
    window.state_mut().as_mut().expect("made in the first frame")
}

fn click(window: &mut Window, name: &str) {
    window.get_by_label(name).click();
    window.run_steps(3);
}

fn read_the_license(window: &mut Window) {
    click(window, "Next");
    assert_eq!(setup(window).page, Page::License, "nothing is accepted yet");
    window.hover_at(egui::pos2(400.0, 300.0));
    window.event(egui::Event::MouseWheel {
        unit: egui::MouseWheelUnit::Point,
        delta: egui::vec2(0.0, -100_000.0),
        phase: egui::TouchPhase::Move,
        modifiers: egui::Modifiers::NONE,
    });
    window.run_steps(30);
    click(window, "I have read and accept the License Agreement");
}

#[test]
fn the_express_way_asks_for_the_agreements_only() {
    let mut window = window(ALL);
    click(&mut window, "Express Installation");
    assert_eq!(setup(&mut window).page, Page::Start, "the terms come first");
    click(&mut window, "Terms and Conditions");
    assert!(setup(&mut window).terms);
    click(&mut window, "OK");
    click(&mut window, "I have read and agree to the");
    click(&mut window, "Express Installation");
    assert_eq!(setup(&mut window).page, Page::License);
    read_the_license(&mut window);
    click(&mut window, "Next");
    assert_eq!(setup(&mut window).page, Page::Adult);

    click(&mut window, "Install");
    assert_eq!(setup(&mut window).page, Page::Adult, "nothing is chosen yet");
    click(&mut window, "Enable features for adult-restricted content");
    window.run_steps(5);
    click(&mut window, "I am at least 18 years old and of legal age in my country");
    click(&mut window, "Install");
    assert_eq!(setup(&mut window).page, Page::Adult, "the terms are not agreed to");
    assert!(setup(&mut window).last_before_installing());
}

#[test]
fn the_custom_way_shows_what_the_studio_follows() {
    let mut window = window(OFFERED);
    click(&mut window, "I have read and agree to the");
    click(&mut window, "Custom Installation");
    read_the_license(&mut window);
    click(&mut window, "Next");
    assert_eq!(setup(&mut window).page, Page::Options);
    let small = setup(&mut window).needed();
    click(&mut window, "Animations & Poses");
    assert!(setup(&mut window).needed() > small);
    click(&mut window, "Desktop icon");
    assert!(!setup(&mut window).shortcuts.desktop);
    setup(&mut window).folder = "somewhere".into();
    window.run_steps(2);
    click(&mut window, "Next");
    assert_eq!(setup(&mut window).page, Page::Options, "the folder has no full path");
    setup(&mut window).folder = std::env::temp_dir().display().to_string();
    // A test machine need not have the room.
    setup(&mut window).carried = Carried::default();
    click(&mut window, "Animations & Poses");
    click(&mut window, "Next");
    assert_eq!(setup(&mut window).page, Page::Appearance);
    assert_eq!(window.query_by_label("Katsumi").is_some(), OFFERED.branding);
    if OFFERED.branding {
        click(&mut window, "Katsumi's symbol");
        click(&mut window, "Renka");
        assert_eq!(setup(&mut window).choices.icon, 3, "the icon goes with the mascot");
    }
    click(&mut window, "Back");
    assert_eq!(setup(&mut window).page, Page::Options);
}

/// Writes a picture of every page to the folder `RENKATSU_PICTURES` names.
#[test]
fn pictures_of_the_pages() {
    let Some(dir) = std::env::var_os("RENKATSU_PICTURES").map(std::path::PathBuf::from) else {
        return;
    };
    std::fs::create_dir_all(&dir).unwrap();
    let save = |name: &str, offered: Offered, page: Page, prepare: &dyn Fn(&mut Setup)| {
        let mut window = window(offered);
        prepare(setup(&mut window));
        setup(&mut window).open(page);
        if name.ends_with("-hover") {
            window.hover_at(egui::pos2(150.0, 480.0));
            window.run_steps(20);
        }
        window.run_steps(4);
        window.render().unwrap().save(dir.join(format!("{name}.png"))).unwrap();
    };
    save("1-start", ALL, Page::Start, &|s| s.agreed = true);
    save("1-terms", ALL, Page::Start, &|s| s.terms = true);
    save("2-license", ALL, Page::License, &|_| {});
    save("2-license-read", ALL, Page::License, &|s| {
        (s.read, s.accepted) = (true, true)
    });
    save("3-options", ALL, Page::Options, &|_| {});
    save("3-options-now", OFFERED, Page::Options, &|_| {});
    save("4-appearance", ALL, Page::Appearance, &|_| {});
    save("4-appearance-now", OFFERED, Page::Appearance, &|_| {});
    save("5-adult-content", ALL, Page::Adult, &|s| {
        s.choices.adult = Some(true);
        (s.of_age, s.adult_agreed) = (true, true);
    });
    for name in ["6-installing", "6-installing-hover"] {
        save(name, ALL, Page::Installing, &|s| {
            s.job = Some(crate::work::Job::shown(&s.carried, &s.starter[0].known));
        });
    }
    save("7-finished", ALL, Page::Finished, &|s| {
        s.outcome = Some(Outcome::Done(Vec::new()))
    });
    save("7-canceled", ALL, Page::Finished, &|s| {
        s.outcome = Some(Outcome::Cancelled)
    });
    save("7-failed", ALL, Page::Finished, &|s| {
        let why = "unpacking koikatsu-1.0.0.rkpack: No space left on device (os error 28)";
        s.outcome = Some(Outcome::Failed(why.into()));
    });
}
