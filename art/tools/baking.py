"""Bakes something that is seen on a mesh into a picture."""

import bpy
import numpy as np

import pictures

NEAR = ((0, 1, 0.5), (0, -1, 0.5), (1, 0, 0.5), (-1, 0, 0.5),
        (1, 1, 0.25), (1, -1, 0.25), (-1, 1, 0.25), (-1, -1, 0.25))


def prepare():
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.render.bake.use_selected_to_active = False


def only(obj):
    """Selects nothing but this."""
    for other in bpy.context.view_layer.objects:
        other.select_set(other is obj)
    bpy.context.view_layer.objects.active = obj


def bake(obj, size, samples, **what):
    """Returns an array of height x width x 3, laid out as in the active UV map."""
    return _bake(obj, size, samples, what)[..., :3]


def covered(obj, size):
    """Which pixels belong to a piece of the active UV map."""
    return _bake(obj, size, 1, {"type": "EMIT"})[..., 3] > 0.0


def fill(values, known, rounds):
    """Spreads the values at the edges of pieces into the gaps, which the game's filter reads too."""
    values = np.where(known[..., None], values, 0.0).astype(np.float32)
    known = known.copy()
    for _ in range(rounds):
        total = np.zeros_like(values)
        weights = np.zeros(known.shape, np.float32)
        for down, right, share in NEAR:
            here, there = _overlap(values.shape, down, right)
            total[here] += values[there] * (known[there] * share)[..., None]
            weights[here] += known[there] * share
        new = ~known & (weights > 0.0)
        values[new] = total[new] / weights[new][:, None]
        known |= new
    return values


def _bake(obj, size, samples, what):
    bpy.context.scene.cycles.samples = samples
    picture = bpy.data.images.new("bake", size, size, float_buffer=True)
    picture.colorspace_settings.name = "Non-Color"
    added = []
    for material in {slot.material for slot in obj.material_slots}:
        nodes = material.node_tree.nodes
        node = nodes.new("ShaderNodeTexImage")
        node.image = picture
        nodes.active = node
        added.append((nodes, node))
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.bake(margin=0, **what)
    pixels = pictures.pixels_of(picture, 4)
    for nodes, node in added:
        nodes.remove(node)
    bpy.data.images.remove(picture)
    return pixels


def _overlap(shape, down, right):
    """Two views of a picture: one of texels, one of their neighbours that far away."""
    def spans(size, by):
        return slice(max(0, -by), size - max(0, by)), slice(max(0, by), size + min(0, by))
    rows, columns = spans(shape[0], down), spans(shape[1], right)
    return (rows[0], columns[0]), (rows[1], columns[1])
