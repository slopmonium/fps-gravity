"""Reads and writes picture files as arrays of height x width x 3, top row first."""

import bpy
import numpy as np

LOSSLESS = 100


def read(path):
    picture = bpy.data.images.load(path)
    pixels = pixels_of(picture)
    bpy.data.images.remove(picture)
    return pixels


def pixels_of(picture):
    width, height = picture.size
    pixels = np.empty(width * height * 4, np.float32)
    picture.pixels.foreach_get(pixels)
    return pixels.reshape(height, width, 4)[::-1, :, :3].copy()


def save(values, path, quality):
    """Writes values from 0 to 1 as a WebP picture."""
    height, width = values.shape[:2]
    pixels = np.ones((height, width, 4), np.float32)
    pixels[..., :3] = np.clip(values, 0.0, 1.0)[::-1]
    picture = bpy.data.images.new("save", width, height, alpha=False)
    picture.colorspace_settings.name = "Non-Color"
    picture.pixels.foreach_set(pixels.ravel())
    picture.filepath_raw = path
    picture.file_format = "WEBP"
    picture.save(quality=quality)
    bpy.data.images.remove(picture)
