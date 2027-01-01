# Characters and scenes

A story plays in the 3D scenes of the project. It uses the names you gave
things in the studio: scenes, cameras, lights, doors, items, flags and
Timeline markers. The Story panel offers these names while you type, and
marks one that the project does not have.

## Opening a scene

`scene` takes the file's name in small letters, with spaces between its
words: `Scenes/School Yard.rkscene` is `scene school yard`. A story starts
in the project's own first scene.

A picture's name works too: see [Pictures and movement](pictures.md).

`scene` without a name only takes away the characters and pictures that
were shown.

## Actors

An `actor` block gives a character of the project a name, and names the
looks the story can ask for:

```renpy
define r = Character("Rin", image="rin")

actor rin:
    card "Characters/Rin.png"
    expression happy = face(eyes=3, mouth=1)
    expression shy = face(eyes=3, mouth=6, blush=0.8)
    outfit uniform = 0
    outfit sport = 2
    pose sit = "Sit"
```

- `card` is the character's file in the project.
- `expression` names a face. The numbers are those of the Expression
  controls in the studio.
- `outfit` names one of the card's outfits, counted from 0.
- `pose` names a pose of the project.

Then the story shows and changes the character:

| Statement | What it does |
|---|---|
| `show rin` | Shows Rin, as the card has her |
| `show rin happy` | Changes the face, and leaves the rest |
| `show rin sport sit` | Changes the outfit and the pose |
| `show rin -happy` | Takes a look away again |
| `show rin at spot("Door")` | Places her at a flag or an object of the scene |
| `hide rin` | Takes her away |

If the scene already holds a character with the actor's name, the story
uses that one, where it stands. Otherwise `show` adds the character from
its card.

With `image="rin"` in the `Character`, a look can stand in the line that
is said: `r shy "Do I look all right?"`.

## Changing one thing

| Statement | What it does |
|---|---|
| `clothes rin top off` | Puts a piece of clothing on, half on or off |
| `pose rin "Sit" blend 0.3` | Goes into a pose of the project, here over 0.3 seconds |
| `animate rin "Wave" loop` | Plays an animation of the project |
| `animate rin stop` | Ends it |
| `face rin eyes 3 blush 0.5` | Changes single values of the face |
| `look rin at camera` | Turns the eyes and the neck to the camera or to another actor |
| `look rin away` | Ends that |

## The scene around them

| Statement | What it does |
|---|---|
| `shot "Front"` | Shows the scene from one of its cameras |
| `shot "Close up" move 1.5 ease` | Moves there in 1.5 seconds, softly |
| `shot free` | Lets the player turn the view, until `shot lock` |
| `light "Lamp" intensity 0.5 over 1.0` | Changes a light over a second |
| `light group "Hall" off` | Changes a group of lights |
| `door "Hall door" open` | Opens or closes a door of the map |
| `prop "Vase" hide` | Shows, hides or moves an item or a piece of the map |
| `prop "Vase" move spot("Table") over 1.0` | Moves it to a place of the scene |
| `map time evening` | Changes the light of the map |
| `daytime "Dusk" over 2.0` | Shows a [time of day](../times-of-day.md) until `daytime off` |
| `weather "Rain" over 2.0` | Shows a weather over the time of day until `weather off` |
| `event "Blackout"` | Shows an event over both until `event off` |

## Things to click

`pick` waits until the player clicks on something: a character, a hotspot of
the scene, or a part of a 2D picture. The lines under it run.

```renpy
label yard:
    scene courtyard
    show hana
    pick:
        hana:
            h "Hello."
        "Bench" caption "Sit down" mark use:
            "It is warm from the sun."
        "Main building":
            jump hallway
    jump yard
```

Add, Hotspot puts a hotspot in the scene. Its caption, its mark and its
colour are in Properties, so the script only needs its name. Things to click
can be reached with the arrow keys and Enter too. The marks of
things that are out of sight wait at the foot of the screen.

Marks, in Edit, Project Settings, User Interface, has four looks for them:
round stickers, speech bubbles, slanted tags and comic captions. Their colour
is

- for a character, that of the name: `Character("Hana", color="#e0559a")`,
- for a hotspot, its own, where Properties gives it one,
- for anything else, the project's accent.

Text and icons turn white or black by what shows better on that colour.

What can be clicked is highlighted in its own shape, and lighter under the
pointer. Project Settings, User Interface has two looks for it: Sticker is a
white line around it, Veil is light over it. Behind things tells what shows
where something else stands in front: Hidden, Fainter or Visible.

Furniture is found by itself: a hotspot's box highlights what is mostly in it,
so a box a little larger than a shelf takes the shelf with its books. A box
on a part of something, such as a door that is one with its wall, takes that
part.

Things are highlighted always and characters only under the pointer. Project
Settings changes that for the whole game, Properties for one hotspot, and the
script for one line:

```renpy
label corridor:
    pick:
        "Notice board" highlight never:
            "The trip is on Friday."
        "Window" highlight always:
            "It rains."
```

The colours are `gui.highlight_color` and `gui.highlight_edge_color` for the
line, and `gui.highlight_fill` and `gui.highlight_idle_fill` for the light
under the pointer and before. A screen named `pick` takes the place of the built-in one.

## The clock

A game can have times of day and days that go by. `clock slots` names the
times once, outside any label. There can be any number of them, with any
names. The other statements move the clock:

```renpy
clock slots "Morning" "Noon" "Evening" "Night"

label home:
    scene bedroom
    "It is [renkatsu.clock.time], [weekday]."
    menu:
        "Read a book":
            clock advance
        "Go to bed":
            clock next day
    jump home
```

| Statement | What it does |
|---|---|
| `clock advance` | The next time. After the last one comes the next day |
| `clock advance 2` | Two times on |
| `clock set "Night"` | Goes to a time of the same day |
| `clock set "Morning" day 3` | Goes to a time of another day |
| `clock next day` | The first time of the next day |

The map takes the light of the time: that of the evening or the night where
the name has the word in it, else that of the day. Other names can say it:

```renpy
clock slots:
    "Dawn" evening
    "Work"
    "Late" night
```

`map time` still changes the light alone, until the clock moves or another
scene opens.

Each time can also have its own fog, colours, lights and sound, and the game
fades from one to the next. [Times of day](../times-of-day.md) is the guide to
setting them in the studio.

The story has the time in three variables: `daytime` counts the times from 0,
`day` counts the days from 1, and `weekday` is the day's name. So
`if daytime == 0:` is true in the first time of each day. `clock days` names
the days other than Monday to Sunday, and `clock variables` chooses other
variables.

### Hours and minutes

Give each time the hour it starts at, and the clock counts hours and minutes
too:

```renpy
clock slots:
    "Dawn" from 5:00 evening
    "Work" from 8:30
    "Red moon" from 22:00 night

label office:
    "It is [renkatsu.clock.text], [renkatsu.clock.time]."
    clock advance 45 minutes
    clock advance 1:30
    clock set 17:15
    "Now it is [renkatsu.clock.text]."
```

The last time goes on past midnight, until the first one of the next day.
`clock advance` without hours or minutes still goes to the start of the next
time, and `clock next day` to the next morning.

The story has the hour in `hour` and `minute`, so `if hour >= 18:` works.
`clock hours 30` makes a day of 30 hours. A game that only needs hours, and
no names, writes `clock hours 24` alone. Its times are then Day, Evening and
Night.

### When the clock moves

If there is a label `on_clock`, it is called each time the clock moved, and
goes back with `return`.

## Who is where

`clock schedule` tells where a character is at which time:

```renpy
clock slots "Morning" "Noon" "Evening" "Night"
default moved_in = False

actor hana:
    card "Characters/Hana.png"

clock schedule hana:
    "Morning" "Beach" on "Saturday" "Sunday"
    "Morning" "Courtyard" at spot("Bench")
    "Night" "Bedroom" if moved_in
    any "Library"

label courtyard:
    scene courtyard
    if renkatsu.where("hana") == "Courtyard":
        show hana
        "Hana sits on the bench."
    else:
        "Nobody is here."
```

The first line that fits counts, so what is special goes above what is usual.
With hours, a line can also be for some of them:

```renpy
clock hours 24

actor rin:
    card "Characters/Rin.png"

clock schedule rin:
    8:30 to 12:00 "Classroom" on "Monday" "Tuesday"
    22:00 to 6:00 "Bar" on "Friday"
```

Hours that go past midnight belong to the day they began on: at 2:00 on
Saturday, Rin is still at the bar.

A place is the name of a scene, or any other name. In the scene of that
place, `show hana` puts the character at the spot that the line names.

From Python, `renkatsu.where("hana", "Night", day=3)` asks about another time,
`renkatsu.who("Courtyard")` lists all who are at a place, and
`renkatsu.locate("hana", "Kitchen")` puts someone at a place until the next
time of day. An hour is written `"13:30"` there.

The place can also be one of a map that the player opens. [A map with
places](../places.md) is the guide to those.

## Transitions

`with` shows what changed with a transition, and waits until it is over:

```renpy
define slow = Dissolve(2.0)

label start:
    "It gets late."
    with fade
    "Morning." with dissolve
    with slow
    $ renpy.transition(slow, "master")
    "The scene still changes behind this line."
    return
```

It goes after `scene`, `show`, `hide`, `show screen` and a line too, as in
`scene school yard with dissolve`. The names are Ren'Py's: `dissolve`, `fade`,
`pixellate`, `blinds`, `squares`, `wipeleft`, `slideleft`, `pushleft`,
`irisout`, `vpunch` and more, which the editor lists after `with`. `Dissolve`,
`Fade` and the others with a capital letter make one of its own length.

- `with None` ends a group of changes: the next transition starts from there.
- `renpy.transition` does not wait. With `"master"` it changes the scene and
  leaves the screens as they are.
- While a new scene loads the old picture stays.
- The menus have theirs in `gui.rks`, such as `config.enter_transition`.

## The Timeline

Set markers on the scene's Timeline in the studio, and play the part
between two of them:

| Statement | What it does |
|---|---|
| `timeline play "enter" to "greet"` | Plays that part while the story goes on |
| `timeline play "enter" wait` | The story waits for the end. A click goes there at once |
| `timeline loop "idle"` | Plays a part again and again |
| `timeline wait` | Waits for what plays |
| `timeline seek "after"` | Goes to a marker at once |
| `timeline stop` | Stops, and leaves everything as it is |
| `timeline stop rest` | Stops, and puts everything back as the scene was made |

Without `to`, a part ends at the next marker.

## From Python

Each of these statements has a function in `renkatsu`, for scripts that
work out what to do. They take the same values:

| Statement | Python |
|---|---|
| `scene school yard` | `renkatsu.scene("school yard")` |
| `show rin happy at spot("Door")` | `renkatsu.actor("rin").show("happy", at=spot("Door"))` |
| `pose rin "Sit" blend 0.3` | `renkatsu.actor("rin").pose("Sit", blend=0.3)` |
| `shot "Front" move 1.5` | `renkatsu.shot("Front", move=1.5)` |
| `light "Lamp" off` | `renkatsu.light("Lamp").off()` |
| `door "Hall door" open` | `renkatsu.door("Hall door").open()` |
| `prop "Vase" hide` | `renkatsu.prop("Vase").hide()` |
| `map time evening` | `renkatsu.map_time("evening")` |
| `daytime "Dusk" over 2.0` | `renkatsu.daytime("Dusk", over=2.0)` |
| `daytime off` | `renkatsu.daytime(None)` |
| `weather "Rain" over 2.0` | `renkatsu.weather("Rain", over=2.0)` |
| `event off` | `renkatsu.event(None)` |
| `timeline play "enter" wait` | `renkatsu.timeline.play("enter", wait=True)` |
| `clock advance 2` | `renkatsu.clock.advance(2)` |
| `clock advance 45 minutes` | `renkatsu.clock.advance(minutes=45)` |
| `clock set "Night" day 3` | `renkatsu.clock.set("Night", day=3)` |
| `clock next day` | `renkatsu.clock.next_day()` |

`renkatsu.current_scene()` gives the name of the scene that is open, and
`renkatsu.timeline.playing` whether the Timeline plays.

```renpy
init python:
    def lights_out(names):
        for name in names:
            renkatsu.light(name).off(over=1.0)
```

## Good to know

- Going back in the story puts the scene back too, and saves keep it.
- The scene file itself never changes while a game plays.
- Everything here can be tried in the studio before it is written: what
  you see there is what the story gets.
