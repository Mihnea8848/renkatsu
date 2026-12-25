// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The pictures of the pages. Each is stored at twice the size it is
//! shown at.

use egui::{ColorImage, Context, TextureHandle, TextureOptions, Vec2};

macro_rules! art {
    ($($name:ident: $file:literal,)*) => {
        pub struct Art {
            $(pub $name: TextureHandle,)*
            /// The letters of "story", each with its outline.
            pub story: [[TextureHandle; 2]; 5],
        }

        impl Art {
            pub fn load(ctx: &Context) -> Art {
                Art {
                    $($name: texture(ctx, $file, include_bytes!(concat!("../assets/", $file))),)*
                    story: [
                        letter!(ctx, "1-s"),
                        letter!(ctx, "2-t"),
                        letter!(ctx, "3-o"),
                        letter!(ctx, "4-r"),
                        letter!(ctx, "5-y"),
                    ],
                }
            }
        }
    };
}

macro_rules! letter {
    ($ctx:expr, $name:literal) => {
        [
            texture(
                $ctx,
                $name,
                include_bytes!(concat!("../assets/slogan/story-", $name, "-ink.png")),
            ),
            texture(
                $ctx,
                $name,
                include_bytes!(concat!("../assets/slogan/story-", $name, ".png")),
            ),
        ]
    };
}

art! {
    logo: "logo.png",
    words: "slogan/words.png",
    stop_ink: "slogan/dot-ink.png",
    stop_edge: "slogan/dot-edge.png",
    icon: "icon.png",
    icon_small: "icon-small.png",
    katsumi: "katsumi.png",
    katsumi_backdrop: "katsumi-backdrop.jpg",
    renka: "renka.png",
    renka_notes: "renka-notes.png",
    renka_backdrop: "renka-backdrop.jpg",
    chibi_star: "chibi-star.png",
    chibi_mug: "chibi-mug.png",
    github: "github.png",
    kofi: "kofi.png",
    tile_katsumi: "tile-katsumi.png",
    tile_renka: "tile-renka.png",
    tile_logo_katsumi: "tile-logo-katsumi.png",
    tile_logo_renka: "tile-logo-renka.png",
    tile_icon_katsumi_eye: "tile-icon-katsumi-eye.png",
    tile_icon_katsumi_symbol: "tile-icon-katsumi-symbol.png",
    tile_icon_renka_eye: "tile-icon-renka-eye.png",
    tile_icon_renka_symbol: "tile-icon-renka-symbol.png",
}

/// A picture that ships with the program.
pub fn texture(ctx: &Context, name: &str, bytes: &[u8]) -> TextureHandle {
    let picture = image::load_from_memory(bytes).expect("the pictures read").to_rgba8();
    let size = [picture.width() as usize, picture.height() as usize];
    ctx.load_texture(
        name,
        ColorImage::from_rgba_unmultiplied(size, &picture),
        TextureOptions::LINEAR,
    )
}

/// The size a picture is shown at.
pub fn size(texture: &TextureHandle) -> Vec2 {
    texture.size_vec2() / 2.0
}
