"""Writes the glow of a square as it is: three values for each place, as red, green and blue of <name>.webp."""

import os

import baking
import pictures

SIZE = 1024


def export(out, name, collection):
    baking.prepare()
    square = collection.objects[0]
    baking.only(square)
    pictures.save(baking.bake(square, SIZE, 8, type="EMIT"), os.path.join(out, name + ".webp"), 92)
