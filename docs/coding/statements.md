# Statements of your own

A project can add words to the story language. A thing the story does often
then reads like the rest of the script, and those who write the story need
no Python:

```python
# Scripts/quests.py
import renpy
import store


def read_quest(l):
    """
    Gives the player something to do.

    quest "Find the cat"
    quest "Find the cat" for 20
    """

    title = l.require(l.string)
    reward = l.require(l.integer) if l.keyword("for") else 5
    l.expect_eol()
    l.expect_noblock("quest")
    return title, int(reward)


def begin(quest):
    title, reward = quest
    store.quests[title] = reward
    renpy.notify("New: " + title)


renpy.register_statement("quest", parse=read_quest, execute=begin)
```

```renpy
default quests = {}

label start:
    quest "Find the cat" for 20
    "You have [len(quests)] thing to do."
    return
```

There are two parts:

1. `parse` reads the line, and gives back what it found.
2. `execute` gets that, each time the story comes to the line.

A Python file in `Scripts` that adds a statement loads by itself, before
the scripts are read. In a script, use a `python early:` block.

`renkatsu.register_statement` is the same function.

## Two rules

- The name has to be written in quotes in the call, and so has `block`.
  Renkatsu finds them without running your code.
- `parse` must not depend on the story's variables. It runs before the
  game starts, and in the studio while you write.

## Reading a line

`parse` gets a lexer. Its methods read what comes next and go past it, or
give `None` when something else is there:

| Method | What it reads |
|---|---|
| `l.keyword("for")` | That word |
| `l.match(r"->")` | A regular expression |
| `l.string()` | Words in quotes |
| `l.integer()`, `l.float()` | A number, as text |
| `l.name()`, `l.word()` | A name |
| `l.label_name()` | The name of a label |
| `l.simple_expression()` | A Python value, such as `points` or `cost(2)` |
| `l.delimited_python(":")` | Python up to a colon |
| `l.arguments()` | Values in brackets |
| `l.rest()` | Everything that is left |

And these check:

| Method | What it does |
|---|---|
| `l.require(l.string)` | Reads it, and tells a mistake if it is not there |
| `l.expect_eol()` | Tells a mistake if the line goes on |
| `l.expect_noblock("quest")` | Tells a mistake if lines are indented under it |
| `l.error("...")` | Tells a mistake in your own words |

`simple_expression` gives the Python as it is written. Work it out in
`execute`, with `eval`.

## A block under it

With `block=True` the statement has lines of its own under it, which
`parse` reads one by one:

```renpy
python early:
    def read_shop(l):
        l.require(":")
        l.expect_eol()
        goods = {}
        inside = l.subblock_lexer()
        while inside.advance():
            with inside.catch_error():
                name = inside.require(inside.string)
                goods[name] = int(inside.require(inside.integer))
                inside.expect_eol()
        return goods

    def open_shop(goods):
        choices = [("%s, %d" % item, item) for item in goods.items()]
        name, price = renpy.display_menu(choices)
        store.money -= price
        store.bought.append(name)

    renpy.register_statement("shop", block=True, parse=read_shop, execute=open_shop)

default money = 20
default bought = []

label start:
    shop:
        "Rope" 5
        "Lamp" 12
    "You bought [bought[0]] and have [money] left."
    return
```

`catch_error` keeps on reading after a mistake, so all of them are told at
once.

With `block="script"` the lines under it are script. `next` gets them, and
gives back what comes next:

```renpy
python early:
    def read_chance(l):
        percent = l.require(l.simple_expression)
        l.require(":")
        return percent

    def maybe(percent, block):
        return block if renpy.random.random() * 100 < eval(percent) else None

    renpy.register_statement("chance", block="script", parse=read_chance, next=maybe)

default luck = 100

label start:
    chance luck:
        "You find a coin."
    "You go on."
    return
```

## More that can be given

| Value | What it is for |
|---|---|
| `lint` | Checks the statement when the scripts are saved. It tells mistakes with `renpy.error("...")` |
| `label` | Gives the name of a label the statement makes |
| `next` | Chooses what comes after the statement |
| `init`, `init_priority` | The statement runs while the game starts, not in the story |
| `execute_init` | Runs once while the game starts |
| `execute_default` | Runs when a new game starts and after a load |
| `post_execute` | Runs after the statement and its block |

`block` can be `False`, `True`, `"possible"`, `"script"` or
`"script-possible"`.

## In the Story panel

- The statement is coloured, offered while typing, and explained with the
  docstring of `parse` or `execute`. Lines of the docstring that start with
  the statement show how it is written.
- In a project you trust, `parse` reads the lines while you write, and a
  line it can not read is underlined with your own message.
- The panel uses your code as it was last saved.
