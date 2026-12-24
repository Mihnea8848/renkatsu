# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The things the player has to do, and the statement that gives them.

A file in Scripts that adds a statement loads by itself, before the story's
scripts are read.
"""

import renpy
import store


class Errand:
    """One thing to do, in a few steps."""

    def __init__(self, title, reward, steps):
        self.title = title
        self.reward = reward
        self.steps = steps
        self.done = 0

    @property
    def finished(self):
        return self.done >= len(self.steps)

    @property
    def next_step(self):
        return "Done" if self.finished else self.steps[self.done]


def step(title):
    """Does the next step of an errand, and pays for the last one."""

    errand = store.errands[title]
    if errand.finished:
        return
    errand.done += 1
    if errand.finished:
        store.coins += errand.reward
        renpy.notify("%s: %d coins" % (title, errand.reward))


# The statement `errand`.


def read_errand(l):
    """
    Gives the player something to do. The lines under it are its steps.

    errand "Title" for coins:
    """

    title = l.require(l.string)
    reward = l.require(l.integer) if l.keyword("for") else "0"
    l.require(":")
    l.expect_eol()
    steps = []
    inside = l.subblock_lexer()
    while inside.advance():
        # Goes on after a mistake, so that all of them are told at once.
        with inside.catch_error():
            steps.append(inside.require(inside.string))
            inside.expect_eol()
            inside.expect_noblock("a step")
    return title, int(reward), steps


def give_errand(read):
    title, reward, steps = read
    # A list of its own, as the one that was read is shared by every game.
    store.errands[title] = Errand(title, reward, list(steps))


renpy.register_statement("errand", block=True, parse=read_errand, execute=give_errand)
