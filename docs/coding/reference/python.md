<!-- Made from crates/rk-script/src/reference.txt by its test docs.rs. Change it there. -->

# Python

What a story's Python can use beside Python's own library. The Story panel shows the same texts while you write.

## Functions

### `spot`

```text
spot(name)
```

A place in the scene, for show ... at and prop ... move.

- `name`: The name of a flag or an object of the scene.

```renpy
show rin at spot("Door")
```

### `face`

```text
face(eyes, mouth, blush, ...)
```

A face for an actor's expression.

- `eyebrows`: The number of the eyebrows' shape.
- `eyes`: The number of the eyes' shape.
- `mouth`: The number of the mouth's shape.
- `open`: How far the eyes are open, from 0 to 1.
- `mouth_open`: How far the mouth is open, from 0 to 1.
- `blink`: Whether the character blinks.
- `tears`: The number of the tears.
- `blush`: How red the cheeks are, from 0 to 1.
- `hide_highlight`: Eyes without a shine.
- `eye_y`: Moves the eyes up or down.
- `eye_small`: Makes the pupils smaller.
- `shaking`: Lets the pupils tremble.
- `tongue`: The number of the tongue's shape.

```renpy
actor rin:
    expression shy = face(eyes=2, blush=0.7)
```

### `MixerValue`

```text
MixerValue(mixer)
```

Lets a bar change how loud a kind of sound is.

- `mixer`: "music", "sfx" or "voice".

### `FileTime`, `FileSaveName`, `FileLoadable`

Also `FileScreenshot`, `FileJson`, `FileNewest`, `FileSlotName`, `FileUsedSlots`, `FileCurrentPage`, `FilePageName`, `FileCurrentPageName`.

```text
FileTime(slot, format)
```

What a save slot holds: its time, its name, its picture.

- `name`: The slot.
- `format`: How the time is written.
- `empty`: What to give when the slot is empty.

### `GetTooltip`

```text
GetTooltip()
```

The tooltip of what the pointer is on, or None.

### `CurrentScreenName`

```text
CurrentScreenName()
```

The name of the screen this is in.

### `SideImage`, `GamepadExists`

```text
SideImage()
```

Parts of Ren'Py's screens.

> There is no side image, and no gamepad is told about yet.

### `renpy.pause`

```text
renpy.pause(delay)
```

Waits for a click, or some seconds.

- `delay`: The seconds.

```renpy
$ renpy.pause(1.0)
```

### `renpy.music.play`, `renpy.sound.play`, `renpy.play`

```text
renpy.music.play(filenames, channel="music", loop, fadeout, fadein)
```

Plays a sound file, or a list of them. renpy.sound.play does it on the sound channel.

- `filenames`: A sound file, such as "Sounds/theme.ogg".
- `channel`: The channel to play on.
- `loop`: Whether it starts again at the end.
- `fadeout`: Seconds the one before takes to end.
- `fadein`: Seconds to get louder at the start.
- `if_changed`: Goes on when the same file plays already.
- `relative_volume`: How loud, from 0 to 1.

```renpy
$ renpy.music.play("Sounds/theme.ogg", fadein=1.0)
```

### `renpy.music.queue`, `renpy.sound.queue`

```text
renpy.music.queue(filenames, channel="music", loop, clear_queue=True)
```

Plays a sound file, or a list of them, after the one that plays now.

- `filenames`: A sound file, such as "Sounds/theme.ogg".
- `clear_queue`: False keeps what was queued before.

```renpy
$ renpy.music.queue("Sounds/night.ogg")
```

### `renpy.music.stop`, `renpy.sound.stop`

```text
renpy.music.stop(channel="music", fadeout)
```

Stops what plays on a channel, and what is queued there.

- `fadeout`: Seconds to get quieter before it ends.

```renpy
$ renpy.music.stop(fadeout=2.0)
```

### `renpy.music.set_volume`, `renpy.sound.set_volume`

```text
renpy.music.set_volume(volume, delay=0, channel="music")
```

How loud a channel is, under the player's own volume. It stays until it is changed, and goes back with the player.

- `volume`: From 0 to 1.
- `delay`: Seconds the change takes.

```renpy
$ renpy.music.set_volume(0.3, delay=1.0)
```

### `renpy.music.set_pan`, `renpy.sound.set_pan`

```text
renpy.music.set_pan(pan, delay, channel="music")
```

Moves a channel to a side.

- `pan`: From -1, left, to 1, right.
- `delay`: Seconds the change takes.

```renpy
$ renpy.sound.set_pan(-0.5, 0)
```

### `renpy.music.set_pause`, `renpy.sound.set_pause`

```text
renpy.music.set_pause(value, channel="music")
```

Holds what plays on a channel, or lets it go on.

- `value`: True holds it.

```renpy
$ renpy.music.set_pause(True)
```

### `renpy.music.get_playing`, `renpy.music.is_playing`, `renpy.sound.get_playing`

Also `renpy.sound.is_playing`.

```text
renpy.music.get_playing(channel="music")
```

The file that plays on a channel, or None. is_playing says whether there is one.

```renpy
if renpy.music.get_playing() == "Sounds/theme.ogg":
    "You know this song."
```

### `renpy.music.get_pos`, `renpy.music.get_duration`

```text
renpy.music.get_pos(channel="music")
```

How many seconds into its file a channel is, or how long that file is.

```renpy
$ at = renpy.music.get_pos()
```

### `renpy.music.register_channel`

```text
renpy.music.register_channel(name, mixer, loop)
```

Adds a channel, for a sound that plays beside the music and the others. Only init code can.

- `name`: The word after play, queue and stop.
- `mixer`: The player's volume it goes by: "music", "sfx", "voice", or one of your own.
- `loop`: Whether its sounds start again at the end.
- `tight`: Goes round while it fades out.
- `file_prefix`: What is put before each file name.
- `file_suffix`: What is put after each file name.

```renpy
init python:
    renpy.music.register_channel("ambience", "sfx", loop=True)
```

### `renpy.music.playable`

```text
renpy.music.playable(filename)
```

Whether the project has a sound file.

- `filename`: Such as "Sounds/theme.ogg".

```renpy
if renpy.music.playable("Sounds/theme.ogg"):
    play music "Sounds/theme.ogg"
```

### `renpy.is_init_phase`

```text
renpy.is_init_phase()
```

Whether init code runs, before the game starts.

### `renpy.notify`, `renpy.display_notify`

```text
renpy.notify(message)
```

Shows a short message for a moment.

- `message`: The words.

```renpy
$ renpy.notify("Points added")
```

### `renpy.input`

```text
renpy.input(prompt, default, length, allow)
```

Asks the player to type something, and gives what was typed.

- `prompt`: The question.
- `default`: What is in the field at first.
- `length`: The most letters it takes.
- `allow`: The only letters it takes.
- `exclude`: Letters it does not take.

```renpy
$ name = renpy.input("Your name?", length=12)
```

### `renpy.jump`

```text
renpy.jump(label)
```

Goes to a label, from Python.

- `label`: The label's name, in quotes.

### `renpy.call`

```text
renpy.call(label, arguments ...)
```

Goes to a label from Python, and comes back after this statement.

- `label`: The label's name, in quotes.

### `voice`

```text
voice(filename)
```

Does what the voice statement does.

- `filename`: A sound file, such as "Sounds/rin_01.ogg".
- `tag`: Whose voice it is, if not that of who says the line.

```renpy
$ voice("Sounds/rin_01.ogg")
r "Good morning."
```

### `voice_sustain`, `voice_replay`, `voice_can_replay`

```text
voice_sustain()
```

Lets the voice go on through the next line, plays it again, or tells whether there is one to play again.

### `GetCharacterVolume`

```text
GetCharacterVolume(voice_tag)
```

How loud one character's voice is, from 0 to 1.

- `voice_tag`: The voice_tag the character is made with.

### `renpy.get_translation_identifier`

```text
renpy.get_translation_identifier()
```

The name of the line that is said, as config.auto_voice has it.

### `renpy.has_label`

```text
renpy.has_label(name)
```

Whether the scripts have a label of this name.

- `name`: The label's name, in quotes.

### `renpy.say`

```text
renpy.say(who, what)
```

Lets someone speak, from Python.

- `who`: The character, or None for the narrator.
- `what`: The words.

### `renpy.NVLCharacter`

```text
renpy.NVLCharacter(name=None, kind=nvl)
```

as Character(name, kind=nvl).

- `name`: The name shown with a line.
- `kind`: A character to take everything else from.

```renpy
define rin = Character("Rin", kind=nvl)
```

### `renpy.mode`, `renpy.get_mode`

```text
renpy.get_mode()
```

the functions of config.mode_callbacks.

- `name`: The new one.

### `renpy.shown_window`

```text
renpy.shown_window()
```

empty one is shown while it waits.

### `renpy.display_menu`

```text
renpy.display_menu(items)
```

Lets the player choose, and gives the value of the choice.

- `items`: Pairs of a text and a value.

```renpy
$ answer = renpy.display_menu([("Yes", True), ("No", False)])
```

### `renpy.show_screen`, `renpy.call_screen`

```text
renpy.show_screen(name, arguments ...)
```

Shows a screen, from Python. renpy.call_screen waits for its answer and gives it.

### `renpy.hide_screen`, `renpy.get_screen`, `renpy.has_screen`

Also `renpy.current_screen`, `renpy.get_screen_variable`, `renpy.set_screen_variable`, `renpy.get_widget_properties`, `renpy.variant`.

```text
renpy.hide_screen(name)
```

Takes a screen away, or tells about the screens that show.

### `renpy.save`, `renpy.load`

```text
renpy.save(filename, extra_info)
```

Saves the game, or loads a save.

- `filename`: The slot, such as "1-1".
- `extra_info`: A name for the save.

### `renpy.can_load`, `renpy.list_slots`, `renpy.newest_slot`

Also `renpy.slot_mtime`, `renpy.slot_json`, `renpy.slot_screenshot`, `renpy.scan_saved_game`, `renpy.unlink_save`, `renpy.rename_save`, `renpy.copy_save`, `renpy.force_autosave`.

```text
renpy.can_load(filename)
```

Tells about the saves, or changes them.

- `filename`: The slot, such as "1-1".

### `renpy.block_rollback`, `renpy.fix_rollback`, `renpy.checkpoint`

Also `renpy.rollback`, `renpy.can_rollback`, `renpy.in_rollback`, `renpy.in_fixed_rollback`, `renpy.suspend_rollback`, `renpy.roll_forward_info`.

```text
renpy.block_rollback()
```

How far the player can go back in the story. After renpy.block_rollback() they cannot go back past this point, and after renpy.fix_rollback() they can look but not choose again.

### `renpy.full_restart`, `renpy.utter_restart`, `renpy.quit`

```text
renpy.full_restart()
```

Ends the game and goes to the main menu. renpy.quit() closes it.

### `renpy.get_statement_name`

```text
renpy.get_statement_name()
```

The kind of statement that runs, such as "say" or "scene".

### `renpy.is_skipping`, `renpy.is_seen`

```text
renpy.is_seen()
```

Whether the player skips now, or has read this line before.

### `renpy.restart_interaction`

```text
renpy.restart_interaction()
```

Draws the screens again after a change made by Python.

### `renpy.save_persistent`

```text
renpy.save_persistent()
```

Saves what persistent holds now. It is also saved with each save and at the end.

### `renpy.substitute`, `renpy.filter_text_tags`

```text
renpy.substitute(s)
```

A text with its [names] put in, or without its text tags.

### `renpy.dynamic`

```text
renpy.dynamic(names ...)
```

Variables that go back to their old values when the label returns.

### `renpy.show`, `renpy.hide`, `renpy.scene`

Also `renpy.image`, `renpy.copy_images`.

```text
renpy.show(name, at_list=[], layer=None, what=None, zorder=None, tag=None, behind=[])
```

Shows a picture, from Python. renpy.hide takes one away, renpy.scene clears a layer, and renpy.image gives a picture a name before the story starts.

- `name`: The picture's name in quotes.
- `at_list`: Transforms in a list.
- `what`: What to show under this name.

```renpy
$ renpy.show("rin smile", at_list=[left])
```

### `renpy.showing`, `renpy.get_showing_tags`, `renpy.get_attributes`

Also `renpy.get_at_list`, `renpy.set_tag_attributes`, `renpy.get_zorder_list`, `renpy.change_zorder`.

```text
renpy.showing(name, layer=None)
```

Tells about the pictures that show: whether one does, their names, the other words of their names, their transforms and their order.

### `renpy.has_image`, `renpy.list_images`, `renpy.can_show`

Also `renpy.get_available_image_tags`, `renpy.get_available_image_attributes`, `renpy.get_registered_image`.

```text
renpy.has_image(name, exact=False)
```

Tells which pictures there are.

### `renpy.show_layer_at`, `renpy.layer_at_list`, `renpy.add_layer`

```text
renpy.show_layer_at(transforms, layer="master", reset=True)
```

Does what show layer does, from Python. renpy.add_layer makes a layer before the story starts.

### `renpy.displayable`

```text
renpy.displayable(value)
```

Makes a picture of a name, a file, a colour or a picture.

### `renpy.atl_warper`

```text
@renpy.atl_warper
```

Makes a function a word for movements, beside linear and ease. It takes how far the time is, from 0 to 1, and gives how far the movement is.

```renpy
python early:
    @renpy.atl_warper
    def jumpy(t):
        return 0.0 if t < 0.5 else 1.0
```

### `renpy.transition`

```text
renpy.transition(transition, layer=None)
```

Shows what comes next with a transition, without waiting for it.

- `transition`: The transition, or None to take back the last one.
- `layer`: "master" for the scene alone, "screens" for the screens alone. Without it, everything.

```renpy
$ renpy.transition(dissolve, "master")
```

### `renpy.with_statement`

```text
renpy.with_statement(transition)
```

Does what the statement with does, and gives True if the player ended it early.

### `renpy.get_transition`, `renpy.get_ongoing_transition`

```text
renpy.get_transition(layer=None)
```

The transition the next change shows with, or the one that runs now, or None.

### `renkatsu.scene`

```text
renkatsu.scene(name)
```

Opens a scene of the project, as the statement scene does.

- `name`: The scene's name, or None to close it.

### `renkatsu.current_scene`

```text
renkatsu.current_scene()
```

The project scene that is open, as the story named it, or None.

### `renkatsu.shot`

```text
renkatsu.shot(camera, move, fov, ease, free)
```

Shows the scene from one of its cameras.

- `camera`: The camera's name.
- `move`: Seconds to move there.
- `fov`: How wide the view is, in degrees.
- `ease`: Starts and ends the move softly.
- `free`: Whether the player may turn the view.

### `renkatsu.pick`

```text
renkatsu.pick(*targets)
```

Lets the player click on one of these things, and returns its name, or the character's tag. None if none of them is there.

- `targets`: Names of things in the scene, actors, or what renkatsu.target gives.

```renpy
$ chosen = renkatsu.pick("Fridge", renkatsu.target("Hall door", mark="exit"))
```

### `renkatsu.target`

```text
renkatsu.target(what, caption, mark, area, highlight)
```

Something for renkatsu.pick, with the options of a line of the pick statement.

- `what`: The name of a thing in the scene, or an actor.
- `caption`: What is written beside it.
- `mark`: "talk", "look", "exit", "use" or "none".
- `highlight`: "always", "hover" or "never".
- `area`: Its place in a 2D picture: (x, y, width, height).

### `renkatsu.portrait`

```text
renkatsu.portrait(actor)
```

A small picture of an actor's face, for a screen: the image named after it with the word face, such as "hana face.png" in Story/images, else the head on its card. None if it has neither.

- `actor`: The actor's tag, as in the actor statement.

```renpy
actor hana:
    card "Characters/Hana.png"
screen friend():
    frame:
        xysize (80, 80)
        rounded 40
        background renkatsu.portrait("hana")
```

### `renkatsu.here`

```text
renkatsu.here()
```

The name of the place the player is at, or None if the story did not tell.

```renpy
place "Kitchen" jump kitchen
label kitchen:
    place here "Kitchen"
    if renkatsu.here() == "Kitchen":
        "Something smells good."
```

### `renkatsu.place_here`

```text
renkatsu.place_here(name)
```

Tells where the player is, as place here does.

- `name`: The name of a place, or None for nowhere.

### `renkatsu.map_open`

```text
renkatsu.map_open(name, close=True)
```

Shows a map and goes to the label of the place the player picks, as map open does.

- `name`: The name of the map.
- `close`: Whether the player can close it.

### `renkatsu.hud_show`, `renkatsu.hud_hide`

```text
renkatsu.hud_hide()
renkatsu.hud_show()
```

Hides or shows the time and the buttons, as hud hide and hud show do.

### `renkatsu.hud_shown`

```text
renkatsu.hud_shown()
```

Whether the story shows the time and the buttons, for a screen that does so too.

### `renkatsu.map_time`

```text
renkatsu.map_time(time)
```

Changes the time of day of the map.

- `time`: "day", "evening" or "night".

### `renkatsu.daytime`

```text
renkatsu.daytime(time, over=None)
```

Shows a time of day of the project until it is given back to the clock.

- `time`: Its name, or None for the clock's.
- `over`: Seconds the change takes.

### `renkatsu.weather`

```text
renkatsu.weather(name, over=None)
```

Shows a weather of the project over the time of day until it ends.

- `name`: Its name, or None to end the one that shows.
- `over`: Seconds the change takes.

### `renkatsu.event`

```text
renkatsu.event(name, over=None)
```

Shows an event of the project over the time of day and the weather until it ends.

- `name`: Its name, or None to end the one that shows.
- `over`: Seconds the change takes.

### `renkatsu.where`

```text
renkatsu.where(actor, time, day)
```

The place that a character is at, or None.

- `actor`: The character's tag, or an actor.
- `time`: Another time than now, by its name or as an hour such as "13:30".
- `day`: Another day than today.

```renpy
actor hana
label start:
    if renkatsu.where("hana") == "Courtyard":
        "Hana waits outside."
    else:
        "Nobody is outside."
```

### `renkatsu.who`

```text
renkatsu.who(place, time, day)
```

The tags of the characters at a place, as a list.

- `place`: The place. Without it, the scene that is open.
- `time`: Another time than now, by its name or as an hour such as "13:30".
- `day`: Another day than today.

```renpy
label start:
    python:
        for tag in renkatsu.who():
            renkatsu.actor(tag).show()
    "Everyone here is shown."
```

### `renkatsu.locate`

```text
renkatsu.locate(actor, place, spot)
```

Puts a character at a place. One with a schedule follows it again at the next time of day.

- `actor`: The character's tag, or an actor.
- `place`: The place, or None for nowhere.
- `spot`: Where the character stands in the scene of that place.

```renpy
$ renkatsu.locate("hana", "Kitchen", spot("Table"))
```

## Types

### `Character`

```text
Character(name, color, image, kind, ...)
```

Someone who speaks. Write its variable before a line to let it speak.

- `name`: The name above the text.
- `kind`: Another character to take the rest from.
- `image`: The name of the actor whose looks change with the lines.
- `color`: The colour of the name, as "#f08d00".
- `what_color`: The colour of what is said.
- `what_prefix`: Put before each line, such as a quotation mark.
- `what_suffix`: Put after each line.
- `who_color`: The colour of the name.
- `dynamic`: The name is Python, worked out for each line.
- `voice_tag`: The name the character's voice has, for SetCharacterVolume and SetVoiceMute.
- `callback`: A function told how each line appears, as config.character_callback is.
- `cb_name`: A value the callback gets as name.

```renpy
define r = Character("Rin", color="#f08d00", image="rin")
```

### `VariableValue`, `FieldValue`, `DictValue`

Also `ScreenVariableValue`, `LocalVariableValue`.

```text
VariableValue(name, range)
```

Lets a bar show a value, and change it when dragged.

- `name`: The variable's name, in quotes.
- `range`: The value the bar is full at.
- `step`: How much one step changes.
- `action`: What happens after a change.

### `VariableInputValue`, `FieldInputValue`, `DictInputValue`

Also `ScreenVariableInputValue`, `LocalVariableInputValue`, `FilePageNameInputValue`.

```text
VariableInputValue(name, default, returnable)
```

Where what the player types in an input goes.

- `name`: The variable's name, in quotes.
- `default`: Takes what is typed from the start.
- `returnable`: Enter closes the screen, with what was typed as the answer.

### `StaticValue`, `AnimatedValue`

```text
StaticValue(value, range)
```

A bar that only shows something.

- `value`: What it shows.
- `range`: The value it is full at.

### `Frame`

```text
Frame(image, left, top, right, bottom, tile)
```

A picture whose edges keep their size while its middle stretches.

- `image`: The picture's file.
- `left`: How wide the edge is, in pixels.
- `top`: How high the edge is, in pixels.
- `tile`: Repeats the middle in place of stretching it.

### `Solid`

```text
Solid(color)
```

A plain colour.

- `color`: As "#rrggbb", with two more digits for how solid it is.

### `Plate`

```text
Plate(color, line=0, line_color="#000", radius=0, slant=0, tail=None, dots=None, ...)
```

A box for a background, with a line around it, a tail or dots that grow across it.

- `color`: As "#rrggbb", with two more digits for how solid it is.
- `line, line_color`: The line at its edge: how wide, in pixels, and its colour.
- `radius`: How round its corners are, in pixels.
- `slant`: How far its top leans to the right, in pixels.
- `tail`: The point of a speech bubble at its foot: where along the box, its width and its height, and how far the tip leans.
- `dots`: The colour of the dots.
- `dot_size`: From one dot to the next, in pixels. 9 without it.
- `dot_angle`: Which way they grow, in degrees: 0 to the right, 90 down.
- `dot_range`: Where they begin and where they cover the box, along their way: pixels, or parts of it from 0.0 to 1.0. (50, 0) with a dot_angle of 180 keeps them to the last 50 pixels on the right, clear of a text that ends before.
- `shadow`: Its shadow: (x, y, colour).

```renpy
style hint_frame:
    background Plate("#fff", line=4, line_color="#e0559a", radius=24, tail=(0.5, 30, 18), dots="#e0559a40", dot_angle=90)
```

### `Fixed`

```text
Fixed(picture, ..., xysize=(width, height))
```

Pictures in one box, each at its own place, the last in front.

### `Composite`

```text
Composite((width, height), (x, y), picture, ...)
```

Puts pictures together into one, each at the point before it.

- `width, height`: The size of the whole, in pixels.

```renpy
image rin sad = Composite((500, 900), (0, 0), "rin body", (180, 120), "rin mouth sad")
```

### `Crop`

```text
Crop((x, y, width, height), picture)
```

A part of a picture.

### `At`

```text
At(picture, transform, ...)
```

A picture with transforms around it, the last outermost.

```renpy
image rin small = At("rin smile", sway)
```

### `ConditionSwitch`

```text
ConditionSwitch("condition", picture, ...)
```

The first picture whose condition is true. The conditions are Python code in quotes.

```renpy
image window = ConditionSwitch("night", "window dark.png", "True", "window bright.png")
```

### `ShowingSwitch`

```text
ShowingSwitch("name", picture, ..., None, picture)
```

The first picture whose name shows at the moment. None is for when no other does.

### `DynamicDisplayable`

```text
DynamicDisplayable(function, arguments ...)
```

A picture that a function gives.

- `function`: Called with (seconds shown, seconds shown, arguments ...). Gives a picture, and the seconds until it is called again or None.

### `Text`

```text
Text(text, slow, ...)
```

A text as a thing to show.

- `text`: The words.

### `Image`, `Null`, `Borders`

Also `Transform`, `Color`, `Style`.

```text
Image(filename)
```

Things that screens and styles are made of.

### `Dissolve`

```text
Dissolve(seconds, time_warp=function)
```

A dissolve of its own length.

- `seconds`: How long it takes.
- `time_warp`: How the time passes: _warper.ease starts and ends slowly.

```renpy
scene school yard with Dissolve(2.0)
```

### `Fade`

```text
Fade(out_time, hold_time, in_time, color="#000")
```

A fade of its own lengths, through a colour.

- `out_time`: Seconds until only the colour shows.
- `hold_time`: Seconds it stays so.
- `in_time`: Seconds until the new picture shows.
- `color`: The colour between the two.

```renpy
scene school yard with Fade(0.3, 0.2, 0.8, color="#fff")
```

### `Pixellate`

```text
Pixellate(seconds, steps)
```

A pixellate of its own length.

- `seconds`: How long it takes.
- `steps`: How often the squares double their size.

### `ImageDissolve`

```text
ImageDissolve(picture, seconds, ramplen=8, reverse=False)
```

A dissolve in the shape of a picture: the new one comes first where that is white, and last where it is black.

- `picture`: A picture file in shades of grey.
- `seconds`: How long it takes.
- `ramplen`: How soft the edge is, from 1 to 256.
- `reverse`: True to begin where it is black.

```renpy
define spiral = ImageDissolve("spiral.png", 1.0, 32)
```

### `CropMove`

```text
CropMove(seconds, mode)
```

A wipe, slide or iris of its own length.

- `seconds`: How long it takes.
- `mode`: Its name in quotes, such as "wipeleft", "slideup", "slideawaydown" or "irisout".

```renpy
scene school yard with CropMove(2.0, "irisout")
```

### `PushMove`

```text
PushMove(seconds, mode)
```

A push of its own length.

- `seconds`: How long it takes.
- `mode`: "pushleft", "pushright", "pushup" or "pushdown".

### `MultipleTransition`

```text
MultipleTransition([False, transition, picture, transition, True])
```

Shows pictures one after the other, with a transition between each.

- `transition`: The one between the two beside it.
- `picture`: A picture file or a colour. False is the old picture and True the new one.

```renpy
define flash = MultipleTransition([False, Dissolve(0.1), "#fff", Dissolve(0.6), True])
```

### `ComposeTransition`

```text
ComposeTransition(transition, before=None, after=None)
```

Puts transitions together: before changes the old picture and after the new one, while transition goes from one to the other.

### `MoveTransition`

```text
MoveTransition(seconds, enter=None, leave=None, time_warp=function)
```

Moves the pictures that changed to their new places.

- `seconds`: How long it takes.
- `enter`: The transform a new picture comes from, such as offscreenleft.
- `leave`: The transform one that is gone goes to.
- `time_warp`: How the time passes.

```renpy
define slow_move = MoveTransition(2.0, enter=offscreenright)
```

### `SnowBlossom`

```text
SnowBlossom(picture, count=10, border=50, xspeed=(20, 50), yspeed=(100, 200), start=0, fast=False, horizontal=False)
```

Many of one picture that fall: snow, petals or rain.

- `picture`: The picture of one.
- `count`: How many there are.
- `border`: Pixels past the edge where they start and end.
- `xspeed`: Pixels a second to the side. Two numbers give each its own between them.
- `yspeed`: Pixels a second down. Below zero they rise.
- `start`: Seconds in which they start, one after the other.
- `fast`: True when they are all there from the start.
- `horizontal`: True when they come from the sides.

```renpy
image petals = SnowBlossom("petal", count=30, fast=True)
```

### `ParameterizedText`

```text
ParameterizedText(style="default", properties ...)
```

A picture that shows the words after its name. text is one that is there already.

```renpy
show text "Three years later" at truecenter
```

### `renkatsu.actor`

```text
renkatsu.actor(tag)
```

A character by its actor name, with show, hide, pose, animate, clothes, face and look.

- `tag`: The name an actor statement gave the character, in quotes.

```renpy
$ renkatsu.actor("rin").animate("Wave", loop=True)
```

### `renkatsu.light`, `renkatsu.light_group`

```text
renkatsu.light(name)
```

A light of the scene, or a group of them, with on, off and set.

- `name`: The light's name.

```renpy
$ renkatsu.light("Lamp").set(intensity=0.5, over=1.0)
```

### `renkatsu.door`

```text
renkatsu.door(name)
```

A door of the map, with open and close.

- `name`: The door's name.

### `renkatsu.prop`

```text
renkatsu.prop(name)
```

An item or a piece of the map, with show, hide and move.

- `name`: The item's name.

## Values

### `renpy.random`

```text
renpy.random.randint(a, b)
```

Random numbers that stay the same when the player goes back and forth. Use it in place of Python's own random.

```renpy
$ dice = renpy.random.randint(1, 6)
```

### `renpy`

```text
renpy.name(...)
```

What the engine can do from Python, such as renpy.notify and renpy.input.

### `persistent`

```text
persistent.name
```

Values kept over every game and save, such as endings that were seen. A name not set yet is None.

```renpy
$ persistent.good_ending = True
```

### `_return`

```text
_return
```

What the last return or screen gave.

### `narrator`

```text
narrator
```

The one who speaks lines without a name.

### `config`

```text
config.name
```

The game's settings, set with define before it starts.

### `config.start_callbacks`

```text
define config.start_callbacks += [function]
```

Functions called when a game starts, before its splash screen and main menu.

```renpy
init python:
    def begin():
        store.visits = {}
define config.start_callbacks += [begin]
```

### `config.after_load_callbacks`

```text
define config.after_load_callbacks += [function]
```

Functions called when a save was loaded, before the story goes on.

```renpy
init python:
    def loaded():
        renpy.notify("Welcome back.")
define config.after_load_callbacks += [loaded]
```

### `config.main_menu_music`, `config.game_menu_music`

```text
define config.main_menu_music = "file"
```

The music of the main menu, or of the menu that opens over the game. The game's own comes back with the game.

```renpy
define config.main_menu_music = "Sounds/theme.ogg"
```

### `config.auto_voice`

```text
define config.auto_voice = "voice/{id}.ogg"
```

Finds the voice of each line by the line's name, so that no voice statement is needed. The name is the one after id, or the one Ren'Py gives the line, such as start_4e73b00f. A line without a file has no voice.

- `id`: The line's name. A function in place of the text gets it and gives the file.

```renpy
define config.auto_voice = "voice/{id}.ogg"
```

### `config.voice_filename_format`

```text
define config.voice_filename_format = "voice/{filename}.ogg"
```

Makes the file of a voice statement from what it says.

- `filename`: What the voice statement says.

```renpy
define config.voice_filename_format = "voice/{filename}.ogg"
```

### `config.voice_callbacks`

```text
define config.voice_callbacks += [function]
```

Functions called when a voice starts and ends.

- `event`: "play" or "stop".
- `info`: The voice, with filename and tag.

```renpy
init python:
    def quieter(event, info, **kwargs):
        renpy.music.set_volume(0.4 if event == "play" else 1.0, 0.3)
define config.voice_callbacks += [quieter]
```

### `config.afm_voice_delay`

```text
define config.afm_voice_delay = seconds
```

Seconds the game waits after a voice before it goes on by itself.

```renpy
define config.afm_voice_delay = 1.0
```

### `config.fadeout_audio`

```text
define config.fadeout_audio = seconds
```

Seconds that music and sounds take to end where fadeout is not given.

```renpy
define config.fadeout_audio = 0.5
```

### `config.before_load_callbacks`

```text
define config.before_load_callbacks += [function]
```

Functions called before a save is loaded.

### `config.save_callbacks`

```text
define config.save_callbacks += [function]
```

Functions called when the game was saved, with the name of the slot.

- `slot`: The slot's name, such as "1-3" or "auto-1".

### `config.save_json_callbacks`

```text
define config.save_json_callbacks += [function]
```

Functions that add to what a save tells of itself, for FileJson to show.

- `info`: A dict to put the values in.

```renpy
init python:
    def chapter(info):
        info["chapter"] = store.chapter
define config.save_json_callbacks += [chapter]
default chapter = 1
```

### `config.after_default_callbacks`

```text
define config.after_default_callbacks += [function]
```

Functions called when the default variables have their values, in a new game and after a load.

### `config.at_exit_callbacks`, `config.quit_callbacks`

```text
define config.quit_callbacks += [function]
```

Functions called when the player quits the game.

### `config.label_callback`, `config.label_callbacks`

```text
define config.label_callbacks += [function]
```

Functions called when the story reaches a label, with its name.

- `name`: The label's name.
- `abnormal`: False if the story came from the line above, True if it jumped or was called.

```renpy
init python:
    def reached(name, abnormal):
        store.visited.add(name)
default visited = set()
define config.label_callbacks += [reached]
```

### `config.scene_callbacks`

```text
define config.scene_callbacks += [function]
```

Functions called when a scene opens. renkatsu.current_scene() tells which one.

- `layer`: The layer that was cleared, "master" for the scene itself.

```renpy
init python:
    def opened(layer):
        if renkatsu.current_scene() == "school yard":
            renkatsu.map_time("evening")
define config.scene_callbacks += [opened]
```

### `config.clock_callbacks`

```text
define config.clock_callbacks += [function]
```

Functions called each time a clock statement changed the time, before the label on_clock.

```renpy
init python:
    def tired():
        store.energy = 3
define config.clock_callbacks += [tired]
```

### `config.statement_callbacks`

```text
define config.statement_callbacks += [function]
```

Functions called before each statement of the story, with its kind.

- `name`: The kind, such as "say", "menu", "scene" or "jump".

### `config.python_callbacks`

```text
define config.python_callbacks += [function]
```

Functions called after each line and block of Python in the story.

### `config.start_interact_callbacks`

```text
define config.start_interact_callbacks += [function]
```

Functions called each time the game is about to wait for the player.

### `config.interact_callbacks`

```text
define config.interact_callbacks += [function]
```

Functions called each time the game waits for the player, and again when a button changed something.

### `config.character_callback`, `config.all_character_callbacks`

```text
define config.all_character_callbacks += [function]
```

Functions told how each line appears. The first name is for characters with no callback of their own, the second for every line.

- `event`: "begin", "show", "show_done", "slow_done" when the letters are all there, or "end".
- `interact`: Whether the line waits for the player.
- `what`: The words.
- `start`: The letter this part of the line starts at.
- `end`: The letter this part of the line ends at.
- `last_segment`: Whether this is the last part. A {w} or {p} ends one.

```renpy
init python:
    def typing(event, **kwargs):
        if event == "show":
            store.typing_now = True
        elif event == "slow_done":
            store.typing_now = False
default typing_now = False
define config.all_character_callbacks += [typing]
```

### `config.history_callbacks`

```text
define config.history_callbacks += [function]
```

Functions called with each line that is added to the history.

- `entry`: The line, with who and what. What is set on it is kept.

### `config.nointeract_callbacks`

```text
define config.nointeract_callbacks += [function]
```

Functions called when a line is said that does not wait for the player, such as the question of a menu.

### `config.voice_tag_callback`

```text
define config.voice_tag_callback = function
```

Called with the voice_tag of who speaks, in place of Ren'Py's own that gives the voice its tag.

- `voice_tag`: The one the character is made with, or None.

### `config.say_arguments_callback`

```text
define config.say_arguments_callback = function
```

A function that can change how each line is said. It gives the arguments back.

- `who`: The character who speaks.

```renpy
init python:
    def quoted(who, *args, **kwargs):
        if who.name:
            kwargs["what_prefix"] = "- "
        return args, kwargs
define config.say_arguments_callback = quoted
```

### `config.menu_arguments_callback`

```text
define config.menu_arguments_callback = function
```

A function that can change how each menu is shown. It gives the arguments back.

### `config.say_menu_text_filter`

```text
define config.say_menu_text_filter = function
```

A function that can change the words of each line and choice of the script. It gives the words back.

```renpy
define config.say_menu_text_filter = lambda text: text.replace("--", "-")
```

### `gui`

```text
gui.name
```

The sizes and colours of the built-in menus.

### `preferences`

```text
preferences.name
```

The player's settings, such as preferences.text_cps.

### `extend`

```text
extend "words"
```

Goes on with the line before, in the same box.

### `dissolve`

```text
with dissolve
```

The new picture comes through the old one, in half a second. Dissolve(seconds) is one of another length.

```renpy
scene school yard with dissolve
```

### `fade`

```text
with fade
```

The picture goes to black and comes back as the new one, in a second. Fade(0.3, 0.2, 0.8) is one of other lengths.

```renpy
scene school yard with fade
```

### `pixellate`

```text
with pixellate
```

The old picture breaks into squares, which become the new one.

### `blinds`, `squares`

```text
with blinds
```

The new picture comes in strips, as through blinds, or in small squares.

### `wipeleft`, `wiperight`, `wipeup`

Also `wipedown`.

```text
with wipeleft
```

An edge goes over the screen that way, with the new picture behind it.

### `slideleft`, `slideright`, `slideup`

Also `slidedown`, `slideawayleft`, `slideawayright`, `slideawayup`, `slideawaydown`.

```text
with slideleft
```

The new picture slides in that way over the old one. With away, the old one slides off the new one.

### `pushleft`, `pushright`, `pushup`

Also `pushdown`.

```text
with pushleft
```

The new picture pushes the old one out that way.

### `irisout`, `irisin`

```text
with irisout
```

The new picture opens from the middle of the screen, or the old one closes to it.

### `vpunch`, `hpunch`

```text
with vpunch
```

Shakes the picture for a moment, up and down or from side to side.

```renpy
"It hits the wall." with vpunch
```

### `move`, `ease`, `zoomin`

Also `zoomout`, `zoominout`, `moveinright`, `moveinleft`, `moveintop`, `moveinbottom`, `moveoutright`, `moveoutleft`, `moveouttop`, `moveoutbottom`, `easeinright`, `easeinleft`, `easeintop`, `easeinbottom`, `easeoutright`, `easeoutleft`, `easeouttop`, `easeoutbottom`.

```text
with move
```

Moves the pictures that changed to their new places, or in from a side, or out to one. The 3D scene changes at once.

```renpy
show rin smile at left with move
```

### `left`, `right`, `center`

Also `truecenter`, `top`, `topleft`, `topright`, `offscreenleft`, `offscreenright`, `reset`, `default`.

```text
at left
```

Where a picture stands. left, right and center are at the bottom of the screen, truecenter is in the middle. reset puts everything back, and default is where a picture is that has no place.

```renpy
show rin smile at right
```

### `nvl`, `adv`

```text
kind=nvl
```

How a character's lines show: adv in the text box, nvl on a page that fills with lines.

```renpy
define n = Character(kind=nvl)
```

### `config.enter_transition`, `config.exit_transition`, `config.intra_transition`

```text
define config.enter_transition = transition
```

What the game menu opens with, closes with, and changes its page with. None shows it at once.

```renpy
define config.enter_transition = Dissolve(0.4)
```

### `config.main_game_transition`, `config.game_main_transition`, `config.end_splash_transition`

Also `config.end_game_transition`, `config.after_load_transition`.

```text
define config.end_game_transition = transition
```

What a menu opens with from the main menu, what the main menu shows with after a game is left, after the splash screen and after the story ends, and what a loaded game shows with.

```renpy
define config.end_game_transition = Fade(1.0, 0.5, 1.0)
```

### `config.enter_yesno_transition`, `config.exit_yesno_transition`

```text
define config.enter_yesno_transition = transition
```

What a question, such as whether to quit, comes and goes with.

### `config.with_callback`

```text
define config.with_callback = function
```

A function that can change the transition of each with statement. It gets it and the one of the statement it belongs to, and gives a transition back.

### `renkatsu`

```text
renkatsu.name(...)
```

The 3D scene from Python: each function does what the statement of the same name does.

```renpy
$ renkatsu.actor("rin").pose("Sit", blend=0.3)
```

### `renkatsu.credits`

```text
renkatsu.credits
```

The text that names who made the icons for places and events. A game that shows them has to show it somewhere, such as in its credits.

```renpy
label end:
    "[renkatsu.credits]"
```

### `renkatsu.clock`

```text
renkatsu.clock
```

The clock of the game: its time, day and weekday, hour and minute, the text of the hour such as 13:30, all its times, and advance, set and next_day, which do what the statements do.

```renpy
label start:
    "It is [renkatsu.clock.time] on [renkatsu.clock.weekday]."
```

### `renkatsu.timeline`

```text
renkatsu.timeline.play(marker, to, loop, wait)
```

The scene's Timeline, with play, loop, wait, stop and seek. Its section is the marker that plays.

- `marker`: Where to start.
- `to`: The marker to stop at.
- `loop`: Starts again at the end.
- `wait`: The story waits for the end.
