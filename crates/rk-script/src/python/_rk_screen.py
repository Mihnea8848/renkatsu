# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""Screens: showing and hiding them, and turning them into what the host
draws.

At each interaction every shown screen runs from the top with the values
its variables have, and makes a tree of plain values (crate::ui::Ui). The
actions of its buttons stay here, in a list; the host answers with an
index into it. What screens are shown, with their variables, is in the
store, so rollback and saves keep it.

Scopes, styles and `use` follow Ren'Py's renpy/sl2/slast.py (MIT).
"""

import json
import os
import sys

import _rk
import _rk_host
import _rk_revertable
import _rk_subst
import _rk_ui
from _rk_style import PREFIX_SEARCH, rgba, settle, split_state


def _context():
    return sys.modules["renpy"]._context()


def warn(message):
    """Says something once a run, in the Console."""

    told = _context().told
    if message not in told:
        told.add(message)
        print(message)


# What a hotspot over a thing of the scene is highlighted with, as
# crate::ui::Over has it.
HIGHLIGHT_COLORS = ("highlight", "idle_highlight", "highlight_fill", "idle_highlight_fill", "highlight_edge")
BEHIND = ("hidden", "fainter", "visible")


class Code(object):
    """Python text from a script, compiled when first needed."""

    def __init__(self, source, filename, line, mode):
        self.source = source
        self.filename = filename
        self.line = line
        self.mode = mode
        self.code = None
        # Text written in the script, `"..."` or `_("...")`.
        self.literal = source.lstrip(" (_").startswith(("\"", "'"))

    def run(self, scope):
        if self.code is None:
            self.code = _rk.compile_code(self.source, self.filename, self.line, self.mode)
        if self.mode == "eval":
            return eval(self.code, scope)
        exec(self.code, scope)


class Screen(object):
    """A screen statement."""

    def __init__(self, name, parameters, tag, keywords, children, builtin):
        self.name = name
        self.builtin = builtin
        self.parameters = parameters
        self.tag = tag
        self.keywords = keywords
        self.children = children

    def bind(self, store, args, kwargs):
        """The parameters' values."""

        if self.parameters is None:
            if args or kwargs:
                raise Exception("Screen %s takes no parameters." % self.name)
            return {}
        out = {}
        exec(self.parameters, store.__dict__, out)
        return out["_rk_label"](*args, **kwargs)


class Shown(_rk_revertable.RevertableObject):
    """A screen that is shown: its arguments and its variables."""

    # The text box or a page.
    box = False

    def __init__(self, name, tag, zorder, args, kwargs):
        context = _context()
        context.serial += 1
        # Tells this showing apart from one before, for its timers.
        self.serial = context.serial
        self.name = name
        self.tag = tag
        self.zorder = zorder
        self.args = args
        self.kwargs = kwargs
        # The variables `default` made, by where: "" is the screen itself,
        # others are screens it uses.
        self.variables = _rk_revertable.RevertableDict()
        self.widgets = {}
        self.fresh = True

    def local(self, where):
        if where not in self.variables:
            self.variables[where] = _rk_revertable.RevertableDict()
        return self.variables[where]

    @property
    def scope(self):
        return self.local("")


class Scope(dict):
    """A screen's names, over the store's. Python looks a missing global
    up through this, so functions made in the screen see them too."""

    def __init__(self, store, names=()):
        super(Scope, self).__init__(names)
        self.store = store.__dict__

    def __missing__(self, name):
        return self.store[name]


def define(name, parameters, tag, keywords, children):
    """The screen statement."""

    context = _context()
    words = dict(keywords)
    variant = words["variant"].run(context.store.__dict__) if "variant" in words else None
    variants = variant if isinstance(variant, (list, tuple)) else [variant]
    if not context.builtin:
        # The project's screen, in place of ours for every machine.
        for key in [k for k, s in context.screens.items() if k[0] == name and s.builtin]:
            del context.screens[key]
    for v in variants:
        context.screens[name, v] = Screen(name, parameters, tag, keywords, children, context.builtin)


def find(name):
    screens = _context().screens
    for variant in _context().variants + [None]:
        if (name, variant) in screens:
            return screens[name, variant]
    return None


# What the script calls. `renpy` has these.

def has_screen(name):
    return find(name) is not None


def _shown():
    """The screens the script showed, or the game menu's while it is open."""

    context = _context()
    return context.store._screens if context.menu is None else context.menu


def _for_now():
    """Those that go when the interaction ends."""

    context = _context()
    return context.transient if context.menu is None else context.menu


def ensure(context):
    """Gives the store its list of shown screens, saved from now on."""

    d = context.store.__dict__
    if not isinstance(d.get("_screens"), _rk_revertable.RevertableList):
        d["_screens"] = _rk_revertable.RevertableList()
    context.log.track(context.store)
    changed = context.log.trackers[context.store.__name__].ever_been_changed
    changed.add("_screens")
    changed.add("_history_list")
    changed.add("_voice")
    changed.update(("_modes", "nvl_list", "_window", "_window_auto", "_window_next"))


def show_screen(_screen_name, *_args, _layer=None, _zorder=None, _tag=None, _widget_properties=None,
                _transient=False, _box=False, **kwargs):
    """Shows a screen, in place of one with the same tag. With
    `_transient` it goes when the interaction ends. `_box`: it is the text
    box or a page."""

    name = _screen_name
    screen = find(name)
    if screen is None:
        raise Exception("Screen %s is not known." % name)
    context = _context()
    tag = _tag or screen.tag or name
    if _zorder is None:
        words = dict(screen.keywords)
        _zorder = words["zorder"].run(context.store.__dict__) if "zorder" in words else 0
    # A wrong call is told here, where it is made.
    screen.bind(context.store, _args, kwargs)
    shown = Shown(name, tag, _zorder, _args, kwargs)
    shown.widgets = _widget_properties or {}
    shown.box = _box
    old = [s for s in list(_shown()) + _for_now() if s.tag == tag]
    if old and old[0].name == name:
        shown.variables = old[0].variables
        shown.fresh = False
    hide_screen(tag)
    (_for_now() if _transient else _shown()).append(shown)


def hide_screen(tag, layer=None):
    for screens in (_shown(), _for_now()):
        for shown in [s for s in screens if s.tag == tag or s.name == tag]:
            screens.remove(shown)


def get_screen(name, layer=None):
    """The screen shown with this tag or name, or the first of a list of
    them; None if there is none."""

    names = [name] if isinstance(name, str) else list(name)
    for n in names:
        for shown in list(_shown()) + _for_now():
            if n in (shown.tag, shown.name):
                return shown
    return None


def current_screen():
    return _context().current_screen


def get_screen_variable(name, screen=None, layer=None):
    shown = get_screen(screen) if screen else current_screen()
    return shown.scope[name]


def set_screen_variable(name, value, screen=None, layer=None):
    shown = get_screen(screen) if screen else current_screen()
    shown.scope[name] = value


def get_widget_properties(id, screen=None, layer=None):
    """What an element of a screen was given from outside, by its id."""

    shown = get_screen(screen) if screen else current_screen()
    return dict(shown.widgets.get(id, {})) if shown else {}


def variant(name):
    """Whether the game runs on a kind of machine, as "pc" or "touch"."""

    names = [name] if isinstance(name, str) else name
    return any(n in _context().variants for n in names)


def locate(name):
    """A file's path in the project: from `Story`, from its `images`, or
    from the project itself, or one of Renkatsu's own. None if it is not
    there."""

    context = _context()
    if _rk_host.is_builtin(name):
        return name
    if context.root is None or os.path.isabs(name) or ".." in name.replace("\\", "/").split("/"):
        return None
    if name not in context.files:
        tried = ("Story/" + name, "Story/images/" + name, name)
        context.files[name] = next((t for t in tried if os.path.isfile(os.path.join(context.root, t))), None)
    return context.files[name]


def image_file(name):
    """The file of an image named after it: `images/logo big.png` is
    `logo big`."""

    context = _context()
    if context.image_files is None:
        context.image_files = {}
        if context.root is not None:
            top = os.path.join(context.root, "Story", "images")
            for folder, _, files in os.walk(top):
                for f in sorted(files):
                    stem, ext = os.path.splitext(f)
                    if ext.lower() in (".png", ".jpg", ".jpeg", ".webp"):
                        path = os.path.relpath(os.path.join(folder, f), context.root).replace(os.sep, "/")
                        context.image_files.setdefault(" ".join(stem.lower().split()), path)
    return context.image_files.get(name)


def loadable(name, directory=None):
    return locate(name) is not None or (directory is not None and locate(directory + "/" + name) is not None)


# From properties to what the host reads.

def _length(value):
    if isinstance(value, float) or value is None:
        return value
    if type(value) is int or type(value) is bool:
        return int(value)
    if hasattr(value, "absolute"):
        return [float(value)]
    return float(value)


class absolute(float):
    """Pixels that need not be whole."""

    absolute = True


def _number(value):
    return None if value is None else float(value)


def _color(value):
    return None if value is None else list(rgba(value))


def _flag(value):
    return True if value else None


def _corners(value):
    if not value:
        return None
    return [float(v) for v in value] if isinstance(value, (tuple, list)) else [float(value)] * 4


def _shadow(value):
    if not value:
        return None
    x, y, color, blur = tuple(value) + (0,) * (4 - len(value))
    return [float(x), float(y), _color(color), float(blur)]


def _outlines(value):
    out = []
    for i in value or ():
        size, color = i[:2]
        x, y = i[2:4] if len(i) >= 4 else (0, 0)
        out.append([float(size), _color(color), float(x), float(y)])
    return out or None


PLACE = {
    "xpos": _length, "ypos": _length, "xanchor": _length, "yanchor": _length, "xoffset": _number, "yoffset": _number,
    "xminimum": _length, "yminimum": _length, "xmaximum": _length, "ymaximum": _length, "xfill": _flag,
    "yfill": _flag, "clipping": _flag,
}
WINDOW = {
    "rounded": _corners, "border": _number, "border_color": _color, "shadow": _shadow, "zoom": _number,
    "size_group": lambda v: None if v is None else str(v), "spacing": _number, "first_spacing": _number,
    "xspacing": _number, "yspacing": _number, "box_wrap": _flag, "box_wrap_spacing": _number, "box_reverse": _flag,
    "xfit": _flag, "yfit": _flag,
}
TEXT = {
    "size": _number, "color": _color, "bold": _flag, "italic": _flag, "underline": _flag, "strikethrough": _flag,
    "kerning": _number, "text_align": _number, "line_leading": _number, "line_spacing": _number,
    "min_width": _number, "outlines": _outlines,
}
BAR = {
    "rounded": _corners, "thumb_offset": _number, "fore_gutter": _number, "aft_gutter": _number,
    "bar_vertical": _flag, "bar_invert": _flag, "unscrollable": lambda v: None if v is None else str(v),
}
SOLID = {"rounded": _corners}
WINDOW_PARTS = ("background", "foreground", "child")
BAR_PARTS = ("fore_bar", "aft_bar", "thumb")


def _find_file(names, state):
    """The first of the files that is there, trying the state's prefixes."""

    for name in names:
        if name.startswith("#"):
            continue
        for prefix in PREFIX_SEARCH[state]:
            if "[prefix_]" not in name and prefix:
                continue
            path = locate(name.replace("[prefix_]", prefix))
            if path is not None:
                return path
    warn("There is no picture %s." % names[0].replace("[prefix_]", ""))
    return None


def shown_node(value, state):
    """A displayable for the host, in one state."""

    kind, children = value._kind(_find_file, state)
    values = _rk_ui.settled(value, state)
    groups = {"text": (PLACE, TEXT), "solid": (PLACE, SOLID)}.get(kind["is"], (PLACE,))
    node = {"kind": kind, "style": style_json(values.get, state, groups)}
    if children:
        node["children"] = [shown_node(c, state) for c in children]
    return node


def style_json(get, state, groups, parts=()):
    """The style properties of `groups` that have a value."""

    out = {}
    for group in groups:
        for name, make in group.items():
            value = get(name)
            if value is None:
                continue
            value = make(value)
            if value is not None:
                out[name] = value
        if group is WINDOW:
            for name in ("margin", "padding"):
                sides = [_length(get("%s_%s" % (side, name)) or 0) for side in ("left", "top", "right", "bottom")]
                if any(sides):
                    out[name] = sides
        if group is TEXT:
            font = get("font")
            if isinstance(font, str) and font != "DejaVuSans.ttf":
                path = locate(font)
                if path is not None:
                    out["font"] = path
                else:
                    warn("There is no font %s." % font)
            if get("layout") == "nobreak":
                out["nobreak"] = True
    for name in parts:
        value = get(name)
        if value is not None:
            out[name] = shown_node(_rk_ui.displayable(value), state)
    return out


class Look(object):
    """The style an element has: its named style, under the properties it
    was given itself."""

    def __init__(self, style, properties, groups, parts=()):
        self.style = style
        self.own = settle([properties])
        self.pin = getattr(properties.get("pos"), "place", None)
        self.groups = groups
        self.parts = parts

    def get(self, state, name):
        own = self.own[state]
        return own[name] if name in own else self.style._get(state, name)

    def json(self, state):
        return style_json(lambda name: self.get(state, name), state, self.groups, self.parts)

    def put(self, node, focus):
        """Writes the style into a node, with how it looks under the
        pointer where that differs."""

        state, hover = focus
        node["style"] = self.json(state)
        if self.pin is not None:
            node["pin"] = self.pin
        if hover is not None:
            over = self.json(hover)
            if over != node["style"]:
                node["hover"] = over
        return node


class _Loop(BaseException):
    def __init__(self, stop):
        self.stop = stop


# Text that is not in a button, or in one that takes no clicks.
PLAIN = ("insensitive_", None)

BUTTON_WORDS = ("action", "clicked", "hovered", "unhovered", "alternate", "selected", "sensitive", "keysym",
                "alternate_keysym")


class Sounds(_rk_ui.Action):
    """Plays a sound of the interface."""

    def __init__(self, sound):
        self.sound = sound

    def __call__(self):
        sys.modules["_rk_sound"].play_once(self.sound)


class Builder(object):
    """Makes one screen's tree."""

    def __init__(self, context, shown, actions):
        self.context = context
        self.store = context.store
        self.shown = shown
        self.actions = actions
        self.keys = []
        self.timers = []
        self.later = []
        # Where a style without a name of its own gets one from.
        self.prefix = None
        self.focus = PLAIN
        # The button being read, whose keys work only on it.
        self.button = None
        self.where = ""
        # The blocks `transclude` stands for, the innermost last.
        self.blocks = []
        # How often each `use` ran.
        self.used = {}

    def screen(self):
        shown = self.shown
        ast = find(shown.name)
        if ast is None:
            return None
        self.enter(shown)
        scope = Scope(self.store, ast.bind(self.store, shown.args, shown.kwargs))
        scope.update(shown.scope)
        words = {}
        self.keywords(ast.keywords, ast.children, scope, words)
        self.style_prefix(words)
        children = []
        self.children(ast.children, scope, children)
        fresh, shown.fresh = shown.fresh, False
        if fresh:
            for action in self.later:
                _rk_ui.run(action)
        return {"name": shown.name, "serial": shown.serial, "modal": bool(words.get("modal")),
                "passing": any(shown is s for s in self.context.transient)
                # A text box that stays in sight is there for what comes next.
                and not (shown.box and self.context.store._window),
                "children": children, "keys": self.keys, "timers": self.timers}

    def enter(self, shown):
        self.context.current_screen = shown
        self.context.current_variables = shown.scope
        self.context.current_local = shown.local(self.where)

    def act(self, action, value=False):
        """The number of an action. `value`: it gets what the player set."""

        if action is None:
            return None
        self.actions.append((action, value, self.shown, self.where))
        return len(self.actions) - 1

    # Reading.

    def style_prefix(self, words):
        for name in ("style_prefix", "style_group"):
            if name in words:
                self.prefix = words.pop(name)

    def keywords(self, keywords, children, scope, out):
        """The properties of a block, with those of the `if`s in it."""

        for name, code in keywords:
            value = code.run(scope)
            if name == "arguments":
                out["arguments"] = tuple(value)
            elif name == "properties":
                out.update(value)
            else:
                out[name] = value
        for child in children:
            if child[0] in ("if", "showif") and any(self.has_keywords(b) for _, b in child[1]):
                block = self.taken(child[1], scope)
                if block is not None:
                    self.keywords(block[0], block[1], scope, out)

    def has_keywords(self, block):
        return bool(block[0]) or any(c[0] in ("if", "showif") and any(self.has_keywords(b) for _, b in c[1]) for c in block[1])

    def taken(self, entries, scope):
        """The block of the first entry that is true."""

        for condition, block in entries:
            if condition is None or condition.run(scope):
                return block
        return None

    def children(self, items, scope, out):
        for item in items:
            getattr(self, "do_" + item[0])(item, scope, out)

    # Statements.

    def do_if(self, item, scope, out):
        block = self.taken(item[1], scope)
        if block is not None:
            self.children(block[1], scope, out)

    # `showif` shows and hides at once; its animations are for later.
    do_showif = do_if

    def do_for(self, item, scope, out):
        _, target, index, items, block = item
        for value in items.run(scope):
            if isinstance(target, str):
                scope[target] = value
            else:
                scope["_sl2_i"] = value
                target.run(scope)
            try:
                self.children(block[1], scope, out)
            except _Loop as e:
                if e.stop:
                    break

    def do_break(self, item, scope, out):
        raise _Loop(True)

    def do_continue(self, item, scope, out):
        raise _Loop(False)

    def do_python(self, item, scope, out):
        item[1].run(scope)

    def do_default(self, item, scope, out):
        _, name, value = item
        variables = self.shown.local(self.where)
        if name not in variables:
            variables[name] = value.run(scope)
        scope[name] = variables[name]

    def do_transclude(self, item, scope, out):
        if not self.blocks:
            return
        block = self.blocks.pop()
        if block is not None:
            contents, inner, prefix, where = block
            kept = self.prefix, self.where
            self.prefix, self.where = prefix, where
            self.enter(self.shown)
            words = {}
            self.keywords(contents[0], contents[1], inner, words)
            self.style_prefix(words)
            self.children(contents[1], inner, out)
            self.prefix, self.where = kept
            self.enter(self.shown)
        self.blocks.append(block)

    def do_use(self, item, scope, out):
        _, target, arguments, id_code, block, place = item
        name = target if isinstance(target, str) else target.run(scope)
        ast = find(name)
        if ast is None:
            raise Exception("There is no screen named %s." % name)
        args, kwargs = arguments.run(scope) if arguments is not None else ((), {})
        kept = self.prefix, self.where
        if ast.parameters is not None:
            inner = Scope(self.store, ast.bind(self.store, args, kwargs))
            self.where = "%s/%s" % (self.where, id_code.run(scope) if id_code is not None else place)
            # The same place twice, in a loop.
            count = self.used.get(self.where, 0)
            self.used[self.where] = count + 1
            if count:
                self.where += "#%d" % count
            inner.update(self.shown.local(self.where))
        else:
            if args or kwargs:
                raise Exception("Screen %s takes no parameters." % name)
            inner = scope
        self.enter(self.shown)
        self.blocks.append((block, scope) + kept if block is not None else None)
        words = {}
        self.keywords(ast.keywords, ast.children, inner, words)
        self.style_prefix(words)
        self.children(ast.children, inner, out)
        self.blocks.pop()
        self.prefix, self.where = kept
        self.enter(self.shown)

    # Elements.

    def do_element(self, item, scope, out):
        _, name, positional, block, variable = item
        words = {}
        args = tuple(code.run(scope) for code in positional)
        literal = bool(positional) and positional[0].literal
        self.keywords(block[0], block[1], scope, words)
        args += words.pop("arguments", ())
        kept = self.prefix, self.focus
        self.style_prefix(words)
        shown_id = words.pop("id", None)
        prefer = words.pop("prefer_screen_to_id", False)
        for key, value in self.shown.widgets.get(shown_id, {}).items():
            # What the screen's own text says is filled in whatever the id.
            if not (prefer and key in words) and not (key == "substitute" and literal):
                words[key] = value
        at = words.pop("at", None)
        for unused in ("focus", "default_focus", "group_alt", "extra_alt", "alt", "tooltip"):
            words.pop(unused, None)
        if name != "input":
            words.pop("default", None)
        self.literal = literal
        after = words.pop("after_text", False)
        node = getattr(self, "make_" + name, self.make_unknown)(name, args, words, block, scope)
        # Only a line waits for a click that goes on.
        if node is not None and not (after and _context().waits != "say"):
            if shown_id is not None:
                node["id"] = str(shown_id)
            if after:
                node["after_text"] = True
            for transform in reversed(at if isinstance(at, (list, tuple)) else [at] if at is not None else []):
                node = self.moved(node, transform)
            out.append(node)
        if variable is not None:
            scope[variable] = node
        self.prefix, self.focus = kept

    def moved(self, node, transform):
        """An element `at` a transform."""

        if not isinstance(transform, _rk_ui.Transform):
            return node
        style = style_json(_rk_ui.settled(transform, "idle_").get, "idle_", (PLACE,))
        if not style and transform._look() == _rk_ui.PLAIN_LOOK:
            return node
        # Where the transform says nothing, the child's own place holds.
        own = {k: v for k, v in node["style"].items() if k in ("xpos", "ypos", "xanchor", "yanchor", "xoffset", "yoffset")}
        return {"kind": transform._look(), "style": dict(own, **style), "children": [node]}

    def look(self, suffix, words, groups, parts=(), named=None):
        """The style of an element whose style is named `suffix` unless it
        or the prefix says otherwise."""

        style = words.pop("style", None)
        suffix = words.pop("style_suffix", None) or suffix
        if style is None:
            style = named
        if style is None:
            style = "%s_%s" % (self.prefix, suffix) if self.prefix is not None else suffix
        properties = {k: v for k, v in words.items() if split_state(k) is not None}
        return Look(self.store.style.get(style), properties, groups, parts)

    def inside(self, block, scope):
        out = []
        self.children(block[1], scope, out)
        return out

    def make_unknown(self, name, args, words, block, scope):
        warn("The screen statement %s does not work in Renkatsu yet." % name)
        look = self.look("fixed", {}, (PLACE, WINDOW), named="fixed")
        return look.put({"kind": {"is": "fixed"}, "children": self.inside(block, scope)}, self.focus)

    def make_null(self, name, args, words, block, scope):
        width, height = words.pop("width", 0), words.pop("height", 0)
        look = self.look("default", dict({"xsize": width, "ysize": height}, **words), (PLACE,), named="default")
        return look.put({"kind": {"is": "null"}}, self.focus)

    def text(self, text, scope, substitute=None):
        """What a text shows: a string with its [names] filled in."""

        if isinstance(text, (list, tuple)):
            text = "".join(str(t) for t in text)
        text = str(text)
        if substitute is False:
            return text
        if self.literal:
            return _rk_subst.substitute(text, self.store, scope)[0]
        return _rk_subst.substitute_value(text, self.store, scope)

    def make_text(self, name, args, words, block, scope):
        text = self.text(args[0], scope, words.pop("substitute", None))
        cps = words.pop("slow_cps", None) or words.pop("slow", None)
        look = self.look("text", words, (PLACE, TEXT))
        kind = {"is": "text", "text": text}
        # What was read already is there at once.
        context = _context()
        if cps and not context.skipping and not context.log.in_rollback():
            kind["slow"] = float(self.store.preferences.text_cps if cps is True else cps)
        return look.put({"kind": kind}, self.focus)

    def make_icon(self, name, args, words, block, scope):
        look = self.look("icon", dict(words), (PLACE, TEXT))
        file = locate("icons/%s.png" % args[0])
        if file is None:
            return look.put({"kind": {"is": "icon", "name": str(args[0])}}, self.focus)
        # The project's own picture of it.
        size = look.get(self.focus[0], "size")
        look = self.look("icon", dict(words, xysize=(size, size)), (PLACE,))
        return look.put({"kind": {"is": "image", "file": file, "fit": "contain"}}, self.focus)

    def box(self, kind, name, words, block, scope):
        look = self.look(name, words, (PLACE, WINDOW))
        node = look.put({"kind": {"is": kind}}, self.focus)
        node["children"] = self.inside(block, scope)
        return node

    def make_hbox(self, name, args, words, block, scope):
        return self.box("horizontal", name, words, block, scope)

    def make_vbox(self, name, args, words, block, scope):
        return self.box("vertical", name, words, block, scope)

    def make_fixed(self, name, args, words, block, scope):
        return self.box("fixed", name, words, block, scope)

    def make_grid(self, name, args, words, block, scope):
        node = self.box("fixed", name, words, block, scope)
        cols, rows = int(args[0]), int(args[1])
        if len(node["children"]) > cols * rows:
            raise Exception("Grid overfull.")
        node["kind"] = {"is": "grid", "cols": cols, "rows": rows, "transpose": bool(words.get("transpose"))}
        return node

    def make_window(self, name, args, words, block, scope):
        look = self.look(name, words, (PLACE, WINDOW), WINDOW_PARTS)
        node = look.put({"kind": {"is": "window"}}, self.focus)
        node["children"] = self.inside(block, scope)
        return node

    make_frame = make_window

    def press(self, words):
        """A button's actions, and the state it is in from here on."""

        given = {k: words.pop(k) for k in BUTTON_WORDS if k in words}
        action = given.get("action")
        selected = given.get("selected")
        sensitive = given.get("sensitive")
        if selected is None:
            selected = _rk_ui.is_selected(action)
        if sensitive is None:
            sensitive = _rk_ui.is_sensitive(action)
        clicked = action if action is not None else given.get("clicked")
        role = "selected_" if selected else ""
        button = {}
        if clicked is None or not sensitive:
            self.focus = (role + "insensitive_", None)
            return button
        self.focus = (role + "idle_", role + "hover_")
        button["action"] = self.act(clicked)
        for word in ("alternate", "hovered", "unhovered"):
            if given.get(word) is not None:
                button[word] = self.act(given[word])
        keys = given.get("keysym")
        if keys:
            button["keys"] = [keys] if isinstance(keys, str) else list(keys)
        return button

    def sounds(self, button, look):
        """The sounds of its style come before what it does."""

        if "action" not in button:
            return
        for word, sound in (("action", look.get(self.focus[1], "activate_sound")),
                            ("hovered", look.get(self.focus[1], "hover_sound"))):
            if sound is None:
                continue
            if word in button:
                action, *rest = self.actions[button[word]]
                self.actions[button[word]] = ([Sounds(sound), action], *rest)
            else:
                button[word] = self.act(Sounds(sound))

    def make_button(self, name, args, words, block, scope):
        button = self.press(words)
        look = self.look(name, words, (PLACE, WINDOW), WINDOW_PARTS)
        node = look.put({"kind": {"is": "window"}, "button": button}, self.focus)
        self.sounds(button, look)
        outer, self.button = self.button, button
        node["children"] = self.inside(block, scope)
        self.button = outer
        return node

    def make_hotspot(self, name, args, words, block, scope):
        colors = {word: words.pop(word, None) for word in HIGHLIGHT_COLORS}
        behind = words.pop("highlight_behind", "hidden")
        if behind not in BEHIND:
            raise ValueError("There is no highlight_behind %r. It is one of: %s." % (behind, ", ".join(BEHIND)))
        if not hasattr(args[0], "thing"):
            words["area"] = tuple(args[0])
            return self.make_button(name, args, words, block, scope)
        node = self.make_button(name, args, words, block, scope)
        node["over"] = {"thing": args[0].thing(), "highlight_behind": behind}
        node["over"].update((word, _color(color)) for word, color in colors.items() if color is not None)
        return node

    def make_imagemap(self, name, args, words, block, scope):
        ground = words.pop("ground", None) or words.pop("idle", None)
        warn("An imagemap shows its ground picture; its hover pictures do not show in Renkatsu yet.")
        node = self.box("fixed", name, words, block, scope)
        if ground is not None:
            node["children"].insert(0, shown_node(_rk_ui.displayable(ground), "idle_"))
        return node

    def make_textbutton(self, name, args, words, block, scope):
        text_words = {k[5:]: words.pop(k) for k in list(words) if k.startswith("text_")}
        substitute = words.pop("substitute", None)
        words.pop("scope", None)
        button = self.press(words)
        look = self.look("button", words, (PLACE, WINDOW), WINDOW_PARTS)
        node = look.put({"kind": {"is": "window"}, "button": button}, self.focus)
        self.sounds(button, look)
        node["children"] = [self.caption(args[0], look, text_words, scope, substitute)]
        return node

    def make_label(self, name, args, words, block, scope):
        text_words = {k[5:]: words.pop(k) for k in list(words) if k.startswith("text_")}
        look = self.look("label", words, (PLACE, WINDOW), WINDOW_PARTS)
        node = look.put({"kind": {"is": "window"}}, self.focus)
        if args[0] is not None:
            node["children"] = [self.caption(args[0], look, text_words, scope, words.get("substitute"))]
        return node

    def caption(self, text, outer, words, scope, substitute):
        """The text of a textbutton or a label, whose style is named after
        its own."""

        look = self.look("text", words, (PLACE, TEXT), named="%s_text" % outer.style._name)
        return look.put({"kind": {"is": "text", "text": self.text(text, scope, substitute)}}, self.focus)

    def make_imagebutton(self, name, args, words, block, scope):
        auto = words.pop("auto", None)
        pictures = {}
        for state in ("insensitive", "idle", "hover", "selected_insensitive", "selected_idle", "selected_hover"):
            value = words.pop(state, None)
            if value is None and auto is not None:
                file = auto % state
                value = file if locate(file) is not None else None
            if value is not None:
                pictures[state + "_"] = value
        words.pop("image_style", None)
        button = self.press(words)
        look = self.look("image_button", words, (PLACE, WINDOW), WINDOW_PARTS)
        for state, own in look.own.items():
            tried = [state, state.replace("selected_", ""), "idle_"]
            own["child"] = next((pictures[t] for t in tried if t in pictures), None)
        self.sounds(button, look)
        return look.put({"kind": {"is": "window"}, "button": button}, self.focus)

    def make_add(self, name, args, words, block, scope):
        value = args[0]
        if isinstance(value, str) and "[" in value and "[prefix_]" not in value:
            value = self.text(value, scope)
        value = _rk_ui.displayable(value)
        if value is None:
            return None
        node = shown_node(value, self.focus[0])
        words = {k: v for k, v in words.items() if k not in ("alt", "tooltip")}
        if isinstance(words.get("size"), (tuple, list)):
            words["xysize"] = words.pop("size")
        if words:
            own = _rk_ui.place_only(words)
            node["style"].update(style_json(settle([own])["idle_"].get, "idle_", (PLACE,)))
            if any(w in words for w in ("alpha", "zoom", "xzoom", "yzoom")):
                node = self.moved(node, _rk_ui.Transform(None, **words))
        return node

    make_image = make_add

    def make_transform(self, name, args, words, block, scope):
        children = self.inside(block, scope)
        transform = _rk_ui.Transform(None, **words)
        style = style_json(_rk_ui.settled(transform, "idle_").get, "idle_", (PLACE,))
        return {"kind": transform._look(), "style": style, "children": children}

    def make_key(self, name, args, words, block, scope):
        action = words.get("action")
        if action is not None and _rk_ui.is_sensitive(action):
            sound = words.get("activate_sound")
            number = self.act(action if sound is None else [Sounds(sound), action])
            # In a button it works while the button has the focus.
            keys = self.keys if self.button is None else self.button.setdefault("on_focus", [])
            for key in [args[0]] if isinstance(args[0], str) else args[0]:
                keys.append({"key": key, "action": number})

    def make_dismiss(self, name, args, words, block, scope):
        self.keys.append({"key": "dismiss", "action": self.act(words.get("action") or _rk_ui.NullAction())})

    def make_timer(self, name, args, words, block, scope):
        action = words.get("action")
        if action is not None:
            self.timers.append({"seconds": float(args[0]), "action": self.act(action), "repeat": bool(words.get("repeat"))})

    def make_on(self, name, args, words, block, scope):
        events = [args[0]] if isinstance(args[0], str) else args[0]
        if "show" in events:
            self.later.append(words.get("action"))

    def make_mousearea(self, name, args, words, block, scope):
        look = self.look("default", words, (PLACE,), named="default")
        button = {w: self.act(words[w]) for w in ("hovered", "unhovered") if words.get(w) is not None}
        return look.put({"kind": {"is": "window"}, "button": button}, self.focus)

    def make_bar(self, name, args, words, block, scope):
        given = {k: words.pop(k, None) for k in ("adjustment", "range", "value", "changed", "hovered", "unhovered",
                                                 "released", "action")}
        value, adjustment = given["value"], given["adjustment"]
        style = "vbar" if name == "vbar" else "bar"
        if isinstance(value, (_rk_ui.BarValue, _rk_ui.Later)):
            adjustment = value.get_adjustment()
            style = value.get_style()[name == "vbar"]
        elif adjustment is None:
            changed = given["changed"]
            adjustment = _rk_ui.Adjustment(range=given["range"] if given["range"] is not None else 1,
                                           value=value or 0, changed=changed)
        extra = given["action"]
        number = None
        if adjustment.adjustable:
            def change(new):
                result = adjustment.change(float(new) if not isinstance(adjustment.range, int) else round(float(new)))
                return result if result is not None else _rk_ui.run(extra)
            number = self.act(change, True)
            self.focus = ("idle_", "hover_")
        look = self.look(style, words, (PLACE, BAR), BAR_PARTS)
        node = look.put({"kind": {"is": "bar", "value": float(adjustment.value), "range": float(adjustment.range or 1),
                                  "action": number}}, self.focus)
        return node

    make_vbar = make_bar

    def make_viewport(self, name, args, words, block, scope):
        parts = {"side_": {}, "vscrollbar_": {}, "scrollbar_": {}, "viewport_": {}}
        for key in list(words):
            for part in parts:
                if key.startswith(part):
                    parts[part][key[len(part):]] = words.pop(key)
                    break
        bars = words.pop("scrollbars", None)
        child_size = words.pop("child_size", None) or (None, None)
        spacing = words.pop("spacing", None) if name == "viewport" else None
        focus, self.focus = self.focus, ("idle_", "hover_")

        def bar(style, own):
            look = self.look(style, own, (PLACE, BAR), BAR_PARTS)
            made = look.put({}, self.focus)
            return {"style": made["style"], "hover": made.get("hover")}

        kind = {
            "is": "viewport", "x": _length(words.pop("xinitial", 0) or 0), "y": _length(words.pop("yinitial", 0) or 0),
            "wheel": bool(words.pop("mousewheel", False)), "draggable": bool(words.pop("draggable", False)),
            "across": bar("scrollbar", parts["scrollbar_"]) if bars and bars != "vertical" else None,
            "down": bar("vscrollbar", parts["vscrollbar_"]) if bars and bars != "horizontal" else None,
            "child": [_number(child_size[0]), _number(child_size[1])],
        }
        self.focus = focus
        side = self.look("side", dict(parts["side_"]), (PLACE, WINDOW)) if bars else None
        kind["gap"] = float(side.get("idle_", "spacing") or 0) if side else 0.0
        if spacing is not None:
            kind["gap"] = float(spacing)
        own = {k: words[k] for k in list(words) if k != "spacing"}
        look = self.look(name, dict(own, **dict(parts["side_"], **parts["viewport_"])), (PLACE, WINDOW))
        if side is not None:
            # With scrollbars the side is what is placed and sized.
            for state in look.own:
                for prop in PLACE:
                    if prop not in look.own[state] and side.get(state, prop) not in (None, False):
                        look.own[state][prop] = side.get(state, prop)
        node = look.put({"kind": kind}, self.focus)
        children = self.inside(block, scope)
        if name == "vpgrid":
            cols, rows = words.get("cols"), words.get("rows")
            count = max(len(children), 1)
            cols = cols or -(-count // (rows or 1))
            rows = rows or -(-count // cols)
            gap = words.get("spacing", self.store.style.vpgrid.spacing) or 0
            space = {k: float(words[k]) for k in ("xspacing", "yspacing") if words.get(k) is not None}
            grid = {"kind": {"is": "grid", "cols": cols, "rows": rows, "transpose": bool(words.get("transpose"))},
                    "style": dict({"spacing": float(gap)}, **space), "children": children}
            children = [grid]
        node["children"] = children
        return node

    make_vpgrid = make_viewport

    def make_input(self, name, args, words, block, scope):
        given = {k: words.pop(k, None) for k in ("default", "length", "allow", "exclude", "prefix", "suffix", "changed",
                                                 "value", "mask", "action", "multiline")}
        value = given["value"]
        text = value.get_text() if value is not None else given["default"] or ""

        def changed(new):
            if value is not None:
                value.set_text(new)
            if given["changed"] is not None:
                given["changed"](new)

        def entered(new):
            changed(new)
            if given["action"] is not None:
                return _rk_ui.run(given["action"])
            if value is not None:
                return value.enter()
            return None if given["changed"] is not None else new

        look = self.look("input", words, (PLACE, TEXT))
        if value is not None and not value.active():
            text = "%s%s%s" % (given["prefix"] or "", text, given["suffix"] or "")
            return look.put({"kind": {"is": "text", "text": text.replace("{", "{{")}}, self.focus)
        tells = value is not None or given["changed"] is not None
        kind = {
            "is": "input", "text": str(text), "length": given["length"], "allow": given["allow"],
            "exclude": given["exclude"], "prefix": given["prefix"] or "", "suffix": given["suffix"] or "",
            "mask": given["mask"], "changed": self.act(changed, True) if tells else None,
            "entered": self.act(entered, True),
        }
        return look.put({"kind": kind}, self.focus)

    def make_side(self, name, args, words, block, scope):
        # Placed as a box for the usual "c r" and "c b".
        places = args[0].split()
        down = any(p in ("t", "b") for p in places)
        node = self.box("vertical" if down else "horizontal", "side", words, block, scope)
        return node


def build(context):
    """All the screens shown now, as JSON for the host."""

    actions = []
    screens = []
    overlay = []
    main_menu = context.store.__dict__.get("main_menu")
    for name in () if main_menu else dict.fromkeys(getattr(context.store.config, "overlay_screens", ())):
        # A project with a GUI of its own has its own overlays too.
        ours = context.own_gui and has_screen(name) and find(name).builtin
        if context.menu is None and get_screen(name) is None and has_screen(name) and not ours:
            shown = context.overlays.get(name)
            if shown is None:
                shown = context.overlays[name] = Shown(name, name, zorder_of(name), (), {})
            overlay.append(shown)
    shows = list(_shown()) if context.menu is not None else list(_shown()) + context.transient + overlay
    for shown in sorted(shows, key=lambda s: s.zorder):
        screen = Builder(context, shown, actions).screen()
        if screen is not None:
            screens.append(screen)
    keys = []
    for key, action in keymap(context):
        if action is not None and _rk_ui.is_sensitive(action):
            actions.append((action, False, None, ""))
            keys.append({"key": key, "action": len(actions) - 1})
    context.actions = actions
    config = context.store.config
    size = [float(config.screen_width), float(config.screen_height)]
    volume = context.store.preferences.volume
    return json.dumps({"size": size, "screens": screens, "keys": keys, "menu": held(),
                       "fullscreen": bool(context.store.preferences.fullscreen) if context.window else None,
                       "main_menu": bool(context.store.__dict__.get("main_menu")),
                       "map": context.places.shown is not None and context.menu is None,
                       "volumes": {m: volume(m) for m in sys.modules["_rk_sound"].get_all_mixers()}},
                      allow_nan=False)


def held():
    """Whether the game waits behind its menu or a question."""

    context = _context()
    return context.menu is not None or any(s.tag == "confirm" for s in context.transient)


def keymap(context):
    """What the keys no screen takes do, by Ren'Py's names for them."""

    files = sys.modules["_rk_files"]
    # The window's own: its close button, and filling the screen.
    window = [("quit", files.Quit()), ("toggle_fullscreen", _rk_ui.Preference("display", "toggle"))]
    if not context.window:
        window = []
    if context.menu is not None:
        return window + [("game_menu", _rk_ui.Return())]
    if context.store.__dict__.get("main_menu"):
        return window
    skip = _rk_ui.Skip()
    has = getattr(context.store.config, "has_quicksave", True)

    def quick(action):
        return action if has and action.get_sensitive() else None

    return window + [
        ("rollback", _rk_ui.Rollback()), ("rollforward", _rk_ui.RollForward()), ("toggle_skip", skip),
        ("skip", _rk_ui.HoldSkip(True) if skip.get_sensitive() else None),
        ("stop_skipping", _rk_ui.HoldSkip(False) if context.skipping else None), ("game_menu", _rk_ui.ShowMenu()),
        ("K_F5", quick(files.QuickSave())), ("K_F9", quick(files.QuickLoad())),
    ]


def zorder_of(name):
    words = dict(find(name).keywords)
    return words["zorder"].run(_context().store.__dict__) if "zorder" in words else 0


def act(number, value):
    """Runs an action the player chose: 1 if it ends the interaction, with
    what it gave in the context, 2 if that is to go forward again, and 0 if
    the interaction goes on."""

    context = _context()
    if not 0 <= number < len(context.actions):
        return 0
    action, takes, shown, where = context.actions[number]
    context.current_screen = shown
    if shown is not None:
        context.current_variables = shown.scope
        context.current_local = shown.local(where)
    context.forward = False
    context.acting = True
    result = action(value if value is not None else "") if takes else _rk_ui.run(action)
    if result is None:
        return 0
    if context.menu is not None:
        # The game menu closes, and the game is where it was.
        context.menu = None
        config = context.store.config
        sys.modules["_rk_transition"].transition(
            config.game_main_transition if context.store.__dict__.get("main_menu") else config.exit_transition)
        return 0
    if context.forward:
        return 2
    context.result = result
    return 1


# The `gui` and `config` stores.

CONFIG = {
    "screen_width": 1920, "screen_height": 1080, "name": "", "version": "", "window_title": None, "developer": False,
    "history_length": 250, "thumbnail_width": 512, "thumbnail_height": 288,
    "window": None, "enter_transition": None, "exit_transition": None,
    "intra_transition": None, "after_load_transition": None, "end_game_transition": None,
    "main_game_transition": None, "game_main_transition": None, "end_splash_transition": None,
    "enter_yesno_transition": None, "exit_yesno_transition": None,
    "sample_sound": None, "sample_voice": None, "has_autosave": True,
    "has_quicksave": True, "check_conflicting_properties": False, "say_layer": "screens",
    "choice_layer": "screens", "renpy_base": "", "allow_skipping": True, "save": True, "autosave_on_choice": True, "autosave_on_quit": True,
    "autosave_slots": 10, "quicksave_slots": 10, "linear_saves_page_size": None, "file_slotname_callback": None,
}
CONFIG_LISTS = ("overlay_screens", "character_id_prefixes", "always_shown_screens", "context_clear_layers",
                "menu_clear_layers", "searchpath")


def fill_stores(store, config, gui):
    """What the stores of a new game begin with."""

    R = _rk_revertable
    config.__dict__.update(CONFIG)
    for name in CONFIG_LISTS:
        setattr(config, name, R.RevertableList())
    sys.modules["_rk_callbacks"].fill(config)
    sys.modules["_rk_sound"].fill(config)
    voice = sys.modules["_rk_voice"]
    voice.fill(config)
    store.__dict__.update(_rk_ui.STORE_NAMES)
    store.__dict__.update(sys.modules["_rk_files"].STORE_NAMES)
    store.__dict__.update(voice.STORE_NAMES)
    store.__dict__["_voice"] = voice._Voice()
    sys.modules["_rk_pictures"].fill(_context(), store, config)
    sys.modules["_rk_window"].fill(store, config)
    store.__dict__["absolute"] = absolute
    store.__dict__["Style"] = __import__("_rk_style").Style
    store.__dict__["main_menu"] = False
    store.__dict__["_history_list"] = R.RevertableList()
    store.__dict__["_in_replay"] = None
    g = gui.__dict__

    def init(width, height, fov=75):
        """Says the project has a GUI of its own, made for a screen of
        this size: where it has a style, Renkatsu's of that name goes."""
        config.screen_width = width
        config.screen_height = height
        _context().own_gui = True

    def variant_of(f, name=None):
        if variant(name or f.__name__):
            f()
        return f

    def get(kind, name):
        return g.get("%s_%s" % (kind, name) if kind is not None else name)

    def button_properties(kind):
        borders = get(kind, "borders")
        tile = get(kind, "tile")
        names = ["gui/button/%s_[prefix_]background.png" % kind[:-7]] if kind != "button" else []
        names.append("gui/button/[prefix_]background.png")
        out = {}
        if any(loadable(n.replace("[prefix_]", p)) for n in names for p in ("", "idle_", "hover_")):
            out["background"] = _rk_ui.Frame(names, borders or g.get("button_borders") or _rk_ui.Borders(), tile=tile)
        if borders is not None:
            out["padding"] = borders.padding
        for name, prop in (("width", "xsize"), ("height", "ysize")):
            if get(kind, name) is not None:
                out[prop] = get(kind, name)
        return out

    def text_properties(kind=None, accent=False):
        out = {}
        if accent and g.get("accent_color") is not None:
            out["color"] = g["accent_color"]
        start = "%s_text_" % kind if kind is not None else "text_"
        align = get(kind, "text_xalign") if kind is not None else None
        if align is not None:
            out.update(xalign=align, text_align=align)
        for name in list(g):
            if name.startswith(start) and g[name] is not None:
                split = split_state(name[len(start):])
                if split is None or (split[1] in PLACE and kind is None):
                    continue
                if split[1] != "xalign":
                    out[name[len(start):]] = g[name]
        return out

    def preference(name, default=None):
        kept = _context().gui_preferences
        return kept.setdefault(name, default)

    g.update(init=init, scale=lambda n: int(n), variant=variant_of, button_properties=button_properties,
             text_properties=text_properties, button_text_properties=text_properties, preference=preference,
             accent_color=None, button_borders=None)
