# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""Renkatsu's helpers inside the embedded Python: compiling script code
with the script's file and line numbers, and describing errors by the
script line they come from.

Compiling follows Ren'Py's py_compile (renpy/python.py, MIT): the code is
parsed to a syntax tree, its lists, dicts and sets are made revertable
(_rk_wrap), the tree's line numbers are moved to the line the code is on
in the script, and the tree is compiled. A syntax error has its line
moved the same way.
"""

import ast
import sys
import traceback
import threading
import types

import _rk_wrap

# Held while sys.modules names a story's stores: making a store, and
# pickling, which finds classes through sys.modules.
store_modules_lock = threading.RLock()

# The names of the script files that code was compiled from, to tell
# script frames apart from library frames in a traceback.
script_files = set()


def compile_code(source, filename, lineno, mode, hide=False):
    """Compiles `source`, which starts on line `lineno` of `filename`.
    `mode` is "exec" or "eval". With `hide`, the code runs inside a
    function, so its names do not go into the store."""

    script_files.add(filename)
    source = source.replace("\r", "")
    if mode == "eval":
        source = _rk_wrap.quote_eval(source.strip())
    try:
        tree = compile(source, filename, mode, ast.PyCF_ONLY_AST, True)
    except SyntaxError as e:
        if e.lineno is not None:
            e.lineno += lineno - 1
        if getattr(e, "end_lineno", None) is not None:
            e.end_lineno += lineno - 1
        raise

    # Lists, dicts and sets the code makes can roll back.
    tree = _rk_wrap.wrap_node.visit(tree)

    if hide:
        wrapper = ast.parse("def _execute_python_hide(): pass\n_execute_python_hide()\n")
        for node in ast.walk(wrapper):
            ast.copy_location(node, wrapper.body[0])
        wrapper.body[0].body = tree.body or [ast.Pass()]
        tree.body = wrapper.body

    _rk_wrap.fix_locations(tree, 1, 0)
    ast.increment_lineno(tree, lineno - 1)
    return compile(tree, filename, mode, 0, True)


def new_store(name):
    """A fresh store module, set as sys.modules[name], where script code
    keeps its variables."""
    store = types.ModuleType(name)
    store.__dict__["__builtins__"] = __builtins__
    with store_modules_lock:
        sys.modules[name] = store
    return store


def sub_store(store, name):
    """The store named `name` (`store` or `store.x.y`), made if needed."""
    module = store
    full = store.__name__
    for part in name.split(".")[1:]:
        full += "." + part
        # An object already there, such as `persistent`, is used as is.
        child = getattr(module, part, None)
        if child is None:
            child = new_store(full)
            setattr(module, part, child)
        module = child
    return module


def describe(error, filename, lineno):
    """The script file and line an exception comes from, its one-line
    message, and its traceback. The place is that of the innermost frame
    in a script file, or of the statement that ran the code."""

    message = traceback.format_exception_only(type(error), error)[-1].strip()
    if isinstance(error, SyntaxError):
        if error.lineno is not None:
            lineno = error.lineno
        if error.filename:
            filename = error.filename
        message = "%s: %s" % (type(error).__name__, error.msg)
    else:
        for frame in traceback.extract_tb(error.__traceback__):
            if frame.filename in script_files and frame.lineno is not None:
                filename, lineno = frame.filename, frame.lineno
    text = "".join(traceback.format_exception(type(error), error, error.__traceback__))
    return filename, lineno, message, text
