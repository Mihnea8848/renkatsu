# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""2D pictures in a story: `image`, `scene`, `show` and `hide`, layers and
the camera over them, with the rules of Ren'Py's (display/scenelists.py,
display/image.py, display/movetransition.py, MIT).

What is shown is in the stage as `Picture`s, which never change: what was
shown, how, and when, in seconds the story has waited (`stage.clock`). What
runs is made from them, and made again after a rollback or a load. The 3D
view is one picture of the layer `master`, over those that `scene` shows
and under the others."""

import random
import sys

import _rk_atl
import _rk_ui
from _rk_revertable import RevertableDict, RevertableList

# The layer of the 3D view.
MASTER = "master"

# Layers the host draws itself, over every picture.
OWN_LAYERS = ("screens", "transient")

FIELDS = {
    # Its layer and tag; no tag for the layer itself.
    "layer": MASTER, "tag": None,
    # The image's name, or a displayable the story made.
    "name": (), "what": None,
    # Its transforms, the innermost first, then the ATL of its statement.
    "at": (), "atl": None,
    "zorder": 0,
    # Under the 3D view.
    "back": False,
    # The values the transforms begin with, the outermost first.
    "start": None,
    # When its transforms began, its image was put in, and its tag came.
    "since": 0.0, "placed": 0.0, "first": 0.0,
    # What it was told since: (when, event) each.
    "events": (),
    # "hide" or "replaced" while it stays for a last move.
    "leaving": None,
    "key": 0,
}


class Picture(object):
    """Something that is shown. It does not change: `but` gives another."""

    def __init__(self, **fields):
        self.__dict__.update(fields)

    def but(self, **fields):
        return Picture(**dict(self.__dict__, **fields))


for _name, _value in FIELDS.items():
    setattr(Picture, _name, _value)


def _renpy():
    return sys.modules["renpy"]


def _context():
    return _renpy()._context()


def _screen():
    return sys.modules["_rk_screen"]


def _size():
    return _rk_atl._screen_size()


# What runs: the leaves of a picture.

class Still(_rk_atl.Live):
    """A file, a colour, a text, or anything a screen can show."""

    def __init__(self, shown):
        self.shown = shown
        self.style = _rk_ui.settled(shown, "insensitive_")

    def place(self):
        get = self.style.get
        return tuple(get(n) for n in _rk_atl.SPOT) + (get("xoffset") or 0, get("yoffset") or 0)

    def node(self):
        shown = self.shown
        kind, _ = shown._kind(_screen()._find_file, "insensitive_")
        if type(shown) is _rk_ui.Solid:
            return {"is": "color", "color": [c / 255.0 for c in kind["color"]]}
        if type(shown) is _rk_ui.Image:
            return {"is": "image", "file": kind["file"]} if kind["is"] == "image" else {"is": "nothing"}
        if type(shown) is _rk_ui.Null:
            return {"is": "nothing", "size": [float(shown.width), float(shown.height)]}
        return {"is": "screen", "node": _screen().shown_node(shown, "insensitive_")}

    def files(self):
        node = self.node() if type(self.shown) is _rk_ui.Image else {}
        return [node["file"]] if "file" in node else []


def _placed(live, node=None):
    """Something with its place, for the host."""

    xpos, ypos, xanchor, yanchor, xoffset, yoffset = live.place()
    at = [_rk_atl.pair(0 if v is None else v) for v in (xpos, ypos, xanchor, yanchor)]
    out = {"at": at, "of": live.node() if node is None else node}
    if xoffset or yoffset:
        out["offset"] = [float(xoffset), float(yoffset)]
    return out


class Together(_rk_atl.Live):
    """Several over each other."""

    def __init__(self, shown):
        self.style = _rk_ui.settled(shown, "insensitive_")
        self.size = shown.size
        self.children = [_rk_ui.live(c) for c in shown.children if c is not None]

    place = Still.place

    def update(self, st, at, told):
        for child in self.children:
            child.update(st, at, told)

    def node(self):
        out = {"is": "fixed", "of": [_placed(c) for c in self.children]}
        if self.size is not None:
            out["size"] = [float(v) for v in self.size]
        return out

    def event(self, name):
        for child in self.children:
            child.event(name)

    def handles(self, event):
        return any(c.handles(event) for c in self.children)

    def leave(self, kind):
        for child in self.children:
            child.leave(kind)

    def stays(self):
        return any(c.stays() for c in self.children)

    def files(self):
        return [f for c in self.children for f in c.files()]


class Changing(_rk_atl.Live):
    """What a function gives, called again when it says."""

    def __init__(self, shown):
        self.shown = shown
        self.now = None
        self.again = 0.0

    def update(self, st, at, told):
        if self.again is None or st >= self.again:
            shown, wait = self.shown.now(st, at)
            if self.child is None or shown is not self.now and shown != self.now:
                self.now, self.child = shown, _rk_ui.live(shown)
            # One with nothing to say is asked at each interaction.
            self.again = st + wait if wait is not None else None
        if self.again is not None:
            told(max(0.0, self.again - st))
        if self.child is not None:
            self.child.update(st, at, told)

    def node(self):
        return self.child.node() if self.child is not None else {"is": "nothing"}

    def place(self):
        return self.child.place() if self.child is not None else super(Changing, self).place()

    def files(self):
        return self.child.files() if self.child is not None else []


class ParameterizedText(_rk_ui.Displayable):
    """An image that shows the words after its name: `show text "Hello"`."""

    def __init__(self, style="default", **properties):
        super(ParameterizedText, self).__init__(**properties)
        self.style = style

    def saying(self, text):
        return _rk_ui.Text(text, style=self.style, **self.properties)

    def _kind(self, find, state):
        return self.saying("")._kind(find, state)


def _said(name):
    """The words an image shows, and its name without them; None if the
    name has none."""

    if name[-1][-1:] not in ("'", '"') or len(name) < 2:
        return None
    image = _context().images.get(" ".join(name[:-1]))
    image = image and image.run(_context().store.__dict__)
    if not isinstance(image, ParameterizedText):
        return None
    import _rk_statements
    return image.saying(_rk_statements.py_eval(name[-1])), name[:-1]


class SnowBlossom(_rk_ui.Displayable):
    """Many of one picture that fall, or rise, over the whole screen: snow,
    rain, petals."""

    def __init__(self, d, count=10, border=50, xspeed=(20, 50), yspeed=(100, 200), start=0, fast=False,
                 horizontal=False, rotate=False, distribution="linear", animation=False, **properties):
        super(SnowBlossom, self).__init__(**properties)
        self.shown = _rk_ui.displayable(d)
        self.count = count
        self.border = border
        self.xspeed = xspeed
        self.yspeed = yspeed
        self.start = start
        self.fast = fast
        # Along the screen rather than down it.
        self.along = bool(horizontal or rotate)

    def _live(self):
        return Falling(self)


class Falling(_rk_atl.Live):
    """A SnowBlossom. Where each one is comes from the time alone, so it
    goes on in the same way after a rollback."""

    def __init__(self, shown):
        self.shown = shown
        self.child = _rk_ui.live(shown.shown)
        self.st = 0.0
        self.style = _rk_ui.settled(shown, "insensitive_")

    place = Still.place

    def update(self, st, at, told):
        self.st = st
        self.child.update(st, at, told)
        told(0.0)

    def files(self):
        return self.child.files()

    def node(self):
        s = self.shown
        width, height = _size()
        if s.along:
            width, height = height, width
        spots = []
        for number in range(int(s.count)):
            pick = random.Random(number * 7919 + 17)

            def ranged(value):
                return pick.uniform(*value) if isinstance(value, (tuple, list)) else value

            begins = 0.0 if s.fast or number == 0 else pick.uniform(0.0, s.start)
            t = self.st - begins
            if t < 0:
                continue
            # Each time it has crossed the screen it is another one.
            way = height + 2.0 * s.border
            down = ranged(s.yspeed) or 1.0
            lap = way / abs(down)
            t += lap * pick.random() if s.fast else 0.0
            turn, t = divmod(t, lap)
            pick = random.Random(number * 7919 + int(turn) * 104729 + 31)
            across = ranged(s.xspeed)
            # It passes the screen at some height, not only begins above it.
            x = pick.uniform(0.0, width) - across * lap * pick.random() + across * t
            y = -s.border + t * down if down > 0 else height + s.border + t * down
            spots.append((y, x) if s.along else (x, y))
        if not spots:
            return {"is": "nothing"}
        node = self.child.node()
        return {"is": "fixed", "of": [{"at": [(x, 0.0), (y, 0.0), (0.0, 0.0), (0.0, 0.0)], "of": node}
                                      for x, y in spots]}


class _Running(_rk_ui.Displayable):
    """Something that runs already, for a transform to be put around it."""

    def __init__(self, run):
        super(_Running, self).__init__()
        self.run = run

    def _live(self):
        return self.run


class LayerNow(_rk_atl.Live):
    """All a layer shows, as big as the screen."""

    def __init__(self):
        self.placed = []

    def node(self):
        return {"is": "fixed", "of": self.placed}


class Run(object):
    """A picture that runs."""

    def __init__(self, picture):
        self.picture = p = picture
        self.layer = LayerNow() if p.tag is None else None
        shown = _Running(self.layer) if p.tag is None else self.shown(p)
        inner = shown
        for transform in p.at:
            shown = _rk_ui.around(transform, shown)
        if p.atl is not None:
            shown = _rk_atl.ATLTransform(p.atl, child=shown)
        if shown is inner or not isinstance(shown, _rk_ui.Transform):
            shown = _rk_ui.Transform(shown)
        self.live = shown._live()
        if p.start:
            self.give(p.start)
        self.inner().child_since = p.placed - p.since
        self.time = p.since
        self.waits = []
        # At its start it hears what happens first. Then it moves, from
        # that very moment, however late it is made again.
        began = False
        for when, event in p.events:
            if when > p.since:
                if not began:
                    self.to(p.since)
                    began = True
                self.to(when)
            self.tell(event)
        if not began:
            self.to(p.since)

    @staticmethod
    def shown(p):
        return p.what if p.what is not None else _rk_ui.displayable(" ".join(p.name))

    def tell(self, event):
        if event in ("hide", "replaced"):
            self.live.leave(event)
        else:
            self.live.event(event)

    def to(self, clock):
        """Brings it to a time of the story."""

        self.time = max(self.time, clock)
        self.waits = []
        self.live.update(self.time - self.picture.since, self.time - self.picture.first, self.waits.append)

    def inner(self):
        """The transform whose child is the image itself."""

        live = self.live
        count = len(self.picture.at) + (self.picture.atl is not None)
        while count > 1 and isinstance(live.child, _rk_atl.Moving):
            live = live.child
            count -= 1
        return live

    def data(self):
        """The values of its transforms, for what replaces it."""

        out, live = [], self.live
        while isinstance(live, _rk_atl.Moving):
            out.append(live.state.data())
            live = live.child
        return tuple(out)

    def give(self, data):
        live = self.live
        for values in data:
            if not isinstance(live, _rk_atl.Moving):
                break
            old = _rk_atl.State()
            old.__dict__.update(values)
            live.state.take(old)
            live = live.child

    def put(self, picture, clock):
        """Goes on with another image inside its transforms."""

        self.to(clock)
        self.picture = picture
        inner = self.inner()
        inner.child = _rk_ui.live(self.shown(picture))
        inner.child_since = inner.st


def run_of(context, picture, clock):
    """What runs of a picture, at a time."""

    run = context.running.get(picture.key)
    if run is None or run.picture is not picture or run.time > clock + 1e-6:
        run = context.running[picture.key] = Run(picture)
    run.to(clock)
    return run


# Images by name.

class Ready(object):
    """A value where a script's code may be."""

    def __init__(self, value):
        self.value = value

    def run(self, scope):
        return self.value


def image(name, d):
    """`renpy.image`: gives a displayable a name."""

    if d is None:
        raise Exception("An image can not be None.")
    if not _context().starting:
        raise Exception("Images are named in init blocks, before the story starts.")
    name = name if isinstance(name, str) else " ".join(name)
    _context().images[" ".join(name.split())] = Ready(_rk_ui.displayable(d))


def copy_images(old, new):
    """Gives each image whose name starts with `old` one with `new`."""

    old, new = _words(old), _words(new)
    images = _context().images
    for name in list(images):
        words = _words(name)
        if words[:len(old)] == old:
            images[" ".join(new + words[len(old):])] = images[name]


def _words(name):
    return tuple(name.split()) if isinstance(name, str) else tuple(name)


def tags(context):
    """The attributes of each image, by tag."""

    _screen().image_file("")
    count = (len(context.images), len(context.image_files))
    if context.image_tags is None or context.image_tags[0] != count:
        found = {}
        for name in list(context.images) + list(context.image_files):
            words = tuple(name.split())
            if words:
                found.setdefault(words[0], {})[words[1:]] = True
        context.image_tags = (count, found)
    return context.image_tags[1]


def choose(tag, required, optional, name):
    """The image of a tag with all the required attributes, and as many of
    the others as there is one with (display/image.py)."""

    most, found = -1, []
    for attributes in tags(_context()).get(tag, {}):
        if not all(a in required or a in optional for a in attributes):
            continue
        if sum(a in required for a in attributes) != len(required):
            continue
        count = len(set(attributes))
        if count > most:
            most, found = count, []
        if count == most:
            found.append((tag,) + attributes)
    if len(found) > 1:
        raise Exception("\"%s\" may be any of these images: %s." % (
            " ".join(name), ", ".join(" ".join(f) for f in found)))
    return found[0] if found else None


def resolve(layer, key, name):
    """The image that a name with attributes means, given what its tag
    shows. None if there is none."""

    context = _context()
    f = _config("adjust_attributes", {}).get(name[0]) or _config("adjust_attributes", {}).get(None)
    if f is not None:
        name = tuple(f(name))
    if name[1:] in tags(context).get(name[0], {}):
        return name
    defaults = context.store._stage.attributes.get((layer, key))
    if defaults is None:
        callbacks = _config("default_attribute_callbacks", {})
        f = callbacks.get(name[0]) or callbacks.get(None)
        defaults = f(name) if f is not None else ()
    optional, required = list(defaults), []
    for a in name[1:]:
        if a.startswith("-"):
            optional = [o for o in optional if o != a[1:]]
            required = [r for r in required if r != a[1:]]
        else:
            required.append(a)
    return choose(name[0], required, optional, name)


def _config(name, default=None):
    value = getattr(_context().store.config, name, None)
    return default if value is None else value


def layer_of(layer, tag):
    """The layer something goes on."""

    if layer is None:
        layer = _config("tag_layer", {}).get(tag) or _config("default_tag_layer", MASTER)
    if layer not in _config("layers"):
        raise Exception("There is no layer named %s." % (layer,))
    if layer in OWN_LAYERS:
        raise Exception("Pictures can not go on the layer %s: it is for screens." % layer)
    return layer


def add_layer(layer, above=None, below=None, menu_clear=True, sticky=None):
    """`renpy.add_layer`: a layer more, over or under another."""

    layers = _config("layers")
    if layer in layers:
        return
    if (above is None) == (below is None):
        raise Exception("add_layer needs a layer to be above or below, one of them.")
    index = layers.index(above if above is not None else below)
    layers.insert(index + (above is not None), layer)


# Showing and hiding.

def _find(stage, layer, tag, zorder=None, behind=()):
    """Where a picture goes, where the one of its tag is or None, and how
    high it is."""

    pictures = stage.pictures
    there = next((i for i, p in enumerate(pictures) if p.layer == layer and p.tag == tag and not p.leaving), None)
    if zorder is None:
        zorder = pictures[there].zorder if there is not None else _config("tag_zorder", {}).get(tag, 0)
    for i, p in enumerate(pictures):
        if p.layer != layer:
            continue
        if p.zorder > zorder:
            return i, there, zorder
        if p.zorder == zorder and not p.leaving and (p.tag == tag or p.tag in behind):
            return i, there, zorder
    return len(pictures), there, zorder


def _leave(context, index, kind):
    """A picture is hidden or replaced. True if it stays for a last move."""

    stage = context.store._stage
    p = stage.pictures[index]
    run = run_of(context, p, stage.clock)
    if run.live.handles(kind):
        gone = p.but(leaving=kind, events=p.events + ((stage.clock, kind),))
        run.tell(kind)
        run.picture = gone
        run.to(stage.clock)
        if run.live.stays():
            stage.pictures[index] = gone
            return True
    context.running.pop(p.key, None)
    del stage.pictures[index]
    return False


def _transforms(at_list):
    if at_list is None:
        return ()
    out = tuple(at_list) if isinstance(at_list, (list, tuple)) else (at_list,)
    for a in out:
        if not callable(a):
            hint = " Only characters are placed at a spot." if type(a).__name__ == "Spot" else ""
            raise TypeError("A picture is shown at a transform, not %r.%s" % (a, hint))
    return out


def show(name, at_list=(), layer=None, what=None, zorder=None, tag=None, behind=(), atl=None, back=False,
         transient=False, munge_name=True):
    """`renpy.show`: shows an image, in place of the one of its tag."""

    context = _context()
    if context.starting:
        raise Exception("Nothing can be shown while init code runs.")
    stage = context.store._stage
    name = _words(name)
    key = tag or name[0]
    layer = layer_of(layer, key)
    at = _transforms(at_list) or _transforms(_config("tag_transform", {}).get(key))
    said = _said(name) if what is None else None
    if what is not None:
        what = _rk_ui.displayable(what)
    elif said is not None:
        what, name = said
    else:
        name = resolve(layer, key, name) or name
        if " ".join(name) not in context.images and _screen().image_file(" ".join(name)) is None:
            what = _missing(name)
    behind = (behind,) if isinstance(behind, str) else tuple(behind)
    back = back or (zorder or 0) < 0 or any(b in context.actors for b in behind)
    clock = stage.clock
    # One that was leaving goes at once.
    for i in reversed(range(len(stage.pictures))):
        p = stage.pictures[i]
        if p.leaving and p.layer == layer and p.tag == key:
            if run_of(context, p, clock).live.state.show_cancels_hide:
                context.running.pop(p.key, None)
                del stage.pictures[i]
    index, there, zorder = _find(stage, layer, key, zorder, behind)
    old = stage.pictures[there] if there is not None else None
    if old is not None:
        run = run_of(context, old, clock)
        if not at and atl is None:
            # Its transforms go on, with the new image in them.
            events = old.events + (((clock, "replace"),) if run.live.handles("replace") else ())
            new = old.but(name=name, what=what, zorder=zorder, placed=clock, events=events)
            run.put(new, clock)
            run.tell("replace")
        else:
            new = Picture(layer=layer, tag=key, name=name, what=what, at=at, atl=atl, zorder=zorder,
                          back=back or old.back, start=run.data(), since=clock, placed=clock, first=old.first,
                          events=((clock, "replace"),), key=_next_key(stage))
        kept = there
        if new.key == old.key:
            del stage.pictures[there]
        elif _leave(context, there, "replaced"):
            kept = None
        if kept is not None and index > kept:
            index -= 1
    else:
        plain = not at and atl is None and not (what is not None and isinstance(what, _rk_ui.Transform))
        new = Picture(layer=layer, tag=key, name=name, what=what, at=at, atl=atl, zorder=zorder, back=back,
                      start=_default_state(context) if plain else None, since=clock, placed=clock, first=clock,
                      events=((clock, "show"),), key=_next_key(stage))
    stage.pictures.insert(index, new)
    stage.attributes[(layer, key)] = name[1:]


def _next_key(stage):
    stage.shown += 1
    return stage.shown


def _missing(name):
    """What shows in place of an image that is not there: its name."""

    name = " ".join(name)
    near = [" ".join((t,) + a) for t, all_ in tags(_context()).items() for a in all_]
    import difflib
    near = difflib.get_close_matches(name, near, 1)
    text = "There is no image named %s.%s" % (name, " Is it %s?" % near[0] if near else "")
    _renpy()._tell_once(text)
    return _rk_ui.Text(text, substitute=False, color="#ff4040", xpos=0.0, ypos=0.0, xanchor=0.0, yanchor=0.0)


def _default_state(context):
    """Where a picture without a transform goes: config.default_transform."""

    default = _config("default_transform")
    if default is None:
        return None
    live = default._live()
    live.update(0.0, 0.0, lambda wait: None)
    return (live.state.data(),)


def hide(name, layer=None):
    """`renpy.hide`: hides the image of a tag."""

    context = _context()
    if context.starting:
        raise Exception("Nothing can be hidden while init code runs.")
    stage = context.store._stage
    tag = _words(name)[0]
    layer = layer_of(layer, tag)
    _, there, _ = _find(stage, layer, tag)
    stage.attributes.pop((layer, tag), None)
    if there is not None:
        _leave(context, there, "hide")


def clear(layer):
    """Everything on a layer goes at once, as `scene` has it."""

    context = _context()
    stage = context.store._stage
    kept = [p for p in stage.pictures if p.layer != layer]
    if len(kept) != len(stage.pictures):
        stage.pictures = RevertableList(kept)
    for key in [k for k in stage.attributes if k[0] == layer]:
        del stage.attributes[key]
    stage.moved.pop(layer, None)


# Layers that move, and the camera over each.

def show_layer_at(at_list, layer=MASTER, reset=None, camera=False, atl=None):
    """`show layer ... at` and `camera ... at`."""

    context = _context()
    stage = context.store._stage
    layer = layer_of(layer or MASTER, None)
    table = stage.cameras if camera else stage.moved
    at = _transforms(at_list)
    old = table.pop(layer, None)
    if not at and atl is None:
        return
    if reset is None:
        reset = not camera
    clock = stage.clock
    start = run_of(context, old, clock).data() if old is not None and not reset else None
    table[layer] = Picture(layer=layer, at=at, atl=atl, start=start, since=clock, placed=clock, first=clock,
                           events=((clock, "show"),), key=_next_key(stage))


def _show_layer_statement(layer, at, atl, camera):
    show_layer_at(at, layer=layer, camera=camera, atl=("show", atl) if atl else None)


def _show_statement(name, what=None, tag=None, at=(), layer=None, zorder=None, behind=(), atl=None, back=False):
    """The `show` statement, and the picture of a `scene` statement."""

    show(name, at_list=at, layer=layer, what=what, zorder=zorder, tag=tag, behind=behind,
         atl=("show", atl) if atl else None, back=back)


# What a story asks about what is shown.

def showing(name, layer=None):
    """Whether an image is shown whose name starts with these words."""

    name = _words(name)
    context = _context()
    if name and name[0] in context.actors:
        on = context.store._stage.character(name[0], create=False)
        return on is not None and all(a in on.attributes for a in name[1:])
    layer = layer_of(layer, name[0])
    stage = context.store._stage
    if _find(stage, layer, name[0])[1] is None:
        return False
    return stage.attributes.get((layer, name[0]), ())[:len(name) - 1] == name[1:]


def get_showing_tags(layer=MASTER, sort=False):
    shown = [p.tag for p in _context().store._stage.pictures if p.layer == layer and not p.leaving]
    return shown if sort else _context().store.set(shown)


def get_attributes(tag, layer=None, if_hidden=None):
    context = _context()
    stage = context.store._stage
    on = stage.character(tag, create=False) if tag in context.actors else None
    if on is not None:
        return tuple(on.attributes)
    layer = layer_of(layer, tag)
    if _find(stage, layer, tag)[1] is None:
        return if_hidden
    return stage.attributes.get((layer, tag), if_hidden)


def get_zorder_list(layer):
    return [(p.tag, p.zorder) for p in _context().store._stage.pictures if p.layer == layer and not p.leaving]


def change_zorder(layer, tag, zorder):
    context = _context()
    stage = context.store._stage
    _, there, _ = _find(stage, layer, tag)
    if there is None:
        return
    p = stage.pictures[there]
    del stage.pictures[there]
    index, _, _ = _find(stage, layer, tag, zorder)
    new = p.but(zorder=zorder)
    run = context.running.get(p.key)
    if run is not None:
        run.picture = new
    stage.pictures.insert(index, new)


def get_at_list(name, layer=None):
    tag = _words(name)[0]
    stage = _context().store._stage
    there = _find(stage, layer_of(layer, tag), tag)[1]
    return list(stage.pictures[there].at) if there is not None else None


def set_tag_attributes(name, layer=None):
    name = _words(name)
    _context().store._stage.attributes[(layer_of(layer, name[0]), name[0])] = name[1:]


def has_image(name, exact=False):
    """Whether there is an image of this name, or one it may mean."""

    name = _words(name)
    known = tags(_context()).get(name[0], {}) if name else {}
    if name[1:] in known:
        return True
    return not exact and any(all(a in attributes for a in name[1:]) for attributes in known)


def list_images():
    return sorted(" ".join((tag,) + a) for tag, all_ in tags(_context()).items() for a in all_)


def get_available_image_tags():
    return sorted(tags(_context()))


def get_available_image_attributes(tag, attributes=()):
    known = tags(_context()).get(tag, {})
    return [a for a in known if all(i in a for i in attributes)]


def can_show(name, layer=None, tag=None):
    name = _words(name)
    key = tag or name[0]
    try:
        return resolve(layer_of(layer, key), key, name)
    except Exception:
        return None


def scene(layer=MASTER, tag=None):
    """`renpy.scene`: hides everything on a layer."""

    if layer is None or layer == MASTER:
        _renpy()._clear_scene()
    else:
        clear(layer_of(layer, tag))
        _renpy()._scene_ran(layer)


def get_registered_image(name):
    name = " ".join(_words(name))
    return _rk_ui.displayable(name) if has_image(name, exact=True) else None


# Attributes on a line that is said.

def say_attributes(tag, attributes, temporary):
    """A line's attributes for a speaker who is a picture. Gives what puts
    the `@` ones back after the line, or None."""

    context = _context()
    stage = context.store._stage
    layer = layer_of(None, tag)

    def change(words):
        name = (tag,) + words
        if _find(stage, layer, tag)[1] is None:
            stage.attributes[(layer, tag)] = (resolve(layer, tag, name) or name)[1:]
            return
        found = resolve(layer, tag, name) or name
        if found[1:] != stage.attributes.get((layer, tag)):
            show(name, layer=layer)

    if attributes:
        change(attributes)
    if not temporary:
        return None
    kept = stage.attributes.get((layer, tag), ())
    change(temporary)

    def back():
        there = _find(stage, layer, tag)[1]
        if there is None:
            stage.attributes[(layer, tag)] = kept
        elif stage.attributes.get((layer, tag)) != kept:
            show((tag,) + kept, layer=layer)

    return back


# What the host draws.

def _layers():
    return [n for n in _config("layers") if n not in OWN_LAYERS]


def look(context, seconds, first=False):
    """All pictures, `seconds` after the interaction began, as the host
    reads them (crate::pictures::Pictures); None where there are none and
    the 3D view is as it is."""

    stage = context.store._stage
    if not (stage.pictures or stage.moved or stage.cameras or stage.flat or context.moving):
        return None
    clock = stage.clock + seconds
    waits, files, placed = [], [] if first else None, []
    for layer in _layers():
        entries = _merged(context, layer, clock, seconds, waits) or _entries(context, layer, clock, waits, files)
        if layer == MASTER:
            view = (False, {"at": [(0.0, 0.0)] * 4, "of": {"is": "scene"}})
            entries = [e for e in entries if e[0]] + [view] + [e for e in entries if not e[0]]
        entries = [entry for _, entry in entries]
        for table in (stage.moved, stage.cameras):
            if layer in table:
                run = run_of(context, table[layer], clock)
                run.layer.placed = entries
                waits.extend(run.waits)
                entries = [_placed(run.live)]
        placed.extend(entries)
    out = {"look": {"is": "fixed", "of": placed}, "size": list(_size()), "flat": stage.flat}
    if waits:
        out["next"] = max(0.0, min(waits))
    if files:
        out["soon"] = sorted(set(files))
    return out


def _entries(context, layer, clock, waits, files):
    out = []
    for p in context.store._stage.pictures:
        if p.layer != layer:
            continue
        run = run_of(context, p, clock)
        if p.leaving and not run.live.stays():
            continue
        waits.extend(run.waits)
        if files is not None:
            files.extend(run.live.files())
        out.append((p.back, dict(_placed(run.live), tag=p.tag)))
    return out


def over(context):
    """An interaction ends: its time has passed for the pictures."""

    stage = context.store.__dict__.get("_stage")
    elapsed, context.elapsed = context.elapsed, 0.0
    context.moving = None
    if stage is None:
        return
    if stage.pictures or stage.moved or stage.cameras:
        if elapsed > 0.0:
            stage.clock += elapsed
        for i in reversed(range(len(stage.pictures))):
            p = stage.pictures[i]
            if p.leaving and not run_of(context, p, stage.clock).live.stays():
                context.running.pop(p.key, None)
                del stage.pictures[i]
        used = {p.key for p in stage.pictures}
        used.update(p.key for table in (stage.moved, stage.cameras) for p in table.values())
        for key in [k for k in context.running if k not in used]:
            del context.running[key]
    context.before = seen(stage)


def seen(stage):
    return tuple(p for p in stage.pictures if not p.leaving)


# Transitions that move pictures from where they were to where they are.

class Way(object):
    """How pictures come in or go out: from or to a transform's place, or
    growing or shrinking."""

    def __init__(self, transform=None, zoom=None, time_warp=None):
        self.transform = transform
        self.zoom = zoom
        self.time_warp = time_warp


def move(context, transition):
    """The interaction that begins shows a move from the last one."""
    context.moving = (transition, context.before)


def _merged(context, layer, clock, seconds, waits):
    """The pictures of a layer in a move: those that stay between their
    places, those that come, and those that go."""

    if context.moving is None:
        return None
    m, before = context.moving
    if layer not in m.layers or seconds >= m.delay:
        return None
    waits.append(0.0)
    old = [p for p in before if p.layer == layer]
    new = [p for p in context.store._stage.pictures if p.layer == layer]
    known = {p.tag: p for p in old}
    tags_ = {p.tag for p in new if not p.leaving}
    done = min(1.0, seconds / m.delay)
    out, did = [], set()

    def run(p):
        r = run_of(context, p, clock)
        waits.extend(r.waits)
        return r.live

    def paced(warp):
        return float(warp(done)) if warp is not None else done

    def between(p, drawn, start, end, part):
        placed = _placed(end, drawn)
        placed["from"] = {k: v for k, v in _placed(start, {}).items() if k != "of"}
        placed["part"] = part
        out.append((p.back, placed))

    def passing(p, way, leaving):
        if way is None:
            if not leaving:
                out.append((p.back, _placed(run(p))))
            return
        live, part = run(p), paced(way.time_warp)
        if way.zoom is not None:
            a, b = way.zoom
            zoom = max(0.0, a + (b - a) * part)
            out.append((p.back, _placed(live, {"is": "transform", "zoom": [zoom, zoom], "of": live.node()})))
            return
        away = _rk_ui.around(way.transform, _Running(live))._live()
        away.update(clock - p.since, clock - p.first, lambda wait: None)
        if leaving:
            between(p, live.node(), live, away, part)
        else:
            between(p, live.node(), away, live, part)

    while old or new:
        if old and old[0].tag in did:
            old.pop(0)
            continue
        if old and old[0].tag not in tags_:
            p = old.pop(0)
            did.add(p.tag)
            passing(p, m.leave, True)
            continue
        if not new:
            old.pop(0)
            continue
        p = new.pop(0)
        if p.leaving:
            if run(p).stays():
                out.append((p.back, _placed(run(p))))
            continue
        did.add(p.tag)
        was = known.get(p.tag)
        if was is None:
            passing(p, m.enter, False)
        elif was is p or was.key == p.key:
            out.append((p.back, _placed(run(p))))
        else:
            start, end = run(was), run(p)
            between(p, (start if m.old else end).node(), start, end, paced(m.time_warp))
    return out


# What each story starts with.

def _still(context, name, **values):
    """A transform that only sets values, as a `transform` statement
    makes."""

    origin = ("transform", "renpy", name)
    raw = (0, False, [("line", 0, (None, None, None), [(k, Ready(v)) for k, v in values.items()], [], [], None,
                       None)])
    context.atl[origin] = (raw, None)
    return _rk_atl.ATLTransform(origin, raw)


SPOTS = {
    "left": (0.0, 0.0, 1.0, 1.0), "right": (1.0, 1.0, 1.0, 1.0), "center": (0.5, 0.5, 1.0, 1.0),
    "truecenter": (0.5, 0.5, 0.5, 0.5), "topleft": (0.0, 0.0, 0.0, 0.0), "topright": (1.0, 1.0, 0.0, 0.0),
    "top": (0.5, 0.5, 0.0, 0.0), "offscreenleft": (0.0, 1.0, 1.0, 1.0), "offscreenright": (1.0, 0.0, 1.0, 1.0),
}


def begin(context):
    """What a new game knows of its pictures."""

    # ATL by where it is in the scripts: (its block, its parameters).
    context.atl = {}
    # What runs of each picture, by its key.
    context.running = {}
    # The attributes of each image tag, once looked up.
    context.image_tags = None
    # How long the interaction has run, what the last one showed, and the
    # move between them.
    context.elapsed = 0.0
    context.before = ()
    context.moving = None
    context.images["black"] = Ready(_rk_ui.Solid("#000"))


def fill(context, store, config):
    """The names of the store and of `config`."""

    d = store.__dict__
    for name, (xpos, xanchor, ypos, yanchor) in SPOTS.items():
        d[name] = _still(context, name, xpos=xpos, xanchor=xanchor, ypos=ypos, yanchor=yanchor)
    d["reset"] = _still(context, "reset", _reset=True)
    d["default"] = _still(
        context, "default", alpha=1.0, rotate=None, zoom=1.0, xzoom=1.0, yzoom=1.0, alignaround=(0, 0),
        subpixel=False, xsize=None, ysize=None, fit=None, crop=None, xpos=0.5, xanchor=0.5, ypos=1.0, yanchor=1.0)
    d["SnowBlossom"] = SnowBlossom
    d["ParameterizedText"] = ParameterizedText
    context.images["text"] = Ready(ParameterizedText(style="centered_text"))
    d.update(_rk_atl.STORE_NAMES)
    config.default_transform = d["default"]
    config.layers = RevertableList([MASTER, "transient", "screens", "overlay"])
    config.default_tag_layer = MASTER
    for name in ("tag_layer", "tag_transform", "tag_zorder", "adjust_attributes", "default_attribute_callbacks"):
        setattr(config, name, RevertableDict())


def stage_fields(stage):
    """The pictures of a stage, where it has none yet."""

    have = stage.__dict__
    for name, make in (("pictures", RevertableList), ("attributes", RevertableDict), ("moved", RevertableDict),
                       ("cameras", RevertableDict)):
        if name not in have:
            setattr(stage, name, make())
    if "clock" not in have:
        # Seconds the story has waited, and how many were shown so far.
        stage.clock = 0.0
        stage.shown = 0
        # `scene` closed the 3D scene: only its characters show.
        stage.flat = False


RENPY_NAMES = {f.__name__: f for f in (
    image, copy_images, show, hide, scene, add_layer, show_layer_at, showing, get_showing_tags, get_attributes,
    get_zorder_list, change_zorder, get_at_list, set_tag_attributes, has_image, list_images,
    get_available_image_tags, get_available_image_attributes, can_show, get_registered_image)}
RENPY_NAMES["layer_at_list"] = show_layer_at

# What a save may make again.
KINDS = [Picture, SnowBlossom, ParameterizedText]
