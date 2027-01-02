class_name GameFlow
extends Node
## What the game is doing: showing the title, playing, paused, or over. Opens the menus and obeys them.

signal entered(state: State)

enum State { TITLE, PLAYING, PAUSED, FALLEN, OVER }

const FALL_TIME := 1.4 ## From the last blow to the menu.

@export var run: Run
@export var tour: Tour
@export var score: Score
@export var player: Player
@export var stage: Stage
@export var screens: Screens
@export var devices: InputDevices

var state := State.TITLE
var records := Records.read()


func _ready() -> void:
	screens.chosen.connect(_on_chosen)
	player.health.died.connect(_on_died)
	run.campaign_won.connect(_on_won)
	show_title.call_deferred()


func show_title() -> void:
	_enter(State.TITLE)
	run.stop()
	tour.stop()
	stage.show_title()
	var title: TitleScreen = screens.open_only(&"Title")
	title.tell(records)


func play(endless := false) -> void:
	score.reset()
	stage.show_game()
	stage.put_player_in_room(0)
	run.start(0, endless)
	_resume()


## The station without robots.
func explore() -> void:
	stage.show_game()
	stage.put_player_in_room(0)
	tour.start()
	_resume()


func pause() -> void:
	if state == State.PLAYING:
		_enter(State.PAUSED)
		screens.open_only(&"Pause")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if state == State.PLAYING:
			pause()
		elif not screens.back() and state == State.PAUSED:
			_resume()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause()


func _resume() -> void:
	screens.close()
	_enter(State.PLAYING)
	if devices.is_touch:
		Fullscreen.enter()
	else:
		Pointer.catch()


func _enter(next: State) -> void:
	state = next
	entered.emit(state)
	get_tree().paused = state == State.PAUSED or state == State.OVER
	devices.enabled = state == State.PLAYING
	if state != State.PLAYING and state != State.FALLEN:
		Pointer.release()


func _on_chosen(action: StringName) -> void:
	match action:
		&"Play":
			play()
		&"Endless":
			play(true)
		&"Explore":
			explore()
		&"Resume":
			_resume()
		&"Retry":
			_retry()
		&"KeepGoing":
			score.reset()
			run.go_endless()
			_resume()
		&"Leave":
			show_title()
		&"Quit":
			get_tree().quit()


func _retry() -> void:
	if run.is_endless:
		play(true)
		return
	score.back_to_mark()
	stage.put_player_in_room(run.index)
	run.retry()
	_resume()


func _on_died() -> void:
	_enter(State.FALLEN)
	await get_tree().create_timer(FALL_TIME, false).timeout
	if state != State.FALLEN:
		return
	var is_record := run.is_endless and records.note(score.points, true)
	records.write()
	_enter(State.OVER)
	var end: EndScreen = screens.open_only(&"End")
	if run.is_endless:
		end.tell_endless(score.points, records.best_endless, is_record, run.rooms_cleared)
	else:
		end.tell_fallen(score.points)


func _on_won() -> void:
	var is_record := records.note(score.points, false)
	records.campaign_won = true
	records.write()
	_enter(State.OVER)
	var end: EndScreen = screens.open_only(&"End")
	end.tell_won(score.points, records.best_campaign, is_record)
