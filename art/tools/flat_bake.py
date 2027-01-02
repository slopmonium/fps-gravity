"""Bakes what is seen from above onto a flat square."""

import bpy

import pictures

TARGET = "bake target"


def prepare():
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.render.bake.use_selected_to_active = False


def square(size, sources):
    """A square around the origin that takes its looks from the objects above and below it."""
    bpy.ops.mesh.primitive_plane_add(size=size, location=(0, 0, 0.5))
    plane = bpy.context.object
    plane.data.materials.append(bpy.data.materials.new("bake"))
    bake = bpy.context.scene.render.bake
    bake.use_selected_to_active = True
    bake.cage_extrusion = 0.0
    bake.max_ray_distance = 2.0
    for obj in bpy.context.view_layer.objects:
        obj.select_set(obj in sources)
    return plane


def bake(plane, kind, size, samples, **what):
    """Returns an array of height x width x 3."""
    bpy.context.scene.cycles.samples = samples
    picture = bpy.data.images.new(kind, size, size, float_buffer=True)
    picture.colorspace_settings.name = "Non-Color"
    nodes = plane.active_material.node_tree.nodes
    node = nodes.new("ShaderNodeTexImage")
    node.name = TARGET
    node.image = picture
    nodes.active = node
    plane.select_set(True)
    bpy.context.view_layer.objects.active = plane
    bpy.ops.object.bake(type=kind, margin=0, **what)
    pixels = pictures.pixels_of(picture)
    nodes.remove(node)
    bpy.data.images.remove(picture)
    return pixels
