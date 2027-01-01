# Times of day

A scene can look and sound different in the morning, at dusk and at night.
You set how each time looks in the studio, and the game changes to it when
its clock moves. A weather and an event, such as rain or a blackout, go over
the time when the story starts them.

<p align="center">
  <img src="images/times-of-day.webp" alt="The Courtyard at dusk in the studio, with the list of the times open" width="900">
</p>

## Your first times

1. In a script, give the game a clock with the times it needs, as below.
2. Open a scene. The bar over the viewport now has a menu of the times,
   after the scene's name. Choose Dusk.
3. Select the map and change its light, or select an effect or a light. What
   you change now is kept for Dusk, and every other time stays as it is.
4. Choose Default in the menu to see the scene as it is without a time.

```renpy
clock slots:
    "Morning" from 7:00
    "Dusk" from 18:00
    "Night" from 21:00
```

The map takes its evening or night light by itself for times with "evening"
or "night" in their name. For others, write it behind the name in the script,
as in `"Dusk" from 18:00 evening`, or choose Map light for the time.

## Weather and events

Behind the time of day, the bar has a button for the weather and one for the
event. Each is only a symbol while there is none. Its menu shows the scene
with one of them, and New weather or New event at the bottom makes one. What
you change in Properties then is kept for it.

One time, one weather and one event show together. The event goes over the
weather and the weather over the time of day, but only with the values it
sets. A rain that changes the fog leaves the sun of the time as it is.

A weather or an event has its values all day, and can have others at some of
the times: rain can be darker at dusk. **When** in Properties chooses between
all day and the time that shows.

You always edit what you chose last. To go on with the time of day while it
rains, choose the time again in its menu.

A project has at most 24 of each. A time without an hour moves to another
menu with Move to Weather or Move to Event, in the actions behind its pencil.

## What a time can change

| Part | Values |
|---|---|
| The map | Map light, its strength, how far the colour filter fades with it, and where the sun stands |
| Effects | Colour filter, bloom, ambient occlusion, vignette, fog and sun shafts |
| Lights | On or off, colour and intensity |
| Sound | A sound that plays over and over behind the scene, and its volume |

Everything else, such as where things stand, is the same all day. What has
keys on the scene's Timeline follows the Timeline at every time. While a time
shows, an edit of one of the values above is for the time, with Auto key on too,
unless the value has keys already.

## In one scene or in all of them

While a time, a weather or an event is shown, Properties has a row such as
**Edit Dusk in**. It chooses whether a change counts for the open scene only
or for all scenes. What a scene has of its own goes over what counts for all. Lights belong to
their scene, so changes to them always stay in it.

A mark before a field shows that one of them changes this value: the symbol
of the time, the weather or the event for all scenes, a map pin for this
scene only. Click it for a list of all the times with the value at each. For
a weather or an event the list starts with the value for all day. The switch
at its top chooses between the open scene and all scenes. A dim field is not
set there but comes from below. The X beside a field takes the value out
again.

## All values over the day

The Times of Day panel, beside the Timeline, has all of it in one place. At
the left are the times, the weathers and the events, each with what it
changes. The plus beside a heading makes a new one, a double click renames,
and a right click has the other actions.

<p align="center">
  <img src="images/times-of-day-panel.webp" alt="The Times of Day panel with Dusk chosen: the tree, the day and the values of the map and the fog" width="900">
</p>

At the top is the day. What you edit has its colour and an outline, all else
is grey. A click on a time chooses it, and the arrows at its sides go to the
time before and after it.

Below are the values, in a box for each thing they belong to. The bright ones
are set by what you chose. The dim ones come from below, such as from the
scene, and are set as soon as you change them. The X takes a value out again.
What has no change yet is in the list at the right, and a click on it adds
its box.

- **One thing over the day:** click on Fog under a time. Only its values show,
  and a line under the hours has it for the whole day.
- **Several times at once:** click on more times with Ctrl held. A field says
  Mixed where they are not the same, and a change counts for all of them.
- **A weather or an event** is for all day. A click on a time in the bar gives
  it values for that time only, and a second click goes back to all day. Its
  times are listed under it, such as **at Dusk**. The eye hides it.

The sun in the title of a mark's list opens the panel at that value. The sun
at the bottom of the three menus and the Window menu open it too.

## Names, colours and hours

The pencil at the end of a row in one of the three menus, or a right click,
opens its actions. Edit > Project Settings > Times of Day has the same tree
and the same bar as the panel, but what is changed there always counts for
all scenes, and the open scene stays as it is. **Fade**, beside the title, is
how many seconds light and sound take to change in the game.

<p align="center">
  <img src="images/times-of-day-page.webp" alt="The Times of Day page in Project Settings with Dusk chosen" width="700">
</p>

For the one chosen in the tree, the page has:

- **The colour and the name.** The colour is how the studio shows it, the game
  does not. A new name is written to the scripts and scenes that use it.
- **The hour** a time starts at, which is kept in the script with
  `clock slots`.
- **Edit in viewport**, which closes the window and shows the open scene with
  it.
- **The values** it changes, each with an X that takes it out. Add a value
  puts in another, and it is also where the background sound is.

A weather or an event can have other values at one of the times here too:
click on the time in the bar.

New time of day makes one that the clock does not have. Until it gets an
hour, it shows only when the story asks for it.

## In the story

The clock changes the time by itself, with `clock advance` and the other
statements of [the clock](coding/scenes.md#the-clock). `daytime` shows a time
whatever the clock says, and `weather` and `event` put something over it:

```renpy
label storm:
    "The wind picks up."
    weather "Rain" over 3.0
    "Rain hammers on the roof."
    event "Blackout" over 0.2
    "All the lights go out."
    event off
    weather off over 2.0
    "Then it is over."
```

- One time, one weather and one event show together. Where they change the
  same value, the event counts before the weather, and the weather before the
  time of day.
- Each lasts until its `off`, also when another scene opens or the clock
  moves. The clock itself goes on as before.
- A time that the clock has takes the place of the one it is at. A time that
  the clock lacks goes over it and changes only what it sets.
- `over` gives one change its own length. Without it Fade counts.
- `light`, `map time` and the other statements still go over all of it.

Light and sound change at once, without a fade, when the player goes back,
loads a save or skips, and when transitions are switched off in the game's
settings.

The Story panel suggests the names after `daytime`, `weather` and `event` and
marks one that the project does not have. F2 on a name gives it another
everywhere.

## Good to know

- A map has at most three lights of its own: day, evening and night. Between
  two of them the picture fades, and a character that moves meanwhile looks
  slightly doubled. All other changes glide.
- The times are text files in the project's `Times of Day` folder, one each.
  To use a time in another project, copy its file there. What a scene changes
  is in the scene's own file.
