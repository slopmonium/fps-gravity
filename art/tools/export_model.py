"""Turns a model's .blend (weapon, robot, pickup, door) into a .glb, with its skeleton and moves."""

import os

import bpy


def export(out, name, _quick):
    scene = bpy.context.scene
    for obj in scene.objects:
        # Whatever is hidden from renders is a helper for modelling.
        wanted = obj.type in {"MESH", "ARMATURE", "EMPTY"} and not obj.hide_render
        obj.hide_set(False)
        obj.select_set(wanted)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, name + ".glb"), use_selection=True, export_yup=True,
                              export_extras=True, export_apply=True, export_animations=True,
                              export_animation_mode="ACTIONS", export_force_sampling=True,
                              export_optimize_animation_size=True, export_image_format="NONE")
