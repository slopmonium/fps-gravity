"""Turns a sheet of small things into one texture, for stickers that lie on walls, crates, robots and the rifle.

Everything in the collection is drawn from above, from a square of 1 by 1 metre around the origin: <name>.webp
  red, green   the shape of the surface
  blue         how bright it is
  alpha        how near the rim of the sticker is: 0.5 is on it, more is inside. This keeps small letters sharp
"""

import os

import bpy
import numpy as np

import baking
import flat_bake
import meshes
import pictures

SIZE = 1024
SHEET = 1.0  # Metres.
FINER = 2  # How much finer the rims are measured.
REACH = 6  # Pixels of the texture over which the distance to the rim is known.
CROWDED = 0.01  # Metres. Things that are closer than this shade each other.


def export(out, name, collection):
    baking.prepare()
    work = bpy.data.collections.new("bake")
    bpy.context.scene.collection.children.link(work)
    things = meshes.solid_copies([o for o in collection.objects if o.type in {"MESH", "FONT", "CURVE"}], work)
    for obj in collection.objects:
        obj.hide_render = True  # They would shade their own copies.
    sheet = meshes.join(things, "sheet")
    plane = flat_bake.square(SHEET, [sheet])
    shape = baking.bake(plane, SIZE, 16, type="NORMAL")[..., :2]
    bpy.context.scene.world.light_settings.distance = CROWDED
    shade = (baking.bake(plane, SIZE, 16, type="DIFFUSE", pass_filter={"COLOR"})
             * baking.bake(plane, SIZE, 64, type="AO")).mean(axis=2, keepdims=True)
    inside = baking.bake(plane, SIZE * FINER, 1, type="POSITION")
    rim = _nearness(np.abs(inside).sum(axis=2) > 1e-6)
    seen = _spread(np.concatenate([shape, shade], axis=2), rim > 0.5 + 0.5 / REACH)
    pictures.save(np.concatenate([seen, rim], axis=2), os.path.join(out, name + ".webp"), 95)


def _nearness(inside):
    """The distance to the rim, from 0 far outside to 1 far inside."""
    reach = REACH * FINER
    to_out = np.full(inside.shape, float(reach), np.float32)
    to_in = to_out.copy()
    for y in range(-reach, reach + 1):
        for x in range(-reach, reach + 1):
            far = (x * x + y * y) ** 0.5
            if far >= reach:
                continue
            moved = np.roll(inside, (y, x), (0, 1))
            np.minimum(to_out, np.where(moved, reach, far), out=to_out)
            np.minimum(to_in, np.where(moved, far, reach), out=to_in)
    near = (to_out - to_in) / reach * 0.5 + 0.5
    height, width = (n // FINER for n in near.shape)
    return near.reshape(height, FINER, width, FINER).mean(axis=(1, 3))[..., None]


def _spread(values, known):
    """Carries what is known out over the rim, so that nothing else shines through there."""
    for _ in range(REACH):
        total, count = np.zeros_like(values), np.zeros(known.shape[:2], np.float32)
        for way in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            beside = np.roll(known, way, (0, 1))
            total += np.roll(values, way, (0, 1)) * beside
            count += beside[..., 0]
        fresh = ~known[..., 0] & (count > 0)
        values[fresh] = total[fresh] / count[fresh][:, None]
        known = known | fresh[..., None]
    return np.where(known, values, (0.5, 0.5, 1.0))
