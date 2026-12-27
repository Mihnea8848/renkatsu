# A map with places

A game can have a map: a picture with the places the player can go to. A
click on one goes on with its part of the story. Places can be closed, have a
badge when there is something to do, and show who is there.

## Your first map

1. Put a picture for the map into `Story/images`, best with 1920 by 1080
   pixels. Renkatsu has none of its own.
2. Name the map and its places at the top of a script, outside any label.
3. Open it with `map open`.

```renpy
map "town" "town.png"
place "School" map "town" icon "school" jump school
place "Café" map "town" icon "cafe" jump cafe

label start:
    "Where to?"
    map open "town"

label school:
    "The gate is still open."
    return

label cafe:
    "It smells of coffee."
    return
```

The story goes to the label behind `jump`. To come back to the map, write
`map open "town"` at the end of that part.

As long as no place has a position, the map shows them in rows. That is also
a look to keep, for a game without a picture of its town: `map "town"` alone
is enough then.

## Put the places on the picture

1. Play the game in the viewport until the map shows.
2. Press **Move places**, the button with four arrows over the viewport. Places
   without a position wait at the foot of the picture.
3. Drag each to where it belongs. Its position is written into its line, as
   `at (520, 230)`.

Ctrl+Z takes a move back, and Escape or the button ends moving. The position
can be typed as well; the map that shows follows it. It is the middle of the
place, in pixels of a screen of 1920 by 1080. Save the script to keep it.

A place whose position is worked out by code cannot be dragged.

## What a place can have

| Option | What it does |
|---|---|
| `at (x, y)` | Its position on the picture |
| `icon "school"` | One of 40 icons, which are listed below, or a picture file |
| `color "#3f78c9"` | Its colour. Without one, each place gets another |
| `zoom 1.5` | Its size next to the others |
| `jump school` | The label it leads to |
| `if found_lake` | Closed until this is true, with a padlock and `?????` |
| `locked "The lake"` | What a closed place shows in place of `?????` |
| `hidden if raining` | Not on the map while this is true |
| `badge if not met` | An exclamation mark at its corner, or an icon, as in `badge "love"` |
| `refuse "It is closed." if late` | A line that is said when it is picked. Then the map shows again |

They can be in any order, on one line. The conditions are looked at each time the map
opens:

```renpy
define a = Character("Aki")
default met = False
default found_lake = False

clock slots "Morning" "Night"

map "town" "town.png"
place "Market" map "town" at (960, 280) icon "shop" badge if not met jump market
place "Lake" map "town" at (1500, 560) icon "beach" jump lake if found_lake
place "Library" map "town" at (1400, 250) icon "library" jump library refuse a "Not at night." if daytime == 1

label start:
    map open "town" noclose

label market:
    $ met = True
    "There are apples today."
    return

label lake:
    "The water is still."
    return

label library:
    "It is quiet in here."
    return
```

The icons are `home`, `school`, `shop`, `park`, `forest`, `mountains`,
`beach`, `pool`, `gym`, `library`, `cafe`, `food`, `bed`, `bath`,
`infirmary`, `church`, `train`, `bus`, `city`, `shrine`, `quest`, `ask`,
`done`, `talk`, `love`, `present`, `round-star`, `fight`, `sleep`, `wait`,
`map`, `bag`, `quests`, `smartphone`, `diary`, `money`, `people`, `photos`,
`keys` and `padlock`. They come from [Game-icons.net](https://game-icons.net)
under CC BY 3.0, which asks to name their authors. `renkatsu.credits` has that
text for the credits of a game.

## Where the player is

A place that was picked is where the player is from then on, and the map
marks it. When the story goes somewhere without the map, tell it:

```renpy
place "Kitchen" jump kitchen

label kitchen:
    place here "Kitchen"
    "Something smells good."
    return
```

Closing the map goes back to that place, to the start of its label. With
`noclose` the player has to pick one. A place that is on no map, like this
one, still counts as where the player is.

A character shows on the map at the place where its `clock schedule` has it at
that time. [The clock](coding/scenes.md#the-clock) tells more.

## A picture for each time of day

A value in brackets counts when the map opens:

```renpy
clock slots "Morning" "Evening"
map "town" "town_[renkatsu.clock.time].png"
```

This shows `town_Morning.png` or `town_Evening.png`.

## A map behind a map

A place can lead straight to another map, such as a building with its rooms.
Closing the second goes back to the first:

```renpy
map "town"
map "school"
place "School" map "town" icon "school" jump school
place "Classroom" map "school" icon "diary" jump classroom

label start:
    map open "town"
    "Maybe later."
    return

label school:
    map open "school"
    return

label classroom:
    "The seats are empty."
    return
```

## Choose a look

Edit, Project Settings, User Interface, Map has four looks for the places,
and one size for all of them.

They are there to start with. The map is a screen like any other, so a
project can draw its own.

## A map of your own design

A screen with the name `place_map` takes the place of the built-in one. This
one is a list at the left, and dots on the picture:

```renpy
map "town" "town.png"
place "School" map "town" at (820, 230) badge jump school
place "Lake" map "town" at (1500, 560) jump school

screen place_map(name, picture, items, close):
    default over = None

    add Solid("#e9dcc0")
    if picture:
        add Transform(picture, fit="cover")

    frame:
        xysize (420, 1080)
        background "#f6eedb"
        padding (40, 48)
        vbox:
            spacing 12
            for i in items:
                textbutton i.caption:
                    action i.action
                    hovered SetScreenVariable("over", i)
                    unhovered SetScreenVariable("over", None)
                    text_color "#4a3524"

    for i in items:
        if i.at:
            button:
                pos i.at
                anchor (0.5, 0.5)
                xysize (54, 54)
                rounded 27
                background ("#b8322a" if i.badge else "#4a3524")
                border (8 if i is over else 3)
                border_color "#ffffff"
                action i.action

    if close:
        textbutton "Back" action close.action align (0.97, 0.04)

label start:
    map open "town"
    "Maybe later."
    return

label school:
    "Here we are."
    return
```

The screen gets the map's `name`, its `picture` or None, the places as
`items`, and `close`, which is None when the player has to pick one. Each
place has

| Value | What it is |
|---|---|
| `name`, `caption` | Its name, and what to write: `?????` for one that is closed |
| `action` | What picks it, or None while it is closed |
| `at` | Its position, or None on a map in rows |
| `zoom` | Its size next to the others |
| `icon`, `picture` | The name of its icon or its picture file. One or both are None |
| `color` | Its colour |
| `badge`, `badge_picture` | The same two for its badge |
| `here` | Whether the player is there |
| `open` | Whether it can be picked |
| `people` | The tags of the characters there. `renkatsu.portrait(tag)` is a picture of one |

Give `pos` the value `i.at` as it is, and Move places works with this screen
too. To change only a little, Customise on the settings page copies the
built-in screen into the `Story` folder.

## Good to know

- Saves and going back in the story keep where the player is.
- While the picture of a map is missing, the studio shows a white screen that
  names the file. A finished game leaves that out.
- `renkatsu.here()`, `renkatsu.place_here(name)` and `renkatsu.map_open(name)`
  do the same from Python.

## See also

- [The clock and the buttons](clock-and-buttons.md), with a button that opens a map
- [Characters and scenes](coding/scenes.md), with the clock and who is where
- [The game's interface](coding/interface.md)
- [`map`, `place`](coding/reference/statements.md#map) and
  [`map open`](coding/reference/statements.md#map-open)
