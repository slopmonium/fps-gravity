class_name GraphicsScreen
extends SettingsScreen
## The graphics settings of computers.


func _ready() -> void:
	super()
	# Without Vulkan, the game looks as it does on the web and has none of the details.
	var has_details := RenderingServer.get_current_rendering_method() == "forward_plus"
	(find_child("Details") as Control).visible = has_details
	(find_child("NoDetails") as Control).visible = not has_details
