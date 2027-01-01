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
import _rk_callbacks
import _rk_files
import _rk_host
import _rk_play
import _rk_modules
import _rk_atl
import _rk_pictures
import _rk_revertable
import _rk_rollback
import _rk_screen
import _rk_sound
import _rk_transition
import _rk_voice
import _rk_window
import _rk_stage
import _rk_statements
import _rk_style
import _rk_ui
import json as _json
import re as _re
import _rk_subst

from _rk_statements import register_statement, error, try_compile, try_eval

# `renpy.python.py_eval`, which the functions of a project's own statements
# use in Ren'Py.
python = types.SimpleNamespace(py_eval=_rk_statements.py_eval)

_state = threading.local()


def _context():
    context = getattr(_state, "context", None)
    if context is None:
        raise Exception("This works only while a story runs.")
    return context


def __getattr__(name):
    # `renpy.store` is the story's own.
    if name == "store":
        return _context().store
    raise AttributeError("module 'renpy' has no attribute %r" % name)


def _clock():
    # It imports this module.
    import _rk_clock
    return _rk_clock


def _place():
    import _rk_place
    return _rk_place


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
        self.hotspots = {}
        # The clock's declarations, made at init time (_rk_clock.Clock).
        self.clock = _clock().Clock()
        # Those of the places and maps (_rk_place.Places).
        self.places = _place().Places()
        # The `hud button` lines, in their order.
        self.hud = []
        # `clock` calls the label on_clock.
        self.calls_clock = False
        # What the last stage statement waits for, from wait_after.
        self.stage_wait = None
        # The project's folder, where screens find their pictures; None
        # for a story with no project. And the files found there.
        self.root = None
        self.files = {}
        # The text of the story's scripts, and the code in their strings,
        # read when first needed: what a text may run.
        self.scripts = []
        self.written = None
        self.image_files = None
        # How many times a screen was shown.
        self.serial = 0
        # The game has a window of its own, which can fill the screen.
        self.window = False
        # The game menu: its screens, in place of the game's own while it
        # is open.
        self.menu = None
        # The folder of the player's saves, and what is known of the files
        # in it. Whether the game just came from one.
        self.saves = None
        self.slots = {}
        self.loaded = False
        # Where the player went, once they left the game: "main menu" or
        # "quit".
        self.ending = None
        # The preferences the game starts with, before the player's.
        self.first_preferences = None
        # An action runs, not a statement.
        self.acting = False
        # What waits now: "say", "menu", "pause", "timed" (a pause with a
        # length), "timeline" or "screen".
        self.waits = None
        # How the game skips: None, "slow" or "fast". Whether what waits
        # now was read before, and the statement read last.
        self.skipping = None
        self.seen = False
        self.read = None
        self.passing = False
        # Init code runs.
        self.starting = True
        self.forward = False
        # Screen statements by (name, variant), and what kind of machine
        # the game runs on.
        self.screens = {}
        self.variants = ["pc", "large"]
        # `image` statements by name.
        self.images = {}
        # Screens shown until the interaction ends, and the project's
        # overlay screens.
        self.transient = []
        self.overlays = {}
        # The actions of the screens the host shows, and what the one
        # that ended the interaction gave.
        self.actions = []
        self.result = None
        # The screen being made or acted on, with its variables.
        self.current_screen = None
        self.current_variables = None
        self.current_local = None
        self.gui_preferences = {}
        # While Renkatsu's own screens load: the `gui` names the project
        # defines, which win. `own_gui`: the project called gui.init.
        self.builtin = False
        self.gui_names = set()
        self.own_gui = False
        # What was said in the Console already.
        self.told = set()
        # The say attributes of the line about to be said, and its `@`
        # ones.
        self.say_attributes = None
        self.temporary_attributes = None
        # The line being said, for the functions told of it; and the kind
        # of statement that runs.
        self.line = None
        self.statement = None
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
    # Closing a map goes back to the one before only straight from it.
    if _context().store.__dict__.get("_place_back") is not None:
        _context().store._place_back = None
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


def _begin(state, statement):
    """A statement runs. `statement`: its name for the story's functions,
    or None."""

    context = _context()
    # The latest state, for saves: the log's entries only have the state
    # where each entry began.
    _rk_play.begin(state)
    context.last_state = state
    context.log.begin(state)
    if statement is not None:
        # What it is called while the box comes or goes, and then in full.
        context.statement = statement
        context.statement = statement = _rk_window.statement(statement)
        _rk_callbacks.each("statement_callbacks", statement)


mode = _rk_window.mode
get_mode = _rk_window.get_mode
_window_statement = _rk_window.window_statement
_nvl_statement = _rk_window.nvl_statement


def shown_window():
    """The story shows a text box of its own: no empty one comes too."""
    _context().boxed = True


def get_statement_name():
    """The kind of statement that runs, such as "say" or "scene"."""
    return _context().statement


# Where the story loop tells the story's functions of something.

_tell_list = _rk_callbacks.each
_hears = _rk_callbacks.one
_tell_label = _rk_callbacks.label
_tell_interact = _rk_callbacks.interact
_tell_quitting = _rk_callbacks.quitting
_tell_unheard = _rk_callbacks.unheard
_follows_text = _rk_callbacks.follows
_text_shown = _rk_callbacks.shown


def _scene_ran(layer):
    _rk_callbacks.each("scene_callbacks", layer)


def _rollback(checkpoints, force, greedy):
    log = _context().log
    _context().returned = True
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
    context.loaded = context.returned = True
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

    # Exact when every place it goes back over is still there. A script
    # that saves between two lines goes on at the first of them.
    places = [entry.current for entry in log.log]
    greedy = store.__dict__.get("_greedy_rollback", True)
    state = log.rollback(0, force=True, greedy=greedy, on_load=True)
    if state is not None:
        over = places[len(places) - 1 - places[::-1].index(state[0]):] if state[0] in places else [None]
        return ("exact" if all(p is not None and _rk_host.has_statement(p) for p in over) else "earlier", state)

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
    """Gives the story a stage and its list of shown screens, at the start
    of a game or after a load."""
    context = _context()
    _rk_stage.ensure(context.store, context.log)
    _rk_screen.ensure(context)


def _set_scenes(names, hotspots):
    context = _context()
    context.scenes = set(names)
    context.hotspots = hotspots


def _declare_actor(tag, card, attributes):
    context = _context()
    if tag in context.actors:
        raise Exception("The actor %s is declared twice." % tag)
    context.actors[tag] = _rk_stage.Actor(tag, card, attributes)


def _clock_statement(name, fields):
    _clock().statement(name, fields)


def _place_statement(name, fields):
    return _place().statement(name, fields)


def _hud_statement(name, fields):
    import _rk_hud
    _rk_hud.statement(name, fields)


def _check_declared():
    import _rk_hud
    _clock().ready()
    _place().ready()
    _rk_hud.ready()


def _is_actor(tag):
    return tag in _context().actors


def _stage_show(words, as_tag, at, atl=False):
    """`show` of an actor's image name, placed at the last of `at`. Gives
    what was shown as JSON for the host's command."""

    context = _context()
    actor = context.actors.get(words[0])
    if actor is None:
        raise Exception("No actor is declared with the tag %s." % words[0])
    if as_tag is not None:
        raise Exception("The actor %s can not be shown as %s." % (words[0], as_tag))
    if atl:
        raise Exception("ATL moves pictures. %s is a character of the 3D scene: `animate` and `timeline` move those." % words[0])
    stage = context.store._stage
    if not at and stage.character(actor.tag, create=False) is None:
        spot = _clock().spot_here(actor.tag)
        at = () if spot is None else (spot,)
    on = _rk_stage.show(stage, actor, tuple(words[1:]), at)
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
    the host's command: its scene is None if a picture is to show."""

    context = _context()
    name = None
    if words is not None and " ".join(words) in context.scenes:
        name = " ".join(words)
    elif isinstance(path, str) and path.endswith(".rkscene"):
        name = path
    _rk_pictures.clear(_rk_pictures.MASTER)
    _rk_stage.scene(context.store._stage, name)
    return _json.dumps({ "scene": name })


def _clear_layer(layer):
    _rk_pictures.clear(_rk_pictures.layer_of(layer, None))


def _clear_scene():
    _stage_scene(None, None)
    _scene_ran(_rk_pictures.MASTER)


# 2D pictures.

globals().update(_rk_pictures.RENPY_NAMES)
atl = types.SimpleNamespace(interpolate=lambda t, a, b, type=None: _rk_atl.between(t, a, b, _rk_atl.NUMBER),
                            Matrix=_rk_atl.Matrix)
_show_statement = _rk_pictures._show_statement
_show_layer_statement = _rk_pictures._show_layer_statement


def displayable(d):
    """What Ren'Py makes of a value where a picture goes."""
    return _rk_ui.displayable(d)


def atl_warper(f):
    """A function for ATL to pace a move with, by its name after `warp`."""
    setattr(_context().store._warper, f.__name__, f)
    return f


def _frame(seconds):
    """The pictures at a time of this interaction, as JSON."""

    context = _context()
    context.elapsed = max(0.0, float(seconds))
    return _json.dumps(_rk_pictures.look(context, context.elapsed), allow_nan=False)


def _passed(seconds):
    """How long the interaction has shown."""
    _context().elapsed = max(0.0, float(seconds))


def _run_stage(name, fields):
    """Runs a Renkatsu statement, or its twin in the renkatsu module: the
    stage changes, the host gets a command with the fields, and the
    statement waits if it asks to. Fields that are None or False are as
    if not given."""

    context = _context()
    stage = context.store._stage
    fields = { k : v for k, v in fields.items() if v is not None and v is not False }
    at_once = not _rk_transition.allowed(context)
    _rk_host.stage_command(name, _rk_stage.statement(stage, name, fields, at_once))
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
    _rk_window.show(context)
    try:
        _rk_host.timeline_wait(kind, value, roll_forward_info())
    finally:
        _finish_interaction()
    _interacted(True, keep_rollback=True, hard=(kind != "seconds"))
    _rk_stage.waited(context.store._stage, kind)


def _set_say_attributes(attributes, temporary):
    context = _context()
    context.say_attributes = attributes
    context.temporary_attributes = temporary


def _stage_snapshot():
    context = _context()
    pictures = _rk_pictures.look(context, context.elapsed, first=True)
    sound = _rk_sound.snapshot(context)
    daytimes = _clock().daytimes(context.store._stage.daytime)
    return _rk_stage.snapshot(context.store, sound=sound, pictures=pictures, **daytimes)


# Sound: `renpy.music`, `renpy.sound` and `renpy.play`.

music = _rk_sound
sound = _rk_sound.sound
audio = types.SimpleNamespace(music=music, sound=sound)
play = _rk_sound.play_once
_sound_statement = _rk_sound.statement
_heard = _rk_sound.heard
_voice_statement = _rk_voice.voice
_voice_sustain = _rk_voice.voice_sustain


def get_translation_identifier():
    """The name Ren'Py gives the line that is said, or None."""
    ids = _rk_voice._line_ids()
    return ids[0] if ids else None


def _init_ran():
    _context().starting = False


def is_init_phase():
    """Whether init code runs."""
    return _context().starting


def _tell_once(text):
    told = _context().told
    if text not in told:
        told.add(text)
        print(text, file=sys.stderr)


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
    mode("pause")
    _rk_window.show(_context())
    try:
        _rk_host.pause(delay, roll_forward_info())
    finally:
        _finish_interaction()
    _interacted(True, keep_rollback=True, hard=(delay is None))


# Screens.

show_screen = _rk_screen.show_screen
hide_screen = _rk_screen.hide_screen
get_screen = _rk_screen.get_screen
has_screen = _rk_screen.has_screen
current_screen = _rk_screen.current_screen
get_screen_variable = _rk_screen.get_screen_variable
get_widget_properties = _rk_screen.get_widget_properties
set_screen_variable = _rk_screen.set_screen_variable
variant = _rk_screen.variant
loadable = _rk_screen.loadable
run = _rk_ui.run
is_selected = _rk_ui.is_selected
is_sensitive = _rk_ui.is_sensitive
version_only = "8"
license = ""
pc = True
windows = macintosh = linux = android = ios = mobile = emscripten = touch = False


def restart_interaction():
    """Shows the screens again. They are, after each action."""


# Transitions.

transition = _rk_transition.transition
get_transition = _rk_transition.get_transition
get_ongoing_transition = _rk_transition.get_ongoing_transition
with_statement = _rk_transition.with_statement
_transitions = _rk_transition.taken


def _with_statement(trans, paired):
    _rk_transition.with_statement(trans, paired=paired)


def _last_transition():
    """What the main menu after this game shows with, as JSON, or None."""

    context = _context()
    trans = context.last_transition
    if trans is False:
        trans = context.store.config.end_game_transition
    return _rk_transition.described(trans) if trans and context.store.preferences.transitions else None


def _build_ui():
    return _rk_screen.build(_context())


def _act(number, value):
    return _rk_screen.act(number, value)


def _begin_interaction(kind):
    _rk_play.begin_interaction(kind)
    _rk_files.begin_interaction(kind)


# The main menu, and the ways out of a game. Each game is a process of its
# own, so going to the main menu ends this one: the host starts the next.

def _keep_preferences():
    context = _context()
    _rk_play.keep_preferences(context)
    if not context.loaded:
        _rk_window.start(context.store)
    if context.loaded and context.store.config.after_load_transition:
        transition(context.store.config.after_load_transition, priority=1)


def _enter_main_menu():
    context = _context()
    context.log.block(purge=True)
    context.store.main_menu = True
    for channel in context.store.config.main_menu_stop_channels:
        if music.channel_defined(channel):
            music.stop(channel, fadeout=0)


def _splash_over():
    transition(_context().store.config.end_splash_transition)


def _in_main_menu():
    return bool(_context().store.__dict__.get("main_menu"))


def _main_menu():
    """Shows the main menu until something in it starts a game."""
    if not has_screen("main_menu"):
        return
    if not _context().store.config.main_menu_music:
        music.stop()
    while True:
        call_screen("main_menu", _mode="menu")
        block_rollback(purge=True)


def _leave_main_menu():
    """The story starts, with nothing of what the main menu showed."""

    context = _context()
    store = context.store
    store.main_menu = False
    context.menu = None
    del context.transient[:]
    store._stage = _rk_stage.Stage()
    store._screens = _rk_revertable.RevertableList()
    store._history_list = _rk_revertable.RevertableList()
    context.log.block(purge=True)


def jump_out_of_context(label):
    """Starts the story at a label, from the main menu."""
    if _in_main_menu():
        _leave_main_menu()
    jump(label)


def _ending():
    return _context().ending


def _end(how):
    _context().ending = how
    raise _StopStory()


def full_restart(transition=False, label="_invoke_main_menu", target="_main_menu", save=False):
    """Ends the game, and goes to the main menu."""
    _context().last_transition = transition
    _end("main menu")


def utter_restart(keep_renderer=False):
    _end("main menu")


def quit(relaunch=False, status=0, save=False):
    """Quits the game."""
    _end("quit")


def _set_saves(folder):
    """Where the player's saves are kept, if they are."""
    _context().saves = folder


def _save_info():
    return _rk_files.save_info(_context().store.__dict__.get("save_name", ""))


def _advance(kind, text):
    return _rk_play.advance(kind, text)


def _stop_skipping():
    return _rk_play.stop_skipping()


def _in_menu():
    return _rk_screen.held()


def _finish_interaction():
    """The screens that were only for this interaction go."""
    error = sys.exc_info()[1]
    _rk_play.end_interaction(error is None or isinstance(error, (JumpException, CallException)))
    if isinstance(error, _RollbackRequest):
        _rk_play.stop_skipping()
    _context().transient = []
    _context().boxed = False
    _rk_transition.ends(_context())


def _pass(on):
    """The story is on its way to the line it starts at."""
    _context().passing = on


def _tell(text):
    print(text)


def is_skipping():
    """Whether the game skips now."""
    return bool(_context().skipping)


def is_seen(ever=True):
    """Whether the line that shows was read before."""
    return _context().seen


def _set_scripts(scripts):
    _context().scripts = scripts


def _setup(root, look, highlights, sizes, clock, developer, tall, text_speed, volumes, name, version, fullscreen):
    """What the host tells the story before its scripts run."""

    context = _context()
    context.root = root
    gui = context.store.gui
    theme, accent, marks, places, highlight, behind = look
    gui.project_theme = theme or "round dark"
    gui.project_accent_color = accent or "#f08d00"
    gui.project_mark_look = marks or "round sticker"
    gui.project_place_look = places or "banner"
    gui.project_highlight, gui.project_character_highlight = highlights
    gui.project_highlight_look = highlight or "sticker"
    gui.project_highlight_behind = behind or "hidden"
    gui.project_place_zoom, gui.project_hud_zoom = (size / 100 for size in sizes)
    gui.project_hud_clock = clock
    context.store.config.developer = developer
    context.store.config.name = context.store.config.window_title = name
    context.store.config.version = version
    preferences = context.store.preferences
    preferences.text_cps = text_speed
    context.window = fullscreen is not None
    preferences.fullscreen = bool(fullscreen)
    if volumes is not None:
        preferences.volumes.update(zip(("music", "sfx", "voice"), (v / 100.0 for v in volumes)))
    _rk_sound.name_files(_namespace(context.store, "store.audio"))
    if tall:
        context.variants = ["touch", "phone", "small", "mobile"]


def _begin_builtin(gui_names):
    context = _context()
    context.builtin = True
    context.gui_names = set(gui_names)


def _end_builtin():
    context = _context()
    context.builtin = False
    context.own_gui = False


def _style_statement(name, parent, clear, take, delete, variant, properties, builtin, replaced):
    """The style statement. They run once every script has, so they see
    each `gui` value as it ended up."""

    context = _context()
    if builtin and context.own_gui and replaced:
        return
    if variant is not None and not _rk_screen.variant(variant):
        return
    context.store.style.statement(name, parent, clear, take, delete, properties)


def _image_statement(name, value, raw=None):
    """`image`: the code of its value, or a block of ATL."""

    context = _context()
    if raw is not None:
        origin = ("image", name)
        context.atl[origin] = (raw, None)
        value = _rk_pictures.Ready(_rk_atl.ATLTransform(origin, raw))
    context.images[name] = value


def _transform_statement(namespace, name, raw, parameters):
    """`parameters`: code that makes a function that gives their values."""

    if parameters is not None:
        out = {}
        exec(parameters, namespace.__dict__, out)
        parameters = out["_rk_label"]
    origin = ("transform", namespace.__name__, name)
    _context().atl[origin] = (raw, parameters)
    setattr(namespace, name, _rk_atl.ATLTransform(origin, raw, parameters))


def call_screen(_screen_name, *args, _with_none=None, _mode="screen", _layer=None, _zorder=None, _tag=None, **kwargs):
    """Shows a screen and waits until one of its actions gives a value;
    returns that value."""

    mode(_mode)
    show_screen(_screen_name, *args, _transient=True, _zorder=100 if _zorder is None else _zorder, _tag=_tag, **kwargs)
    _rk_window.show(_context())
    forward = roll_forward_info()
    try:
        ended = _rk_host.screen(_screen_name, forward)
    finally:
        _finish_interaction()
    result = _context().result if ended else forward
    _interacted(result)
    return result


def _call_screen_statement(name, args, kwargs, zorder, tag, trans=None):
    if trans is not None:
        transition(trans)
    _context().store._return = call_screen(name, *args, _zorder=zorder, _tag=tag, **kwargs)


def _show_screen_statement(name, args, kwargs, zorder, tag, trans=None):
    if trans is not None:
        with_statement(None)
    show_screen(name, *args, _zorder=zorder, _tag=tag, **kwargs)
    if trans is not None:
        with_statement(trans)


def _hide_screen_statement(name, trans):
    if trans is not None:
        with_statement(None)
    hide_screen(name)
    if trans is not None:
        with_statement(trans)


def input(prompt, default="", allow=None, exclude="{}", length=None, with_none=None, pixel_width=None,
          screen="input", mask=None, copypaste=True, multiline=False, **kwargs):
    """Asks the player to type something."""

    mode("input")
    _context().boxed = True
    fixed = in_fixed_rollback()
    forward = roll_forward_info()
    if isinstance(forward, str):
        default = forward
    widgets = {"input": {"default": default, "length": length, "allow": allow, "exclude": exclude, "mask": mask}}
    show_screen(screen, prompt=substitute(prompt), _transient=True, _widget_properties=widgets,
                **{k[5:]: v for k, v in kwargs.items() if k.startswith("show_")})
    try:
        ended = _rk_host.screen(screen, forward)
    finally:
        _finish_interaction()
    result = _context().result if ended and not (fixed and forward is not None) else (forward or default)
    _interacted(result)
    return result


def filter_text_tags(s, allow=None, deny=None):
    """`s` without the text tags that `allow` leaves out, or that are in
    `deny`."""

    def keep(m):
        if m.group(0) == "{{":
            return m.group(0)
        name = m.group(1)
        return m.group(0) if (name in allow if allow is not None else name not in (deny or ())) else ""

    return _re.sub(r"\{\{|\{/?([^}=]*)(?:=[^}]*)?\}", keep, s)


def notify(message):
    """A short message, shown for a moment."""

    if has_screen("notify"):
        hide_screen("notify")
        show_screen("notify", message=message)


for _name in _rk_files.RENPY_NAMES:
    globals()[_name] = getattr(_rk_files, _name)


def display_notify(message):
    notify(message)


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
    _clock().called()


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
        change = _rk_callbacks.one("say_arguments_callback")
        if change is not None:
            args, kwargs = change(who, *args, **kwargs)
        if isinstance(who, str):
            who = Character(who, kind=_context().store.__dict__.get("name_only", None))
        who(what, *args, **kwargs)
    finally:
        _set_say_attributes(None, None)


def _filtered(text):
    """What the script has a line or a choice say, as the story changes it."""

    change = _rk_callbacks.one("say_menu_text_filter")
    return text if change is None else change(text)


def _say_statement(source, who, what, *args, **kwargs):
    """A line of the script. `source` is the code `who` came from."""

    what = _filtered(what)
    if who is not extend:
        store = _context().store
        store._last_say_who = source
        store._last_say_what = what
        store._last_say_args = args
        store._last_say_kwargs = kwargs
    say(who, what, *args, **kwargs)


def _last_speaker():
    """Who said the last line. The code that names them may come from a
    save, so it runs only if a line of the scripts says it."""

    store = _context().store
    code = store._last_say_who
    if code is None:
        return None
    code = str(code)
    if _rk_subst.PLAIN.match(code) or _rk_host.speaks(code):
        return eval(code, store.__dict__)
    return None


class _Extend(object):
    """`extend`: goes on with the line before, which shows at once."""

    def __call__(self, what, interact=True, *args, **kwargs):
        store = _context().store
        who = _last_speaker()
        lines = getattr(store, "_history_list", None)
        if lines:
            # The whole line takes the place of its beginning.
            lines.pop()
        if isinstance(who, NVLCharacter):
            _rk_window.nvl_erase()
        given = dict(store._last_say_kwargs)
        given.update(kwargs)
        given["interact"] = interact and given.get("interact", True)
        what = "%s{fast}%s" % (store._last_say_what, what)
        store._last_say_what = what
        say(who, what, *(args + tuple(store._last_say_args)), **given)

    def __reduce__(self):
        return "extend"


extend = _Extend()


class _Choice(_rk_revertable.RevertableObject):
    """An item of the `choice` screen."""

    def __init__(self, caption, args, kwargs):
        self.caption = caption
        self.chosen = False
        self.args = args
        self.kwargs = kwargs


def _choose(items, screen, args, kwargs, nvl=False):
    """Shows (caption, args, kwargs) items to choose from, and returns the
    index of the one chosen. With `nvl` they are on the page."""

    mode("nvl_menu" if nvl else "menu")
    widgets = None
    if nvl:
        screen, shown, widgets = _rk_window.menu_screen()
        kwargs = dict(shown, **kwargs)
        _context().boxed = True
    choices = [_Choice(caption, a, k) for caption, a, k in items]
    return _ask(screen, choices, [c for c, _, _ in items], args, kwargs, nvl, widgets)


def _ask(screen, items, captions, args=(), kwargs={}, nvl=False, widgets=None):
    """Shows `items` in a screen and returns the index of the one chosen.
    `kwargs` may have other `items` for the screen, with more than can be
    chosen."""

    for index, item in enumerate(items):
        # Return(None) would give True, so the action gives a tuple.
        item.action = _rk_ui.Return((index,))
    show_screen(screen, *args, _transient=True, _box=nvl, _widget_properties=widgets, **{ "items": items, **kwargs })
    _rk_window.show(_context())
    try:
        index = _rk_host.menu(captions, roll_forward_info())
    finally:
        _finish_interaction()
    if index is None:
        result = _context().result
        if not (isinstance(result, tuple) and len(result) == 1):
            raise Exception("The %s screen returned %r, which is not one of its items." % (screen, result))
        index = result[0]
    _interacted(index)
    return index


def _menu_arguments(args, kwargs):
    change = _rk_callbacks.one("menu_arguments_callback")
    return (args, kwargs) if change is None else change(*args, **kwargs)


def display_menu(items, interact=True, screen="choice", _args=(), _kwargs={}, _nvl=False, **kwargs):
    """Shows a menu of (caption, value) items and returns the value of the
    one chosen. Items whose value is None are captions."""

    store = _context().store
    _args, _kwargs = _menu_arguments(_args, _kwargs)
    choices = []
    for caption, value in items:
        if value is None:
            say(None, caption, interact=False)
        else:
            choices.append((_rk_subst.substitute(caption, store)[0], value))
    return choices[_choose([(c, (), {}) for c, _ in choices], screen, _args, _kwargs, _nvl)][1]


def _menu_statement(items, menuset, arguments=None):
    """The menu statement. `items` are (caption, enabled, index,
    arguments) for the choices that have a block; returns the index
    chosen."""

    store = _context().store
    args, kwargs = arguments or ((), {})
    kwargs = dict(kwargs)
    # A project may have its own `menu` in place of the one built in.
    menu = _rk_window.nvl_menu if kwargs.pop("nvl", False) else store.__dict__.get("menu", display_menu)
    args, kwargs = _menu_arguments(args, kwargs)
    kwargs = dict(kwargs)
    screen = kwargs.pop("screen", "choice")
    shown = []
    for caption, enabled, index, given in items:
        if menuset is not None and caption in menuset:
            continue
        if not enabled:
            continue
        a, k = given or ((), {})
        shown.append((caption, index, a, k))
    if not shown:
        return None
    ready = [(_rk_subst.substitute(_filtered(c), store)[0], a, k) for c, _, a, k in shown]
    if menu in (display_menu, _rk_window.nvl_menu):
        chosen = _choose(ready, screen, args, kwargs, menu is _rk_window.nvl_menu)
    else:
        chosen = menu([(caption, i) for i, (caption, _, _) in enumerate(ready)], *args, **kwargs)
        if chosen is None:
            return None
    caption, index = shown[chosen][:2]
    if menuset is not None:
        if isinstance(menuset, set):
            menuset.add(caption)
        else:
            menuset.append(caption)
    return index


def _pack(*args, **kwargs):
    return args, kwargs


def _enter_label(code, has_parameters, name, abnormal):
    _label_arguments(code, has_parameters)
    _tell_label(name, abnormal)


def _label_arguments(code, has_parameters):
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
        if isinstance(store_module, _rk_play.Preferences):
            setattr(store_module, name, value)
        elif getattr(store_module, name, None) is None:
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
    context = _context()
    if context.builtin and name in context.gui_names and namespace is context.store.gui:
        return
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


# What a Character takes that is not a property of its name.
_CHARACTER_WORDS = frozenset("""
    interact slow afm ctc ctc_pause ctc_timedpause ctc_position all_at_once with_none callback type advance
    retain condition voice_tag mode screen who_prefix who_suffix what_prefix what_suffix statement_name multiple
    substitute show_function clear
    """.split())


class Character(object):
    """Someone who speaks: the name, and how the say screen shows it and
    the line. A property for the name's text is given as it is or with
    `who_`, one for the line's with `what_`, one for the window with
    `window_`; `show_` ones go to the say screen."""

    def __new__(cls, name=None, kind=None, **properties):
        # One made after a character of the page is on the page too.
        return object.__new__(type(kind) if cls is Character and isinstance(kind, Character) else cls)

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
        given = dict(self.properties)
        given.update(kwargs)
        # Its functions are not the host's.
        properties = [ (k, repr(v)) for k, v in sorted(given.items()) if k != "callback" and not k.startswith("cb_") ]
        store = _context().store
        name = self.name
        if self.dynamic and name is not None:
            name = _rk_subst.dynamic_name(name, store)
        if name is not None:
            name = _rk_subst.substitute(name, store)[0]
        what = _rk_subst.substitute(what, store)[0]
        restore = self._say_attributes()
        context = _context()
        before, context.line = context.line, _rk_callbacks.line(given, interact, what)
        _rk_voice.said(given.get("voice_tag"), self.image_tag, what)
        try:
            self._say(name, what, kwargs, interact, properties)
        finally:
            context.line = before
        if restore is not None:
            restore()

    def _say(self, name, what, line, interact, properties):
        mode(self._mode)
        told = _context().line
        if told is not None:
            told.tell("begin")
            told.tell("show", 0)
        self._show(name, what, line, interact)
        if told is not None:
            told.tell("show_done", 0)
        if interact:
            try:
                _rk_host.say(name, what, True, roll_forward_info(), properties)
                _rk_voice.passed(_context())
            finally:
                _finish_interaction()
            page = _context().store.config.nvl_paged_rollback and self._mode == "nvl"
            _interacted(True, hard=not page or bool(self.properties.get("clear")) or _rk_window.ends_page())
        else:
            _rk_host.say(name, what, False, None, properties)
            _rk_voice.not_waited(_context())
            _rk_callbacks.each("nointeract_callbacks")
        self._passed(line)
        if told is not None:
            told.over()

    def _parts(self, name, what, line, interact):
        """The name and the line as they show, the properties of their
        parts, and what the screen is given, by the character and by this
        line."""

        given = dict(self.properties)
        given.update(line)
        # Text that came through `substitute` once is not to again.
        widgets = {
            "who": {"substitute": False, "style": "say_label"}, "what": {"substitute": False, "style": "say_dialogue"},
            "window": {"style": "say_window"}, "namebox": {},
        }
        if interact and given.get("slow", True) and not given.get("all_at_once"):
            widgets["what"]["slow_cps"] = True
        show = {}
        for key, value in given.items():
            if key in _CHARACTER_WORDS or key.startswith("cb_"):
                continue
            part, _, rest = key.partition("_")
            if part == "show":
                show[rest] = value
            elif part in widgets and rest:
                widgets[part][rest] = value
            else:
                widgets["who"][key] = value
        if name is not None:
            name = "%s%s%s" % (given.get("who_prefix", ""), name, given.get("who_suffix", ""))
        what = "%s%s%s" % (given.get("what_prefix", ""), what, given.get("what_suffix", ""))
        return name, what, widgets, show, given.get("screen", "say")

    # The kind of its lines, for `renpy.mode` and the history.
    _mode = "say"
    _kind = "adv"

    def _show(self, name, what, line, interact):
        """Shows the say screen."""

        name, what, widgets, show, screen = self._parts(name, what, line, interact)
        _rk_play.add_history(name, what, widgets["who"], widgets["what"], self.image_tag, self._kind)
        self._put(name, what, widgets, show, screen)

    def _put(self, name, what, widgets, show, screen):
        _context().boxed = True
        show_screen(screen, who=name, what=what, _transient=True, _box=True, _widget_properties=widgets, **show)

    def _passed(self, line):
        """The line was read."""

    def empty_window(self):
        """Shows the box with nothing in it."""

        name, what, widgets, show, screen = self._parts(None, "", {}, False)
        self._put(None, what, widgets, show, screen)

    def _say_attributes(self):
        """Applies the line's attributes to this character's actor or
        picture (resolve_say_attributes in character.py). Gives what puts
        the `@` ones back, or None."""

        context = _context()
        attributes = context.say_attributes
        temporary = context.temporary_attributes
        _set_say_attributes(None, None)
        if not attributes and not temporary:
            return None
        if self.image_tag is None:
            raise Exception("Say has image attributes %r, but there's no image tag associated with the speaking character."
                % (tuple(attributes or ()) + tuple(temporary or ()),))
        attributes, temporary = tuple(attributes or ()), tuple(temporary or ())
        actor = context.actors.get(self.image_tag)
        if actor is None:
            return _rk_pictures.say_attributes(self.image_tag, attributes, temporary)
        kept = _rk_stage.say_attributes(context.store._stage, actor, attributes, temporary)
        return (lambda: actor.set(*kept)) if kept is not None else None

    def __repr__(self):
        return "<Character %r>" % (self.name,)


class NVLCharacter(Character):
    """One whose lines are on a page over the whole screen: made with
    `Character("Rin", kind=nvl)`. With `clear` the page is empty after each
    line."""

    _mode = "nvl"
    _kind = "nvl"

    def __init__(self, name=None, kind=None, **properties):
        kind = _rk_window.nvl if kind is None else kind
        super(NVLCharacter, self).__init__(name, kind=kind, **properties)

    def _put(self, name, what, widgets, show, screen):
        _rk_window.add_line(name, what, widgets, show)
        _rk_window.nvl_show_core()

    def _passed(self, line):
        _rk_window.said()
        if line.get("clear", self.properties.get("clear", False)):
            _rk_window.nvl_clear()

    def empty_window(self):
        _rk_window.nvl_show_core()


narrator = Character(None)
name_only = Character(None)
_rk_window._fill_names(sys.modules[__name__])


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
    _rk_play.begin(None)
    _rk_play.save_preferences(context)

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


def _paragraphs(s):
    """`_p()`: joins the lines of each paragraph."""
    parts = [" ".join(line.strip() for line in p.splitlines()) for p in s.strip().split("\n\n")]
    return "\n\n".join(parts)


class _Ignored(object):
    """`build`: how Ren'Py packs a game, which means nothing here."""

    def __getattr__(self, name):
        if name.startswith("__"):
            raise AttributeError(name)
        return lambda *args, **kwargs: None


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
    d["eval"] = _rk_statements.script_eval


def _fill_module(d):
    """The names a project's own Python file starts with."""

    before = set(d)
    _fill_store(d)
    # These it imports, as Python code does.
    for name in ("face", "spot", "renkatsu"):
        if name not in before:
            del d[name]


def _set_project(root):
    """The folder whose Python files the story can import."""

    for file in _rk_modules.set_project(root):
        print("%s can not be imported: Python has a module of that name. Give the file another name." % file)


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
    d["store"] = store
    d["Character"] = Character
    d["narrator"] = narrator
    d["extend"] = extend
    d["_last_say_who"] = None
    d["_last_say_what"] = ""
    d["_last_say_args"] = ()
    d["_last_say_kwargs"] = {}
    d["name_only"] = name_only
    d["persistent"] = Persistent()
    d["_"] = _translate
    d["__"] = _translate
    d["_return"] = None
    d["_args"] = None
    d["_kwargs"] = None
    d["_p"] = _paragraphs
    d.update(_rk_transition.STORE_NAMES)
    context = _Context(store)
    _state.context = context
    _rk_revertable.current.log = context.log
    _rk_sound.begin(context)
    _rk_transition.begin(context)
    _rk_pictures.begin(context)
    _rk_window.begin(context)
    d["style"] = _rk_style.Styles()
    d["build"] = _Ignored()
    d["preferences"] = _rk_play.Preferences()
    d["_skipping"] = True
    _rk_screen.fill_stores(store, _namespace(store, "store.config"), _namespace(store, "store.gui"))
