# The game's interface

Everything a game shows over the scene is a screen: the text box, the
choices, the menus, and what you add. Screens are written in Ren'Py's
screen language.

## Choose a look

Edit, Project Settings, User Interface has four looks, round or boxed and
dark or light, the accent colour they use, and four looks each for the marks of
things to click and for the places of a [map](../places.md). For many games that is all there is to do.

## Change the built-in screens

Customise, on the same page, copies the files of the interface into the
`Story` folder:

- `gui.rks` holds colours, sizes and places. Start here.
- `screens.rks` holds the screens themselves.

Small changes do not need the copy. A value can be set in any script:

```renpy
define gui.accent_color = "#4f8ef7"
define gui.text_size = 36
```

A screen of your own with the same name takes the place of the built-in
one. These are the names: `say`, `nvl`, `choice`, `input`, `notify`,
`quick_menu`, `main_menu`, `game_menu`, `history`, `save`, `load`,
`preferences`, `confirm`, `pick` and `place_map`.

Sizes are in pixels of a screen of 1920 by 1080, and grow and shrink with
the player's.

## Your first screen

```renpy
default points = 0

screen score():
    frame:
        align (0.98, 0.02)
        padding (20, 12)
        text "Points: [points]"

label start:
    show screen score
    "The points show in the corner."
    $ points += 10
    "They change by themselves."
    hide screen score
    return
```

`show screen` leaves the screen there while the story goes on. `call
screen` waits until one of its buttons gives an answer:

```renpy
screen where_to():
    vbox:
        align (0.5, 0.5)
        spacing 12
        textbutton "The gate" action Return("gate")
        textbutton "The roof" action Return("roof")

label start:
    call screen where_to
    if _return == "roof":
        "It is windy up here."
    else:
        "Nobody is at the gate."
    return
```

## Placing things

- `vbox` puts things below each other, `hbox` side by side, `grid` in rows,
  and `frame` draws a box around one.
- `align (x, y)` places something in what holds it, from 0 to 1: `(0.5,
  0.5)` is the middle, `(1.0, 1.0)` the corner at the bottom right.
- `xpos` and `ypos` place it in pixels, `xsize` and `ysize` set its size.
- `spacing` is the room between things, `padding` that inside a box.

## Buttons

`action` says what a button does. A list does several things in turn:

```renpy
default volume_up = False

screen shop_menu(goods):
    modal True
    frame:
        align (0.5, 0.5)
        padding (32, 24)
        vbox:
            spacing 10
            for name, price in goods:
                textbutton "[name], [price]" action Return(name)
            textbutton "Louder" action ToggleVariable("volume_up")
            textbutton "Leave" action [Notify("Come again"), Return(None)]
```

All of them are in [Actions](reference/actions.md). To call a function of
yours, use `Function(name)`, without brackets after the name.

`modal True` keeps clicks away from what is behind the screen.

## Styles

A style sets how a kind of thing looks. Give a screen a `style_prefix`, and
its texts and buttons use the styles that begin with it:

```renpy
style note_frame is frame:
    background "#fff8e0"
    padding (28, 20)
    rounded 18
    shadow (0, 6, "#00000046")

style note_text:
    color "#40342a"
    size 30

screen note(words):
    style_prefix "note"
    frame:
        align (0.5, 0.3)
        text words

label start:
    show screen note("Back at five. Rin")
    "There is a note on the door."
    return
```

A property with `hover_` in front counts while the pointer is over a
button, such as `hover_background`. `selected_` and `insensitive_` work the
same way.

Renkatsu adds a few things to Ren'Py's: `rounded`, `border`,
`border_color` and `shadow` for a box, and `icon`, which shows one of the
built-in symbols.

## Fields and bars

```renpy
default hero = "Aki"
default courage = 3

screen hero_sheet():
    vbox:
        align (0.5, 0.5)
        spacing 16
        input value VariableInputValue("hero") length 12
        bar value VariableValue("courage", 10) xsize 300
        textbutton "Done" action Return()
```

## Remember

- A screen is worked out again whenever something changes. Its Python must
  only read the story, not change it. Change things in an `action`.
- Test with other sizes: the viewport's header sets the game's size, with a
  phone among them. `renpy.variant("small")` is true there.
- The player chooses buttons with the pointer, the arrow keys and Enter.
  Try your screens without the mouse too.

## See also

- [Screens](reference/screens.md), every part and property
- [Actions](reference/actions.md)
