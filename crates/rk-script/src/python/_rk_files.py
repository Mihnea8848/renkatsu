# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The player's saves: files in the folder the host gives, and Ren'Py's
actions and functions for them. The names and the rules are Ren'Py's
(common/00action_file.rpy, loadsave.py, MIT); the files are ours
(save.rs), each with a picture the host makes beside it."""

import json
import os
import re
import sys
import time

import _rk_callbacks
import _rk_host
import _rk_ui
from _rk_ui import Action

END = ".rksave"
MAGIC = b"RKSAVE1\n"


def _renpy():
    return sys.modules["renpy"]


def _context():
    return _renpy()._context()


def _store():
    return _context().store


def _config(name, default=None):
    return getattr(_store().config, name, default)


# The files.

def path_of(slot, end=END):
    """A slot's file, or None if saves are not kept."""

    folder = _context().saves
    if folder is None:
        return None
    # A name never leads out of the folder.
    return os.path.join(folder, re.sub(r"[^\w .-]", "_", str(slot)).lstrip(".") + end)


def _read_info(path):
    """What a save says about itself, or None if it is not a save this
    version reads."""

    with open(path, "rb") as f:
        if f.read(len(MAGIC)) != MAGIC:
            return None
        size = int.from_bytes(f.read(4), "little")
        if size > 1 << 24:
            return None
        info = json.loads(f.read(size))
    return info if isinstance(info, dict) and info.get("format") == 1 else None


def _slot(slot):
    """A slot's (time, info), or None if nothing in it can be loaded."""

    path = path_of(slot)
    if path is None:
        return None
    try:
        made = os.stat(path).st_mtime_ns
    except OSError:
        return None
    known = _context().slots.get(path)
    if known is None or known[0] != made:
        try:
            info = _read_info(path)
        except (OSError, ValueError):
            info = None
        known = _context().slots[path] = made, info
    return known if known[1] is not None else None


def can_load(filename, test=False):
    return _slot(filename) is not None


def scan_saved_game(slotname):
    slot = _slot(slotname)
    if slot is None:
        return None
    return slot_json(slotname).get("_save_name", ""), slot_screenshot(slotname), slot[0] / 1e9


def list_slots(regexp=None):
    """The names of the slots that hold a save."""

    folder = _context().saves
    try:
        names = os.listdir(folder) if folder is not None else []
    except OSError:
        names = []
    slots = sorted(n[:-len(END)] for n in names if n.endswith(END))
    return [s for s in slots if (regexp is None or re.match(regexp, s)) and can_load(s)]


def newest_slot(regexp=None):
    slots = list_slots(regexp)
    return max(slots, key=lambda s: _slot(s)[0]) if slots else None


def slot_mtime(slotname):
    slot = _slot(slotname)
    return slot[0] / 1e9 if slot else None


def slot_json(slotname):
    slot = _slot(slotname)
    if slot is None:
        return None
    info = slot[1].get("info")
    return info if isinstance(info, dict) else {}


class Shot(_rk_ui.Displayable):
    """The picture of a save."""

    def __init__(self, file, made, **properties):
        super(Shot, self).__init__(**properties)
        self.file = file
        self.made = made

    def _kind(self, find, state):
        return {"is": "image", "file": self.file, "made": self.made}, []


def slot_screenshot(slotname):
    slot = _slot(slotname)
    if slot is None:
        return None
    size = _config("thumbnail_width"), _config("thumbnail_height")
    return Shot(path_of(slotname, ".png"), slot[0] // 1000000, xysize=size)


def _remove(path):
    try:
        os.remove(path)
    except FileNotFoundError:
        pass


def unlink_save(filename):
    path = path_of(filename)
    if path is not None:
        _remove(path)
        _remove(path_of(filename, ".png"))


def rename_save(old, new):
    if not can_load(old):
        return
    unlink_save(new)
    for end in (END, ".png"):
        if os.path.exists(path_of(old, end)):
            os.replace(path_of(old, end), path_of(new, end))


def copy_save(old, new):
    import shutil

    if can_load(old):
        for end in (END, ".png"):
            if os.path.exists(path_of(old, end)):
                shutil.copyfile(path_of(old, end), path_of(new, end))


def cycle_saves(name, count):
    """Moves the slots `name`1, `name`2 and on up by one, so the first is
    free; the one after `count` goes."""

    free = next((i for i in range(1, count + 1) if not can_load(name + str(i))), count)
    for i in range(free, 1, -1):
        rename_save(name + str(i - 1), name + str(i))


def save_info(extra_info=""):
    """What a save tells of itself, as JSON."""

    store = _store()
    scene = str(getattr(store.__dict__.get("_stage"), "scene", None) or "")
    scene = os.path.splitext(scene.rpartition("/")[2])[0]
    info = {
        "_save_name": str(extra_info or ""), "_version": str(_config("version", "")), "_ctime": time.time(),
        "_scene": scene[:1].upper() + scene[1:],
    }
    _rk_callbacks.each("save_json_callbacks", info)
    return json.dumps(info)


def save(filename, extra_info=""):
    """Saves the game in a slot."""

    path = path_of(filename)
    if path is None:
        raise Exception("This game has no save folder.")
    data = _rk_host.save(save_info(extra_info))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path + ".new", "wb") as f:
        f.write(data)
    # Its picture comes from the host, a moment later.
    _remove(path_of(filename, ".png"))
    os.replace(path + ".new", path)
    _rk_host.picture(path_of(filename, ".png"), int(_config("thumbnail_width")), int(_config("thumbnail_height")))
    _rk_callbacks.each("save_callbacks", filename)


def load(filename):
    """Loads a slot. The host starts the story again from it; this one goes
    on if that fails."""

    if not can_load(filename):
        raise Exception("There is no save %s to load." % filename)
    _rk_callbacks.each("before_load_callbacks")
    _renpy().save_persistent()
    _rk_host.load(path_of(filename))
    if not _context().acting:
        _renpy().pause()


def _try_save(filename, extra_info=""):
    """Saves, or says why it could not. Whether it did."""

    try:
        save(filename, extra_info)
        return True
    except Exception as e:
        print("The game could not be saved: %s" % e, file=sys.stderr)
        return False


def force_autosave(take_screenshot=False, block=False):
    store = _store()
    if _context().saves is None or store.__dict__.get("main_menu") or store.__dict__.get("_in_replay"):
        return
    if not store.__dict__.get("_autosave", True) or not _config("has_autosave"):
        return
    cycle_saves("auto-", _config("autosave_slots"))
    _try_save("auto-1", store.__dict__.get("save_name", ""))


def begin_interaction(kind):
    """The game saves itself at each choice the player comes to."""

    context = _context()
    if kind == "menu" and _config("autosave_on_choice") and not context.loaded and not context.log.in_rollback():
        force_autosave()


# Pages of slots.

def _page():
    return str(_store().persistent._file_page or "1")


def slot_name(name, page=None, slot=False):
    if slot:
        return str(name)
    page = str(page if page is not None else _page())
    size = _config("linear_saves_page_size")
    if size is not None and page.isdigit() and str(name).isdigit():
        return str((int(page) - 1) * size + int(name))
    callback = _config("file_slotname_callback")
    return callback(page, str(name)) if callback is not None else "%s-%s" % (page, name)


def _unused(page):
    number = int(time.time())
    while can_load(slot_name(number, page)):
        number += 1
    return str(number)


def _newest():
    return newest_slot(r"\d+")


def FileCurrentPage():
    return _page()


def FilePageName(auto="a", quick="q"):
    return {"auto": auto, "quick": quick}.get(_page(), _page())


FileCurrentPageName = FilePageName


def FileUsedSlots(page=None, highest_first=True):
    start = slot_name("", page)
    names = [s[len(start):] for s in list_slots() if s.startswith(start)]
    return sorted((int(n) for n in names if n.isdigit()), reverse=highest_first)


def FileLoadable(name, page=None, slot=False):
    return can_load(slot_name(name, page, slot))


def FileScreenshot(name, empty=None, page=None, slot=False):
    shot = slot_screenshot(slot_name(name, page, slot))
    if shot is not None:
        return shot
    if empty is not None:
        return _rk_ui.displayable(empty)
    return _rk_ui.Null(_config("thumbnail_width"), _config("thumbnail_height"))


_DAYS = "Monday Tuesday Wednesday Thursday Friday Saturday Sunday".split()
_MONTHS = "January February March April May June July August September October November December".split()


def _strftime(format, t):
    """`time.strftime`, with day and month names that can be translated."""

    names = {"%a": _DAYS[t[6]][:3], "%A": _DAYS[t[6]], "%b": _MONTHS[t[1] - 1][:3], "%B": _MONTHS[t[1] - 1]}
    parts = re.split(r"(%[-_^#]?[0-9]*[a-zA-Z])", format)
    return "".join(names.get(p) or (time.strftime(p, t) if "%" in p else p) for p in parts)


def FileTime(name, format="%b %d, %H:%M", empty="", page=None, slot=False):
    made = slot_mtime(slot_name(name, page, slot))
    return empty if made is None else _strftime(format, time.localtime(made))


def FileJson(name, key=None, empty=None, missing=None, page=None, slot=False):
    info = slot_json(slot_name(name, page, slot))
    if info is None:
        return empty
    return info if key is None else info.get(key, missing)


def FileSaveName(name, empty="", page=None, slot=False):
    return FileJson(name, "_save_name", empty=empty, missing=empty, page=page, slot=slot)


def FileNewest(name, page=None, slot=False):
    return _newest() == slot_name(name, page, slot)


def FileSlotName(slot, slots_per_page, auto="a", quick="q", format="%s%d"):
    page = _page()
    prefix = {"auto": auto, "quick": quick}.get(page, "")
    return format % (prefix, slot if prefix else (int(page) - 1) * slots_per_page + slot)


# Asking first.

class Layout(object):
    """`layout`: the questions, which a project may put in its own words."""

    ARE_YOU_SURE = "Are you sure?"
    DELETE_SAVE = "Are you sure you want to delete this save?"
    OVERWRITE_SAVE = "Are you sure you want to overwrite this save?"
    LOADING = "Are you sure you want to load this save?\nUnsaved progress will be lost."
    QUIT = "Are you sure you want to quit?\nUnsaved progress will be lost."
    MAIN_MENU = "Are you sure you want to return to the main menu?\nUnsaved progress will be lost."

    @staticmethod
    def yesno_screen(message, yes=None, no=None):
        ask(message, yes, no)


layout = Layout()


class _Answered(Action):
    """An answer to the `confirm` screen: it goes, then `action` runs."""

    def __init__(self, action):
        self.action = action

    def __call__(self):
        _renpy().hide_screen("confirm")
        _renpy().transition(_config("exit_yesno_transition"))
        return _rk_ui.run(self.action)


def ask(message, yes=None, no=None):
    if not _renpy().has_screen("confirm"):
        return _rk_ui.run(yes)
    _renpy().show_screen("confirm", message=message, yes_action=_Answered(yes), no_action=_Answered(no),
                         _transient=True)
    _renpy().transition(_config("enter_yesno_transition"))


class Confirm(Action):
    def __init__(self, prompt, yes=None, no=None, confirm_selected=False):
        self.prompt = prompt
        self.yes = yes
        self.no = no
        self.confirm_selected = confirm_selected

    def __call__(self):
        if self.confirm_selected and not self.get_selected() and self.yes is not None:
            return _rk_ui.run(self.yes)
        return ask(self.prompt, self.yes, self.no)

    def get_sensitive(self):
        return _rk_ui.is_sensitive(self.yes)

    def get_selected(self):
        return _rk_ui.is_selected(self.yes)


# Actions.

class Start(Action):
    """Starts the story, from the main menu."""

    def __init__(self, label="start"):
        self.label = label

    def __call__(self):
        _renpy().jump_out_of_context(self.label)


class Continue(Action):
    """Loads the newest save."""

    def __init__(self, regexp=r"[^_]", confirm=True):
        self.regexp = regexp
        self.confirm = confirm

    def __call__(self):
        newest = newest_slot(self.regexp)
        if newest is None:
            return None
        if self.confirm and not _in_main_menu():
            return ask(_store().layout.LOADING, Continue(self.regexp, False))
        return load(newest)

    def get_sensitive(self):
        return not _store().__dict__.get("_in_replay") and newest_slot(self.regexp) is not None


class _Leave(Action):
    """Leaves the game, which is saved first, so that nothing is lost by
    mistake."""

    message = None

    def ask(self):
        if _config("autosave_on_quit"):
            force_autosave()
        return ask(getattr(_store().layout, self.message), type(self)(False))


class MainMenu(_Leave):
    message = "MAIN_MENU"

    def __init__(self, confirm=True, save=True):
        self.confirm = confirm

    def __call__(self):
        if self.confirm:
            return self.ask()
        return _renpy().full_restart(_store().config.game_main_transition)

    def get_sensitive(self):
        return not _in_main_menu()


class Quit(_Leave):
    message = "QUIT"

    def __init__(self, confirm=None):
        self.confirm = confirm

    def __call__(self):
        confirm = not _in_main_menu() if self.confirm is None else self.confirm
        return self.ask() if confirm else _renpy().quit()


def _in_main_menu():
    return bool(_store().__dict__.get("main_menu"))


class _OfSlot(Action):
    """An action on a slot, looked up when it is needed."""

    def __init__(self, name, confirm=True, page=None, slot=False):
        self.name = name if name is not None else _unused(page)
        self.confirm = confirm
        self.page = page
        self.slot = slot

    def _slot(self):
        return slot_name(self.name, self.page, self.slot)

    def get_sensitive(self):
        return can_load(self._slot())


class FileSave(_OfSlot):
    def __init__(self, name, confirm=True, newest=True, page=None, cycle=False, slot=False, action=None):
        super(FileSave, self).__init__(name, confirm, page, slot)
        self.cycle = cycle
        self.action = action

    def __call__(self):
        if not self.get_sensitive():
            return None
        if self.confirm and can_load(self._slot()):
            return ask(layout.OVERWRITE_SAVE, FileSave(self.name, False, False, self.page, self.cycle, self.slot, self.action))
        if self.cycle:
            cycle_saves(slot_name("", self.page, self.slot), _config("quicksave_slots"))
        if not _try_save(self._slot(), _store().__dict__.get("save_name", "")):
            _renpy().notify("The game could not be saved")
            return None
        return _rk_ui.run(self.action)

    def get_sensitive(self):
        store = _store()
        if _context().saves is None or store.__dict__.get("main_menu") or store.__dict__.get("_in_replay"):
            return False
        return bool(_config("save")) and (self.slot or str(self.page or _page()) != "auto")

    def get_selected(self):
        return bool(self.confirm) and _newest() == self._slot()


class FileLoad(_OfSlot):
    def __init__(self, name, confirm=True, page=None, newest=True, cycle=False, slot=False):
        super(FileLoad, self).__init__(name, confirm, page, slot)
        self.newest = newest

    def __call__(self):
        if not self.get_sensitive():
            return None
        if self.confirm and not _store().__dict__.get("main_menu"):
            return ask(layout.LOADING, FileLoad(self.name, False, self.page, slot=self.slot))
        return load(self._slot())

    def get_selected(self):
        return bool(self.confirm and self.newest) and _newest() == self._slot()


class FileDelete(_OfSlot):
    def __call__(self):
        if not self.get_sensitive():
            return None
        if self.confirm:
            return ask(layout.DELETE_SAVE, FileDelete(self.name, False, self.page, self.slot))
        return unlink_save(self._slot())


def FileAction(name, page=None, **kwargs):
    """Loads where the `load` screen shows, and saves elsewhere."""

    shown = _context().current_screen
    kind = FileLoad if shown is not None and shown.name == "load" else FileSave
    return kind(name, page=page, **kwargs)


def QuickSave(message="Progress saved", newest=False):
    return FileSave(1, page="quick", confirm=False, cycle=True, newest=newest, action=_rk_ui.Notify(message))


def QuickLoad(confirm=True):
    return FileLoad(1, page="quick", confirm=confirm, newest=False)


class FilePage(Action):
    def __init__(self, page):
        self.page = str(page) if page is not None else None

    def __call__(self):
        if self.page is not None:
            _store().persistent._file_page = self.page

    def get_sensitive(self):
        return self.page is not None

    def get_selected(self):
        return self.page == _page()


class FilePageNext(FilePage):
    def __init__(self, max=None, wrap=False, auto=True, quick=True):
        page = _page()
        special = (["auto"] if _config("has_autosave") and auto else []) + (
            ["quick"] if _config("has_quicksave") and quick else [])
        if page == "auto":
            page = "quick" if "quick" in special else "1"
        elif page == "quick":
            page = "1"
        elif max is None or int(page) < max:
            page = int(page) + 1
        else:
            page = (special + ["1"])[0] if wrap else None
        super(FilePageNext, self).__init__(page)

    def get_selected(self):
        return False


class FilePagePrevious(FilePage):
    def __init__(self, max=None, wrap=False, auto=True, quick=True):
        page = _page()
        special = (["quick"] if _config("has_quicksave") and quick else []) + (
            ["auto"] if _config("has_autosave") and auto else [])
        last = max if wrap and max is not None else None
        if page == "auto":
            page = last
        elif page == "quick":
            page = "auto" if "auto" in special else last
        elif int(page) > 1:
            page = int(page) - 1
        else:
            page = (special + [last])[0]
        super(FilePagePrevious, self).__init__(page)

    def get_selected(self):
        return False


class FilePageNameInputValue(_rk_ui.InputValue):
    """The name of a page of slots, which the player can change."""

    def __init__(self, pattern="Page {}", auto="Automatic saves", quick="Quick saves", page=None, default=False):
        super(FilePageNameInputValue, self).__init__(None, default)
        self.pattern = pattern
        self.auto = auto
        self.quick = quick
        self.page = page

    def _page(self):
        return str(self.page if self.page is not None else _page())

    @property
    def editable(self):
        return self._page().isdigit()

    def get_text(self):
        page = self._page()
        if not page.isdigit():
            return self.auto if page == "auto" else self.quick
        name = (_store().persistent._file_page_name or {}).get(int(page))
        return name if name is not None and (name.strip() or self.active()) else self.pattern.format(page)

    def set_text(self, s):
        page = self._page()
        if not page.isdigit():
            return
        names = dict(_store().persistent._file_page_name or {})
        names.pop(int(page), None)
        if s != self.pattern.format(page):
            names[int(page)] = s
        _store().persistent._file_page_name = names

    def enter(self):
        self.on = False


STORE_NAMES = {name: globals()[name] for name in """
    FileCurrentPage FilePageName FileCurrentPageName FileUsedSlots FileLoadable FileScreenshot FileTime FileJson
    FileSaveName FileNewest FileSlotName FileSave FileLoad FileDelete FileAction FilePage FilePageNext
    FilePagePrevious FilePageNameInputValue QuickSave QuickLoad Confirm layout Start Continue MainMenu Quit
    """.split()}
STORE_NAMES["save_name"] = ""
STORE_NAMES["_autosave"] = True
# `renpy` has these.
RENPY_NAMES = """
    can_load scan_saved_game list_slots newest_slot slot_mtime slot_json slot_screenshot unlink_save rename_save
    copy_save save load force_autosave
    """.split()
