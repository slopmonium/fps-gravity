# Antinormal

A first-person shooter in a space station where down is wherever you choose.
Hold **E**, look at a wall, a ceiling or a column, let go, and that is your floor.

**Play it in the browser: https://slopmonium.github.io/fps-gravity/**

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

- Gravity turns to the opposite of the normal of the surface you look at. Crates, plants and robots don't count: you aim right through them. It also works in mid-air.
- Columns and tubes pull towards their axis, so you can walk all the way around them.
- The shield comes back by itself, health only from green cells.
- Robots that you destroy while falling count twice.
- Walkers switch gravity too, and follow you.

## Working on it

You need [Godot 4.8](https://godotengine.org/download) (the standard build). Open the folder and press F5.
Models, rooms and textures are made in [Blender](https://www.blender.org) 5.3 or newer. You only need it to change them.

### Changing a room, a model or a texture

The `.blend` files in `art/` are the source, and the files in `assets/` are made from them. Edit, save, and export:

```sh
blender -b art/rooms/dock.blend -P art/tools/export.py            # with baked light, some minutes
blender -b art/rooms/dock.blend -P art/tools/export.py -- --quick # new shapes, old light, some seconds
```

`python art/tools/export.py art/rooms/dock.blend` does the same with the `bpy` package (`pip install bpy`).
Commit the `.blend` file and what was exported together.

In a room, the **collection** decides what an object is:

| Collection | Solid | Gravity can point at it | |
| --- | --- | --- | --- |
| `Structure` | yes | yes | walls, floors, ceilings |
| `Glass` | yes | yes | window panes |
| `Cylinders` | yes | yes, around the axis | columns and tubes |
| `Props` | yes | no | crates, benches, planters |
| `Details` | no | no | everything that is only to look at |
| `Spawns` | | | empties. Their `what` says for whom: `player`, `drone`, `walker`, `turret`, `warden`, `pickup`. Their Z axis is up |
| `Lights` | | | lamps for the bake |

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

The build uses a Godot engine without the parts that the game does not use, which makes the download much smaller.
`build/antinormal.gdbuild` lists those parts. When the game starts to use a new engine class, the check *Check build profile* fails. Then run this and commit the result:

```sh
godot --headless --path . --import
godot --headless --path . --script res://build/detect_classes.gd -- build/antinormal.gdbuild
```

To export by hand, install Godot's export templates, clear *Custom Template* in the `Web` preset, and export.

## Credits

See [CREDITS.md](CREDITS.md). The code is under the [MIT License](LICENSE).
