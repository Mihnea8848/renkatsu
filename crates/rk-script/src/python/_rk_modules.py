# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""A project's own Python files, which a story imports by name.

They are in the project's `Scripts` folder, or beside the story's files as
Ren'Py has them. Unlike in Ren'Py, the lists, dicts, sets and classes they
make are the ones that roll back, as in an `init python` block, and saves
can hold them.

What is in `Scripts/python-packages` comes from elsewhere and stays plain
Python.
"""

import importlib.abc
import importlib.machinery
import importlib.util
import os
import sys
import threading

import _rk

FOLDERS = [ "Scripts", "Story" ]
PACKAGES = os.path.join("Scripts", "python-packages")

# Each thread's project, as each has its own story.
_current = threading.local()

# The names of the project's modules that are loaded.
_loaded = set()


def _has(folder, name):
    """Whether a folder has a file of just this name. Some systems take
    `Items.py` for `items.py`, and a game that counts on it breaks on the
    others."""

    try:
        return name in os.listdir(folder)
    except OSError:
        return False


class _Loader(importlib.abc.InspectLoader):
    def __init__(self, root, path):
        self.path = path
        # As the studio names it.
        self.file = os.path.relpath(path, root).replace(os.sep, "/")

    def get_source(self, fullname):
        with open(self.path, "rb") as f:
            return importlib.util.decode_source(f.read())

    def is_package(self, fullname):
        return os.path.basename(self.path) == "__init__.py"

    def get_code(self, fullname):
        return _rk.compile_code(self.get_source(fullname), self.file, 1, "exec")

    def exec_module(self, module):
        import renpy
        renpy._fill_module(module.__dict__)
        _loaded.add(module.__name__)
        exec(self.get_code(module.__name__), module.__dict__)


class _Finder(importlib.abc.MetaPathFinder):
    def find_spec(self, fullname, path=None, target=None):
        root = getattr(_current, "root", None)
        name = fullname.rpartition(".")[2]
        if root is None:
            return None

        if path is None:
            if name in sys.stdlib_module_names:
                return None
            folders = [ os.path.join(root, f) for f in FOLDERS ]
        else:
            # Inside one of the project's own packages.
            if fullname.rpartition(".")[0] not in _loaded:
                return None
            folders = list(path)

        for folder in folders:
            package = os.path.join(folder, name)
            if _has(folder, name) and _has(package, "__init__.py"):
                return self.spec(fullname, root, os.path.join(package, "__init__.py"), [ package ])
            if _has(folder, name + ".py"):
                return self.spec(fullname, root, os.path.join(folder, name + ".py"), None)

        if path is None:
            found = importlib.machinery.PathFinder.find_spec(fullname, [ os.path.join(root, PACKAGES) ])
            if found is not None and found.loader is not None:
                return found

        # A folder of modules with no `__init__.py`.
        for folder in folders:
            package = os.path.join(folder, name)
            if _has(folder, name) and _python_in(package):
                spec = importlib.machinery.ModuleSpec(fullname, _Folder(), is_package=True)
                spec.submodule_search_locations = [ package ]
                return spec
        return None

    def spec(self, fullname, root, path, inside):
        return importlib.util.spec_from_file_location(
            fullname, path, loader=_Loader(root, path), submodule_search_locations=inside)


class _Folder(importlib.abc.Loader):
    def exec_module(self, module):
        _loaded.add(module.__name__)


def _python_in(folder):
    return any(f.endswith(".py") for _, _, files in os.walk(folder) for f in files)


_finder = _Finder()

# The modules are the whole process's, and two stories may start at once.
_changing = threading.Lock()


def set_project(root):
    """The project of this thread's story, whose files load anew. Tells
    which of them can not be imported."""

    # A project's folder is not the place for compiled files.
    sys.dont_write_bytecode = True

    root = os.path.abspath(root) if root else None
    with _changing:
        for name in tuple(_loaded):
            sys.modules.pop(name, None)
        _loaded.clear()
        importlib.invalidate_caches()
        if _finder not in sys.meta_path:
            sys.meta_path.insert(0, _finder)
    _current.root = root

    if root is None or not os.path.isdir(os.path.join(root, "Scripts")):
        return [ ]
    taken = [ ]
    for file in sorted(os.listdir(os.path.join(root, "Scripts"))):
        name = file[:-3] if file.endswith(".py") else file
        if name in sys.stdlib_module_names or name in ("renpy", "renkatsu", "store"):
            taken.append("Scripts/" + file)
    return taken


def own_module(name):
    """The project's own module of this name, which a save may take classes
    from. None for any other, and for the packages from elsewhere."""

    if name not in _loaded:
        # The story may import it only later.
        first = name.partition(".")[0]
        if first not in _loaded:
            spec = _finder.find_spec(first) if first not in sys.modules else None
            if spec is None or not isinstance(spec.loader, (_Loader, _Folder)):
                return None
        try:
            importlib.import_module(name)
        except ImportError:
            return None
    return sys.modules.get(name) if name in _loaded else None
