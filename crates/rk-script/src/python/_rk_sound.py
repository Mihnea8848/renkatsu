# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The sound of a story: `renpy.music`, and `renpy.sound` for the sound
channel. What each call does is Ren'Py's (audio/music.py, audio/audio.py and
common/000statements.rpy, MIT); the host does the playing.

What loops, and each channel's volume, are kept in the stage as tuples, so
that rollback and saves keep them. A sound that plays once is not."""

import json
import os
import re
import sys
import time
import types

import _rk_host

EXTENSIONS = (".opus", ".ogg", ".mp3", ".mp2", ".flac", ".wav")

# Where sounds are: the project's own folder, and `audio`, where a game made
# with Ren'Py has them.
FOLDERS = ("Sounds", "audio")

CONFIG = {
    "fadeout_audio": 0.016, "context_fadein_music": 0.0, "context_fadeout_music": 0.0, "main_menu_music": None,
    "main_menu_music_fadein": 0.0, "game_menu_music": None, "default_sound_loop": None, "tight_loop_default": True,
    "skip_sounds": False, "play_channel": "audio", "audio_filename_callback": None, "has_sound": True,
    "has_music": True, "has_voice": True, "audio_directories": FOLDERS,
}


def _renpy():
    return sys.modules["renpy"]


def _context():
    return _renpy()._context()


def _config(name):
    return getattr(_context().store.config, name, CONFIG.get(name))


class Channel(object):

    def __init__(self, name, mixer, loop, tight=False, file_prefix="", file_suffix="", synchro_start=None):
        self.name = name
        self.mixer = mixer
        self.loop = loop
        self.tight = tight
        self.file_prefix = file_prefix
        self.file_suffix = file_suffix
        self.synchro_start = synchro_start


class Kept(tuple):
    """What the stage keeps of a channel: (names, gain, tight, volume, pan,
    paused)."""

    __slots__ = ()
    names = property(lambda self: self[0])
    gain = property(lambda self: self[1])
    tight = property(lambda self: self[2])
    volume = property(lambda self: self[3])
    pan = property(lambda self: self[4])
    paused = property(lambda self: self[5])


NOTHING = ((), 1.0, False, 1.0, 0.0, False)


def begin(context):
    """The channels every story has."""

    context.channels = channels = {}
    for number in range(8):
        mixer = "voice" if number == 2 else "sfx" if number < 3 else "music"
        name = {0: "sound", 2: "voice", 7: "music"}.get(number, str(number))
        channels[number] = channels[name] = Channel(name, mixer, None if number >= 3 else False)
    # Channel to (name, seconds into it, its length, when that was), as the
    # host told it last, with what was asked for since.
    context.heard = {}
    # The channels something was queued on since the last interaction.
    context.queued = set()
    context.sound_files = {}
    sys.modules["_rk_voice"].begin(context)


def fill(config):
    """What `config` begins with."""

    config.__dict__.update(CONFIG)
    config.audio_directories = _renpy()._rk_revertable.RevertableList(CONFIG["audio_directories"])
    config.main_menu_stop_channels = _renpy()._rk_revertable.RevertableList(["sound", "voice"])
    config.auto_channels = {"audio": ("sfx", "", "")}


def name_files(audio):
    """A sound of the project's sound folder is a name in `audio`."""

    root = _context().root
    for folder in _folders() if root else ():
        for path, _, files in sorted(os.walk(os.path.join(root, folder))):
            for file in sorted(files):
                base, extension = os.path.splitext(file)
                if extension.lower() in EXTENSIONS:
                    relative = os.path.relpath(os.path.join(path, file), root).replace(os.sep, "/")
                    audio.__dict__.setdefault(base.lower(), relative)


# Channels.

def _starting():
    return _context().starting


def register_channel(name, mixer=None, loop=None, stop_on_mute=True, tight=False, file_prefix="", file_suffix="",
                     buffer_queue=True, movie=False, framedrop=True, force=False, synchro_start=None):
    """Adds a channel to play sounds on, from init code."""

    if not (force or _starting()):
        raise Exception("A channel can only be registered by init code.")
    _context().channels[name] = Channel(str(name), mixer or "sfx", loop, tight, file_prefix, file_suffix,
                                        synchro_start)


def alias_channel(name, newname):
    if not _starting():
        raise Exception("A channel can only be given another name by init code.")
    _context().channels[newname] = get_channel(name)


def get_channel(name):
    context = _context()
    channel = context.channels.get(name)
    if channel is not None:
        return channel
    auto = _config("auto_channels")
    if name in auto:
        number = 0
        while True:
            channel = get_channel("%s %d" % (name, number))
            # One is enough while the game skips.
            if channel.name not in context.heard or context.skipping:
                return channel
            number += 1
    base = name.split()[0] if isinstance(name, str) and " " in name else None
    if base in auto:
        mixer, prefix, suffix = auto[base]
        channel = context.channels[name] = Channel(name, mixer, False, False, prefix, suffix)
        return channel
    known = [c for c in list(context.channels) + list(auto)
             if isinstance(c, str) and " " not in c and not c.isdigit()]
    raise Exception("There is no sound channel %r. There are: %s." % (name, ", ".join(dict.fromkeys(known))))


def channel_defined(channel):
    try:
        get_channel(channel)
        return True
    except Exception:
        return False


def set_music(channel, flag, default=False):
    channel = get_channel(channel)
    if not default or channel.loop is None:
        channel.loop = bool(flag)


def is_music(channel):
    """Whether what plays on the channel loops, unless it says otherwise."""
    return get_channel(channel).loop is not False


def set_mixer(channel, mixer, default=False):
    if not default:
        get_channel(channel).mixer = mixer


def get_all_mixers():
    mixers = [c.mixer for c in _context().channels.values()]
    return list(dict.fromkeys(["music", "sfx", "voice"] + mixers))


# Files.

def _folders():
    """The folders of sounds, from the project's. A story's own folder may
    have them too."""

    return [start + folder.strip("/") for folder in _config("audio_directories") for start in ("", "Story/")]


def find(name):
    """The file of a sound, from the project's folder, or None. As in
    Ren'Py, it may leave out the sounds' folder, and large and small letters
    are the same."""

    context = _context()
    if name in context.sound_files:
        return context.sound_files[name]
    found = None
    for folder in ["", "Story"] + _folders():
        found = found or _look(context.root, "/".join(p for p in (folder, name) if p))
    context.sound_files[name] = found
    return found


def _look(root, name):
    if root is None:
        return None
    # Windows opens a file whatever its capitals are, so asking whether it
    # is there would not give the name it has.
    at, parts = root, []
    for part in name.split("/"):
        try:
            there = os.listdir(at)
        except OSError:
            return None
        same = part if part in there or part in (".", "..") else next(
            (f for f in sorted(there) if f.lower() == part.lower()), None)
        if same is None:
            return None
        parts.append(same)
        at = os.path.join(at, same)
    return "/".join(parts) if os.path.isfile(at) else None


def _split(channel, name):
    """The file of a name such as `<from 2 to 8>theme.ogg`, and the words
    before it."""

    if not isinstance(name, str):
        raise TypeError("A sound is given by its file name, not %r." % (name,))
    words = {}
    match = re.match(r"<(.*)>(.*)", name)
    file = match.group(2) if match else name
    spec = match.group(1).split() if match else []
    while spec:
        word = spec.pop(0)
        if word not in ("from", "to", "loop", "silence", "volume", "sync"):
            raise Exception("The sound %r has %r before its name. There can be: from, to, loop, volume, sync and "
                            "silence." % (name, word))
        if not spec:
            raise Exception("The sound %r has nothing after %r." % (name, word))
        value = spec.pop(0)
        if word == "sync":
            words[word] = get_channel(value).name
            continue
        try:
            words[word] = float(value)
        except ValueError:
            raise Exception("The sound %r has %r after %r, which takes a number." % (name, value, word)) from None
    return channel.file_prefix + file + channel.file_suffix, words


def track(channel, name, gain):
    """A sound for the host (crate::sound::Track)."""

    file, words = _split(channel, name)
    out = {"name": name, "from": words.get("from", 0.0), "volume": gain * words.get("volume", 1.0)}
    if "to" in words:
        out["to"] = words["to"]
    if "loop" in words:
        out["again"] = words["loop"]
    if "sync" in words:
        out["sync"] = words["sync"]
    if "silence" in words:
        out["to"] = words["silence"]
    else:
        # The host tells of a file that is not there.
        out["file"] = find(file) or file
    return out


def playable(filename, channel="music"):
    """Whether the project has this sound."""
    file, words = _split(get_channel(channel), filename)
    return "silence" in words or find(file) is not None


# What the stage keeps.

def _stage():
    return _context().store._stage.sound


def _kept(channel):
    return Kept(_stage().get(channel.name, NOTHING))


def _keep(channel, **changes):
    old = _kept(channel)
    new = tuple(changes.get(k, getattr(old, k)) for k in ("names", "gain", "tight", "volume", "pan", "paused"))
    if new == tuple(old):
        return
    if new == NOTHING:
        _stage().pop(channel.name, None)
    else:
        _stage()[channel.name] = new


def snapshot(context):
    """What loops, for the host (crate::sound::Sounds)."""

    kept = dict(context.store._stage.sound)
    fade_in = _config("context_fadein_music")
    # A menu's own music plays in place of the game's, which comes back
    # with the game.
    own = None
    if context.store.__dict__.get("main_menu"):
        own = _config("main_menu_music")
        fade_in = _config("main_menu_music_fadein")
    if context.menu is not None:
        own = _config("game_menu_music") or own
    if own:
        names = (own,) if isinstance(own, str) else tuple(own)
        old = Kept(kept.get("music", NOTHING))
        kept["music"] = (names, 1.0, True, old.volume, old.pan, False)
    channels = {}
    for name, value in kept.items():
        value = Kept(value)
        channel = get_channel(name) if channel_defined(name) else Channel(name, "sfx", False)
        channels[name] = {
            "mixer": channel.mixer, "looped": [track(channel, n, value.gain) for n in value.names],
            "tight": bool(value.tight), "volume": value.volume, "pan": value.pan, "paused": value.paused,
        }
    return {"channels": channels, "speaker": context.store._voice.speaker, "fade_in": float(fade_in or 0),
            "fade_out": float(max(_config("context_fadeout_music") or 0, _config("fadeout_audio") or 0))}


def interacts(context):
    """An interaction begins."""
    context.queued.clear()


def heard(json_text):
    """What plays, as the host hears it."""

    now = time.monotonic()
    context = _context()
    context.heard = {h["channel"]: (h["name"], h["at"], h["length"], now) for h in json.loads(json_text)}
    sys.modules["_rk_voice"].heard(context)


def _send(channel, does, **values):
    _rk_host.sound(json.dumps(dict(values, channel=channel.name, mixer=channel.mixer, does=does)))


def _next(channel, names, loop, fadein, tight, together, gain):
    tracks = [track(channel, n, gain) for n in names]
    return {"tracks": tracks, "again": tracks if loop else [], "fade_in": float(fadein or 0), "tight": bool(tight),
            "together": bool(together)}


def _names(filenames):
    if isinstance(filenames, (list, tuple)):
        return tuple(filenames)
    return (filenames,)


def _skipped(channel, loop):
    """Whether a sound is left out, as the game rushes past it."""
    context = _context()
    return not loop and (context.passing or bool(_config("skip_sounds") and context.skipping))


# renpy.music.

def play(filenames, channel="music", loop=None, fadeout=None, synchro_start=None, fadein=0, tight=None,
         if_changed=False, relative_volume=1.0):
    """Stops what plays on a channel and plays a sound file, or a list of
    them one after the other."""

    if _starting():
        raise Exception("Sounds can not be played by init code.")
    if filenames is None:
        return
    context = _context()
    names = _names(filenames)
    c = get_channel(channel)
    old = _kept(c)
    if old.paused:
        fadeout = 0
    if loop is None:
        loop = c.loop is not False
    if tight is None:
        tight = c.tight or bool(loop and _config("tight_loop_default"))
    if fadeout is None:
        fadeout = _config("fadeout_audio")
    if synchro_start is None:
        synchro_start = c.loop is not False if c.synchro_start is None else c.synchro_start
    gain = float(relative_volume)
    new = _next(c, names, loop, fadein, tight, synchro_start, gain)
    # Going back over the statement does not start its music over either.
    back = loop and context.log.in_rollback()
    if (if_changed or back) and get_playing(c.name) in names:
        # It goes on. Only what follows changes.
        new["fade_in"] = 0.0
        if old.names == names:
            new["tracks"] = []
        _send(c, "queue", clear=True, **new)
    elif _skipped(c, loop):
        _send(c, "stop", fade_out=float(fadeout or 0))
        context.heard.pop(c.name, None)
    else:
        _send(c, "play", fade_out=float(fadeout or 0), **new)
        context.queued.add(c.name)
        if names:
            context.heard[c.name] = (names[0], 0.0, 0.0, time.monotonic())
    _keep(c, names=names if loop else (), gain=gain if loop else 1.0, tight=bool(loop and tight), paused=False)


def queue(filenames, channel="music", loop=None, clear_queue=True, fadein=0, tight=None, relative_volume=1.0):
    """Plays a sound file, or a list of them, after what plays on a
    channel."""

    if _starting():
        raise Exception("Sounds can not be played by init code.")
    if filenames is None:
        filenames, loop = (), False
    context = _context()
    names = _names(filenames)
    c = get_channel(channel)
    if context.skipping == "fast":
        stop(c.name)
    if loop is None:
        loop = c.loop is not False
    if tight is None:
        tight = c.tight or bool(loop and _config("tight_loop_default"))
    gain = float(relative_volume)
    # What the same moment of the story queued stays.
    clear = bool(clear_queue) and c.name not in context.queued
    left_out = () if _skipped(c, loop) else names
    _send(c, "queue", clear=clear, **_next(c, left_out, loop, fadein, tight, False, gain))
    if left_out:
        context.queued.add(c.name)
        context.heard.setdefault(c.name, (names[0], 0.0, 0.0, time.monotonic()))
    _keep(c, names=names if loop else (), gain=gain if loop else 1.0, tight=bool(loop and tight), paused=False)


def stop(channel="music", fadeout=None):
    """Stops what plays on a channel, and what is queued there."""

    if _starting():
        return
    context = _context()
    auto = _config("auto_channels")
    # `stop audio` means all that plays there.
    if channel in auto and channel not in context.channels:
        for name in [n for n in context.heard if n.split()[0] == channel]:
            stop(name, fadeout)
        return
    c = get_channel(channel)
    if _kept(c).paused:
        fadeout = 0
    if fadeout is None:
        fadeout = _config("fadeout_audio")
    _send(c, "stop", fade_out=float(fadeout or 0))
    context.heard.pop(c.name, None)
    context.queued.discard(c.name)
    _keep(c, names=(), gain=1.0, tight=False, paused=False)


def _playing(channel):
    return _context().heard.get(get_channel(channel).name)


def get_playing(channel="music"):
    """The file that plays on a channel, or None."""
    playing = _playing(channel)
    return None if playing is None else playing[0]


def is_playing(channel="music"):
    return _playing(channel) is not None


def get_pos(channel="music"):
    """Seconds into the file that plays, or None."""

    playing = _playing(channel)
    if playing is None:
        return None
    _, at, length, when = playing
    if not _kept(get_channel(channel)).paused:
        at += time.monotonic() - when
    return min(at, length) if length else at


def get_duration(channel="music"):
    """How many seconds the file that plays lasts, 0.0 if that is not
    known yet."""
    playing = _playing(channel)
    return 0.0 if playing is None else playing[2]


def get_delay(time, channel="music"):
    """Seconds until the file that plays is at `time`, or None."""
    at = get_pos(channel)
    return None if at is None or at > time else time - at


def get_loop(channel="music"):
    """The files that loop on a channel, or None."""
    return list(_kept(get_channel(channel)).names) or None


def set_volume(volume, delay=0, channel="music"):
    """The channel's own volume, from 0 to 1, over `delay` seconds."""
    c = get_channel(channel)
    volume = max(0.0, float(volume))
    _send(c, "volume", volume=volume, over=float(delay or 0))
    _keep(c, volume=volume)


def set_pan(pan, delay, channel="music"):
    """Moves a channel to the left, -1, or to the right, 1."""
    c = get_channel(channel)
    pan = max(-1.0, min(1.0, float(pan)))
    _send(c, "pan", pan=pan, over=float(delay or 0))
    _keep(c, pan=pan)


def set_pause(value, channel="music"):
    """Holds what plays on a channel, or lets it go on."""
    _keep(get_channel(channel), paused=bool(value))


def get_pause(channel="music"):
    return _kept(get_channel(channel)).paused


def pump():
    """Ren'Py's way to let music begin at once, which it does here."""


def _not_yet(name):
    def later(*args, **kwargs):
        _renpy()._tell_once("renpy.music.%s() does nothing yet." % name)
    return later


set_queue_empty_callback = _not_yet("set_queue_empty_callback")
set_audio_filter = _not_yet("set_audio_filter")


# renpy.sound: the same, for the channel `sound`.

def _on_sound(function):
    def call(*args, **kwargs):
        if len(args) < _PLACE[function.__name__]:
            kwargs.setdefault("channel", "sound")
        return function(*args, **kwargs)
    call.__name__ = function.__name__
    call.__doc__ = function.__doc__
    return call


# Where `channel` is among the arguments, counted from 1.
_PLACE = {"play": 2, "queue": 2, "stop": 1, "is_playing": 1, "get_playing": 1, "get_pos": 1, "get_duration": 1,
          "get_loop": 1, "set_volume": 3, "set_pan": 3, "set_pause": 2, "get_pause": 1}

sound = types.SimpleNamespace(
    register_channel=register_channel, alias_channel=alias_channel, channel_defined=channel_defined,
    set_mixer=set_mixer, set_queue_empty_callback=set_queue_empty_callback,
    **{name: _on_sound(globals()[name]) for name in _PLACE})


def play_once(filename, channel=None, **kwargs):
    """`renpy.play`: a sound of the interface."""
    if filename is not None:
        kwargs.setdefault("loop", False)
        play(filename, channel=channel or _config("play_channel"), **kwargs)


def statement(name, fields):
    """`play`, `queue` and `stop`. The channel follows the word, or is
    given by the clause `channel`."""

    verb, _, on = name.partition(" ")
    channel = fields.get("channel") or on or "music"
    if verb == "stop":
        return stop(channel, fadeout=fields["fadeout"])
    loop = fields["loop"]
    if on == "sound" and loop is None:
        loop = _config("default_sound_loop")
    volume = fields["volume"]
    words = {"channel": channel, "loop": loop, "fadein": fields["fadein"],
             "relative_volume": 1.0 if volume is None else volume}
    if verb == "queue":
        return queue(fields["file"], **words)
    play(fields["file"], fadeout=fields["fadeout"], if_changed=fields["if_changed"], **words)
