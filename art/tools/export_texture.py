"""Turns a texture's .blend into the pictures that the game lays on surfaces. What it holds decides how:

  a collection `Tile`      panels that repeat over walls and floors, see tile.py
  a collection `Finish`    what a material feels like from close up, see finish.py
  a collection `Mask`      plain values, see mask.py
  a collection `Stickers`  a sheet of labels, screws and vents, see stickers.py
"""

import bpy

import finish
import mask
import stickers
import tile

MAKERS = {"Tile": tile, "Finish": finish, "Mask": mask, "Stickers": stickers}


def export(out, name, _bakes):
    kinds = [kind for kind in MAKERS if kind in bpy.data.collections]
    if len(kinds) != 1:
        raise SystemExit("A texture needs one of the collections %s." % ", ".join(MAKERS))
    MAKERS[kinds[0]].export(out, name, bpy.data.collections[kinds[0]])
