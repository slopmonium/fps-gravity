"""Writes down what lights a room. Godot bakes the room's light with it, and the desktop version takes the lamps."""

import json
import math

import bpy
from mathutils import Matrix, Quaternion, Vector

LONGEST = 13.5  # Metres. Shadows fall away from the middle of a lamp, which looks wrong for very long ones.
GLOW = 0.15  # How much of their shine glowing materials give to the room, unless the scene says otherwise.
COLOURED_GLOW = 3.0  # The same for coloured strips and screens on computers, where real white lamps outshine them.
TO_GAME = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))  # Blender's Z is up, the game's is Y.


def save(path):
    """Lamps shine along their own -Z, in Blender as in Godot."""
    lamps = [o for o in bpy.context.scene.objects if o.type == "LIGHT" and not o.hide_render]
    suns = [_describe(o) for o in lamps if o.data.type == "SUN"]
    areas = _join_rows([dict(_describe(o), size=_size(o)) for o in lamps if o.data.type == "AREA"])
    others = [o.name for o in lamps if o.data.type not in {"SUN", "AREA"}]
    if others:
        print("The desktop version leaves out these lamps, as they are neither areas nor suns:", ", ".join(others))
    scene = bpy.context.scene
    found = {
        "sun": suns[0] if suns else None,
        "areas": areas,
        "sky": _sky(scene.world),
        "glow": float(scene.get("glow_light", GLOW)),
        "coloured_glow": float(scene.get("coloured_glow_light", COLOURED_GLOW)),
        "texels": int(scene.get("light_texels", 1024)),
    }
    with open(path, "w") as file:
        json.dump(found, file, indent="\t")
        file.write("\n")


def _sky(world):
    """The light that comes in from all around, as red, green and blue."""
    nodes = world.node_tree.nodes if world and world.node_tree else ()
    for node in nodes:
        if node.type == "BACKGROUND":
            strength = node.inputs["Strength"].default_value
            return _rounded([part * strength for part in node.inputs["Color"].default_value[:3]])
    return [0.0, 0.0, 0.0]


def _describe(obj):
    """`energy` is what Godot calls it: how bright the lamp makes something white 1 m away."""
    place, turn, _ = obj.matrix_world.decompose()
    turn = (TO_GAME @ turn.to_matrix()).to_quaternion()
    strength = obj.data.energy / (math.pi if obj.data.type == "SUN" else math.pi ** 2)
    return {
        "at": _rounded(TO_GAME @ place),
        "turn": _rounded((turn.x, turn.y, turn.z, turn.w), 6),
        "colour": _rounded(obj.data.color),
        "energy": round(strength, 4),
    }


def _join_rows(lamps):
    """Equal lamps in a line with short gaps become one long lamp, which is much less work for the graphics card."""
    joined = []
    while lamps:
        row = [lamps.pop(0)]
        side = max((0, 1), key=lambda i: row[0]["size"][i])
        long = row[0]["size"][side]
        along = Quaternion((row[0]["turn"][3], *row[0]["turn"][:3])).to_matrix().col[side]
        found = True
        while found:
            found = next((lamp for lamp in lamps if _continues(row, lamp, along, long)), None)
            if found:
                lamps.remove(found)
                row.append(found)
        joined.append(_as_one(row, along, side, long))
    return joined


def _continues(row, lamp, along, long):
    if any(lamp[key] != row[0][key] for key in ("turn", "colour", "energy", "size")):
        return False
    ways = [Vector(lamp["at"]) - Vector(other["at"]) for other in row]
    return (all(way.cross(along).length < 0.01 and way.length + long <= LONGEST for way in ways)
            and any(way.length <= long * 2 for way in ways))


def _as_one(row, along, side, long):
    first = Vector(row[0]["at"])
    places = [(Vector(lamp["at"]) - first).dot(along) for lamp in row]
    size = list(row[0]["size"])
    size[side] = long + max(places) - min(places)
    return dict(row[0], at=_rounded(first + along * (max(places) + min(places)) / 2),
                energy=round(sum(lamp["energy"] for lamp in row), 4), size=_rounded(size))


def _size(obj):
    scale = obj.matrix_world.to_scale()
    wide = obj.data.size
    tall = obj.data.size_y if obj.data.shape in {"RECTANGLE", "ELLIPSE"} else wide
    return _rounded((wide * scale.x, tall * scale.y))


def _rounded(numbers, digits=4):
    return [round(n, digits) + 0.0 for n in numbers]
