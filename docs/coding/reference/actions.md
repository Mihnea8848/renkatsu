<!-- Made from crates/rk-script/src/reference.txt by its test docs.rs. Change it there. -->

# Actions

What a button, a key or a timer of a screen can do. The Story panel shows the same texts while you write.

## `Jump`

```text
Jump(label)
```

Goes to a label.

- `label`: The label's name, in quotes.

```renpy
screen a():
    textbutton "Leave" action Jump("gate")
```

## `Call`

```text
Call(label, arguments ...)
```

Goes to a label, and comes back at its return.

- `label`: The label's name, in quotes.

## `Return`

```text
Return(value)
```

Closes the screen that call screen opened, with an answer.

- `value`: What the variable _return holds afterwards.

```renpy
screen a():
    textbutton "Yes" action Return(True)
```

## `Show`, `ShowTransient`, `ToggleScreen`

```text
Show(screen, transition, arguments ...)
```

Shows a screen. ShowTransient closes it again when the story goes on, ToggleScreen when it shows already.

- `screen`: The screen's name, in quotes.
- `transition`: The transition to show with.

## `Hide`

```text
Hide(screen, transition)
```

Takes a screen away. Without a name, the one the button is in.

- `screen`: The screen's name, in quotes.
- `transition`: The transition to hide with.

## `SetVariable`

```text
SetVariable(name, value)
```

Gives a variable another value.

- `name`: The variable's name, in quotes.
- `value`: The new value.

```renpy
screen a():
    textbutton "Reset" action SetVariable("points", 0)
```

## `ToggleVariable`

```text
ToggleVariable(name, true_value, false_value)
```

Turns a variable on and off.

- `name`: The variable's name, in quotes.
- `true_value`: What on is, if not True.
- `false_value`: What off is, if not False.

## `CycleVariable`

```text
CycleVariable(name, values, reverse, loop)
```

Goes to the next of some values with each click.

- `name`: The variable's name, in quotes.
- `values`: A list of values.

## `IncrementVariable`

```text
IncrementVariable(name, amount)
```

Adds to a variable.

- `name`: The variable's name, in quotes.
- `amount`: How much, 1 when not given.

## `SetScreenVariable`, `SetLocalVariable`

```text
SetScreenVariable(name, value)
```

Gives a variable of the screen another value.

- `name`: The variable's name, in quotes.
- `value`: The new value.

## `ToggleScreenVariable`, `ToggleLocalVariable`

```text
ToggleScreenVariable(name, true_value, false_value)
```

Turns a variable of the screen on and off.

- `name`: The variable's name, in quotes.

## `CycleScreenVariable`, `CycleLocalVariable`, `IncrementScreenVariable`

Also `IncrementLocalVariable`.

```text
CycleScreenVariable(name, values)
```

Changes a variable of the screen with each click.

- `name`: The variable's name, in quotes.

## `SetField`, `ToggleField`, `CycleField`

Also `IncrementField`.

```text
SetField(object, field, value)
```

Changes a value that an object holds.

- `object`: The object.
- `field`: The value's name, in quotes.
- `value`: The new value.

## `SetDict`, `ToggleDict`, `CycleDict`

Also `IncrementDict`.

```text
SetDict(dict, key, value)
```

Changes a value in a dictionary or a list.

- `dict`: The dictionary.
- `key`: Where in it.
- `value`: The new value.

## `AddToSet`, `RemoveFromSet`, `ToggleSetMembership`

```text
AddToSet(set, value)
```

Puts something into a set or a list, or takes it out.

- `set`: The set or list.
- `value`: What goes in or out.

## `Function`

```text
Function(callable, arguments ...)
```

Calls a function of the scripts.

- `callable`: The function, without brackets.

```renpy
screen a():
    textbutton "Ring" action Function(renpy.notify, "Ding")
```

## `If`

```text
If(condition, true, false)
```

One of two actions, by a condition.

- `true`: What to do when it is true.
- `false`: What to do when not. Without it the button takes no clicks.

## `SelectedIf`, `SensitiveIf`, `InvertSelected`

```text
SelectedIf(condition)
```

Whether a button shows as chosen or takes clicks, beside its other actions.

## `NullAction`

```text
NullAction()
```

Does nothing, but lets a button react to the pointer.

## `Notify`

```text
Notify(message)
```

Shows a short message for a moment.

- `message`: The words.

## `Rollback`, `RollForward`

```text
Rollback()
```

Goes a step back in the story, or forward again.

## `Skip`, `HoldSkip`

```text
Skip(fast, confirm)
```

Starts skipping what was read before, or stops.

- `fast`: Goes to the next choice at once.
- `confirm`: Asks first.

## `ShowMenu`

```text
ShowMenu(screen)
```

Opens the game's menu at a screen, such as "save", "load" or "preferences".

- `screen`: The screen's name, in quotes.

## `Start`

```text
Start(label)
```

Starts a new game.

- `label`: Where it begins, "start" when not given.

## `Continue`

```text
Continue()
```

Goes on from the newest save.

- `confirm`: Asks first when a game is on.

## `MainMenu`

```text
MainMenu(confirm)
```

Goes back to the main menu.

- `confirm`: Asks first.

## `Quit`

```text
Quit(confirm)
```

Closes the game.

- `confirm`: Asks first.

## `Confirm`

```text
Confirm(prompt, yes, no)
```

Asks the player before doing something.

- `prompt`: The question.
- `yes`: What to do on Yes.
- `no`: What to do on No.

```renpy
screen a():
    textbutton "Give up" action Confirm("Give up now?", yes=Jump("ending"))
```

## `FileSave`, `FileLoad`, `FileDelete`

Also `FileAction`.

```text
FileSave(slot)
```

Saves to a slot, loads from it, or empties it. FileAction does what the screen it is in is for.

- `name`: The slot.
- `confirm`: Asks first when something would be lost.
- `page`: The page, if not the one that shows.

## `QuickSave`, `QuickLoad`

```text
QuickSave()
```

Saves to the quick slots, or loads the newest of them.

- `message`: What is shown after saving.

## `FilePage`, `FilePageNext`, `FilePagePrevious`

```text
FilePage(page)
```

Shows another page of saves.

- `page`: A number, "auto" or "quick".

## `Preference`

```text
Preference(name, value)
```

One of the player's settings, for a button or a bar.

- `name`: Such as "text speed", "music volume", "display", "wait for voice" or "voice sustain".
- `value`: What a button sets it to, such as "fullscreen".

```renpy
screen a():
    bar value Preference("music volume")
```

## `SetMixer`, `SetMute`, `ToggleMute`

```text
SetMixer(mixer, volume)
```

How loud a kind of sound is, or whether it is heard.

- `mixer`: "music", "sfx" or "voice".
- `volume`: From 0 to 1.

## `Play`, `Queue`

```text
Play(channel, file)
```

Plays a sound file. Queue plays it after the one that plays now. The button of music is selected while it plays.

- `channel`: "music", "sound", "audio" or a channel of the project.
- `file`: A sound file, such as "Sounds/theme.ogg".
- `selected`: Whether the button shows that its file plays.

```renpy
screen music_room():
    textbutton "Theme" action Play("music", "Sounds/theme.ogg")
```

## `Stop`, `PauseAudio`

```text
Stop(channel)
```

Stops what plays on a channel. PauseAudio holds it.

- `channel`: "music", "sound" or a channel of the project.
- `value`: True holds it, False lets it go on, "toggle" changes between the two.

## `SetCharacterVolume`

```text
SetCharacterVolume(voice_tag)
```

How loud one character's voice is, for a bar, or for a button with a volume.

- `voice_tag`: The voice_tag the character is made with.
- `volume`: From 0 to 1.

```renpy
screen voices():
    bar value SetCharacterVolume("rin")
```

## `SetVoiceMute`, `ToggleVoiceMute`

```text
ToggleVoiceMute(voice_tag)
```

Whether one character's voice is heard.

- `voice_tag`: The voice_tag the character is made with.
- `mute`: True silences it, False lets it be heard.
- `invert`: The button is selected while the voice is heard.

```renpy
screen voices():
    textbutton "Rin" action ToggleVoiceMute("rin", invert=True)
```

## `PlayCharacterVoice`

```text
PlayCharacterVoice(voice_tag, sample)
```

Plays a file as loud as a character's voice is, so that the player hears what they set.

- `voice_tag`: The voice_tag the character is made with.
- `sample`: A sound file, such as "Sounds/rin_01.ogg".
- `selected`: The button shows that its file plays.

```renpy
screen voices():
    textbutton "Test" action PlayCharacterVoice("rin", "Sounds/rin_01.ogg")
```

## `VoiceReplay`

```text
VoiceReplay()
```

Plays the voice of the line that shows again.

```renpy
screen again():
    textbutton "Again" action VoiceReplay()
```

## `With`

```text
With(transition)
```

Changes the picture with a transition.

> The change shows at once for now.

## `RestartStatement`

```text
RestartStatement()
```

Runs the statement that shows now from its start.

## `Help`, `Screenshot`, `HideInterface`

Also `OpenURL`, `Language`, `Replay`, `EndReplay`, `RollbackToIdentifier`, `AudioPositionValue`.

```text
OpenURL(address)
```

An action of Ren'Py.

> Buttons with this action take no clicks yet.
