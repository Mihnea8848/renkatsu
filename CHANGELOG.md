# Changelog

Each section is also the text of the matching GitHub release.

## Unreleased

### A new home page

The home page opens on the last project: its last scenes as cards with their own picture, who is in them, how long their Timeline is and when they were last worked on. A label in the corner says whether the game starts with the scene, a story shows it, or something it needs is missing. A click opens the project on that scene; other cards make a new scene or open the project settings. Without any project it shows a sample that opens with one click. The projects before it are listed below, and the newest posts stand beside them, with a mark on the ones not read yet.

Every scene has a picture now. One that was never saved with one gets it as soon as the scene is open and complete, and a scene with nothing in it shows its ground.

The window can be resized and maximized now, and what it shows grows with it. The column at the side folds to symbols, by itself in a small window, and tells when an update is ready or the Koikatsu folder is gone. Katsumi or Renka greets you on the home page, in another pose each time; Preferences, General chooses which, or leaves it to chance.

Everything on it moves gently: the logo, the boxes and the mascot come in one after another, pages fade into each other, rows make room as the window is resized, and a click on the mascot makes her hop into another pose. While nothing moves the window draws nothing, so it costs no power to leave it open.

Content is a page there as well: the packages in one table, to download, update, check or remove, and the Koikatsu folder under them.

### Projects and News

The Projects page lists every project beside the chosen one, which shows its picture and its last scenes. A click on a scene opens the project right there, and its settings are one button away. The News page has the newest post large over the earlier ones; an opened post stands beside the list, with a way back.

The pictures of projects and scenes are saved at twice the size, so they stay sharp in a large window. The Learn page is there, but empty for now.

### A new loading screen

A project that opens shows its own picture over the whole window, with what loads in a list and how far it is. The picture is the project's cover when it has one, else that of the scene; from the home page it grows out of the place that was clicked. A project without a picture shows Katsumi and Renka together, in one of six scenes, and Preferences, General can choose them for every project. Another scene of an open project loads in the window as it is, without making it smaller first.

### Create a New Project

A new project asks what it should start with, in a window of its own: a ready scene, a visual novel, only the lights, or nothing at all, each with its picture. The ready scene is a shrine at dusk with two characters, four cameras and a short story whose script explains itself in comments; until its package is installed it is Renkatsu-Chan on a rooftop at sunset. It needs Koikatsu or Starter Content. Own templates are in a menu beside the question, and packages can bring templates too.

A project can have a cover next to its icon, from a PNG, JPEG or WebP picture. The home page and the list of projects show it, and Project Settings has a page for the name, the icon and the cover.

### Projects as one file

Export project in the File menu, or Export in the menu of a project on the home page, writes a whole project to one `.rkprojz` file, with its scenes, characters, mods and stories. Import project unpacks such a file into the projects folder and opens it. The file is an ordinary zip, so a project folder zipped by hand can be imported as well. Before the first play of an imported project Renkatsu asks whether to trust its story.

### Faster map imports

Bringing a map into a project is much faster: the school rooftop takes about a second instead of twenty. A scene with a map no longer counts as changed right after it opens.

### A new installer

Linux and Windows have the same installer now, split into pages. The express way asks for the agreements and installs; the custom way also chooses the folder, the Starter Content, the shortcuts and how the script editor looks. While it works it shows real progress and Renkatsu News, which can be read in full under the mouse. Canceling at any point leaves nothing half installed, and a version that is installed already keeps working until the new one is in its place.

On Windows it installs for the user who runs it, without asking for an administrator, and takes the place of an earlier installation. Settings, projects and downloaded content stay. `--silent` installs without a window.

The mascot and the program's icon are chosen there too: the eye or the symbol of Katsumi or Renka. The menu, the desktop and the list of installed apps show the chosen one, which takes the place of the old icon.

### Characters take the light of their map

On a map, characters in the ARP look and AiComi characters in every look take the map's own ambient light, as in AiComi, instead of the character maker's. Maps whose ambient light has one colour from above, one from the sides and one from below are lit by all three now, not just the first.

### Characters built in

Koikatsu's vanilla character content, the bodies, faces, hair, clothes and accessories, now comes with Renkatsu, so characters are built without the game and without a separate download. Starter Content: Characters & Clothing holds only the game's default characters as cards, 11 MB in place of 800 MB. A chosen Koikatsu folder is still read first, with its mods and maps. Updates download only the programs, and the content only when it changes. The Linux installer unpacks its files one at a time and no longer reads itself into memory. The portable Linux archive's `install.sh` now installs into `~/.local/share/renkatsu/app` like the installer, with links in `~/.local/bin`.

### AiComi cards

AiComi character cards can be imported like Koikatsu ones. They are built from AiComi's own bodies, clothes and shaders, read from the AiComi folder when one is chosen (Add AiComi folder in the project window, or Preferences), else from AiComi's base-game content that now comes with Renkatsu.

Koikatsu's poses and animations play on AiComi characters, arms and fingers included, and their skirts follow the legs. AiComi's arms are shorter and its knees are shaped differently, so a hand that rests on a knee, the lap, the head or the other arm is brought to the same spot and lies on the skin.

AiComi's own poses and animations are in the import window too, with English names: the maker's poses, everyday life, talking and the scenes. They play on AiComi characters as in the game, and on Koikatsu characters as well, so both kinds can share any pose.

The things AiComi's everyday animations are played with, such as a broom, a drink or a clipboard, are in the character's hands and come and go as in the game. They come with Renkatsu's AiComi content or the AiComi poses, so AiComi's folder is not needed for them. Walking, running and sneaking, each at its own pace, are in the list as well.

While a scene plays, their hair, hair ribbons, skirts and body move by AiComi's own physics, at the same speed at any frame rate. The body sliders for softness and weight count, clothes that hold the body still in the game do so here, and the switches in the Play menu work on them too. A skirt hangs from the resting shape its own file gives it, so its sides hang alike.

Advanced Skirt Physics works on AiComi skirts too: they lie on the lap when a character sits or kneels, hang and swing as cloth and stay under a jacket worn over them. With it off they move by AiComi's own rules, and it can be switched while a scene plays.

Their clothes and accessories work like every other character's: each piece can be on, half off or off in Properties, accessories can be shown and hidden one by one, and one that belongs to a piece of clothing, such as a tie, goes with it. Half off is offered for the pieces that have it. The outfits carry their own names: Formal, Casual, Swimsuit and Festival.

Ties, ribbons, earrings and their other loose accessories hang and swing, as do the few clothes AiComi moves the same way. An accessory a card sets not to shake stays still.

The window that imports characters lists AiComi's cards and its default characters beside Koikatsu's, under the characters' names.

Expressions mean the same on every character, so a face keeps its look when a card is replaced or a pose is loaded. Eye roll, small irises, eye highlights and highlight shake work on AiComi characters.

The pictures in the Characters list show them in their own colours. In the window that imports animations, an everyday group and a scene group of the same name are two rows, each with its own animations.

The mods an AiComi card uses (`.stp` files) are copied into the project with the card, as zipmods are for Koikatsu ones. The import names them with their size and asks first, and the project then opens the same on a computer without AiComi.

The width and height of the brows, the gradient in the eyes, the shine of the hair and the detail of face and body skin come from the card.

Body and face sliders follow the game's own formulas in full, so skirts and hair also meet the right shape on bodies with an unusual waist or face width.

Mod items made with the shaders of an earlier game, which AiComi still draws, show in their own colours instead of white.

AiComi's outfit files can be imported and put on, whole or piece by piece, and their mods come along. They hold a hairstyle and makeup too; the character keeps its own unless Hair or Makeup is ticked in the outfit's menu. The cards of another body are greyed out while Body and face only is ticked.

### Outfits on any character

Any outfit fits any character, whichever game either came from: a card's outfits, a single outfit file, or some pieces of one. The clothes are fitted to the body they are put on, lie over the skin in their own order and move with it, skirts, masks, heels and loose accessories included. Hair and makeup are taken over only between characters of the same kind.

### Characters as files of their own

A character of the scene can be saved as a card (Save as a card in its menu), with its outfits, profile, body, face and settings, in a file ending in `.rkchara`. The file is a picture: the character from the hips up in one of twelve frames. It goes into another project like any other card, from the import window or by dropping it on the window, and says which mods it needs.

### Everything in English

The hair, clothes, accessories, outfits and built-in characters of both games now have English names, wherever they are listed. So do the last voice lines that were still in Japanese. Names given by a mod or by a card's author stay as they were written.

### One profile for every character

Every character's Profile page is the same, whatever card it came from and for men as for women. Personalities, clubs, traits and likes are one list each, with 14 personalities, 4 clubs, 7 traits and 11 likes new from AiComi's cards. Traits and likes are check boxes that show what the character has; Show all unfolds the whole list in place, with a field for a custom one. Anything can be left empty. A character speaks with the voice of its personality until you choose another; the new personalities have no voice of their own yet. Scenes you saved before open as they were.

### AiComi's voices

With AiComi's folder chosen, its characters speak and breathe with their own voices. Breathing plays by itself in animations and follows the state and the character's experience, by the game's own rules. Any voice breathes in any animation of either game, in groups of up to five.

AiComi's voice lines, about everyday life as well as those of the scenes, are in the window that imports game voices, in English. A personality both games recorded, such as Tomboy, has two voices to choose from, and a character keeps the one of its card.

The lines characters say in daily life and the nicknames they call out are listed too.

The Liquid levels in Properties now show on AiComi characters and their clothes.

### Shoes and heels on AiComi characters

An AiComi character wears the same shoes indoors and outdoors, so the switch works as on any other. Shoes with a high heel or a thick sole now stand on the ground instead of in it: the body rises and the foot tips as far as the sole asks for.

### Sweat, wetness and skin effects on every character

Properties has two new sliders, Sweat and Wetness. Sweat puts beads on the skin of the face and body that swell, slip down and go, over a wet shine; the higher it is, the more and the larger they get. Wetness soaks skin, hair and clothes: clothes turn dark and heavy, with soft wet folds that catch the light, drops come up on cloth and skin, run down in rushes and dry, hair clings together in locks with bright streaks, and skin gleams. It goes further than AiComi, where the idea comes from, and looks the same on every character and in either rendering pipeline.

Both can be keyed on the Timeline. Two copies of one character no longer wear the same drops.

Skin effects such as blush, tears and drool now show on AiComi characters too, each in the same place on the face or body.

### Expressions fit every face

An expression preset gives the same look on every character, whichever game its card came from. A pattern a head does not have becomes the closest one it has. Presets saved from now on remember their patterns by name.

### Knees, elbows and wrists keep their shape

Limbs posed by hand or held by IK bend as in their own game: the small bones between the joints follow, so knees and elbows stay full and wrists do not pinch. Koikatsu characters use CharaStudio's joint correction and AiComi characters the game's own, also when both share a scene or an animation.

### Posing hair by hand

The strands of any hairstyle can be posed with FK, AiComi's and those of mods included. When a character's head turns while the scene stands still, the hair now swings after it and comes to rest.

### Animations for two, three and more

An animation made for several characters is now known by everyone in it, however many: pairs, threes and AiComi's groups of five. The import window lists each once and copies every part. Dropped on a character, it gives everyone in the scene a part: those snapped together first, then those who are left, and a small list asks only when there is a choice. Their cards become one group, everyone is snapped together, and one undo takes it all back. Characters from Koikatsu and AiComi cards can be together in any mix. The window no longer lists the parts of an added animation that it does not have, which could not be imported.

Characters of different heights line up, whichever card they came from and however many there are: each animation says whose height counts, and two females together follow each other's. AiComi animations that place a character beside another or on a seat now do so on Koikatsu characters as well.

Hands and feet that hold on to someone now stay on them, whatever body each has. In pairs and groups of three, hands that hung several centimetres away or sank in now rest where the animation means them to. Animations imported from now on carry this with them, so it works without the game installed; older ones find it while the game is there, or once they are imported again.

AiComi's animations for several characters have their sound effects, each heard once for the whole group and from where it happens, and partners meet where the animation means them to, in any mix of characters and in groups of up to five.

Posing with IK works on AiComi characters too.

Dropping an animation made for several characters on one of them takes a few hundredths of a second after the first time; before, every drop took almost two seconds.

Deleting a character no longer deletes those snapped onto it. They stay where they stand, still snapped to each other, and one undo brings everything back.

The Card and Outfit file menus in Properties stay open while things in them are ticked.

### Clothes that shape the chest

A top or bra that lifts the chest with the Pushup plugin now does so only while it is fully on. Taken off, the chest goes back to its own shape at once.

### Names in Properties

Double-click the name at the top of Properties to rename the selected object, of any type, as in the Outliner.

### Characters load faster

Textures are unpacked and shaders prepared on several processor cores at once. The first time a character appears after an install, its shaders are prepared while the window stays usable, and changing the rendering pipeline keeps the picture as it was until the new shaders are ready. An AiComi character that kept the window frozen for about 40 seconds that first time now takes about 9 seconds in the background, and later loads take about a third of the time.

### Less graphics memory

Pictures stay compressed on the graphics card as the games store them, characters in a scene share the ones they have in common, and loading no longer needs twice the room. Five AiComi characters now take about 1.9 GB, as much as a single one used to need while loading. Maps are kept compressed as well.

On Linux, memory freed after changing an outfit or a card goes back to the system. Before, it could grow by up to 1 GB with every change.

The files of mods and games that no character in the scene uses any more are closed too, once they hold more than half a gigabyte.

### Smaller downloads

Packages are packed as small as they can be: every file with xz at its highest setting, side by side, so a package unpacks on all cores. Unity bundles travel with their data stored plain, which packs several times smaller than the LZ4 the games ship them in, and are installed in LZ4HC blocks, which stay small on disk and load fast; each bundle is checked to hold the same objects in both forms. A package in parts is read in place, without joining the parts first. Older packages still install. Renkatsu's downloads now also carry AiComi's base-game character content, ready for AiComi cards; together with Koikatsu's it is 1.3 GB packed and 2.3 GB unpacked, and the installers unpack it.

### Write the story in the studio

A project's scripts are in a `Story` folder in Content now, where New script makes one and a double-click or Open opens it in the new Story panel. The panel sits beside the viewport, on either side, or takes its place as a tab, and a button in its toolbar switches between the two; it never ends up in a low or narrow panel. The text is coloured by what it is: what is said stands out, speakers have the colour of their character, and statements, the words that decide what comes next, labels, functions, classes, scenes and pictures, sounds, numbers and the tags and values inside a line each have their own. Every label starts with a band, lines show the blocks, and a long line goes on below as far in as it starts. Edit, Preferences, Script Editor chooses between four sets of colours and the text size, which Ctrl with plus, minus or the wheel changes too and Ctrl+0 puts back. Enter keeps the block, Tab and Shift+Tab move lines in and out by four spaces, and Ctrl+/ turns lines into comments. Quotes and brackets close themselves and go around what is selected. Alt with Up or Down moves lines, with Shift too it copies them, Ctrl+Shift+K deletes them, Ctrl+Enter starts a new line below, and Ctrl+C or Ctrl+X without a selection takes the whole line. Ctrl+D selects the word and then the next place it is at, Ctrl+Shift+L all of them, and Alt with a click or Ctrl+Alt with Up or Down adds another cursor; typing, erasing, moving, copying and pasting work at every cursor, and Escape leaves one. A block folds with the arrow beside its first line or Ctrl+Shift+[ and opens with Ctrl+Shift+] or by going to a line in it. The menu of the right button has Cut, Copy and Paste, and folds or opens every block. The exact word that is wrong is underlined. Resting the pointer on it, or Ctrl+. on its line, explains it in plain words and offers changes that put it right with one click, each with the line as it would become, such as the word that was likely meant, a missing colon, quote or indentation, or a label or character that is not there yet. All the scripts are checked together, so a label, scene, character, pose or sound file that the project does not have is found before the game is played. The counts in the toolbar go to the next error or warning, and the Console lists those of every script, where a click goes to the line. The outline in the toolbar says which label the cursor is in, lists the labels, characters, variables, functions, screens and pictures of the script and those of the others, finds one by a part of its name and goes to it (Ctrl+Shift+O). Resting the pointer on any other word, or Ctrl+. at the cursor, explains that too: how a statement, function, property or tag is written, what each of its parts does, an example, and a note where the game does not do it yet. For a name of the project's own it shows the line that gives it, the comment above it or its docstring, how often it is used and a link to that line, with the picture and contents of a scene, and for a character the portrait, name, personality and club beside the expressions, outfits and poses the scripts can use and the name they speak under. While you type, a list offers what fits at the cursor: statements and who can speak at the start of a line, labels after `jump`, scenes after `scene`, then a character's expressions, outfits and poses, places, transitions, sounds, cameras, poses, animations and markers of the project where each belongs, the elements and properties of screens, text tags, and variables, functions and their values in Python. What is chosen is explained beside the list. Enter or Tab writes it, the arrows choose, Escape closes the list and Ctrl+Space opens it anywhere. Inside a function's brackets a line above shows the values it takes and marks the one being written. Ctrl+F, or the magnifier in the toolbar, finds words in the script, Ctrl+H replaces them, and Ctrl+Shift+F searches every script of the project and lists the lines, where a click goes to one. The search can match case, whole words or a regular expression, F3 and Shift+F3 go through what was found, and Ctrl+Z takes a replacement back. Ctrl+G goes to a line by its number. Ctrl with a click on a name, or F12, goes to where it is defined, in any script, and on a scene's name opens the scene; Alt+Left, or the arrow in the toolbar, goes back. Shift+F12 lists every use of a name and F2 gives it another in all scripts at once, with the places shown first; both are in the menu of the right button too. They tell apart a label, a variable and a function's own variable that are called the same, leave alone what is only said, and refuse a name that is taken. Every script opened keeps its unsaved changes until the project is closed. Ctrl+S saves the script being written, File, Save saves the scene and every script, and playing the game saves the scripts first. A script changed by another program is taken over, or asks first when it has unsaved changes here. The mistakes in a script's Python are found while you write too, without running any of it. Help, Keyboard shortcuts lists the panel's keys, and `docs/stories.md` is a guide to writing stories.

### Music and sounds in a story

`play`, `queue` and `stop` are heard in a game, with fades, loops, lists, volumes and parts of a file as in Ren'Py, on the music and sound channels, on `audio`, where sounds play over each other, and on channels a project adds with `renpy.music.register_channel`. A file is named by its path, by its name in the `Sounds` folder, or by that name alone, as in `play music theme`. Music comes back when the player goes back or loads a save, goes on behind the game menu, and holds when the game is paused in the studio. `config.main_menu_music` and `config.game_menu_music` give the menus their own. The functions of `renpy.music` and `renpy.sound` and the actions `Play`, `Queue`, `Stop` and `PauseAudio` work too, and the player's volumes reach every channel.

### Voices in a story

`voice` says the line after it with a sound file, and `voice sustain` lets it go on through the next. The mouth of the character on the scene moves with it. With `config.auto_voice` the files are found by the name of each line, the one given with `id` or the one Ren'Py makes, so the voice files of a Ren'Py game keep their names. When the game goes on by itself it waits for the voice, and going back says the line again. A character's `voice_tag` gives it a volume of its own and a switch, for a project's screens, and the History screen has a button beside each line with a voice that plays it again. Buttons play the sounds of their style, `hover_sound` and `activate_sound`. A game now shows its loading screen until the characters can be drawn.

### Transitions in a story

`with` changes the picture with a transition: `scene school yard with dissolve`. All of Ren'Py's work, the dissolves, fades, pixellate, blinds and squares, the wipes, slides, pushes and irises and the two that shake the picture, except those that move single 2D pictures, such as `move`. `Dissolve(2.0)`, `Fade`, `ImageDissolve`, `CropMove`, `PushMove`, `MultipleTransition` and `ComposeTransition` make others, any function can be one, and `renpy.transition` shows one without waiting for it, on the whole screen or on the scene alone while the text above it stays. The characters go on moving in it. With one, the old picture stays while a new scene loads, so no black screen comes between the two. A click ends a transition, and so do skipping and going back. The game's own menus and questions come and go with a short dissolve; `config.enter_transition` and the others of Ren'Py change that.

### 2D pictures in a story

`image`, `scene`, `show` and `hide` show 2D pictures as in Ren'Py: files in `Story/images` by their names, colours, words, and pictures put together from others. They stand beside the 3D characters, in front of the 3D scene, or behind the characters as a drawn background. `at`, `zorder` and `behind` place them, and transforms move, turn, size, colour, blur and crop them over time, with all of Ren'Py's movement language. `camera` and `show layer` do the same to the whole picture with its 3D scene, for a screen that shakes, tilts or turns grey. `move`, `ease`, `moveinleft`, `zoomin` and the others of their kind move the pictures that changed, and `SnowBlossom` lets snow or petals fall. Not there yet: `layeredimage`, films, depth, shaders, and movement on screens.

### The text box and full-page text

The text box now stays in sight while people talk, and eases away for a new scene and for a menu without a line. `window show`, `window hide` and `window auto` change that in a story, and `define config.window = "hide"` for a whole project. A story can also be told over the whole screen, one line below the other: characters made with `kind=nvl` write on a page until `nvl clear`, and menus can be on it too. The page has a look in each of the four themes, and a project can make its own with a screen named `nvl`. All of it follows Ren'Py's rules and names.

### Pictures and sounds in the script editor

The editor offers a project's pictures and sounds wherever a script names one, the places a picture can stand, and the words that move it, each with its explanation. Pictures show in the help box with their size. It marks a picture, a picture file, a sound or a sound channel that the project does not have, in lists too, and gives the name that was likely meant as a fix.

### Things to click in a story

`pick` lets the player click on characters, on hotspots of the scene and on pictures or parts of them, and goes on with the lines of what was chosen. Each has a mark with an icon and a caption, and is highlighted in its own shape, lighter under the pointer: a character, a door, or the furniture that is mostly in a hotspot's box. Project Settings has two looks for that, a white line around it (Sticker) or light over it (Veil), what shows of it behind other things, and when objects and characters are highlighted, always, only under the pointer or never, and a hotspot in Properties and a line of the script can have their own; the arrow keys and Enter work too. Project Settings, User Interface has four looks for the marks: round stickers, speech bubbles, slanted tags and comic captions. A character's mark has the colour of the name, a hotspot can have a colour of its own in Properties, and everything else follows the accent. `Plate` is a new background for screens, with dots, a slant, a tail, a line and a shadow. The play controls of the scene and of the game are centred in the top bar as one row.

### A clock for the game

`clock slots` gives a game its times of day, and `clock advance`, `clock set` and `clock next day` move it through them and through the days of the week. There can be any number of times with any names, and with a start such as `from 8:30` the clock counts hours and minutes too, in days of any length. The map takes the light of the day, the evening or the night by itself, also for each scene that opens. A label `on_clock` and `config.clock_callbacks` are told of every change. `clock schedule` tells where a character is at which time, hours and day, `show` puts the character at that spot, and `renkatsu.where`, `renkatsu.who` and `renkatsu.locate` ask and change it from Python. Saves and going back keep the time, and older games keep their own variable names with `clock variables`. The script editor suggests, explains and checks all of it.

### A map with places

A game can have a map: `map` names it with its picture, `place` puts a place on it, and `map open` lets the player pick where to go. A place has an icon, a colour and a size, can be closed or hidden until something happened, can have a badge, and can refuse with a line. The map marks where the player is and shows the characters that the clock's schedule has there. Without positions the places are in rows. While a map shows in the viewport, Move places lets each be dragged to its spot on the picture and writes the position into the script, with undo. Project Settings, User Interface has four looks for the places, their size and now its settings in groups; a screen `place_map` replaces the look with a project's own, whose places can be moved too. There are 40 new icons from Game-icons.net for places and events. `docs/places.md` is the guide.

### The clock and buttons on the game's screen

While the player can pick something, a game with a clock shows the time and the day at the top left. `hud button` puts a button at the top right that opens a map, runs a label and comes back, or goes to a label. A button has an icon or a picture, can have a key and a badge, and can be there only while something is true. `hud hide` and `hud show` take everything off the screen and put it back. Project Settings, User Interface, Clock and buttons has a switch for the clock and a size, and a screen `pick_hud` replaces the look with a project's own. `docs/clock-and-buttons.md` is the guide.

### A visual novel to start from

The Visual novel template is a small game to look into and change: three places, a clock with three times of day, a map, a bag, choices, and a character who goes from place to place through the day. New projects can start with it, and File, Add template adds it to a project that has no story. Its script explains itself in comments. It plays without Koikatsu too, on empty ground.

### Times of day

A scene can look and sound different at each time of the game's clock. A menu in the bar over the viewport shows the scene at one of them, two more show it with a weather and an event over the time, and what is then changed in Properties, the light and sun of the map, the colour filter, bloom, fog, the other effects and the lights, is kept for that time, in the open scene or in all scenes. A mark before a field shows that the time changes it, and a click on the mark opens a list of the times with a field for each. The Times of Day panel beside the Timeline has the times, weathers and events in a tree, the day as a bar, and every value of the chosen one, also of several times at once. Project Settings, Times of Day has the names and colours of the times, weathers and events, the hours of the times, all they change, a background sound for each, and Fade, the seconds light and sound take from one time to the next in a game. A new name or hour is written to the scripts too. `daytime "Dusk" over 3.0` shows a time whatever the clock says, also one that the clock does not have, until `daytime off`. `weather "Rain"` and `event "Blackout"` put a weather and an event over the time in the same way, and each can have other values at some of the times. `light` with `over` now takes its time as well. `docs/times-of-day.md` is the guide.

### The bar over the viewport

The bar over the viewport shows where the work is, as a path: the scene, its time of day and the selected object. The scene and the time open menus. The settings used most for what is selected are at its right end, such as the map, its light and its walls.

### Boxes that explain

Resting the pointer on the bar, the marks in Properties, the settings of the map and every setting in Project Settings and Editor Preferences explains it, with its default and range where it has them. Files and scripts named there are links that open them. Hover help in Editor Preferences switches the boxes off.

### Maps load faster and take less memory

The textures of a map stay compressed on the graphics card, as the game stores them, and use the game's own smaller sizes for what is far away. The Courtyard's take 76 MB in place of about 460, and it changes between day, evening and night without the stop of about a second. Trees and grass in the distance look slightly different for it, as the running game shows them.

### More kinds of sound file

Besides WAV and Ogg Vorbis, a project's sounds can be Opus, MP3, MP2 and FLAC files, in stories and on a scene's Timeline.

### Python files in a project

A story can import Python files of the project: `Scripts/bag.py` with `import bag`, folders in `Scripts` as packages, and `.py` files beside the story's own as in Ren'Py. The lists, dicts, sets and classes they make go back when the player does and are kept in saves, as those of an `init python` block are. An error in one tells the file and the line. Packages made for any Python go into `Scripts/python-packages` and stay as they are. A game that holds something a save can not keep says so when it is saved, not when it is loaded.

### A guide to making games

`docs/README.md` lists the guides. New are a coding guide in ten chapters, from the story language, the scene, pictures and sound to Python files, statements of a project's own, screens, testing and coming from Ren'Py, and a reference of every statement, text tag, screen part, action and function, which holds the texts the script editor shows.

### Lines that go on

`extend` goes on with the line before in the same box: what was said shows at once and the rest appears after it. The history keeps the whole line once.

### A story hears what happens in the game

A project's functions can be told when a game starts or is loaded, a save is made, a scene opens, a label is reached, a line is said, the game waits for the player, or the player quits. They go into Ren'Py's own lists, such as `config.start_callbacks`, `config.label_callbacks` and `config.scene_callbacks`, get what Ren'Py gives them, and what they change rolls back and is saved with the story. A character's `callback`, or `config.all_character_callbacks` for everyone, hears how each line appears, up to when its last letter is there. `config.say_arguments_callback`, `config.menu_arguments_callback` and `config.say_menu_text_filter` can change what is said and chosen. `renkatsu.current_scene()` gives the open scene's name. The script editor offers and explains all of them. Those for timers are taken, and the Console says that they do nothing yet.

### Python files in the script editor

Content has a Scripts folder for a project's own Python files, and the Story panel opens them beside the story's scripts, in Python's colours. New ones are made in Content or from the panel's file menu. Mistakes in them are underlined while they are written, and the names a file gives are offered and explained wherever it is imported, with its docstrings and with what a function takes. Go to definition, All uses and Rename work across scripts and Python files, also for names imported under another name, and Find looks through all of them. A name that a Python file does not have, or a file with a name that no story can import, is told as a warning. An error in a Python file that stops a game opens it at the line and is explained there.

### A project's own statements

A project can add statements to the script language with `renpy.register_statement`, as in Ren'Py, or `renkatsu.register_statement`, which is the same: in a `python early` block of any script, or in a Python file in `Scripts`, which then loads by itself. The fields and the Lexer are those of Ren'Py: a statement can have a block of its own, hold script, choose what comes next, make a label, and run something at the start or after it. Predicting pictures, translations and animation blocks are taken, but do nothing yet. The names are found without running the project's code, so they have to be written in quotes where the statement is added. A line that a statement can not read is told before the game starts, with its place. An error in Python that the script gives to such a statement tells the script's line. An error in a method call could tell a wrong line in any script; that is fixed.

The script editor knows these statements. It colours them, offers them while typing, counts their uses and explains them with the docstring of the function that runs or reads them, or with the comment above the place they are added. Lines of the docstring that start with the statement show how it is written. Once a project is trusted, its own `parse` reads the lines while they are written, so every line it can not read is underlined with its reason, and the labels that such statements make are known to `jump` and `call`. Their `lint` functions, which tell mistakes with `renpy.error`, run when the scripts are saved. The project's code runs only as it was saved, away from the studio, and for ten seconds at most. `renpy.store` works in Python files.

### Play the game in the viewport

A project with story files in its `Story` folder gets a second Play in the top bar, marked with a controller. It plays the story in the viewport on a copy of the scene, unsaved changes included, and Stop gives the scene back as it was, with its undo history. The arrow beside it plays from the start (F5) or from where the story shows the open scene (F6), or from the line the cursor is at in a script (Ctrl+F5, or Play from this line in the menu of the right button). For that the story runs from its start to the line without showing anything, so its variables, characters and scene are as they would be there; at a choice it takes the shortest way to the line. While the game plays it can be paused, stopped (Shift+F5) and started over, and every other key is the game's. The viewport's header row sets the game's size, with common screens, a phone and a size of your own, turns it on its side and mutes it. The first play of a project asks whether to trust it, as a story can run code. The Story panel follows the game and marks the line it is at, and scripts can be written meanwhile; the game plays them as they were when it started. An error that stops the game is shown and explained at its line, with changes that put it right where there are any. What a script prints goes to the Console.

### Play the game in a window of its own

The arrow beside the game's Play also chooses where it plays: in the viewport, or in a window of its own, as the finished game will look. The scene stays open for editing beside it, and Pause, Stop and Restart in the top bar still hold the game. A button in the viewport's header moves a game that plays there to a window, where it goes on from the same line at the same size. The window opens at the size, and in full screen if so set, that Project Settings give; F11 or Alt+Enter fills the screen, the game's settings have a Full screen switch, and closing the window asks as the game's own Quit does. `renkatsu-player --project FOLDER` opens the same window without the studio. In a game, a scene with no camera of its own opens with its first character in view.

### A game's interface in Ren'Py's screen language

The text box, choices, typing and messages of a game are screens, written in Ren'Py's own screen language. Edit > Project Settings > User Interface chooses between four looks, round or boxed and dark or light, and the accent colour they use. Customise copies the files of these screens into the project's `Story` folder, to change as you like, and a screen of your own with the same name takes the place of ours. Screens can hold boxes, grids, scrolling lists, buttons, bars, typing fields, pictures, icons, timers and keys, and share styles; `define gui.accent_color` and Ren'Py's other `gui` names work, and so do its stock `gui.rpy` and `screens.rpy` when saved as `.rks`. Renkatsu adds `rounded`, `border` and `shadow` to a box's style and an `icon` element. Buttons are chosen with the pointer, the arrow keys and Enter, or the digits in a choice. In the round looks a speaker's name stands on a plate in the character's own colour, or in the accent colour.

### Quick menu, history, auto and skip

A quick menu in the look of the game goes back, opens the history, lets the game go on by itself and skips. Back also works with Page Up and the wheel, and Page Down goes forward again with the choices made before. Skip passes what was read before, in this play or an earlier one, and stops at new lines and at choices; Tab switches it and Ctrl skips while held. The history lists what was said and holds the scene while it is open; Escape or a right click closes it. Lines appear letter by letter at the project's text speed, and a click shows the rest first. Ren'Py's `{w}`, `{p}`, `{nw}`, `{fast}` and `{cps}` work, and so do `ShowMenu`, `Skip`, `RollForward`, `Preference` for these settings and `_history_list` in screens of your own. What a story keeps in `persistent` now stays between plays.

### Saving and loading in a game

The quick menu now has Save and Load, and Escape or a right click opens them too. The history, saving and loading are pages of one menu in the look of the game. A save shows a picture of the scene, its name and when it was made; the name is what the story puts in `save_name`, or else the scene's. A save is deleted with its trash button or the Delete key, and the game asks before a save is replaced, deleted or loaded. F5 saves quickly and F9 loads that again, and the game saves itself at each choice; both keep their last ten, on pages of their own. If a save can not be loaded, the game goes on as it was. Ren'Py's actions and functions for saves work in screens of your own, and so do its stock `save`, `load` and `confirm` screens. Saves are in the folder that Project Settings names, inside Renkatsu's data folder. Names and other text kept in a save no longer run code: an expression in square brackets, or a dynamic character's name, runs if the project's scripts hold it. One that a story puts together while it plays is shown as written, and the Console says so; plain names such as `[player.name]` always work.

### Main menu and settings in a game

Played from the start, a game opens with its main menu, over the scene it starts in and with that scene's characters: Continue goes on from the newest save, and New game, Load, Settings and Quit do as they say. When the story is over the game goes back there, and the game menu has a Main menu button, which asks first and saves the game by itself. The game's name is the project's; `gui.main_menu_background` shows a picture in place of the scene, and a `before_main_menu` label can set the scene up. The settings hold the volumes of music, sounds and voices, the text speed, how long auto-play waits, full screen and what skipping passes. What the player sets is kept between plays, and the rest follows Project Settings. Ren'Py's `Start`, `Continue`, `MainMenu`, `Quit`, `Preference`, `SetMixer`, `SetMute` and `renpy.full_restart` work in screens and scripts of your own, and so do its stock `main_menu` and `preferences` screens, but for languages and sound samples. `label main_menu` and `label splashscreen` work as they do there.

### Stories in their own process

A second program, `renkatsu-player`, plays a project's story in a process of its own, so every run starts with a fresh Python and a script that crashes can not take the studio down. `renkatsu-player --headless --project FOLDER` tells each line with no window, and `--until LABEL` stops at a label. A project's Python runs only if it is trusted, or with `--trust-once`. Every download carries it, which adds about 26 MB, and the Linux installer links it in `~/.local/bin` beside `renkatsu` and `rk`.

### Finer skirts

Improved skirts are now simulated with points 2 cm apart in place of 4, so they fold in more places and fall better over the lap when a character sits, kneels or lies down. The hip no longer shows through most sitting and kneeling skirts, hems keep a clean edge, a hand on the lap pulls the cloth less, and most gathered cloth comes to rest sooner. It takes about as long to compute as before. The game's own skirts, with Advanced Skirt Physics off, are unchanged.

### Round folds and hems

With Advanced Skirt Physics a skirt is now drawn much finer than the game's own mesh, which has a corner every 5 to 10 cm on a long dress. Hems, folds and lifted cloth are round where they were made of straight pieces; pressed pleats keep their creases. The lining of a jacket or shirt no longer comes through its hem where it lies on a skirt. Cloth bunched up in tight folds no longer shows black patches. With it off the skirt is the game's own, as before.

### Skirts keep still, and keep to the hip

An improved skirt on a character with changed body proportions no longer trembles, and one no longer jumps up around the waist and stays there when a pose starts. Skirts now follow the skin as it bends, so the hip stays covered when a character sits or kneels.

An improved skirt goes with a new pose when the character's physics are off, where it used to stay in the pose before and end up inside the legs.

### Skirts stay under a jacket

An improved skirt no longer swings out over a jacket or loose shirt that is worn over it and only follows the body. The garment holds the cloth in as it is posed in each frame, cloth that swings up from below goes under the hem, and an open front stays open. A garment taken off lets go.

### Skirts stay down when the legs are raised

An improved skirt no longer gets caught between raised legs, where it was pulled long and jumped. Cloth now stays under the hips there and hangs or lies over the legs.

### Linings and hips stay covered

The lining of an improved skirt no longer shows through its outer cloth as grey slits where a long skirt folds tightly, and a hip no longer comes through a thin wrap when a character sits or through a short skirt on a running character. Where a dress lies on the hip its lining stays under it, long tails hang from the hem in place of sticking out when a character lies down, and a long skirt on a wide body no longer has spikes at the hip.

### Lighter skirts and hair

The physics of a running character in a skirt takes a quarter to more than half less of the processor's time, most of all with long hair and a skirt of many strands. Everything moves exactly as before.

### Skirts of cards that flatten part of them

Some cards take a strip of a skirt away by scaling its bones to nothing. Those skirts threw long spikes out of the hem or stretched down to the floor, with the game's skirt physics as well as with Advanced Skirt Physics; they now hang as they should. A thigh swung forward no longer leaves a dent in the skirt at the hip.

### Skirts fall back into place when a character is moved

A character dragged, turned or moved in grid steps while physics runs no longer leaves an improved skirt bunched up at the waist or caught on a hand. The cloth feels a move as far as a person could make it and goes along with the rest, and cloth that lies on the floor or on furniture goes with its wearer. The same goes for an animation that starts from another pose: the body takes the skirt into it in place of jumping through it. Walking, running and slow moves look as before.

### Less memory

Opening one scene after another no longer takes more memory each time. A scene with a map and two dressed characters now needs about 3 GB in place of 5 to 6 GB, and stays there.

### Larger settings windows

Project Settings and Editor Preferences, which was called Preferences, are larger and have a search, which finds a setting on any page.

### In-Editor Simulation

A scene that is stopped or paused now stands completely still; until now the eyes kept blinking while everything else stood. Hair, clothes, body, accessories, blinking and map objects can each be off, move while the scene plays, or move always, also while you work on it. All options sets them at once. They are in the menu beside Play, and in Edit > Preferences > In-Editor Simulation. What was switched off before stays off.

## 0.4.3 - 2026-12-17

Renkatsu 0.4.3 lets a project hold many scenes, marks the places a game uses with Flags, adds Project Settings and templates, and lays the groundwork for story scripts.

### Many scenes in a project

A project now holds many scenes. The open scene's name at the start of the viewport's header row lists them, and so does File, Open scene. In Content, New scene makes one in the open folder, a double-click or Open opens it, and Delete asks first. Scene tiles show the picture of their map. The project opens with the scene that was open last. When a scene is renamed, moved, copied or deleted in Content, its Timeline goes with it, and the open scene cannot be deleted.

### Flags

Flags mark the places a game uses: Player start, Hotspot, Action spot, Gateway, Trigger area and Camera spot, all in Add, Flags. They show only in the editor, as an icon. A selected hotspot, gateway or trigger area also shows its box or sphere in the selection's blue; View, Flag spaces (Alt+H) or Preferences shows all of them faintly, and the choice is kept. Properties sets what each kind needs: a hotspot's caption and mark, the scene and flag a gateway leads to, whether a trigger area acts once, a camera spot's lens. Timeline markers now have a kind too: Cue, Section, Loop or Signal, set from the marker's right-click menu.

### Project Settings

Edit, Project Settings sets how the project plays as a game: its version, save folder and start scene, the window's size and full screen, text speed and volumes, and whether zipmods are copied without asking. They are kept in the project file, apart from Preferences, which stay the user's own. Both windows list their pages at the left and open over the editor, which they dim. The start scene follows its file when it is renamed or moved in Content, and so do gateways.

### Templates

A new project starts from a template: Studio scene (the default character and a key light) or Blank (one scene with the key light). File, Add template opens a window listing the templates; Add puts a template's scenes and files in the open project and opens its first scene; files the project has already are kept. Templates of your own go in a `templates` folder beside the settings file: a folder with a `template.toml` naming its scenes and game settings, the files it copies, and an optional `preview.png`.

### Story scripts (groundwork)

The engine for story scripts is in place, with nothing in the editor yet. It reads Ren'Py's script language exactly, plus Renkatsu's own statements, and runs its Python with a real Python 3.12 that ships with Renkatsu. Stories can roll back, roll forward and save, as in Ren'Py, including fixed rollback, and a save made before the script changed still loads. `persistent` data is kept between runs. A project's Python runs only once its folder is trusted, and a save can not run code. Installers and portable archives carry that Python (about 14 MB more), and the Linux portable archive's install script now puts Renkatsu in `~/.local/share/renkatsu/app`, as the installer does.

Stories can now drive the 3D scene. `scene` opens a project scene by name. `show` and `hide` put characters on stage, and their attributes pick an expression, outfit or pose, also from say lines as in Ren'Py. New statements change clothes, pose, animation, face, gaze, camera shot, lights, doors, props, time of day and the Timeline, which a story can wait on. Each has a twin in the `renkatsu` Python module, and `spot("Door")` names a place to stand. Rollback and loads show the scene's state at once. Lint reports names the project does not have.

### Downloads

- Windows: `Renkatsu-0.4.3-windows-x64-setup.exe`, or `Renkatsu-0.4.3-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.4.3-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.4.3-linux-x86_64-portable.tar.gz`.

## 0.4.2 - 2026-12-08

Renkatsu 0.4.2 makes the positions that mods add fit characters of every height, as the game fits them, and takes her shoes off for the positions that need it.

### Positions fit every height

A position from an AnimationLoader pack comes as several clips made for short, middle and tall characters, and the game blends them by her height for both partners. Renkatsu now plays them the same way. Each such position is listed once more as the game plays it, beside the separate clips CharaStudio lists, and the Positions group and the paired drop use the blended one. The partners now meet where the position means them to, at the right height for both. Positions already copied into a project still play the single clip they were made from; drop the position in again from Positions to get the blended one.

### Shoes off where a position needs it

While a position that needs bare feet plays on her Timeline card, her shoes come off, as AnimationLoader takes them off in the game. They come back when the card ends or the scene stops, and her saved clothing is left as it was.

### Downloads

- Windows: `Renkatsu-0.4.2-windows-x64-setup.exe`, or `Renkatsu-0.4.2-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.4.2-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.4.2-linux-x86_64-portable.tar.gz`.

## 0.4.1 - 2026-12-07

Renkatsu 0.4.1 brings the H positions that mods add into the library, applies a position to both partners in one drop, and lets you pick the game's own voice lines for a scene, in English.

### Positions from mods, applied as a pair

H positions added by AnimationLoader packs are now in the animation library, grouped as CharaStudio groups them, including the positions that only free H lists hold. The library's Positions group lists each position once, sorted by type: caress, service, intercourse and the rest. Drop either half of a position on a character and her partner takes the other half; the two cards become a pair group on the Timeline. Hold Alt to drop only one half. Import from library now opens at once and reads its list in the background.

Positions from AnimationLoader packs play as the game plays them: with their sounds and breathing, and with both partners lined up as the game lines them up. Packs that happen to share a controller name no longer mix up.

Positions that call for it open her mouth and show her tongue as the game does, and both partners stay as animated. Lip sync has a new Auto setting, the default, which keeps her mouth to the animation where a position sets it.

### The game's voice lines

Import voice lines lists every line of the game's personalities, from the H scenes and from everyday scenes, sorted by situation. Search them, listen to them and copy the ones you want into the project, where they go on the Timeline's Voice row and lip sync like any voice. The lines show in English, taken from the translation packs already in your Koikatsu install.

### More keys

More of a scene can be keyed on the Timeline: the position, rotation and scale of characters, items, map pieces and cameras; where a character looks, with her eyes and her neck, and at what; and a light's intensity, colour, range, spot angle and the character light's angles. They take keys from the same small diamond as the rest, ease the same ways, and show as rows and curves on the Timeline.

### Sound and fixes

3D sound has a new Improved setting, the default: voices and sound effects fade with distance and carry the cues of a head for both ears, so a voice comes from where she is. Game keeps the game's own placement. Sound to the left is heard on the left again; the sides were swapped.

Folders in the Content panel show as tiles like everything else, and renaming them works again. Female and male halves of H positions show in their characters' colours. A map with no character in the scene takes its colour filter again instead of looking pale.

### Downloads

- Windows: `Renkatsu-0.4.1-windows-x64-setup.exe`, or `Renkatsu-0.4.1-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.4.1-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.4.1-linux-x86_64-portable.tar.gz`.

## 0.4.0 - 2026-12-06

Renkatsu 0.4.0 has sound and a Timeline for the whole scene. The game's own sounds, voices and breathing play in the studio. Every animation is now a card that can be moved, trimmed, repeated and opened for editing, beside a sound track for music and ambience. Outfit files, single accessory slots and Replace character make dressing a character quicker.

### Sound

Renkatsu now plays the game's own sounds, read straight from the game files. A sound switch, the volumes and the output device are in the play controls' menu. The separate volume rows show only while sound is on.

Animations make their sound effects where the game places them, and characters breathe in step with what the animation is doing. Voices from CharaStudio's voice library play with lip sync. Each voice line has its own English name, so the list can be read without knowing Japanese. Voice settings stay in Properties with the rest of the character's settings. The lines themselves are placed on the Timeline's Voice row and can repeat.

### A Timeline for the whole scene

The Timeline now shows the scene from start to finish, with a row for each character and a row for the scene's sound. Every animation is a card. Put several in a row, repeat one, let a card hold its last frame or rest before the next one starts, and move, trim, stretch and snap them by hand. A card can blend into the one before it instead of cutting. Each card has a right-click menu, and the selected card has a Card box in Properties. Animations are added by dragging them from the library onto a row. Scenes from earlier versions open with one card per character, and still open in those versions after being saved.

Hold Shift while editing to push the cards that follow along with the change. Pair groups keep two partners' cards together, so moving one moves both. Bake turns a card into keys of its own, to be changed bone by bone.

Double-click a card to open its animation in depth. The scene's cards stay as a strip along the top, the card's keys sit below, and the chosen bone's curves are docked underneath. New animation starts a keyed card of your own, posed with FK and IK, and it plays on the Timeline like any other card.

Zoom with the slider in the corner, fit the whole scene with one click, and scroll along the bottom. The Focus switch dims every row except the selected object's. A folded row still shows its cards as a thin bar. Drags, folds, popups and menus ease in and out instead of jumping.

### Sound follows the cards

Sound effects and breathing follow the cards they belong to. When a card is slowed down, its sound effects stretch to the new speed and keep their pitch. Follow speed turns this off for a card whose stretched sound you don't like. Voices, breathing and scene sounds always play at their own speed.

The scene sound track holds music, ambience and sound cards, with fades and volume. Take them from the game's lists or import your own WAV and Ogg files.

### Dressing a character

Outfit (coordinate) files can be put on a character whole or one part at a time. They are also in the Import menu. Each accessory slot can be changed on its own, without touching the others. Replace character swaps in another card, either the whole character or only the body, and keeps her place and pose.

### Menus and layout

The viewport, the Outliner, the Content panel and the Timeline have right-click menus. An entry that can't be used says why. The Animator panel has gone: a character's bones and IK targets are now rows in the Timeline. Play, pause and stop moved from the strip under the viewport to the other play controls. The Menu bar has an Import submenu, shows which panels are open, and has help entries. Palettes list only the tools that work. Properties pages have named tabs, hover help and reset buttons.

### Fixes

Clothing options, sleeves and the skirt bones of tops now follow the game. A scene that can't be read is kept, and no longer saved over. Right-clicking a row in the Outliner selects it before its menu opens.

### Downloads

- Windows: `Renkatsu-0.4.0-windows-x64-setup.exe`, or `Renkatsu-0.4.0-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.4.0-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.4.0-linux-x86_64-portable.tar.gz`.

## 0.3.0 - 2026-11-25

Renkatsu 0.3.0 poses characters by hand and brings their faces to life. Turn any bone, or move a hand, a foot or the body and let the rest follow; give a character her hands, her expression and where she looks; key all of it on a timeline. Paired scenes now follow the game's plugin for them, skirts move on a new cloth solver, and the Properties panel is redone from the ground up.

### Posing by hand

Pose mode has a new tool, the Pose tool (T). Switch on Forward kinematics in its palette and every bone of the selected character gets a handle; click one and turn it with the rotate rings, or type its angles under Animation in Properties. As in CharaStudio, FK has parts that switch on one at a time: hair, neck, breasts, body, each hand and the skirt, and each part has a reset arrow once it has edits.

The easiest way to start is from one of the game's animations. Bake animation keeps the frame on screen as a pose and takes the animation off, so you can fix it from there. Mirror pose flips a whole pose from one side to the other, and Copy to other side copies one arm, leg or IK target onto its twin.

Save pose keeps a pose in the project's Poses folder. Load pose gives one to any character, and so does a double click on it in the Content panel or dropping it on a character in the Outliner.

### Inverse kinematics

Switch on Inverse kinematics in the Pose palette and the character gets CharaStudio's 13 IK targets: red for the body, shoulders, thighs, hands and feet, blue for the elbows and knees. Move one with the Pose tool or the Move tool and the arm, leg or body bends to reach it; turn a hand or a foot with the Rotate tool. The groups switch on one at a time, as in CharaStudio, and FK and IK work together: turn a bone with FK and IK still keeps a hand where it is. Switching IK on keeps the pose the character already has.

The solver is CharaStudio's own, FinalIK's full-body biped, ported line by line and set up from the game's settings. Against poses captured in CharaStudio, every bone lands within a hundredth of a millimetre of where the game puts it. KKPE's Optimize IK is there too, on by default, as KKPE has it.

### Keys and the timeline

Set key in the Pose palette keys the chosen bone or target at the playhead, or every bone and target the pose has. Once a bone has keys, turning it updates its key, so what you see is what plays. Between keys a pose eases smoothly, evenly or holds, set from a key's right-click menu, which also copies, moves and deletes keys. The hands, the face and the skin effects take keys too, each from the small diamond at the end of its row.

The Animator panel lists the character's skeleton and her IK targets, each with its keys, and a ruler to move the playhead. Its play button plays that character's animation on its own while the rest of the scene stands, so it can be watched and edited apart. Its menu saves her keys as an animation of the project and loads one onto another character.

The Timeline panel plays the scene's keys on one clock: go to the start, play and loop, the frame, and the sequence's length and frames per second. Each animated object has a row with its keys. A scene's keys are saved beside it, in a .rkseq file.

### Faces and hands

Each hand takes one of CharaStudio's hand patterns, stepped through with arrows or picked from a list, over whatever the animation does with the fingers. The face takes the game's eyebrow, eye and mouth patterns, each shown as a picture of the character herself, taken straight on in a plain light, with how open the eyes and mouth are, tears, blush, the eyes' highlights and KK_ExpressionControl's eye roll and smaller irises. Expression presets set all of it at once, from ExpressionControl's list, an Ahegao preset, or your own. KK_SkinEffects' levels show on the skin.

The eyes blink as the game blinks them, each character on her own rhythm. Where she looks is set under Expression. Her eyes look ahead, at the camera, away from it, or at any object of the scene: pick another character and she looks him in the face. Her head turns toward the camera too, by the game's own rules and limits, and a new pattern blends in over a second as it does in the game. A neck posed by hand stays as posed. Mouths with the tongue out keep the game's mouth shape, as the main game does, and stay out when chosen during paired scenes.

### Paired scenes

Paired scenes follow the plugin the game uses for them. A male character links to his partner on his own wherever the game's position aims him, state by state, or to a partner snapped together with him, and the plugin's settings sit under H Effects on both of them: changing them on either changes the pair's. The two bodies follow each other as the plugin makes them in the main game, using the plugin's config from your game folder when there is one, and move with the animation at the main game's rates. The partners' bodies, fingers included, push the soft bones they meet.

Renkatsu adds its own settings on top. Depth sets how far each motion goes, from the animation's own to the full range, and works with any animation, from the game, a mod or your own, since it measures the motion as it plays; she leans in for it while her hands stay where the animation put them. Length, Stiffness and Clipping depth fine-tune how the partners meet, with a smooth curve where the plugin bends at one joint. Pairs play at her height, as the game plays them.

### Skirts and cloth

Skirts move on a new cloth solver that runs on the graphics card. Each skirt gets a kind, tight, pleated, flowing or fixed, guessed from the outfit and changeable on the Renkatsu page, and moves the way that kind should. Skirts come to rest when the character stands still, rest on seats, beds and floors, carry over between poses, and keep legs, arms and the floor out of them; hems no longer catch in a leg, and black folds are mostly gone. A character moved across the scene takes her cloth with her at once. Skirt physics is either Koikatsu's or Renkatsu's, per outfit.

### Properties and the studio

The Properties panel is redone. Each section is a framed group, values with a range are sliders, and levels step. The object's name, its pages as icons, search and the settings share one line at the top, and each page has its title. Search finds a field on any page. Rows that cannot do anything are hidden rather than greyed out, and keys have their own column. Load card and the modules moved from the viewport's header into the Character section.

Panels close from their tab or from their own window once dragged out, and come back from the Window menu. The editor is faster: a scene that stands still no longer recalculates itself every frame, and a pair of characters in an H scene draws about a quarter faster than in 0.2.2.

### Maps and lights

The map's sun turns by hand: press Ctrl+L and drag, or set its heading and elevation under the map's properties. While it turns, a dome in the corner of the view shows where it stands. Directional lamps cast shadows, a selected lamp shows how far it reaches, and light icons show their kind, colour and direction.

Characters added to maps with small rooms, such as the toilets, stay inside the room they start in. Doors close as smoothly as they open.

### The home page and updates

News posts can show pictures, still or moving, and say who wrote them; a post rises over the banner when you open it. Update available now downloads and installs the new version by itself, from the home page or the editor's status bar. Map pictures show as soon as Starter Content: Maps is installed, without a restart.

### Smaller changes

- Scenes are saved as .rkscene files; older scenes move to it on their next save.
- Properties has one Animation page and one Profile page, which holds Profile, Likes and H traits.
- Keyframes show as diamonds, as in other animation tools.

### Downloads

- Windows: `Renkatsu-0.3.0-windows-x64-setup.exe`, or `Renkatsu-0.3.0-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.3.0-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.3.0-linux-x86_64-portable.tar.gz`.

## 0.2.2 - 2026-11-22

Renkatsu 0.2.2 lights maps and characters together. Lamps light the room and the characters in it and cast shadows, characters shade the map they stand on, and CharaStudio's colour filters, fog, depth of field and sun shafts are there to set the mood. A map's furniture can now be moved, and its doors opened.

### Lights

Lights now come in kinds. The character light is the one CharaStudio has: it has its colour, and either stays fixed in the scene at CharaStudio's angle, turned with two angles of its own, or follows the camera. Beside it you can add directional, point and spot lamps from the Add menu. A lamp lights the characters with a soft toon edge, so its light sits on skin and clothes the way the game's shading does, and it lights the map too. Each lamp says whether it lights the map, the characters or both.

Light groups decide which character light reaches which character. Put a character in a group and she takes that group's character light; a group that no character light reaches leaves her lit by the room alone. Lamps can be limited to groups in the same way, so one character can stand in a spotlight while another stays in the dark.

Shadows come from more places now. Characters cast the map sun's shadow on floors and walls, outdoors and wherever a sunbeam falls through a window. Low things keep their shadows too: benches, desks and a character's legs shade the floor right where they stand. A point or spot lamp with Shadows ticked casts its own shadows, a spot along its cone and a point lamp all around it, so a lamp in a dark room throws a character's shadow on the wall behind her, and her hair and skirt shade her. Two lamps cast shadows at once, as CharaStudio allows two added lights; new lamps start without shadows, since each one costs drawing time.

### Maps

Light intensity, under the map's properties, darkens a map for evening and night scenes. The character light follows it unless you unlink it, so lamps are what light a dark room, and a lamp alone can light a character there. Filter decay keeps a dark room's colours from turning deep red as the light goes down; it starts at half.

A map's movable furniture and props are now objects of the scene, under the map in the Outliner, grouped by kind with a count: a classroom has its 25 desks and 25 chairs. Move, turn, scale or hide them, delete them, or copy them with Ctrl+D, and Reset puts a piece back where the map had it. Clicking a piece in the viewport selects it, and a selected piece gets the blue outline a selected character has: if it shows the outline, it can be moved. The doors that open and close in the game, such as the toilet stalls and the shower doors, have an Open switch. With the Play menu's Map objects on and the scene playing, a door swings open or shut; the live stage's moving lights play too.

Mirrors reflect the room and the characters in the eight maps that have them, from the toilets to the love hotel's mirrored wall. The map's own controls have a place of their own: Map mode in the rail, key 5, holds the time of day, Light intensity, Filter decay, fog, sun shafts, the colour filter and walls that hide.

When a character is added to a map, or a map is added to a scene with characters, she stands on the floor where the camera can see her, even in small rooms such as the toilets, and a saved scene opens with a view of her that no desk is in the way of.

### Effects

Every screen effect lives in the Effects folder of the Outliner: ambient occlusion, bloom, the vignette, the colour filter, fog, depth of field and sun shafts. The colour filter has CharaStudio's 17 filters and their blend, or follows the map's time of day, so evening and night tint the whole picture the way the game does.

Fog has presets, Light haze, Rainy day, Thick fog, Morning mist and Dark night, with how far one sees in metres and a ground mist that hangs near the floor; leaves, grass and glass fog with the rest of the room. Depth of field keeps sharp what the camera turns around, and sun shafts pour from the sun when you look towards it.

### Characters and the viewport

Characters take liquid on the skin and the clothes, at the game's levels.

Only lights and cameras show icons in the viewport now, since everything else can be clicked as itself. The icons shrink with distance, fade behind walls and gather into one when crowded, and Ctrl+H hides them. The camera widens to a 50° lens while you move around and comes back to the 23° framing lens when it focuses on something; Alt and the mouse wheel change the lens in use, with a meter like the fly speed's.

### Downloads

- Windows: `Renkatsu-0.2.2-windows-x64-setup.exe`, or `Renkatsu-0.2.2-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.2.2-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.2.2-linux-x86_64-portable.tar.gz`.

## 0.2.1 - 2026-11-19

Renkatsu 0.2.1 offers Starter Content: Maps, so the maps of 0.2.0 work without a Koikatsu install.

### Starter Content: Maps

Starter Content: Maps holds the 42 maps of CharaStudio's list with their pictures: the school's classrooms, hallways, toilets, club rooms and staff room, the gym, the pool and the rooftop, and outside the school the park, the church, the train and the rest. They are the game's own vanilla maps, without mods. The download is 1006 MB, and 1.12 GB once installed.

To get it, open Packages at the bottom of the project selector's side menu and click Download next to Starter Content: Maps. A download that breaks off goes on from where it stopped, and the file is checked against its checksum before it is installed. The package is installed once for your user, and every project can use it.

With it installed, the Maps library lists its maps under the package's name. They work as maps from the game do: a map added to a scene is copied into the project as an .rkmap file, with every time of day, so the project keeps opening with its map even if the package is removed later.

If you have Koikatsu and its folder is set, you do not need this package: the library already lists the game's maps.

### Downloads

- Windows: `Renkatsu-0.2.1-windows-x64-setup.exe`, or `Renkatsu-0.2.1-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.2.1-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.2.1-linux-x86_64-portable.tar.gz`.

## 0.2.0 - 2026-11-19

Renkatsu 0.2.0 adds maps: a scene can now stand in one of CharaStudio's maps, at any time of day, instead of on a grey backdrop.

### Maps

The Maps library shows the maps of CharaStudio's list, each with its picture, grouped by place: the school, outside and the rest. A search finds a map by its name. Add, Map puts a map object in the scene, and Change map in the viewport bar, or Import from library in Content, picks which map it is. A scene has one map at a time.

Maps are drawn with what the game baked into them: the light and shadow in their lightmaps, the sun's real-time shadows, the sky dome, foliage, reflections from their reflection probes, normal maps and emission. Each map comes in day, evening and night where the game has them, chosen under Time of day in the viewport bar or in Properties. Rooms have walls that step aside when the camera is outside them, so you can look in from any angle, as in CharaStudio. Hide walls in Properties turns that off.

A map you add is copied into the project's Maps folder as one .rkmap file, which holds its meshes, textures, light and picture, for every time of day. The project then opens with its map on a computer without Koikatsu, and an .rkmap file can be imported from disk with Import from file. A map moves and turns with its object, so a scene can be placed anywhere in it.

Maps come from your Koikatsu install. Starter Content: Maps, which brings them without the game, follows in 0.2.1. What maps do not do yet: characters are lit by the scene's key light, not by the map's sun, and they cast no shadows onto the map. Maps from mods are not read yet.

### Placing objects

Snap to floor, or the End key, drops the selection straight down onto what lies below it: the map's floor or furniture, another character, or the ground when there is no map. A character lands on its feet.

Attach, or the P key, puts an object on another object or on one of a character's bones, such as a hand or the head. An attached object follows that bone while animations play, and Detach puts it back on its own where it is. The Outliner shows what is attached to what, and dragging an object onto another in the Outliner attaches it.

Grid, or the G key, draws a grid on the ground, and moves along the scene's axes snap to it. Frame all, Shift and F, frames the whole scene, and the camera can now focus on any object, not only characters.

### Editor

Loading runs in the background. Characters, maps and the game's content load on their own threads while the window stays responsive, with their progress shown.

The home page of the project selector shows news: posts like this one, and every release with its notes. A post opens in full with a click.

When a new version is out, Install Update downloads it, installs it and starts Renkatsu again on its own.

Male characters show in blue in the Outliner, Content and Properties, as a different kind of card. Content shows characters as tiles with a face shot of each. The parts that clothes uncover are drawn, with Uncensor Selector's choices from the card. Extra outfits keep the names the card gives them. Pantyhose and sheer tights are drawn with their own shaders. Texts across the editor are shorter.

### Downloads

- Windows: `Renkatsu-0.2.0-windows-x64-setup.exe`, or `Renkatsu-0.2.0-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.2.0-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.2.0-linux-x86_64-portable.tar.gz`.

## 0.1.8 - 2026-11-18

Renkatsu 0.1.8 moves, rotates and scales objects in the viewport, selects them there, and lets every shortcut be changed.

### Gizmos

- Move, Rotate and Scale (W, E, R) draw gizmos in the style of Unreal Engine 5, for every object, lights included.
- Global or local axes (X), and the pivot (Z): each object's origin or the centre of the selection. These sit in a block beside the tools while a transform tool is active.
- Several selected objects move, rotate and scale together.
- A drag along one axis draws a line across the viewport and shows the amount beside the gizmo.
- Snap (\) works in steps of your own for moving, rotating, scaling and the grid. Ctrl turns snapping around for one drag.
- One drag is one undo step. Escape or a right click cancels it.

### Selecting

- A click selects what is under the pointer, Ctrl click adds or takes away, and a drag on empty space selects with a box.
- Lights and other objects without a body have a small icon to click.

### Editor

- Every action has a key. Help, Keyboard shortcuts (F1) lists them and changes them.
- View, Show inputs (F8) shows the keys you press and what they did in a corner of the viewport.
- The Content tree and the Outliner show lines for depth and fold every folder that holds others.
- An empty folder says so, and a project's empty state shows only while it holds nothing.
- The Card row in Properties picks from the project's cards.
- The mode rail lists Game and Story, which are not available yet.

### Downloads

- Windows: `Renkatsu-0.1.8-windows-x64-setup.exe`, or `Renkatsu-0.1.8-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.1.8-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.1.8-linux-x86_64-portable.tar.gz`.

### Known problems

- Snap to floor and the grid are in the bar but do nothing yet.
- A selected character is not highlighted in the viewport.
- Characters cannot be posed by hand yet (FK and IK).
- Moving and deleting files in Content cannot be undone.
- Koikatsu Sunshine content is not supported.

Renkatsu is meant for adults. If it is useful to you, you can support it on [Ko-fi](https://ko-fi.com/mihnea8848).

## 0.1.7 - 2026-11-17

Renkatsu 0.1.7 keeps who a character is, not only how it looks.

### Character profiles

- A character in the scene now shows its card's profile in Properties, under
  pages of its own: name, nickname, personality, voice pitch, birthday, blood
  type, club and traits; what it likes; and its H traits, with what it refuses
  and where it is weakest. A male card shows aggressiveness, diligence and
  kindness in place of the rest.
- Anything changed there stays in the scene for that character. The card on
  disk is never written, and each page has its own way back to the card's
  values.
- Traits and likes take entries of your own, beyond the game's, marked with a
  star.

### Animations

- The nine groups the H scenes list sit under one H Animations row in the
  import window, with their groups and categories a step further in, so
  CharaStudio's own groups are what the list opens on.
- Which sheet lists an animation is read from the game's own data, so this
  works from a Koikatsu folder, from Starter Content and from a mod, and
  animation files carry it with them.

### Editor

- An empty folder in Content says what belongs in it and offers the two ways
  to put something there.

### Upgrading

Projects and scenes made with 0.1.6 open unchanged. Starter Content is the
same download as before; nothing needs reinstalling.

## 0.1.6 - 2026-11-17

Renkatsu 0.1.6 lists the rest of the game's animations and names them in English.

### Animations

- The animation list reads every list Koikatsu ships, not only part of them. With a Koikatsu folder the editor lists 5728 animations instead of 2584, in the same groups and categories CharaStudio puts them in.
- The names of the new groups, categories and animations are translated like the rest of the list, so nothing shows in Japanese any more.
- An animation whose bundle the install lacks is still left out, as the game leaves it out.

### Starter Content

- Starter Content: Poses is now Starter Content: Animations & Poses and carries 3860 animations instead of 716, so a PC without Koikatsu gets the same list the game gives.
- It is a larger download than before: 648 MB, and 898 MB once installed.
- The package takes the bundles its own list points at, so every animation it lists has a bundle to play.

### Upgrading

The new Starter Content archive is a separate download on the starter-content-1 release. Install it from Window, Packages to get the added animations without a Koikatsu folder. Projects made with 0.1.5 open unchanged.

## 0.1.5 - 2026-11-17

Renkatsu 0.1.5 makes animations part of the project, with an importer that previews them, and adds context menus.

### Animations

- What CharaStudio calls Anime are now Animations, static or moving. Poses is kept for hand made poses, which come with FK and IK.
- A project keeps its own animations. Content, Animations shows the project's, and when there are none it offers Import from file and Import from package.
- The importer lists sources (Koikatsu, packages, mods), groups and categories with counts, a search and a static or moving filter, and plays the highlighted animation on the selected character in a live preview.
- Imported animations are copied into the project as `.rkanim` files, so a project plays them on a PC without the package or Koikatsu.
- Packages can add their own groups and categories, or add to existing ones by name. See [docs/packages.md](https://github.com/Mihnea8848/renkatsu/blob/main/docs/packages.md).
- A character's Properties picks its animation from the project's.

### Editor

- Right click menus in Content (rename, duplicate, copy, cut, paste, move, new folder, import here, apply, set as icon, show in file manager, delete) and in the Outliner (focus, apply animation, rename, duplicate, copy, cut, paste, hide, select children, add child folder, unparent, delete). Ctrl click selects several objects. Renamed and moved files stay linked in the scenes that use them.
- Clothing is in the Character palette, above Outfit. The character's bar keeps Load card and Modules.
- Number fields take typed values after a click; Enter keeps the value, Escape cancels.
- Selected text stays readable, and flying the camera is slower.

### Downloads

- Windows: `Renkatsu-0.1.5-windows-x64-setup.exe`, or `Renkatsu-0.1.5-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.1.5-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.1.5-linux-x86_64-portable.tar.gz`.

### Known problems

- Characters cannot be posed by hand yet (FK and IK come next).
- Pushup does not react yet when clothing is toggled.
- Moving and deleting files in Content cannot be undone.
- Koikatsu Sunshine content is not supported.

Renkatsu is meant for adults. If it is useful to you, you can support it on [Ko-fi](https://ko-fi.com/mihnea8848).

## 0.1.4 - 2026-11-17

Renkatsu 0.1.4 dresses and poses characters as CharaStudio does.

### Clothing

- Each clothing category (top, bottom, bra, underwear, gloves, pantyhose, socks, shoes) can be on, half off or off, with the game's own rules: which states a piece has, and which pieces pull others along (a one-piece top takes the bottom with it, shoes come off with their heels).
- A character's Properties has a Clothing section, with all on, all half off and all off. The state is saved with the scene and can be undone.

### Poses and animations

- The game's 716 poses and animations, in CharaStudio's own groups and categories, with a static or dynamic filter. Apply one from Content, Poses, or from a character's Properties, with speed, start and looping.
- Play, pause and stop now drive the whole scene: animations and physics together.
- Animation lists from your mods and packages add their own groups and categories, as in CharaStudio.

### Packages

- Starter Content: Poses brings the game's poses and animations without a Koikatsu install (156 MB). Window, Packages offers it.
- `rk package new` and `rk package build` make your own packages, with zipmods, bundles and cards. See [docs/packages.md](https://github.com/Mihnea8848/renkatsu/blob/main/docs/packages.md).

### Downloads

- Windows: `Renkatsu-0.1.4-windows-x64-setup.exe`, or `Renkatsu-0.1.4-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.1.4-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.1.4-linux-x86_64-portable.tar.gz`.

### Known problems

- Characters cannot be posed by hand yet (FK and IK come next), and community pose files cannot be imported yet.
- Cards that use mods need those mods, which come with a Koikatsu install.
- Koikatsu Sunshine content is not supported.

Renkatsu is meant for adults. If it is useful to you, you can support it on [Ko-fi](https://ko-fi.com/mihnea8848).

## 0.1.3 - 2026-11-16

Renkatsu 0.1.3 brings the full CharaStudio look without a Koikatsu install, and tells you when a new version is out.

### Fixed

- Without Koikatsu, 0.1.2 drew the CharaStudio look without its colour filter, so characters still looked pale. The colour table comes from the game's Studio files, which Starter Content did not carry. Starter Content: Characters & Clothing 1.1.0 carries them (about 1 MB more).
- The viewport keeps its plain grey background when the scene has no map. The CharaStudio effects stay on the characters.

### New

- Renkatsu checks GitHub at start for a newer version and shows it in the project selector and the status bar; a click opens the release page. Preferences can turn this off. Nothing about you is sent.
- The Packages window matches the rest of the editor, with one line per package, its version and size, and an orange note when an update is available.
- New scenes' key light starts at intensity 0.85.
- Starter Content's first package is now called Characters & Clothing, since it holds every vanilla clothing item and accessory too.

### Updating

- Install 0.1.3 over 0.1.2 with the installer for your system.
- If Starter Content 1.0.0 is installed, open Window, Packages and choose Update.

### Downloads

- Windows: `Renkatsu-0.1.3-windows-x64-setup.exe`, or `Renkatsu-0.1.3-windows-x64-portable.zip`.
- Linux: `Renkatsu-0.1.3-linux-x86_64-installer` (make it executable with `chmod +x` and run it), or `Renkatsu-0.1.3-linux-x86_64-portable.tar.gz`.

Both installers can download Starter Content on the way.

If Renkatsu is useful to you, you can support it on [Ko-fi](https://ko-fi.com/mihnea8848).

## 0.1.2 - 2026-11-16

Renkatsu 0.1.2 makes characters look as they do in CharaStudio, and works without a Koikatsu install.

### The CharaStudio look

CharaStudio puts four screen effects on its camera by default: ambient occlusion, bloom, a colour filter and a vignette. Renkatsu now draws them, ported from the game's own code and shaders with the game's own settings. Characters no longer look pale: on 41 reference cards, pictures match CharaStudio's at 99.0% for the full body and 99.4% for the face, from about 90% before.

### Starter Content

- Starter Content: Characters is Koikatsu's own vanilla character content: every body, face, hair style, clothing item and accessory, with the official updates, and the game's default characters. No mods, community cards, voices or H content.
- With it, Renkatsu works without Koikatsu: new projects start with Renkatsu-Chan, and characters can be imported from it.
- Renkatsu Studio offers it in the project selector when there is no Koikatsu folder, and in Window, Packages, where packages are downloaded, checked, updated and removed. It is 795 MB to download, from the [Starter Content 1](https://github.com/Mihnea8848/renkatsu/releases/tag/starter-content-1) release.
- File, Import from a package and the Content browser's "From a package" import its characters into a project.

### Installers

- Windows: `Renkatsu-0.1.2-windows-x64-setup.exe`. It can download Starter Content during setup. `Renkatsu-0.1.2-windows-x64-portable.zip` runs without installing.
- Linux: `Renkatsu-0.1.2-linux-x86_64-installer` installs Renkatsu Studio for your user, with an application menu entry, an optional desktop shortcut and an `uninstall.sh`, and can download Starter Content on the way. Make it executable (`chmod +x`) and run it. `Renkatsu-0.1.2-linux-x86_64-portable.tar.gz` holds the same programs with an `install.sh`.

Both include the `rk` command line tools.

### Also

- The project selector and Preferences set the Koikatsu folder, which is optional.
- Interface text uses Open Sans on every system, and Japanese names draw with a system Japanese font.

### Known problems

- Characters stand in a T-pose. Posing comes next.
- Cards that use mods need those mods, which come with a Koikatsu install.
- CharaStudio's depth of field, fog and sun shafts (off by default) are not drawn yet.
- Koikatsu Sunshine content is not supported.

If Renkatsu is useful to you, you can support it on [Ko-fi](https://ko-fi.com/mihnea8848).

## 0.1.1 - 2026-11-16

Renkatsu 0.1.1 brings Renkatsu Studio, the editor, with installers for Windows and Linux.

### Renkatsu Studio

- A project selector opens first: recent projects as tiles or a list, with each project's icon or a picture of its last scene, its scene and character counts, and New project and Open project.
- Projects are folders you can move or copy: a readable `<name>.rkproj` file and the folders Characters, Poses, Maps, Items, Scenes, Renders and Mods. New projects can start with Renkatsu-Chan, the game's default character.
- Importing a card copies it into the project together with every mod it needs, after showing how many mods and how much space that takes. The project's own mods are used when it opens, with Sideloader's rule that the newest version wins.
- A scene with an Outliner, Properties and a Content browser: several characters, the key light, folders, undo and redo, rename, hide, duplicate and delete. Moving a character or changing its outfit and shoes shows at once.
- A live viewport that keeps up with the display's refresh rate, with physics, Unity style navigation, and eased focus and reset. Characters are skinned on the GPU.
- The window draws its own title bar and border, after Unreal Engine 5's dark look.

### Downloads

- Windows: `Renkatsu-0.1.1-windows-x64-setup.exe` installs Renkatsu Studio with a Start menu entry. `Renkatsu-0.1.1-windows-x64-portable.zip` runs without installing.
- Linux: `Renkatsu-0.1.1-linux-x86_64.AppImage` runs after `chmod +x`. `Renkatsu-0.1.1-linux-x86_64.tar.gz` holds the same programs with `install.sh`, which adds Renkatsu Studio to the application menu.

Both include the `rk` command line tools.

### Koikatsu

Renkatsu runs without Koikatsu. To use Koikatsu characters, choose your Koikatsu folder in the project selector ("Add Koikatsu folder") or in Edit, Preferences. Renkatsu only reads it and never changes it.

### Known problems

- Characters stand in a T-pose. Posing comes next.
- CharaStudio's screen effects (ambient occlusion, bloom, vignette, colour filter) are not drawn yet, so characters look paler than in the game. This is the main work for 0.1.2.
- Characters need a Koikatsu install for now.
- Koikatsu Sunshine content is not supported.

If Renkatsu is useful to you, you can support it on [Ko-fi](https://ko-fi.com/mihnea8848).

## 0.1.0 - 2026-11-16

Characters render from the command line and are compared with
captures from CharaStudio.

### Added

- Card, coordinate and Unity bundle readers, the content index with
  Sideloader's item resolution, and character assembly with sliders
- The game's shaders for skin, hair, eyes, face lines and clothes, ported from
  the compiled shaders, in linear colour
- Draw order and stencil from each shader's own passes, with the Hair Shadows
  Fix and Better Repack defaults for eyes and brows
- Plugin data: overlays, MaterialEditor, MoreAccessories, ABMX, Hair
  Accessory Customizer and Pushup
- `rk reference`, which renders a card with the camera and light of a game
  capture and writes both side by side with their difference
