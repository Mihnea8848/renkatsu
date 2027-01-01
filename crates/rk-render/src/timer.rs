// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Clocks on the GPU between the parts of a frame, for measurements.

use anyhow::{Context, Result};

/// What a graphics card must be able to do for the clocks.
pub const FEATURES: wgpu::Features =
    wgpu::Features::TIMESTAMP_QUERY.union(wgpu::Features::TIMESTAMP_QUERY_INSIDE_ENCODERS);

/// The moments of a frame a clock is read at.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Mark {
    Start,
    /// The meshes are posed and the cloth is on its net.
    Posed,
    /// The shadows, the depth texture and any reflected view are drawn.
    Shadowed,
    /// The picture is drawn, without screen effects.
    Drawn,
    /// The frame is complete.
    Done,
}

const MARKS: u32 = 5;

/// Milliseconds a frame takes, the middle one of many.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct FrameTime {
    pub pose: f64,
    pub shadows: f64,
    pub picture: f64,
    pub effects: f64,
    /// The whole frame on the GPU.
    pub gpu: f64,
    /// Writing the frame's commands on the CPU.
    pub cpu: f64,
}

pub struct Timer {
    set: wgpu::QuerySet,
    frames: u32,
    /// The frame being drawn.
    pub frame: u32,
}

impl Timer {
    /// Clocks for so many frames, none on a card that has no clocks.
    pub fn new(device: &wgpu::Device, frames: u32) -> Option<Self> {
        let frames = frames.clamp(1, wgpu::QUERY_SET_MAX_QUERIES / MARKS);
        device.features().contains(FEATURES).then(|| Self {
            set: device.create_query_set(&wgpu::QuerySetDescriptor {
                label: Some("frame clocks"),
                ty: wgpu::QueryType::Timestamp,
                count: frames * MARKS,
            }),
            frames,
            frame: 0,
        })
    }

    pub fn frames(&self) -> u32 {
        self.frames
    }

    pub fn mark(&self, encoder: &mut wgpu::CommandEncoder, at: Mark) {
        encoder.write_timestamp(&self.set, self.frame * MARKS + at as u32);
    }

    /// Waits for the GPU and reads the clocks of all frames.
    pub fn read(&self, device: &wgpu::Device, queue: &wgpu::Queue, cpu: Vec<f64>) -> Result<FrameTime> {
        let count = self.frames * MARKS;
        let size = u64::from(count) * 8;
        let buffer = |usage| {
            device.create_buffer(&wgpu::BufferDescriptor {
                label: Some("frame clocks"),
                size,
                usage,
                mapped_at_creation: false,
            })
        };
        let resolved = buffer(wgpu::BufferUsages::QUERY_RESOLVE | wgpu::BufferUsages::COPY_SRC);
        let read = buffer(wgpu::BufferUsages::COPY_DST | wgpu::BufferUsages::MAP_READ);
        let mut encoder = device.create_command_encoder(&Default::default());
        encoder.resolve_query_set(&self.set, 0..count, &resolved, 0);
        encoder.copy_buffer_to_buffer(&resolved, 0, &read, 0, size);
        queue.submit([encoder.finish()]);
        let slice = read.slice(..);
        let (tx, rx) = std::sync::mpsc::channel();
        slice.map_async(wgpu::MapMode::Read, move |r| drop(tx.send(r)));
        device.poll(wgpu::PollType::wait_indefinitely())?;
        rx.recv().context("the clocks were not read")??;
        let bytes = slice.get_mapped_range()?;
        let ticks: Vec<u64> = bytes
            .chunks_exact(8)
            .map(|b| u64::from_le_bytes(b.try_into().expect("eight bytes")))
            .collect();
        Ok(frame_time(&ticks, f64::from(queue.get_timestamp_period()) * 1e-6, cpu))
    }
}

/// The middle of each part over all frames, from the ticks at each mark
/// and the milliseconds a tick takes.
fn frame_time(ticks: &[u64], tick: f64, cpu: Vec<f64>) -> FrameTime {
    let part = |from: Mark, to: Mark| {
        let spans = ticks
            .chunks_exact(MARKS as usize)
            .map(|t| t[to as usize].saturating_sub(t[from as usize]) as f64 * tick);
        median(spans.collect())
    };
    FrameTime {
        pose: part(Mark::Start, Mark::Posed),
        shadows: part(Mark::Posed, Mark::Shadowed),
        picture: part(Mark::Shadowed, Mark::Drawn),
        effects: part(Mark::Drawn, Mark::Done),
        gpu: part(Mark::Start, Mark::Done),
        cpu: median(cpu),
    }
}

/// The middle value, 0 for none.
pub fn median(mut values: Vec<f64>) -> f64 {
    values.sort_by(f64::total_cmp);
    values.get(values.len() / 2).copied().unwrap_or(0.0)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_frame_takes_the_middle_of_many() {
        // Three frames of ticks of 0.5 ms; the last one was held up.
        let ticks = [[10, 12, 16, 24, 26], [30, 32, 36, 44, 46], [50, 90, 94, 102, 104]];
        let t = frame_time(ticks.as_flattened(), 0.5, vec![3.0, 1.0, 2.0]);
        let expected = FrameTime {
            pose: 1.0,
            shadows: 2.0,
            picture: 4.0,
            effects: 1.0,
            gpu: 8.0,
            cpu: 2.0,
        };
        assert_eq!(t, expected);
    }
}
