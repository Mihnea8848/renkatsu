// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Puts pictures on the graphics card.

use rayon::prelude::*;
use rk_chara::scene::BlockFormat;
use std::borrow::Cow;
use std::cell::Cell;

/// How many bytes may wait: wgpu keeps a copy of everything written until
/// the next submit is through.
const WAITING: usize = 64 << 20;

pub(crate) struct Uploader {
    device: wgpu::Device,
    queue: wgpu::Queue,
    waiting: Cell<usize>,
}

impl Uploader {
    pub fn new(device: &wgpu::Device, queue: &wgpu::Queue) -> Self {
        Self {
            device: device.clone(),
            queue: queue.clone(),
            waiting: Cell::new(0),
        }
    }

    /// Uploads an image. sRGB images get an sRGB format, so sampling returns
    /// linear values as Unity does in linear colour space.
    pub fn image(&self, [width, height]: [u32; 2], rgba: &[u8], srgb: bool, one_level: bool) -> wgpu::TextureView {
        let format = match srgb {
            true => wgpu::TextureFormat::Rgba8UnormSrgb,
            false => wgpu::TextureFormat::Rgba8Unorm,
        };
        let levels = match one_level {
            true => vec![Cow::Borrowed(rgba)],
            false => mip_chain(width, height, rgba),
        };
        self.levels([width, height], format, &levels)
    }

    /// Uploads a picture as the game stores it, with its own smaller levels.
    pub fn blocks(&self, size: [u32; 2], format: BlockFormat, levels: &[Vec<u8>], srgb: bool) -> wgpu::TextureView {
        let format = match (format, srgb) {
            (BlockFormat::Bc1, true) => wgpu::TextureFormat::Bc1RgbaUnormSrgb,
            (BlockFormat::Bc1, false) => wgpu::TextureFormat::Bc1RgbaUnorm,
            (BlockFormat::Bc3, true) => wgpu::TextureFormat::Bc3RgbaUnormSrgb,
            (BlockFormat::Bc3, false) => wgpu::TextureFormat::Bc3RgbaUnorm,
            (BlockFormat::Bc7, true) => wgpu::TextureFormat::Bc7RgbaUnormSrgb,
            (BlockFormat::Bc7, false) => wgpu::TextureFormat::Bc7RgbaUnorm,
        };
        self.levels(size, format, levels)
    }

    fn levels<L: AsRef<[u8]>>(&self, [w, h]: [u32; 2], format: wgpu::TextureFormat, levels: &[L]) -> wgpu::TextureView {
        let texture = self.device.create_texture(&wgpu::TextureDescriptor {
            label: None,
            size: wgpu::Extent3d {
                width: w,
                height: h,
                depth_or_array_layers: 1,
            },
            mip_level_count: levels.len() as u32,
            sample_count: 1,
            dimension: wgpu::TextureDimension::D2,
            format,
            usage: wgpu::TextureUsages::TEXTURE_BINDING | wgpu::TextureUsages::COPY_DST,
            view_formats: &[],
        });
        let (block, _) = format.block_dimensions();
        let bytes = format.block_copy_size(None).unwrap_or(4);
        for (level, data) in levels.iter().enumerate() {
            let data = data.as_ref();
            // A level smaller than a block still takes a whole one.
            let across = (w >> level).max(1).div_ceil(block);
            let down = (h >> level).max(1).div_ceil(block);
            self.queue.write_texture(
                wgpu::TexelCopyTextureInfo {
                    texture: &texture,
                    mip_level: level as u32,
                    origin: wgpu::Origin3d::ZERO,
                    aspect: wgpu::TextureAspect::All,
                },
                data,
                wgpu::TexelCopyBufferLayout {
                    offset: 0,
                    bytes_per_row: Some(across * bytes),
                    rows_per_image: Some(down),
                },
                wgpu::Extent3d {
                    width: across * block,
                    height: down * block,
                    depth_or_array_layers: 1,
                },
            );
            self.wrote(data.len());
        }
        texture.create_view(&Default::default())
    }

    fn wrote(&self, bytes: usize) {
        self.waiting.set(self.waiting.get() + bytes);
        if self.waiting.get() >= WAITING {
            self.waiting.set(0);
            self.queue.submit([]);
            // Only a lost device fails here, and the next draw says so.
            let _ = self.device.poll(wgpu::PollType::wait_indefinitely());
        }
    }
}

/// Box-filtered mip chain for an RGBA8 image.
fn mip_chain(width: u32, height: u32, rgba: &[u8]) -> Vec<Cow<'_, [u8]>> {
    let mut out = vec![Cow::Borrowed(rgba)];
    let (mut w, mut h) = (width as usize, height as usize);
    while w > 1 || h > 1 {
        let src = &out[out.len() - 1];
        let (nw, nh) = ((w / 2).max(1), (h / 2).max(1));
        let mut dst = vec![0u8; nw * nh * 4];
        dst.par_chunks_mut(nw * 4)
            .with_min_len(16)
            .enumerate()
            .for_each(|(y, row)| {
                let line = |y: usize| &src[y.min(h - 1) * w * 4..][..w * 4];
                let (above, below) = (line(y * 2), line(y * 2 + 1));
                for (x, texel) in row.chunks_exact_mut(4).enumerate() {
                    let (l, r) = (x * 2 * 4, (x * 2 + 1).min(w - 1) * 4);
                    for (c, t) in texel.iter_mut().enumerate() {
                        let sum: u32 = [above[l + c], above[r + c], below[l + c], below[r + c]]
                            .map(u32::from)
                            .iter()
                            .sum();
                        *t = ((sum + 2) / 4) as u8;
                    }
                }
            });
        out.push(Cow::Owned(dst));
        (w, h) = (nw, nh);
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn mip_chain_halves_down_to_one_pixel() {
        let mut rgba = Vec::new();
        for i in 0..(8 * 4) {
            rgba.extend_from_slice(if i % 2 == 0 {
                &[255, 0, 0, 255]
            } else {
                &[0, 0, 255, 255]
            });
        }
        let mips = mip_chain(8, 4, &rgba);
        let sizes: Vec<usize> = mips.iter().map(|m| m.len() / 4).collect();
        assert_eq!(sizes, [8 * 4, 4 * 2, 2, 1]);
        // Red and blue columns average to purple.
        assert_eq!(mips[1][..4], [128, 0, 128, 255]);
    }

    #[test]
    fn mips_are_the_mean_of_four_texels_at_odd_sizes() {
        let (w, h) = (37usize, 51usize);
        let rgba: Vec<u8> = (0..w * h * 4).map(|i| (i * i / 7 + i) as u8).collect();
        let mips = mip_chain(w as u32, h as u32, &rgba);
        for (level, pair) in mips.windows(2).enumerate() {
            let side = |full: usize, level: usize| (full as u32 >> level).max(1);
            let (w, h, nw) = (side(w, level), side(h, level), side(w, level + 1));
            let (from, to) = (&pair[0], &pair[1]);
            for i in 0..to.len() {
                let (x, y, c) = (i as u32 / 4 % nw, i as u32 / 4 / nw, i as u32 % 4);
                let at =
                    |dx: u32, dy: u32| from[(((y * 2 + dy).min(h - 1) * w + (x * 2 + dx).min(w - 1)) * 4 + c) as usize];
                let sum = [at(0, 0), at(1, 0), at(0, 1), at(1, 1)]
                    .map(u32::from)
                    .iter()
                    .sum::<u32>();
                assert_eq!(u32::from(to[i]), (sum + 2) / 4, "{x} {y} of level {}", level + 1);
            }
        }
    }
}
