# Music, sounds and voices

A story can play music, sounds, and a voice for each line. It works as in
Ren'Py.

## Sound files

Put the files in the project's `Sounds` folder. Opus, Ogg Vorbis, MP3,
MP2, FLAC and WAV files work. Opus is the smallest for the same quality.

A file is named in one of three ways:

- by its path: `"Sounds/town/theme.ogg"`
- by its path inside `Sounds`: `"town/theme.ogg"`
- by its name alone, without quotes and in small letters: `theme`. This
  works for names made of letters, digits and `_`.

The editor offers the files of the project while you type, and marks one
that is not there.

## Music

```renpy
label start:
    play music theme fadein 1.0
    "The town wakes up."
    play music "night.ogg" fadeout 2.0 fadein 1.0
    "Evening comes."
    stop music fadeout 2.0
    "It is quiet."
```

Music starts again at its end until it is stopped or replaced.

- `fadein` is how many seconds it takes to get loud. `fadeout` is how many
  seconds the music before it, or the one that stops, takes to end.
- `noloop` plays it once.
- `volume 0.5` makes it quieter than the player's own volume.
- `if_changed` lets the same music go on instead of starting it over.
- A list plays one file after another:
  `play music ["intro.ogg", "theme.ogg"]`.
- `queue music "night.ogg"` waits until the one that plays now is over.
- `"<from 2 to 8>theme.ogg"` plays a part of a file. `"<loop 4>theme.ogg"`
  plays it whole, then again from second 4.

When the player goes back or loads a save, the music of that line comes
back too.

## Sounds

```renpy
label door:
    play sound "bell.wav"
    "A bell rings as you open the door."
    play audio "steps.ogg"
    play audio "rain.ogg" volume 0.4
    "Rain falls outside."
```

`sound` plays one sound at a time. On `audio`, sounds play over each
other.

For a sound that goes on beside the music, add a channel:

```renpy
init python:
    renpy.music.register_channel("ambience", "sfx", loop=True)

label park:
    play ambience "birds.ogg" fadein 2.0
    "Birds sing."
    stop ambience fadeout 2.0
    return
```

`"sfx"` is the volume of the player that it goes by. `"music"` and
`"voice"` are the others.

## Voices

`voice` belongs to the line after it:

```renpy
define r = Character("Rin", image="rin")

label morning:
    voice "voice/rin_01.ogg"
    r "Good morning."
    voice "voice/rin_02.ogg"
    r "Did you sleep well?"
    voice sustain
    "She waits for an answer."
```

- The voice ends when the player goes on. `voice sustain` lets it play
  through the next line.
- The mouth of a 3D character moves with the voice, when the character has
  an `image` that an `actor` block names.
- When the game goes on by itself, it waits for the voice to end.
- The History screen has a button beside each line with a voice, which
  plays it again.

### Voices without a statement for each line

With many voiced lines, name the files after the lines:

```renpy
define config.auto_voice = "voice/{id}.ogg"

label noon:
    r "Shall we eat?" id noon_01
    r "I made lunch." id noon_02
```

The first line plays `Sounds/voice/noon_01.ogg`. A line without `id` goes
by the name Ren'Py gives it, such as `noon_4e73b00f`, so the voices of a
Ren'Py game fit without a change. A line without a file has no voice.

### A volume for each character

`Character("Rin", voice_tag="rin")` gives a voice a tag. A screen of the
project can then let the player change it:

```renpy
screen voices():
    frame:
        align (0.5, 0.5)
        vbox:
            text "Rin"
            bar value SetCharacterVolume("rin")
            textbutton "Mute" action ToggleVoiceMute("rin")
```

## Menus and buttons

```renpy
define config.main_menu_music = "theme.ogg"
define config.game_menu_music = "quiet.ogg"

style button:
    hover_sound "tick.wav"
    activate_sound "click.wav"
```

The music of the game comes back when its menu closes.

## From Python

`renpy.music` and `renpy.sound` do the same from Python, and more: they
change the volume or the side of a channel while it plays, and tell what
plays.

```renpy
label cave:
    play music theme
    $ renpy.music.set_volume(0.3, delay=1.0)
    "The music is far away in here."
    $ renpy.music.set_volume(1.0, delay=1.0)
    "Daylight again."
```

This makes the music quieter while someone speaks:

```renpy
init python:
    def quieter(event, info, **kwargs):
        renpy.music.set_volume(0.4 if event == "play" else 1.0, 0.3)

define config.voice_callbacks += [quieter]
```

## See also

- [Statements](reference/statements.md): `play`, `queue`, `stop`, `voice`
- [Python](reference/python.md): the functions and settings
- [Pictures and movement](pictures.md)
