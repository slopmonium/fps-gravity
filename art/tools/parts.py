"""Takes a model apart into the pieces that move on their own."""

import bmesh
import bpy


def that_move(obj, rig):
    """A copy of the mesh for each bone that has moves of its own, with all that follows it."""
    owners = _owners(obj, rig)
    return [_piece(obj, owners, owner) for owner in sorted(set(owners))]


def _owners(obj, rig):
    """For each point of the mesh, the bone that it goes with."""
    if rig is None:
        return [""] * len(obj.data.vertices)
    moved = _moved_bones()
    leaders = {}
    for group in obj.vertex_groups:
        bone = rig.data.bones[group.name]
        while bone.parent and bone.name not in moved:
            bone = bone.parent
        leaders[group.index] = bone.name
    return [leaders[max(v.groups, key=lambda g: g.weight).group] for v in obj.data.vertices]


def _moved_bones():
    """The bones that any move has keys for."""
    bones = set()
    for action in bpy.data.actions:
        for layer in action.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    bones.update(c.data_path.split('"')[1] for c in bag.fcurves if c.data_path.startswith("pose.bones"))
    return bones


def _piece(obj, owners, owner):
    mesh = obj.data.copy()
    work = bmesh.new()
    work.from_mesh(mesh)
    bmesh.ops.delete(work, geom=[v for v in work.verts if owners[v.index] != owner], context="VERTS")
    work.to_mesh(mesh)
    work.free()
    piece = bpy.data.objects.new(obj.name + " " + owner, mesh)
    piece.matrix_world = obj.matrix_world
    bpy.context.scene.collection.objects.link(piece)
    return piece
