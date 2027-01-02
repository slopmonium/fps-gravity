"""Turns a modelled tile into textures that repeat over walls, floors and robots.

Everything in the collection is drawn from above onto a square of 4 by 4 metres around the origin:
  <name>_normal.webp   the shape of the surface
  <name>_mask.webp     red: shade in the gaps, green: gloss, blue: how much of the accent colour
Gloss and accent come from the materials: roughness, and metallic for the accent.
"""

import os

import bpy
import numpy as np

import baking
import flat_bake
import meshes
import pictures

SIZE = 1024
TILE = 4.0  # Metres in Blender. The game may stretch it, see src/station/tiles.gd.


def export(out, name, collection):
    baking.prepare()
    tile = _repeat(collection)
    plane = flat_bake.square(TILE, list(tile.objects))

    normal = baking.bake(plane, SIZE, 8, type="NORMAL")
    # One sample, as Blender adds up those of positions.
    shade = pictures.halve(_shade(baking.bake(plane, SIZE * 2, 1, type="POSITION")[..., 2]))
    gloss = 1.0 - baking.bake(plane, SIZE, 4, type="ROUGHNESS")[..., :1]
    for material in {s.material for o in tile.objects for s in o.material_slots if s.material}:
        shader = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        shader.inputs["Roughness"].default_value = shader.inputs["Metallic"].default_value
    accent = baking.bake(plane, SIZE, 4, type="ROUGHNESS")[..., :1]
    pictures.save(normal, os.path.join(out, name + "_normal.webp"), 92)
    pictures.save(np.concatenate([shade, gloss, accent], axis=2), os.path.join(out, name + "_mask.webp"), 92)


def _repeat(tile):
    """One mesh, with copies all around, so that the edges fit and shade falls across them."""
    work = bpy.data.collections.new("bake")
    bpy.context.scene.collection.children.link(work)
    whole = meshes.join(meshes.solid_copies(tile.objects, work), "tile")
    for x in (-1, 0, 1):
        for y in (-1, 0, 1):
            if x or y:
                copy = whole.copy()
                copy.location = (x * TILE, y * TILE, 0.0)
                work.objects.link(copy)
    bpy.context.view_layer.update()
    return work


def _shade(height):
    """How open each place is: gaps, which lie below what is around them, get dark."""
    dark = np.zeros_like(height)
    for spread, strength in ((0.012, 36.0), (0.05, 28.0)):
        dark += np.clip(_blur(height, spread * len(height) / TILE) - height, 0, None) * strength
    return np.clip(1.0 - dark, 0.12, 1.0)[..., None]


def _blur(values, pixels):
    """A soft blur that goes on over the edges, as the tile does."""
    step = np.fft.fftfreq(len(values))
    soften = np.exp(-2.0 * (np.pi * pixels) ** 2 * (step[:, None] ** 2 + step[None, :] ** 2))
    return np.fft.ifft2(np.fft.fft2(values) * soften).real
