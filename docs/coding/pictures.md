# Pictures and movement

A story can show 2D pictures beside its 3D characters: a drawn
background, a character, a title, snow. They work as in Ren'Py.

## Showing a picture

Put the files in `Story/images`. A file's name is the picture's name:
`Story/images/rin smile.png` is `rin smile`. PNG, JPEG and WebP files
work.

```renpy
label start:
    scene bg street
    show rin smile at left
    "Good morning."
    show rin angry
    "Or not."
    hide rin
```

- `scene` takes everything away and shows the picture behind the rest.
- `show` puts it in front. The first word is who or what it is: `rin
  angry` takes the place of `rin smile`.
- `at` says where: `left`, `center`, `right`, `truecenter`, `top`,
  `topleft` or `topright`.
- `zorder 5` and `behind rin` change what is in front.
- `show text "Three years later"` shows words in the same way.

A picture can also be named in the script, which makes room for colours
and for pictures made from others:

```renpy
image white = "#fff"
image street night = Transform("bg street", matrixcolor=TintMatrix("#6070c0"))
image petals = SnowBlossom("petal", count=30, fast=True)
```

## Pictures and the 3D scene

- `scene school yard` opens the 3D scene of that name. If there is none,
  it shows the picture of that name.
- Over a 3D scene, pictures lie in front of it.
- After `scene bg street`, the picture is the background, and 3D
  characters stand in front of it, lit as in the 3D scene that was open.
- `behind` with a 3D character's name puts a picture behind the 3D view.
  It shows where nothing 3D is, so use it over a picture's `scene`.

## Movement

A block under `show` or a `transform` moves a picture. Each line takes its
seconds and then the values to reach:

```renpy
transform sway:
    ease 0.6 rotate 8
    ease 0.6 rotate -8
    repeat

label start:
    show rin smile at left, sway
    show moon:
        xalign 0.8 yalign 0.0 alpha 0.0
        linear 2.0 alpha 1.0 yalign 0.2
    "The moon comes up."
```

- `linear` goes evenly, `ease` slowly at both ends, `easein` slowly at
  the end and `easeout` slowly at the start.
- Values: `xpos`, `ypos`, `xalign`, `yalign`, `xoffset`, `yoffset`,
  `zoom`, `xzoom`, `yzoom`, `rotate`, `alpha`, `additive`, `blur`,
  `matrixcolor`, `crop`, `xsize`, `ysize`, `fit`, `xtile`, `xpan` and more.
- `pause`, `repeat`, `parallel`, `block`, `choice` and `on hide` work as
  in Ren'Py.

3D characters are moved by `animate` and `timeline` instead. See
[Characters and scenes](scenes.md).

## Moving the whole picture

`camera` moves everything together, the 3D scene too. This shakes the
screen for as long as it is there:

```renpy
transform quake:
    linear 0.05 xoffset 14 yoffset -9
    linear 0.05 xoffset -12 yoffset 8
    linear 0.05 xoffset 7 yoffset 11
    repeat

label start:
    camera at quake
    "The ground shakes."
    camera
    "It is over."
```

`camera` with `zoom`, `rotate`, `blur` or `matrixcolor` zooms, tilts,
blurs or colours it. For one short shake, `with vpunch` or `with hpunch`
is enough. A black edge can show while it moves: `zoom 1.03 align (0.5,
0.5)` in the block hides it.

## Transitions that move

```renpy
show rin smile at right with move
show aki with moveinleft
hide aki with moveoutright
```

`move` brings a picture to its new place. The others bring it in from a
side or take it out. `ease`, `easeinleft` and `easeoutright` do the same,
slower at the ends.

## What does not work yet

- `layeredimage`, films and side images
- Depth: `perspective` and `zpos`
- Shaders and meshes of a project's own
- Movement on screens: what a screen shows is placed, but stays there

The Console says so when a story uses one.
