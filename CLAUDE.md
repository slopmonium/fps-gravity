# Antinormal

Godot 4.8 (GDScript). The web version on GitHub Pages uses `gl_compatibility`, the Windows and Linux versions in releases use `forward_plus`. README.md says how to run, test, export art and build.

## Rules

- Code follows single responsibility and low coupling. A node does one thing, emits signals, and gets what it needs through `@export` or from whoever makes it. Only `src/main.gd`, `src/main.tscn` and `src/game/stage.*` know all parts.
- Rooms, models and textures are made in Blender, not in code. Never edit `assets/rooms`, `assets/models` or `assets/textures` by hand: change the `.blend` in `art/` in place (the user edits them too) and run the exporter.
- What only Forward+ can do goes into `src/desktop`, which the web version is built without. Nothing outside may name it: `main.gd` adds it as an `Addition`.
- Everything that gravity can point at is on physics layers 1 and 2 (`Layers.GRAVITY`). Details and props never are.
- Ask `PersonalGravity` and `GravityField` which way is down and which way leads somewhere. Nothing may assume that down is -Y.
- New assets must be CC0 or CC-BY, and be listed in CREDITS.md and `data/credits.txt`.

## Where things are

- `src/gravity`: the gimmick, without any game around it
- `src/player`, `src/weapon`, `src/combat`, `src/enemies`, `src/pickups`, `src/station`: things in the world
- `src/enemies/look`: how robots move, glow, smoke and flinch. One node for each, joined by signal connections in the robots' scenes
- `src/run`: waves, rooms in order, the tour without robots, score, records
- `src/game`: the state of the game, the title, and the nodes that connect parts
- `src/input`: devices write a `PlayerIntent`, the player only reads that
- `src/ui`, `src/audio`, `src/effects`: show and play what the rest announces
- `src/settings`: the player's choices, and the nodes that carry them out everywhere
- `src/models`: brings robots, the door, pickups and what the player holds in from Blender
- `src/desktop`: real lamps, bounced light, reflections, haze and more effects, and a node for each graphics detail
- `data/`: waves, sounds, credits

## Good to know

- The web build has no threads, so sounds play as samples. Keep music loops short, as they are held in memory unpacked.
- Phones can be slow: nothing may depend on a short frame. Use exact solutions (`exp`, `Spring`) instead of adding up steps.
- Walls are bright: additive effects can't be seen on them. Mix in a strong colour instead.
- Godot bakes the light of rooms with `LightmapGI` (`art/tools/light`), from the lamps, sky and glow that the exporter writes into `assets/rooms/*_lamps.json`. On the web, and on desktop with *Room light: Baked*, all light is baked. Otherwise the lamps are real (`RoomLamps`) and only bounced light is baked.
- All baked light on walls is a small picture (`_light.webp`) that `baked.gdshaderinc` shows, as `LightmapGI`'s own are too large for the web. Bounced light is used as `LightmapGI` made it. In both cases the light probes in the `.lmbake` files light what moves: its meshes need `GI_MODE_DYNAMIC`, which `import_model.gd` sets.
- The lightmapper skips nodes without an owner, bakes area lamps twice as bright as Godot draws them (`LAMP_SHARE`), and only looks from a surface to the middle of a lamp: lamps in `.blend` files must not be sunk into anything.
- Hits and explosions are a `Burst` of parts in `src/effects/parts`. An effect's Y axis points away from the surface that was hit. Flashes and filmed fire turn to the camera in their shader, with the Y axis as "up".
- Godot gives colours to shaders differently in `gl_compatibility`. `web_colours.gdshaderinc` makes them look the same in both.
- Headless runs count as `forward_plus`, so the tests have the desktop parts too.
- Rooms are on visual layer 2, so the headlight of the player's camera only lights things that move.
- Materials name their `finish` in a custom property in Blender, and `Finish` gives them its pictures. At Low quality the grain is left out (`fine_grain`). All surfaces share the shaders in `src/station/shaders`: `baked.gdshaderinc` with baked light, `lit.gdshaderinc` with lamps.
- The station is nearly new. Keep wear on edges so faint that it only shows from close up.
- Stickers are a mesh of their own in a room, with the light of what they lie on, so `--quick` is enough after changing them, without baking light.
- The rifle and the hands have baked pictures of their own (`skin.py`) and Godot's standard material, which `HeldModel` draws with a narrower view and in front of walls. Glowing materials aren't baked, as the game changes how bright they are.
- If a model lost its colours, a shader did not compile while it was imported. Delete `.godot/imported/*.glb-*` and import again.
- Each room has a `Mirror`, a reflection probe. With baked light only meshes on visual layer `Mirror.SHINY_LAYER` reflect it, as phones have no time for more, and baked surfaces have a picture from Blender for that. Both are taken from `reflect_from`, a custom property of the Blender scene, or from the middle of the room if nothing is there.
- Probes see only visual layer 2 and `Mirror.SHOWN_LAYER`. A lamp that is on neither leaves what they see dark.
- A probe's settings are stored in the imported room. After changing `mirror.gd`, delete `.godot/imported/*.glb-*` and import again.
- Window panes have a colour attribute: red is 0 at the polished edge, green is 0 for the sheet outside. A pane without it is plain glass.
- In `blend_premul_alpha` shaders, leave `PREMUL_ALPHA_FACTOR` alone: at 0 nothing of the surface is left.
- Adding an object to a Blender scene is slow when there are thousands. Use `meshes.solid_copies` for many.
- Light maps are imported without loss, as lossy blocks show on softly lit props.
- Exporting empties `@export` properties of the type `PackedStringArray` in scenes. Use `Array[String]`.
- Opening the editor, also for a bake, writes `project.godot` in another layout. `git checkout project.godot` undoes that.
- After adding a class with `class_name`, run `--import` once before the tests.
- A dynamic `load()` needs a `# godot-ci: keep ...` comment, or the check in CI fails.
- The picture goes behind the notch and the home bar of phones. Anything to read or touch near an edge goes inside a `SafeArea`.
- Don't use `relative` of touch events: on the web, Godot mixes up the fingers in it when there are several.
- Put a robot somewhere with `Robot.place`, as its gravity has to follow. Setting its transform alone leaves that as it was.
- Robots' poses come from the `AnimationTree`, then from the modifiers below the skeleton, in their order. `get_bone_global_pose` only knows the modifiers' part while `modification_processed` is emitted.
- `GeometryInstance3D.transparency` does nothing in `gl_compatibility`. Use `Fade`.
- Robots share their materials. `RobotLights` gives one robot its own before changing them.
- What hangs on each bone is measured while a model is imported (`PartBoxes`). After changing that, delete `.godot/imported/*.glb-*` and import again.
- Engine classes that only the engine itself names, such as `AnimationNodeOutput`, go into `build/keep.txt`. Then write `build/pinned-classes.txt` again: `python3 -I -B build/audit/audit_project.py . --godot-version <v> --godot-commit <c> --emit-pins build/pinned-classes.txt`, with the values from `build/versions.env`.
- The web version is built without the files in its preset's `exclude_filter`. The test group `export` fails when something outside `src/desktop` uses one of them.
- On the web Godot draws no separate depth first (`driver/depth_prepass/enable.web`). Phones round it differently from the colours, and then the background shows through what the player holds. Godot leaves it out on phones by itself, but browsers hide which chip it is.
