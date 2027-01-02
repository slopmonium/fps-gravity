"""Bakes something that is seen on a mesh into a picture."""

import bpy

import pictures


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
