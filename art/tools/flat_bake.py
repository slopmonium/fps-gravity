"""Makes a flat square that gets to look like what is above and below it, to bake that into a texture."""

import bpy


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
