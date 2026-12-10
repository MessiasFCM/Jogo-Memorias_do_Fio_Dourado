class_name MemoryPoint
extends Area2D
## A floating golden star that opens a memory when the player interacts.

signal activated(point: MemoryPoint)

const STAR := ["...X...", "...X...", "..XWX..", "XXWWWXX", "..XWX..", "...X...", "...X..."]
const STAR_CORE := Color("fff6d8")

@export var memory: MemoryItemData

var is_completed: bool = false

var _pulse_tween: Tween

@onready var _visual: Node2D = $Visual
@onready var _glow: PointLight2D = $Glow


func _ready() -> void:
	_visual.draw.connect(_draw_star)
	_pulse_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.tween_property(_glow, "energy", 1.4, 0.9)
	_pulse_tween.parallel().tween_property(_visual, "position:y", -16.0, 0.9)
	_pulse_tween.tween_property(_glow, "energy", 0.7, 0.9)
	_pulse_tween.parallel().tween_property(_visual, "position:y", -12.0, 0.9)


func interact(_player: Player) -> void:
	if memory:
		activated.emit(self)


func get_interaction_hint() -> String:
	return "[E] Reviver" if is_completed else "[E] Lembrar"


func mark_completed() -> void:
	if is_completed:
		return
	is_completed = true
	_pulse_tween.kill()
	var settle := create_tween().set_parallel()
	settle.tween_property(_glow, "energy", 0.3, 0.6)
	settle.tween_property(_visual, "position:y", -8.0, 0.6)
	settle.tween_property(_visual, "modulate:a", 0.45, 0.6)


func _draw() -> void:
	Iso.draw_blob(self, Vector2.ZERO, 5.0, Palette.SHADOW)


func _draw_star() -> void:
	for y in STAR.size():
		for x in STAR[y].length():
			var cell: String = STAR[y][x]
			if cell != ".":
				_visual.draw_rect(Rect2(x - 3, y - 3, 1, 1), STAR_CORE if cell == "W" else Palette.GOLD)
