class_name StoryChapter
extends Node2D
## A playable story chapter: a title card, intro lines, then Marcela finds
## Messias at each StoryStep in order. After the last one the chapter is
## saved as completed and the game moves on (next chapter or the park).

const REACH := 22.0
## Where Marcela stands for the kiss: noses touching, facing each other.
const KISS_OFFSET := Vector2(-18, 0)

@export var intro_lines := PackedStringArray()
@export var outro_lines := PackedStringArray()

var _steps: Array[StoryStep] = []
var _current := 0
var _busy := true

@onready var _player: Player = %Player
@onready var _messias: StoryCharacter = %Messias
@onready var _hearts: GPUParticles2D = %Hearts


func _ready() -> void:
	for child in $Steps.get_children():
		if child is StoryStep:
			_steps.append(child)
	if _steps.is_empty():
		push_warning("StoryChapter '%s' has no steps." % name)
		return
	_place_messias(_steps[0])
	_start.call_deferred()


func _physics_process(_delta: float) -> void:
	if _busy or GameManager.is_player_locked():
		return
	if _player.global_position.distance_to(_messias.global_position) < REACH:
		_reach_step()


func _start() -> void:
	while GameManager.is_transitioning:
		await get_tree().process_frame
	var room := GameManager.current_room
	if room:
		await Dialog.title_card(room.title, room.date_text)
	await Dialog.play(intro_lines)
	_busy = false


func _reach_step() -> void:
	_busy = true
	var step := _steps[_current]
	GameManager.set_ui_open(true)
	if step.kiss:
		await _kiss()
	else:
		_face_each_other()
	await Dialog.play(step.lines)
	_current += 1
	if _current < _steps.size():
		await _move_messias(_steps[_current])
		GameManager.set_ui_open(false)
		_busy = false
		return
	await Dialog.play(outro_lines)
	GameManager.set_ui_open(false)
	GameManager.finish_story_chapter()


func _face_each_other() -> void:
	var offset := _messias.global_position - _player.global_position
	if absf(offset.x) > absf(offset.y):
		_player.face("right" if offset.x > 0.0 else "left")
		_messias.face("left" if offset.x > 0.0 else "right")
	else:
		_player.face("down" if offset.y > 0.0 else "up")
		_messias.face("up" if offset.y > 0.0 else "down")


func _kiss() -> void:
	await _player.move_to(_messias.global_position + KISS_OFFSET)
	_player.face("right")
	_messias.face("left")
	await get_tree().create_timer(0.5).timeout
	_hearts.global_position = _messias.global_position + Vector2(-9, -30)
	_hearts.restart()
	await get_tree().create_timer(1.4).timeout


func _move_messias(step: StoryStep) -> void:
	var fade := create_tween()
	fade.tween_property(_messias, "modulate:a", 0.0, 0.3)
	await fade.finished
	_place_messias(step)
	fade = create_tween()
	fade.tween_property(_messias, "modulate:a", 1.0, 0.3)
	await fade.finished


func _place_messias(step: StoryStep) -> void:
	_messias.global_position = step.global_position
	_messias.face(step.messias_facing)
	_messias.set_wading(step.wading)
