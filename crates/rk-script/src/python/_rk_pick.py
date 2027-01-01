# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""`pick`: the player clicks on something in the scene or the picture."""

import os

import renpy
import _rk_hud
import _rk_place
import _rk_screen
import _rk_subst

MARKS = ("talk", "look", "exit", "use", "none")
HIGHLIGHTS = ("always", "hover", "never")


class Target(object):
    """Something to pick. The `pick` screen gets these, each with an
    `action`.

    `name` is a thing of the scene, or None for an actor or a picture,
    which has a `tag`. The screen gets a `caption`, a `mark` and a
    `highlight` for each; until then they are None where the script gives
    none. `color` is that of
    the character's name or of the scene's hotspot, else the accent."""

    def __init__(self, name=None, caption=None, mark=None, area=None, tag=None, highlight=None):
        if tag is None and not isinstance(name, str):
            raise TypeError("Something to pick is a name of the scene or an actor, not %r." % (name,))
        if caption is not None and not isinstance(caption, str):
            raise TypeError("A caption is text, not %r." % (caption,))
        if mark is not None and mark not in MARKS:
            raise ValueError("There is no mark %r. It is one of: %s." % (mark, ", ".join(MARKS)))
        if highlight is not None and highlight not in HIGHLIGHTS:
            raise ValueError("There is no highlight %r. It is one of: %s." % (highlight, ", ".join(HIGHLIGHTS)))
        if area is not None:
            area = tuple(area)
            if len(area) != 4 or not all(isinstance(n, (int, float)) for n in area):
                raise ValueError("An area is (x, y, width, height), not %r." % (area,))
        self.name = name
        self.tag = tag
        self.caption = caption
        self.mark = mark
        self.highlight = highlight
        self.area = area
        self.color = None
        self.action = None

    def __repr__(self):
        return "renkatsu.target(%r)" % (self.tag or self.name)

    @property
    def there(self):
        """Whether the player can see it, as far as the story knows."""

        if self.tag is None or self.area is not None:
            return True
        stage = renpy._context().store._stage
        return stage.character(self.tag, create=False) is not None or renpy.showing(self.tag)

    def thing(self):
        """Where it is, as the host reads it (crate::ui::Thing)."""

        if self.area is not None:
            return {"area": [_rk_screen._length(n) for n in self.area]}
        return {"name": self.name} if self.tag is None else {"tag": self.tag}


def _hotspots():
    """Those of the scene that is open, by their names in lower case."""

    context = renpy._context()
    scene = context.store._stage.scene
    if scene is None:
        return {}
    name = os.path.splitext(os.path.basename(scene))[0]
    return context.hotspots.get(name.lower(), {})


def _speaker(tag):
    """The name and the colour of the character that speaks for an image
    tag."""

    store = renpy._context().store
    own = getattr(store, tag, None)
    for value in [own] + list(vars(store).values()):
        if isinstance(value, renpy.Character) and isinstance(value.name, str):
            if value is own or value.image_tag == tag:
                color = value.properties.get("who_color", value.properties.get("color"))
                return _rk_subst.substitute(value.name, store)[0], color
    return tag.replace("_", " ").capitalize(), None


def _dressed(item):
    """`item` as the screen gets it, with what the script left out."""

    store = renpy._context().store
    caption, mark = item.caption, item.mark
    if caption is not None:
        caption = _rk_subst.substitute(renpy._filtered(caption), store)[0]
    if item.tag is not None:
        name, color = _speaker(item.tag)
        highlight = store.gui.character_highlight
        own = "talk" if item.tag in renpy._context().actors else "look"
    else:
        name, own, color, highlight = _hotspots().get(item.name.lower(), ("", "look", None, None))
    shown = Target(item.name, name or item.name if caption is None else caption, mark or own, item.area, item.tag)
    shown.highlight = item.highlight or highlight or store.gui.highlight
    shown.color = color or store.gui.accent_color
    return shown


def target(what, caption=None, mark=None, area=None, highlight=None):
    """Something for `renkatsu.pick`: a name of the scene or an actor, with
    the options that a line of the statement takes."""

    if isinstance(what, Target):
        return what
    tag = getattr(what, "tag", None)
    return Target(what if tag is None else None, caption, mark, area, tag, highlight)


def pick(targets):
    """Waits for the player to pick one, and returns its place in the list.
    None if none of them is there."""

    _rk_place.waits()
    items = [(index, _dressed(item)) for index, item in enumerate(targets) if item.there]
    if not items:
        return None
    renpy.mode("screen")
    shown = [t for _, t in items]
    buttons = _rk_hud.buttons()
    if _rk_hud.shown():
        renpy.show_screen("pick_hud", _transient=True, buttons=buttons)
    chosen = renpy._ask("pick", shown + buttons, [t.caption for t in shown], kwargs={ "items": shown })
    if chosen >= len(items):
        _rk_hud.press(buttons[chosen - len(items)])
    return items[chosen][0]


def statement(items):
    """`items` are (index, tag, name, caption, mark, highlight, area)."""

    targets = [Target(name, caption, mark, area, tag, highlight) for _, tag, name, caption, mark, highlight, area in items]
    chosen = pick(targets)
    return None if chosen is None else items[chosen][0]
