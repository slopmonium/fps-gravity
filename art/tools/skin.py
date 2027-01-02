"""Bakes all that a model looks like into pictures of its own. The rifle and the hands need that, as the player always sees them from close up.

A model gets them if its mesh has a UV map named "skin". Its materials can be made of any nodes, and what lies on it in
the collection "Stickers" gets baked too. Parts that share a place in the map are drawn over each other, so only what
nobody ever sees may do that. Written are:
  <name>_colour.webp
  <name>_normal.webp   the shape of the surface
  <name>_orm.webp      red: how much light gets there, green: how rough it is, blue: how much it is made of metal
Materials that glow stay as they are, as the game changes how bright they are.
"""

import os

import bpy
import numpy as np

import baking
import denoise
import edges
import parts
import pictures

UV_NAME = "skin"
SIZE = "skin_size"  # The custom property of an object that says how many pixels wide its pictures are.
USUAL_SIZE = 2048
COARSE = {"Roughness", "Metallic"}  # Half as many pixels are enough for these, each way.
SAMPLES = 16
SHADE_SAMPLES = 96
MARGIN = 8  # Pixels around each piece that look like it.
SHADED_BY = 0.03  # Metres. Things that are closer than this keep light from each other.
ABOVE = 0.0015  # Metres. Stickers can lie this far above the surface,
BELOW = 0.002  # and this far below it.
WIDEST_EDGE = 0.012  # Metres.


def wanted_by(obj):
    return UV_NAME in obj.data.uv_layers


def bake(obj, labels, out, name, draw=True):
    """Leaves a mesh with one material that shows its pictures, and draws them first unless told not to."""
    paths = {kind: os.path.join(out, "%s_%s.webp" % (name, kind)) for kind in ("colour", "normal", "orm")}
    if draw:
        _draw(obj, labels, paths, obj.get(SIZE, USUAL_SIZE))
    _wear(obj, _material(paths))


def _draw(obj, labels, paths, size):
    baking.prepare()
    edges.mark(obj, WIDEST_EDGE)
    layer = obj.data.uv_layers[UV_NAME]
    obj.data.uv_layers.active = layer
    layer.active_render = True
    rig = obj.find_armature()
    if rig:
        rig.data.pose_position = "REST"
    for label in labels:
        label.hide_render = True
    baking.only(obj)
    known = {wide: baking.covered(obj, wide) for wide in (size, size // 2)}
    skin = _looks(obj, size, obj.material_slots, {})
    _lay_on(skin, obj, size, labels)
    for values in skin.values():
        _spread(values, known[len(values)])
    finish = np.concatenate([skin["Roughness"][..., :1], skin["Metallic"][..., :1]], axis=2)
    pictures.save(pictures.as_srgb(skin["Base Color"]), paths["colour"], 92)
    pictures.save(skin["Normal"], paths["normal"], 92)
    pictures.save(np.concatenate([_light(obj, size // 2, rig), finish], axis=2), paths["orm"], 90)
    if rig:
        rig.data.pose_position = "POSE"


def _looks(obj, size, slots, how):
    """What the materials in these slots are like, seen on the mesh."""
    materials = {slot.material for slot in slots}
    looks = {"Normal": baking.bake(obj, size, SAMPLES, type="NORMAL", **how)}
    for value in ("Base Color", "Roughness", "Metallic") + (("Alpha",) if how else ()):
        with _Shown(materials, value):
            looks[value] = baking.bake(obj, size // 2 if value in COARSE else size, SAMPLES, type="EMIT", **how)
    return looks


def _lay_on(skin, obj, size, labels):
    """Draws the stickers over the skin."""
    if not labels:
        return
    for label in labels:
        label.hide_render = False
        label.select_set(True)
    over = _looks(obj, size, [slot for label in labels for slot in label.material_slots],
                  {"use_selected_to_active": True, "cage_extrusion": ABOVE, "max_ray_distance": ABOVE + BELOW})
    for label in labels:
        label.hide_render = True
    solid = over.pop("Alpha")
    solid = {size: solid, size // 2: pictures.halve(solid)}
    for value, drawn in over.items():
        skin[value] += (drawn - skin[value]) * solid[len(drawn)]
    ways = skin["Normal"] * 2.0 - 1.0
    skin["Normal"][:] = ways / np.maximum(np.linalg.norm(ways, axis=2, keepdims=True), 1e-6) * 0.5 + 0.5


def _light(obj, size, rig):
    """How much light gets to each place. Parts that move on their own don't shade each other."""
    bpy.context.scene.world = bpy.context.scene.world or bpy.data.worlds.new("bake")
    bpy.context.scene.world.light_settings.distance = SHADED_BY
    light = np.zeros((size, size, 3), np.float32)
    known = np.zeros(light.shape[:2], bool)
    obj.hide_render = True
    for part in parts.that_move(obj, rig):
        baking.only(part)
        shade = baking.bake(part, size, SHADE_SAMPLES, type="AO")
        here = baking.covered(part, size)
        light[here] = shade[here]
        known |= here
        bpy.data.objects.remove(part)
    obj.hide_render = False
    _spread(light, known)
    return light[..., :1]


def _spread(values, known):
    """Carries the looks of each piece out over its rim, and their average to where nothing is."""
    usual = values[known].mean(axis=0)
    filled = denoise.fill(np.dstack([values, known]), known, MARGIN)
    values[:] = np.where(filled[..., -1:] > 0.0, filled[..., :-1], usual)


class _Shown:
    """Makes materials glow with one of their values, which can be baked as it is."""

    def __init__(self, materials, value):
        self._trees = [material.node_tree for material in materials]
        self._value = value
        self._undo = []

    def __enter__(self):
        for tree in self._trees:
            source = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED").inputs[self._value]
            output = next(n for n in tree.nodes if n.type == "OUTPUT_MATERIAL" and n.is_active_output).inputs["Surface"]
            glow = tree.nodes.new("ShaderNodeEmission")
            if source.links:
                tree.links.new(source.links[0].from_socket, glow.inputs["Color"])
            else:
                flat = source.default_value
                glow.inputs["Color"].default_value = flat if self._value == "Base Color" else (flat, flat, flat, 1.0)
            self._undo.append((tree, glow, output.links[0].from_socket, output))
            tree.links.new(glow.outputs[0], output)

    def __exit__(self, *_error):
        for tree, glow, before, output in self._undo:
            tree.links.new(before, output)
            tree.nodes.remove(glow)


def _material(paths):
    """What glTF, and so Godot, understands as colour, shape, light, roughness and metal from pictures."""
    material = bpy.data.materials.new(UV_NAME)
    material.use_nodes = True
    material.use_backface_culling = True
    nodes, links = material.node_tree.nodes, material.node_tree.links
    shader = nodes["Principled BSDF"]
    seen = {}
    for kind, path in paths.items():
        seen[kind] = nodes.new("ShaderNodeTexImage")
        seen[kind].image = bpy.data.images.load(path)
        seen[kind].image.colorspace_settings.name = "sRGB" if kind == "colour" else "Non-Color"
    links.new(seen["colour"].outputs["Color"], shader.inputs["Base Color"])
    shape = nodes.new("ShaderNodeNormalMap")
    links.new(seen["normal"].outputs["Color"], shape.inputs["Color"])
    links.new(shape.outputs["Normal"], shader.inputs["Normal"])
    split = nodes.new("ShaderNodeSeparateColor")
    links.new(seen["orm"].outputs["Color"], split.inputs["Color"])
    links.new(split.outputs["Green"], shader.inputs["Roughness"])
    links.new(split.outputs["Blue"], shader.inputs["Metallic"])
    light = nodes.new("ShaderNodeGroup")
    light.node_tree = bpy.data.node_groups.new("glTF Material Output", "ShaderNodeTree")  # The exporter looks for it.
    light.node_tree.interface.new_socket("Occlusion", in_out="INPUT", socket_type="NodeSocketFloat")
    links.new(split.outputs["Red"], light.inputs["Occlusion"])
    return material


def _wear(obj, material):
    mesh = obj.data
    for slot in obj.material_slots:
        if not _glows(slot.material):
            slot.material = material
    for layer in [layer for layer in mesh.uv_layers if layer.name != UV_NAME]:
        mesh.uv_layers.remove(layer)
    while mesh.color_attributes:
        mesh.color_attributes.remove(mesh.color_attributes[0])


def _glows(material):
    shader = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    return shader.inputs["Emission Strength"].default_value > 0.0
