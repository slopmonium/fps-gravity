"""Draws what the camera of a .blend sees, with nothing behind it, as a picture for smoke, marks and the like.

If the scene has a custom property "columns", all its frames are drawn, row by row, into one picture.
"""

import os

import bpy
import numpy as np

import pictures

COLUMNS = "columns"


def export(out, name, _bakes):
    scene = bpy.context.scene
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    pictures.save(_film(scene) if COLUMNS in scene else _draw(scene), os.path.join(out, name + ".webp"), 90)


def _film(scene):
    frames = []
    for number in range(scene.frame_start, scene.frame_end + 1):
        scene.frame_set(number)
        frames.append(_draw(scene))
    wide = scene[COLUMNS]
    return np.concatenate([np.concatenate(frames[i:i + wide], axis=1) for i in range(0, len(frames), wide)], axis=0)


def _draw(scene):
    drawn = os.path.join(bpy.app.tempdir, "drawn.png")
    scene.render.filepath = drawn
    bpy.ops.render.render(write_still=True)
    picture = bpy.data.images.load(drawn)
    picture.colorspace_settings.name = "Non-Color"
    pixels = pictures.pixels_of(picture, 4)
    bpy.data.images.remove(picture)
    return pixels
