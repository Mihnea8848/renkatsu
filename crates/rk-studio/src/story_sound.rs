// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The sound of a game's story. The story says what to play on its
//! channels and what loops there (rk_script::sound); this reads the files
//! on threads of their own and hands them to the engine's channels.

use std::collections::{BTreeMap, BTreeSet, HashMap, VecDeque};
use std::path::{Path, PathBuf};
use std::sync::mpsc::{channel, Receiver, TryRecvError};
use std::sync::Arc;

use rk_audio::{Engine, Part, Sound};
use rk_script::runtime::Command;
use rk_script::sound::{Channel, Heard, Next, SoundChange, Sounds, Track};
use rk_script::ui::Volumes;

/// Bytes of sounds kept for the next time they play.
const KEPT: usize = 64 << 20;

/// The channels of the background sound of a time of day
/// (`crate::daytimes`): two, so that one sound fades in while the last one
/// fades out. The story does not know them.
const BACKGROUND: [&str; 2] = ["time of day", "last time of day"];

/// The sound behind a scene.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Background {
    /// Its file, and how loud it is.
    pub sound: Option<(String, f32)>,
    pub paused: bool,
}

impl Background {
    fn channel(&self) -> Channel {
        let track = |(file, _): &(String, f32)| Track {
            name: file.clone(),
            file: Some(file.clone()),
            volume: 1.0,
            ..Default::default()
        };
        Channel {
            looped: self.sound.iter().map(track).collect(),
            volume: self.sound.as_ref().map_or(1.0, |s| f64::from(s.1)),
            paused: self.paused,
            ..Default::default()
        }
    }

    fn file(&self) -> Option<&String> {
        self.sound.as_ref().map(|s| &s.0)
    }
}

enum Load {
    Pending(Receiver<Result<Sound, String>>),
    Ready(Arc<Sound>),
    Failed,
}

/// Tracks that wait for their files.
struct Todo {
    next: Next,
    /// The interaction they came with.
    batch: u64,
}

/// What the story last had a channel do.
#[derive(Default)]
struct Line {
    kept: Channel,
    todo: VecDeque<Todo>,
}

#[derive(Default)]
pub struct StorySound {
    root: PathBuf,
    /// By file, from the project's folder.
    files: HashMap<String, Load>,
    lines: BTreeMap<String, Line>,
    /// What plays behind the scene, on which of its channels, and the
    /// seconds its last change takes.
    background: Background,
    turn: usize,
    fade: f64,
    /// The names of the tracks, by the tag the engine knows them by.
    names: Vec<String>,
    batch: u64,
    heard: Vec<Heard>,
    told: BTreeSet<String>,
}

impl StorySound {
    pub fn new(root: PathBuf) -> StorySound {
        StorySound {
            root,
            ..Default::default()
        }
    }

    /// Goes on in another project's folder.
    pub fn set_root(&mut self, root: &Path) {
        if self.root != root {
            self.root = root.to_owned();
            self.files.clear();
        }
    }

    /// What plays behind the scene from the next `apply` on, faded in over
    /// `seconds`.
    pub fn set_background(&mut self, background: Background, seconds: f64) {
        if self.background.file() != background.file() {
            self.turn = 1 - self.turn;
        }
        self.background = background;
        self.fade = seconds;
    }

    /// Does what the story sent with an interaction. What loops is then as
    /// `sounds` says: that also holds after a rollback or a load, which
    /// send no commands for it.
    pub fn apply(&mut self, audio: &mut Engine, commands: &[Command], sounds: &Sounds) {
        self.batch += 1;
        let batch = self.batch;
        for command in commands {
            let Command::Sound(command) = command else { continue };
            let line = self.lines.entry(command.channel.clone()).or_default();
            line.kept.mixer = command.mixer.clone();
            audio.channels(|c| {
                let channel = c.get(&command.channel);
                match &command.change {
                    SoundChange::Play { fade_out, next } => {
                        channel.stop(*fade_out as f32, line.kept.tight);
                        line.todo.clear();
                        line.put(next, batch);
                    }
                    SoundChange::Queue { clear, next } => {
                        if *clear {
                            channel.clear_queue();
                            line.todo.clear();
                        }
                        channel.set_again(Vec::new());
                        line.todo.iter_mut().for_each(|t| t.next.again.clear());
                        line.put(next, batch);
                    }
                    SoundChange::Stop { fade_out } => {
                        channel.stop(*fade_out as f32, line.kept.tight);
                        line.todo.clear();
                        line.kept.looped.clear();
                    }
                    SoundChange::Volume { volume, over } => {
                        channel.set_volume(*volume as f32, *over as f32);
                        line.kept.volume = *volume;
                    }
                    SoundChange::Pan { pan, over } => {
                        channel.set_pan(*pan as f32, *over as f32);
                        line.kept.pan = *pan;
                    }
                }
            });
        }
        let behind = self.background.channel();
        for name in sounds.channels.keys().map(String::as_str).chain(BACKGROUND) {
            self.lines.entry(name.to_owned()).or_default();
        }
        let nothing = Channel::default();
        for (name, line) in &mut self.lines {
            let ours = BACKGROUND.contains(&name.as_str());
            let there = match ours {
                true => (name == BACKGROUND[self.turn]).then_some(&behind),
                false => sounds.channels.get(name),
            };
            let want = there.unwrap_or(&nothing);
            let over = if ours { self.fade } else { 0.0 };
            if there.is_some() {
                line.kept.mixer = want.mixer.clone();
            }
            audio.channels(|c| {
                let channel = c.get(name);
                let same = line.kept.looped == want.looped;
                if !same {
                    channel.stop(sounds.fade_out.max(over) as f32, line.kept.tight || ours);
                    line.todo.clear();
                    let next = Next {
                        tracks: want.looped.clone(),
                        again: want.looped.clone(),
                        fade_in: sounds.fade_in.max(over),
                        tight: want.tight,
                        together: true,
                    };
                    line.put(&next, batch);
                }
                // One that fades out does so from its own volume.
                if line.kept.volume != want.volume && !(ours && want.looped.is_empty()) {
                    channel.set_volume(want.volume as f32, if same { over as f32 } else { 0.0 });
                    line.kept.volume = want.volume;
                }
                if line.kept.pan != want.pan {
                    channel.set_pan(want.pan as f32, 0.0);
                    line.kept.pan = want.pan;
                }
                channel.set_paused(want.paused);
                line.kept.paused = want.paused;
            });
        }
        // Read ahead of their turn.
        let wanted: Vec<String> = self.wanted().map(str::to_owned).collect();
        for file in wanted {
            self.load(&file);
        }
    }

    /// Ends what plays only once: the story goes on elsewhere.
    pub fn settle(&mut self, audio: &mut Engine) {
        for (name, line) in &mut self.lines {
            if line.kept.looped.is_empty() {
                line.todo.clear();
                audio.channels(|c| c.get(name).stop(0.1, false));
            }
        }
    }

    /// One frame. `starts`: what waits may begin, as the scene it belongs
    /// to is there. Gives what went wrong with the files, once each.
    pub fn tick(&mut self, audio: &mut Engine, volumes: &Volumes, silent: bool, starts: bool) -> Vec<String> {
        let mut wrong = Vec::new();
        for (file, load) in &mut self.files {
            let Load::Pending(answer) = load else { continue };
            let e = match answer.try_recv() {
                Ok(Ok(sound)) => {
                    *load = Load::Ready(Arc::new(sound));
                    continue;
                }
                Err(TryRecvError::Empty) => continue,
                Ok(Err(e)) => e,
                Err(TryRecvError::Disconnected) => format!("The sound {file} could not be read."),
            };
            *load = Load::Failed;
            if self.told.insert(file.clone()) {
                wrong.push(e);
            }
        }
        for (name, line) in &self.lines {
            let level = if silent { 0.0 } else { volumes.of(&line.kept.mixer) };
            audio.channels(|c| c.get(name).set_level(level));
        }
        if starts {
            while let Some(name) = self.ready() {
                self.start(audio, &name);
            }
        }
        self.heard = self.hear(audio);
        self.forget();
        wrong
    }

    /// What plays now, for the story.
    pub fn heard(&self) -> &[Heard] {
        &self.heard
    }

    /// Whether a channel plays something, or is about to.
    pub fn plays(&self, channel: &str) -> bool {
        self.heard.iter().any(|h| h.channel == channel)
    }

    /// The files of all that waits to play.
    fn wanted(&self) -> impl Iterator<Item = &str> {
        let next = self.lines.values().flat_map(|l| &l.todo).map(|t| &t.next);
        next.flat_map(|n| n.tracks.iter().chain(&n.again))
            .filter_map(|t| t.file.as_deref())
    }

    fn load(&mut self, file: &str) {
        if self.files.contains_key(file) {
            return;
        }
        let (send, answer) = channel();
        let (root, name) = (self.root.clone(), file.to_owned());
        std::thread::spawn(move || drop(send.send(read(&root, &name))));
        self.files.insert(file.to_owned(), Load::Pending(answer));
    }

    fn is_loading(&self, next: &Next) -> bool {
        let loading = |t: &Track| {
            let file = t.file.as_ref().and_then(|f| self.files.get(f));
            matches!(file, Some(Load::Pending(_)))
        };
        next.tracks.iter().chain(&next.again).any(loading)
    }

    /// A channel whose next tracks can play. Those that start together
    /// wait for each other.
    fn ready(&self) -> Option<String> {
        let waits = |todo: &Todo| {
            let all = self.lines.values().flat_map(|l| &l.todo);
            self.is_loading(&todo.next)
                || todo.next.together
                    && all
                        .filter(|t| t.next.together && t.batch == todo.batch)
                        .any(|t| self.is_loading(&t.next))
        };
        let ready = |(_, line): &(&String, &Line)| line.todo.front().is_some_and(|t| !waits(t));
        self.lines.iter().find(ready).map(|(name, _)| name.clone())
    }

    fn start(&mut self, audio: &mut Engine, name: &str) {
        let Some(Todo { next, .. }) = self.lines.get_mut(name).and_then(|l| l.todo.pop_front()) else {
            return;
        };
        let mut tracks = self.parts(&next.tracks, false);
        if let Some(first) = tracks.first_mut() {
            first.fade_in = next.fade_in as f32;
        }
        let again = self.parts(&next.again, true);
        audio.channels(|c| c.get(name).queue(tracks, again));
    }

    fn parts(&mut self, tracks: &[Track], again: bool) -> Vec<Part> {
        let mut parts = Vec::new();
        for track in tracks {
            let sound = match &track.file {
                None => Arc::new(Sound::silence(track.to.unwrap_or(0.0))),
                Some(file) => match self.files.get(file) {
                    Some(Load::Ready(sound)) => sound.clone(),
                    _ => continue,
                },
            };
            let same = self.heard.iter().find(|h| Some(&h.channel) == track.sync.as_ref());
            let from = same.map_or(track.from, |h| h.at);
            let tag = self.names.iter().position(|n| *n == track.name).unwrap_or_else(|| {
                self.names.push(track.name.clone());
                self.names.len() - 1
            });
            parts.push(Part {
                from: track.again.filter(|_| again).unwrap_or(from),
                to: track.to,
                gain: track.volume as f32,
                ..Part::new(sound, tag as u64)
            });
        }
        parts
    }

    fn hear(&self, audio: &mut Engine) -> Vec<Heard> {
        let mut heard = Vec::new();
        for (name, line) in self.lines.iter().filter(|(n, _)| !BACKGROUND.contains(&n.as_str())) {
            let status = audio.channels(|c| c.get(name).status());
            // What fades out is over, and what loads is next.
            let next = line.todo.front().and_then(|t| t.next.tracks.first());
            let (track, at, length) = match (status, next) {
                (Some(s), _) => (self.names[s.tag as usize].clone(), s.at, s.length),
                (None, Some(t)) => (t.name.clone(), t.from, 0.0),
                (None, None) => continue,
            };
            heard.push(Heard {
                channel: name.clone(),
                name: track,
                at,
                length,
            });
        }
        heard
    }

    /// Lets go of sounds that do not play, once there are many.
    fn forget(&mut self) {
        let size = |l: &Load| match l {
            Load::Ready(sound) => sound.bytes(),
            _ => 0,
        };
        if self.files.values().map(size).sum::<usize>() <= KEPT {
            return;
        }
        let wanted: BTreeSet<String> = self.wanted().map(str::to_owned).collect();
        self.files.retain(|file, load| match load {
            Load::Ready(sound) => wanted.contains(file) || Arc::strong_count(sound) > 1,
            _ => true,
        });
    }
}

impl Line {
    fn put(&mut self, next: &Next, batch: u64) {
        self.kept.looped = next.again.clone();
        self.kept.tight = next.tight;
        self.todo.push_back(Todo {
            next: next.clone(),
            batch,
        });
    }
}

fn read(root: &Path, file: &str) -> Result<Sound, String> {
    let path = crate::project::file_inside(root, file);
    let path = path.ok_or_else(|| format!("The sound '{file}' is not in the project."))?;
    if !path.is_file() {
        return Err(format!("The project has no sound file '{file}'."));
    }
    let bytes = std::fs::read(path).map_err(|e| format!("The sound {file} could not be read: {e}"))?;
    Sound::open(&bytes).map_err(|e| format!("The sound {file} can not be played: {e}."))
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_script::sound::SoundCommand;

    /// A project with two sounds of one value each: `low.wav`, 0.25 for a
    /// second, and `high.wav`, 0.5 for two.
    struct Rig {
        root: PathBuf,
        audio: Engine,
        sound: StorySound,
        volumes: Volumes,
    }

    impl Drop for Rig {
        fn drop(&mut self) {
            let _ = std::fs::remove_dir_all(&self.root);
        }
    }

    fn wav(value: f32, seconds: u32) -> Vec<u8> {
        const RATE: u32 = 8000;
        let data: Vec<u8> = (0..RATE * seconds)
            .flat_map(|_| ((value * 32768.0) as i16).to_le_bytes())
            .collect();
        let mut out = b"RIFF".to_vec();
        out.extend((36 + data.len() as u32).to_le_bytes());
        out.extend(b"WAVEfmt ");
        out.extend(16u32.to_le_bytes());
        out.extend([1, 0, 1, 0]);
        out.extend(RATE.to_le_bytes());
        out.extend((RATE * 2).to_le_bytes());
        out.extend([2, 0, 16, 0]);
        out.extend(b"data");
        out.extend((data.len() as u32).to_le_bytes());
        out.extend(data);
        out
    }

    impl Rig {
        fn new(name: &str) -> Rig {
            let root = std::env::temp_dir().join(format!("renkatsu-story-sound-{name}-{}", std::process::id()));
            std::fs::create_dir_all(&root).unwrap();
            std::fs::write(root.join("low.wav"), wav(0.25, 1)).unwrap();
            std::fs::write(root.join("high.wav"), wav(0.5, 2)).unwrap();
            std::fs::write(root.join("song.mp3"), b"ID3").unwrap();
            Rig {
                sound: StorySound::new(root.clone()),
                root,
                audio: Engine::null(),
                volumes: Volumes::default(),
            }
        }

        fn apply(&mut self, commands: &[Command], looped: &[(&str, &[&str])]) {
            let channels = looped.iter().map(|(name, files)| {
                let channel = Channel {
                    mixer: "music".into(),
                    looped: tracks(files),
                    ..Default::default()
                };
                (name.to_string(), channel)
            });
            let sounds = Sounds {
                channels: channels.collect(),
                ..Default::default()
            };
            self.sound.apply(&mut self.audio, commands, &sounds);
        }

        /// Waits for the files, and gives what is wrong with them.
        fn load(&mut self) -> Vec<String> {
            let mut wrong = Vec::new();
            for _ in 0..500 {
                wrong.extend(self.sound.tick(&mut self.audio, &self.volumes, false, true));
                if self.sound.lines.values().all(|l| l.todo.is_empty()) {
                    return wrong;
                }
                std::thread::sleep(std::time::Duration::from_millis(5));
            }
            panic!("the files never came");
        }

        /// Plays on for a while; gives the sound at its end.
        fn play(&mut self, seconds: f32) -> f32 {
            let mut out = vec![0.0; (seconds * 8000.0) as usize];
            self.audio.render(&mut out, 1, 8000);
            let wrong = self.sound.tick(&mut self.audio, &self.volumes, false, true);
            assert!(wrong.is_empty(), "{wrong:?}");
            (out.last().unwrap() * 1000.0).round() / 1000.0
        }

        fn heard(&self) -> Vec<(&str, &str)> {
            let heard = self.sound.heard().iter();
            heard.map(|h| (h.channel.as_str(), h.name.as_str())).collect()
        }
    }

    fn tracks(files: &[&str]) -> Vec<Track> {
        let one = |f: &&str| Track {
            name: f.to_string(),
            file: Some(f.to_string()),
            volume: 1.0,
            ..Default::default()
        };
        files.iter().map(one).collect()
    }

    fn play(channel: &str, files: &[&str], again: &[&str], fade_out: f64) -> Command {
        Command::Sound(SoundCommand {
            channel: channel.into(),
            mixer: "music".into(),
            change: SoundChange::Play {
                fade_out,
                next: Next {
                    tracks: tracks(files),
                    again: tracks(again),
                    ..Default::default()
                },
            },
        })
    }

    #[test]
    fn a_storys_music_plays_loops_and_follows_a_rollback() {
        let mut rig = Rig::new("loops");
        let low: &[(&str, &[&str])] = &[("music", &["low.wav"])];
        rig.apply(&[play("music", &["low.wav"], &["low.wav"], 0.0)], low);
        // The story hears of it while its file loads.
        rig.sound.tick(&mut rig.audio, &rig.volumes, false, false);
        assert_eq!(rig.heard(), [("music", "low.wav")]);
        assert!(rig.load().is_empty());
        assert_eq!(rig.play(0.5), 0.25);
        let at = rig.sound.heard()[0].clone();
        assert!((at.at - 0.5).abs() < 0.01 && at.length == 1.0, "{at:?}");
        assert_eq!(rig.play(3.0), 0.25, "it loops");
        // Nothing changes: it plays on from where it is.
        let before = rig.sound.heard()[0].at;
        rig.apply(&[], low);
        rig.load();
        assert_eq!(rig.sound.heard()[0].at, before);
        // Another one, after a second of fading.
        let high: &[(&str, &[&str])] = &[("music", &["high.wav"])];
        rig.apply(&[play("music", &["high.wav"], &["high.wav"], 1.0)], high);
        rig.load();
        assert_eq!(rig.heard(), [("music", "high.wav")]);
        // It was near the end of the file, where the fade ends as well.
        rig.play(1.0);
        assert_eq!(rig.play(0.5), 0.5);
        // Back to before it, with no command.
        rig.apply(&[], low);
        rig.load();
        assert_eq!(rig.play(0.5), 0.25);
        rig.apply(&[], &[]);
        rig.play(0.1);
        assert_eq!(rig.play(0.5), 0.0);
        assert!(rig.heard().is_empty());
    }

    #[test]
    fn a_time_of_day_has_a_sound_the_story_does_not_hear_of() {
        let mut rig = Rig::new("background");
        let mut at = |sound: Option<(&str, f32)>, over: f64, seconds: f32| {
            let background = Background {
                sound: sound.map(|(f, v)| (f.to_owned(), v)),
                paused: false,
            };
            rig.sound.set_background(background, over);
            rig.sound.apply(&mut rig.audio, &[], &Sounds::default());
            rig.load();
            let plays = rig.play(seconds);
            assert!(rig.heard().is_empty());
            plays
        };
        assert_eq!(at(Some(("low.wav", 0.5)), 0.0, 2.5), 0.125);
        assert_eq!(at(Some(("high.wav", 1.0)), 0.0, 2.5), 0.5);
        assert_eq!(at(None, 0.0, 2.5), 0.0);
        // Over two seconds one goes as the other comes, though their files
        // are shorter.
        assert_eq!(at(Some(("low.wav", 1.0)), 0.0, 0.5), 0.25);
        assert_eq!(at(Some(("high.wav", 1.0)), 2.0, 1.0), 0.375);
        assert_eq!(at(Some(("high.wav", 1.0)), 0.0, 1.4), 0.5);
        assert_eq!(at(Some(("high.wav", 0.5)), 1.0, 0.5), 0.375);
        assert_eq!(at(Some(("high.wav", 0.5)), 0.0, 1.0), 0.25);
        assert_eq!(at(None, 2.0, 1.0), 0.125);
        assert_eq!(at(None, 0.0, 1.5), 0.0);
    }

    #[test]
    fn sounds_play_once_beside_the_music_at_the_players_volumes() {
        let mut rig = Rig::new("once");
        rig.volumes = Volumes([("music".to_owned(), 0.5)].into());
        let low: &[(&str, &[&str])] = &[("music", &["low.wav"])];
        let mut bell = play("sound", &["high.wav"], &[], 0.0);
        if let Command::Sound(c) = &mut bell {
            c.mixer = "sfx".into();
        }
        rig.apply(&[play("music", &["low.wav"], &["low.wav"], 0.0), bell], low);
        rig.load();
        assert_eq!(rig.play(1.5), 0.625);
        assert_eq!(rig.play(1.0), 0.125, "the sound is over");
        assert_eq!(rig.heard(), [("music", "low.wav")]);
        // The game is paused, then its sound is off.
        rig.audio.channels(|c| c.hold(true));
        assert_eq!(rig.play(0.5), 0.0);
        rig.audio.channels(|c| c.hold(false));
        rig.sound.tick(&mut rig.audio, &rig.volumes, true, true);
        assert_eq!(rig.play(0.5), 0.0);
        // The scene's own sounds may stop and be off; the story's play.
        rig.audio.stop_all();
        rig.audio.set_enabled(false);
        rig.sound.tick(&mut rig.audio, &rig.volumes, false, true);
        assert_eq!(rig.play(0.5), 0.125);
    }

    #[test]
    fn only_files_of_the_project_are_read() {
        let rig = Rig::new("inside");
        let outside = rig.root.with_extension("outside.wav");
        std::fs::copy(rig.root.join("low.wav"), &outside).unwrap();
        let up = format!("../{}", outside.file_name().unwrap().to_string_lossy());
        let mut wrong = vec![up, outside.to_string_lossy().into_owned()];
        #[cfg(unix)]
        {
            std::os::unix::fs::symlink(&outside, rig.root.join("link.wav")).unwrap();
            wrong.push("link.wav".to_owned());
        }
        for file in wrong {
            let why = read(&rig.root, &file).err().unwrap();
            assert_eq!(why, format!("The sound '{file}' is not in the project."));
        }
        assert!(read(&rig.root, "./low.wav").is_ok());
        std::fs::remove_file(outside).unwrap();
    }

    #[test]
    fn a_sound_waits_for_its_scene_and_a_wrong_file_is_told_once() {
        let mut rig = Rig::new("wrong");
        let files = ["none.wav", "../low.wav", "song.mp3", "high.wav"];
        rig.apply(&[play("sound", &files, &[], 0.0)], &[]);
        for _ in 0..20 {
            rig.sound.tick(&mut rig.audio, &rig.volumes, false, false);
            std::thread::sleep(std::time::Duration::from_millis(2));
        }
        assert_eq!(rig.play_nothing(), 0.0);
        rig.sound.told.clear();
        rig.sound.files.clear();
        rig.apply(&[play("sound", &files, &[], 0.0)], &[]);
        let mut wrong = rig.load();
        wrong.sort();
        assert_eq!(
            wrong,
            [
                "The project has no sound file 'none.wav'.",
                "The sound '../low.wav' is not in the project.",
                "The sound song.mp3 can not be played: save it as Opus, Ogg Vorbis, MP3, FLAC or WAV.",
            ]
        );
        assert_eq!(rig.play(0.5), 0.5, "the one that is there plays");
        rig.apply(&[play("sound", &files, &[], 0.0)], &[]);
        assert!(rig.load().is_empty());
        rig.sound.settle(&mut rig.audio);
        rig.play(0.2);
        assert_eq!(rig.play(0.2), 0.0);
    }

    impl Rig {
        fn play_nothing(&mut self) -> f32 {
            let mut out = [0.0; 100];
            self.audio.render(&mut out, 1, 8000);
            out[99]
        }
    }
}
