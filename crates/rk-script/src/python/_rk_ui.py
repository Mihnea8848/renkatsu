# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""What screens are made of: the displayables a style or `add` names, the
values bars and inputs change, and the actions buttons run. They have the
names and the behaviour Ren'Py documents; they are written here, not
copied.
"""

import sys

import _rk_revertable
import _rk_subst
from _rk_style import Color, expand, settle, split_state


def _renpy():
    return sys.modules["renpy"]


def _context():
    return _renpy()._context()


def _store():
    return _context().store


def _rk_screen():
    return sys.modules["_rk_screen"]


def _rk_play():
    return sys.modules["_rk_play"]


# Displayables.

class Displayable(object):
    """Something to show. Its keyword arguments are style properties."""

    def __init__(self, **properties):
        self.properties = properties

    def _kind(self, find, state):
        """What it is for the host, and its children."""
        return {"is": "null"}, []

    def _style(self):
        return self.properties

    def _live(self):
        return sys.modules["_rk_pictures"].Still(self)

    def __eq__(self, other):
        return type(self) is type(other) and self.__dict__ == other.__dict__

    __hash__ = object.__hash__


class Null(Displayable):
    def __init__(self, width=0, height=0, **properties):
        super(Null, self).__init__(**properties)
        self.width = width
        self.height = height

    def _style(self):
        return dict({"xsize": self.width, "ysize": self.height}, **self.properties)


class Solid(Displayable):
    def __init__(self, color, **properties):
        super(Solid, self).__init__(**properties)
        self.color = Color(color)

    def _kind(self, find, state):
        return {"is": "solid", "color": list(self.color)}, []


class Plate(Displayable):
    """A box for a background: it can have a line around it, a slant, a tail
    as a speech bubble has, and dots that grow across it."""

    def __init__(self, color, line=0, line_color="#000", radius=0, slant=0, tail=None, dots=None, dot_size=9,
                 dot_angle=0, dot_range=(0.0, 1.0), shadow=None, **properties):
        super(Plate, self).__init__(**properties)
        self.plate = {"color": list(Color(color)), "line": float(line), "line_color": list(Color(line_color)),
                      "radius": float(radius), "slant": float(slant)}
        if tail is not None:
            at, width, height, lean = tuple(tail) + (0,) * (4 - len(tail))
            self.plate["tail"] = {"at": at, "width": float(width), "height": float(height), "lean": float(lean)}
        if dots is not None:
            start, end = dot_range
            if start == end:
                raise ValueError("The dots of a Plate need a range to grow in, not from %r to %r." % (start, end))
            self.plate["dots"] = {"color": list(Color(dots)), "size": float(dot_size), "angle": float(dot_angle),
                                  "from": start, "to": end}
        if shadow is not None:
            x, y, shade = shadow
            self.plate["shadow"] = [float(x), float(y), list(Color(shade))]

    def _kind(self, find, state):
        return dict(self.plate, **{"is": "plate"}), []


class Image(Displayable):
    """A picture file, `[prefix_]` in its name being the state."""

    def __init__(self, filename, **properties):
        super(Image, self).__init__(**properties)
        self.filename = filename
        # Its `crop` and `fit`, from the transform around it.
        self.part = {}

    def _kind(self, find, state):
        file = find([self.filename], state)
        return dict({"is": "image", "file": file}, **self.part) if file else {"is": "null"}, []


class Borders(object):
    def __init__(self, left=0, top=0, right=0, bottom=0, pad_left=0, pad_top=0, pad_right=0, pad_bottom=0):
        self.left, self.top, self.right, self.bottom = left, top, right, bottom
        self.pad_left, self.pad_top, self.pad_right, self.pad_bottom = pad_left, pad_top, pad_right, pad_bottom

    @property
    def padding(self):
        return (self.left + self.pad_left, self.top + self.pad_top, self.right + self.pad_right,
                self.bottom + self.pad_bottom)


class Frame(Displayable):
    """A picture whose borders keep their size while the rest stretches."""

    def __init__(self, image, left=0, top=0, right=None, bottom=None, xborder=0, yborder=0, tile=False,
                 bilinear=True, **properties):
        super(Frame, self).__init__(**properties)
        if isinstance(left, Borders):
            borders = (left.left, left.top, left.right, left.bottom)
        elif isinstance(left, (tuple, list)):
            borders = tuple(left)
        else:
            left, top = left or xborder, top or yborder
            borders = (left, top, left if right is None else right, top if bottom is None else bottom)
        self.image = image
        self.borders = borders
        self.tile = bool(tile)

    def _kind(self, find, state):
        image = self.image
        if isinstance(image, (Image, Solid)):
            if isinstance(image, Solid):
                return image._kind(find, state)
            image = image.filename
        names = image if isinstance(image, (list, tuple)) else [image]
        if len(names) == 1 and names[0].startswith("#"):
            return Solid(names[0])._kind(find, state)
        file = find(names, state)
        if not file:
            return {"is": "null"}, []
        return {"is": "frame", "file": file, "borders": list(self.borders), "tile": self.tile}, []


class Text(Displayable):
    def __init__(self, text, slow=None, scope=None, substitute=None, style="text", **properties):
        super(Text, self).__init__(**properties)
        self.text = text
        self.style = style
        self.substitute = substitute

    def _kind(self, find, state):
        text = self.text
        if self.substitute is not False:
            text = _rk_subst.substitute_value(str(text), _store())
        return {"is": "text", "text": text}, []

    def _style(self):
        style = _store().style.get(self.style)
        base = {}
        while style is not None:
            for layer in reversed(style._layers):
                base = dict(layer, **base)
            style = style._styles.parent(style)
        return dict(base, **self.properties)


class Transform(Displayable):
    """A child with a place, a size, colours and more. `function` may
    change them over time, for a picture (_rk_atl.Moving)."""

    def __init__(self, child=None, function=None, style=None, focus=None, default=False, reset=False, **properties):
        if reset:
            properties = dict({"_reset": True}, **properties)
        super(Transform, self).__init__(**properties)
        self.child = displayable(child) if child is not None else None
        self.function = function

    def __call__(self, child=None, take_state=True, **properties):
        return Transform(child if child is not None else self.child, self.function,
                         **dict(self.properties, **properties))

    def _live(self):
        return sys.modules["_rk_atl"].Moving(self, live(self.child))

    def _look(self):
        return look_of(self.properties)

    def _kind(self, find, state):
        look, child = self._look(), self.child
        part = part_of(self.properties)
        if part and isinstance(child, Image):
            child = Image(child.filename)
            child.part = part
            if look == PLAIN_LOOK:
                return child._kind(find, state)
        return look, [child] if child is not None else []

    def _style(self):
        return place_only(self.properties)


FITS = {"contain": "contain", "scale-down": "contain", "scale-up": "cover", "cover": "cover", "fill": "fill"}
PLAIN_LOOK = {"is": "transform", "alpha": 1.0, "zoom": [1.0, 1.0]}


def part_of(properties):
    """What part of a picture shows, and how it fills its space."""

    out = {}
    if properties.get("crop") is not None:
        out["crop"] = [n if isinstance(n, float) else int(n) for n in properties["crop"]]
    if properties.get("fit") is not None:
        if properties["fit"] not in FITS:
            raise ValueError("fit is one of %s, not %r." % (", ".join(FITS), properties["fit"]))
        out["fit"] = FITS[properties["fit"]]
    return out


def look_of(properties):
    """How see-through a transform is, and its size against its child's,
    across and down."""

    zoom = properties.get("zoom", 1.0)
    return {"is": "transform", "alpha": float(properties.get("alpha", 1.0)),
            "zoom": [float(zoom * properties.get("xzoom", 1.0)), float(zoom * properties.get("yzoom", 1.0))]}


class Fixed(Displayable):
    """Displayables over each other, each at its own place."""

    # Its own size, where it does not fill what there is.
    size = None

    def __init__(self, *children, **properties):
        super(Fixed, self).__init__(**properties)
        self.children = [displayable(c) for c in children]

    def add(self, child):
        self.children.append(displayable(child))

    def _live(self):
        return sys.modules["_rk_pictures"].Together(self)

    def _kind(self, find, state):
        return {"is": "fixed"}, self.children

    def _style(self):
        if self.size is None:
            return self.properties
        return dict({"xsize": self.size[0], "ysize": self.size[1]}, **self.properties)


def Composite(size, *args, **properties):
    """A picture of `size`, made of others, each after its place."""

    if len(args) % 2:
        raise Exception("Composite takes a size, then places and pictures by turns.")
    out = Fixed(*[Transform(shown, pos=tuple(at), anchor=(0, 0)) for at, shown in zip(args[0::2], args[1::2])],
                **properties)
    out.size = tuple(size)
    return out


def Crop(rect, child, **properties):
    return Transform(child, crop=tuple(rect), **properties)


def At(child, *transforms):
    """A picture with transforms, the last around the others."""

    child = displayable(child)
    for transform in transforms:
        child = around(transform, child)
    return child


def around(transform, child):
    """A transform with something in it. One with parameters is told which
    is the child; any other function takes it alone."""

    return transform(child=child) if isinstance(transform, Transform) else transform(child)


class DynamicDisplayable(Displayable):
    """What `function(st, at, ...)` gives: a picture, and how long until it
    is called again."""

    def __init__(self, function, *args, **kwargs):
        super(DynamicDisplayable, self).__init__()
        self.function = function
        self.args = args
        self.kwargs = kwargs

    def now(self, st, at):
        function = self.function
        if isinstance(function, str):
            function = _store().__dict__[function]
        made = function(st, at, *self.args, **self.kwargs)
        shown, wait = made if isinstance(made, tuple) else (made, None)
        return displayable(shown), wait

    def _live(self):
        return sys.modules["_rk_pictures"].Changing(self)

    def _now(self):
        return self.now(0.0, 0.0)[0] or Null()

    def _kind(self, find, state):
        return self._now()._kind(find, state)

    def _style(self):
        return self._now()._style()


def _switch(st, at, choices):
    for condition, shown in choices:
        # A condition may come from a save: only what the scripts say runs.
        if condition in (None, True, "True") or (_rk_subst.may_run(condition, whole=True)
                                                 and eval(condition, _store().__dict__)):
            return shown, None
    raise Exception("No condition of the ConditionSwitch is true.")


def ConditionSwitch(*args, predict_all=None, **properties):
    """The picture after the first condition that is true."""
    return DynamicDisplayable(_switch, tuple(zip(args[0::2], args[1::2])))


def _switch_shown(st, at, choices, layer):
    for name, shown in choices:
        if name is None or _renpy().showing(name, layer):
            return shown, None
    return None, None


def ShowingSwitch(*args, layer=None, predict_all=None, **properties):
    """The picture after the first image name that is shown."""
    return DynamicDisplayable(_switch_shown, tuple(zip(args[0::2], args[1::2])), layer)


def live(shown):
    """A displayable as it runs on the screen; None for none."""
    return shown._live() if shown is not None else None


PLACE = frozenset("xpos ypos xanchor yanchor xoffset yoffset xminimum yminimum xmaximum ymaximum xfill yfill".split())


def place_only(properties):
    """The properties that place and size, of a transform's."""

    out = {}
    for name, value in properties.items():
        split = split_state(name)
        if split is not None and all(n in PLACE for n, _ in expand(split[1], None) or [("", 0)]):
            out[name] = value
    return out


def displayable(value):
    """What Ren'Py makes of a value given as a displayable: a colour, a
    file, an image's name, or a displayable as it is."""

    if value is None or isinstance(value, Displayable):
        return value
    if isinstance(value, Color):
        return Solid(value)
    if isinstance(value, str):
        if value.startswith("#"):
            return Solid(value)
        context = _context()
        name = " ".join(value.split())
        if name in context.images:
            image = context.images[name]
            return displayable(image.run(context.store.__dict__))
        file = sys.modules["_rk_screen"].image_file(name)
        if file is not None:
            return Image(file)
        if "." in value or "/" in value:
            return Image(value)
        raise Exception("There is no image named %r." % (value,))
    if isinstance(value, (list, tuple)):
        # The first file of several that is there.
        return Frame(value) if all(isinstance(i, str) for i in value) else displayable(value[0])
    raise Exception("%r can not be shown on a screen." % (value,))


def settled(shown, state):
    """The simple properties of a displayable in a state."""
    return settle([shown._style()])[state]


# Actions.

class Action(_rk_revertable.RevertableObject):
    """What a button does: called on a click. A value it returns ends the
    interaction."""

    alt = None

    def get_sensitive(self):
        return True

    def get_selected(self):
        return False

    def get_tooltip(self):
        return None

    def periodic(self, st):
        return None

    def predict(self):
        return None

    def unhovered(self):
        return None

    def __call__(self):
        raise NotImplementedError

    def __eq__(self, other):
        return type(self) is type(other) and self.__dict__ == other.__dict__

    __hash__ = object.__hash__


def run(action, *args, **kwargs):
    """Runs an action, or a list of them in order; gives the last value
    one returned."""

    if action is None:
        return None
    if isinstance(action, (list, tuple)):
        result = None
        for i in action:
            value = run(i, *args, **kwargs)
            if value is not None:
                result = value
        return result
    return action(*args, **kwargs)


def is_selected(action):
    if isinstance(action, (list, tuple)):
        for i in action:
            if isinstance(i, SelectedIf):
                return i.get_selected()
        return any(is_selected(i) for i in action)
    return bool(action.get_selected()) if isinstance(action, Action) else False


def is_sensitive(action):
    if isinstance(action, (list, tuple)):
        for i in action:
            if isinstance(i, SensitiveIf):
                return i.get_sensitive()
        return all(is_sensitive(i) for i in action)
    return bool(action.get_sensitive()) if isinstance(action, Action) else True


class NullAction(Action):
    def __call__(self):
        return None


class Return(Action):
    """Ends the interaction, `call screen` giving `value`."""

    def __init__(self, value=None):
        self.value = value

    def __call__(self):
        return True if self.value is None else self.value


class Jump(Action):
    def __init__(self, label):
        self.label = label

    def __call__(self):
        _renpy().jump(self.label)


class Call(Action):
    def __init__(self, label, *args, **kwargs):
        self.label = label
        self.args = args
        self.kwargs = kwargs

    def __call__(self):
        _renpy().call(self.label, *self.args, **self.kwargs)


def _changes(transition):
    """An action's own transition, if it has one."""
    if transition is not None:
        _renpy().transition(transition)


class Show(Action):
    _transient = False

    def __init__(self, screen, transition=None, *args, **kwargs):
        self.screen = screen
        self.transition = transition
        self.args = args
        self.kwargs = kwargs

    def __call__(self):
        _renpy().show_screen(self.screen, *self.args, _transient=self._transient, **self.kwargs)
        _changes(self.transition)

    def get_selected(self):
        return _renpy().get_screen(self.screen) is not None


class ShowTransient(Show):
    """Shows a screen until the interaction ends."""
    _transient = True


class Hide(Action):
    def __init__(self, screen=None, transition=None, _layer=None):
        self.screen = screen
        self.transition = transition

    def __call__(self):
        screen = self.screen
        if screen is None:
            current = _context().current_screen
            screen = current.tag if current is not None else None
        if screen is not None:
            _renpy().hide_screen(screen)
            _changes(self.transition)


class ToggleScreen(Show):
    def __call__(self):
        if self.get_selected():
            _renpy().hide_screen(self.screen)
            _changes(self.transition)
        else:
            super(ToggleScreen, self).__call__()


class Function(Action):
    """Calls a function; the value it returns ends the interaction."""

    def __init__(self, callable, *args, **kwargs):
        self.callable = callable
        self.args = args
        self.kwargs = kwargs
        self.update_screens = kwargs.pop("_update_screens", True)

    def __call__(self):
        return self.callable(*self.args, **self.kwargs)


class If(object):
    """`true` if the expression is true, else `false`."""

    def __new__(cls, expression, true=None, false=None):
        return true if expression else false


class _Around(Action):
    def __init__(self, action):
        self.action = action

    def __call__(self):
        return run(self.action) if isinstance(self.action, (Action, list, tuple)) else None


class SelectedIf(_Around):
    def get_selected(self):
        return is_selected(self.action) if isinstance(self.action, (Action, list, tuple)) else bool(self.action)

    def get_sensitive(self):
        return is_sensitive(self.action) if isinstance(self.action, (Action, list, tuple)) else True


class SensitiveIf(_Around):
    def get_sensitive(self):
        return is_sensitive(self.action) if isinstance(self.action, (Action, list, tuple)) else bool(self.action)

    def get_selected(self):
        return is_selected(self.action) if isinstance(self.action, (Action, list, tuple)) else False


class InvertSelected(_Around):
    def get_selected(self):
        return not is_selected(self.action)

    def get_sensitive(self):
        return is_sensitive(self.action)


class Rollback(Action):
    def __init__(self, force=False):
        self.force = force

    def __call__(self):
        _renpy().rollback(force=self.force)

    def get_sensitive(self):
        return _renpy().can_rollback()


class RollForward(Action):
    """Goes forward again after going back, with the answer given then."""

    def __call__(self):
        _context().forward = True
        return True

    def get_sensitive(self):
        return _renpy().roll_forward_info() is not None


class Skip(Action):
    """Starts skipping what was read before, or stops. `fast` shows
    nothing on the way."""

    def __init__(self, fast=False, confirm=False):
        self.fast = fast

    def __call__(self):
        context = _context()
        if context.skipping:
            context.skipping = None
            return
        context.skipping = "fast" if self.fast else "slow"
        context.menu = None

    def get_selected(self):
        return bool(_context().skipping)

    def get_sensitive(self):
        return bool(_context().skipping) or _rk_play().may_skip()


class HoldSkip(Action):
    """The skip key: skips while it is held."""

    def __init__(self, on):
        self.on = on

    def __call__(self):
        _context().skipping = "slow" if self.on else None


class ShowMenu(Action):
    """Opens the game menu at a screen, with the game held behind it."""

    def __init__(self, screen=None, *args, **kwargs):
        self.screen = screen
        self.transition = kwargs.pop("_transition", False)
        self.args = args
        self.kwargs = kwargs

    def _name(self):
        name = self.screen or _store().__dict__.get("_game_menu_screen", None) or "save"
        return next((n for n in (name, name + "_screen") if _rk_screen().has_screen(n)), None)

    def __call__(self):
        context = _context()
        config = context.store.config
        if context.menu is not None:
            usual = config.intra_transition
        elif context.store.__dict__.get("main_menu"):
            usual = config.main_game_transition or config.intra_transition
        else:
            usual = config.enter_transition
        context.skipping = None
        context.menu = []
        _rk_screen().show_screen(self._name(), *self.args, **self.kwargs)
        _changes(usual if self.transition is False else self.transition)

    def get_selected(self):
        return any(s.name == self._name() for s in _context().menu or [])

    def get_sensitive(self):
        return self._name() is not None


class RestartStatement(Action):
    def __call__(self):
        raise _renpy()._RollbackRequest(0, True)


class Notify(Action):
    def __init__(self, message):
        self.message = message

    def __call__(self):
        _renpy().notify(self.message)


class With(Action):
    """Shows a transition."""

    def __init__(self, transition):
        self.transition = transition

    def __call__(self):
        _changes(self.transition)


# What data actions and values read and set.

class _Field(object):
    def __init__(self, object, field):
        self.object = object
        self.field = field

    def get(self):
        value = self.object
        for part in self.field.split("."):
            value = getattr(value, part)
        return value

    def set(self, value):
        target, _, field = self.field.rpartition(".")
        owner = self.object
        for part in target.split(".") if target else ():
            owner = getattr(owner, part)
        setattr(owner, field, value)

    def __eq__(self, other):
        return type(self) is type(other) and self.__dict__ == other.__dict__

    __hash__ = object.__hash__


class _Variable(_Field):
    """A variable of the store, `name` or `other_store.name`."""

    def __init__(self, name):
        self.field = name

    @property
    def object(self):
        return _store()


class _Dict(_Field):
    def get(self):
        return self.object[self.field]

    def set(self, value):
        self.object[self.field] = value


class _ScreenVariable(_Field):
    """A variable of the screen the button is on."""

    def __init__(self, name):
        self.field = name
        self.object = _context().current_variables

    def get(self):
        shown = self.object if self.object is not None else _context().current_variables
        if shown is None or self.field not in shown:
            raise Exception("The screen has no variable %s. Give it one with `default %s = ...`."
                            % (self.field, self.field))
        return shown[self.field]

    def set(self, value):
        self.get()
        (self.object if self.object is not None else _context().current_variables)[self.field] = value


class _LocalVariable(_ScreenVariable):
    """A variable of the used screen the button is in."""

    def __init__(self, name):
        self.field = name
        self.object = _context().current_local


class _Set(Action):
    def __init__(self, place, value):
        self.place = place
        self.value = value

    def __call__(self):
        self.place.set(self.value)

    def get_selected(self):
        return self.place.get() == self.value


class _Toggle(Action):
    def __init__(self, place, true_value=None, false_value=None):
        self.place = place
        self.true_value = true_value
        self.false_value = false_value

    def _on(self):
        value = self.place.get()
        return value == self.true_value if self.true_value is not None else bool(value)

    def __call__(self):
        if self.true_value is None and self.false_value is None:
            self.place.set(not self._on())
        else:
            self.place.set(self.false_value if self._on() else self.true_value)

    def get_selected(self):
        return self._on()


class _PreferencePlace(object):
    """A preference, looked up when it is needed: a save must not hold
    the preferences themselves."""

    def __init__(self, name):
        self.name = name

    def get(self):
        return getattr(_store().preferences, self.name)

    def set(self, value):
        setattr(_store().preferences, self.name, value)


class _MixerPlace(object):
    """A volume, or whether it is off, of some of the player's mixers."""

    def __init__(self, what, mixers):
        self.what = what
        self.mixers = mixers

    def get(self):
        preferences = _store().preferences
        if self.what == "mute":
            return all(preferences.get_mute(m) for m in self.mixers)
        return preferences.get_volume(self.mixers[0])

    def set(self, value):
        preferences = _store().preferences
        for mixer in self.mixers:
            if self.what == "mute":
                preferences.set_mute(mixer, value)
            else:
                preferences.set_volume(mixer, value)


def SetMixer(mixer, volume):
    return _Set(_MixerPlace("volume", (mixer,)), volume)


def MixerValue(mixer):
    return _PlaceValue(_MixerPlace("volume", (mixer,)), 1.0, style="slider")


def _mixers(mixer):
    return tuple(mixer) if isinstance(mixer, (list, tuple)) else (mixer,)


def SetMute(mixer, mute):
    return _Set(_MixerPlace("mute", _mixers(mixer)), mute)


def ToggleMute(mixer):
    return _Toggle(_MixerPlace("mute", _mixers(mixer)))


class _Shown(Action):
    """A choice that is not the player's here: its button takes no clicks."""

    def __init__(self, place, value):
        self.place = place
        self.value = value

    def __call__(self):
        return None

    def get_selected(self):
        return self.place.get() == self.value

    def get_sensitive(self):
        return False


class _Cycle(Action):
    def __init__(self, place, values, reverse=False, loop=True):
        self.place = place
        self.values = list(values)
        self.reverse = reverse
        self.loop = loop

    def _next(self):
        values = self.values[::-1] if self.reverse else self.values
        value = self.place.get()
        at = values.index(value) + 1 if value in values else 0
        if at >= len(values):
            return (True, values[0]) if self.loop else (False, None)
        return True, values[at]

    def __call__(self):
        there, value = self._next()
        if there:
            self.place.set(value)

    def get_sensitive(self):
        return bool(self.values) and self._next()[0]


class _Increment(Action):
    def __init__(self, place, amount=1):
        self.place = place
        self.amount = amount

    def __call__(self):
        self.place.set(self.place.get() + self.amount)


def _data_actions():
    """SetVariable, ToggleField and the rest: each way to change a value,
    for each place one can be."""

    places = {
        "Variable": (_Variable, 1), "Field": (_Field, 2), "Dict": (_Dict, 2),
        "ScreenVariable": (_ScreenVariable, 1), "LocalVariable": (_LocalVariable, 1),
    }
    ways = {"Set": _Set, "Toggle": _Toggle, "Cycle": _Cycle, "Increment": _Increment}
    out = {}
    for way, base in ways.items():
        for where, (place, count) in places.items():
            def init(self, *args, _base=base, _place=place, _count=count, **kwargs):
                names = {"name": 0, "object": 0, "dict": 0, "field": 1, "key": 1}
                where = list(args[:_count])
                for name in [n for n in kwargs if n in names and len(where) < _count]:
                    where.append(kwargs.pop(name))
                _base.__init__(self, _place(*where), *args[_count:], **kwargs)
            name = way + where
            out[name] = type(name, (base,), {"__init__": init, "__module__": __name__})
    return out


DATA_ACTIONS = _data_actions()
globals().update(DATA_ACTIONS)


class AddToSet(Action):
    def __init__(self, set, value):
        self.set = set
        self.value = value

    def __call__(self):
        if isinstance(self.set, list):
            self.set.append(self.value)
        else:
            self.set.add(self.value)

    def get_selected(self):
        return self.value in self.set

    def get_sensitive(self):
        return self.value not in self.set


class RemoveFromSet(Action):
    def __init__(self, set, value):
        self.set = set
        self.value = value

    def __call__(self):
        if self.value in self.set:
            self.set.remove(self.value)

    def get_selected(self):
        return self.value not in self.set

    def get_sensitive(self):
        return self.value in self.set


class ToggleSetMembership(Action):
    def __init__(self, set, value):
        self.set = set
        self.value = value

    def __call__(self):
        if self.value in self.set:
            self.set.remove(self.value)
        elif isinstance(self.set, list):
            self.set.append(self.value)
        else:
            self.set.add(self.value)

    def get_selected(self):
        return self.value in self.set


# Values for bars and inputs.

class Adjustment(object):
    """The value of a bar and how far it goes."""

    def __init__(self, range=1, value=0, step=None, page=None, changed=None, adjustable=None, ranged=None,
                 force_step=False, raw_changed=None):
        self.range = range
        self.value = value
        self.step = step
        self.page = page
        self.changed = changed
        self.adjustable = adjustable if adjustable is not None else changed is not None
        self.force_step = force_step

    def change(self, value):
        value = max(0, min(self.range, value))
        if self.force_step and self.step:
            value = round(float(value) / self.step) * self.step
        if isinstance(self.range, int):
            value = int(value)
        if value == self.value:
            return None
        self.value = value
        return self.changed(value) if self.changed is not None else None


class BarValue(_rk_revertable.RevertableObject):
    alt = "Bar"
    force_step = False

    def get_adjustment(self):
        raise NotImplementedError

    def get_style(self):
        return "bar", "vbar"


class StaticValue(BarValue):
    def __init__(self, value=0.0, range=1.0):
        self.value = value
        self.range = range

    def get_adjustment(self):
        return Adjustment(range=self.range, value=self.value, adjustable=False)


class AnimatedValue(StaticValue):
    """Shows its value at once for now."""

    def __init__(self, value=0.0, range=1.0, delay=1.0, old_value=None):
        StaticValue.__init__(self, value, range)


class _PlaceValue(BarValue):
    def __init__(self, place, range, max_is_zero=False, style="bar", offset=0, step=None, action=None,
                 force_step=False):
        self.place = place
        self.range = range
        self.max_is_zero = max_is_zero
        self.style = style
        self.offset = offset
        self.step = step
        self.action = action
        self.force_step = force_step

    def changed(self, value):
        if self.max_is_zero:
            value = 0 if value == self.range else value + 1
        self.place.set(value + self.offset)
        return run(self.action)

    def get_adjustment(self):
        value = self.place.get() - self.offset
        if self.max_is_zero:
            value = self.range if value == 0 else value - 1
        return Adjustment(range=self.range, value=value, changed=self.changed, step=self.step,
                          force_step=self.force_step)

    def get_style(self):
        return self.style, "v" + self.style


class _PlaceInput(object):
    """A value an input shows and changes."""

    default = True
    editable = True
    returnable = False

    def __init__(self, place, default=True, returnable=False):
        self.place = place
        self.default = default
        self.returnable = returnable
        self.on = default

    def active(self):
        """Whether what is typed goes there now."""
        return self.on and self.editable

    def get_text(self):
        return str(self.place.get())

    def set_text(self, s):
        self.place.set(s)

    def enter(self):
        return self.get_text() if self.returnable else None

    def Enable(self):
        return _SwitchInput(self, True)

    def Disable(self):
        return _SwitchInput(self, False)

    def Toggle(self):
        return _SwitchInput(self, None)


class _SwitchInput(Action):
    """Lets an input take what is typed, or stops it."""

    def __init__(self, value, on):
        self.value = value
        self.on = on

    def __call__(self):
        self.value.on = self.on if self.on is not None else not self.value.on

    def get_selected(self):
        return self.value.active()

    def get_sensitive(self):
        return bool(self.value.editable)


InputValue = _PlaceInput


def _values():
    """VariableValue, FieldInputValue and the rest."""

    places = {
        "Variable": (_Variable, 1), "Field": (_Field, 2), "Dict": (_Dict, 2),
        "ScreenVariable": (_ScreenVariable, 1), "LocalVariable": (_LocalVariable, 1),
    }
    out = {}
    for where, (place, count) in places.items():
        for end, base in (("Value", _PlaceValue), ("InputValue", _PlaceInput)):
            def init(self, *args, _base=base, _place=place, _count=count, **kwargs):
                _base.__init__(self, _place(*args[:_count]), *args[_count:], **kwargs)
            name = where + end
            out[name] = type(name, (base,), {"__init__": init, "__module__": __name__})
    return out


VALUES = _values()
globals().update(VALUES)


def _music():
    return sys.modules["_rk_sound"]


class Play(Action):
    """Plays a sound file on a channel. Its button is selected while a
    channel of music plays it."""

    def __init__(self, channel, file, selected=None, **kwargs):
        self.channel = channel
        self.file = file
        self.selected = selected
        self.kwargs = kwargs

    def __call__(self):
        _music().play(self.file, channel=self.channel, **self.kwargs)

    def get_selected(self):
        shown = _music().is_music(self.channel) if self.selected is None else self.selected
        return bool(shown) and _music().get_playing(self.channel) == self.file


class Queue(Action):
    """Plays a sound file after what plays on a channel."""

    def __init__(self, channel, file, **kwargs):
        self.channel = channel
        self.file = file
        self.kwargs = kwargs

    def __call__(self):
        _music().queue(self.file, channel=self.channel, **self.kwargs)


class Stop(Action):
    """Stops a channel."""

    def __init__(self, channel, **kwargs):
        self.channel = channel
        self.kwargs = kwargs

    def __call__(self):
        _music().stop(channel=self.channel, **self.kwargs)


class PauseAudio(Action):
    """Holds a channel, lets it go on, or changes between the two."""

    def __init__(self, channel, value=True):
        self.channel = channel
        self.value = value

    def __call__(self):
        held = _music().get_pause(self.channel)
        _music().set_pause(not held if self.value == "toggle" else self.value, self.channel)

    def get_selected(self):
        held = _music().get_pause(self.channel)
        return held if self.value == "toggle" else held == bool(self.value)


class Later(Action):
    """An action of a part of the game's menus that does not work yet: its
    buttons are there, but take no clicks."""

    def __init__(self, *args, **kwargs):
        self.given = (args, kwargs)

    def get_sensitive(self):
        return False

    def __call__(self):
        return None

    # As a value for a bar or a text.
    def get_adjustment(self):
        return Adjustment()

    def get_style(self):
        return "bar", "vbar"

    def get_text(self):
        return ""

    def set_text(self, s):
        return None

    def enter(self):
        return None

    def Toggle(self):
        return self

    Enable = Disable = Toggle


# Preferences that are on or off, by Ren'Py's names: the field, and the
# words for on and off.
# By name: the field, and each value's name.
_SWITCHES = {
    "auto-forward": ("afm_enable", {"enable": True, "disable": False}),
    "skip": ("skip_unseen", {"all": True, "seen": False}),
    "after choices": ("skip_after_choices", {"skip": True, "stop": False}),
    "transitions": ("transitions", {"all": 2, "some": 1, "none": 0}),
    "wait for voice": ("wait_voice", {"enable": True, "disable": False}),
    "show empty window": ("show_empty_window", {"show": True, "hide": False}),
    "voice sustain": ("voice_sustain", {"enable": True, "disable": False}),
    "voice after game menu": ("voice_after_game_menu", {"enable": True, "disable": False}),
    "display": ("fullscreen", {"fullscreen": True, "window": False, "any window": False}),
}
_MIXERS = {"main": "main", "music": "music", "sound": "sfx", "voice": "voice"}
ALL_MIXERS = ("main", "music", "sfx", "voice")
_AMOUNTS = {"text speed": ("text_cps", 200), "auto-forward time": ("afm_time", 30)}


def Preference(name, value=None, range=None):
    """An action or a bar's value for one of the player's preferences.
    Those of what the game's menus do not have yet take no clicks."""

    name = name.lower()
    if name in _SWITCHES:
        field, values = _SWITCHES[name]
        if name == "display" and not _context().window:
            return _Shown(_PreferencePlace(field), values.get(value, True))
        if value == "toggle":
            on, *_, off = values.values()
            return _Toggle(_PreferencePlace(field), on, off)
        if value in values:
            return _Set(_PreferencePlace(field), values[value])
    if name in _AMOUNTS:
        field, most = _AMOUNTS[name]
        if value is None:
            return _PlaceValue(_PreferencePlace(field), range or most, max_is_zero=True, style="slider")
        return _Set(_PreferencePlace(field), value)
    which, _, what = name.rpartition(" ")
    mixer = which[6:] if which.startswith("mixer ") else _MIXERS.get(which)
    if what == "volume" and mixer:
        return MixerValue(mixer) if value is None else SetMixer(mixer, value)
    if what == "mute" and (mixer or which == "all"):
        mixers = ALL_MIXERS if which == "all" else (mixer,)
        if value == "toggle":
            return ToggleMute(mixers)
        if value in ("enable", "disable"):
            return SetMute(mixers, value == "enable")
    return Later(name, value)


def SideImage(prefix_tag="side"):
    """The speaker's side image. A 3D character has none."""
    return Null()


def GetTooltip(screen=None, last=False):
    return None


def GamepadExists(test=True):
    return False


def CurrentScreenName():
    shown = _context().current_screen
    return shown.name if shown is not None else None


LATER = """
    Help Screenshot HideInterface OpenURL
    Language Replay EndReplay RollbackToIdentifier
    AudioPositionValue
    """.split()
LATER_ACTIONS = {name: type(name, (Later,), {"__module__": __name__}) for name in LATER}
globals().update(LATER_ACTIONS)


STORE_NAMES = dict({
    name: globals()[name] for name in """
        Null Solid Plate Image Borders Frame Text Transform Color Fixed Composite Crop At DynamicDisplayable
        ConditionSwitch ShowingSwitch
        Action NullAction Return Jump Call Show ShowTransient Hide ToggleScreen Function If SelectedIf SensitiveIf
        InvertSelected Rollback RollForward Skip ShowMenu Preference RestartStatement Notify With AddToSet RemoveFromSet ToggleSetMembership
        SetMixer SetMute ToggleMute MixerValue Play Queue Stop PauseAudio SideImage GetTooltip CurrentScreenName GamepadExists
        BarValue StaticValue AnimatedValue InputValue
    """.split()
}, LiveComposite=Composite, LiveCrop=Crop, **DATA_ACTIONS, **VALUES, **LATER_ACTIONS)
