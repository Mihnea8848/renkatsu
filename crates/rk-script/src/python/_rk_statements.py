# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The statements a project adds, as in Ren'Py: `renpy.register_statement`
and the Lexer its `parse` function gets.

The words of a statement and its kind of block were found in the code
before any of it ran (own.rs). Here is the rest: when the story starts,
each line of such a statement is read by the project's `parse`, and what
that returns goes to the statement's other functions when their time
comes. The Lexer has the methods Ren'Py documents. It reads with the lexer
that the script itself is read with, in Rust (runtime/own.rs).
"""

import contextlib
import re
import sys
import threading

import _rk
import _rk_host

_state = threading.local()


class ParseError(Exception):
    """A line that can not be read. `index` is where Rust keeps it."""

    def __init__(self, message, index):
        Exception.__init__(self, message)
        self.index = index


class PyExpr(str):
    """Python cut out of a script line, which knows its place there."""

    __slots__ = [ "filename", "linenumber" ]

    def __new__(cls, text, filename="", linenumber=1):
        self = str.__new__(cls, text)
        self.filename = filename
        self.linenumber = linenumber
        return self

    def __getnewargs__(self):
        return (str(self), self.filename, self.linenumber)

    def __reduce_ex__(self, protocol):
        return (PyExpr, self.__getnewargs__())


def compile_expr(expr, mode="eval"):
    """Compiles Python from the script, or from a plain string."""

    if isinstance(expr, PyExpr):
        return _rk.compile_code(str(expr), expr.filename, expr.linenumber, mode)
    return _rk.compile_code(expr, "<string>", 1, mode)


def store():
    return sys.modules["renpy"]._context().store.__dict__


def py_eval(expr, globals=None, locals=None):
    """Ren'Py's `renpy.python.py_eval`: an expression's value, with the
    story's variables. An error in it tells the line it is on."""

    if not isinstance(expr, str):
        return eval(expr, globals or store(), locals)
    return eval(compile_expr(expr), globals or store(), locals)


def script_eval(source, globals=None, locals=None, /):
    """Python's own `eval`, except that Python from the script tells its
    line when it fails."""

    if globals is None:
        frame = sys._getframe(1)
        globals = frame.f_globals
        locals = frame.f_locals if locals is None else locals
    if isinstance(source, PyExpr):
        source = compile_expr(source)
    return eval(source, globals, locals)


class ArgumentInfo(object):
    """What is in the brackets of a call: `l.arguments()`."""

    def __init__(self, arguments, starred, doublestarred, source):
        # (name or None, expression) each.
        self.arguments = arguments
        self.starred_indexes = set(starred)
        self.doublestarred_indexes = set(doublestarred)
        self._source = source

    def evaluate(self, scope=None):
        """The values, as (args, kwargs)."""

        names = store()
        return py_eval(self._source, names, { **names, **scope } if scope else None)


class SubParse(object):
    """Script that a statement holds: its `next` returns it to go there."""

    def __init__(self, index):
        self.index = index


# What the methods of a Lexer read, in words.
_WHAT = {
    "string": "Text in quotes",
    "integer": "A whole number",
    "float": "A number",
    "word": "A word",
    "name": "A name",
    "dotted_name": "A name",
    "label_name": "The name of a label",
    "label_name_declare": "The name of a label",
    "image_name_component": "The name of a picture",
    "simple_expression": "A value",
    "comma_expression": "A value",
    "say_expression": "A value",
    "python_expression": "A value",
    "arguments": "A list of values in brackets",
}


class Lexer(object):
    """Reads a line, and the block under it. As Ren'Py's (renpy/lexer.py)
    in what its methods are called, take and give."""

    def __init__(self, block, pos=None, strict=False):
        self._handles = block
        self.block = [ _rk_host.own_line(h) for h in block ]
        self.line = -1
        self.pos = 0
        self.eob = False
        self.strict_expression = strict
        self._line = ("", 0, 0, "")
        if pos is not None:
            self.advance()
            self.pos = pos

    filename = property(lambda self: self._line[0])
    number = property(lambda self: self._line[1])
    column = property(lambda self: self._line[2])
    text = property(lambda self: self._line[3])

    @property
    def _handle(self):
        # Before the first line, errors are about that one.
        at = min(max(self.line, 0), len(self._handles) - 1)
        return self._handles[at] if self._handles else _state.handle

    @property
    def subblock(self):
        return [ _rk_host.own_line(h) for h in _rk_host.own_block(self._handle) ] if self.line >= 0 else [ ]

    def advance(self):
        """Goes to the next line of the block. False after the last."""

        self.line += 1
        self.pos = 0
        if self.line >= len(self.block):
            self.eob = True
            return False
        self._line = self.block[self.line]
        return True

    def unadvance(self):
        """Goes back to the end of the line before."""

        self.line -= 1
        self.eob = False
        self._line = self.block[self.line] if self.line >= 0 else ("", 0, 0, "")
        self.pos = len(self.text)

    def error(self, msg):
        """Says that the line is wrong, at the place reached."""

        msg = str(msg)
        raise ParseError(msg, _rk_host.own_error(self._handle, self.pos, msg))

    @contextlib.contextmanager
    def catch_error(self):
        """Tells an error, and goes on."""

        try:
            yield
        except ParseError as e:
            _rk_host.own_tell(e.index)

    def _lex(self, what, *flags):
        if self.line < 0 or self.eob:
            # There is nothing to read outside a line.
            return { "eol" : True, "expect_eol" : True, "keyword" : False }.get(what)
        pos, value, wrong = _rk_host.own_lex(self._handle, self.pos, what, flags)
        if wrong is not None:
            raise ParseError(*wrong)
        self.pos = pos
        return value

    def _expr(self, found, strict):
        if found is None:
            return None
        text, start = found
        if strict is False:
            return text
        rv = PyExpr(text, self.filename, self.number)
        if strict or (strict is None and self.strict_expression):
            self._check(rv, start)
        return rv

    def _check(self, expr, start, mode="eval"):
        try:
            compile_expr(expr, mode)
        except SyntaxError as e:
            self.pos = start
            self.error("Python can not read this: %s." % e.msg)

    # Moving over the line.

    def skip_whitespace(self):
        self._lex("skip_whitespace")

    def match_regexp(self, regexp):
        """Matches exactly at the place reached."""

        if self.eob:
            return None
        m = re.compile(regexp, re.DOTALL).match(self.text, self.pos)
        if m is None:
            return None
        self.pos = m.end()
        return m.group(0)

    def match(self, regexp):
        """Matches a regular expression after spaces, and gives its text."""

        self.skip_whitespace()
        return self.match_regexp(regexp)

    def match_multiple(self, *regexps):
        """Matches the first of some that does, and gives all their texts."""

        old = self.pos
        rv = tuple(self.match(r) for r in regexps)
        if None in rv:
            self.pos = old
            return None
        return rv

    def keyword(self, word):
        """Matches a whole word, and gives it, or an empty text."""

        return word if self._lex("keyword", word) else ""

    def eol(self):
        return self._lex("eol")

    def expect_eol(self):
        self._lex("expect_eol")

    def expect_noblock(self, stmt):
        self._lex("expect_noblock", stmt)

    def expect_block(self, stmt):
        self._lex("expect_block", stmt)

    def has_block(self):
        return bool(self.subblock)

    def subblock_lexer(self, init=False):
        """A Lexer for the lines under this one."""

        block = _rk_host.own_block(self._handle) if self.line >= 0 and not self.eob else [ ]
        return Lexer(block, strict=self.strict_expression)

    # What a line holds.

    def string(self):
        return self._lex("string")

    def integer(self):
        return self._lex("integer")

    def float(self):
        return self._lex("float")

    def hash(self):
        return self._lex("hash")

    def word(self):
        return self._lex("word")

    def name(self):
        return self._lex("name")

    def dotted_name(self):
        return self._lex("dotted_name")

    def image_name_component(self):
        return self._lex("image_name_component")

    def label_name(self, declare=False):
        return self._lex("label_name")

    def label_name_declare(self):
        return self._lex("label_name")

    def python_string(self):
        return self._lex("python_string")

    def parenthesised_python(self):
        return self._lex("parenthesised_python")

    def delimited_python(self, delim, expr=None):
        return self._expr(self._lex("delimited_python", delim), expr)

    def python_expression(self, expr=None):
        return self._expr(self._lex("python_expression"), expr)

    def simple_expression(self, comma=False, operator=True, image=False, expr=None):
        return self._expr(self._lex("simple_expression", comma, operator, image), expr)

    def comma_expression(self, expr=None):
        return self.simple_expression(comma=True, expr=expr)

    def say_expression(self, expr=None):
        return self.simple_expression(operator=False, expr=expr)

    def arguments(self):
        found = self._lex("arguments")
        if found is None:
            return None
        arguments, starred, doublestarred, source = found
        place = (self.filename, self.number)
        return ArgumentInfo(
            [ (name, PyExpr(text, *place)) for name, text in arguments ],
            starred, doublestarred, PyExpr(source, *place))

    def rest(self, strict=None):
        """What is left of the line."""

        text, start = self._lex("rest") or ("", self.pos)
        rv = PyExpr(text, self.filename, self.number)
        if text and (strict or (strict is None and self.strict_expression)):
            self._check(rv, start, "exec")
        return rv

    rest_statement = rest

    def raw_rest(self):
        return str(self.rest(strict=False))

    def python_block(self):
        """The lines under this one, as Python code."""

        return self._lex("python_block") or ""

    def checkpoint(self):
        """The place reached, for `revert`."""

        return (self.line, self._line, self.pos)

    def revert(self, state):
        self.line, self._line, self.pos = state
        self.eob = self.line >= len(self.block)

    def get_location(self):
        return self.filename, self.number

    def require(self, thing, name=None, **kwargs):
        """What a method of this Lexer or a regular expression gives, which
        has to be there."""

        if isinstance(thing, str):
            rv = self.match(thing)
            what = None
            name = name or thing
        else:
            rv = thing(**kwargs)
            what = _WHAT.get(thing.__func__.__name__, None) if name is None else None
            name = name or thing.__func__.__name__
        if rv is None:
            raise ParseError(*_rk_host.own_missing(self._handle, self.pos, what or "'%s'" % name))
        return rv

    # Script inside the statement.

    def renpy_statement(self):
        """Reads the rest of the line as a statement."""

        found, wrong = _rk_host.own_statement(self._handle, self.pos)
        if wrong is not None:
            raise ParseError(*wrong)
        self.pos = len(self.text)
        return SubParse(found)

    def renpy_block(self, empty=False):
        """Reads the rest of the block as script."""

        if self.line < 0:
            self.advance()
        found = _rk_host.own_statements(self._handles[self.line:], empty)
        self.line = len(self.block)
        self.eob = True
        if found is None:
            self.error("At least one statement is expected here.")
        return SubParse(found)


_KINDS = {
    False : "no", None : "no", True : "yes", "possible" : "possible",
    "script" : "script", "script-possible" : "script-possible",
    "atl" : "atl", "atl-possible" : "atl-possible",
}


def register_statement(
    name, parse=None, lint=None, execute=None, predict=None, next=None, scry=None, block=False, init=False,
    translatable=False, execute_init=None, init_priority=0, label=None, warp=None, translation_strings=None,
    force_begin_rollback=False, post_execute=None, post_label=None, predict_all=True, predict_next=None,
    execute_default=None, reachable=None, strict_expression=False,
):
    """
    Adds a statement to the script language. `name` is the words that start
    it. `parse` gets a Lexer and returns an object, which every other
    function gets: `execute` when the story comes to the statement, `lint`
    to check it, `next` to choose what comes after it, `label` to name it,
    and so on, as Ren'Py's documentation has them. `block` says what may be
    under it: False, True, "possible", "script", "script-possible", "atl"
    or "atl-possible".
    """

    fields = dict(locals())
    name = " ".join(name.split())

    known = getattr(_state, "known", None)
    if known is None:
        raise Exception("Statements can be added only while a story starts.")
    if block not in _KINDS:
        raise Exception("%r is not a kind of block." % (block,))
    if known.get(name, None) is None:
        raise Exception(
            "The statement %r was not found by reading the code: write its name in quotes, "
            "in the call of register_statement." % name)
    if _KINDS[block] not in known[name]:
        raise Exception(
            "The kind of block of the statement %r was not found by reading the code: write it out, "
            "in the call of register_statement." % name)
    if not _state.open:
        raise Exception(
            "The statement %r is added too late: do it in a 'python early' block, or in a Python file "
            "in Scripts." % name)

    _state.registry[name] = fields


def error(msg):
    """Ren'Py's `renpy.error`: tells a mistake in what is checked."""

    if getattr(_state, "told", None) is not None:
        _state.told.append(str(msg))
        return
    if getattr(_state, "lexer", None) is not None:
        _state.lexer.error(msg)
    raise Exception(msg)


def try_compile(where, expr, additional=None):
    """Tells `expr` as a mistake if Python can not read it."""

    try:
        compile_expr(expr)
    except Exception as e:
        error("%s could not be read as Python: %s%s" % (where, e, "\n" + additional if additional else ""))


def try_eval(where, expr, additional=None):
    """Tells `expr` as a mistake if it has no value."""

    try:
        py_eval(expr)
    except Exception as e:
        error("%s could not be evaluated: %s%s" % (where, e, "\n" + additional if additional else ""))


# What Rust calls.

def begin(known):
    """A story starts, whose code adds the statements `known`: (name, kind
    of block) each."""

    _state.known = { }
    for name, kind in known:
        _state.known.setdefault(name, set()).add(kind)
    _state.registry = { }
    _state.parsed = { }
    _state.open = True
    _state.lexer = None


def close():
    """All the code that may add statements has run."""

    _state.open = False


def read(key, name, handle, pos):
    """Reads one line of a statement. Returns what the script needs to know
    of it, or None if it is wrong."""

    fields = _state.registry.get(name, None)
    if fields is None:
        index = _rk_host.own_error(handle, 0, "The code that adds the statement '%s' did not run." % name)
        _rk_host.own_tell(index)
        return None

    _state.handle = handle
    lexer = _state.lexer = Lexer([ handle ], pos, bool(fields["strict_expression"]))
    try:
        parsed = fields["parse"](lexer) if fields["parse"] is not None else None
        _state.parsed[key] = (fields, parsed)
        label = call(key, "label")
        post = fields["post_execute"] is not None or fields["post_label"] is not None
        post_label = call(key, "post_label")
        priority = fields["init_priority"]
        if callable(priority):
            priority = priority(parsed)
    except ParseError as e:
        _rk_host.own_tell(e.index)
        return None
    finally:
        _state.lexer = None

    early = fields["execute_init"] is not None or fields["execute_default"] is not None
    return label, post, post_label, bool(fields["init"]), priority, early


def move(old, new):
    _state.parsed[new] = _state.parsed.pop(old)


def call(key, method, *args, **kwargs):
    fields, parsed = _state.parsed[key]
    function = fields[method]
    return None if function is None else function(parsed, *args, **kwargs)


def lint(key):
    """What the statement's `lint` function tells with `renpy.error`."""

    told = _state.told = [ ]
    try:
        call(key, "lint")
    finally:
        _state.told = None
    return told


def passes(key):
    """Whether the statement runs on the way to the line a story starts
    at. One with a `warp` function decides."""

    return _state.parsed[key][0]["warp"] is None or bool(call(key, "warp"))


def execute(key, atl):
    """`atl`: the statement's name for saves, if it has a block of ATL."""

    if atl:
        import _rk_atl
        call(key, "execute", atl=_rk_atl.ATLTransform(("show", atl)))
    else:
        call(key, "execute")


def following(key, block):
    """Where the story goes on: ("inner", index), ("name", label), or None
    for the statement below. `block` names the first statement of its
    script block."""

    rv = call(key, "next", block) if block is not None else call(key, "next")
    if rv is None:
        return None
    if isinstance(rv, SubParse):
        return "inner", str(rv.index)
    if isinstance(rv, str):
        return "name", rv
    raise Exception("The 'next' function of a statement gives a label, a part of the statement or None, not %r." % (rv,))
