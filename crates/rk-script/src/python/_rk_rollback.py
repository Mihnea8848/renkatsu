# The rollback log: what the story changed since each interaction, so that
# the player can go back.
#
# Ported from Ren'Py's renpy/rollback.py (Ren'Py 8.3.4): the Rollback and
# RollbackLog classes and the reachability code, with the parts that drive
# Ren'Py's display, audio and context stack left out. A
# Rollback's context is (state, python), where `state` comes from the Rust
# story loop (the statement id and the return stack) and `python` is a
# copy of the story's Python context. StoreTracker is the part of
# renpy/python.py's StoreDict that finds what changed in a store; Ren'Py's
# DictItems and find_changes are in Cython there, and are written here.
# Ren'Py's notice follows.
#
# Copyright 2004-2024 Tom Rothamel <pytom@bishoujo.us>
#
# Permission is hereby granted, free of charge, to any person
# obtaining a copy of this software and associated documentation files
# (the "Software"), to deal in the Software without restriction,
# including without limitation the rights to use, copy, modify, merge,
# publish, distribute, sublicense, and/or sell copies of the Software,
# and to permit persons to whom the Software is furnished to do so,
# subject to the following conditions:
#
# The above copyright notice and this permission notice shall be
# included in all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
# EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
# MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
# NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE
# LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION
# OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION
# WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

import io
import types

import _rk_revertable

# Ren'Py's config values that this file reads.
rollback_length = 128
hard_rollback_limit = 100


class StoreDeleted(object):

    def __reduce__(self):
        return "deleted"


deleted = StoreDeleted()


class SlottedNoRollback(object):
    """
    Instances of classes inheriting from this class do not participate in
    rollback, and have no dictionary, so they can use __slots__.
    """

    __slots__ = ()


class NoRollback(SlottedNoRollback):
    """
    Instances of this class, and classes inheriting from it, do not
    participate in rollback. Objects reachable through one only do if they
    are reachable through other paths.
    """


NOROLLBACK_TYPES = (types.ModuleType, SlottedNoRollback, io.IOBase, type)


def reached(obj, reachable, wait):
    """
    Marks `obj` and everything reachable from it. `reachable` maps id(obj)
    to obj.
    """

    if wait:
        wait()

    idobj = id(obj)

    if idobj in reachable:
        return

    reachable[idobj] = obj

    if isinstance(obj, NOROLLBACK_TYPES):
        return

    try:
        nosave = getattr(obj, "nosave", None)

        if nosave is not None:
            nosave = getattr(obj, "noreach", nosave)

            for k, v in vars(obj).items():
                if k not in nosave:
                    reached(v, reachable, wait)
        else:
            for v in vars(obj).values():
                reached(v, reachable, wait)
    except Exception:
        pass

    # Below this, we only consider containers with a defined size.
    try:
        if (not len(obj)) or isinstance(obj, str):
            return
    except Exception:
        return

    try:
        # Treat as iterable.
        for v in obj.__iter__():
            reached(v, reachable, wait)
    except Exception:
        pass

    try:
        # Treat as dict.
        for v in obj.values():
            reached(v, reachable, wait)
    except Exception:
        pass


def reached_vars(roots, python_context, reachable, wait):
    """
    Marks everything reachable from the store variables in `roots` and
    from the story's Python context.
    """

    for v in roots.values():
        reached(v, reachable, wait)

    for d in python_context.dynamic_stack:
        for v in d.values():
            reached(v, reachable, wait)


def find_changes(old, new):
    """
    The keys whose values differ between the snapshots `old` and `new`,
    each with its old value, or `deleted` if it was not in `old`. None if
    nothing changed. Values are compared by identity.
    """

    rv = {}

    for k, v in old.items():
        if k not in new or new[k] is not v:
            rv[k] = v

    for k in new:
        if k not in old:
            rv[k] = deleted

    return rv or None


class StoreTracker(object):
    """
    Finds the changes to a store's variables between two points, as Ren'Py's
    StoreDict does.
    """

    def __init__(self, module):
        self.d = module.__dict__
        self.old = dict(self.d)
        self.ever_been_changed = set()

    def begin(self):
        if self.d.get("_constant", False):
            return

        self.old = dict(self.d)

    def get_changes(self, cycle, previous):
        if self.d.get("_constant", False):
            return

        new = dict(self.d)
        rv = find_changes(self.old, new)

        if rv is None:
            return None

        if cycle:
            self.old = new

        if previous is not None:
            rv.update(previous)

        delta_ebc = set()

        if cycle:
            for k in rv:
                if k not in self.ever_been_changed:
                    self.ever_been_changed.add(k)
                    delta_ebc.add(k)

        return rv, delta_ebc


class Rollback(object):
    """
    One entry of the log: the state when it began, and the old values of
    what changed until the next entry.
    """

    def __init__(self, log, state):
        self.context = (state, log.python_context.rollback_copy())
        self.objects = [ ]
        self.random = [ ]
        self.forward = None
        self.stores = { }
        self.delta_ebc = { }
        self.retain_after_load = False
        self.checkpoint = False
        self.hard_checkpoint = False
        self.not_greedy = False
        self.checkpointing_suspended = log.checkpointing_suspended
        self.purged = False

    # What a save keeps of an entry. Loading sets these and nothing else.
    FIELDS = (
        "context", "objects", "random", "forward", "stores", "delta_ebc", "retain_after_load",
        "checkpoint", "hard_checkpoint", "not_greedy", "checkpointing_suspended", "purged",
    )

    def purge_unreachable(self, reachable, wait):
        """
        Adds objects that are reachable from the store of this rollback to
        the set of reachable objects, and purges information that is stored
        about totally unreachable objects. Returns True if this is the
        first time this method has been called, or False if it has already
        been called once before.
        """

        if self.purged:
            return False

        self.purged = True

        # Add objects reachable from the stores. (Objects that might be
        # unreachable at the moment.)
        for changes in self.stores.values():
            for _k, v in changes.items():
                if v is not deleted:
                    reached(v, reachable, wait)

        # Add in objects reachable through the context.
        for d in self.context[1][0]:
            for v in d.values():
                reached(v, reachable, wait)

        # Purge object update information for unreachable objects.
        new_objects = [ ]

        objects_changed = True
        seen = set()

        while objects_changed:

            objects_changed = False

            for o, rb in self.objects:

                id_o = id(o)

                if id_o in seen or id_o not in reachable:
                    continue

                seen.add(id_o)

                if isinstance(o, NOROLLBACK_TYPES):
                    continue

                objects_changed = True

                new_objects.append((o, rb))
                reached(rb, reachable, wait)

        del self.objects[:]
        self.objects.extend(new_objects)

        return True

    def __getstate__(self):
        return { k : getattr(self, k) for k in self.FIELDS }

    def __setstate__(self, state):
        if not isinstance(state, dict):
            raise TypeError("bad rollback entry in a save")
        for k in self.FIELDS:
            setattr(self, k, state.get(k, None))

    @property
    def current(self):
        """The id of the statement the entry began at."""
        return self.context[0][0]

    def rollback(self, log):
        """
        Reverts the changes made since this entry began.
        """

        for obj, roll in reversed(self.objects):
            if roll is not None:
                try:
                    obj._rollback(roll)
                except AttributeError:
                    if not hasattr(obj, "_rollback"):
                        continue
                    raise

        for name, changes in self.stores.items():
            tracker = log.trackers.get(name, None)
            if tracker is None:
                continue

            store = tracker.d

            for name, value in changes.items():
                if value is deleted:
                    if name in store:
                        del store[name]
                else:
                    store[name] = value

        for name, changes in self.delta_ebc.items():
            tracker = log.trackers.get(name, None)
            if tracker is None:
                continue

            tracker.ever_been_changed -= changes

        log.rng.pushback(self.random)

        log.checkpointing_suspended = self.checkpointing_suspended


class RollbackLog(object):
    """
    The log of a story. `python_context` is the story's Python context, with
    rollback_copy and restore; `has_statement` tells whether a statement id
    is in the script; `rng` is renpy.random.
    """

    def __init__(self, python_context, has_statement, rng):
        self.python_context = python_context
        self.has_statement = has_statement
        self.rng = rng
        self.trackers = { }
        self.log = [ ]
        self.current = None
        self.mutated = { }
        self.rollback_limit = 0
        self.rollback_block = 0
        self.rollback_is_fixed = False
        self.fixed_rollback_boundary = None
        self.checkpointing_suspended = False
        self.forward = [ ]
        self.rolled_forward = False
        rng.reset()
        self.retain_after_load_flag = False
        self.did_interaction = True
        self.force_checkpoint = False

    # What a save keeps of the log. The rest belongs to the running story,
    # and load() sets it (attach).
    FIELDS = (
        "log", "current", "rollback_limit", "rollback_block", "checkpointing_suspended",
        "forward", "rolled_forward", "retain_after_load_flag", "did_interaction", "force_checkpoint",
        "rollback_is_fixed", "fixed_rollback_boundary",
    )

    def __getstate__(self):
        return { k : getattr(self, k) for k in self.FIELDS }

    def __setstate__(self, state):
        if not isinstance(state, dict):
            raise TypeError("bad rollback log in a save")
        for k in self.FIELDS:
            setattr(self, k, state.get(k, None))
        self.python_context = None
        self.has_statement = None
        self.rng = None
        self.trackers = { }
        self.mutated = { }

    def attach(self, python_context, has_statement, rng):
        """Makes a loaded log the log of a running story."""
        self.python_context = python_context
        self.has_statement = has_statement
        self.rng = rng
        if not isinstance(self.log, list) or not all(isinstance(rb, Rollback) for rb in self.log):
            raise TypeError("bad rollback log in a save")
        if self.current is not None and not isinstance(self.current, Rollback):
            raise TypeError("bad rollback log in a save")
        if not isinstance(self.forward, list):
            self.forward = [ ]
        self.rollback_limit = int(self.rollback_limit or 0)
        self.rollback_block = int(self.rollback_block or 0)

    def track(self, module):
        """Records changes to the store `module` from now on."""
        if module.__name__ not in self.trackers:
            self.trackers[module.__name__] = StoreTracker(module)

    def begin_stores(self):
        for tracker in self.trackers.values():
            tracker.begin()

    def begin(self, state, force=False):
        """
        Called at the start of each statement, with the loop's state. Makes
        a new entry after an interaction or a checkpoint.
        """

        ignore = True

        if force:
            ignore = False
        elif self.did_interaction:
            ignore = False
        elif self.current is not None:
            if self.current.checkpoint:
                ignore = False
            elif self.current.retain_after_load:
                ignore = False
        else:
            ignore = False

        if ignore:
            return

        self.did_interaction = False

        if self.current is not None:
            self.complete(True)
        else:
            self.begin_stores()

        while len(self.log) > rollback_length:
            if self.log.pop(0).hard_checkpoint:
                if self.rollback_block:
                    self.rollback_block -= 1
                else:
                    self.rollback_limit -= 1

        # check for the end of fixed rollback
        if len(self.log) >= 2:
            if self.log[-2].current == self.fixed_rollback_boundary:
                self.rollback_is_fixed = False

        # A lack of rollback data in fixed rollback mode ends rollback.
        if self.rollback_is_fixed and not self.forward:
            self.fixed_rollback_boundary = self.current.current
            self.rollback_is_fixed = False

        self.current = Rollback(self, state)
        self.current.retain_after_load = self.retain_after_load_flag

        self.log.append(self.current)

        self.mutated.clear()
        _rk_revertable.mutate_flag = True

        self.rolled_forward = False

    def complete(self, begin=False):
        """
        Records in the current entry what changed since it began.
        """

        if self.force_checkpoint:
            self.checkpoint(hard=False)
            self.force_checkpoint = False

        for name, tracker in self.trackers.items():
            delta = tracker.get_changes(begin, self.current.stores.get(name, None))
            if delta:
                self.current.stores[name], self.current.delta_ebc[name] = delta

        for _i in range(4):

            del self.current.objects[:]

            try:
                for _k, v in self.mutated.items():

                    if v is None:
                        continue

                    (ref, clean) = v

                    obj = ref()
                    if obj is None:
                        continue

                    compressed = obj._compress(clean)
                    self.current.objects.append((obj, compressed))

                break

            except RuntimeError:
                pass

    def in_rollback(self):
        if self.forward:
            return True
        else:
            return False

    def forward_info(self):
        """
        What the player answered here before rolling back, or None.
        """

        if self.forward:
            name, data = self.forward[0]
            if self.current.current == name:
                return data

        return None

    def checkpoint(self, data=None, keep_rollback=False, hard=True):
        """
        Makes the current statement a place rollback can stop at. `data`
        is the answer to its interaction, kept for rolling forward.
        """

        if self.checkpointing_suspended:
            hard = False
            self.current.not_greedy = True

        if hard:
            self.retain_after_load_flag = False

        self.current.checkpoint = True

        if hard and (not self.current.hard_checkpoint):
            if self.rollback_limit < hard_rollback_limit:
                self.rollback_limit += 1
            else:
                self.rollback_block += 1

            if hard == "not_greedy":
                self.current.not_greedy = True
            else:
                self.current.hard_checkpoint = hard

        if self.in_fixed_rollback() and self.forward:
            # use data from the forward stack
            fwd_name, fwd_data = self.forward[0]
            if self.current.current == fwd_name:
                self.current.forward = fwd_data
                self.forward.pop(0)
            else:
                self.current.forward = data
                del self.forward[:]

        elif data is not None:
            if self.forward:

                fwd_name, fwd_data = self.forward[0]

                if (self.current.current == fwd_name
                    and data == fwd_data
                    and (keep_rollback or self.rolled_forward)
                    ):
                    self.forward.pop(0)
                else:
                    del self.forward[:]

            self.current.forward = data

    def in_fixed_rollback(self):
        return self.rollback_is_fixed

    def fix_rollback(self):
        if not self.rollback_is_fixed and len(self.log) > 1:
            self.fixed_rollback_boundary = self.log[-2].current

        self.force_checkpoint = True

    def purge_unreachable(self, roots, wait=None):
        """
        Purges objects that are unreachable from the roots from the object
        rollback lists inside the Rollback entries. This should be called
        immediately after complete(), so that there are no changes queued
        up.
        """

        reachable = { }

        reached_vars(roots, self.python_context, reachable, wait)

        revlog = self.log[:]
        revlog.reverse()

        for i in revlog:
            if not i.purge_unreachable(reachable, wait):
                break

        reachable.clear()

    def suspend_checkpointing(self, flag):
        self.checkpointing_suspended = flag
        self.force_checkpoint = True

    def block(self, purge=False):
        """
        The player may not roll back past this point.
        """

        self.rollback_block += self.rollback_limit
        self.rollback_limit = 0

        if self.current is not None:
            self.current.not_greedy = True

        self.force_checkpoint = True

        if purge:
            self.rollback_block = 0
            del self.log[:]
            # The next statement begins an entry, so that a save made at the
            # first interaction after this has a place to go on from.
            self.did_interaction = True

    def can_rollback(self):
        return self.rollback_limit > 0

    def rollback(self, checkpoints, force=False, greedy=True, on_load=False):
        """
        Goes back `checkpoints` checkpoints. Returns the loop state to go
        on from, or None if there is nowhere to go back to.
        """

        if checkpoints and (self.rollback_limit <= 0) and (not force):
            return None

        revlog = [ ]

        while self.log:
            rb = self.log.pop()
            revlog.append(rb)

            if rb.hard_checkpoint:
                if self.rollback_limit:
                    self.rollback_limit -= 1
                elif self.rollback_block:
                    self.rollback_block -= 1

            if rb.hard_checkpoint or (on_load and rb.checkpoint):
                checkpoints -= 1

            if checkpoints <= 0:
                if self.has_statement(rb.current):
                    break

        else:
            revlog.reverse()
            self.log.extend(revlog)
            return None

        while greedy and self.log:

            rb = self.log[-1]

            if not self.has_statement(rb.current):
                break

            if rb.hard_checkpoint:
                break

            if rb.not_greedy:
                break

            if rb.retain_after_load:
                break

            revlog.append(self.log.pop())

        if on_load and revlog[-1].retain_after_load:
            retained = revlog.pop()
            self.retain_after_load_flag = True
        else:
            retained = None

        for rb in revlog:
            rb.rollback(self)

            if (rb.current == self.fixed_rollback_boundary) and (rb.current):
                self.rollback_is_fixed = True

            if rb.forward is not None:
                self.forward.insert(0, (rb.current, rb.forward))

        context = revlog[-1].context

        if retained is not None:
            context = retained.context
            self.log.append(retained)

        if force:
            self.rng.reset()
            del self.forward[:]

        state, python = context
        self.python_context.restore(python)

        self.mutated.clear()
        self.begin_stores()

        self.current = Rollback(self, state)
        self.log.append(self.current)

        return state

    # Renkatsu's fallbacks for a save whose statement is gone, after
    # rollback(0, on_load=True) found none that exists.

    def _pop_reverting(self, count):
        """Reverts and drops the newest `count` entries, newest first.
        Returns the oldest of them."""

        rb = None
        for _i in range(count):
            rb = self.log.pop()
            if rb.hard_checkpoint:
                if self.rollback_limit:
                    self.rollback_limit -= 1
                elif self.rollback_block:
                    self.rollback_block -= 1
            rb.rollback(self)
        return rb

    def _restart(self, rb, state, python):
        self.python_context.restore(python)
        del self.forward[:]
        self.mutated.clear()
        self.begin_stores()
        self.current = Rollback(self, state)
        self.log.append(self.current)
        return state

    def rollback_to_label(self, label, label_of, last_state):
        """
        Goes back to the oldest entry of the newest run of entries in
        `label`, and returns the state to start `label` from with it. With
        no entry in `label` (it was reached with no answer since the last
        entry began), goes back to the newest entry: its variables are the
        ones from before the label, and the return stack is the one at the
        save (`last_state`), so a called label still returns to its caller.
        None if the log is empty.
        """

        def in_label(rb):
            return rb.current == label or label_of(rb.current) == label

        count = 0
        while count < len(self.log) and in_label(self.log[-1 - count]):
            count += 1

        if not self.log:
            return None

        if count:
            rb = self._pop_reverting(count)
            state, python = rb.context
            return self._restart(rb, (label, state[1]), python)

        rb = self._pop_reverting(1)
        _state, (dynamic_stack, defaults_set) = rb.context
        stack = list(last_state[1])
        # One dynamic scope per call, as the call statement pushes.
        dynamic_stack = [ dict(d) for d in dynamic_stack[:len(stack) + 1] ]
        while len(dynamic_stack) < len(stack) + 1:
            dynamic_stack.append({ })
        return self._restart(rb, (label, stack), (dynamic_stack, defaults_set))

    def rollback_to_failed(self, label):
        """
        As Ren'Py's load_failed: reverts the newest entry, empties the call
        stack, and returns the state to start `label` from.
        """

        if not self.log:
            return None

        rb = self._pop_reverting(1)
        state, python = rb.context
        dynamic_stack, defaults_set = python
        return self._restart(rb, (label, []), (dynamic_stack[:1], defaults_set))
