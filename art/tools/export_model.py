"""Turns a model's .blend (weapon, robot, pickup, door) into a .glb, with its skeleton and moves.

Most models share small pictures that repeat. One with a skin of its own becomes a .gltf with its pictures beside it.
"""

import os

import bpy

import attach
import edges
import kinds
import meshes
import skin

WIDEST_EDGE = 0.012  # Metres.


def export(out, name, bakes):
    scene = bpy.context.scene
    # Whatever is hidden from renders is a helper for modelling.
    wanted = [o for o in scene.objects if o.type in {"MESH", "ARMATURE", "EMPTY"} and not o.hide_render]
    labels = [o for o in wanted if kinds.kind_of(o) == kinds.STICKERS]
    wanted = [o for o in wanted if o not in labels]
    bodies = [o for o in wanted if o.type == "MESH"]
    for obj in wanted:
        obj.hide_set(False)
    for obj in bodies:
        meshes.keep_shape(obj)
    skinned = [o for o in bodies if skin.wanted_by(o)]
    if skinned:
        skin.bake(skinned[0], labels, out, name, draw=bool(bakes))
    else:
        for obj in bodies:
            meshes.tile_uvs(obj)
            edges.mark(obj, WIDEST_EDGE)
        attach.attach(labels, bodies)
    for obj in scene.objects:
        obj.select_set(obj in wanted)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, name), export_format="GLTF_SEPARATE" if skinned else "GLB",
                              use_selection=True, export_yup=True,
                              export_extras=True, export_apply=True, export_animations=True,
                              export_animation_mode="ACTIONS", export_force_sampling=True,
                              export_optimize_animation_size=True,
                              export_image_format="AUTO" if skinned else "NONE", export_keep_originals=bool(skinned),
                              export_vertex_color="NONE" if skinned else "ACTIVE", export_all_vertex_colors=False)
