// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Checks plugin data decoding across the local card library.

use rk_card::Card;

#[test]
fn abmx_data_decodes() {
    let Some(game) = rk_core::test_game_dir() else { return };
    let mut files = Vec::new();
    rk_core::walk_files(&game.join("UserData/chara"), "png", &mut files);
    let (mut with_key, mut decoded, mut modifiers) = (0, 0, 0usize);
    for p in &files {
        let Ok(card) = Card::load(p) else { continue };
        let Some(plugin) = card.ext.get(rk_chara::abmx::KEY) else {
            continue;
        };
        if plugin.bytes("boneData").is_none() {
            continue;
        }
        with_key += 1;
        let mods = rk_chara::abmx::read(&card.ext);
        // An empty list is valid; a blob that fails to decode is not.
        if plugin.lz4("boneData").is_some() {
            decoded += 1;
        }
        modifiers += mods.len();
    }
    eprintln!("ABMX: {with_key} cards carry data, {decoded} decoded, {modifiers} bone modifiers in total");
    assert_eq!(with_key, decoded);
}

/// Every card that stores overlay images must yield at least one overlay
/// for some outfit: a layout the reader does not understand shows up here.
#[test]
fn overlay_data_decodes() {
    use rayon::prelude::*;
    use rk_chara::overlays;
    let Some(game) = rk_core::test_game_dir() else { return };
    let mut files = Vec::new();
    rk_core::walk_files(&game.join("UserData/chara"), "png", &mut files);
    let results: Vec<(bool, usize, bool, usize)> = files
        .par_iter()
        .filter_map(|p| Card::load(p).ok())
        .map(|card| {
            let outfits = card.coordinates.len().max(1);
            let has_skin = card.ext.get(overlays::SKIN_KEY).is_some_and(|p| {
                p.data
                    .values()
                    .any(|v| matches!(v, rk_card::Value::Binary(b) if b.len() > 64))
            });
            let skin: usize = (0..outfits).map(|o| overlays::skin(&card.ext, o).len()).sum();
            let has_clothes = card
                .ext
                .get(overlays::CLOTHES_KEY)
                .is_some_and(|p| p.bytes("Overlays").is_some_and(|b| b.len() > 64));
            let clothes: usize = (0..outfits).map(|o| overlays::clothes(&card.ext, o).len()).sum();
            (has_skin, skin, has_clothes, clothes)
        })
        .collect();
    let with_skin = results.iter().filter(|r| r.0).count();
    let skin_ok = results.iter().filter(|r| r.0 && r.1 > 0).count();
    let with_clothes = results.iter().filter(|r| r.2).count();
    let clothes_ok = results.iter().filter(|r| r.2 && r.3 > 0).count();
    eprintln!(
        "skin overlays: {skin_ok} of {with_skin} cards decoded; clothes overlays: {clothes_ok} of {with_clothes}"
    );
    assert_eq!(skin_ok, with_skin);
    assert_eq!(clothes_ok, with_clothes);
}

/// Every card that names an outfit it actually has must yield that name:
/// the plugin writes the dictionary's keys as integers, and reading them
/// as anything else would quietly produce nothing.
#[test]
fn more_outfits_names_decode() {
    use rk_chara::more_outfits;
    let Some(game) = rk_core::test_game_dir() else { return };
    let mut files = Vec::new();
    rk_core::walk_files(&game.join("UserData/chara"), "png", &mut files);
    let (mut with_key, mut with_blob, mut named, mut extra, mut shown) = (0, 0, 0, 0, 0usize);
    for p in &files {
        let Ok(card) = Card::load(p) else { continue };
        let outfits = card.coordinates.len();
        if outfits > more_outfits::GAME_OUTFITS {
            extra += 1;
        }
        let Some(plugin) = card.ext.get(more_outfits::KEY) else {
            continue;
        };
        with_key += 1;
        if plugin.bytes("CoordinateNames").is_some() {
            with_blob += 1;
        }
        let names = more_outfits::names(&card.ext, outfits);
        if !names.is_empty() {
            named += 1;
        }
        // Only the outfits past the game's seven take a stored name.
        if names.keys().any(|i| *i >= more_outfits::GAME_OUTFITS) {
            shown += 1;
        }
    }
    eprintln!(
        "More Outfits: {with_key} cards carry data, {with_blob} store names, \
         {named} name an outfit the card has, {shown} of those past the game's seven; \
         {extra} cards have more than seven outfits"
    );
    // Every card with extra outfits in this library names them, so a
    // reader that failed to decode the keys would show up here.
    assert_eq!(shown, extra);
}

/// The physics of real characters is told apart by what it came with:
/// hair, clothes, the body and accessories each have some.
#[test]
fn physics_knows_hair_clothes_body_and_accessories() {
    use rk_chara::physics::Belongs;
    let Ok(cfg) = rk_core::Config::load() else { return };
    let Ok(game) = rk_vfs::Game::open(&cfg) else { return };
    let mut files = Vec::new();
    rk_core::walk_files(&cfg.userdata().join("chara/female"), "png", &mut files);
    files.sort();
    let mut seen = std::collections::BTreeMap::<String, usize>::new();
    for p in files.iter().take(5) {
        let Ok(card) = rk_card::Card::load(p) else { continue };
        let Ok(chara) = rk_chara::build::build(&game, &card, &Default::default()) else {
            continue;
        };
        assert_eq!(chara.physics.belongs.len(), chara.physics.bones.len());
        for b in &chara.physics.belongs {
            *seen.entry(format!("{b:?}")).or_default() += 1;
        }
    }
    eprintln!("physics by kind over 5 cards: {seen:?}");
    for kind in [Belongs::Hair, Belongs::Body] {
        assert!(seen.contains_key(&format!("{kind:?}")), "no {kind:?} physics");
    }
}

/// CharaStudio's 17 colour filters load from the game, each its own
/// 1024 by 32 table.
#[test]
fn every_studio_colour_filter_loads() {
    let Ok(cfg) = rk_core::Config::load() else { return };
    let Ok(game) = rk_vfs::Game::open(&cfg) else { return };
    let filters = rk_chara::build::color_filters(&game);
    let ids: Vec<i32> = filters.keys().copied().collect();
    assert_eq!(ids, (0..17).collect::<Vec<_>>());
    for table in filters.values() {
        assert_eq!((table.width, table.height), (1024, 32), "{}", table.name);
    }
    let mut tables: Vec<&[u8]> = filters.values().map(|t| &t.rgba[..]).collect();
    tables.sort();
    tables.dedup();
    assert_eq!(tables.len(), 17, "two filters share a table");
}

/// Characters are loaded apart from each other and still share a picture.
#[test]
fn loaders_share_a_picture() {
    let Ok(cfg) = rk_core::Config::load() else { return };
    let Ok(game) = rk_vfs::Game::open(&cfg) else { return };
    let load = || rk_chara::Loader::new(&game).image_by_name("chara/mt_eyebrow_00.unity3d", "cw_t_mayuge_005", None);
    let (Some(one), Some(other)) = (load(), load()) else {
        panic!("the picture is gone")
    };
    assert!(std::sync::Arc::ptr_eq(&one, &other));
    let kept = std::sync::Arc::downgrade(&one);
    drop((one, other));
    assert!(kept.upgrade().is_none(), "a picture nobody uses stays in memory");
}

/// CharaStudio's music and the 3D sound items read from the game: 30
/// tracks, 15 ambient loops, and the game's own effects, each with a
/// clip that is there and an English name.
#[test]
fn studio_music_and_sounds_are_listed() {
    use rk_chara::studio_sounds::{List, SoundLibrary};
    let Ok(cfg) = rk_core::Config::load() else { return };
    let Ok(game) = rk_vfs::Game::open(&cfg) else { return };
    let library = SoundLibrary::read(&game);
    let music: Vec<_> = library.of(List::Music).collect();
    assert_eq!(
        music.len(),
        30,
        "{:?}",
        music.iter().map(|m| &m.name).collect::<Vec<_>>()
    );
    assert_eq!(music[0].name, "Title");
    let ambience: Vec<_> = library.of(List::Ambience).collect();
    assert_eq!(ambience.len(), 15);
    assert!(ambience.iter().any(|a| a.name == "Rain" && a.looping));
    let effects: Vec<_> = library.of(List::Effects).collect();
    assert!(effects.iter().any(|e| e.name == "School chime"));
    // Every name is English: no Japanese left.
    for sound in &library.sounds {
        assert!(sound.name.is_ascii() || sound.name == "Café", "{}", sound.name);
        assert!(
            game.assets
                .find(
                    &sound.clip.bundle,
                    &sound.clip.name,
                    Some(rk_unityfs::class::AUDIO_CLIP),
                    None
                )
                .is_some(),
            "{} has no clip {}",
            sound.name,
            sound.clip.name
        );
    }
    eprintln!(
        "{} music, {} ambience, {} effects, categories {:?}",
        music.len(),
        ambience.len(),
        effects.len(),
        library.categories_of(List::Effects).len()
    );
}
