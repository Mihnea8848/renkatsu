# Coming from Ren'Py

Renkatsu reads Ren'Py's script language, with its own reader and with
Python 3.12. If you know Ren'Py 8, you know most of this already.

## What is the same

Dialogue, menus, labels, `define` and `default`, `init python`,
`python early`, `persistent`, text tags, the screen language with its
actions and styles, saves, rollback, skipping, `config` callbacks and
statements of your own.

## What differs

| In Ren'Py | In Renkatsu |
|---|---|
| `.rpy` files in `game/` | `.rks` files in `Story/` |
| `scene bg room` shows a picture | `scene room` opens a 3D scene of the project |
| `show eileen happy` shows a picture | `show rin happy` shows a 3D character, named in an `actor` block |
| Python modules beside the scripts | Also in `Scripts/`, and what they make rolls back too |
| Packages in `game/python-packages` | Packages in `Scripts/python-packages` |
| `gui.rpy` and `screens.rpy` in each project | Built in. Customise copies them |

Ren'Py's stock `gui.rpy` and `screens.rpy` work when saved as `.rks`.

`.rpyc` and `.rpa` files are not read.

## What does not work yet

These are read, but the game does not do them yet:

- Music, sounds and voices from a script: `play`, `queue`, `stop` and
  `voice`. The sounds of a scene's Timeline do play
- Transitions. After `with`, the change shows at once
- 2D pictures: `image`, `layeredimage` and moving `transform`s
- `window` and `nvl`
- Translations, `testcase` and gamepads
- Exporting a game

The editor says so too, in the help of each word.
