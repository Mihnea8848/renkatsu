# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""Python twins of Renkatsu's statements.

Each call does what its statement does: the stage changes, the host gets
the same command, and waits wait. So `renkatsu.actor("sumire").pose("Sit",
blend=0.3)` is `pose sumire "Sit" blend 0.3`. The objects only hold names,
so a store variable may keep them and saves keep them.
"""

import renpy
import _rk_clock
import _rk_host
import _rk_pick
import _rk_stage

from _rk_clock import locate, where, who
from _rk_host import credits
from _rk_hud import hide as hud_hide, show as hud_show, shown as hud_shown
from _rk_pick import target
from _rk_place import here, map_open, place_here, portrait
from _rk_stage import face, spot, Spot
from _rk_statements import register_statement

__all__ = [
    "scene", "current_scene", "actor", "shot", "light", "light_group", "door", "prop",
    "map_time", "daytime", "weather", "event", "clock", "where", "who", "locate", "pick", "target",
    "here", "place_here", "map_open", "hud_show", "hud_hide", "hud_shown", "portrait", "timeline", "face", "spot", "Spot", "credits",
    "register_statement",
]


def _run(name, **fields):
    renpy._run_stage(name, fields)


def scene(name=None):
    """`scene`: a project scene by name, or by path ending in `.rkscene`;
    None or a 2D image's name closes the 3D scene, and the image shows."""

    if name is not None and not isinstance(name, str):
        raise TypeError("scene() takes a scene's name, not %r." % (name,))
    path = name if name is not None and name.endswith(".rkscene") else None
    words = None if name is None or path is not None else name.split()
    _rk_host.stage_command("scene", renpy._stage_scene(words, path))
    renpy._scene_ran("master")
    if words and current_scene() is None:
        renpy._show_statement(words, back=True)


def current_scene():
    """The open project scene as the story named it, or None."""

    return renpy._context().store._stage.scene


class actor(object):
    """A declared actor, by its tag."""

    def __init__(self, tag):
        if not isinstance(tag, str):
            raise TypeError("actor() takes an actor's tag, not %r." % (tag,))
        self.tag = tag

    def __eq__(self, other):
        return isinstance(other, actor) and other.tag == self.tag

    def __hash__(self):
        return hash(("actor", self.tag))

    def __repr__(self):
        return "renkatsu.actor(%r)" % self.tag

    def show(self, *attributes, at=None):
        """`show tag attributes [at spot(...)]`."""

        for a in attributes:
            if not isinstance(a, str):
                raise TypeError("attributes are names, not %r." % (a,))
        json = renpy._stage_show([ self.tag ] + list(attributes), None, [ at ] if at is not None else [ ])
        _rk_host.stage_command("show", json)

    def hide(self):
        json = renpy._stage_hide(self.tag)
        if json is None:
            raise Exception("No actor is declared with the tag %s." % self.tag)
        _rk_host.stage_command("hide", json)

    def clothes(self, slot, state):
        _run("clothes", tag=self.tag, slot=slot, state=state)

    def pose(self, pose, blend=None):
        _run("pose", tag=self.tag, pose=pose, blend=blend)

    def animate(self, clip, loop=False, speed=None, blend=None):
        """Plays `clip`, or stops the one playing when it is None."""

        if clip is None:
            _run("animate", tag=self.tag, stop=True)
        else:
            _run("animate", tag=self.tag, clip=clip, loop=loop, speed=speed, blend=blend)

    def face(self, **values):
        if not values:
            raise TypeError("face() needs at least one value.")
        _run("face", tag=self.tag, values=values)

    def look(self, at, eyes=False, neck=False):
        """Looks at "camera" or the actor `at` (a tag or an actor), with
        the eyes, the neck or both; None looks away."""

        if at is None:
            _run("look", tag=self.tag, away=True)
            return
        if isinstance(at, actor):
            at = at.tag
        _run("look", tag=self.tag, at=at, eyes=eyes, neck=neck)


def shot(camera=None, move=None, fov=None, ease=False, free=None):
    """`shot`: cuts, or moves over `move` seconds, to `camera`. With no
    camera, free=True lets the player orbit and free=False locks."""

    if camera is None:
        if free is None:
            raise TypeError("shot() needs a camera, or free=True or False.")
        _run("shot", **{ "free" if free else "lock": True })
    else:
        _run("shot", camera=camera, move=move, fov=fov, ease=ease)


class light(object):
    """A light, or a light group with group=True, by name."""

    def __init__(self, name, group=False):
        if not isinstance(name, str):
            raise TypeError("light() takes a light's name, not %r." % (name,))
        self.name = name
        self.group = bool(group)

    def __repr__(self):
        return "renkatsu.light(%r%s)" % (self.name, ", group=True" if self.group else "")

    def set(self, on=None, intensity=None, color=None, over=None):
        """Changes what is given; the rest stays."""

        _run("light", light=self.name, group=self.group, on=on is True, off=on is False,
            intensity=intensity, color=color, over=over)

    def on(self, over=None):
        self.set(on=True, over=over)

    def off(self, over=None):
        self.set(on=False, over=over)


def light_group(name):
    return light(name, group=True)


class door(object):

    def __init__(self, name):
        if not isinstance(name, str):
            raise TypeError("door() takes a door's name, not %r." % (name,))
        self.name = name

    def __repr__(self):
        return "renkatsu.door(%r)" % self.name

    def open(self, now=False):
        _run("door", door=self.name, state="open", now=now)

    def close(self, now=False):
        _run("door", door=self.name, state="close", now=now)


class prop(object):
    """An item or map piece, by name."""

    def __init__(self, name):
        if not isinstance(name, str):
            raise TypeError("prop() takes a prop's name, not %r." % (name,))
        self.name = name

    def __repr__(self):
        return "renkatsu.prop(%r)" % self.name

    def show(self):
        _run("prop", prop=self.name, state="show")

    def hide(self):
        _run("prop", prop=self.name, state="hide")

    def move(self, place, over=None):
        """Moves it to `place`: spot(name) or a name."""

        _run("prop", prop=self.name, move=place, over=over)


def map_time(time):
    """"day", "evening" or "night"."""

    _run("map time", time=time)


def daytime(time, over=None):
    """Shows a time of day by its name; None gives it back to the clock."""

    _run("daytime", time=time, off=time is None, over=over)


def weather(name, over=None):
    """Shows a weather of the project over the time of day; None ends it."""

    _run("weather", weather=name, off=name is None, over=over)


def event(name, over=None):
    """Shows an event of the project over the time and the weather; None
    ends it."""

    _run("event", event=name, off=name is None, over=over)


class _Clock(object):
    """The clock of the game: `renkatsu.clock`."""

    def advance(self, by=None, hours=None, minutes=None):
        _rk_clock.advance(by, hours, minutes)

    def set(self, time=None, day=None):
        _rk_clock.set_to(time, day)

    def next_day(self):
        _rk_clock.next_day()

    @property
    def times(self):
        return list(renpy._context().clock.times)

    @property
    def time(self):
        """The name of the time of day, or None for a game with no clock."""

        return _rk_clock.time()

    @property
    def hour(self):
        return _rk_clock.hour()[0]

    @property
    def minute(self):
        return _rk_clock.hour()[1]

    @property
    def text(self):
        """The hour as "13:30", or the name of the time without hours."""

        return _rk_clock.text()

    @property
    def day(self):
        return _rk_clock.now()[1]

    @property
    def weekday(self):
        return renpy._context().clock.weekday(self.day)

    def __repr__(self):
        return "renkatsu.clock"

    def __reduce__(self):
        return "clock"


clock = _Clock()


def pick(*targets):
    """`pick`: waits until the player picks one of `targets`, and returns
    its name, or the actor's tag."""

    all = [target(t) for t in targets]
    if not all:
        raise TypeError("pick() needs something to pick.")
    chosen = _rk_pick.pick(all)
    return None if chosen is None else all[chosen].tag or all[chosen].name


class _Timeline(object):
    """The scene's Timeline: `renkatsu.timeline`."""

    def play(self, marker, to=None, loop=False, wait=False):
        _run("timeline play", **{ "from": marker, "to": to, "loop": loop, "wait": wait })

    def loop(self, marker):
        _run("timeline loop", **{ "from": marker, "loop": True })

    def wait(self, until=None):
        """Waits for the section's end, for seconds, or for a marker."""

        _run("timeline wait", until=until)

    def stop(self, rest=False):
        _run("timeline stop", then="rest" if rest else "hold")

    def seek(self, marker):
        _run("timeline seek", marker=marker)

    def _state(self):
        return renpy._context().store._stage.timeline

    @property
    def section(self):
        """The marker the section plays from, or None."""

        t = self._state()
        return None if t is None else t[0]

    @property
    def playing(self):
        t = self._state()
        return t is not None and t[3]

    @property
    def looping(self):
        t = self._state()
        return t is not None and t[2]

    def __repr__(self):
        return "renkatsu.timeline"

    def __reduce__(self):
        return "timeline"


timeline = _Timeline()
