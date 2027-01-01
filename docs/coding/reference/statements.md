<!-- Made from crates/rk-script/src/reference.txt by its test docs.rs. Change it there. -->

# Statements

What a line of a story can start with. The Story panel shows the same texts while you write.

## `label`

```text
label name(parameters):
```

Starts a named part of the story. The game begins at the label "start".

- `name`: What jump and call go to. A name that starts with a dot belongs to the label above it.
- `parameters`: Values the label is given by call.

```renpy
label gate:
    "You wait by the gate."
```

## `jump`

```text
jump label
jump expression value
```

Goes to a label and goes on from there. The story does not come back.

- `label`: The label to go to, in any script.
- `expression`: Takes the label's name from a value.

```renpy
label start:
    jump gate
label gate:
    "Here."
```

## `call`

```text
call label(arguments) [from name]
```

Goes to a label, and comes back here at its return.

- `label`: The label to go to, in any script.
- `arguments`: Values for the label's parameters.
- `from`: A name for this place, so that old saves still find it.
- `expression`: Takes the label's name from a value.

```renpy
label start:
    call greet("Aki")
    "Then the bell rings."
    return
label greet(who):
    "Hello, [who]."
    return
```

## `return`

```text
return [value]
```

Goes back to where the label was called from. When nothing called it, the game ends and the main menu shows.

- `value`: What the variable _return holds afterwards.

```renpy
label add(a, b):
    return a + b
```

## `menu`

```text
menu [name]:
```

Lets the player choose. Each choice is a line in quotes with a colon, and the lines under it run when it is picked.

- `name`: A label for the menu, to jump back to it.
- `if`: After a choice's text: the choice only shows when this is true.
- `set`: Under the menu: a set that remembers the choices made, which are then left out.

```renpy
menu:
    "Where to?"
    "The gate" if points > 0:
        "You walk."
    "Stay":
        pass
```

## `pick`

```text
pick [name]:
"Name" [caption "Text"] [mark talk] [highlight always] [area (x, y, width, height)] [if condition]:
```

Lets the player click on things in the scene or the picture. Each line names one, and the lines under it run when it is picked.

- `name`: A label for the pick, to jump back to it.
- `caption`: What is written beside it. Without it, a hotspot has its own.
- `mark`: What a click does: talk, look, exit, use or none.
- `highlight`: When it is highlighted: always, hover for only under the pointer, or never. Without it, a hotspot has its own, and Project Settings decides for the rest.
- `area`: Its place in a 2D picture, in pixels.
- `if`: It can only be picked when this is true.

> A character or a picture goes without quotes, and can be picked only while shown.

```renpy
actor hana
label kitchen:
    pick:
        hana caption "Talk":
            "Hello."
        "Window" area (1200, 200, 300, 420) mark look:
            "It rains."
```

## `if`

```text
if condition:
```

Runs the lines under it when the condition is true.

- `condition`: A comparison such as points > 3 or name == "Aki". Two equals signs compare, one gives a value.
- `elif`: Another condition, tried when those above were not true.
- `else`: Runs when no condition was true.

```renpy
if points > 3:
    "Well done."
elif points > 0:
    "Not bad."
else:
    "Next time."
```

## `elif`

```text
elif condition:
```

Another condition for the if above, tried when those before it were not true.

- `condition`: A comparison such as points > 3.

```renpy
if points > 3:
    "Well done."
elif points > 0:
    "Not bad."
```

## `else`

```text
else:
```

Runs the lines under it when no condition of the if above was true.

```renpy
if points > 3:
    "Well done."
else:
    "Next time."
```

## `while`

```text
while condition:
```

Runs the lines under it again and again, for as long as the condition is true.

- `condition`: A comparison such as points < 3.

```renpy
while points < 3:
    $ points += 1
```

## `IF`

```text
IF condition:
```

Chooses what is in the script while it is read, before the game starts.

- `condition`: What can be told without running the story.

## `pass`

```text
pass
```

Does nothing. It fills a block that must not be empty.

```renpy
menu:
    "Say nothing":
        pass
```

## `scene`

```text
scene name [at place] [with transition]
```

Opens a scene of the project and takes away what was shown before. The name of a picture shows that in place of a 3D scene. Without a name it only clears.

- `name`: The scene's or the picture's name in small letters, without its ending. Words are parted by spaces.
- `expression`: Takes the scene's name from a value.
- `at`: Where a picture goes.
- `with`: The transition to change with.

```renpy
scene school yard
```

## `show`

```text
show name [attributes] [at place] [with transition]
```

Shows a character or a picture, or changes how one looks that is shown already. A block of movements may stand under a picture.

- `name`: The name an actor statement gave the character, or a picture's.
- `attributes`: Expressions, outfits and poses that the actor statement names, or the other words of a picture's name. A minus takes one away.
- `at`: The place to stand, such as spot("Door"). For a picture, left, right, center or a transform.
- `as`: Another name to show it under.
- `behind`: Names it is shown behind.
- `onlayer`: The layer it is on.
- `zorder`: What is in front: higher numbers are.
- `with`: The transition to show with.
- `expression`: Takes what to show from a value.

```renpy
show rin happy at spot("Door")
```

## `hide`

```text
hide name [with transition]
```

Takes a character or a picture away.

- `name`: The name it was shown under.
- `with`: The transition to hide with.

```renpy
hide rin
```

## `show layer`

```text
show layer name at transform
```

Places, colours or moves everything on a layer together, until a scene statement or the same without at.

- `name`: The layer. The pictures and the 3D scene are on master.
- `at`: The transform.

```renpy
show layer master at quake
```

## `camera`

```text
camera [layer] at transform
```

Moves, turns, colours or blurs the whole picture, 3D scene and all, until camera without anything. For the 3D camera, use shot.

- `at`: The transform. A block of movements may stand under it instead.

```renpy
camera:
    ease 1.0 zoom 1.2
```

## `with`

```text
with transition
```

Changes the picture with a transition, such as dissolve or fade.

- `transition`: One of the transitions, or a call such as Dissolve(0.5). None ends what changed so far, so that the next transition starts from it.

```renpy
scene school yard
with fade
```

## `image`

```text
image name = "file"
```

Gives a picture a name. Files in Story/images have their own: "rin smile.png" is rin smile. A block of movements may stand in place of the file.

- `name`: One or more words, parted by spaces. Pictures with the same first word take each other's place.

```renpy
image rin smile = "images/rin_smile.png"
```

## `define`

```text
define name = value
```

Gives a name to something that never changes, such as a character. It is not kept in saves.

- `name`: The name to use in the scripts.
- `value`: Python code that makes it.

```renpy
define r = Character("Rin", color="#f08d00")
```

## `default`

```text
default name = value
```

Sets the value a variable has when a new game starts. It is kept in saves, so use it for what the story changes.

- `name`: The variable.
- `value`: What it holds at first.

```renpy
default points = 0
```

## `$`

```text
$ code
```

Runs one line of Python.

```renpy
$ points += 1
```

## `python`

```text
python [hide] [in store]:
```

Runs the lines under it as Python.

- `hide`: The names made here are gone afterwards.
- `in`: The store the names go to.
- `early`: Runs before the scripts are read.

```renpy
python:
    points = 0
    names = ["Rin", "Aki"]
```

## `init`

```text
init [priority] [python]:
```

Runs the lines under it before the game starts, on every start.

- `priority`: Lower numbers run first. It is 0 when not given.
- `python`: The lines are Python.
- `hide`: The names made here are gone afterwards.
- `in`: The store the names go to.

```renpy
init python:
    def double(n):
        return n * 2
```

## `init offset`

```text
init offset = number
```

Moves the priority of every init, define and default after it in this script.

```renpy
init offset = -1
```

## `init label`

```text
init label name:
```

A label whose lines run before the game starts.

## `transform`

```text
transform name(parameters):
```

Names a way to place, size, colour and move a picture. On a screen things are placed, but do not move yet.

- `name`: What to write after at.
- `linear, ease, easein, easeout`: Goes to the values after the seconds, evenly or slower at the ends.
- `pause`: Waits so many seconds. A number alone does too.
- `repeat`: Starts again from the first line, for ever or so many times.
- `parallel`: A block that runs beside the parallel blocks next to it.
- `block`: Lines that a repeat in them repeats.
- `choice`: One of the choice blocks next to each other, by chance.
- `on`: What to do when it is shown, hidden or replaced: on show, on hide, on replace.
- `contains`: A picture inside this one, with movements of its own.
- `function`: Python code called with (transform, seconds, seconds shown), which gives the seconds until its next call.

```renpy
transform sway:
    ease 0.6 rotate 8
    ease 0.6 rotate -8
    repeat
```

## `screen`

```text
screen name(parameters):
```

Makes a screen of the game: menus, buttons, texts and bars.

- `name`: What show screen and call screen open.
- `parameters`: Values the screen is given when it opens.
- `modal`: What is behind the screen takes no clicks.
- `zorder`: What is in front: higher numbers are.
- `tag`: Screens with the same tag replace each other.

```renpy
screen score():
    frame:
        align (0.98, 0.02)
        text "Points: [points]"
```

## `style`

```text
style name [is parent]:
```

Sets how a kind of thing looks in screens.

- `name`: The style, such as button or say_dialogue.
- `is`: The style to begin from.

```renpy
style menu_button is button:
    padding (24, 12)
```

## `testcase`

```text
testcase name:
```

A test of the story.

> Tests do not run yet.

## `translate`

```text
translate language name:
```

Lines in another language, in place of the original ones.

- `language`: The language, or None for the original.
- `strings`: Pairs of old and new texts.

## `rpy monologue`

```text
rpy monologue single, double or none
```

How a text in three quotes is split into lines.

## `rpy python`

```text
rpy python feature
```

Turns on a feature of Python for this script.

## `layeredimage`

```text
layeredimage name:
```

A picture put together from parts.

> The game does not show these yet.

## `play music`, `play`

```text
play channel "file" [fadein seconds] [fadeout seconds] [loop]
```

Starts music, or a sound on another channel. Music goes on until it is stopped or replaced.

- `channel`: music, sound, audio, or a channel of the project. Sounds on audio play over each other.
- `file`: A sound file, such as "Sounds/theme.ogg" or "theme.ogg", or theme alone. A list plays one after another. Words in front take a part of it: "<from 2 to 8>theme.ogg".
- `fadein`: Seconds to get louder at the start.
- `fadeout`: Seconds the one before takes to end.
- `loop`: Starts again at the end. Music does so by itself.
- `noloop`: Plays once.
- `if_changed`: Goes on when the same file plays already.
- `volume`: How loud, from 0 to 1.
- `channel`: The channel to play on.

> Files are Opus, Ogg Vorbis, MP3, MP2, FLAC or WAV.

```renpy
play music "Sounds/theme.ogg" fadein 1.0
```

## `play sound`

```text
play sound "file" [fadein seconds]
```

Plays a sound once, over the music.

- `file`: A sound file, such as "Sounds/bell.ogg".
- `fadein`: Seconds to get louder at the start.
- `fadeout`: Seconds the one before takes to end.
- `loop`: Starts again at the end.
- `volume`: How loud, from 0 to 1.

> Files are Opus, Ogg Vorbis, MP3, MP2, FLAC or WAV.

```renpy
play sound "Sounds/bell.ogg"
```

## `queue music`, `queue sound`, `queue`

```text
queue channel "file"
```

Plays a file after the one that plays now.

- `file`: A sound file, such as "Sounds/theme.ogg".
- `fadein`: Seconds to get louder at the start.
- `loop`: Starts again at the end.
- `noloop`: Plays once.
- `volume`: How loud, from 0 to 1.

```renpy
play music "Sounds/intro.ogg" noloop
queue music "Sounds/night.ogg"
```

## `stop music`, `stop sound`, `stop`

```text
stop channel [fadeout seconds]
```

Stops the music, or the sound of another channel.

- `fadeout`: Seconds to get quieter before it ends.

```renpy
stop music fadeout 2.0
```

## `voice`

```text
voice "file"
```

Says the line that comes next. The voice ends with the line after it. The mouth of who speaks moves with it, when the character has an image.

- `file`: A sound file, such as "Sounds/rin_01.ogg".

```renpy
voice "Sounds/rin_01.ogg"
r "Good morning."
```

## `voice sustain`

```text
voice sustain
```

Lets the voice of the line before go on through the next one.

```renpy
voice "Sounds/rin_02.ogg"
r "I will tell you."
voice sustain
r "Soon."
```

## `pause`

```text
pause [seconds]
```

Waits for a click.

- `seconds`: Goes on by itself after this time.

```renpy
pause 1.5
```

## `show screen`

```text
show screen name(arguments)
```

Shows a screen and goes on with the story. It stays until it is hidden.

- `name`: A screen of the scripts.
- `arguments`: Values for the screen's parameters.
- `with`: The transition to show with.
- `expression`: Takes the screen's name from a value.

```renpy
show screen score
```

## `call screen`

```text
call screen name(arguments)
```

Shows a screen and waits until one of its buttons gives an answer.

- `name`: A screen of the scripts.
- `arguments`: Values for the screen's parameters.
- `with`: The transition to show with.
- `expression`: Takes the screen's name from a value.

> The answer is in the variable _return.

```renpy
call screen shop(20)
"You chose [_return]."
```

## `hide screen`

```text
hide screen name
```

Takes a screen away that show screen opened.

- `name`: The screen.
- `with`: The transition to hide with.

```renpy
hide screen score
```

## `window show`, `window hide`, `window auto`

```text
window show, window hide or window auto
```

without a line.

- `transition`: How the box comes or goes, in place of the project's own.

> config.window says how a story starts: "auto", "show" or "hide".

```renpy
window hide
pause 2.0
window auto
```

## `nvl show`, `nvl hide`, `nvl clear`

```text
nvl show, nvl hide or nvl clear
```

other, until nvl clear.

- `transition`: How the page comes or goes.

> The page is the screen nvl, and a menu is on it with (nvl=True).

```renpy
define page = nvl_narrator
label start:
    page "It had rained all night."
    page "In the morning the street was a river."
    nvl clear
    page "Nobody went to school."
```

## `actor`

```text
actor name:
```

Names a character of the project, with the looks that show can ask for.

- `card`: The character's file, such as "Characters/Rin.png".
- `expression`: A name for a face, given as face(...).
- `outfit`: A name for one of the card's outfits, by its number.
- `pose`: A name for a pose of the project.

```renpy
actor rin:
    card "Characters/Rin.png"
    expression happy = face(eyes=3, mouth=5)
    outfit uniform = 0
    pose sit = "Sit"
```

## `clothes`

```text
clothes character slot state
```

Puts a piece of clothing on, half on or off.

- `character`: The name an actor statement gave the character.
- `slot`: all, top, bottom, bra, underwear, gloves, pantyhose, socks, shoes or outdoor_shoes.
- `state`: on, half or off.

```renpy
clothes rin gloves off
```

## `pose`

```text
pose character "Pose" [blend seconds]
```

Puts a character in a pose of the project.

- `character`: The name an actor statement gave the character.
- `blend`: Seconds to move there. Without it the pose changes at once.

```renpy
pose rin "Sit" blend 0.3
```

## `animate`

```text
animate character "Animation" [loop] [speed number] [blend seconds]
animate character stop
```

Plays an animation of the project on a character, while the story goes on.

- `character`: The name an actor statement gave the character.
- `loop`: Starts again at the end.
- `once`: Plays one time, then stops.
- `speed`: 1 is as made, 2 is twice as fast.
- `blend`: Seconds to move into it.
- `stop`: Ends the animation that plays.

```renpy
animate rin "Wave" loop speed 1.2
```

## `face`

```text
face character value number ...
```

Changes single values of a character's face, over the expression that shows.

- `character`: The name an actor statement gave the character.
- `eyebrows`: The number of the eyebrows' shape.
- `eyes`: The number of the eyes' shape.
- `mouth`: The number of the mouth's shape.
- `open`: How far the eyes are open, from 0 to 1.
- `mouth_open`: How far the mouth is open, from 0 to 1.
- `blink`: Whether the character blinks, 0 or 1.
- `tears`: The number of the tears.
- `blush`: How red the cheeks are, from 0 to 1.

```renpy
face rin eyes 3 mouth 5 blush 0.5
```

## `look`

```text
look character at target [eyes] [neck]
look character away
```

Turns the eyes and the neck to the camera or another character.

- `character`: The name an actor statement gave the character.
- `at`: camera, or the name of another character.
- `eyes`: Only the eyes turn.
- `neck`: Only the neck turns.
- `away`: Stops looking.

```renpy
look rin at camera eyes
```

## `shot`

```text
shot "Camera" [move seconds] [ease] [fov degrees]
shot free
shot lock
```

Shows the scene from one of its cameras.

- `move`: Seconds to move there. Without it the view changes at once.
- `ease`: Starts and ends the move softly.
- `fov`: How wide the view is, in degrees.
- `free`: The player may turn the view.
- `lock`: The player may not turn the view.

```renpy
shot "Close up" move 1.5 ease
```

## `light`

```text
light "Light" [on] [off] [intensity number] [color "#rrggbb"] [over seconds]
light group "Group" ...
```

Changes a light of the scene. What is not given stays.

- `group`: Changes every light of a group.
- `on`: Turns it on.
- `off`: Turns it off.
- `intensity`: How bright it is.
- `color`: Its colour, as "#ffeecc".
- `over`: Seconds the change takes.

```renpy
light "Lamp" intensity 0.5 color "#ffd8a8" over 1.0
```

## `door`

```text
door "Door" open or close [now]
```

Opens or closes a door of the map.

- `open`: Opens it.
- `close`: Closes it.
- `now`: Without the movement.

```renpy
door "Hall door" open
```

## `prop`

```text
prop "Item" show or hide
prop "Item" move spot("Place") [over seconds]
```

Shows, hides or moves an item or a piece of the map.

- `show`: Shows it.
- `hide`: Hides it.
- `move`: Moves it to a place of the scene.
- `over`: Seconds the move takes.

```renpy
prop "Vase" move spot("Table") over 1.0
```

## `map time`

```text
map time day, evening or night
```

Changes the time of day of the map.

```renpy
map time evening
```

## `daytime`

```text
daytime "Time" [over seconds]
daytime off [over seconds]
```

Shows a time of day of the project, whatever the clock says, until daytime off. A time of the clock takes the place of the one it is at. One that the clock lacks, such as an eclipse, is put over it and changes only what it sets. The clock itself does not move, a new scene keeps the time, and scenes that keep their look all day do not change.

- `off`: Gives the time back to the clock.
- `over`: Seconds the change takes. Without it, those of Fade in the project's settings for Times of Day.

```renpy
label start:
    daytime "Dusk" over 3.0
    "The sun goes down in a moment."
    daytime off
```

## `weather`

```text
weather "Name" [over seconds]
weather off [over seconds]
```

Shows a weather of the project over the time of day, until weather off or another one. The clock goes on below it, and what the weather leaves alone stays as the time has it. A new scene keeps the weather, and scenes that keep their look all day do not change.

- `off`: Ends the weather.
- `over`: Seconds the change takes. Without it, those of Fade in the project's settings for Times of Day.

```renpy
label start:
    weather "Rain" over 3.0
    "Rain hammers on the roof."
    weather off
```

## `event`

```text
event "Name" [over seconds]
event off [over seconds]
```

Shows an event of the project, such as a blackout, over the time of day and the weather, until event off or another one. What the event leaves alone stays as they have it.

- `off`: Ends the event.
- `over`: Seconds the change takes. Without it, those of Fade in the project's settings for Times of Day.

```renpy
label start:
    event "Blackout" over 0.2
    "All the lights go out."
    event off
```

## `clock hours`

```text
clock hours number
```

Makes the clock count hours and minutes, with days of that many hours. The story keeps them in hour and minute. Times that clock slots names begin at their hour. Without names there are three: Day, Evening and Night.

```renpy
clock hours 24
label start:
    clock set 13:30
    "It is [renkatsu.clock.text]."
```

## `clock slots`

```text
clock slots "time" [day, evening or night] [from hour] ...
clock slots:
```

Names the times of a day for the clock of the game, in their order. There can be any number of them, with any names. The story keeps the time in daytime, counted from 0, the day in day, counted from 1, and the day's name in weekday.

- `day`: The light of the map at this time. Times with "evening" or "night" in their name have it by themselves, all others that of the day.
- `evening`: The light of the evening.
- `night`: The light of the night.
- `from`: The hour that the time starts at, such as from 6:30. The clock then counts hours and minutes too, and the last time goes on until the first one of the next day.

```renpy
clock slots:
    "Dawn" from 5:00 evening
    "Work" from 8:30
    "Night" from 21:00
```

## `clock days`

```text
clock days "name" ...
```

Names the days of the week, beginning with day 1. Without it they are Monday to Sunday.

```renpy
clock days "Fireday" "Waterday" "Restday"
```

## `clock variables`

```text
clock variables [time "name"] [day "name"] [weekday "name"] [hour "name"] [minute "name"]
```

Chooses the variables that the clock keeps the time in, for a game that uses other names.

- `time`: In place of daytime.
- `day`: In place of day.
- `weekday`: In place of weekday.
- `hour`: In place of hour.
- `minute`: In place of minute.

```renpy
clock variables time "timebar" day "day_number"
```

## `clock schedule`

```text
clock schedule name:
```

Tells where a character is at which time. The first line that fits counts, and with none the character is nowhere. renkatsu.where and renkatsu.who answer from it, and show puts the character there.

- `any`: In place of a time: at all of them.
- `to`: Hours in place of a time, such as 8:30 to 17:00 or 22:00 to 6:00. Those that go past midnight belong to the day they began on.
- `at`: Where the character stands in the scene of that place.
- `on`: Only on these days of the week.
- `if`: Only if this is true.

```renpy
actor hana
clock slots "Morning" "Evening"
clock schedule hana:
    "Morning" "Beach" on "Saturday" "Sunday"
    "Morning" "Courtyard" at spot("Bench")
    any "Home"
```

## `map`

```text
map "Name" ["picture.png"]
```

Makes a map that places can be on. map open shows it.

- `picture`: The picture that fills the screen, a file in Story/images. A value in brackets counts when the map opens, so "town_[renkatsu.clock.time].png" has a picture for each time of day. Without one, the places are in rows.

```renpy
map "town" "town.png"
```

## `place`

```text
place "Name" [map "Map"] [at (x, y)] [zoom number] [icon "icon"] [color "#rrggbb"] [jump label] [if condition]
place "Name" ... [badge "icon" if condition] [refuse character "Text" if condition] [hidden if condition] [locked "Text"]
```

Makes a place of the game, and puts it on a map. Its options can be in any order.

- `map`: The map it is on. It needs a label to go to.
- `at`: The position of its middle on the screen, in pixels of 1920 by 1080. Move places, over the viewport while the map shows, sets it by dragging. When no place of a map has one, they show in rows.
- `zoom`: How large it is next to the others, with its icon and name: 1.5 is half as large again, 0.7 is smaller. Place size in Project Settings changes all of them.
- `icon`: The name of an icon, such as "school", or a picture file. The screen element icon has their names.
- `color`: Its colour, as "#3f78c9". Without one, each place gets another.
- `jump`: The label the story goes to when the player picks the place.
- `if`: The place is open while this is true. Until then it has a padlock and no name. Right after badge, refuse or hidden, it is only for that.
- `badge`: A small icon at its corner while the condition is true, an exclamation mark if none is named.
- `refuse`: A line that is said when the player picks the place while the condition is true. Then the map shows again.
- `hidden`: The place is not on the map while the condition is true.
- `locked`: What is written under the place while it is closed, in place of ?????.

```renpy
define e = Character("Eileen")
default found_lake = False
default raining = False
map "town"
place "School" map "town" at (520, 230) icon "school" badge jump school
place "Lake" map "town" at (1750, 490) icon "beach" jump lake if found_lake refuse e "Not in this rain." if raining
place "Kitchen" jump kitchen
label start:
    map open "town"
label school:
    "The bell rings."
label lake:
    "The water is still."
label kitchen:
    "Something smells good."
```

## `place here`

```text
place here "Name"
```

Tells where the player is. The map shows it, and goes back there when it is closed. A place that is picked on a map is told by itself.

```renpy
place "Kitchen" jump kitchen
label kitchen:
    place here "Kitchen"
    "Something smells good."
```

## `map open`

```text
map open "Map" [noclose]
```

Shows a map and waits until the player picks a place, then goes to its label. Closing the map goes back to the label of the place the player is at. A map that a place leads straight to closes back to the map before it. If the story never told where that is, it goes on with the next line.

- `noclose`: The player has to pick a place.

> The screen place_map shows it. A project can have its own.

```renpy
map "town"
place "Park" map "town" icon "park" jump park
label start:
    map open "town" noclose
label park:
    "The trees are in bloom."
```

## `hud button`

```text
hud button "Name" map "Map" [icon "icon"] [key "key"] [badge "icon" if condition] [if condition]
hud button "Name" call label ...
hud button "Name" jump label ...
```

Makes a button that shows at the top of the screen while the player can pick something, beside the time of the clock. Its options can be in any order, and the buttons stand in the order of their lines.

- `map`: Shows a map. Closing it goes back to what the player could pick.
- `call`: Calls a label, such as one that shows a bag. Its return goes back to what the player could pick.
- `jump`: Goes to a label.
- `icon`: The name of an icon, such as "bag", or a picture file. Without one it is the icon with the button's name, if there is one.
- `key`: A key that does the same, such as "b".
- `badge`: A small icon at its corner while the condition is true, an exclamation mark if none is named.
- `if`: The button shows while this is true. Right after badge, it is only for that.

> The screen pick_hud shows them. A project can have its own.

```renpy
default new_items = False
map "town"
place "Park" map "town" icon "park" jump park
hud button "Map" map "town"
hud button "Bag" key "b" badge if new_items call open_bag
label start:
    pick:
        "Bench":
            "It is still wet."
label open_bag:
    $ new_items = False
    "An apple and a key."
    return
label park:
    "The trees are in bloom."
```

## `hud show`, `hud hide`

```text
hud hide
hud show
```

Hides the time and the buttons that show while the player can pick something, or shows them again.

```renpy
hud button "Bag" call open_bag
label start:
    hud hide
    "The lights go out."
    hud show
label open_bag:
    "An apple and a key."
```

## `clock advance`

```text
clock advance [number]
clock advance number hours or minutes
clock advance 1:30
```

Moves the clock to the next time, that many times on, or by hours and minutes. After the last one comes the next day. The map takes the light of that time, and the label on_clock is called if there is one.

- `number`: How many times to move on, 1 without it.
- `hours`: Moves on by hours, for a clock that has them.
- `minutes`: Moves on by minutes.

```renpy
clock slots "Morning" "Evening"
label start:
    clock advance
    "It is [renkatsu.clock.time]."
```

## `clock set`

```text
clock set "time" [day number]
clock set 13:30 [day number]
clock set day number
```

Sets the clock to a time or an hour, to a day, or both.

- `day`: The day, counted from 1.

```renpy
clock slots "Morning" "Evening"
label start:
    clock set "Evening" day 3
    "Two days later."
```

## `clock next day`

```text
clock next day
```

Moves the clock to the first time of the next day. Past midnight, that is the morning that comes next.

```renpy
clock slots "Morning" "Evening"
label start:
    clock next day
    "Good morning."
```

## `timeline play`

```text
timeline play "marker" [to "marker"] [loop] [wait]
```

Plays the scene's Timeline from a marker to the next one, while the story goes on.

- `to`: The marker to stop at.
- `loop`: Starts again at the end.
- `wait`: The story waits for the end. A click goes there at once.

```renpy
timeline play "enter" to "greet" wait
```

## `timeline wait`

```text
timeline wait [seconds or "marker"]
```

Waits for the part of the Timeline that plays, for some seconds, or for a marker.

```renpy
timeline play "enter"
timeline wait
```

## `timeline loop`

```text
timeline loop "marker"
```

Plays a part of the Timeline again and again.

```renpy
timeline loop "idle"
```

## `timeline stop`

```text
timeline stop [hold or rest]
```

Stops the Timeline.

- `hold`: Everything stays as it is. This is what happens without a word.
- `rest`: Everything goes back to how the scene was made.

```renpy
timeline stop rest
```

## `timeline seek`

```text
timeline seek "marker"
```

Goes to a marker of the Timeline at once.

```renpy
timeline seek "after"
```
