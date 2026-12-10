class_name Dog
extends Area2D
## Amora and Nala: wander around the park; E pets them.

const SPEED := 18.0

## World-space (floor) area the dog walks around in.
@export var bounds := Rect2(60, 150, 120, 150)
## 3 frames side by side (idle, walk A, walk B), facing left.
@export var sheet: Texture2D
@export var lines := PackedStringArray()

var _target := Vector2.ZERO
var _rest := 1.0
var _step_time := 0.0

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	if sheet:
		_sprite.texture = sheet
	_target = position


func _physics_process(delta: float) -> void:
	if GameManager.is_ui_open:
		_sprite.frame = 0
		return
	if _rest > 0.0:
		_rest -= delta
		_sprite.frame = 0
		return
	var offset := _target - position
	if offset.length() < 1.0:
		_rest = randf_range(1.5, 4.0)
		var floor_spot := bounds.position + Vector2(randf(), randf()) * bounds.size
		_target = Iso.to_screen(floor_spot).round()
		return
	position += offset.limit_length(SPEED * delta)
	_sprite.flip_h = offset.x > 0.0
	_step_time += delta
	_sprite.frame = 1 + int(_step_time * 6.0) % 2


func interact(_player: Player) -> void:
	Dialog.play(lines)


func get_interaction_hint() -> String:
	return "[E] Carinho"


func _draw() -> void:
	Iso.draw_blob(self, Vector2.ZERO, 7.0, Palette.SHADOW)
