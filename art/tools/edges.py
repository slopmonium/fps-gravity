"""Finds the rounded edges of things, where the game lets paint wear off first."""

import bmesh

NAME = "edges"  # A colour for each corner of each face. Red is 1 on rounded edges.
BENT = 0.14  # Radians. Two faces that meet at less than this belong to one surface.
WIDER = 2.2  # How much wider the faces are that an edge lies between.
STEPS = 6  # How many faces an edge can be rounded with.


def mark(obj, widest):
    """Writes the edges of a mesh into its colours. Faces that are wider than `widest` metres are no edges."""
    mesh = obj.data
    while mesh.color_attributes:
        mesh.color_attributes.remove(mesh.color_attributes[0])
    layer = mesh.color_attributes.new(NAME, "BYTE_COLOR", "CORNER")
    work = bmesh.new()
    work.from_mesh(mesh)
    edges = _Edges(work, widest)
    for polygon, face in zip(mesh.polygons, work.faces):
        shade = 1.0 if edges.has(face) else 0.0
        for corner in polygon.loop_indices:
            layer.data[corner].color = (shade, shade, shade, 1.0)
    work.free()
    mesh.color_attributes.active_color = layer


class _Edges:
    """A rounded edge is a strip of narrow faces that bends away on both sides, and ends at wide faces.
    Thin pipes are made of such strips too, but there is no wide face to either side."""

    def __init__(self, work, widest):
        self._widest = widest
        work.faces.ensure_lookup_table()
        self._widths = [f.calc_area() / max(max(e.calc_length() for e in f.edges), 1e-6) for f in work.faces]

    def has(self, face):
        width = self._widths[face.index]
        if width > self._widest:
            return False
        ends = 0
        for edge in face.edges:
            if _bends(edge) and self._leads_to_wide(face, edge, width):
                ends += 1
        return ends >= 2

    def _leads_to_wide(self, face, edge, width):
        for _ in range(STEPS):
            face = next(f for f in edge.link_faces if f is not face)
            if self._widths[face.index] > width * WIDER:
                return True
            edge = _opposite(face, edge)
            if edge is None or not _bends(edge):
                return False
        return False


def _bends(edge):
    return len(edge.link_faces) == 2 and edge.calc_face_angle_signed(0.0) > BENT


def _opposite(face, edge):
    """The edge on the other side of a face with four corners."""
    if len(face.edges) != 4:
        return None
    return next((e for e in face.edges if not set(e.verts) & set(edge.verts)), None)
