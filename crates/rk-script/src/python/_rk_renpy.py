# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The `renpy` module that story scripts see, and the names every store
starts with (Character, narrator, _). Its functions follow Ren'Py's
documented behaviour; they are written here, not copied.

The story thread runs Python on its own thread. What a function needs of
its story (the store, the dynamic stack) is in `_state`, which is local to
that thread. Waiting for the player goes to `_rk_host`, made in Rust.
"""

import os
import sys
import threading
import types

import _rk
import _rk_host
import _rk_revertable
import _rk_rollback
import _rk_stage
import json as _json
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
        # The loop's latest (statement, return stack), from _begin.
        self.last_state = ("", [])
        # Where persistent data is saved; None to not save it.
        self.persistent_file = None
        # Actor declarations by tag, made at init time.
        self.actors = {}
        # The project's scene names, as `scene` takes them.
        self.scenes = set()
        # The say attributes of the line about to be said, and its `@`
        # ones.
        # What the last stage statement waits for, from wait_after.
        self.stage_wait = None
        self.say_attributes = None
        self.temporary_attributes = None
        self.rng = _rk_revertable.DetRandom()
        self.log = _rk_rollback.RollbackLog(self, _rk_host.has_statement, self.rng)
        self.log.track(store)

    def rollback_copy(self):
        """What rollback restores of this context."""
        return (
            [ dict(d) for d in self.dynamic_stack ],
            { k : set(v) for k, v in self.defaults_set.items() },
        )

    def restore(self, copy):
        dynamic_stack, defaults_set = copy
        self.dynamic_stack = [ dict(d) for d in dynamic_stack ]
        self.defaults_set = { k : set(v) for k, v in defaults_set.items() }


class _Missing(object):
    """A variable that was not there. Saves keep it as this one value."""

    def __reduce__(self):
        return "_MISSING"


_MISSING = _Missing()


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


class _RollbackRequest(BaseException):
    """Goes back `checkpoints` checkpoints. The story loop does it, once the
    Python stack has unwound."""

    def __init__(self, checkpoints=1, force=False, greedy=True):
        BaseException.__init__(self, checkpoints)
        self.checkpoints = checkpoints
        self.force = force
        self.greedy = greedy


def _interacted(data, keep_rollback=False, hard=True):
    """After the player answered: a checkpoint, with the answer kept for
    rolling forward."""
    log = _context().log
    log.did_interaction = True
    log.checkpoint(data, keep_rollback=keep_rollback, hard=hard)


def fix_rollback():
    """Stops the player changing answers given before this statement."""
    _context().log.fix_rollback()


def in_fixed_rollback():
    return _context().log.in_fixed_rollback()


def _rolled_forward():
    """The player rolled forward: the answer was the one kept."""
    _context().log.rolled_forward = True


def roll_forward_info():
    """What the player answered here before rolling back, or None."""
    return _context().log.forward_info()


def checkpoint(data=None, keep_rollback=False, hard=True):
    """Makes the current statement a place rollback can stop at."""
    _context().log.checkpoint(data, keep_rollback=keep_rollback, hard=hard)


def can_rollback():
    return _context().log.can_rollback()


def in_rollback():
    return _context().log.in_rollback()


def block_rollback(purge=False):
    """The player may not roll back past this point."""
    _context().log.block(purge=purge)


def suspend_rollback(flag):
    _context().log.suspend_checkpointing(flag)


def rollback(force=False, checkpoints=1, greedy=True):
    """Rolls the story back `checkpoints` checkpoints, if it can."""
    if not force and not can_rollback():
        return
    raise _RollbackRequest(checkpoints, force is True, greedy)


def _begin(state):
    context = _context()
    # The latest state, for saves: the log's entries only have the state
    # where each entry began.
    context.last_state = state
    context.log.begin(state)


def _rollback(checkpoints, force, greedy):
    log = _context().log
    # Record what the current statement changed, as renpy.rollback does.
    log.complete()
    return log.rollback(checkpoints, force=force, greedy=greedy)


def _save():
    """The pickled state of this thread's story."""
    import _rk_save
    data = _rk_save.save(_context())
    save_persistent()
    return data


def _label_of(stmt_id):
    """The label part of a statement id, as StmtId::label gives it."""
    parts = stmt_id.rsplit(":", 2)
    if len(parts) == 3:
        return parts[0]
    return None


def _load(data, saved_id):
    """
    Loads a save into this thread's story, whose init has run. Returns how
    it found where to go on ("exact", "earlier", "label" or
    "failed_label") and the loop's state there.
    """

    import _rk_save

    context = _context()
    store = context.store

    roots, log, last_state = _rk_save.load(data, store)
    log.attach(context, _rk_host.has_statement, context.rng)
    context.log = log
    _rk_revertable.current.log = log
    log.track(store)

    for key, value in roots.items():
        if not isinstance(key, str) or "." not in key:
            continue
        store_name, _, name = key.rpartition(".")
        if store_name == store.__name__:
            module = store
        elif store_name.startswith(store.__name__ + "."):
            module = _namespace(store, store_name)
        else:
            continue
        if not isinstance(module, types.ModuleType):
            continue
        tracker = log.trackers[module.__name__]
        tracker.ever_been_changed.add(name)
        if value is _rk_rollback.deleted:
            module.__dict__.pop(name, None)
        else:
            module.__dict__[name] = value

    # Exact when the place the newest entry starts at is still there.
    newest = log.log[-1].current if log.log else None
    greedy = store.__dict__.get("_greedy_rollback", True)
    state = log.rollback(0, force=True, greedy=greedy, on_load=True)
    if state is not None:
        return ("exact" if state[0] == newest else "earlier", state)

    label = _label_of(saved_id)
    if label is None and _rk_host.has_label(saved_id):
        label = saved_id
    if label is not None and _rk_host.has_label(label):
        state = log.rollback_to_label(label, _label_of, last_state)
        if state is not None:
            return ("label", state)

    failed = getattr(store.__dict__.get("config", None), "load_failed_label", None)
    if callable(failed):
        failed = failed()
    if failed and _rk_host.has_label(failed):
        state = log.rollback_to_failed(failed)
        if state is not None:
            return ("failed_label", state)

    raise Exception("Couldn't find a place to stop rolling back. Perhaps the script changed in an incompatible way?")


def _stage_ensure():
    """Gives the story a stage, at the start of a game or after a load."""
    context = _context()
    _rk_stage.ensure(context.store, context.log)


def _set_scenes(names):
    _context().scenes = set(names)


def _declare_actor(tag, card, attributes):
    context = _context()
    if tag in context.actors:
        raise Exception("The actor %s is declared twice." % tag)
    context.actors[tag] = _rk_stage.Actor(tag, card, attributes)


def _is_actor(tag):
    return tag in _context().actors


def _stage_show(words, as_tag, at):
    """`show` of an actor's image name, placed at the last of `at`. Gives
    what was shown as JSON for the host's command."""

    context = _context()
    actor = context.actors.get(words[0])
    if actor is None:
        raise Exception("No actor is declared with the tag %s." % words[0])
    if as_tag is not None:
        raise Exception("The actor %s can not be shown as %s." % (words[0], as_tag))
    on = _rk_stage.show(context.store._stage, actor, tuple(words[1:]), at)
    return _json.dumps({ "tag": on.tag, "attributes": list(on.attributes), "at": on.at }, sort_keys=True)


def _stage_hide(tag):
    """`hide`; gives JSON for the host's command, or None for a 2D image."""

    context = _context()
    if tag not in context.actors:
        return None
    _rk_stage.hide(context.store._stage, tag)
    return _json.dumps({ "tag": tag })


def _stage_scene(words, path):
    """`scene`: a project scene by name, or by path with `scene expression`.
    Anything else is a 2D image, which closes the 3D scene. Gives JSON for
    the host's command."""

    context = _context()
    name = None
    if words is not None and " ".join(words) in context.scenes:
        name = " ".join(words)
    elif isinstance(path, str) and path.endswith(".rkscene"):
        name = path
    _rk_stage.scene(context.store._stage, name)
    return _json.dumps({ "scene": name })


def _run_stage(name, fields):
    """Runs a Renkatsu statement, or its twin in the renkatsu module: the
    stage changes, the host gets a command with the fields, and the
    statement waits if it asks to. Fields that are None or False are as
    if not given."""

    context = _context()
    stage = context.store._stage
    fields = { k : v for k, v in fields.items() if v is not None and v is not False }
    _rk_host.stage_command(name, _rk_stage.statement(stage, name, fields))
    context.stage_wait = _rk_stage.wait_after(stage, name, fields)
    _stage_wait()


def _stage_wait():
    """The wait the last stage statement asked for, an interaction: the
    host replies when it is over, or on a click, which skips to its end."""

    context = _context()
    wait, context.stage_wait = context.stage_wait, None
    if wait is None:
        return
    kind, value = wait
    _rk_host.timeline_wait(kind, value, roll_forward_info())
    _interacted(True, keep_rollback=True, hard=(kind != "seconds"))
    _rk_stage.waited(context.store._stage, kind)


def _set_say_attributes(attributes, temporary):
    context = _context()
    context.say_attributes = attributes
    context.temporary_attributes = temporary


def _stage_snapshot():
    return _rk_stage.snapshot(_context().store)


def _needs_default(module, name):
    """Whether a default statement has not yet set `name`, after a load."""
    if not isinstance(module, types.ModuleType):
        return getattr(module, name, None) is None
    return name not in _context().defaults_set.get(module.__name__, ())


class _Random(object):
    """renpy.random: the random numbers of the story on this thread, which
    roll back with it."""

    def __getattr__(self, name):
        return getattr(_context().rng, name)


random = _Random()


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
    _rk_host.pause(delay, roll_forward_info())
    _interacted(True, keep_rollback=True, hard=(delay is None))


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


def say(who, what, *args, **kwargs):
    """Shows `what` said by `who`: a Character, a name or None for the
    narrator."""

    try:
        if who is None:
            who = _context().store.__dict__.get("narrator", narrator)
        elif isinstance(who, str):
            who = Character(who, kind=_context().store.__dict__.get("name_only", None))
        who(what, *args, **kwargs)
    finally:
        _set_say_attributes(None, None)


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
    index = _rk_host.menu([c for c, _ in choices], roll_forward_info())
    _interacted(index)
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
    chosen = _rk_host.menu([_rk_subst.substitute(c, store)[0] for c, _ in shown], roll_forward_info())
    _interacted(chosen)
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
    if not isinstance(store_module, types.ModuleType):
        # `default persistent.x = ...` fills the field only while it has
        # no value, so it never undoes what an earlier run kept.
        if getattr(store_module, name, None) is None:
            setattr(store_module, name, value)
        return
    done = context.defaults_set.setdefault(store_module.__name__, set())
    if name in done:
        raise Exception("%s.%s is being given a default a second time." % (store_module.__name__, name))
    done.add(name)
    setattr(store_module, name, value)
    # Saved from now on, as setting a store item does in Ren'Py, even if
    # it is only ever changed in place.
    context.log.track(store_module)
    context.log.trackers[store_module.__name__].ever_been_changed.add(name)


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
        # The line's own properties (`e "Hi." (what_color="#f00")`) over the
        # character's, as text for the host.
        properties = dict(self.properties)
        properties.update(kwargs)
        properties = [ (k, repr(v)) for k, v in sorted(properties.items()) ]
        store = _context().store
        name = self.name
        if self.dynamic and name is not None:
            name = eval(name, store.__dict__)
        if name is not None:
            name = _rk_subst.substitute(name, store)[0]
        what = _rk_subst.substitute(what, store)[0]
        restore = self._say_attributes()
        if interact:
            _rk_host.say(name, what, True, roll_forward_info(), properties)
            _interacted(True)
        else:
            _rk_host.say(name, what, False, None, properties)
        if restore is not None:
            on, kept = restore
            _context().actors[on.tag].set(on, kept)

    def _say_attributes(self):
        """Applies the line's attributes to this character's actor
        (resolve_say_attributes in character.py)."""

        context = _context()
        attributes = context.say_attributes
        temporary = context.temporary_attributes
        _set_say_attributes(None, None)
        if not attributes and not temporary:
            return None
        if self.image_tag is None:
            raise Exception("Say has image attributes %r, but there's no image tag associated with the speaking character."
                % (tuple(attributes or ()) + tuple(temporary or ()),))
        actor = context.actors.get(self.image_tag)
        if actor is None:
            return None
        return _rk_stage.say_attributes(context.store._stage, actor, tuple(attributes or ()), tuple(temporary or ()))

    def __repr__(self):
        return "<Character %r>" % (self.name,)


narrator = Character(None)
name_only = Character(None)


class Persistent(object):
    """`persistent`: kept between runs of the story. Missing fields are
    None."""

    def __getattr__(self, name):
        if name.startswith("__") and name.endswith("__"):
            raise AttributeError("Persistent object has no attribute %r" % name)
        return None

    def __getstate__(self):
        return self.__dict__

    def __setstate__(self, data):
        if not isinstance(data, dict):
            raise TypeError("bad persistent data")
        self.__dict__.update(data)

    def _hasattr(self, field_name):
        return field_name in self.__dict__

    def _clear(self, progress=False):
        """Forgets every field that does not start with an underscore."""
        for i in list(self.__dict__):
            if i[0] != "_":
                del self.__dict__[i]


def _print_to_stderr():
    """Sends what the script prints to standard error."""

    sys.stdout = sys.stderr


def _load_persistent(filename):
    """
    Reads the persistent data of this thread's story from `filename`, and
    keeps the name to save to. Data that does not load is left alone and
    not saved over; the reason goes to stderr.
    """

    context = _context()
    persistent = None

    if filename and os.path.exists(filename):
        try:
            import _rk_save
            with open(filename, "rb") as f:
                persistent = _rk_save.load_persistent(f.read())
        except Exception as e:
            sys.stderr.write("Persistent data in %s was not loaded: %s\n" % (filename, e))
            filename = None

    context.persistent_file = filename
    context.store.__dict__["persistent"] = persistent if persistent is not None else Persistent()


def save_persistent():
    """Saves the persistent data now. It is also saved with each save
    and when the story ends."""

    context = _context()
    filename = context.persistent_file
    if not filename:
        return

    import _rk_save
    data = _rk_save.dumps(context, context.store.__dict__["persistent"])

    directory = os.path.dirname(filename)
    if directory:
        os.makedirs(directory, exist_ok=True)
    with open(filename + ".new", "wb") as f:
        f.write(data)
    os.replace(filename + ".new", filename)


def _translate(s):
    return s


def _fill_store(d):
    """The names every store starts with, as in Ren'Py's minstore: the
    types that roll back, under the names Python code uses."""

    R = _rk_revertable
    d["NoRollback"] = _rk_rollback.NoRollback
    d["SlottedNoRollback"] = _rk_rollback.SlottedNoRollback
    d["face"] = _rk_stage.face
    d["spot"] = _rk_stage.spot
    d["renkatsu"] = __import__("renkatsu")
    d["python_list"] = d["_list"] = list
    d["python_dict"] = d["_dict"] = dict
    d["python_object"] = d["_object"] = object
    d["python_set"] = d["_set"] = set
    d["_type"] = type
    d["__renpy__list__"] = d["list"] = R.RevertableList
    d["__renpy__dict__"] = d["dict"] = R.RevertableDict
    d["__renpy_defaultdict__"] = d["defaultdict"] = R.RevertableDefaultDict
    d["__renpy__set__"] = d["set"] = d["Set"] = R.RevertableSet
    d["object"] = R.RevertableObject
    d["range"] = R.revertable_range
    d["sorted"] = R.revertable_sorted
    d["MultiRevertable"] = R.MultiRevertable


def _namespace(store, name):
    """The store named `name` (`store.x`), made and tracked if needed."""
    module = _rk.sub_store(store, name)
    # An object such as `persistent` is used as it is.
    if isinstance(module, types.ModuleType):
        if "__renpy__list__" not in module.__dict__:
            _fill_store(module.__dict__)
        _context().log.track(module)
    return module


def _start(store):
    """Fills a new store, and makes it this thread's story."""

    d = store.__dict__
    _fill_store(d)
    d["renpy"] = __import__("renpy")
    d["Character"] = Character
    d["narrator"] = narrator
    d["name_only"] = name_only
    d["persistent"] = Persistent()
    d["_"] = _translate
    d["__"] = _translate
    d["_return"] = None
    d["_args"] = None
    d["_kwargs"] = None
    context = _Context(store)
    _state.context = context
    _rk_revertable.current.log = context.log
