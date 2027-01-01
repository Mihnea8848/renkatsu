# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The stage: what the story has set on the 3D scene.

It lives in the story's store as `_stage`, made of revertable objects, so
rollback and saves keep it as they keep any store variable. Its values are
immutable (strings, numbers, tuples) or revertable objects, so every change
is recorded. The host gets it whole after a rollback or a load (snapshot),
and shows it at once: blends and moves are not replayed.
"""

import json

from _rk_revertable import RevertableObject, RevertableList, RevertableDict

CLOTHING = ("on", "half", "off")

# The clothing slots (crate::renkatsu::CLOTHING_SLOTS).
CLOTHING_SLOTS = (
    "top", "bottom", "bra", "underwear", "gloves", "pantyhose", "socks",
    "shoes", "outdoor_shoes",
)

# The face values `face(...)` takes (crate::renkatsu::FACE_VALUES).
FACE_VALUES = (
    "eyebrows", "eyes", "mouth", "open", "mouth_open", "blink", "tears",
    "blush", "hide_highlight", "eye_y", "eye_small", "shaking", "tongue",
)


class Spot(tuple):
    """A place in the scene, by the name of its flag or object: what
    `spot("Door")` gives, for `show ... at` and `prop ... move`."""

    __slots__ = ()

    def __new__(cls, name):
        if not isinstance(name, str):
            raise TypeError("spot() takes a place's name, not %r." % (name,))
        return tuple.__new__(cls, (name,))

    @property
    def name(self):
        return self[0]

    def __reduce__(self):
        return (Spot, (self[0],))

    def __repr__(self):
        return "spot(%r)" % self[0]


def spot(name):
    return Spot(name)


def place(value):
    """The name of a place, given by spot(name) or its name."""

    if isinstance(value, Spot):
        return value.name
    if isinstance(value, str):
        return value
    raise TypeError("a place is given by spot(name) or its name, not %r." % (value,))


def face(**values):
    """Face values for an actor's expression, as `expression happy =
    face(eyes=3, mouth=5)` gives them."""

    for k, v in values.items():
        if k not in FACE_VALUES:
            raise TypeError("face() has no value named %r. It takes: %s." % (k, ", ".join(FACE_VALUES)))
        if isinstance(v, bool):
            v = float(v)
        if not isinstance(v, (int, float)):
            raise TypeError("face() takes numbers, not %r for %s." % (v, k))
    return tuple(sorted((k, float(v)) for k, v in values.items()))


class Actor(object):
    """An `actor` declaration. Made at init time, so it is not saved."""

    def __init__(self, tag, card, attributes):
        if card is not None and not isinstance(card, str):
            raise TypeError("an actor's card is a file name, not %r." % (card,))
        self.tag = tag
        self.card = card
        # Name to (kind, value), in the order declared.
        self.attributes = {}
        for name, kind, value in attributes:
            if kind == "expression" and not (isinstance(value, tuple) and all(isinstance(p, tuple) for p in value)):
                raise TypeError("the expression %s takes face(...), not %r." % (name, value))
            if kind == "outfit" and (isinstance(value, bool) or not isinstance(value, int)):
                raise TypeError("the outfit %s takes an outfit number, not %r." % (name, value))
            if kind == "pose" and not isinstance(value, str):
                raise TypeError("the pose %s takes a pose name, not %r." % (name, value))
            self.attributes[name] = (kind, value)

    def apply(self, current, attributes):
        """`current` with `attributes` applied, as Ren'Py applies image
        attributes: one per kind, the newest wins, `-name` removes one."""

        result = list(current)
        for a in attributes:
            name = a[1:] if a.startswith("-") else a
            if name not in self.attributes:
                raise Exception("The actor %s has no attribute %r." % (self.tag, name))
            kind = self.attributes[name][0]
            if a.startswith("-"):
                if name in result:
                    result.remove(name)
                continue
            result = [ r for r in result if self.attributes[r][0] != kind ]
            result.append(name)
        order = list(self.attributes)
        return tuple(sorted(result, key=order.index))

    def set(self, on, attributes):
        """Gives `on` these attributes, and what changed with them: its face
        for an expression, its outfit, its pose."""

        def value(attrs, kind):
            for a in attrs:
                if self.attributes[a][0] == kind:
                    return a, self.attributes[a][1]
            return None, None

        for kind in ("expression", "outfit", "pose"):
            old, _ = value(on.attributes, kind)
            new, v = value(attributes, kind)
            if old == new:
                continue
            if kind == "expression":
                on.face.clear()
                on.face.update(v or ())
            elif kind == "outfit":
                on.outfit = v
            else:
                on.pose = v
        on.attributes = attributes


class OnStage(RevertableObject):
    """A character on stage, by its image tag."""

    def __init__(self, tag):
        self.tag = tag
        # The actor's card, or None to find the character by its tag.
        self.card = None
        # The outfit (coordinate) number, or None for the character's own.
        self.outfit = None
        # The place it was shown at, by name, or None for where the scene
        # has it.
        self.at = None
        # Image attributes, as `show sumire happy` gives them.
        self.attributes = ()
        # Clothing slot to "on", "half" or "off".
        self.clothes = RevertableDict()
        self.pose = None
        # (clip, looping, speed) played outside the Timeline, or None.
        self.animation = None
        # Raw face values by name.
        self.face = RevertableDict()
        # (target, eyes, neck): what the eyes and neck follow, "camera" or
        # a character's tag; None for their own way.
        self.look = None

    def snapshot(self):
        return {
            "tag": self.tag,
            "card": self.card,
            "outfit": self.outfit,
            "at": self.at,
            "attributes": list(self.attributes),
            "clothes": dict(self.clothes),
            "pose": self.pose,
            "animation": None if self.animation is None else dict(zip(("name", "looping", "speed"), self.animation)),
            "face": { k : float(v) for k, v in self.face.items() },
            "look": None if self.look is None else dict(zip(("at", "eyes", "neck"), self.look)),
        }


class Stage(RevertableObject):

    def __init__(self):
        # The .rkscene shown, by name.
        self.scene = None
        # Characters on stage, in the order they were shown.
        self.characters = RevertableList()
        # (camera, fov or None, free): the camera the story cut or moved
        # to, and whether the player may orbit.
        self.shot = None
        # Light name to (on, intensity, (r, g, b)), each None where the
        # story left the scene's own.
        self.lights = RevertableDict()
        # The same for light groups.
        self.light_groups = RevertableDict()
        # Door name to whether it is open.
        self.doors = RevertableDict()
        # Prop name to (shown, place or None).
        self.props = RevertableDict()
        self.map_time = None
        # The time of day the story chose, by name, or None for the clock's.
        self.daytime = None
        # Names of the project's, over the time of day.
        self.weather = None
        self.event = None
        # (section, to, looping, playing): the Timeline from the marker
        # `section` to the marker `to` (None for the next one), or None.
        self.timeline = None
        # Sound channel to what loops there and how (_rk_sound.Kept).
        self.sound = RevertableDict()
        import _rk_pictures
        _rk_pictures.stage_fields(self)
        # Attributes say lines gave actors not on stage, for their next
        # show, as Ren'Py keeps them (predict_show with show=False).
        self.remembered = RevertableDict()

    def character(self, tag, create=True):
        """The character `tag` on stage; with `create`, put on stage if it
        is not."""

        for c in self.characters:
            if c.tag == tag:
                return c

        if not create:
            return None

        c = OnStage(tag)
        self.characters.append(c)
        return c

    def snapshot(self):
        return {
            "scene": self.scene,
            "characters": [ c.snapshot() for c in self.characters ],
            "shot": None if self.shot is None else dict(zip(("camera", "fov", "free"), self.shot)),
            "lights": { k : light_snapshot(v) for k, v in self.lights.items() },
            "light_groups": { k : light_snapshot(v) for k, v in self.light_groups.items() },
            "doors": dict(self.doors),
            "props": { k : { "shown": shown, "at": at } for k, (shown, at) in self.props.items() },
            "map_time": self.map_time,
            "weather": self.weather,
            "event": self.event,
            "timeline": None if self.timeline is None else dict(zip(("section", "to", "looping", "playing"), self.timeline)),
        }


def light_snapshot(light):
    on, intensity, color = light
    return { "on": on, "intensity": intensity, "color": None if color is None else list(color) }


def show(stage, actor, attributes, at=()):
    """`show tag attributes [at spot(...)]` of an actor."""

    places = []
    for a in at:
        if not isinstance(a, (Spot, str)):
            raise TypeError("an actor is placed with spot(name), not %r." % (a,))
        places.append(place(a))

    on = stage.character(actor.tag, create=False)
    if on is None:
        on = stage.character(actor.tag)
        on.card = actor.card
        base = stage.remembered.pop(actor.tag, ())
    else:
        base = on.attributes
    actor.set(on, actor.apply(base, attributes))
    if places:
        on.at = places[-1]
    return on


def hide(stage, tag):
    on = stage.character(tag, create=False)
    if on is not None:
        stage.characters.remove(on)
    stage.remembered.pop(tag, None)


def scene(stage, name):
    """`scene`: what is shown goes, and the scene `name` (or none) opens as
    saved, its Timeline stopped."""

    kept = { k : stage.__dict__[k] for k in ("pictures", "attributes", "moved", "cameras", "clock", "shown", "daytime", "weather", "event") }
    stage.__init__()
    for k, v in kept.items():
        setattr(stage, k, v)
    stage.scene = name
    stage.flat = name is None


def say_attributes(stage, actor, attributes, temporary):
    """A say line's attributes for the speaking actor. Gives what to put
    back after the line for `@` attributes, or None."""

    on = stage.character(actor.tag, create=False)
    if on is None:
        stage.remembered[actor.tag] = actor.apply(stage.remembered.get(actor.tag, ()), attributes)
        return None
    actor.set(on, actor.apply(on.attributes, attributes))
    if not temporary:
        return None
    kept = on.attributes
    actor.set(on, actor.apply(kept, temporary))
    return (on, kept)


def name(value, what):
    """A name a statement gives, which a script may compute."""

    if not isinstance(value, str):
        raise TypeError("a %s is given by its name, not %r." % (what, value))
    return value


def number(value, what):
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise TypeError("%s takes a number, not %r." % (what, value))
    return float(value)


def on_stage(stage, tag):
    on = stage.character(tag, create=False)
    if on is None:
        raise Exception("%s is not on stage. Show it first." % tag)
    return on


def one_of(value, words, what):
    if value not in words:
        raise ValueError("%s is one of %s, not %r." % (what, ", ".join(words), value))
    return value


def clothes(stage, f):
    one_of(f["slot"], ("all",) + CLOTHING_SLOTS, "a clothing slot")
    one_of(f["state"], CLOTHING, "a clothing state")
    on = on_stage(stage, f["tag"])
    for slot in CLOTHING_SLOTS if f["slot"] == "all" else (f["slot"],):
        on.clothes[slot] = f["state"]


def pose(stage, f):
    on = on_stage(stage, f["tag"])
    on.pose = name(f["pose"], "pose")
    if "blend" in f:
        number(f["blend"], "blend")


def animate(stage, f):
    on = on_stage(stage, f["tag"])
    if f.get("stop"):
        on.animation = None
        return
    if f.get("loop") and f.get("once"):
        raise ValueError("a clip plays with loop or once, not both.")
    speed = number(f.get("speed", 1.0), "speed")
    if "blend" in f:
        number(f["blend"], "blend")
    on.animation = (name(f["clip"], "clip"), bool(f.get("loop", False)), speed)


def face_values(stage, f):
    on = on_stage(stage, f["tag"])
    on.face.update(face(**f["values"]))


def look(stage, f):
    on = on_stage(stage, f["tag"])
    if f.get("away"):
        on.look = None
        return
    at = f["at"]
    if isinstance(at, dict):
        at = at["tag"]
    at = name(at, "look target")
    eyes, neck = bool(f.get("eyes")), bool(f.get("neck"))
    if not eyes and not neck:
        eyes = neck = True
    on.look = (at, eyes, neck)


def color(value):
    """A colour as "#rgb", "#rrggbb" or three numbers from 0 to 1."""

    if isinstance(value, str):
        hex = value[1:] if value.startswith("#") else None
        if hex is not None and len(hex) in (3, 6) and all(c in "0123456789abcdefABCDEF" for c in hex):
            if len(hex) == 3:
                hex = "".join(c * 2 for c in hex)
            return tuple(int(hex[i:i + 2], 16) / 255.0 for i in (0, 2, 4))
    elif isinstance(value, (tuple, list)) and len(value) == 3:
        if all(not isinstance(c, bool) and isinstance(c, (int, float)) and 0 <= c <= 1 for c in value):
            return tuple(float(c) for c in value)
    raise TypeError("a color is \"#rgb\", \"#rrggbb\" or three numbers from 0 to 1, not %r." % (value,))


def shot(stage, f):
    if f.get("free") or f.get("lock"):
        camera, fov, _ = stage.shot or (None, None, False)
        stage.shot = (camera, fov, bool(f.get("free")))
        return
    fov = None
    if "fov" in f:
        fov = number(f["fov"], "fov")
        if not 1 <= fov <= 179:
            raise ValueError("fov is from 1 to 179 degrees, not %r." % fov)
    if "move" in f:
        number(f["move"], "move")
    stage.shot = (name(f["camera"], "camera"), fov, False)


def light(stage, f):
    group = bool(f.get("group"))
    table = stage.light_groups if group else stage.lights
    key = name(f["light"], "light group" if group else "light")
    if f.get("on") and f.get("off"):
        raise ValueError("a light is on or off, not both.")
    if not any(k in f for k in ("on", "off", "intensity", "color")):
        raise ValueError("a light needs on, off, intensity or color.")
    on, intensity, rgb = table.get(key, (None, None, None))
    if f.get("on"):
        on = True
    if f.get("off"):
        on = False
    if "intensity" in f:
        intensity = number(f["intensity"], "intensity")
        if intensity < 0:
            raise ValueError("intensity can not be below 0, not %r." % intensity)
    if "color" in f:
        rgb = color(f["color"])
    if "over" in f:
        number(f["over"], "over")
    table[key] = (on, intensity, rgb)


def door(stage, f):
    one_of(f["state"], ("open", "close"), "a door's state")
    stage.doors[name(f["door"], "door")] = f["state"] == "open"


def prop(stage, f):
    key = name(f["prop"], "prop")
    shown, at = stage.props.get(key, (True, None))
    if "move" in f:
        at = place(f["move"])
    else:
        shown = one_of(f["state"], ("show", "hide"), "a prop's state") == "show"
    if "over" in f:
        number(f["over"], "over")
    stage.props[key] = (shown, at)


def map_time(stage, f):
    stage.map_time = one_of(f["time"], ("day", "evening", "night"), "the map time")


def daytime(stage, f):
    import _rk_clock

    stage.daytime = _shown(f, "time", "time of day")
    if _rk_clock.has(stage.daytime):
        # It has a light for the map, as when the clock moves.
        stage.map_time = None


def weather(stage, f):
    stage.weather = _shown(f, "weather", "weather")


def event(stage, f):
    stage.event = _shown(f, "event", "event")


def _shown(f, field, kind):
    if "over" in f:
        number(f["over"], "over")
    return None if f.get("off") else name(f[field], kind)


def timeline_play(stage, f):
    to = name(f["to"], "marker") if "to" in f else None
    stage.timeline = (name(f["from"], "marker"), to, bool(f.get("loop")), True)


def timeline_stop(stage, f):
    if one_of(f.get("then", "hold"), ("hold", "rest"), "what a stopped Timeline does") == "rest" or stage.timeline is None:
        stage.timeline = None
    else:
        section, to, looping, _ = stage.timeline
        stage.timeline = (section, to, looping, False)


def timeline_seek(stage, f):
    marker = name(f["marker"], "marker")
    _, to, looping, playing = stage.timeline or (None, None, False, False)
    # Held, it shows the marker itself: a section from it to itself.
    stage.timeline = (marker, to if playing else marker, looping, playing)


def timeline_wait(stage, f):
    until = f.get("until")
    if until is None:
        if stage.timeline is not None and stage.timeline[2] and stage.timeline[3]:
            raise Exception("A looping section does not end. Wait for seconds or a marker.")
    elif isinstance(until, str):
        if stage.timeline is None or not stage.timeline[3]:
            raise Exception("No section plays, so the marker %r is never reached." % until)
    elif number(until, "timeline wait") < 0:
        raise ValueError("timeline wait can not wait below 0 seconds.")


def wait_after(stage, name, f):
    """What a statement waits for after it ran: ("end", None), ("seconds",
    s), ("marker", m), or None."""

    if name == "timeline play" and f.get("wait"):
        f = { }
    elif name != "timeline wait":
        return None
    until = f.get("until")
    if until is None:
        if stage.timeline is None or not stage.timeline[3]:
            return None
        return ("end", None)
    if isinstance(until, str):
        return ("marker", until)
    return ("seconds", float(until))


def waited(stage, kind):
    """After a wait for a section's end, the section has ended."""

    if kind == "end" and stage.timeline is not None:
        section, to, looping, _ = stage.timeline
        stage.timeline = (section, to, looping, False)


STATEMENTS = {
    "timeline play": timeline_play,
    "timeline loop": timeline_play,
    "timeline stop": timeline_stop,
    "timeline seek": timeline_seek,
    "timeline wait": timeline_wait,
    "shot": shot,
    "light": light,
    "door": door,
    "prop": prop,
    "map time": map_time,
    "daytime": daytime,
    "weather": weather,
    "event": event,
    "clothes": clothes,
    "pose": pose,
    "animate": animate,
    "face": face_values,
    "look": look,
}


def statement(stage, name, fields, at_once=False):
    """Runs a Renkatsu statement on the stage. Gives its fields as JSON,
    for the host to blend or move by. `at_once`: nothing blends, as when
    the game skips."""

    STATEMENTS[name](stage, fields)
    values = { k : v.name if isinstance(v, Spot) else v for k, v in fields.items() }
    if at_once:
        values["over"] = 0
    return json.dumps(values, sort_keys=True)


def ensure(store, log):
    """Gives `store` a stage if it has none, saved from now on."""

    if not isinstance(store.__dict__.get("_stage", None), Stage):
        store.__dict__["_stage"] = Stage()
    stage = store.__dict__["_stage"]
    # A save made before stories had sound.
    if "sound" not in stage.__dict__:
        stage.sound = RevertableDict()
    for field in ("daytime", "weather", "event"):
        if field not in stage.__dict__:
            setattr(stage, field, None)
    # And one made before they had 2D pictures.
    import _rk_pictures
    _rk_pictures.stage_fields(stage)
    log.track(store)
    log.trackers[store.__name__].ever_been_changed.add("_stage")


def snapshot(store, **parts):
    """The stage of `store` as JSON, for the host (crate::stage::Stage)."""

    stage = store.__dict__["_stage"].snapshot()
    return json.dumps(dict(stage, **parts), sort_keys=True, allow_nan=False)
