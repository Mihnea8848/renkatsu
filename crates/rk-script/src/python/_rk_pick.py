# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""`pick`: the player clicks on something in the scene or the picture."""

import renpy
import _rk_subst

MARKS = ("talk", "look", "exit", "use", "none")


class Target(object):
    """Something to pick. The `pick` screen gets these, each with an
    `action`.

    `name` is a thing of the scene, or None for an actor or a picture,
    which has a `tag`. `caption` and `mark` are None where the script gives
    none: a hotspot has its own then."""

    def __init__(self, name=None, caption=None, mark=None, area=None, tag=None):
        if tag is None and not isinstance(name, str):
            raise TypeError("Something to pick is a name of the scene or an actor, not %r." % (name,))
        if caption is not None and not isinstance(caption, str):
            raise TypeError("A caption is text, not %r." % (caption,))
        if mark is not None and mark not in MARKS:
            raise ValueError("There is no mark %r. It is one of: %s." % (mark, ", ".join(MARKS)))
        if area is not None:
            area = tuple(area)
            if len(area) != 4 or not all(isinstance(n, (int, float)) for n in area):
                raise ValueError("An area is (x, y, width, height), not %r." % (area,))
        self.name = name
        self.tag = tag
        self.caption = caption
        self.mark = mark
        self.area = area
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


def target(what, caption=None, mark=None, area=None):
    """Something for `renkatsu.pick`: a name of the scene or an actor, with
    the options that a line of the statement takes."""

    if isinstance(what, Target):
        return what
    tag = getattr(what, "tag", None)
    return Target(what if tag is None else None, caption, mark, area, tag)


def pick(targets):
    """Waits for the player to pick one, and returns its place in the list.
    None if none of them is there."""

    store = renpy._context().store
    items = []
    for index, item in enumerate(targets):
        if not item.there:
            continue
        shown = Target(item.name, item.caption, item.mark, item.area, item.tag)
        if shown.caption is not None:
            shown.caption = _rk_subst.substitute(renpy._filtered(shown.caption), store)[0]
        items.append((index, shown))
    if not items:
        return None
    names = [t.caption or t.tag or t.name for _, t in items]
    renpy.mode("screen")
    return items[renpy._ask("pick", [t for _, t in items], names)][0]


def statement(items):
    """`items` are (index, tag, name, caption, mark, area)."""

    targets = [Target(name, caption, mark, area, tag) for _, tag, name, caption, mark, area in items]
    chosen = pick(targets)
    return None if chosen is None else items[chosen][0]
