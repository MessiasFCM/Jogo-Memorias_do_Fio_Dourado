class_name Player
extends CharacterBody2D

@export var speed: float = 70.0

const WATER := Color("26487e")
const WATER_LIGHT := Color("8ab4e0")

var _facing := "down"
## True while a cutscene moves the player (move_to).
var _scripted := false
var _wading := false

@onready var _interaction_area: Area2D = $InteractionArea
@onready var _camera: Camera2D = $Camera2D
@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hint: Label = $Hint
@onready var _water: Node2D = $Water


func _ready() -> void:
	_water.draw.connect(_draw_water)


func _physics_process(_delta: float) -> void:
	if GameManager.is_player_locked():
		velocity = Vector2.ZERO
		_hint.hide()
		if not _scripted:
			_play("idle")
		return
	var direction := _read_direction()
	velocity = direction * speed
	move_and_slide()
	if direction != Vector2.ZERO:
		_facing = _direction_name(direction)
	_play("walk" if direction != Vector2.ZERO else "idle")
	_update_hint()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not GameManager.is_player_locked():
		var nearest := _find_nearest()
		if nearest:
			nearest.call("interact", self)
		get_viewport().set_input_as_handled()


func teleport(target: Vector2) -> void:
	global_position = target
	_camera.reset_smoothing()


## Turns to "down", "up", "left" or "right" and stands still.
func face(view: String) -> void:
	_facing = view
	_play("idle")


## Cutscene walk (the player must be locked): straight to target, then idle.
func move_to(target: Vector2) -> void:
	var offset := target - global_position
	if offset.length() < 1.0:
		return
	_scripted = true
	_facing = _direction_name(offset if absf(offset.x) > absf(offset.y) else Vector2(0, offset.y))
	_play("walk")
	var walk := create_tween()
	walk.tween_property(self, "global_position", target, offset.length() / speed)
	await walk.finished
	_play("idle")
	_scripted = false


func set_wading(wading: bool) -> void:
	_wading = wading
	_water.queue_redraw()


func _draw() -> void:
	Iso.draw_blob(self, Vector2.ZERO, 6.0, Palette.SHADOW)


## Water over the legs while inside a WATER prop.
func _draw_water() -> void:
	if _wading:
		Iso.draw_blob(_water, Vector2(0, -3), 9.0, WATER)
		_water.draw_line(Vector2(-8, -5), Vector2(8, -5), WATER_LIGHT)


func _play(state: String) -> void:
	var animation := "%s_%s" % [state, _facing]
	if _sprite.animation != animation:
		_sprite.play(animation)


func _read_direction() -> Vector2:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	# Dominant axis only: strict 4-direction movement.
	if absf(input.x) > absf(input.y):
		return Vector2(signf(input.x), 0.0)
	if input.y != 0.0:
		return Vector2(0.0, signf(input.y))
	return Vector2.ZERO


func _direction_name(direction: Vector2) -> String:
	if direction.x != 0.0:
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


func _update_hint() -> void:
	var nearest := _find_nearest()
	_hint.visible = nearest != null and nearest.has_method("get_interaction_hint")
	if _hint.visible:
		_hint.text = nearest.call("get_interaction_hint")


func _find_nearest() -> Area2D:
	var nearest: Area2D = null
	var nearest_distance := INF
	for area in _interaction_area.get_overlapping_areas():
		if not area.has_method("interact"):
			continue
		var distance := global_position.distance_squared_to(area.global_position)
		if distance < nearest_distance:
			nearest = area
			nearest_distance = distance
	return nearest
