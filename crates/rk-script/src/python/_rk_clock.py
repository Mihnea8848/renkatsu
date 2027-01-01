# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The clock of the game, and who is where at which time.

The time is only in the story's own variables, so that rollback and saves
have it, and a game that writes `$ daytime += 1` moves the clock.

The place of a time in the day, `at` below, is its number for a clock with
only names, and the minutes since the start of the day for one with hours.
There `hour` and `minute` have the time, and `daytime` follows."""

import bisect
import os
import re

import renpy
import _rk_callbacks
import _rk_host
import _rk_revertable
import _rk_stage
import _rk_transition

DAYS = ("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
LIGHTS = ("day", "evening", "night")
# The times of a clock with hours that names none, by the hours of 24.
PARTS = (("Day", 6), ("Evening", 17), ("Night", 20))
NO_HOURS = "The clock has no hours. Give each time of clock slots its start, such as from 8:00."
_GONE = object()


class Row(object):
    """A line of a schedule. `time` is the number of a time, the two ends of
    some hours, or None for always."""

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
        # The minute each time starts at, and the minutes of a day, for a
        # clock with hours.
        self.starts = []
        self.length = None
        self.days = list(DAYS)
        self.variables = { "time": "daytime", "day": "day", "weekday": "weekday", "hour": "hour", "minute": "minute" }
        self.schedules = {}

    def index(self, time):
        """The number of a time, given by its name or its number."""

        if not self.times:
            raise Exception("The clock has no times yet. Name them with clock slots.")
        if isinstance(time, str):
            if time not in self.times:
                raise ValueError("The clock has no time %r. It has: %s." % (time, ", ".join(self.times)))
            return self.times.index(time)
        if not _whole(time) or not 0 <= time < len(self.times):
            raise ValueError("A time is a name or a number from 0 to %d, not %r." % (len(self.times) - 1, time))
        return time

    def at(self, time):
        """The place in the day of a time, or of an hour such as "13:30"."""

        if isinstance(time, str) and time not in self.times:
            minutes = _minutes(time)
            if minutes is not None:
                return self.within(minutes)
        index = self.index(time)
        return self.starts[index] if self.starts else index

    def within(self, minutes):
        if not self.length:
            raise Exception(NO_HOURS)
        if minutes >= self.length:
            raise ValueError("The day ends at %s." % _text(self.length))
        return minutes

    def period(self, moment):
        """The time that a moment is in, and the day it began on: that of the
        night is the day before, once it is past midnight."""

        at, day = moment
        if not self.starts:
            return at, day
        index = bisect.bisect_right(self.starts, at) - 1
        return (index, day) if index >= 0 else (len(self.starts) - 1, day - 1)

    def settle(self):
        if self.length and not self.times:
            self.times = [name for name, _ in PARTS]
            self.lights = list(LIGHTS)
            self.starts = [hour * self.length // 24 for _, hour in PARTS]
        elif self.length or any(s is not None for s in self.starts):
            self.length = self.length or 24 * 60
            if None in self.starts:
                raise Exception("With hours, each time needs its start, such as from 8:00.")
            for start in self.starts:
                self.within(start)
            if sorted(set(self.starts)) != self.starts:
                raise ValueError("The times are in the order of the day, each with a later start.")
        else:
            self.starts = []

    def weekday(self, day):
        return self.days[(day - 1) % len(self.days)]


def _minutes(text):
    found = re.fullmatch(r"([0-9]+):([0-5][0-9])", text)
    return found and int(found[1]) * 60 + int(found[2])


def _text(minutes):
    return "%d:%02d" % divmod(minutes, 60)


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
    clock.lights = [s.get("light") or _light_of(s["name"]) for s in slots]
    clock.starts = [_minutes(s["from"]) if "from" in s else None for s in slots]


def _hours(clock, f):
    if clock.length:
        raise Exception("The hours of the clock are given twice.")
    clock.length = int(f["hours"]) * 60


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
        Row((r["time"], r["to"]) if "to" in r else r["time"], _rk_stage.name(r["place"], "place"), r.get("at"), tuple(r.get("on", {}).values()), r.get("if"))
        for r in f["rows"].values()
    ]


def ready():
    """The game starts, or was loaded: all that is declared is known."""

    clock = _clock()
    clock.settle()
    for tag, rows in clock.schedules.items():
        if tag not in renpy._context().actors:
            raise Exception("The schedule of %s needs an actor with that tag." % tag)
        for row in rows:
            if isinstance(row.time, tuple):
                start, end = row.time
                if isinstance(start, str):
                    # The end may be that of the day.
                    row.time = (clock.within(_minutes(start)), clock.within(_minutes(end) - 1) + 1)
            elif row.time is not None:
                row.time = clock.index(row.time)
            for day in row.days:
                if day not in clock.days:
                    raise ValueError("There is no day %r. The days are: %s." % (day, ", ".join(clock.days)))
    if clock.times:
        d = renpy._context().store.__dict__
        for name, value in _values(*now()).items():
            d.setdefault(name, value)


def _values(at, day):
    clock = _clock()
    v = clock.variables
    values = { v["time"]: clock.period((at, day))[0], v["day"]: day, v["weekday"]: clock.weekday(day) }
    if clock.length:
        values[v["hour"]], values[v["minute"]] = divmod(at, 60)
    return values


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
    v = clock.variables
    day = _number(v["day"], 1)
    if clock.length:
        if v["hour"] not in renpy._context().store.__dict__:
            return clock.starts[0], day
        days, at = divmod(_number(v["hour"], 0) * 60 + _number(v["minute"], 0), clock.length)
        return at, day + days
    return max(0, min(_number(v["time"], 0), len(clock.times) - 1)), day


def _index(name):
    """The number of a time the clock has, in any case, as the files of times
    are found; or None."""

    if name is None:
        return None
    times = [t.lower() for t in _clock().times]
    return times.index(name.lower()) if name.lower() in times else None


def has(name):
    return _index(name) is not None


def daytimes(chosen):
    """The time of day for the host (crate::stage::Stage), with the one that
    the story chose."""

    clock = _clock()
    index = _index(chosen)
    over = chosen if index is None else None
    if not clock.times:
        return {"daytime": None, "daytime_over": over}
    if index is None:
        index = clock.period(now())[0]
    return {"daytime": {"name": clock.times[index], "light": clock.lights[index]}, "daytime_over": over}


def time():
    """The name of the time of day, or None if there is no clock."""

    clock = _clock()
    return clock.times[clock.period(now())[0]] if clock.times else None


def hour():
    """The hour and the minute, or None twice for a clock without hours."""

    return divmod(now()[0], 60) if _clock().length else (None, None)


def text():
    return _text(now()[0]) if _clock().length else time()


def move(at, day):
    context = renpy._context()
    context.store.__dict__.update(_values(at, day))
    # Until here `map time` counted.
    context.store._stage.map_time = None
    _rk_host.stage_command("clock", None if _rk_transition.allowed(context) else '{"over": 0}')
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


def advance(by=None, hours=None, minutes=None):
    clock = _clock()
    clock.index(0)
    if isinstance(minutes, str):
        span, minutes = minutes, _minutes(minutes)
        if minutes is None:
            raise ValueError("%r is not hours and minutes, such as 1:30." % span)
    if hours is not None or minutes is not None:
        if by is not None:
            raise TypeError("The clock moves on by times or by hours, not by both.")
        if not clock.length:
            raise Exception(NO_HOURS)
        on = (hours or 0) * 60 + (minutes or 0)
        if on != int(on) or on < 0:
            raise ValueError("The clock moves on by whole minutes, not %r. clock set goes to any time." % (on,))
        if on:
            at, day = now()
            days, at = divmod(at + int(on), clock.length)
            move(at, day + days)
        return
    if by is None:
        by = 1
    if not _whole(by) or by < 0:
        raise ValueError("The clock moves on by a whole number of times, not %r. clock set goes to any time." % (by,))
    if by:
        time, day = clock.period(now())
        days, time = divmod(time + by, len(clock.times))
        move(clock.at(time), day + days)


def set_to(time=None, day=None):
    clock = _clock()
    clock.index(0)
    was = now()
    at = was[0] if time is None else clock.at(time)
    if day is not None and not _whole(day):
        raise TypeError("A day is a whole number, not %r." % (day,))
    move(at, was[1] if day is None else day)


def next_day():
    clock = _clock()
    move(clock.at(0), clock.period(now())[1] + 1)


STATEMENTS = {
    "clock hours": _hours,
    "clock slots": _slots,
    "clock days": _days,
    "clock variables": _variables,
    "clock schedule": _schedule,
    "clock advance": lambda clock, f: advance(**f),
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
    return (was[0] if time is None else _clock().at(time), was[1] if day is None else day)


def _fits(row, moment):
    clock = _clock()
    at, day = moment
    began = day
    if isinstance(row.time, tuple):
        start, end = row.time
        if not (start <= at < end if start < end else at >= start or at < end):
            return False
        began -= at < start
    elif row.time is not None:
        time, began = clock.period(moment)
        if row.time != time:
            return False
    if row.days and clock.weekday(began) not in row.days:
        return False
    if row.condition is None:
        return True
    # A condition on the time means the one asked for.
    d = renpy._context().store.__dict__
    asked = _values(at, day)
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
    period = _clock().period
    if located is not None and (rows is None or period(located[2]) == period(moment)):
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
    follows it again at the next time of day."""

    if place is not None:
        _rk_stage.name(place, "place")
    d = renpy._context().store.__dict__
    d.setdefault("_located", _rk_revertable.RevertableDict())[_tag(actor)] = (place, spot, now())


def spot_here(tag):
    """Where in the open scene an actor is, if the script told."""

    scene = renpy._context().store._stage.scene
    place, spot = find(tag, now())
    return spot if None not in (scene, place) and _key(scene) == _key(place) else None
