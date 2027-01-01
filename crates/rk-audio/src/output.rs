// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The engine the editor holds: the mixer, and the speakers it plays
//! through. The device opens when the first sound starts, so a scene with
//! no sound never touches it. The silent engine has no device at all; it
//! is what scripted runs, tests and CI use, and what is left when a device
//! is lost.

use crate::clip::Decoded;
use crate::mixer::{Listener, Mixer, Placement, PlayParams, SourceId, Volumes, TAP};
use std::sync::{Arc, Mutex, MutexGuard};

/// An output device as Preferences lists it.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct OutputDevice {
    /// What the settings keep: stable across runs where the system allows.
    pub id: String,
    pub name: String,
}

enum Output {
    /// Never plays out loud.
    Silent,
    /// Opens the device named (or the system's default) when first needed.
    Waiting {
        #[cfg_attr(not(feature = "device"), allow(dead_code))]
        device: Option<String>,
    },
    #[cfg(feature = "device")]
    Open(device::Stream),
}

pub struct Engine {
    mixer: Arc<Mutex<Mixer>>,
    output: Output,
    /// What went wrong with the device, once, for the log.
    note: Option<String>,
}

impl Engine {
    /// The engine with no device.
    pub fn null() -> Engine {
        Engine {
            mixer: Default::default(),
            output: Output::Silent,
            note: None,
        }
    }

    /// The engine that plays through `device` (an [`OutputDevice::id`]),
    /// or the system's default output for `None`. Opens nothing yet.
    pub fn new(device: Option<String>) -> Engine {
        Engine {
            output: if cfg!(feature = "device") {
                Output::Waiting { device }
            } else {
                Output::Silent
            },
            ..Engine::null()
        }
    }

    /// Whether this engine never plays out loud.
    pub fn is_null(&self) -> bool {
        matches!(self.output, Output::Silent)
    }

    /// Whether the device is open.
    pub fn is_open(&self) -> bool {
        #[cfg(feature = "device")]
        if let Output::Open(_) = self.output {
            return true;
        }
        false
    }

    /// Plays through another device from the next sound on. What plays
    /// stops.
    pub fn set_device(&mut self, device: Option<String>) {
        if self.is_null() {
            return;
        }
        self.mixer().stop_all();
        self.output = Output::Waiting { device };
    }

    fn mixer(&self) -> MutexGuard<'_, Mixer> {
        self.mixer.lock().unwrap_or_else(|e| e.into_inner())
    }

    /// Opens the device if it waits to be.
    fn wake(&mut self) {
        #[cfg(feature = "device")]
        if let Output::Waiting { device } = &self.output {
            match device::Stream::open(device.as_deref(), self.mixer.clone()) {
                Ok(s) => self.output = Output::Open(s),
                Err(e) => {
                    self.note = Some(format!("No sound: {e}"));
                    self.output = Output::Silent;
                }
            }
        }
    }

    /// Notices a device that failed while playing: from then on the engine
    /// is silent. Gives what happened, once, for the log.
    pub fn poll(&mut self) -> Option<String> {
        #[cfg(feature = "device")]
        if let Output::Open(s) = &self.output {
            if let Some(e) = s.failed() {
                self.note = Some(format!("The sound device stopped: {e}"));
                self.output = Output::Silent;
            }
        }
        self.note.take()
    }

    pub fn play(&mut self, clip: Arc<Decoded>, params: PlayParams) -> Option<SourceId> {
        if !self.mixer().is_enabled() {
            return None;
        }
        self.wake();
        self.mixer().play(clip, params)
    }

    /// Lets a story change what its channels play.
    pub fn channels<R>(&mut self, change: impl FnOnce(&mut crate::Channels) -> R) -> R {
        let mut mixer = self.mixer();
        let done = change(mixer.channels());
        let sounds = !mixer.channels().is_idle();
        drop(mixer);
        if sounds {
            self.wake();
        }
        done
    }

    pub fn stop(&self, id: SourceId) {
        self.mixer().stop(id);
    }

    pub fn stop_all(&self) {
        self.mixer().stop_all();
    }

    pub fn pause_all(&self) {
        self.mixer().pause_all();
    }

    pub fn resume_all(&self) {
        self.mixer().resume_all();
    }

    pub fn is_paused(&self) -> bool {
        self.mixer().is_paused()
    }

    pub fn set_enabled(&self, on: bool) {
        self.mixer().set_enabled(on);
    }

    pub fn is_enabled(&self) -> bool {
        self.mixer().is_enabled()
    }

    pub fn set_volumes(&self, volumes: Volumes) {
        self.mixer().set_volumes(volumes);
    }

    pub fn volumes(&self) -> Volumes {
        self.mixer().volumes()
    }

    pub fn set_listener(&self, listener: Listener) {
        self.mixer().set_listener(listener);
    }

    /// Places positioned sources as the game does or Renkatsu's own way
    /// (`Mixer::set_placement`).
    pub fn set_placement(&self, placement: Placement) {
        self.mixer().set_placement(placement);
    }

    pub fn placement(&self) -> Placement {
        self.mixer().placement()
    }

    pub fn set_position(&self, id: SourceId, position: [f32; 3]) {
        self.mixer().set_position(id, position);
    }

    /// Changes a source's gain and window as it plays (`Mixer::reshape`).
    pub fn reshape(&self, id: SourceId, gain: f32, envelope: Option<crate::Envelope>) {
        self.mixer().reshape(id, gain, envelope);
    }

    pub fn is_playing(&self, id: SourceId) -> bool {
        self.mixer().is_playing(id)
    }

    pub fn active(&self) -> usize {
        self.mixer().active()
    }

    pub fn tap(&self, id: SourceId) -> Option<[f32; TAP]> {
        self.mixer().tap(id)
    }

    /// Renders the mixer by hand, for the silent engine in tests and for
    /// offline mixdowns. Not for an engine whose device is open.
    pub fn render(&self, out: &mut [f32], channels: usize, rate: u32) {
        self.mixer().render(out, channels, rate);
    }

    /// Lets the sounds of an engine with no device open play on for
    /// `seconds`, unheard, so that they end and their taps fill as they
    /// would through speakers. An open device plays them itself.
    pub fn advance(&self, seconds: f32) {
        const RATE: u32 = 48_000;
        const BLOCK: usize = 4096;
        if self.is_open() || seconds <= 0.0 || self.active() == 0 && self.mixer().channels().is_idle() {
            return;
        }
        let mut frames = (seconds.min(60.0) * RATE as f32).round() as usize;
        let mut block = vec![0.0; BLOCK * 2];
        while frames > 0 {
            let n = frames.min(BLOCK);
            self.render(&mut block[..n * 2], 2, RATE);
            frames -= n;
        }
    }
}

/// The output devices of the system's default sound host. Empty without
/// the `device` feature or when the system has none.
pub fn output_devices() -> Vec<OutputDevice> {
    #[cfg(feature = "device")]
    {
        device::list()
    }
    #[cfg(not(feature = "device"))]
    {
        Vec::new()
    }
}

/// ALSA's converters and helpers that are no place to play to, and its
/// own default, which "System default" already is.
const NOT_OUTPUTS: [&str; 11] = [
    "null",
    "default",
    "lavrate",
    "samplerate",
    "speexrate",
    "jack",
    "oss",
    "speex",
    "upmix",
    "vdownmix",
    "usbstream",
];

/// The devices a person would choose between: without ALSA's helpers, and
/// each name once (ALSA lists every card under several routes, the first
/// being the card's own default).
#[cfg_attr(not(feature = "device"), allow(dead_code))]
fn worth_listing(devices: Vec<OutputDevice>) -> Vec<OutputDevice> {
    let mut out: Vec<OutputDevice> = Vec::new();
    for d in devices {
        let route = d.id.strip_prefix("alsa:").map(|r| r.split(':').next().unwrap_or(r));
        if route.is_some_and(|r| NOT_OUTPUTS.contains(&r)) || out.iter().any(|o| o.name == d.name) {
            continue;
        }
        out.push(d);
    }
    out
}

#[cfg(feature = "device")]
mod device {
    use super::OutputDevice;
    use crate::mixer::Mixer;
    use crate::{Error, Result};
    use cpal::traits::{DeviceTrait, HostTrait, StreamTrait};
    use cpal::{FromSample, SampleFormat, SizedSample};
    use std::sync::{Arc, Mutex};

    pub fn list() -> Vec<OutputDevice> {
        let host = cpal::default_host();
        let Ok(devices) = host.output_devices() else {
            return Vec::new();
        };
        super::worth_listing(
            devices
                .filter_map(|d| {
                    Some(OutputDevice {
                        id: d.id().ok()?.to_string(),
                        name: d.to_string(),
                    })
                })
                .collect(),
        )
    }

    pub struct Stream {
        _stream: cpal::Stream,
        failed: Arc<Mutex<Option<String>>>,
    }

    fn err(e: impl std::fmt::Display) -> Error {
        Error::Output(e.to_string())
    }

    impl Stream {
        pub fn open(id: Option<&str>, mixer: Arc<Mutex<Mixer>>) -> Result<Stream> {
            let host = cpal::default_host();
            let chosen = id
                .and_then(|id| id.parse::<cpal::DeviceId>().ok())
                .and_then(|id| host.device_by_id(&id));
            let device = chosen
                .or_else(|| host.default_output_device())
                .ok_or_else(|| err("no output device"))?;
            let supported = device.default_output_config().map_err(err)?;
            let config = supported.config();
            let failed: Arc<Mutex<Option<String>>> = Default::default();
            let stream = match supported.sample_format() {
                SampleFormat::F32 => build::<f32>(&device, config, mixer, failed.clone()),
                SampleFormat::I16 => build::<i16>(&device, config, mixer, failed.clone()),
                SampleFormat::U16 => build::<u16>(&device, config, mixer, failed.clone()),
                SampleFormat::I32 => build::<i32>(&device, config, mixer, failed.clone()),
                SampleFormat::F64 => build::<f64>(&device, config, mixer, failed.clone()),
                other => return Err(err(format!("sample format {other} is not supported"))),
            }?;
            stream.play().map_err(err)?;
            Ok(Stream {
                _stream: stream,
                failed,
            })
        }

        pub fn failed(&self) -> Option<String> {
            self.failed.lock().ok()?.clone()
        }
    }

    fn build<T: SizedSample + FromSample<f32>>(
        device: &cpal::Device,
        config: cpal::StreamConfig,
        mixer: Arc<Mutex<Mixer>>,
        failed: Arc<Mutex<Option<String>>>,
    ) -> Result<cpal::Stream> {
        let channels = config.channels as usize;
        let rate = config.sample_rate;
        let mut mix: Vec<f32> = Vec::new();
        device
            .build_output_stream(
                config,
                move |out: &mut [T], _| {
                    mix.resize(out.len(), 0.0);
                    match mixer.lock() {
                        Ok(mut m) => m.render(&mut mix, channels, rate),
                        Err(_) => mix.fill(0.0),
                    }
                    for (o, s) in out.iter_mut().zip(&mix) {
                        *o = T::from_sample(s.clamp(-1.0, 1.0));
                    }
                },
                move |e| {
                    if let Ok(mut f) = failed.lock() {
                        f.get_or_insert_with(|| e.to_string());
                    }
                },
                None,
            )
            .map_err(err)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::mixer::Bus;

    #[test]
    fn device_list_keeps_what_plays() {
        let d = |id: &str, name: &str| OutputDevice {
            id: id.to_owned(),
            name: name.to_owned(),
        };
        let listed = worth_listing(vec![
            d("alsa:null", "Discard all samples"),
            d("alsa:pipewire", "PipeWire Sound Server"),
            d("alsa:default", "Default ALSA Output"),
            d("alsa:sysdefault:CARD=PCH", "HDA Intel PCH, ALC257 Analog"),
            d("alsa:front:CARD=PCH,DEV=0", "HDA Intel PCH, ALC257 Analog"),
            d("alsa:usbstream:CARD=PCH", "HDA Intel PCH"),
            d("wasapi:{0.0.0}", "Speakers"),
        ]);
        let ids: Vec<&str> = listed.iter().map(|d| d.id.as_str()).collect();
        assert_eq!(ids, ["alsa:pipewire", "alsa:sysdefault:CARD=PCH", "wasapi:{0.0.0}"]);
    }

    #[test]
    fn a_silent_engine_plays_on_by_the_clock() {
        let mut e = Engine::null();
        let clip = Arc::new(Decoded {
            rate: 1000,
            channels: 1,
            samples: vec![0.5; 1000].into(),
        });
        let id = e.play(clip, PlayParams::new(Bus::Voices)).unwrap();
        e.advance(0.5);
        assert!(e.is_playing(id));
        assert!(e.tap(id).unwrap().iter().all(|s| *s == 0.5), "the tap fills");
        e.pause_all();
        e.advance(1.0);
        assert!(e.is_playing(id), "a pause holds it");
        e.resume_all();
        e.advance(0.6);
        assert!(!e.is_playing(id), "it ends");
    }

    #[test]
    fn silent_engine_mixes_by_hand() {
        let mut e = Engine::null();
        assert!(e.is_null() && !e.is_open());
        let clip = Arc::new(Decoded {
            rate: 100,
            channels: 1,
            samples: vec![0.5; 10].into(),
        });
        let id = e.play(clip.clone(), PlayParams::new(Bus::Effects)).unwrap();
        let mut buf = [0.0; 4];
        e.render(&mut buf, 1, 100);
        assert_eq!(buf, [0.5; 4]);
        e.pause_all();
        assert!(e.is_paused() && e.is_playing(id));
        e.stop_all();
        assert_eq!(e.active(), 0);
        e.set_enabled(false);
        assert!(e.play(clip, PlayParams::new(Bus::Effects)).is_none());
        assert!(e.poll().is_none());
    }
}
