<!-- Made from crates/rk-script/src/reference.txt by its test docs.rs. Change it there. -->

# Screens

What a `screen` can hold, and the properties of its parts. The Story panel shows the same texts while you write.

## Parts

### `text`

```text
text "words"
```

Shows a text.

- `size`: The size of the letters.
- `color`: The colour of the letters, as "#ffffff".
- `slow`: Shows it letter by letter.

```renpy
screen a():
    text "Points: [points]" size 32
```

### `textbutton`

```text
textbutton "words" action what
```

A button with a text on it.

- `action`: What a click does, such as Jump("gate") or Return("yes").
- `hovered`: What happens when the pointer comes over it.
- `selected`: Shows it as the chosen one when true.
- `sensitive`: It takes clicks when true.

```renpy
screen a():
    textbutton "Leave" action Jump("gate")
```

### `button`

```text
button:
```

A button that holds what is under it.

- `action`: What a click does, such as Jump("gate").
- `selected`: Shows it as the chosen one when true.
- `sensitive`: It takes clicks when true.

```renpy
screen a():
    button:
        action Return(True)
        text "Yes"
```

### `imagebutton`

```text
imagebutton auto "file_%s.png" action what
```

A button made of pictures.

- `auto`: The pictures' name, with %s where idle, hover and the other states go.
- `idle`: The picture while the pointer is elsewhere.
- `hover`: The picture under the pointer.
- `action`: What a click does.

```renpy
screen a():
    imagebutton auto "images/bell_%s.png" action Return("bell")
```

### `frame`, `window`

```text
frame:
```

A box with a background around what is under it.

- `background`: A colour as "#000a", or a picture.
- `padding`: The room inside the edge, in pixels.
- `rounded`: How round the corners are, in pixels.
- `border`: How thick the line along the edge is.
- `border_color`: The colour of that line.
- `shadow`: Its distance to the side and down, its colour, and how soft it is, in pixels.

```renpy
screen a():
    frame:
        padding (20, 12)
        text "Hello"
```

### `vbox`

```text
vbox:
```

Puts what is under it one below the other.

- `spacing`: The room between, in pixels.

```renpy
screen a():
    vbox:
        spacing 8
        text "One"
        text "Two"
```

### `hbox`

```text
hbox:
```

Puts what is under it side by side.

- `spacing`: The room between, in pixels.
- `box_wrap`: Goes on in a new row where it does not fit.

```renpy
screen a():
    hbox:
        spacing 8
        text "One"
        text "Two"
```

### `fixed`

```text
fixed:
```

Lays what is under it on top of each other, each at its own place.

### `grid`

```text
grid columns rows:
```

Puts what is under it in columns and rows.

- `spacing`: The room between, in pixels.

```renpy
screen a():
    grid 2 1:
        text "One"
        text "Two"
```

### `side`

```text
side "places":
```

Puts things along the edges: c is the middle, t the top, b the bottom, l the left and r the right.

### `null`

```text
null height number
```

Leaves room between things.

- `width`: In pixels.
- `height`: In pixels.

### `label`

```text
label "words"
```

A heading.

### `add`, `image`

```text
add "picture"
```

Shows a picture.

```renpy
screen a():
    add "images/logo.png" xalign 0.5
```

### `bar`, `vbar`

```text
bar value what
```

A bar that shows a value, or that the player drags. A vbar stands up.

- `value`: What it shows, such as VariableValue("points", 10).
- `range`: The value it is full at.
- `changed`: What is called when the player moves it.

```renpy
screen a():
    bar value VariableValue("points", 10) xsize 300
```

### `input`

```text
input default "words" value where
```

A field the player types in.

- `value`: Where what is typed goes, such as VariableInputValue("name").
- `length`: The most letters it takes.
- `allow`: The only letters it takes.

```renpy
screen a():
    input value VariableInputValue("name") length 12
```

### `viewport`

```text
viewport:
```

A window onto something larger, which scrolls.

- `scrollbars`: "vertical", "horizontal" or "both".
- `mousewheel`: The wheel scrolls it.
- `draggable`: Dragging scrolls it.

```renpy
screen a():
    viewport:
        scrollbars "vertical"
        mousewheel True
        text "A long text"
```

### `vpgrid`

```text
vpgrid:
```

A grid that scrolls.

- `cols`: The number of columns.
- `rows`: The number of rows.
- `spacing`: The room between, in pixels.

### `key`

```text
key "name" action what
```

Does something when a key is pressed.

- `action`: What the key does.

```renpy
screen a():
    key "K_m" action ShowMenu("load")
```

### `timer`

```text
timer seconds action what
```

Does something after a time.

- `action`: What happens then.
- `repeat`: Does it again and again.

```renpy
screen a():
    timer 3.0 action Return(None)
```

### `on`

```text
on "show" action what
```

Does something when the screen shows or goes.

- `action`: What happens then.

### `imagemap`, `hotspot`, `hotbar`

```text
imagemap:
```

A picture with parts to click.

- `ground`: The picture.
- `hover`: The picture whose part shows under the pointer.
- `hotspot`: A part to click: its place, its size and an action. In a pick screen, `hotspot i` lies over the thing i stands for, and what is in it is placed from there.
- `highlight`: The colour of the line around that thing while the pointer is on it.
- `idle_highlight`: That of the line before.
- `highlight_fill`: The colour laid over the thing under the pointer.
- `idle_highlight_fill`: That before.
- `highlight_edge`: The colour of a thin line around the other.
- `highlight_behind`: What shows of it where something else stands in front: "hidden" for nothing, "fainter" or "visible".

### `use`

```text
use screen(arguments)
```

Shows another screen inside this one.

```renpy
screen title(words):
    label words
screen a():
    use title("Shop")
```

### `transclude`

```text
transclude
```

Where the block given to use goes.

### `has`

```text
has vbox
```

Puts everything after it into one box.

```renpy
screen a():
    frame:
        has vbox
        text "One"
        text "Two"
```

### `for`

```text
for name in list:
```

Shows what is under it once for each thing in a list.

```renpy
screen a():
    vbox:
        for word in ["One", "Two"]:
            text word
```

### `if`, `showif`

```text
if condition:
```

Shows what is under it when the condition is true.

- `elif`: Another condition, tried when those above were not true.
- `else`: Shows when no condition was true.

```renpy
screen a():
    if points > 3:
        text "Well done"
```

### `elif`, `else`

```text
elif condition:
```

Another way for the if above, shown when the conditions before it were not true.

### `default`

```text
default name = value
```

A variable of the screen, with its first value.

```renpy
screen a():
    default page = 1
    textbutton "Next" action SetScreenVariable("page", page + 1)
```

### `python`, `$`

```text
$ code
```

Runs Python each time the screen is drawn. It must not change the story.

### `continue`, `break`

```text
continue or break
```

Goes on with the next thing of a for, or ends it.

### `tag`

```text
tag name
```

Screens with the same tag replace each other.

### `transform`

```text
transform:
```

Places, sizes or turns what is under it.

### `drag`, `draggroup`, `mousearea`

Also `nearrect`, `dismiss`, `areapicker`.

```text
drag:
```

Parts for dragging, for areas under the pointer, and for things that open beside others.

### `icon`

```text
icon "name"
```

One of the built-in symbols. With -fill after its name it is filled, as "heart-fill". The icons for places are home, school, shop, park, forest, mountains, beach, pool, gym, library, cafe, food, bed, bath, infirmary, church, train, bus, city, shrine. The others from the same set are quest, ask, done, talk, love, present, round-star, fight, sleep, wait, map, bag, quests, smartphone, diary, money, people, photos, keys, padlock. A game that shows those names their makers, as renkatsu.credits does. A picture in Story/images/icons takes the place of the icon with its name.

- `size`: In pixels.
- `color`: As "#ffffff".

## Properties

### `action`

```text
action what
```

What a click does: Jump, Return, SetVariable, Show and others, or a list of them.

### `align`, `xalign`, `yalign`

```text
align (x, y)
```

The place in what holds it, from 0 to 1: 0.5 is the middle, 1.0 the right or the bottom.

### `pos`, `xpos`, `ypos`

```text
pos (x, y)
```

The place in pixels, or a share of the room when written with a point, as 0.5.

### `anchor`, `xanchor`, `yanchor`

```text
anchor (x, y)
```

The part of the thing that goes to its place: 0.5 is its middle.

### `offset`, `xoffset`, `yoffset`

```text
offset (x, y)
```

Moves it by pixels from its place.

### `xysize`, `xsize`, `ysize`

```text
xysize (width, height)
```

Its size in pixels.

### `xmaximum`, `ymaximum`, `maximum`

Also `xminimum`, `yminimum`, `minimum`.

```text
xmaximum number
```

The most or the least room it takes, in pixels.

### `xfill`, `yfill`

```text
xfill True
```

Takes all the room there is.

### `area`

```text
area (x, y, width, height)
```

Its place and its size together.

### `size`

```text
size number
```

The size of the letters, in pixels of a 1920 by 1080 screen.

### `color`

```text
color "#rrggbb"
```

The colour of the letters.

### `font`

```text
font "file"
```

A font file in the Story folder.

### `bold`, `italic`, `underline`

Also `strikethrough`.

```text
bold True
```

How the letters are drawn.

### `outlines`

```text
outlines [(width, "#color", x, y)]
```

Lines around the letters.

### `text_align`, `textalign`

```text
text_align 0.5
```

Where lines of a text begin: 0 is left, 0.5 the middle and 1 the right.

### `background`, `foreground`

```text
background "#000a"
```

A colour, a picture or a Frame behind it, or over it.

### `padding`, `xpadding`, `ypadding`

Also `left_padding`, `right_padding`, `top_padding`, `bottom_padding`.

```text
padding (left and right, top and bottom)
```

The room between the edge and what is inside.

### `margin`, `xmargin`, `ymargin`

Also `left_margin`, `right_margin`, `top_margin`, `bottom_margin`.

```text
margin (left and right, top and bottom)
```

The room outside the edge.

### `rounded`

```text
rounded number
```

How round the corners are, in pixels.

### `border`, `border_color`, `shadow`

```text
border number
```

A line along the edge, its colour, and a shadow. These are Renkatsu's own.

### `hover_zoom`

```text
hover_zoom 1.1
```

How large a button gets under the pointer. This is Renkatsu's own.

### `spacing`

```text
spacing number
```

The room between things, in pixels.

### `style`, `style_prefix`

```text
style "name"
```

The style it looks like. A prefix is put before the names of the styles of all that is inside.

### `tooltip`

```text
tooltip "words"
```

What GetTooltip() gives while the pointer is on it.

### `at`

```text
at transform
```

Placed and sized by a transform.

### `id`

```text
id "name"
```

A name for it, which the say, choice and input screens need.

### `zoom`, `xzoom`, `yzoom`

```text
zoom number
```

Its size: 1.0 is as made, 2.0 twice as large.

### `alpha`

```text
alpha number
```

How solid it is: 0.0 cannot be seen, 1.0 hides what is behind.

### `rotate`

```text
rotate degrees
```

Turns it.

### `xcenter`, `ycenter`, `xycenter`

```text
xcenter number
```

Where its middle goes. For a transform.

### `blur`

```text
blur number
```

How soft it is, in pixels. For a transform.

### `matrixcolor`

```text
matrixcolor TintMatrix("#6070c0")
```

Changes its colours: TintMatrix, SaturationMatrix, BrightnessMatrix and others. For a transform.

### `additive`

```text
additive number
```

1.0 adds its light to what is behind, as for fire or a glow. For a transform.

### `crop`

```text
crop (x, y, width, height)
```

The part of the picture that shows. For a transform.

### `fit`

```text
fit "cover"
```

How it fills xysize: "contain" shows all of it, "cover" leaves no room, "fill" stretches it. For a transform.

### `xtile`, `ytile`

```text
xtile number
```

How often it repeats beside itself. For a transform.

### `xpan`, `ypan`

```text
xpan degrees
```

Turns a picture that goes all around, from -180 to 180. For a transform.

### `around`, `angle`, `radius`

```text
around (0.5, 0.5) angle 90 radius 200
```

A place on a circle: its middle, the angle and how far from the middle. For a transform.

### `subpixel`

```text
subpixel True
```

Slow movement goes smoothly between pixels. For a transform.

### `modal`

```text
modal True
```

What is behind it takes no clicks.

### `zorder`

```text
zorder number
```

What is in front: higher numbers are.

### `value`

```text
value what
```

What a bar shows or an input fills, such as VariableValue("points", 10).

### `selected`, `sensitive`

```text
sensitive condition
```

Whether a button shows as chosen, and whether it takes clicks.

### `hovered`, `unhovered`

```text
hovered action
```

What happens when the pointer comes, or goes.

### `hover_sound`, `activate_sound`

```text
hover_sound "file"
```

The sound of a button when the pointer comes to it, or when it is used. In a style it is that of every button.

```renpy
style button:
    activate_sound "Sounds/click.ogg"
```

### `scrollbars`, `mousewheel`, `draggable`

```text
scrollbars "vertical"
```

How a viewport scrolls.

### `idle`, `hover`, `insensitive`

Also `auto`.

```text
auto "file_%s.png"
```

The pictures of a button in each of its states.
