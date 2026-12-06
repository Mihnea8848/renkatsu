// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The scene's own sound: the cards of its Music, Ambience and Sounds
//! rows (`sequence::SoundRow`) played as the scene plays.
//!
//! A card plays its sound on its row's bus from its start, at its own
//! speed always, faded in and out over its edges (`rk_audio::Envelope`)
//! at its volume; a looping sound starts over until the card ends, one
//! that plays once is silent after it. Playback that starts inside a card
//! starts its sound that far in, as voice lines do. Pause holds them,
//! Stop ends them, a scrub or step plays nothing, and the loop starting
//! over starts every card under the playhead anew from there, so each
//! pass of the loop sounds the same. Renkatsu's rules: CharaStudio's
//! music player has one track and no timeline.
//!
//! Sounds come from the game's lists (`rk_chara::studio_sounds`) or from
//! the project's `Sounds` folder, where files are copied in (`import`).
//! They are decoded off the window's thread, once a card needs them.

use crate::project::Project;
use crate::sequence::{Card, Sequence, SoundRow, SoundSource};
use crate::state::{Playback, State};
use anyhow::{Context, Result};
use rk_audio::{Decoded, Envelope, PlayParams, SourceId};
use rk_chara::studio_sounds::SoundLibrary;
use std::collections::{HashMap, HashSet};
use std::path::{Path, PathBuf};
use std::sync::mpsc::{channel, Receiver, TryRecvError};
use std::sync::Arc;

/// The project's folder of sounds.
pub const SOUNDS: &str = "Sounds";
/// The kinds of file a project's sounds may be.
pub const EXTENSIONS: [&str; 2] = ["wav", "ogg"];

/// Whether a file of the project is a sound it can play.
pub fn is_sound_file(rel: &str) -> bool {
    let lower = rel.to_lowercase();
    EXTENSIONS.iter().any(|e| lower.ends_with(&format!(".{e}")))
}

/// Copies an outside sound file into the project's `Sounds` folder,
/// under a free name. Gives its path in the project.
pub fn import(project: &Project, from: &Path) -> Result<String> {
    let extension = from
        .extension()
        .map(|e| e.to_string_lossy().to_lowercase())
        .unwrap_or_default();
    anyhow::ensure!(
        EXTENSIONS.contains(&extension.as_str()),
        "{} is not a WAV or Ogg Vorbis file",
        from.display()
    );
    let bytes = std::fs::read(from).with_context(|| format!("reading {}", from.display()))?;
    rk_audio::decode(&bytes).map_err(|e| anyhow::anyhow!("{} cannot be played: {e}", from.display()))?;
    let dir = project.folder(SOUNDS);
    std::fs::create_dir_all(&dir).with_context(|| format!("creating {}", dir.display()))?;
    let stem = from.file_stem().unwrap_or_default().to_string_lossy();
    let name = crate::content::free_name(&dir, &stem, Some(&extension));
    let to = dir.join(&name);
    std::fs::write(&to, &bytes).with_context(|| format!("writing {}", to.display()))?;
    Ok(format!("{SOUNDS}/{name}"))
}

/// How long a WAV or Ogg Vorbis file lasts, from its headers alone.
pub fn file_seconds(b: &[u8]) -> Option<f32> {
    if b.starts_with(b"RIFF") {
        // The format's byte rate and the data's size.
        let mut at = 12;
        let mut rate = None;
        while at + 8 <= b.len() {
            let size = u32::from_le_bytes(b[at + 4..at + 8].try_into().ok()?) as usize;
            match &b[at..at + 4] {
                b"fmt " if at + 20 <= b.len() => {
                    rate = Some(u32::from_le_bytes(b[at + 16..at + 20].try_into().ok()?));
                }
                b"data" => {
                    let size = size.min(b.len() - at - 8);
                    return Some(size as f32 / rate?.max(1) as f32);
                }
                _ => {}
            }
            at += 8 + size + (size & 1);
        }
        return None;
    }
    if b.starts_with(b"OggS") {
        // The rate from the first packet, the samples from the last
        // page's granule position.
        let rate = u32::from_le_bytes(b.get(40..44)?.try_into().ok()?);
        let last = b.windows(4).rposition(|w| w == b"OggS")?;
        let granule = u64::from_le_bytes(b.get(last + 6..last + 14)?.try_into().ok()?);
        return (rate > 0).then(|| granule as f32 / rate as f32);
    }
    None
}

/// What starting a card's sound came to.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Start {
    Playing(SourceId),
    /// Its sound is not decoded yet: tried again next frame.
    Later,
    /// Nothing of it is left to play, or its sound cannot be read.
    Never,
}

/// What plays the cards: the speakers, or a mixdown.
pub trait Player {
    /// Starts a card's sound `into` seconds after the card's start.
    fn start(&mut self, card: &Card, row: SoundRow, into: f32) -> Start;
    fn stop(&mut self, id: SourceId);
    /// Gives a sound that plays a new volume and window.
    fn reshape(&mut self, id: SourceId, gain: f32, envelope: Envelope);
}

/// How a card's sound starts `into` seconds after its start, its sound
/// lasting `seconds`: none when nothing of it is left to play.
pub fn params(card: &Card, row: SoundRow, into: f32, seconds: f32) -> Option<PlayParams> {
    let sound = card.sound.as_ref()?;
    let into = into.max(0.0);
    if into >= card.length || seconds <= 0.0 {
        return None;
    }
    let mut at = card.clip_in.max(0.0) + into;
    if sound.looping {
        at = at.rem_euclid(seconds);
    } else if at >= seconds {
        return None;
    }
    Some(PlayParams {
        gain: sound.volume,
        looping: sound.looping,
        start: at,
        envelope: Some(card.envelope(into)),
        ..PlayParams::new(row.bus())
    })
}

/// A card whose sound was started.
#[derive(Debug, Clone)]
struct Playing {
    card: Card,
    source: Option<SourceId>,
    /// Seconds into the card it started at.
    at: f32,
    /// Its start came to nothing; not tried again until it changes.
    done: bool,
}

/// Which cards sound, frame by frame: those under the playhead while the
/// scene plays, each started once, again after a cut (play starting, a
/// seek, the loop starting over) or an edit of where it plays.
#[derive(Debug, Default)]
pub struct Scheduler {
    /// The scene's time last frame.
    at: Option<f32>,
    /// Whether last frame was paused already.
    paused: bool,
    playing: HashMap<u32, Playing>,
}

impl Scheduler {
    /// One frame at the scene's time `now`, playing or not.
    pub fn frame(&mut self, sequence: &Sequence, run: Playback, now: f32, player: &mut dyn Player) {
        match run {
            Playback::Stopped => {
                self.stop_all(player);
                self.at = None;
                self.paused = false;
                return;
            }
            Playback::Paused => {
                // A scrub or a step in the pause: what held goes, and
                // starts from the new time once play goes on.
                if self.paused && self.at.is_some_and(|at| (at - now).abs() > 1e-4) {
                    self.stop_all(player);
                }
                self.at = Some(now);
                self.paused = true;
                return;
            }
            Playback::Playing => self.paused = false,
        }
        let fps = sequence.fps.max(1.0);
        let bounds = match sequence.loop_range {
            Some([a, b]) => (a as f32 / fps, b as f32 / fps),
            None => (0.0, sequence.length),
        };
        let steps = rk_chara::sound_cues::steps(self.at, now, bounds);
        self.at = Some(now);
        if steps.iter().any(|s| s.cut) {
            self.stop_all(player);
        }
        const EPS: f32 = 1e-4;
        let under: Vec<(SoundRow, &Card)> = SoundRow::ALL
            .into_iter()
            .flat_map(|row| sequence.sounds(row).iter().map(move |c| (row, c)))
            .filter(|(_, c)| !c.off && c.start <= now + EPS && now < c.end() - EPS)
            .collect();
        // Those no longer under the playhead, or moved, stop; those whose
        // volume or fades changed take them on as they play.
        let ids: Vec<u32> = self.playing.keys().copied().collect();
        for id in ids {
            let now_card = under.iter().find(|(_, c)| c.id == id).map(|(_, c)| *c);
            let Some(playing) = self.playing.get_mut(&id) else {
                continue;
            };
            match now_card {
                Some(card) if *card == playing.card => {}
                Some(card) if same_place(card, &playing.card) => {
                    if let (Some(source), Some(sound)) = (playing.source, card.sound.as_ref()) {
                        player.reshape(source, sound.volume, card.envelope(playing.at));
                    }
                    playing.card = card.clone();
                }
                _ => {
                    if let Some(source) = playing.source {
                        player.stop(source);
                    }
                    self.playing.remove(&id);
                }
            }
        }
        for (row, card) in under {
            let waiting = match self.playing.get(&card.id) {
                None => true,
                Some(p) => p.source.is_none() && !p.done,
            };
            if !waiting {
                continue;
            }
            let into = (now - card.start).max(0.0);
            let (source, done) = match player.start(card, row, into) {
                Start::Playing(id) => (Some(id), false),
                Start::Later => (None, false),
                Start::Never => (None, true),
            };
            self.playing.insert(
                card.id,
                Playing {
                    card: card.clone(),
                    source,
                    at: into,
                    done,
                },
            );
        }
    }

    /// Stops every card's sound.
    pub fn stop_all(&mut self, player: &mut dyn Player) {
        for (_, playing) in self.playing.drain() {
            if let Some(source) = playing.source {
                player.stop(source);
            }
        }
    }

    /// The cards that sound now, by number.
    #[cfg(test)]
    pub fn sounding(&self) -> Vec<u32> {
        let mut ids: Vec<u32> = self
            .playing
            .iter()
            .filter(|(_, p)| p.source.is_some())
            .map(|(id, _)| *id)
            .collect();
        ids.sort();
        ids
    }
}

/// Whether two versions of a card play the same sound from the same
/// place: only their volume, fades or length differ.
fn same_place(a: &Card, b: &Card) -> bool {
    let (Some(x), Some(y)) = (&a.sound, &b.sound) else {
        return false;
    };
    a.start == b.start && a.clip_in == b.clip_in && x.source == y.source && x.looping == y.looping
}

/// Plays a sequence's sound rows into a buffer, as the speakers would:
/// frames of play at 60 a second from `from` for `seconds`, at `rate`,
/// stereo. `clip` gives a card's sound decoded. The editor plays to the
/// speakers; the tests hear the scene through this.
#[cfg(test)]
pub fn mixdown(
    sequence: &Sequence,
    clip: &dyn Fn(&Card) -> Option<Arc<Decoded>>,
    from: f32,
    seconds: f32,
    rate: u32,
) -> Decoded {
    struct Mix<'a> {
        mixer: rk_audio::Mixer,
        clip: &'a dyn Fn(&Card) -> Option<Arc<Decoded>>,
    }
    impl Player for Mix<'_> {
        fn start(&mut self, card: &Card, row: SoundRow, into: f32) -> Start {
            let Some(clip) = (self.clip)(card) else {
                return Start::Never;
            };
            match params(card, row, into, clip.seconds()).and_then(|p| self.mixer.play(clip, p)) {
                Some(id) => Start::Playing(id),
                None => Start::Never,
            }
        }
        fn stop(&mut self, id: SourceId) {
            self.mixer.stop(id);
        }
        fn reshape(&mut self, id: SourceId, gain: f32, envelope: Envelope) {
            self.mixer.reshape(id, gain, Some(envelope));
        }
    }
    const FRAMES: u32 = 60;
    let mut mix = Mix {
        mixer: rk_audio::Mixer::new(),
        clip,
    };
    let mut scheduler = Scheduler::default();
    let per = (rate / FRAMES) as usize;
    let count = (seconds * FRAMES as f32).round() as usize;
    let mut samples = vec![0.0f32; count * per * 2];
    let bounds = match sequence.loop_range {
        Some([a, b]) => (a as f32 / sequence.fps.max(1.0), b as f32 / sequence.fps.max(1.0)),
        None => (0.0, sequence.length),
    };
    let mut now = from;
    for n in 0..count {
        scheduler.frame(sequence, Playback::Playing, now, &mut mix);
        mix.mixer.render(&mut samples[n * per * 2..(n + 1) * per * 2], 2, rate);
        // The scene's clock, which goes round the loop as playback does.
        now += 1.0 / FRAMES as f32;
        if sequence.loop_range.is_some() && now >= bounds.1 {
            now = bounds.0 + (now - bounds.1);
        }
    }
    Decoded {
        rate,
        channels: 2,
        samples: samples.into(),
    }
}

/// A sound being decoded, decoded, or known to fail.
enum Load {
    Pending(Receiver<std::result::Result<Decoded, String>>),
    Ready(Arc<Decoded>),
    Failed,
}

/// What a sound's decoding came to.
#[derive(Debug, Clone)]
pub enum Got {
    Ready(Arc<Decoded>),
    Waiting,
    Failed,
}

type Job = Box<dyn FnOnce() -> std::result::Result<Decoded, String> + Send>;

/// The scene's sounds, decoded on threads of their own.
#[derive(Default)]
pub struct Clips {
    loads: HashMap<String, Load>,
}

impl Clips {
    /// Takes in what finished; gives the problems of those that failed.
    fn poll(&mut self) -> Vec<String> {
        let mut problems = Vec::new();
        for load in self.loads.values_mut() {
            let Load::Pending(answer) = load else { continue };
            match answer.try_recv() {
                Ok(Ok(decoded)) => *load = Load::Ready(Arc::new(decoded)),
                Ok(Err(e)) => {
                    problems.push(e);
                    *load = Load::Failed;
                }
                Err(TryRecvError::Disconnected) => *load = Load::Failed,
                Err(TryRecvError::Empty) => {}
            }
        }
        problems
    }

    fn state(&self, key: &str) -> Option<Got> {
        Some(match self.loads.get(key)? {
            Load::Pending(_) => Got::Waiting,
            Load::Ready(clip) => Got::Ready(clip.clone()),
            Load::Failed => Got::Failed,
        })
    }

    fn begin(&mut self, key: String, job: Job) {
        let (send, answer) = channel();
        std::thread::spawn(move || {
            let _ = send.send(job());
        });
        self.loads.insert(key, Load::Pending(answer));
    }

    /// Forgets the decoded sounds no card or audition needs, to free
    /// their memory.
    fn keep(&mut self, wanted: &HashSet<String>) {
        self.loads
            .retain(|key, load| wanted.contains(key) || matches!(load, Load::Pending(_)));
    }
}

/// An audition from the sound picker.
struct Trial {
    source: SoundSource,
    row: SoundRow,
    playing: Option<SourceId>,
}

/// The scene's own sound, as the editor plays it.
#[derive(Default)]
pub struct SceneSound {
    /// The game's lists, and the content they were read from.
    library: Option<(PathBuf, Arc<SoundLibrary>)>,
    clips: Clips,
    scheduler: Scheduler,
    /// How long sounds last, by `SoundSource::key`, from their headers.
    lengths: HashMap<String, Option<f32>>,
    trial: Option<Trial>,
    /// What was already said in the log.
    said: HashSet<String>,
    /// The Timeline's sound picker, while it is open.
    pub picker: Option<crate::timeline::sound::Picker>,
    /// The list the picker showed last, for the Sound group's + to open
    /// on.
    pub last_tab: Option<crate::timeline::sound::Tab>,
    /// Whether a sound file is being dragged from Content.
    pub dragging: bool,
}

/// The game's music and sound lists of the open content, read once.
pub fn library(st: &mut State) -> Option<Arc<SoundLibrary>> {
    let mods = st.project.mods_dir();
    if let Some((at, library)) = &st.scene_sound.library {
        if *at == mods {
            return Some(library.clone());
        }
    }
    let game = st.content()?;
    let library = Arc::new(SoundLibrary::read(&game));
    st.scene_sound.library = Some((mods, library.clone()));
    Some(library)
}

/// What decodes a sound, when it can be read at all.
fn job(st: &mut State, source: &SoundSource) -> Option<Job> {
    match source {
        SoundSource::Game { bundle, clip } => {
            let game = st.content()?;
            let (bundle, clip) = (bundle.clone(), clip.clone());
            Some(Box::new(move || {
                let obj = game
                    .assets
                    .find(&bundle, &clip, Some(rk_unityfs::class::AUDIO_CLIP), None)
                    .ok_or_else(|| format!("No sound {clip} in {bundle}"))?;
                let (_, bytes) = game.assets.audio_bytes(&obj).map_err(|e| format!("{e:#}"))?;
                rk_audio::decode(&bytes).map_err(|e| format!("The sound {clip} could not be read: {e}"))
            }))
        }
        SoundSource::File(rel) => {
            if st.project.is_none() {
                return None;
            }
            let path = st.project.root.join(rel);
            let rel = rel.clone();
            Some(Box::new(move || {
                let bytes = std::fs::read(&path).map_err(|e| format!("The sound {rel} could not be read: {e}"))?;
                rk_audio::decode(&bytes).map_err(|e| format!("The sound {rel} could not be read: {e}"))
            }))
        }
    }
}

/// A sound, decoded: started on a thread the first time it is asked for.
pub fn clip(st: &mut State, source: &SoundSource) -> Got {
    let key = source.key();
    if let Some(got) = st.scene_sound.clips.state(&key) {
        return got;
    }
    match job(st, source) {
        Some(job) => {
            st.scene_sound.clips.begin(key, job);
            Got::Waiting
        }
        None => Got::Failed,
    }
}

/// How long a sound lasts, from its headers; none while it cannot be
/// read.
pub fn seconds(st: &mut State, source: &SoundSource) -> Option<f32> {
    let key = source.key();
    if let Some(known) = st.scene_sound.lengths.get(&key) {
        return *known;
    }
    let found = match source {
        SoundSource::Game { bundle, clip } => {
            let game = st.content()?;
            let clip = rk_chara::sound_cues::ClipRef {
                bundle: bundle.clone(),
                name: clip.clone(),
            };
            st.cues.clips.seconds(&game, &clip)
        }
        SoundSource::File(rel) => std::fs::read(st.project.root.join(rel))
            .ok()
            .and_then(|b| file_seconds(&b)),
    };
    st.scene_sound.lengths.insert(key, found);
    found
}

/// How long a card's sound lasts, once known: for drawing.
pub fn known_seconds(st: &State, source: &SoundSource) -> Option<f32> {
    st.scene_sound.lengths.get(&source.key()).copied().flatten()
}

/// Plays a sound of the picker on a row's bus, through a pause; the one
/// tried before stops. It starts once decoded.
pub fn try_sound(st: &mut State, source: &SoundSource, row: SoundRow) {
    stop_trial(st);
    st.scene_sound.trial = Some(Trial {
        source: source.clone(),
        row,
        playing: None,
    });
    clip(st, source);
}

/// Stops the sound tried in the picker.
pub fn stop_trial(st: &mut State) {
    if let Some(Trial { playing: Some(id), .. }) = st.scene_sound.trial.take() {
        st.audio.stop(id);
    }
}

/// Whether a sound of the picker plays.
pub fn trying(st: &State) -> bool {
    st.scene_sound
        .trial
        .as_ref()
        .is_some_and(|t| t.playing.is_none_or(|id| st.audio.is_playing(id)))
}

/// The speakers, for the cards.
struct Live<'a> {
    audio: &'a mut rk_audio::Engine,
    clips: &'a Clips,
}

impl Player for Live<'_> {
    fn start(&mut self, card: &Card, row: SoundRow, into: f32) -> Start {
        let Some(sound) = &card.sound else { return Start::Never };
        let clip = match self.clips.state(&sound.source.key()) {
            Some(Got::Ready(clip)) => clip,
            Some(Got::Failed) => return Start::Never,
            _ => return Start::Later,
        };
        match params(card, row, into, clip.seconds()).and_then(|p| self.audio.play(clip, p)) {
            Some(id) => Start::Playing(id),
            None => Start::Never,
        }
    }
    fn stop(&mut self, id: SourceId) {
        self.audio.stop(id);
    }
    fn reshape(&mut self, id: SourceId, gain: f32, envelope: Envelope) {
        self.audio.reshape(id, gain, Some(envelope));
    }
}

/// One frame of the scene's sound, after the play controls told the
/// engine what changed.
pub fn tick(st: &mut State) {
    for problem in st.scene_sound.clips.poll() {
        if st.scene_sound.said.insert(problem.clone()) {
            st.log.warn(problem);
        }
    }
    // Every card's sound decodes ahead of the playhead.
    let sources: Vec<SoundSource> = SoundRow::ALL
        .into_iter()
        .flat_map(|r| st.doc.scene().sequence.sounds(r).iter())
        .filter_map(|c| c.sound.as_ref().map(|s| s.source.clone()))
        .collect();
    let mut wanted: HashSet<String> = sources.iter().map(SoundSource::key).collect();
    for source in &sources {
        clip(st, source);
        seconds(st, source);
    }
    // The picker's audition, once decoded.
    if let Some(trial) = &st.scene_sound.trial {
        wanted.insert(trial.source.key());
        if trial.playing.is_none() {
            let (source, row) = (trial.source.clone(), trial.row);
            match clip(st, &source) {
                Got::Ready(decoded) => {
                    let params = PlayParams {
                        through_pause: true,
                        ..PlayParams::new(row.bus())
                    };
                    let id = st.audio.play(decoded, params);
                    match (&mut st.scene_sound.trial, id) {
                        (Some(trial), Some(id)) => trial.playing = Some(id),
                        _ => st.scene_sound.trial = None,
                    }
                }
                Got::Failed => st.scene_sound.trial = None,
                Got::Waiting => {}
            }
        }
    }
    st.scene_sound.clips.keep(&wanted);
    // A character played alone plays without the scene's sound.
    let run = if st.solo.is_some() {
        Playback::Stopped
    } else {
        st.playback
    };
    let now = st.clock;
    let sequence = st.doc.scene().sequence.clone();
    let SceneSound { scheduler, clips, .. } = &mut st.scene_sound;
    let mut live = Live {
        audio: &mut st.audio,
        clips,
    };
    scheduler.frame(&sequence, run, now, &mut live);
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::sequence::SoundClip;

    fn sound(looping: bool) -> SoundClip {
        SoundClip {
            source: SoundSource::File("Sounds/a.wav".to_owned()),
            looping,
            volume: 1.0,
            fade_out: 0.0,
        }
    }

    /// A sequence of 10 s with cards on the Music and Sounds rows.
    fn scene(cards: &[(SoundRow, f32, f32, bool)]) -> Sequence {
        let mut s = Sequence::default();
        for (row, start, length, looping) in cards {
            let card = Card::sound(0, *start, *length, "a", sound(*looping));
            s.put_card(row.object(), row.name(), card);
        }
        s
    }

    /// What started and stopped, by card and time into it.
    #[derive(Default)]
    struct Log {
        started: Vec<(u32, f32)>,
        stopped: Vec<SourceId>,
        next: u64,
        later: bool,
    }

    impl Player for Log {
        fn start(&mut self, card: &Card, _: SoundRow, into: f32) -> Start {
            if self.later {
                return Start::Later;
            }
            self.started.push((card.id, (into * 100.0).round() / 100.0));
            self.next += 1;
            Start::Playing(SourceId(self.next))
        }
        fn stop(&mut self, id: SourceId) {
            self.stopped.push(id);
        }
        fn reshape(&mut self, _: SourceId, _: f32, _: Envelope) {}
    }

    /// Plays from `from` to `to` in frames of 1/60 s.
    fn play(s: &Sequence, sch: &mut Scheduler, log: &mut Log, from: f32, to: f32) {
        let mut t = from;
        while t <= to + 1e-4 {
            sch.frame(s, Playback::Playing, t, log);
            t += 1.0 / 60.0;
        }
    }

    #[test]
    fn a_card_sounds_while_the_playhead_is_over_it() {
        let s = scene(&[(SoundRow::Music, 1.0, 2.0, true)]);
        let id = s.sounds(SoundRow::Music)[0].id;
        let (mut sch, mut log) = (Scheduler::default(), Log::default());
        play(&s, &mut sch, &mut log, 0.0, 0.9);
        assert!(log.started.is_empty(), "nothing before it");
        play(&s, &mut sch, &mut log, 0.95, 2.5);
        assert_eq!(log.started.len(), 1, "started once: {:?}", log.started);
        assert_eq!(log.started[0].0, id);
        assert!(log.started[0].1 < 0.02, "at its start");
        assert_eq!(sch.sounding(), vec![id]);
        play(&s, &mut sch, &mut log, 2.52, 3.5);
        assert!(sch.sounding().is_empty(), "past its end");
        assert_eq!(log.stopped.len(), 1);
    }

    #[test]
    fn playback_started_inside_a_card_starts_its_sound_that_far_in() {
        let s = scene(&[(SoundRow::Ambience, 2.0, 5.0, true)]);
        let (mut sch, mut log) = (Scheduler::default(), Log::default());
        sch.frame(&s, Playback::Stopped, 4.5, &mut log);
        sch.frame(&s, Playback::Playing, 4.5, &mut log);
        assert_eq!(log.started[0].1, 2.5);
        // A pause holds it; a scrub in the pause ends it, and play goes on
        // from the new time.
        sch.frame(&s, Playback::Paused, 4.6, &mut log);
        assert_eq!(sch.sounding().len(), 1, "held");
        sch.frame(&s, Playback::Paused, 3.0, &mut log);
        assert!(sch.sounding().is_empty(), "a scrub plays nothing");
        sch.frame(&s, Playback::Playing, 3.0, &mut log);
        assert_eq!(log.started[1].1, 1.0);
        // Stop ends it.
        sch.frame(&s, Playback::Stopped, 0.0, &mut log);
        assert!(sch.sounding().is_empty());
    }

    #[test]
    fn the_loop_starting_over_starts_its_cards_the_same_each_pass() {
        let mut s = scene(&[(SoundRow::Music, 0.0, 10.0, true), (SoundRow::Sounds, 1.5, 0.5, false)]);
        s.loop_range = Some([30, 60]);
        let (mut sch, mut log) = (Scheduler::default(), Log::default());
        let mut t = 1.0;
        for _ in 0..(60 * 3) {
            sch.frame(&s, Playback::Playing, t, &mut log);
            t += 1.0 / 60.0;
            if t >= 2.0 {
                t -= 1.0;
            }
        }
        // Three passes, each the music from 1 s in and the effect from
        // its start.
        let music = s.sounds(SoundRow::Music)[0].id;
        let effect = s.sounds(SoundRow::Sounds)[0].id;
        let of = |id: u32| -> Vec<f32> { log.started.iter().filter(|(c, _)| *c == id).map(|(_, a)| *a).collect() };
        let starts = of(music);
        assert_eq!(starts.len(), 3, "{starts:?}");
        assert!(starts.iter().all(|a| (*a - 1.0).abs() < 0.02), "{starts:?}");
        assert_eq!(of(effect).len(), 3);
    }

    #[test]
    fn a_sound_not_decoded_yet_starts_late_in_step() {
        let s = scene(&[(SoundRow::Music, 0.0, 5.0, true)]);
        let (mut sch, mut log) = (Scheduler::default(), Log::default());
        log.later = true;
        play(&s, &mut sch, &mut log, 0.0, 0.5);
        assert!(log.started.is_empty());
        log.later = false;
        play(&s, &mut sch, &mut log, 0.51, 0.6);
        assert_eq!(log.started.len(), 1);
        assert!((log.started[0].1 - 0.51).abs() < 0.02, "{:?}", log.started);
    }

    #[test]
    fn loop_and_once_and_the_window_of_a_card() {
        let mut card = Card::sound(1, 2.0, 6.0, "a", sound(false));
        card.clip_in = 0.5;
        // Once: the sound of 3 s lasts until 2.5 s into the card.
        let p = params(&card, SoundRow::Sounds, 1.0, 3.0).unwrap();
        assert!(!p.looping);
        assert_eq!(p.start, 1.5);
        assert_eq!(p.bus, rk_audio::Bus::Effects);
        assert!(params(&card, SoundRow::Sounds, 2.5, 3.0).is_none());
        // Looped: it goes round.
        card.sound = Some(sound(true));
        let p = params(&card, SoundRow::Music, 4.0, 3.0).unwrap();
        assert!(p.looping);
        assert!((p.start - 1.5).abs() < 1e-5);
        assert_eq!(p.bus, rk_audio::Bus::Music);
        let envelope = p.envelope.unwrap();
        assert_eq!((envelope.at, envelope.length), (4.0, 6.0));
        // Past the card's end: nothing.
        assert!(params(&card, SoundRow::Music, 6.0, 3.0).is_none());
    }

    #[test]
    fn fades_and_volume_shape_the_mixdown() {
        // A second of ones on the Music row, faded in over half of it, at
        // half volume; a quarter second of a one-shot on Sounds at 2 s.
        let mut s = scene(&[(SoundRow::Music, 0.0, 1.0, true), (SoundRow::Sounds, 2.0, 1.0, false)]);
        {
            let track = s.track_mut(SoundRow::Music.object(), "Music");
            let card = &mut track.cards[0];
            card.blend_in = 0.5;
            card.sound.as_mut().unwrap().volume = 0.5;
        }
        let ones = |n: usize| {
            Arc::new(Decoded {
                rate: 600,
                channels: 1,
                samples: vec![1.0; n].into(),
            })
        };
        let clip =
            |c: &Card| -> Option<Arc<Decoded>> { Some(if c.sound.as_ref()?.looping { ones(60) } else { ones(150) }) };
        let out = mixdown(&s, &clip, 0.0, 3.0, 600);
        let at = |t: f32| out.samples[((t * 600.0) as usize) * 2];
        assert!(at(0.0) < 0.02, "faded in from silence");
        assert!(
            (at(0.25) - 0.25).abs() < 0.02,
            "half way up at half volume: {}",
            at(0.25)
        );
        assert!((at(0.75) - 0.5).abs() < 0.02);
        assert!(at(1.5) == 0.0, "nothing between the cards");
        assert!((at(2.1) - 1.0).abs() < 0.02, "the effect");
        assert!(at(2.3) == 0.0, "once, it is silent after its sound");
    }

    /// A short scene from the game's own sounds, mixed down to a WAV to
    /// listen to: the title music fading in over two seconds and out over
    /// the last one and a half, and the school chime at three seconds.
    /// Needs the game; `--ignored` runs it.
    #[test]
    #[ignore]
    fn a_scene_from_the_game_s_sounds_mixes_down_to_a_wav() {
        use rk_chara::studio_sounds::{List, SoundLibrary};
        let Ok(cfg) = rk_core::Config::load() else { return };
        let Ok(game) = rk_vfs::Game::open(&cfg) else { return };
        let library = SoundLibrary::read(&game);
        let music = library.of(List::Music).next().expect("music").clone();
        let chime = library
            .of(List::Effects)
            .find(|e| e.clip.name == "se_school_chime")
            .expect("the chime")
            .clone();
        let source = |s: &rk_chara::studio_sounds::GameSound| SoundSource::Game {
            bundle: s.clip.bundle.clone(),
            clip: s.clip.name.clone(),
        };
        let mut s = Sequence {
            length: 10.0,
            ..Sequence::default()
        };
        let mut title = Card::sound(
            0,
            0.0,
            9.0,
            &music.name,
            SoundClip {
                source: source(&music),
                looping: true,
                volume: 0.8,
                fade_out: 1.5,
            },
        );
        title.blend_in = 2.0;
        s.put_card(SoundRow::Music.object(), "Music", title);
        let decode = |source: &SoundSource| -> Arc<Decoded> {
            let SoundSource::Game { bundle, clip } = source else {
                unreachable!()
            };
            let obj = game
                .assets
                .find(bundle, clip, Some(rk_unityfs::class::AUDIO_CLIP), None)
                .expect("the clip");
            let (_, bytes) = game.assets.audio_bytes(&obj).expect("its bytes");
            Arc::new(rk_audio::decode(&bytes).expect("decoded"))
        };
        let chime_clip = decode(&source(&chime));
        let bell = Card::sound(
            0,
            3.0,
            chime_clip.seconds(),
            &chime.name,
            SoundClip {
                source: source(&chime),
                looping: false,
                volume: 1.0,
                fade_out: 0.0,
            },
        );
        s.put_card(SoundRow::Sounds.object(), "Sounds", bell);
        s.tidy();
        let clips: HashMap<String, Arc<Decoded>> = [&music, &chime]
            .into_iter()
            .map(|m| (source(m).key(), decode(&source(m))))
            .collect();
        let clip = |c: &Card| clips.get(&c.sound.as_ref()?.source.key()).cloned();
        let rate = 48_000;
        let out = mixdown(&s, &clip, 0.0, 10.0, rate);
        // Louder once faded in than at its start, and silent after it.
        let loudness = |from: f32, to: f32| {
            let range = (from * rate as f32) as usize * 2..(to * rate as f32) as usize * 2;
            let part = &out.samples[range];
            (part.iter().map(|x| x * x).sum::<f32>() / part.len() as f32).sqrt()
        };
        assert!(loudness(0.0, 0.3) < loudness(2.0, 2.9) * 0.5);
        assert!(loudness(9.5, 10.0) < 1e-4);
        let folder = std::path::PathBuf::from(std::env::var("HOME").unwrap()).join(".cache/renkatsu-scratch/sound");
        std::fs::create_dir_all(&folder).unwrap();
        let path = folder.join("scene-mixdown.wav");
        std::fs::write(&path, rk_audio::wav::encode(&out)).unwrap();
        eprintln!("wrote {}", path.display());
    }

    #[test]
    fn sound_files_tell_their_length_and_are_imported_into_the_project() {
        let clip = Decoded {
            rate: 8000,
            channels: 2,
            samples: vec![0.25; 8000 * 2 * 3].into(),
        };
        let wav = rk_audio::wav::encode(&clip);
        assert!((file_seconds(&wav).unwrap() - 3.0).abs() < 1e-4);
        let home = std::env::temp_dir().join(format!("rk-scene-sound-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        let root = home.join("Project");
        let project = Project::create(&root, "Project").unwrap();
        let outside = home.join("Rain on a roof.wav");
        std::fs::write(&outside, &wav).unwrap();
        let rel = import(&project, &outside).unwrap();
        assert_eq!(rel, "Sounds/Rain on a roof.wav");
        assert_eq!(std::fs::read(root.join(&rel)).unwrap(), wav, "copied as it is");
        // A second import goes under a free name.
        assert_eq!(import(&project, &outside).unwrap(), "Sounds/Rain on a roof 2.wav");
        // What is not a sound is refused.
        let text = home.join("notes.wav");
        std::fs::write(&text, b"not a sound").unwrap();
        assert!(import(&project, &text).is_err());
        assert!(is_sound_file("Sounds/x.OGG") && !is_sound_file("Sounds/x.mp3"));
        let _ = std::fs::remove_dir_all(&home);
    }
}
