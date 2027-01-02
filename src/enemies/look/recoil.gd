class_name Recoil
extends SkeletonModifier3D
## Throws a gun back into the robot with every shot.

@export var gunner: Gunner
@export var bones: Array[String] = [] ## The gun for each muzzle of the gunner. They take turns if there are fewer.
@export var strength := 0.1 ## Metres.

const STIFFNESS := 24.0

var _springs: Array[Spring] = []


func _ready() -> void:
	for gun in bones:
		_springs.append(Spring.new(STIFFNESS))
	gunner.fired.connect(_on_fired)


func _on_fired(muzzle: Node3D) -> void:
	# At its furthest, a spring is at speed / (stiffness * e).
	_springs[gunner.muzzles.find(muzzle) % _springs.size()].push(strength * STIFFNESS * exp(1.0))


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	for i in bones.size():
		var bone := skeleton.find_bone(bones[i])
		var pose := skeleton.get_bone_pose(bone)
		# Guns point forward, so back is where the front of the robot is not.
		var rest := skeleton.get_bone_global_rest(bone).basis
		pose.origin += skeleton.get_bone_rest(bone).basis * rest.inverse() * Vector3.BACK * _springs[i].step(delta)
		skeleton.set_bone_pose(bone, pose)
