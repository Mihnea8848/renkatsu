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

The Visual novel template has a longer one to look into and change: three
places, a clock, a map, and a character who is somewhere else at each time of
the day. Choose it for a new project, or add it to one without a story with
File, Add template. It uses the bedroom, the courtyard and the library of the
game. Without Koikatsu or Starter Content its scenes start empty, and the story
plays all the same.

A story starts at `label start`. A line in quotes is told by nobody, and
a name before it says who speaks. `menu` gives the player a choice. The
blocks under a line are indented by four spaces.

The first play of a project asks whether to trust it, because a story can
run code on your computer.

## Go on from here

- [The story language](coding/language.md): choices, variables, conditions
  and labels
- [Characters and scenes](coding/scenes.md): show characters, change their
  looks and poses, move the camera, and use lights, doors and the Timeline
- [A map with places](places.md): let the player choose where to go
- [The game's interface](coding/interface.md): the look of the text box and
  the menus, and screens of your own
- [Python in a project](coding/python.md): code in files of its own
- [What happens in the game](coding/callbacks.md) and
  [Statements of your own](coding/statements.md): for larger projects
- [Coming from Ren'Py](coding/renpy.md): what is the same, what differs and
  what does not work yet

## The Story panel

The panel sits beside the viewport or takes its place; a button in its
toolbar switches. Edit, Editor Preferences, Script Editor changes the colours and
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

[Playing and testing](coding/testing.md) has more, such as playing without
the studio and what the most common errors mean.
