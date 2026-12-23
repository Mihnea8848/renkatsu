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

### `renkatsu.map_time`

```text
renkatsu.map_time(time)
```

Changes the time of day of the map.

- `time`: "day", "evening" or "night".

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

### `Dissolve`, `Fade`, `Pixellate`

Also `ImageDissolve`, `MoveTransition`, `CropMove`, `PushMove`, `ComposeTransition`.

```text
Dissolve(seconds)
```

Makes a transition of its own length.

> The change shows at once for now.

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

### `dissolve`, `fade`, `pixellate`

Also `move`, `ease`, `zoomin`, `zoomout`, `zoominout`, `vpunch`, `hpunch`, `blinds`, `squares`, `moveinright`, `moveinleft`, `moveintop`, `moveinbottom`, `moveoutright`, `moveoutleft`, `moveouttop`, `moveoutbottom`, `easeinright`, `easeinleft`, `easeintop`, `easeinbottom`, `easeoutright`, `easeoutleft`, `easeouttop`, `easeoutbottom`, `wipeleft`, `wiperight`, `wipeup`, `wipedown`, `slideleft`, `slideright`, `slideup`, `slidedown`.

```text
with dissolve
```

A transition: how one picture changes into the next.

> The change shows at once for now.

```renpy
scene school yard with dissolve
```

### `renkatsu`

```text
renkatsu.name(...)
```

The 3D scene from Python: each function does what the statement of the same name does.

```renpy
$ renkatsu.actor("rin").pose("Sit", blend=0.3)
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
