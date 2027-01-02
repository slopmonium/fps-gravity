"""Makes stickers a part of the models that they lie on, so that they move along."""

from mathutils import Vector
from mathutils.bvhtree import BVHTree

import edges
import meshes


def attach(labels, bodies):
    """Each sticker goes to the nearest body, and to the same bones as the surface there."""
    surfaces = [_Surface(body) for body in bodies]
    for label in labels:
        middle = label.matrix_world @ (sum((Vector(c) for c in label.bound_box), Vector()) / 8)
        min(surfaces, key=lambda surface: surface.distance(middle)).take(label)
    for surface in surfaces:
        surface.join()


class _Surface:
    """A body as it is before anything hangs on it."""

    def __init__(self, body):
        self._body = body
        self._taken = []
        mesh = body.data
        self._to_body = body.matrix_world.inverted()
        self._tree = BVHTree.FromPolygons([v.co for v in mesh.vertices], [p.vertices for p in mesh.polygons])

    def distance(self, place):
        return self._tree.find_nearest(self._to_body @ place)[3]

    def take(self, label):
        """Fits a sticker into the space of the body, with the same kinds of data."""
        mesh = label.data = label.data.copy()
        mesh.transform(self._to_body @ label.matrix_world)
        label.parent = None
        label.matrix_world = self._body.matrix_world
        mesh.uv_layers[0].name = self._body.data.uv_layers[0].name
        mesh.color_attributes.new(edges.NAME, "BYTE_COLOR", "CORNER")
        for corner in mesh.color_attributes[0].data:
            corner.color = (0.0, 0.0, 0.0, 1.0)
        for vertex in mesh.vertices:
            self._hang(label, vertex)
        self._taken.append(label)

    def _hang(self, label, vertex):
        """Moves a corner of a sticker with the bones that move what is under it."""
        under = self._body.data
        face = under.polygons[self._tree.find_nearest(vertex.co)[2]]
        nearest = min((under.vertices[v] for v in face.vertices), key=lambda v: (v.co - vertex.co).length)
        for group in nearest.groups:
            name = self._body.vertex_groups[group.group].name
            bone = label.vertex_groups.get(name) or label.vertex_groups.new(name=name)
            bone.add([vertex.index], group.weight, "REPLACE")

    def join(self):
        if self._taken:
            meshes.join([self._body] + self._taken, self._body.name)
