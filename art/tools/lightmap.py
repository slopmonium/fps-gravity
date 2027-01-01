"""Bakes the light of a scene into one picture."""

import math
import os

import bpy
import numpy as np

UV_NAME = "light"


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


def bake(obj, texels, samples):
    """Returns the light that falls on a mesh, as an array of height x width x 3."""
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.max_bounces = 6
    scene.cycles.diffuse_bounces = 5
    scene.cycles.sample_clamp_indirect = 4.0
    picture = bpy.data.images.new("light", texels, texels, float_buffer=True)
    for slot in obj.material_slots:
        nodes = slot.material.node_tree.nodes
        node = nodes.new("ShaderNodeTexImage")
        node.image = picture
        nodes.active = node
    obj.data.uv_layers.active = obj.data.uv_layers[UV_NAME]
    _only(obj)
    bpy.ops.object.bake(type="DIFFUSE", pass_filter={"DIRECT", "INDIRECT"}, margin=8,
                        margin_type="EXTEND", use_clear=True)
    return denoise(picture)


def denoise(picture):
    """Cleans a noisy picture with the compositor."""
    width, height = picture.size
    scene = bpy.data.scenes.new("denoise")
    tree = bpy.data.node_groups.new("denoise", "CompositorNodeTree")
    tree.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    source = tree.nodes.new("CompositorNodeImage")
    source.image = picture
    clean = tree.nodes.new("CompositorNodeDenoise")
    out = tree.nodes.new("NodeGroupOutput")
    tree.links.new(source.outputs[0], clean.inputs[0])
    tree.links.new(clean.outputs[0], out.inputs[0])
    scene.compositing_node_group = tree
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 1
    camera = bpy.data.objects.new("denoise", bpy.data.cameras.new("denoise"))
    scene.collection.objects.link(camera)
    scene.camera = camera
    render = scene.render
    render.resolution_x, render.resolution_y, render.resolution_percentage = width, height, 100
    render.image_settings.file_format = "OPEN_EXR"
    render.filepath = os.path.join(bpy.app.tempdir, "denoised.exr")
    bpy.ops.render.render(write_still=True, scene=scene.name)
    bpy.data.scenes.remove(scene)
    return read(render_path())


def render_path():
    return os.path.join(bpy.app.tempdir, "denoised.exr")


def read(path):
    """The pixels of a picture file as height x width x 3, top row first."""
    picture = bpy.data.images.load(path)
    width, height = picture.size
    pixels = np.empty(width * height * 4, np.float32)
    picture.pixels.foreach_get(pixels)
    bpy.data.images.remove(picture)
    return pixels.reshape(height, width, 4)[::-1, :, :3].copy()


def save(light, path, brightest, quality):
    """Writes light as a small picture. The game squares the values and multiplies by `brightest`."""
    from PIL import Image

    squeezed = np.sqrt(np.clip(light / brightest, 0.0, 1.0))
    bytes_ = (squeezed * 255.0 + 0.5).astype(np.uint8)
    Image.fromarray(bytes_, "RGB").save(path, quality=quality, method=6)


def _only(obj):
    for other in bpy.context.view_layer.objects:
        other.select_set(False)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
