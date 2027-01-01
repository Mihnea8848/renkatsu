# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The text box between lines, and the page of a story told over the whole
screen, with the names and the rules of Ren'Py's (common/000window.rpy,
common/00nvl_mode.rpy and common/00library.rpy, MIT).

The box stays in sight while `_window` is true: what waits without a line
shows it empty. `window auto` turns that on and off by the statements that
run. A page holds the lines of `nvl_list`, (who, what, how) each."""

import sys

import _rk_host
import _rk_revertable

# How many statements ahead the next speaker is looked for.
AHEAD = 20
# The same for the end of a page.
PAGE = 10


def _renpy():
    return sys.modules["renpy"]


def _context():
    return _renpy()._context()


def _screen():
    return sys.modules["_rk_screen"]


def begin(context):
    """What a new game knows of its text box."""

    # Something in this interaction shows a box already.
    context.boxed = False
    # `config.mode_callbacks` run.
    context.telling = False


def fill(store, config):
    d = store.__dict__
    d.update(STORE_NAMES)
    # In saves, so that a loaded game has the box it was saved with.
    d["_window"] = False
    d["_window_auto"] = False
    d["_window_next"] = True
    d["_modes"] = _rk_revertable.RevertableList(["start"])
    d["nvl_list"] = _rk_revertable.RevertableList()
    d["nvl_variant"] = None
    config.mode_callbacks = _rk_revertable.RevertableList()
    config.window_show_transition = None
    config.window_hide_transition = None
    config.window_next = True
    config.window_functions_set_auto = False
    config.window_auto_show = _rk_revertable.RevertableList(
        ["say", "say-nvl", "menu-with-caption", "menu-nvl", "nvl-menu", "nvl-menu-with-caption"])
    config.window_auto_hide = _rk_revertable.RevertableList(
        ["scene", "call screen", "menu", "pick", "map open", "say-centered", "say-bubble"])
    config.empty_window = empty_window
    config.nvl_list_length = None
    config.nvl_paged_rollback = False
    config.nvl_adv_transition = None
    config.adv_nvl_transition = None


def start(store):
    """A new game starts, after its init code."""

    window = store.config.window
    if window in ("auto", "show", "hide"):
        store._window_auto = window == "auto"
        store._window = window == "show"
    store._window_next = bool(store.config.window_next)


# The box.

def _asked(trans, name):
    return getattr(_context().store.config, name) if trans is False else trans


def _change(shows, trans):
    store = _context().store
    with_statement = _renpy().with_statement
    if store.preferences.show_empty_window and not _context().returned:
        with_statement(None)
        store._window = shows
        with_statement(trans)
    else:
        store._window = shows


def window_show(trans=False, auto=False):
    """`window show`: False is the project's own transition."""

    store = _context().store
    if store.config.window_functions_set_auto:
        store._window_auto = auto
    if not store._window:
        _change(True, _asked(trans, "window_show_transition"))
        mode("window_show")


def window_hide(trans=False, auto=False):
    store = _context().store
    if store.config.window_functions_set_auto:
        store._window_auto = auto
    if store._window:
        _change(False, _asked(trans, "window_hide_transition"))
        store._window_next = bool(store.config.window_next)
        mode("window_hide")


def window_statement(name, values):
    """`window show`, `window hide` and `window auto`."""

    store = _context().store
    store._window_auto = name == "window auto"
    for word, change in (("hide", window_hide), ("show", window_show)):
        if word in values:
            change(values[word], auto=name == "window auto")
    if "auto" in values:
        store._window_auto = bool(values["auto"])


def nvl_statement(name, trans):
    """`nvl show`, `nvl hide` and `nvl clear`."""

    if name == "nvl clear":
        nvl_clear()
    else:
        (nvl_show if name == "nvl show" else nvl_hide)(trans)


def statement(name):
    """The full name of the statement that runs, by who speaks; `window
    auto` turns the box on or off by it."""

    store = _context().store
    if name == "say":
        who = _speaker(_ahead(1)[0][1])
        name = who.properties.get("statement_name") or "say" if isinstance(who, _renpy().Character) else "say"
    elif name in ("menu", "menu-with-caption") and store.__dict__.get("menu") is nvl_menu:
        name = "nvl-" + name
    if store._window_auto:
        if name in store.config.window_auto_hide:
            window_hide(auto=True)
        if name in store.config.window_auto_show:
            window_show(auto=True)
        if name == "say" or name.startswith("say-"):
            store._window_next = False
    return name


def _ahead(count):
    """The statement that runs and those after it, up to one that has no
    certain next: (its name, the code of who speaks)."""

    return _rk_host.ahead(count) or [("", None)]


def _speaker(code):
    """Who a line's code names; None for the narrator or a mistake, which
    the line itself tells."""

    store = _context().store
    try:
        who = eval(code, store.__dict__) if code else None
    except Exception:
        who = None
    return store.__dict__.get("narrator") if who is None else who


def _last_speaker():
    try:
        who = _renpy()._last_speaker()
    except Exception:
        who = None
    return _context().store.__dict__.get("narrator") if who is None else who


def empty_window():
    """Shows the box of the next speaker with nothing in it."""

    renpy = _renpy()
    store = _context().store
    ahead = _ahead(AHEAD)
    name = ahead[0][0]
    if name != "window hide" and (name in ("say", "menu-with-caption") or store._window_next):
        who = _speaker(next((who for n, who in ahead if n == "say"), None))
    else:
        who = nvl if store._last_say_who == "nvl" else _last_speaker()
    if isinstance(who, renpy.NVLCharacter):
        nvl_show_core()
        return
    if isinstance(store.narrator, renpy.Character) and not isinstance(store.narrator, renpy.NVLCharacter):
        who = store.narrator
    else:
        who = renpy.narrator
    who.empty_window()


def show(context):
    """What waits now shows the empty box, if it stays in sight and
    nothing else shows one."""

    store = context.store
    if context.boxed or context.passing or store.main_menu:
        return
    if store._window and store.preferences.show_empty_window:
        context.boxed = True
        if store.config.empty_window is not None:
            store.config.empty_window()


class Kept(object):
    """The empty box for a picture in between."""

    def __init__(self, context):
        self.context = context

    def __enter__(self):
        self.before = list(self.context.transient), self.context.boxed
        show(self.context)

    def __exit__(self, *_):
        self.context.transient, self.context.boxed = self.before


# How the story is told at the moment.

def mode(name):
    """`renpy.mode`: "say", "nvl", "menu", "screen" and others. Tells
    `config.mode_callbacks` when it changes."""

    context = _context()
    modes = context.store._modes
    if context.telling:
        return
    if name != modes[0]:
        context.telling = True
        try:
            for callback in list(context.store.config.mode_callbacks):
                callback(name, list(modes))
            _nvl_changes(name, modes[0])
        finally:
            context.telling = False
    if name in modes:
        modes.remove(name)
    modes.insert(0, name)


def get_mode():
    return _context().store._modes[0]


def _nvl_changes(now, before):
    """`config.adv_nvl_transition` and the other way round."""

    config = _context().store.config
    pages, boxes = ("nvl", "nvl_menu"), ("say", "menu")
    if config.adv_nvl_transition and now in pages and before in boxes:
        nvl_show(config.adv_nvl_transition)
    if config.nvl_adv_transition and now in boxes and before in pages:
        nvl_hide(config.nvl_adv_transition, modes=False)


# The page.

class NVLEntry(tuple):
    """A line of a page, for the `nvl` screen."""


def _dialogue():
    """The lines of the page, and the properties of their parts. The last
    one's have the names of a `say` screen's."""

    widgets, entries = {}, []
    lines = [line for line in _context().store.nvl_list or () if line]
    for i, (who, what, how) in enumerate(lines):
        last = i == len(lines) - 1
        ids = ["%s%s" % (part, "" if last else i) for part in ("who", "what", "window")]
        entry = NVLEntry((who, what, *ids))
        entry.who, entry.what = who, what
        entry.who_id, entry.what_id, entry.window_id = ids
        entry.current = last
        entry.multiple = None
        entry.properties = {}
        for part, id_ in zip(("who", "what", "window"), ids):
            args = dict(how[part])
            if part != "window":
                # It was filled in when it was said, and may be from a save.
                args["substitute"] = False
            if part == "what" and not (last and how.get("slow")):
                args.pop("slow_cps", None)
            widgets[id_] = args
            setattr(entry, part + "_args", args)
        entries.append(entry)
    return widgets, entries, dict(lines[-1][2]["show"]) if lines else {}


def add_line(who, what, widgets, shown):
    """A line is said on the page."""

    store = _context().store
    if store.nvl_list is None:
        store.nvl_list = _rk_revertable.RevertableList()
    length = store.config.nvl_list_length
    while length and len(store.nvl_list) + 1 > length:
        store.nvl_list.pop(0)
    kept = _rk_revertable.RevertableDict
    how = kept({part: kept(widgets[part]) for part in ("who", "what", "window")}, show=kept(shown), slow=True)
    store.nvl_list.append((who, what, how))


def said():
    """The last line was read, and stays whole from now on."""

    lines = _context().store.nvl_list
    if lines:
        lines[-1][2]["slow"] = False


def ends_page():
    """Whether the page is cleared after the line that runs."""

    for name, _ in _ahead(PAGE)[1:]:
        if name == "nvl clear":
            return True
        if name in ("say", "menu", "menu-with-caption", "menu-nvl", "pick", "map open", "pause", "call screen"):
            return False
    return False


def nvl_show_core(who=None, what=None, multiple=None):
    """Shows the page as it is."""

    context = _context()
    context.boxed = True
    if _screen().find("nvl") is None:
        raise Exception("A page of text needs a screen named nvl.")
    widgets, dialogue, shown = _dialogue()
    _screen().show_screen("nvl", dialogue=dialogue, items=_rk_revertable.RevertableList(), _transient=True, _box=True,
                           _widget_properties=widgets, **shown)


def nvl_show(with_):
    renpy = _renpy()
    store = _context().store
    nvl_show_core()
    store._window = True
    store._last_say_who = "nvl"
    renpy.with_statement(with_)
    _context().transient = []
    _context().boxed = False
    mode("window show")


def nvl_hide(with_, modes=True):
    renpy = _renpy()
    context = _context()
    store = context.store
    stays, store._window = store._window, True
    nvl_show_core()
    # The transition starts from the page, also when it went with its line.
    renpy.with_statement(None)
    store._window = stays and not modes
    context.transient = []
    context.boxed = False
    store._last_say_who = None
    renpy.with_statement(with_)
    if modes:
        mode("window hide")


def nvl_clear():
    """Empties the page."""

    _context().store.nvl_list = _rk_revertable.RevertableList()


def nvl_erase():
    """Takes the last line off the page."""

    lines = _context().store.nvl_list
    if lines:
        lines.pop()


def nvl_menu(items, **kwargs):
    """A menu on the page: `define menu = nvl_menu`."""

    return _renpy().display_menu(items, _nvl=True, **kwargs)


def menu_screen():
    """The screen of a menu on the page, its arguments, and the properties
    of its parts."""

    widgets, dialogue, shown = _dialogue()
    screen = "nvl_choice" if _screen().find("nvl_choice") is not None else "nvl"
    return screen, dict(shown, dialogue=dialogue), widgets


nvl = None
STORE_NAMES = {}


def _fill_names(renpy):
    """The characters and functions of a story's store."""

    global nvl
    styles = dict(who_style="nvl_label", window_style="nvl_entry", statement_name="say-nvl")
    nvl = renpy.NVLCharacter(None, what_style="nvl_dialogue", **styles)
    STORE_NAMES.update(
        nvl=nvl, nvl_narrator=renpy.NVLCharacter(None, what_style="nvl_thought", **styles),
        adv=renpy.Character(None), ADVCharacter=renpy.Character, NVLCharacter=renpy.NVLCharacter,
        NVLSpeaker=renpy.NVLCharacter, menu=renpy.display_menu, nvl_show=nvl_show, nvl_hide=nvl_hide,
        nvl_clear=nvl_clear, nvl_erase=nvl_erase, nvl_menu=nvl_menu, nvl_show_core=nvl_show_core,
        nvl_window=nvl_show_core, _window_show=window_show, _window_hide=window_hide)
