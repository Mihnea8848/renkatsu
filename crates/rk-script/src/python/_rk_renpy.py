# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The `renpy` module that story scripts see, and the names every store
starts with (Character, narrator, _). Its functions follow Ren'Py's
documented behaviour; they are written here, not copied.

The story thread runs Python on its own thread. What a function needs of
its story (the store, the dynamic stack) is in `_state`, which is local to
that thread. Waiting for the player goes to `_rk_host`, made in Rust.
"""

import threading

import _rk_host
import _rk_subst

_state = threading.local()


def _context():
    context = getattr(_state, "context", None)
    if context is None:
        raise Exception("This works only while a story runs.")
    return context


class _Context(object):
    """A story's state that is not in the store."""

    def __init__(self, store):
        self.store = store
        # One dict per call: the values `dynamic` replaced, to put back on
        # return. A missing value is _MISSING.
        self.dynamic_stack = [{}]
        # The names each store gave a default to, by store name.
        self.defaults_set = {}


_MISSING = object()


# Control exceptions. They derive from BaseException, so that a script's
# `except Exception:` does not catch them, as in Ren'Py.

class JumpException(BaseException):
    """Raised by renpy.jump: the story goes on at the label args[0]."""


class CallException(BaseException):
    """Raised by renpy.call."""

    def __init__(self, label, args, kwargs, from_current=False):
        BaseException.__init__(self, label)
        self.label = label
        self.args_ = args
        self.kwargs = kwargs
        self.from_current = from_current


class _StopStory(BaseException):
    """The host stopped the story."""


def jump(label):
    """Ends the current statement and goes on at `label`."""
    raise JumpException(label)


def call(label, *args, from_current=False, **kwargs):
    """Calls `label`. When it returns, the story goes on after the
    current statement, or at its start with `from_current`."""
    raise CallException(label, args, kwargs, from_current)


def has_label(name):
    """Whether the script has a label named `name`."""
    return _rk_host.has_label(name)


def pause(delay=None):
    """Waits for a click, or `delay` seconds."""
    if delay is not None:
        delay = float(delay)
    _rk_host.pause(delay)


def substitute(s, scope=None):
    """`s` with `[name]` interpolated from the store."""
    return _rk_subst.substitute(s, _context().store, scope)[0]


def dynamic(*names, **values):
    """Makes the named variables local to the current call: on return,
    they go back to the values they had."""

    context = _context()
    d = context.store.__dict__
    saved = context.dynamic_stack[-1]
    for name in list(names) + list(values):
        if name not in saved:
            saved[name] = d.get(name, _MISSING)
    d.update(values)


def _push_dynamic():
    _context().dynamic_stack.append({})


def _pop_dynamic():
    context = _context()
    if len(context.dynamic_stack) <= 1:
        return
    d = context.store.__dict__
    for name, value in context.dynamic_stack.pop().items():
        if value is _MISSING:
            d.pop(name, None)
        else:
            d[name] = value


def say(who, what, interact=True, **kwargs):
    """Shows `what` said by `who`: a Character, a name or None for the
    narrator."""

    if who is None:
        who = _context().store.__dict__.get("narrator", narrator)
    elif isinstance(who, str):
        who = Character(who, kind=_context().store.__dict__.get("name_only", None))
    who(what, interact=interact, **kwargs)


def display_menu(items, interact=True, **kwargs):
    """Shows a menu of (caption, value) items and returns the value of the
    one chosen. Items whose value is None are captions."""

    store = _context().store
    choices = []
    for caption, value in items:
        if value is None:
            say(None, caption, interact=False)
        else:
            choices.append((_rk_subst.substitute(caption, store)[0], value))
    index = _rk_host.menu([c for c, _ in choices])
    return choices[index][1]


def _menu_statement(items, menuset):
    """The menu statement. `items` are (caption, enabled, index) for the
    choices that have a block; returns the index chosen."""

    store = _context().store
    shown = []
    for caption, enabled, index in items:
        if menuset is not None and caption in menuset:
            continue
        if not enabled:
            continue
        shown.append((caption, index))
    if not shown:
        return None
    chosen = _rk_host.menu([_rk_subst.substitute(c, store)[0] for c, _ in shown])
    caption, index = shown[chosen]
    if menuset is not None:
        if isinstance(menuset, set):
            menuset.add(caption)
        else:
            menuset.append(caption)
    return index


def _pack(*args, **kwargs):
    return args, kwargs


def _enter_label(code, has_parameters):
    """Gives a label's parameters their values from `_args` and `_kwargs`,
    as dynamic variables. `code` defines _rk_label with the label's
    parameters, compiled with the label's file and line."""

    d = _context().store.__dict__
    args = d.get("_args") or ()
    kwargs = d.get("_kwargs") or {}
    d["_args"] = None
    d["_kwargs"] = None

    if not has_parameters:
        if args or kwargs:
            raise Exception("Arguments supplied, but parameter list not present")
        return

    scope = {}
    # Running the def evaluates the defaults now, as Ren'Py does.
    exec(code, d, scope)
    dynamic(**scope["_rk_label"](*args, **kwargs))


def _set_default(store_module, name, value):
    """The default statement, at the start of a game."""

    context = _context()
    done = context.defaults_set.setdefault(store_module.__name__, set())
    if name in done:
        raise Exception("%s.%s is being given a default a second time." % (store_module.__name__, name))
    done.add(name)
    setattr(store_module, name, value)


def _define(namespace, name, index, operator, value):
    """The define statement."""

    d = namespace.__dict__
    if index is _MISSING:
        if operator == "=":
            d[name] = value
        elif operator == "+=":
            d[name] += value
        elif operator == "|=":
            d[name] |= value
        else:
            raise Exception("Unknown define operator %r." % operator)
    else:
        if operator == "=":
            d[name][index] = value
        elif operator == "+=":
            d[name][index] += value
        elif operator == "|=":
            d[name][index] |= value
        else:
            raise Exception("Unknown define operator %r." % operator)


class Character(object):
    """Someone who speaks. Only what the story core needs so far: the
    name, and keyword properties kept for later."""

    def __init__(self, name=None, kind=None, **properties):
        if kind is not None:
            base = dict(kind.properties)
            base.update(properties)
            properties = base
            if name is None and "name" not in properties:
                name = kind.name
        self.name = name
        self.dynamic = properties.pop("dynamic", False)
        self.image_tag = properties.pop("image", None)
        self.properties = properties

    def copy(self, name=None, **properties):
        return Character(name if name is not None else self.name, kind=self, **properties)

    def __call__(self, what, interact=True, **kwargs):
        store = _context().store
        name = self.name
        if self.dynamic and name is not None:
            name = eval(name, store.__dict__)
        if name is not None:
            name = _rk_subst.substitute(name, store)[0]
        what = _rk_subst.substitute(what, store)[0]
        _rk_host.say(name, what, interact)

    def __repr__(self):
        return "<Character %r>" % (self.name,)


narrator = Character(None)
name_only = Character(None)


class _Persistent(object):
    """`persistent`: missing fields are None. Not kept between runs yet."""

    def __getattr__(self, name):
        if name.startswith("__"):
            raise AttributeError(name)
        return None


def _translate(s):
    return s


def _start(store):
    """Fills a new store, and makes it this thread's story."""

    d = store.__dict__
    d["renpy"] = __import__("renpy")
    d["Character"] = Character
    d["narrator"] = narrator
    d["name_only"] = name_only
    d["persistent"] = _Persistent()
    d["_"] = _translate
    d["__"] = _translate
    d["_return"] = None
    d["_args"] = None
    d["_kwargs"] = None
    _state.context = _Context(store)
