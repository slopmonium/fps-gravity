@tool
class_name PartBoxes
extends Object
## How large the part is that hangs on each bone of a model. Measured when it is imported, as that takes time.

const _KEY := &"part_boxes"


## Remembers the boxes, as each bone sees its own part.
static func measure(skeleton: Skeleton3D, meshes: Array[MeshInstance3D]) -> void:
	var boxes: Array[AABB] = []
	boxes.resize(skeleton.get_bone_count())
	var begun: Dictionary[int, bool] = {}
	for mesh in meshes:
		var into: Array[Transform3D] = []
		var bones: Array[int] = []
		for bind in mesh.skin.get_bind_count():
			into.append(mesh.skin.get_bind_pose(bind))
			var title := mesh.skin.get_bind_name(bind)
			bones.append(skeleton.find_bone(title) if title else mesh.skin.get_bind_bone(bind))
		for surface in mesh.mesh.get_surface_count():
			var arrays := mesh.mesh.surface_get_arrays(surface)
			var places: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var binds: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var each := binds.size() / places.size()
			for i in places.size():
				# Parts are stiff: each point follows one bone only, the first.
				var bind := binds[i * each]
				var place := into[bind] * places[i]
				var bone := bones[bind]
				boxes[bone] = boxes[bone].expand(place) if begun.has(bone) else AABB(place, Vector3.ZERO)
				begun[bone] = true
	skeleton.set_meta(_KEY, boxes)


static func of(skeleton: Skeleton3D) -> Array[AABB]:
	var boxes: Array[AABB] = []
	boxes.assign(skeleton.get_meta(_KEY)) # A saved array no longer knows its type.
	return boxes
