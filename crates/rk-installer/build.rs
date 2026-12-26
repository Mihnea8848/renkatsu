// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Cuts the first picture of each news post to the size of its card, so
//! the installer carries the news without the full screenshots.

use std::path::Path;

/// Twice the size a card shows its picture at.
const CARD: (u32, u32) = (580, 268);

fn main() {
    let news = Path::new("../../news");
    println!("cargo:rerun-if-changed=../../news");
    println!("cargo:rerun-if-changed=assets/news");
    let out = std::env::var("OUT_DIR").expect("cargo sets OUT_DIR");
    let out = Path::new(&out);
    let text = std::fs::read_to_string(news.join("news.toml")).expect("news/news.toml");
    let file: toml::Table = text.parse().expect("news/news.toml reads");
    let mut list = String::from("pub const PICTURES: &[(&str, &[u8])] = &[\n");
    for post in file["post"].as_array().into_iter().flatten() {
        let Some(name) = post
            .get("pictures")
            .and_then(|p| p.get(0))
            .and_then(|p| p.get("file"))
            .and_then(toml::Value::as_str)
        else {
            continue;
        };
        let base = name.rsplit('/').next().unwrap_or(name);
        let small = out.join(base).with_extension("jpg");
        // A cut made by hand shows more than the middle of a screenshot.
        let cut = Path::new("assets/news").join(base).with_extension("jpg");
        let picture = if cut.is_file() { cut } else { news.join(name) };
        let picture = image::open(&picture).unwrap_or_else(|e| panic!("{}: {e}", picture.display()));
        cover(&picture).save(&small).expect("writing a news picture");
        list += &format!("    ({base:?}, include_bytes!({:?})),\n", small.display().to_string());
    }
    list += "];\n";
    std::fs::write(out.join("pictures.rs"), list).expect("writing pictures.rs");

    #[cfg(windows)]
    winresource::WindowsResource::new()
        .set_icon("../../packaging/windows/renkatsu.ico")
        .set("ProductName", "Renkatsu Studio")
        .set("FileDescription", "Renkatsu Studio Setup")
        .compile()
        .expect("adding the icon");
}

/// The part of a picture a card shows. A tall picture is cut nearer its
/// top, where the faces are.
fn cover(picture: &image::DynamicImage) -> image::RgbImage {
    let (w, h) = (picture.width(), picture.height());
    let tall = w * CARD.1 / CARD.0;
    let (cw, ch) = if tall <= h { (w, tall) } else { (h * CARD.0 / CARD.1, h) };
    picture
        .crop_imm((w - cw) / 2, (h - ch) / 4, cw, ch)
        .resize_exact(CARD.0, CARD.1, image::imageops::FilterType::Lanczos3)
        .to_rgb8()
}
