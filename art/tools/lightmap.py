"""Bakes the light of a scene into one picture."""

import math

import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import denoise
import pictures

UV_NAME = "light"
TARGET = "bake target"
MARGIN = 6  # Texels around each piece that get light too.
# Light straight from lamps has sharp shadows, so it gets more samples and little smoothing.
DIRECT_SHARE = 4
DIRECT_STEPS = (4, 2, 1, 1)
DIRECT_CONTRAST = 0.25
BOUNCED_STEPS = (8, 4, 2, 1)


def unwrap(obj, texels, margin=3):
    """Gives a mesh a second set of UVs in which no two faces overlap."""
    mesh = obj.data
    layer = mesh.uv_layers.get(UV_NAME) or mesh.uv_layers.new(name=UV_NAME)
    mesh.uv_layers.active = layer
    _only(obj)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(50), island_margin=0.0, area_weight=0.0,
                             correct_aspect=False, scale_to_bounds=False)
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(rotate=True, rotate_method="AXIS_ALIGNED", margin_method="FRACTION",
                            margin=margin / texels, shape_method="AABB")
    bpy.ops.object.mode_set(mode="OBJECT")


def borrow(obj, other):
    """Gives thin things the place in the light map of whatever they lie on, so that they are lit like it."""
    under = other.data
    light = under.uv_layers[UV_NAME].data
    tree = BVHTree.FromPolygons([v.co for v in under.vertices], [p.vertices for p in under.polygons])
    mesh = obj.data
    layer = mesh.uv_layers.get(UV_NAME) or mesh.uv_layers.new(name=UV_NAME)
    for face in mesh.polygons:
        middle = sum((mesh.vertices[v].co for v in face.vertices), Vector()) / len(face.vertices)
        found = tree.find_nearest(middle)[2]
        to_light = _light_places(under, light, under.polygons[found])
        for corner in face.loop_indices:
            layer.data[corner].uv = to_light(mesh.vertices[mesh.loops[corner].vertex_index].co)


def _light_places(mesh, light, face):
    """Tells for any point on the plane of a face where its light is in the map."""
    corners = [(mesh.vertices[mesh.loops[i].vertex_index].co, light[i].uv) for i in face.loop_indices]
    start, start_uv = corners[0]
    # The two corners that span the widest triangle with the first one.
    (a, a_uv), (b, b_uv) = max(((p, q) for p in corners[1:] for q in corners[1:] if p is not q),
                               key=lambda pair: (pair[0][0] - start).cross(pair[1][0] - start).length)
    ways = Matrix((a - start, b - start, face.normal)).transposed().inverted()

    def place(point):
        share = ways @ (point - start)
        return start_uv + (a_uv - start_uv) * share.x + (b_uv - start_uv) * share.y
    return place


def bake(obj, texels, samples):
    """Returns the light that falls on a mesh, as an array of height x width x 3."""
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.diffuse_bounces = 5
    scene.cycles.sample_clamp_indirect = 4.0
    obj.data.uv_layers.active = obj.data.uv_layers[UV_NAME]
    _only(obj)
    surface = denoise.Surface(_bake(obj, texels, 1, type="POSITION"),
                              _bake(obj, texels, 1, type="NORMAL", normal_space="OBJECT") * 2.0 - 1.0)
    scene.cycles.max_bounces = 0
    direct = _bake(obj, texels, samples * DIRECT_SHARE, type="DIFFUSE", pass_filter={"DIRECT"})
    scene.cycles.max_bounces = 6
    bounced = _bake(obj, texels, samples, type="DIFFUSE", pass_filter={"INDIRECT"})
    lit = denoise.is_lit(direct + bounced, surface)
    surface.known = lit
    light = (denoise.smooth(direct, surface, DIRECT_STEPS, DIRECT_CONTRAST)
             + denoise.smooth(bounced, surface, BOUNCED_STEPS))
    return denoise.fill(light, lit, MARGIN)


def save(light, path, brightest, quality):
    """Writes light as a small picture. The game squares the values and multiplies by `brightest`."""
    shades = np.sqrt(np.clip(light / brightest, 0.0, 1.0)) * 255.0
    # A little noise hides the steps between the 256 shades that a picture can have.
    noise = np.random.default_rng(0).random(shades.shape[:2], np.float32)[..., None] - 0.5
    pictures.save(np.where(shades > 0.0, np.rint(shades + noise), 0.0) / 255.0, path, quality)


def _bake(obj, texels, samples, **what):
    bpy.context.scene.cycles.samples = samples
    picture = bpy.data.images.new("bake", texels, texels, float_buffer=True)
    picture.colorspace_settings.name = "Non-Color"
    for slot in obj.material_slots:
        nodes = slot.material.node_tree.nodes
        node = nodes.get(TARGET) or nodes.new("ShaderNodeTexImage")
        node.name = TARGET
        node.image = picture
        nodes.active = node
    bpy.ops.object.bake(margin=0, use_clear=True, **what)
    pixels = pictures.pixels_of(picture)
    bpy.data.images.remove(picture)
    return pixels


def _only(obj):
    for other in bpy.context.view_layer.objects:
        other.select_set(False)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
