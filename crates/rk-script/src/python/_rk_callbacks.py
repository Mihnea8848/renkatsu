# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The functions of a story that are told what happens in the game: the
lists of Ren'Py's `config` and a Character's `callback`. What each is given,
and when, is Ren'Py's (common/00start.rpy, ast.py, character.py, MIT)."""

import re
import sys

import _rk_revertable

LISTS = (
    "start_callbacks", "after_load_callbacks", "before_load_callbacks", "save_callbacks", "save_json_callbacks",
    "after_default_callbacks", "quit_callbacks", "at_exit_callbacks", "label_callbacks", "scene_callbacks",
    "statement_callbacks", "python_callbacks", "start_interact_callbacks", "interact_callbacks",
    "all_character_callbacks", "history_callbacks", "nointeract_callbacks", "clock_callbacks",
)
ONES = (
    "label_callback", "character_callback", "say_arguments_callback", "menu_arguments_callback",
    "say_menu_text_filter", "voice_tag_callback", "with_callback",
)

# What a story may fill as in Ren'Py, though nothing calls it yet.
LATER_LISTS = (
    "periodic_callbacks", "say_sustain_callbacks", "fast_skipping_callbacks",
)
LATER = (
    "periodic_callback", "context_callback", "autosave_callback",
    "missing_label_callback",
)


def _context():
    return sys.modules["renpy"]._context()


def fill(config):
    """What `config` begins with."""

    for name in LISTS + LATER_LISTS:
        setattr(config, name, _rk_revertable.RevertableList())
    for name in ONES + LATER:
        setattr(config, name, None)


def unheard():
    """Says which of the functions the story gave are not called yet."""

    config = _context().store.config
    for name in LATER_LISTS + LATER:
        if getattr(config, name, None):
            print("config.%s does nothing yet." % name, file=sys.stderr)


def one(name):
    """The function `config` has under a name, or None."""

    return getattr(_context().store.config, name, None)


def each(name, *args):
    """Calls the functions of a list of `config`."""

    # One may take itself out of the list.
    for callback in tuple(one(name) or ()):
        callback(*args)


def label(name, abnormal):
    """The story reached a label. `abnormal`: it did not come from the line
    above."""

    given = one("label_callback")
    for callback in tuple(given) if isinstance(given, (list, tuple)) else (given,):
        if callback is not None:
            callback(name, abnormal)
    each("label_callbacks", name, abnormal)


def interact(again):
    """The game is about to wait for the player."""

    if not again:
        sys.modules["_rk_sound"].interacts(_context())
    sys.modules["_rk_voice"].in_menu(_context())
    if sys.modules["_rk_screen"].held():
        return
    if not again:
        # A voice waits for its line past a transition.
        if _context().waits != "with":
            sys.modules["_rk_voice"].interacts(_context())
        each("start_interact_callbacks")
    each("interact_callbacks")


def quitting():
    """The player quits. An error here does not keep the game open."""

    import traceback

    for name in ("at_exit_callbacks", "quit_callbacks"):
        for callback in tuple(one(name) or ()):
            try:
                callback()
            except Exception:
                traceback.print_exc()


# A line, as it is said.

TAG = re.compile(r"\{\{|\{(/?[^{}=]*)(?:=([^{}]*))?\}")


def parts(what):
    """The parts a line appears in: where each starts and ends, and the
    seconds it waits there, or None for a click. `{w}` and `{p}` end one,
    and what is before `{fast}` is none."""

    out = []
    start = 0
    last = None
    for tag in TAG.finditer(what):
        name, value = tag.group(1), tag.group(2)
        try:
            seconds = float(value) if value is not None else None
        except ValueError:
            seconds = None
        if name in ("w", "p"):
            out.append((start, tag.start(), seconds))
            start = tag.start()
        elif name == "nw":
            last = seconds or 0
        elif name == "fast":
            del out[:]
            start, last = tag.start(), None
    out.append((start, len(what), last))
    return out


class Line(object):
    """A line being said, for the functions that are told of it."""

    def __init__(self, callbacks, given, kind, interact, what):
        self.callbacks = callbacks
        self.given = given
        self.kind = kind
        self.interact = interact
        self.what = what
        self.parts = parts(what)
        # The part that appears, and whether all of it is there.
        self.part = 0
        self.whole = False

    def tell(self, event, part=None):
        values = {"type": self.kind, "interact": self.interact, "what": self.what}
        if part is not None:
            values["start"], values["end"], delay = self.parts[part]
            if delay is not None:
                values["delay"] = delay
            values["last_segment"] = part == len(self.parts) - 1
        values["please_ignore_unknown_keyword_arguments"] = None
        values.update(self.given)
        for callback in self.callbacks:
            callback(event, **values)

    def shown(self, part, whole):
        """The line shows up to here."""

        part = min(part, len(self.parts) - 1)
        while (self.part, self.whole) < (part, whole):
            if not self.whole:
                self.whole = True
                self.tell("slow_done", self.part)
            else:
                self.part += 1
                self.whole = False
                self.tell("show", self.part)
                self.tell("show_done", self.part)

    def over(self):
        """The player went on from it."""

        self.shown(len(self.parts) - 1, True)
        self.tell("end")


def line(properties, interact, what):
    """The line about to be said, or None if nothing is told of it."""

    callback = properties.get("callback")
    if callback is None:
        callback = one("character_callback")
    if callback is None:
        callbacks = []
    else:
        callbacks = list(callback) if isinstance(callback, (list, tuple)) else [callback]
    callbacks = list(one("all_character_callbacks") or ()) + callbacks
    if not callbacks:
        return None
    given = {k[3:]: v for k, v in properties.items() if k.startswith("cb_")}
    return Line(callbacks, given, properties.get("type", "say"), interact, what)


def follows():
    """Whether the story wants to hear how its line appears."""

    said = _context().line
    return said is not None and said.interact


def shown(part, whole):
    said = _context().line
    if said is not None:
        said.shown(part, whole)
