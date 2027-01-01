# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""Transforms and the ATL that moves them, with the names and the rules of
Ren'Py's (atl.py, display/transform.py, common/000atl.rpy, MIT).

A `Transform` or a `transform` statement says how something moves. `Moving`
is one that does: its values now, its child, and where its ATL is."""

import copy
import math
import random
import sys

import _rk_ui
from _rk_style import Color

# A repeat with no end stops here on its way to a time far off.
FAR = 15.0


def _context():
    return sys.modules["renpy"]._context()


# Positions: a part of the space there is, pixels, or both.

class position(object):
    """`absolute` pixels and a `relative` part of the space, added."""

    __slots__ = ("absolute", "relative")

    def __init__(self, absolute=0, relative=None):
        if relative is None:
            absolute, relative = pair(absolute)
        self.absolute = absolute
        self.relative = relative

    @staticmethod
    def from_any(value):
        return value if isinstance(value, position) else position(value)

    def simplify(self):
        if not self.relative:
            return sys.modules["_rk_screen"].absolute(self.absolute)
        return float(self.relative) if not self.absolute else self

    def __add__(self, other):
        a, r = pair(other)
        return position(self.absolute + a, self.relative + r)

    __radd__ = __add__

    def __neg__(self):
        return position(-self.absolute, -self.relative)

    def __sub__(self, other):
        return self + -position.from_any(other)

    def __rsub__(self, other):
        return -self + other

    def __mul__(self, by):
        return position(self.absolute * by, self.relative * by)

    __rmul__ = __mul__

    def __truediv__(self, by):
        return self * (1.0 / by)

    def __eq__(self, other):
        if other is None or isinstance(other, (str, tuple, list)):
            return False
        try:
            return (self.absolute, self.relative) == pair(other)
        except TypeError:
            return NotImplemented

    def __hash__(self):
        return hash((self.absolute, self.relative))

    def __reduce__(self):
        return (position, (self.absolute, self.relative))

    def __repr__(self):
        return "position(absolute=%r, relative=%r)" % (self.absolute, self.relative)


def pair(value):
    """(pixels, part) of a position."""

    if isinstance(value, position):
        return (value.absolute, value.relative)
    if type(value) is float:
        return (0.0, value)
    if isinstance(value, (int, float)):
        return (float(value), 0.0)
    raise TypeError("%r is not a position." % (value,))


def pixels(value, of):
    a, r = pair(value)
    return a + r * of


def _first(*values):
    for v in values:
        if v is not None:
            return v
    return None


# How time passes in a move. `_warper` has them all.

def _of_power(power):
    return lambda t: t ** power


def _expo(t):
    return 0.0 if t <= 0.0 else math.pow(2.0, 10.0 * (t - 1.0))


def _circ(t):
    return 1.0 - math.sqrt(max(0.0, 1.0 - t * t))


def _back(t):
    return t * t * (2.70158 * t - 1.70158)


def _elastic(t):
    # It ends with a spring; the start is that, turned around.
    u = 1.0 - t
    return -math.pow(2.0, -10.0 * u) * math.sin((u - 0.075) * 2.0 * math.pi / 0.3)


def _bounce(t):
    u = 1.0 - t
    for center, height, end in ((0.0, 0.0, 1.0), (1.5, 0.75, 2.0), (2.25, 0.9375, 2.5), (2.625, 0.984375, 9.0)):
        if u < end / 2.75:
            return 1.0 - (7.5625 * (u - center / 2.75) ** 2 + height)
    return 0.0


# Each begins slowly: Ren'Py's `easeout`. `easein` ends slowly.
_CURVES = {
    "quad": _of_power(2), "cubic": _of_power(3), "quart": _of_power(4), "quint": _of_power(5), "expo": _expo,
    "circ": _circ, "back": _back, "elastic": _elastic, "bounce": _bounce,
}


def _families():
    out = {}

    def add(name, warper):
        warper.__name__ = warper.__qualname__ = name
        out[name] = warper

    for name, curve in _CURVES.items():
        add("easeout_" + name, lambda t, f=curve: f(t))
        add("easein_" + name, lambda t, f=curve: 1.0 - f(1.0 - t))
        add("ease_" + name, lambda t, f=curve: f(t * 2.0) / 2.0 if t < 0.5 else 1.0 - f((1.0 - t) * 2.0) / 2.0)
    return out


def instant(t):
    return 1.0


def linear(x):
    return x


def pause(x):
    return 1.0 if x >= 1.0 else 0.0


def ease(x):
    return 0.5 - math.cos(math.pi * x) / 2.0


def easein(x):
    return math.cos((1.0 - x) * math.pi / 2.0)


def easeout(x):
    return 1.0 - math.cos(x * math.pi / 2.0)


WARPERS = dict({f.__name__: f for f in (instant, linear, pause, ease, easein, easeout)}, **_families())
# A save names them, as it does any function of a module.
globals().update(WARPERS)


# Matrices, for colours (`matrixcolor`) and for turns (`matrixtransform`).

class Matrix(object):
    """Four rows of four numbers."""

    # What it was made by, and how far that had come.
    origin = None

    def __init__(self, values):
        values = [float(v) for v in values]
        if len(values) == 9:
            values = values[:3] + [0.0] + values[3:6] + [0.0] + values[6:] + [0.0]
        if len(values) == 12:
            values += [0.0, 0.0, 0.0, 1.0]
        if len(values) != 16:
            raise ValueError("A Matrix has 9 or 16 numbers.")
        self.values = tuple(values)

    def __mul__(self, other):
        a, b = self.values, other.values
        return Matrix([sum(a[r * 4 + i] * b[i * 4 + c] for i in range(4)) for r in range(4) for c in range(4)])

    def __eq__(self, other):
        return isinstance(other, Matrix) and self.values == other.values

    def __hash__(self):
        return hash(self.values)

    @staticmethod
    def offset(x, y, z=0.0):
        return Matrix([1, 0, 0, x, 0, 1, 0, y, 0, 0, 1, z, 0, 0, 0, 1])

    @staticmethod
    def scale(x, y, z=1.0):
        return Matrix([x, 0, 0, 0, 0, y, 0, 0, 0, 0, z, 0, 0, 0, 0, 1])

    @staticmethod
    def rotate(x, y, z):
        (sx, cx), (sy, cy), (sz, cz) = ((math.sin(math.radians(a)), math.cos(math.radians(a))) for a in (x, y, z))
        about_x = Matrix([1, 0, 0, 0, 0, cx, -sx, 0, 0, sx, cx, 0, 0, 0, 0, 1])
        about_y = Matrix([cy, 0, sy, 0, 0, 1, 0, 0, -sy, 0, cy, 0, 0, 0, 0, 1])
        about_z = Matrix([cz, -sz, 0, 0, sz, cz, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1])
        return about_z * about_y * about_x


def _mix(a, b, done):
    return a + (b - a) * done


class _Maker(object):
    """Makes a Matrix, part of the way from one of its kind to itself."""

    def __init__(self, value=1.0):
        self.value = value

    def __call__(self, other, done):
        value = self.value
        if type(other) is type(self):
            value = _mix(other.value, value, done)
        return self.get(value)

    def get(self, value):
        raise NotImplementedError

    def __eq__(self, other):
        return type(self) is type(other) and self.__dict__ == other.__dict__

    __hash__ = object.__hash__


class ColorMatrix(_Maker):
    def __mul__(self, other):
        return _MultiplyMatrix(self, other)


class _MultiplyMatrix(ColorMatrix):
    def __init__(self, left, right):
        self.left = left
        self.right = right

    def __call__(self, other, done):
        same = type(other) is type(self)
        return (self.left(other.left if same else None, done if same else 1.0)
                * self.right(other.right if same else None, done if same else 1.0))


def _rows(red, green, blue, alpha=(0.0, 0.0, 0.0, 1.0)):
    return Matrix(tuple(red) + tuple(green) + tuple(blue) + tuple(alpha))


class IdentityMatrix(ColorMatrix):
    def __init__(self):
        super(IdentityMatrix, self).__init__(0.0)

    def get(self, value):
        return _rows((1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0))


class SaturationMatrix(ColorMatrix):
    def __init__(self, value, desat=(0.2126, 0.7152, 0.0722)):
        super(SaturationMatrix, self).__init__(value)
        self.desat = tuple(desat)

    def get(self, value):
        return _rows(*[[_mix(d, 1.0 if row == i else 0.0, value) for i, d in enumerate(self.desat)] + [0.0]
                       for row in range(3)])


class TintMatrix(ColorMatrix):
    def __init__(self, color):
        self.color = Color(color)

    def __call__(self, other, done):
        r, g, b = self.color.rgb
        a = self.color.alpha
        if type(other) is type(self):
            old = other.color.rgb + (other.color.alpha,)
            r, g, b, a = (_mix(x, y, done) for x, y in zip(old, (r, g, b, a)))
        return _rows((r * a, 0, 0, 0), (0, g * a, 0, 0), (0, 0, b * a, 0), (0, 0, 0, a))


class BrightnessMatrix(ColorMatrix):
    def get(self, value):
        return _rows((1, 0, 0, value), (0, 1, 0, value), (0, 0, 1, value))


class OpacityMatrix(ColorMatrix):
    def get(self, value):
        return _rows((value, 0, 0, 0), (0, value, 0, 0), (0, 0, value, 0), (0, 0, 0, value))


class ContrastMatrix(ColorMatrix):
    def get(self, value):
        v = 0.5 - value / 2.0
        return _rows((value, 0, 0, v), (0, value, 0, v), (0, 0, value, v))


class ColorizeMatrix(ColorMatrix):
    def __init__(self, black_color, white_color):
        self.black = Color(black_color)
        self.white = Color(white_color)

    def __call__(self, other, done):
        old = other if type(other) is type(self) else self
        rows = []
        for i in range(3):
            black = _mix(old.black.rgb[i], self.black.rgb[i], done)
            white = _mix(old.white.rgb[i], self.white.rgb[i], done)
            row = [0.0, 0.0, 0.0, black]
            row[i] = white - black
            rows.append(row)
        return _rows(*rows)


class HueMatrix(ColorMatrix):
    def get(self, value):
        # The turn of the colours about grey that keeps how bright they are.
        cos, sin = math.cos(math.radians(value)), math.sin(math.radians(value))
        r, g, b = 0.213, 0.715, 0.072
        return _rows((r + cos * (1 - r) - sin * r, g - cos * g - sin * g, b - cos * b + sin * (1 - b), 0),
                     (r - cos * r + sin * 0.143, g + cos * (1 - g) + sin * 0.140, b - cos * b - sin * 0.283, 0),
                     (r - cos * r - sin * (1 - r), g - cos * g + sin * g, b + cos * (1 - b) + sin * b, 0))


class InvertMatrix(ColorMatrix):
    def __init__(self, value=1.0):
        super(InvertMatrix, self).__init__(value)

    def get(self, value):
        d = 1.0 - 2.0 * value
        return _rows((d, 0, 0, value), (0, d, 0, value), (0, 0, d, value))


def SepiaMatrix(tint="#ffeec2", desat=(0.2126, 0.7152, 0.0722)):
    return TintMatrix(tint) * SaturationMatrix(0.0, desat)


class SplineMatrix(_Maker):
    """Another, with a spline for how far it has come."""

    def __init__(self, matrix, spline):
        self.matrix = matrix
        self.spline = tuple(spline)

    def __call__(self, other, done):
        if type(other) is SplineMatrix:
            other = other.matrix
        if type(other) is not type(self.matrix):
            return self.matrix(None, 1.0)
        return self.matrix(other, along(min(max(done, 0.0), 1.0), self.spline))


class TransformMatrix(_Maker):
    """Three numbers, for `matrixtransform`."""

    rest = 0.0

    def __init__(self, x=None, y=None, z=None):
        self.value = tuple(self.rest if v is None else v for v in (x, y, z))

    def __call__(self, other, done):
        old = other.value if type(other) is type(self) else (self.rest,) * 3
        return self.make(*[_mix(a, b, done) for a, b in zip(old, self.value)])


class OffsetMatrix(TransformMatrix):
    make = staticmethod(Matrix.offset)


class RotateMatrix(TransformMatrix):
    make = staticmethod(Matrix.rotate)


class ScaleMatrix(TransformMatrix):
    rest = 1.0
    make = staticmethod(Matrix.scale)


MATRICES = [
    Matrix, ColorMatrix, IdentityMatrix, SaturationMatrix, TintMatrix, BrightnessMatrix, OpacityMatrix,
    ContrastMatrix, ColorizeMatrix, HueMatrix, InvertMatrix, SplineMatrix, TransformMatrix, OffsetMatrix,
    RotateMatrix, ScaleMatrix,
]


# What a transform can set: how it moves between two values, and what it
# is at first.

NUMBER, PLACE, WORD = "number", "place", "word"

PROPERTIES = {
    "additive": (NUMBER, 0.0), "alpha": (NUMBER, 1.0), "blend": (WORD, None), "blur": (NUMBER, None),
    "corner1": (PLACE, None), "corner2": (PLACE, None), "crop": (PLACE, None), "crop_relative": (WORD, None),
    "debug": (WORD, None), "delay": (NUMBER, 0), "events": (WORD, True), "fit": (WORD, None), "fps": (NUMBER, None),
    "matrixanchor": (PLACE, None), "matrixcolor": (WORD, None), "matrixtransform": (WORD, None),
    "maxsize": (NUMBER, None), "mesh": (WORD, False), "mesh_pad": (WORD, None), "nearest": (WORD, None),
    "perspective": (WORD, None), "rotate": (NUMBER, None), "rotate_pad": (WORD, True), "point_to": (WORD, None),
    "orientation": (NUMBER, None), "xrotate": (NUMBER, None), "yrotate": (NUMBER, None), "zrotate": (NUMBER, None),
    "shader": (WORD, None), "show_cancels_hide": (WORD, True), "subpixel": (WORD, False),
    "transform_anchor": (WORD, False), "zoom": (NUMBER, 1.0), "xanchoraround": (PLACE, 0.5),
    "yanchoraround": (PLACE, 0.5), "xaround": (PLACE, 0.0), "yaround": (PLACE, 0.0), "xanchor": (PLACE, None),
    "yanchor": (PLACE, None), "xpos": (PLACE, None), "ypos": (PLACE, None), "xoffset": (NUMBER, 0.0),
    "yoffset": (NUMBER, 0.0), "xpan": (NUMBER, None), "ypan": (NUMBER, None), "xsize": (PLACE, None),
    "ysize": (PLACE, None), "xtile": (NUMBER, 1), "ytile": (NUMBER, 1), "xzoom": (NUMBER, 1.0),
    "yzoom": (NUMBER, 1.0), "zpos": (NUMBER, 0.0), "zzoom": (WORD, False),
}

# Those that set others.
ALIASES = {
    "alignaround": PLACE, "align": PLACE, "anchor": PLACE, "anchorangle": NUMBER, "anchoraround": PLACE,
    "anchorradius": PLACE, "angle": NUMBER, "around": PLACE, "offset": NUMBER, "pos": PLACE, "radius": PLACE,
    "size": NUMBER, "xalign": PLACE, "xcenter": PLACE, "xycenter": PLACE, "xysize": PLACE, "yalign": PLACE,
    "ycenter": PLACE, "_reset": WORD,
}

SPOT = ("xpos", "ypos", "xanchor", "yanchor")

# What is read, but does not show.
UNSEEN = ("blend", "mesh", "point_to", "perspective", "shader", "zpos", "zzoom")


def is_property(name):
    return name in PROPERTIES or name in ALIASES or name.startswith(("u_", "gl_"))


def kind_of(name):
    return PROPERTIES[name][0] if name in PROPERTIES else ALIASES.get(name, WORD)


def _polar(x, y):
    """How far, and which way: 0 is up, 90 right."""
    return math.hypot(x, y), math.degrees(math.atan2(x, -y)) % 360.0


def _limit(angle):
    angle = math.fmod(angle, 360.0)
    return angle + 360.0 if angle < 0.0 else angle


class State(object):
    """The values of a transform now. What was not set is that of the
    class."""

    # The place it had before, or its child's: used where it sets none.
    inherited_xpos = inherited_ypos = inherited_xanchor = inherited_yanchor = None
    last_angle = None
    last_anchorangle = (None, None)
    radius_sign = 1
    anchor_signs = (1, 1)

    def take(self, other):
        """Takes the values of another transform. Its place is where this
        one is, until it sets its own."""

        d = dict(other.__dict__)
        if other.perspective is None:
            for name in SPOT:
                d["inherited_" + name] = other.get(name)
                d[name] = None
        self.__dict__.clear()
        self.__dict__.update(d)

    def data(self):
        """Its values, for a save."""
        return {k: v for k, v in self.__dict__.items() if v is not getattr(State, k, None)}

    def get(self, name):
        value = getattr(self, name, None)
        if value is None and name in SPOT:
            return getattr(self, "inherited_" + name)
        return value

    def differences(self, new):
        out = {}
        for name in set(self.__dict__) | set(new.__dict__):
            if name not in PROPERTIES and not name.startswith(("u_", "gl_")):
                continue
            a, b = self.get(name), new.get(name)
            if a != b:
                out[name] = (a, b)
        return out

    def place(self):
        """xpos, ypos, xanchor, yanchor, xoffset and yoffset."""
        if self.perspective is not None:
            return (0, 0, 0, 0, 0, 0)
        return tuple(self.get(n) for n in SPOT) + (self.xoffset, self.yoffset)

    # Angles and circles: the place, around (xaround, yaround).

    def _around(self):
        width, height = _screen_size()
        return pixels(self.xaround, width), pixels(self.yaround, height)

    def _arm(self):
        width, height = _screen_size()
        x, y = self._around()
        return (pixels(_first(self.get("xpos"), 0), width) - x, pixels(_first(self.get("ypos"), 0), height) - y)

    @property
    def angle(self):
        radius, angle = _polar(*self._arm())
        if radius < 0.001 and self.last_angle is not None:
            return self.last_angle
        return _limit(angle + 180.0) if self.radius_sign < 0 else angle

    @angle.setter
    def angle(self, angle):
        self.last_angle = _limit(angle)
        self._turn(angle, self.radius)

    @property
    def radius(self):
        return sys.modules["_rk_screen"].absolute(_polar(*self._arm())[0] * self.radius_sign)

    @radius.setter
    def radius(self, radius):
        radius = pixels(radius, min(_screen_size()))
        angle = self.angle
        if radius:
            self.radius_sign = -1 if radius < 0 else 1
        self._turn(angle, radius)

    def _turn(self, angle, radius):
        absolute = sys.modules["_rk_screen"].absolute
        x, y = self._around()
        angle = math.radians(angle)
        self.xpos = absolute(x + radius * math.sin(angle))
        self.ypos = absolute(y - radius * math.cos(angle))

    # The same for the anchor, around (xanchoraround, yanchoraround): its
    # pixels and its part each turn on their own.

    def _anchor_arms(self):
        ends = [pair(_first(self.get(n), 0)) for n in ("xanchor", "yanchor")]
        centers = [pair(self.xanchoraround), pair(self.yanchoraround)]
        return [_polar(ends[0][i] - centers[0][i], ends[1][i] - centers[1][i]) for i in (0, 1)]

    @property
    def anchorangle(self):
        out = []
        for (radius, angle), last, sign in zip(self._anchor_arms(), self.last_anchorangle, self.anchor_signs):
            if radius < 0.001 and last is not None:
                angle = last
            elif sign < 0:
                angle = _limit(angle + 180.0)
            out.append(angle)
        return tuple(out)

    @anchorangle.setter
    def anchorangle(self, angles):
        if not isinstance(angles, tuple):
            angles = (float(angles), float(angles))
        radii = pair(self.anchorradius)
        self.last_anchorangle = tuple(_limit(a) for a in angles)
        self._turn_anchor(angles, radii)

    @property
    def anchorradius(self):
        return position(*[radius * sign for (radius, _), sign in zip(self._anchor_arms(), self.anchor_signs)])

    @anchorradius.setter
    def anchorradius(self, radius):
        radii = pair(radius)
        angles = self.anchorangle
        self.anchor_signs = tuple(-1 if r < 0 else 1 if r > 0 else s for r, s in zip(radii, self.anchor_signs))
        self._turn_anchor(angles, radii)

    def _turn_anchor(self, angles, radii):
        x, y = pair(self.xanchoraround), pair(self.yanchoraround)
        turned = [(r * math.sin(math.radians(a)), -r * math.cos(math.radians(a))) for a, r in zip(angles, radii)]
        self.xanchor = position(x[0] + turned[0][0], x[1] + turned[1][0])
        self.yanchor = position(y[0] + turned[0][1], y[1] + turned[1][1])


for _name, (_kind, _default) in PROPERTIES.items():
    setattr(State, _name, _default)


def _both(first, second, more=()):
    """A property that is two others, and sets `more` as well."""

    def fget(self):
        return (getattr(self, first), getattr(self, second))

    def fset(self, value):
        value = (None, None) if value is None else tuple(value)
        for x, y in ((first, second),) + tuple(more):
            setattr(self, x, value[0])
            setattr(self, y, value[1])

    return property(fget, fset)


def _aligned(name):
    def fset(self, value):
        setattr(self, name + "pos", value)
        setattr(self, name + "anchor", value)

    return property(lambda self: getattr(self, name + "pos"), fset)


def _centered(name):
    def fset(self, value):
        setattr(self, name + "pos", value)
        setattr(self, name + "anchor", 0.5)

    return property(lambda self: getattr(self, name + "pos"), fset)


def _set_size(self, value):
    self.xysize = None if value is None else tuple(int(v) if isinstance(v, float) else v for v in value)


def _set_reset(self, value):
    if value:
        self.take(State())


State.pos = _both("xpos", "ypos")
State.anchor = _both("xanchor", "yanchor")
State.align = _both("xpos", "ypos", [("xanchor", "yanchor")])
State.around = _both("xaround", "yaround")
State.anchoraround = _both("xanchoraround", "yanchoraround")
State.alignaround = _both("xaround", "yaround", [("xanchor", "yanchor"), ("xanchoraround", "yanchoraround")])
State.offset = _both("xoffset", "yoffset")
State.xysize = _both("xsize", "ysize")
State.xalign = _aligned("x")
State.yalign = _aligned("y")
State.xcenter = _centered("x")
State.ycenter = _centered("y")
State.xycenter = _both("xcenter", "ycenter")
State.size = property(lambda self: (self.xsize, self.ysize), _set_size)
State._reset = property(lambda self: False, _set_reset)


def _screen_size():
    config = _context().store.config
    return float(config.screen_width), float(config.screen_height)


# Between two values.

def between(done, a, b, kind):
    if b is None or isinstance(b, (bool, str, Matrix, _rk_ui.Displayable)):
        return b if done >= 1.0 else a
    if isinstance(b, (tuple, list)):
        olds = a if isinstance(a, (tuple, list)) else [None] * len(b)
        return tuple(between(done, x, y, kind) for x, y in zip(olds, b))
    if callable(b):
        # A matrix, made part of the way there.
        old = a if isinstance(a, _Maker) else getattr(a, "origin", None)
        made = b(old, done)
        made.origin = _so_far(old, b, done)
        return made
    if a is None:
        a = 0
    if kind is PLACE:
        return position.from_any(a) + (position.from_any(b) - position.from_any(a)) * done
    if kind is WORD:
        return b if done >= 1.0 else a
    return float(a + done * (b - a))


def _so_far(old, new, done):
    """What a matrix part of the way there counts as, for the move after
    it: one of the same kind with the value it had."""

    if done >= 1.0 or type(old) is not type(new) or not hasattr(new, "value"):
        return new
    out = copy.copy(new)
    if isinstance(new.value, tuple):
        out.value = tuple(_mix(a, b, done) for a, b in zip(old.value, new.value))
    else:
        out.value = _mix(old.value, new.value, done)
    return out


def along(done, points, kind=NUMBER):
    """Where a move past `points` is. The first is where it starts, the
    last where it ends."""

    if isinstance(points[-1], (tuple, list)):
        count = len(points[-1])
        points = [p if isinstance(p, (tuple, list)) else (None,) * count for p in points]
        return tuple(along(done, column, kind) for column in zip(*points))
    if points[0] is None:
        return points[-1]
    if kind is PLACE:
        points = [position.from_any(p) for p in points]
    count = len(points)
    rest = 1.0 - done
    if count == 2:
        shares = (rest, done)
    elif count == 3:
        shares = (rest ** 2, 2 * done * rest, done ** 2)
    elif count == 4:
        shares = (rest ** 3, 3 * done * rest ** 2, 3 * done ** 2 * rest, done ** 3)
    elif done <= 0.0:
        return points[0]
    elif done >= 1.0:
        return points[-1]
    else:
        # The second and the last but one only lead the curve in and out.
        points = [points[1], points[0]] + list(points[2:-2]) + [points[-1], points[-2]]
        parts = count - 3
        part = min(int(done * parts), parts - 1)
        t = done * parts - part
        points = points[part:part + 4]
        shares = (t * ((2 - t) * t - 1) / 2, (t * t * (3 * t - 5) + 2) / 2, t * ((4 - 3 * t) * t + 1) / 2,
                  (t - 1) * t * t / 2)
    total = points[0] * shares[0]
    for point, share in zip(points[1:], shares[1:]):
        total = total + point * share
    return total


# ATL. The host reads it (crate::atl) into tuples with the code of each
# value. Here each statement has a `step(moving, time, state, events)`. It
# gives what goes on ("continue", its state, and how long until it changes
# or None), "next" with the time left over, "repeat" or "event".

class Block(object):
    def __init__(self, line, steps):
        self.line = line
        self.steps = steps
        self.times = sorted((s.time, i + 1) for i, s in enumerate(steps) if isinstance(s, Time))

    def step(self, moving, now, state, events):
        first = state is None
        index, start, loop_start, repeats, passed, inner = state or (0, 0.0, 0.0, 0, 0, None)
        while True:
            # `time` cuts what runs then short.
            due = self.times[passed] if passed < len(self.times) else None
            until = min(due[0], now) if due else now
            most = due[0] - until if due else FAR
            while True:
                if index >= len(self.steps):
                    return "next", until - start, None
                what, value, wait = self.steps[index].step(moving, until - start, inner, events)
                if what == "continue":
                    inner = value
                    break
                if what == "event":
                    return what, value, wait
                inner = None
                if what == "next":
                    index += 1
                    start = until - value
                    continue
                count, left = value
                length = until - left - loop_start
                if first and length <= 0:
                    raise Exception("The ATL at line %d repeats without taking any time." % self.line)
                more = int((until - loop_start) / length) if length else 0
                if count is not None and repeats + more >= count:
                    return "next", until - loop_start - (count - repeats) * length, None
                repeats += more
                loop_start += more * length
                start = loop_start
                index = 0
            if due and due[0] <= until:
                passed += 1
                index, start, inner = due[1], due[0], None
                continue
            wait = most if wait is None else min(most, wait)
            return "continue", (index, start, loop_start, repeats, passed, inner), wait

    def handles(self, event):
        return any(s.handles(event) for s in self.steps)

    def shows(self):
        return [d for s in self.steps for d in s.shows()]


class Step(object):
    def handles(self, event):
        return False

    def shows(self):
        """The displayables it may show."""
        return []


class Moves(Step):
    """Values that change over time, or a wait."""

    def __init__(self, warper, seconds, values, splines, turns, circles):
        self.warper = warper
        self.seconds = seconds
        self.values = values
        self.splines = splines
        self.turns = turns
        self.circles = circles

    def step(self, moving, now, state, events):
        done = min(1.0, max(0.0, now / self.seconds)) if self.seconds else 1.0
        done = self.warper(done)
        one_frame = state is None and self.warper is pause and not self.seconds
        if state is None:
            state = self.begin(moving.state)
        steps, arms, splines = state
        now_ = moving.state
        for name, (old, new) in steps.items():
            setattr(now_, name, between(done, old, new, kind_of(name)))
        for name, (old, new) in arms:
            setattr(now_, name, between(done, old, new, PLACE if "radius" in name else NUMBER))
        for name, points in splines:
            setattr(now_, name, along(done, points, kind_of(name)))
        if now >= self.seconds and not one_frame:
            return "next", now - self.seconds, None
        still = not (self.values or self.splines or self.turns)
        return "continue", state, max(0.0, self.seconds - now) if still else 0.0

    def begin(self, state):
        """What moves: each value with where it is and where it goes."""

        new = State()
        new.take(state)
        for name, value in self.values:
            setattr(new, name, value)
        steps = state.differences(new)
        names = {name for name, _ in self.values}
        arms = []
        polar = names & {"angle", "radius", "anchorangle", "anchorradius"}
        if self.turns or polar:
            for name in SPOT + ("xaround", "yaround", "xanchoraround", "yanchoraround"):
                steps.pop(name, None)
        if self.turns:
            for name in ("xaround", "yaround", "xanchoraround", "yanchoraround"):
                setattr(state, name, getattr(new, name))
            way = 1.0 if self.turns == "clockwise" else -1.0
            more = way * 360.0 * self.circles

            def start_of(start, end):
                if (end - start) * way < 0:
                    start -= way * 360.0
                return start - more

            old, end = state.anchorangle, new.anchorangle
            arms = [
                ("angle", (start_of(state.angle, new.angle), new.angle)), ("radius", (state.radius, new.radius)),
                ("anchorangle", (tuple(start_of(a, b) for a, b in zip(old, end)), end)),
                ("anchorradius", (state.anchorradius, new.anchorradius)),
            ]
        elif polar:

            def nearest(start, end):
                return start + 360.0 if end - start > 180.0 else start - 360.0 if end - start < -180.0 else start

            if "angle" in names:
                arms.append(("angle", (nearest(state.angle, new.last_angle), new.last_angle)))
            if "radius" in names:
                arms.append(("radius", (state.radius, new.radius)))
            if "anchorangle" in names:
                end = new.last_anchorangle
                arms.append(("anchorangle", (tuple(nearest(a, b) for a, b in zip(state.anchorangle, end)), end)))
            if "anchorradius" in names:
                arms.append(("anchorradius", (state.anchorradius, new.anchorradius)))
        splines = [(name, [state.get(name)] + list(points)) for name, points in self.splines]
        moved = {name for name, _ in arms}
        for name, value in self.values:
            if name not in steps and name not in moved:
                setattr(state, name, value)
        return steps, arms, splines


class Repeat(Step):
    def __init__(self, times):
        self.times = times

    def step(self, moving, now, state, events):
        return "repeat", (self.times, now), 0.0


class Child(Step):
    """Another picture, which may come with a transition."""

    def __init__(self, shown, transition):
        self.shown = shown
        self.transition = transition

    def step(self, moving, now, state, events):
        moving.change(self.shown, self.transition)
        return "next", now, None

    def shows(self):
        return [self.shown]


class Parallel(Step):
    def __init__(self, blocks):
        self.blocks = blocks

    def step(self, moving, now, state, events):
        going, left, waits = [], [], []
        for i, inner in state if state is not None else [(i, None) for i in range(len(self.blocks))]:
            what, value, wait = self.blocks[i].step(moving, now, inner, events)
            if what == "event":
                return what, value, wait
            if what == "continue":
                going.append((i, value))
                waits.append(wait)
            else:
                left.append(value)
        if going:
            return "continue", going, min(waits)
        return "next", min(left), None

    def handles(self, event):
        return any(b.handles(event) for b in self.blocks)

    def shows(self):
        return [d for b in self.blocks for d in b.shows()]


class Choice(Step):
    def __init__(self, choices):
        self.choices = choices

    def step(self, moving, now, state, events):
        if state is None:
            block = random.choices([b for _, b in self.choices], [c for c, _ in self.choices])[0]
            inner = None
        else:
            block, inner = state
        what, value, wait = block.step(moving, now, inner, events)
        return (what, (block, value), wait) if what == "continue" else (what, value, None)

    def handles(self, event):
        return any(b.handles(event) for _, b in self.choices)

    def shows(self):
        return [d for _, b in self.choices for d in b.shows()]


class Time(Step):
    def __init__(self, time):
        self.time = time

    def step(self, moving, now, state, events):
        return "continue", None, None


class On(Step):
    def __init__(self, handlers):
        self.handlers = handlers

    def step(self, moving, now, state, events):
        name, start, inner = state or ("start", now, None)
        for event in events:
            # `selected_hover` is `hover` to a block with no more exact one.
            while event and event not in self.handlers:
                event = event.partition("_")[2]
            leaving = (name == "hide" and moving.hide_request) or (name == "replaced" and moving.replaced_request)
            if event and not leaving:
                name, start, inner = event, now, None
        while name in self.handlers:
            what, value, wait = self.handlers[name].step(moving, now - start, inner, events)
            if what == "continue":
                if name in ("hide", "replaced"):
                    moving.hide_response = moving.replaced_response = False
                return "continue", (name, start, value), wait
            inner = None
            if what == "next":
                name = None if name in ("default", "hide", "replaced") else "default"
                start = now - value
            else:
                name, left = value
                if name not in self.handlers:
                    return "event", (name, left), None
                start = max(now - left, now - 30.0)
        return "continue", (name, start, inner), None

    def handles(self, event):
        return event in self.handlers

    def shows(self):
        return [d for b in self.handlers.values() for d in b.shows()]


class Event(Step):
    def __init__(self, name):
        self.name = name

    def step(self, moving, now, state, events):
        return "event", (self.name, now), None


class Function(Step):
    def __init__(self, function):
        self.function = function

    def step(self, moving, now, state, events):
        wait = self.function(moving, now if state else 0, moving.at)
        if not state and wait is not None:
            state = True
            wait = self.function(moving, now, moving.at)
        return ("continue", True, wait) if wait is not None else ("next", 0.0 if state else now, None)

    def handles(self, event):
        return True


def _seconds(value):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value) or value < 0:
        raise TypeError("ATL takes a time in seconds, not %r." % (value,))
    return float(value)


class Compiler(object):
    """Works out the values of a block, with a transform's parameters."""

    def __init__(self, given):
        store = _context().store.__dict__
        self.given = given
        self.scope = dict(store, **given) if given else store

    def value(self, code, other=None):
        return other if code is None else code.run(self.scope)

    def block(self, raw):
        line, _, steps = raw
        return Block(line, [self.one(line, *step) for step in steps])

    def one(self, line, kind, *parts):
        if kind == "line":
            return self.moves(*parts)
        value = parts[0]
        if kind == "repeat":
            return Repeat(self.value(value))
        if kind == "block":
            return self.block(value)
        if kind == "contains":
            return Child(_rk_ui.displayable(self.value(value)), None)
        if kind == "children":
            return Child(_rk_ui.Fixed(*[ATLTransform(None, raw, given=self.given) for raw in value]), None)
        if kind == "parallel":
            return Parallel([self.block(raw) for raw in value])
        if kind == "choice":
            return Choice([(self.value(chance, 1.0), self.block(raw)) for chance, raw in value])
        if kind == "on":
            return On({name: block for names, raw in value for block in [self.block(raw)] for name in names})
        if kind == "time":
            return Time(_seconds(self.value(value)))
        if kind == "function":
            return Function(self.value(value))
        return Event(value)

    def moves(self, line, how, values, expressions, splines, turns, circles):
        warper, warp, seconds = how
        if warper is None and warp is None and not values and not splines and len(expressions) == 1:
            return self.expression(*expressions[0])
        if warp is not None:
            warper = self.value(warp)
        else:
            warper = warper_named(warper or "instant")
        given = [(name, self.value(code)) for name, code in values]
        points = []
        for name, codes in splines:
            values_ = [self.value(code) for code in codes]
            if any(callable(v) or isinstance(v, (str, Matrix)) for v in values_):
                raise Exception("%s can not go past knots.%s" % (
                    name, " SplineMatrix can." if name.startswith("matrix") else ""))
            points.append((name, values_))
        for code, _ in expressions:
            value = self.value(code)
            still = value.still() if isinstance(value, ATLTransform) else None
            if still is None:
                raise Exception("%r can not be part of a move: a transform that only sets values can." % (value,))
            given.extend(still)
        return Moves(warper, _seconds(self.value(seconds, 0.0)), given, points, turns, self.value(circles, 0))

    def expression(self, code, transition):
        shown = self.value(code)
        if isinstance(shown, (int, float)) and not isinstance(shown, bool):
            return Moves(pause, _seconds(shown), [], [], None, 0)
        shown = _rk_ui.displayable(shown)
        if isinstance(shown, ATLTransform) and shown.child is None:
            return shown.compiled()
        return Child(shown, self.value(transition))


def warper_named(name):
    warper = getattr(_context().store._warper, name, None) or WARPERS.get(name)
    if warper is None:
        raise Exception("There is no warper named %s." % name)
    return warper


# What a story writes.

class ATLTransform(_rk_ui.Transform):
    """A `transform` statement, or another block of ATL. `origin` says
    where it is in the scripts, for saves: they never hold code."""

    def __init__(self, origin, raw=None, parameters=None, given=None, child=None):
        super(ATLTransform, self).__init__(child)
        self.origin = origin
        self.raw = raw if raw is not None else known(origin)
        # What its parameters are called and take: a function that gives
        # their values.
        self.parameters = parameters
        self.given = given or {}

    def __call__(self, *args, **kwargs):
        child = None
        names = self.names()
        if "child" not in names:
            child = kwargs.pop("child", None)
            if args and not [n for n in names if n not in self.given]:
                if len(args) > 1:
                    raise Exception("%s takes no parameters, only what it moves." % self)
                child, args = args[0], ()
        elif "child" in kwargs:
            child = kwargs["child"]
        given = dict(self.given)
        if args or kwargs:
            given.update(self.bound(args, kwargs))
        if child is None:
            child = given.get("child", self.child) if "child" in names else self.child
        out = ATLTransform.__new__(ATLTransform)
        out.__dict__.update(self.__dict__, given=given, child=_rk_ui.displayable(child))
        return out

    def names(self):
        code = getattr(self.parameters, "__code__", None)
        return code.co_varnames[:code.co_argcount + code.co_kwonlyargcount] if code is not None else ()

    def bound(self, args, kwargs):
        """The values of the parameters that are given; the others keep
        what they had, or their default."""

        if self.parameters is None:
            raise Exception("%s takes no parameters." % self)
        names = [n for n in self.names() if n not in self.given]
        code = self.parameters.__code__
        out = {}
        if not code.co_flags & 0x04 and not code.co_flags & 0x08:
            if len(args) > len(names):
                raise Exception("%s takes %d parameters, not %d." % (self, len(names), len(args)))
            out.update(zip(names, args))
            for name, value in kwargs.items():
                if name not in self.names():
                    raise Exception("%s has no parameter named %s." % (self, name))
                out[name] = value
            return out
        return self.parameters(*args, **kwargs)

    def values(self):
        if self.parameters is None:
            return self.given
        f = self.parameters
        out = dict(f.__kwdefaults__ or {})
        names = f.__code__.co_varnames[:f.__code__.co_argcount]
        out.update(zip(names[len(names) - len(f.__defaults__ or ()):], f.__defaults__ or ()))
        out.update(self.given)
        missing = [n for n in self.names() if n not in out]
        if missing:
            raise Exception("%s needs a value for %s." % (self, ", ".join(missing)))
        return out

    def compiled(self):
        return Compiler(self.values()).block(self.raw)

    def still(self):
        """The values it sets, if that is all it does."""

        out = []
        for step in self.compiled().steps:
            if not isinstance(step, Moves) or step.seconds or step.splines or step.turns or step.warper is pause:
                return None
            out.extend(step.values)
        return out

    def _live(self):
        return Moving(self, _rk_ui.live(self.child))

    def _settled(self):
        """How it ends up, for screens, where it does not move yet."""

        moving = Moving(self, None)
        try:
            moving.event("show")
            moving.update(0.0, 0.0, lambda wait: None)
            moving.update(60.0, 60.0, lambda wait: None)
        except Exception:
            return {}
        state = moving.state
        out = {n: _simple(state.get(n)) for n in SPOT if state.get(n) is not None}
        out.update({n: getattr(state, n) for n in ("alpha", "zoom", "xzoom", "yzoom", "xoffset", "yoffset")})
        return out

    def _look(self):
        return _rk_ui.look_of(self._settled())

    def _style(self):
        return _rk_ui.place_only(self._settled())

    def __getstate__(self):
        return dict(self.__dict__, raw=None, parameters=None)

    def __setstate__(self, state):
        self.__dict__.update(state)
        found = _context().atl.get(self.origin)
        self.raw, self.parameters = found if found is not None else (known(self.origin), None)

    def __eq__(self, other):
        return (type(self) is type(other) and self.origin == other.origin and self.raw is other.raw
                and self.given == other.given and self.child == other.child)

    __hash__ = object.__hash__

    def __str__(self):
        return "The transform %s" % self.origin[-1] if self.origin and self.origin[0] == "transform" else "This ATL"

    def __repr__(self):
        return "<%s>" % self


def _simple(value):
    value = value.simplify() if isinstance(value, position) else value
    return value if not isinstance(value, position) else value.relative


def known(origin):
    """The block a script has at `origin`; an empty one if it is gone."""

    if origin is None:
        return (0, False, [])
    context = _context()
    found = context.atl.get(origin)
    if found is None and origin[0] == "show":
        import _rk_host
        raw = _rk_host.atl(origin[1])
        if raw is not None:
            found = context.atl[origin] = (raw, None)
    return found[0] if found is not None else (0, False, [])


# What runs.

class Live(object):
    """Something as it is on the screen now."""

    child = None

    def update(self, st, at, told):
        """Brings it to a time: seconds since it was shown, and since
        something of its tag was. `told` hears when it changes next."""

    def node(self):
        """What the host draws (crate::pictures::Look)."""
        return {"is": "nothing"}

    def place(self):
        """xpos, ypos, xanchor, yanchor, xoffset, yoffset."""
        return (None, None, None, None, 0, 0)

    def event(self, name):
        pass

    def handles(self, event):
        return False

    def leave(self, kind):
        """It is hidden or replaced. It may stay a while."""

    def stays(self):
        return False

    def files(self):
        """The pictures it may show later."""
        return []


class Moving(Live):
    """A transform that runs. Functions of a story get it, and read and
    set its properties."""

    def __init__(self, made, child):
        self.made = made
        self.child = child
        self.state = State()
        self.st = self.at = 0.0
        # When the child was put in.
        self.child_since = 0.0
        self.hide_request = self.replaced_request = False
        self.hide_response = self.replaced_response = True
        self.active = False
        self.transform_event = self.last_event = None
        # ATL: its block, where it is in it, since when, and whether it is over.
        self.block = None
        self.run = None
        self.since = None
        self.done = False
        if not self.atl:
            self._set()

    @property
    def atl(self):
        return isinstance(self.made, ATLTransform)

    def _set(self):
        for name, value in self.made.properties.items():
            if is_property(name):
                setattr(self.state, name, value)

    def compiled(self):
        if self.block is None:
            self.block = self.made.compiled()
        return self.block

    def set_child(self, shown):
        self.change(shown, None)

    def change(self, shown, transition):
        old, self.child = self.child, _rk_ui.live(_rk_ui.displayable(shown))
        self.child_since = self.st
        if transition is not None and old is not None:
            self.child = Mixing(old, self.child, transition)

    def take(self, other):
        """Goes on from where another was."""

        if not isinstance(other, Moving):
            return
        self.state.take(other.state)
        if isinstance(self.child, Moving):
            self.child.take(other.child)

    def update(self, st, at, told):
        self.st, self.at = max(st, self.st), max(at, self.at)
        self.hide_response = self.replaced_response = True
        self._step(told)
        self.active = True
        if self.child is not None:
            self.child.update(max(0.0, self.st - self.child_since), self.at, told)
            place = self.child.place()
            for name, value in zip(SPOT, place):
                if value is not None:
                    setattr(self.state, "inherited_" + name, value)

    def _step(self, told):
        st, at = self.st, self.at
        if self.state.fps:
            frame = 1.0 / self.state.fps
            st, at = (math.floor(t / frame + 0.5) * frame for t in (st, at))
        if self.atl:
            wait = self._step_atl(st, at)
        else:
            self._set()
            wait = self.made.function(self, st, at) if self.made.function is not None else None
        if wait is not None:
            told(wait)

    def _step_atl(self, st, at):
        if self.done:
            return None
        block = self.compiled()
        if self.hide_request:
            self.transform_event = "hide"
        if self.replaced_request:
            self.transform_event = "replaced"
        events = []
        if self.transform_event != self.last_event:
            events.append(self.transform_event)
            self.last_event = self.transform_event
        if self.transform_event in ("show", "replace", "update"):
            self.transform_event = self.last_event = None
        if self.since is None or st < self.since:
            self.since = st
        now = at if self.made.raw[1] else st - self.since
        what, value, wait = block.step(self, now, self.run, events)
        if what == "continue":
            self.run = value
        else:
            self.done = True
        return wait

    def event(self, name):
        if self.child is not None:
            self.child.event(name)
        self.transform_event = name

    def handles(self, event):
        if self.atl:
            if (event == "replaced" and self.run is None) or self.compiled().handles(event):
                return True
        elif self.made.function is not None or (event == "replaced" and not self.active):
            return True
        return self.child is not None and self.child.handles(event)

    def leave(self, kind):
        if kind == "hide":
            self.hide_request = True
        else:
            self.replaced_request = True
        if self.child is not None:
            self.child.leave(kind)

    def stays(self):
        return not (self.hide_response and self.replaced_response) or (self.child is not None and self.child.stays())

    def place(self):
        out = self.state.place()
        if self.child is None or self.state.perspective is not None:
            return out
        x, y = self.child.place()[4:]
        return out[:4] + (out[4] + x, out[5] + y)

    def files(self):
        out = files_of(self.compiled().shows()) if self.atl else []
        return out + (self.child.files() if self.child is not None else [])

    def node(self):
        s = self.state
        out = {"is": "transform", "of": self.child.node() if self.child is not None else {"is": "nothing"}}
        alpha = min(1.0, max(0.0, s.alpha))
        if alpha != 1.0:
            out["alpha"] = alpha
        if s.additive:
            out["additive"] = float(s.additive)
        for name, key in (("matrixcolor", "color"), ("matrixtransform", "matrix")):
            matrix = getattr(s, name)
            if matrix is not None:
                matrix = matrix(None, 1.0) if callable(matrix) else matrix
                if not isinstance(matrix, Matrix):
                    raise Exception("%s takes a matrix, not %r." % (name, matrix))
                out[key] = matrix.values
        if s.matrixanchor is not None:
            out["matrix_at"] = _pairs(s.matrixanchor)
        turn = [float(a or 0.0) for a in (s.xrotate, s.yrotate, s.zrotate)]
        turns = [Matrix.rotate(*t) for t in (s.orientation, turn if any(turn) else None) if t]
        if turns:
            out["turn"] = (turns[1] * turns[0] if len(turns) > 1 else turns[0]).values
        if s.nearest:
            out["nearest"] = True
        if s.blur:
            out["blur"] = max(0.0, float(s.blur))
        if s.crop is not None:
            out["crop"] = _pairs(s.crop, s.crop_relative)
        elif s.corner1 is not None and s.corner2 is not None:
            out["corners"] = _pairs(tuple(s.corner1) + tuple(s.corner2), s.crop_relative)
        for name in ("xsize", "ysize"):
            if getattr(s, name) is not None:
                out[name] = pair(getattr(s, name))
        if s.fit is not None:
            out["fit"] = s.fit
        if s.maxsize is not None:
            out["maxsize"] = [float(v) for v in s.maxsize]
        zoom = (float(s.zoom * s.xzoom), float(s.zoom * s.yzoom))
        if zoom != (1.0, 1.0):
            out["zoom"] = zoom
        if s.rotate is not None:
            out["rotate"] = float(s.rotate)
            if not s.rotate_pad:
                out["tight"] = True
        if (s.xtile, s.ytile) != (1, 1):
            out["tile"] = [max(1, int(s.xtile)), max(1, int(s.ytile))]
        if s.xpan is not None or s.ypan is not None:
            out["pan"] = [None if v is None else float(v) for v in (s.xpan, s.ypan)]
        if s.transform_anchor:
            out["anchored"] = True
        for name in UNSEEN:
            if name in s.__dict__ and s.__dict__[name] not in (None, False, 0.0):
                sys.modules["renpy"]._tell_once("Pictures do not show %s yet." % name)
        return out


def _pairs(values, relative=None):
    """Positions as [pixels, part] each. `crop_relative False` counts all
    as pixels."""
    return [(float(pixels(v, 1)), 0.0) if relative is False else pair(v) for v in values]


def _proxy(name):
    def fget(self):
        value = getattr(self.state, name)
        if isinstance(value, tuple):
            return tuple(v.simplify() if isinstance(v, position) else v for v in value)
        return value.simplify() if isinstance(value, position) else value

    return property(fget, lambda self, value: setattr(self.state, name, value))


for _name in list(PROPERTIES) + list(ALIASES):
    setattr(Moving, _name, _proxy(_name))


class Mixing(Live):
    """A picture of an ATL block turning into the next."""

    def __init__(self, old, new, transition):
        T = sys.modules["_rk_transition"]
        self.old, self.new = old, new
        self.pace = lambda t: t
        applied = T._applied(transition, T.OLD, T.NEW)
        self.seconds = T._delay(applied)
        if isinstance(applied, T.Dissolve):
            self.pace = applied.kwargs.get("time_warp") or self.pace
        else:
            sys.modules["renpy"]._tell_once("Between the pictures of an ATL block, only a dissolve shows.")
            self.seconds = 0.0
        self.part = 0.0

    def update(self, st, at, told):
        self.new.update(st, at, told)
        self.part = min(1.0, st / self.seconds) if self.seconds > 0 else 1.0
        if self.part < 1.0:
            self.old.update(st, at, told)
            self.part = min(1.0, max(0.0, self.pace(self.part)))
            told(0.0)
        else:
            self.old = None

    def node(self):
        if self.old is None:
            return self.new.node()
        return {"is": "mix", "old": self.old.node(), "new": self.new.node(), "part": self.part}

    def place(self):
        return self.new.place()

    def event(self, name):
        self.new.event(name)

    def handles(self, event):
        return self.new.handles(event)

    def leave(self, kind):
        self.new.leave(kind)

    def stays(self):
        return self.new.stays()

    def files(self):
        return self.new.files()


def files_of(shown):
    """The files of displayables that ATL shows later."""

    out = []
    for one in shown:
        if isinstance(one, _rk_ui.Transform) and one.child is not None and not isinstance(one, ATLTransform):
            out.extend(files_of([one.child]))
        elif type(one) is _rk_ui.Image:
            out.extend(_rk_ui.live(one).files())
    return out


STORE_NAMES = dict({c.__name__: c for c in MATRICES}, position=position, SepiaMatrix=SepiaMatrix)

# What a save may make again.
KINDS = [position, ATLTransform, _MultiplyMatrix] + MATRICES
