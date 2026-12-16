# A story that uses every statement the story core reads on day one.
# Written for Renkatsu's tests; parsed the same by Ren'Py.

define e = Character("Eileen", image="eileen")
define 5 config.name = "Test"
define gui.text_size += 2
define narrator_list["x"] = 1
default points = 0
default persistent.seen = set()
init -2 python:
    import math

    def helper(a, b=2):
        return a + b
init offset = 1
init python in mystore:
    value = 3
python early:
    early_value = 1
image bg room = "bg_room.png"
image eileen happy:
    "eileen_happy.png"
transform slide(x=0.5):
    xalign x
init:
    $ inside = True
    define f = Character('Fred')
rpy monologue double

label start:
    scene bg room with fade
    scene
    scene onlayer master
    show eileen happy at left, slide(0.3) as eh behind f zorder 2 onlayer master with dissolve
    show expression "eileen" as e2
    show bg room:
        xalign 0.5
    hide eileen
    hide e2 with Dissolve(0.5)
    with None
    camera at slide
    show layer master at slide
    "Narration line."
    e "Plain line."
    e happy "Line with an attribute."
    e -happy sad @ angry "Temporary attributes."
    e "With a clause." with vpunch
    e "Pinned id." id start_a1b2c3d4
    e "Arguments."(what_color="#f00")
    e "No wait." nointeract
    "Eileen" "A string speaker."
    e.name "An expression speaker [points]."
    extend " and more."
    e """
    First paragraph of a monologue.

    Second paragraph.
    """
    $ points += 1
    $ multi = [1,
        2, 3]
    python:
        points += 2
    if points > 2 and helper(1):
        "Many points."
    elif points == 1:
        "One point."
    else:
        pass
    while points < 5:
        $ points += 1
    menu:
        "A caption."
        "Choice one":
            jump .local
        "Choice two" if points > 3:
            call chapter_two
        "Choice three" (tag="x") if True:
            call chapter_two(1, b=2) from _call_one
    menu named_menu(arg=1):
        e "Say inside a menu."
        set chosen
        with dissolve
        "Only choice":
            pass
    jump expression "chapter_" + "two"
    call expression "chapter_two" pass (1)
    play music "theme.ogg" fadein 1.0 loop
    play sound "click.ogg"
    play voice2 "line.ogg" volume 0.5
    queue music ["a.ogg", "b.ogg"] noloop
    stop music fadeout 2.0
    stop sound
    voice "e001.ogg"
    voice sustain
    pause 1.0
    pause
    window show
    window hide dissolve
    window auto
    nvl clear
    show screen preferences(_layer="screens") nopredict with dissolve
    call screen confirm("Sure?") as ask
    hide screen preferences
    return
label .local:
    return

label chapter_two(a=0, b=1):
    "Chapter two."
    return a + b

translate None strings:
    old "Plain line."
    new "Plain line, translated."
