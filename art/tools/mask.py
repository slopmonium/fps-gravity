"""Writes the glow of a square as it is: three values for each place, as red, green and blue of <name>.webp."""

import os

import flat_bake
import pictures

SIZE = 1024


def export(out, name, collection):
    flat_bake.prepare()
    square = collection.objects[0]
    for other in collection.objects:
        other.select_set(other is square)
    pictures.save(flat_bake.bake(square, "EMIT", SIZE, 8), os.path.join(out, name + ".webp"), 92)
