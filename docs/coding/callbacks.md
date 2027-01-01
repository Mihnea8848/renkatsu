# What happens in the game

The game can call functions of yours when something happens: a scene
opens, a line is said, a save is made. So a thing that is always done does
not have to be written at every place it is needed.

Each of these is a list in `config`. Add your function to it with
`define`, without brackets after its name:

```renpy
init python:
    def reached(name, abnormal):
        store.visited.add(name)

default visited = set()
define config.label_callbacks += [reached]

label start:
    "It begins."
    jump gate

label gate:
    "You have seen [len(visited)] places."
    return
```

What such a function changes in the story goes back with the player and is
kept in saves, like any other change.

## When they are called

| In `config` | When | It is given |
|---|---|---|
| `start_callbacks` | The game starts, before the splash screen and the main menu | |
| `after_default_callbacks` | The `default` variables have their values, in a new game and after a load | |
| `after_load_callbacks` | A save was loaded, before the story goes on | |
| `before_load_callbacks` | A save is about to be loaded | |
| `save_callbacks` | The game was saved | the slot |
| `save_json_callbacks` | A save is made, to add to what it tells of itself | a dict |
| `label_callbacks` | The story reaches a label | its name, and whether it was jumped to or called |
| `scene_callbacks` | A scene opens | the layer |
| `statement_callbacks` | Before each statement | its kind, such as `"say"` |
| `python_callbacks` | After each line or block of Python | |
| `start_interact_callbacks` | The game is about to wait for the player | |
| `interact_callbacks` | The game waits, and again when a button changed something | |
| `all_character_callbacks` | A line appears, see below | |
| `history_callbacks` | A line is added to the history | the line |
| `quit_callbacks` | The player quits | |

When a scene opens, `renkatsu.current_scene()` tells which:

```renpy
init python:
    def opened(layer):
        store.scenes_seen += 1
        if renkatsu.current_scene() == "school yard":
            renkatsu.map_time("evening")

default scenes_seen = 0
define config.scene_callbacks += [opened]
```

## How a line appears

A function in `config.all_character_callbacks` is told about every line,
and one given to a `Character` about that character's lines only. It is
called several times for each line:

| `event` | When |
|---|---|
| `"begin"` | Before anything shows |
| `"show"` | A part of the line starts to appear |
| `"show_done"` | It shows, and its letters appear one by one |
| `"slow_done"` | The last letter of the part is there |
| `"end"` | The player went on |

```renpy
init python:
    def typing(event, interact=True, **kwargs):
        if not interact:
            return
        if event == "show":
            store.speaking = True
        elif event in ("slow_done", "end"):
            store.speaking = False

default speaking = False
define r = Character("Rin", callback=typing)

screen speaking_mark():
    if speaking:
        text "..." align (0.5, 0.05)

label start:
    show screen speaking_mark
    r "The dots above are there until this line is."
    return
```

Always take `**kwargs` as well. The game gives more than most functions
need: `what`, the words; `start` and `end`, which letters this part goes
from and to; and `last_segment`. A `{w}` or `{p}` parts a line.

## Changing what is said

These hold one function instead of a list, and use what it gives back:

- `config.say_menu_text_filter` gets each line and choice of the script and
  gives the words to show.
- `config.say_arguments_callback` gets the character and the arguments of a
  line, and gives the arguments back.
- `config.menu_arguments_callback` does the same for a menu.
- `config.with_callback` gets the transition of a `with` and the one of the
  statement it belongs to, and gives the transition to show.

```renpy
define config.say_menu_text_filter = lambda text: text.replace("--", "...")

label start:
    "Wait -- what?"
    return
```

## Not yet

`periodic_callbacks`, `say_sustain_callbacks` and the others for timers can
be set, but nothing calls them yet.
The Console says so when the game starts.
