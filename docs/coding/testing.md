# Playing and testing

## In the studio

| Key | Plays |
|---|---|
| F5 | From the start |
| F6 | From where the story shows the open scene |
| Ctrl+F5 | From the line the cursor is at |
| Shift+F5 | Stops the game |

To play from a line, the story runs from its start to that line without
showing anything, so variables, characters and the scene are as they would
be there. All the code on the way runs. At a choice it takes the shortest
way to the line.

The game plays the scripts as they were when it started. Stop gives the
scene back as it was.

The viewport's header sets the size the game plays at, and the arrow beside
the game's Play chooses between the viewport and a window of its own.

## Trust

A story can run any code on your computer, with your rights. So the first
play of a project asks whether you trust it. Say yes only to projects whose
makers you trust. Until then the scripts can be read, written and checked,
as none of that runs them.

## Errors

- **While you write**, a mistake is underlined. Rest the pointer on it, or
  press Ctrl+. on its line, to read what is wrong and what puts it right.
- **When you play**, all scripts are read first. A line that can not be
  read stops the start, and is shown with its place.
- **While the game plays**, an error in Python stops it. The panel opens
  the line, in a script or in a Python file, and the Console has the whole
  report.

These come up most:

| What it says | What it often is |
|---|---|
| `name 'x' is not defined` | A spelling mistake, or a `default` that is missing |
| `No module named 'Bag'` | The file is `bag.py`: capitals count |
| `The if statement needs lines under it, further in` | The lines under a colon are not indented |
| `a save can not hold ...` | A file, a module or a `lambda` is in a variable of the story |

## Without the studio

`renkatsu-player` comes with Renkatsu and plays a project by itself:

```sh
renkatsu-player --project path/to/project
```

With `--headless` it opens no window. It writes each line and takes the
first of the choices, and ends with an error if the story stops with one.
That makes it a quick check after each change, also on a server:

```sh
renkatsu-player --project path/to/project --headless --trust-once
```

| Option | What it does |
|---|---|
| `--from LABEL` | Starts at this label |
| `--from-line FILE:LINE` | Starts at a line, such as `Story/script.rks:12` |
| `--until LABEL` | With `--headless`, stops at this label. Not reaching it is an error |
| `--trust-once` | Trusts the project for this run only |
| `--size 1280x720` | The window's size |

`--help` lists all of them.

## Saves while testing

The studio keeps a project's saves in Renkatsu's data folder
(`~/.local/share/renkatsu/saves` on Linux, `%LOCALAPPDATA%\Renkatsu\saves`
on Windows), in a folder that Project Settings names. A save made before you changed the scripts still loads: the
story goes on from the nearest place that still exists.
