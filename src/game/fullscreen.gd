class_name Fullscreen
## Fills the whole screen of a phone and keeps it sideways, as far as the browser lets us.


## Browsers only allow this right after a tap.
static func enter() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("setTimeout(() => { try { screen.orientation.lock('landscape').catch(() => {}) } catch (e) {} }, 300)")
