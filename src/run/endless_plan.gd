class_name EndlessPlan
extends Resource
## Makes up waves that get harder without an end.

@export var title := "Endless"
@export var growth := 1.35 ## More robots for each room that was cleared.


## `cleared` counts the rooms cleared since endless mode began.
func plan_for(cleared: int) -> RoomPlan:
	var plan := RoomPlan.new()
	plan.title = "%s %d" % [title, cleared + 1]
	for number in 2:
		var strength := 5.0 + cleared * growth + number * 2.0
		var wave := Wave.new()
		wave.turrets = mini(4, int(strength * 0.18))
		wave.walkers = int(strength * 0.38)
		wave.drones = maxi(1, int(strength) - wave.turrets - wave.walkers)
		wave.at_once = mini(12, 6 + cleared / 2)
		plan.waves.append(wave)
	if cleared % 5 == 4:
		plan.waves[1].wardens = 1 + cleared / 10
	return plan
