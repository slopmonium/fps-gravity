class_name Desktop
extends Addition
## What the game has on computers only: real lamps, bounced light, and more effects.


func join(stage: Stage, battle: Battle) -> void:
	($Light as StationLight).stage = stage
	var effects: FightEffects = $Effects
	effects.stage = stage
	effects.battle = battle
