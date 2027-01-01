# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""Transitions: how one picture changes into the next, with the names, the
arguments and the rules of Ren'Py's (display/transition.py, display/core.py
and common/00definitions.rpy, MIT).

A transition called with an old and a new picture gives one that is
applied: it holds what the host draws, a tree (crate::transition::Change)
whose leaves are the old and the new picture."""

import json
import math
import sys
import time
import types

import _rk_atl
import _rk_host
import _rk_pictures
import _rk_window
import _rk_ui

# A transition inside a transition, at most.
DEEPEST = 12


def _renpy():
    return sys.modules["renpy"]


def _context():
    return _renpy()._context()


class _Leaf(object):
    """The old or the new picture."""

    delay = 0.0

    def __init__(self, does):
        self.does = does

    def tree(self):
        return {"does": self.does}


OLD = _Leaf("old")
NEW = _Leaf("new")


def _number(name, value, least=0.0):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
        raise TypeError("%s of a transition is a number, not %r." % (name, value))
    if value < least:
        raise ValueError("%s of a transition is not less than %g." % (name, least))
    return float(value)


def _tree(picture, deep=0):
    """What a picture inside a transition is for the host."""

    if deep > DEEPEST:
        raise Exception("There are too many transitions inside each other.")
    if isinstance(picture, _Leaf):
        return picture.tree()
    if isinstance(picture, Transition):
        if picture.does is None:
            raise Exception("%r stands where a picture does." % (picture,))
        return picture.does(deep + 1)
    shown = _rk_ui.displayable(picture)
    if shown is None:
        return {"does": "color", "color": [0.0, 0.0, 0.0, 0.0]}
    if isinstance(shown, _rk_ui.Solid):
        return {"does": "color", "color": [c / 255.0 for c in shown._kind(None, "")[0]["color"]]}
    return dict(_file(shown), does="picture")


def _file(shown):
    """The file of a picture, and whether it repeats."""

    tile = isinstance(shown, _rk_ui.Frame) and shown.tile
    name = shown.image if isinstance(shown, _rk_ui.Frame) else getattr(shown, "filename", None)
    if isinstance(name, _rk_ui.Image):
        name = name.filename
    if isinstance(name, (list, tuple)):
        name = name[0]
    if not isinstance(name, str):
        raise TypeError("%r can not be shown in a transition: a picture file or a colour can." % (shown,))
    file = sys.modules["_rk_screen"].locate(name)
    if file is None and _context().root is not None:
        raise Exception("There is no picture %r." % name)
    return {"file": file or name, "tile": tile}


# The steps a time_warp is read at.
WARP_STEPS = 64


def _pace(time_warp):
    """A time_warp as the values it gives from 0 to 1; none for an even
    pace."""

    if time_warp is None:
        return []
    return [float(time_warp(i / WARP_STEPS)) for i in range(WARP_STEPS + 1)]


class Transition(object):
    """What `with` takes. Called with `old_widget` and `new_widget` it
    gives itself applied to them; its `delay` is its length then."""

    delay = 0.0
    does = None

    def __init__(self, *args, old_widget=None, new_widget=None, **kwargs):
        self.args = args
        self.kwargs = kwargs
        if old_widget is None and new_widget is None:
            # A wrong argument is told where the transition is made.
            self.delay = self.apply(OLD, NEW, *args, **kwargs)[0]
        else:
            self.delay, self.does = self.apply(old_widget, new_widget, *args, **kwargs)

    def __call__(self, *args, **kwargs):
        return type(self)(*(self.args + args), **dict(self.kwargs, **kwargs))

    def __repr__(self):
        said = [repr(a) for a in self.args] + ["%s=%r" % i for i in self.kwargs.items()]
        return "%s(%s)" % (type(self).__name__, ", ".join(said))

    def __eq__(self, other):
        return type(self) is type(other) and self.args == other.args and self.kwargs == other.kwargs

    __hash__ = object.__hash__

    def __getstate__(self):
        # Saves keep how it was made.
        return {"args": self.args, "kwargs": self.kwargs, "delay": self.delay}

    def apply(self, old, new):
        """Its length, and what gives its tree."""
        raise NotImplementedError


class Pause(Transition):
    """Only shows the new picture, for a while."""

    def apply(self, old, new, delay):
        delay = _number("The delay", delay)
        return delay, lambda deep: {"does": "rest", "seconds": delay, "of": _tree(new, deep)}


class Dissolve(Transition):
    def apply(self, old, new, time, alpha=False, time_warp=None, mipmap=None):
        time = _number("The time", time)
        pace = _pace(time_warp)
        return time, lambda deep: {"does": "dissolve", "seconds": time, "from": _tree(old, deep),
                                   "to": _tree(new, deep), "pace": pace}


class Pixellate(Transition):
    def apply(self, old, new, time, steps):
        time = _number("The time", time)
        steps = int(_number("The number of steps", steps, 1))
        return time, lambda deep: {"does": "pixellate", "seconds": time, "steps": steps, "from": _tree(old, deep),
                                   "to": _tree(new, deep)}


class _Pattern(object):
    """A pattern of Renkatsu's own that shapes a dissolve."""

    def __init__(self, name):
        self.name = name


class ImageDissolve(Transition):
    def apply(self, old, new, image, time, ramplen=8, ramptype="linear", ramp=None, reverse=False, alpha=False,
              time_warp=None, mipmap=None):
        time = _number("The time", time)
        ramplen = len(ramp) if ramp is not None else _number("ramplen", ramplen)
        pace = _pace(time_warp)

        def tree(deep):
            by = {"pattern": image.name} if isinstance(image, _Pattern) else _file(_rk_ui.displayable(image))
            return {"does": "shape", "seconds": time, "from": _tree(old, deep), "to": _tree(new, deep), "by": by,
                    "ramp": max(ramplen, 1.0), "reverse": bool(reverse), "pace": pace}

        return time, tree


def _numbers(name, values, count):
    if not isinstance(values, (list, tuple)) or len(values) != count:
        raise TypeError("%s of a transition is %d numbers, not %r." % (name, count, values))
    return [_number(name, v, -math.inf) for v in values]


WHOLE = [0.0, 0.0, 1.0, 1.0]
HERE = [0.0, 0.0]

# How each mode of CropMove begins and ends: the part of the picture on top
# (x, y, width, height) and where that is; and whether it is the new one.
CROPS = {
    "wiperight": ([0.0, 0.0, 0.0, 1.0], [0.0, 0.0], WHOLE, HERE, True),
    "wipeleft": ([1.0, 0.0, 0.0, 1.0], [1.0, 0.0], WHOLE, HERE, True),
    "wipedown": ([0.0, 0.0, 1.0, 0.0], [0.0, 0.0], WHOLE, HERE, True),
    "wipeup": ([0.0, 1.0, 1.0, 0.0], [0.0, 1.0], WHOLE, HERE, True),
    "slideright": ([1.0, 0.0, 0.0, 1.0], [0.0, 0.0], WHOLE, HERE, True),
    "slideleft": ([0.0, 0.0, 0.0, 1.0], [1.0, 0.0], WHOLE, HERE, True),
    "slideup": ([0.0, 0.0, 1.0, 0.0], [0.0, 1.0], WHOLE, HERE, True),
    "slidedown": ([0.0, 1.0, 1.0, 0.0], [0.0, 0.0], WHOLE, HERE, True),
    "slideawayleft": (WHOLE, HERE, [1.0, 0.0, 0.0, 1.0], [0.0, 0.0], False),
    "slideawayright": (WHOLE, HERE, [0.0, 0.0, 0.0, 1.0], [1.0, 0.0], False),
    "slideawaydown": (WHOLE, HERE, [0.0, 0.0, 1.0, 0.0], [0.0, 1.0], False),
    "slideawayup": (WHOLE, HERE, [0.0, 1.0, 1.0, 0.0], [0.0, 0.0], False),
    "irisout": ([0.5, 0.5, 0.0, 0.0], [0.5, 0.5], WHOLE, HERE, True),
    "irisin": (WHOLE, HERE, [0.5, 0.5, 0.0, 0.0], [0.5, 0.5], False),
}

# How the old picture leaves in each mode of PushMove, and how the new one
# comes: the modes of CropMove.
PUSHES = {
    "pushright": ("slideawayright", "slideright"), "pushleft": ("slideawayleft", "slideleft"),
    "pushup": ("slideawayup", "slideup"), "pushdown": ("slideawaydown", "slidedown"),
}


def _part(picture, crop, at, to_crop, to, deep):
    return {"of": _tree(picture, deep), "crop": [crop, to_crop], "at": [at, to]}


def _mode(modes, mode):
    if mode not in modes:
        raise ValueError("%r is not a way this transition moves: %s." % (mode, ", ".join(modes)))
    return modes[mode]


class CropMove(Transition):
    def apply(self, old, new, time, mode="slideright", startcrop=(0.0, 0.0, 0.0, 1.0), startpos=(0.0, 0.0),
              endcrop=(0.0, 0.0, 1.0, 1.0), endpos=(0.0, 0.0), topnew=True):
        time = _number("The time", time)
        if mode == "custom":
            moves = (_numbers("startcrop", startcrop, 4), _numbers("startpos", startpos, 2),
                     _numbers("endcrop", endcrop, 4), _numbers("endpos", endpos, 2), topnew)
        else:
            moves = _mode(CROPS, mode)
        crop, at, to_crop, to, topnew = moves
        top, under = (new, old) if topnew else (old, new)
        return time, lambda deep: {"does": "move", "seconds": time,
                                   "under": _part(under, WHOLE, HERE, WHOLE, HERE, deep),
                                   "over": _part(top, crop, at, to_crop, to, deep)}


class PushMove(Transition):
    def apply(self, old, new, time, mode="pushright"):
        time = _number("The time", time)
        leaves, comes = (CROPS[m] for m in _mode(PUSHES, mode))
        return time, lambda deep: {"does": "move", "seconds": time, "under": _part(old, *leaves[:4], deep),
                                   "over": _part(new, *comes[:4], deep)}


class Move(Transition):
    """The new picture moves over the screen, as when it shakes."""

    def apply(self, old, new, startpos, endpos, time, child=None, repeat=False, bounce=False, delay=None,
              anim_timebase=False, time_warp=None):
        period = _number("The time", time)
        start, end = _numbers("startpos", startpos, 2), _numbers("endpos", endpos, 2)
        # A fraction is a part of the screen, a whole number pixels.
        parts = [isinstance(v, float) for v in (*startpos[:2], *endpos[:2])]
        delay = period if delay is None else _number("The delay", delay)
        pace = _pace(time_warp)
        return delay, lambda deep: {"does": "shake", "seconds": delay, "of": _tree(new, deep), "start": start,
                                    "end": end, "parts": parts, "period": period, "bounce": bool(bounce),
                                    "repeat": bool(repeat), "pace": pace}


class MultipleTransition(Transition):
    """Transitions one after the other, with a picture between each."""

    def apply(self, old, new, args):
        if len(args) % 2 != 1 or len(args) < 3:
            raise Exception("MultipleTransition requires an odd number of items, and at least 3 items.")
        shown = [old if i is False else new if i is True else i for i in args[0::2]]
        parts = [_applied(t, a, b) for a, t, b in zip(shown, args[1::2], shown[1:])]
        return sum(_delay(p) for p in parts), lambda deep: {"does": "series", "parts": [
            _tree(p, deep) for p in parts]}


class Fade(Transition):
    def apply(self, old, new, out_time, hold_time, in_time, color=None, widget=None, alpha=False):
        between = _rk_ui.Solid(color) if color else widget if widget is not None else _rk_ui.Solid("#000")
        rests = [Pause(hold_time), between] if hold_time else []
        whole = MultipleTransition([False, Dissolve(out_time), between] + rests + [Dissolve(in_time), True],
                                   old_widget=old, new_widget=new)
        return whole.delay, whole.does


class ComposeTransition(Transition):
    """A transition between what two others make of the pictures."""

    def apply(self, old, new, trans, before=None, after=None):
        first = _applied(before, old, new) if before is not None else old
        then = _applied(after, old, new) if after is not None else new
        whole = _applied(trans, first, then)
        return _delay(whole), lambda deep: _tree(whole, deep)


class MoveTransition(Transition):
    """2D pictures move from where they were to where they are. The story
    moves them (_rk_pictures.look): the host only shows the new picture."""

    def apply(self, before, after, delay, enter=None, leave=None, old=False, layers=("master",), time_warp=None,
              enter_time_warp=None, leave_time_warp=None):
        delay = _number("The delay", delay)
        self.old = bool(old)
        self.layers = (layers,) if isinstance(layers, str) else tuple(layers)
        self.time_warp = time_warp
        self.enter = _way(enter, enter_time_warp)
        self.leave = _way(leave, leave_time_warp)
        return delay, lambda deep: {"does": "rest", "seconds": delay, "of": _tree(after, deep)}

    def __setstate__(self, state):
        self.__dict__.update(state)
        self.apply(OLD, NEW, *self.args, **self.kwargs)


def _way(transform, time_warp):
    Way = _rk_pictures.Way
    if transform is None or isinstance(transform, Way):
        return transform
    return Way(transform, time_warp=time_warp)


def OldMoveTransition(delay, old_widget=None, new_widget=None, factory=None, enter_factory=None, leave_factory=None,
                      old=False, layers=("master",)):
    """The earlier form, with functions for what comes and goes. Those of
    Ren'Py work: MoveIn, MoveOut and ZoomInOut."""

    for made in (factory, enter_factory, leave_factory):
        if made is not None and not isinstance(made, _rk_pictures.Way):
            raise Exception("%r can not move pictures: MoveIn, MoveOut and ZoomInOut can." % (made,))
    return MoveTransition(delay, enter=enter_factory, leave=leave_factory, old=old, layers=layers,
                          time_warp=factory.time_warp if factory is not None else None)


def MoveFactory(time_warp=None, **kwargs):
    return _rk_pictures.Way(time_warp=time_warp)


def MoveIn(pos, time_warp=None, **kwargs):
    places = zip(("xpos", "ypos", "xanchor", "yanchor"), pos)
    return _rk_pictures.Way(_rk_ui.Transform(**{k: v for k, v in places if v is not None}), time_warp=time_warp)


MoveOut = MoveIn


def ZoomInOut(start, end, time_warp=None, **kwargs):
    return _rk_pictures.Way(zoom=(float(start), float(end)), time_warp=time_warp)


def _moves_in(trans):
    """The move of 2D pictures a transition has, if it does."""

    if isinstance(trans, MoveTransition):
        return trans
    if isinstance(trans, ComposeTransition):
        given = dict(zip(("trans", "before", "after"), trans.args), **trans.kwargs)
        return _moves_in(given.get("trans")) or _moves_in(given.get("after"))
    return None


SIDES = {
    "right": {"xpos": 1.0, "xanchor": 0.0}, "left": {"xpos": 0.0, "xanchor": 1.0},
    "top": {"ypos": 0.0, "yanchor": 1.0}, "bottom": {"ypos": 1.0, "yanchor": 0.0},
}


def move_family(delay, time_warp=None, in_time_warp=None, out_time_warp=None, old=False, layers=("master",)):
    """The moves of one pace, by the end of their names: "" for pictures
    that stay, "inleft" and so on for those that come, "outleft" for those
    that go."""

    def one(**ways):
        return MoveTransition(delay, old=old, layers=tuple(layers), time_warp=time_warp, **ways)

    out = {"": one()}
    for side, place in SIDES.items():
        out["in" + side] = one(enter=_rk_ui.Transform(**place), enter_time_warp=in_time_warp)
        out["out" + side] = one(leave=_rk_ui.Transform(**place), leave_time_warp=out_time_warp)
    return out


def _define_moves(prefix, delay, *args, **kwargs):
    """`define.move_transitions`"""

    for name, made in move_family(delay, *args, **kwargs).items():
        setattr(_context().store, prefix + name, made)


def _applied(transition, old, new):
    """What a transition makes of two pictures. It may be any function that
    takes them."""

    if not callable(transition):
        raise TypeError("%r is not a transition." % (transition,))
    made = transition(old_widget=old, new_widget=new)
    if not isinstance(made, (Transition, _Leaf)) and not hasattr(made, "_kind"):
        raise TypeError("%r gives %r, which is not a transition." % (transition, made))
    return made


def _delay(applied):
    return getattr(applied, "delay", None) or 0.0


def Tile(child, **properties):
    """A picture that repeats over its place."""
    return _rk_ui.Frame(child, tile=True, **properties)


# Which picture a transition of a layer changes: that of the scene, or the
# screens over it.

def _layer(name):
    if name is None:
        return "all"
    return "picture" if name == "master" else "screens"


def begin(context):
    """What a new game knows of its transitions."""

    # What the next interaction shows with: layer to (transition, priority).
    context.transitions = {}
    # What runs, as far as the story knows: layer to (transition, its end).
    context.ongoing = {}
    # What the main menu after the game shows with; False for that of
    # config.end_game_transition.
    context.last_transition = False
    # What the last interaction showed.
    context.pictured = None
    # `with None` kept a picture that was not shown yet.
    context.marked = False
    # The game just went back, or was loaded: it shows at once.
    context.returned = False


def allowed(context, always=False):
    return not context.skipping and bool(always or context.store.preferences.transitions)


def transition(trans, layer=None, always=False, force=False, priority=0):
    """`renpy.transition`: what the next interaction shows with."""

    if isinstance(trans, dict):
        for name, one in trans.items():
            transition(one, name, always=always, force=force, priority=priority)
        return
    context = _context()
    if context.passing:
        return
    if trans and not allowed(context, always):
        trans = None
    known = context.transitions.get(layer)
    if known is not None and priority < known[1]:
        return
    if not trans:
        context.transitions.pop(layer, None)
        return
    # What is wrong with it is told here, not when it shows.
    _tree(_applied(trans, OLD, NEW))
    context.transitions[layer] = (trans, priority)


def get_transition(layer=None):
    known = _context().transitions.get(layer)
    return known[0] if known else None


def get_ongoing_transition(layer=None):
    trans, end = _context().ongoing.get(layer, (None, 0.0))
    return trans if time.monotonic() < end else None


def described(trans):
    """A transition as JSON for the host; None if it is over at once."""

    applied = _applied(trans, OLD, NEW)
    return json.dumps(_tree(applied), allow_nan=False) if _delay(applied) > 0 else None


def taken():
    """What the interaction that begins shows with, as JSON for the host."""

    context = _context()
    waiting, context.transitions = context.transitions, {}
    # Two layers of the story's may be one of the host's: the last wins.
    changes = {}
    now = time.monotonic()
    for layer, (trans, _) in waiting.items():
        applied = _applied(trans, OLD, NEW)
        if _delay(applied) > 0:
            changes[_layer(layer)] = _tree(applied)
            moves = _moves_in(trans) if layer in (None, "master") else None
            if moves is not None:
                _rk_pictures.move(context, moves)
            context.ongoing[layer] = (trans, now + _delay(applied))
    context.pictured = _pictured(context)
    context.marked = False
    return json.dumps(changes, allow_nan=False) if changes else None


def ends(context):
    """An interaction is over, and a transition of the whole screen with
    it."""

    context.ongoing.pop(None, None)
    _rk_pictures.over(context)
    if context.waits != "with":
        context.returned = False


def _pictured(context):
    """What the picture shows but for what goes with the interaction."""

    screens = [(s.name, s.serial) for s in context.store._screens]
    stage = context.store._stage
    pictures = _rk_pictures.seen(stage), dict(stage.moved), dict(stage.cameras)
    return stage.snapshot(), pictures, screens, bool(context.store._window)


def with_statement(trans, always=False, paired=None, clear=True):
    """Shows what changed with a transition, and waits until it is over.
    True if the player ended it early."""

    context = _context()
    if context.starting:
        raise Exception("With statements may not run while in init phase.")
    if context.passing:
        return False
    if trans and not allowed(context, always):
        trans = None
    if isinstance(trans, dict):
        for name, one in trans.items():
            if name is not None:
                transition(one, name, always=always)
        if None not in trans:
            return False
        trans = trans[None]
    callback = getattr(context.store.config, "with_callback", None)
    if callback is not None:
        trans = callback(trans, paired)
    if context.returned or not allowed(context, True):
        return False
    if not trans:
        _mark(context)
        return False
    seconds = _delay(_applied(trans, OLD, NEW))
    if not seconds > 0:
        return False
    if context.marked:
        # The picture it starts from was not seen yet.
        context.marked = False
        with _rk_window.Kept(context):
            _rk_host.with_(0.0)
    context.transitions[None] = (trans, 0)
    return _wait(seconds)


def _mark(context):
    """`with None`: the next transition starts from the picture as it is
    now, which the host keeps until one does."""

    if not context.marked and _pictured(context) == context.pictured:
        return
    renpy = _renpy()
    with _rk_window.Kept(context):
        _rk_host.mark(renpy._stage_snapshot(), renpy._build_ui())
    context.marked = True
    context.before = _rk_pictures.seen(context.store._stage)


def _wait(seconds):
    _rk_window.show(_context())
    try:
        return _rk_host.with_(seconds)
    finally:
        _renpy()._finish_interaction()


_ease = [_rk_atl.WARPERS[n] for n in ("ease", "easein", "easeout")]
_moves = {prefix + name: made for prefix, family in (("move", move_family(0.5)), ("ease", move_family(0.5, *_ease)))
          for name, made in family.items()}

STORE_NAMES = dict(
    _moves, Pause=Pause, Dissolve=Dissolve, Fade=Fade, Pixellate=Pixellate, ImageDissolve=ImageDissolve,
    CropMove=CropMove, PushMove=PushMove, Move=Move, MultipleTransition=MultipleTransition,
    ComposeTransition=ComposeTransition, MoveTransition=MoveTransition, Tile=Tile,
    OldMoveTransition=OldMoveTransition, MoveFactory=MoveFactory, MoveIn=MoveIn, MoveOut=MoveOut,
    ZoomInOut=ZoomInOut, define=types.SimpleNamespace(move_transitions=_define_moves),
    _warper=types.SimpleNamespace(**_rk_atl.WARPERS),
    zoomin=OldMoveTransition(0.5, enter_factory=ZoomInOut(0.01, 1.0)),
    zoomout=OldMoveTransition(0.5, leave_factory=ZoomInOut(1.0, 0.01)),
    zoominout=OldMoveTransition(0.5, enter_factory=ZoomInOut(0.01, 1.0), leave_factory=ZoomInOut(1.0, 0.01)),
    dissolve=Dissolve(0.5), fade=Fade(0.5, 0.0, 0.5), pixellate=Pixellate(1.0, 5),
    vpunch=Move((0, 10), (0, -10), 0.10, bounce=True, repeat=True, delay=0.275),
    hpunch=Move((15, 0), (-15, 0), 0.10, bounce=True, repeat=True, delay=0.275),
    blinds=ImageDissolve(_Pattern("blinds"), 1.0, 8), squares=ImageDissolve(_Pattern("squares"), 1.0, 256),
    **{mode: CropMove(1.0, mode) for mode in CROPS}, **{mode: PushMove(1.0, mode) for mode in PUSHES})

# The kinds a save may make again.
KINDS = [k for k in list(globals().values()) if isinstance(k, type) and issubclass(k, (Transition, _Pattern))]
