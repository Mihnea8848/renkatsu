# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""Saving and loading a story's state: the store variables that changed
since init and the rollback log, pickled, as Ren'Py saves them.

Ren'Py loads saves with the plain unpickler, so a save someone else made
can run any code. Here loading goes through a restricted unpickler:

- A save may name only the classes in SAFE, and the classes and functions
  a story's own stores define (`store`, `store.x`).
- While loading, it may call only classes: those in SAFE and the stores'
  own. It may never call a function, the stores' own included, and never
  anything else Python has, such as `os.system` or `builtins.eval`.

A class the story defines may run its own code while it is made
(__new__, __setstate__): that is the project's code, which the player
trusted when they opened it. The save itself brings no code. Text in it
may hold code in square brackets, which runs only if the project's scripts
hold it too (_rk_subst.may_run).
"""

import collections
import datetime
import decimal
import fractions
import io
import pickle
import types

import _rk_files
import _rk_play
import _rk_revertable
import _rk_rollback
import _rk_screen
import _rk_stage
import _rk_style
import _rk_ui

PROTOCOL = 4


class UnsafeSave(pickle.UnpicklingError):
    """The save holds something a save may not hold."""


def _names(module, names):
    return { (module.__name__, n) : getattr(module, n) for n in names }


# Classes a save may name and make, by (module, name).
SAFE = { }
SAFE.update({ ("builtins", t.__name__) : t for t in (
    object, set, frozenset, complex, bytearray, slice, list, dict, tuple,
    str, bytes, int, float, bool, range,
) })
SAFE.update(_names(collections, [ "OrderedDict", "deque" ]))
SAFE.update(_names(datetime, [ "date", "datetime", "time", "timedelta", "timezone" ]))
SAFE.update(_names(fractions, [ "Fraction" ]))
SAFE.update(_names(decimal, [ "Decimal" ]))
SAFE.update(_names(_rk_revertable, [
    "RevertableList", "RevertableDict", "RevertableDefaultDict", "RevertableSet",
    "RevertableObject", "MultiRevertable", "CompressedList", "RollbackRandom", "DetRandom",
]))
SAFE.update(_names(_rk_screen, [ "Shown" ]))
SAFE.update(_names(_rk_play, [ "HistoryEntry" ]))
SAFE.update(_names(_rk_style, [ "Color" ]))
SAFE.update({ ("_rk_ui", c.__name__) : c for c in vars(_rk_ui).values()
    if isinstance(c, type) and c.__module__ == "_rk_ui" })
SAFE.update({("_rk_files", c.__name__): c for c in vars(_rk_files).values()
             if isinstance(c, type) and c.__module__ == "_rk_files"})
SAFE.update(_names(_rk_stage, [ "Stage", "OnStage", "Spot" ]))
SAFE.update(_names(_rk_rollback, [ "Rollback", "RollbackLog", "StoreDeleted", "NoRollback", "SlottedNoRollback" ]))

# Things a save may name but not call.
VALUES = { }
VALUES.update(_names(_rk_rollback, [ "deleted" ]))


def _add_renpy_names():
    import renpy
    SAFE[("renpy", "Character")] = renpy.Character
    SAFE[("renpy", "Persistent")] = renpy.Persistent
    VALUES[("renpy", "_MISSING")] = renpy._MISSING
    import renkatsu
    SAFE.update(_names(renkatsu, [ "actor", "light", "door", "prop" ]))
    VALUES[("renkatsu", "timeline")] = renkatsu.timeline


class RestrictedUnpickler(pickle._Unpickler):
    """
    Pickle's own Python unpickler, with every opcode that names a global or
    calls something checked.
    """

    def __init__(self, data, stores):
        pickle._Unpickler.__init__(self, io.BytesIO(data))
        # The story's stores, by name.
        self.stores = stores
        # What find_class gave, by id, to tell classes we may call.
        self.callable = set(id(c) for c in SAFE.values())

    def persistent_load(self, pid):
        raise UnsafeSave("a save may not hold persistent ids")

    def find_class(self, module, name):
        key = (module, name)

        if key in SAFE:
            return SAFE[key]

        if key in VALUES:
            return VALUES[key]

        store = self.stores.get(module, None)

        if store is not None and "." not in name and not name.startswith("__"):
            obj = store.__dict__.get(name, None)

            # Only what the story's code defined there, not what a store
            # variable points to (renpy, builtins, an imported module).
            if getattr(obj, "__module__", None) == module:
                if isinstance(obj, type):
                    self.callable.add(id(obj))
                    return obj
                if isinstance(obj, types.FunctionType):
                    return obj

        raise UnsafeSave("a save may not use %s.%s" % (module, name))

    def check_callable(self, func):
        if isinstance(func, type) and id(func) in self.callable:
            return

        raise UnsafeSave("a save may not call %r" % (func,))

    dispatch = dict(pickle._Unpickler.dispatch)

    def load_reduce(self):
        stack = self.stack
        args = stack.pop()
        func = stack[-1]
        self.check_callable(func)
        stack[-1] = func(*args)

    dispatch[pickle.REDUCE[0]] = load_reduce

    def load_newobj(self):
        args = self.stack.pop()
        cls = self.stack.pop()
        self.check_callable(cls)
        obj = cls.__new__(cls, *args)
        self.append(obj)

    dispatch[pickle.NEWOBJ[0]] = load_newobj

    def load_newobj_ex(self):
        kwargs = self.stack.pop()
        args = self.stack.pop()
        cls = self.stack.pop()
        self.check_callable(cls)
        obj = cls.__new__(cls, *args, **kwargs)
        self.append(obj)

    dispatch[pickle.NEWOBJ_EX[0]] = load_newobj_ex

    # Protocol 0 and 1 ways to make objects: never written by save().
    def load_refused(self):
        raise UnsafeSave("a save may not use pickle's old object opcodes")

    dispatch[pickle.INST[0]] = load_refused
    dispatch[pickle.OBJ[0]] = load_refused


def _store_tree(store):
    """The story's stores by name: `store` and the ones inside it."""

    rv = { }
    todo = [ store ]
    while todo:
        module = todo.pop()
        rv[module.__name__] = module
        for v in list(module.__dict__.values()):
            if isinstance(v, types.ModuleType) and v.__name__.startswith(module.__name__ + "."):
                if v.__name__ not in rv:
                    todo.append(v)
    return rv


def dumps(context, value):
    """Pickles `value`, finding the story's classes in its stores."""

    import _rk
    import sys

    with _rk.store_modules_lock:
        # Pickle finds classes through sys.modules: make it this story's
        # stores while pickling.
        stores = _store_tree(context.store)
        old = { name : sys.modules.get(name, None) for name in stores }
        sys.modules.update(stores)
        try:
            return pickle.dumps(value, protocol=PROTOCOL)
        finally:
            for name, module in old.items():
                if module is None:
                    sys.modules.pop(name, None)
                else:
                    sys.modules[name] = module


def save(context):
    """Returns the pickled state of the story whose context is given."""

    log = context.log
    log.complete(False)

    roots = { }
    for store_name, tracker in log.trackers.items():
        for name in tracker.ever_been_changed:
            if name in tracker.d:
                roots[store_name + "." + name] = tracker.d[name]
            else:
                roots[store_name + "." + name] = _rk_rollback.deleted

    # Drop the old states of objects nothing can reach any more, as
    # Ren'Py's freeze does. The current entry is not purged.
    log.purge_unreachable(roots)
    log.current.purged = False

    # The loop's state at the save, with the whole call stack.
    return dumps(context, (roots, log, context.last_state))


def _is_state(state):
    return (isinstance(state, tuple) and len(state) == 2 and isinstance(state[0], str)
            and isinstance(state[1], list) and all(i is None or isinstance(i, str) for i in state[1]))


def load(data, store):
    """
    Unpickles a save with the restricted unpickler. Returns (roots, log,
    state), where state is the loop's (statement, return stack) at the
    save.
    """

    if not SAFE.get(("renpy", "Character")):
        _add_renpy_names()

    unpickler = RestrictedUnpickler(data, _store_tree(store))
    value = unpickler.load()

    if (not isinstance(value, tuple) or len(value) != 3 or not isinstance(value[0], dict)
            or not isinstance(value[1], _rk_rollback.RollbackLog) or not _is_state(value[2])):
        raise UnsafeSave("this is not a Renkatsu save")

    return value


def load_persistent(data):
    """
    Unpickles persistent data. It is read before the story's init code
    runs, so it may hold only the types in SAFE.
    """

    if not SAFE.get(("renpy", "Character")):
        _add_renpy_names()

    value = RestrictedUnpickler(data, { }).load()

    import renpy
    if not isinstance(value, renpy.Persistent):
        raise UnsafeSave("this is not Renkatsu persistent data")

    return value
