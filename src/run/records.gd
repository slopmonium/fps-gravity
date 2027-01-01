class_name Records
extends RefCounted
## What the player has achieved, kept between visits.

const PATH := "user://records.cfg"

var best_endless := 0
var best_campaign := 0
var campaign_won := false


static func read() -> Records:
	var records := Records.new()
	var file := ConfigFile.new()
	if file.load(PATH) == OK:
		records.best_endless = file.get_value("best", "endless", 0)
		records.best_campaign = file.get_value("best", "campaign", 0)
		records.campaign_won = file.get_value("progress", "campaign_won", false)
	return records


## Takes note of a finished run. Returns whether it beat the record.
func note(points: int, endless: bool) -> bool:
	var best := best_endless if endless else best_campaign
	if points <= best:
		return false
	if endless:
		best_endless = points
	else:
		best_campaign = points
	return true


func write() -> void:
	var file := ConfigFile.new()
	file.set_value("best", "endless", best_endless)
	file.set_value("best", "campaign", best_campaign)
	file.set_value("progress", "campaign_won", campaign_won)
	file.save(PATH)
