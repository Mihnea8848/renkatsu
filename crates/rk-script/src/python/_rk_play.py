# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""How a game is read: skipping, going on by itself, what was said and
which lines were seen. The rules are Ren'Py's (display/core.py,
display/behavior.py, common/00action_other.rpy, MIT)."""

import re
import sys

import _rk_callbacks
import _rk_revertable
import _rk_screen
import _rk_style
import _rk_voice


def _context():
    return _rk_screen._context()


class Preferences(object):
    """`preferences`: how the player likes to read. They are the player's,
    so going back in the story leaves them alone."""

    def __init__(self):
        # Letters a second; 0 shows a line whole.
        self.text_cps = 0
        # Going on by itself, and how long that takes: seconds for 250
        # letters.
        self.afm_enable = False
        self.afm_time = 15
        self.skip_unseen = False
        self.skip_after_choices = False
        # Whether transitions show: 2 all of them, 0 none.
        self.transitions = 2
        self.fullscreen = False
        # Whether the text box may stay in sight between lines.
        self.show_empty_window = True
        # Going on by itself waits for the voice; a voice goes on through
        # the next line; it goes on in the game menu.
        self.wait_voice = True
        self.voice_sustain = False
        self.voice_after_game_menu = False
        # By mixer, from 0 to 1. "main" is over the others.
        self.volumes = {"main": 1.0, "music": 1.0, "sfx": 1.0, "voice": 1.0}
        self.mute = {}

    def get_volume(self, mixer):
        return self.volumes.get(mixer, 1.0)

    get_mixer = get_volume

    def set_volume(self, mixer, volume):
        self.volumes[mixer] = max(0.0, min(1.0, float(volume)))

    set_mixer = set_volume

    def get_mute(self, mixer):
        return self.mute.get(mixer, False)

    def set_mute(self, mixer, mute):
        self.mute[mixer] = bool(mute)

    def volume(self, mixer):
        """How loud a mixer plays."""
        return 0.0 if self.get_mute(mixer) or self.get_mute("main") else (
            self.get_volume(mixer) * self.get_volume("main"))


# What the player's choices are kept for. Going on by itself is on for one
# play only.
KEPT = ("text_cps", "afm_time", "skip_unseen", "skip_after_choices", "transitions", "fullscreen", "volumes", "mute",
        "wait_voice", "voice_sustain", "voice_after_game_menu",
        "show_empty_window")


def _values(preferences):
    """The kept preferences, with each mixer's on its own."""

    values = {}
    for name in KEPT:
        value = getattr(preferences, name)
        if isinstance(value, dict):
            values.update(((name, mixer), v) for mixer, v in value.items())
        else:
            values[name, None] = value
    return values


def keep_preferences(context):
    """What the player chose before goes over what the game starts with."""

    preferences = context.store.preferences
    context.first_preferences = _values(preferences)
    for name, mixer, value in context.store.persistent._preferences or ():
        if name not in KEPT:
            continue
        if mixer is not None:
            getattr(preferences, name)[mixer] = value
        else:
            setattr(preferences, name, value)


def save_preferences(context):
    """Keeps what differs from what the game starts with, so that a new
    version of the game may start with something else."""

    if context.first_preferences is None:
        return
    first = context.first_preferences
    changed = [(name, mixer, value) for (name, mixer), value in _values(context.store.preferences).items()
               if first.get((name, mixer), False if name == "mute" else None) != value]
    context.store.persistent._preferences = changed


# Seconds a skipped line shows, and what every line counts as on top of its
# own letters when the game goes on by itself.
SKIP_DELAY = 0.05
AFM_BONUS = 25
AFM_CHARACTERS = 250

NO_WAIT = re.compile(r"(?<!\{)\{nw(?:=([0-9.]+))?\}")


def begin(state):
    """A new statement runs: the one before it was read."""

    context = _context()
    if context.read is not None:
        seen_ever().add(context.read)
        context.read = None


def seen_ever():
    persistent = _context().store.persistent
    if not isinstance(persistent._seen_ever, set):
        persistent._seen_ever = set()
    return persistent._seen_ever


def begin_interaction(kind):
    context = _context()
    context.waits = kind
    context.acting = False
    context.seen = context.last_state[0] in seen_ever()


def end_interaction(read):
    """`read`: the player went on from it, not back."""

    context = _context()
    if read and not context.passing:
        context.read = context.last_state[0]
    context.menu = None
    context.loaded = False


def may_skip():
    """Whether what waits now may be skipped."""

    context = _context()
    store = context.store
    if store.__dict__.get("main_menu") or not store.__dict__.get("_skipping", True):
        return False
    if not getattr(store.config, "allow_skipping", True) or context.waits == "screen":
        return False
    if context.waits == "menu" and not store.preferences.skip_after_choices:
        return False
    return bool(context.seen or store.preferences.skip_unseen)


def advance(kind, text):
    """When the interaction goes on by itself: the seconds after its text
    shows whole, whether it is skipped, whether that stands in for the
    player's clicks, and the seconds of silence it wants after a voice, or
    None. None waits for the player."""

    context = _context()
    context.waits = kind
    preferences = context.store.preferences
    if _rk_screen.held():
        return None
    if context.skipping:
        if not may_skip():
            context.skipping = None
        elif kind != "menu":
            return (0.0 if context.skipping == "fast" else SKIP_DELAY, True, True, None)
    if kind == "say":
        no_wait = NO_WAIT.search(text)
        if no_wait:
            waits = _rk_voice.waits_for() if _rk_voice._config("nw_voice") else None
            return (float(no_wait.group(1) or 0), False, False, waits)
    if kind in ("say", "pause") and preferences.afm_enable and preferences.afm_time:
        letters = len(sys.modules["renpy"].filter_text_tags(text)) if text else 1
        seconds = (AFM_BONUS + letters) / float(AFM_CHARACTERS) * preferences.afm_time
        return (seconds, False, True, _rk_voice.waits_for())
    return None


def stop_skipping():
    """The player clicked. Whether that only stopped the skipping."""

    context = _context()
    was, context.skipping = context.skipping, None
    return bool(was)


# What was said.

class HistoryEntry(_rk_revertable.RevertableObject):
    """A line the `history` screen shows."""

    kind = "adv"
    who = None
    what = ""
    voice = None
    image_tag = None
    rollback_identifier = None


def _kept(value):
    return value is None or isinstance(value, (str, int, float, _rk_style.Color))


def add_history(who, what, who_args, what_args, image_tag, kind="adv"):
    store = _context().store
    length = getattr(store.config, "history_length", None)
    if not length:
        return
    entry = HistoryEntry()
    entry.kind = kind
    entry.who = who
    entry.what = what
    entry.who_args = _rk_revertable.RevertableDict({k: v for k, v in who_args.items() if _kept(v)})
    entry.what_args = _rk_revertable.RevertableDict({k: v for k, v in what_args.items() if _kept(v)})
    entry.image_tag = image_tag
    entry.voice = _rk_voice.info()
    _rk_callbacks.each("history_callbacks", entry)
    lines = store._history_list
    lines.append(entry)
    while len(lines) > length:
        lines.pop(0)
