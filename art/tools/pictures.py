"""Reads and writes picture files as arrays of height x width x colours, top row first. A 4th colour is how solid it is."""

import bpy
import numpy as np

LOSSLESS = 100


def read(path):
    picture = bpy.data.images.load(path)
    pixels = pixels_of(picture)
    bpy.data.images.remove(picture)
    return pixels


def pixels_of(picture, colours=3):
    width, height = picture.size
    pixels = np.empty(width * height * 4, np.float32)
    picture.pixels.foreach_get(pixels)
    return pixels.reshape(height, width, 4)[::-1, :, :colours].copy()


def halve(values):
    """Half as many pixels each way, which makes edges smooth."""
    height, width, colours = values.shape
    return values.reshape(height // 2, 2, width // 2, 2, colours).mean(axis=(1, 3))


def as_srgb(values):
    """Turns amounts of light into what pictures of colours hold."""
    values = np.clip(values, 0.0, 1.0)
    return np.where(values <= 0.0031308, values * 12.92, 1.055 * values ** (1.0 / 2.4) - 0.055)


def save(values, path, quality):
    """Writes values from 0 to 1 as a WebP picture."""
    height, width, colours = values.shape
    pixels = np.ones((height, width, 4), np.float32)
    pixels[..., :colours] = np.clip(values, 0.0, 1.0)[::-1]
    picture = bpy.data.images.new("save", width, height, alpha=colours == 4)
    picture.colorspace_settings.name = "Non-Color"
    picture.pixels.foreach_set(pixels.ravel())
    picture.filepath_raw = path
    picture.file_format = "WEBP"
    picture.save(quality=quality)
    bpy.data.images.remove(picture)
