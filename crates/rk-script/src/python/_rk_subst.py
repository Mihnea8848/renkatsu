# Text interpolation: `[name]` in dialogue and menu choices.
#
# Ported from Ren'Py's renpy/substitutions.py (Ren'Py 8.3.4), whose notice
# follows. Changes: no translation yet (the `t` conversion keeps the
# text), expressions are always allowed (config.interpolate_exprs) but
# only those the project's own scripts hold are run (see `may_run`), and
# the store is passed in.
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

import ast
import string
import re
import warnings

flags = frozenset('rstiqulc!')

formatter = string.Formatter()

SIMPLE_NAME = re.compile(r'^[a-zA-Z_][a-zA-Z0-9_]*$')


def interpolate(s, scope):
    """
    Formats a string using Ren'Py's formatting rules. Ren'Py uses square
    brackets to denote interpolation, but is otherwise similar to native
    f-strings, with a few caveats and additional conversions available.
    """

    rv = ''

    for lit, expr, conv, fmt in parse(s):
        if lit:
            rv += lit

        if expr is None:
            continue

        if conv is None:
            conv = ''
        elif not conv:
            raise ValueError('conversion specifier cannot be empty')

        code = expr.strip()

        if not code:
            raise ValueError('expected expression')

        if code[-1] == '=':
            rv += expr
            code = code[:-1]

            if not conv and fmt is None:
                conv = 'r'

        if (code in scope) and SIMPLE_NAME.match(code):
            value = scope[code]
        elif PLAIN.match(code) or may_run(expr):
            value = eval(code, {}, scope)
        else:
            rv += '[' + expr + ('!' + conv if conv else '') + (':' + fmt if fmt else '') + ']'
            continue


        if conv:
            value = convert(value, conv, scope)

        if fmt is None:
            fmt = ''

        rv += format(value, fmt)

    return rv


def parse(s):
    """
    Parses s according to Ren'Py string formatting rules. Emits a series
    of (literal, expression, conversion, format) tuples.
    """

    # States for the parse state machine.
    LITERAL = 0
    EXPRESSION = 1
    CONVERSION = 2
    FORMAT = 3

    # Conversion flags that we accept.
    FLAGS = flags

    # Markers and offsets for slicing.
    pos = -1
    size = len(s) + pos
    cut = 0
    mark = 0

    # The depth of brackets we've seen.
    brackets = 0
    parens = 0

    # The parts we've seen.
    lit = ''
    expr = None
    conv = None
    fmt = None

    state = LITERAL

    while pos < size:
        pos += 1
        c = s[pos]

        if state is LITERAL:
            if c == '[':
                lit += s[cut:pos]
                cut = pos + 1

                if c == s[pos+1:pos+2]:
                    pos += 1
                else:
                    state = EXPRESSION

        elif state is EXPRESSION:
            if c == '(':
                parens += 1

            elif c == ')':
                if not parens:
                    break

                parens -= 1

            elif c == '"' or c == "'":
                chars = 1
                found = 0

                if c * 2 == s[pos+1:pos+3]:
                    chars += 2
                    pos += 2

                while pos < size:
                    pos += 1
                    n = s[pos]

                    if n == c:
                        found += 1

                        if found == chars:
                            break

                    else:
                        if n == '\\':
                            pos += 1

                        found = 0

            elif parens:
                pass

            elif c == '[':
                brackets += 1

            elif c == ']':
                if brackets:
                    brackets -= 1
                else:
                    yield lit, s[cut:pos], None, None
                    cut = pos + 1
                    state = LITERAL
                    lit = ''

            elif brackets:
                pass

            elif c == '!':
                if s[pos+1:pos+2] == '=':
                    pos += 1
                else:
                    state = CONVERSION
                    expr = s[cut:pos]
                    cut = pos + 1

            elif c == ':':
                state = FORMAT
                expr = s[cut:pos]
                cut = pos + 1

        elif state is CONVERSION:
            if c == ']':
                yield lit, expr, s[cut:pos], fmt
                cut = pos + 1
                state = LITERAL
                lit = ''
                expr = None
                fmt = None

            elif c == ':':
                state = FORMAT
                conv = s[cut:pos]
                cut = pos + 1

            elif c not in FLAGS:
                if fmt is None:
                    raise ValueError('invalid conversion {!r}'.format(c))

                state = FORMAT
                pos = cut
                cut = mark

        elif state is FORMAT:
            if c == ']':
                yield lit, expr, conv, s[cut:pos]
                cut = pos + 1
                state = LITERAL
                lit = ''
                expr = None
                conv = None

            elif conv is None and c == '!':
                state = CONVERSION
                fmt = s[cut:pos]
                mark = cut
                cut = pos + 1

    if state is not LITERAL:
        raise Exception('String {!r} ends with an open format operation.'.format(s))

    if cut <= size:
        lit += s[cut:]

    if lit:
        yield lit, None, None, None


def convert(value, conv, scope):
    conv = set(conv)

    if 'r' in conv:
        value = repr(value)
        conv.discard('r')

    elif 's' in conv:
        value = str(value)
        conv.discard('s')

    if not conv:
        return value

    # All conversion symbols below assume we have a string.
    if not isinstance(value, str):
        value = str(value)


    if 'i' in conv:
        try:
            value = interpolate(value, scope)
        except RuntimeError: # PY3 RecursionError
            raise ValueError('Substitution {!r} refers to itself in a loop.'.format(value))

    if 'q' in conv:
        value = value.replace('{', '{{')

    if 'u' in conv:
        value = value.upper()

    if 'l' in conv:
        value = value.lower()

    if 'c' in conv:
        value = value[:1].capitalize() + value[1:]

    return value


class MultipleDict(object):

    def __init__(self, *dicts):
        self.dicts = dicts

    def __getitem__(self, key):
        for d in self.dicts:
            if key in d:
                return d[key]

        raise KeyError("Name '{}' is not defined.".format(key))

    def __contains__(self, key):
        for d in self.dicts:
            if key in d:
                return True

        return False


def substitute(s, store, scope=None):
    """
    Interpolates `s` with the variables of `store` (a module) and `scope`.
    Returns the text, and whether it changed.
    """

    if not isinstance(s, str):
        s = str(s)

    if "[" not in s:
        return s, False

    dicts = []
    if scope is not None:
        dicts.append(scope)
    dicts.append(store.__dict__)

    variables = dicts[0] if len(dicts) == 1 else MultipleDict(*dicts)

    rv = interpolate(s, variables)
    return rv, (rv != s)


# A name with attributes and plain indexes, such as `sumire.mood` or
# `scores[0]`. Nothing in it can run code of its own.
PLAIN = re.compile(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*|\[-?[0-9]+\]|\[[a-zA-Z][a-zA-Z0-9_]*\])*$')


# A comment or a quoted string of a script, in Python or Ren'Py's language.
QUOTED = re.compile(r'''#[^\n]*|("""|\'\'\'|```|"|'|`)((?:\\.|(?!\1)[^\\])*)\1''', re.DOTALL)


def _key(code):
    return ' '.join(code.split())


class Written(object):
    """The code that a story's scripts hold in their strings: the
    expressions in square brackets, and whole strings, which may be the
    name of a dynamic character."""

    def __init__(self, scripts):
        self.expressions = set()
        self.strings = set()
        for script in scripts:
            for m in QUOTED.finditer(script):
                if m.group(1) is not None:
                    self.add(m.group(1), m.group(2))

    def add(self, quote, text):
        forms = { text }
        if '\\' in text:
            # As Ren'Py reads its escapes, and as Python does.
            forms.add(re.sub(r'\\(.)', r'\1', text, flags=re.DOTALL))
            try:
                with warnings.catch_warnings():
                    warnings.simplefilter('ignore')
                    forms.add(ast.literal_eval(quote * (3 // len(quote)) + text + quote * (3 // len(quote))))
            except (SyntaxError, ValueError):
                pass
        for form in forms:
            self.strings.add(_key(form))
            if '[' not in form:
                continue
            try:
                self.expressions.update(_key(expr) for _, expr, _, _ in parse(form) if expr is not None)
            except Exception:
                # Not text with names in it. What was read counts.
                pass


def may_run(code, whole=False):
    """
    Whether `code`, found in a text, stands in a string of the project's
    scripts: in square brackets, or as the whole string. Text may also come
    from a save or from the player, and the code in it is not to run.
    (Renkatsu's own; Ren'Py runs all of it.)
    """

    import renpy
    context = renpy._context()
    if context.written is None:
        context.written = Written(context.scripts)
    if _key(code) in (context.written.strings if whole else context.written.expressions):
        return True

    import _rk_screen
    _rk_screen.warn("The code %r in a text did not run and is shown as it is: it is not written in the project's scripts." % code)
    return False


def dynamic_name(name, store):
    """The name of a dynamic character: the value of the expression."""

    name = str(name)
    if PLAIN.match(name) or may_run(name, whole=True):
        return eval(name, store.__dict__)
    return name


def substitute_value(s, store, scope=None):
    """
    Like substitute, for text that is not written in the script but came
    from a variable, and so maybe from the player or from a save: only
    plain names are filled in, and text that does not read is left as it
    is. (Renkatsu's own; Ren'Py treats both alike.)
    """

    try:
        for _, expr, conv, fmt in parse(s):
            if expr is None:
                continue
            if not PLAIN.match(expr.strip()) or 'i' in (conv or '') or '[' in (fmt or ''):
                return s
        return substitute(s, store, scope)[0]
    except Exception:
        return s
