"""Turns the many objects of a room into few meshes that are quick to draw."""

import bpy
import bmesh


def solid_copies(objects, collection):
    """Copies of objects as they look with their modifiers, in world space."""
    # Adding an object makes Blender look at the whole scene again, so all of them are added at the end.
    graph = bpy.context.evaluated_depsgraph_get()
    copies = []
    for obj in objects:
        mesh = bpy.data.meshes.new_from_object(obj.evaluated_get(graph), depsgraph=graph)
        mesh.transform(obj.matrix_world)
        if obj.matrix_world.determinant() < 0:
            mesh.flip_normals()
        copies.append(bpy.data.objects.new(obj.name, mesh))
    for copy in copies:
        collection.objects.link(copy)
    return copies


def keep_shape(obj):
    """Makes what the modifiers of an object do part of its mesh, apart from the skeleton that moves it."""
    others = [m for m in obj.modifiers if m.type != "ARMATURE"]
    if not others:
        return
    bones = [m for m in obj.modifiers if m.type == "ARMATURE"]
    for modifier in bones:
        modifier.show_viewport = False
    graph = bpy.context.evaluated_depsgraph_get()
    obj.data = bpy.data.meshes.new_from_object(obj.evaluated_get(graph), preserve_all_data_layers=True, depsgraph=graph)
    for modifier in others:
        obj.modifiers.remove(modifier)
    for modifier in bones:
        modifier.show_viewport = True


def join(objects, name):
    """One object out of many."""
    for other in bpy.context.view_layer.objects:
        other.select_set(False)
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    if len(objects) > 1:
        bpy.ops.object.join()
    objects[0].name = name
    _merge_materials(objects[0])
    return objects[0]


def tile_uvs(obj):
    """Measures a mesh in metres, from the side each face looks to, so that panels are the same size everywhere."""
    mesh = obj.data
    while mesh.uv_layers:
        mesh.uv_layers.remove(mesh.uv_layers[0])
    mesh.uv_layers.new(name="tiles")
    work = bmesh.new()
    work.from_mesh(mesh)
    layer = work.loops.layers.uv.active
    for face in work.faces:
        n = face.normal
        side = max(range(3), key=lambda i: abs(n[i]))
        for loop in face.loops:
            x, y, z = loop.vert.co
            loop[layer].uv = [(y, z), (x, z), (x, y)][side]
    work.to_mesh(mesh)
    work.free()


def _merge_materials(obj):
    """Leaves one slot for each material that is used."""
    mesh = obj.data
    used, where = [], {}
    for slot, material in enumerate(mesh.materials):
        if material not in used:
            used.append(material)
        where[slot] = used.index(material)
    index = [where.get(p.material_index, 0) for p in mesh.polygons]
    mesh.materials.clear()
    for material in used:
        mesh.materials.append(material)
    mesh.polygons.foreach_set("material_index", index)
    mesh.update()
