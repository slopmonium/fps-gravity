"""Turns a material into the texture that shows what a surface feels like from close up.

The first object in the collection is a square with the material, which has to repeat without a seam.
Nodes and photos both work. Written is <name>.webp:
  red, green   the shape of the surface, three times as steep as it is, as most are very flat
  blue         how much rougher than usual, 0.5 is as usual
  alpha        how much brighter than usual, 0.5 is as usual
"""

import os

import numpy as np

import baking
import pictures

SIZE = 512
STEEPER = 3.0


def export(out, name, collection):
    baking.prepare()
    square = collection.objects[0]
    baking.only(square)
    shape = baking.bake(square, SIZE, 16, type="NORMAL")[..., :2]
    rough = baking.bake(square, SIZE, 8, type="ROUGHNESS")[..., :1]
    shade = baking.bake(square, SIZE, 8, type="DIFFUSE", pass_filter={"COLOR"}).mean(axis=2, keepdims=True)
    print("%s: roughness %.2f on average" % (name, rough.mean()))
    values = [(shape - shape.mean(axis=(0, 1))) * STEEPER + 0.5, rough - rough.mean() + 0.5, shade / shade.mean() * 0.5]
    pictures.save(np.concatenate(values, axis=2), os.path.join(out, name + ".webp"), 92)
