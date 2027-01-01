class_name TitleScreen
extends Screen
## The first menu.

@onready var _endless: Button = find_child("Endless")
@onready var _best: Label = find_child("Best")


func tell(records: Records) -> void:
	_endless.disabled = not records.campaign_won
	_endless.text = "Endless" if records.campaign_won else "Endless: beat the Warden first"
	var lines: PackedStringArray = []
	if records.best_campaign > 0:
		lines.append("Best run  %d" % records.best_campaign)
	if records.best_endless > 0:
		lines.append("Best endless  %d" % records.best_endless)
	_best.text = "\n".join(lines)
