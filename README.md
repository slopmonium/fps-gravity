# Antinormal

A first-person shooter in a space station where down is wherever you choose.
Hold **E**, look at a wall, a ceiling or a column, let go, and that is your floor.

**Play it in the browser: https://slopmonium.github.io/fps-gravity/**

**For Windows and Linux: [download the latest release](https://github.com/slopmonium/fps-gravity/releases/latest).**
It has real lamps with shadows, bounced light, reflections, haze and more effects, which browsers can't show.
Unpack the ZIP file and start `Antinormal`. Windows may warn about an unknown publisher: choose *More info*, then *Run anyway*.
The High quality is meant for a graphics card such as an RTX 3070. *Settings > Graphics* has lower ones, and every detail can be set there on its own.

![The atrium, seen from its column](docs/atrium.webp)

## How to play

Clear the five rooms of the station wave by wave. Every room you clear opens the way to the next one.
Beat the Warden in Command to open endless mode, where your best score is kept.

| | Mouse and keyboard | Touch |
| --- | --- | --- |
| Move | WASD or arrow keys | left thumb, anywhere on the left |
| Look | mouse | right thumb, anywhere on the right |
| Fire | hold the left button | hold the fire button, drag it to aim |
| Switch gravity | hold E to aim, let go to switch | hold the arrow button, drag it to aim, let go |
| Jump | Space | chevron button |
| Pause | Esc or P | pause button |
| Full screen | F11 or Alt+Enter | |

- Gravity turns to the opposite of the normal of the surface you look at. Crates, plants and robots don't count: you aim right through them. It also works in mid-air.
- Columns and tubes pull towards their axis, so you can walk all the way around them.
- The shield comes back by itself, health only from green cells.
- Robots that you destroy while falling count twice.
- Walkers switch gravity too, and follow you.
- *Explore* in the menu opens all doors and sends no robots, for a walk around the station.

## Working on it

You need [Godot 4.8](https://godotengine.org/download) (the standard build). Open the folder and press F5.
Models, rooms and textures are made in [Blender](https://www.blender.org) 5.3 or newer. You only need it to change them.

### Changing a room, a model or a texture

The `.blend` files in `art/` are the source, and the files in `assets/` are made from them. Edit, save, and export:

```sh
blender -b art/rooms/dock.blend -P art/tools/export.py            # some seconds, and for rooms up to a minute
blender -b art/rooms/dock.blend -P art/tools/export.py -- --quick # rooms keep what their shiny walls reflect
```

After changing a room, let Godot bake its light. It takes the room's lamps, its sky and how much its lights glow from the `.blend`:

```sh
godot --headless --path . --import                                                           # the new shapes
godot --editor --path . --script res://art/tools/light/bake.gd -- dock                       # the light
godot --editor --path . --script res://art/tools/light/bake.gd -- dock --rays=32             # a quick try
```

Without a name, it bakes all rooms. A graphics card makes this much quicker. Without one, `--rays=64` keeps it bearable:
the light in this repository was baked like that, in 20 to 35 minutes for each large room.
It writes three things next to the room:

| | | |
| --- | --- | --- |
| `dock_light.webp` | all light on walls and things | web, and desktop with *Room light: Baked* |
| `dock_probes.lmbake` | all light in the air, for robots, doors and the rifle | the same |
| `dock_bounced.lmbake` and `.exr` | only light that has bounced off something, on walls and in the air | desktop, where the lamps are real |

Two custom properties of the Blender scene say how much light the glowing materials give to the room, where 1 is as much as they shine:
`glow_light` (0.15 unless it is set), and for coloured strips and screens on desktop `coloured_glow_light` (3, as real white lamps outshine them).

Lamps have to be in the open: Godot only looks whether something is in front of their middle.

`python art/tools/export.py art/rooms/dock.blend` does the same with the `bpy` package (`pip install bpy`).
Commit the `.blend` file, what was exported and the light together.

In a room, the **collection** decides what an object is:

| Collection | Solid | Gravity can point at it | |
| --- | --- | --- | --- |
| `Structure` | yes | yes | walls, floors, ceilings |
| `Glass` | yes | yes | window panes |
| `Cylinders` | yes | yes, around the axis | columns and tubes |
| `Props` | yes | no | crates, benches, planters |
| `Details` | no | no | everything that is only to look at |
| `Stickers` | no | no | labels, hatches and vents: flat pieces that lie on other things. The screws of walls and floors are in `art/textures/wall.blend` and `floor.blend` |
| `Spawns` | | | empties. Their `what` says for whom: `player`, `drone`, `walker`, `turret`, `warden`, `pickup`. Their Z axis is up |
| `Lights` | | | lamps |

Robots, the door, the pickup and what the player holds have a `Stickers` collection too. Each sticker moves with what it lies on.
To add one, copy a sticker and move it, or turn its corners to another part of the sheet in the UV editor.

`rifle.blend` and `hands.blend` are seen from close up, so each has a UV map named `skin` and pictures of its own. Everything in their
materials and on their stickers gets baked into those: colour, shape, and light, roughness and metal.

- Their seams are marked. To change how a part is laid out, move its seams, select the part and unwrap it in the UV map `skin`.
- After changing materials or stickers, export without `--quick`, which takes some minutes. With `--quick` they keep the pictures that they have.
- The custom property `skin_size` of the mesh says how many pixels wide the pictures are.
- The rifle sits on the bone `gun` of the hands. What moves both is an action of the hands. Actions of the same name in the rifle only move its own parts.

Robots hang on bones, and everything that belongs to a bone is stiff:

- Their actions are single moves and poses. `idle` always plays. `stowed` and `ready` say where the guns are before and while they shoot. `bite`, `crouch` and `land` are laid over the rest. How they are mixed is in `src/enemies/look/mixes`.
- There is no action for walking: the game puts each foot on what is under it. Each leg needs the bones `upper`, `lower` and `foot` with its number, in the order in which the legs sit around the body.
- When a robot breaks, most bones fly off with what hangs on them.

What a surface feels like from close up comes from its material's custom property `finish`:

| `finish` | | Made from |
| --- | --- | --- |
| `paint`, `brushed`, `rubber`, `composite` | painted and brushed metal, rubber, woven fibre | nodes in Blender |
| `fabric`, `grip` | gloves, and what hands hold on to | photos |
| `stickers` | takes the shape from the sheet in `art/textures/stickers.blend`, and the colour from the material | models in Blender |

Materials whose name begins with `wall`, `floor` or `armour` also get the panels from the file of that name in `art/textures`. `src/station/tiles.gd` says how large they are.

A new `.blend` in `art/textures` with a `Finish` collection makes another one: a square of 25 cm that repeats.
The exporter finds rounded edges by itself and lets a little paint come off there. `worn` in `src/station/shaders/finish.gdshaderinc` says how much.

### Changing an explosion or a hit

Each effect is a scene in `src/effects`, made of parts from `src/effects/parts` and of particles: a flash, light on what is around,
filmed fire, an ember on the wall, sparks and smoke. Each part has its own `delay` and how long it `lasts`.

The fire is filmed in `art/sprites/explosion.blend`, a cloud of noise that burns and turns to smoke. Its material has keyframes for how large, hot and dense it is
(`Size`, `Heat`, `Density` and more).
The export draws all its frames into one picture, as the scene has the custom property `columns`. Red is heat, green is light on the smoke. The game adds the colours,
so the same film is orange on robots, blue where the rifle hits a wall and red where a robot's shot does.

### Changing the waves

`data/waves/` has one file per room, with the robots of each wave. Open them in Godot's inspector.
`endless.tres` decides how quickly endless mode gets harder.

### Tests

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/run.gd             # all
godot --headless --path . --fixed-fps 60 --script res://tests/run.gd -- gravity  # one group
```

The `campaign` group has a bot play the whole game, from the first room to the Warden and on into endless mode.

### Building

Every push to `main` is tested, built and put on GitHub Pages by `.github/workflows/build.yml`. Pull requests are tested and built too.
This needs **Settings > Pages > Source: GitHub Actions**.

To release the Windows and Linux versions, [make a release](https://github.com/slopmonium/fps-gravity/releases/new) on GitHub with a new tag such as `v0.2.0`.
The same workflow then adds their ZIP files to it, which takes some minutes. The game shows the version of the tag.

The builds use a Godot engine without the parts that the game does not use, which makes the download much smaller, and with the fixes in `build/patches`.
`build/web.gdbuild` and `build/desktop.gdbuild` list the parts left out. When the game starts to use a new engine class, the check *Check build profile* fails. Then run this and commit the result:

```sh
godot --headless --path . --import
godot --headless --path . --script res://build/detect_classes.gd -- build/web.gdbuild res://tests res://src/desktop
godot --headless --path . --script res://build/detect_classes.gd -- build/desktop.gdbuild res://tests
```

To export by hand, install Godot's export templates, clear *Custom Template* in the preset, and export.

## Credits

See [CREDITS.md](CREDITS.md). The code is under the [MIT License](LICENSE).
