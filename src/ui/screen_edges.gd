extends Node
## Knows how far the notch, the round corners and the home bar of a phone reach into the picture.

signal changed

const EVERY := 0.5 ## Seconds between looks, as browsers do not tell when it changes.
## The page puts what the browser says into `--safe-area`. See `html/head_include` in export_presets.cfg.
const ASK := "getComputedStyle(document.documentElement).getPropertyValue('--safe-area') + ' ' + innerWidth + ' ' + innerHeight"

## Left, top, right and bottom, in units of the interface.
var margins := Vector4.ZERO:
	set(value):
		if value != margins:
			margins = value
			changed.emit()

var _wait := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(OS.has_feature("web"))
	if is_processing():
		get_viewport().size_changed.connect(_look)
		_look()


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		_wait = EVERY
		_look()


func _look() -> void:
	margins = read(str(JavaScriptBridge.eval(ASK)), get_viewport().get_visible_rect().size)


## `answer` is the four margins and the size of the page: "59px 0px 59px 21px 852 393".
static func read(answer: String, screen: Vector2) -> Vector4:
	var parts := answer.split(" ", false)
	if parts.size() != 6:
		return Vector4.ZERO
	var unit := screen / Vector2(maxf(parts[4].to_float(), 1.0), maxf(parts[5].to_float(), 1.0))
	return Vector4(parts[0].to_float() * unit.x, parts[1].to_float() * unit.y,
			parts[2].to_float() * unit.x, parts[3].to_float() * unit.y)
