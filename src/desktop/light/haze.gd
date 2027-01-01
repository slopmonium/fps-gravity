class_name Haze
extends Node3D
## Thin haze in which light can be seen. It fills the rooms but not the space around them.

@export var material: FogMaterial


func put_into(station: Station) -> void:
	for room: Room in station.rooms + station.corridors:
		var air := FogVolume.new()
		air.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
		air.size = room.high - room.low
		air.material = material
		add_child(air)
		air.global_transform = room.global_transform.translated_local((room.low + room.high) * 0.5)
