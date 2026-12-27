# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The buttons that show with the time while the player picks something."""

import renpy
import _rk_host
import _rk_place


class Button(object):
    """A button that shows. The `pick_hud` screen gets these.

    `icon` is the name of an icon and `picture` a file, or both are None. So
    are `badge` and `badge_picture`. `key` is the key that presses it, or
    None."""

    def __init__(self, f):
        self.name = f["name"]
        self.caption = _rk_place._text(self.name)
        self.icon, self.picture = _rk_place._icon(_named(f))
        self.key = f.get("key")
        badge = f.get("badge")
        shown = badge is not None and _rk_place._holds(badge)
        self.badge, self.badge_picture = _rk_place._icon(badge.get("icon", "quest") if shown else None)
        self.map = f.get("map")
        self.jump = f.get("jump")
        self.call = f.get("call")
        self.action = None

    def __repr__(self):
        return "<hud button %r>" % self.name


def _named(f):
    """The icon a button names, else the one that is called as it is."""

    if "icon" in f:
        return f["icon"]
    name = "map" if "map" in f else f["name"].lower()
    return name if name in _rk_host.icons else None


def _declare(f):
    buttons = renpy._context().hud
    _rk_place._name(f["name"], "button")
    if any(b["name"] == f["name"] for b in buttons):
        raise Exception("The button %r is given twice." % f["name"])
    if not isinstance(f.get("key", ""), str):
        raise TypeError("A key is text such as \"b\", not %r." % (f["key"],))
    buttons.append(f)


def ready():
    """The game starts, or was loaded: all that is declared is known."""

    for f in renpy._context().hud:
        if "map" in f:
            _rk_place._places().map(f["map"])


def shown():
    return not renpy._context().store.__dict__.get("_hud_hidden", False)


def show():
    renpy._context().store._hud_hidden = False


def hide():
    """The time and the buttons do not show until `show`."""

    renpy._context().store._hud_hidden = True


def buttons():
    """Those that show now."""

    if not shown():
        return []
    return [Button(f) for f in renpy._context().hud if _rk_place._holds(f)]


def press(button):
    """Does what a button is for, and leaves the statement that waits."""

    if button.map is not None:
        _rk_place.open_over(button.map)
    if button.call is not None:
        renpy.call(button.call, from_current=True)
    renpy.jump(button.jump)


def statement(name, f):
    if name == "hud button":
        _declare(f)
    elif name == "hud show":
        show()
    else:
        hide()
