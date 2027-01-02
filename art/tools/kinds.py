"""What the collections of a room mean. Objects get their kind from the collection they are in."""

STRUCTURE = "Structure"  # Walls, floors, ceilings. Solid, and gravity can point at them.
CYLINDERS = "Cylinders"  # Columns and tubes that gravity wraps around. Solid.
PROPS = "Props"          # Solid things that gravity ignores.
DETAILS = "Details"      # Only to look at.
STICKERS = "Stickers"    # Labels, screws and vents: flat pieces of the sheet in art/textures/stickers.blend.
GLASS = "Glass"          # Window panes. Solid and part of the structure, but seen through.
SPAWNS = "Spawns"        # Empties: where robots, pickups and the player appear.
LIGHTS = "Lights"        # Only for baking.

BAKED = (STRUCTURE, CYLINDERS, PROPS, DETAILS)
ALL = BAKED + (STICKERS, GLASS, SPAWNS, LIGHTS)


def kind_of(obj):
    """The name of the collection that decides what an object is, or None."""
    for collection in obj.users_collection:
        name = collection.name.split(".")[0]
        if name in ALL:
            return name
    return None
