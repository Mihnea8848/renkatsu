# The clock and the buttons

While the player can pick something, a game can show the time at the top left
of the screen, and buttons at the top right: the map, a bag, a diary. They are
gone while people talk.

## The time

A game with a clock shows it by itself:

```renpy
clock slots "Morning" "Noon" "Evening" "Night"

label start:
    pick:
        "Bench":
            clock advance
            "You sit there for a while."
    return
```

It has the time of day, the weekday and the day, and the hour if the clock has
hours. [The clock](coding/scenes.md#the-clock) tells how to set one up.

## Buttons

A button is one line, outside of any label:

```renpy
default new_items = True
default has_diary = False

map "town" "town.png"
place "Park" map "town" at (960, 540) icon "park" jump park

hud button "Map" map "town"
hud button "Bag" key "b" badge if new_items call open_bag
hud button "Diary" if has_diary call open_diary

label start:
    pick:
        "Bench":
            "It is still wet."
    return

label open_bag:
    $ new_items = False
    "An apple and a key."
    return

label open_diary:
    "Nothing happened today."
    return

label park:
    "The trees are in bloom."
    return
```

They stand in the order of their lines. Each does one thing:

| Written | What a click does |
|---|---|
| `map "town"` | Shows a map. Closing it goes back to what the player could pick |
| `call open_bag` | Runs a label. Its `return` goes back to what the player could pick |
| `jump ending` | Goes to a label and stays there |

The rest is up to you, in any order:

| Written | What it does |
|---|---|
| `icon "smartphone"` | Its icon, by name, or a picture file such as `"bag.png"` |
| `key "b"` | A key that does the same |
| `badge if new_items` | An exclamation mark at its corner while this is true, or an icon, as in `badge "love" if ...` |
| `if has_diary` | The button is only there while this is true |

A button called after an icon, such as Bag or Diary, has that icon without
naming it. [A map with places](places.md#what-a-place-can-have) lists them all.

## Let time pass

A button can move the clock on:

```renpy
clock slots "Morning" "Noon" "Evening" "Night"
hud button "Wait" call wait

label start:
    pick:
        "Bench":
            "It is still wet."
    return

label wait:
    clock advance
    return
```

## Hide them for a scene

```renpy
label start:
    hud hide
    "The lights go out."
    hud show
    "They are back."
    return
```

They stay hidden until `hud show`, over every `pick` and every map.

## Choose how they look

Edit, Project Settings, User Interface, Clock and buttons has a switch for the
time and one size for everything.

They are there to start with. The screen is called `pick_hud`, and a project
can draw its own. `buttons` has the ones that show now, each with its `caption`,
`icon` or `picture`, `badge`, `key` and `action`:

```renpy
clock slots "Morning" "Evening"
hud button "Bag" call open_bag

screen pick_hud(buttons):
    hbox:
        align (0.5, 0.0)
        spacing 40
        text "[renkatsu.clock.time], day [renkatsu.clock.day]"
        for b in buttons:
            textbutton b.caption action b.action

label start:
    pick:
        "Bench":
            "It is still wet."
    return

label open_bag:
    "An apple and a key."
    return
```

## See also

- [A map with places](places.md)
- [Times of day](times-of-day.md)
- [`hud button`](coding/reference/statements.md#hud-button) in the reference
