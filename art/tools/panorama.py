"""Draws what a room looks like from its middle, for reflections."""

import math
import os

import bpy

from pictures import read


def draw(place, width, samples):
    """Returns a picture of all directions around `place`, as height x width x 3."""
    scene = bpy.context.scene
    data = bpy.data.cameras.new("panorama")
    data.type = "PANO"
    data.panorama_type = "EQUIRECTANGULAR"
    data.clip_end = 2000.0
    camera = bpy.data.objects.new("panorama", data)
    camera.location = place
    camera.rotation_euler = (math.pi / 2, 0.0, 0.0)  # Looks along +Y, which is -Z in the game.
    scene.collection.objects.link(camera)
    before = scene.camera
    scene.camera = camera
    render = scene.render
    render.engine = "CYCLES"
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    scene.cycles.denoiser = "OPENIMAGEDENOISE"
    render.resolution_x, render.resolution_y, render.resolution_percentage = width, width // 2, 100
    render.image_settings.file_format = "OPEN_EXR"
    render.filepath = os.path.join(bpy.app.tempdir, "panorama.exr")
    bpy.ops.render.render(write_still=True)
    scene.camera = before
    bpy.data.objects.remove(camera)
    return read(render.filepath)
