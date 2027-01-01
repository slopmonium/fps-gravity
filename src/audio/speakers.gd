class_name Speakers
extends Node
## Plays sounds by name, everywhere or at a place. Uses a fixed number of players in turn.

const BUS := &"Sound"
const FLAT := 14
const PLACED := 18

@export var bank: SoundBank

var _flat: Array[AudioStreamPlayer] = []
var _placed: Array[AudioStreamPlayer3D] = []
var _next_flat := 0
var _next_placed := 0


func _ready() -> void:
	for i in FLAT:
		var speaker := AudioStreamPlayer.new()
		speaker.bus = BUS
		_flat.append(speaker)
		add_child(speaker)
	for i in PLACED:
		var speaker := AudioStreamPlayer3D.new()
		speaker.bus = BUS
		speaker.unit_size = 7.0
		speaker.attenuation_filter_cutoff_hz = 20500.0
		_placed.append(speaker)
		add_child(speaker)


## `louder` is added to the sound's own volume, in dB.
func play(what: StringName, louder := 0.0) -> void:
	var sound := bank.sounds[what]
	var speaker := _flat[_next_flat]
	_next_flat = (_next_flat + 1) % FLAT
	speaker.stream = sound.take()
	speaker.volume_db = sound.volume + louder
	speaker.pitch_scale = sound.pitch()
	speaker.play()


func play_at(what: StringName, place: Vector3) -> void:
	var sound := bank.sounds[what]
	var speaker := _placed[_next_placed]
	_next_placed = (_next_placed + 1) % PLACED
	speaker.global_position = place
	speaker.stream = sound.take()
	speaker.volume_db = sound.volume
	speaker.pitch_scale = sound.pitch()
	speaker.max_distance = sound.reach
	speaker.play()
