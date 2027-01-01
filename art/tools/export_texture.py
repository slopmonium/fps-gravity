"""Turns a modelled tile into textures that repeat over walls and floors.

Everything in the collection `Tile` is drawn from above onto a square of 4 by 4 metres around the origin:
  <name>_normal.webp   the shape of the surface
  <name>_mask.webp     red: shade in the gaps, green: gloss, blue: how much of the accent colour
Gloss and accent come from the materials: roughness, and metallic for the accent.
"""

import os

import bpy
import numpy as np

import lightmap
import meshes

SIZE = 1024
TILE = 4.0  # Metres in Blender. The game may stretch it, see src/station/room_skin.gd.


def export(out, name, _quick):
    scene = bpy.context.scene
    tile = _repeat(bpy.data.collections["Tile"])
    bpy.ops.mesh.primitive_plane_add(size=TILE, location=(0, 0, 0.5))
    plane = bpy.context.object
    material = bpy.data.materials.new("bake")
    plane.data.materials.append(material)
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    bake = scene.render.bake
    bake.use_selected_to_active = True
    bake.cage_extrusion = 0.0
    bake.max_ray_distance = 2.0

    normal = _bake(plane, tile, "NORMAL", 8)
    shade = _shade(_bake(plane, tile, "POSITION", 4)[..., 2])
    gloss = 1.0 - _bake(plane, tile, "ROUGHNESS", 4)[..., :1]
    for material in {s.material for o in tile.objects for s in o.material_slots if s.material}:
        shader = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        shader.inputs["Roughness"].default_value = shader.inputs["Metallic"].default_value
    accent = _bake(plane, tile, "ROUGHNESS", 4)[..., :1]
    _save(normal, os.path.join(out, name + "_normal.webp"))
    _save(np.concatenate([shade, gloss, accent], axis=2), os.path.join(out, name + "_mask.webp"))


def _repeat(tile):
    """One mesh, with copies all around, so that the edges fit and shade falls across them."""
    work = bpy.data.collections.new("bake")
    bpy.context.scene.collection.children.link(work)
    whole = meshes.join([meshes.solid_copy(o, work) for o in tile.objects], "tile")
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
    for spread, strength in ((0.012, 9.0), (0.05, 7.0)):
        dark += np.clip(_blur(height, spread * SIZE / TILE) - height, 0, None) * strength
    return np.clip(1.0 - dark, 0.12, 1.0)[..., None]


def _blur(values, pixels):
    """A soft blur that goes on over the edges, as the tile does."""
    step = np.fft.fftfreq(SIZE)
    soften = np.exp(-2.0 * (np.pi * pixels) ** 2 * (step[:, None] ** 2 + step[None, :] ** 2))
    return np.fft.ifft2(np.fft.fft2(values) * soften).real


def _bake(plane, tile, kind, samples):
    bpy.context.scene.cycles.samples = samples
    picture = bpy.data.images.new(kind, SIZE, SIZE, float_buffer=True)
    picture.colorspace_settings.name = "Non-Color"
    nodes = plane.active_material.node_tree.nodes
    node = nodes.new("ShaderNodeTexImage")
    node.image = picture
    nodes.active = node
    for obj in bpy.context.view_layer.objects:
        obj.select_set(obj.name in tile.objects)
    plane.select_set(True)
    bpy.context.view_layer.objects.active = plane
    bpy.ops.object.bake(type=kind, margin=0)
    pixels = np.empty(SIZE * SIZE * 4, np.float32)
    picture.pixels.foreach_get(pixels)
    nodes.remove(node)
    return pixels.reshape(SIZE, SIZE, 4)[::-1, :, :3].copy()


def _save(values, path):
    from PIL import Image

    Image.fromarray((np.clip(values, 0, 1) * 255 + 0.5).astype(np.uint8), "RGB").save(path, quality=92, method=6)
