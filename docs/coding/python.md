# Python in a project

Every Renkatsu comes with a complete Python 3.12, with its library. A
story can hold a few lines of it, and longer code goes into files of its
own.

## In a script

```renpy
init python:
    def praise(name, times=2):
        return ", ".join([name] * times) + "!"

default points = 0

label start:
    $ points += 3
    python:
        names = ["Rin", "Aki"]
        points += len(names)
    "You have [points] points. [praise(names[0])]"
    return
```

`init python` runs each time the game opens, before the story starts. It
is the place for functions and classes.

## In files of its own

Python files go into the project's `Scripts` folder. In Content, open
Scripts and choose New Python file.

```python
# Scripts/bag.py
"""What the player carries."""


class Bag:
    def __init__(self, room=3):
        self.room = room
        self.items = []

    def add(self, item):
        """Puts something in, if there is room."""
        if len(self.items) >= self.room:
            return False
        self.items.append(item)
        return True
```

A story imports it by its name, without `.py`:

```renpy
init python:
    import bag

default mine = bag.Bag(room=2)

label start:
    if mine.add("rope"):
        "You take the rope. You carry [mine.items]."
    return
```

- A folder in `Scripts` is a package: `Scripts/shop/prices.py` is
  `import shop.prices`.
- The name has to be written as the file is, with the same capitals, or
  the game breaks on other systems.
- The Story panel offers what a file gives, and explains it with its
  docstrings.

A Python file does not see the story's variables and functions by
themselves. It imports them:

```python
# Scripts/tally.py
import renpy
import store


def give(points):
    """Adds points and tells the player."""
    store.points += points
    renpy.notify("%d points" % points)
```

```renpy
init python:
    import tally

default points = 0

label start:
    $ tally.give(5)
    "Now you have [points]."
    return
```

`store` holds the story's variables, `renpy` and `renkatsu` are the engine.

## Going back, and saves

The player can go back in the story, and save anywhere. Both work with
your data by themselves when you keep to this:

- **What changes starts with `default`.** Its value goes back with the
  player and is kept in saves.
- **Lists, dicts, sets and objects** of your own classes go back too, also
  those made in your Python files.
- **What a module keeps for itself does not.** In `count = 0` at the top of
  a Python file, `count` is neither saved nor taken back. Put it into
  `store`.
- **Some things can not be saved**: open files, modules, generators,
  functions without a name (`lambda`). Do not keep them in a variable of the
  story. A game that does says so when it is saved.
- **Do not draw, load files or change the story inside a screen.** A screen
  is worked out again and again.

When a save is loaded, the story goes on at the line that showed. The
statements after the last line or choice run again. A variable
that you added with `default` since then gets its first value.

After changing a class that older saves hold, `after_load` can bring them
up to date:

```renpy
init python:
    class Hero:
        def __init__(self):
            self.name = "Aki"
            self.health = 10

default hero = Hero()

label after_load:
    if not hasattr(hero, "health"):
        $ hero.health = 10
    return

label start:
    "[hero.name] has [hero.health] health."
    return
```

## Packages of others

A package made for any Python can be put into `Scripts/python-packages`,
and imported by its name. It stays as it is: what it makes does not go back
with the player. Packages with parts made for one system only work there,
so prefer those written in Python alone. Check that its licence lets you
ship it with your game.

## Printing

What `print` writes shows in the studio's Console while the game plays.

## See also

- [Python reference](reference/python.md)
- [What happens in the game](callbacks.md)
- [Python's own documentation](https://docs.python.org/3.12/)
