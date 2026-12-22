# Writing stories

A project can hold a story: what the characters say, the choices the
player has, and what happens in the scene meanwhile. Stories are written
in Ren'Py's language, in files that end in `.rks`, with a few statements
of Renkatsu's own for characters and scenes in 3D. You write and play them
in Renkatsu Studio.

<p align="center">
  <img src="images/story.png" alt="A story in the Story panel, playing in the viewport beside it" width="900">
</p>

## Your first story

1. Open a project and, in Content, open the `Story` folder.
2. Choose New script, and open it with a double-click.
3. Write the script below, and press F5 to play it.

```renpy
define r = Character("Renkatsu-Chan", color="#f08d00")

label start:
    "The bell rang a while ago, and the classroom is almost empty."
    r "You came!"

    menu:
        "Of course I did.":
            r "Then let's go."
        "I was only passing by.":
            r "Sure you were."

    return
```

A story starts at `label start`. A line in quotes is told by nobody, and
a name before it says who speaks. `menu` gives the player a choice. The
blocks under a line are indented by four spaces.

The first play of a project asks whether to trust it, because a story can
run code on your computer.

## Characters

An `actor` block names a character of the project, with the looks the
story can ask for:

```renpy
define r = Character("Rin", image="rin")

actor rin:
    card "Characters/Rin.png"
    expression happy = face(eyes=1, mouth=1)
    expression shy = face(eyes=3, mouth=6, blush=0.8)
    outfit sport = 2
    pose sit = "Sit"

label start:
    show rin happy
    r "Hello."
    r shy "Do I look all right?"
    show rin sport at spot("Door")
    hide rin
    return
```

If the scene holds a character with the actor's name, the story uses that
one. Otherwise `show` adds the character from its card. `spot` takes the
name of a flag or an object of the scene. With `image="rin"`, a look can
be written in the line that is said.

## Scenes

`scene` opens a scene of the project by its file's name in small letters.
The scenes, cameras, lights, doors and markers have the names you gave
them in the studio:

```renpy
label gate:
    scene school yard
    shot "Close up" move 1.5 ease
    light "Lamp" intensity 0.5 over 1.0
    door "Hall door" open
    timeline play "enter" to "greet" wait
    "She waves."
    return
```

| Statement | What it does |
|---|---|
| `clothes rin top off` | Puts a piece of clothing on, half on or off |
| `pose rin "Sit" blend 0.3` | Puts a character in a pose of the project |
| `animate rin "Wave" loop` | Plays an animation of the project |
| `face rin eyes 3 blush 0.5` | Changes single values of a face |
| `look rin at camera` | Turns the eyes and the neck |
| `shot "Front"` | Shows the scene from one of its cameras |
| `light "Lamp" off` | Changes a light |
| `door "Hall door" open` | Opens or closes a door of the map |
| `prop "Vase" hide` | Shows, hides or moves an item |
| `map time evening` | Changes the time of day of the map |
| `timeline play "enter" wait` | Plays the Timeline between two markers |

## Variables and Python

`default` gives a variable its first value, and `$` runs a line of Python.
Saves keep the variables, and going back in the story takes changes back.

```renpy
default points = 0

init python:
    def praise(name, times=2):
        return ", ".join([name] * times) + "!"

label start:
    $ points += 3
    if points > 2:
        "You have [points] points. [praise('Rin')]"
    else:
        "Not yet."
    jump ending

label ending:
    "The end."
    return
```

The Python is a complete Python 3.12 that comes with Renkatsu.

## The Story panel

The panel sits beside the viewport or takes its place; a button in its
toolbar switches. Edit, Preferences, Script editor changes the colours and
the text size.

- **Suggestions** show while you type, with an explanation. Ctrl+Space
  opens them.
- **Every word is explained** when the pointer rests on it, or with Ctrl+.
  at the cursor.
- **Errors** are underlined while you write. Rest the pointer on one, or
  press Ctrl+. on its line, to read what is wrong and to put it right with
  a click. The Console lists the errors of every script.
- **Names** can be followed: F12 goes to where one is defined, Shift+F12
  lists its uses, and F2 renames it in every script.
- **Find** with Ctrl+F, replace with Ctrl+H, and search every script with
  Ctrl+Shift+F.

Help, Keyboard shortcuts (F1) lists all of its keys under Story.

## Playing

| Key | Plays |
|---|---|
| F5 | From the start |
| F6 | From where the story shows the open scene |
| Ctrl+F5 | From the line the cursor is at |
| Shift+F5 | Stops the game |

To play from a line, the story first runs from its start to that line
without showing anything, so its variables and characters are as they
would be there. The code on the way runs too. At a choice it takes the
shortest way to the line.

The panel follows the game and marks its line. You can go on writing
meanwhile; the game plays the scripts as they were when it started. An
error that stops the game is explained at its line.

The arrow beside the game's Play chooses whether it plays in the viewport
or in a window of its own. `renkatsu-player --project FOLDER` plays a
project without the studio.

## The game's interface

Edit, Project Settings, User Interface has four looks for the text box,
the choices and the menus, and their accent colour. Customise copies their
screens into the `Story` folder, written in Ren'Py's screen language, to
change as you like.

## What does not work yet

These are read, but the game does not do them yet:

- Music, sounds and voices from a script (`play`, `queue`, `stop`,
  `voice`). The sounds of a scene's Timeline do play
- Transitions: after `with`, the change shows at once
- 2D pictures, `window` and `nvl`
- Exporting a game
