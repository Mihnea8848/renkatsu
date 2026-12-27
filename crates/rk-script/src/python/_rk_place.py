# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The places of the game, its maps, and where the player is.

Where the player is stands in the store, so that rollback and saves have it."""

import json

import renpy
import _rk_clock
import _rk_screen
import _rk_subst
import _rk_ui
from _rk_style import Color


# Of the places that name none, one after the other.
COLORS = ("#3f78c9", "#7d55c0", "#c2622f", "#168aa3", "#bd4a70", "#4c8a30", "#2f8a63", "#8a6a2c")


class Place(object):
    """A place as the script declares it, made at init time. The conditions
    are functions."""

    def __init__(self, f, number):
        self.name = _name(f["name"], "place")
        self.map = f.get("map")
        self.at = _position(f["at"]) if "at" in f else None
        self.zoom = _zoom(f.get("zoom", 1.0))
        self.icon = f.get("icon")
        self.color = Color(f.get("color") or COLORS[number % len(COLORS)])
        self.badge = f.get("badge")
        self.locked = f.get("locked")
        self.hidden = f.get("hidden")
        self.refusal = f.get("refuse")
        self.label = f.get("jump")
        self.condition = f.get("if")


class Places(object):
    """What the script declares."""

    def __init__(self):
        self.places = {}
        # The picture of each map, or None.
        self.maps = {}
        # What the open map shows, as (Pin, Place), or None.
        self.shown = None
        # The developer moves the places.
        self.moving = False

    def place(self, name):
        if name not in self.places:
            raise ValueError("There is no place %r. %s" % (name, _known(self.places)))
        return self.places[name]

    def map(self, name):
        if name not in self.maps:
            raise ValueError("There is no map %r. %s" % (name, _known(self.maps)))
        return self.maps[name]


class At(tuple):
    """The position of a place. What a screen puts there can be moved in
    Renkatsu."""

    def __new__(cls, at, place):
        self = super().__new__(cls, at)
        self.place = place
        return self

    def __reduce__(self):
        return At, (tuple(self), self.place)


class Pin(object):
    """A place on a map that is open. The `place_map` screen gets these.

    `action` is None for one that is closed, whose `caption` does not tell
    what it is. `at` is its position on the screen, or None on a map in
    rows, and `zoom` how large it is next to the others. `icon` is the name
    of an icon and `picture` a file, or both are None. So are `badge` and
    `badge_picture`. `people` has the tags of the actors that are there
    now."""

    def __init__(self, place, open):
        self.name = place.name
        self.open = open
        self.caption = _text(place.name if open else place.locked or "?????")
        self.at = None
        self.zoom = place.zoom
        self.icon, self.picture = _icon(place.icon)
        self.color = place.color
        badge = place.badge
        shown = badge is not None and _holds(badge)
        self.badge, self.badge_picture = _icon(badge.get("icon", "quest") if shown else None)
        self.here = here() == place.name
        self.people = _rk_clock.who(place.name) if open else []
        self.action = None

    def __repr__(self):
        return "<place %r>" % self.name


def _known(names):
    return "It has: %s." % ", ".join(names) if names else "The project has none."


def _name(value, what):
    if not isinstance(value, str) or not value:
        raise TypeError("A %s has a name, not %r." % (what, value))
    return value


def _position(value):
    if not isinstance(value, tuple) or len(value) != 2 or not all(isinstance(n, (int, float)) for n in value):
        raise ValueError("The position of a place is (x, y), not %r." % (value,))
    return value


def _zoom(value):
    if not isinstance(value, (int, float)) or not value > 0:
        raise ValueError("The zoom of a place is a number above 0, such as 1.5, not %r." % (value,))
    return value


def _icon(name):
    """An icon by its name, or a file: one of the two is None."""

    if name is None or "." not in name:
        return name, None
    if _rk_screen.loadable(name):
        return None, name
    _rk_screen.warn("There is no picture %s." % name)
    return None, None


def _text(text):
    return _rk_subst.substitute(renpy._filtered(text), renpy._context().store)[0]


def _holds(f):
    return "if" not in f or bool(f["if"]())


def _places():
    return renpy._context().places


def _declare_map(f):
    maps = _places().maps
    name = _name(f["name"], "map")
    if name in maps:
        raise Exception("The map %r is given twice." % name)
    maps[name] = f.get("picture")


def _declare_place(f):
    places = _places().places
    place = Place(f, len(places))
    if place.name in places:
        raise Exception("The place %r is given twice." % place.name)
    places[place.name] = place


def ready():
    """The game starts, or was loaded: all that is declared is known."""

    for place in _places().places.values():
        if place.map is not None:
            _places().map(place.map)


def here():
    """The name of the place the player is at, or None."""

    return renpy._context().store.__dict__.get("_place")


def portrait(actor):
    """A small picture of an actor's face: the image named after it with the
    word `face`, else its card. None if it has neither."""

    tag = _rk_clock._tag(actor)
    file = _rk_screen.image_file(tag + " face")
    if file is not None:
        return _rk_ui.Transform(file, fit="cover")
    known = renpy._context().actors.get(tag)
    if known is None or known.card is None or not _rk_screen.loadable(known.card):
        return None
    # Where the head is on most cards.
    return _rk_ui.Transform(known.card, crop=(0.25, 0.04, 0.5, 0.36), fit="cover")


def place_here(name):
    """`place here`: the player is at this place now, or nowhere with None."""

    renpy._context().store._place = None if name is None else _places().place(name).name


def _lay():
    """Gives what the open map shows its positions. Where only some have
    one, the others wait at the foot of the screen."""

    places = _places()
    lost = [pin for pin, place in places.shown if place.at is None]
    placed = places.moving or len(lost) < len(places.shown)
    config = renpy._context().store.config
    for pin, place in places.shown:
        at = place.at
        if at is None and placed:
            part = (lost.index(pin) + 0.5) / len(lost)
            at = (round(config.screen_width * part), round(config.screen_height * 0.88))
        pin.at = None if at is None else At(at, place.name)


def _moved(told):
    """The host has other positions, as JSON, for the places."""

    places = _places()
    told = json.loads(told)
    places.moving = told["moving"]
    for name, at in told["at"].items():
        if name in places.places:
            places.places[name].at = None if at is None else tuple(at)
    if places.shown is not None:
        _lay()


def _pick(name, close):
    """Shows the map until the player picks a place, or None to close it."""

    picture = _places().map(name)
    if picture is not None:
        picture = _text(picture)
        if not _rk_screen.loadable(picture):
            _rk_screen.warn("There is no picture %s for the map %r." % (picture, name))
    there = [p for p in _places().places.values() if p.map == name and not (p.hidden and p.hidden())]
    pins = [(Pin(p, p.condition is None or bool(p.condition())), p) for p in there]
    open = [(pin, p) for pin, p in pins if pin.open]
    # A map that leads nowhere can always be closed.
    close = close or all(p.refusal and _holds(p.refusal) for _, p in open)
    closes = renpy._Choice(renpy._translate("Close"), (), {}) if close else None
    items = [pin for pin, _ in open] + ([closes] if closes else [])
    shown = {
        "name": name,
        "picture": picture,
        "items": [pin for pin, _ in pins],
        "close": closes,
    }
    renpy.mode("screen")
    _places().shown = pins
    try:
        _lay()
        chosen = renpy._ask("place_map", items, [i.caption for i in items], kwargs=shown)
    finally:
        _places().shown = None
    return open[chosen][1] if chosen < len(open) else None


def go(name, close=True):
    """Lets the player pick a place and goes to its label. Closing the map
    goes back to the map that led straight to it, or to the place the
    player is at, or on in the story if the script did not tell. Returns
    True if a place refused, and the map is to be shown again."""

    store = renpy._context().store
    back = store.__dict__.get("_place_back")
    place = _pick(name, close)
    if place is None and back is not None:
        statement, store._place, store._place_back, store._map_over = back
        renpy.jump(statement)
    if place is None:
        place = _places().places.get(here())
        if place is None or place.label is None:
            return False
    elif place.refusal and _holds(place.refusal):
        who = place.refusal.get("who")
        renpy.say(who and who(), place.refusal["line"])
        store._place_back = back
        return True
    store._place_back = (_current(), here(), back, store.__dict__.get("_map_over"))
    store._map_over = None
    place_here(place.name)
    renpy.jump(place.label)


def _current():
    """The statement that runs."""

    return renpy._context().log.current.current


def open_over(name):
    """Shows a map over a `pick` that waits. The statement runs again for it
    (`waits`), so that going back through the story stops at both. Closing
    the map runs it once more."""

    store = renpy._context().store
    store._place_back = (_current(), here(), None, None)
    store._map_over = name
    renpy.jump(_current())


def waits():
    """The map that is over the `pick` that runs, until the player leaves
    it."""

    name = renpy._context().store.__dict__.get("_map_over")
    if name is not None and go(name):
        renpy.jump(_current())


def map_open(name, close=True):
    """`map open`: the player picks where to go, and the story goes there."""

    while go(name, close):
        pass


def statement(name, f):
    """Whether the statement runs again."""

    if name == "map open":
        return go(f["name"], "noclose" not in f)
    if name == "place here":
        place_here(f["name"])
    elif name == "map":
        _declare_map(f)
    else:
        _declare_place(f)
    return False
