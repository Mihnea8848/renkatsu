# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""Voices: the sound a line is said with. The rules are Ren'Py's
(common/00voice.rpy, MIT). A voice starts with the line after it, and the
next line ends it. What the host needs besides the sound is whose mouth
moves with it (crate::sound::Sounds)."""

import sys

import _rk_callbacks
import _rk_host
import _rk_revertable
import _rk_sound
import _rk_ui


CONFIG = {"voice_filename_format": "{filename}", "auto_voice": None, "afm_voice_delay": 0.5, "nw_voice": True}


def _context():
    return _rk_sound._context()


def _store():
    return _context().store


def _config(name):
    return getattr(_store().config, name, CONFIG.get(name))


def fill(config):
    """What `config` begins with."""

    config.__dict__.update(CONFIG)
    config.voice_callbacks = _rk_revertable.RevertableList()


class _Voice(_rk_revertable.RevertableObject):
    """What the story asked for, which going back gives back."""

    # For the next interaction: the file, its voice tag, whether what
    # plays goes on (True, or "preference" where the player wants that),
    # and the actor who says it.
    play = None
    tag = None
    sustain = False
    actor = None
    # The line the voice that plays belongs to, what is known of it, and
    # the actor whose mouth moves with it.
    line = None
    info = None
    speaker = None


def _voice():
    d = _store().__dict__
    if "_voice" not in d:
        # A save from before there were voices.
        d["_voice"] = _Voice()
    return d["_voice"]


def _line_ids():
    """The names of the line that is said, for `config.auto_voice`: the
    one Ren'Py gives it, and another it may go by."""

    return [i for i in _rk_host.line_ids() if i is not None]


def _muted():
    persistent = _store().persistent
    if persistent._voice_mute is None:
        persistent._voice_mute = set()
    return persistent._voice_mute


def _volumes():
    persistent = _store().persistent
    if persistent._character_volume is None:
        persistent._character_volume = {}
    return persistent._character_volume


class VoiceInfo(_rk_revertable.RevertableObject):
    """What is known of a line's voice: `filename`, the `auto_filename`
    that was looked for, its `tag`, and `sustain` where it began with a
    line before."""

    def __init__(self):
        voice = _voice()
        self.filename = voice.play
        self.sustain = voice.sustain
        self.tag = voice.tag
        self.auto_filename = None
        ids = _line_ids()
        self.tlid = ids[0] if ids else None
        auto = _config("auto_voice")
        if not self.filename and auto:
            for line in ids:
                name = auto.format(id=line) if isinstance(auto, str) else auto(line)
                if self.auto_filename is None:
                    self.auto_filename = name
                if name and _rk_sound.playable(name, "voice"):
                    if voice.line == line:
                        self.sustain = True
                    else:
                        self.filename = name
                    break
        if self.filename:
            self.sustain = False
        elif self.sustain and self.sustain != "preference":
            self.filename = _store()._last_voice_play


def info():
    """`_get_voice_info()`: the voice of the line that is said."""

    now = VoiceInfo()
    known = _voice().info
    return known if known is not None and now.tlid is not None and known.tlid == now.tlid else now


def _tell(event):
    playing = _context().voice_playing
    if playing is not None:
        for callback in tuple(_config("voice_callbacks") or ()):
            callback(event, playing)


def _ended():
    _tell("stop")
    _context().voice_playing = None


def _stop():
    if _rk_sound.get_playing("voice") is not None:
        _rk_sound.stop("voice")
    _voice().speaker = None
    _ended()


def said(tag, actor, what):
    """A character says a line: `tag` is the voice tag, `actor` who they
    are on stage."""

    voice = _voice()
    if "{fast}" in what:
        # The line goes on, and so does its voice.
        voice.sustain = voice.sustain or True
    voice.actor = actor
    if voice.tag in _context().actors:
        voice.actor = voice.tag
    change = _rk_callbacks.one("voice_tag_callback")
    if change is not None:
        change(tag)
    elif voice.tag is None:
        voice.tag = tag


def not_waited(context):
    """The line that was said does not wait for the player."""

    if context.passing:
        _asked_nothing(_voice())
        return
    interacts(context)
    # What the player answers comes next, under the same voice.
    _voice().sustain = True


def passed(context):
    """The story ran past the line, on its way to where it starts."""

    if context.passing:
        _asked_nothing(_voice())


def _asked_nothing(voice):
    voice.play = None
    voice.tag = None
    voice.sustain = False
    voice.actor = None


def interacts(context):
    """An interaction begins: the voice for it starts, or the one before
    ends."""

    if not _config("has_voice"):
        return
    voice = _voice()
    store = context.store
    if voice.play:
        voice.sustain = False
    elif store.preferences.voice_sustain and not voice.sustain:
        voice.sustain = "preference"
    now = VoiceInfo()
    if not voice.sustain:
        voice.info = now
    play = None if now.sustain else now.filename
    volume = _volumes().get(voice.tag, 1.0)
    skipped = context.skipping and sys.modules["_rk_play"].may_skip()
    if not volume or voice.tag in _muted():
        _stop()
        store._last_voice_play = play
    elif play:
        if skipped:
            _stop()
        else:
            _rk_sound.play(play, "voice", synchro_start=False, relative_volume=volume)
            _ended()
            context.voice_playing = now
            _tell("play")
            voice.speaker = voice.actor
        store._last_voice_play = play
    elif not now.sustain:
        _stop()
        store._last_voice_play = None
    elif skipped:
        _stop()
    voice.line = now.tlid
    _asked_nothing(voice)


def in_menu(context):
    """The game menu opens, or shows another screen."""

    screens = None if context.menu is None else tuple(s.name for s in context.menu)
    was, context.voice_menu = context.voice_menu, screens
    if screens and screens != was and not context.store.preferences.voice_after_game_menu:
        _stop()


def heard(context):
    """The host told what plays."""

    if context.voice_playing is not None and "voice" not in context.heard:
        _ended()


def begin(context):
    # What is known of the voice that plays, and the screens of the game
    # menu when it was last seen open.
    context.voice_playing = None
    context.voice_menu = None


def waits_for():
    """The seconds of silence after a voice before the game goes on by
    itself, or None where the player does not want it to wait."""

    if not _config("has_voice") or not _store().preferences.wait_voice:
        return None
    return float(_config("afm_voice_delay") or 0)


# What the store has.

def voice(filename, tag=None):
    """Plays a file with the next line. `tag`: whose voice it is, if not
    that of who says the line."""

    if not _config("has_voice"):
        return
    asked = _voice()
    asked.play = _config("voice_filename_format").format(filename=filename)
    asked.tag = tag


def voice_sustain(ignored="", **kwargs):
    """The voice that plays goes on through the next line."""

    if _config("has_voice"):
        _voice().sustain = True


def voice_replay():
    """Plays the voice of this line again."""

    last = _store()._last_voice_play
    if last is not None:
        _rk_sound.play(last, "voice")


def voice_can_replay():
    return _store()._last_voice_play is not None


class _MutePlace(object):
    """Whether a voice tag is silent."""

    def __init__(self, tag):
        self.tag = tag

    def get(self):
        return self.tag in _muted()

    def set(self, value):
        (_muted().add if value else _muted().discard)(self.tag)


class _VolumePlace(object):
    """How loud a voice tag is."""

    def __init__(self, tag):
        self.tag = tag

    def get(self):
        return _volumes().get(self.tag, 1.0)

    def set(self, value):
        _volumes()[self.tag] = max(0.0, min(1.0, float(value)))


def SetVoiceMute(voice_tag, mute):
    return _rk_ui._Set(_MutePlace(voice_tag), bool(mute))


def ToggleVoiceMute(voice_tag, invert=False):
    toggle = _rk_ui._Toggle(_MutePlace(voice_tag))
    return _rk_ui.InvertSelected(toggle) if invert else toggle


def SetCharacterVolume(voice_tag, volume=None):
    place = _VolumePlace(voice_tag)
    if volume is None:
        return _rk_ui._PlaceValue(place, 1.0, style="slider")
    return _rk_ui._Set(place, volume)


def GetCharacterVolume(voice_tag):
    return _VolumePlace(voice_tag).get()


class PlayCharacterVoice(_rk_ui.Action):
    """Plays a file as loud as a voice tag is, for the player to hear."""

    def __init__(self, voice_tag, sample, selected=False):
        self.voice_tag = voice_tag
        self.sample = sample
        self.selected = selected

    def __call__(self):
        if self.voice_tag in _muted():
            return
        _ended()
        _rk_sound.play(self.sample, "voice", relative_volume=GetCharacterVolume(self.voice_tag))

    def get_selected(self):
        return bool(self.selected) and _rk_sound.get_playing("voice") == self.sample


class VoiceReplay(_rk_ui.Action):
    """Plays the voice of this line again."""

    def __call__(self):
        voice_replay()

    def get_sensitive(self):
        return voice_can_replay()


STORE_NAMES = {
    "voice": voice, "voice_sustain": voice_sustain, "voice_replay": voice_replay,
    "voice_can_replay": voice_can_replay, "SetVoiceMute": SetVoiceMute, "ToggleVoiceMute": ToggleVoiceMute,
    "SetCharacterVolume": SetCharacterVolume, "GetCharacterVolume": GetCharacterVolume,
    "PlayCharacterVoice": PlayCharacterVoice, "VoiceReplay": VoiceReplay, "VoiceInfo": VoiceInfo,
    "_get_voice_info": info, "_last_voice_play": None,
}
