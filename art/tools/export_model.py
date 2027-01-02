"""Turns a model's .blend (weapon, robot, pickup, door) into a .glb, with its skeleton and moves."""

import os

import bpy

import attach
import edges
import kinds
import meshes

WIDEST_EDGE = 0.012  # Metres.


def export(out, name, _bakes):
    scene = bpy.context.scene
    # Whatever is hidden from renders is a helper for modelling.
    wanted = [o for o in scene.objects if o.type in {"MESH", "ARMATURE", "EMPTY"} and not o.hide_render]
    labels = [o for o in wanted if kinds.kind_of(o) == kinds.STICKERS]
    wanted = [o for o in wanted if o not in labels]
    for obj in wanted:
        obj.hide_set(False)
        if obj.type == "MESH":
            meshes.keep_shape(obj)
            meshes.tile_uvs(obj)
            edges.mark(obj, WIDEST_EDGE)
    attach.attach(labels, [o for o in wanted if o.type == "MESH"])
    for obj in scene.objects:
        obj.select_set(obj in wanted)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, name + ".glb"), use_selection=True, export_yup=True,
                              export_extras=True, export_apply=True, export_animations=True,
                              export_animation_mode="ACTIONS", export_force_sampling=True,
                              export_optimize_animation_size=True, export_image_format="NONE",
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False)
