class_name Stage
extends Node3D
## The station with all that moves in it. Sets the scene for the title and for the game.

signal set_up ## Somewhere else is shown from now on.

@onready var world: WorldEnvironment = $World
@onready var station: Station = $Station
@onready var station_view: StationView = $StationView
@onready var player: Player = $Player
@onready var bolts: Bolts = $Bolts
@onready var effects: Effects = $Effects
@onready var wreckage: Wreckage = $Wreckage
@onready var supplies: Supplies = $Supplies
@onready var robots: RobotFactory = $Robots
@onready var rifle: Rifle = $Player/Rifle
@onready var aim_assist: AimAssist = $Player/AimAssist
@onready var hands: RifleView = $Player/View/Camera/Hands
@onready var camera: CameraFeel = $Player/View/Camera
@onready var _title_camera: Camera3D = $TitleCamera


func _ready() -> void:
	station.welcome(player)


func show_title() -> void:
	_use_player(false)
	_title_camera.make_current()
	set_up.emit()


func show_game() -> void:
	_use_player(true)
	camera.make_current()


## Starts a room over: the player at its entrance, and nothing left of an earlier fight.
func put_player_in_room(index: int) -> void:
	bolts.clear()
	supplies.clear()
	robots.clear()
	wreckage.clear()
	rifle.heat.reset()
	player.revive(station.entry(index))
	hands.raise()
	set_up.emit()


func _use_player(yes: bool) -> void:
	player.visible = yes
	player.process_mode = Node.PROCESS_MODE_INHERIT if yes else Node.PROCESS_MODE_DISABLED
