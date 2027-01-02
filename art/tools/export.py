"""Exports .blend files to the game.

    python art/tools/export.py art/rooms/dock.blend           (with the bpy package)
    blender -b art/rooms/dock.blend -P art/tools/export.py    (with Blender)

    --quick         keeps a room's baked light and reflections as they are, to try a new shape at once
    --reflections   draws a room's reflections again, and keeps its baked light
"""

import argparse
import os
import sys

import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import export_model  # noqa: E402
import export_room  # noqa: E402
import export_sprite  # noqa: E402
import export_texture  # noqa: E402

PROJECT = os.path.dirname(os.path.dirname(HERE))
EXPORTERS = {"rooms": export_room, "models": export_model, "sprites": export_sprite, "textures": export_texture}


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    if "-P" in args or "--python" in args:
        args = []
    parser = argparse.ArgumentParser(description="Exports .blend files to the game.")
    parser.add_argument("files", nargs="*")
    parser.add_argument("--quick", action="store_true", help="bake nothing in rooms")
    parser.add_argument("--reflections", action="store_true", help="bake only the reflections in rooms")
    options = parser.parse_args(args)
    bakes = () if options.quick else ("around",) if options.reflections else ("light", "around")
    for path in options.files or [bpy.data.filepath]:
        bpy.ops.wm.open_mainfile(filepath=os.path.abspath(path))
        folder = os.path.basename(os.path.dirname(os.path.abspath(path)))
        if folder not in EXPORTERS:
            raise SystemExit("%s is in none of art/rooms, art/models, art/sprites and art/textures." % path)
        out = os.path.join(PROJECT, "assets", folder)
        os.makedirs(out, exist_ok=True)
        EXPORTERS[folder].export(out, os.path.splitext(os.path.basename(path))[0], bakes)
        print("Exported", path)


main()
