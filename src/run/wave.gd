class_name Wave
extends Resource
## The robots that come at once, and how many of them may be there at the same time.

@export var drones := 0
@export var walkers := 0
@export var turrets := 0
@export var wardens := 0
@export var at_once := 6


## The kinds of all robots, the big ones first and the others mixed.
func kinds() -> Array[StringName]:
	var small: Array[StringName] = []
	for pair: Array in [[&"drone", drones], [&"walker", walkers], [&"turret", turrets]]:
		for i: int in pair[1]:
			small.append(pair[0])
	small.shuffle()
	var all: Array[StringName] = []
	for i in wardens:
		all.append(&"warden")
	all.append_array(small)
	return all
