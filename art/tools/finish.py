"""Turns a material into the texture that shows what a surface feels like from close up.

The first object in the collection is a square with the material, which has to repeat without a seam.
Nodes and photos both work. Written is <name>.webp:
  red, green   the shape of the surface, three times as steep as it is, as most are very flat
  blue         how much rougher than usual, 0.5 is as usual
  alpha        how much brighter than usual, 0.5 is as usual
"""

import os

import numpy as np

import flat_bake
import pictures

SIZE = 512
STEEPER = 3.0


def export(out, name, collection):
    flat_bake.prepare()
    square = collection.objects[0]
    for other in collection.objects:
        other.select_set(other is square)
    shape = flat_bake.bake(square, "NORMAL", SIZE, 16)[..., :2]
    rough = flat_bake.bake(square, "ROUGHNESS", SIZE, 8)[..., :1]
    shade = flat_bake.bake(square, "DIFFUSE", SIZE, 8, pass_filter={"COLOR"}).mean(axis=2, keepdims=True)
    print("%s: roughness %.2f on average" % (name, rough.mean()))
    values = [(shape - shape.mean(axis=(0, 1))) * STEEPER + 0.5, rough - rough.mean() + 0.5, shade / shade.mean() * 0.5]
    pictures.save(np.concatenate(values, axis=2), os.path.join(out, name + ".webp"), 92)
