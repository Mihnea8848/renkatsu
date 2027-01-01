# Coming from Ren'Py

Renkatsu reads Ren'Py's script language, with its own reader and with
Python 3.12. If you know Ren'Py 8, you know most of this already.

## What is the same

Dialogue, menus, labels, `define` and `default`, `init python`,
`python early`, `persistent`, pictures and their movement, transitions,
music, sounds and voices, text tags, the screen language with its actions
and styles, saves, rollback, skipping, `config` callbacks and statements of
your own.

## What differs

| In Ren'Py | In Renkatsu |
|---|---|
| `.rpy` files in `game/` | `.rks` files in `Story/` |
| `scene bg room` shows a picture | The same, and `scene room` opens a 3D scene of the project |
| `show eileen happy` shows a picture | The same, and `show rin happy` shows a 3D character when an `actor` block names it |
| Pictures in `game/images` | Pictures in `Story/images` |
| Sounds in `game/audio` | Sounds in `Sounds`, or in `audio` beside it |
| Python modules beside the scripts | Also in `Scripts/`, and what they make rolls back too |
| Packages in `game/python-packages` | Packages in `Scripts/python-packages` |
| `gui.rpy` and `screens.rpy` in each project | Built in. Customise copies them |
| Without `config.window` the text box goes with each line | It stays while people talk, as with `define config.window = "auto"` |

Ren'Py's stock `gui.rpy` and `screens.rpy` work when saved as `.rks`.

`.rpyc` and `.rpa` files are not read.

## What does not work yet

These are read, but the game does not do them yet:

- `layeredimage`, films, side images, and movement on screens
- Depth, shaders and meshes in transforms: `perspective`, `zpos`,
  `shader`, `mesh`
- Translations, `testcase` and gamepads
- Exporting a game

The editor says so too, in the help of each word.
