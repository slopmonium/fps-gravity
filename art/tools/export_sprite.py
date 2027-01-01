"""Draws what the camera of a .blend sees, with nothing behind it, as a picture for smoke, marks and the like."""

import os

import bpy

import pictures


def export(out, name, _quick):
    scene = bpy.context.scene
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    drawn = os.path.join(bpy.app.tempdir, name + ".png")
    scene.render.filepath = drawn
    bpy.ops.render.render(write_still=True)
    picture = bpy.data.images.load(drawn)
    picture.colorspace_settings.name = "Non-Color"
    pictures.save(pictures.pixels_of(picture, 4), os.path.join(out, name + ".webp"), 90)
