class_name RoomPlan
extends Resource
## What waits in one room.

@export var title := ""
@export var hint := "" ## Shown when the player comes in.
@export var waves: Array[Wave] = []
