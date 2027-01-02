"""Turns a room's .blend into a .glb, its baked light, its reflections and a list of its lamps.

Reads the .blend and never changes it.
"""

import json
import os

import bpy
from mathutils import Vector

import edges
import kinds
import lamps
import lightmap
import meshes
import panorama
import pictures

BRIGHTEST = 4.0  # Light above this is cut off.
WIDEST_EDGE = 0.045  # Metres.
GLOW_LIGHT = 0.15  # How much of their shine glowing materials give to the room, unless the scene says otherwise.


def export(out, name, bakes):
    """Writes the open room. Of "light" and "around", it keeps those of the last export that `bakes` leaves out."""
    scene = bpy.context.scene
    texels = int(scene.get("light_texels", 1024))
    samples = int(scene.get("light_samples", 48))
    path = os.path.join(out, name)

    lamps.save(path + "_lamps.json")
    work = bpy.data.collections.new("export")
    scene.collection.children.link(work)
    groups = {kind: [o for o in scene.objects if kinds.kind_of(o) == kind] for kind in kinds.ALL}
    _check(groups)

    solid = {}
    for kind in (kinds.STRUCTURE, kinds.PROPS, kinds.GLASS):
        solid[kind] = meshes.solid_copies([o for o in groups[kind] if o.type == "MESH"], work)
    tubes = [_tube(o, work) for o in groups[kinds.CYLINDERS]]
    marks = [_mark(o, work) for o in groups[kinds.SPAWNS]]

    seen = meshes.solid_copies([o for kind in kinds.BAKED for o in groups[kind]
                                if o.type in {"MESH", "CURVE", "FONT"}], work)
    room = meshes.join(seen, "Room")
    meshes.tile_uvs(room)
    lightmap.unwrap(room, texels)
    edges.mark(room, WIDEST_EDGE)
    room["kind"] = "Room"
    labels = meshes.solid_copies(groups[kinds.STICKERS], work)
    if labels:
        labels = [meshes.join(labels, "Labels")]
        labels[0]["kind"] = kinds.STICKERS
        lightmap.borrow(labels[0], room)

    low, high = _bounds(solid[kinds.STRUCTURE])
    middle = Vector(scene.get("reflect_from", (low + high) / 2))
    if bakes:
        _bake(room, groups, path, texels, samples, middle, solid[kinds.GLASS], bakes)

        _dim_glow(room, 1.0 / float(scene.get("glow_light", GLOW_LIGHT)))

    parts = [room] + labels + tubes + marks
    for kind, objects in solid.items():
        for number, obj in enumerate(objects):
            obj["kind"] = kind
            if kind != kinds.GLASS:
                obj.data.materials.clear()
            obj.name = "%s_%02d" % (kind, number)
            parts.append(obj)
    room["reflect_from"] = json.dumps(_to_game(middle))
    room["low"] = json.dumps(_to_game(Vector((low.x, high.y, low.z))))
    room["high"] = json.dumps(_to_game(Vector((high.x, low.y, high.z))))
    _write(parts, path + ".glb")
    _tell_godot(path)


def _check(groups):
    if not groups[kinds.STRUCTURE]:
        raise SystemExit("This room has no objects in a collection named '%s'." % kinds.STRUCTURE)
    lost = [o.name for o in bpy.context.scene.objects if kinds.kind_of(o) is None and o.type == "MESH"]
    if lost:
        print("Left out, as they are in none of the collections %s: %s" % (", ".join(kinds.ALL), ", ".join(lost)))


def _tube(obj, work):
    """An empty in the middle of a cylinder whose Z is the axis. Its size goes along as properties."""
    size = obj.matrix_world.to_scale()
    corners = [Vector(c) for c in obj.bound_box]
    low = Vector([min(c[i] for c in corners) for i in range(3)])
    high = Vector([max(c[i] for c in corners) for i in range(3)])
    empty = bpy.data.objects.new("Cylinder_" + obj.name, None)
    place = obj.matrix_world.normalized()
    place.translation = obj.matrix_world @ ((low + high) / 2)
    empty.matrix_world = place
    empty["kind"] = kinds.CYLINDERS
    empty["radius"] = float(obj.get("radius", (high.x - low.x) * size.x / 2))
    empty["length"] = (high.z - low.z) * size.z
    work.objects.link(empty)
    return empty


def _mark(obj, work):
    empty = bpy.data.objects.new(obj.name + "_", None)
    empty.matrix_world = obj.matrix_world.normalized()
    empty["kind"] = kinds.SPAWNS
    empty["what"] = obj.name.split(".")[0].rstrip("0123456789_")
    work.objects.link(empty)
    return empty


def _bounds(objects):
    points = [v.co for obj in objects for v in obj.data.vertices]
    return (Vector([min(p[i] for p in points) for i in range(3)]),
            Vector([max(p[i] for p in points) for i in range(3)]))


def _bake(room, groups, path, texels, samples, middle, panes, bakes):
    """The sources are hidden while their joined copy takes the light. Panes let all light through."""
    for objects in groups.values():
        for obj in objects:
            if obj.type != "LIGHT":
                obj.hide_render = True
    for obj in panes:
        obj.hide_render = True
    for obj in bpy.data.objects:
        if obj.get("kind") in (kinds.STRUCTURE, kinds.PROPS) or obj.name.startswith((kinds.STRUCTURE, kinds.PROPS)):
            obj.hide_render = obj is not room
    for obj in bpy.data.collections["export"].objects:
        obj.hide_render = obj is not room
    _dim_glow(room, float(bpy.context.scene.get("glow_light", GLOW_LIGHT)))
    if "light" in bakes:
        light = lightmap.bake(room, texels, samples)
        lightmap.save(light, path + "_light.webp", BRIGHTEST, pictures.LOSSLESS)
    if "around" in bakes:
        around = panorama.draw(middle, 512, samples)
        lightmap.save(around, path + "_around.webp", BRIGHTEST, 85)


def _dim_glow(room, share):
    for slot in room.material_slots:
        for node in slot.material.node_tree.nodes:
            if node.type == "BSDF_PRINCIPLED":
                node.inputs["Emission Strength"].default_value *= share


def _to_game(v):
    return [round(v.x, 4), round(v.z, 4), round(-v.y, 4)]


def _write(parts, path):
    for obj in bpy.context.view_layer.objects:
        obj.select_set(False)
    for obj in parts:
        obj.hide_set(False)
        obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_yup=True, export_extras=True,
                              export_animations=False, export_apply=False, export_image_format="NONE",
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False,
                              export_tangents=False)


def _tell_godot(path):
    """Tells Godot how to import the files of a room that it has not seen yet."""
    _write_import(path + ".glb", "scene", "PackedScene", (
        'import_script/path="res://src/station/import/import_room.gd"',
        "meshes/generate_lods=false", "meshes/create_shadow_meshes=false",
        "meshes/light_baking=0", "meshes/force_disable_compression=true", "animation/import=false"))
    # Lossy compression would draw blocks on walls that are softly lit.
    _write_import(path + "_light.webp", "texture", "CompressedTexture2D", (
        "compress/mode=0", "mipmaps/generate=false", "detect_3d/compress_to=0"))


def _write_import(path, importer, kind, params):
    path += ".import"
    if os.path.exists(path):
        return
    with open(path, "w") as file:
        file.write('[remap]\n\nimporter="%s"\ntype="%s"\n\n[params]\n\n%s\n' % (importer, kind, "\n".join(params)))
