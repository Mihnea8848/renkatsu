# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""Styles and colours, as Ren'Py's documentation describes them.

A style has properties and a parent. A property's name may start with a
state (`hover_color`); one style's properties for a state are settled by
how exact the state is, then by which came last. What a style does not say
its parent does. Property names, states and priorities follow Ren'Py's
renpy/styledata/stylesets.py (MIT).
"""

import colorsys

STATES = ("insensitive_", "idle_", "hover_", "selected_insensitive_", "selected_idle_", "selected_hover_")

# Each prefix: how exact it is, and the states it sets.
PREFIXES = {
    "": (0, STATES),
    "insensitive_": (2, ("insensitive_", "selected_insensitive_")),
    "idle_": (2, ("idle_", "selected_idle_")),
    "hover_": (2, ("hover_", "selected_hover_")),
    "selected_": (4, ("selected_idle_", "selected_hover_", "selected_insensitive_")),
    "selected_insensitive_": (6, ("selected_insensitive_",)),
    "selected_idle_": (6, ("selected_idle_",)),
    "selected_hover_": (6, ("selected_hover_",)),
    "activate_": (0, ()),
    "selected_activate_": (0, ()),
}

# Where a file name's [prefix_] looks, by state.
PREFIX_SEARCH = {
    "idle_": ("idle_", ""),
    "hover_": ("hover_", ""),
    "insensitive_": ("insensitive_", "", "idle_"),
    "selected_idle_": ("selected_idle_", "selected_", "", "idle_"),
    "selected_hover_": ("selected_hover_", "hover_", "selected_", ""),
    "selected_insensitive_": ("selected_insensitive_", "insensitive_", "selected_", "", "selected_idle_", "idle_"),
}

SIMPLE = frozenset("""
    xpos ypos xanchor yanchor xoffset yoffset xminimum yminimum xmaximum ymaximum xfill yfill clipping
    left_margin top_margin right_margin bottom_margin left_padding top_padding right_padding bottom_padding
    background foreground child rounded border border_color shadow zoom size_group modal focus_mask mouse sound
    hover_sound activate_sound keyboard_focus keyboard_focus_insets key_events hover_key_events
    spacing first_spacing xspacing yspacing box_wrap box_wrap_spacing box_reverse box_layout box_align box_justify
    order_reverse fit_first xfit yfit
    antialias vertical black_color bold color drop_shadow drop_shadow_color emoji_font first_indent font
    font_features size hyperlink_functions italic justify kerning language layout line_leading line_overlap_split
    line_spacing min_width newline_indent outlines outline_scaling prefer_emoji rest_indent ruby_style
    altruby_style ruby_line_leading shaper slow_cps slow_cps_multiplier slow_abortable strikethrough textshader
    text_align text_y_fudge underline hinting adjust_spacing mipmap axis instance subtitle_width time_policy
    reading_order subpixel focus_rect
    fore_bar aft_bar thumb thumb_shadow thumb_offset thumb_align fore_gutter aft_gutter bar_vertical bar_invert
    bar_resizing unscrollable caret alt group_alt extra_alt debug
    """.split())

RENAMED = {
    "minwidth": "min_width", "textalign": "text_align", "slow_speed": "slow_cps", "left_gutter": "fore_gutter",
    "top_gutter": "fore_gutter", "right_gutter": "aft_gutter", "bottom_gutter": "aft_gutter",
    "left_bar": "fore_bar", "top_bar": "fore_bar", "right_bar": "aft_bar", "bottom_bar": "aft_bar",
    "box_spacing": "spacing", "box_first_spacing": "first_spacing",
}

# Properties that set the same value on several.
SAME = {
    "xmargin": ("left_margin", "right_margin"), "ymargin": ("top_margin", "bottom_margin"),
    "xpadding": ("left_padding", "right_padding"), "ypadding": ("top_padding", "bottom_padding"),
    "xalign": ("xpos", "xanchor"), "yalign": ("ypos", "yanchor"), "base_bar": ("fore_bar", "aft_bar"),
    "xsize": ("xminimum", "xmaximum"), "ysize": ("yminimum", "ymaximum"), "enable_hover": (),
}

# Properties that set one value of a tuple on each.
SPREAD = {
    "pos": ("xpos", "ypos"), "anchor": ("xanchor", "yanchor"), "offset": ("xoffset", "yoffset"),
    "align": ("xalign", "yalign"), "maximum": ("xmaximum", "ymaximum"), "minimum": ("xminimum", "yminimum"),
    "xysize": ("xsize", "ysize"), "xycenter": ("xcenter", "ycenter"),
}


def _sides(name, value):
    """`margin` and `padding`: one value, two (x, y) or four."""

    if not isinstance(value, (tuple, list)):
        value = (value,) * 4
    elif len(value) == 2:
        value = (value[0], value[1], value[0], value[1])
    return zip(["%s_%s" % (side, name) for side in ("left", "top", "right", "bottom")], value)


def expand(name, value):
    """The simple properties a property without its state sets, or None if
    there is no such property."""

    if name in SIMPLE:
        return [(name, value)]
    if name in RENAMED:
        return [(RENAMED[name], value)]
    if name in SAME:
        return [(n, value) for n in SAME[name]]
    if name in ("margin", "padding"):
        return list(_sides(name, value))
    if name in ("xcenter", "ycenter"):
        return [(name[0] + "pos", value), (name[0] + "anchor", 0.5)]
    if name in SPREAD:
        if value is None:
            value = (None, None)
        return [pair for n, v in zip(SPREAD[name], value) for pair in expand(n, v)]
    if name == "area":
        if value is None:
            return []
        x, y, w, h = value
        return [("xpos", x), ("ypos", y), ("xanchor", 0), ("yanchor", 0), ("xfill", True), ("yfill", True),
                ("xmaximum", w), ("ymaximum", h), ("xminimum", w), ("yminimum", h)]
    return None


_splits = {}


def split_state(name):
    """A property's state prefix and its name without it, or None."""

    if name not in _splits:
        # The whole name first: `hover_sound` is a property of its own.
        _splits[name] = next(
            ((p, name[len(p):]) for p in PREFIXES if name.startswith(p) and expand(name[len(p):], None) is not None),
            None)
    return _splits[name]


def is_property(name):
    return split_state(name) is not None


def settle(layers):
    """The value of each simple property in each state, from dicts of
    properties, the later over the earlier."""

    out = {state: {} for state in STATES}
    ranks = {state: {} for state in STATES}
    for number, layer in enumerate(layers):
        for full, value in layer.items():
            split = split_state(full)
            if split is None:
                continue
            prefix, name = split
            exact, states = PREFIXES[prefix]
            # One property over one that sets several.
            rank = (number, exact + (name in SIMPLE or name in RENAMED))
            for simple, v in expand(name, value):
                for state in states:
                    if rank >= ranks[state].get(simple, (-1, 0)):
                        ranks[state][simple] = rank
                        out[state][simple] = v
    return out


class Style(object):
    """One style. Setting an attribute sets a property."""

    def __init__(self, parent=None, properties=None, name=None, styles=None):
        d = self.__dict__
        d["_name"] = name
        d["_styles"] = styles
        d["_parent"] = parent._name if isinstance(parent, Style) else parent
        d["_layers"] = [dict(properties)] if properties else []
        d["_settled"] = None

    def _changed(self):
        self.__dict__["_settled"] = None
        if self._styles is not None:
            self._styles.changes += 1

    def __setattr__(self, name, value):
        if name == "properties":
            self.add_properties(value)
            return
        if not is_property(name):
            raise Exception("Style property %s is not known." % name)
        self._layers.append({name: value})
        self._changed()

    def __getattr__(self, name):
        if name.startswith("__"):
            raise AttributeError(name)
        split = split_state(name)
        if split is None:
            raise AttributeError("Style property %s is not known." % name)
        prefix, rest = split
        simple = expand(rest, None)
        states = PREFIXES[prefix][1]
        return self._get("idle_" if not prefix else states[0], simple[0][0]) if simple and states else None

    def __delattr__(self, name):
        for layer in self._layers:
            layer.pop(name, None)
        self._changed()

    def __getitem__(self, index):
        return self._styles.indexed(self, index)

    def _own(self, state):
        if self._settled is None:
            self.__dict__["_settled"] = settle(self._layers)
        return self._settled[state]

    def _get(self, state, name):
        """The value of a simple property in a state."""

        style, seen = self, 0
        while style is not None:
            own = style._own(state)
            if name in own:
                return own[name]
            style = style._styles.parent(style) if style._styles is not None else None
            seen += 1
            if seen > 100:
                raise Exception("Style %s is its own parent." % self._name)
        return None

    def add_properties(self, properties):
        for name in properties:
            if not is_property(name):
                raise Exception("Style property %s is not known." % name)
        self._layers.append(dict(properties))
        self._changed()

    def set_parent(self, parent):
        self.__dict__["_parent"] = parent._name if isinstance(parent, Style) else parent
        self._changed()

    def clear(self):
        self.__dict__["_layers"] = []
        self._changed()

    def take(self, other):
        if isinstance(other, str):
            other = self._styles.get(other)
        self.__dict__["_layers"] = [dict(layer) for layer in other._layers]
        self._changed()

    def __repr__(self):
        return "<Style %s>" % self._name


class Styles(object):
    """`style`: every style by its name."""

    def __init__(self):
        d = self.__dict__
        d["_all"] = {}
        d["changes"] = 0
        for name, parent in BASE_PARENTS.items():
            self._all[name] = Style(parent, None, name, self)
        for name, properties in BASE_PROPERTIES.items():
            self._all[name].add_properties(properties)

    def get(self, name):
        """The style `name`. One that is not declared has the style named
        by what is after its first underscore for a parent."""

        if isinstance(name, Style):
            return name
        style = self._all.get(name)
        if style is None:
            rest = name.lstrip("_")
            _, _, parent = rest.partition("_")
            if not parent:
                raise Exception("Style %r does not exist." % name)
            self.get(parent)
            style = self._all[name] = Style(parent, None, name, self)
        return style

    def exists(self, name):
        return name in self._all

    def parent(self, style):
        parent = style._parent
        return self.get(parent) if parent is not None else None

    def indexed(self, style, index):
        name = "%s[%r]" % (style._name, index)
        if name not in self._all:
            self._all[name] = Style(style._name, None, name, self)
        return self._all[name]

    def create(self, name, parent, description=None):
        self._all[name] = Style(parent, None, name, self)
        return self._all[name]

    def __getattr__(self, name):
        if name.startswith("__"):
            raise AttributeError(name)
        return self.get(name)

    def __setattr__(self, name, value):
        if name == "changes":
            self.__dict__[name] = value
            return
        if not isinstance(value, Style):
            raise Exception("A style can only be set to a Style.")
        d = value.__dict__
        d["_name"] = name
        d["_styles"] = self
        self._all[name] = value
        self.__dict__["changes"] += 1

    def statement(self, name, parent, clear, take, delete, properties):
        """The style statement."""

        style = self._all.get(name)
        if style is None:
            if parent is None:
                try:
                    style = self.get(name)
                except Exception:
                    # Its name says no parent there is.
                    style = self.create(name, "default")
            else:
                style = self.create(name, parent)
        elif parent is not None:
            style.set_parent(parent)
        if clear:
            style.clear()
        if take is not None:
            style.take(take)
        for i in delete:
            delattr(style, i)
        layer = {}
        for key, value in properties:
            if key == "properties":
                layer.update(value)
            else:
                layer[key] = value
        if layer:
            style.add_properties(layer)


# The styles there are before any script says a word, with their parents
# (renpy/common/00style.rpy).
BASE_PARENTS = {"default": None, "empty": None}
for _line in """
    default: text fixed hbox vbox grid side window image_placement image animation say_label say_dialogue
    default: say_thought menu menu_caption menu_choice menu_choice_button input input_prompt centered_window
    default: centered_text centered_vtext hotspot hotbar image_button image_button_image hyperlink hyperlink_text
    default: ruby_text altruby_text viewport drag motion tile frame button button_text large_button
    default: large_button_text label label_text prompt prompt_text bar vbar slider vslider scrollbar vscrollbar
    default: icon gui_text _default
    window: say_window say_who_window menu_window input_window
    vbox: say_vbox say_two_window_vbox
    menu_choice: menu_choice_chosen
    menu_choice_button: menu_choice_chosen_button
    input: input_text
    image_placement: imagemap
    viewport: vpgrid
    motion: transform
    frame: menu_frame
    button: small_button radio_button check_button
    button_text: small_button_text radio_button_text check_button_text
    """.strip().splitlines():
    _parent, _, _names = _line.strip().partition(": ")
    for _name in _names.split():
        BASE_PARENTS[_name] = _parent

BASE_PROPERTIES = {
    "default": {
        "size": 22, "color": "#fff", "bold": False, "italic": False, "underline": False, "strikethrough": False,
        "outlines": [], "layout": "tex", "xanchor": None, "yanchor": None,
    },
    "hbox": {"box_layout": "horizontal"},
    "vbox": {"box_layout": "vertical"},
    "window": {"xfill": True, "xalign": 0.5, "yalign": 1.0, "yminimum": 150},
    "vbar": {"bar_vertical": True},
    "vslider": {"bar_vertical": True},
    "vscrollbar": {"bar_vertical": True, "bar_invert": True},
    "viewport": {"xfill": True, "yfill": True},
    "vpgrid": {"xfill": False, "yfill": False},
    "bar": {"xfill": True},
    "slider": {"xfill": True},
    "scrollbar": {"xfill": True},
    "centered_text": {"text_align": 0.5, "xalign": 0.5, "yalign": 0.5, "layout": "subtitle"},
    "hyperlink_text": {"underline": True, "hover_color": "#0ff", "idle_color": "#08f"},
}


def rgba(value):
    """A colour as four numbers from 0 to 255: `"#rgb"`, `"#rrggbbaa"`, a
    Color or a tuple."""

    if isinstance(value, str):
        digits = value[1:] if value.startswith("#") else ""
        if len(digits) in (3, 4):
            digits = "".join(c * 2 for c in digits)
        if len(digits) == 6:
            digits += "ff"
        try:
            if len(digits) != 8:
                raise ValueError
            return tuple(int(digits[i:i + 2], 16) for i in (0, 2, 4, 6))
        except ValueError:
            raise Exception("%r is not a colour. Colours are like \"#f80\" or \"#ff8800\"." % (value,)) from None
    if isinstance(value, (tuple, list)) and len(value) in (3, 4):
        value = tuple(max(0, min(255, int(v))) for v in value)
        return value if len(value) == 4 else value + (255,)
    raise Exception("%r is not a colour." % (value,))


class Color(tuple):
    """A colour, made from what `rgba` takes, or from `hsv`, `hls` or
    `rgb` with parts from 0.0 to 1.0."""

    def __new__(cls, color=None, hls=None, hsv=None, rgb=None, alpha=1.0):
        if color is not None:
            c = rgba(color)
            # A colour that does not say how see-through it is.
            digits = len(color.lstrip("#")) if isinstance(color, str) else len(color)
            if digits in ((3, 6) if isinstance(color, str) else (3,)):
                c = tuple(c[:3]) + (int(alpha * 255),)
            return tuple.__new__(cls, c)
        if hls is not None:
            rgb = colorsys.hls_to_rgb(*hls)
        elif hsv is not None:
            rgb = colorsys.hsv_to_rgb(*hsv)
        elif rgb is None:
            raise Exception("A Color needs a colour.")
        return tuple.__new__(cls, rgba([round(v * 255) for v in tuple(rgb) + (alpha,)]))

    def __getnewargs__(self):
        return (tuple(self),)

    @property
    def rgb(self):
        return tuple(v / 255.0 for v in self[:3])

    @property
    def hls(self):
        return colorsys.rgb_to_hls(*self.rgb)

    @property
    def hsv(self):
        return colorsys.rgb_to_hsv(*self.rgb)

    @property
    def alpha(self):
        return self[3] / 255.0

    @property
    def hexcode(self):
        return "#%02x%02x%02x" % self[:3] + ("%02x" % self[3] if self[3] != 255 else "")

    def interpolate(self, other, fraction):
        other = rgba(other)
        return Color(tuple(round(a + (b - a) * fraction) for a, b in zip(self, other)))

    def _mixed(self, fraction, other):
        return Color(tuple(round(b + (a - b) * fraction) for a, b in zip(self[:3], other)) + (self[3],))

    def tint(self, fraction):
        """This colour mixed with white; 1.0 is this colour."""
        return self._mixed(fraction, (255, 255, 255))

    def shade(self, fraction):
        """This colour mixed with black; 1.0 is this colour."""
        return self._mixed(fraction, (0, 0, 0))

    def opacity(self, opacity):
        return Color(self[:3] + (round(self[3] * opacity),))

    def replace_opacity(self, opacity):
        return Color(self[:3] + (round(255 * opacity),))

    def rotate_hue(self, rotation):
        h, l, s = self.hls
        return Color(hls=((h + rotation) % 1.0, l, s), alpha=self.alpha)

    def multiply_hls_saturation(self, saturation):
        h, l, s = self.hls
        return Color(hls=(h, l, min(s * saturation, 1.0)), alpha=self.alpha)

    def multiply_value(self, value):
        h, s, v = self.hsv
        return Color(hsv=(h, s, min(v * value, 1.0)), alpha=self.alpha)

    def replace_lightness(self, lightness):
        h, _, s = self.hls
        return Color(hls=(h, lightness, s), alpha=self.alpha)

    def __repr__(self):
        return "<Color %s>" % self.hexcode
