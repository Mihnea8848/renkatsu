# The story language

A story is made of script files, `.rks`, in the project's `Story` folder.
The language is Ren'Py's. All the files are read together, so a label in
one can be reached from another, and the folder can have folders of its
own.

This chapter is about telling the story. For the 3D scene behind it, see
[Characters and scenes](scenes.md).

## Lines

```renpy
define r = Character("Rin", color="#f08d00")

label start:
    "Nobody says this, it is told."
    r "Rin says this."
    r "She can use {b}bold{/b} and {i}italic{/i} words."
    r "This stops here.{w} And goes on after a click."
    r "One moment"
    extend "... done."
    return
```

- `define` gives a name to something that never changes, such as who
  speaks.
- A quotation mark inside a line is written `\"`, and a line break `\n`.
- Everything after `#` is a comment for yourself.
- The words in curly brackets are [text tags](reference/text.md).

The blocks under a line that ends in a colon are indented by four spaces.

## Labels

A label is a named place in the story. It starts at `label start`.

```renpy
label start:
    "Where to?"
    call greet("Aki")
    jump gate

label greet(who, words="Good morning"):
    "[words], [who]."
    return

label gate:
    "You wait by the gate."
    return
```

- `jump` goes to a label and does not come back.
- `call` goes there and comes back at `return`. It can give values.
- A label that begins with a dot, `label .later`, belongs to the label
  above it. Elsewhere it is called `gate.later`.
- When the end of a label is reached without `jump` or `return`, the story
  goes on with the next label in the file.
- `return` in the part the game began with ends the game and shows the
  main menu.

## Choices

```renpy
default has_key = False
default asked = set()

label start:
    menu:
        "The door is shut."

        "Use the key" if has_key:
            "It opens."

        "Look around":
            $ has_key = True
            "There is a key under the mat."
            jump start

        "Leave":
            "Another time."

    menu questions:
        set asked
        "What do you want to know?"

        "Who lives here?":
            "Rin does."
            jump questions

        "Nothing else.":
            pass
    return
```

- The line without a colon is said while the player chooses.
- A choice with `if` only shows when its condition is true.
- `set` remembers the choices made and leaves them out the next time.
- A menu with a name is a label too.

## The text box

The text box stays in sight while people talk, and goes for a new scene and
for a menu without a line of its own. `window hide` takes it away for longer,
and `window auto` lets it come back by itself:

```renpy
label start:
    "Look at that."
    window hide
    pause 2.0
    window auto
    "Snow, in April."
    return
```

`window show` keeps it there until `window hide`. All three take a
transition, as in `window hide dissolve`. To start a story another way, set
`define config.window = "hide"` or `"show"`.

## A page of text

A story can also be told over the whole screen, each line below the one
before. Characters made with `kind=nvl` do that, and `nvl_narrator` tells
what nobody says:

```renpy
define page = nvl_narrator
define rin = Character("Rin", kind=nvl)

label start:
    page "It had rained all night."
    rin "The bridge is gone. How do we get to school?"
    menu (nvl=True):
        "By boat":
            page "We found one behind the mill."
        "Not at all":
            page "Nobody said a word against it."
    nvl clear
    page "Years later I still think of that morning."
    return
```

`nvl clear` starts a new page. A page that grows longer than the screen
shows its end, and the mouse wheel moves it. `nvl show` and `nvl hide` take
a transition: `nvl hide dissolve`.

If the whole story is told like this, make it so for all lines and menus:

```renpy
define narrator = nvl_narrator
define menu = nvl_menu
```

## Variables

```renpy
default points = 0
default name = "Aki"

label start:
    $ points += 2
    "You have [points] points, [name]."
    if points > 3:
        "Well done."
    elif points > 0:
        "Not bad."
    else:
        "Next time."
    while points > 0:
        $ points -= 1
    "Now it is [points]."
    $ name = renpy.input("Your name?", default="Aki", length=12).strip() or "Aki"
    "Hello, [name]."
    return
```

- `default` gives a variable its value when a new game starts. What it
  holds is kept in saves. Use it for everything the story changes.
- `define` is for what never changes. It is not kept in saves.
- `$` runs a line of Python, and `python:` a block.
- Square brackets put a value into a line. `[[` writes a bracket itself.

What a variable with `persistent.` in front holds is kept over every game
and save, such as the endings the player has seen:

```renpy
label start:
    if persistent.good_ending:
        "You know how this ends."
    $ persistent.good_ending = True
    "The end."
    return
```

## Chance

Use `renpy.random` for random numbers. Python's own `random` gives another
number when the player goes back and forward again.

```renpy
label start:
    $ dice = renpy.random.randint(1, 6)
    "You throw a [dice]."
    return
```

## Labels the game looks for

| Label | When it runs |
|---|---|
| `start` | A new game |
| `splashscreen` | Once when the game opens, before the main menu |
| `before_main_menu` | Before the main menu shows, to set the scene behind it |
| `main_menu` | In place of the main menu |
| `after_load` | After a save was loaded, before the story goes on |

## See also

- [Statements](reference/statements.md), all of them
- [Python in a project](python.md), for more than a few lines of code
