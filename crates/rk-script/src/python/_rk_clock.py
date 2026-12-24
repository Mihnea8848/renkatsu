# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The clock of the game, and who is where at which time.

The time is only in the story's own variables, so that rollback and saves
have it, and a game that writes `$ daytime += 1` moves the clock."""

import os

import renpy
import _rk_callbacks
import _rk_host
import _rk_revertable
import _rk_stage

DAYS = ("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
LIGHTS = ("day", "evening", "night")
_GONE = object()


class Row(object):
    """A line of a schedule. `time` is None for all of them."""

    def __init__(self, time, place, spot, days, condition):
        self.time = time
        self.place = place
        self.spot = spot
        self.days = days
        self.condition = condition


class Clock(object):
    """What the script declares, made at init time."""

    def __init__(self):
        self.times = []
        self.lights = []
        self.days = list(DAYS)
        self.variables = { "time": "daytime", "day": "day", "weekday": "weekday" }
        self.schedules = {}

    def index(self, time):
        """The place of a time in the day, given by its name or its place."""

        if not self.times:
            raise Exception("The clock has no times yet. Name them with clock slots.")
        if isinstance(time, str):
            if time not in self.times:
                raise ValueError("The clock has no time %r. It has: %s." % (time, ", ".join(self.times)))
            return self.times.index(time)
        if not _whole(time) or not 0 <= time < len(self.times):
            raise ValueError("A time is a name or a number from 0 to %d, not %r." % (len(self.times) - 1, time))
        return time

    def weekday(self, day):
        return self.days[(day - 1) % len(self.days)]


def _whole(value):
    return isinstance(value, int) and not isinstance(value, bool)


def _clock():
    return renpy._context().clock


def _names(values, what):
    out = []
    for value in values:
        if not isinstance(value, str) or not value:
            raise TypeError("%s has a name, not %r." % (what, value))
        if value in out:
            raise ValueError("%s is given twice: %r." % (what, value))
        out.append(value)
    return out


def _slots(clock, f):
    slots = list(f["slots"].values())
    if clock.times:
        raise Exception("The times of the clock are given twice.")
    clock.times = _names([s["name"] for s in slots], "A time")
    clock.lights = [s["light"] or _light_of(s["name"]) for s in slots]


def _light_of(name):
    return next((l for l in ("evening", "night") if l in name.lower()), "day")


def _days(clock, f):
    clock.days = _names(f["days"].values(), "A day")


def _variables(clock, f):
    for name in f.values():
        if not isinstance(name, str) or not name.isidentifier():
            raise ValueError("A variable has a name such as \"daytime\", not %r." % (name,))
    clock.variables.update(f)


def _schedule(clock, f):
    tag = f["tag"]
    if tag in clock.schedules:
        raise Exception("%s has two schedules." % tag)
    clock.schedules[tag] = [
        Row(r["time"], _rk_stage.name(r["place"], "place"), r.get("at"), tuple(r.get("on", {}).values()), r.get("if"))
        for r in f["rows"].values()
    ]


def ready():
    """The game starts, or was loaded: all that is declared is known."""

    clock = _clock()
    for tag, rows in clock.schedules.items():
        if tag not in renpy._context().actors:
            raise Exception("The schedule of %s needs an actor with that tag." % tag)
        for row in rows:
            if row.time is not None:
                row.time = clock.index(row.time)
            for day in row.days:
                if day not in clock.days:
                    raise ValueError("There is no day %r. The days are: %s." % (day, ", ".join(clock.days)))
    if clock.times:
        d = renpy._context().store.__dict__
        for name, value in _values(*now()).items():
            d.setdefault(name, value)


def _values(time, day):
    clock = _clock()
    v = clock.variables
    return { v["time"]: time, v["day"]: day, v["weekday"]: clock.weekday(day) }


def _number(name, default):
    value = renpy._context().store.__dict__.get(name, default)
    if not _whole(value):
        raise TypeError("The clock keeps a whole number in %s, not %r." % (name, value))
    return value


def now():
    """The place of the time in the day, and the day."""

    clock = _clock()
    if not clock.times:
        # Its variables are a game's own.
        return 0, 1
    time = _number(clock.variables["time"], 0)
    return max(0, min(time, len(clock.times) - 1)), _number(clock.variables["day"], 1)


def light():
    """The light of the map at this time, or None if there is no clock."""

    lights = _clock().lights
    return lights[now()[0]] if lights else None


def move(time, day):
    context = renpy._context()
    context.store.__dict__.update(_values(time, day))
    # Until here `map time` counted.
    context.store._stage.map_time = None
    _rk_host.stage_command("clock", None)
    _rk_callbacks.each("clock_callbacks")
    if renpy.has_label("on_clock") and not context.store.__dict__.get("_in_on_clock"):
        context.calls_clock = True
        renpy.call("on_clock")


def called():
    """A call began: whether it is that of `on_clock`, which is not called
    again when it moves the clock itself."""

    context = renpy._context()
    if context.calls_clock:
        context.calls_clock = False
        renpy.dynamic(_in_on_clock=True)


def advance(by=1):
    clock = _clock()
    clock.index(0)
    if not _whole(by) or by < 0:
        raise ValueError("The clock moves on by a whole number of times, not %r. clock set goes to any time." % (by,))
    if by:
        time, day = now()
        days, time = divmod(time + by, len(clock.times))
        move(time, day + days)


def set_to(time=None, day=None):
    clock = _clock()
    clock.index(0)
    was = now()
    time = was[0] if time is None else clock.index(time)
    if day is not None and not _whole(day):
        raise TypeError("A day is a whole number, not %r." % (day,))
    move(time, was[1] if day is None else day)


def next_day():
    _clock().index(0)
    move(0, now()[1] + 1)


STATEMENTS = {
    "clock slots": _slots,
    "clock days": _days,
    "clock variables": _variables,
    "clock schedule": _schedule,
    "clock advance": lambda clock, f: advance(1 if f["by"] is None else f["by"]),
    "clock set": lambda clock, f: set_to(**f),
    "clock next day": lambda clock, f: next_day(),
}


def statement(name, fields):
    STATEMENTS[name](_clock(), fields)


def _key(place):
    if place.endswith(".rkscene"):
        place = os.path.splitext(os.path.basename(place))[0]
    return place.lower()


def _moment(time, day):
    was = now()
    return (was[0] if time is None else _clock().index(time), was[1] if day is None else day)


def _fits(row, moment):
    time, day = moment
    if row.time not in (None, time) or row.days and _clock().weekday(day) not in row.days:
        return False
    if row.condition is None:
        return True
    # A condition on the time means the one asked for.
    d = renpy._context().store.__dict__
    asked = _values(time, day)
    kept = { k : d.get(k, _GONE) for k in asked }
    d.update(asked)
    try:
        return bool(row.condition())
    finally:
        for k, v in kept.items():
            if v is _GONE:
                del d[k]
            else:
                d[k] = v


def find(tag, moment):
    """The place and the spot of an actor, None for nowhere."""

    rows = _clock().schedules.get(tag)
    located = renpy._context().store.__dict__.get("_located", {}).get(tag)
    if located is not None and (rows is None or located[2] == moment):
        return located[:2]
    for row in rows or ():
        if _fits(row, moment):
            return row.place, row.spot
    return None, None


def _tag(actor):
    tag = getattr(actor, "tag", actor)
    if tag not in renpy._context().actors:
        raise ValueError("No actor is declared with the tag %s." % (tag,))
    return tag


def where(actor, time=None, day=None):
    """The place an actor is at, or None."""

    return find(_tag(actor), _moment(time, day))[0]


def who(place=None, time=None, day=None):
    """The tags of the actors at a place, else in the scene that is open."""

    context = renpy._context()
    if place is None:
        place = context.store._stage.scene
        if place is None:
            return []
    moment = _moment(time, day)
    there = { tag : find(tag, moment)[0] for tag in context.actors }
    return [ tag for tag, at in there.items() if at is not None and _key(at) == _key(place) ]


def locate(actor, place, spot=None):
    """Puts an actor at a place, or nowhere with None. One with a schedule
    follows it again when the clock moves."""

    if place is not None:
        _rk_stage.name(place, "place")
    d = renpy._context().store.__dict__
    d.setdefault("_located", _rk_revertable.RevertableDict())[_tag(actor)] = (place, spot, now())


def spot_here(tag):
    """Where in the open scene an actor is, if the script told."""

    scene = renpy._context().store._stage.scene
    place, spot = find(tag, now())
    return spot if None not in (scene, place) and _key(scene) == _key(place) else None
